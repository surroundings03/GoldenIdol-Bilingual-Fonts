extends SceneTree

class Slot extends Control:
    var id
    func use_phrase(_phrase): pass

func _initialize():
    run.call_deferred()

func run():
    var args=OS.get_cmdline_user_args()
    ProjectSettings.load_resource_pack(args[0],false)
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
    TranslationServer.set_locale("zh_TW")
    var start=Time.get_ticks_usec()
    var mod=config.new()
    print("INIT ",Time.get_ticks_usec()-start)
    var n=load("res://acts/full_game/research_arc/hub/trials_time_increment_snippet.tscn").instantiate()
    root.add_child(n)
    var panel=n.get_node("CallPanel")
    panel.position=Vector2(0,0)
    var body=panel.get_node("JackLabel")
    var host=Control.new()
    host.size=Vector2(830,220)
    host.position=Vector2(760,40)
    host.theme=load("res://shared/themes/placeholder_scroll_text.tres")
    root.add_child(host)
    # Use the authored segment and theme, substituting only the gameplay controller.
    var stub=GDScript.new()
    stub.source_code="extends Node"
    stub.reload()
    stub.take_over_path("res://shared/ui/scroll_text/scroll_text_segment/scroll_text_segment.gd")
    var seg=load("res://shared/ui/scroll_text/scroll_text_segment/scroll_text_segment.tscn").instantiate()
    host.add_child(seg)
    seg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var flow=seg.get_node("FlowContainer")
    var raw=tr("DANCE_SCROLL_PUZZLE_CONTENT").get_slice("[",0)
    var tokens=[{"type":0,"content":raw}]
    var slots=[]
    for i in [1,2,3,4,5,8,9,6,7]:
        var slot=Slot.new()
        slot.id=i
        slot.custom_minimum_size=Vector2(118,36)
        var tile=ColorRect.new()
        tile.color=Color("c3b592")
        tile.size=slot.custom_minimum_size
        slot.add_child(tile)
        var number=Label.new()
        number.text=str(i)
        tile.add_child(number)
        flow.add_child(slot)
        slots.append(slot)
        tokens.append({"type":1,"data":{"id":i}})
        if i in [4,9,7]:tokens.append({"type":0,"content":"的" if i==9 else "。"})
    mod.reflow(seg,tokens)
    var ok=true
    var e=InputEventKey.new()
    e.keycode=KEY_Q
    e.pressed=true
    for j in 5:
        var parts
        if j:
            root.window_input.emit(e)
            var content=tr("DANCE_SCROLL_PUZZLE_CONTENT")
            parts=content.get_slice("[",0).strip_edges().split(" ") if j%2 else [raw]
            var next=[]
            for part in parts:next.append({"type":0,"content":part})
            mod.reflow(seg,next+tokens.slice(1))
        for i in 5:await process_frame
        await RenderingServer.frame_post_draw
        var t=flow.get_child(0)
        print("CHECK ",mod.locale," ",flow.size," ",t.size," ",body.get_line_offset(9)," ",body.get_theme_constant("line_separation"))
        if mod.locale!=("en" if j%2 else "zh_TW") or flow.size.x>831:ok=false
        if j%2==0:
            print("FIRST ",slots[0].position," heading bottom ",t.position.y+t.size.y)
            if slots[0].position.y<t.position.y+t.size.y or slots[0].position.x>1:ok=false
            for slot in slots.slice(1,4):
                if slot.position.y!=slots[0].position.y:ok=false
            if t.text.replace("\n","")!=raw or flow.size.x>831 or flow.size.y>220:ok=false
            for slot in slots:
                if slot.position.x<0 or slot.position.x+slot.size.x>831:ok=false
            for i in range(1,5):
                var note=panel.get_node("EugeneNotesLabel"+("" if i==1 else str(i)))
                var bottom=body.position.y+body.get_line_offset(3*i)+27
                if bottom>note.position.y-4:ok=false
        elif body.get_theme_constant("line_separation")!=-4 or t.text!=parts[0]:ok=false
        if j<2 and args.size()>2:root.get_texture().get_image().save_png(args[2]+mod.locale+".png")
    TranslationServer.set_locale("en_US")
    for i in 3:await process_frame
    mod.by_text.clear()
    mod.indexed.clear()
    mod.index_keys("en_US")
    if mod.source(tr("DANCE_SCROLL_PUZZLE_CONTENT"))!="DANCE_SCROLL_PUZZLE_CONTENT":
        print("FAIL regional English")
        ok=false
    print("TRIALS PASS" if ok else "TRIALS FAIL")
    quit(0 if ok else 3)
