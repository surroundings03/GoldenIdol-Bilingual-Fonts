extends RefCounted

const GROUP = &"idol_type_ui"
const META = &"_idol_type_original"
const INFO = {
    "IM_FELL_DW_Pica_Roman_UPSILON_3.ttf":[5743408,204583,1316,"6074627a26206bf8b70c8aa28c15720e"],
    "WC_RoughTrad.otf":[1208479024,339649,1016,"3b237b2ef55701291fcf5a36fbb39442"],
    "WC_RoughTrad.ttf":[20860224,317448,1016,"925151fd474d30647471705fb030f67a"]
}
var locale = TranslationServer.get_locale()
var fonts = {}
var original = {}
var strong = {}
var equation_font
var number_pattern = RegEx.create_from_string("^[+−-]?[0-9][0-9.,:/%+− -]*(?:[aApP][mM])?$")
var organiser_en

var tree = Engine.get_main_loop()

# Read only known, unmodified font blocks from the installed game.
func english(pck, spec):
    pck.seek(spec[0])
    var block = pck.get_buffer(spec[1])
    var h = HashingContext.new()
    h.start(HashingContext.HASH_MD5)
    h.update(block)
    if h.finish().hex_encode() != spec[3]:
        return null
    var count = 1 + (block.decode_u32(12) >> 12)
    var pos = 16 + count * 4
    var raw = PackedByteArray()
    for i in count:
        var length = block.decode_u32(16+i*4)
        raw.append_array(block.slice(pos,pos+length).decompress(4096,FileAccess.COMPRESSION_ZSTD))
        pos += length
    var start = spec[2]+4
    var f = FontFile.new()
    f.data = raw.slice(start,start+raw.decode_u32(spec[2]))
    return f

func face_file(filename):
    var f = FontFile.new()
    var path = "res://idol_faces/"+filename
    if FileAccess.file_exists(path+".zst"):
        var data = FileAccess.get_file_as_bytes(path+".zst")
        f.data = data.slice(4).decompress(data.decode_u32(0),FileAccess.COMPRESSION_ZSTD)
    else:
        f.data = FileAccess.get_file_as_bytes(path)
    return f

func _init():
    var base = face_file("NotoSerifSC.ttf")
    if not base.has_char(0x4e00):
        return
    for weight in [480,600,760]:
        var v = FontVariation.new()
        v.base_font = base
        v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"):float(weight)}
        fonts[weight] = v
    var body = face_file("KingHwa.ttf")
    var poster = face_file("Huiwen-mincho.otf")
    var token = face_file("ChillHuoSong_F_Regular.otf")
    if not (body.has_char(0x4e00) and poster.has_char(0x4e00) and token.has_char(0x4e00)):
        return
    body.fallbacks = [fonts[480]]
    poster.fallbacks = [fonts[760]]
    token.fallbacks = [fonts[600]]
    var chip = face_file("ChillHuoSong_F_Bold.otf")
    chip.fallbacks = [token]
    fonts["chip"] = chip
    fonts[0] = body
    fonts[480] = body
    fonts[600] = token
    var headline = FontVariation.new()
    headline.base_font = poster
    headline.variation_embolden = 0.72
    fonts["display"] = headline
    fonts["plain_display"] = poster
    print("IdolType A ",body.get_font_name()," ",poster.get_font_name()," ",token.get_font_name())
    var pck = FileAccess.open(OS.get_executable_path().get_base_dir().path_join("game.pck"),FileAccess.READ)
    if pck and pck.get_length() == 3168412402:
        for key in INFO:
            var f = english(pck, INFO[key])
            if f:
                original[key] = f
                print("IdolType ",key," ",f.get_font_name())

    # Native Latin punctuation with the regular Chinese face as fallback.
    var roman = original.get("IM_FELL_DW_Pica_Roman_UPSILON_3.ttf")
    if roman and roman.has_char(61):
        equation_font = FontVariation.new()
        equation_font.base_font = roman
        equation_font.fallbacks = [body]
    tree.node_added.connect(watch)
    for n in tree.root.find_children("*","Control",true,false):
        watch(n)
    tree.process_frame.connect(tick)

func watch(n):
    if n is Label or n is Button or n is RichTextLabel:
        apply_id.call_deferred(n.get_instance_id())

func apply_id(id):
    if is_instance_id_valid(id):
        var n = instance_from_id(id)
        if n.is_inside_tree() and not n.is_queued_for_deletion():
            # Reflow creates labels during the locale tick. Register after that pass.
            if not n.is_in_group(GROUP):
                n.add_to_group(GROUP)
            apply(n)

func tick():
    var now = TranslationServer.get_locale()
    if locale == now:
        return
    locale = now

    for n in tree.get_nodes_in_group(GROUP):
        if n.is_node_ready() and not n.is_queued_for_deletion():
            if n.is_visible_in_tree():
                apply(n)
            elif not n.has_meta(&"_idol_pending"):
                n.set_meta(&"_idol_pending", true)
                n.visibility_changed.connect(on_show.bind(n))


func on_show(n):
    if not n.is_visible_in_tree() or n.is_queued_for_deletion():
        return
    n.visibility_changed.disconnect(on_show.bind(n))
    n.remove_meta(&"_idol_pending")
    apply(n)

