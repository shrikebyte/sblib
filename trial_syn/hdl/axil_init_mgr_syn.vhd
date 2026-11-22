--##############################################################################
--# File : axil_init_mgr_syn.vhd
--# Auth : David Gussler
--# ============================================================================
--# Shrikebyte VHDL Library - https://github.com/shrikebyte/sblib
--# Copyright (C) Shrikebyte, LLC
--# Licensed under the Apache 2.0 license, see LICENSE for details.
--# ============================================================================
--# Trial synthesis wrapper for axil_init_mgr
--##############################################################################

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.util_pkg.all;
use work.bus_pkg.all;
use work.axis_pkg.all;

entity axil_init_mgr_syn is
  port (
    clk    : in    std_ulogic;
    srst   : in    std_ulogic;
    m_axil : view  m_axil_view;
    m_axis : view m_axis_view of axis_t(
      tdata(AXIL_DATA_RANGE),
      tkeep(AXIL_STRB_RANGE),
      tuser(3 downto 0)
    )
  );
end entity;

architecture rtl of axil_init_mgr_syn is

  constant G_RESET_DELAY  : integer := 100;
  constant G_NUM_XACTIONS : integer := 11;
  constant G_XACTIONS     : bus_xact_arr_t(0 to G_NUM_XACTIONS - 1) := (
    0       => (
      cmd   => BUS_WRITE,
      wstrb => x"F",
      addr  => x"0000_0000",
      data  => x"1122_3344",
      mask  => x"00FF_FFFF"
    ),
    1       => (
      cmd   => BUS_WRITE,
      wstrb => x"F",
      addr  => x"0000_0004",
      data  => x"2233_4455",
      mask  => x"FFFF_FFFF"
    ),
    2       => (
      cmd   => BUS_WRITE,
      wstrb => x"F",
      addr  => x"0000_0008",
      data  => x"3344_5566",
      mask  => x"FFFF_FFFF"
    ),
    3       => (
      cmd   => BUS_WRITE,
      wstrb => x"3",
      addr  => x"0000_000C",
      data  => x"4455_6677",
      mask  => x"FFFF_FFFF"
    ),
    4       => (
      cmd   => BUS_CHECK,
      wstrb => x"F",
      addr  => x"0000_0000",
      data  => x"0022_3344",
      mask  => x"00FF_FFFF"
    ),
    5       => (
      cmd   => BUS_CHECK,
      wstrb => x"F",
      addr  => x"0000_0004",
      data  => x"2233_4455",
      mask  => x"FFFF_FFFF"
    ),
    6       => (
      cmd   => BUS_CHECK,
      wstrb => x"F",
      addr  => x"0000_0008",
      data  => x"3344_5566",
      mask  => x"FFFF_FFFF"
    ),
    7       => (
      cmd   => BUS_CHECK,
      wstrb => x"F",
      addr  => x"0000_000C",
      data  => x"4455_6677",
      mask  => x"0000_FFFF"
    ),
    8       => (
      cmd   => BUS_CHECK,
      wstrb => x"F",
      addr  => x"0000_0004",
      data  => x"2030_4050",
      mask  => x"F0F0_F0F0"
    ),
    9       => (
      cmd   => BUS_CHECK,
      wstrb => x"F",
      addr  => x"0000_0004",
      data  => x"0203_0405",
      mask  => x"0F0F_0F0F"
    ),
    10      => (
      cmd   => BUS_CHECK,
      wstrb => x"F",
      addr  => x"0000_0004",
      data  => x"FFFF_FFFF",
      mask  => x"0F0F_0F0F"
    )
  );

begin

  u_axil_init_mgr : entity work.axil_init_mgr
  generic map (
    G_RESET_DELAY => G_RESET_DELAY,
    G_XACTIONS    => G_XACTIONS
  )
  port map (
    clk    => clk,
    srst   => srst,
    m_axil => m_axil,
    m_axis => m_axis
  );

end architecture;
