class_name Assets
extends RefCounted
## Background (threaded) loading helpers shared by screens. Only what the next screen needs is
## warmed (one map, one stage ahead) — never whole worlds or all 200 levels.

## Starts a background load; no-op if the resource is cached or already requested.
static func warm(path: String, type_hint: String = "") -> void:
	if path == "" or ResourceLoader.has_cached(path) or not ResourceLoader.exists(path):
		return
	if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		ResourceLoader.load_threaded_request(path, type_hint)


static func is_pending(path: String) -> bool:
	return path != "" and not ResourceLoader.has_cached(path) \
		and ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS


## Drops a threaded request nobody will fetch any more (screen left before it finished): takes
## the result so the loader's request token is released instead of living until exit.
static func release(path: String) -> void:
	if path == "":
		return
	var st := ResourceLoader.load_threaded_get_status(path)
	if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS or st == ResourceLoader.THREAD_LOAD_LOADED:
		ResourceLoader.load_threaded_get(path)


## Gets a resource: from its threaded request if one exists (waits for it), else load().
static func fetch(path: String) -> Resource:
	if path == "" or not ResourceLoader.exists(path):
		return null
	var st := ResourceLoader.load_threaded_get_status(path)
	if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS or st == ResourceLoader.THREAD_LOAD_LOADED:
		var r := ResourceLoader.load_threaded_get(path)
		if r:
			return r
	return load(path)
