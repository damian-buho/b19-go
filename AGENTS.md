<!--
SPDX-FileCopyrightText: 2026 Damián Búho <damian.buho@proton.me>

SPDX-License-Identifier: MIT
-->

# b19/go

Docker image built on [b19/Ubuntu](../ubuntu/AGENTS.md)

Go toolchain image. Used as builder for many o9s/f5m projects and d9t/go-tools.

## Key facts

- Base: `b19/ubuntu/${B19_UBUNTU_SERIES}` (resolute) — single stage (no separate builder)
- Installed from upstream tarball (not apt)
- No series axis (single image)
- Platforms: amd64, arm64, **riscv64** (only b19 project with riscv64)
- Pinned version: check `.container/base/deps/go/version.deps`
- `mold` linked as `/usr/bin/ld` from a pinned release (`deps/mold/`, `base/post/300-install-mold.sh`); any non-empty `B19_BUILD_DISABLE_MOLD` keeps the system linker

## ENV

- `CGO_ENABLED=0` (default — unusual)
- `GOTOOLCHAIN=local` — always compile with this image’s bundled Go (see `version.deps`); never download the `toolchain`/`go` version pinned in an upstream `go.mod`. Forces our patched Go into every source build and kills build-time toolchain fetches. Fails loud if a project’s `go.mod` needs a newer Go — bump `version.deps` then.
- `GOAMD64=v3` (x86-64-v3 baseline)
- `GOARM64=v8.1,lse,crypto`
- `GORISCV64=rva20u64`
- `GOBIN="/usr/local/bin"` (binaries go to system path)
- `GOCACHE=${XDG_CACHE_HOME}/go-build`, `GOMODCACHE=${XDG_CACHE_HOME}/go-mod`, `GOPATH=${XDG_CACHE_HOME}/go` — consumer Dockerfiles name the first two in cache mounts; m6e binds the host’s `GOCACHE` and `GOMODCACHE` (Go’s default chain when unset) onto them, so host-run and container-run Go share one cache. `GOPATH` stays unmounted and writable, since Go keeps checksum database state in `$GOPATH/pkg/sumdb`
- `B19_GO_CROSS_ARCHES="amd64 arm64 riscv64"` (cross-build target list; overridable per-consumer)
- `B19_BUILD_JOB_MEMORY_KB` (default 3 GiB): the inherited `compile-go/on/150-setup-go-build.i.sh` hook sources `setup-go-build`, which appends `-p=N` to `GOFLAGS` for every later `compile-go` hook: one compile per that much of the cgroup memory cap, at most `NUMPROCS`, at least one. A `-p=` already in `GOFLAGS` is kept

## Dep files

- `go.deps` — packages for `go install` into the current image (declarative)
- `build.go.deps` — packages cross-built for every arch in `B19_GO_CROSS_ARCHES`; output named `<binary>.<arch>` in `${GOBIN}` (e.g. `dasel.amd64`, `dasel.arm64`, `dasel.riscv64`). Used to break OS-layer bootstrap cycles where a downstream consumer needs all-arch binaries from a single-arch builder pass (e.g. `b19/dasel` → `b19/ubuntu`).

## Documentation

- [Available make targets](@docs/MAKEFILE.md)
- [Known caveats and limitations](@docs/caveats.md)
- [Completed features](@docs/done.md)
- [Project fit and alignment](@docs/fit.md)
- [Project goals](@docs/goal.md)
- [Future roadmap](@docs/roadmap.md)
