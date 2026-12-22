// Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
// SPDX-License-Identifier: BSD-3-Clause
//
// --------------------------------------------------------------------------
// $Maintainer: Timo Sachsenberg $
// $Authors: Timo Sachsenberg $
// --------------------------------------------------------------------------

#pragma once

#include <OpenMS/CONCEPT/VersionInfo.h>

#include <string>

namespace OpenMS::TopDown
{
  /// The documentation page of @p tool_name. The tools of this repository are not part of the OpenMS documentation (the default of
  /// TOPPBase::getDocumentationURL()) but next to that of the same version: html-topdown/ beside html/.
  inline std::string documentationURL(const std::string& tool_name)
  {
    const VersionInfo::VersionDetails ver = VersionInfo::getVersionStruct();
    const std::string folder = ver.pre_release_identifier.empty() ? "release/" + std::to_string(ver.version_major) + "." + std::to_string(ver.version_minor) + "."
                                                                      + std::to_string(ver.version_patch)
                                                                  : std::string("nightly/latest");
    return "https://www.openms.de/doxygen/" + folder + "/html-topdown/TOPP_" + tool_name + ".html";
  }
} // namespace OpenMS::TopDown
