class_name Bench
extends Node
## "How does it run on my computer?": flies to four places, measures every frame, writes it down.
var g
var spots := [["living", Vector3(-1.0, 6.02, -4.2), 0.9], ["hall", Vector3(2.0, 6.02, -5.7), 1.57], ["street", Vector3(8.0, 0.02, 1.4), 1.45], ["shop front", Vector3(-6.0, 0.02, 7.0), -2.2]]
var secs := 5.0

func run() -> void:
	var vsync := DisplayServer.window_get_vsync_mode()
	var lines := ["03:33 performance report", "GPU: %s" % RenderingServer.get_video_adapter_name(), "CPU: %s (%d threads)" % [OS.get_processor_name(), OS.get_processor_count()], "screen: %s  window: %s  quality: %d" % [str(DisplayServer.screen_get_size()), str(get_viewport().get_visible_rect().size), g.quality]]
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	g.benching = true
	g.menu.visible = false
	g.black.color.a = 0.0
	g.pl.cam.current = true
	g.pl.set_torch(false)
	get_viewport().scaling_3d_scale = 1.0
	var vp := get_viewport().get_viewport_rid()
	for s in spots:
		g.pl.global_position = s[1]
		g.pl.velocity = Vector3.ZERO
		g.show_hint("בודק ביצועים...", 2)
		for i in 30: await get_tree().process_frame
		var ms: Array[float] = []
		var gpu := 0.0
		var t0 := Time.get_ticks_usec()
		var last := t0
		while Time.get_ticks_usec() - t0 < secs * 1e6:
			g.pl.rotation.y = s[2] + sin((Time.get_ticks_usec() - t0) * 1e-6 * 1.3) * 0.8
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			ms.append((now - last) / 1000.0)
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
			last = now
		ms.sort()
		var sum := 0.0
		for x in ms: sum += x
		var worst: float = ms[mini(ms.size() - 1, int(ms.size() * 0.99))]
		lines.append("%-10s  average %3d FPS   slowest 1%%: %3d FPS   gpu %.1f ms   draws %d" % [s[0], roundi(1000.0 * ms.size() / sum), roundi(1000.0 / worst), gpu / ms.size(), RenderingServer.viewport_get_render_info(vp, 0, 2)])
	var text := "\n".join(lines)
	var path := OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP).path_join("0333-report.txt")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		path = "user://0333-report.txt"
		f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	DisplayServer.clipboard_set(text)
	print(text)
	DisplayServer.window_set_vsync_mode(vsync)
	g.benching = false
	g.show_hint("הדוח הועתק, ונשמר בשולחן העבודה: 0333-report.txt\nאפשר להדביק אותו לקלוד", 8)
	g._quality(g.quality)
	g.report = text
	g.menu_back()
