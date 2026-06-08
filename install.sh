#!/bin/bash

# 电量监测安装脚本 - 仅支持 macOS
# 用法：bash battery-monitor-install.sh

set -e

SCRIPT_PATH="$HOME/.battery_monitor.sh"
PLIST_PATH="$HOME/Library/LaunchAgents/com.user.batterymonitor.plist"
LOW=20
HIGH=80

echo "正在安装电量监测..."

# 写入监测脚本
cat > "$SCRIPT_PATH" << 'EOF'
#!/bin/bash

STATE_FILE="/tmp/.battery_monitor_state"

BATTERY_INFO=$(pmset -g batt)
PERCENTAGE=$(echo "$BATTERY_INFO" | grep -Eo "[0-9]+%" | head -1 | tr -d '%')
IS_DISCHARGING=$(echo "$BATTERY_INFO" | grep -c "discharging")
IS_CHARGING=$(echo "$BATTERY_INFO" | grep -c "charging")

[ -z "$PERCENTAGE" ] && exit 0

LAST_STATE=""
[ -f "$STATE_FILE" ] && LAST_STATE=$(cat "$STATE_FILE")

notify() {
    osascript -e "display alert \"$1\" message \"$2\" buttons {\"好的\"} default button \"好的\""
}

if [ "$PERCENTAGE" -le LOW_PLACEHOLDER ] && [ "$IS_DISCHARGING" -gt 0 ]; then
    if [ "$LAST_STATE" != "low" ]; then
        notify "⚡ 电量过低" "当前电量 ${PERCENTAGE}%，请尽快插上充电器！"
        echo "low" > "$STATE_FILE"
    fi
elif [ "$PERCENTAGE" -ge HIGH_PLACEHOLDER ] && [ "$IS_CHARGING" -gt 0 ]; then
    if [ "$LAST_STATE" != "high" ]; then
        notify "🔋 可以拔充电器了" "当前电量 ${PERCENTAGE}%，建议拔掉充电器保护电池"
        echo "high" > "$STATE_FILE"
    fi
else
    echo "normal" > "$STATE_FILE"
fi
EOF

# 替换阈值
sed -i '' "s/LOW_PLACEHOLDER/$LOW/" "$SCRIPT_PATH"
sed -i '' "s/HIGH_PLACEHOLDER/$HIGH/" "$SCRIPT_PATH"
chmod +x "$SCRIPT_PATH"

# 写入 LaunchAgent
cat > "$PLIST_PATH" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.user.batterymonitor</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$SCRIPT_PATH</string>
    </array>
    <key>StartInterval</key>
    <integer>300</integer>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
EOF

# 如果已经加载过，先卸载
launchctl unload "$PLIST_PATH" 2>/dev/null || true
launchctl load "$PLIST_PATH"

echo ""
echo "✅ 安装完成！"
echo "   • 每 5 分钟自动检测一次电量"
echo "   • 电量低于 ${LOW}% 时弹窗提醒充电"
echo "   • 电量高于 ${HIGH}% 时弹窗提醒拔充电器"
echo "   • 开机自动启动，无需手动操作"
echo ""

osascript -e 'display alert "✅ 电量监测已安装" message "每5分钟自动检测，低于20%或高于80%时弹窗提醒" buttons {"好的"} default button "好的"'
