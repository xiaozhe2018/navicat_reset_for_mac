#!/bin/bash

# ========== 配置变量 / Configuration Variables ==========
# 安全的搜索目录（避免在系统根目录操作）/ Safe search directories
SAFE_DIRS=(
    "$HOME/Library/Application Support"
    "$HOME/Library/Preferences"
    "$HOME/Library/Caches"
    "$HOME/Library/Logs"
    "$HOME/Library/Saved Application State"
    "$HOME/Library/WebKit"
)

BACKUP_ENABLED=false
BACKUP_DIR=""
FILES_TO_DELETE=()
DELETED_COUNT=0
ERROR_COUNT=0

# ========== 颜色输出 / Color Output ==========
print_info() { echo -e "\033[0;32m[INFO]\033[0m $@"; }
print_warn() { echo -e "\033[0;33m[WARN]\033[0m $@"; }
print_error() { echo -e "\033[0;31m[ERROR]\033[0m $@"; }
print_success() { echo -e "\033[0;32m[SUCCESS]\033[0m $@"; }

# ========== 使用说明 / Usage ==========
usage() {
    cat <<EOF
用法 / Usage: $0 [选项 / options]

选项 / Options:
    --backup         在删除前创建备份 / Create backup before deletion
    --backup-dir DIR 指定备份目录 / Specify backup directory
    --help           显示此帮助信息 / Show this help message

示例 / Examples:
    $0                           # 基本使用，需要确认 / Basic usage, requires confirmation
    $0 --backup                 # 删除前备份 / Backup before deletion
    $0 --backup-dir ~/backup    # 指定备份目录 / Specify backup directory

⚠️  警告 / Warning:
    此脚本将删除所有 Navicat 相关文件！
    This script will delete all Navicat related files!
    
    使用前请备份重要数据！
    Please backup important data before use!
EOF
    exit 0
}

# ========== 解析参数 / Parse Arguments ==========
while [[ $# -gt 0 ]]; do
    case $1 in
        --backup)
            BACKUP_ENABLED=true
            shift
            ;;
        --backup-dir)
            BACKUP_DIR="$2"
            BACKUP_ENABLED=true
            shift 2
            ;;
        --help|-h)
            usage
            ;;
        *)
            print_error "未知参数: $1 / Unknown option: $1"
            usage
            ;;
    esac
done

# ========== 确认操作 / Confirmation ==========
print_warn "========================================="
print_warn "  Navicat 完全卸载工具 / Uninstall Tool  "
print_warn "========================================="
print_warn ""
print_warn "⚠️  警告: 此操作将删除所有 Navicat 相关文件！"
print_warn "⚠️  Warning: This will delete ALL Navicat related files!"
print_warn ""
print_warn "建议在删除前："
print_warn "1. 备份所有连接数据 (文件 > 导出链接 > 全选 > 导出密码)"
print_warn "2. 确认 Navicat 已完全退出"
print_warn ""
print_warn "Recommendations before deletion:"
print_warn "1. Backup all connection data (File > Export Connections > Select All > Export Passwords)"
print_warn "2. Ensure Navicat is completely quit"
print_warn ""

read -p "确认要继续吗? (yes/no): " confirm
if [[ "$confirm" != "yes" ]]; then
    print_info "操作已取消 / Operation cancelled"
    exit 0
fi

# ========== 检查是否以 root 运行 / Check if running as root ==========
if [[ $EUID -eq 0 ]]; then
    print_warn "检测到以 root 用户运行 / Running as root user"
    print_warn "建议以普通用户身份运行此脚本 / Recommend running as regular user"
    read -p "继续吗? (yes/no): " confirm_root
    if [[ "$confirm_root" != "yes" ]]; then
        exit 0
    fi
fi

# ========== 创建备份 / Create Backup ==========
create_backup() {
    if [[ "$BACKUP_ENABLED" == "true" ]]; then
        if [[ -z "$BACKUP_DIR" ]]; then
            BACKUP_DIR="$HOME/Desktop/navicat_backup_$(date +%Y%m%d_%H%M%S)"
        fi
        
        print_info "正在创建备份... / Creating backup..."
        mkdir -p "$BACKUP_DIR"
        
        local backup_count=0
        for file in "${FILES_TO_DELETE[@]}"; do
            if [[ -f "$file" ]]; then
                local relative_path="${file#$HOME/}"
                local backup_path="$BACKUP_DIR/$relative_path"
                mkdir -p "$(dirname "$backup_path")"
                if cp -p "$file" "$backup_path" 2>/dev/null; then
                    ((backup_count++))
                fi
            fi
        done
        
        if [[ $backup_count -gt 0 ]]; then
            print_success "已备份 $backup_count 个文件到: $BACKUP_DIR"
            print_success "Backed up $backup_count file(s) to: $BACKUP_DIR"
        else
            print_warn "没有文件需要备份 / No files to backup"
        fi
    fi
}

