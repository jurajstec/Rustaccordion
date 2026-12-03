extends CharacterBody2D

@onready var timer: Timer = $Timer #timer declaration
const SPEED = 280.0 # Horizontal movement speed
const ASCEND_SPEED = 300.0 # Maximum upward flight speed
@export var deceleration = 500.0 # How quickly the player slows down horizontally


const FLIGHT_ACCELERATION = 1800.0 # Upward acceleration while flying
const TAKEOFF_BOOST = 270.0 # Initial boost when taking off from the ground
const AIR_BOOST_DURATION = 0.1 # Duration of the extra mid-air boost
const AIR_BOOST_ACCELERATION = 1900.0 # Strength of the extra mid-air boost
const AIR_BOOST_COST = 0.10


@export var max_energy: float = 1.3 
@export var recharge_speed: float = 4.5 
var energy_left: float 
@export var max_health: float = 6.0
var health: float
var displayed_health: float 
@export var health_bar_speed: float = 100.0
var flying = false


var air_boost_time: float # Time for the extra mid-air boost(declared in the script a bit below)

#attack
var facing_direction = Vector2.RIGHT #sets the starting direction (in what direction will the accordion expand into?) It starts right because why not and changes below in the movement


# Stamina bar
@onready var stamina_bar: ProgressBar = $StaminaBar
# Health bar
@onready var health_bar: ProgressBar = $"../CanvasLayer/HealthBar"


func _ready() -> void:
	energy_left = max_energy
	stamina_bar.max_value = max_energy
	stamina_bar.value = energy_left
	health = max_health
	displayed_health = health
	health_bar.max_value = max_health
	health_bar.value = health
	




func _physics_process(delta: float) -> void:
	
	flying = Input.is_action_pressed("ui_accept") and not $Attack.attacking
	
	if is_on_floor():
		energy_left = move_toward(
			energy_left,
			max_energy,
			recharge_speed * delta
		) #this recharges smoothly the stamina while on the floor


	# Apply gravity whenever the player is airborne
	if not is_on_floor():
		var gravity = get_gravity()

		# Fall faster when moving downward to make it nicer to look at
		if velocity.y >= 0:
			gravity *= 1.5

		velocity += gravity * delta


	# Start a takeoff boost and extra boost in mid-air to make the game easier (and also use up stamina for the mid-air boost)
	if Input.is_action_just_pressed("ui_accept") and not $Attack.attacking:
		if is_on_floor():
			if energy_left > 0:
				velocity.y = -TAKEOFF_BOOST
		elif energy_left >= AIR_BOOST_COST:
			air_boost_time = AIR_BOOST_DURATION
			energy_left -= AIR_BOOST_COST
			


	if Input.is_action_pressed("ui_accept") and energy_left > 0.0 and not $Attack.attacking:
		var flight_power = FLIGHT_ACCELERATION

		# Give extra flight power when falling otherwise it's impossible to get back up
		if velocity.y > 0:
			flight_power *= 1.5

		velocity.y -= flight_power * delta

		#This prevents the upward speed from going over its limit
		velocity.y = maxf(velocity.y, -ASCEND_SPEED)

		#Drain stamina while flying
		energy_left = maxf(energy_left - delta, 0.0)


	#mini air-boost with a short space press
	if air_boost_time > 0.0 and not is_on_floor():
		velocity.y -= AIR_BOOST_ACCELERATION * delta
		air_boost_time = maxf(air_boost_time - delta, 0.0)


	#speed flight limit
	velocity.y = maxf(velocity.y, -ASCEND_SPEED)


	#This is for the horizontal movement
	# Move left or right based on the arrow keys
	var direction := Input.get_axis("ui_left", "ui_right")

	if direction:
		velocity.x = direction * SPEED
		facing_direction = Vector2(sign(direction),0) #the vector can face -1 left or 1 right, so the sign of the direction (1=right, -1=left, 0=neutal) will do it since it's already here. Sign can be -1 for negative numbers, +1 for positive...
	elif is_on_floor():
		# Gradually slow down to create a subtle glide
		velocity.x = move_toward(velocity.x, 0, deceleration * delta)
		
	else: velocity.x = move_toward(velocity.x, 0, deceleration/1.5 * delta)
		
		
	#if Input.is_action_just_pressed("ui_accept"):
		#take_damage(1.0)
	
	#sync stamina with the UI bar
	stamina_bar.value = energy_left
	
	displayed_health = move_toward(
	displayed_health,
	health,
	health_bar_speed * delta
	)

	health_bar.value = displayed_health
	
	#attack input
	if Input.is_action_just_pressed("attack"):
		$Attack.start_attack(facing_direction.x) #the .x means i only need the x value

	#apply
	move_and_slide()

func take_damage(amount: float) -> void: #this makes the player take damage
		health = maxf(health - amount, 0.0)
		health_bar.value = health
		
		if health == 0:
			timer.start()
			
func _on_timer_timeout() -> void:
	print("timer done")
	get_tree().reload_current_scene()
