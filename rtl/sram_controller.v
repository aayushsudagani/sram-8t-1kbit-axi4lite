module sram_controller(

input clk,
input rst,

input req,
input we,

input [4:0] addr,
input [31:0] wdata,

output reg [31:0] rdata,

output reg ready,

output reg mem_we,
output reg [4:0] mem_addr,

output reg [31:0] mem_wdata,

input [31:0] mem_rdata

);

reg [1:0] state;

localparam IDLE=0;
localparam ACCESS=1;
localparam DONE=2;

always @(posedge clk)

begin

if(rst)

begin

state<=IDLE;
ready<=0;
mem_we<=0;

end

else

case(state)

IDLE:

begin

ready<=1;

if(req)

begin

ready<=0;

mem_addr<=addr;

mem_wdata<=wdata;

mem_we<=we;

state<=ACCESS;

end

end

ACCESS:

state<=DONE;

DONE:

begin

mem_we<=0;

rdata<=mem_rdata;

ready<=1;

state<=IDLE;

end

endcase

end

endmodule