extends Control
const Book=preload("res://journal.gd")
const Level=preload("res://world.gd")
const HEAD=preload("res://art/barlowcondensed.ttf")
const MONO=preload("res://art/ibmplexmono.ttf")
const SERIF=preload("res://art/cinzel.ttf")
const BG=preload("res://art/eclipse.png")
const WHITE=Color("f8f1e7")
const GREY=Color("adb0b2")
const RED=Color("ff5136")
const GOLD=Color("f7bc7a")
const ICE=Color("72dced")
const DARK=Color("090b0eea")
const LABELS=["MOUSE SENSITIVITY","MASTER VOLUME","MUSIC","CINEMATIC EFFECTS","VOLUMETRIC FOG + SSAO","RENDER SCALE","FULLSCREEN","FRAME COUNTER"]
const COMMANDS={"p":"TAKE SUPPLIES","T":"RESEARCH","B":"CRAFT & RESTORE","h":"RECOVER WITNESS","l":"READ RECORD","R":"BREAK SEAL","E":"DESCEND"}
var g
var buttons=[]
var hover=-1
var shopidx=0
var hot=-1
var moving=true
var selected=0
var last=""
var confirm=false

func text(x,y,s,font=HEAD,sz=30,c=WHITE,align=0):
	var w=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var p=Vector2(x-w*align*.5,y)
	draw_string(font,p+Vector2(1,2),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(0,0,0,.76*c.a))
	draw_string(font,p,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func para(x,y,s,width,sz=26,c=WHITE):
	var f=MONO
	for line in str(s).split("\n"):
		var buf=""
		for word in line.split(" "):
			if f.get_string_size(buf+word,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width:
				text(x,y,buf,f,sz,c)
				buf=""
				y+=sz*1.54
			buf+=word+" "
		text(x,y,buf,f,sz,c)
		y+=sz*1.54

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)
func rule(x,y,w,c=Color("ffffff38")):
	box(x,y,w,2,c)
func sigil(x,y,r,c):
	var p=Vector2(x,y)
	draw_arc(p,r,0,TAU,60,c,2,true)
	draw_line(p+Vector2.UP*r*1.23,p+Vector2.DOWN*r*1.57,c,2,true)
	draw_polyline(PackedVector2Array([p+Vector2(-1.18,-.47)*r,p+Vector2(0,1.19)*r,p+Vector2(1.18,-.47)*r]),c,2,true)
	rule(x-.46*r,y,.92*r,c)

func btn(x,y,w,title,action,small=false):
	var idx=buttons.size()
	var h=56 if small else 68
	var r=Rect2(x,y,w,h)
	buttons.append([r,action])
	var on=r.has_point(get_local_mouse_position()) if moving else selected==idx
	if on:
		if hot!=idx and hot!=-1:g.play("click",-18,null,1.25)
		hot=idx
		hover=idx
		selected=idx
		box(x,y,w,h,Color("b326174d"))
		box(x,y,4,h,RED)
		text(x+19,y+h*.68,"›",MONO,29,RED)
	text(x+43,y+h*.69,title,HEAD,29 if small else 36,WHITE if on else Color("cebfb4"))
	return on

func handle(e):
	if e is InputEventMouseMotion:moving=true
	var change=0
	var chosen=""
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==1:
			for b in buttons:
				if b[0].has_point(e.position):
					chosen=b[1]
					if g.mode=="options":change=-1 if e.position.x<1420 else 1
					break
		elif e.button_index==2:chosen="back"
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE,KEY_TAB:chosen="back"
			KEY_UP,KEY_W,KEY_DOWN,KEY_S:
				moving=false
				selected=posmod(selected+(-1 if e.keycode in [KEY_UP,KEY_W] else 1),maxi(buttons.size(),1))
			KEY_RIGHT,KEY_D,KEY_LEFT,KEY_A:
				change=-1 if e.keycode in [KEY_LEFT,KEY_A] else 1
				if g.mode=="options" and selected<buttons.size():chosen=buttons[selected][1]
				if g.mode=="archive" and g.pages.size()>0:g.journal=posmod(g.journal+change,g.pages.size())
			KEY_ENTER,KEY_SPACE:
				if selected<buttons.size():chosen=buttons[selected][1]
	if chosen=="":return
	g.play("click",-9)
	match chosen:
		"back":
			match g.mode:
				"title":return
				"options","help":g.switch(g.previous)
				"difficulty","dead","end":g.switch("title")
				"choice":return
				_:g.switch("game")
		"continue":g.restore()
		"exit":g.shutdown()
		"help","options":
			g.previous=g.mode
			g.switch(chosen)
		"break","wear":g.finish(chosen=="wear")
		"title","game","difficulty":g.switch(chosen)
		_:
			var i=chosen.substr(1).to_int()
			match chosen[0]:
				"d":g.start_new(i)
				"p":g.journal=i
				"b":g.buy(i)
				"s":
					if change==0:change=1
					if i in [4,6,7]:g.opts[i]=1.-g.opts[i]
					else:g.opts[i]=snappedf(clampf(g.opts[i]+change*.1,.2 if i==0 else (.6 if i==5 else 0.),3. if i==0 else 1.),.1)
					g.apply_settings()

func title():
	draw_texture_rect(BG,Rect2(0,0,1920,1080),false)
	box(0,0,1920,1080,Color(0,0,0,.09))
	for i in 157:
		var a=i*414.43
		var p=Vector2(fposmod(a+18*g.time+57*sin(i+g.time*.34),1920),1080-fposmod(a*4.13+g.time*(11+i%27),1080))
		draw_circle(p,1.+i%3*.46,Color(1,.26,.08,.28+.26*sin(a+g.time)))
	sigil(176,169,25,RED)
	text(229,176,"L A Z A R U S     /     D I V I S I O N",MONO,18,Color("d79781"))
	text(133,373,"D R E A D",SERIF,145,WHITE)
	rule(152,413,666,Color("99372d"))
	text(155,457,"S O M E T H I N G   F O L L O W E D   Y O U   B A C K",MONO,16,GREY)
	var y=553
	if g.state.size():
		btn(153,y,438,"CONTINUE","continue")
		y+=74
	btn(153,y,438,"NEW DESCENT","difficulty")
	btn(153,y+74,438,"FIELD MANUAL","help")
	btn(153,y+148,438,"SETTINGS","options")
	btn(153,y+222,438,"QUIT","exit")
	text(155,1003,"D R E A D    /    1 . 0",MONO,17,GREY)
	text(1821,1003,"03:22:00     +     SIGNAL LOST",MONO,17,Color("d2937d"),2)

func panel(label,sub):
	draw_texture_rect(BG,Rect2(0,0,1920,1080),false)
	box(0,0,1920,1080,Color("05060aec"))
	sigil(184,117,22,RED)
	text(230,125,"D R E A D      /      "+sub,MONO,21,RED)
	text(157,243,label,SERIF,73)
	rule(162,282,1596)
	btn(160,947,369,"BACK    /    ESC","back",true)
	text(1756,984,"W  S    SELECT       ENTER    CONFIRM",MONO,18,GREY,2)

func menu():
	match g.mode:
		"title":title()
		"pause","dead":
			box(0,0,1920,1080,Color("060407db"))
			var dead=g.mode=="dead"
			sigil(960,268,48,RED)
			text(960,430,"You have fallen" if dead else "Suspended",SERIF,83,WHITE,1)
			text(960,495,Level.NAMES[g.zone]+"    /    "+g.DIFF[g.difficulty],MONO,22,RED,1)
			if dead:
				btn(758,581,405,"RETRY CHECKPOINT","continue")
				btn(758,660,405,"MAIN MENU","title")
			else:
				btn(758,544,416,"RESUME","game")
				btn(758,615,416,"FIELD MANUAL","help")
				btn(758,686,416,"SETTINGS","options")
				btn(758,757,416,"MAIN MENU","title")
				text(960,913,"Resume from the last checkpoint when returning from the main menu.",MONO,20,GREY,1)
		"difficulty":
			panel("New descent","SELECT DIFFICULTY")
			for i in 4:
				var y=348+i*125
				if i<3 or g.unlocked:btn(177,y,493,g.DIFF[i],"d"+str(i))
				else:text(221,y+44,"NIGHTMARE    /    LOCKED",HEAD,33,GREY)
				text(790,y+44,["Reduced damage. Follow the story.","The intended encounter balance.","Mistakes are costly. Keep moving.","Unlocked after completing a descent." if not g.unlocked else "Nearly twice the damage. No mercy."][i],MONO,24,GREY)
			if g.state.size():text(177,893,"Starting a new descent replaces your current checkpoint.",MONO,22,RED)
		"options":
			panel("Settings","SYSTEM")
			for i in LABELS.size():
				var y=314+i*75
				btn(160,y,1575,LABELS[i],"s"+str(i),true)
				var val=("ON" if g.opts[i]>.5 else "OFF") if i in [4,6,7] else str(roundi(100*g.opts[i]))+"%"
				text(1420,y+39,"<     "+val+"     >",MONO,25,ICE,1)
		"help":
			panel("Field manual","OPERATIONS")
			var commands=["WASD  /  SHIFT","LMB  /  RMB","R  /  1–4","E  /  L","V","TAB","SPACE","Q  /  F","C  /  X"]
			var details=["Move  /  Sprint","Fire  /  Focus aim. G or middle mouse fires a special round.","Reload  /  Switch. Vigil always has a spare clip.","Interact  /  Toggle flashlight","Cross the Veil. Find hidden records. Leave to limit corruption.","Open records. Read the three violet witnesses for another ending.","Riftstep in your movement direction. Briefly invulnerable.","Slow time  /  Drain a weakened demon for health at close range.","Possess a lesser demon  /  Detonate nearby enemies."]
			for i in commands.size():
				text(179,353+i*58,commands[i],MONO,23,ICE if i<6 else GOLD)
				text(545,353+i*58,details[i],MONO,22)
			text(179,897,"Gifts unlock in the Ossuary and share essence. Research and crafting spend marrow earned from kills.",MONO,21,GREY)
		"forge":
			panel("The Ossuary","RESEARCH   +   CRAFTING")
			text(1753,225,"%02d  MARROW"%g.marrow,MONO,27,GOLD,2)
			for i in 8:
				var row=Book.MODS[i]
				if btn(159,312+i*72,731,row[0].to_upper_case(),"b"+str(i),true):shopidx=i
				text(848,350+i*72,"FITTED" if i in g.mods else "%02d  M"%row[2],MONO,22,ICE if i in g.mods else GOLD,2)
			text(990,367,"0%d    /    "%(shopidx+1)+("RESEARCH" if shopidx<4 else "RITUALS"),MONO,24,RED)
			text(990,470,Book.MODS[shopidx][0],SERIF,52)
			para(990,547,Book.MODS[shopidx][1],724)
			text(990,765,"VITALITY  %d / %d      CORRUPTION  %d%%"%[g.hp,g.maxhp(),g.corrupt],MONO,20,ICE)
			text(990,831,"Select to spend marrow. Changes save immediately.",MONO,21,GREY)
		"archive":
			panel("Recovered records","WITNESSES    %d / 3"%g.secret_count)
			if g.pages.is_empty():text(177,449,"Find blue records or search the Veil for violet witnesses.",MONO,25,GREY)
			else:
				for i in g.pages.size():
					btn(175,332+72*i,640,Book.PAGES[g.pages[i]][0],"p"+str(i),true)
					if i==g.journal:box(170,337+72*i,5,45,RED)
				var page=Book.PAGES[g.pages[g.journal]]
				text(877,386,page[0],HEAD,43,GOLD)
				para(877,462,page[1],846,25)
		"choice","end":
			var final=g.mode=="end"
			draw_texture_rect(BG,Rect2(0,0,1920,1080),false)
			box(0,0,1920,1080,Color("080607ca"))
			text(154,176,"E P I L O G U E" if final else "T H E   L A S T   B E L L",MONO,23,RED)
			text(146,306,Book.ENDINGS[g.ending][0] if final else "The crown",SERIF,78)
			para(153,408,Book.ENDINGS[g.ending][1] if final else "The Devil is silent. In your hands his crown beats like a heart. Each time it contracts, you hear your own voice inside the bell.",960)
			text(153,706,"%d  SLAIN      %d / 3  WITNESSES      %d%%  CORRUPTION"%[g.kills,g.secret_count,g.corrupt],MONO,22,GOLD)
			if final:
				text(153,777,"NIGHTMARE UNLOCKED",MONO,23,RED)
				btn(153,843,420,"MAIN MENU","title")
				text(153,1015,"DREAD   /   GODOT ENGINE    •    POLY HAVEN    •    EXTRA_SUPER_SPECIAL    •    FULL CREDITS IN THE GAME FOLDER",MONO,16,GREY)
			else:
				btn(153,797,470,"BREAK THE CROWN","break")
				btn(153,875,470,"WEAR THE CROWN","wear")

func hud():
	var center=Vector2(960,540)
	if g.zone!=4:
		box(54,54,554,88,Color("06080c80"))
		box(54,54,3,88,RED)
		text(77,86,Level.NAMES[g.zone],MONO,18,GOLD)
		text(77,124,g.objective,HEAD,27)
		var goal="R" if not g.seals and g.zone!=1 else "E"
		for it in g.items:
			if it.type!=goal:continue
			var delta=(it.p-g.pos).rotated(Vector3.UP,-g.yaw)
			var a=atan2(delta.x,-delta.z)
			var x=960+clampf(a*365,-307,307)
			draw_line(Vector2(655,68),Vector2(1265,68),Color("ffffff4d"),1.5)
			draw_set_transform(Vector2(x,68),PI*.25,Vector2.ONE)
			draw_rect(Rect2(-8,-8,16,16),RED)
			draw_set_transform(Vector2.ZERO)
			text(x,103,"%d m"%delta.length(),MONO,18,WHITE,1)
	else:
		for e in g.enemies:
			if e.kind<4:continue
			text(960,78,["LUCIFER    /    THE CANTOR","LUCIFER    /    FATHER OF LIES"][g.boss_phase],SERIF,32,WHITE,1)
			box(561,99,798,10,DARK)
			box(561,99,798*e.hp/g.HP[e.kind],8,RED)
	draw_circle(center,3.,WHITE)
	for i in 4:
		var v=Vector2.RIGHT.rotated(i*PI*.5)
		var d=10+g.kick*12+(9 if g.gun_id==1 else 0)-5*g.focus
		draw_line(center+v*d,center+v*(d+9),WHITE,2,true)
		if g.hit>0:
			v=v.rotated(.7854)
			draw_line(center+v*14,center+v*25,RED if g.hit>.143 else WHITE,3,true)
	if g.active:
		var prompt="E    /    "+COMMANDS[g.active.type]
		box(791,638,338,54,DARK)
		text(960,675,prompt,HEAD,29,WHITE,1)
	if g.msg_t>0:
		text(960,202,g.msg,HEAD,30,GOLD,1)
	for e in g.enemies:
		if e.kind>=4 or (e.hp>g.HP[e.kind]*.53 and e.ally<=0):continue
		var p=e.p+Vector3.UP*2.2*e.size
		if g.cam.is_position_behind(p) or g.pos.distance_to(e.p)>10 or not g.visible_to(g.pos,e.p):continue
		var screen=g.cam.unproject_position(p)
		if e.ally>0:text(screen.x,screen.y,"BOUND",MONO,18,ICE,1)
		elif g.depth>0:text(screen.x,screen.y,"F   REAVE",MONO,18,GOLD,1)
	box(58,910,345,111,Color("06080cad"))
	text(79,979,"%03d"%ceili(g.hp),HEAD,63)
	text(192,952,"VITALITY",MONO,19,GREY)
	text(192,982,"%02d  MARROW"%g.marrow,MONO,18,GOLD)
	box(81,999,301,6,Color("633634"))
	box(81,999,301*g.hp/g.maxhp(),6,RED)
	text(60,893,"ESSENCE    %03d"%g.energy,MONO,18,ICE)
	box(61,901,342*g.energy*.01,3,ICE)
	text(1851,873,"G    /    "+["HAMMER","SLUG","CHAIN","SIPHON"][g.gun_id],MONO,18,GOLD,2)
	text(1851,912,Book.GUNS[g.gun_id],MONO,21,GREY,2)
	text(1735,992,"%02d"%g.mags[g.gun_id],HEAD,83,WHITE,2)
	text(1852,990,"/  %03d"%g.ammo[g.gun_id],MONO,29,GREY,2)
	for j in g.MAG[g.gun_id]:
		var s=273./g.MAG[g.gun_id]
		box(1578+j*s,1006,s-3,9,WHITE if j<g.mags[g.gun_id] else Color("ffffff54"))
	if g.reload>0:
		box(881,592,158,4,DARK)
		box(881,592,158*(1.-g.reload/g.RELOAD[g.gun_id]),4,WHITE)
	if g.veil or g.corrupt>0:
		text(1856,82,("VEIL    /    " if g.veil else "")+"CORRUPTION   %02d%%"%ceili(g.corrupt),MONO,20,RED if g.corrupt>=70 else ICE,2)
	if g.witness_boss:
		for e in g.enemies:
			if e.has("elite"):
				text(960,140,"THE CONFESSOR",SERIF,27,WHITE,1)
				box(731,155,458*e.hp/610.,5,RED)
	if g.reflex>0:text(960,748,"REFLEX    %.1f"%g.reflex,MONO,22,ICE,1)
	if g.age<19:
		var tip=Book.TIPS[g.depth]
		if g.stage==0 and g.age<7:tip="WASD   Move     •     Shift   Sprint     •     E   Interact     •     L   Flashlight"
		text(960,998,tip,HEAD,26,WHITE,1)
	elif g.depth>0:
		text(960,996,["","Q   REFLEX       F   REAVE","Q   REFLEX       F   REAVE       C   POSSESS","Q   REFLEX       F   REAVE       C   POSSESS       X   JUDGEMENT"][g.depth],MONO,18,ICE,1)
	if g.opts[7]>.5:text(1858,130,str(Engine.get_frames_per_second())+" FPS",MONO,19,WHITE,2)

func _draw():
	if not g:return
	buttons.clear()
	if last!=g.mode:
		selected=1 if g.mode in ["options","difficulty","archive","forge"] else 0
		hot=-1
		last=g.mode
	if g.mode in ["game","cut"]:
		if g.mode=="game":hud()
		else:
			box(0,0,1920,118,Color.BLACK)
			box(0,962,1920,118,Color.BLACK)
			text(1803,1026,"SPACE   /   SKIP",MONO,19,GREY,2)
			text(117,1026,Level.NAMES[g.zone],MONO,20,RED)
			box(0,0,1920,1080,Color(0,0,0,.68*maxf(0.,1.-g.take)))
		if g.voice.playing and g.dialogue in Book.VO:
			var v=Book.VO[g.dialogue]
			box(334,795,1252,93,Color("080b0bd6"))
			text(960,826,v[0],MONO,19,GOLD,1)
			text(960,868,v[1],HEAD,32,WHITE,1)
	else:menu()
