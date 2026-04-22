# 🎮 GDD - 泡泡乱斗

## 1. 游戏名称与概述

**泡泡乱斗** - 俯视角竞技乱斗游戏，玩家在格子地图上用武器击杀 AI 敌人，先达成 10 杀获胜。

---

## 2. 核心机制

| # | 机制名称 | 玩家输入 | → 游戏处理 | → 输出反馈 | Godot 实战技能 |
|---|---------|---------|-----------|-----------|---------------|
| 1 | **四方向移动** | 方向键 / WASD | 检测目标格子是否可通行 | 角色移动到相邻格子 | `CharacterBody2D` + `move_and_slide()` 网格移动 |
| 2 | **武器攻击** | 空格键 / J | 向当前朝向发射武器飞行物 | 破坏障碍物 或 击杀敌人 | `Area2D` 碰撞检测 + `Timer` 冷却 |
| 3 | **道具系统** | 经过道具格（自动） | 拾取并应用效果 | 武器升级 / 护盾 / 无敌 / 加速 | `Area2D` 拾取检测 + `Signal` 通知 |
| 4 | **AI 敌人** | 无（自动） | 寻路移动 + 检测攻击 + 死亡复活 | AI 击杀玩家 或 被玩家击杀 | `DetectionArea (Area2D)` 感知玩家 + 独立 `AttackCooldown (Timer)` |
| 5 | **复活机制** | 无（自动） | 死亡后 3 秒在随机空地复活 | 玩家 / AI 重新进入战场 | `Timer` 复活倒计时 |
| 6 | **胜负判定** | 无（自动） | 实时统计击杀数 | 达到 10 杀 → 游戏结束 | `Autoload` 全局状态管理 |
| 7 | **特殊地形** | 踩上传送点 / 粘滞格 | 传送随机位置 / 定身 | 位置变化 / 无法移动 | `Area2D` 触发 + `Timer` 定身 |

**武器升级路线：**
- 初始：锤子（1 格范围）
- 升级：火枪 / 雷电（3 格范围，15% 概率）
- 大招：整行武器（5% 概率）

**道具效果：**
| 道具 | 效果 | 持续 |
|-----|------|-----|
| 护盾 | 免疫下一次死亡 | 永久（直到触发） |
| 无敌 | 免疫所有伤害 | 3 秒 |
| 鞋子 | 移动速度翻倍 | 5 秒 |

---

## 3. 胜负条件

| 条件 | 结果 |
|-----|-----|
| 玩家击杀数 = 10 | **玩家胜利** |
| AI 击杀数 = 10 | **AI 胜利** |

**Godot 实战技能：** `Signal` 信号广播游戏结束事件

---

## 4. MVP 范围

| 做 | 不做 | Godot 实战技能 |
|---|------|---------------|
| ✅ 13×13 格子地图 | ❌ 剧情模式 | `TileMapLayer` 瓦片地图搭建 |
| ✅ 不可破坏墙壁（边界） | ❌ 多人联机 | `TileMapLayer` 固定障碍物层 |
| ✅ 可破坏障碍物（打开后掉落道具） | ❌ 道具商店 | `Area2D` 碰撞检测 |
| ✅ 四方向格子移动 | ❌ 成就系统 | `CharacterBody2D` + `move_and_slide()` |
| ✅ 武器系统（锤子 → 火枪/雷电 → 整行） | ❌ 排行榜 | `Area2D` 攻击范围 + `Timer` 冷却 |
| ✅ 道具掉落与拾取 | ❌ 音效 / 背景音乐 | `instantiate()` 动态生成 + `Area2D` 拾取 |
| ✅ 3 个 AI 敌人 | ❌ 皮肤 / 外观定制 | `instantiate()` 动态生成 |
| ✅ AI 移动 + 攻击 + 复活 | ❌ 地图编辑器 | AI 行为逻辑 + `Timer` |
| ✅ 传送点（随机传送） | ❌ 每日挑战 | `Area2D` 触发 |
| ✅ 粘滞地块（定身） | ❌ 社交功能 | `Timer` 定身持续 |
| ✅ 胜负判定（10 杀） | ❌ 教程模式 | `Autoload` 全局状态 |
| ✅ 游戏结束画面 | ❌ 存档系统 | `Signal` + 场景切换 |

---

## 5. 游戏流程（场景切换）

```
主菜单场景 (MenuScene)
    ↓ [开始按钮]
GameScene (游戏主场景)
    ↓ [10杀达成]
结算场景 (ResultScene)
    ↓ [再来一局]
    └──────→ (返回 GameScene)
```

**Godot 实战技能：** `Autoload` 全局脚本管理游戏状态，场景切换用 `get_tree().change_scene_to_file()`

---

## 6. 核心节点架构

### 6.1 游戏主场景 GameScene (Node2D)

