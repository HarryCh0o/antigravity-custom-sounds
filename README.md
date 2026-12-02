# Antigravity Custom Sounds

为 **Google Antigravity** 替换自定义提示音的轻量级插件与钩子配置，支持按不同场景分别播放自定义 `.wav` 音频，告别难听的默认通知音。

## 功能特性

- **分场景独立提示音**：
  | 触发场景 | Hook 事件 | 默认音效文件 | 说明 |
  | :--- | :--- | :--- | :--- |
  | **对话 / 任务完成** | `Stop` (`NO_TOOL_CALL`) | `sounds/codex_notification.wav` | 每轮回复正常完成时播放；手动取消 (`USER_CANCELED`) 时保持静音 |
  | **需要你做选择** | `PreToolUse` (`ask_question`) | `sounds/cut2-request.wav` | Agent 弹出选择题窗口等待你确认时播放 |
- **原生 Antigravity 插件格式**：内置 `plugin.json`、`hooks.json` 与插件图标，安装后可直接在 Antigravity 的 **Skills & Customizations** 界面一键开启或关闭。
- **零外部依赖**：Windows 使用系统自带 `PowerShell + Media.SoundPlayer`，macOS 使用 `afplay`，Linux 使用 `paplay` / `aplay`。
- **轻松替换音频**：只需替换 `sounds/` 下的 `.wav` 文件，或在安装脚本中传入你自己的音频路径。

---

## 目录结构

```text
antigravity-custom-sounds/
├── plugin.json                  # Antigravity 插件清单
├── hooks.json                   # Windows 开箱即用 Hook 配置
├── assets/
│   └── logo.svg                 # 插件图标
├── sounds/
│   ├── codex_notification.wav   # 默认：对话完成提示音
│   ├── cut2-request.wav         # 默认：需要做选择提示音
│   ├── codex-classic.wav        # 备选：Codex 经典提示音
│   └── Windows Notify.wav       # 备选：Windows 系统通知音
├── scripts/
│   ├── install.ps1              # Windows 一键安装脚本
│   ├── uninstall.ps1            # Windows 一键卸载脚本
│   ├── test-sounds.ps1          # Windows 本地试听与校验脚本
│   ├── install.sh               # macOS / Linux 一键安装脚本
│   └── uninstall.sh             # macOS / Linux 一键卸载脚本
├── LICENSE
└── README.md
```

---

## 快速安装

### Windows（PowerShell）

1. 克隆仓库并运行安装脚本：

   ```powershell
   git clone https://github.com/HarryCh0o/antigravity-custom-sounds.git
   cd antigravity-custom-sounds
   powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
   ```

   也可以在安装时直接指定你自己的 `.wav` 音频：

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 `
     -StopSound "C:\path\to\your-done.wav" `
     -AskSound  "C:\path\to\your-choice.wav"
   ```

2. 测试钩子与声音播放：

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\test-sounds.ps1
   ```

### macOS / Linux

```bash
git clone https://github.com/HarryCh0o/antigravity-custom-sounds.git
cd antigravity-custom-sounds
chmod +x scripts/install.sh scripts/uninstall.sh
./scripts/install.sh
```

> 可传入自定义音频路径：`./scripts/install.sh /path/to/done.wav /path/to/choice.wav`

### 关闭 Antigravity 默认提示音（推荐）

为避免新旧提示音同时响起，请关闭默认声音：
- 打开 Antigravity 左下角 **Settings → Notifications**，关闭内置提示音；
- 在 Windows 上，如果想保留桌面横幅弹窗仅静音，可在 **设置 → 系统 → 通知 → Antigravity** 中关闭「允许通知播放声音」。

---

## 自定义你的提示音

1. **直接使用内置备选音效**：仓库的 `sounds/` 目录下额外附带了 `codex-classic.wav`（Codex 经典提示音）和 `Windows Notify.wav`（Windows 系统通知音），可在安装时通过 `-StopSound` / `-AskSound` 直接选用。
2. **提取其他软件或系统自带的提示音**：如果你喜欢某款软件或操作系统自带的提示音，可以直接进入该软件的安装/资源目录（例如 Windows 系统音效位于 `C:\Windows\Media\`），搜索 `.wav` 文件并将喜欢的音频拷贝出来即可直接使用。
3. **自行裁剪音频**：建议准备 **0.5 ～ 2 秒** 的 `.wav` 音频（PCM WAV 播放延迟最低）。如需从长音频中截取片段，可用 `ffmpeg`：
   ```bash
   ffmpeg -i input.mp3 -ss 00:00:12 -to 00:00:14 -af "afade=t=in:d=0.03,afade=t=out:st=1.7:d=0.3" output.wav
   ```
4. **热替换生效**：将新音频覆盖 `~/.gemini/config/plugins/antigravity-custom-sounds/sounds/` 下对应的 `.wav` 文件（保持文件名不变），无需重启即可立即生效。

---

## 卸载

- **Windows**：
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
  ```
- **macOS / Linux**：
  ```bash
  ./scripts/uninstall.sh
  ```
- 或直接在 Antigravity 的 **Skills & Customizations** 页面中禁用 / 卸载 `Custom Notification Sounds`。

---

## 已知限制

- Antigravity 当前开放的生命周期钩子事件为 `SessionStart`、`PreToolUse`、`PostToolUse`、`PreInvocation`、`PostInvocation`、`Stop`，尚未提供独立的「工具权限审批弹窗（PermissionRequest）」事件，因此本插件目前针对 **对话完成 (`Stop`)** 和 **选择题提问 (`ask_question`)** 两个可精准区分的场景提供自定义音效。

## License

[MIT](./LICENSE)
