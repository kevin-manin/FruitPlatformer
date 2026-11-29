class_name PixelText

const FONT := preload("res://assets/fonts/font.ttf")
const ACCENTS := {
	"à": "a", "â": "a", "ä": "a", "á": "a",
	"é": "e", "è": "e", "ê": "e", "ë": "e",
	"î": "i", "ï": "i", "í": "i",
	"ô": "o", "ö": "o", "ó": "o",
	"ù": "u", "û": "u", "ü": "u", "ú": "u",
	"ç": "c", "ÿ": "y", "œ": "oe", "æ": "ae",
}

static var _font: Font

static func font() -> Font:
	if _font == null:
		var file := FONT.duplicate() as FontFile
		file.fallbacks = [ThemeDB.fallback_font]
		_font = file
	return _font

static func to_pixel(text: String) -> String:
	var result := text.to_lower()
	for accent in ACCENTS:
		result = result.replace(accent, ACCENTS[accent])
	return result

static func apply(control: Control, text: String) -> void:
	control.add_theme_font_override("font", font())
	control.set("text", to_pixel(text))

static func apply_tree(root: Node) -> void:
	if root is Label or root is Button:
		apply(root, root.text)
	for child in root.get_children():
		apply_tree(child)
