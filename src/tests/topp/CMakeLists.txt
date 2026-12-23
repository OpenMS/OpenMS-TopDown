# Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
# SPDX-License-Identifier: BSD-3-Clause
#
# --------------------------------------------------------------------------
# $Maintainer: Timo Sachsenberg $
# $Authors: Andreas Bertsch, Chris Bielow, Timo Sachsenberg $
# --------------------------------------------------------------------------

project("OpenMS_TopDown_TOPP_tests")

#------------------------------------------------------------------------------
# Tests of the TOPP tools of this repository (${TOPP_TOOLS}), declared like those of
# the TOPP tools in OpenMS' src/tests/topp/CMakeLists.txt, where they came from.
#
# Naming scheme: TOPP_<tool>_<num>[_out<num>]; a test that checks the output of
# another one with FuzzyDiff DEPENDS on it.
#------------------------------------------------------------------------------

#------------------------------------------------------------------------------
# General settings
#------------------------------------------------------------------------------
set(DATA_DIR_TOPP ${PROJECT_SOURCE_DIR})
set(TESTS_TEMP_DIR "${PROJECT_BINARY_DIR}/tmp_path")
file(MAKE_DIRECTORY "${TESTS_TEMP_DIR}")
## FuzzyDiff of the OpenMS core (src/tests/CMakeLists.txt); empty if there is none
set(DIFF ${OPENMS_FUZZYDIFF} -test -ini ${DATA_DIR_TOPP}/FuzzyDiff.ini)

## the tests that run the tools of this build, and those that run FuzzyDiff of the core
set(_tool_tests)
set(_diff_tests)

#------------------------------------------------------------------------------
# The generated tool registry (TopDown.tsv) has to be something ToolHandler can
# read, and carry every declared tool.
#------------------------------------------------------------------------------
add_test(NAME TOPP_TopDown_tool_registry_is_readable
         COMMAND ${CMAKE_COMMAND}
         -DREGISTRY_FILE=${OPENMS_TOOL_REGISTRY_BUILD_FILE}
         "-DTOOLS=${TOPP_TOOLS}"
         -P "${DATA_DIR_TOPP}/check_tool_registry.cmake")

#------------------------------------------------------------------------------
# -write_ini and -write_ctd of each tool
#------------------------------------------------------------------------------
foreach(i ${TOPP_TOOLS})
  add_test(NAME "TOPPWRITEINI_${i}" COMMAND ${i} -test -write_ini "${TESTS_TEMP_DIR}/${i}.tmp.ini")
  add_test(NAME "TOPPWRITEINI_${i}_SectionName" COMMAND ${CMAKE_COMMAND} -DNAME=${i} -DFILE=${TESTS_TEMP_DIR}/${i}.tmp.ini -P "${DATA_DIR_TOPP}/check_ini.cmake")
  set_tests_properties("TOPPWRITEINI_${i}_SectionName" PROPERTIES DEPENDS "TOPPWRITEINI_${i}")
  add_test(NAME "TOPPWRITECTD_${i}" COMMAND ${i} -test -write_ctd "${TESTS_TEMP_DIR}/")
  list(APPEND _tool_tests "TOPPWRITEINI_${i}" "TOPPWRITECTD_${i}")
endforeach()

