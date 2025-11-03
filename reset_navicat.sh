#!/bin/bash
set -uo pipefail  # 启用严格错误处理 / Enable strict error handling

# ========== 配置变量 / Configuration Variables ==========
APP_NAME="Navicat Premium"
APP_SUPPORT_DIR="$HOME/Library/Application Support/PremiumSoft CyberTech/Navicat CC/Navicat Premium"
PLIST_FILE="$HOME/Library/Preferences/com.navicat.NavicatPremium.plist"
LOG_FILE="$HOME/Library/Logs/navicat_reset.log"

# ========== 统计变量 / Statistics Variables ==========
DELETED_FILES=0
DELETED_KEYS=0
ERRORS=0
WARNINGS=0

# ========== 日志函数 / Logging Functions ==========
log() {
    local level=$1
    shift
    local message="$@"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    # 控制台输出（带颜色）
    case "$level" in
        "INFO")
            echo -e "\033[0;32m[INFO]\033[0m $message"
            ;;
        "WARN")
            echo -e "\033[0;33m[WARN]\033[0m $message"
            ((WARNINGS++))
            ;;
        "ERROR")
            echo -e "\033[0;31m[ERROR]\033[0m $message" >&2
            ((ERRORS++))
            ;;
        "SUCCESS")
            echo -e "\033[0;32m[SUCCESS]\033[0m $message"
            ;;
        *)
            echo "[$level] $message"
            ;;
    esac
    
    # 写入日志文件
    mkdir -p "$(dirname "$LOG_FILE")"
    echo "[$timestamp] [$level] $message" >> "$LOG_FILE"
}

log_info() { log "INFO" "$@"; }
log_warn() { log "WARN" "$@"; }
log_error() { log "ERROR" "$@"; }
log_success() { log "SUCCESS" "$@"; }

# ========== 检查函数 / Check Functions ==========
check_directory() {
    local dir=$1
    if [[ ! -d "$dir" ]]; then
        log_warn "目录不存在: $dir / Directory does not exist: $dir"
        return 1
    fi
    return 0
}

check_file() {
    local file=$1
    if [[ ! -f "$file" ]]; then
        log_warn "文件不存在: $file / File does not exist: $file"
        return 1
    fi
    return 0
}

# ========== 终止 Navicat 进程 / Terminate Navicat Process ==========
terminate_navicat() {
    log_info "正在终止 $APP_NAME 进程... / Terminating $APP_NAME process..."
    
    if pgrep -x "$APP_NAME" > /dev/null 2>&1; then
        if pkill -9 "$APP_NAME" 2>/dev/null; then
            # 等待进程完全退出
            local count=0
            while pgrep -x "$APP_NAME" > /dev/null 2>&1 && [ $count -lt 10 ]; do
                sleep 0.5
                ((count++))
            done
            
            if pgrep -x "$APP_NAME" > /dev/null 2>&1; then
                log_error "无法终止 $APP_NAME 进程 / Failed to terminate $APP_NAME process"
                return 1
            else
                log_success "已成功终止 $APP_NAME 进程 / Successfully terminated $APP_NAME process"
                return 0
            fi
        else
            log_error "终止进程失败 / Failed to terminate process"
            return 1
        fi
    else
        log_info "$APP_NAME 进程未在运行，跳过终止 / $APP_NAME process not running, skipping termination"
        return 0
    fi
}

# ========== 清理应用支持目录的哈希文件 / Clean Hash Files in App Support Directory ==========
clean_hash_files() {
    log_info "清理应用支持目录的哈希文件... / Cleaning hash files in app support directory..."
    
    if ! check_directory "$APP_SUPPORT_DIR"; then
        log_warn "应用支持目录不存在，跳过清理 / App support directory does not exist, skipping cleanup"
        return 0
    fi
    
    local found_files=0
    local deleted_count=0
    
    # 查找所有符合32位哈希格式的文件
    while IFS= read -r -d '' file; do
        found_files=1
        filename=$(basename "$file")
        
        # 验证是否为32位十六进制哈希格式
        if echo "$filename" | grep -Eq '^\.([0-9A-F]{32})$'; then
            log_info "找到哈希文件: $filename / Found hash file: $filename"
            
            # 删除文件并验证
            if rm -f "$file" 2>/dev/null; then
                # 再次检查文件是否真的被删除
                if [[ ! -f "$file" ]]; then
                    log_success "删除哈希文件: $filename / Deleted hash file: $filename"
                    ((DELETED_FILES++))
                    ((deleted_count++))
                else
                    log_error "删除文件失败: $filename / Failed to delete file: $filename"
                fi
            else
                log_error "无法删除文件: $filename / Unable to delete file: $filename"
            fi
        fi
    done < <(find "$APP_SUPPORT_DIR" -maxdepth 1 -type f -name '.[0-9A-F][0-9A-F]*' -print0 2>/dev/null)
    
    if [ $found_files -eq 0 ]; then
        log_info "未找到需要删除的哈希文件 / No hash files found to delete"
    else
        log_info "共删除 $deleted_count 个哈希文件 / Deleted $deleted_count hash file(s) in total"
    fi
    
    return 0
}

