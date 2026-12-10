extends Node
## Minimal reproduction: textures created on the main thread while worker threads also create
## textures, under the headless (dummy) renderer. Project-independent.
var mode := "race"
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="): mode = a.substr(7)
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var keep: Array = []
	for round in 40:
		var ids: Array = []
		if mode != "main_only":
			for w in 4:
				ids.append(WorkerThreadPool.add_task(func() -> void:
					for i in 200:
						var t := ImageTexture.create_from_image(img)
						t = null))
		if mode != "workers_only":
			for i in 200:
				var g := GradientTexture2D.new()
				g.gradient = Gradient.new()
				g.width = 8; g.height = 8
				keep.append(ImageTexture.create_from_image(img))
				if keep.size() > 50: keep.pop_front()
		for id in ids: WorkerThreadPool.wait_for_task_completion(id)
		await get_tree().process_frame
	keep.clear()
	print("DONE mode=", mode)
	get_tree().quit()
