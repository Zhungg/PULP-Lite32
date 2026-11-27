# Reference extract of the tool commands used in the flow. Flow-control wrappers
# (stage gating, logging, checkpoint helpers) were removed, so this file documents the
# command sequence but is not meant to be run standalone.

set design(TOPLEVEL) "lp_riscv_top"
set runtype "pnr"
set debug_file "debug.txt"

# Load general procedures

###############################################
# Starting Stage - Load defines and technology
###############################################

# Load the specific definitions for this project
source ../inputs/$design(TOPLEVEL).defines -quiet

# Load the library paths and definitions for this technology
source $design(libraries_dir)/libraries.$TECHNOLOGY.tcl -quiet
source $design(libraries_dir)/libraries.$SC_TECHNOLOGY.tcl -quiet
source $design(libraries_dir)/libraries.$SRAM_TECHNOLOGY.tcl -quiet
if {$design(FULLCHIP_OR_MACRO)=="FULLCHIP"} {
    source $design(libraries_dir)/libraries.$IO_TECHNOLOGY.tcl -quiet
}
set_library_unit -time 1ns -cap 1pf

#############################################
#       Print values to debug file
#############################################
set var_list {runtype}
set dic_list {paths tech tech_files design}

############################################
# Init Design
############################################
#enable_metrics -on
############################################

# ---------------- init_design ----------------

# Global Nets
set_db init_ground_nets $design(all_ground_nets)
set_db init_power_nets $design(all_power_nets)

# MMMC
if {[llength $tech(LIB_SUPPRESS_MESSAGES_INNOVUS)]} {
    set_message -suppress -id $tech(LIB_SUPPRESS_MESSAGES_INNOVUS)
}
read_mmmc $design(mmmc_view_file) 

# LEFs
if {[llength $tech(LEF_SUPPRESS_MESSAGES_INNOVUS)]} {
    set_message -suppress -id $tech(LEF_SUPPRESS_MESSAGES_INNOVUS)
}
read_physical -lef $tech_files(ALL_LEFS)

# Post Synthesis Netlist
read_netlist $design(postsyn_netlist)

# Import and initialize design
init_design

# Load general settings
source ../scripts/settings.tcl -quiet

# Create cost groups
default_cost_groups

# Connect Global Nets
# Connect standard cells to VDD and GND
connect_global_net $design(digital_gnd) -pin $tech(STANDARD_CELL_GND) -all -verbose
connect_global_net $design(digital_vdd) -pin $tech(STANDARD_CELL_VDD) -all -verbose
# Connect tie cells
# message "Connecting $design(digital_vdd) and $design(digital_gnd) to tie cells" low
# connect_global_net $design(digital_vdd) -type tiehi -all -verbose 
# connect_global_net $design(digital_gnd) -type tielo -all -verbose 

# Connect SRAM PG Pins
connect_global_net $design(digital_vdd) -pin $tech(SRAM_VDDCORE_PIN)      -all -verbose 
connect_global_net $design(digital_vdd) -pin $tech(SRAM_VDDPERIPHERY_PIN) -all -verbose 
connect_global_net $design(digital_gnd) -pin $tech(SRAM_GND_PIN)          -all -verbose 

if {$design(FULLCHIP_OR_MACRO)=="FULLCHIP"} {
    # Connect pads to IO and CORE voltages
    #    -netlist_override is needed, since GENUS connects these pins to UNCONNECTED during synthesis
    connect_global_net $design(io_vdd)      -pin $tech(IO_VDDIO)   -hinst i_${design(IO_MODULE)} -netlist_override -verbose
    connect_global_net $design(io_gnd)      -pin $tech(IO_GNDIO)   -hinst i_${design(IO_MODULE)} -netlist_override -verbose
    connect_global_net $design(digital_vdd) -pin $tech(IO_VDDCORE) -hinst i_${design(IO_MODULE)} -netlist_override -verbose
    connect_global_net $design(digital_gnd) -pin $tech(IO_GNDCORE) -hinst i_${design(IO_MODULE)} -netlist_override -verbose
}

# Power Intent
# read_power_intent -1801 $design(UPF_file)
# read_power_intent $design(CPF_file)
# commit_power_intent -verbose

# Don't Use and Size Only files
#    If Don't Use file exists
# source $design(dont_use_file)
#    If Size Only file exists
# source $design(size_only_file)

############################################
# Floorplan
############################################
# ---------------- floorplan ----------------
source ../inputs/$design(TOPLEVEL).floorplan.defines -quiet