# Resolve the authored theme before considering the semantics of a document.
# Work with localization keys, never the translation of a particular sentence.
func signed_document(n,key):
    if "_signature" in key:
        return true
    var split = key.rfind("_body")
    if split < 1:
        return false
    var signature = key.left(split) + "_signature"
    var host = n.get_parent()
    for i in 3:
        if not host is Control:
            break
        for sibling in host.get_children():
            if (sibling is Label or sibling is RichTextLabel) and sibling.text.to_lower().begins_with(signature):
                return true
        host = host.get_parent()
    return false

func classify(n):
    var host = n
    var theme_name = ""
    var context = ""
    for i in 7:
        if not host is Control:
            break
        if n.name == &"Status" and host.get_script() and host.get_script().resource_path.get_file() == "puzzle_state_indicator.gd":
            return "token"
        context += "_" + String(host.name).to_snake_case()
        if host.theme and theme_name.is_empty():
            theme_name = host.theme.resource_path.get_file().get_basename()
        host = host.get_parent()
    var key = n.text.to_lower().strip_edges()
    var size = n.get_theme_font_size("normal_font_size" if n is RichTextLabel else "font_size")
    if theme_name == "character_speech_text" or "_speech" in key:
        return "body"
    if n is Button and ("phrase" in context or theme_name == "phrases_and_slots"):
        return "chip"
    if n is Label and n.get_parent() is FlowContainer and ("scroll" in context or n.auto_translate_mode == Node.AUTO_TRANSLATE_MODE_DISABLED):
        return "body"
    if "puzzle_state_indicator" in context or "phrase" in context:
        return "token"
    if "hint" in context:
        return "hint"
    if theme_name == "head_line_text" or key.ends_with("_title") or key.ends_with("_header") or ("intro" in context and n.name == &"NameLabel"):
        return "display"
    if not n is Button:
        if signed_document(n,key):
            return "hand"
        var tag = "_" + key + context
        for marker in ["_letter","_diary","_journal","_note","_handwrit","_postcard","_memo_","_correspondence"]:
            if marker in tag and not "_newsletter" in tag and not "_first_letter" in tag and not "_memorial" in tag:
                return "hand"
        
    if theme_name == "small_text":
        return "token"
    if size >= 44:
        return "display"
    return "body" if theme_name == "body_text" else "regular"

func choose(f,kind,role):
    if not f:
        return null
    var key = f.resource_path.get_file()
    if locale == "en" or kind=="number":
        var native = original.get(key)
        if "bold" in role:
            var face = native if native else f
            if face.get_font_weight() < 700:
                var uid = face.get_instance_id()
                if not strong.has(uid):
                    var emphasis = FontVariation.new()
                    emphasis.base_font = face
                    emphasis.variation_embolden = 0.65
                    strong[uid] = emphasis
                return strong[uid]
        return native
    if locale != "zh_TW":
        return null
    if "icon" in f.get_font_name().to_lower() or "symbol" in f.get_font_name().to_lower():
        return null
    if "bold" in role:
        return fonts["chip"]
    if kind == "chip":
        return fonts[kind]
    if kind == "token":
        return fonts[600]
    if "RoughTrad" in key:
        return fonts["display"]
    if f.get_font_weight()>=700:
        return fonts["chip"]
    if kind == "hint" or kind == "body":
        return fonts[480]
    if kind == "hand" or key.begins_with("EastSea"):
        return fonts[0]
    if kind == "display":
        return fonts["plain_display"]
    return fonts[480]

# One mapping for the authored size, independent of translation length or box area.
func page_size(base,bold):
    return base+maxi(1,roundi(base*0.04)) if bold else base

func size_document(n,saved,page):
    if page and not saved.has("sizes"):
        saved.sizes={}
        for role in (["normal_font_size","bold_font_size","italics_font_size","bold_italics_font_size"] if n is RichTextLabel else ["font_size"]):
            var size=n.get_theme_font_size(role)
            var face=n.get_theme_font(role.trim_suffix("_size"))
            var px=page_size(size,"bold" in role or face==fonts["display"] or face==fonts["chip"])
            if role=="bold_font_size" and n.text=="MUSEUM_JACK_CALCULATOR":
                var digits=String(n.tr(n.text)).trim_prefix("[b]").trim_suffix("[/b]")
                px=size
                while px>16 and face.get_string_size(digits,0,-1,px).x>n.size.x-34:
                    px-=1
            if role=="bold_font_size" and n.text=="COMPLEX_CHEYENNE_TIMETABLE":
                px=mini(px,roundi(n.get_theme_font_size("normal_font_size")*1.4))
            # A final punctuation mark can wrap alone on short tilted captions.
            if role=="normal_font_size" and absf(n.rotation)>0.01 and n.size.x>0:
                var caption=String(n.tr(n.text))
                if caption.begins_with("[center]") and caption.ends_with("[/center]"):
                    caption=caption.trim_prefix("[center]").trim_suffix("[/center]")
                    if caption.length()<=24 and not "[" in caption and not "\n" in caption:
                        for candidate in range(px,ceili(px*0.9)-1,-1):
                            if face.get_string_size(caption,0,-1,candidate).x<=n.size.x-1:
                                px=candidate
                                break
            if px!=size:
                saved.sizes[role]=[n.has_theme_font_size_override(role),size]
                n.add_theme_font_size_override(role,px)
    elif not page and saved.has("sizes"):
        for role in saved.sizes:
            var was = saved.sizes[role]
            if was[0]:
                n.add_theme_font_size_override(role,was[1])
            else:
                n.remove_theme_font_size_override(role)
        saved.erase("sizes")

