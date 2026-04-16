extends CharacterBody2D

# 玩家属性
var grid_size: int = 64       # 每格大小
var direction: Vector2 = Vector2.DOWN  # 当前朝向

# 移动参数
const MOVE_DURATION := 0.2    # 移动一个格子所需时间（秒）
var move_timer: float = 0.0
var start_pos: Vector2 = Vector2.ZERO
var target_pos: Vector2 = Vector2.ZERO

# 状态机
enum State { IDLE, MOVING }
var state: State = State.IDLE

# 游戏地图引用
var game_map: Node2D = null

# 节点引用
@onready var body: ColorRect = $Body
@onready var arrow: ColorRect = $Arrow
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	# 初始位置在地图中间，确保在屏幕内可见
	position = Vector2(6 * grid_size + grid_size/2, 6 * grid_size + grid_size/2)
	# 设置碰撞层，不要和其他物体碰撞
	collision_layer = 0
	collision_mask = 0

	# 设置相机
	camera.position = Vector2.ZERO
	camera.zoom = Vector2(1, 1)

func _physics_process(delta: float) -> void:
	match state:
		State.IDLE:
			_process_idle()
		State.MOVING:
			_process_moving(delta)

func _process_idle() -> void:
	# 获取当前按下的方向
	var input_dir := _get_input_direction()
	if input_dir != Vector2.ZERO:
		direction = input_dir
		_update_direction()

		# 计算目标格子
		var current_grid := _get_current_grid()
		var target_grid := current_grid + Vector2i(input_dir)

		# 检查目标格子是否可通行
		if _can_move_to(target_grid.x, target_grid.y):
			_start_move(target_grid)

func _process_moving(delta: float) -> void:
	# 移动动画
	move_timer += delta
	var t := move_timer / MOVE_DURATION

	if t >= 1.0:
		# 到达目标位置，精确停在格子中心
		position = target_pos
		state = State.IDLE
		move_timer = 0.0

		# 检查是否继续按着方向键
		var input_dir := _get_input_direction()
		if input_dir != Vector2.ZERO:
			# 继续移动
			var current_grid := _get_current_grid()
			var next_grid: Vector2i = current_grid + Vector2i(input_dir)
			if _can_move_to(next_grid.x, next_grid.y):
				_start_move(next_grid)
	else:
		# 平滑移动
		position = start_pos.lerp(target_pos, t)

func _start_move(target_grid: Vector2i) -> void:
	start_pos = position
	target_pos = Vector2(target_grid.x * grid_size + grid_size/2, target_grid.y * grid_size + grid_size/2)
	move_timer = 0.0
	state = State.MOVING

func _get_input_direction() -> Vector2:
	var input_dir := Vector2.ZERO

	if Input.is_action_pressed("ui_left") or Input.is_action_pressed("move_left"):
		input_dir.x = -1
	elif Input.is_action_pressed("ui_right") or Input.is_action_pressed("move_right"):
		input_dir.x = 1
	elif Input.is_action_pressed("ui_up") or Input.is_action_pressed("move_up"):
		input_dir.y = -1
	elif Input.is_action_pressed("ui_down") or Input.is_action_pressed("move_down"):
		input_dir.y = 1

	return input_dir

func _get_current_grid() -> Vector2i:
	return Vector2i(int(position.x / grid_size), int(position.y / grid_size))

func _can_move_to(grid_x: int, grid_y: int) -> bool:
	# 获取地图引用（延迟获取，避免循环引用）
	if game_map == null:
		game_map = get_tree().get_first_node_in_group("game_map")

	# 如果有地图，检查目标格子是否可通行
	if game_map != null and game_map.has_method("is_walkable"):
		return game_map.is_walkable(grid_x, grid_y)

	# 默认不允许移动到边界外
	var map_size := 13
	if grid_x < 0 or grid_x >= map_size or grid_y < 0 or grid_y >= map_size:
		return false

	return true

func _update_direction() -> void:
	# 根据方向旋转箭头指示
	var angle: float = 0.0
	if direction == Vector2.RIGHT:
		angle = PI / 2
	elif direction == Vector2.DOWN:
		angle = PI
	elif direction == Vector2.LEFT:
		angle = -PI / 2
	elif direction == Vector2.UP:
		angle = 0
	arrow.rotation = angle
