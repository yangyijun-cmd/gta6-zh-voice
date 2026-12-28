# 贡献指南

感谢你愿意为 **GTA6 中文语音插件（zh-voice）** 做贡献！无论是报 Bug、提建议、校对台词、改进文档还是提交代码，都欢迎。

## 目录

- [行为准则](#行为准则)
- [报告问题](#报告问题)
- [提交 Pull Request](#提交-pull-request)
- [本地校验](#本地校验)
- [发布流程](#发布流程)
- [许可约定](#许可约定)

## 行为准则

参与本项目即表示同意遵守 [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md)。请保持友善、尊重和建设性。

## 报告问题

请使用仓库的 Issue 模板：

- **Bug 反馈**：安装失败、日志异常、游戏内无声/原声、崩溃、音色错配等。
- **功能建议**：安装器改进、文档补充、流程优化等。

提交时请尽量附上：

1. 版本号 / `pack_id`（见 `plugin/version.json` 或 Release 说明）；
2. Windows 版本与 PowerShell 版本；
3. `%LOCALAPPDATA%\vodka\mods\vicki-voice.log` 中相关日志片段（**先删除个人路径等隐私信息**）；
4. `vicki-voice.ini` 关键行（`pack`、`archive`、`dry_run`、`enabled`）；
5. 复现步骤与预期结果。

> **严禁上传**：`story000.rpf`、`audio.rpf`、游戏可执行文件、任何游戏本体或付费内容文件。

涉及具体台词问题时，请提供台词 `key`（例如 `31aafd000_01`）或场景 `awc`，不要贴大段游戏原剧本。

## 提交 Pull Request

1. Fork 本仓库并创建分支：`feat/xxx`、`fix/xxx` 或 `docs/xxx`；
2. 保持改动聚焦，一个 PR 只做一件事；
3. 不要提交 `zh-voice.pack`、`.rpf`、`.exe`、`.dll`、`.zip` 等大文件或二进制（见 `.gitignore`）；
4. 修改 PowerShell 脚本后在本机跑一遍语法检查与试运行；
5. 在 PR 描述中说明：改了什么、为什么改、如何验证；
6. 提交即表示你同意按本项目许可（代码 MIT，文档/译文/内容 CC BY-NC-SA 4.0）发布你的贡献，并确认你拥有相应内容的合法权利。

## 本地校验

仓库根目录执行：

```powershell
# 1) PowerShell 语法检查
Get-ChildItem .\plugin\*.ps1, .\scripts\*.ps1 | ForEach-Object {
    $tokens = $null; $errs = $null
    [System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$tokens, [ref]$errs) | Out-Null
    if ($errs.Count) { $errs | ForEach-Object { Write-Error "$($_.Extent.File): $($_.Message)" } }
    else { Write-Host "OK $($_.Name)" }
}

# 2) 确认没有把大文件提交进仓库
git ls-files | Select-String -Pattern '\.(pack|rpf|zip|7z|exe|dll)$'
```

GitHub Actions 也会在每次 Push / PR 时自动执行 `.github/workflows/validate.yml`。

## 发布流程

1. 更新 `plugin/version.json`、`CHANGELOG.md`、`release/manifest_vX.Y.Z.json` 与发布说明；
2. 更新 `release/SHA256SUMS.txt`；
3. 在项目主工程执行打包（需要本机有构建好的 `zh-voice.pack`）：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\package-release.ps1 `
  -PackPath "..\..\..\plugin\zh-voice.pack"
```

4. 校验发布目录：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\verify-package.ps1 -Dir "..\..\..\release\v1.0.1_社区分享版"
```

5. 打 Tag 并上传 Release 附件（`zh-voice.pack` 或完整分享 zip 不上传进 Git 仓库）：

```bash
git tag -a v1.0.1 -m "v1.0.1 社区分享版"
git push origin main --tags
```

6. 在 GitHub/Gitee Releases 上传本地打包的 `GTA6中文语音插件_v1.0.1_社区分享版.zip` 与 `SHA256SUMS.txt`；GitHub Release 附件名请使用 ASCII：`GTA6-zh-voice_v1.0.1_community.zip`。

## 许可约定

- 代码贡献：MIT；
- 文档、译文、配音/音频贡献：CC BY-NC-SA 4.0；
- 禁止将本项目用于任何商业用途；
- 请勿提交来自游戏本体的原始音频、文本脚本或其他受版权保护的文件。