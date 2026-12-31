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
    for path in ["res://autoload/dragdrop_manager/container_dragger.gd","res://shared/ui/containers/puzzle_container.gd","res://shared/ui/hub/puzzle_part_hider.gd","res://shared/ui/puzzle_status_indicator/puzzle_state_indicator.gd","res://shared/ui/thinking_ui/container_close_button/container_close_button.gd"]:
        var stub=GDScript.new()
        stub.source_code="extends Node"
        stub.reload()
        stub.take_over_path(path)
        stubs.append(stub)
    for group in ["puzzle","ui"]:
        for name in ["puzzle_answer_simple","puzzle_component","puzzle_group","puzzle_piece","puzzle","draggable","drop_receiver","picture_puzzle_answers","picture_puzzle_inventory","picture_puzzle"]:
            var path="res://shared/"+group+"/"+name+"/"+name+".gd"
            if not ResourceLoader.exists(path):continue
            var stub=GDScript.new()
            stub.source_code="extends Node"
            stub.reload()
            stub.take_over_path(path)
            stubs.append(stub)
    # Read only the two authored controls. Puzzle logic needs the full game's autoloads.
    var state=load("res://acts/full_game/reconstruction_arc/hub/puzzles/org_chart_puzzle.tscn").get_state()
    var path_root="PuzzleGroup/Puzzle/Inventory/GridContainer/Terminated"
    var p=TextureRect.new()
    var t=Label.new()
    p.name="Terminated"
    p.add_child(t)
    for i in state.get_node_count():
        var node_path=str(state.get_node_path(i)).trim_prefix("./")
        if node_path not in [path_root,path_root+"/Label"]:continue
        var target=p if node_path==path_root else t
        for k in state.get_node_property_count(i):
            var prop=state.get_node_property_name(i,k)
            if prop!=&"script":target.set(prop,state.get_node_property_value(i,k))
    if t.text!="ARC3_ORG_PUZZLE_PROJECT_TERMINATED" or p.texture==null:
        print("CIRCLE FAIL missing controls")
        quit(3)
        return
    root.add_child(p)
    p.show()
    p.size=Vector2(100,100)
    p.position=Vector2(10,10)
    var e=InputEventKey.new()
    e.keycode=KEY_Q
    e.pressed=true
    var ok=true
    for j in 5:
        if j:root.window_input.emit(e)
        for i in 6:await process_frame
        await RenderingServer.frame_post_draw
        print(mod.locale," ",t.position," ",t.size," ",p.size," ",t.anchor_left," ",t.anchor_right," ",t.autowrap_mode," ",t.vertical_alignment)
        if mod.locale=="zh_TW":
            if t.get_rect().get_center()!=p.size/2:ok=false
        elif t.position!=Vector2(12,-1):ok=false
        root.get_texture().get_image().get_region(Rect2i(0,0,120,120)).save_png(base+"work/pub/circle-"+mod.locale+".png")
    print("CIRCLE PASS" if ok else "CIRCLE FAIL")
    quit(0 if ok else 3)
