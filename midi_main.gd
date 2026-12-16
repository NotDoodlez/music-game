extends Node2D

const LOWEST_NOTE = 27 #CHANGE THISSSSS VERY IMPORTANT OTHERWISE GAME BAD
const HIGHEST_NOTE = 93 #PLEASE CHANGE THIS

const LANE_X = [426.0, 526.0, 626.0, 726.0] # x pos of the 4 lanes
const SPAWN_Y = -50.0 # where notes start fallin
const HIT_Y = 560.0 # y co-ord where player will hit
const FALL_TIME = 2.0 # seconds the note takes to hit the line
const PERFECT_PX = 20.0 # within 20 px of the line counts as perfect

var note_scene := preload("res://note.tscn")
var score := 0
var combo := 0

@onready var midi = $MidiPlayer
@onready var music = $AudioStreamPlayer
@onready var notes = $notes
@onready var hit_zones = $hitzones
@onready var score_label = $UI/Score
@onready var combo_label = $UI/Combo
@onready var judge_label = $UI/Judge

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	midi.note_offset = FALL_TIME #fire notes early so they have time to fall
	midi.link_audio_stream_player([music]) #music stays in sync with chart
	midi.note.connect(_on_midi_note)
	midi.play() #also starts music



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_midi_note(event, _track):
	if event["subtype"] != MIDI_MESSAGE_NOTE_ON:
		return
	var span = HIGHEST_NOTE - LOWEST_NOTE + 1
	var lane = clampi(int((event["note"] - LOWEST_NOTE) * 4.0 / span), 0, 3)
	# mididplayer runs on its own thread so add nodes on main thread or sum
	spawn_note.call_deferred(lane)

func spawn_note(lane):
	var n = note_scene.instantiate()
	n.lane = lane
	n.position = Vector2(LANE_X[lane], SPAWN_Y)
	n.speed = (HIT_Y - SPAWN_Y) / FALL_TIME
	n.missed.connect(_on_note_missed)
	notes.add_child(n)

func _unhandled_input(event: InputEvent) -> void:
	for lane in 4:
		if event.is_action_pressed("lane_%d" % lane):
			try_hit(lane)

func try_hit(lane):
	var zone: Area2D = hit_zones.get_child(lane)
	var best = null
	var best_dist = INF
	for area in zone.get_overlapping_areas():
		var d = abs(area.global_position.y - HIT_Y)
		if d < best_dist:
			best = area
			best_dist = d
	if best == null:
		return
	best.queue_free()
	if best_dist <= PERFECT_PX:
		register("Perfect")
	else:
		register("Good")

func _on_note_missed():
	register("Miss")

func register(result):
	match result:
		"Perfect":
			score += 300
			combo += 1
		"Good":
			score += 100
			combo += 1
		"Miss":
			combo = 0
	judge_label.text = result
	score_label.text = "Score: %d" % score
	combo_label.text = "Combo: %d" % combo if combo > 1 else ""