```
GameScene (Node2D)                   ← 游戏主场景根节点
├── TileMapLayer                     ← 地图（墙壁 + 地面 + 特殊地块）
├── Obstacles (Node2D)               ← 可破坏障碍物容器
│   ├── Obstacle_1 (Area2D)
│   ├── Obstacle_2 (Area2D)
│   └── ...
├── Items (Node2D)                   ← 掉落道具容器（动态实例化）
├── Player (CharacterBody2D)         ← 玩家角色
│   ├── Sprite2D                     ← 角色外观
│   ├── CollisionShape2D            ← 碰撞范围
│   ├── WeaponArea (Area2D)          ← 武器攻击范围判定
│   └── AttackCooldown (Timer)      ← 攻击冷却计时器
├── Enemies (Node2D)                 ← AI 敌人容器（动态实例化）
│   ├── Enemy_1 (CharacterBody2D)
│   ├── Enemy_2 (CharacterBody2D)
│   └── Enemy_3 (CharacterBody2D)
├── Teleporters (Node2D)             ← 传送点容器
│   ├── Teleporter_1 (Area2D)
│   └── ...
├── StickyTiles (Node2D)             ← 粘滞地块容器
├── UI (CanvasLayer)                 ← 界面层
│   ├── KillCounter (Label)          ← 击杀计数显示
│   ├── WeaponIcon (TextureRect)     ← 当前武器图标
│   └── StatusIcons (HBoxContainer)  ← 状态图标（护盾/无敌/鞋子）
└── EnemyRespawnTimer (Timer)       ← AI 敌人复活倒计时全局计时器
```

### 6.2 道具模板 Item（动态生成）

```
Item (Area2D)                        ← 掉落道具（instantiate 实例化）
├── Sprite2D                         ← 道具外观（对应不同道具类型）
└── CollisionShape2D                 ← 拾取范围判定
```

### 6.3 敌人模板 Enemy（动态生成）

```
Enemy (CharacterBody2D)              ← AI 敌人（instantiate 模板克隆）
├── Sprite2D                         ← 敌人外观
├── CollisionShape2D                 ← 碰撞范围
├── DetectionArea (Area2D)          ← 感知范围（发现玩家）
└── AttackCooldown (Timer)          ← 攻击冷却计时器（每个Enemy独立）
```

---

## 7. 开发步骤

每步可独立验证，验证后再进入下一步。

| 步骤 | 内容 | 依赖 | 验证方式 |
|-----|------|------|---------|
| 1 | **地图搭建** - TileMapLayer 绘制 13×13 墙壁、空地、特殊格 | 无 | 地图显示正常，角色不会穿墙 |
| 2 | **玩家移动** - CharacterBody2D 四方向格子移动 | 步骤1 | 方向键控制玩家上下左右移动 |
| 3 | **玩家攻击** - WeaponArea 检测 + AttackCooldown 冷却 | 步骤2 | 按空格/J 发射武器，命中障碍物 |
| 4 | **可破坏障碍物** - Obstacles (Area2D) 被武器击中后消失 | 步骤1,3 | 武器打开障碍物，70% 掉落道具 |
| 5 | **道具掉落与拾取** - Item 实例化 + 拾取检测 | 步骤4 | 打开障碍物后道具出现，玩家经过自动拾取 |
| 6 | **AI 移动** - Enemy 检测玩家 + 格子寻路移动 | 步骤1,2 | AI 能朝玩家方向移动，不穿墙 |
| 7 | **AI 攻击** - DetectionArea 发现玩家 + AttackCooldown | 步骤3,6 | AI 进入攻击范围后发射武器 |
| 8 | **复活机制** - 玩家/AI 死亡后 3 秒在出生点复活 | 步骤6,7 | 击杀后 3 秒看到角色重新出现 |
| 9 | **胜负判定** - Autoload 全局击杀计数 | 步骤8 | 击杀数达到 10 时游戏结束 |
| 10 | **特殊地形** - Teleporter (Area2D) 传送 + StickyTile 定身 | 步骤1 | 踩上传送点瞬间移动到随机位置，踩上粘滞格无法移动 |
| 11 | **UI 界面** - KillCounter、WeaponIcon、StatusIcons | 步骤9 | HUD 显示击杀数、武器图标、状态图标 |
| 12 | **场景切换** - 主菜单 → 游戏 → 结算 | 步骤9,11 | 点击"开始"进入游戏，10杀后进入结算，"再来一局"回到游戏 |

**Godot 技能速查：**
- `TileMapLayer` - 步骤1
- `CharacterBody2D` + `move_and_slide()` - 步骤2,6
- `Area2D` 碰撞检测 - 步骤3,4,5,7,10
- `Timer` - 步骤3,7,8,10
- `Signal` - 步骤5,8,9
- `instantiate()` - 步骤4,5,7
- `Autoload` - 步骤9
- `get_tree().change_scene_to_file()` - 步骤12

---

*版本：1.3 | 日期：2026-04-22*
*更新：同步节点树架构 + 开发步骤章节（12步独立验证）*
