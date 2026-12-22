docker_image := "docker_developer_environment"

[private]
default:
    @just --list

# Run cargo fmt in check mode
fmt:
    cargo fmt --all -- --check

# Run clippy
clippy:
    cargo clippy --all-targets -- -D warnings

# Check for unused dependencies
shear:
    cargo shear

# Check that the package stays small
diet:
    cargo run -- diet --dry-run --package-size-limit 15KB

# Formatting, lints, unused dependencies and package size, needs cargo-shear
lint: fmt clippy shear diet

# Compile all relevant configurations of feature flags
check:
    cargo check
    cargo check --features dev-support

# Run cargo's own unit tests
unit-tests:
    cargo test --features dev-support

# Run journey-tests
journey-tests:
    cargo build --features dev-support
    ./tests/stateless-journey.sh target/debug/cargo-diet

# Run journey-tests, continuously, needs watchexec
continuous-journey-tests:
    watchexec just journey-tests

# Everything CI runs
tests: lint unit-tests journey-tests check

# Profile the program using callgrind, needs linux or `just interactive-developer-environment-in-docker`
profile:
    cargo build --release
    valgrind --callgrind-out-file=callgrind.profile --tool=callgrind target/release/cargo-diet >/dev/null
    callgrind_annotate --auto=yes callgrind.profile

# Run CLI benchmarks with hyperfine
benchmark:
    cargo build --release
    hyperfine target/release/cargo-diet

# Get a prompt into a docker container with all required tools
interactive-developer-environment-in-docker:
    docker build -t {{docker_image}} - < etc/developer.Dockerfile
    docker run \
        -v ${HOME}/.cargo/registry:/root/.cargo/registry \
        -v ${HOME}/.cargo/git:/root/.cargo/git \
        -v $PWD:/volume -w /volume -it {{docker_image}}