func standalone_number(n,kind):
    if kind in ["chip","token"] or n.get_parent() is FlowContainer:
        return false
    var value = String(n.text)
    if value.is_empty():
        return false
    if n.auto_translate_mode!=Node.AUTO_TRANSLATE_MODE_DISABLED and "_" in value:
        value=String(n.tr(value))
    if n is RichTextLabel and n.bbcode_enabled:
        value=value.trim_prefix("[b]").trim_suffix("[/b]")
    if value.length()>64 or not number_pattern.search(value.strip_edges()):
        return false
    # Answer cards and filled slots retain their existing typography.
    var host=n
    while host is Control:
        var name=String(host.name).to_snake_case()
        if host is FlowContainer or "puzzle" in name or "phrase" in name or "thinking" in name or "answer" in name or "scroll_text" in name:
            return false
        host=host.get_parent()
    return true

# Keep translated descriptions, using each matching English entry's actual time.
func organiser_text(n):
    if n.text in ["NUMBER_25","NUMBER_26"]:
        return n.text.trim_prefix("NUMBER_")
    if n.text not in ["BOARDROOM_TIM_NOTEBOOK1","BOARDROOM_TIM_NOTEBOOK2"]:
        return ""
    var path="res://shared/translation/5-conclusion-arc.en.translation"
    if not organiser_en and ResourceLoader.exists(path):
        organiser_en=load(path)
    if not organiser_en:
        return ""
    var times=String(organiser_en.get_message(n.text)).split("\n\n")
    var entries=String(n.tr(n.text)).split("\n\n")
    if entries.size()!=3 or entries.size()!=times.size():
        return ""
    for i in entries.size():
        if not times[i].begins_with("[b]") or not "m:[/b]" in times[i] or not "[/b]" in entries[i]:
            return ""
        var body=entries[i].substr(entries[i].find("[/b]")+4).strip_edges()
        body=body.replace("实验室演示","\n实验室演示").replace(" → ","\n→ ").replace("共进晚餐","\n共进晚餐")
        entries[i]=times[i].get_slice("[/b]",0)+"[/b] [font_size=18]"+body+"[/font_size]"
    return "\n\n".join(entries)

