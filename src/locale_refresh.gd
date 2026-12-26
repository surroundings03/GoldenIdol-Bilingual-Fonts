extends RefCounted

var locale = TranslationServer.get_locale()
var inventory = tr("INVENTORY_BUTTON_LABEL")

var by_text = {}
var indexed = {}
var key_list = {}
var typography
var strings = {}
var parsed = {}
const TARGETS = ["arc_intro_screen","scenario_intro_screen","progress_indicator","thinking_ui_card","puzzle_state_indicator","phrase_slot","scroll_text","glyph_container","unlock_summary"]
const GROUP = &"lr_refresh_targets"
const BOOKS = ["1-intro-arc","2-parts-arc","3-machine-arc","4-trials-arc","5-conclusion-arc","DLC-roy","DLC-legacy","DLC-inquisition","DLC-expedition","general-translations","demo-translations"]

func index_keys(lang):
    # Region-specific English locales use the game's shared English table.
    if lang.begins_with("en_"):
        lang = "en"
    if indexed.has(lang):
        return
    indexed[lang] = true
    # Query the matching translation tables once, not every locale for every key.
    for book in BOOKS:
        var path = "res://shared/translation/%s.%s.translation" % [book,lang]
        if not ResourceLoader.exists(path):
            continue
        var table = load(path)
        if not table is Translation:
            continue
        for key in key_list.get(book,[]):
            var value = String(table.get_message(key))
            if "[" in value or (value and "snippet" in String(key).to_lower()):
                by_text[value] = key

func watch(n):
    if n is Button and n.get_script() and n.get_script().resource_path.get_file()=="phrase.gd":
        n.add_to_group(&"lr_phrases")
    elif n is Control and n.get_script() and n.get_script().resource_path.get_file().get_basename() in TARGETS:
        if not n.is_in_group(GROUP):
            n.add_to_group(GROUP)
            if n.get_script().resource_path.get_file().get_basename() == "glyph_container":
                if n.is_node_ready():
                    glyph_margin(n)
                else:
                    n.ready.connect(glyph_margin.bind(n),CONNECT_ONE_SHOT)

func glyph_margin(n,content=""):
    # Move both text and annotation layers together within the fixed page.
    if n.has_meta(&"_lr_rect"):
        var offsets = n.get_meta(&"_lr_rect")
        n.offset_left = offsets.x
        n.offset_top = offsets.y
        n.remove_meta(&"_lr_rect")
    if locale != "zh_TW" or n.get_parent() is Container or not n.label_settings:
        return
    var px = n.label_settings.font_size
    var pad = roundi(px*0.65)
    var lines = (content if content else n.text).split("\n").size()
    if n.size.x >= px*16 and n.size.y > (lines+1)*px*1.55+pad:
        n.set_meta(&"_lr_rect",Vector2(n.offset_left,n.offset_top))
        n.offset_left += pad
        n.offset_top += pad

func _init():
    for line in FileAccess.get_file_as_string("res://lr_keys.txt").split("\n",false):
        var fields = line.strip_edges().split(" ",false)
        key_list[fields[0]] = fields.slice(1)
    index_keys(locale)
    var tree = Engine.get_main_loop()
    tree.node_added.connect(watch)
    for n in tree.root.find_children("*","Control",true,false):
        watch(n)
    tree.process_frame.connect(tick)
    prepare_tables()
    typography = load("res://idol_type.gd").new()
    tree.root.window_input.connect(switch_language)
    tree.root.set_meta(&"_golden_bilingual",self)

func message(key):
    if not strings.has(locale):
        strings[locale] = {}
    var local = strings[locale]
    if not local.has(key):
        local[key] = tr(key)
    return local[key]

