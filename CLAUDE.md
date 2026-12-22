# OpenMS-TopDown Development

The TOPP tools FLASHDeconv, FLASHTnT and FLASHAnnotator, an add-on built against an installed OpenMS
of the same version and installed into its prefix. See `AGENTS.md`.

- Build folder: `OpenMS-TopDown-build/`
- Configure: `cmake -S . -B OpenMS-TopDown-build -G Ninja -DCMAKE_PREFIX_PATH="<OpenMS prefix or SDK>"`
- Build: `cmake --build OpenMS-TopDown-build -j$(nproc)`
- Test: `ctest --test-dir OpenMS-TopDown-build --output-on-failure`
- Docs: `cmake --build OpenMS-TopDown-build --target doc` (needs doxygen; output in `doc/html-topdown/`)

## Guidelines

- When CI tests fail, always investigate the root cause first before patching reference files or test expectations.
- Changes that need a change in OpenMS (API, tool registry, install layout) need a PR in OpenMS/OpenMS first.
- Keep PR descriptions up to date with the current state of the PR.