func apply(n):
    if n.has_meta(&"_line_restore"):
        restore_lines(n)
    # The feeding table uses literal English hours as translation keys.
    if n is Label and n.name == &"Time" and n.find_parent("FeedingPanel") and n.text in ["9AM","10AM","11AM","1PM","2PM"]:
        if locale=="zh_TW" and not n.has_meta(&"_idol_hour_mode"):
            n.set_meta(&"_idol_hour_mode",n.auto_translate_mode)
            n.auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED
        elif locale!="zh_TW" and n.has_meta(&"_idol_hour_mode"):
            n.auto_translate_mode=n.get_meta(&"_idol_hour_mode")
            n.remove_meta(&"_idol_hour_mode")
    var kind = classify(n) if locale == "zh_TW" else ""
    if n is Label and n.autowrap_mode != TextServer.AUTOWRAP_OFF and n.get_parent() is VBoxContainer:
        var box = n.get_parent()
        if box.get_parent() is MarginContainer and not box.has_meta(&"_reading_queued"):
            box.set_meta(&"_reading_queued",true)
            layout_column.call_deferred(box.get_instance_id())
    var saved = n.get_meta(META,{})
    if saved.has("organiser"):
        if n.text==saved.organiser[1]:
            n.text=saved.organiser[0]
        saved.erase("organiser")
    if locale=="zh_TW":
        if n.get_parent().name==&"OrganiserPanel":
            var rendered=organiser_text(n)
            if rendered:
                saved.organiser=[n.text,rendered]
                n.text=rendered
        if standalone_number(n,kind):
            kind="number"
    if n is Button and n.has_method("_update_font_size") and n.get_script().resource_path.get_file()=="phrase.gd":
        n.call("_update_font_size")
    var room = n.size
    var hand = kind == "hand" and locale == "zh_TW"
    var document = (locale=="zh_TW" and (n is Label or n is RichTextLabel)
            and not n.get_parent() is Container and not n.get_script()
            and kind not in ["chip","token","hint"] and not saved.has("organiser")
            and (kind!="number" or n.text=="MUSEUM_JACK_CALCULATOR")
            and not "_speech" in n.text.to_lower()
            and ("_" in n.text or n.get_parent() is Sprite2D))
    if document and n is Label and not n.get_parent() is Container and n.anchor_top==n.anchor_bottom:
        var page_height = n.offset_bottom-n.offset_top
        if page_height>0:
            room.y = minf(room.y,page_height)
    if n is Label and n.get_parent() is HSplitContainer and n.autowrap_mode != TextServer.AUTOWRAP_OFF:
        var split = n.get_parent()
        if not split.has_meta(&"_split_pending"):
            split.set_meta(&"_split_pending",true)
            split_layout.call_deferred(split.get_instance_id())
        hand = false
    if n is RichTextLabel and (saved.has("reading") or (n.get_parent() is VBoxContainer and room.x >= 200 and room.y >= 150 and not hand)):
        var prop = "line_separation"
        if locale == "zh_TW" and not saved.has("reading"):
            var px = n.get_theme_font_size("normal_font_size")
            var gap = roundi(px*0.30)
            var prior = n.get_theme_constant(prop)
            if gap > prior and n.get_content_height() + n.get_line_count()*(gap-prior) < room.y - px:
                saved.reading = [n.has_theme_constant_override(prop),prior]
                n.add_theme_constant_override(prop,gap)
                var style = n.get_theme_stylebox("normal")
                if style and not n.fit_content and n.get_content_height()+n.get_line_count()*gap+3*px < room.y:
                    var copy = style.duplicate()
                    for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP]:
                        copy.set_content_margin(side,style.get_margin(side)+roundi(px*0.65))
                    saved.padding = style if n.has_theme_stylebox_override("normal") else null
                    n.add_theme_stylebox_override("normal",copy)
        elif locale != "zh_TW" and saved.has("reading"):
            if saved.reading[0]:
                n.add_theme_constant_override(prop,saved.reading[1])
            else:
                n.remove_theme_constant_override(prop)
            if saved.has("padding"):
                if saved.padding:
                    n.add_theme_stylebox_override("normal",saved.padding)
                else:
                    n.remove_theme_stylebox_override("normal")
                saved.erase("padding")
            saved.erase("reading")
    if n is Label and n.label_settings:
        var initial = saved.get("settings",n.label_settings)
        var face = choose(initial.font if initial.font else n.get_theme_font("font"),kind,"font")
        if face:
            saved.settings = initial
            var copy = initial.duplicate()
            copy.font = face
            if document:
                copy.font_size = page_size(initial.font_size,face==fonts["display"] or face==fonts["chip"])
            n.label_settings = copy
        elif saved.has("settings"):
            n.label_settings = initial
            saved.erase("settings")
    else:
        var roles = ["normal_font","bold_font","italics_font","bold_italics_font"] if n is RichTextLabel else ["font"]
        var numeric = false
        if document and n is RichTextLabel and equation_font and absf(n.rotation)>0.01:
            var formula = String(n.tr(n.text)).strip_edges()
            numeric = "=" in formula and formula.length()<=64
            if numeric:
                for c in formula:
                    if c not in "0123456789 =?+-./":
                        numeric = false
                        break
        # Batch rich text theme notifications so each change shapes the page once.
        if n is RichTextLabel:
            n.begin_bulk_theme_override()
        for role in roles:
            var was = saved.get(role)
            var before = was[0] if was else n.get_theme_font(role)
            var face = equation_font if numeric and role=="normal_font" else choose(before,kind,role)
            if saved.has("organiser") and role=="bold_font":
                face=choose(before,"number",role)
            if face:
                if not was:
                    saved[role] = [before,n.has_theme_font_override(role)]
                n.add_theme_font_override(role,face)
            elif was:
                if was[1]:
                    n.add_theme_font_override(role,before)
                else:
                    n.remove_theme_font_override(role)
                saved.erase(role)
        if n is RichTextLabel:
            n.end_bulk_theme_override()
        if document or saved.has("sizes"):
            size_document(n,saved,document)
    if locale=="zh_TW" and n is Label and n.get_parent() is FlowContainer:
        if n.label_settings:
            wrap_glyph_run(n)
        wrap_scroll_run(n)
    if (locale=="zh_TW" and n is Label and n.autowrap_mode==TextServer.AUTOWRAP_OFF
            and "_speech" in n.text.to_lower() and not n.label_settings and not n.get_script()
            and n.get_parent() is Control and not n.get_parent() is Container
            and n.anchor_left==n.anchor_right and n.auto_translate_mode!=Node.AUTO_TRANSLATE_MODE_DISABLED):
        fit_speech(n)
    if locale=="en" and n is RichTextLabel and not n.get_parent() is Container and not n.get_script() and not n.fit_content and n.size.y>0 and "_" in n.text:
        var lines = n.get_line_count()
        var overflow = n.get_content_height()-n.size.y
        if lines>1 and overflow>0:
            var prior = n.get_theme_constant("line_separation")
            var reduction = ceili(overflow/(lines-1))
            if reduction<=n.get_theme_font_size("normal_font_size")*0.32:
                n.set_meta(&"_line_restore",{"prop":"line_separation","spacing":prior if n.has_theme_constant_override("line_separation") else null})
                n.add_theme_constant_override("line_separation",prior-reduction)
    if saved.has("organiser") and n is RichTextLabel:
        var prop="line_separation"
        n.set_meta(&"_line_restore",{"prop":prop,"spacing":n.get_theme_constant(prop) if n.has_theme_constant_override(prop) else null})
        n.add_theme_constant_override(prop,4)
    elif locale == "zh_TW" and kind!="number" and not saved.has("reading") and (n is Label or n is RichTextLabel) and (n.autowrap_mode != TextServer.AUTOWRAP_OFF or (document and n is Label and n.get_line_count()>1)):
        typeset(n,kind,room.y if document else n.size.y)
    if not saved.is_empty():
        n.set_meta(META,saved)
    elif n.has_meta(META):
        n.remove_meta(META)




