#!/bin/sh
set -eu
here=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH='' cd -- "$here/vendor/opentitan" && pwd)
build=$(mktemp -d)
trap 'rm -r -- "$build"' EXIT
verilator --binary --timing --assert --top-module tb_spi_host_fsm \
    --timescale 1ns/1ps --Mdir "$build/obj" -j 2 -Wno-fatal \
    -I"$root/hw/ip/prim/rtl" \
    "$root/hw/ip/prim/rtl/prim_util_pkg.sv" \
    "$root/hw/ip/prim_generic/rtl/prim_flop_en.sv" \
    "$root/hw/ip/spi_host/rtl/spi_host_cmd_pkg.sv" \
    "$root/hw/ip/spi_host/rtl/spi_host_fsm.sv" "$here/tb_spi_host_fsm.sv" \
    > "$build/build.log" 2>&1 || { cat "$build/build.log"; exit 1; }
"$build/obj/Vtb_spi_host_fsm"
