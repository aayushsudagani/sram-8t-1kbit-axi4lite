`timescale 1ns/1ps

module tb_mem_axi_top;

reg clk;
reg rst;

/******** AXI WRITE ********/

reg [4:0] AWADDR;
reg AWVALID;
wire AWREADY;

reg [31:0] WDATA;
reg WVALID;
wire WREADY;

wire BVALID;
reg BREADY;

/******** AXI READ ********/

reg [4:0] ARADDR;
reg ARVALID;
wire ARREADY;

wire [31:0] RDATA;
wire RVALID;

reg RREADY;


/******** DUT ********/

mem_axi_top DUT(

.clk(clk),
.rst(rst),

.AWADDR(AWADDR),
.AWVALID(AWVALID),
.AWREADY(AWREADY),

.WDATA(WDATA),
.WVALID(WVALID),
.WREADY(WREADY),

.BVALID(BVALID),
.BREADY(BREADY),

.ARADDR(ARADDR),
.ARVALID(ARVALID),
.ARREADY(ARREADY),

.RDATA(RDATA),
.RVALID(RVALID),
.RREADY(RREADY)

);


/******** CLOCK ********/

always #5 clk = ~clk;


/******** AXI WRITE TASK ********/

task axi_write;

input [4:0] addr;
input [31:0] data;

begin

@(posedge clk);

AWADDR  <= addr;
WDATA   <= data;

AWVALID <= 1;
WVALID  <= 1;

BREADY  <= 1;

/* handshake */

wait(AWREADY && WREADY);

@(posedge clk);

AWVALID <= 0;
WVALID  <= 0;

/* response */

wait(BVALID);

@(posedge clk);

BREADY <= 0;

repeat(2) @(posedge clk);

end

endtask


/******** AXI READ TASK ********/

task axi_read;

input [4:0] addr;

begin

@(posedge clk);

ARADDR  <= addr;
ARVALID <= 1;

RREADY  <= 1;

wait(ARREADY);

@(posedge clk);

ARVALID <= 0;

wait(RVALID);

$display("TIME=%0t ADDR=%0d DATA=%h",
$time,addr,RDATA);

@(posedge clk);

RREADY <= 0;

repeat(2) @(posedge clk);

end

endtask


/******** MEMORY WRITE TASK ********/

task mem_write;

input [4:0] addr;
input [31:0] data;

begin

/* write address register */

axi_write(5'h01 , addr);

/* write data register */

axi_write(5'h02 , data);

/* start write */

axi_write(5'h00 , 32'h2);

repeat(5) @(posedge clk);

end

endtask


/******** MEMORY READ TASK ********/

task mem_read;

input [4:0] addr;

begin

/* write address */

axi_write(5'h01 , addr);

/* start read */

axi_write(5'h00 , 32'h1);

repeat(5) @(posedge clk);

/* read result */

axi_read(5'h03);

end

endtask


/******** TEST ********/

initial

begin

clk = 0;

rst = 1;

AWVALID = 0;
WVALID  = 0;
ARVALID = 0;

BREADY  = 0;
RREADY  = 0;

#20;

rst = 0;

$display("------ WRITE TEST ------");

mem_write(5'd4 , 32'hAAAA1111);

mem_write(5'd8 , 32'hBBBB2222);


$display("------ READ TEST ------");

mem_read(5'd4);

mem_read(5'd8);


#200;

$display("TEST COMPLETE");

$finish;

end

endmodule