# ========== 处理偏好设置文件 / Handle Preferences Plist File ==========
clean_plist_keys() {
    log_info "处理偏好设置文件... / Processing preferences plist file..."
    
    if ! check_file "$PLIST_FILE"; then
        log_warn "偏好设置文件不存在，跳过清理 / Preferences plist file does not exist, skipping cleanup"
        return 0
    fi
    
    # 检查 PlistBuddy 是否可用
    if ! command -v /usr/libexec/PlistBuddy &> /dev/null; then
        log_error "PlistBuddy 不可用 / PlistBuddy is not available"
        return 1
    fi
    
    # 获取所有符合32位哈希格式的顶级键
    local keys_to_delete
    keys_to_delete=$(/usr/libexec/PlistBuddy -c "Print" "$PLIST_FILE" 2>/dev/null | grep -Eoa "^\s{4}[0-9A-F]{32}" | tr -d ' ' || echo "")
    
    if [[ -z "$keys_to_delete" ]]; then
        log_info "未找到需要删除的32位哈希密钥 / No 32-character hash keys found to delete"
        return 0
    fi
    
    local deleted_count=0
    while IFS= read -r key; do
        if [[ -n "$key" ]]; then
            log_info "正在删除密钥: $key / Deleting key: $key"
            
            # 尝试删除密钥
            if /usr/libexec/PlistBuddy -c "Delete :$key" "$PLIST_FILE" 2>/dev/null; then
                # 验证密钥是否被删除
                if ! /usr/libexec/PlistBuddy -c "Print :$key" "$PLIST_FILE" 2>/dev/null &>/dev/null; then
                    log_success "删除密钥成功: $key / Successfully deleted key: $key"
                    ((DELETED_KEYS++))
                    ((deleted_count++))
                else
                    log_warn "密钥可能未被删除: $key / Key may not be deleted: $key"
                fi
            else
                log_warn "无法删除密钥: $key / Unable to delete key: $key"
            fi
        fi
    done <<< "$keys_to_delete"
    
    if [ $deleted_count -gt 0 ]; then
        log_info "共删除 $deleted_count 个 plist 密钥 / Deleted $deleted_count plist key(s) in total"
    fi
    
    return 0
}

# ========== 打印统计信息 / Print Statistics ==========
print_statistics() {
    echo ""
    echo "========================================="
    echo "           操作统计 / Statistics          "
    echo "========================================="
    echo "删除的哈希文件数: $DELETED_FILES / Deleted hash files: $DELETED_FILES"
    echo "删除的 plist 键数: $DELETED_KEYS / Deleted plist keys: $DELETED_KEYS"
    echo "警告数: $WARNINGS / Warnings: $WARNINGS"
    echo "错误数: $ERRORS / Errors: $ERRORS"
    echo "========================================="
    echo ""
    
    # 记录到日志文件
    log_info "操作完成 - 删除文件: $DELETED_FILES, 删除键: $DELETED_KEYS, 警告: $WARNINGS, 错误: $ERRORS"
}

# ========== 主函数 / Main Function ==========
main() {
    log_info "========== 开始重置 Navicat 试用期 / Starting Navicat trial reset =========="
    log_info "日志文件: $LOG_FILE / Log file: $LOG_FILE"
    
    # 终止 Navicat 进程
    if ! terminate_navicat; then
        log_error "终止进程失败，但将继续执行 / Failed to terminate process, but continuing..."
    fi
    
    # 等待一下，确保文件未被占用
    sleep 1
    
    # 清理哈希文件
    clean_hash_files
    
    # 清理 plist 键
    clean_plist_keys
    
    # 打印统计信息
    print_statistics
    
    # 判断是否成功
    if [ $ERRORS -eq 0 ]; then
        if [ $DELETED_FILES -gt 0 ] || [ $DELETED_KEYS -gt 0 ]; then
            log_success "Navicat 试用期重置成功！/ Navicat trial reset successful!"
            log_info "请重新启动 Navicat 以验证 / Please restart Navicat to verify"
            exit 0
        else
            log_warn "未找到需要清理的数据 / No data found to clean"
            log_info "这可能意味着试用期已经被重置，或者 Navicat 尚未运行过 / This may mean the trial has already been reset, or Navicat has not been run yet"
            exit 0
        fi
    else
        log_error "重置过程中发生错误 / Errors occurred during reset"
        exit 1
    fi
}

# 执行主函数
main

