// -----------------------------------------------------------------------------------------------------------
// Title       : 16384x32 (64KB) single port SRAM bank built from OpenRAM macros (FreePDK45)
// Filename    : sram_sp_16384x32_openram.v
// -----------------------------------------------------------------------------------------------------------
// Description : OpenRAM can compile at most 4096 words per macro, so one 64KB bank is made of four
//               sram_32x4096_1rw_wm8 macros (mem_gen/openram). A[13:12] selects the macro.
//               Same port list/polarity as sram_sp_16384x32_m16_be_wrap (behavioral RTL model):
//               CEN, BEN and GWEN are active low.
//               OpenRAM timing: inputs are captured on the rising edge of clk0, the access is done
//               on the falling edge and dout0 is valid before the next rising edge (1 cycle latency).
//               Synthesis/PnR only - the RTL testbench uses sram_sp_16384x32_m16_be_wrap.
// -----------------------------------------------------------------------------------------------------------

module sram_sp_16384x32_openram (
  output [31:0] Q,  // Read Data
  input  CLK,       // Clock
  input  CEN,       // Chip Enable NOT
  input  [3:0] BEN, // Byte Enable NOT
  input  GWEN,      // Global Write Enable NOT
  input [13:0] A,   // Address
  input [31:0] D    // Write Data
 ) ;

   wire [1:0]  sel = A[13:12];
   reg  [1:0]  sel_q;
   wire [31:0] dout_0, dout_1, dout_2, dout_3;

   // Remember which macro was read, to select its output in the next cycle
   always @(posedge CLK)
     if (!CEN) sel_q <= sel;

   sram_32x4096_1rw_wm8 u_sram_0 (.clk0(CLK), .csb0(CEN | (sel != 2'd0)), .web0(GWEN), .wmask0(~BEN),
                                  .addr0(A[11:0]), .din0(D), .dout0(dout_0));
   sram_32x4096_1rw_wm8 u_sram_1 (.clk0(CLK), .csb0(CEN | (sel != 2'd1)), .web0(GWEN), .wmask0(~BEN),
                                  .addr0(A[11:0]), .din0(D), .dout0(dout_1));
   sram_32x4096_1rw_wm8 u_sram_2 (.clk0(CLK), .csb0(CEN | (sel != 2'd2)), .web0(GWEN), .wmask0(~BEN),
                                  .addr0(A[11:0]), .din0(D), .dout0(dout_2));
   sram_32x4096_1rw_wm8 u_sram_3 (.clk0(CLK), .csb0(CEN | (sel != 2'd3)), .web0(GWEN), .wmask0(~BEN),
                                  .addr0(A[11:0]), .din0(D), .dout0(dout_3));

   assign Q = (sel_q == 2'd0) ? dout_0 :
              (sel_q == 2'd1) ? dout_1 :
              (sel_q == 2'd2) ? dout_2 : dout_3;

endmodule
