--##############################################################################
--# File : lcl_regs_syn.vhd
--# Auth : David Gussler
--# ============================================================================
--# Shrikebyte VHDL Library - https://github.com/shrikebyte/sblib
--# Copyright (C) Shrikebyte, LLC
--# Licensed under the Apache 2.0 license, see LICENSE for details.
--# ============================================================================
--# Trial synthesis wrapper for lcl_regs
--##############################################################################

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.util_pkg.all;
use work.bus_pkg.all;

entity lcl_regs_syn is
  port (
    clk      : in    std_ulogic;
    srst     : in    std_ulogic;
    s_lcl    : view  s_lcl_view;
    regs_s2m : in    slv_arr_t(0 to 5)(AXIL_DATA_RANGE);
    regs_m2s : out   slv_arr_t(0 to 5)(AXIL_DATA_RANGE);
    regs_rdp : out   sl_arr_t(0 to 5);
    regs_wrp : out   sl_arr_t(0 to 5)
  );
end entity;

architecture rtl of lcl_regs_syn is

  constant G_NUM_REGS : positive := 6;

  constant G_MODES : bus_reg_mode_arr_t(0 to G_NUM_REGS - 1) := (
    0 => REG_RO,
    1 => REG_WO,
    2 => REG_RW,
    3 => REG_WP,
    4 => REG_RWP,
    5 => REG_RW1C
  );

  constant G_RST_VALS : slv_arr_t(0 to G_NUM_REGS - 1)(AXIL_DATA_RANGE) := (
    0 => x"0000_0000",
    1 => x"0000_0000",
    2 => x"0000_0000",
    3 => x"0000_0000",
    4 => x"0000_0000",
    5 => x"0000_0000"
  );

begin

  u_lcl_regs : entity work.lcl_regs
  generic map (
    G_NUM_REGS => G_NUM_REGS,
    G_MODES    => G_MODES,
    G_RST_VALS => G_RST_VALS
  )
  port map (
    clk      => clk,
    srst     => srst,
    s_lcl    => s_lcl,
    regs_s2m => regs_s2m,
    regs_m2s => regs_m2s,
    regs_rdp => regs_rdp,
    regs_wrp => regs_wrp
  );

end architecture;
