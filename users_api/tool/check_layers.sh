#!/usr/bin/env bash
cd "$(dirname "$0")/.." || exit 1
violations=$(
  grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart
  grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api
)
if [ -n "$violations" ]; then
  echo "$violations"
  exit 1
fi
exit 0
