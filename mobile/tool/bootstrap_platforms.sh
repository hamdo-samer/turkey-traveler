#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ! -d android || ! -d ios ]]; then
  flutter create --platforms=android,ios --org com.turkeytraveler --project-name turkey_traveler_app .
fi
python3 tool/configure_platforms.py
