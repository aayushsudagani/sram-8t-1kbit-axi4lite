module sram_model(

input clk,

input we,
input [4:0] addr,

input [31:0] wdata,

output reg [31:0] rdata

);

reg [31:0] mem [0:31];

integer i;

initial
begin
for(i=0;i<32;i=i+1)
mem[i]=0;
end

always @(posedge clk)
begin

if(we)
mem[addr] <= wdata;

rdata <= mem[addr];

end

endmodule