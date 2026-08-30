`timescale 1ns / 1ps

module tb_APB_FSM_Controller;

    // Inputs
    reg Hclk;
    reg Hresetn;
    reg valid;
    reg [31:0] Haddr1;
    reg [31:0] Haddr2;
    reg [31:0] Hwdata1;
    reg [31:0] Hwdata2;
    reg [31:0] Prdata;
    reg Hwrite;
    reg [31:0] Haddr;
    reg [31:0] Hwdata;
    reg Hwritereg;
    reg [2:0] tempselx;

    // Outputs
    wire Pwrite;
    wire Penable;
    wire [2:0] Pselx;
    wire [31:0] Paddr;
    wire [31:0] Pwdata;
    wire Hreadyout;

    // Instantiate the Unit Under Test (UUT)
    APB_FSM_Controller uut (
        .Hclk(Hclk), .Hresetn(Hresetn), .valid(valid), .Haddr1(Haddr1),
        .Haddr2(Haddr2), .Hwdata1(Hwdata1), .Hwdata2(Hwdata2), .Prdata(Prdata),
        .Hwrite(Hwrite), .Haddr(Haddr), .Hwdata(Hwdata), .Hwritereg(Hwritereg),
        .tempselx(tempselx), .Pwrite(Pwrite), .Penable(Penable),
        .Pselx(Pselx), .Paddr(Paddr), .Pwdata(Pwdata), .Hreadyout(Hreadyout)
    );

    always #5 Hclk = ~Hclk;

    initial begin
        // Initialize Inputs
        Hclk = 0; Hresetn = 0; valid = 0; Haddr1 = 0; Haddr2 = 0;
        Hwdata1 = 0; Hwdata2 = 0; Prdata = 0; Hwrite = 0; Haddr = 0;
        Hwdata = 0; Hwritereg = 0; tempselx = 0;

        // Apply Reset
        #15 Hresetn = 1;

        // Simulate Single Read FSM Flow
        @(posedge Hclk); #1;
        valid = 1; Hwrite = 0; Haddr = 32'h8000_0000; tempselx = 3'b001; 
        
        @(posedge Hclk); #1;
        valid = 0; // Transition to ST_READ_ENABLE
        
        @(posedge Hclk); #1;
        // Should return to IDLE

        // Simulate Single Write FSM Flow
        #10;
        @(posedge Hclk); #1;
        valid = 1; Hwrite = 1; Haddr = 32'h8400_0000; tempselx = 3'b010;
        
        @(posedge Hclk); #1;
        valid = 0; Haddr1 = 32'h8400_0000; Hwdata = 32'h12345678; // Enter ST_FIRST_WRITE_SETUP
        
        @(posedge Hclk); #1;
        // Enter ST_WRITE_ENABLE
        
        #30;
        $display("APB FSM Controller Testing Complete.");
        $finish;
    end
endmodule
