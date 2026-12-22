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
- The conventions (layout, CMake, CI, packaging) follow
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
├── cmake/                     # find_openms, find_dependencies (Boost, Eigen, CRoaring), install and
│                              # package macros; Windows/ (NSIS script of the installer), MacOSX/
│                              # (signing, notarization), Modules/ (Distribution file of the macOS installer)
├── tools/ci/                  # dependency scripts, payload.py, test_installed.sh,
│                              # nightly_report.sh (the issues of failed nightly runs)
└── .github/                   # CI: openms-core action (provides the OpenMS core), build, workflows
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
- **CI core**: pushes and pull requests build OpenMS `develop` from source
  (`.github/actions/openms-core`, `DEFAULT_MODE: source`; `OPENMS_CORE_DEFAULT_REF` in
  `.github/workflows/test.yml`). The release workflow uses the published SDK and installer, so
  it only works with an OpenMS that no longer contains the top-down tools. The SDK brings no
  Boost or Eigen; on Windows the input `headers` of the dependencies action installs them.
- **Packages** link CRoaring statically from the fetched sources and carry no build directory in
  their RUNPATH (`OPENMS_TOPDOWN_RELOCATABLE`, implied by every `PACKAGE_TYPE`).
- **Nightly failures**: a failed scheduled run of `.github/workflows/nightly.yml`, or one
  dispatched by OpenMS, opens an issue (one per kind: the source build against OpenMS develop,
  the publishing on the OpenMS nightly) assigned to the logins in the repository variable
  `NIGHTLY_FAILURE_ASSIGNEES` (default `timosachsenberg`); further failures comment on it, the
  next successful run closes it (`tools/ci/nightly_report.sh`). A job that runs out of time
  counts as failed. A `workflow_dispatch`, a dispatch with `client_payload.ref` and runs in forks
  report nothing.
- **Publishing**: `.github/workflows/release.yml` builds against the SDK of one archive folder
  (`nightly/<date>` on the `openms-core-nightly` dispatch, `release/X.Y.Z` for a tag `vX.Y.Z`)
  and uploads the Linux payloads (with documentation) and the Windows/macOS installers to
  `/OpenMSInstaller/<channel>/<folder>/` and the documentation to
  `/Documentation/<channel>/<folder>/html-topdown` (needs the `ARCHIVE_RRSYNC_*` secrets; the
  macOS installer is signed and notarized with the `APPLE_*` secrets, otherwise signed ad hoc).
  It never touches the `latest` links of the archive. A pull request that changes the packaging
  runs it against `nightly/latest` as a dry run, without uploads.
- **Installers** (`PACKAGE_TYPE` `nsis`, `pkg`) are add-ons to the OpenMS installer of the same
  version and install into its folder, like those of OpenMS-TOPP-GUI and OpenMS-MetaProSIP. The
  Windows uninstaller must stay `uninstall-<name>.exe`: the OpenMS uninstaller runs every
  `uninstall-*.exe` of its folder before it removes the core. Each published installer has a
  record `<installer>.json` with the sha256 of the OpenMS installer whose SDK it was built
  against.

## Guidelines

- When CI tests fail, always investigate the root cause first before patching reference files or
  test expectations. Never bulk-replace expected values or regenerate test outputs as a first approach.
- Prefer existing APIs of OpenMS over new helpers.
- Keep PR descriptions up to date with the current state of the PR.
