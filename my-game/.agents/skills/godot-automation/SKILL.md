---
name: godot-automation
description: Godot 文件自动化：创建场景骨架、挂 Theme、批量操作，把重复步骤沉淀为可复用脚本。
---

# Godot Automation

项目级自动化 Skill，专门处理 **Godot / `.tscn` / UI scaffold / Theme 挂载** 这类重复机械活。

## 核心原则

1. **优先文件级自动化**：能直接改 `.tscn` / 资源文件，就不要在 Godot 编辑器里手动点。
2. **先复用，后新增**：先检查 `{baseDir}/scripts/` 里有没有现成脚本；没有再写新的。
3. **脚本收口到 Skill**：Godot 机械活脚本统一放 `{baseDir}/scripts/`，不散落到项目各处。
4. **结构自动化，设计人工确认**：脚本负责创建骨架、挂资源、批量补丁；布局审美、视觉判断由人工在 Godot 编辑器里确认。
5. **参数化项目根路径**：脚本都接受 `-ProjectRoot`，避免硬编码绝对路径。

## 工作流

### 1. 处理任务前

- 读取目标 `.tscn` / `.gd` 的磁盘最新状态
- 不依赖旧对话里的节点结构记忆
- 如果要改已有场景，先确认根节点名、现有 ext_resource

### 2. 选择执行方式

#### A. 文件级直接自动化（首选）
适用于：
- 创建标准 `Control` 场景
- 给根节点挂 Theme
- 批量给多个场景挂 Theme
- 生成标准 UI 骨架

优先用 `{baseDir}/scripts/*.ps1`。

#### B. 编辑器操作（次选）
只有在文件级方式无法稳定完成时，才手动在 Godot 编辑器中操作。

### 3. 执行后收尾

每次自动化完成后：
1. 明确列出实际改了哪些文件
2. 说明用户下一步要在 Godot 里做的验证
3. 如果新增了脚本，更新本 SKILL 的工具表

## 当前脚本

### `{baseDir}/scripts/new-godot-control-scene.ps1`
创建标准 `Control` 根节点场景，可选自动挂脚本与 Theme。
- `-ProjectRoot`：项目根目录
- `-ScenePath`：场景文件路径（相对于项目根）
- `-RootName`：根节点名
- `-RootType`：根节点类型（默认 `Control`）
- `-ScriptPath`：可选，绑定的 GDScript 路径
- `-ThemePath`：可选，挂载的 Theme 路径
- `-Force`：覆盖已有文件

### `{baseDir}/scripts/set-godot-scene-theme.ps1`
给指定 `.tscn` 的根节点挂 Theme；若缺少对应 `ext_resource`，会自动补上。
- `-ProjectRoot`：项目根目录
- `-ScenePath`：目标场景路径
- `-ThemePath`：Theme 文件路径
- `-RootNodeName`：可选，根节点名（默认自动检测）
- `-Backup`：操作前备份原文件

### `{baseDir}/scripts/attach-theme-to-scenes.ps1`
给多个场景批量挂 Theme；内部循环调用 `set-godot-scene-theme.ps1`。
- `-ProjectRoot`：项目根目录
- `-ScenePaths`：场景路径数组
- `-ThemePath`：Theme 文件路径
- `-Backup`：操作前备份原文件

### `{baseDir}/scripts/create-ui-component-template.ps1`
一次性创建 UI 组件的 `.gd` 脚本 + `.tscn` 场景配对。
- `-ProjectRoot`：项目根目录
- `-ComponentName`：组件名（同时作为 class_name 和文件名）
- `-RootType`：根节点类型（默认 `PanelContainer`）
- `-BaseDir`：输出目录（默认 `scenes/ui/components`）
- `-Force`：覆盖已有文件

### `{baseDir}/scripts/restore-scene-backup.ps1`
从 `.bak` 备份恢复 `.tscn` 场景文件。
- `-ProjectRoot`：项目根目录
- `-ScenePath`：要恢复的场景路径
- `-Force`：确认覆盖（不加 -Force 会拒绝执行，防误操作）

## 何时读取 references

- 常用命令模板、如何调用现有脚本 → 读 `references/common-recipes.md`
