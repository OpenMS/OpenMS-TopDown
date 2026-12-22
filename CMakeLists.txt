# Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
# SPDX-License-Identifier: BSD-3-Clause
#
# --------------------------------------------------------------------------
# $Maintainer: Timo Sachsenberg $
# $Authors: Timo Sachsenberg $
# --------------------------------------------------------------------------

#------------------------------------------------------------------------------
# OpenMS-TopDown: the TOPP tools for top-down proteomics (FLASHDeconv, FLASHTnT,
# FLASHAnnotator), an add-on to OpenMS.
#
# Built against an installed OpenMS of the same version (cmake/find_openms.cmake) and
# installed into the same prefix (same bin/ and share/OpenMS), like OpenMS-TOPP-GUI:
# libOpenMS resolves the shared data and the tool registry relative to the executable.
# The tools are registered in share/OpenMS/TOOLS/TopDown.tsv.
#------------------------------------------------------------------------------
cmake_minimum_required(VERSION 3.24 FATAL_ERROR)

## The version of this add-on is that of the OpenMS core it is built against (EXACT).
set(OPENMS_TOPDOWN_VERSION 3.7.0)

get_property(_openms_multi_config GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(NOT _openms_multi_config AND NOT DEFINED CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "Choose the type of build.")
endif()

project("OpenMS_TopDown" VERSION ${OPENMS_TOPDOWN_VERSION} LANGUAGES C CXX) # C: CRoaring, when it is fetched (cmake/find_dependencies.cmake)

list(APPEND CMAKE_MODULE_PATH "${PROJECT_SOURCE_DIR}/cmake/Modules")

if (MINGW OR MSYS)
  message(FATAL_ERROR "MSYS and/or MinGW are not supported! Please use a Visual Studio environment!")
endif()

#------------------------------------------------------------------------------
# Options
#------------------------------------------------------------------------------
option(ENABLE_TOPP_TESTING "Add the tests (class tests, TOPP tests, -write_ini/-write_ctd, tool registry)." ON)
option(ENABLE_DOCS "Add the documentation targets (doc, doc_class_only)." ON)

#------------------------------------------------------------------------------
# Version
#------------------------------------------------------------------------------
set(OPENMS_PACKAGE_VERSION_MAJOR "${PROJECT_VERSION_MAJOR}")
set(OPENMS_PACKAGE_VERSION_MINOR "${PROJECT_VERSION_MINOR}")
set(OPENMS_PACKAGE_VERSION_PATCH "${PROJECT_VERSION_PATCH}")
set(OPENMS_PACKAGE_VERSION "${PROJECT_VERSION}")
message(STATUS "Building OpenMS-TopDown ${OPENMS_PACKAGE_VERSION}")

set(OPENMS_HOST_DIRECTORY "${PROJECT_SOURCE_DIR}")
set(OPENMS_HOST_BINARY_DIRECTORY "${PROJECT_BINARY_DIR}")

#------------------------------------------------------------------------------
# Compiler (the minimum versions and the flags of OpenMS come with its CMake package,
# cmake/find_openms.cmake)
#------------------------------------------------------------------------------
if (NOT CMAKE_CXX_VISIBILITY_PRESET)
  set(CMAKE_CXX_VISIBILITY_PRESET "hidden")
endif()
set(CMAKE_VISIBILITY_INLINES_HIDDEN 1)

option(ENABLE_IPO "Enable interprocedural optimizations (LTO)" OFF)
if(ENABLE_IPO)
  include(CheckIPOSupported)
  check_ipo_supported(RESULT _ipo_supported OUTPUT _ipo_output)
  if(_ipo_supported)
    set(CMAKE_INTERPROCEDURAL_OPTIMIZATION TRUE)
  else()
    message(SEND_ERROR "IPO/LTO is not supported: ${_ipo_output}")
  endif()
endif()

option(ADDRESS_SANITIZER "Enable AddressSanitizer mode (quite slow)." OFF)

#------------------------------------------------------------------------------
# Build system macros
#------------------------------------------------------------------------------
include(${PROJECT_SOURCE_DIR}/cmake/install_macros.cmake)

## The install component of the tools, their registry, their shared data and the licenses
set(OPENMS_TOPDOWN_COMPONENT TopDown)

## The TOPP tools of this repository, declared in src/topp/executables.cmake
set(OPENMS_TOPDOWN_TOOLS FLASHDeconv FLASHTnT FLASHAnnotator)

#------------------------------------------------------------------------------
# Build and install layout: the one of the OpenMS core, so that the tools installed
# into the core's prefix finds the core's libraries, shared data and tool registry.
#------------------------------------------------------------------------------
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")
set(OPENMS_BINARY_DIR "${CMAKE_RUNTIME_OUTPUT_DIRECTORY}")
set(OPENMS_TOOL_REGISTRY_BUILD_DIR "${PROJECT_BINARY_DIR}/share/OpenMS/TOOLS")
set(OPENMS_TOOL_REGISTRY_BUILD_FILE "${OPENMS_TOOL_REGISTRY_BUILD_DIR}/TopDown.tsv")

set(INSTALL_BIN_DIR bin CACHE PATH "Installation directory for executables")
set(INSTALL_SHARE_DIR share/OpenMS CACHE PATH "Installation directory for shared data")
set(INSTALL_DOC_DIR share/doc CACHE PATH "Installation directory for documentation")
if(WIN32)
  set(DEF_INSTALL_LIB_DIR bin)
else()
  set(DEF_INSTALL_LIB_DIR lib)
endif()
set(INSTALL_LIB_DIR ${DEF_INSTALL_LIB_DIR} CACHE PATH "Installation directory of the libraries of the OpenMS core (for the RPATH)")
file(RELATIVE_PATH INSTALL_LIB_PATH_REL_TO_BIN /${INSTALL_BIN_DIR} /${INSTALL_LIB_DIR})

#------------------------------------------------------------------------------
# RPATH: installed into the core's prefix, the tools find the core's libraries next
# to its own bin/ ($ORIGIN/../lib). OPENMS_TOPDOWN_RELOCATABLE=OFF also keeps the
# directories of the linked libraries, so that they run wherever the core is.
#------------------------------------------------------------------------------
option(OPENMS_TOPDOWN_RELOCATABLE "Install the tools without the build machine's library directories in their RPATH." OFF)
if(UNIX)
  if(NOT DEFINED CMAKE_SKIP_BUILD_RPATH)
    set(CMAKE_SKIP_BUILD_RPATH FALSE)
  endif()
  if(NOT DEFINED CMAKE_MACOSX_RPATH)
    set(CMAKE_MACOSX_RPATH TRUE)
  endif()
  if(NOT DEFINED CMAKE_BUILD_WITH_INSTALL_RPATH)
    set(CMAKE_BUILD_WITH_INSTALL_RPATH FALSE)
    set(CMAKE_BUILD_WITH_INSTALL_NAME_DIR FALSE)
  endif()
  if (NOT DEFINED CMAKE_INSTALL_RPATH_USE_LINK_PATH AND NOT OPENMS_TOPDOWN_RELOCATABLE)
    set(CMAKE_INSTALL_RPATH_USE_LINK_PATH TRUE)
  endif()
  if(NOT DEFINED CMAKE_INSTALL_RPATH)
    if (APPLE)
      set(CMAKE_INSTALL_RPATH "@executable_path/${INSTALL_LIB_PATH_REL_TO_BIN}/")
    else()
      set(CMAKE_INSTALL_RPATH "$ORIGIN/${INSTALL_LIB_PATH_REL_TO_BIN}/")
    endif()
  endif()
endif()

if (MSVC)
  if(NOT DEFINED CMAKE_DEBUG_POSTFIX)
    set(CMAKE_DEBUG_POSTFIX "d")
  endif()
endif()

#------------------------------------------------------------------------------
# The OpenMS core (an installation or the SDK of the same version)
#------------------------------------------------------------------------------
include(cmake/find_openms.cmake)
include(cmake/find_dependencies.cmake)

if(ENABLE_DOCS)
  find_package(Doxygen)
endif()

#------------------------------------------------------------------------------
# The library with the algorithms, the tools, their registry and the tests
#------------------------------------------------------------------------------
enable_testing()
add_subdirectory(src)

#------------------------------------------------------------------------------
# Documentation
#------------------------------------------------------------------------------
if(ENABLE_DOCS)
  add_subdirectory(doc)
endif()

#------------------------------------------------------------------------------
# License of this add-on, installed next to the core's
#------------------------------------------------------------------------------
install(FILES "${PROJECT_SOURCE_DIR}/LICENSE"
  DESTINATION ${INSTALL_DOC_DIR}/OpenMS-TopDown
  COMPONENT ${OPENMS_TOPDOWN_COMPONENT}
  RENAME LICENSE.txt
  PERMISSIONS OWNER_WRITE OWNER_READ GROUP_READ WORLD_READ
)

include(cmake/messages.cmake)
