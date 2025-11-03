# Navicat 16/17 Mac 版无限重置试用期脚本

<!-- @import "[TOC]" {cmd="toc" depthFrom=1 depthTo=6 orderedList=false} -->

[![License](https://img.shields.io/badge/License-LGPL-blue.svg)](LICENSE)

## 免责声明

**本脚本为免费使用，本脚本只供个人学习使用，使用需严格遵守开源许可协议。严禁用于商业用途，禁止进行任何盈利活动。对一切非法使用所产生的后果，概不负责！**

## 脚本声明

- **本脚本适用于 macOS 系统，不适用于 Windows**
- **支持 Navicat Premium 16/17 版本**
- **支持中文版和英文版**
- **如果遇到问题，请查看日志文件或提交 Issue**

##  快速开始

### 基本使用

1. 从 [Navicat Premium](https://www.navicat.com.cn/download/navicat-premium) 官网下载最新版
2. 安装并运行，选择试用 14 天
3. 待试用到期后，运行重置脚本：
   - **方式一（推荐）**：双击 `reset_navicat.command`
   - **方式二**：在终端执行 `./reset_navicat.sh`

### 自动重置功能

1. 双击 `auto_reset_navicat.command` 安装自动重置任务
2. 脚本将每 13 天自动重置试用期（无需手动操作）
3. 如需卸载自动任务，双击 `uninstall_auto.command`

**注意事项：** 如果脚本位置发生改变，需要重新运行 `auto_reset_navicat.command`

### 完全卸载

如果需要完全卸载 Navicat 并重新安装：

```bash
# 基本使用（需要确认）
./delete_navicat.sh

# 带备份的卸载（推荐）
./delete_navicat.sh --backup

# 指定备份目录
./delete_navicat.sh --backup-dir ~/Desktop/my_backup

# 查看帮助信息
./delete_navicat.sh --help
```

## 📁 脚本文件说明

| 文件名 | 说明 | 使用场景 |
|--------|------|----------|
| `reset_navicat.sh` | 核心重置脚本 | 重置 Navicat 试用期 |
| `reset_navicat.command` | 重置并启动脚本 | 重置后自动启动 Navicat |
| `auto_reset_navicat.command` | 自动重置安装脚本 | 安装定时任务（每13天自动重置） |
| `delete_navicat.sh` | 完全卸载脚本 | 删除所有 Navicat 相关文件 |
| `uninstall_auto.command` | 卸载自动任务脚本 | 卸载已安装的自动重置任务 |

## 📖 详细使用说明

### reset_navicat.sh

核心重置脚本，执行以下操作：

1. **终止 Navicat 进程**：确保文件未被占用
2. **删除哈希文件**：清理 Application Support 目录下的隐藏哈希文件
3. **删除 plist 键**：从偏好设置文件中删除 32 位哈希键

**使用方法：**
```bash
./reset_navicat.sh
```

**输出示例：**
```
[INFO] ========== 开始重置 Navicat 试用期 / Starting Navicat trial reset ==========
[INFO] 正在终止 Navicat Premium 进程... / Terminating Navicat Premium process...
[SUCCESS] 已成功终止 Navicat Premium 进程 / Successfully terminated Navicat Premium process
[INFO] 清理应用支持目录的哈希文件... / Cleaning hash files in app support directory...
[SUCCESS] 删除哈希文件: .91F6C435D172C8163E0689D3DAD3F3E9 / Deleted hash file: ...
[INFO] 处理偏好设置文件... / Processing preferences plist file...
[SUCCESS] 删除密钥成功: 91F6C435D172C8163E0689D3DAD3F3E9 / Successfully deleted key: ...

=========================================
           操作统计 / Statistics          
=========================================
删除的哈希文件数: 3 / Deleted hash files: 3
删除的 plist 键数: 3 / Deleted plist keys: 3
警告数: 0 / Warnings: 0
错误数: 0 / Errors: 0
=========================================

[SUCCESS] Navicat 试用期重置成功！/ Navicat trial reset successful!
```

**日志文件：** 所有操作记录到 `~/Library/Logs/navicat_reset.log`

### reset_navicat.command

便捷脚本，执行重置并自动启动 Navicat。

**使用方法：**
- 双击 `reset_navicat.command` 文件

**功能：**
1. 执行 `reset_navicat.sh` 重置脚本
2. 检查重置是否成功
3. 自动启动 Navicat Premium 应用程序

**提示：** 如果仍然显示试用期过期，请完全退出 Navicat 后重新启动

### auto_reset_navicat.command

自动重置安装脚本，创建 macOS LaunchAgent 定时任务。

**使用方法：**
- 双击 `auto_reset_navicat.command` 文件

**功能：**
1. 检查重置脚本是否存在
2. 卸载已有的定时任务（如存在）
3. 创建新的定时任务（每 13 天执行一次）
4. 立即执行一次重置脚本

**任务信息：**
- **任务名称**：`com.github.yhan219.navicatreset`
- **执行间隔**：13 天（小于 14 天试用期，确保试用期不会过期）
- **日志文件**：`~/Library/Logs/navicat_reset.log`

**检查任务状态：**
```bash
launchctl list | grep navicatreset
```

### delete_navicat.sh

完全卸载脚本，删除所有 Navicat 相关文件。

**使用方法：**
```bash
# 基本使用（需要确认）
./delete_navicat.sh

# 带备份的卸载（推荐）
./delete_navicat.sh --backup

# 指定备份目录
./delete_navicat.sh --backup-dir ~/Desktop/my_backup

# 显示帮助信息
./delete_navicat.sh --help
```

**功能：**
1. 在安全的目录范围内搜索 Navicat 相关文件
2. 显示所有找到的文件列表
3. 用户确认后删除文件
4. 可选：删除前创建备份
5. 显示详细的操作统计

**安全特性：**
- 限制搜索范围（仅用户目录，不搜索系统目录）
- 排除脚本文件（`.sh`）
- 排除连接文件（`.ncx`）
- 排除路径中包含 "reset" 的文件
- 多重确认机制，防止误操作

**搜索目录：**
- `~/Library/Application Support`
- `~/Library/Preferences`
- `~/Library/Caches`
- `~/Library/Logs`
- `~/Library/Saved Application State`
- `~/Library/WebKit`

### uninstall_auto.command

卸载自动重置任务脚本。

**使用方法：**
- 双击 `uninstall_auto.command` 文件

**功能：**
1. 检查定时任务是否存在
2. 卸载定时任务
3. 删除 plist 文件
4. 验证卸载结果

##  工作原理

脚本通过以下方式重置 Navicat 试用期：

### 1. 删除哈希文件

删除 `~/Library/Application Support/PremiumSoft CyberTech/Navicat CC/Navicat Premium/` 目录下以点开头且符合 32 位十六进制哈希格式的隐藏文件。

**文件格式：** `.[32位十六进制哈希]`  
**示例：** `.91F6C435D172C8163E0689D3DAD3F3E9`

**匹配规则：**
- 文件名以点（`.`）开头
- 后面紧跟 32 位十六进制字符（0-9, A-F）

### 2. 删除 plist 键

从 `~/Library/Preferences/com.navicat.NavicatPremium.plist` 文件中删除所有符合 32 位哈希格式的顶级键。

**示例键名：**
- `91F6C435D172C8163E0689D3DAD3F3E9`
- `B966DBD409B87EF577C9BBF3363E9614`
- `014BF4EC24C114BEF46E1587042B3619`

### 工作原理说明

Navicat 使用这些 32 位哈希值存储试用期信息。删除这些数据后，Navicat 会认为这是首次运行，从而重新开始 14 天试用期。

## ⚠️ 注意事项

### 使用前必读

1. **备份数据**
   - 使用前请备份所有连接数据
   - 依次点击：`文件` > `导出链接` > `全选` > `导出密码`
   - 或将连接文件（`.ncx`）复制到安全位置

2. **退出 Navicat**
   - 运行脚本前请完全退出 Navicat
   - 确保没有 Navicat 进程在运行
   - 可以使用活动监视器检查

3. **版本兼容性**
   - 支持 Navicat Premium 16/17
   - 支持中文版和英文版
   - 支持最新版本

### 常见问题

#### 重置后不生效？

请按照以下步骤检查：

1. **完全退出 Navicat**：确保没有后台进程
   ```bash
   # 检查 Navicat 进程
   ps aux | grep -i navicat
   ```

2. **检查日志文件**：查看 `~/Library/Logs/navicat_reset.log`
   ```bash
   # 查看最后 50 行日志
   tail -n 50 ~/Library/Logs/navicat_reset.log
   ```

3. **手动验证**
   - 检查 Application Support 目录下的哈希文件是否被删除
   - 检查 plist 文件中的键是否被删除
   ```bash
   # 检查 Application Support 目录
   ls -la ~/Library/Application\ Support/PremiumSoft\ CyberTech/Navicat\ CC/Navicat\ Premium/.*
   
   # 检查 plist 文件
   /usr/libexec/PlistBuddy -c "Print" ~/Library/Preferences/com.navicat.NavicatPremium.plist | grep -E "[0-9A-F]{32}"
   ```

4. **完全卸载重装**：参考下方"完全卸载重装"步骤

5. **重启 Mac**：某些情况下需要重启系统

#### 自动任务不运行？

1. **检查任务是否安装**
   ```bash
   launchctl list | grep navicatreset
   ```

2. **检查日志文件**
   ```bash
   cat ~/Library/Logs/navicat_reset.log
   ```

3. **重新安装自动任务**：运行 `auto_reset_navicat.command`

4. **检查脚本路径**：确保脚本位置未改变

#### 删除脚本找不到文件？

`delete_navicat.sh` 仅在安全的用户目录中搜索，不搜索系统目录。这是为了安全考虑，避免误删系统文件。

如果某些文件未被找到，可以手动检查：
```bash
# 手动查找 Navicat 相关文件
find ~/Library -name "*navicat*" -type f 2>/dev/null
```

## 🔧 完全卸载重装

如果重置不生效，可以尝试完全卸载后重装：

### 步骤 1：备份数据

1. 打开 Navicat
2. 依次点击：`文件` > `导出链接` > `全选` > `导出密码`
3. 保存导出的文件到安全位置

### 步骤 2：卸载 Navicat

1. 完全退出 Navicat
2. 运行卸载脚本（推荐使用备份）：
   ```bash
   ./delete_navicat.sh --backup
   ```
3. 仔细查看文件列表
4. 按照提示确认删除

### 步骤 3：重新安装

1. 从官网下载最新版 Navicat Premium
2. 安装并运行
3. 导入之前备份的连接数据
4. 选择试用 14 天
5. 试用到期后运行重置脚本

##  日志文件

所有操作都会记录到日志文件：`~/Library/Logs/navicat_reset.log`

### 查看日志

```bash
# 查看全部日志
cat ~/Library/Logs/navicat_reset.log

# 查看最后 50 行
tail -n 50 ~/Library/Logs/navicat_reset.log

# 实时查看日志（自动重置任务运行时）
tail -f ~/Library/Logs/navicat_reset.log

# 查看包含错误的日志
grep ERROR ~/Library/Logs/navicat_reset.log
```

### 日志格式

```
[2024-01-01 12:00:00] [INFO] ========== 开始重置 Navicat 试用期 / Starting Navicat trial reset ==========
[2024-01-01 12:00:01] [INFO] 正在终止 Navicat Premium 进程... / Terminating Navicat Premium process...
[2024-01-01 12:00:02] [SUCCESS] 已成功终止 Navicat Premium 进程 / Successfully terminated Navicat Premium process
[2024-01-01 12:00:03] [INFO] 清理应用支持目录的哈希文件... / Cleaning hash files in app support directory...
[2024-01-01 12:00:04] [SUCCESS] 删除哈希文件: .91F6C435D172C8163E0689D3DAD3F3E9 / Deleted hash file: ...
[2024-01-01 12:00:05] [INFO] 处理偏好设置文件... / Processing preferences plist file...
[2024-01-01 12:00:06] [SUCCESS] 删除密钥成功: 91F6C435D172C8163E0689D3DAD3F3E9 / Successfully deleted key: ...
[2024-01-01 12:00:07] [INFO] 操作完成 - 删除文件: 3, 删除键: 3, 警告: 0, 错误: 0
```

## 🛡️ 安全说明

### 权限要求

- **普通用户权限**：所有脚本都可以在普通用户权限下运行
- **不需要 sudo**：除了某些特殊情况，不需要管理员权限
- **root 警告**：如果以 root 用户运行 `delete_navicat.sh`，会显示警告并要求确认

### 数据安全

- **不删除连接文件**：自动排除 `.ncx` 文件（连接数据）
- **不删除脚本文件**：自动排除 `.sh` 脚本文件
- **限制搜索范围**：仅在用户目录中搜索，不搜索系统目录
- **备份功能**：支持删除前自动备份

### 安全措施

- **多重确认**：重要操作需要用户明确确认
- **文件列表显示**：删除前显示所有将要删除的文件
- **操作验证**：删除后验证文件是否真的被删除
- **错误处理**：详细的错误检查和提示

## 📝 许可证

本项目采用 LGPL 许可证。

## 🙏 致谢

本项目持续在更新迭代，感谢以下贡献者：

- 完全卸载功能思路来自：[Mitsuha](https://github.com/yhan219/navicat_reset_mac/issues/31)
- 英文版和优化版来自：[take7yo](https://github.com/yhan219/navicat_reset_mac/issues/34)

## 📮 反馈与支持

如果遇到问题或有改进建议：

1. **查看日志文件**：`~/Library/Logs/navicat_reset.log`
2. **检查本文档**：查看"常见问题"部分
3. **提交 Issue**：附上日志文件内容和详细描述

---

**最后更新：** 2025年
