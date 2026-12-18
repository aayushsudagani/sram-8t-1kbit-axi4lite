#!/usr/bin/env bash
# Run both testbenches with Icarus Verilog. Usage: bash run_sim.sh
set -euo pipefail
cd "$(dirname "$0")"
BUILD=$(mktemp -d); trap 'rm -rf "$BUILD"' EXIT
iverilog -g2012 -s tb_mem_axi_top -o "$BUILD/basic" rtl/*.v tb/tb_basic.v
vvp -n "$BUILD/basic"
iverilog -g2012 -s tb_mem_axi_full -o "$BUILD/full" rtl/*.v tb/tb_mem_axi_full.v
vvp -n "$BUILD/full" | tee "$BUILD/log"
grep -q '^PASS' "$BUILD/log"
