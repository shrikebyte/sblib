# Shrikebyte VHDL Library

[![test](https://github.com/shrikebyte/sblib/actions/workflows/test.yaml/badge.svg)](https://github.com/shrikebyte/sblib/actions/workflows/test.yaml)

This repository holds Shrikebyte's modular VHDL library.

## Getting Started

### Get the Source Code

This repository is hosted on [GitHub](https://github.com/shrikebyte/sblib) and can be directly cloned using this command:

`git clone https://github.com/shrikebyte/sblib.git`

### Install Project Tools

- HDL Registers
- VHDL Style Guide
- VUnit
- NVC
- Vivado (optional)

#### Install Python Tools

Python tools are automatically installed in a venv as part of the makefile flow.

#### Install NVC

NVC is an open-source VHDL simulator.

The latest version can be compiled from source and manually installed from here:

```sh
git clone https://github.com/nickg/nvc.git
```

Alternatively, a pre-compiled release can be downloaded from [Github](https://github.com/nickg/nvc/releases), however, this is a rapidly evolving project so compiling the most up-to-date code yourself is recommended.

#### Install Vivado

Vivado can optionally be used to synthesize each module in out-of-context mode. This is useful for checking preliminary timing and utilization results after making changes to a module.

### Test

Run the following command to start the simulation regression. It will run the sub-tests in parallel, making full use of all the available CPU cores.

```sh
make sim
```

Run the following command to start the trial synthesis regression. By default, this sequentially synthesizes each module defined in `scripts/synth.tcl`. Multiple parallel synthesis runs is a potential TODO feature.

For quickly checking the results of just a single module, the `SYNTH` environment variable may be set.

```sh
# Run all sequentially
make synth

# Run a single
make synth SYNTH=axis_arb
```

## Directory Structure

```text
├── build/              # Build outputs (not version controlled)
│   ├── regs_out/       # Generated register-file outputs
│   └── vivado_out/     # Vivado trial synthesis outputs
├── trial_syn/          # Trial synthesis wrappers for complex-generic modules
├── scripts/            # Build, simulation, and synthesis scripts
├── src/                # Synthesizable source code
│   └── <category>/     # Functional category (e.g., axis, bus, dsp)
│       ├── cnstr/      # Vivado constraints (other tool support TBD)
│       ├── hdl/        # VHDL source files
│       └── regs/       # Register-file TOML definitions
└── test/               # Simulation testbenches
    └── <category>/     # Testbenches grouped by category
```

## Release Process

This project uses Github actions to manage releases. Once a new version of the
code is ready to be deployed:

1. Run `make style-fix` from the repo's root to run the code style tool over
   the new code. This ensures style consistency across the codebase without
   the need for manual code reviews.
2. Update the version number at the top of the [Makefile](Makefile), following
   Semantic Versioning.
3. Update the [changelog](CHANGELOG.md) with a summary the changes for the
   release.
4. Add, commit, and push the changes using git.
5. Run the following command, which triggers a Github action to create a new git
   tag and Github release.

   `make release`

### Versioning

This project uses [Semantic Versioning](http://semver.org/).
For a list of available versions and the design change history see the
[changelog](CHANGELOG.md).

Semantic versioning shall be used with respect to the module's HDL interfaces.
A major changes breaks at least one module interface. A minor change can add
a new interface and/or feature to a module without breaking compatibility.
A patch change fixes a bug without breaking compatibility.
