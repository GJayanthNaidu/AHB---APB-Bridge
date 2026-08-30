`timescale 1ns / 1ps

module tb_AHB_slave_interface;

    // Inputs
    reg Hclk;
    reg Hresetn;
    reg Hwrite;
    reg Hreadyin;
    reg [1:0] Htrans;
    reg [31:0] Haddr;
    reg [31:0] Hwdata;
    reg [31:0] Prdata;

    // Outputs
    wire valid;
    wire [31:0] Haddr1;
    wire [31:0] Haddr2;
    wire [31:0] Hwdata1;
    wire [31:0] Hwdata2;
    wire [31:0] Hrdata;
    wire Hwritereg;
    wire [2:0] tempselx;
    wire [1:0] Hresp;

    // Instantiate the Unit Under Test (UUT)
    AHB_slave_interface uut (
        .Hclk(Hclk), .Hresetn(Hresetn), .Hwrite(Hwrite), .Hreadyin(Hreadyin),
        .Htrans(Htrans), .Haddr(Haddr), .Hwdata(Hwdata), .Prdata(Prdata),
        .valid(valid), .Haddr1(Haddr1), .Haddr2(Haddr2), .Hwdata1(Hwdata1),
        .Hwdata2(Hwdata2), .Hrdata(Hrdata), .Hwritereg(Hwritereg),
        .tempselx(tempselx), .Hresp(Hresp)
    );

    // Clock generation
    always #5 Hclk = ~Hclk;

    initial begin
        // Initialize Inputs
        Hclk = 0; Hresetn = 0; Hwrite = 0; Hreadyin = 0;
        Htrans = 0; Haddr = 0; Hwdata = 0; Prdata = 0;

        // Apply Reset
        #15 Hresetn = 1;
        
        // Test 1: Valid Address Range (0x8000_0000) & Pipeline Check
        @(posedge Hclk); #1;
        Hreadyin = 1; Haddr = 32'h8000_0010; Hwrite = 1; Htrans = 2'b10; // NONSEQ
        
        @(posedge Hclk); #1;
        Hwdata = 32'hAAAA_BBBB; Haddr = 32'h8400_0020; // Check next pipeline stage
        
        @(posedge Hclk); #1;
        Hwdata = 32'hCCCC_DDDD; Htrans = 2'b00; // IDLE
        
        // Test 2: Invalid Address Range (Should assert valid = 0)
        @(posedge Hclk); #1;
        Haddr = 32'h9000_0000; Htrans = 2'b10;
        
        #30;
        $display("AHB Slave Interface Testing Complete.");
        $finish;
    end
endmodule
