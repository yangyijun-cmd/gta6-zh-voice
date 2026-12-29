# plugin/ · 安装器与配置模板

本目录只保存轻量运行文件，**不包含** `zh-voice.pack`（约 2.16 GiB，通过 Releases 的 7z 压缩包分发）。

| 文件 | 说明 |
|---|---|
| `install.ps1` | 安装 / 卸载脚本 v3 |
| `uninstall.ps1` | 卸载入口（调用 `install.ps1 -Uninstall`） |
| `vicki-voice.ini.template` | `vicki-voice.ini` 模板，`archive=` 留空由安装器填写 |
| `一键安装.bat` | 双击安装（`-Live -Interactive`） |
| `一键卸载.bat` | 双击卸载 |
| `version.json` | 当前版本与配音包元数据 |

## 常用命令

```powershell
# 正式启用
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Live

# 指定 story000.rpf
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Live -Archive "D:\...\pack\story000\story000.rpf"

# 试运行（dry_run=1）
powershell -ExecutionPolicy Bypass -File .\install.ps1

# 卸载
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall
```

完整说明见 [`../docs/安装指南.md`](../docs/安装指南.md)。