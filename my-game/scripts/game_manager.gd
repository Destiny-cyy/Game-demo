extends Node2D

# 游戏管理器 - 第一阶段只需要显示地图和玩家
@onready var game_map: Node2D = $Map
@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	print("游戏开始！")
	print("使用 方向键 或 WASD 移动角色")

func _process(delta: float) -> void:
	# 暂时不需要额外的游戏逻辑
	pass
