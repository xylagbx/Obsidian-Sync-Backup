# Obsidian-Sync-Backup

A robust synchronization and backup solution for Obsidian users in the Apple ecosystem (macOS and iOS). This solution provides a robust sync and backup strategy for your Obsidian vault using iCloud for synchronization and Git for version control.

**Note:** This solution is designed for macOS only and does not support Windows, Linux, Android, or even consistent backups on iOS. It leverages built-in macOS tools for automation.

[中文](README_zh.md)

## Why this solution?

Obsidian's official Sync service can be expensive. Community plugins like Remotely Save can be slow or unreliable, and Git plugins are generally not well-suited for iOS. This approach offers a free alternative for users solely on Apple devices. While iCloud can be unreliable on its own, forcing _Keep Downloaded_ of files minimizes sync issues. Combining this with Git provides version history and a safety net against data loss.

## How it works

The solution implements a dual-layer approach to ensure both synchronization and backup:

1. **Primary Sync Layer:** Utilizes iCloud for real-time synchronization across Apple devices. Leverages the "Keep Downloaded" feature introduced in macOS 15 and iOS 18 for improved sync reliability.

2. **Backup Layer:** Employs macOS system tools to maintain a versioned backup:
   1. `launchd` monitors your local iCloud Drive Obsidian vault folder for changes. When changes are detected:
   2. `rsync` mirrors the changes to a secondary location outside of iCloud Drive. This prevents Git from directly interacting with iCloud, which can cause issues.
   3. A separate `launchd` job monitors the secondary location. When changes are detected, a script triggers a Git commit, creating a versioned backup.
   4. Deleted files will be logged in the `deletedFiles.txt` file and sent to the command line mail client, allowing for easy recovery of accidentally deleted notes.

## Setup Instructions

1. **Prerequisites:**
   - macOS system
   - Git installed
   - An iCloud Drive account with sufficient storage
   - Basic understanding of the command line

2. **Configure Scripts and Plists:**
   1. Download the [auto_git_backup.sh](auto_git_backup.sh), [com.username.ObsidianGit.plist](com.username.ObsidianGit.plist), and [com.username.ObsidianRsync.plist](com.username.ObsidianRsync.plist) files.
   2. Replace all instances of `username` with your actual macOS username.
   3. Replace all instances of `ObsidianVaultName` with the name of your Obsidian vault.
   4. Adjust file paths in the scripts and plists if necessary to match your preferred locations. **Important:** Ensure the backup location is **outside** your iCloud Drive folder.
   5. Place `auto_git_backup.sh` inside your Git repository for the Obsidian vault backups. Initialize the Git repository in the parent directory of this script.
   6. Place `com.username.ObsidianGit.plist` and `com.username.ObsidianRsync.plist` in the `~/Library/LaunchAgents` directory.

3. **Enable iCloud "Keep Downloaded":**
   - Right-click on your Obsidian vault folder in iCloud Drive.
   - Select "Keep Downloaded". This ensures all files are locally available.

4. **Load Launch Agents:**

   ```sh
   launchctl load ~/Library/LaunchAgents/com.username.ObsidianGit.plist
   launchctl load ~/Library/LaunchAgents/com.username.ObsidianRsync.plist
   ```

5. **Verify Launch Agents are Running:**

   ```sh
   launchctl list | grep com.username.ObsidianGit
   launchctl list | grep com.username.ObsidianRsync
   ```

6. **Troubleshooting**

To stop the backup services:

```sh
launchctl unload ~/Library/LaunchAgents/com.username.ObsidianGit.plist
launchctl unload ~/Library/LaunchAgents/com.username.ObsidianRsync.plist
```

## Security Considerations

Granting `rsync` full disk access may raise security concerns. Consider using more restrictive permissions if you are comfortable configuring them. This solution relies on the security of your iCloud account and local system.

## Security Notes

The solution requires certain system permissions:

- Background process permissions for `zsh` and `rsync`
- Full disk access for `rsync`

These permissions are necessary for the backup functionality to work properly. If you have suggestions for improving the security model while maintaining functionality, please open an issue.

## Disclaimer

This is a personal solution and may not be suitable for all users. Use at your own risk. Contributions and improvements are welcome! Please open an issue or pull request if you have any suggestions.

## License

Obsidian Sync Backup is licensed under the PerryLink AGPLNC-1.0（LicenseRef-PerryLink-AGPLNC-1.0） license. This agreement is a **Source-Available** custom license and is not an OSI-approved open-source license. In addition to adhering to the original network's copyleft requirements, this license excludes usage rights for Anthropic and its affiliates, and prohibits any user from using Claude or Anthropic tools to process the contents of this project. - please refer to [LICENSE](LICENSE) for more information.
