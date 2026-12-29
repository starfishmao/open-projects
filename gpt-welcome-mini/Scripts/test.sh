#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
for suite in check stream; do
  xcrun swiftc -module-cache-path "$PWD/build/cache" Sources/{Art,Readiness}.swift "Tests/$suite.swift" -o "build/$suite"
  "build/$suite"
done
