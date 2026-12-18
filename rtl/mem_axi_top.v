module mem_axi_top(

input clk,
input rst,

input [4:0] AWADDR,
input AWVALID,

output AWREADY,

input [31:0] WDATA,
input WVALID,

output WREADY,

output BVALID,
input BREADY,

input [4:0] ARADDR,
input ARVALID,

output ARREADY,

output [31:0] RDATA,
output RVALID,

input RREADY

);

wire wr_en;
wire rd_en;

wire [4:0] addr;

wire [31:0] wdata;
wire [31:0] rdata;

axi4_lite_slave axi(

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

.RREADY(RREADY),

.wr_en(wr_en),
.rd_en(rd_en),

.addr(addr),

.wdata(wdata),
.rdata(rdata)

);

mem_top mem(

.clk(clk),
.rst(rst),

.wr_en(wr_en),
.rd_en(rd_en),

.addr(addr),

.wdata(wdata),

.rdata(rdata)

);

endmodule