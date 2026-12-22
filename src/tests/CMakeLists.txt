# Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
# SPDX-License-Identifier: BSD-3-Clause
#
# --------------------------------------------------------------------------
# $Maintainer: Timo Sachsenberg $
# $Authors: Timo Sachsenberg $
# --------------------------------------------------------------------------

project("OpenMS_TopDown_tests")

#------------------------------------------------------------------------------
# The tests (ENABLE_TOPP_TESTING): the class tests and TOPP tests moved from the OpenMS
# core, -write_ini/-write_ctd, and a check of the generated tool registry.
#
# FuzzyDiff comes from the OpenMS core (OPENMS_TOPP_BIN_DIR); without it the tests that
# compare output files are left out with a message.
#------------------------------------------------------------------------------

#------------------------------------------------------------------------------
# The run-time environment of every test that runs a tool of this build tree against
# the OpenMS core:
#  - OPENMS_TOOL_REGISTRY_PATH: the tool registry of the core does not list the tools,
#    and TOPPBase refuses to start an unregistered tool. Not set when the core's
#    share/OpenMS/TOOLS already holds a TopDown.tsv (this add-on installed into that
#    prefix): the tools would then be registered twice, which ToolHandler rejects. This
#    is decided when configuring: reconfigure after installing this add-on into (or
#    removing it from) the core's prefix.
#  - OPENMS_DATA_PATH: the last place libOpenMS looks for share/OpenMS, so it only
#    matters where the core is not at its compiled-in prefix (Windows, a relocated SDK).
#  - PATH (Windows): the DLLs of the core.
#------------------------------------------------------------------------------
if(EXISTS "${OPENMS_DATA_DIR}/TOOLS/TopDown.tsv")
  message(STATUS "The OpenMS installation already holds the tool registry of OpenMS-TopDown (${OPENMS_DATA_DIR}/TOOLS/TopDown.tsv): "
                 "the tests run the tools with that registry instead of the one of this build.")
  set(_topdown_test_registry "")
else()
  set(_topdown_test_registry "${OPENMS_TOOL_REGISTRY_BUILD_DIR}")
endif()
set(OPENMS_TOPDOWN_TEST_REGISTRY_PATH "${_topdown_test_registry}" CACHE INTERNAL "OPENMS_TOOL_REGISTRY_PATH of the tests")
unset(_topdown_test_registry)

# openms_topdown_test_environment([NO_REGISTRY] <test>...)
# Sets the environment above on the given tests. The tests must be added with
# add_test(NAME ...) in the calling directory. NO_REGISTRY leaves out
# OPENMS_TOOL_REGISTRY_PATH, for tests that run only TOPP tools of the core (FuzzyDiff).
function(openms_topdown_test_environment)
  cmake_parse_arguments(PARSE_ARGV 0 _arg "NO_REGISTRY" "" "")
  set(_env "OPENMS_DATA_PATH=${OPENMS_DATA_DIR}")
  if(OPENMS_TOPDOWN_TEST_REGISTRY_PATH AND NOT _arg_NO_REGISTRY)
    list(APPEND _env "OPENMS_TOOL_REGISTRY_PATH=${OPENMS_TOPDOWN_TEST_REGISTRY_PATH}")
  else()
    ## not one inherited from the environment of ctest either (e.g. exported for running the
    ## build tree by hand): it would register the tools a second time
    set_property(TEST ${_arg_UNPARSED_ARGUMENTS} APPEND PROPERTY ENVIRONMENT_MODIFICATION "OPENMS_TOOL_REGISTRY_PATH=unset:")
  endif()
  set_property(TEST ${_arg_UNPARSED_ARGUMENTS} APPEND PROPERTY ENVIRONMENT ${_env})
  if(WIN32)
    ## no RPATH: the DLLs of the core are found through PATH
    set_property(TEST ${_arg_UNPARSED_ARGUMENTS} APPEND PROPERTY ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:${OPENMS_BIN_DIR}"
      "PATH=path_list_prepend:${OPENMS_LIB_DIR}")
  endif()
endfunction()

## FuzzyDiff of the core, used by the tests that compare output files
set(OPENMS_FUZZYDIFF "${OPENMS_TOPP_BIN_DIR}/FuzzyDiff${CMAKE_EXECUTABLE_SUFFIX}")
if(NOT EXISTS "${OPENMS_FUZZYDIFF}")
  set(OPENMS_FUZZYDIFF "")
  message(STATUS "FuzzyDiff not found in OPENMS_TOPP_BIN_DIR='${OPENMS_TOPP_BIN_DIR}': "
                 "the tests that compare output files are left out.")
endif()

## FuzzyDiff runs without the registry of this build (NO_REGISTRY, src/tests/topp), so the
## registry of its own installation cannot clash with TopDown.tsv.

#------------------------------------------------------------------------------
# The tests of the classes in src/openms_topdown and of the TOPP tools
#------------------------------------------------------------------------------
add_subdirectory(class_tests)
add_subdirectory(topp)
