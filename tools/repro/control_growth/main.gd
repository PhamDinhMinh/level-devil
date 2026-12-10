extends Node
## Minimal reproduction: static memory after N Controls enter and leave the tree (freed each
## round) versus N plain Nodes. Project-independent; prints MB per round.
func _ready() -> void:
	var kind := "Control"
	var rounds := 6
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--kind="): kind = a.substr(7)
		if a.begins_with("--rounds="): rounds = int(a.substr(9))
	var mem := []
	for r in rounds:
		for i in 5000:
			var n: Node = Control.new() if kind == "Control" else (Label.new() if kind == "Label" else Node.new())
			add_child(n)
			n.free()
		await get_tree().process_frame
		mem.append(snapped(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.001))
	var per: float = (mem[-1] - mem[0]) * 1048576.0 / ((rounds - 1) * 5000)
	print("kind=", kind, " MB=", mem, " bytes_per_instance=", snapped(per, 0.1))
	get_tree().quit()
