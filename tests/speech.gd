extends RefCounted

# Check both a growing 40px placeholder and an oversized line after each Q.
static func check(panel: Control, lang: String, key: String = "ASYLUM_ORIEL_SPEECH") -> bool:
    var expected = 26 if key == "NEIGHBORHOOD_YARDS_TOBIAS_SPEECH" else 66
    for label in panel.find_children("*", "Label", true, false):
        if label.text != key:
            continue
        var text = String(label.tr(key))
        var px = label.get_theme_font_size("font_size")
        var width = label.get_theme_font("font").get_string_size(text, 0, -1, px).x
        print(key, " ", lang, " px=", px, " width=", width)
        if text == key or label.get_line_count() != 1 or width > label.get_parent().size.x - 2 * label.position.x:
            return false
        if lang == "en":
            return px == expected and ("hell was" in text or text.ends_with("!"))
        if lang != "zh_TW":
            return false
        if expected == 26:
            return px == 26 and text.ends_with("？")
        return px >= 56 and px <= expected and text.ends_with("！")
    return false