#------------------------------------------------------------------------------
# FLASHDeconv tests
add_test(NAME "TOPP_FLASHDeconv_1" COMMAND FLASHDeconv -test -in ${DATA_DIR_TOPP}/FLASHDeconv_sample_input.mzML -out ${TESTS_TEMP_DIR}/FLASHDeconv_1.tmp.tsv)
# Currently just testing if the tool runs
# We cannot currently test the correctness of the tsv output
# FuzzyDiff cannot give out tolerances/whitelist for tabular format outputs (.tsv)
# The outputs must not depend on the thread count (spectra deconvolved, and spectrum tsv rows formatted, in parallel; with decoys, the
# noise-decoy carries replayed per spectrum): one thread against four, the latter with OpenMP thread binding (no huge-page re-execution),
# compared byte for byte (the sample input holds MS1 spectra only)
add_test(NAME "TOPP_FLASHDeconv_2" COMMAND FLASHDeconv -test -threads 1 -in ${DATA_DIR_TOPP}/FLASHDeconv_sample_input.mzML -FD:report_FDR -out ${TESTS_TEMP_DIR}/FLASHDeconv_2.tmp.tsv -out_spec1 ${TESTS_TEMP_DIR}/FLASHDeconv_2_ms1.tmp.tsv)
add_test(NAME "TOPP_FLASHDeconv_3" COMMAND FLASHDeconv -test -threads 4 -in ${DATA_DIR_TOPP}/FLASHDeconv_sample_input.mzML -FD:report_FDR -out ${TESTS_TEMP_DIR}/FLASHDeconv_3.tmp.tsv -out_spec1 ${TESTS_TEMP_DIR}/FLASHDeconv_3_ms1.tmp.tsv)
set_tests_properties("TOPP_FLASHDeconv_3" PROPERTIES ENVIRONMENT "OMP_PROC_BIND=true")
add_test(NAME "TOPP_FLASHDeconv_3_out1" COMMAND ${CMAKE_COMMAND} -E compare_files ${TESTS_TEMP_DIR}/FLASHDeconv_3.tmp.tsv ${TESTS_TEMP_DIR}/FLASHDeconv_2.tmp.tsv)
add_test(NAME "TOPP_FLASHDeconv_3_out2" COMMAND ${CMAKE_COMMAND} -E compare_files ${TESTS_TEMP_DIR}/FLASHDeconv_3_ms1.tmp.tsv ${TESTS_TEMP_DIR}/FLASHDeconv_2_ms1.tmp.tsv)
set_tests_properties("TOPP_FLASHDeconv_3_out1" "TOPP_FLASHDeconv_3_out2" PROPERTIES DEPENDS "TOPP_FLASHDeconv_2;TOPP_FLASHDeconv_3")
# -quant (abundances from the raw mass traces, in parallel): the same, one thread against four, on a synthetic run (5 species, 80 MS1 scans)
add_test(NAME "TOPP_FLASHDeconv_4" COMMAND FLASHDeconv -test -threads 1 -quant -in ${DATA_DIR_TOPP}/FLASHQuantConsensus_input1.mzML -out ${TESTS_TEMP_DIR}/FLASHDeconv_4.tmp.tsv -out_spec1 ${TESTS_TEMP_DIR}/FLASHDeconv_4_ms1.tmp.tsv)
add_test(NAME "TOPP_FLASHDeconv_5" COMMAND FLASHDeconv -test -threads 4 -quant -in ${DATA_DIR_TOPP}/FLASHQuantConsensus_input1.mzML -out ${TESTS_TEMP_DIR}/FLASHDeconv_5.tmp.tsv -out_spec1 ${TESTS_TEMP_DIR}/FLASHDeconv_5_ms1.tmp.tsv)
set_tests_properties("TOPP_FLASHDeconv_5" PROPERTIES ENVIRONMENT "OMP_PROC_BIND=true")
add_test(NAME "TOPP_FLASHDeconv_5_out1" COMMAND ${CMAKE_COMMAND} -E compare_files ${TESTS_TEMP_DIR}/FLASHDeconv_5.tmp.tsv ${TESTS_TEMP_DIR}/FLASHDeconv_4.tmp.tsv)
add_test(NAME "TOPP_FLASHDeconv_5_out2" COMMAND ${CMAKE_COMMAND} -E compare_files ${TESTS_TEMP_DIR}/FLASHDeconv_5_ms1.tmp.tsv ${TESTS_TEMP_DIR}/FLASHDeconv_4_ms1.tmp.tsv)
set_tests_properties("TOPP_FLASHDeconv_5_out1" "TOPP_FLASHDeconv_5_out2" PROPERTIES DEPENDS "TOPP_FLASHDeconv_4;TOPP_FLASHDeconv_5")
# -quant with fewer than 3 MS1 spectra (one scan of the run above): no mass traces, Abundance NaN, no abort
add_test(NAME "TOPP_FLASHDeconv_6" COMMAND FLASHDeconv -test -quant -in ${DATA_DIR_TOPP}/FLASHQuantConsensus_one_scan.mzML -out ${TESTS_TEMP_DIR}/FLASHDeconv_6.tmp.tsv -out_spec1 ${TESTS_TEMP_DIR}/FLASHDeconv_6_ms1.tmp.tsv)
# negative ion mode (-SD:min_charge -1 -SD:max_charge -100) with -quant and the TopFD feature file on the synthetic negative run: one thread
# against four (the outputs hold the input path, so they are not compared with stored files)
add_test(NAME "TOPP_FLASHDeconv_7" COMMAND FLASHDeconv -test -threads 1 -quant -SD:min_charge -1 -SD:max_charge -100 -in ${DATA_DIR_TOPP}/FLASHQuantConsensus_neg_input1.mzML -out ${TESTS_TEMP_DIR}/FLASHDeconv_7.tmp.tsv -out_spec1 ${TESTS_TEMP_DIR}/FLASHDeconv_7_ms1.tmp.tsv -out_feature1 ${TESTS_TEMP_DIR}/FLASHDeconv_7_ms1.tmp.feature)
add_test(NAME "TOPP_FLASHDeconv_8" COMMAND FLASHDeconv -test -threads 4 -quant -SD:min_charge -1 -SD:max_charge -100 -in ${DATA_DIR_TOPP}/FLASHQuantConsensus_neg_input1.mzML -out ${TESTS_TEMP_DIR}/FLASHDeconv_8.tmp.tsv -out_spec1 ${TESTS_TEMP_DIR}/FLASHDeconv_8_ms1.tmp.tsv -out_feature1 ${TESTS_TEMP_DIR}/FLASHDeconv_8_ms1.tmp.feature)
set_tests_properties("TOPP_FLASHDeconv_8" PROPERTIES ENVIRONMENT "OMP_PROC_BIND=true")
add_test(NAME "TOPP_FLASHDeconv_8_out1" COMMAND ${CMAKE_COMMAND} -E compare_files ${TESTS_TEMP_DIR}/FLASHDeconv_8.tmp.tsv ${TESTS_TEMP_DIR}/FLASHDeconv_7.tmp.tsv)
add_test(NAME "TOPP_FLASHDeconv_8_out2" COMMAND ${CMAKE_COMMAND} -E compare_files ${TESTS_TEMP_DIR}/FLASHDeconv_8_ms1.tmp.tsv ${TESTS_TEMP_DIR}/FLASHDeconv_7_ms1.tmp.tsv)
add_test(NAME "TOPP_FLASHDeconv_8_out3" COMMAND ${CMAKE_COMMAND} -E compare_files ${TESTS_TEMP_DIR}/FLASHDeconv_8_ms1.tmp.feature ${TESTS_TEMP_DIR}/FLASHDeconv_7_ms1.tmp.feature)
set_tests_properties("TOPP_FLASHDeconv_8_out1" "TOPP_FLASHDeconv_8_out2" "TOPP_FLASHDeconv_8_out3" PROPERTIES DEPENDS "TOPP_FLASHDeconv_7;TOPP_FLASHDeconv_8")
# Expected outputs on real data: a short window of an E. coli lysate (Eclip_1480, Orbitrap Eclipse; MS1 3845-3880 s, MS2 3858-3868 s,
# each spectrum cut to its most intense peaks, 1500 for MS1 and 500 for MS2): MS1 and MS2 deconvolution, MS1 features (whose masses
# are the precursor masses) and the files for TopPIC. The outputs hold the input file name as it is given, so the input is copied into
# the directory of the test outputs first and the tool runs there. Numbers have to agree to 1e-7 (relative; 0.5 mDa at 5 kDa) or 1e-6
# (absolute), much stricter than FuzzyDiff.ini (1 %): a changed value fails, and so does a number written with fewer digits. The
# expected files were written with one thread, the tests run with four. The MS1 spectrum table (out2) holds scores and signal-to-noise
# ratios written with six significant digits, whose last digit depends on the platform (compiler and C library); there a difference
# of one unit in the last written digit is accepted (2e-5 relative or 2e-6 absolute).
add_test(NAME "TOPP_FLASHDeconv_9_copy" COMMAND ${CMAKE_COMMAND} -E copy ${DATA_DIR_TOPP}/FLASHTnT_1_input.mzML ${TESTS_TEMP_DIR}/FLASHTnT_1_input.mzML)
set_tests_properties("TOPP_FLASHDeconv_9_copy" PROPERTIES FIXTURES_SETUP FLASH_lysate_input)
add_test(NAME "TOPP_FLASHDeconv_9"
  COMMAND FLASHDeconv -test -threads 4 -in FLASHTnT_1_input.mzML -out FLASHDeconv_9.tmp.tsv -out_spec1 FLASHDeconv_9_ms1.tmp.tsv -out_msalign1 FLASHDeconv_9_tmp_ms1.msalign -out_msalign2 FLASHDeconv_9_tmp_ms2.msalign -out_feature1 FLASHDeconv_9_tmp_ms1.feature -out_mzml FLASHDeconv_9_deconv.tmp.mzML
  WORKING_DIRECTORY ${TESTS_TEMP_DIR})
