extends SceneTree
func _initialize():
    run.call_deferred()
func run():
    var args=OS.get_cmdline_user_args()
    var mocks=[preload("res://shared/ui/phrase_decorative/phrase_decorative.gd"),preload("res://shared/ui/unlock_summary_character/unlock_summary_character.gd"),preload("res://shared/ui/unlock_summary_puzzle/unlock_summary_puzzle.gd")]
    ProjectSettings.load_resource_pack(args[0],false)
    var base=args[1].replace("\\","/")+"/"
    if not ProjectSettings.load_resource_pack(base+"work/pub/local.zip"):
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
    TranslationServer.set_locale("zh_TW")
    var mod=config.new()
    # Only the visual panel is needed. Exclude game navigation and hotspot logic.
    var stubs=[]
    for path in ["res://shared/ui/dialog/dialog.gd","res://shared/ui/hotspot/hotspot.gd"]:
        var stub=GDScript.new()
        stub.source_code="extends Node"
        stub.reload()
        stub.take_over_path(path)
        stubs.append(stub)
    for path in ["res://shared/world/location/location.gd","res://shared/resources/phrase_grid_item.gd","res://shared/resources/puzzle_meta.gd","res://shared/resources/puzzle_segment_unlock.gd","res://shared/resources/location_meta.gd"]:
        var stub=GDScript.new()
        stub.source_code="extends Node" if path.ends_with("location.gd") else "extends Resource"
        stub.reload()
        stub.take_over_path(path)
        stubs.append(stub)
    TranslationServer.set_locale("zh_TW")
    var n=load("res://acts/full_game/research_arc/complex/assets/closeups/family_flat_panel.tscn").instantiate()
    var p=n.get_node("FridgeNoteSpot/FridgeNotePanel")
    var t=p.get_node("FridgeNoteText")
    var key=t.text
    var px=t.get_theme_font_size("font_size")
    p.get_parent().remove_child(p)
    n.free()
    root.add_child(p)
    p.show()
    p.position=Vector2.ZERO
    var e=InputEventKey.new()
    e.keycode=KEY_Q
    e.pressed=true
    var ok=true
    for j in 5:
        if j:root.window_input.emit(e)
        for i in 6:await process_frame
        await RenderingServer.frame_post_draw
        var size=t.get_theme_font_size("font_size")
        print(mod.locale," ",size," ",t.text.replace("\n","/")," ",t.size)
        if mod.locale=="zh_TW":
            var raw=str(t.tr(key))
            var first=raw.get_slice("。",0)+"。"
            var font=t.get_theme_font("font")
            if not t.text.begins_with(first+"\n") or t.text.replace("\n","")!=raw.replace("\n",""):ok=false
            for line in t.text.split("\n"):
                if font.get_string_size(line,0,-1,size).x>t.size.x:ok=false
            if j==0:
                for s in range(20,25):print(s," ",font.get_string_size(first,0,-1,s).x)
        elif t.text!=key or size!=px:ok=false
        root.get_texture().get_image().get_region(Rect2i(0,0,347,327)).save_png(base+"work/pub/notes-"+mod.locale+".png")
    print("NOTE PASS" if ok else "NOTE FAIL")
    quit(0 if ok else 3)
