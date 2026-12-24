extends RefCounted

# Call after layout in the R6 oriel_panel scene, before and after switching with Q.
static func check(panel: Control, lang: String) -> bool:
    var label = panel.get_node("Label") as Label
    if not label or label.text != "ASYLUM_ORIEL_SPEECH" or label.get_line_count() != 1:
        return false
    var text = String(label.tr(label.text))
    var px = label.get_theme_font_size("font_size")
    if lang == "en":
        return px == 66 and text.ends_with("!")
    var width = label.get_theme_font("font").get_string_size(text, 0, -1, px).x
    return lang == "zh_TW" and text.ends_with("！") and px >= 56 and width <= panel.size.x - 2 * label.position.x
