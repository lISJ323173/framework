# framework：可移植的分层嵌入式框架

面向 STM32 的分层框架，把「芯片相关」与「业务无关」的代码彻底分开：

```text
application  ── 任务编排：把下面的能力组装成具体功能
     │
module       ── 通用逻辑：CRC、指令状态机、滤波（与芯片无关）
     │
device       ── 器件驱动：SG90、MPU6050、指令解析器
     │
bsp          ── 纯虚接口：IUart / II2c / IPwm / ILog，统一的 bsp::Error
     │
port         ── 芯片实现：把 bsp 接口落到具体 HAL（F407 / F103）
```

同一套 `bsp`/`device`/`module`/`application` 代码在 **F407** 与 **F103** 两块板子上复用，
差别只在 `port/` 与 `Core/`。仓库另带一套**主机侧单元测试**，不接硬件即可验证协议层。

本仓库是**框架本体**；三个基于它的完整项目以 git submodule 形式挂在 `projects/` 下
（二轴云台、运动识别、Webots 仿真），各自保留独立提交历史。

## 框架提供什么

| 层 | 内容 | 与芯片的关系 |
|---|---|---|
| `bsp/` | `IUart`、`II2c`、`IPwm`、`ILog` 纯虚接口 + `bsp::Error` | 无 |
| `port/` | F407 / F103 的接口实现，HAL 调用集中在此 | 有 |
| `device/` | SG90 舵机、MPU6050、指令解析器（含 CRC 校验） | 无 |
| `module/` | CRC-8/SMBUS、舵机指令状态机、滤波 | 无 |
| `application/` | 接收/输出任务、命令队列、健康监测 | 无 |
| `Core/` | 启动、时钟、中断向量、板级初始化 | 有 |
| `tests/host/` | 主机侧 UART、MPU6050、CRC 测试（5 项） | 无 |

## 两个参考实现

| 实现 | 目标板 | 说明 | 实测占用 |
|---|---|---|---|
| 完整演示 | STM32F407ZGT6 | 舵机收发、命令队列、健康监测 + IWDG、启动自检 | Flash 31,880 B / RAM 21,512 B（Release） |
| 移植验证 | STM32F103C8T6 | 阻塞式 UART + TIM3 PWM，`F103_REFERENCE_DEMO=ON` 时只跑 `bsp`/`device`/`port` 这条链 | Flash 26,516 B / RAM 14,040 B（Debug） |

## 构建

```powershell
# F407：完整演示（Release）
cd E:\framework
cmake --preset Release
cmake --build --preset Release        # build/Release/framework.elf

# F103：移植验证（只跑参考 demo，不含云台控制）
cd E:\framework\port\stm32f1
cmake --preset Debug -DF103_REFERENCE_DEMO=ON
cmake --build --preset Debug          # port/stm32f1/build/Debug/f103_ref.elf

# 主机单元测试
cd E:\framework
cmake -S tests/host -B tests/host/build -G Ninja
cmake --build tests/host/build
ctest --test-dir tests/host/build --output-on-failure   # 预期 5/5 通过
```

烧录目标：F407 选 `STM32F407ZG`，F103 选 `STM32F103C8`；串口接线与 J-Link 引脚见
[移植与构建指南](docs/porting.md)。

## 子仓库

`projects/` 下通过 git submodule 关联三个独立项目，各自可单独 clone：

