# OpenMS-TopDown

The [OpenMS](https://github.com/OpenMS/OpenMS) tools for top-down proteomics:

- **FLASHDeconv** deconvolves the spectra (MS1 and MS2) and traces the masses to features,
- **FLASHTnT** identifies proteoforms from sequence tags matched against a protein database,
- **FLASHAnnotator** annotates the identified spectra on the raw data.

Up to OpenMS 3.6 they were part of OpenMS itself; they now live in this repository as an
**add-on**, like [OpenMS-TOPP-GUI](https://github.com/OpenMS/OpenMS-TOPP-GUI) and
[OpenMS-MetaProSIP](https://github.com/OpenMS/OpenMS-MetaProSIP):

- they are built against an **installed OpenMS of the same version** (an OpenMS built from
  source and installed, or the OpenMS SDK), and
- they are installed **into the OpenMS prefix** (the same `bin/` and `share/OpenMS`), with their
  own tool registry `share/OpenMS/TOOLS/TopDown.tsv` next to the core's `OpenMS.tsv` and the
  scoring model of FLASHTnT in `share/OpenMS/TOPDOWN`.

`src/openms_topdown` holds the algorithms and file formats, a static library that is not
installed. The spectral deconvolution itself (`SpectralDeconvolution`, `DeconvolvedSpectrum`,
`PeakGroup`, `FLASHHelperClasses`) stays in OpenMS, where NucleicAcidSearchEngine uses it too.

The file history was imported from OpenMS (`git log --follow src/topp/FLASHDeconv.cpp` goes
back to 2019).

## Building

Requirements: CMake 3.24+, Ninja (or pass another generator to `-G`), a C++23 compiler (the minimum
versions of OpenMS) and an OpenMS installation of the version in `CMakeLists.txt` that does
**not** contain these tools itself (OpenMS after the move), Boost 1.81+ and Eigen 3.4+ (headers
only). CRoaring 4.7+ is fetched when it is not installed.

```bash
cmake -S . -B ../OpenMS-TopDown-build -G Ninja \
      -DCMAKE_PREFIX_PATH="<OpenMS prefix or SDK>" \
      -DOPENMS_TOPP_BIN_DIR="<OpenMS installation with TOPP tools>/bin"
```

```bash
cmake --build ../OpenMS-TopDown-build -j
```

```bash
ctest --test-dir ../OpenMS-TopDown-build --output-on-failure
```

`OPENMS_TOPP_BIN_DIR` points to the TOPP tools of the core; the tests use its `FuzzyDiff`.
It defaults to the `bin/` of the OpenMS installation. The SDK has no TOPP tools: the
tests that compare output files are then left out (with a message), the others still run. The
class tests need the class-test framework, which the SDK and an installation from source have.

### Installing

```bash
cmake --install ../OpenMS-TopDown-build --prefix <the OpenMS prefix>
```

Install into the prefix of the OpenMS installation it was built against: libOpenMS finds
the shared data and the tool registry relative to the executable.

### Runtime payload

CI on Linux x64 publishes the artifact `TopDown-payload-Linux-X64` (`tools/ci/payload.py`), which
OpenMS-Distribution can install instead of building the tools again: the install component
`TopDown` (executables, tool registry, scoring model, licenses), stripped, and a JSON file with the
commit, the file inventory and the core it was built against. Before it is uploaded, CI installs
it into the prefix of that core and reproduces reference files with it
(`tools/ci/test_installed.sh`). Packages and installers are not built yet.

### Documentation

With doxygen installed, the target `doc` builds the documentation of the tools
(`<build>/doc/html-topdown/index.html`), linked to the OpenMS documentation through the
tag file of the core (`OPENMS_DOXYGEN_TAGFILE`).

It is not published yet; `--help` links the place it is meant for, `html-topdown/` next to the
OpenMS documentation of the same version.

## Usage

```bash
FLASHDeconv -in run.mzML -out features.tsv -out_spec1 ms1.tsv -out_spec2 ms2.tsv
```

```bash
FLASHTnT -in run.mzML -db proteins_with_decoys.fasta -out_prsm prsms.tsv -out_pro proteoforms.tsv
```

`--help` lists the main parameters of a tool, `--helphelp` all of them.

## License

BSD 3-Clause, as OpenMS (see [LICENSE](LICENSE)).
