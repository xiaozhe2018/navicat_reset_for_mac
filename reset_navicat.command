#!/bin/bash

APP_NAME="Navicat Premium"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# 切换到脚本所在目录
cd "$SCRIPT_DIR" || exit 1

# 执行重置脚本
echo "========================================="
echo "   Navicat 试用期重置工具 / Reset Tool   "
echo "========================================="
echo ""

bash "$SCRIPT_DIR/reset_navicat.sh"
RESET_EXIT_CODE=$?

echo ""

# 检查重置是否成功
if [ $RESET_EXIT_CODE -eq 0 ]; then
    # ---------- 重启 Navicat ----------
    echo "正在启动 $APP_NAME... / Starting $APP_NAME..."
    
    # 检查 Navicat 是否已安装
    if [ -d "/Applications/$APP_NAME.app" ]; then
        if open -a "$APP_NAME" 2>/dev/null; then
            echo "✓ $APP_NAME 已成功启动，试用期重置完成！"
            echo "✓ $APP_NAME started successfully, trial reset completed!"
            echo ""
            echo "提示 / Tip: 如果仍然显示试用期过期，请完全退出 Navicat 后重新启动"
            echo "Hint: If trial still shows expired, please quit Navicat completely and restart"
        else
            echo "✗ 错误: 无法启动 $APP_NAME，请检查应用程序是否已安装。"
            echo "✗ Error: Unable to start $APP_NAME, please check if the application is installed."
            exit 1
        fi
    else
        echo "⚠ 警告: 未找到 $APP_NAME 应用程序"
        echo "⚠ Warning: $APP_NAME application not found"
        echo "重置脚本已执行，但无法自动启动 Navicat"
        echo "Reset script executed, but unable to auto-start Navicat"
        exit 0
    fi
else
    echo "✗ 重置脚本执行失败 / Reset script failed"
    echo "请查看日志文件获取详细信息 / Please check log file for details"
    exit $RESET_EXIT_CODE
fi

