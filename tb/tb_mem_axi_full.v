// Self-checking test of mem_axi_top through its AXI4-Lite port.
// 1. Writes and reads back all 32 words.
// 2. Runs 2,000 random reads and writes against a reference array,
//    with random delays on BREADY and RREADY.
`timescale 1ns/1ps
module tb_mem_axi_full;
    reg clk = 0, rst = 1;
    reg  [4:0]  AWADDR = 0, ARADDR = 0;
    reg  [31:0] WDATA = 0;
    reg  AWVALID = 0, WVALID = 0, BREADY = 0, ARVALID = 0, RREADY = 0;
    wire AWREADY, WREADY, BVALID, ARREADY, RVALID;
    wire [31:0] RDATA;

    mem_axi_top dut (
        .clk(clk), .rst(rst),
        .AWADDR(AWADDR), .AWVALID(AWVALID), .AWREADY(AWREADY),
        .WDATA(WDATA), .WVALID(WVALID), .WREADY(WREADY),
        .BVALID(BVALID), .BREADY(BREADY),
        .ARADDR(ARADDR), .ARVALID(ARVALID), .ARREADY(ARREADY),
        .RDATA(RDATA), .RVALID(RVALID), .RREADY(RREADY)
    );

    always #5 clk = ~clk;

    localparam CTRL = 5'd0, ADDR = 5'd1, DATA = 5'd2, RESULT = 5'd3;
    reg [31:0] model [0:31];
    reg [31:0] got, value;
    reg [4:0]  word;
    integer i, seed = 1, errors = 0, reads = 0;
    reg stall = 0;

    // Signals change on the falling edge and are sampled on the rising edge.
    task axi_write(input [4:0] a, input [31:0] d);
        begin
            @(negedge clk);
            AWADDR = a; WDATA = d; AWVALID = 1; WVALID = 1;
            BREADY = stall ? 1'b0 : 1'b1;
            @(posedge clk); while (!(AWREADY && WREADY)) @(posedge clk);
            if (BREADY && BVALID) begin
                @(negedge clk); AWVALID = 0; WVALID = 0; BREADY = 0;
            end else begin
                @(negedge clk); AWVALID = 0; WVALID = 0;
                repeat ($urandom(seed) % 4) @(negedge clk);
                BREADY = 1;
                @(posedge clk); while (!BVALID) @(posedge clk);
                @(negedge clk); BREADY = 0;
            end
        end
    endtask

    task axi_read(input [4:0] a, output [31:0] d);
        begin
            @(negedge clk);
            ARADDR = a; ARVALID = 1; RREADY = 0;
            @(posedge clk); while (!ARREADY) @(posedge clk);
            @(negedge clk); ARVALID = 0;
            if (stall) repeat ($urandom(seed) % 6) @(negedge clk);
            RREADY = 1;
            @(posedge clk); while (!RVALID) @(posedge clk);
            d = RDATA;
            @(negedge clk); RREADY = 0;
        end
    endtask

    task mem_write(input [4:0] a, input [31:0] d);
        begin
            axi_write(ADDR, a); axi_write(DATA, d); axi_write(CTRL, 32'h2);
            model[a] = d;
            repeat (WAIT) @(negedge clk);
        end
    endtask

    task mem_check(input [4:0] a);
        begin
            axi_write(ADDR, a); axi_write(CTRL, 32'h1);
            repeat (WAIT) @(negedge clk);
            axi_read(RESULT, got);
            reads = reads + 1;
            if (got !== model[a]) begin
                errors = errors + 1;
                if (errors <= 10) $display("MISMATCH word %0d: got %h, expected %h", a, got, model[a]);
            end
        end
    endtask

    parameter integer WAIT = 5;          // clocks allowed for one SRAM access

    initial begin
        for (i = 0; i < 32; i = i + 1) model[i] = 0;
        repeat (3) @(negedge clk); rst = 0;
        for (i = 0; i < 32; i = i + 1) mem_write(i[4:0], 32'h9E3779B9 * (i + 1));
        for (i = 0; i < 32; i = i + 1) mem_check(i[4:0]);
        stall = 1;
        for (i = 0; i < 2000; i = i + 1) begin
            word = $urandom(seed); value = $urandom(seed);
            if ($urandom(seed) % 2) mem_write(word, value); else mem_check(word);
        end
        $display("%0d reads checked, %0d mismatches", reads, errors);
        if (errors == 0) $display("PASS"); else $display("FAIL");
        $finish;
    end
    initial begin #5_000_000; $display("FAIL: timeout"); $finish; end
endmodule
