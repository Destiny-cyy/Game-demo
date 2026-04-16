# Godot + AI Starter Kit（国内版）

这是配合「AI编程前置知识」手册的实操工具包。把整个 `starter-kit` 文件夹复制到你的 Godot 项目，重命名为 `.agents/`，然后就可以开始使用。

## 使用方式

```
你的Godot项目/
├── .agents/                          ← 把 starter-kit 改名放这里
│   ├── scripts/                      ← 通用工具脚本
│   │   └── resize_image.py           ← 图片裁切缩放
│   ├── skills/
│   │   └── godot-automation/
│   │       ├── SKILL.md              ← AI 读这个来了解有哪些工具
│   │       ├── scripts/              ← Godot 自动化脚本
│   │       └── references/           ← 使用示例
│   └── workflows/
│       └── sync.md                   ← "改了就同步"检查清单
├── AGENTS.md                         ← 从模板复制过来
├── project.godot
└── ...
```

## 快速开始

### 1. 复制并改名

**方法一：用文件管理器操作（推荐新手）**
1. 打开"文件资源管理器"
2. 找到你下载的 `starter-kit` 文件夹
3. **整个文件夹复制**到你的 Godot 项目根目录下
4. 右键重命名为 `.agents`

> ⚠️ Windows 可能会提示"必须输入文件名"——直接命名为 `.agents.`（注意末尾多加一个点），Windows 会自动去掉末尾的点，变成 `.agents`。

**方法二：用终端操作**
```powershell
# 在你的 Godot 项目根目录执行
Copy-Item -Recurse 'path/to/starter-kit' '.agents'
```

### 2. 创建你的 AGENTS.md

把教学包里的 `AGENTS.md.template` 复制到项目根目录，改名为 `AGENTS.md`，然后根据自己的项目修改内容。

### 3. 试用自动化脚本

创建一个标准场景：
```powershell
powershell -ExecutionPolicy Bypass -File .\.agents\skills\godot-automation\scripts\new-godot-control-scene.ps1 `
  -ProjectRoot '.' `
  -ScenePath 'scenes/MainMenu.tscn' `
  -RootName 'MainMenu'
```

给场景挂 Theme：
```powershell
powershell -ExecutionPolicy Bypass -File .\.agents\skills\godot-automation\scripts\set-godot-scene-theme.ps1 `
  -ProjectRoot '.' `
  -ScenePath 'scenes/MainMenu.tscn' `
  -ThemePath 'ui/theme/base_theme.tres'
```

> 💡 **不用自己记这些命令**——告诉 AI "看一下 `.agents/skills/godot-automation/SKILL.md`"，AI 就知道怎么用了。

### 4. 让 AI 知道这些工具

在对话中告诉 AI：「看一下 `.agents/skills/godot-automation/SKILL.md`，用里面的脚本来操作 .tscn 文件」。

## 扩展

随着项目推进，你可以：
- 在 `scripts/` 中添加更多自动化脚本
- 在 `references/` 中记录常用命令
- 在 `workflows/` 中添加更多检查清单
- 更新 `SKILL.md` 让 AI 知道新增的工具

每次项目里踩了坑、AI 犯了重复错误，就把教训固化到这些文件里——这样下次对话就不会再犯。
