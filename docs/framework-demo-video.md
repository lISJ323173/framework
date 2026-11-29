# 演示视频

四段录屏，分别对应硬件、控制、异常处理和 F103 移植。原始素材为手机拍摄，
已统一压成 720p H.264。

**在线观看**：<https://lisj323173.github.io/framework/docs/media/> （四段视频带播放器，点开即播）

| 视频 | 内容 | 时长 | 大小 | 在线播放 |
|---|---|---|---|---|
| [demo-hardware.mp4](media/demo-hardware.mp4) | 硬件展示：F103 板、MPU6050、SG90 舵机、杜邦线接线与供电 | 2:19 | 1.5 MB | [播放](https://lisj323173.github.io/framework/docs/media/demo-hardware.mp4) |
| [demo-control.mp4](media/demo-control.mp4) | 控制：串口发送 `S<位置>*<CRC>`，舵机随位置指令转动 | 1:32 | 4.4 MB | [播放](https://lisj323173.github.io/framework/docs/media/demo-control.mp4) |
| [demo-crc-guard.mp4](media/demo-crc-guard.mp4) | 异常处理：CRC 校验错误、位置越界、接收超时三种情况的实测表现 | 1:23 | 4.0 MB | [播放](https://lisj323173.github.io/framework/docs/media/demo-crc-guard.mp4) |
| [demo-f103-port.mp4](media/demo-f103-port.mp4) | F103 移植：`port/stm32f1` 参考工程上电与运行 | 0:15 | 0.6 MB | [播放](https://lisj323173.github.io/framework/docs/media/demo-f103-port.mp4) |

## 观看方式

- **在线**：见上表“在线播放”列，或访问 <https://lisj323173.github.io/framework/docs/media/>
  （GitHub Pages 已启用，四个视频带播放器，点开即播）；
- **本地**：克隆仓库后直接打开 `docs/media/*.mp4`；
- GitHub 的文件页（`blob` 链接）不内嵌播放器，只提供 Download 按钮，
  所以本页同时给出 Pages 地址。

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
