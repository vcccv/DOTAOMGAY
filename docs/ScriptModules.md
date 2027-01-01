# DotA OMGAY 脚本目录

## 从哪里开始找

脚本入口是 [scripts/war3map.j](../scripts/war3map.j)。Wave 在原有位置展开各模块的 `#include`。有的文件通过目录清单引入，有的直接从入口引入。查加载顺序时，从入口沿引用向下找。主初始化流程仍在 `//! inject main` 内。

| 想查的内容 | 起点 |
| --- | --- |
| 英雄技能归属 | [英雄总清单](../scripts/Map/Behaviors/Heroes/_include) → 属性目录 → 英雄目录的 `_include` → 具体技能 |
| 技能注册和字符串回调 | [SkillDefinitions.j](../scripts/Map/Definitions/SkillDefinitions.j)、[AbilityEventBindings.j](../scripts/Map/Definitions/AbilityEventBindings.j) |
| 神杖升级 | [ScepterUpgradeDefinitions.j](../scripts/Map/Definitions/ScepterUpgradeDefinitions.j) |
| 物品购买、合成、拾取和使用 | [ItemTransactions](../scripts/Map/GamePlay/ItemTransactions) |
| 槽位、物品创建和破损恢复 | [Inventory](../scripts/Map/_CoreSystems/ItemSystem/Inventory) |
| 单件物品效果 | [Items](../scripts/Map/Behaviors/Items) 下的 `_effects` 和 `_include`，另查入口直接包含的文件 |
| 选人、升级、死亡和买活 | [HeroLifecycle](../scripts/Map/GamePlay/HeroLifecycle) |
| 伤害与减免 | [伤害调用](../scripts/Map/_CoreSystems/UnitSystem/Damage)、[伤害事件](../scripts/Map/Behaviors/DamageSystem.j) |
| 限时技能、弹道和视野 | [Timed](../scripts/Map/_CoreSystems/AbilitySystem/Timed)、[Effects](../scripts/Map/_CoreSystems/UtilitiesSystem/Effects) |
| 快捷键绑定 | [HotkeyBindings.j](../scripts/Map/_CoreSystems/SkillSystem/HotkeyBindings.j) |

## 追踪一次死亡事件

1. 在 [DeathEvent.j](../scripts/Map/GamePlay/HeroLifecycle/Events/DeathEvent.j) 中找到 `RegisterHeroDeathEvent`，查看各回调的注册顺序。
2. 跟随 `U7X` 到 [HeroDeath.j](../scripts/Map/GamePlay/HeroLifecycle/Death/HeroDeath.j)，查看死亡判定及结算。
3. 在 [KillRewards.j](../scripts/Map/GamePlay/HeroLifecycle/Death/KillRewards.j) 核对金钱与经验分配，在 [FirstBlood.j](../scripts/Map/GamePlay/HeroLifecycle/Death/FirstBlood.j) 核对一血处理。

## 继续拆分时

函数移动后仍可能依赖全局变量、计时器、哈希表和字符串回调。改名时也要搜索 `ExecuteFunc`、`SaveStr` 以及传给注册接口的字符串。后续迁移 Lua 时，可先把数值计算和查询逻辑分开，再为计时器、单位句柄和事件注册明确创建与清理位置。

## 本地验证

在仓库根目录依次运行调试和优化编译。

```powershell
.\lua53.exe compiler\scripts\init.lua script --jasshelper --jasshelper_debug
.\lua53.exe compiler\scripts\init.lua script --jasshelper --jasshelper_optimization
```

独立用例的编译与进图步骤见 [tests/README.md](../tests/README.md)。编译通过后，涉及事件时序或 UI 的修改仍需在 Warcraft III 1.27a 中验证。
