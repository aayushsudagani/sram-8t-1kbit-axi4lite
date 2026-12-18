module sram_wrapper(

input clk,
input rst,

input start,
input we,

input [4:0] addr,
input [31:0] wdata,

output [31:0] rdata,

output ready

);

wire mem_we;

wire [4:0] mem_addr;

wire [31:0] mem_wdata;

wire [31:0] mem_rdata;

sram_controller ctrl(

.clk(clk),
.rst(rst),

.req(start),
.we(we),

.addr(addr),
.wdata(wdata),

.rdata(rdata),

.ready(ready),

.mem_we(mem_we),

.mem_addr(mem_addr),

.mem_wdata(mem_wdata),

.mem_rdata(mem_rdata)

);

sram_model mem(

.clk(clk),

.we(mem_we),

.addr(mem_addr),

.wdata(mem_wdata),

.rdata(mem_rdata)

);

endmodule