func tick():
    var now = TranslationServer.get_locale()
    if now != locale:
        locale = now
        index_keys(locale)
        var targets = Engine.get_main_loop().get_nodes_in_group(GROUP)
        var tree = Engine.get_main_loop()
        var db = tree.root.get_node_or_null("Database")
        if db:
            for phrase in tree.get_nodes_in_group(&"lr_phrases"):
                if phrase.is_node_ready() and not phrase.is_queued_for_deletion() and phrase.id:
                    var item = db.get_item_by_id(phrase.id)
                    if item:
                        phrase.set_data_from_item(item)
        targets.reverse()
        for n in targets:
            if is_instance_valid(n):
                refresh(n)
        inventory = message("INVENTORY_BUTTON_LABEL")
        print("LocaleRefresh ", now)

func intro(label, key):
    var complete = label.visible_characters < 0
    var ratio = clampf(label.visible_ratio,0.0,1.0)
    label.text = tr(key)
    if complete:
        label.visible_characters = -1
    elif ratio >= 1.0:
        label.visible_characters = label.get_total_character_count()
    else:
        label.visible_ratio = ratio

func refresh(n):
    if n.is_queued_for_deletion():
        return
    if not n.is_node_ready() or not n.get_script():
        return
    match n.get_script().resource_path.get_file().get_basename():
        "arc_intro_screen":
            if n.arc_meta:
                intro(n.header_label,n.arc_meta.header_label)
                intro(n.name_label,n.arc_meta.name)
                intro(n.description_label,n.arc_meta.description)
        "scenario_intro_screen":
            if n.scenario_meta:
                intro(n.name_label,n.scenario_meta.name)
                intro(n.description_label,n.scenario_meta.description)
        "progress_indicator":
            n.phrase_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
            n.spots_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
            n.phrase_label.text = message("PHRASE_PROGRESS_BAR_LABEL")+" "+str(n.phrases)+" / "+str(n.max_phrases)
            n.spots_label.text = message("SPOT_PROGRESS_BAR_LABEL")+" "+str(n.spots)+" / "+str(n.max_spots)
        "thinking_ui_card":
            if n.label == inventory:
                n.label = message("INVENTORY_BUTTON_LABEL")
                n.puzzle_label.text = n.label
        "puzzle_state_indicator":
            n.label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
            n.TEXT_NOT_FILLED = message("PUZZLE_STATE_NOT_FILLED_IN")
            n.TEXT_WRONG = message("PUZZLE_STATE_INCORRECT")
            n.TEXT_CLOSE = message("PUZZLE_STATE_TWO_OR_LESS")
            n.TEXT_CORRECT = message("PUZZLE_STATE_SOLVED")
            n.change_indicator(n.previous_completeness)
        "phrase_slot":
            var phrase = n.drop_receiver.slotted_node
            if is_instance_valid(phrase) and phrase.has_method("get_full_text"):
                n.use_phrase(phrase)
        "unlock_summary":
            # CenterContainer grows with its children but does not shrink by itself.
            # Let the game's resized handler update the panel and its padding.
            var box = n.container
            if is_instance_valid(box) and not box.minimum_size_changed.is_connected(box.reset_size):
                box.minimum_size_changed.connect(box.reset_size)
            var db = n.get_node_or_null("/root/Database")
            if not db or not n.vbox_container:
                return
            var labels = n.vbox_container.get_children().filter(func(child): return child.has_method("set_data_from_item"))
            if labels.size() != n.item_ids.size():
                return
            for i in labels.size():
                var id = n.item_ids[i]
                var item = db.get_item_by_id(id)
                if not item:
                    continue
                labels[i].set_data_from_item(item)
                if id in n.hypthetical_item_ids:
                    if locale in ["es","es_MX"]:
                        labels[i].text = "¿"+labels[i].text+"?"
                    else:
                        labels[i].text += tr("TRAILING_QUESTION_MARK")
        "glyph_container":
            var key = source(n.text)
            glyph_margin(n,message(key) if key else n.text)
            if key and message(key) != key and message(key) != n.text:
                for pair in [n._underline_pairs,n._crossout_pairs]:
                    pair.clear()
                n._underline_start = null
                n._crossout_start = null
                for host in [n.flow_container,n.overlay]:
                    for old in host.get_children():
                        host.remove_child(old)
                        old.queue_free()
                n.text = key
        "scroll_text":
            scroll(n)