# ========== 查找 Navicat 文件 / Find Navicat Files ==========
find_navicat_files() {
    print_info "正在查找 Navicat 相关文件... / Searching for Navicat files..."
    
    for dir in "${SAFE_DIRS[@]}"; do
        if [[ ! -d "$dir" ]]; then
            continue
        fi
        
        print_info "搜索目录: $dir / Searching directory: $dir"
        
        # 使用 find 命令查找文件
        # -type f: 只查找文件
        # -iname "*navicat*": 文件名包含 "navicat"（不区分大小写）
        # ! -name "*.ncx": 排除 .ncx 结尾的文件（可能是连接文件）
        # ! -name "*.sh": 排除 .sh 结尾的文件（脚本文件）
        # ! -path "*reset*": 排除路径中包含 "reset" 的文件或文件夹
        # ! -path "*/Library/Logs/*": 排除日志文件（可选，根据需求）
        while IFS= read -r -d '' file; do
            # 验证文件确实存在且是普通文件
            if [[ -f "$file" ]]; then
                FILES_TO_DELETE+=("$file")
            fi
        done < <(find "$dir" -type f \
            -iname "*navicat*" \
            ! -name "*.ncx" \
            ! -name "*.sh" \
            ! -path "*reset*" \
            ! -path "*/.Trash/*" \
            -print0 2>/dev/null)
    done
    
    # 也查找一些常见的 Navicat 相关文件
    local additional_paths=(
        "$HOME/Library/Preferences/com.navicat.*"
        "$HOME/Library/Preferences/com.prect.Navicat*"
        "$HOME/Library/Application Support/Navicat*"
        "$HOME/Library/Saved Application State/com.navicat.*"
        "$HOME/Library/Saved Application State/com.prect.Navicat*"
    )
    
    for pattern in "${additional_paths[@]}"; do
        for file in $pattern; do
            if [[ -f "$file" ]] && [[ ! " ${FILES_TO_DELETE[@]} " =~ " ${file} " ]]; then
                FILES_TO_DELETE+=("$file")
            fi
        done
    done
    
    local count=${#FILES_TO_DELETE[@]}
    if [[ $count -eq 0 ]]; then
        print_info "未找到 Navicat 相关文件 / No Navicat files found"
        return 1
    else
        print_info "找到 $count 个文件 / Found $count file(s)"
        return 0
    fi
}

# ========== 显示找到的文件 / Display Found Files ==========
display_files() {
    print_info "找到以下文件: / Found the following files:"
    echo ""
    for file in "${FILES_TO_DELETE[@]}"; do
        echo "  - $file"
    done
    echo ""
}

# ========== 删除文件 / Delete Files ==========
delete_files() {
    print_info "开始删除文件... / Starting file deletion..."
    
    for file in "${FILES_TO_DELETE[@]}"; do
        if [[ -f "$file" ]]; then
            if rm -f "$file" 2>/dev/null; then
                # 验证文件是否被删除
                if [[ ! -f "$file" ]]; then
                    print_success "删除: $file"
                    ((DELETED_COUNT++))
                else
                    print_error "删除失败: $file"
                    ((ERROR_COUNT++))
                fi
            else
                print_error "无法删除: $file"
                ((ERROR_COUNT++))
            fi
        else
            print_warn "文件不存在（可能已被删除）: $file"
        fi
    done
}

# ========== 主函数 / Main Function ==========
main() {
    # 查找文件
    if ! find_navicat_files; then
        print_info "未找到需要删除的文件，退出 / No files to delete, exiting"
        exit 0
    fi
    
    # 显示找到的文件
    display_files
    
    # 再次确认
    local count=${#FILES_TO_DELETE[@]}
    print_warn "即将删除上述 $count 个文件 / About to delete the above $count file(s)"
    read -p "确认删除吗? (yes/no): " confirm_delete
    if [[ "$confirm_delete" != "yes" ]]; then
        print_info "操作已取消 / Operation cancelled"
        exit 0
    fi
    
    # 创建备份
    if [[ "$BACKUP_ENABLED" == "true" ]]; then
        create_backup
    fi
    
    # 删除文件
    delete_files
    
    # 显示统计
    echo ""
    print_info "========================================="
    print_info "           删除统计 / Statistics          "
    print_info "========================================="
    print_info "找到文件数: ${#FILES_TO_DELETE[@]}"
    print_info "成功删除: $DELETED_COUNT"
    print_info "删除失败: $ERROR_COUNT"
    print_info "========================================="
    
    if [[ $ERROR_COUNT -eq 0 ]]; then
        print_success "所有文件删除完成！/ All files deleted successfully!"
        if [[ "$BACKUP_ENABLED" == "true" ]] && [[ -n "$BACKUP_DIR" ]]; then
            print_info "备份位置: $BACKUP_DIR / Backup location: $BACKUP_DIR"
        fi
        exit 0
    else
        print_warn "部分文件删除失败 / Some files failed to delete"
        exit 1
    fi
}

# 执行主函数
main

