#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 Damián Búho <damian.buho@proton.me>
#
# SPDX-License-Identifier: MIT

set -eo pipefail

# Pins setup-go-build: compile jobs follow the memory cap per job, bounded by NUMPROCS, at least one.
_sandbox="$(mktemp --directory)"
trap 'rm --recursive --force "${_sandbox}"' EXIT

# Prints the GOFLAGS setup-go-build exports for NUMPROCS, MEMTOTAL_KB, a per-job budget and an inherited GOFLAGS, detectors stubbed on PATH.
goflags_for() {
  echo "NUMPROCS=$1" > "${_sandbox}/detect-cpu-count"
  echo "MEMTOTAL_KB=$2" > "${_sandbox}/detect-memory"
  PATH="${_sandbox}:${PATH}" B19_BUILD_JOB_MEMORY_KB="${3:-3145728}" GOFLAGS="${4:-}" \
    bash -c 'trap "echo \"\${GOFLAGS}\"" EXIT; . b19-i18n; . setup-go-build >/dev/null 2>&1'
}

b19-assert equals "GO" "-p=1" "$(goflags_for 16 1048576)"
b19-assert equals "GO" "-p=1" "$(goflags_for 16 6291455)"
b19-assert equals "GO" "-p=2" "$(goflags_for 16 6291456)"
b19-assert equals "GO" "-p=2" "$(goflags_for 16 8388608)"
b19-assert equals "GO" "-p=4" "$(goflags_for 4 12582912)"
b19-assert equals "GO" "-p=4" "$(goflags_for 4 1073741824)"
b19-assert equals "GO" "-p=1" "$(goflags_for 1 1073741824)"
b19-assert equals "GO" "-p=4" "$(goflags_for 16 8388608 2097152)"
b19-assert equals "GO" "-mod=mod -p=2" "$(goflags_for 16 8388608 3145728 -mod=mod)"
b19-assert equals "GO" "-p=7" "$(goflags_for 16 8388608 3145728 -p=7)"

echo "OK: setup-go-build sizes compile jobs from memory and NUMPROCS"
