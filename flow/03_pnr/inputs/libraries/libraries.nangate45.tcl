# Library setting for the NanGate 45nm Open Cell Library (FreePDK45)
#    Single Vt library - all files are in the ADK root ($paths(SC_ROOT))
#    Corners:  stdcells-bc.lib  fast    1.25V   0C
#              stdcells.lib     typical 1.10V  25C
#              stdcells-wc.lib  slow    0.95V 125C

# Libs
set paths(STANDARD_CELLS_RVT)	$paths(SC_ROOT)
lappend paths(LIB_paths) "$paths(STANDARD_CELLS_RVT)/"

# General
set tech(LIBRARY_HAS_ENDCAPS) "NO"
set tech(STANDARD_CELL_SITE) FreePDK45_38x28_10R_NP_162NW_34O
set tech(STANDARD_CELL_VDD) VDD
set tech(STANDARD_CELL_GND) VSS

# LEFS
#   The technology LEF (rtk-tech.lef) is added in libraries.freepdk45.tcl
set tech_files(STANDARD_CELLS_RVT_LEF) $paths(STANDARD_CELLS_RVT)/stdcells.lef
    lappend tech_files(ALL_LEFS) $tech_files(STANDARD_CELLS_RVT_LEF)
# Get rid of annoying messages due to loading standard cell library LEFs
lappend tech(LEF_SUPPRESS_MESSAGES_GENUS) {*}""
lappend tech(LEF_SUPPRESS_MESSAGES_INNOVUS) {*}""

# Temperatures for Corners (must match the .lib operating conditions)
set tech(TEMPERATURE_BC) 0
set tech(TEMPERATURE_TC) 25
set tech(TEMPERATURE_WC) 125

# Libs
set tech_files(STANDARD_CELLS_RVT_BC_LIB) $paths(STANDARD_CELLS_RVT)/stdcells-bc.lib
    lappend tech_files(ALL_BC_LIBS) $tech_files(STANDARD_CELLS_RVT_BC_LIB) ; # list of all libs for init_design
set tech_files(STANDARD_CELLS_RVT_WC_LIB) $paths(STANDARD_CELLS_RVT)/stdcells-wc.lib
    lappend tech_files(ALL_WC_LIBS) $tech_files(STANDARD_CELLS_RVT_WC_LIB) ; # list of all libs for init_design
set tech_files(STANDARD_CELLS_RVT_TC_LIB) $paths(STANDARD_CELLS_RVT)/stdcells.lib
    lappend tech_files(ALL_TC_LIBS) $tech_files(STANDARD_CELLS_RVT_TC_LIB) ; # list of all libs for init_design
# Get rid of annoying messages due to loading standard cell library LIBs
lappend tech(LIB_SUPPRESS_MESSAGES_GENUS) {*}""
lappend tech(LIB_SUPPRESS_MESSAGES_INNOVUS) {*}""

# Verilog
set tech_files(STANDARD_CELLS_RVT_VERILOG) $paths(STANDARD_CELLS_RVT)/stdcells.v
    lappend tech_files(ALL_BEHAVIORAL_MODELS) $tech_files(STANDARD_CELLS_RVT_VERILOG)

# GDS / CDL (for stream out merge and LVS)
set tech_files(STANDARD_CELLS_RVT_GDS) $paths(STANDARD_CELLS_RVT)/stdcells.gds
    lappend tech(ALL_GDS) $tech_files(STANDARD_CELLS_RVT_GDS)
set tech_files(STANDARD_CELLS_RVT_CDL) $paths(STANDARD_CELLS_RVT)/stdcells.cdl
    lappend tech_files(ALL_CDL) $tech_files(STANDARD_CELLS_RVT_CDL)

# For SDC
set tech(SDC_DRIVING_CELL) BUF_X4
set tech(CCOPT_DRIVING_PIN) BUF_X4/Z
set tech(SDC_LOAD_PIN) BUF_X4/A

# Physical Cells
set tech(WELLTAP) "WELLTAP_X1"; # Well tap cells
set tech(WELLTAP_RULE) 60.0 ; # Well tap spacing DRC (in microns) - ADK uses a 120um cell interval
set tech(TIEHI) "LOGIC1_X1"
set tech(TIELO) "LOGIC0_X1"
set tech(TIE_MAX_FANOUT) 20 ; # Maximum fanout for tie cells
set tech(TIE_MAX_DISTANCE) 20 ; # Maximum distance between tie cell and gate in microns
set tech(FILLERS) "FILLCELL_X32 FILLCELL_X16 FILLCELL_X8 FILLCELL_X4 FILLCELL_X2 FILLCELL_X1" ;  # Filler cells (widest to most narrow)
set tech(FILLTIE) "" ;  # Fill+Tap cells (widest to most narrow)
set tech(DECAP) "" ;  # Decap cells (widest to most narrow) - none in NanGate
set tech(DECAPTIE) "" ;  # Decap+Tap cells (widest to most narrow)
set tech(ANTENNA_DIODE) "ANTENNA_X1" ; # Antenna fix diode cells
set tech(ENDCAPS_right) "" ; # Endcap cells for right side of rows
set tech(ENDCAPS_left) "" ; # Endcap cells for left side of rows
                        # There may be many more of these for advanced processes
# Physical-only cells to exclude from the LVS netlist (no devices inside)
set tech(LVS_EXCLUDE_CELLS) "FILLCELL_X32 FILLCELL_X16 FILLCELL_X8 FILLCELL_X4 FILLCELL_X2 FILLCELL_X1 WELLTAP_X1"

# Clock Cells (Used during CTS/CCOpt)
set tech(CLOCK_BUFFERS) "CLKBUF_X3 CLKBUF_X2 CLKBUF_X1" ; # List of clock buffers to use during CCOpt
set tech(CLOCK_INVERTERS) "INV_X8 INV_X4 INV_X2 INV_X1" ; # List of clock inverters to use during CCOpt
set tech(CLOCK_GATES) "CLKGATETST_X8 CLKGATETST_X4 CLKGATETST_X2 CLKGATETST_X1" ; # List of integrated clock gate cells to use during CCOpt
set tech(CLOCK_LOGIC) "MUX2_X2 MUX2_X1" ; # List of clock logic cells to use during CCOpt
set tech(CLOCK_DELAYS) "BUF_X1" ; # List of clock delay cells to use during CCOpt and possibly hold fixing

# Technology specific settings:
# Check library documentation if you shouldn't set specific setting

#############################################
#       Print values to debug file
#############################################
set var_list {}
set dic_list {paths tech tech_files}
