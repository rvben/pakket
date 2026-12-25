.PHONY: build release test lint fmt check clean install release-patch release-minor release-major \
	nix-fmt-check nix-eval nix-shell-smoke nix-check msrv

# Minimum supported Rust version, read from Cargo.toml.
MSRV := $(shell sed -n 's/^rust-version = "\(.*\)"/\1/p' Cargo.toml)

build:
	cargo build

release:
	cargo build --release

test:
	cargo test

lint:
	cargo fmt -- --check
	cargo clippy -- -D warnings

fmt:
	cargo fmt

check: lint test

clean:
	cargo clean

nix-fmt-check:
	nix fmt -- --check flake.nix nix/*.nix

# Evaluate every supported platform without building during evaluation.
nix-eval:
	nix flake check --all-systems --no-build --no-update-lock-file --option allow-import-from-derivation false

# Smoke-test the development shell.
nix-shell-smoke:
	nix develop --command bash -euc 'cargo --version; rustc --version; cargo nextest --version; test -d "$$RUST_SRC_PATH"'

# Build and test the native packages.
nix-check:
	nix flake check --print-build-logs --no-update-lock-file

install: release
	cp target/release/pakket ~/.local/bin/pakket

release-patch:
	vership bump patch

release-minor:
	vership bump minor

release-major:
	vership bump major

msrv:
	cargo +$(MSRV) check --locked --all-targets
