################################################################################
# File : clock.xdc
# Auth : David Gussler
# ==============================================================================
# Shrikebyte VHDL Library - https://github.com/shrikebyte/sblib
# Copyright (C) Shrikebyte, LLC
# Licensed under the Apache 2.0 license, see LICENSE for details.
# ==============================================================================
# Trial synthesis clock constraint
################################################################################

# 250 MHz pushes Artix-7 to its limmit. Would be great if all modules could
# pass this stringent timing requirement. We want sblib modules to be as simple
# as possible to integrate into a larger design, meaning they should never be a
# timing bottleneck.
create_clock -period 4.000 -name clk [get_ports *clk]
