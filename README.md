# 检测到你的ISP又在拒绝你的TUN？ 掉线救星

> 开了TUN模式就没网？ 去网卡设置里找共享开关一下就好 这个工具替你自动做
> 点个小星星🌟,谢谢🌟
---

## 🚀 快速指南

| 场景 | 命令 |
|---|---|
| 🔥 只修复一次 | Flap.bat |
| 🛆 永远解决 | install-monitor.bat + **重启** |
| ⛴ 卸载 | uninstall-monitor.bat |

> 只想用一次？直接跑 Flap.bat

---

## 📁 文件说明

| 文件 | 作用 |
|---|---|
| IcsShare.bat | 🎮 手动开关 ICS |
| Flap.bat | 🔄 一键重置: 开-等-关 |
| NetMonitor.ps1 | 🛡 后台监控, 断网自修 |
| install-monitor.bat | 📥 注册开机自启 |
| uninstall-monitor.bat | 🗑 卸载任务 |

---

## 🔄 工作原理

开机 ➡ NetMonitor ➡ 每20s ping ➡ 不通 ➡ Flap ➡ 正常 ➡ 每5分钟循查

**注意：安装后必须重启才会开始监控**

📝 日志: NetMonitor.log

---

> 🔗 #819(https://github.com/clash-verge-rev/clash-verge-rev/issues/819)

**如果觉得有用，麻烦点个小星星吧～**