# Share the unused height between paragraph leading and horizontal padding.
func layout_column(id):
    if not is_instance_id_valid(id):
        return
    var box = instance_from_id(id)
    box.remove_meta(&"_reading_queued")
    var frame = box.get_parent()
    if not box.is_inside_tree() or not frame is MarginContainer:
        return
    var tag = &"_reading_defaults"
    if box.has_meta(tag):
        var saved = box.get_meta(tag)
        for entry in saved:
            if not is_instance_id_valid(entry[0]):
                continue
            var node = instance_from_id(entry[0])
            if entry[1] == "min":
                node.custom_minimum_size = entry[2]
            elif entry[2] == null:
                node.remove_theme_constant_override(entry[1])
            else:
                node.add_theme_constant_override(entry[1],entry[2])
        box.remove_meta(tag)
    if locale != "zh_TW" or frame.size.x < 200 or frame.size.y < 110:
        return
    var fields = []
    var data = []
    var width = frame.size.x
    var height = frame.size.y - frame.get_theme_constant("margin_top") - frame.get_theme_constant("margin_bottom")
    for side in ["margin_left","margin_right"]:
        width -= frame.get_theme_constant(side)
    for field in box.get_children():
        if not field.visible:
            continue
        if not field is Label or field.label_settings or field.autowrap_mode == TextServer.AUTOWRAP_OFF:
            return
        fields.append(field)
    if fields.is_empty():
        return
    height -= (fields.size()-1)*box.get_theme_constant("separation")
    for scale in [1.0,0.65,0.35]:
        var pad = roundi(minf(width*0.055,28.0)*scale)
        var need = 0.0
        var gaps = []
        var multi = false
        for field in fields:
            var size = field.get_theme_font_size("font_size")
            var gap = maxi(field.get_theme_constant("line_spacing"),roundi(size*0.32*scale))
            gaps.append(gap)
            var para = TextParagraph.new()
            para.width = width - pad*2 - 4
            para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_GRAPHEME_BOUND
            var content = field.text if field.auto_translate_mode == Node.AUTO_TRANSLATE_MODE_DISABLED else field.tr(field.text)
            para.add_string(content,field.get_theme_font("font"),size)
            var lines = para.get_line_count()
            multi = multi or lines > 1
            need += maxf(field.custom_minimum_size.y,para.get_size().y+gap*lines+size*0.5)
        if not multi or need > height:
            continue
        for side in ["margin_left","margin_right"]:
            var old = frame.get_theme_constant(side)
            data.append([frame.get_instance_id(),side,old if frame.has_theme_constant_override(side) else null])
            frame.add_theme_constant_override(side,old+pad)
        for i in fields.size():
            var field = fields[i]
            data.append([field.get_instance_id(),"min",field.custom_minimum_size])
            field.custom_minimum_size.x = minf(field.custom_minimum_size.x,width-2*pad)
            data.append([field.get_instance_id(),"line_spacing",field.get_theme_constant("line_spacing") if field.has_theme_constant_override("line_spacing") else null])
            field.add_theme_constant_override("line_spacing",gaps[i])
        box.set_meta(tag,data)
        break

# A split child can be only as tall as its text. Measure the shared page instead.
func split_layout(id):
    if not is_instance_id_valid(id):
        return
    var split = instance_from_id(id)
    split.remove_meta(&"_split_pending")
    var frame = split.get_parent()
    if not frame is MarginContainer or not split.is_inside_tree():
        return
    var tag = &"_page_defaults"
    if split.has_meta(tag):
        for entry in split.get_meta(tag):
            if not is_instance_id_valid(entry[0]):
                continue
            var item = instance_from_id(entry[0])
            if entry[1] == "wrap":
                item.autowrap_mode = entry[2]
            elif entry[1] == "font_size":
                if entry[2] == null:
                    item.remove_theme_font_size_override(entry[1])
                else:
                    item.add_theme_font_size_override(entry[1],entry[2])
            elif entry[2] == null:
                item.remove_theme_constant_override(entry[1])
            else:
                item.add_theme_constant_override(entry[1],entry[2])
        split.remove_meta(tag)
    if locale != "zh_TW" or split.size.y < 140:
        return
    var cols = split.get_children()
    if cols.size() != 2:
        return
    for col in cols:
        if not col is Label or col.label_settings or col.autowrap_mode == TextServer.AUTOWRAP_OFF or col.size.x < 130:
            return
    var base = cols[0].get_theme_font_size("font_size")
    if base != cols[1].get_theme_font_size("font_size"):
        return
    var cap = base
    for scale in [1.0,0.65,0.35]:
        var pad = roundi(base*0.8*scale)
        for px in range(cap,roundi(base*0.91)-1,-1):
            var gap = roundi(px*0.31*scale)
            var fits = true
            for col in cols:
                var para = TextParagraph.new()
                para.width = col.size.x - 3*pad - 6
                para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
                para.add_string(col.tr(col.text),col.get_theme_font("font"),px)
                if para.get_size().y + gap*para.get_line_count() + px + 2*pad > split.size.y:
                    fits = false
                    break
            if not fits:
                continue
            var data = []
            for side in ["margin_left","margin_right","margin_top","margin_bottom","separation","line_spacing"]:
                var nodes = cols if side == "line_spacing" else ([split] if side == "separation" else [frame])
                for node in nodes:
                    var old = node.get_theme_constant(side)
                    data.append([node.get_instance_id(),side,old if node.has_theme_constant_override(side) else null])
                    node.add_theme_constant_override(side,gap if side == "line_spacing" else old+pad)
            for col in cols:
                data.append([col.get_instance_id(),"font_size",base if col.has_theme_font_size_override("font_size") else null])
                data.append([col.get_instance_id(),"wrap",col.autowrap_mode])
                col.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
                col.add_theme_font_size_override("font_size",px)
            split.set_meta(tag,data)
            return

