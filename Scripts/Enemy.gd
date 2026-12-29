extends CharacterBody2D

# Devriye gezen düşman. "Traps" grubunda olduğu için oyuncuya değince
# player.gd içindeki mevcut ölüm sistemi otomatik çalışır.

# --------- VARIABLES ---------- #

@export var speed : float = 80.0
@export_enum("Sağ:1", "Sol:-1") var start_direction : int = 1
@export var turn_at_ledges : bool = true # Zemin bitince geri dön (uçuruma düşme)
@export var patrol_distance : float = 0.0 # 0 = sınırsız; >0 ise başlangıç noktasından bu kadar uzaklaşınca döner

var direction : int = 1
var origin_x : float = 0.0
var is_dead : bool = false

@onready var sprite = $AnimatedSprite2D
@onready var ledge_check = $LedgeCheck

# --------- BUILT-IN FUNCTIONS ---------- #

func _ready():
	direction = start_direction
	origin_x = global_position.x
	sprite.play("Walk")
	update_direction_visuals()
	# Düşman oyuncunun fiziksel olarak yolunu kesmesin / oyuncu düşmanı itmesin
	for player in get_tree().get_nodes_in_group("Player"):
		add_collision_exception_with(player)

func _physics_process(delta):
	if is_dead:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	velocity.x = direction * speed
	move_and_slide()

	if is_on_floor() and should_turn():
		turn_around()

# --------- CUSTOM FUNCTIONS ---------- #

# Dönmek gerekiyor mu? (duvar, uçurum veya devriye sınırı)
func should_turn() -> bool:
	if is_on_wall():
		return true
	if turn_at_ledges and not ledge_check.is_colliding():
		return true
	if patrol_distance > 0.0:
		var offset = global_position.x - origin_x
		# Sadece sınırdan DIŞARI doğru gidiyorsa dön (aksi halde takılıp kalır)
		if abs(offset) >= patrol_distance and sign(offset) == direction:
			return true
	return false

func turn_around():
	direction *= -1
	update_direction_visuals()

# Sprite'ı ve uçurum ışınını yürüdüğü yöne çevir
func update_direction_visuals():
	sprite.flip_h = direction < 0
	ledge_check.position.x = abs(ledge_check.position.x) * direction
	ledge_check.force_raycast_update()

func take_hit():
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	remove_from_group("Traps")
	$CollisionShape2D.set_deferred("disabled", true)
	sprite.play("Death")
