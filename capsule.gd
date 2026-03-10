extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var maxhealth=100
var health=maxhealth
var lives=3
var damage=13
var isAlive=true
var respawnPosition

func _ready() -> void:
	EventBus.onHit.connect(TakeDamage)
	respawnPosition=position
	UpdateUI()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("move left", "move right", "move front", "move back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	if (health<=0 or health-damage<0):
		if(isAlive):
			playerDie()
		
	move_and_slide()

func TakeDamage():
	if(isAlive):
		health-=damage
		UpdateUI()
		print("Health: "+str(health))

func playerDie():
	lives-=1
	isAlive=false
	print("No health anymore, player is dead")
	Respawn()

func Respawn():
	if(lives>0):
		isAlive=true
		health=maxhealth
		position=respawnPosition
		UpdateUI()
		return
	
	get_tree().change_scene_to_file.bind("res://GAMEOVERUI.tscn").call_deferred()

func UpdateUI():
	$CanvasLayer/Control/ProgressBar.value=health
	$CanvasLayer/Control/Label.text="Lives: "+str(lives)
