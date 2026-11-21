--##############################################################################
--# File : axil_ram_tb.vhd
--# Auth : David Gussler
--# ============================================================================
--# Shrikebyte VHDL Library - https://github.com/shrikebyte/sblib
--# Copyright (C) Shrikebyte, LLC
--# Licensed under the Apache 2.0 license, see LICENSE for details.
--# ============================================================================
--# AXI Lite RAM testbench
--##############################################################################

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.util_pkg.all;
use work.bus_pkg.all;

library vunit_lib;
  context vunit_lib.vunit_context;
  context vunit_lib.vc_context;
use vunit_lib.axi_lite_master_pkg.all;
use vunit_lib.wishbone_pkg.all;

entity axil_regs_tb is
  generic (
    RUNNER_CFG : string
  );
end entity;

architecture tb of axil_regs_tb is

  -- Testbench constants
  constant CLK_PERIOD : time := 10 ns;
  constant CLK_TO_Q   : time := 1 ns;

  -- Testbench signals

  -- DUT generics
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

  -- DUT ports
  signal clk      : std_logic                                       := '1';
  signal srst     : std_logic                                       := '1';
  signal axil     : bus_axil_t;
  signal regs_s2m : slv_arr_t(0 to G_NUM_REGS - 1)(AXIL_DATA_RANGE) := (others => (others => '0'));
  signal regs_m2s : slv_arr_t(0 to G_NUM_REGS - 1)(AXIL_DATA_RANGE);
  signal regs_rdp : sl_arr_t(0 to G_NUM_REGS - 1);
  signal regs_wrp : sl_arr_t(0 to G_NUM_REGS - 1);

  -- Testbench BFMs.
  constant AXIM : bus_master_t := new_bus (
      data_length    => AXIL_DATA_WIDTH,
      address_length => AXIL_ADDR_WIDTH
    );

  function addr (
    idx : natural
  ) return std_logic_vector is begin
    return std_logic_vector(to_unsigned(idx * 4, AXIL_ADDR_WIDTH));
  end function;

begin

  prc_main : process is

    variable data : std_logic_vector(AXIL_DATA_RANGE);

  begin

    test_runner_setup(runner, RUNNER_CFG);

    while test_suite loop

      wait until rising_edge(clk) and srst = '0';

      if run("test_0") then
        info("Running test_0");

        wait until rising_edge(clk);
        regs_s2m(0) <= x"1122_3344";
        write_axi_lite(net, AXIM, addr(0), x"2233_4455", AXI_RESP_SLVERR, x"F");
        check_axi_lite(net, AXIM, addr(0), AXI_RESP_OKAY, x"1122_3344", "0 - REG_RO failed.");

        wait until rising_edge(clk);
        regs_s2m(1) <= x"XXXX_XXXX";
        write_axi_lite(net, AXIM, addr(1), x"3344_5566", AXI_RESP_OKAY, x"F");
        read_axi_lite(net, AXIM, addr(1), AXI_RESP_SLVERR, data);
        wait until rising_edge(clk);
        check(regs_m2s(1) = x"3344_5566", "1 - REG_WO failed.");

        wait until rising_edge(clk);
        regs_s2m(2) <= x"XXXX_XXXX";
        write_axi_lite(net, AXIM, addr(2), x"4455_6677", AXI_RESP_OKAY, x"F");
        check_axi_lite(net, AXIM, addr(2), AXI_RESP_OKAY, x"4455_6677", "2 - REG_RW sw failed.");
        wait until rising_edge(clk);
        check(regs_m2s(2) = x"4455_6677", "2 - REG_RW hw failed.");

        wait until rising_edge(clk);
        regs_s2m(3) <= x"XXXX_XXXX";
        write_axi_lite(net, AXIM, addr(3), x"5566_7788", AXI_RESP_OKAY, x"F");
        wait until rising_edge(clk);
        wait until rising_edge(clk);
        wait for CLK_TO_Q;
        check(regs_m2s(3) = x"5566_7788", "3 - REG_WP hw assert failed.");
        wait until rising_edge(clk);
        wait for CLK_TO_Q;
        check(regs_m2s(3) = G_RST_VALS(3), "3 - REG_WP hw de-assert failed.");
        read_axi_lite(net, AXIM, addr(3), AXI_RESP_SLVERR, data);

        wait until rising_edge(clk);
        regs_s2m(4) <= x"6677_8899";
        write_axi_lite(net, AXIM, addr(4), x"7788_99AA", AXI_RESP_OKAY, x"F");
        wait until rising_edge(clk);
        wait until rising_edge(clk);
        wait for CLK_TO_Q;
        check(regs_m2s(4) = x"7788_99AA", "4 - REG_RWP hw assert failed.");
        wait until rising_edge(clk);
        wait for CLK_TO_Q;
        check(regs_m2s(4) = G_RST_VALS(4), "4 - REG_RWP hw de-assert failed.");
        check_axi_lite(net, AXIM, addr(4), AXI_RESP_OKAY, x"6677_8899", "4 - REG_RWP sw read failed.");

        wait until rising_edge(clk);
        regs_s2m(5) <= x"0000_0000";
        write_axi_lite(net, AXIM, addr(5), x"0000_0000", AXI_RESP_OKAY, x"F");
        check_axi_lite(net, AXIM, addr(5), AXI_RESP_OKAY, x"0000_0000", "5 - REG_RW1C read 0 failed.");
        wait until rising_edge(clk);
        regs_s2m(5) <= x"1111_1111";
        wait until rising_edge(clk);
        regs_s2m(5) <= x"0000_0000";
        wait until rising_edge(clk);
        wait until rising_edge(clk);
        check_axi_lite(net, AXIM, addr(5), AXI_RESP_OKAY, x"1111_1111", "5 - REG_RW1C read 1 failed.");
        write_axi_lite(net, AXIM, addr(5), x"0000_1111", AXI_RESP_OKAY, x"F");
        check_axi_lite(net, AXIM, addr(5), AXI_RESP_OKAY, x"1111_0000", "5 - REG_RW1C read 2 failed.");
        write_axi_lite(net, AXIM, addr(5), x"FFFF_0000", AXI_RESP_OKAY, x"F");
        check_axi_lite(net, AXIM, addr(5), AXI_RESP_OKAY, x"0000_0000", "5 - REG_RW1C read 3 failed.");

      end if;

      info("Test done");

    end loop;

    test_runner_cleanup(runner);

  end process;

  -- Watchdog
  test_runner_watchdog(runner, 100 us);

  -- ---------------------------------------------------------------------------
  clk  <= not clk after CLK_PERIOD / 2;
  srst <= '1', '0' after CLK_PERIOD * 16;

  -- ---------------------------------------------------------------------------
  u_axil_regs : entity work.axil_regs
  generic map (
    G_NUM_REGS => G_NUM_REGS,
    G_MODES    => G_MODES,
    G_RST_VALS => G_RST_VALS
  )
  port map (
    clk      => clk,
    srst     => srst,
    s_axil   => axil,
    regs_s2m => regs_s2m,
    regs_m2s => regs_m2s,
    regs_rdp => regs_rdp,
    regs_wrp => regs_wrp
  );

  -- ---------------------------------------------------------------------------
  u_bfm_axil_mgr : entity work.bfm_axil_mgr
  generic map (
    G_BUS_HANDLE => AXIM
  )
  port map (
    clk    => clk,
    m_axil => axil
  );

end architecture;
