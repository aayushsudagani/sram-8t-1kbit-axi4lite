    module axi4_lite_slave(
    
    input clk,
    input rst,
    
    input [4:0] AWADDR,
    input AWVALID,
    output reg AWREADY,
    
    input [31:0] WDATA,
    input WVALID,
    output reg WREADY,
    
    output reg BVALID,
    input BREADY,
    
    input [4:0] ARADDR,
    input ARVALID,
    output reg ARREADY,
    
    output reg [31:0] RDATA,
    output reg RVALID,
    input RREADY,
    
    output reg wr_en,
    output reg rd_en,
    
    output reg [4:0] addr,
    output reg [31:0] wdata,
    
    input [31:0] rdata
    
    );
    
    reg [1:0] rstate;
    
    localparam RIDLE=0;
    localparam RWAIT=1;
    localparam RDATA_ST=2;
    
    always @(posedge clk)
    
    begin
    
    if(rst)
    
    begin
    
    AWREADY<=0;
    WREADY<=0;
    BVALID<=0;
    
    ARREADY<=0;
    
    RVALID<=0;
    
    wr_en<=0;
    rd_en<=0;
    
    rstate<=RIDLE;
    
    end
    
    else
    
    begin
    
    wr_en<=0;
    rd_en<=0;
    
    /******** WRITE ********/
    
    AWREADY<=0;
    WREADY<=0;
    
    if(AWVALID && WVALID && !BVALID)
    
    begin
    
    AWREADY<=1;
    WREADY<=1;
    
    addr<=AWADDR;
    
    wdata<=WDATA;
    
    wr_en<=1;
    
    BVALID<=1;
    
    end
    
    if(BVALID && BREADY)
    
    BVALID<=0;
    
    
    /******** READ FSM ********/
    
    case(rstate)
    
    RIDLE:
    
    begin
    
    if(ARVALID)
    
    begin
    
    ARREADY<=1;
    
    addr<=ARADDR;
    
    rd_en<=1;
    
    rstate<=RWAIT;
    
    end
    
    end
    
    RWAIT:
    
    begin
    
    ARREADY<=0;
    
    rstate<=RDATA_ST;
    
    end
    
    RDATA_ST:
    
    begin
    
    RDATA<=rdata;
    
    RVALID<=1;
    
    if(RVALID && RREADY)
    
    begin
    
    RVALID<=0;
    
    rstate<=RIDLE;
    
    end
    
    end
    
    endcase
    
    end
    
    end
    
    endmodule