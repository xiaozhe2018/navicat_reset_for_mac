#!/bin/bash

# ========== 配置变量 / Configuration Variables ==========
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RESET_SCRIPT_PATH="$SCRIPT_DIR/reset_navicat.sh"
PLIST_NAME="com.github.yhan219.navicatreset"
PLIST_PATH="$HOME/Library/LaunchAgents/$PLIST_NAME.plist"
LOG_FILE="$HOME/Library/Logs/navicat_reset.log"
RESET_INTERVAL=$((13*24*60*60))  # 13天（秒）/ 13 days (seconds)

# ========== 颜色输出 / Color Output ==========
print_info() { echo -e "\033[0;32m[INFO]\033[0m $@"; }
print_warn() { echo -e "\033[0;33m[WARN]\033[0m $@"; }
print_error() { echo -e "\033[0;31m[ERROR]\033[0m $@"; }
print_success() { echo -e "\033[0;32m[SUCCESS]\033[0m $@"; }

# ========== 检查脚本文件 / Check Script File ==========
if [[ ! -f "$RESET_SCRIPT_PATH" ]]; then
    print_error "重置脚本不存在: $RESET_SCRIPT_PATH"
    print_error "Reset script not found: $RESET_SCRIPT_PATH"
    exit 1
fi

# 确保脚本可执行
chmod +x "$RESET_SCRIPT_PATH" 2>/dev/null

# ========== 删除已有定时任务 / Remove Existing Scheduled Task ==========
print_info "检查已有定时任务... / Checking existing scheduled task..."

if launchctl list "$PLIST_NAME" &>/dev/null; then
    print_info "正在删除已有的定时任务... / Removing existing scheduled task..."
    if launchctl unload "$PLIST_PATH" 2>/dev/null; then
        print_success "已卸载现有任务 / Unloaded existing task"
    else
        print_warn "卸载现有任务时出现警告，继续执行 / Warning while unloading, continuing..."
    fi
fi

if [[ -f "$PLIST_PATH" ]]; then
    rm -f "$PLIST_PATH"
    print_info "已删除旧的 plist 文件 / Removed old plist file: $PLIST_PATH"
fi

# ========== 检查是否是卸载模式 / Check for Uninstall Mode ==========
if [[ "${1:-}" == "uninstall" ]]; then
    print_success "已卸载 Navicat 自动重置任务 / Uninstalled Navicat auto-reset task"
    exit 0
fi

# ========== 创建 LaunchAgent plist 文件 / Create LaunchAgent Plist File ==========
print_info "正在创建定时任务... / Creating scheduled task..."

# 确保 LaunchAgents 目录存在
mkdir -p "$HOME/Library/LaunchAgents"

# 确保日志目录存在
mkdir -p "$(dirname "$LOG_FILE")"

# 写入 plist 文件
cat > "$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" \
 "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$PLIST_NAME</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$RESET_SCRIPT_PATH</string>
    </array>
    <key>StartInterval</key>
    <integer>$RESET_INTERVAL</integer>
    <key>RunAtLoad</key>
    <false/>
    <key>StandardOutPath</key>
    <string>$LOG_FILE</string>
    <key>StandardErrorPath</key>
    <string>$LOG_FILE</string>
    <key>EnvironmentVariables</key>
    <dict>
        <key>PATH</key>
        <string>/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
    </dict>
</dict>
</plist>
EOF

if [[ ! -f "$PLIST_PATH" ]]; then
    print_error "创建 plist 文件失败 / Failed to create plist file"
    exit 1
fi

# ========== 加载定时任务 / Load Scheduled Task ==========
print_info "正在加载定时任务... / Loading scheduled task..."

if launchctl load "$PLIST_PATH" 2>/dev/null; then
    print_success "定时任务加载成功 / Scheduled task loaded successfully"
else
    print_warn "加载定时任务时出现警告，可能是任务已存在 / Warning while loading, task may already exist"
fi

# ========== 验证任务状态 / Verify Task Status ==========
if launchctl list "$PLIST_NAME" &>/dev/null; then
    print_success "定时任务已成功安装 / Scheduled task installed successfully"
    print_info "任务名称: $PLIST_NAME / Task name: $PLIST_NAME"
    print_info "执行间隔: 13天 / Execution interval: 13 days"
    print_info "日志文件: $LOG_FILE / Log file: $LOG_FILE"
else
    print_warn "无法验证任务状态，但可能已安装 / Unable to verify task status, but may be installed"
fi

# ========== 立即执行一次重置脚本 / Execute Reset Script Once ==========
echo ""
print_info "正在立即执行 Navicat 重置... / Running Navicat reset now..."
echo ""

if bash "$RESET_SCRIPT_PATH"; then
    echo ""
    print_success "Navicat 重置完成 / Navicat reset completed"
    print_success "已安装每13天自动重置任务 / Auto-reset task installed (every 13 days)"
    echo ""
    print_info "提示 / Tips:"
    print_info "- 下次自动重置将在13天后执行 / Next auto-reset will run in 13 days"
    print_info "- 要卸载自动任务，请运行: uninstall_auto.command"
    print_info "- To uninstall auto-task, run: uninstall_auto.command"
    print_info "- 日志文件位置: $LOG_FILE"
    print_info "- Log file location: $LOG_FILE"
    exit 0
else
    print_error "重置脚本执行失败 / Reset script execution failed"
    print_info "但定时任务已安装，将在下次定时执行 / But scheduled task is installed, will run on schedule"
    exit 1
fi

