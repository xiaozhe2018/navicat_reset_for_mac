#!/bin/bash

# ========== 配置变量 / Configuration Variables ==========
PLIST_NAME="com.github.yhan219.navicatreset"
PLIST_PATH="$HOME/Library/LaunchAgents/$PLIST_NAME.plist"

# ========== 颜色输出 / Color Output ==========
print_info() { echo -e "\033[0;32m[INFO]\033[0m $@"; }
print_warn() { echo -e "\033[0;33m[WARN]\033[0m $@"; }
print_error() { echo -e "\033[0;31m[ERROR]\033[0m $@"; }
print_success() { echo -e "\033[0;32m[SUCCESS]\033[0m $@"; }

# ========== 主函数 / Main Function ==========
main() {
    echo "========================================="
    echo "  卸载 Navicat 自动重置任务 / Uninstall  "
    echo "========================================="
    echo ""
    
    # 检查任务是否存在
    if launchctl list "$PLIST_NAME" &>/dev/null 2>&1; then
        print_info "正在卸载定时任务... / Uninstalling scheduled task..."
        
        # 尝试卸载任务
        if launchctl unload "$PLIST_PATH" 2>/dev/null; then
            print_success "任务已卸载 / Task unloaded"
        else
            print_warn "卸载任务时出现警告，继续执行... / Warning while unloading, continuing..."
        fi
        
        # 删除 plist 文件
        if [[ -f "$PLIST_PATH" ]]; then
            if rm -f "$PLIST_PATH"; then
                print_success "已删除 plist 文件: $PLIST_PATH"
                print_success "Deleted plist file: $PLIST_PATH"
            else
                print_error "无法删除 plist 文件 / Unable to delete plist file"
                exit 1
            fi
        fi
        
        # 验证卸载
        sleep 1
        if ! launchctl list "$PLIST_NAME" &>/dev/null 2>&1; then
            print_success "✅ 卸载完成！/ ✅ Uninstall complete!"
            print_info "Navicat 自动重置任务已成功移除 / Navicat auto-reset task successfully removed"
            exit 0
        else
            print_warn "⚠️  任务可能仍然存在 / ⚠️  Task may still exist"
            print_info "请手动检查: launchctl list | grep $PLIST_NAME"
            print_info "Please check manually: launchctl list | grep $PLIST_NAME"
            exit 1
        fi
    else
        if [[ -f "$PLIST_PATH" ]]; then
            print_warn "任务未运行，但找到 plist 文件，正在删除... / Task not running, but plist file found, deleting..."
            if rm -f "$PLIST_PATH"; then
                print_success "已删除 plist 文件 / Deleted plist file"
            else
                print_error "无法删除 plist 文件 / Unable to delete plist file"
                exit 1
            fi
        else
            print_info "未检测到定时任务 / No scheduled task found"
            print_info "任务可能已经卸载 / Task may already be uninstalled"
            exit 0
        fi
    fi
}

# 执行主函数
main