set_tests_properties("TOPP_FLASHDeconv_9" PROPERTIES FIXTURES_REQUIRED FLASH_lysate_input FIXTURES_SETUP FLASH_lysate_deconv)
if(OPENMS_FUZZYDIFF)
  add_test(NAME "TOPP_FLASHDeconv_9_out1" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHDeconv_9.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHDeconv_9_output.tsv)
  add_test(NAME "TOPP_FLASHDeconv_9_out2" COMMAND ${DIFF} -ratio 1.00002 -absdiff 0.000002 -in1 ${TESTS_TEMP_DIR}/FLASHDeconv_9_ms1.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHDeconv_9_ms1_output.tsv)
  add_test(NAME "TOPP_FLASHDeconv_9_out3" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHDeconv_9_tmp_ms1.msalign -in2 ${DATA_DIR_TOPP}/FLASHDeconv_9_output_ms1.msalign)
  add_test(NAME "TOPP_FLASHDeconv_9_out4" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHDeconv_9_tmp_ms2.msalign -in2 ${DATA_DIR_TOPP}/FLASHDeconv_9_output_ms2.msalign)
  add_test(NAME "TOPP_FLASHDeconv_9_out5" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHDeconv_9_tmp_ms1.feature -in2 ${DATA_DIR_TOPP}/FLASHDeconv_9_output_ms1.feature)
  set_tests_properties("TOPP_FLASHDeconv_9_out1" "TOPP_FLASHDeconv_9_out2" "TOPP_FLASHDeconv_9_out3" "TOPP_FLASHDeconv_9_out4" "TOPP_FLASHDeconv_9_out5" PROPERTIES DEPENDS "TOPP_FLASHDeconv_9")
