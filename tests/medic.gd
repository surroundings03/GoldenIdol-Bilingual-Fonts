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
    var n=load("res://acts/full_game/conclusion_arc/beach/assets/closeups/medic_bag_closeup.tscn").instantiate()
    var p=n.get_node("BookSpot/NotePanel")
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
        var zh=mod.locale=="zh_TW"
        if zh!=(j%2==0):ok=false
        for page in [p.get_node("Page1"),p.get_node("Page2")]:
            for cell in page.find_children("*","Label",true,false):
                var head=cell.get_parent().name=="Header"
                if head:
                    if cell.get_theme_font_size("font_size")!=(30 if zh else 34):ok=false
                    if cell.custom_minimum_size!=(Vector2(170,106) if zh else Vector2(160,30)):ok=false
                    if cell.vertical_alignment!=(1 if zh else 0):ok=false
                    if zh and cell.get_line_count()!=1:ok=false
                    if cell.name=="Label" and cell.draw.get_connections().size()!=(1 if zh else 0):ok=false
                elif cell.custom_minimum_size!=Vector2(170,164 if zh else 200):ok=false
                if zh and cell.position.x!=page.get_node("Header").get_node(NodePath(cell.name)).position.x:ok=false
                if not zh and not cell.text.begins_with("BEACH_MEDIC_"):ok=false
            if zh and page.name=="Page2" and not "\n低于12次" in page.get_node("Row2/Label").text:ok=false
        print(mod.locale," ",ok)
        root.get_texture().get_image().get_region(Rect2i(0,0,963,646)).save_png(base+"work/pub/medic-"+mod.locale+".png")
    print("MEDIC PASS" if ok else "MEDIC FAIL")
    quit(0 if ok else 3)
