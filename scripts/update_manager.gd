class_name UpdateManager
extends Node

# Silent/background update checks against GitHub Releases + in-app APK download/install.
# Channel "release" = stable releases only. "debug" = pre-releases only.

signal update_checked(result: Dictionary)
signal download_progress(downloaded: int, total: int)
signal install_result(result: Dictionary)

const REPO := "odisodisseyt-design/magic-scrolls"
const RELEASES_API := "https://api.github.com/repos/%s/releases?per_page=10" % REPO
const UPDATES_DIR := "user://updates"

var _http: HTTPRequest
var _dl_http: HTTPRequest
var _busy: bool = false
var _silent: bool = false
var _downloading: bool = false
var _available: Dictionary = {}
var _dl_path: String = ""
var _dl_last_bytes: int = -1

func _ready() -> void:
	_http = HTTPRequest.new()
	_http.timeout = 12.0
	_http.request_completed.connect(_on_request_completed)
	add_child(_http)

	_dl_http = HTTPRequest.new()
	_dl_http.timeout = 180.0
	_dl_http.download_file = ""
	_dl_http.request_completed.connect(_on_download_completed)
	add_child(_dl_http)

func _process(_delta: float) -> void:
	if not _downloading:
		return
	var downloaded := _dl_http.get_downloaded_bytes()
	var total := _dl_http.get_body_size()
	if downloaded != _dl_last_bytes:
		_dl_last_bytes = downloaded
		download_progress.emit(downloaded, total)

func is_busy() -> bool:
	return _busy or _downloading

func is_downloading() -> bool:
	return _downloading

func has_available_update() -> bool:
	return not _available.is_empty()

func get_available_version() -> String:
	return str(_available.get("version", ""))

func get_available_url() -> String:
	return str(_available.get("url", ""))

func get_current_version() -> String:
	var v := str(ProjectSettings.get_setting("application/config/version", "")).strip_edges()
	if v == "":
		v = "1.0"
	return v

func check_for_updates(silent: bool = false) -> void:
	if _busy or _downloading:
		return
	_busy = true
	_silent = silent
	var headers := [
		"Accept: application/vnd.github+json",
		"User-Agent: magic-scrolls-updater"
	]
	var err := _http.request(RELEASES_API, headers)
	if err != OK:
		_busy = false
		_emit_result({"status": "error", "message": "HTTP error: %s" % err})

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_busy = false
	if result != HTTPRequest.RESULT_SUCCESS:
		_emit_result({"status": "error", "message": "Ошибка сети (%s)" % result})
		return
	if response_code != 200:
		_emit_result({"status": "error", "message": "GitHub ответил: %s" % response_code})
		return
	var text := body.get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Array):
		_emit_result({"status": "error", "message": "Некорректный ответ"})
		return
	var releases: Array = parsed
	var channel := SaveManager.update_channel
	var latest: Dictionary = {}
	for item in releases:
		if not (item is Dictionary):
			continue
		var rel: Dictionary = item
		if bool(rel.get("draft", false)):
			continue
		var is_prerelease := bool(rel.get("prerelease", false))
		if channel == "debug":
			if not is_prerelease:
				continue
		else:
			if is_prerelease:
				continue
		latest = rel
		break

	if latest.is_empty():
		_available = {}
		_emit_result({"status": "no_releases", "message": "Релизы не найдены", "channel": channel})
		return

	var tag := str(latest.get("tag_name", "")).strip_edges()
	var name := str(latest.get("name", tag)).strip_edges()
	var url := str(latest.get("html_url", "https://github.com/%s/releases" % REPO)).strip_edges()
	var current := get_current_version()
	if _is_newer(tag, current):
		var asset := _pick_apk_asset(latest)
		_available = {
			"version": tag,
			"name": name,
			"url": url,
			"asset_url": str(asset.get("browser_download_url", "")),
			"asset_name": str(asset.get("name", "")),
			"asset_size": int(asset.get("size", 0)),
			"asset_digest": str(asset.get("digest", "")),
		}
		_emit_result({"status": "available", "version": tag, "name": name, "url": url, "current": current, "channel": channel, "has_apk": str(asset.get("browser_download_url", "")) != ""})
	else:
		_available = {}
		_emit_result({"status": "up_to_date", "version": tag, "name": name, "url": url, "current": current, "channel": channel})

func _pick_apk_asset(release: Dictionary) -> Dictionary:
	var assets: Variant = release.get("assets", [])
	if not (assets is Array):
		return {}
	var fallback: Dictionary = {}
	for item in assets:
		if not (item is Dictionary):
			continue
		var a: Dictionary = item
		var n := str(a.get("name", "")).to_lower()
		if not n.ends_with(".apk"):
			continue
		if n.contains("release"):
			return a
		if fallback.is_empty():
			fallback = a
	return fallback

