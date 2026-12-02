#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PLUGIN_NAME="antigravity-custom-sounds"
TARGET_DIR="${HOME}/.gemini/config/plugins/${PLUGIN_NAME}"

STOP_SOUND="${1:-${REPO_ROOT}/sounds/codex_notification.wav}"
ASK_SOUND="${2:-${REPO_ROOT}/sounds/cut2-request.wav}"

echo "Installing ${PLUGIN_NAME} to ${TARGET_DIR} ..."
mkdir -p "${TARGET_DIR}/sounds" "${TARGET_DIR}/assets"

cp "${REPO_ROOT}/plugin.json" "${TARGET_DIR}/plugin.json"
cp "${REPO_ROOT}/assets/logo.svg" "${TARGET_DIR}/assets/logo.svg"
cp "${STOP_SOUND}" "${TARGET_DIR}/sounds/codex_notification.wav"
cp "${ASK_SOUND}" "${TARGET_DIR}/sounds/cut2-request.wav"

if [[ "$(uname -s)" == "Darwin" ]]; then
  PLAY_STOP="afplay ./sounds/codex_notification.wav >/dev/null 2>&1 || true"
  PLAY_ASK="afplay ./sounds/cut2-request.wav >/dev/null 2>&1 || true"
else
  PLAY_STOP="(command -v paplay >/dev/null && paplay ./sounds/codex_notification.wav || aplay -q ./sounds/codex_notification.wav) >/dev/null 2>&1 || true"
  PLAY_ASK="(command -v paplay >/dev/null && paplay ./sounds/cut2-request.wav || aplay -q ./sounds/cut2-request.wav) >/dev/null 2>&1 || true"
fi

cat > "${TARGET_DIR}/hooks.json" <<EOF
{
  "antigravity-custom-sounds": {
    "Stop": [
      {
        "type": "command",
        "command": "input=\$(cat); case \"\$input\" in *'\"terminationReason\":\"NO_TOOL_CALL\"'*|'') ${PLAY_STOP} ;; esac; printf '{\"decision\":\"stop\"}\\n'",
        "timeout": 10
      }
    ],
    "PreToolUse": [
      {
        "matcher": "ask_question|ask_user_question",
        "hooks": [
          {
            "type": "command",
            "command": "cat >/dev/null; ${PLAY_ASK}; printf '{\"decision\":\"allow\"}\\n'",
            "timeout": 10
          }
        ]
      }
    ]
  }
}
EOF

echo ""
echo "Installation complete!"
echo "  Plugin folder : ${TARGET_DIR}"
echo "  Stop sound    : codex_notification.wav"
echo "  Choice sound  : cut2-request.wav"
echo ""
echo "Tip: Disable Antigravity's built-in notification sound in Settings -> Notifications to avoid overlapping audio."
