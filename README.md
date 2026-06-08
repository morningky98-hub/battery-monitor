# 🔋 Mac 电量监测工具

自动监测 Mac 电量，保护电池健康。

- 电量低于 **20%** 弹窗提醒充电
- 电量高于 **80%** 弹窗提醒拔充电器
- 每 5 分钟检测一次，开机自动启动

## 安装

打开终端，粘贴以下命令：

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/battery-monitor/main/install.sh | bash
```

安装完成后会弹出确认窗口，无需任何额外操作。

## 卸载

```bash
launchctl unload ~/Library/LaunchAgents/com.user.batterymonitor.plist
rm ~/Library/LaunchAgents/com.user.batterymonitor.plist
rm ~/.battery_monitor.sh
```
