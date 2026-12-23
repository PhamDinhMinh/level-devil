class_name PlayerTuning
extends Resource
## Every movement constant in one place (docs/PLAYER_SPECIFICATION.md, docs/PHYSICS_TUNING.md).
## Units: pt (= Godot px at the 844×390 reference viewport), seconds.

@export var run_speed: float = 165.0
@export var accel_time: float = 0.06        ## 0 → run_speed.
@export var decel_time: float = 0.04        ## run_speed → 0.
@export var jump_velocity: float = -420.0
@export var gravity: float = 1130.0
@export var max_fall_speed: float = 600.0
@export var coyote_time: float = 0.08
@export var jump_buffer: float = 0.10
@export var jump_cut: float = 0.45          ## vy multiplier when jump is released while rising.
@export var spring_velocity: float = -640.0
@export var collider_size: Vector2 = Vector2(18, 33)
@export var hurtbox_size: Vector2 = Vector2(12, 27)
@export var land_anim_time: float = 0.08
## Batch 09 (slopes, reference L37): share of the run speed Nib keeps ACROSS the screen on a 45° slope. Measured: 45° up 154–157 pt/s, down
## 172; on 17° the full 243 both ways. So up to slope_free_deg he keeps all of it, from there to 45° the share changes evenly.
@export var slope_up_speed: float = 0.64
@export var slope_down_speed: float = 0.71
@export var slope_free_deg: float = 17.5
## Phase 4.1.1 R1.2 (P-S prototype). Defaults keep the production behaviour exactly.
@export var instant_turn: bool = false      ## Reversing direction reaches the new top speed at once.
@export var coyote_frames: int = -1         ## ≥ 0: jump allowed for this many physics frames after
                                            ## leaving the floor (frame-exact); -1 = coyote_time.
@export var buffer_frames: int = -1         ## ≥ 0: a press this many frames before landing still
                                            ## jumps (0 = the press frame only); -1 = jump_buffer.
@export var label: String = "current"       ## Physics lab / reports.

## Share of the run speed across the screen on a slope of `deg`.
func slope_share(deg: float, up: bool) -> float:
	return lerpf(1.0, slope_up_speed if up else slope_down_speed, clampf((deg - slope_free_deg) / (45.0 - slope_free_deg), 0.0, 1.0))


func apex_height() -> float:
	return jump_velocity * jump_velocity / (2.0 * gravity)

func air_time() -> float:
	return 2.0 * -jump_velocity / gravity
