`timescale 1ns / 1ps

module tb_Bridge_Top_Comprehensive;

    // Inputs
    reg Hclk;
    reg Hresetn;
    reg Hwrite;
    reg Hreadyin;
    reg [31:0] Hwdata;
    reg [31:0] Haddr;
    reg [1:0] Htrans;
    reg [31:0] Prdata;

    // Outputs
    wire Penable;
    wire Pwrite;
    wire Hreadyout;
    wire [1:0] Hresp;
    wire [2:0] Pselx;
    wire [31:0] Paddr;
    wire [31:0] Pwdata;
    wire [31:0] Hrdata;

    // Instantiate DUT
    Bridge_Top DUT (
        .Hclk(Hclk), .Hresetn(Hresetn), .Hwrite(Hwrite), .Hreadyin(Hreadyin),
        .Hwdata(Hwdata), .Haddr(Haddr), .Htrans(Htrans), .Prdata(Prdata),
        .Penable(Penable), .Pwrite(Pwrite), .Pselx(Pselx), .Paddr(Paddr),
        .Pwdata(Pwdata), .Hreadyout(Hreadyout), .Hresp(Hresp), .Hrdata(Hrdata)
    );

    always #5 Hclk = ~Hclk;

    // Mock Peripheral Memory Map Response
    always @(*) begin
        if (Pselx != 3'b000 && !Pwrite) begin
            Prdata = Paddr + 32'h1111_0000; // Fake read data based on address
        end else begin
            Prdata = 32'h0;
        end
    end

    // ==========================================
    // VERIFICATION TASKS
    // ==========================================

    task single_write(input [31:0] addr, input [31:0] data);
    begin
        @(posedge Hclk); #1;
        Haddr = addr; Hwrite = 1'b1; Htrans = 2'b10; Hreadyin = 1'b1;
        
        @(posedge Hclk); #1;
        Hwdata = data; Htrans = 2'b00; 
        
        wait(Hreadyout == 1'b1);
        @(posedge Hclk); #1;
    end
    endtask

    task single_read(input [31:0] addr);
    begin
        @(posedge Hclk); #1;
        Haddr = addr; Hwrite = 1'b0; Htrans = 2'b10; Hreadyin = 1'b1;
        
        @(posedge Hclk); #1;
        Htrans = 2'b00; 
        
        wait(Hreadyout == 1'b1);
        @(posedge Hclk); #1;
    end
    endtask

    task back_to_back_write_read(input [31:0] waddr, input [31:0] wdata, input [31:0] raddr);
    begin
        // Write Address Phase
        @(posedge Hclk); #1;
        Haddr = waddr; Hwrite = 1'b1; Htrans = 2'b10; Hreadyin = 1'b1;

        // Write Data Phase & Read Address Phase
        @(posedge Hclk); #1;
        Hwdata = wdata; Haddr = raddr; Hwrite = 1'b0; Htrans = 2'b10;

        // Read Data Phase
        @(posedge Hclk); #1;
        Htrans = 2'b00; 
        
        wait(Hreadyout == 1'b1);
        @(posedge Hclk); #1;
    end
    endtask

    task burst_write_4(input [31:0] start_addr, input [31:0] d0, input [31:0] d1, input [31:0] d2, input [31:0] d3);
    begin
        @(posedge Hclk); #1;
        Haddr = start_addr; Hwrite = 1'b1; Htrans = 2'b10; 
        
        @(posedge Hclk); #1;
        Haddr = start_addr + 4; Htrans = 2'b11; Hwdata = d0;

        @(posedge Hclk); #1;
        Haddr = start_addr + 8; Htrans = 2'b11; Hwdata = d1;

        @(posedge Hclk); #1;
        Haddr = start_addr + 12; Htrans = 2'b11; Hwdata = d2;

        @(posedge Hclk); #1;
        Htrans = 2'b00; Hwdata = d3;

        wait(Hreadyout == 1'b1);
        @(posedge Hclk); #1;
    end
    endtask

    task burst_read_4(input [31:0] start_addr);
    begin
        @(posedge Hclk); #1;
        Haddr = start_addr; Hwrite = 1'b0; Htrans = 2'b10; 
        
        @(posedge Hclk); #1;
        Haddr = start_addr + 4; Htrans = 2'b11;

        @(posedge Hclk); #1;
        Haddr = start_addr + 8; Htrans = 2'b11;

        @(posedge Hclk); #1;
        Haddr = start_addr + 12; Htrans = 2'b11;

        @(posedge Hclk); #1;
        Htrans = 2'b00;

        wait(Hreadyout == 1'b1);
        @(posedge Hclk); #1;
    end
    endtask

    // ==========================================
    // MAIN TEST STIMULUS
    // ==========================================
    initial begin
        Hclk = 0; Hresetn = 0; Hwrite = 0; Hreadyin = 0;
        Hwdata = 0; Haddr = 0; Htrans = 0;

        // Apply Reset
        #20 Hresetn = 1; Hreadyin = 1;
        #10;

        $display("Starting Tasks...");

        // 1. Single Write
        single_write(32'h8000_0010, 32'hDEAD_BEEF);
        
        // 2. Single Read
        single_read(32'h8400_0020);
        
        // 3. Back-to-Back Write and Read
        back_to_back_write_read(32'h8800_0004, 32'hCAFE_BABE, 32'h8800_0008);
        
        // 4. Burst Write
        burst_write_4(32'h8000_0100, 32'h1111_1111, 32'h2222_2222, 32'h3333_3333, 32'h4444_4444);
        
        // 5. Burst Read
        burst_read_4(32'h8400_0200);
        
        #50;
        $display("All test tasks completed successfully.");
        $finish;
    end

endmodule
