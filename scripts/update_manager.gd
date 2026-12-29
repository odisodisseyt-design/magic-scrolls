class_name UpdateManager
extends Node

# Silent/background update checks against GitHub Releases.
# Channel "release" = stable releases only. "debug" = pre-releases only.

signal update_checked(result: Dictionary)

const REPO := "odisodisseyt-design/magic-scrolls"
const RELEASES_API := "https://api.github.com/repos/%s/releases?per_page=10" % REPO

var _http: HTTPRequest
var _busy: bool = false
var _silent: bool = false

func _ready() -> void:
	_http = HTTPRequest.new()
	_http.timeout = 12.0
	_http.request_completed.connect(_on_request_completed)
	add_child(_http)

func is_busy() -> bool:
	return _busy

func get_current_version() -> String:
	var v := str(ProjectSettings.get_setting("application/config/version", "")).strip_edges()
	if v == "":
		v = "1.0"
	return v

func check_for_updates(silent: bool = false) -> void:
	if _busy:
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
		_emit_result({"status": "no_releases", "message": "Релизы не найдены", "channel": channel})
		return

	var tag := str(latest.get("tag_name", "")).strip_edges()
	var name := str(latest.get("name", tag)).strip_edges()
	var url := str(latest.get("html_url", "https://github.com/%s/releases" % REPO)).strip_edges()
	var current := get_current_version()
	if _is_newer(tag, current):
		_emit_result({"status": "available", "version": tag, "name": name, "url": url, "current": current, "channel": channel})
	else:
		_emit_result({"status": "up_to_date", "version": tag, "name": name, "url": url, "current": current, "channel": channel})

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
