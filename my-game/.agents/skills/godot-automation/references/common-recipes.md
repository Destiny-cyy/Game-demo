# 常用菜谱

> 以下命令示例中的路径需要替换为你自己项目的实际路径。

## 1. 创建标准 Control 场景

```powershell
powershell -ExecutionPolicy Bypass -File .\.agents\skills\godot-automation\scripts\new-godot-control-scene.ps1 `
  -ProjectRoot '.' `
  -ScenePath 'scenes/MainMenu.tscn' `
  -RootName 'MainMenu'
```

可选参数：
- `-RootType`：根节点类型（默认 `Control`），可改为 `PanelContainer`、`MarginContainer` 等
- `-ScriptPath`：同时绑定一个 GDScript
- `-ThemePath`：同时挂载 Theme
- `-Force`：覆盖已有同名场景

完整示例（创建 + 挂脚本 + 挂 Theme）：
```powershell
powershell -ExecutionPolicy Bypass -File .\.agents\skills\godot-automation\scripts\new-godot-control-scene.ps1 `
  -ProjectRoot '.' `
  -ScenePath 'scenes/ui/SettingsMenu.tscn' `
  -RootName 'SettingsMenu' `
  -ScriptPath 'scripts/ui/settings_menu.gd' `
  -ThemePath 'ui/theme/base_theme.tres'
```

## 2. 给已有场景挂 Theme

```powershell
powershell -ExecutionPolicy Bypass -File .\.agents\skills\godot-automation\scripts\set-godot-scene-theme.ps1 `
  -ProjectRoot '.' `
  -ScenePath 'scenes/MainMenu.tscn' `
  -ThemePath 'ui/theme/base_theme.tres' `
  -Backup
```

- `-RootNodeName`：手动指定根节点名（默认自动检测）
- `-Backup`：操作前自动备份为 `.bak` 文件

## 3. 给多个场景批量挂 Theme

```powershell
powershell -ExecutionPolicy Bypass -File .\.agents\skills\godot-automation\scripts\attach-theme-to-scenes.ps1 `
  -ProjectRoot '.' `
  -ScenePaths @(
    'scenes/MainMenu.tscn',
    'scenes/GameScene.tscn',
    'scenes/SettingsMenu.tscn'
  ) `
  -ThemePath 'ui/theme/base_theme.tres' `
  -Backup
```

## 4. 创建 UI 组件模板（.gd + .tscn 一键配对）

```powershell
powershell -ExecutionPolicy Bypass -File .\.agents\skills\godot-automation\scripts\create-ui-component-template.ps1 `
  -ProjectRoot '.' `
  -ComponentName 'HealthBar'
```

默认输出到 `scenes/ui/components/`，可用 `-BaseDir` 改目录，`-RootType` 改根节点类型。

## 5. 从备份恢复场景

```powershell
powershell -ExecutionPolicy Bypass -File .\.agents\skills\godot-automation\scripts\restore-scene-backup.ps1 `
  -ProjectRoot '.' `
  -ScenePath 'scenes/MainMenu.tscn' `
  -Force
```

前提：该场景之前用 `-Backup` 参数操作过，生成了 `.bak` 文件。

## 6. 什么时候别直接跑脚本

以下情况先停一下，转人工在 Godot 编辑器中操作：
- 你还没决定页面信息层级和布局方案
- 这是审美/交互判断，不是机械活
- 这次改动会连带业务逻辑一起变
