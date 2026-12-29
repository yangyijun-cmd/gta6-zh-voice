<p align="center">
  <img src="assets/banner.svg" alt="GTA6 中文语音插件 · zh-voice" width="100%">
</p>

<p align="center">
  <a href="#-快速开始"><img alt="版本" src="https://img.shields.io/badge/版本-v1.1.0_免费公开版-ff3d8b"></a>
  <img alt="进包台词" src="https://img.shields.io/badge/进包台词-110,125_句-36d6ff">
  <img alt="全库覆盖率" src="https://img.shields.io/badge/全库覆盖-63.7%25-ffd166">
  <img alt="pack_id" src="https://img.shields.io/badge/pack_id-a6e30874-8b5cf6">
  <img alt="许可" src="https://img.shields.io/badge/许可-MIT_%2B_CC_BY--NC--SA_4.0-22c55e">
</p>

# GTA6 中文语音插件（zh-voice）

> 给 GTA6 PC 版（`story000.rpf`）使用的**中文语音替换 Mod**：把游戏内英文台词在内存中实时替换为本地神经 TTS 生成的中文语音。
> 不改磁盘上的游戏档案、不改可执行代码、不替换宿主模组文件；未命中区间 100% 透传原声。

---

## ✨ 项目亮点

- **中文配音替换**：按台词逐句替换 `story000.rpf` 的语音流，替换发生在运行时读取缓冲中。
- **角色锁声**：每个角色锁定唯一一条“定妆母带”（Qwen3-TTS Base 零样本克隆），同一角色不换声线。
- **单 take，不抽卡**：每个台词槽位只生成一条配音，不做多候选抽取。
- **一键安装 / 卸载**：安装脚本自动探测 `story000.rpf`、备份门控配置，支持一键回滚。
- **可持续扩产**：本地挂机流水线按“听写 → 导演 → 合成 → 装配 → 合包”持续覆盖剩余台词。

## 📊 当前版本

| 项目 | 数值 |
|---|---:|
| 发布版本 | **v1.1.0 免费公开版** |
| 配音包 | `zh-voice.pack`（VVPK v1.0） |
| 进包台词 | **110,125 句**（57 句基础包 + 110,068 句自动批） |
| 全库台词 | 172,861 句 |
| 全库覆盖率 | **63.7%**（按台词；按音频时长 57.9%，77.53 / 133.95 小时） |
| 主线 P0 + P1 | 39,937 / 42,234（**94.6%**，待处理 0） |
| 主线周边 P2 | 16,039 / 16,607（**96.6%**，待处理 0） |
| 其他 P3 | 54,092 / 113,963（**47.5%**，待处理 57,301） |
| 配音包大小 | 2,314,905,600 字节（约 2.16 GiB） |
| 压缩分享包 | `GTA6-zh-voice_v1.1.0_community.7z`（1,773,040,280 字节，约 1.65 GiB，LZMA2 极限无损压缩） |
| `pack_id` | `a6e30874` |
| 构建时间 | 2026-12-29 20:15:48 |
| SHA-256 | `CFF9F7D35A859F3BDBDB61507530003F9A034EE9C7F831AA9ACD0DEA034B4655` |

> 主线 P0 + P1 剩余 2,297 句未进包：`skipped` 1,811 句（无台词/纯音效/槽位装不下等）+ `rejected` 486 句（自动校验未通过，保留原声）。主线周边 P2 已全部处理完（待处理 0），P3 仍余 57,301 句待处理。

## 🎧 试听

`samples/` 目录包含几段不同角色的中文配音试听（来自早期样品，实际进包声线以当前配音包为准）：

- `samples/试听_杰森_J01.mp3`
- `samples/试听_露西娅_L01.mp3`
- `samples/试听_凯特_K01.mp3`
- `samples/试听_卡尔_C01.mp3`

## 🚀 快速开始

### 1. 下载分享包

从本仓库的 **Releases** 下载 `GTA6-zh-voice_v1.1.0_community.7z`（1,773,040,280 字节，约 1.65 GiB），用 7-Zip / WinRAR（或支持 7z 的 Windows 11）解压到任意英文/中文目录。

> 校验压缩包 SHA-256：`8F91E9D360F1812F0BAE494EA4F2B09333BAF57AC920EC833B938FE9F97454EC`。
> 为什么仓库里没有 `zh-voice.pack`？原始配音包已达 2.16 GiB，超过 GitHub 单文件 100 MB 和 Release 单附件 2 GB 限制，也不适合进入 Git 历史。因此发布包使用 **7-Zip LZMA2 极限无损压缩**（512 MB 字典 + solid 模式）压到 1.65 GiB 单附件分发；仓库只保存安装器、文档和打包脚本。

解压后目录应包含：

```text
zh-voice.pack
install.ps1
uninstall.ps1
vicki-voice.ini.template
一键安装.bat
一键卸载.bat
发布说明.md
manifest_v1.1.0.json
SHA256SUMS.txt
samples/
```

### 2. 校验文件（可选但推荐）

```powershell
powershell -ExecutionPolicy Bypass -File .\verify-package.ps1
# 或者手动核对
Get-FileHash .\zh-voice.pack -Algorithm SHA256
# 应为：CFF9F7D35A859F3BDBDB61507530003F9A034EE9C7F831AA9ACD0DEA034B4655
```

