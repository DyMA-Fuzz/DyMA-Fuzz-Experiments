#!/bin/bash
if [ $# -ne 1 ]; then
  echo "Please run with arguments ./script <binary list file>"
  echo "We assume each line has a corresponding .yml and .buffers file"
  exit
fi
if [ ! -f $1 ]; then
  echo "Unable to read binary list file $1"
  exit
fi

if [ ! -d $DYMA_INSTALL/Ghidra ]; then
  echo "Environment variable for GHIDRA_SRC is not set to a Ghidra directory"
  exit
fi

if [ ! -f $DYMA_INSTALL/target/release/hail-fuzz ]; then
  echo "Could not find DyMA-Fuzz install. Please ensure DYMA_INSTALL environment variable is set to the install location, and the code is built"
  exit
fi

while read l; do
  if [ ! -f $l.yml ]; then
    echo "No file $l.yml?";
    continue
  fi
  if [ ! -f $l.buffers ]; then
    echo "No file $l.buffers?";
    continue
  fi
  DEBUG_DAMPER=1 ICICLE_ENABLE_SHADOW_STACK=0 DAMPER_BUFFER_IMPORT=$(pwd)/$l.buffers FUZZWARE_CONFIG=$(pwd)/$l.yml WORKDIR=$(pwd)/unit_test_output/$l ICICLE_RESIZE_LOADS=3 COVERAGE_MODE=blockcounts RUN_FOR=5m $DYMA_INSTALL/target/release/hail-fuzz
done < $1
