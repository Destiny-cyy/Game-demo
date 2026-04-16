extends Node2D

# 地图配置
const GRID_SIZE: int = 13       # 13x13 格子
const CELL_SIZE: int = 64      # 每格 64 像素
const TOTAL_SIZE: int = GRID_SIZE * CELL_SIZE  # 总像素 832x832

# 格子类型
enum CellType {
	EMPTY = 0,      # 空地
	WALL = 1,       # 边界墙
	PILLAR = 2,     # 固定障碍物（金属柱）
	MYSTERY_BOX = 3 # 盲盒
}

# 地图数据
var grid: Array = []  # 二维数组，存储每个格子的类型

# 节点引用
@onready var grid_container: Node2D = $GridContainer
@onready var obstacles_container: Node2D = $Obstacles

func _ready() -> void:
	_initialize_grid()
	_generate_map()
	_draw_grid_background()
	_draw_obstacles()

func _initialize_grid() -> void:
	# 初始化 13x13 网格
	grid.clear()
	for y in range(GRID_SIZE):
		grid.append([])
		for x in range(GRID_SIZE):
			grid[y].append(CellType.EMPTY)

func _generate_map() -> void:
	# 1. 设置边界墙
	for i in range(GRID_SIZE):
		grid[0][i] = CellType.WALL       # 上边
		grid[GRID_SIZE-1][i] = CellType.WALL  # 下边
		grid[i][0] = CellType.WALL       # 左边
		grid[i][GRID_SIZE-1] = CellType.WALL  # 右边

	# 2. 放置固定障碍物（金属柱），每 2-3 格一个
	for y in range(2, GRID_SIZE - 2, 3):
		for x in range(2, GRID_SIZE - 2, 3):
			grid[y][x] = CellType.PILLAR

	# 3. 放置盲盒（40%-50% 密度）
	var random := RandomNumberGenerator.new()
	random.randomize()

	for y in range(1, GRID_SIZE - 1):
		for x in range(1, GRID_SIZE - 1):
			# 跳过边界、柱子、玩家和敌人出生点
			if grid[y][x] != CellType.EMPTY:
				continue
			if _is_spawn_area(x, y):
				continue
			# 50% 概率放置盲盒
			if random.randf() < 0.5:
				grid[y][x] = CellType.MYSTERY_BOX

func _is_spawn_area(x: int, y: int) -> bool:
	# 玩家出生点（左下角）
	if (x <= 2 and y >= GRID_SIZE - 3):
		return true
	# 敌人出生点（右上角）
	if (x >= GRID_SIZE - 3 and y <= 2):
		return true
	return false

func _draw_grid_background() -> void:
	# 绘制空地格子背景（浅色格子）
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var cell := ColorRect.new()
			cell.size = Vector2(CELL_SIZE - 1, CELL_SIZE - 1)  # 留出格子间隙
			cell.position = Vector2(x * CELL_SIZE + 0.5, y * CELL_SIZE + 0.5)
			cell.color = Color(0.9, 0.85, 0.75, 1)  # 浅米色
			grid_container.add_child(cell)

func _draw_obstacles() -> void:
	# 遍历网格，创建障碍物视觉表现
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var cell_type: int = grid[y][x]
			var world_pos := Vector2(x * CELL_SIZE + CELL_SIZE/2, y * CELL_SIZE + CELL_SIZE/2)

			match cell_type:
				CellType.WALL:
					# 边界墙，深灰色方块
					_draw_wall(world_pos)
				CellType.PILLAR:
					# 固定障碍物，金属柱子
					_draw_pillar(world_pos)
				CellType.MYSTERY_BOX:
					# 盲盒，木箱子
					_draw_mystery_box(world_pos, x, y)

func _draw_wall(pos: Vector2) -> void:
	var wall := ColorRect.new()
	wall.size = Vector2(CELL_SIZE, CELL_SIZE)
	wall.position = pos - Vector2(CELL_SIZE/2, CELL_SIZE/2)
	wall.color = Color(0.25, 0.25, 0.25, 1)  # 深灰色
	obstacles_container.add_child(wall)

func _draw_pillar(pos: Vector2) -> void:
	var pillar := ColorRect.new()
	pillar.size = Vector2(CELL_SIZE - 8, CELL_SIZE - 8)
	pillar.position = pos - Vector2((CELL_SIZE - 8)/2, (CELL_SIZE - 8)/2)
	pillar.color = Color(0.6, 0.6, 0.6, 1)  # 金属灰
	pillar.z_index = 1
	obstacles_container.add_child(pillar)

func _draw_mystery_box(pos: Vector2, grid_x: int, grid_y: int) -> void:
	var box := ColorRect.new()
	box.size = Vector2(CELL_SIZE - 8, CELL_SIZE - 8)
	box.position = pos - Vector2((CELL_SIZE - 8)/2, (CELL_SIZE - 8)/2)
	box.color = Color(0.85, 0.55, 0.2, 1)  # 棕色木箱
	box.z_index = 1
	box.set_meta("grid_pos", Vector2i(grid_x, grid_y))
	obstacles_container.add_child(box)

func get_cell_type(grid_x: int, grid_y: int) -> int:
	if grid_x < 0 or grid_x >= GRID_SIZE or grid_y < 0 or grid_y >= GRID_SIZE:
		return CellType.WALL
	return grid[grid_y][grid_x]

func is_walkable(grid_x: int, grid_y: int) -> bool:
	var cell_type := get_cell_type(grid_x, grid_y)
	return cell_type == CellType.EMPTY

func remove_mystery_box(grid_x: int, grid_y: int) -> void:
	# 打开盲盒后，从网格中移除
	if get_cell_type(grid_x, grid_y) == CellType.MYSTERY_BOX:
		grid[grid_y][grid_x] = CellType.EMPTY
