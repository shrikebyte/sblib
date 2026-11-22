--##############################################################################
--# File : axil_xbar_syn.vhd
--# Auth : David Gussler
--# ============================================================================
--# Shrikebyte VHDL Library - https://github.com/shrikebyte/sblib
--# Copyright (C) Shrikebyte, LLC
--# Licensed under the Apache 2.0 license, see LICENSE for details.
--# ============================================================================
--# Trial synthesis wrapper for axil_xbar
--##############################################################################

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.util_pkg.all;
use work.bus_pkg.all;

entity axil_xbar_syn is
  port (
    clk    : in    std_ulogic;
    srst   : in    std_ulogic;
    s_axil : view (s_axil_view) of bus_axil_arr_t(0 to 15);
    m_axil : view (m_axil_view) of bus_axil_arr_t(0 to 15)
  );
end entity;

architecture rtl of axil_xbar_syn is

  constant G_NUM_M      : positive := 16;
  constant G_NUM_S      : positive := 16;
  constant G_ADDR_WIDTH : positive := 20;
  constant G_BASEADDRS  : bus_baseaddr_arr_t(0 to G_NUM_M - 1) := (
    0  => (x"0000_0000", 12),
    1  => (x"0000_1000", 12),
    2  => (x"0000_2000", 12),
    3  => (x"0000_3000", 12),
    4  => (x"0000_4000", 12),
    5  => (x"0000_5000", 12),
    6  => (x"0000_6000", 12),
    7  => (x"0000_7000", 12),
    8  => (x"0000_8000", 12),
    9  => (x"0000_9000", 12),
    10 => (x"0000_A000", 12),
    11 => (x"0000_B000", 12),
    12 => (x"0001_0000", 16),
    13 => (x"0002_0000", 16),
    14 => (x"0003_0000", 16),
    15 => (x"0004_0000", 16)
  );

begin

  u_axil_xbar : entity work.axil_xbar
  generic map (
    G_NUM_S      => G_NUM_S,
    G_NUM_M      => G_NUM_M,
    G_ADDR_WIDTH => G_ADDR_WIDTH,
    G_BASEADDRS  => G_BASEADDRS
  )
  port map (
    clk    => clk,
    srst   => srst,
    s_axil => s_axil,
    m_axil => m_axil
  );

end architecture;
