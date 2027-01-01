# DotA OMGAY 独立自动化测试目录 (`tests/`)

本目录完全独立于正式地图代码（不修改 `scripts/war3map.j`、`save/init.lua` 或任何地图物编）。

## 目录结构

- `run_test.lua`：独立构建与执行器。将指定测试套件临时注入 `logs/1_war3map.j`，编译并打包到独立的 `logs/temp_test.w3x`，自动启动魔兽 1.27a 跑完测试并轮询读取结果日志。
- `framework/TestHarness.j`：通用 vJASS 断言与内存只读诊断库。通过 YDWE `EXExecuteScript` + Lua `io.open` 实时落盘到 `logs/test_results/<SuiteName>.log`（每条日志即时 close，即便魔兽崩溃也能保留崩溃前的最后一条记录）。
- `runtime/test_logger.lua`：测试图内附带的 Lua 日志模块（参考 Arena 项目方案）。
- `suites/*.j`：各专题自动化测试套件。

## 运行方式

```powershell
# 仅验证测试套件编译通过
.\lua53.exe tests\run_test.lua SlarkTruesightTest --jasshelper_debug --compile_only

# 编译、打包独立测试图并自动进图跑完收集日志（可加 --autokill 跑完自动关闭魔兽）
.\lua53.exe tests\run_test.lua SlarkTruesightTest --jasshelper_debug --timeout=60 --autokill
```

日志输出位置：`logs/test_results/<SuiteName>.log`。