| 子仓库 | 内容 |
|---|---|
| [yaw-pitch-gimbal](https://github.com/lISJ323173/yaw-pitch-gimbal) | 二轴自稳云台（F103 + FreeRTOS + 蓝牙遥测 + 双轴目标控制） |
| [EmbeddedAI](https://github.com/lISJ323173/EmbeddedAI) | MPU6050 人体运动状态识别（F407 + int8 定点推理） |
| [webots-](https://github.com/lISJ323173/webots-) | Webots 仿真侧工作 |

```bash
git clone --recurse-submodules https://github.com/lISJ323173/framework.git
# 已 clone 过则补拉
git submodule update --init --recursive
```

子仓库更新后，本仓库记录的只是它们各自的一个提交号：在子目录里 `git pull` 后，
回到根目录提交一次指针变更。

## 文档

### 框架文档

- [架构设计](docs/architecture.md)：分层职责、数据流、健康监测/IWDG、任务优先级与栈余量证据。
- [接口说明](docs/interfaces.md)：UART、CAN、I2C、PWM 接口约定，指令协议与 CRC，地址/超时/缓冲区生命周期。
- [移植与构建指南](docs/porting.md)：F407/F103 构建命令、ELF 路径、J-Link 目标、接线与验证范围。
- [验收记录](docs/acceptance.md)：目标板/构建矩阵、实测证据、提交追溯、剩余待验证边界。
- [取舍与踩坑记录](docs/notes.md)：为什么这样拆分、参数取舍、真实调试中遇到的问题。
- [演示视频](docs/framework-demo-video.md)：硬件、控制、CRC/越界/超时、F103 移植四段录屏（[在线播放](https://lisj323173.github.io/framework/docs/media/)）。
- [AI Agent 协作记录](docs/agent/README.md)：四份 Agent 会话导出与未附记录的说明。

### 子项目文档（二轴自稳云台）

以下三份文档描述的是**子项目 `yaw-pitch-gimbal`** 的内容，代码在
`projects/yaw-pitch-gimbal`，此处保留镜像便于对照框架：

- [云台开发记录](docs/gimbal.md)
- [云台功能验收与已知限制](docs/gimbal-acceptance.md)
- [云台演示视频](docs/gimbal-demo-video.md)

> 文档语言约定：README、`docs/notes.md` 用中文；架构/接口/移植/验收文档保留英文，
> 便于与代码接口名、日志和提交记录对应。

## 目录结构

| 目录 | 职责 |
|---|---|
| `Core/` | STM32F407 启动、时钟、外设初始化、中断向量、`main` 和 IWDG |
| `Drivers/` | ST CMSIS 与 STM32F4 HAL（厂商代码，只读） |
| `Middlewares/` | FreeRTOS 10.3.1 与 CMSIS-RTOS2 |
| `bsp/` | UART、CAN、I2C、PWM 和日志的纯虚接口，以及统一的 `bsp::Error` |
| `port/` | BSP 接口的芯片实现；HAL 适配集中在这里（含 `port/stm32f1`） |
| `device/` | SG90、MPU6050、指令解析器与带 CRC 校验的解析器 |
| `module/` | CRC-8/SMBUS 与舵机指令状态机 |
| `application/` | 舵机接收/输出任务、上下文和命令队列 |
| `config/` | 预留的板级参数表 |
| `tests/host/` | 主机侧 UART、MPU6050 与 CRC 测试 |
| `docs/` | 架构、接口、移植、验收、演示与子项目文档 |

## 快速开始

### F407 完整演示

```powershell
cd E:\framework
cmake --preset Release
cmake --build --preset Release
```

ELF：`build/Release/framework.elf`，J-Link 目标 `STM32F407ZG`，USB-TTL 115200 8N1。
应用只接受带 CRC 的指令帧，例如 `S50*B1\n`；旧的纯文本 `S50\n` 会被拒绝。

### F103 移植验证

```powershell
cd E:\framework\port\stm32f1
cmake --preset Debug -DF103_REFERENCE_DEMO=ON
cmake --build --preset Debug
```

ELF：`port/stm32f1/build/Debug/f103_ref.elf`，J-Link 目标 `STM32F103C8`。
串口为 **USART2（PA2/PA3）@ 9600**，舵机信号 **PA6（TIM3_CH1）**。

### 主机测试

```powershell
cmake -S tests/host -B tests/host/build -G Ninja
cmake --build tests/host/build
ctest --test-dir tests/host/build --output-on-failure
```

## 框架基线历史

F407 Release 固件占用 `31,880 B` Flash、`21,512 B` RAM（`2d730b6`）；加入日志前的基线为
`31,576 B`（`a0c1025`）。F103 阻塞式 UART + TIM3 PWM 移植基线见提交 `7976c73`。

启动期 UART 日志已验证：

```text
[INFO] USART1 ready
[WARN] IMU identity unsupported
```

外部 CAN 总线、真实 MPU6050 的唤醒与采样、HC-05 无线链路，以及运行期并发日志仍待完成。
详情见 [验收记录](docs/acceptance.md) 和 [接口说明](docs/interfaces.md)。
