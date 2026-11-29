extends SceneTree
## Saves a PNG of a scene. Runs windowed (not headless) so the renderer draws.
## Usage: "$GODOT" --path . -s tools/checks/screenshot.gd -- <res://scene.tscn> <out.png>
## The scene becomes current_scene, as a real run's main scene does.

const WAIT_FRAMES: int = 10


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 2:
		push_error("Usage: -s tools/checks/screenshot.gd -- <scene> <out.png>")
		quit(1)
		return
	var scene_path: String = args[0]
	if not scene_path.begins_with("res://"):
		scene_path = "res://" + scene_path
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		push_error("Can't load scene: %s" % scene_path)
		quit(1)
		return
	# Load it the way the game loads its main scene, so get_tree().current_scene is set and
	# anything that waits for it (Ama's opening balloon) runs as in a real run.
	change_scene_to_packed(packed)
	_capture(args[1])


func _capture(out_path: String) -> void:
	for i: int in WAIT_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	if not out_path.is_absolute_path():
		out_path = ProjectSettings.globalize_path("res://").path_join(out_path)
	var err: Error = image.save_png(out_path)
	if err != OK:
		push_error("Can't save %s (error %d)" % [out_path, err])
		quit(1)
		return
	print("Saved %s (%dx%d)" % [out_path, image.get_width(), image.get_height()])
	quit(0)