# If Floorplan DEF is available:
# read_def $design(floorplan_def)

# If SCAN DEF is available
# read_def $design(scan_def)

# Specify Floorpan
#   MACRO flow (no IO ring) with 8 OpenRAM macros: two rows of 4 macros (bottom: imem bank,
#   top: dmem bank) with the standard cell band in between. The core size is computed from
#   the macro LEF size and the spacing values in $design(TOPLEVEL).floorplan.defines.
set sram_bbox [join [get_db base_cell:$design(SRAM_CELL) .bbox]]
set sram_w [expr [lindex $sram_bbox 2] - [lindex $sram_bbox 0]]
set sram_h [expr [lindex $sram_bbox 3] - [lindex $sram_bbox 1]]
set macros_per_row [expr [llength $design(SRAM_BANKS_BOTTOM)] * $design(SRAM_SUBMACROS)]
set core_w [expr $macros_per_row * ($sram_w + $design(macro_gap)) + $design(macro_gap)]
set core_h [expr 2 * $sram_h + 4 * $design(macro_gap) + $design(std_cell_band_height)]
create_floorplan \
    -core_size [list $core_w $core_h $design(core_to_die) $design(core_to_die) $design(core_to_die) $design(core_to_die)] \
    -core_margins_by die \
    -flip s \
    -match_to_site

# create_floorplan -site $tech(STANDARD_CELL_SITE) -match_to_site \
#     -core_density_size $design(floorplan_ratio) $design(floorplan_utilization) {*}$design(floorplan_space_to_core)
gui_fit; gui_show

# Set up pads (for fullchip) or pins (for macro)
if {$design(FULLCHIP_OR_MACRO)=="FULLCHIP"} {
    # Reload the IO file after resizing the floorplan
	read_io_file $design(io_file)
	# Add IO Fillers
	add_io_fillers -cells $tech(IO_FILLERS) -prefix IOFILLER
	# The fillers are new instances (added after connect_global_net): connect their rails to the global nets,
	# otherwise every pad rail is an isolated piece of vddio (check_connectivity: opens, one per pad)
	connect_global_net $design(io_vdd)      -pin $tech(IO_VDDIO)   -all -verbose
	connect_global_net $design(digital_vdd) -pin $tech(IO_VDDCORE) -all -verbose
	connect_global_net $design(digital_gnd) -pin $tech(IO_GNDCORE) -all -verbose
	# Connect Pad Rings
	route_special -connect {pad_ring} \
		-nets "$design(digital_gnd) $design(digital_vdd) $design(io_gnd) $design(io_vdd)"
} elseif {$design(FULLCHIP_OR_MACRO)=="MACRO"} {
    # Spread pins
	set pins_to_spread  [get_db ports .name] ;#[get_object_name [get_ports]]
	#edit_pin -fix_overlap 1 -spread_direction clockwise -side Bottom -layer 4 -spread_type side 
	edit_pin -spread_type start -start {0 0} -spread_direction clockwise \
        -layer_horizontal [lindex $tech(layer_names) 2] -layer_vertical [lindex $tech(layer_names) 3] \
        -pin $pins_to_spread -fix_overlap 1 -spacing 6
}
gui_redraw; gui_fit; gui_show

################################################
#  Place Hard Macros
################################################
# Place memories
#set_obj_floorplan_box Instance <inst> 182 166 787 760

# Relative Floorplanning
# ----------------------
#  Note that edges are as follows:
#    0 - Bottom
#    1 - Left
#    2 - Top
#    3 - Right
#    Syntax: { ref_edge offset target_edge }
delete_relative_floorplan -all

# Bottom row is mirrored (MX) and top row is R0, so the macro pin side faces the standard cells
# NOTE: checked against the OpenRAM LEF (2026-11-25): all signal pins are at the bottom of the macro
# (y = 0, plus a few on the left/right edges at y < 100um), so MX for the bottom row and R0 for the top row is right
set sram_inst_names {}
foreach row {BOTTOM TOP} orient {MX R0} y_sep [list "0 $design(macro_gap) 0" "2 -$design(macro_gap) 2"] {
    set col 0
    foreach bank $design(SRAM_BANKS_$row) {
        for {set i 0} {$i < $design(SRAM_SUBMACROS)} {incr i} {
            set inst [get_db insts *${bank}*u_sram_${i}]
            if {[llength $inst] != 1} {
                error "Expected one SRAM instance for *${bank}*u_sram_${i}, found [llength $inst]"
            }
            set inst_name [get_db $inst .name]
            lappend sram_inst_names $inst_name
            set x [expr $design(macro_gap) + $col * ($sram_w + $design(macro_gap))]
            create_relative_floorplan -ref_type core_boundary -ref $design(TOPLEVEL) -place $inst_name \
                -horizontal_edge_separate $y_sep \
                -vertical_edge_separate "1 $x 1" -orient $orient
            incr col
        }
    }
}

