# Contributing to Common MEL

## Prerequisites

Install the following tools for container builds and version control:

- [Podman](https://podman.io/getting-started/installation) (or Docker)
- Git
- GNU Make


Install the following host tools to run Make targets natively:

- CMake 3.15 or newer (required by [`CMakeLists.txt`](CMakeLists.txt))
- A C++20 compiler such as `g++` or `clang++` (matching `cxx_std_20` in [`CMakeLists.txt`](CMakeLists.txt))
- `ctest` (included with CMake and invoked by `make test`)
- `cppcheck` (invoked by `make lint` for static analysis of C++ headers)


For containerized verification and continuous integration, [`Containerfile`](Containerfile) defines a multi-stage build on the AlmaLinux builder and micro runtime base images configured in [`Containerfile`](Containerfile) and [`.gitlab-ci.yml`](.gitlab-ci.yml). The `deps` stage installs `epel-release`, `gcc-c++`, `make`, `cmake`, `git`, and `cppcheck`. The `builder` stage runs `make gate` inside `/build`. The `runtime` stage copies `/build/include/` into `/usr/local/include/`.


## Building and testing locally

Common Multi-Function Aperture (MFA) Encapsulation Layer (MEL) uses the root [`Makefile`](Makefile) as its verification entry point. By default, [`Makefile`](Makefile) sets `BUILD_DIR ?= build`, `CMAKE ?= cmake`, `CTEST ?= ctest`, and `CPPCHECK ?= cppcheck`.

```bash
# Run the full verification gate (check and audit) before opening a Merge Request (MR)
make gate

# Run the host verification gate alias
make host-gate

# Run tests and C++ static analysis
make check

# Configure the CMake build tree in build/
make configure

# Configure and build the CMake targets
make build
make all

# Build and run CTest suites when tests/ is populated
make test

# Run cppcheck static analysis across include/
make lint

# Verify that required root governance files exist
make audit

# Remove the build/ directory
make clean
```

| Target | Command / behavior |
|---|---|
| `make gate` | Runs `check` (`test` and `lint`) and `audit`. Run this target before opening an MR. |
| `make host-gate` | Alias for `make gate`. |
| `make check` | Runs `test` and `lint`. |
| `make configure` | Configures the CMake build directory (`cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON`). |
| `make build` / `make all` | Runs `configure` and builds the CMake targets (`cmake --build build --parallel`). |
| `make test` | Runs `build`. If `tests/` exists and is non-empty, runs `ctest --test-dir build --output-on-failure`. Otherwise, prints `No tests found. Skipping tests.`. |
| `make lint` | Runs `configure`, then runs `cppcheck --enable=warning,style,performance,portability --check-level=exhaustive --error-exitcode=1 --language=c++ --suppress=syntaxError --suppress=returnByReference -I include/` across all `.h` and `.hpp` files under `include/`. |
| `make audit` | Verifies that `LICENSE` (or `LICENSE.md`), `INTENT.md`, `README.md`, and `CONTRIBUTING.md` exist at the repository root. |
| `make clean` | Removes the `build` directory (`rm -rf build`). |


### Containerized verification and image builds

Run Podman with [`Containerfile`](Containerfile) to verify changes in the container environment or build the runtime image:

```bash
# Build the builder stage and run make gate inside the container
podman build --target builder -t common-mel-builder:local -f Containerfile .

# Build the multi-stage runtime image containing /usr/local/include/mel
podman build -t common-mel -f Containerfile .
```


## Code style and testing guidelines

### Code style and linting

- Keep `mel` as a C++20 header-only `INTERFACE` library in [`CMakeLists.txt`](CMakeLists.txt). Place public headers under `include/mel/library/` in `namespace ams::iface::mel`.
- Begin every header file (`.h` or `.hpp`) with `#pragma once`.
- Keep all headers self-contained and warning-free under `make lint` (`cppcheck` with `--enable=warning,style,performance,portability --check-level=exhaustive --error-exitcode=1`).
- Mark value-returning getters and query methods `[[nodiscard]]` and `const`. Add `noexcept` to non-throwing overrides such as `std::exception::what()`.
- Document classes, enumerations, functions, and member fields with Doxygen comments (`/// @class`, `/// @enum`, `/// @brief`, `/// @Required`, `/// @Optional`, and `///<`).


### Testing guidelines

- Test observable behavior, value semantics, and error types (`Error`, `ErrorOr`, and `RequestFor`) rather than internal implementation details.
- If you add C++ unit tests under `tests/`, register them with CTest in [`CMakeLists.txt`](CMakeLists.txt). `make test` automatically runs `ctest --test-dir build --output-on-failure` when `tests/` is non-empty.
- Do not grep source code, logs, or command output as test assertions.
- Do not test file existence or repository directory structure in C++ unit tests.
- Cover one logical concept per test with a descriptive name.


## Merge request guidelines

Before opening an MR, verify the following items:

1. **Full gate passes:** Run `make gate`. Confirm that `check` (`test` and `lint`) and `audit` succeed.
2. **Static analysis is clean:** Run `make lint`. Confirm that `cppcheck` reports zero errors across `include/`.
3. **Container build succeeds:** If you modify headers, build files, or [`Containerfile`](Containerfile), run `podman build -t common-mel -f Containerfile .`.
4. **Documentation is updated:** If you change public interfaces or build workflows, update [`README.md`](README.md), [`include/README.md`](include/README.md), and Doxygen comments.
5. **Commit messages are clear:** Describe what changed and why.


On merge requests and the default branch, the CI pipeline ([`.gitlab-ci.yml`](.gitlab-ci.yml) via `ci-components/hwsk-service`) runs these stages:

- Builds `amd64` and `arm64` builder images (`build-builder-amd64` and `build-builder-arm64`) with content-addressable base caching.
- Runs `make gate` in the `validate` stage (`validate-amd64` and `validate-arm64`).
- Builds `amd64` and `arm64` runtime images (`build-runtime-amd64` and `build-runtime-arm64`).
- Runs container scanning, secret detection, Static Application Security Testing (SAST), and Infrastructure as Code (IaC) SAST in the `security` stage.
- Assembles multi-architecture builder and runtime manifests (`manifest-builder` and `manifest-runtime`).
- Generates CycloneDX Software Bill of Materials (SBOM) artifacts (`sbom-amd64` and `sbom-arm64`).


All required CI jobs must pass before merge.


## Licensing

Common MEL is licensed under the Apache License 2.0. See [`LICENSE`](LICENSE) and [`INTENT.md`](INTENT.md).


`make audit` verifies that `LICENSE` (or `LICENSE.md`), `INTENT.md`, `README.md`, and `CONTRIBUTING.md` exist at the repository root.
