class_name Shelf
extends RefCounted
## Keeps your place between sittings: in the browser's own store on the web, in a file elsewhere. If neither is allowed, the game simply forgets.

const FILE := "user://type-high.json"
static func put(s: String) -> void:
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighShelf")
		if w: w.put(s)
		return
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f: f.store_string(s)

static func take() -> String:
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighShelf")
		return str(w.take()) if w else ""
	return FileAccess.get_file_as_string(FILE) if FileAccess.file_exists(FILE) else ""