### 3. 安装

**方式 A：双击 `一键安装.bat`**（会引导确认 `story000.rpf` 路径）

**方式 B：PowerShell 手动安装（推荐）**

```powershell
# 正式启用：写入 dry_run=0 并打开注入门控
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Live

# 如果自动探测找不到 story000.rpf，手动指定：
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Live -Archive "D:\GTA6\...\pack\story000\story000.rpf"

# 先试运行：只写配置和配音包，dry_run=1，不改人物/门控
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

安装脚本会：

1. 校验 `zh-voice.pack` 的 VVPK 文件头并复制到 `%LOCALAPPDATA%\vodka\mods\zh-voice.pack`；
2. 自动探测并写入 `%LOCALAPPDATA%\vodka\mods\vicki-voice.ini` 的 `archive=`；
3. `-Live` 时备份并打开 `protagonist-swap.ini` 门控：`mod = on`、`vicki_voice = on`、`lucia = vicki`、`lucia_look = 0`；
4. 提示日志检查项。

> ⚠️ 宿主门控三条件缺一不可：`vicki_voice = on` + `mod = on` + **Lucia 使用 `vicki` 身份/外观**。启用中文语音时 Lucia 会显示为宿主模组里的 Vicki，这是 `protagonist-swap` 的机制；在游戏内把 Lucia 改回其他角色会关闭语音替换。

### 4. 验证生效

重启游戏（通过 Americas Launcher / VODKA），打开日志：

```text
%LOCALAPPDATA%\vodka\mods\vicki-voice.log
```

期望看到类似：

```text
PACK ... zh-voice.pack v1.0 id a6e30874 lines 110125 ranges 110125 guards 64 ...
PACK blob crc ok
GUARD 64/64 CRC ok
RANGES 110125/110125 original CRC ok
STATE ARMED
GATE ON
SPLICE ...
```

### 5. 卸载 / 回滚

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall
# 或双击 一键卸载.bat
```

卸载会移除 `vicki-voice.ini`、`zh-voice.pack`、`zh-voice-audio.pack`，并从 `_zhvoice_backup` 恢复安装前的 `protagonist-swap.ini`；`protagonist-swap.dll` 原样保留。

## 📁 仓库结构

```text
gta6-zh-voice/
├─ README.md                 项目主页
├─ CHANGELOG.md              版本更新记录
├─ ROADMAP.md                路线图
├─ CONTRIBUTING.md           贡献指南
├─ CODE_OF_CONDUCT.md        社区行为准则
├─ LICENSE                   代码许可（MIT）
├─ LICENSE-CONTENT.md        文档/译文/配音包许可（CC BY-NC-SA 4.0）
├─ plugin/                   安装器与运行配置模板（轻量文件）
├─ release/                  版本清单、校验值、发布说明
├─ docs/                     安装指南 / 常见问题 / 工作原理 / 已知问题 / 发布流程
├─ scripts/                  打包脚本与校验脚本
├─ samples/                  试听音频
├─ assets/                   项目横幅等静态资源
└─ .github/                  Issue 模板、PR 模板、CI 校验
```

## 🤝 参与贡献

欢迎提交 Bug、翻译/配音校对建议、兼容性反馈和文档改进。开始前请阅读：

- [`CONTRIBUTING.md`](CONTRIBUTING.md)
- [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md)

反馈问题时请附上：版本号 / `pack_id`、`vicki-voice.log` 相关片段、`vicki-voice.ini` 关键行（**不要上传 `story000.rpf` 或任何游戏本体文件**）。

## 🧭 已知问题与路线图

- 当前主线 P0/P1/P2 已处理完（待处理 0），P3 仍在持续补全；当前全库覆盖率 **63.7%**（按音频时长 57.9%），P3 仍余 57,301 句待处理。
- 少量场景存在自动导演说话人标签误分配（如 `girl2` 与 `lucia`、`mia` 与 `lucia`），部分台词会出现同角色换声线；开场已修复 3 句，后续将做场景级复核。
- 部分台词因槽位不足触发 `overflow_passthrough`，会出现中文与原英文混播；主线 P0+P1 有 542 句整句回退原声（保留原声），另有部分已进包台词存在片段回退。
- 需要 `protagonist-swap.dll` 宿主模组；未安装宿主时无法启用语音替换。
- 游戏更新后 `story000.rpf` 结构可能变化，需要重新验证并更新配音包。

详见 [`docs/已知问题.md`](docs/已知问题.md) 与 [`ROADMAP.md`](ROADMAP.md)。

## ⚖️ 许可与免责声明

- **代码**（安装脚本、打包/校验脚本、CI 配置等）：[MIT](LICENSE)
- **文档、译文、试听音频、`zh-voice.pack` 配音包**：[CC BY-NC-SA 4.0](LICENSE-CONTENT.md)（署名 — 非商业性使用 — 相同方式共享）
- 本项目与 Rockstar Games / Take-Two Interactive 无任何关联；GTA6 的角色、剧情、原声等权利归其权利人所有。
- 本项目**不包含任何游戏本体文件**，仅供学习交流，**严禁商业用途**；请支持正版游戏。如权利人提出异议，将立即停止分发并删除相关内容。

---

<p align="center"><sub>zh-voice · 社区开源项目 · 让洛圣都/罪恶都市说中文</sub></p>