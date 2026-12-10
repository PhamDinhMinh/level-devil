extends Node
## Minimal reproduction: first threaded load of a script whose constant preloads another resource.
func _ready() -> void:
	var p := "res://pre_res.gd"
	var m := "threaded"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--p="): p = a.substr(4)
		if a.begins_with("--m="): m = a.substr(4)
	if m == "threaded":
		ResourceLoader.load_threaded_request(p)
		while ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
		var r := ResourceLoader.load_threaded_get(p)
		r = null
	else:
		var r := load(p)
		r = null
	for i in 10: await get_tree().process_frame
	print("DONE ", m, " ", p)
	get_tree().quit()
