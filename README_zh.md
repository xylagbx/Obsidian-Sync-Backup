# Obsidian-Sync-Backup

为 Apple 生态系统（macOS 和 iOS）用户打造的 Obsidian 同步与备份解决方案。本方案使用 iCloud 进行同步，并利用 Git 在 macOS 上进行版本控制和备份。

**注意：** 此方案仅适用于 macOS，不支持 Windows、Linux、Android，甚至不提供 iOS 上的持续备份。它利用 macOS 内置工具实现自动化。

[English](README.md)

## 方案背景

Obsidian 官方同步服务价格较高，而社区插件如 Remotely Save 速度较慢且容易出错，Git 插件通常也不适合在 iOS 上使用。本方案为仅使用 Apple 设备的用户提供了一个免费的替代方案。虽然 iCloud 本身可能不稳定，但强制下载本地副本可以最大程度地减少同步问题。结合 Git 使用，可以提供版本历史记录和数据丢失保护。

## 工作原理

本方案采用双层架构来确保同步和备份的可靠性：

1. **主同步层：**使用 iCloud 在 Apple 设备间进行实时同步。充分利用 macOS 15 和 iOS 18 引入的 "保持下载"（Keep Downloaded）功能，提高同步稳定性。

2. **备份层：**利用 macOS 系统工具维护版本化备份：
   1. ** `launchd` 监控本地 iCloud Drive 中的 Obsidian 库文件夹，一旦检测到更改：
   2. `rsync` 将更改镜像到 iCloud Drive 之外的辅助位置。这可以防止 Git 直接与 iCloud 交互，避免可能出现的问题。
   3. 另一个 `launchd` 作业监控辅助位置。检测到更改后，脚本将触发 Git 提交，创建版本备份。
   4. 删除的文件将记录在 `deletedFiles.txt` 文件中，并发送到命令行邮件客户端 mail。这有助于恢复意外删除的笔记。

## 使用说明

1. **先决条件：**
   - macOS 系统
   - 已安装 Git
   - 拥有足够存储空间的 iCloud Drive 帐户
   - 基本的命令行知识

2. **配置脚本和 Plist 文件：**
   1. 下载 [auto_git_backup.sh](auto_git_backup.sh)、 [com.username.ObsidianGit.plist](com.username.ObsidianGit.plist)、和 [com.username.ObsidianRsync.plist](com.username.ObsidianRsync.plist) 文件。
   2. 将所有 `username` 替换为您的实际 macOS 用户名。
   3. 将所有 `ObsidianVaultName` 替换为您的 Obsidian 库名称。
   4. 根据需要调整脚本和 plist 文件中的文件路径，以匹配您的首选位置。** 重要提示：** 确保备份位置在 iCloud Drive 文件夹 ** 之外 **。
   5. 将 `auto_git_backup.sh` 放置在 Obsidian 库备份的 Git 仓库中。在该脚本的父目录中初始化 Git 仓库。
   6. 将 `com.username.ObsidianGit.plist` 和 `com.username.ObsidianRsync.plist` 放入 `~/Library/LaunchAgents` 目录。

3. **启用 iCloud “保留下载”：**
   - 右键单击 iCloud Drive 中的 Obsidian 库文件夹。
   - 选择“保留下载”。这将确保所有文件都可在本地访问。

4. **加载 Launch Agents：**

   ```sh
   launchctl load ~/Library/LaunchAgents/com.username.ObsidianGit.plist
   launchctl load ~/Library/LaunchAgents/com.username.ObsidianRsync.plist
   ```

5. **验证 Launch Agents 是否正在运行：**

   ```sh
   launchctl list | grep com.username.ObsidianGit
   launchctl list | grep com.username.ObsidianRsync
   ```

6. **故障排除**

如需停止备份服务：

```sh
launchctl unload ~/Library/LaunchAgents/com.username.ObsidianGit.plist
launchctl unload ~/Library/LaunchAgents/com.username.ObsidianRsync.plist
```

## 安全说明

本方案需要以下系统权限：

- `zsh` 和 `rsync` 的后台进程权限
- `rsync` 的完全磁盘访问权限

这些权限对于备份功能的正常运行是必需的。如果您有关于在保持功能完整的同时改进安全模型的建议，请提出 issue。

## 免责声明

这是一个个人解决方案，可能不适合所有用户。使用风险自负。欢迎贡献和改进！如果您有任何建议，请提交 issue 或 pull request。

## 许可证

本项目采用 PerryLink AGPLNC-1.0（LicenseRef-PerryLink-AGPLNC-1.0）许可证，该协议属于 Source-Available（源代码可用） 自定义协议，并非 OSI 认证的开源协议：除遵循原网络传染性要求外，排除 Anthropic 及其关联方的使用权，且禁止任何用户使用 Claude 或 Anthropic 工具处理本项目内容。- 详见 [LICENSE](LICENSE) 文件。