# Keep authored paragraphs. Optimize soft breaks only inside each paragraph.
func compose(line:String,font:Font,px:int,width:int,center:bool) -> String:
    var count = line.length()
    if count < 2 or font.get_string_size(line,0,-1,px).x <= width:
        return line
    # Keep the address on the bullet row and start its explanation together.
    var dash = line.find("——")
    if dash>0 and line.strip_edges().begins_with("•") and font.get_string_size(line.left(dash),0,-1,px).x<=width:
        return line.left(dash)+"\n"+compose(line.substr(dash),font,px,width,center)
    var sums:Array[float] = [0.0]
    var costs:Array[float] = [0.0]
    var prev:Array[int] = [-1]
    for j in range(1,count+1):
        var c = line[j-1]
        var code = line.unicode_at(j-1)
        sums.append(sums[-1]+(px if code >= 0x4e00 and code <= 0x9fff else font.get_char_size(code,px).x))
        var penalty = 0
        if j < count:
            var next = line[j]
            if (next in " =，。？！、：；）》」’”】％…·" or c in "=（《「‘“【·" or (c=="—" and next=="—")
                    or (next=="号" and (c.is_valid_int() or (j>1 and line[j-2].is_valid_int() and c.to_lower() in "abcdefghijklmnopqrstuvwxyz")))
                    or (j+1<count and next in "前后时的了" and line[j+1] in "，。！？")
                    or (j>1 and c==" " and line[j-2]=="=")):
                penalty = 5000
            elif (c in "年月" and next.is_valid_int()) or (c==":" and next.is_valid_int()):
                penalty = 3000
            elif (code<128 and line.unicode_at(j)<128 and c!=" " and next!=" ") or (c.is_valid_int() and next in "年月日时分秒点%:") :
                penalty = 3000
            elif c in "，。！？、：； ":
                penalty = -30 if c in "。！？" else -8
            elif c in "和与把在的于":
                penalty = 14 if c!="的" else (-18 if center else -3)
            elif "·" in line.substr(maxi(j-3,0),5):
                penalty = 90
        var best = INF
        var start = j-1
        for i:int in range(j-1,-1,-1):
            var used:float = sums[j]-sums[i]
            if used > width and i < j-1:
                break
            var slack:float = (width-used)/px
            var cost:float = costs[i]+48+slack*slack*(1.0 if center else (0.20 if j==count else 0.44))
            if j==count and used < minf(3.0*px,width*0.45):
                cost+=75
            if cost < best:
                best=cost
                start=i
        costs.append(best+penalty)
        prev.append(start)
    var parts = PackedStringArray()
    while count>0:
        var start = prev[count]
        parts.append(line.substr(start,count-start))
        count=start
    parts.reverse()
    return "\n".join(parts)

func restore_lines(n):
    var old = n.get_meta(&"_line_restore")
    if old.has("render") and n.text == old.render:
        n.text = old.raw
    if old.has("face"):
        n.add_theme_font_override("font",old.face)
    if old.has("left"):
        n.position.x=old.left
    if old.has("badge_position"):
        n.set_anchors_preset(Control.PRESET_TOP_LEFT)
        n.position=old.badge_position
    if old.has("scroll_min"):
        n.custom_minimum_size.x=old.scroll_min
    if old.has("cell_min"):
        n.custom_minimum_size=old.cell_min
    if old.has("rule"):
        n.draw.disconnect(old.rule)
        n.queue_redraw()
    if old.has("align"):
        n.vertical_alignment=old.align
    if old.has("wrap"):
        n.autowrap_mode = old.wrap
    if old.has("size"):
        if old.size == null:
            n.remove_theme_font_size_override("font_size")
        else:
            n.add_theme_font_size_override("font_size",old.size)
    if old.has("spacing"):
        if old.spacing == null:
            n.remove_theme_constant_override(old.prop)
        else:
            n.add_theme_constant_override(old.prop,old.spacing)
    n.remove_meta(&"_line_restore")

# A single unspaced token can expand the flow beyond the authored puzzle panel.
func wrap_scroll_run(n):
    if n.text.length()<8 or "\n" in n.text or n.autowrap_mode!=TextServer.AUTOWRAP_OFF:
        return
    var flow=n.get_parent()
    var segment=flow.get_parent()
    if not segment or (not String(segment.name).begins_with("ScrollTextSegment") and
            not (segment.get_script() and segment.get_script().resource_path.get_file()=="scroll_text_segment.gd")):
        return
    var width=flow.size.x
    var host=segment.get_parent()
    while host is Control:
        if host.size.x>0 and (width<=0 or host.size.x<width):
            width=host.size.x
        if host.get_script() and host.get_script().resource_path.get_file()=="scroll_text.gd":
            break
        host=host.get_parent()
    var style=n.label_settings
    var px=style.font_size if style else n.get_theme_font_size("font_size")
    var font=style.font if style and style.font else n.get_theme_font("font")
    if width<6*px or font.get_string_size(n.text,0,-1,px).x<=width:
        return
    var wrapped=compose(n.text,font,px,floori(width)-2,false)
    if wrapped!=n.text:
        # FlowContainer treats a multiline label as one item. Reserve the row
        # so the first answer starts below the entire prompt.
        n.set_meta(&"_line_restore",{"raw":n.text,"render":wrapped,"scroll_min":n.custom_minimum_size.x})
        n.custom_minimum_size.x=floori(width)-1
        n.text=wrapped

