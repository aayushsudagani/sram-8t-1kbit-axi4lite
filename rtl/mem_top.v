module mem_top(

input clk,
input rst,

input wr_en,
input rd_en,

input [4:0] addr,

input [31:0] wdata,

output [31:0] rdata

);

wire rb_wr_en;
wire rb_rd_en;

wire [4:0] rb_addr;

wire [31:0] rb_wdata;

wire start;
wire we;

wire [4:0] mem_addr;

wire [31:0] mem_wdata;

wire [31:0] mem_rdata;

wire ready;

addr_mapping map(

.wr_en(wr_en),
.rd_en(rd_en),

.addr(addr),

.wdata(wdata),

.rb_wr_en(rb_wr_en),
.rb_rd_en(rb_rd_en),

.rb_addr(rb_addr),

.rb_wdata(rb_wdata)

);

reg_block regb(

.clk(clk),
.rst(rst),

.wr_en(rb_wr_en),
.rd_en(rb_rd_en),

.addr(rb_addr),

.wdata(rb_wdata),

.rdata(rdata),

.start(start),
.we(we),

.mem_addr(mem_addr),

.mem_wdata(mem_wdata),

.mem_rdata(mem_rdata),

.ready(ready)

);

sram_wrapper wrap(

.clk(clk),
.rst(rst),

.start(start),
.we(we),

.addr(mem_addr),

.wdata(mem_wdata),

.rdata(mem_rdata),

.ready(ready)

);

endmodule