gui_redraw; gui_fit; gui_show

# Add rings and halos around macros
# NOTE: snap_to_site flag is important here, otherwise there will be a potential follow pins discontinuity
foreach inst_name $sram_inst_names {
    deselect_obj -all
    select_obj $inst_name
    add_rings -around selected -type block_rings -nets "$design(digital_gnd) $design(digital_vdd)" \
        -layer "bottom [get_db $M1_db .name] top [get_db $M1_db .name] right [get_db $M2_db .name] left [get_db $M2_db .name]" -width $tuning(block_ring_width) -spacing $tuning(block_ring_spacing) -offset $tuning(block_ring_offset)
    create_place_halo -halo_deltas [list $tuning(place_halo) $tuning(place_halo) $tuning(place_halo) $tuning(place_halo)] -insts $inst_name -snap_to_site
}
deselect_obj -all

gui_redraw; gui_fit; gui_show

# Connect VDD/GND connections on macros to rings
# NOTE: block_pin = on_boundary flag is required in order to connect to all power pins of the memories. 
route_special -connect {block_pin} -nets "$design(digital_gnd) $design(digital_vdd)" \
    -block_pin_layer_range $tuning(block_pin_layer_range) \
    -block_pin on_boundary \
    -detailed_log
write_db ../dbs/floorplan_macros

gui_redraw; gui_fit; gui_show

###############################################
# Connect Power
###############################################

# Create Core Ring
# get_db -category add_rings *
add_rings -type core_rings -nets $design(core_ring_nets) -center 1 -follow core \
	-layer $design(core_ring_layers) -width $design(core_ring_width) -spacing $design(core_ring_spacing) 

gui_redraw; gui_fit; gui_show

# Connect Follow Pins 
#    (do this before connecting the pads, so the follow pin connections to the ring are nice)
# get_db -category route_special *
route_special -connect { core_pin } -nets  "$design(digital_gnd) $design(digital_vdd)" -detailed_log

gui_redraw; gui_fit; gui_show

if {$design(FULLCHIP_OR_MACRO)=="FULLCHIP"} {
    # Connect pads to the rings
    route_special -connect {pad_pin} -nets $design(core_ring_nets) -pad_pin_port_connect all_geom -detailed_log
}

gui_redraw; gui_fit; gui_show

# Add End Caps
if {$tech(LIBRARY_HAS_ENDCAPS)=="YES"} {
    # get_db -category add_endcaps *
    add_endcaps 
}

gui_redraw; gui_fit; gui_show

# Add Well Taps
# get_db -category add_well_taps *
add_well_taps -cell $tech(WELLTAP)  -checker_board -prefix $design(well_tap_prefix) \
    -cell_interval [expr 2 * $tech(WELLTAP_RULE)] 
check_well_taps -max_distance $tech(WELLTAP_RULE)

gui_redraw; gui_fit; gui_show

# Add Stripes
# get_db -category add_stripes *

# NOTE: max_same_layer_jog_length = 10.0 is essential to prevent the
# M2 vertical stripes to go down to M1 with horizontal stripes -->
# leading to M1 shorts with standard cells. The alternative is to use
# block_ring_bottom_layer_limit = M2.
add_stripes -layer [get_db $M2_db .name] -direction vertical -nets $design(M2_stripe_nets) \
    -width $design(M2_stripes_width) -spacing $design(M2_stripes_spacing) \
    -start_from left -start_offset $design(M2_stripes_from_left) \
    -set_to_set_distance $design(M2_stripes_interval) -create_pins true \
    -max_same_layer_jog_length 10.0

gui_redraw; gui_fit; gui_show

# Remove zero-length M2 stripe stubs left by add_stripes (IMPVFC-94 dangling wire)
edit_trim_routes -nets [list $design(digital_vdd) $design(digital_gnd)]

# Check DRC/LVS

# Export floorplan def
#    This can be used for loading the floorplan in subsequent runs
#    And also as a basis for physically-aware synthesis
write_def -floorplan -no_std_cells "$design(floorplan_def)"
    # Fail fast: stop here when the power plan has DRC violations (FLOW_GATE=warn to continue)