func source(raw):
    if by_text.has(raw):
        return by_text[raw]
    if raw and "_" in raw and not " " in raw and message(raw) != raw:
        return raw
    return ""

func source_keys(n):
    var keys = [source(n.text)]
    for item in n.extra_segments:
        keys.append(source(item))
    return keys

func scroll(n):
    var keys = source_keys(n)
    for i in mini(keys.size(),n._segments.size()):
        var seg = n._segments[i]
        if seg.has_node("FlowContainer"):
            if not keys[i]:
                continue
            var content = message(keys[i])
            if content != keys[i]:
                if not parsed.has(content):
                    parsed[content] = n.parser.parse_text(content)
                reflow(seg,parsed[content])

func reflow(seg,tokens):
    var flow = seg.get_node("FlowContainer")
    var slots = {}
    for node in flow.get_children():
        if node.has_method("use_phrase"):
            slots[str(node.id)] = node
    # Validate all slot IDs before changing any part of this segment.
    var order = []
    for token in tokens:
        if token.type == 1:
            var id = str(token.data.get("id",""))
            if not slots.has(id) or id in order:
                print("LR skipped ",token.content,slots.keys())
                return
            order.append(id)
    if order.size() != slots.size():
        return
    for child in flow.get_children():
        if child.get_class() == "Control" and not child.get_script() and not child.has_meta("lr_spacer"):
            # The game keeps references to its dividers in resize callbacks.
            child.hide()
        elif not child.has_method("use_phrase"):
            flow.remove_child(child)
            child.queue_free()
        else:
            for part in child.get_children():
                if part is Label and not part.get_script():
                    child.remove_child(part)
                    part.queue_free()
    var last_slot = null
    for token in tokens:
        if token.type == 1:
            last_slot = slots[str(token.data.id)]
            flow.move_child(last_slot,-1)
        elif token.type == 0:
            var label = Label.new()
            # Parsed tokens are already localized. Never translate them again.
            label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
            label.text = token.content
            if last_slot and token.content in [".",",","!","?",":",";","。","，","！","？","：","；"]:
                last_slot.add_child(label)
            else:
                flow.add_child(label)
            last_slot = null
        else:
            var spacer = Control.new()
            spacer.set_meta("lr_spacer",true)
            spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
            spacer.custom_minimum_size.x = maxf(1,flow.size.x-1)
            flow.add_child(spacer)
            last_slot = null



# Limit translation lookup to the active pair and fallback for one frame.
var other_tables = []
var scoped = false

func prepare_tables():
    var fallback = str(ProjectSettings.get_setting("internationalization/locale/fallback","en")).get_slice("_",0)
    var loaded = TranslationServer.get_loaded_locales()
    for path in ProjectSettings.get_setting("internationalization/locale/translations",[]):
        if not ResourceLoader.has_cached(path):
            continue
        var table = load(path)
        if table is Translation and table.locale in loaded and table.locale.get_slice("_",0) not in ["en","zh",fallback]:
            other_tables.append(table)

func switch_language(e):
    if scoped or not e is InputEventKey or not e.pressed or e.echo or e.keycode != KEY_Q:
        return
    var focus = Engine.get_main_loop().root.gui_get_focus_owner()
    if e.ctrl_pressed or e.alt_pressed or e.meta_pressed or e.shift_pressed or focus is LineEdit or focus is TextEdit:
        return
    var current = TranslationServer.get_locale()
    if current.get_slice("_",0) not in ["en","zh"]:
        return
    scoped = true
    for table in other_tables:
        TranslationServer.remove_translation(table)
    RenderingServer.frame_post_draw.connect(restore_tables,CONNECT_ONE_SHOT)
    TranslationServer.set_locale("en" if current.begins_with("zh") else "zh_TW")

func restore_tables():
    if scoped:
        scoped = false
        for table in other_tables:
            TranslationServer.add_translation(table)


