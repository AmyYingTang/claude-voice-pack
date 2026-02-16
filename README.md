# 🎀 Claude Code Voice Pack

给 Claude Code 加上语音反馈！任务完成、需要你确认、或者出错时，用声音提醒你。

> 再也不用一直盯着终端等 Claude 干完活了 ✨

## 快速开始

```bash
# 1. 克隆到本地
git clone <repo> ~/.claude-voice-pack
cd ~/.claude-voice-pack

# 2. 生成默认音频（需要 macOS）
chmod +x generate-sounds.sh play.sh play-post-tool.sh voice-pack
./generate-sounds.sh

# 3. 安装 hooks 并启用
./voice-pack install
./voice-pack on
```

重启 Claude Code 即可生效。

## 使用

在终端里：

```bash
./voice-pack list              # 查看所有音色包和状态
./voice-pack use <pack>        # 切换音色包
./voice-pack preview [pack]    # 试听音色包
./voice-pack test complete     # 测试某个事件的音效
./voice-pack off               # 暂时关闭
./voice-pack on                # 重新开启
./voice-pack uninstall         # 卸载 hooks
```

在 Claude Code 里（安装时会自动添加 `/voice` 命令）：

```
/voice list
/voice use leijun
/voice off
/voice on
/voice test complete
```

## 工作原理

利用 Claude Code 的 [Hooks 机制](https://docs.anthropic.com/en/docs/claude-code/hooks)，在特定生命周期事件发生时执行自定义脚本：

```
Claude Code 事件          →  Hook 触发         →  脚本
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
任务完成 (Stop)           →  Stop hook         →  play.sh → 播放 complete/ 下的随机音频
等待确认 (Notification)   →  Notification hook →  play.sh → 播放 notification/ 下的随机音频
工具出错 (PostToolUse)    →  PostToolUse hook  →  play-post-tool.sh → 检查结果，失败时播放 error/
```

### 防枯燥机制

每个事件目录下可以放多个音频文件，`play.sh` 会随机选择一个播放，并且避免连续两次播放相同的文件。

## 自定义音色包

默认包用的是 macOS 自带 TTS，音质一般，建议替换成你喜欢的声音。

### 替换默认包的音频

直接把你的音频文件丢进对应目录，覆盖或添加都行：

```bash
# 支持 mp3, wav, aiff, m4a
cp ~/my-sounds/done.mp3   packs/default/complete/01.mp3
cp ~/my-sounds/hey.mp3    packs/default/notification/01.mp3
cp ~/my-sounds/error.mp3  packs/default/error/01.mp3
```

### 创建新的音色包

```bash
mkdir -p packs/my-pack/{complete,notification,error}
# 放入音频文件...
./voice-pack use my-pack
```

### 推荐的 AI 语音服务

默认的 macOS TTS 只是个起步，想要更好的声音可以试试：

- [ElevenLabs](https://elevenlabs.io) — 最自然的 AI 语音，音色选择多
- [OpenAI TTS](https://platform.openai.com/docs/guides/text-to-speech) — `nova` 和 `shimmer` 声音很好听
- [Edge TTS](https://github.com/rany2/edge-tts) — 免费，微软的 TTS，中文声音也很棒

生成后把文件丢进对应目录就行。

## 目录结构

```
claude-voice-pack/
├── play.sh              # 核心播放脚本（被 hooks 调用）
├── play-post-tool.sh    # PostToolUse hook 脚本（检查工具结果，失败时播放 error 音效）
├── voice-pack           # CLI 管理工具
├── config.json          # 配置文件（当前包、开关状态）
├── generate-sounds.sh   # 用 macOS say 生成默认音频
└── packs/
    └── default/         # 默认音色包
        ├── complete/    #   任务完成音效（多个文件 = 随机播放）
        ├── notification/#   需要注意音效
        └── error/       #   出错音效
```

## 卸载

```bash
./voice-pack uninstall   # 移除 hooks
# 然后删除整个目录即可
```

## FAQ

**Q: error 音效什么时候会触发？**
A: 只在工具执行失败时触发（比如 bash 命令返回非零 exit code）。`play-post-tool.sh` 会从 stdin 读取 Claude Code 传入的 JSON，检查执行结果，成功时不会有任何声音。

**Q: 能用中文语音吗？**
A: 可以！macOS 的 `say` 命令支持中文声音（如 Ting-Ting），修改 `generate-sounds.sh` 里的 `-v` 参数即可。或者用 Edge TTS 生成中文音频后直接替换文件。

**Q: 支持 Linux 吗？**
A: 播放脚本支持 Linux（需要 paplay/aplay/mpv），但 `generate-sounds.sh` 需要 macOS。你可以用其他工具生成音频后手动放入目录。

**Q: 怎么加更多音色包？**
A: 在 `packs/` 下新建一个文件夹，按 `complete/`、`notification/`、`error/` 的结构放入音频，然后在 Claude Code 里 `/voice use 你的包名` 就能切换，不需要重启。
