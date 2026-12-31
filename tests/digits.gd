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
    var panels=[]
    for file in ["boardroom/assets/closeups/spender_panel","museum/assets/closeups/jack_panel"]:
        var n=load("res://acts/full_game/conclusion_arc/"+file+".tscn").instantiate()
        var p=n.get_node("OrganiserSpot/OrganiserPanel" if panels.is_empty() else "CalculatorSpot/CalculatorPanel")
        p.get_parent().remove_child(p)
        n.free()
        p.theme=load("res://shared/ui/themes/default.theme")
        root.add_child(p)
        p.show()
        p.position=Vector2(0 if panels.is_empty() else 650,0)
        panels.append(p)
    var board=Control.new()
    board.name="ThinkingWindow"
    root.add_child(board)
    board.position=Vector2(1100,0)
    var chip=Button.new()
    chip.name="NumeralPhrase"
    chip.text="25"
    board.add_child(chip)
    var filled=Label.new()
    filled.text="25"
    board.add_child(filled)
    var e=InputEventKey.new()
    e.keycode=KEY_Q
    e.pressed=true
    var ok=true
    for j in 5:
        if j:root.window_input.emit(e)
        for i in 6:await process_frame
        await RenderingServer.frame_post_draw
        if mod.locale=="zh_TW":
            if chip.get_theme_font("font")!=mod.typography.fonts["chip"]:ok=false
            if filled.get_theme_font("font")!=mod.typography.fonts[480]:ok=false
        for p in panels:
            for t in p.get_children():
                if not (t is Label or t is RichTextLabel):continue
                var rich=t is RichTextLabel
                var role="bold_font" if rich else "font"
                var f=t.get_theme_font(role)
                var size=t.get_theme_font_size(role+"_size")
                var zh=mod.locale=="zh_TW"
                if zh!=(j%2==0):ok=false
                if t.name=="CalculatorLabel":
                    if t.get_line_count()!=1 or f.get_font_name()!="IM FELL DW Pica":ok=false
                    if zh and f.get_string_size(t.get_parsed_text(),0,-1,size).x>t.size.x-34:ok=false
                    if not zh and size!=28:ok=false
                elif rich:
                    print(t.name," height ",t.get_content_height(),"/",t.size.y," scroll ",t.get_v_scroll_bar().visible)
                    if t.get_content_height()>t.size.y or t.get_v_scroll_bar().visible or size!=24:ok=false
                    if zh:
                        var times=["1pm:","5pm:","8pm:"] if t.name=="OrganiserLabel5" else ["11am:","1pm:","7pm:"]
                        var entries=t.get_parsed_text().split("\n\n")
                        if entries.size()!=3 or t.get_line_count()!=(6 if t.name=="OrganiserLabel5" else 7) or f.get_font_name()!="WC ROUGHTRAD Bta":ok=false
                        for i in 3:
                            if i>=entries.size() or not entries[i].begins_with(times[i]+" ") or entries[i].get_slice("\n",0).strip_edges()==times[i]:ok=false
                    elif not t.text.begins_with("BOARDROOM_TIM_NOTEBOOK"):ok=false
                elif t.name in ["OrganiserLabel1","OrganiserLabel3"]:
                    if f.get_font_name()!="IM FELL DW Pica" or (not zh and not t.text.begins_with("NUMBER_")):ok=false
                if mod.locale=="zh_TW" and t.name in ["OrganiserLabel1","OrganiserLabel3"] and t.get_line_count()!=1:ok=false
            root.get_texture().get_image().get_region(Rect2i(p.position,p.size)).save_png(base+"work/pub/"+str(p.name)+"-"+mod.locale+".png")
    print("DIGITS PASS" if ok else "DIGITS FAIL")
    quit(0 if ok else 3)
