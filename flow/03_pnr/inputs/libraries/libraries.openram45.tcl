# These are the technology definitions for the OpenRAM (FreePDK45) SRAM macros
#
# Generate the macros first (see mem_gen/openram/README):
#     mem_gen/openram/run_openram.sh <config>
# Each macro lands in mem_gen/openram/<name>/ with:
#     <name>.lef  <name>.gds  <name>.sp  <name>.v
#     <name>_TT_1p1V_25C.lib  <name>_SS_0p95V_125C.lib  <name>_FF_1p25V_0C.lib
#
# List every OpenRAM macro used by the design here:
set tech(SRAM_NAMES) [list "sram_32x4096_1rw_wm8"]

set paths(SRAM_ROOT) "$design(project_root)/mem_gen/openram"
foreach name $tech(SRAM_NAMES) {
    set path_name "$paths(SRAM_ROOT)/${name}"
    lappend tech_files(ALL_LEFS)     "${path_name}/${name}.lef"
    lappend tech_files(ALL_WC_LIBS)  "${path_name}/${name}_SS_0p95V_125C.lib"
    lappend tech_files(ALL_TC_LIBS)  "${path_name}/${name}_TT_1p1V_25C.lib"
    lappend tech_files(ALL_BC_LIBS)  "${path_name}/${name}_FF_1p25V_0C.lib"
    lappend tech(ALL_GDS)            "${path_name}/${name}.gds"
    lappend tech_files(ALL_CDL)      "${path_name}/${name}.sp"
    lappend tech_files(ALL_BEHAVIORAL_MODELS) "${path_name}/${name}.v"
}

# Get rid of annoying messages due to loading these memory cuts
lappend tech(LIB_SUPPRESS_MESSAGES_GENUS) {*}""
lappend tech(LEF_SUPPRESS_MESSAGES_GENUS) {*}""

# OpenRAM Power Pin names (single supply - core and periphery share vdd)
set tech(SRAM_VDDCORE_PIN)      "vdd"
set tech(SRAM_VDDPERIPHERY_PIN) "vdd"
set tech(SRAM_GND_PIN)          "gnd"

set var_list {}
set dic_list {tech path tech_files}
