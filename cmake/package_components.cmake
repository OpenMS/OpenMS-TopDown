# Copyright (c) 2002-present, OpenMS Inc. -- EKU Tuebingen, ETH Zurich, and FU Berlin
# SPDX-License-Identifier: BSD-3-Clause
#
# --------------------------------------------------------------------------
# $Maintainer: Timo Sachsenberg $
# $Authors: Timo Sachsenberg $
# --------------------------------------------------------------------------

## The install components of this add-on. The OpenMS core is not part of them.
##   TopDown       FLASHDeconv, FLASHTnT and FLASHAnnotator, their tool registry TopDown.tsv,
##                 the scoring model of FLASHTnT and the licenses
##   doc_topdown   the documentation of the tools (if it was built)
## A combined installer of OpenMS and its add-ons (OpenMS/OpenMS-Distribution) installs
## these components into the core's prefix.

cpack_add_component(${OPENMS_TOPDOWN_COMPONENT}
                DISPLAY_NAME "OpenMS top-down tools"
                DESCRIPTION "FLASHDeconv, FLASHTnT and FLASHAnnotator: deconvolution, proteoform identification and spectrum annotation for top-down proteomics."
                REQUIRED
                )

cpack_add_component(doc_topdown
                DISPLAY_NAME "Documentation of the top-down tools"
                DESCRIPTION "Documentation of FLASHDeconv, FLASHTnT and FLASHAnnotator."
                )
