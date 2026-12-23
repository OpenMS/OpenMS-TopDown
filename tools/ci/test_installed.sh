#!/usr/bin/env bash
# Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
# SPDX-License-Identifier: BSD-3-Clause
#
# --------------------------------------------------------------------------
# $Maintainer: Timo Sachsenberg $
# $Authors: Timo Sachsenberg $
# --------------------------------------------------------------------------
#
# Tests the top-down tools as installed into an OpenMS prefix: the TOPP tests FLASHDeconv_9,
# FLASHTnT_1 and FLASHAnnotator_1 of src/tests/topp/CMakeLists.txt (same inputs, reference files
# and FuzzyDiff tolerances), run with the installed executables, tool registry and scoring model
# and the FuzzyDiff of the installed core, in a clean environment (no OPENMS_* variables, no
# LD_LIBRARY_PATH): what a user of the installation gets.
#
#   test_installed.sh <prefix> <fixtures>
#     <prefix>    the installation prefix (e.g. /usr), with the tools, bin/FuzzyDiff
#                 and share/OpenMS/TOOLS/*.tsv
#     <fixtures>  src/tests/topp of this repository (inputs, reference files, FuzzyDiff.ini)
set -euo pipefail
shopt -s nullglob

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <prefix> <fixtures>" >&2
  exit 2
fi
prefix=$1
fixtures=$2

tools=(FLASHDeconv FLASHTnT FLASHAnnotator)
registry_dir="$prefix/share/OpenMS/TOOLS"
for t in "${tools[@]}" FuzzyDiff; do
  if [[ ! -x "$prefix/bin/$t" ]]; then
    echo "ERROR: $prefix/bin/$t is not installed (or not executable)" >&2
    exit 1
  fi
done
if [[ ! -f "$registry_dir/TopDown.tsv" ]]; then
  echo "ERROR: the tool registry $registry_dir/TopDown.tsv is not installed" >&2
  exit 1
fi

# exactly one registration of each tool across all registry files: a second one (a core that
# still contains the tools) makes ToolHandler reject every TOPP tool
registries=("$registry_dir"/*.tsv)
for t in "${tools[@]}"; do
  hits=$(awk -F '\t' -v tool="$t" '$1 == tool { n++ } END { print n + 0 }' "${registries[@]}")
  if [[ "$hits" -ne 1 ]]; then
    echo "ERROR: $t is registered $hits times in ${registries[*]}" >&2
    exit 1
  fi
done

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
clean_env=(env -u OPENMS_DATA_PATH -u OPENMS_TOOL_REGISTRY_PATH -u OPENMS_TTD_INTERNAL_PATH -u LD_LIBRARY_PATH)

run() { "${clean_env[@]}" "$prefix/bin/$1" -test "${@:2}"; }
# compare <output> <reference>: numbers to 1e-7 (relative) or 1e-6 (absolute)
compare() {
  run FuzzyDiff -ini "$fixtures/FuzzyDiff.ini" -ratio 1.0000001 -absdiff 0.000001 -in1 "$1" -in2 "$fixtures/$2"
}

# the outputs hold the input file name as it is given
cp "$fixtures/FLASHTnT_1_input.mzML" .
run FLASHDeconv -threads 4 -in FLASHTnT_1_input.mzML -out deconv.tsv
compare deconv.tsv FLASHDeconv_9_output.tsv

run FLASHTnT -threads 4 -in FLASHTnT_1_input.mzML -db "$fixtures/FLASHTnT_input.fasta" -ion_type b y \
  -out_prsm prsm.tsv -out_pro pro.tsv
compare prsm.tsv FLASHTnT_1_prsm_output.tsv
compare pro.tsv FLASHTnT_1_pro_output.tsv

run FLASHAnnotator -threads 4 -in FLASHTnT_1_input.mzML -in_prsm "$fixtures/FLASHTnT_1_prsm_output.tsv" -ion_type b y \
  -out annotated.tsv
compare annotated.tsv FLASHAnnotator_1_output.tsv

echo "The tools installed in $prefix reproduce the reference files."
