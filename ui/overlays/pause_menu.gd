class_name PauseMenu
extends Overlay
## Pause (board 28): Resume (default), Restart stage, Settings, Exit to menu.

signal resume_requested
signal restart_requested
signal settings_requested
signal exit_requested

var resume_btn: Button

func setup(level: int, stage_index: int, total: int, done: int) -> PauseMenu:
	add_child(Kit.scrim(0.8))
	var v := Kit.center_panel(self, 380)
	v.add_child(Kit.label(tr("pause.title"), "TitleLabel", HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(Kit.label(tr("pause.where") % [level, stage_index], "PixelLabel", HORIZONTAL_ALIGNMENT_CENTER))
	var pips := StagePips.new()
	pips.setup(total, stage_index, done)
	var pc := CenterContainer.new()
	pc.add_child(pips)
	v.add_child(pc)
	resume_btn = Kit.button(tr("pause.resume"), "PrimaryButton", func() -> void: resume_requested.emit())
	v.add_child(resume_btn)
	v.add_child(Kit.button(tr("pause.restart_stage"), "SecondaryButton", func() -> void: restart_requested.emit()))
	v.add_child(Kit.button(tr("pause.settings"), "SecondaryButton", func() -> void: settings_requested.emit()))
	v.add_child(Kit.button(tr("pause.exit"), "SecondaryButton", func() -> void: exit_requested.emit()))
	default_focus = resume_btn
	ready.connect(func() -> void: resume_btn.grab_focus())
	return self
