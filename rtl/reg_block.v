module reg_block(

input clk,
input rst,

input wr_en,
input rd_en,

input [4:0] addr,

input [31:0] wdata,

output reg [31:0] rdata,

output reg start,
output reg we,

output reg [4:0] mem_addr,
output reg [31:0] mem_wdata,

input [31:0] mem_rdata,

input ready

);

reg [31:0] ADDR;
reg [31:0] WDATA;

reg [31:0] RDATA;

reg busy;

always @(posedge clk)

begin

if(rst)

begin

busy<=0;
start<=0;
we<=0;

ADDR<=0;
WDATA<=0;
RDATA<=0;

end

else

begin

start<=0;

if(wr_en && !busy)

case(addr)

5'h01: ADDR<=wdata;

5'h02: WDATA<=wdata;

5'h00:

begin

start<=1;

we<=wdata[1];

mem_addr<=ADDR[4:0];

mem_wdata<=WDATA;

busy<=1;

end

endcase

if(ready)

begin

RDATA<=mem_rdata;

busy<=0;

end

end

end

always @(posedge clk)

if(rd_en)

case(addr)

5'h03: rdata<=RDATA;

default: rdata<=0;

endcase

endmodule