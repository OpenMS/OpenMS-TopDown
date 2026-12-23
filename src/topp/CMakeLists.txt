# Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
# SPDX-License-Identifier: BSD-3-Clause
#
# --------------------------------------------------------------------------
# $Maintainer: Timo Sachsenberg $
# $Authors: Timo Sachsenberg $
# --------------------------------------------------------------------------

project("OpenMS_TopDown_TOPP")

#------------------------------------------------------------------------------
# The TOPP tools of this repository, built from <Name>.cpp like those of the OpenMS core
# (src/topp/CMakeLists.txt there). executables.cmake declares each tool with
# openms_topp_tool(), which appends it to TOPP_TOOLS and records its category; the
# registry is generated from those declarations in src/CMakeLists.txt.
#------------------------------------------------------------------------------
include(executables.cmake)
foreach(i ${TOPP_TOOLS})
  add_executable(${i} ${i}.cpp)
  ## the TOPP tool framework (TOPPBase), which brings OpenMS::OpenMS
  target_link_libraries(${i} OpenMSTopDown OpenMS::OpenMS_CLI)
  openms_add_executable_compiler_flags(${i})
  ## The tools allocate from many threads at once. On Windows the default process heap serializes such
  ## allocations on one lock, so most threads wait; the segment heap does not. MSVC merges this manifest
  ## into the default manifest of the tools. Output is unchanged; only the allocator differs.
  if(MSVC)
    target_sources(${i} PRIVATE "${OPENMS_HOST_DIRECTORY}/cmake/Windows/FLASH_segment_heap.manifest")
  endif()
  install_tool(${i})
endforeach()