func wrap_glyph_run(n):
    var glyph = n.get_parent().get_parent()
    if not glyph or not glyph.get_script() or glyph.get_script().resource_path.get_file()!="glyph_container.gd":
        return
    var column = glyph.get_parent()
    if not column is VBoxContainer or column.anchor_left!=column.anchor_right or column.get_parent() is Container:
        return
    var width = floori(column.offset_right-column.offset_left)
    var style = n.label_settings
    if not style.font or width<6*style.font_size or n.text.length()>360 or "\n" in n.text:
        return
    var wrapped = compose(n.text,style.font,style.font_size,width,false)
    if wrapped!=n.text:
        n.set_meta(&"_line_restore",{"raw":n.text,"render":wrapped})
        n.text = wrapped

func fit_speech(n):
    # Offsets may describe a 40px placeholder, not the available width.
    var panel = n.get_parent()
    if not panel is Panel or n.horizontal_alignment != HORIZONTAL_ALIGNMENT_LEFT or n.position.x < 0:
        return
    var text = String(n.tr(n.text))
    if text==n.text or "\n" in text:
        return
    var width = panel.size.x - 2*n.position.x
    width -= n.get_theme_stylebox("normal").get_minimum_size().x
    var font = n.get_theme_font("font")
    var px = n.get_theme_font_size("font_size")
    if width<px or font.get_string_size(text,0,-1,px).x<=width:
        return
    # Skip fitting when the available space would make speech unreadable.
    var low = ceili(px * 0.8)
    if low >= px or font.get_string_size(text,0,-1,low).x > width:
        return
    var high = px-1
    while low<high:
        var mid = ceili((low+high)*0.5)
        if font.get_string_size(text,0,-1,mid).x<=width:
            low = mid
        else:
            high = mid-1
    n.set_meta(&"_line_restore",{"size":px if n.has_theme_font_size_override("font_size") else null})
    n.add_theme_font_size_override("font_size",low)

func draw_guide_rule(label):
    var y=label.size.y-20
    label.draw_line(Vector2(0,y),Vector2(label.get_parent().size.x,y),Color("70523580"),1)

