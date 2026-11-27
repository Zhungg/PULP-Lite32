# Technology settings for FreePDK45
#    Standard cell library settings are in libraries.nangate45.tcl
#    Files come from the mflowgen FreePDK45/NanGate ADK:
#        git clone https://github.com/mflowgen/freepdk-45nm.git
#    (on Windows, skip stdcells.mwlib/ - its file names contain ':')
#
set METAL_STACK "10M" ; # metal1..metal10
set TRACKS      "10"  ; # FreePDK45_38x28_10R_NP_162NW_34O site, 1.4um rows
set_db design_process_node 45 ; # used by the set_db design_tech_node command that is loaded later

# ADK location comes from the FREEPDK45_ADK environment variable (source ../setup_env.sh)
if {![info exists env(FREEPDK45_ADK)]} {
    error "FREEPDK45_ADK is not set - run 'source setup_env.sh' in the project root first"
}
set paths(PDK_ROOT) $env(FREEPDK45_ADK)

# Technology Setup
set paths(SC_ROOT) $paths(PDK_ROOT)
set paths(TECHNOLOGY_FILES) $paths(PDK_ROOT)

# Parasitic Extraction
#   FreePDK45 ships no QRC techfile. Generate one from the draft ICT files:
#       libraries/freepdk45/qrc/run_techgen.sh
#   Until <corner>/qrcTechFile exists, the flow falls back to the ADK captable.
#   The ADK has a typical captable only - BC/WC are scaled in the MMMC file.
set tech_files(CAPTABLE_BC) $paths(TECHNOLOGY_FILES)/rtk-typical.captable
set tech_files(CAPTABLE_TC) $paths(TECHNOLOGY_FILES)/rtk-typical.captable
set tech_files(CAPTABLE_WC) $paths(TECHNOLOGY_FILES)/rtk-typical.captable
set paths(QRC_ROOT) $design(libraries_dir)/freepdk45/qrc
set tech_files(QRCTECH_FILE_TYPICAL) $paths(QRC_ROOT)/typical/qrcTechFile
set tech_files(QRCTECH_FILE_RCBEST) $paths(QRC_ROOT)/rcbest/qrcTechFile
set tech_files(QRCTECH_FILE_RCWORST) $paths(QRC_ROOT)/rcworst/qrcTechFile
set tech_files(QRCTECH_FILE_BC) $tech_files(QRCTECH_FILE_RCBEST)
set tech_files(QRCTECH_FILE_TC) $tech_files(QRCTECH_FILE_TYPICAL)
set tech_files(QRCTECH_FILE_WC) $tech_files(QRCTECH_FILE_RCWORST)

# RC model used by the MMMC file: "qrc" or "captable"
if {[file exists $tech_files(QRCTECH_FILE_TC)] && \
    [file exists $tech_files(QRCTECH_FILE_BC)] && \
    [file exists $tech_files(QRCTECH_FILE_WC)]} {
    set tech(RC_MODEL) "qrc"
} else {
    set tech(RC_MODEL) "captable"
}
# Captable corner scaling (only used when tech(RC_MODEL) is "captable")
set tech(CAPTABLE_RES_SCALE_BC) 0.85
set tech(CAPTABLE_CAP_SCALE_BC) 0.95
set tech(CAPTABLE_RES_SCALE_WC) 1.15
set tech(CAPTABLE_CAP_SCALE_WC) 1.05

# List of technology-specific messages to suppress
set tech(LIB_SUPPRESS_MESSAGES_INNOVUS) ""
set tech(LIB_SUPPRESS_MESSAGES_GENUS) ""

# TECHLEF
# ADK tech LEF plus ANTENNA rules (the ADK file has none, so Innovus cannot check or fix antennas)
set tech_files(TECHNOLOGY_LEF) $design(libraries_dir)/freepdk45/rtk-tech.antenna.lef
    set tech_files(ALL_LEFS) [list $tech_files(TECHNOLOGY_LEF)] ; # list of all lefs for init_design

# DRC Related
set tech(layer_names) "metal1 metal2 metal3 metal4 metal5 metal6 metal7 metal8 metal9 metal10"
set tech(row_height) 1.4  ; # Vertical SITE
set tech(grid_unit)  0.19 ; # Horizontal SITE

# Routing Rules
set tech(cts_top_routing_layer_top) "metal6"
set tech(cts_bottom_routing_layer_top) "metal5"
set tech(cts_top_routing_layer_trunk) "metal6"
set tech(cts_bottom_routing_layer_trunk) "metal5"
set tech(cts_top_routing_layer_leaf) "metal4"
set tech(cts_bottom_routing_layer_leaf) "metal3"

# List of technology-specific messages to suppress
set tech(LEF_SUPPRESS_MESSAGES_INNOVUS) ""
set tech(LEF_SUPPRESS_MESSAGES_GENUS) ""

# GDS export (export_design -gds)
#   Fixed copy of the ADK rtk-stream-out.map (pin text layers of metal7..10)
set tech(GDS_LAYER_MAP) $design(libraries_dir)/freepdk45/freepdk45.streamout.map

# Signoff decks (Calibre) shipped with the ADK
set tech_files(CALIBRE_DRC_RULES) $paths(TECHNOLOGY_FILES)/calibre-drc-block.rule
set tech_files(CALIBRE_LVS_RULES) $paths(TECHNOLOGY_FILES)/calibre-lvs.rule

#############################################
#       Print values to debug file
#############################################
set var_list {METAL_STACK TRACKS}
set dic_list {paths tech tech_files}
