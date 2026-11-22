################################################################################
# File : synth.tcl
# Auth : David Gussler
# ==============================================================================
# Vivado OOC synthesis script
# Takes one optional argument of a module name. If the argument is given, then
# only that single module is synthesized; Otherwise, all modules are synthed.
################################################################################

if { $argc > 1 } {
  puts "ERROR: Script usage - synth.tcl \[single_module\]"
  exit -1
}
if { $argc == 1 } {
  set single_module [lindex $argv 0]
} else {
  set single_module ""
}

# 0 = Don't check the timing
# 1 = Exit failure if module does not meet timing requirement
set CHECK_TIMING 0

# FPGA part number to use. Artix-7 is a reasonable cheap part to use for
# basic synthesis tests.
set FPGA_PART "xc7a35tcpg236-1"

set SCRIPT_DIR [file normalize [file dirname [info script]]]
set ROOT_DIR [file normalize ${SCRIPT_DIR}/../]
set OUTPUT_DIR "$ROOT_DIR/build/vivado_out"

# HDL source files
set SRC_HDL [glob \
  $ROOT_DIR/src/*/hdl/* \
  $ROOT_DIR/trial_syn/hdl/* \
  $ROOT_DIR/build/regs_out/*/hdl/* \
]

# Some modules have scoped constraints that should only apply at the
# module level, rather than globally
set SRC_CNSTR_SCOPED [glob \
  $ROOT_DIR/src/*/cnstr/* \
]

# Temporary non-project-mode Vivado build
create_project -in_memory -part $FPGA_PART

read_vhdl -vhdl2019 $SRC_HDL

read_xdc "$ROOT_DIR/trial_syn/cnstr/clock.xdc"

foreach cnstrfile $SRC_CNSTR_SCOPED {
  set refname [file tail $cnstrfile]
  set refname [file rootname $refname]
  read_xdc -unmanaged -ref $refname $cnstrfile
}

file mkdir ${OUTPUT_DIR}

# Define modules that should be synthesized here. May want to define several
# different generic configurations for a single module. In that case, the "tag"
# field may be used to distinguish the output results of these different
# configurations.
set configs [list \
  [dict create top "axis_arb"          tag ""   generics [list "G_NUM_S=16" "G_DW=64" "G_UW=8"]] \
  [dict create top "axis_broadcast"    tag ""   generics [list "G_NUM_M=16" "G_DW=64" "G_UW=8"]] \
  [dict create top "axis_cat"          tag ""   generics [list "G_NUM_S=16" "G_DW=64" "G_UW=8"]] \
  [dict create top "axis_demux"        tag ""   generics [list "G_NUM_M=16" "G_DW=64" "G_UW=8"]] \
  [dict create top "axis_fifo"         tag "a"  generics [list "G_DW=64" "G_UW=8" "G_DEPTH=1024" "G_PACKET_MODE=1'b0"]] \
  [dict create top "axis_fifo"         tag "b"  generics [list "G_DW=64" "G_UW=8" "G_DEPTH=1024" "G_PACKET_MODE=1'b1"]] \
  [dict create top "axis_fifo_async"   tag "a"  generics [list "G_DW=64" "G_UW=8" "G_DEPTH=1024" "G_PACKET_MODE=1'b0"]] \
  [dict create top "axis_fifo_async"   tag "b"  generics [list "G_DW=64" "G_UW=8" "G_DEPTH=1024" "G_PACKET_MODE=1'b1"]] \
  [dict create top "axis_mux"          tag ""   generics [list "G_NUM_S=16" "G_DW=64" "G_UW=8"]] \
  [dict create top "axis_pack"         tag "a"  generics [list "G_DW=64" "G_UW=8" "G_EXTRA_PIPE=1'b0"]] \
  [dict create top "axis_pack"         tag "b"  generics [list "G_DW=64" "G_UW=8" "G_EXTRA_PIPE=1'b1"]] \
  [dict create top "axis_pipes"        tag ""   generics [list "G_DW=64" "G_UW=8"]] \
  [dict create top "axis_resize"       tag "a"  generics [list "G_S_DW=128" "G_S_UW=8" "G_M_DW=16" "G_M_UW=1"]] \
  [dict create top "axis_resize"       tag "b"  generics [list "G_S_DW=16" "G_S_UW=1" "G_M_DW=128" "G_M_UW=8"]] \
  [dict create top "axis_slice"        tag "a"  generics [list "G_DW=64" "G_UW=8" "G_EXTRA_PIPE=1'b0"]] \
  [dict create top "axis_slice"        tag "b"  generics [list "G_DW=64" "G_UW=8" "G_EXTRA_PIPE=1'b1"]] \
  [dict create top "apb_to_axil"       tag ""   generics [list ""]] \
  [dict create top "axil_arb"          tag ""   generics [list "G_NUM_S=16"]] \
  [dict create top "axil_ascii_mgr"    tag ""   generics [list ""]] \
  [dict create top "axil_fifo"         tag ""   generics [list "G_DEPTH=32"]] \
  [dict create top "axil_fifo_async"   tag ""   generics [list "G_DEPTH=32"]] \
  [dict create top "axil_pipes"        tag ""   generics [list ""]] \
  [dict create top "axil_ram"          tag ""   generics [list "G_RD_LATENCY=2"]] \
  [dict create top "axil_ram_shared"   tag ""   generics [list "G_RD_LATENCY=2"]] \
  [dict create top "axil_to_apb"       tag ""   generics [list ""]] \
  [dict create top "axil_to_reg"       tag ""   generics [list ""]] \
  [dict create top "axil_to_wb"        tag ""   generics [list ""]] \
  [dict create top "wb_ascii_mgr"      tag ""   generics [list ""]] \
  [dict create top "wb_ram_shared"     tag ""   generics [list ""]] \
  [dict create top "wb_to_axil"        tag ""   generics [list ""]] \
  [dict create top "cdc_bit"           tag ""   generics [list "G_WIDTH=16" "G_USE_SRC_REG=1'b1"]] \
  [dict create top "cdc_gray"          tag ""   generics [list "G_WIDTH=16" "G_OUT_REG=1'b1"]] \
  [dict create top "cdc_pulse"         tag ""   generics [list ""]] \
  [dict create top "cdc_reset"         tag ""   generics [list ""]] \
  [dict create top "cdc_vector"        tag ""   generics [list "G_WIDTH=16"]] \
  [dict create top "ebtb_dec"          tag ""   generics [list ""]] \
  [dict create top "ebtb_enc"          tag ""   generics [list ""]] \
  [dict create top "gbox_10to4"        tag ""   generics [list ""]] \
  [dict create top "gbox_10to8"        tag ""   generics [list ""]] \
  [dict create top "gpio_axil"         tag ""   generics [list ""]] \
  [dict create top "spi_mgr"           tag ""   generics [list "G_DW=8"]] \
  [dict create top "uart"              tag ""   generics [list ""]] \
  [dict create top "block_avg"         tag ""   generics [list "G_DW=16"]] \
  [dict create top "stdver_axil"       tag ""   generics [list ""]] \
  [dict create top "cnt_reg"           tag ""   generics [list "G_WIDTH=32"]] \
  [dict create top "debounce"          tag ""   generics [list ""]] \
  [dict create top "edge_detect"       tag ""   generics [list "G_WIDTH=32"]] \
  [dict create top "irq_reg"           tag ""   generics [list "G_WIDTH=32"]] \
  [dict create top "pulse_extend"      tag ""   generics [list ""]] \
  [dict create top "ram"               tag ""   generics [list ""]] \
  [dict create top "shift_reg"         tag ""   generics [list "G_WIDTH=16" "G_DEPTH=32" "G_OUT_REG=1'b1"]] \
  [dict create top "tick"              tag ""   generics [list ""]] \
  [dict create top "axil_dec_syn"      tag ""   generics [list ""]] \
  [dict create top "axil_init_mgr_syn" tag ""   generics [list ""]] \
  [dict create top "axil_xbar_syn"     tag ""   generics [list ""]] \
  [dict create top "lcl_regs_syn"      tag ""   generics [list ""]] \
]

if { $single_module ne "" } {
  set match 0
  foreach config $configs {
    set top [dict get $config top]
    set tag [dict get $config tag]

    if {${tag} eq ""} {
      set compare "${top}"
    } else {
      set compare "${top}_${tag}"
    }

    if { "$single_module" eq "${compare}" } {
      set configs [ list $config ]
      set match 1
      break
    }
  }
  if { $match == 0 } {
    puts "ERROR: Unknown module configuration $single_module"
    exit -1
  }
}

foreach config $configs {
  set top [dict get $config top]
  set tag [dict get $config tag]
  set generics [dict get $config generics]

  if {${tag} eq ""} {
    set path "${OUTPUT_DIR}/${top}__"
  } else {
    set path "${OUTPUT_DIR}/${top}_${tag}__"
  }

  puts "INFO: Synthesizing ${top} with generics: ${generics}"
  synth_design -part $FPGA_PART -top $top -generic $generics -mode out_of_context
  opt_design

  report_utilization -file "${path}util.rpt"
  report_timing_summary -delay_type min_max -max_paths 10 -report_unconstrained -file "${path}timing.rpt"
  report_design_analysis -logic_level_distribution -file "${path}levels.rpt"
  write_checkpoint -force "${path}synth.dcp"

  if {${CHECK_TIMING}} {
    set should_exit 0

    # Check for negative slack
    set slack [get_property SLACK [get_timing_paths -delay_type "min_max"]]
    if {${slack} != "" && [expr {${slack} < 0}]} {
      puts "ERROR: Setup/hold timing negative slack after synthesis run. See ${path}timing.rpt"
      tail "${path}timing.rpt" 80
      set should_exit 1
    }

    # Check for pulse width violations
    if {[report_pulse_width -return_string -all_violators -no_header] != ""} {
      puts "ERROR: Pulse width timing violation after implementation run. See ${path}pulse.rpt"
      report_pulse_width -all_violators -file "${path}pulse.rpt"
      tail "${path}pulse.rpt" 80
      set should_exit 1
    }

    if {${should_exit} == 1} {
      exit -1
    }
  }
}

puts "All done. Great success!"
exit 0
