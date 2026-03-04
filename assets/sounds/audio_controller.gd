extends Node2D

@export var mute: bool  = false

#func _ready():
#	if not mute :
#		play_music()
		
		
func play_fish_casting() -> void :
	if not mute:
		$fish_casting.play()

	
func play_fish_catching() -> void :
	if not mute :
		$fish_catching.play()
	
func play_jump() -> void :
	if not mute :
		$jump.play()
		
func play_fish_collect() -> void :
	if not mute :
		$fish_collect.play() 
	
