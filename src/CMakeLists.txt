# Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
# SPDX-License-Identifier: BSD-3-Clause
#
# --------------------------------------------------------------------------
# $Maintainer: Timo Sachsenberg $
# $Authors: Timo Sachsenberg $
# --------------------------------------------------------------------------

project("OpenMS_TopDown_src")

#------------------------------------------------------------------------------
# The algorithms and file formats: a static library that the tools and class tests link and
# that is not installed
#------------------------------------------------------------------------------
add_subdirectory(openms_topdown)

#------------------------------------------------------------------------------
# The TOPP tools
#------------------------------------------------------------------------------
# Declarations accumulate in the cache, so drop what an earlier configure of this build
# directory left behind before any tool is declared.
openms_reset_topp_tools()
add_subdirectory(topp)

#------------------------------------------------------------------------------
# The tool registry of this add-on, TopDown.tsv, generated from the
# openms_topp_tool() declarations of src/topp. It is installed into
# share/OpenMS/TOOLS next to the registry of the OpenMS core (OpenMS.tsv);
# ToolHandler reads every *.tsv it finds there.
#------------------------------------------------------------------------------
openms_write_tool_registry("${OPENMS_TOOL_REGISTRY_BUILD_FILE}")
openms_install_tool_registry("${OPENMS_TOOL_REGISTRY_BUILD_FILE}" COMPONENT ${OPENMS_TOPDOWN_COMPONENT})

#------------------------------------------------------------------------------
# The shared data (the scoring model of FLASHTnT): next to the tools of the build tree in the
# layout of an installation, and installed into the share/OpenMS of the core
#------------------------------------------------------------------------------
file(COPY "${OPENMS_HOST_DIRECTORY}/share/OpenMS/TOPDOWN" DESTINATION "${OPENMS_HOST_BINARY_DIRECTORY}/share/OpenMS")
install(DIRECTORY "${OPENMS_HOST_DIRECTORY}/share/OpenMS/TOPDOWN"
  DESTINATION "${INSTALL_SHARE_DIR}"
  COMPONENT ${OPENMS_TOPDOWN_COMPONENT})

#------------------------------------------------------------------------------
# Tests
#------------------------------------------------------------------------------
if(ENABLE_TOPP_TESTING)
  add_subdirectory(tests)
endif()
