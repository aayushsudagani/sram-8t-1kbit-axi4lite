module addr_mapping(

input wr_en,
input rd_en,

input [4:0] addr,

input [31:0] wdata,

output rb_wr_en,
output rb_rd_en,

output [4:0] rb_addr,

output [31:0] rb_wdata

);

assign rb_addr = addr;

assign rb_wr_en = wr_en;

assign rb_rd_en = rd_en;

assign rb_wdata = wdata;

endmodule