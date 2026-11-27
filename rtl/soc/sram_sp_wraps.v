// -----------------------------------------------------------------------------------------------------------
// Title       : Instruction and data memory wrappers of lp_riscv
// Filename    : sram_sp_wraps.v
// -----------------------------------------------------------------------------------------------------------
// Description : Each wrapper holds one 16384x32 (64KB) bank -> 128KB in total (8 OpenRAM macros).
//               Memory map (apps/ref/link.common.ld):
//                 iccm_ram_0 : 0x0000_0000 - 0x0000_FFFF  instructions (64KB)
//                 dccm_ram_0 : 0x0010_0000 - 0x0010_BFFF  data (48KB)
//                              0x0010_C000 - 0x0010_FFFF  stack (16KB)
//               Only A[15:2] is decoded: any address aliases into the bank (no bank select).
//               is_addr_sel_0 / ds_addr_sel_0 are kept in the port list for lp_riscv.v but are unused.
//               Bank module:
//                 RTL simulation (+define+RTL) : sram_sp_16384x32_m16_be_wrap (behavioral, the testbench
//                                                preloads <inst>.ram.mem directly)
//                 Synthesis                    : sram_sp_16384x32_openram (4 OpenRAM macros)
//               The instance names iccm_ram_0/1 and dccm_ram_0/1 are used by the testbench.
// -----------------------------------------------------------------------------------------------------------

`ifdef RTL
 `define SRAM_SP_16384X32 sram_sp_16384x32_m16_be_wrap
`else
 `define SRAM_SP_16384X32 sram_sp_16384x32_openram
`endif

module sram_sp_instr_wrap #(
   parameter INSTR_RDATA_WIDTH = 32
) (
   input                          clk,
   input                          instr_req_i,
   input  [31:0]                  instr_addr_i,     // core fetch address (instr_addr_muxed is used instead)
   input                          iram_prog_wr,     // program the instruction memory from the IOs
   input  [31:0]                  instr_addr_muxed, // iram_prog_wr ? iram_prog_addr : instr_addr_i
   input  [31:0]                  iram_prog_data,
   input                          is_addr_sel_0,    // unused (single bank)
   output [INSTR_RDATA_WIDTH-1:0] instr_rdata_o
);

   wire access = instr_req_i | iram_prog_wr;

   `SRAM_SP_16384X32 iccm_ram_0 (
      .Q    (instr_rdata_o),
      .CLK  (clk),
      .CEN  (~access),
      .BEN  (4'b0000),            // full word writes only
      .GWEN (~iram_prog_wr),
      .A    (instr_addr_muxed[15:2]),
      .D    (iram_prog_data)
   );

endmodule


module sram_sp_data_wrap (
   input         clk,
   input         data_req_i,
   input  [31:0] data_addr_i,
   input         data_we_i,
   input  [3:0]  data_be_i,
   input  [31:0] data_wdata_i,
   input  [1:0]  ds_addr_sel_0,  // unused (single bank)
   output [31:0] data_rdata_o
);

   `SRAM_SP_16384X32 dccm_ram_0 (
      .Q    (data_rdata_o),
      .CLK  (clk),
      .CEN  (~data_req_i),
      .BEN  (~data_be_i),
      .GWEN (~(data_req_i & data_we_i)),
      .A    (data_addr_i[15:2]),
      .D    (data_wdata_i)
   );

endmodule