# Downloads the release APK and opens the Android system installer (in-app flow).
func start_install_update() -> void:
	if _downloading:
		return
	if _available.is_empty():
		_emit_install_result({"status": "error", "message": "Сначала проверьте обновления"})
		return
	var asset_url := str(_available.get("asset_url", ""))
	if asset_url == "":
		_emit_install_result({"status": "error", "message": "В релизе нет APK-файла для установки"})
		return
	if not OS.has_feature("android"):
		_emit_install_result({"status": "unsupported", "message": "Установка доступна только на Android", "url": get_available_url()})
		return

	var dir_abs := ProjectSettings.globalize_path(UPDATES_DIR)
	DirAccess.make_dir_recursive_absolute(dir_abs)
	_cleanup_updates_dir(dir_abs)
	var ver := _normalize_version(get_available_version())
	if ver == "":
		ver = "update"
	_dl_path = dir_abs.path_join("magic_scrolls_%s.apk" % ver)
	if FileAccess.file_exists(_dl_path):
		DirAccess.remove_absolute(_dl_path)

	_dl_last_bytes = -1
	_downloading = true
	_dl_http.download_file = _dl_path
	var headers := [
		"User-Agent: magic-scrolls-updater",
		"Accept: application/octet-stream"
	]
	var err := _dl_http.request(asset_url, headers)
	if err != OK:
		_downloading = false
		_dl_http.download_file = ""
		_emit_install_result({"status": "error", "message": "Не удалось начать загрузку (код %s)" % err})

func _cleanup_updates_dir(dir_abs: String) -> void:
	var d := DirAccess.open(dir_abs)
	if d == null:
		return
	d.list_dir_begin()
	var f := d.get_next()
	while f != "":
		if not d.current_is_dir() and f.to_lower().ends_with(".apk"):
			d.remove(f)
		f = d.get_next()
	d.list_dir_end()

func _on_download_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_downloading = false
	_dl_http.download_file = ""
	if result != HTTPRequest.RESULT_SUCCESS:
		_emit_install_result({"status": "error", "message": "Ошибка загрузки обновления (код %s)" % result})
		return
	if response_code != 200:
		_emit_install_result({"status": "error", "message": "Не удалось скачать APK (HTTP %s)" % response_code})
		return
	if not FileAccess.file_exists(_dl_path):
		_emit_install_result({"status": "error", "message": "Файл обновления не сохранился"})
		return

	var f := FileAccess.open(_dl_path, FileAccess.READ)
	var fsize := f.get_length() if f != null else 0
	if f != null:
		f.close()
	if fsize < 1024 * 100:
		_emit_install_result({"status": "error", "message": "Скачанный файл повреждён (слишком маленький)"})
		return

	var expected_size := int(_available.get("asset_size", 0))
	if expected_size > 0 and fsize != expected_size:
		_emit_install_result({"status": "error", "message": "Размер скачанного файла не совпадает (%d из %d байт)" % [fsize, expected_size]})
		return

	var digest := str(_available.get("asset_digest", "")).strip_edges().to_lower()
	if digest.begins_with("sha256:"):
		var want := digest.substr(7)
		var got := _sha256_file(_dl_path)
		if got != "" and got != want:
			_emit_install_result({"status": "error", "message": "Контрольная сумма обновления не совпадает"})
			return

	_install_apk_android(_dl_path)

func _sha256_file(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	while not f.eof_reached():
		var chunk := f.get_buffer(1048576)
		if chunk.size() > 0:
			ctx.update(chunk)
	f.close()
	return ctx.finish().hex_encode()

func _install_apk_android(abs_path: String) -> void:
	var code := -99
	# Preferred: Godot Android plugin singleton (packaged in android/plugins)
	if Engine.has_singleton("MagicScrollsUpdater"):
		var plugin := Engine.get_singleton("MagicScrollsUpdater")
		if plugin != null:
			code = int(plugin.call("installApk", abs_path))
	# Fallback: custom class (gradle-built app template)
	if code == -99:
		var wrapper: Object = Engine.get_singleton("JavaClassWrapper")
		if wrapper != null:
			var cls: Variant = wrapper.call("wrap", "com.godot.game.ApkUpdater")
			if cls != null:
				var res: Variant = cls.call("install", abs_path)
				code = int(res) if res != null else -1
			else:
				code = -2
		else:
			code = -3
	if code == 0:
		_emit_install_result({"status": "installing", "message": "Открываю системный установщик. Подтвердите установку."})
	elif code == 1:
		_emit_install_result({"status": "need_permission", "message": "Разрешите установку из этого приложения в открывшихся настройках, затем нажмите «Установить» ещё раз."})
	elif code == -2:
		_emit_install_result({"status": "error", "message": "Модуль установки не найден в этой сборке. Скачайте APK со страницы релиза." , "url": get_available_url()})
	else:
		_emit_install_result({"status": "error", "message": "Не удалось открыть установщик (код %s)" % code})

func _normalize_version(v: String) -> String:
	var s := v.strip_edges().to_lower()
	if s.begins_with("v"):
		s = s.substr(1)
	# keep digits and dots
	var out := ""
	for i in range(s.length()):
		var c := s[i]
		if (c >= "0" and c <= "9") or c == ".":
			out += c
		elif out != "":
			break
	return out

func _is_newer(remote: String, current: String) -> bool:
	var r := _normalize_version(remote)
	var c := _normalize_version(current)
	if r == "" or c == "":
		return remote.strip_edges() != current.strip_edges() and remote.strip_edges() != ""
	if r == c:
		return false
	var rp := r.split(".")
	var cp := c.split(".")
	var n := maxi(rp.size(), cp.size())
	for i in range(n):
		var rv := int(rp[i]) if i < rp.size() and rp[i].is_valid_int() else 0
		var cv := int(cp[i]) if i < cp.size() and cp[i].is_valid_int() else 0
		if rv > cv:
			return true
		if rv < cv:
			return false
	return false

func _emit_result(res: Dictionary) -> void:
	res["silent"] = _silent
	update_checked.emit(res)

func _emit_install_result(res: Dictionary) -> void:
	install_result.emit(res)
