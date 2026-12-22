# Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
# SPDX-License-Identifier: BSD-3-Clause
#
# --------------------------------------------------------------------------
# $Maintainer: Timo Sachsenberg $
# $Authors: Timo Sachsenberg $
# --------------------------------------------------------------------------

project("OpenMS_TopDown_class_tests")

#------------------------------------------------------------------------------
# The class tests, written with the test framework of OpenMS (component TestFramework of its
# package). An OpenMS installation without it (the OpenMS installers) leaves them out.
#------------------------------------------------------------------------------
if(NOT OpenMS_TestFramework_FOUND)
  message(STATUS "The OpenMS installation has no class-test framework (component TestFramework): the class tests are left out.")
  return()
endif()

set(CF_OPENMS_TEST_DATA_PATH "${CMAKE_CURRENT_SOURCE_DIR}/data/")
configure_file(include/OpenMS/test_config.h.in "${CMAKE_CURRENT_BINARY_DIR}/include/OpenMS/test_config.h")

set(_class_tests
  FLASHAnnotatorAlgorithm_test
  FLASHDeconvAlgorithm_test
  FLASHDeconvFeatureFile_test
  FLASHDeconvSpectrumFile_test
  FLASHTnTCandidateRanker_test
  MassFeatureTrace_test
  MassLadderAlgorithm_test
  ProteoformDatabase_test
  TopDownHelperClasses_ProForma_test
  TopDownHelperClasses_test
  TopDownIsobaricQuantification_test
)
foreach(_test IN LISTS _class_tests)
  add_executable(${_test} source/${_test}.cpp)
  target_include_directories(${_test} PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/include")
  target_link_libraries(${_test} PRIVATE OpenMSTopDown OpenMS::OpenMSTestSupport)
  openms_add_executable_compiler_flags(${_test})
  add_test(NAME ${_test} COMMAND ${_test})
endforeach()
openms_topdown_test_environment(NO_REGISTRY ${_class_tests})