endif()

#------------------------------------------------------------------------------
# FLASHTnT and FLASHAnnotator tests: expected outputs, numbers to 1e-7 (relative) or 1e-6 (absolute), four threads (expected files
# written with one). FLASHTnT_input.fasta: 301 E. coli proteins (the 5 identified in the lysate window, 295 others identified in the
# whole run, and AqpZ) with shuffled decoys (DecoyDatabase, no cleavage, seed 1).
#  1: one step from the raw mzML of FLASHDeconv_9 (deconvolved inside): PrSMs, proteoforms and tags
#  2: two steps, the deconvolved mzML of FLASHDeconv_9 with -in_raw: the same PrSMs and proteoforms as 1
#  3: -native on one native spectrum of AqpZ (EThcD; b y c z)
add_test(NAME "TOPP_FLASHTnT_1" COMMAND FLASHTnT -test -threads 4 -in ${DATA_DIR_TOPP}/FLASHTnT_1_input.mzML -db ${DATA_DIR_TOPP}/FLASHTnT_input.fasta -ion_type b y -out_prsm ${TESTS_TEMP_DIR}/FLASHTnT_1_prsm.tmp.tsv -out_pro ${TESTS_TEMP_DIR}/FLASHTnT_1_pro.tmp.tsv -out_tag ${TESTS_TEMP_DIR}/FLASHTnT_1_tag.tmp.tsv)
if(OPENMS_FUZZYDIFF)
  add_test(NAME "TOPP_FLASHTnT_1_out1" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHTnT_1_prsm.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHTnT_1_prsm_output.tsv)
  add_test(NAME "TOPP_FLASHTnT_1_out2" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHTnT_1_pro.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHTnT_1_pro_output.tsv)
  add_test(NAME "TOPP_FLASHTnT_1_out3" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHTnT_1_tag.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHTnT_1_tag_output.tsv)
  set_tests_properties("TOPP_FLASHTnT_1_out1" "TOPP_FLASHTnT_1_out2" "TOPP_FLASHTnT_1_out3" PROPERTIES DEPENDS "TOPP_FLASHTnT_1")
