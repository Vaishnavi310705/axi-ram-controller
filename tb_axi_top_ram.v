`timescale 1ns / 1ps

module tb_axi_top_ram;

parameter DATA_WIDTH = 32;
parameter ADDR_WIDTH = 4;

reg                     aclk;
reg                     arstn;
reg  [ADDR_WIDTH-1:0]   s_axi_awaddr;
reg                     s_axi_awvalid;
wire                    s_axi_awready;
reg  [DATA_WIDTH-1:0]   s_axi_wdata;
reg                     s_axi_wvalid;
wire                    s_axi_wready;
wire [1:0]              s_axi_bresp;
wire                    s_axi_bvalid;
reg                     s_axi_bready;
reg  [ADDR_WIDTH-1:0]   s_axi_araddr;
reg                     s_axi_arvalid;
wire                    s_axi_arready;
wire [DATA_WIDTH-1:0]   s_axi_rdata;
wire [1:0]              s_axi_rresp;
wire                    s_axi_rvalid;
reg                     s_axi_rready;

axi_top_ram dut (
    .aclk(aclk), .arstn(arstn),
    .s_axi_awaddr(s_axi_awaddr), .s_axi_awvalid(s_axi_awvalid), .s_axi_awready(s_axi_awready),
    .s_axi_wdata(s_axi_wdata), .s_axi_wvalid(s_axi_wvalid), .s_axi_wready(s_axi_wready),
    .s_axi_bresp(s_axi_bresp), .s_axi_bvalid(s_axi_bvalid), .s_axi_bready(s_axi_bready),
    .s_axi_araddr(s_axi_araddr), .s_axi_arvalid(s_axi_arvalid), .s_axi_arready(s_axi_arready),
    .s_axi_rdata(s_axi_rdata), .s_axi_rresp(s_axi_rresp), .s_axi_rvalid(s_axi_rvalid), .s_axi_rready(s_axi_rready)
);

always #5 aclk = ~aclk;

integer error = 0;

//============================================================
// VCD DUMP - WITH ABSOLUTE PATH
//============================================================
initial begin
    // Try different paths
    $dumpfile("waveform.vcd");
    $dumpvars(0, tb_axi_top_ram);
    
    // Also try writing to current directory
    $display("VCD Dump started. Looking for waveform.vcd");
end

//============================================================
// WRITE TASK
//============================================================
task write;
input [3:0] addr;
input [31:0] data;
begin
    @(posedge aclk); #1;
    s_axi_awaddr = addr;
    s_axi_awvalid = 1;
    wait(s_axi_awready);
    @(posedge aclk); #1;
    s_axi_awvalid = 0;
    
    @(posedge aclk); #1;
    s_axi_wdata = data;
    s_axi_wvalid = 1;
    wait(s_axi_wready);
    @(posedge aclk); #1;
    s_axi_wvalid = 0;
    
    s_axi_bready = 1;
    wait(s_axi_bvalid);
    @(posedge aclk); #1;
    s_axi_bready = 0;
    
    if(s_axi_bresp != 0) error = error + 1;
    $display("  WRITE addr=%0d data=%h %s", addr, data, (s_axi_bresp==0) ? "PASS" : "FAIL");
end
endtask

//============================================================
// READ TASK
//============================================================
task read;
input [3:0] addr;
input [31:0] expected;
begin
    @(posedge aclk); #1;
    s_axi_araddr = addr;
    s_axi_arvalid = 1;
    wait(s_axi_arready);
    @(posedge aclk); #1;
    s_axi_arvalid = 0;
    
    @(posedge aclk); #1;
    s_axi_rready = 1;
    wait(s_axi_rvalid);
    @(posedge aclk); #1;
    
    $display("  READ  addr=%0d expected=%h got=%h", addr, expected, s_axi_rdata);
    if(s_axi_rdata != expected) begin
        $display("  ERROR: Data mismatch!");
        error = error + 1;
    end else begin
        $display("  READ addr=%0d PASS", addr);
    end
    s_axi_rready = 0;
end
endtask

//============================================================
// MAIN TEST
//============================================================
initial begin
    $display("\n========= AXI RAM TEST =========\n");
    
    aclk = 0;
    arstn = 0;
    s_axi_awaddr = 0;
    s_axi_awvalid = 0;
    s_axi_wdata = 0;
    s_axi_wvalid = 0;
    s_axi_bready = 0;
    s_axi_araddr = 0;
    s_axi_arvalid = 0;
    s_axi_rready = 0;
    
    #50;
    arstn = 1;
    $display("[%0t] Reset Released", $time);
    
    repeat(5) @(posedge aclk);
    $display("[%0t] DUT Stabilized, starting tests\n", $time);
    
    // Test 1
    $display("--- TEST 1: Write/Read addr=3 ---");
    write(4'd3, 32'hAABBCCDD);
    #20;
    read(4'd3, 32'hAABBCCDD);
    #30;
    
    // Test 2
    $display("\n--- TEST 2: Write/Read addr=7 ---");
    write(4'd7, 32'h12345678);
    #20;
    read(4'd7, 32'h12345678);
    #30;
    
    // Test 3
    $display("\n--- TEST 3: Write/Read addr=0 ---");
    write(4'd0, 32'hDEADBEEF);
    #20;
    read(4'd0, 32'hDEADBEEF);
    #30;
    
    // Test 4
    $display("\n--- TEST 4: Multiple writes ---");
    write(4'd5, 32'h11112222);
    #20;
    write(4'd10, 32'h33334444);
    #20;
    read(4'd5, 32'h11112222);
    #20;
    read(4'd10, 32'h33334444);
    #30;
    
    // Test 5
    $display("\n--- TEST 5: Uninitialized read ---");
    read(4'd15, 32'h00000000);
    
    #50;
    
    $display("\n========================================");
    if(error == 0) begin
        $display("ALL TESTS PASSED!");
    end else begin
        $display("TESTS FAILED! ERROR COUNT = %0d", error);
    end
    $display("========================================");
    
    #20;
    $display("[%0t] Simulation Complete.", $time);
    $finish;
end

endmodule