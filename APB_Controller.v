module APB_FSM_Controller( Hclk,Hresetn,valid,Haddr1,Haddr2,Hwdata1,Hwdata2,Prdata,Hwrite,Haddr,Hwdata,Hwritereg,tempselx, 
			   Pwrite,Penable,Pselx,Paddr,Pwdata,Hreadyout);

input Hclk,Hresetn,valid,Hwrite,Hwritereg;
input [31:0] Hwdata,Haddr,Haddr1,Haddr2,Hwdata1,Hwdata2,Prdata;
input [2:0] tempselx;
output reg Pwrite,Penable,Hreadyout;  
output reg [2:0] Pselx;
output reg [31:0] Paddr,Pwdata;

parameter ST_IDLE                   = 3'b000, 
          ST_FIRST_WRITE_SETUP      = 3'b001, 
          ST_READ_SETUP             = 3'b010, 
          ST_WRITE_ENABLE           = 3'b011,
          ST_PIPELINED_WRITE_ENABLE = 3'b100, 
          ST_READ_ENABLE            = 3'b101, 
          ST_WRITE_DONE             = 3'b110, 
          ST_PIPELINED_WRITE_SETUP  = 3'b111;

reg [2:0] PRESENT_STATE,NEXT_STATE;

always @(posedge Hclk) begin
  if (~Hresetn) PRESENT_STATE<=ST_IDLE;
  else PRESENT_STATE<=NEXT_STATE;
end

always @(PRESENT_STATE,valid,Hwrite,Hwritereg) begin
  case (PRESENT_STATE)
	ST_IDLE:                   if (~valid) NEXT_STATE=ST_IDLE; else if (valid && Hwrite) NEXT_STATE=ST_FIRST_WRITE_SETUP; else NEXT_STATE=ST_READ_SETUP;
	ST_FIRST_WRITE_SETUP:      if (~valid) NEXT_STATE=ST_WRITE_ENABLE; else NEXT_STATE=ST_PIPELINED_WRITE_ENABLE;
	ST_READ_SETUP:             NEXT_STATE=ST_READ_ENABLE;
	ST_WRITE_ENABLE:           if (~valid) NEXT_STATE=ST_WRITE_DONE; else NEXT_STATE=ST_PIPELINED_WRITE_SETUP;
	ST_PIPELINED_WRITE_ENABLE: NEXT_STATE=ST_PIPELINED_WRITE_SETUP;
	ST_READ_ENABLE:            if (~valid) NEXT_STATE=ST_IDLE; else if (valid && Hwrite) NEXT_STATE=ST_FIRST_WRITE_SETUP; else NEXT_STATE=ST_READ_SETUP;
	ST_WRITE_DONE:             if (~valid) NEXT_STATE=ST_IDLE; else if (valid && Hwrite) NEXT_STATE=ST_FIRST_WRITE_SETUP; else NEXT_STATE=ST_READ_SETUP;
	ST_PIPELINED_WRITE_SETUP:  if (~valid && Hwritereg) NEXT_STATE=ST_WRITE_ENABLE; else if (valid && Hwritereg) NEXT_STATE=ST_PIPELINED_WRITE_ENABLE; else NEXT_STATE=ST_READ_SETUP;
	default:                   NEXT_STATE=ST_IDLE;
  endcase
end

reg Penable_temp,Hreadyout_temp,Pwrite_temp;
reg [2:0] Pselx_temp;
reg [31:0] Paddr_temp, Pwdata_temp;

always @(*) begin
  // LATCH-KILLER DEFAULTS
  Paddr_temp     = Paddr;
  Pwdata_temp    = Pwdata;
  Pwrite_temp    = Pwrite;
  Pselx_temp     = Pselx;
  Penable_temp   = Penable;
  Hreadyout_temp = Hreadyout;

  case(PRESENT_STATE)
	ST_IDLE: begin
		if (valid && ~Hwrite) begin Paddr_temp=Haddr; Pwrite_temp=Hwrite; Pselx_temp=tempselx; Penable_temp=0; Hreadyout_temp=0; end
		else if (valid && Hwrite) begin Pselx_temp=0; Penable_temp=0; Hreadyout_temp=1; end
		else begin Pselx_temp=0; Penable_temp=0; Hreadyout_temp=1; end
	end   
	ST_FIRST_WRITE_SETUP:begin
		Paddr_temp=Haddr1; Pwdata_temp=Hwdata; Pwrite_temp=1; Pselx_temp=tempselx; Penable_temp=0; Hreadyout_temp=0;
	end  
	ST_READ_SETUP: begin
		Penable_temp=1; Hreadyout_temp=1;
	end
	ST_WRITE_ENABLE:begin
		Penable_temp=1; Hreadyout_temp=1;
	end
	ST_PIPELINED_WRITE_ENABLE:begin 
        Penable_temp=1; Hreadyout_temp=1; 
    end
	ST_READ_ENABLE:begin
		if (valid && ~Hwrite) begin Paddr_temp=Haddr; Pwrite_temp=Hwrite; Pselx_temp=tempselx; Penable_temp=0; Hreadyout_temp=0; end
		else if (valid && Hwrite) begin Pselx_temp=0; Penable_temp=0; Hreadyout_temp=1; end
		else begin Pselx_temp=0; Penable_temp=0; Hreadyout_temp=1; end
	end
	ST_PIPELINED_WRITE_SETUP:begin
		// FIXED TO Haddr1
		Paddr_temp=Haddr1; Pwrite_temp=Hwritereg; Pselx_temp=tempselx; Pwdata_temp=Hwdata; Penable_temp=0; Hreadyout_temp=0;
	end
	ST_WRITE_DONE: begin
		if (valid && ~Hwrite) begin Paddr_temp=Haddr; Pwrite_temp=Hwrite; Pselx_temp=tempselx; Penable_temp=0; Hreadyout_temp=0; end
		else if (valid && Hwrite) begin Pselx_temp=0; Penable_temp=0; Hreadyout_temp=1; end
		else begin Pselx_temp=0; Penable_temp=0; Hreadyout_temp=1; end
	end
  endcase
end

always @(posedge Hclk) begin
  if (~Hresetn) begin
    Paddr<=0; Pwrite<=0; Pselx<=0; Pwdata<=0; Penable<=0; Hreadyout<=0;
  end else begin
    Paddr<=Paddr_temp; Pwrite<=Pwrite_temp; Pselx<=Pselx_temp; Pwdata<=Pwdata_temp; Penable<=Penable_temp; Hreadyout<=Hreadyout_temp;
  end
end
endmodule
