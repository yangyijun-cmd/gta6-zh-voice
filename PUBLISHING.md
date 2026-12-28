# 首次发布到 GitHub / Gitee 指南

本仓库已发布到 GitHub：<https://github.com/yangyijun-cmd/gta6-zh-voice>（Tag `v1.0.1`，默认分支 `main`）。本文件保留为后续版本发布与 Release 附件上传的维护指南。

## 1. 在 GitHub 创建空仓库

1. 登录 GitHub，点击右上角 `+` → **New repository**；
2. Repository name 建议：`gta6-zh-voice`；
3. 可见性选择 **Public**；
4. **不要**勾选 “Add a README file / .gitignore / License”（本地已有）；
5. 创建后复制仓库地址，例如：`https://github.com/<你的用户名>/gta6-zh-voice.git`。

## 2. 绑定远程并推送

在仓库根目录执行：

```bash
git remote add origin https://github.com/<你的用户名>/gta6-zh-voice.git
git push -u origin main
git push origin --tags
```

首次推送会弹出浏览器/终端登录 GitHub（Git Credential Manager）；也可以在 GitHub Settings → Developer settings 生成 Personal Access Token 后使用。

> 如果使用 Gitee，把地址换成 `https://gitee.com/<你的用户名>/gta6-zh-voice.git` 即可，命令相同。

## 3. Issue 模板链接

`.github/ISSUE_TEMPLATE/config.yml` 已指向：

```text
https://github.com/yangyijun-cmd/gta6-zh-voice/blob/main/...
```

如果仓库未来改名或转移，把其中的 `yangyijun-cmd/gta6-zh-voice` 替换为新的 `<owner>/<repo>` 即可：

```bash
git add .github/ISSUE_TEMPLATE/config.yml
git commit -m "docs: update issue template links"
git push
```

## 4. 上传 Release 附件

本机已生成分享包（位于主工程 `release/` 下）：

```text
release\GTA6中文语音插件_v1.0.1_社区分享版.zip
```

在仓库页面 → **Releases** → **Draft a new release**：

1. Choose a tag：选择 `v1.0.1`；
2. Release title：`GTA6 中文语音插件 v1.0.1 社区分享版`；
3. 描述：粘贴 `release/发布说明_v1.0.1.md` 内容；
4. 上传附件：
   - 本地打包的 `GTA6中文语音插件_v1.0.1_社区分享版.zip`（GitHub Release 附件名使用 ASCII：`GTA6-zh-voice_v1.0.1_community.zip`）
   - `SHA256SUMS.txt`（可把根目录 `release/SHA256SUMS.txt` 或分享包内的校验文件一并上传）
5. 点击 **Publish release**。

> GitHub Release 单附件上限通常为 2 GB，1.0 GB 的 zip 可以正常上传；如果网络较慢，建议用有线网络或分卷压缩后上传。

## 5. 发布后检查

- [ ] 仓库首页 README 中的徽章/图片正常显示（`assets/banner.svg` 已入库）；
- [ ] Actions 的 `Validate repository` 工作流运行通过；
- [ ] Release 附件可下载，解压后 `verify-package.ps1` 输出 `VERIFY OK`；
- [ ] 另找一台装有 GTA6 + VODKA 的机器按 `docs/安装指南.md` 验证安装、日志与卸载；

## 6. 可选：配置仓库信息

- **About**：填写 `GTA6 中文语音替换 Mod · zh-voice · 49,800 句中文配音`；
- **Topics**：`gta6`、`mod`、`zh-cn`、`text-to-speech`、`voice-clone`、`game-mod`；
- **License**：GitHub 识别根目录 `LICENSE`（MIT）；内容许可在 `LICENSE-CONTENT.md` 说明。

## 7. 本机已完成的 Git 操作

- `git init -b main`
- 仅提交轻量文件（`*.pack` / `*.zip` 被 `.gitignore` 排除）
- 提交：`release: v1.0.1 社区分享版`
- 标签：`v1.0.1`（附注标签）
- 已生成主工程 `release\gta6-zh-voice-v1.0.1.bundle` 便于离线传输仓库历史（可选）