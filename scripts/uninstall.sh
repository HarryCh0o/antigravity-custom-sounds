#!/usr/bin/env bash
set -euo pipefail

PLUGIN_NAME="antigravity-custom-sounds"
TARGET_DIR="${HOME}/.gemini/config/plugins/${PLUGIN_NAME}"

if [[ -d "${TARGET_DIR}" ]]; then
  rm -rf "${TARGET_DIR}"
  echo "Uninstalled ${PLUGIN_NAME} from ${TARGET_DIR}"
else
  echo "Plugin directory not found: ${TARGET_DIR} (already uninstalled)"
fi