func typeset(n,kind,height):
    var rich = n is RichTextLabel
    var host = n.get_parent()
    if host is FlowContainer or host is HSplitContainer or (not rich and n.label_settings) or kind in ["chip","token"]:
        return
    var raw = n.text
    if (not rich and raw.length() <= 14 and raw.get_slice_count("/")==2
            and raw.get_slice("/",0).strip_edges().is_valid_int()
            and raw.get_slice("/",1).strip_edges().is_valid_int()):
        n.set_meta(&"_line_restore",{"wrap":n.autowrap_mode})
        n.autowrap_mode=TextServer.AUTOWRAP_OFF
        return
    # Both pages of the field guide share the same two-column grid.
    var guide = n is Label and host is HBoxContainer and raw.begins_with("BEACH_MEDIC_")
    var heading = guide and raw in ["BEACH_MEDIC_SYMPTOMS","BEACH_MEDIC_CAUSE"]
    if (n.size.x < 70 and not guide) or (not rich and host is VBoxContainer and host.get_parent() is MarginContainer):
        return
    var font = n.get_theme_font("normal_font" if rich else "font")
    var px = n.get_theme_font_size("normal_font_size" if rich else "font_size")
    var prop = "line_separation" if rich else "line_spacing"
    var prior = n.get_theme_constant(prop)
    var old = {}
    # The inventory badge gets its final diameter only after grid layout.
    if (raw=="ARC3_ORG_PUZZLE_PROJECT_TERMINATED" and host is TextureRect
            and host.name==&"Terminated" and n.anchors_preset==Control.PRESET_TOP_LEFT):
        old.badge_position=n.position
        n.set_anchors_and_offsets_preset(Control.PRESET_CENTER,Control.PRESET_MODE_KEEP_SIZE)
    if guide:
        old.cell_min=n.custom_minimum_size
        n.custom_minimum_size=Vector2(170,106 if heading else 164)
        if heading:
            old.align=n.vertical_alignment
            n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
            if raw=="BEACH_MEDIC_SYMPTOMS":
                old.rule=draw_guide_rule.bind(n)
                n.draw.connect(old.rule)
                n.queue_redraw()
    if rich and n.autowrap_mode == TextServer.AUTOWRAP_WORD:
        old.wrap = n.autowrap_mode
        n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var fixed_art = n.size.x < 6.5*px
    var wrap = not rich and n.autowrap_mode!=TextServer.AUTOWRAP_OFF
    var caption = (not rich and host is Sprite2D and host.centered and n.horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER
            and absf(n.position.x+n.size.x*0.5)<px and absf(n.rotation)<0.01)
    var headline = caption and font==fonts["display"] and px>=38 and height>=px*2.5
    if caption:
        old.left=n.position.x
        n.position.x=roundf(-n.size.x*0.5)
    if caption or (not rich and host is Sprite2D and n.get_line_count()==2 and height<=px*3.5):
        old.align=n.vertical_alignment
        n.vertical_alignment=VERTICAL_ALIGNMENT_TOP if headline else VERTICAL_ALIGNMENT_CENTER
    var speech = "_speech" in raw.to_lower()
    var plan = []
    # Leave live game text, rich markup and progressive reveals under game control.
    if (wrap and not n.get_script() and "_" in raw and not " " in raw
            and n.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED
            and n.visible_ratio >= 1.0 and n.max_lines_visible < 0):
        var width = floori(n.size.x-n.get_theme_stylebox("normal").get_minimum_size().x)
        if guide:
            width=int(n.custom_minimum_size.x)
        var sig = [raw,width,px,font.get_instance_id(),n.horizontal_alignment,height if not speech and not host is Container else 0,kind,fixed_art,n.autowrap_mode,caption]
        plan = n.get_meta(&"_line_plan",[])
        if plan.is_empty() or plan[0]!=sig:
            var text = String(n.tr(raw))
            if text == raw or text.length() < 2:
                return
            # Limit the Latin override to ordinary equations, never markup.
            var use_roman = equation_font and font == fonts[0] and " = " in text
            if use_roman:
                for c in text:
                    if c.unicode_at(0)<128 and c not in " =\n\r":
                        use_roman = false
                        break
            if use_roman:
                font = equation_font
            var rendered = text
            var target = px
            if heading:
                target=30
            if raw=="COMPLEX_FRIDGE_NOTE" and "。" in text:
                var first_sentence = text.get_slice("。",0)+"。"
                while target>ceili(px*0.9) and font.get_string_size(first_sentence,0,-1,target).x>width:
                    target-=1
            if headline and text.length()<=12 and not "\n" in text:
                while target>ceili(px*0.8) and font.get_string_size(text,0,-1,target).x>width-4:
                    target-=1
            var compact = fixed_art and not host is Container
            # For inscriptions, prefer the space between a code and its name.
            var title = text.split(" ",false,2) if compact else PackedStringArray()
            var stacked = (compact and title.size()==2 and not text.contains("\n")
                    and title[0].to_utf8_buffer().size()==title[0].length()
                    and title[1].unicode_at(0)>=0x4e00)
            if stacked:
                # Fit both rows by their actual glyph widths, independent of title weight.
                var fit = px
                while fit>=16 and (font.get_string_size(title[0],0,-1,fit).x>width
                        or font.get_string_size(title[1],0,-1,fit).x>width or fit*2.3>height):
                    fit-=1
                if fit>=16 and font.get_string_size(text,0,-1,px).x>width:
                    target=fit
                    rendered="\n".join(title)
                else:
                    stacked=false
            if not stacked and text.length()<=360 and width>=px:
                var chunks = PackedStringArray()
                for paragraph in text.split("\n"):
                    var split = paragraph.find("，")+1
                    if caption and split>1 and height>=target*2.5 and font.get_string_size(paragraph,0,-1,target).x>=width*0.88 and maxf(font.get_string_size(paragraph.left(split),0,-1,target).x,font.get_string_size(paragraph.substr(split),0,-1,target).x)<=width:
                        chunks.append(paragraph.left(split)+"\n"+paragraph.substr(split))
                    else:
                        chunks.append(compose(paragraph,font,target,width,n.horizontal_alignment==1 or compact or kind=="hint"))
                rendered = "\n".join(chunks)
            if guide and raw=="BEACH_MEDIC_ALLERGY_SYMPTOM" and "（每分钟低于" in text:
                rendered=text.replace("（","\n（").replace("低于","\n低于")
            if not speech and not host is Container and rendered.get_slice_count("\n")*font.get_string_size("国",0,-1,target).y > height+1:
                rendered = text
                target = px
            plan = [sig,text,rendered,target,use_roman,null,null]
            n.set_meta(&"_line_plan",plan)
        if plan[4]:
            old.face = font
            n.add_theme_font_override("font",equation_font)
        if plan[3] != px:
            old.size = px if n.has_theme_font_size_override("font_size") else null
            px = plan[3]
            n.add_theme_font_size_override("font_size",px)
        if plan[2]!=plan[1]:
            old.raw = raw
            old.render = plan[2]
            n.text = plan[2]
    if speech and host is Control and host.size.y>0:
        height=maxf(height,minf(host.size.y-n.position.y-px,height+px*2.0))
    var narrow_column = fixed_art and absf(n.rotation)>0.20
    var bounds = [height,prior,host is Container,narrow_column]
    var gap = prior
    if not plan.is_empty() and plan[5]==bounds:
        gap = plan[6]
    else:
        var lines = n.get_line_count()
        if lines>1:
            var need = n.get_content_height() if rich else n.get_minimum_size().y
            var natural = maxf(px,(need-prior*(lines-1))/float(lines))
            gap = roundi(px*(1.22 if narrow_column else (1.48 if kind=="hint" else 1.38))-natural)
            if not host is Container:
                gap = mini(gap,prior+floori((height-need)/(lines-1)))
        if not plan.is_empty():
            plan[5]=bounds
            plan[6]=gap
    # Four fixed annotations sit between readings separated by blank lines.
    if rich and raw=="TRIALS_TIME_SNIPPET_BODY":
        gap=mini(gap,3)
    elif rich and raw=="COMPLEX_CHEYENNE_TIMETABLE":
        # Mixed date headings and regular entries skew the average line height.
        gap=roundi(px*0.25)
    if gap>prior:
        old.prop=prop
        old.spacing=prior if n.has_theme_constant_override(prop) else null
        n.add_theme_constant_override(prop,gap)
    if not old.is_empty():
        n.set_meta(&"_line_restore",old)


