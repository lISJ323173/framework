# 演示视频

四段录屏，分别对应硬件、控制、异常处理和 F103 移植。原始素材为手机拍摄，
已统一压成 720p H.264，方便在浏览器里直接播放。

| 视频 | 内容 | 时长 | 大小 |
|---|---|---|---|
| [demo-hardware.mp4](media/demo-hardware.mp4) | 硬件展示：F103 板、MPU6050、SG90 舵机、杜邦线接线与供电 | 2:19 | 1.5 MB |
| [demo-control.mp4](media/demo-control.mp4) | 控制：串口发送 `S<位置>*<CRC>`，舵机随位置指令转动 | 1:32 | 4.4 MB |
| [demo-crc-guard.mp4](media/demo-crc-guard.mp4) | 异常处理：CRC 校验错误、位置越界、接收超时三种情况的实测表现 | 1:23 | 4.0 MB |
| [demo-f103-port.mp4](media/demo-f103-port.mp4) | F103 移植：`port/stm32f1` 参考工程上电与运行 | 0:15 | 0.6 MB |

## 在线观看

GitHub 的文件页（`blob` 链接）对 mp4 **不一定内嵌播放器**，可能只提供右上角的
**Download** 按钮。两种可行的观看方式：

1. **下载后本地播放**：点开下表链接 → 页面右上角 Download → 用任意播放器打开；
2. **启用 GitHub Pages 后直接在线播放**（推荐，一次配置长期有效）：
   - 仓库 `Settings → Pages → Build and deployment`；
   - Source 选 `Deploy from a branch`，Branch 选 `main`、目录选 `/ (root)`，保存；
   - 约 1 分钟后访问 <https://lISJ323173.github.io/framework/docs/media/>，
     四段视频带播放器，可直接在浏览器里看；
   - 也可以单点某个文件，例如
     <https://lISJ323173.github.io/framework/docs/media/demo-control.mp4>。

> 若 Pages 已启用，上面的 `index.html` 会自动成为视频列表页；
> 未启用时该文件在 GitHub 上只显示源码，不影响仓库使用。

## 说明

- 视频为**桌面演示**：模块与舵机放在桌面上，经杜邦线连接开发板，不是佩戴或整机测试；
- 命令协议见 [interfaces.md](interfaces.md)：`S` + 0–100 + `*` + CRC-8/SMBUS（两位大写十六进制），以 `\n` 结束；
- F103 串口为 **USART2（PA2/PA3）@ 9600**，舵机信号为 **PA6（TIM3_CH1）**；
- 复位后的 `F103 BSP READY` 横幅只发一次，先打开串口再复位才能看到。

## 与代码的对应关系

| 视频 | 相关代码 |
|---|---|
| 硬件展示 | `docs/porting.md`（J-Link、USB-TTL、MPU6050 接线） |
| 控制 | `port/stm32f1/src/f103_servo_demo.cpp`、`device/sg90.hpp`、`port/stm32f1/src/stm32_pwm.cpp` |
| CRC / 越界 / 超时 | `device/checked_servo_command_parser.hpp`、`device/servo_command_parser.hpp`、`module/crc8.hpp` |
| F103 移植 | `port/stm32f1/`（`CMakeLists.txt`、`Core/Src/main.c`、`src/f103_servo_demo.cpp`） |
