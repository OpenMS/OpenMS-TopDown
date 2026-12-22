# OpenMS-TopDown Agent Notes

This file provides context and instructions for coding agents working on OpenMS-TopDown.
It follows the [AGENTS.md](https://agents.md) standard.

## What this repository is

- The TOPP tools **FLASHDeconv**, **FLASHTnT** and **FLASHAnnotator** with their algorithms, file
  formats, scoring model, tests and test data, moved out of
  [OpenMS/OpenMS](https://github.com/OpenMS/OpenMS) with their history. They register themselves in
  `share/OpenMS/TOOLS/TopDown.tsv`.
- Built against an **installed OpenMS of the same version** (`cmake/find_openms.cmake`) that does not
  contain these tools, and installed **into its prefix** (same `bin/`, `share/OpenMS`).
- The conventions (layout, CMake, CI) follow
  [OpenMS-MetaProSIP](https://github.com/OpenMS/OpenMS-MetaProSIP).

## Repository Layout

```
OpenMS-TopDown/
├── src/
│   ├── openms_topdown/        # algorithms and file formats: static library, not installed
│   ├── topp/                  # the tools, executables.cmake (tool declarations)
│   └── tests/                 # class_tests/ and topp/, each with its data
├── share/OpenMS/TOPDOWN/      # the scoring model of FLASHTnT
├── doc/                       # doxygen setup, main page, ToolDocumenter (generated .cli/.html)
├── cmake/                     # find_openms, find_dependencies (Boost, Eigen, CRoaring), install macros
├── tools/ci/                  # dependency scripts, payload.py, test_installed.sh
└── .github/                   # CI: openms-core action (provides the OpenMS core), build, workflow
```

## Critical Constraints

**NEVER do these things:**
- Change the OpenMS core from here: a change of its API needs a PR in OpenMS/OpenMS first.
- Install or package anything the OpenMS core ships (its libraries, TOPP tools, share data).
- Commit secrets, credentials, or `.env` files
- Skip tests when making code changes

## Gotchas

- **What stays in OpenMS**: `SpectralDeconvolution`, `DeconvolvedSpectrum`, `PeakGroup`,
  `PeakGroupScoring` and `FLASHHelperClasses`, which NucleicAcidSearchEngine and pyOpenMS use too.
- **No `OPENMS_DLLAPI`** on the classes here: the library is static, and on Windows the macro would
  import them from the OpenMS DLL.
- **Internal headers of OpenMS** (`MatrixEigen.h`) are not installed; `MatrixEigenView.h` stands in.
- **`WITH_THERMO_RAW`, `WITH_OPENTIMS`** are compile definitions of the OpenMS package. Without the
  former, `ThermoRawFile.h` is not installed: guard its include.
- **The scoring model** is looked up next to the executable first (`../share/OpenMS`), then in the
  shared data of the core.
- **The tool registry**: running a tool from the build tree needs
  `OPENMS_TOOL_REGISTRY_PATH=<build>/share/OpenMS/TOOLS`; the tests set it.
- **FuzzyDiff** comes from the core (`OPENMS_TOPP_BIN_DIR`); without it the output comparisons are
  left out with a configure message, not failed.

## Guidelines

- When CI tests fail, always investigate the root cause first before patching reference files or
  test expectations. Never bulk-replace expected values or regenerate test outputs as a first approach.
- Prefer existing APIs of OpenMS over new helpers.
- Keep PR descriptions up to date with the current state of the PR.
