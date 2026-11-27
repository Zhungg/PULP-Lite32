// ioring.v
//
// Pad ring wrapper for the full-chip flow in FreePDK45. The process has no I/O pad library,
// so every pad is one of the placeholder cells in libraries/fakepad45:
//   FKPAD_IN      PAD -> C   input pad
//   FKPAD_OUT     C -> PAD   output pad
//   FKPAD_VDD / FKPAD_GND / FKPAD_VDDIO   supply pads, no signal pins
//   FKPAD_CORNER  ring corner
// The supply pins of the pad cells are tied by connect_global_net in the Innovus script.
// Pad instance names (i_<signal>) are referenced by the I/O placement file and by the
// global net connection commands, so they must not be renamed.

module ioring (
    PAD_CLOCK_EN,
    PAD_TEST_EN,
    PAD_IRAM_PROG_BYTE_0,
    PAD_IRAM_PROG_BYTE_1,
    PAD_IRAM_PROG_BYTE_2,
    PAD_IRAM_PROG_BYTE_3,
    PAD_IRAM_PROG_BYTE_4,
    PAD_IRAM_PROG_BYTE_5,
    PAD_IRAM_PROG_BYTE_6,
    PAD_IRAM_PROG_BYTE_7,
    PAD_FETCH_EN,
    PAD_IRAM_PROG_BYTE_IDX_0,
    PAD_IRAM_PROG_BYTE_IDX_1,
    PAD_IRAM_PROG_DATA_BYTE,
    PAD_CLK,
    PAD_RST_N,
    PAD_DONE_FLAG,
    PAD_IO_PLACEHOLD_30,
    PAD_IO_PLACEHOLD_31,
    PAD_IO_PLACEHOLD_32,
    PAD_EXT_PERF_COUNTERS_5,
    PAD_EXT_PERF_COUNTERS_6,
    PAD_EXT_PERF_COUNTERS_0,
    PAD_EXT_PERF_COUNTERS_1,
    PAD_EXT_PERF_COUNTERS_2,
    PAD_EXT_PERF_COUNTERS_3,
    PAD_EXT_PERF_COUNTERS_4,
    PAD_EXT_PERF_COUNTERS_7,
    PAD_EXT_PERF_COUNTERS_8,
    PAD_EXT_PERF_COUNTERS_9,
    PAD_IO_PLACEHOLD_49,
    PAD_IO_PLACEHOLD_50,
    PAD_EXT_PERF_COUNTERS_10,
    PAD_EXT_PERF_COUNTERS_11,
    PAD_EXT_PERF_COUNTERS_12,
    PAD_EXT_PERF_COUNTERS_13,
    PAD_EXT_PERF_COUNTERS_14,
    PAD_EXT_PERF_COUNTERS_15,
    PAD_IRAM_PROG_WR,
    PAD_IRAM_PROG_ADDR_BYTE,
    done_flag_from_core,
    clock_en_to_core,
    test_en_to_core,
    iram_prog_byte_to_core,
    fetch_en_to_core,
    iram_prog_byte_idx_to_core,
    iram_prog_data_byte_to_core,
    clk_to_core,
    rst_n_to_core,
    ext_perf_counters_to_core,
    iram_prog_wr_to_core,
    iram_prog_addr_byte_to_core
);

    // Towards the package
    input  PAD_CLOCK_EN;
    input  PAD_TEST_EN;
    input  PAD_IRAM_PROG_BYTE_0;
    input  PAD_IRAM_PROG_BYTE_1;
    input  PAD_IRAM_PROG_BYTE_2;
    input  PAD_IRAM_PROG_BYTE_3;
    input  PAD_IRAM_PROG_BYTE_4;
    input  PAD_IRAM_PROG_BYTE_5;
    input  PAD_IRAM_PROG_BYTE_6;
    input  PAD_IRAM_PROG_BYTE_7;
    input  PAD_FETCH_EN;
    input  PAD_IRAM_PROG_BYTE_IDX_0;
    input  PAD_IRAM_PROG_BYTE_IDX_1;
    input  PAD_IRAM_PROG_DATA_BYTE;
    input  PAD_CLK;
    input  PAD_RST_N;
    output PAD_DONE_FLAG;
    output PAD_IO_PLACEHOLD_30;
    output PAD_IO_PLACEHOLD_31;
    output PAD_IO_PLACEHOLD_32;
    input  PAD_EXT_PERF_COUNTERS_5;
    input  PAD_EXT_PERF_COUNTERS_6;
    input  PAD_EXT_PERF_COUNTERS_0;
    input  PAD_EXT_PERF_COUNTERS_1;
    input  PAD_EXT_PERF_COUNTERS_2;
    input  PAD_EXT_PERF_COUNTERS_3;
    input  PAD_EXT_PERF_COUNTERS_4;
    input  PAD_EXT_PERF_COUNTERS_7;
    input  PAD_EXT_PERF_COUNTERS_8;
    input  PAD_EXT_PERF_COUNTERS_9;
    output PAD_IO_PLACEHOLD_49;
    output PAD_IO_PLACEHOLD_50;
    input  PAD_EXT_PERF_COUNTERS_10;
    input  PAD_EXT_PERF_COUNTERS_11;
    input  PAD_EXT_PERF_COUNTERS_12;
    input  PAD_EXT_PERF_COUNTERS_13;
    input  PAD_EXT_PERF_COUNTERS_14;
    input  PAD_EXT_PERF_COUNTERS_15;
    input  PAD_IRAM_PROG_WR;
    input  PAD_IRAM_PROG_ADDR_BYTE;

    // Towards the logic core
    input  done_flag_from_core;
    output clock_en_to_core;
    output test_en_to_core;
    output [7:0] iram_prog_byte_to_core;
    output fetch_en_to_core;
    output [1:0] iram_prog_byte_idx_to_core;
    output iram_prog_data_byte_to_core;
    output clk_to_core;
    output rst_n_to_core;
    output [15:0] ext_perf_counters_to_core;
    output iram_prog_wr_to_core;
    output iram_prog_addr_byte_to_core;

    // Signal pads and supply pads, listed per side of the ring in placement order

    // side B
    FKPAD_IN  i_CLOCK_EN (.PAD(PAD_CLOCK_EN), .C(clock_en_to_core));  // pad 1
    FKPAD_IN  i_TEST_EN (.PAD(PAD_TEST_EN), .C(test_en_to_core));  // pad 2
    FKPAD_IN  i_IRAM_PROG_BYTE_0 (.PAD(PAD_IRAM_PROG_BYTE_0), .C(iram_prog_byte_to_core[0]));  // pad 6
    FKPAD_IN  i_IRAM_PROG_BYTE_1 (.PAD(PAD_IRAM_PROG_BYTE_1), .C(iram_prog_byte_to_core[1]));  // pad 7
    FKPAD_IN  i_IRAM_PROG_BYTE_2 (.PAD(PAD_IRAM_PROG_BYTE_2), .C(iram_prog_byte_to_core[2]));  // pad 8
    FKPAD_VDD i_VDDCORE_B ();
    FKPAD_GND i_GNDCORE_B ();
    FKPAD_VDDIO i_VDDIO_B ();
    FKPAD_IN  i_IRAM_PROG_BYTE_3 (.PAD(PAD_IRAM_PROG_BYTE_3), .C(iram_prog_byte_to_core[3]));  // pad 9
    FKPAD_IN  i_IRAM_PROG_BYTE_4 (.PAD(PAD_IRAM_PROG_BYTE_4), .C(iram_prog_byte_to_core[4]));  // pad 10
    FKPAD_IN  i_IRAM_PROG_BYTE_5 (.PAD(PAD_IRAM_PROG_BYTE_5), .C(iram_prog_byte_to_core[5]));  // pad 14
    FKPAD_IN  i_IRAM_PROG_BYTE_6 (.PAD(PAD_IRAM_PROG_BYTE_6), .C(iram_prog_byte_to_core[6]));  // pad 15
    FKPAD_IN  i_IRAM_PROG_BYTE_7 (.PAD(PAD_IRAM_PROG_BYTE_7), .C(iram_prog_byte_to_core[7]));  // pad 16

    // side R
    FKPAD_IN  i_FETCH_EN (.PAD(PAD_FETCH_EN), .C(fetch_en_to_core));  // pad 17
    FKPAD_IN  i_IRAM_PROG_BYTE_IDX_0 (.PAD(PAD_IRAM_PROG_BYTE_IDX_0), .C(iram_prog_byte_idx_to_core[0]));  // pad 18
    FKPAD_IN  i_IRAM_PROG_BYTE_IDX_1 (.PAD(PAD_IRAM_PROG_BYTE_IDX_1), .C(iram_prog_byte_idx_to_core[1]));  // pad 22
    FKPAD_IN  i_IRAM_PROG_DATA_BYTE (.PAD(PAD_IRAM_PROG_DATA_BYTE), .C(iram_prog_data_byte_to_core));  // pad 23
    FKPAD_IN  i_CLK (.PAD(PAD_CLK), .C(clk_to_core));  // pad 24
    FKPAD_VDD i_VDDCORE_R ();
    FKPAD_GND i_GNDCORE_R ();
    FKPAD_VDDIO i_VDDIO_R ();
    FKPAD_IN  i_RST_N (.PAD(PAD_RST_N), .C(rst_n_to_core));  // pad 25
    FKPAD_OUT i_DONE_FLAG (.C(done_flag_from_core), .PAD(PAD_DONE_FLAG));  // pad 26
    FKPAD_OUT i_IO_PLACEHOLD_30 (.C(1'b0), .PAD(PAD_IO_PLACEHOLD_30));  // pad 30
    FKPAD_OUT i_IO_PLACEHOLD_31 (.C(1'b0), .PAD(PAD_IO_PLACEHOLD_31));  // pad 31
    FKPAD_OUT i_IO_PLACEHOLD_32 (.C(1'b0), .PAD(PAD_IO_PLACEHOLD_32));  // pad 32

    // side T
    FKPAD_IN  i_EXT_PERF_COUNTERS_5 (.PAD(PAD_EXT_PERF_COUNTERS_5), .C(ext_perf_counters_to_core[5]));  // pad 33
    FKPAD_IN  i_EXT_PERF_COUNTERS_6 (.PAD(PAD_EXT_PERF_COUNTERS_6), .C(ext_perf_counters_to_core[6]));  // pad 34
    FKPAD_IN  i_EXT_PERF_COUNTERS_0 (.PAD(PAD_EXT_PERF_COUNTERS_0), .C(ext_perf_counters_to_core[0]));  // pad 38
    FKPAD_IN  i_EXT_PERF_COUNTERS_1 (.PAD(PAD_EXT_PERF_COUNTERS_1), .C(ext_perf_counters_to_core[1]));  // pad 39
    FKPAD_IN  i_EXT_PERF_COUNTERS_2 (.PAD(PAD_EXT_PERF_COUNTERS_2), .C(ext_perf_counters_to_core[2]));  // pad 40
    FKPAD_VDD i_VDDCORE_T ();
    FKPAD_GND i_GNDCORE_T ();
    FKPAD_VDDIO i_VDDIO_T ();
    FKPAD_IN  i_EXT_PERF_COUNTERS_3 (.PAD(PAD_EXT_PERF_COUNTERS_3), .C(ext_perf_counters_to_core[3]));  // pad 41
    FKPAD_IN  i_EXT_PERF_COUNTERS_4 (.PAD(PAD_EXT_PERF_COUNTERS_4), .C(ext_perf_counters_to_core[4]));  // pad 42
    FKPAD_IN  i_EXT_PERF_COUNTERS_7 (.PAD(PAD_EXT_PERF_COUNTERS_7), .C(ext_perf_counters_to_core[7]));  // pad 46
    FKPAD_IN  i_EXT_PERF_COUNTERS_8 (.PAD(PAD_EXT_PERF_COUNTERS_8), .C(ext_perf_counters_to_core[8]));  // pad 47
    FKPAD_IN  i_EXT_PERF_COUNTERS_9 (.PAD(PAD_EXT_PERF_COUNTERS_9), .C(ext_perf_counters_to_core[9]));  // pad 48

    // side L
    FKPAD_OUT i_IO_PLACEHOLD_49 (.C(1'b0), .PAD(PAD_IO_PLACEHOLD_49));  // pad 49
    FKPAD_OUT i_IO_PLACEHOLD_50 (.C(1'b0), .PAD(PAD_IO_PLACEHOLD_50));  // pad 50
    FKPAD_IN  i_EXT_PERF_COUNTERS_10 (.PAD(PAD_EXT_PERF_COUNTERS_10), .C(ext_perf_counters_to_core[10]));  // pad 54
    FKPAD_IN  i_EXT_PERF_COUNTERS_11 (.PAD(PAD_EXT_PERF_COUNTERS_11), .C(ext_perf_counters_to_core[11]));  // pad 55
    FKPAD_IN  i_EXT_PERF_COUNTERS_12 (.PAD(PAD_EXT_PERF_COUNTERS_12), .C(ext_perf_counters_to_core[12]));  // pad 56
    FKPAD_VDD i_VDDCORE_L ();
    FKPAD_GND i_GNDCORE_L ();
    FKPAD_VDDIO i_VDDIO_L ();
    FKPAD_IN  i_EXT_PERF_COUNTERS_13 (.PAD(PAD_EXT_PERF_COUNTERS_13), .C(ext_perf_counters_to_core[13]));  // pad 57
    FKPAD_IN  i_EXT_PERF_COUNTERS_14 (.PAD(PAD_EXT_PERF_COUNTERS_14), .C(ext_perf_counters_to_core[14]));  // pad 58
    FKPAD_IN  i_EXT_PERF_COUNTERS_15 (.PAD(PAD_EXT_PERF_COUNTERS_15), .C(ext_perf_counters_to_core[15]));  // pad 62
    FKPAD_IN  i_IRAM_PROG_WR (.PAD(PAD_IRAM_PROG_WR), .C(iram_prog_wr_to_core));  // pad 63
    FKPAD_IN  i_IRAM_PROG_ADDR_BYTE (.PAD(PAD_IRAM_PROG_ADDR_BYTE), .C(iram_prog_addr_byte_to_core));  // pad 64

    // Corners
    FKPAD_CORNER i_PCORNER_NE ();
    FKPAD_CORNER i_PCORNER_NW ();
    FKPAD_CORNER i_PCORNER_SW ();
    FKPAD_CORNER i_PCORNER_SE ();

endmodule