endif()
add_test(NAME "TOPP_FLASHTnT_2" COMMAND FLASHTnT -test -threads 4 -in ${TESTS_TEMP_DIR}/FLASHDeconv_9_deconv.tmp.mzML -in_raw ${DATA_DIR_TOPP}/FLASHTnT_1_input.mzML -db ${DATA_DIR_TOPP}/FLASHTnT_input.fasta -ion_type b y -out_prsm ${TESTS_TEMP_DIR}/FLASHTnT_2_prsm.tmp.tsv -out_pro ${TESTS_TEMP_DIR}/FLASHTnT_2_pro.tmp.tsv)
set_tests_properties("TOPP_FLASHTnT_2" PROPERTIES FIXTURES_REQUIRED FLASH_lysate_deconv)
if(OPENMS_FUZZYDIFF)
  add_test(NAME "TOPP_FLASHTnT_2_out1" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHTnT_2_prsm.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHTnT_1_prsm_output.tsv)
  add_test(NAME "TOPP_FLASHTnT_2_out2" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHTnT_2_pro.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHTnT_1_pro_output.tsv)
  set_tests_properties("TOPP_FLASHTnT_2_out1" "TOPP_FLASHTnT_2_out2" PROPERTIES DEPENDS "TOPP_FLASHTnT_2")
endif()
add_test(NAME "TOPP_FLASHTnT_3" COMMAND FLASHTnT -test -threads 4 -in ${DATA_DIR_TOPP}/FLASHTnT_3_input.mzML -db ${DATA_DIR_TOPP}/FLASHTnT_input.fasta -ion_type b y c z -native -out_prsm ${TESTS_TEMP_DIR}/FLASHTnT_3_prsm.tmp.tsv -out_pro ${TESTS_TEMP_DIR}/FLASHTnT_3_pro.tmp.tsv)
if(OPENMS_FUZZYDIFF)
  add_test(NAME "TOPP_FLASHTnT_3_out1" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHTnT_3_prsm.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHTnT_3_prsm_output.tsv)
  add_test(NAME "TOPP_FLASHTnT_3_out2" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHTnT_3_pro.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHTnT_3_pro_output.tsv)
  set_tests_properties("TOPP_FLASHTnT_3_out1" "TOPP_FLASHTnT_3_out2" PROPERTIES DEPENDS "TOPP_FLASHTnT_3")
