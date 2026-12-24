extends SceneTree
func _initialize():
    run.call_deferred()
func run():
    var args=OS.get_cmdline_user_args()
    ProjectSettings.load_resource_pack(args[0],false)
    # Pass the game PCK and the absolute path of the combined mod.zip.
    if not ProjectSettings.load_resource_pack(args[1]):
        quit(1)
        return
    var config=load("res://locale_refresh.gd")
    var paths=PackedStringArray()
    for lang in ["en","zh_TW","fr"]:
        for book in config.BOOKS:
            var path="res://shared/translation/%s.%s.translation"%[book,lang]
            if ResourceLoader.exists(path):
                paths.append(path)
                TranslationServer.add_translation(load(path))
    ProjectSettings.set_setting("internationalization/locale/translations",paths)
    TranslationServer.set_locale("en")
    var mod=config.new()
    # Only the visual panel is needed. Exclude game navigation and hotspot logic.
    var stubs=[]
    for path in ["res://shared/ui/dialog/dialog.gd","res://shared/ui/hotspot/hotspot.gd"]:
        var stub=GDScript.new()
        stub.source_code="extends Node"
        stub.reload()
        stub.take_over_path(path)
        stubs.append(stub)
    var n=load("res://acts/full_game/colecting_parts_arc/retreat/closeups/collector_panel.tscn").instantiate()
    root.add_child(n)
    n.position=Vector2(40,40)
    var card=n.get_node("CardSpot/CardPanel")
    var t=card.get_node("CardLabel2")
    card.global_position=Vector2(300,250)
    var ok=true
    var e=InputEventKey.new()
    e.keycode=KEY_Q
    e.pressed=true
    for lang in ["en","zh_TW","en","zh_TW"]:
        if TranslationServer.get_locale()!=lang: root.window_input.emit(e)
        for i in 5: await process_frame
        var px=t.get_theme_font_size("font_size")
        print(lang," ",t.text.replace("\n","|")," ",t.size," ",px," ",t.get_line_count()," ",t.get_minimum_size().y," ",card.size)
        if lang=="en":
            ok=ok and px==34 and t.text=="retreat_tesa_card_body"
        else:
            ok=ok and t.text=="OPIG\n股份有限公司" and t.get_line_count()==2 and t.get_minimum_size().y<=66 and px>=19
            for line in t.text.split("\n"):
                ok=ok and t.get_theme_font("font").get_string_size(line,0,-1,px).x<=133
        await RenderingServer.frame_post_draw
        if args.size()>2: root.get_texture().get_image().get_region(Rect2i(Vector2i(card.global_position),Vector2i(card.size))).save_png(args[2]+"/card-"+lang+".png")
    print("CARD PASS" if ok else "CARD FAIL")
    quit(0 if ok else 4)
