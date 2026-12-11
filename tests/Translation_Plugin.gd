class_name Translation_Plugin extends Test

const LOCALES: Array[String] = [
	"ja",
	"en",
	"zh_Hans",
	"zh_Hant",
	"de",
	"ko",
	"pl",
	"ms",
	"ta",
	"hu",
	"nl",
	"cs",
	"fi",
]

const KEYS: Array[StringName] = [
	&"ADDON_NOT_READY",
	&"EMPTY_INIT_ARRAY",
	&"BAD_INIT",
	&"BAD_TIMEOUT",
	&"BAD_OBJECT",
	&"BAD_OBJECT_ASSOCIATED_WITH_METHOD",
	&"BAD_OBJECT_ASSOCIATED_WITH_SIGNAL",
	&"BAD_METHOD_NAME",
	&"BAD_METHOD_ARGUMENT_COUNT",
	&"BAD_METHOD_ARGUMENT_SIGNATURE",
	&"BAD_SIGNAL_NAME",
	&"SIGNAL_SIGNATURE_NOT_MATCH",
	&"BAD_UNWRAP_DEPTH",
	&"UNKNOWN_STATE_RETURNED_BY_ANTECEDENT",
	&"UNKNOWN_STATE_RETURNED_BY_INIT",
	&"TASK_STATE_PENDING",
	&"TASK_STATE_PENDING_WITH_WAITERS",
	&"TASK_STATE_CANCELED",
	&"TASK_STATE_COMPLETED",
	&"TASK_RESOURCE_LOADER_BAD_RESOURCE",
	&"TASK_RESOURCE_LOADER_FAILED",
	&"CANCEL_STATE_PENDING",
	&"CANCEL_STATE_REQUESTED",
]

func 全ロケール_全キー() -> void:
	for locale: String in LOCALES:
		var path := "res://addons/godot-task/plugin.%s.translation" % locale
		var translation := load(path) as Translation
		if not is_not_null(translation, "Missing translation: " + path):
			continue
		for key: StringName in KEYS:
			is_not_empty(translation.get_message(key), "%s: %s" % [locale, key])

func プレースホルダー() -> void:
	var requires_arg_0 := [&"BAD_METHOD_NAME", &"BAD_METHOD_ARGUMENT_SIGNATURE", &"BAD_SIGNAL_NAME", &"SIGNAL_SIGNATURE_NOT_MATCH"]
	var requires_arg_01 := [&"BAD_METHOD_ARGUMENT_COUNT", &"UNKNOWN_STATE_RETURNED_BY_INIT", &"TASK_RESOURCE_LOADER_BAD_RESOURCE", &"TASK_RESOURCE_LOADER_FAILED"]
	for locale: String in LOCALES:
		var path := "res://addons/godot-task/plugin.%s.translation" % locale
		var translation := load(path) as Translation
		if not is_not_null(translation, "Missing translation: " + path):
			continue
		for key: StringName in requires_arg_0:
			is_true(translation.get_message(key).contains("{0}"), "%s: %s needs {0}" % [locale, key])
		for key: StringName in requires_arg_01:
			is_true(translation.get_message(key).contains("{0}"), "%s: %s needs {0}" % [locale, key])
			is_true(translation.get_message(key).contains("{1}"), "%s: %s needs {1}" % [locale, key])