############################################
# Placement
############################################
# ---------------- placement ----------------

# Add M2 routing blockages arround vertical power stripes to prevent M2 routing DRCs near them:
#    Note that this is not done during floorplan, because it causes many (false) DRCs
#      which make it hard to debug real DRCs in the floorplan
add_m2_stripe_blockage

# get_db -category place *
set_db place_global_cong_effort $tuning(place_global_cong_effort)
place_opt_design -report_dir "$design(reports_dir)/placement/place_opt_design" 
write_db ../dbs/placement_post_place_opt

# -------------
# Add Tie Cells
# -------------
# get_db -category add_tieoffs *
add_tieoffs

# -------------
# Fix DRV
# -------------
opt_design -pre_cts -drv

############################################
# Clock Tree Synthesis
############################################
# ---------------- cts ----------------

# -----------------------------
# Load Clock Tree Configuration
# -----------------------------
# create_clock_tree_spec -out_file tmp_clock_spec.ccopt
reset_ccopt_config
source $design(clock_tree_spec)

# Innovus 23.1 (PODv2 database): ccopt_design is rejected (IMPCCOPT-2440), clock_opt_design replaces it
clock_opt_design -report_dir "$design(reports_dir)/cts/ccopt_design"
# skew balanced clock tree
# clock_design

# Open the clock tree debugger
# gui_open_ctd

# --------------------
# Post CTS Hold Fixing
# --------------------
# ---------------- post_cts_opt ----------------
opt_design -post_cts -hold

############################################
# Route
############################################
# ---------------- route ----------------

# Get rid of the M2 stripe blockages that are no longer needed and cause annoying DRC violations
delete_m2_stripe_blockage

set_db route_design_with_timing_driven true
set_db route_design_with_si_driven true
set_db route_design_detail_use_multi_cut_via_effort medium

route_opt_design

# Fix DRC Violation
# -----------------
# check_drc
# delete_routes -regular_wire_with_drc
# route_design; # takes a very long time
# route_eco -fix_drc
# delete_notch_fill
# fix_drc_routing MinStep

# -----------------------
# Post Route Optimization
# -----------------------
# ---------------- post_route_opt ----------------
opt_design -post_route -setup -hold
write_db ../dbs/post_route_opt_pre_dfm

set_db route_design_with_timing_driven false
set_db route_design_with_si_driven false
set_db route_design_detail_post_route_spread_wire true
set_db route_design_detail_use_multi_cut_via_effort high
route_design -wire_opt
route_design -via_opt
set_db route_design_detail_post_route_spread_wire false
set_db route_design_with_timing_driven true
set_db route_design_with_si_driven true

############################################
# Export
############################################
# ---------------- signoff ----------------

#add_decap_cell_candidates XXX
#add_decaps -total_cap 1000 -cells XXX

add_fillers
check_drc
add_fillers -fix_drc
check_drc
route_eco -fix_drc
check_connectivity
# Only trim the power nets: 'edit_trim_routes -all' deletes valid signal routes (opens on hundreds of nets)
edit_trim_routes -nets [list $design(digital_vdd) $design(digital_gnd)]

# If getting signoff markers from third party DRC tool
# read_markers <file> -rule_map_file <rule_file> -type <pvs/..>    
# route_fix_signoff_drc ;# Optional -fix_rule or -exclude_rule

delete_assigns
delete_empty_hinst

# Export: GDS (-unit 2000 is required, -unit 1000 rounds the 0.5 nm macro geometry and creates grid/width/spacing DRC errors in Calibre)
set_db write_stream_text_size 0.02
write_stream $export_dir/$design(TOPLEVEL).gds.gz -merge $tech(ALL_GDS) -mode NOFILL -map_file $tech(GDS_LAYER_MAP) -unit 2000
# Netlists
write_netlist $export_dir/$design(TOPLEVEL)_lvs.v -exclude_leaf_cells -phys -flatten_bus
write_netlist $export_dir/$design(TOPLEVEL).v -exclude_leaf_cells
# DEF
set_db write_def_include_lef_ndr  1
set_db write_def_include_lef_vias 1
set_db write_def_lef_out_version  5.8
write_def -routing -floorplan -netlist $export_dir/$design(TOPLEVEL).5p8.def.gz -used_via
# Parasitics and SDF
set_db extract_rc_engine post_route
set_db extract_rc_effort_level high
extract_rc
write_sdf $export_dir/$design(TOPLEVEL).sdf -recompute_delaycal -precision 4 -delimiter . -target_application verilog