endif()
#  4: the scoring model shipped in share/OpenMS/TOPDOWN is found and read (the outputs are not compared)
add_test(NAME "TOPP_FLASHTnT_4" COMMAND FLASHTnT -test -threads 4 -in ${DATA_DIR_TOPP}/FLASHTnT_1_input.mzML -db ${DATA_DIR_TOPP}/FLASHTnT_input.fasta -ion_type b y -scoring_model default -out_prsm ${TESTS_TEMP_DIR}/FLASHTnT_4_prsm.tmp.tsv -out_pro ${TESTS_TEMP_DIR}/FLASHTnT_4_pro.tmp.tsv)
# FLASHAnnotator: the PrSMs of FLASHTnT_1 annotated on the raw spectra (fragment isotope envelopes at every charge)
add_test(NAME "TOPP_FLASHAnnotator_1" COMMAND FLASHAnnotator -test -threads 4 -in ${DATA_DIR_TOPP}/FLASHTnT_1_input.mzML -in_prsm ${DATA_DIR_TOPP}/FLASHTnT_1_prsm_output.tsv -ion_type b y -out ${TESTS_TEMP_DIR}/FLASHAnnotator_1.tmp.tsv -out_annotation ${TESTS_TEMP_DIR}/FLASHAnnotator_1_annotation.tmp.tsv)
if(OPENMS_FUZZYDIFF)
  add_test(NAME "TOPP_FLASHAnnotator_1_out1" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHAnnotator_1.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHAnnotator_1_output.tsv)
  add_test(NAME "TOPP_FLASHAnnotator_1_out2" COMMAND ${DIFF} -ratio 1.0000001 -absdiff 0.000001 -in1 ${TESTS_TEMP_DIR}/FLASHAnnotator_1_annotation.tmp.tsv -in2 ${DATA_DIR_TOPP}/FLASHAnnotator_1_annotation_output.tsv)
  set_tests_properties("TOPP_FLASHAnnotator_1_out1" "TOPP_FLASHAnnotator_1_out2" PROPERTIES DEPENDS "TOPP_FLASHAnnotator_1")
endif()

list(APPEND _tool_tests
  "TOPP_FLASHDeconv_1"
  "TOPP_FLASHDeconv_2"
  "TOPP_FLASHDeconv_3"
  "TOPP_FLASHDeconv_4"
  "TOPP_FLASHDeconv_5"
  "TOPP_FLASHDeconv_6"
  "TOPP_FLASHDeconv_7"
  "TOPP_FLASHDeconv_8"
  "TOPP_FLASHDeconv_9"
  "TOPP_FLASHTnT_1"
  "TOPP_FLASHTnT_2"
  "TOPP_FLASHTnT_3"
  "TOPP_FLASHTnT_4"
  "TOPP_FLASHAnnotator_1"
)
if(OPENMS_FUZZYDIFF)
  list(APPEND _diff_tests
    "TOPP_FLASHDeconv_9_out1"
    "TOPP_FLASHDeconv_9_out2"
    "TOPP_FLASHDeconv_9_out3"
    "TOPP_FLASHDeconv_9_out4"
    "TOPP_FLASHDeconv_9_out5"
    "TOPP_FLASHTnT_1_out1"
    "TOPP_FLASHTnT_1_out2"
    "TOPP_FLASHTnT_1_out3"
    "TOPP_FLASHTnT_2_out1"
    "TOPP_FLASHTnT_2_out2"
    "TOPP_FLASHTnT_3_out1"
    "TOPP_FLASHTnT_3_out2"
    "TOPP_FLASHAnnotator_1_out1"
    "TOPP_FLASHAnnotator_1_out2"
  )
endif()

openms_topdown_test_environment(${_tool_tests})
if(_diff_tests)
  ## FuzzyDiff is a tool of the core: no tool registry of this build
  openms_topdown_test_environment(NO_REGISTRY ${_diff_tests})
endif()
