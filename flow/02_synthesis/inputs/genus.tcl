# Reference extract of the tool commands used in the flow. Flow-control wrappers
# (stage gating, logging, checkpoint helpers) were removed, so this file documents the
# command sequence but is not meant to be run standalone.

####################################################
#     DEFINE THE NAME OF THE TOPLEVEL DESIGN       #
#       and variables specific to this run         #
####################################################
set design(TOPLEVEL) "lp_riscv_top"

# Variables
set runtype "synthesis"
set phys_synth_type "lef" ;  # "lef"    - only read lef and qrctech files
                             # "floorplan"    - read in a def of the floorplan

#############################################
#       Load basic settings
#############################################

# Load general procedures

set debug_file "debug.txt"

# Load the specific definitions for this project
source ../inputs/$design(TOPLEVEL).defines -quiet

# Load general settings
source ../scripts/settings.tcl -quiet

# Load the library paths and definitions for this technology
source ../libraries/libraries.$TECHNOLOGY.tcl -quiet
source ../libraries/libraries.$SC_TECHNOLOGY.tcl -quiet
source ../libraries/libraries.$SRAM_TECHNOLOGY.tcl -quiet
if {$design(FULLCHIP_OR_MACRO)=="FULLCHIP"} {
    source ../libraries/libraries.$IO_TECHNOLOGY.tcl -quiet
}

# The defines file lappends "" placeholders - drop empty IDs (suppress_messages {} fails with TUI-50)
set design(DESIGN_SUPPRESS_MESSAGES_GENUS) [lsearch -all -inline -not -exact $design(DESIGN_SUPPRESS_MESSAGES_GENUS) {}]
if {[llength $design(DESIGN_SUPPRESS_MESSAGES_GENUS)]} {suppress_messages $design(DESIGN_SUPPRESS_MESSAGES_GENUS)}

#############################################
#       Print values to debug file
#############################################
set var_list {runtype phys_synth_type}
set dic_list {paths tech tech_files design}

###########################
#      Read MMMC          # 
###########################

# Suppress messages
if {[llength $tech(LIB_SUPPRESS_MESSAGES_GENUS)]} {suppress_messages $tech(LIB_SUPPRESS_MESSAGES_GENUS)}

# Load MMMC File
# --------------
read_mmmc $design(mmmc_view_file)

##############################
#    Read LEF files          #
##############################
# Suppress messages
if {[llength $tech(LEF_SUPPRESS_MESSAGES_GENUS)]} {suppress_messages $tech(LEF_SUPPRESS_MESSAGES_GENUS)}

# Read LEFs
# ---------
read_physical -lef $tech_files(ALL_LEFS)

##########################
# Read RTL
##########################

if {[llength $design(DESIGN_SUPPRESS_MESSAGES_GENUS)]} {suppress_messages $design(DESIGN_SUPPRESS_MESSAGES_GENUS)}

set_db init_hdl_search_path $design(hdl_search_paths)
read_hdl -language sv -f $design(read_hdl_list)

#############################
# Elaborate and Init Design #
#############################
# Elaborate
# ---------
elaborate $design(TOPLEVEL) ;#-update

# Check Design
# ------------
check_design -unresolved
check_design -all > $design(synthesis_reports)/post_elaboration/check_design_post_elab.rpt
if {[check_design -status]} {
    Puts "INFO: ############# There is an issue with check_design. You better look at it! ###########"
}

# Init Design
# -----------
init_design

# Check Timing
# ------------
check_timing_intent
check_timing_intent -verbose > $design(synthesis_reports)/post_elaboration/check_timing_post_elab.rpt

# save elaborated design
# ---------------------
write_design -base_name $design(export_dir)/post_elaboration/$design(TOPLEVEL)

##########################
#  For physical synthesis
##########################

# Optionally read floorplan
# -------------------------
if {$phys_synth_type == "floorplan"} { 
    # You need to read a .def file for the floorplan to enable physical synthesis 
    read_def $design(floorplan_def)
    check_floorplan -detailed
}

##########################
#     Synthesize
##########################

# Define cost groups (reg2reg, in2reg, reg2out, in2out)
# -----------------------------------------------------
default_cost_groups
report_timing $design(synthesis_reports)/post_elaboration/

# clock gating settings
# ---------------------
set_db [get_db design:$design(TOPLEVEL)] .lp_clock_gating_min_flops 8
set_db [get_db design:$design(TOPLEVEL)] .lp_clock_gating_style latch 

# Don't use scan cells
# --------------------
foreach cell [get_db lib_cells -if {.scan_enable_pins!=""}] {set_db $cell .avoid true}

# Set Synthesis Efforts
# ---------------------
set_db syn_generic_effort low        ; # low|medium|high|express
set_db syn_map_effort low            ; # low|medium|high
set_db syn_opt_effort low            ; # low|medium|high|extreme
set_db opt_spatial_effort standard   ; # legacy|standard|extreme
set_db design_power_effort high      ; # none|low|high

if {$phys_synth_type == "floorplan"} {
    # Synthesize to generics and place generics in floorplan
    syn_generic -physical 
    # Map to technology
    syn_map -physical
    report_timing $design(synthesis_reports) 
    # Post synthesis optimization
    # iSpatial: QRC tech files exist now (Techgen, 2026-11-26)
    syn_opt -spatial
} else {
    # Synthesize to generics with square floorplan 0.7 utilization
    syn_generic -create_floorplan -physical
    # Map to technology
    syn_map -physical
    report_timing $design(synthesis_reports)
    # iSpatial: QRC tech files exist now (Techgen, 2026-11-26)
    syn_opt -spatial
}

#############################
#     Post Synthesis Reports
#############################
default_cost_groups ; # Run this again because it lost the cost group definitions
report_timing $design(synthesis_reports) 
set post_synth_reports [list \
    report_area \
    report_gates \
    report_hierarchy \
    report_clock_gating \
    report_design_rules \
    report_dp \
    report_qor \
]
foreach rpt $post_synth_reports {
    $rpt
    $rpt > "$design(synthesis_reports)/$this_run(stage)/${rpt}.rpt"
}

#############################
#   Exporting the Design
#############################
mkdir -pv $design(export_dir)/post_synth

# Write out a database for loading in Innovus/Voltus/Tempus
# ---------------------------------------------------------
mkdir -pv [file dirname $design(postsyn_db_base_name)]
write_db -common $design(postsyn_db_base_name)
write_design -base_name $design(export_dir)/post_synth/restore_in_genus

# Write out a netlist for simulation or Innovus
# ---------------------------------------------
write_netlist > $design(postsyn_netlist)

# Write out SDF for backannotation simulation
# -------------------------------------------
write_sdf > $design(postsyn_sdf)

