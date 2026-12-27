extends Node3D
const Kit=preload("res://kit.gd")
const Level=preload("res://world.gd")
const Book=preload("res://journal.gd")
const Hud=preload("res://hud.gd")
const SAVE="user://eleven.cfg"
const MAG=[12,6,36,5]
const RATE=[.24,.76,.092,1.06]
const RELOAD=[1.07,1.58,1.22,1.64]
const DAMAGE=[33,17,20,162]
const HP=[91,136,98,325,920,1280]
const SCALE=[1.,1.08,1.25,1.46,1.94,2.35]
const SPEED=[3.35,2.5,4.8,2.1,2.42,3.15]
const DIFF=["PILGRIM","PENITENT","MARTYR","NIGHTMARE"]
const ROUTE=[0,1,2,1,3,1,4]
var k=Kit.new()
var ui
var cam=Camera3D.new()
var world
var env=Environment.new()
var lens=ShaderMaterial.new()
var torch=SpotLight3D.new()
var gun
var flash
var mode="title"
var previous=""
var stage=0
var zone=0
var depth=0
var difficulty=1
var cfg=ConfigFile.new()
var opts=[1.,.82,.68,1.,1.,1.,1.,0.]
var unlocked=false
var state={}
var hp=100.
var energy=100.
var corrupt=0.
var marrow=0
var pages=[]
var mods=[]
var kills=0
var gun_id=0
var mags=MAG.duplicate()
var ammo=[72,24,132,15]
var seals=false
var boss_dead=false
var boss_phase=0
var secret_count=0
var ending=0
var pos=Vector3.ZERO
var spawn=Vector3.ZERO
var velocity=Vector3.ZERO
var yaw=0.
var pitch=0.
var sway=Vector2.ZERO
var time=0.
var age=0.
var step=0.
var stride=0.
var shoot_cd=0.
var reload=0.
var kick=0.
var swap=0.
var focus=0.
var hit=0.
var hurt=0.
var pulse=0.
var tremor=0.
var dash=0.
var dash_dir=Vector3.ZERO
var reflex=0.
var veil=false
var veil_fx=0.
var stalk=0.
var combat=0.
var safe=0.
var walls=[]
var enemies=[]
var spawns=[]
var shots=[]
var debris=[]
var items=[]
var flickers=[]
var fence
var bars
var echoes
var active
var objective=""
var msg=""
var msg_t=0.
var dialogue=""
var voice
var music=[]
var soundbank={}
var cut=[]
var take=0.
var journal=0
var test=false
var pathgrid
var seen={}
var particles
var splats=[]
var warnings=[]
var blackout=0.
var phantom
var hazard_timer=0.
var witness_boss=false
var quiet_timer=0.
var muzzle_smoke
var fire_lock=false

func _ready():
	test=OS.has_feature("editor") and "--tour" in OS.get_cmdline_user_args()
	get_tree().auto_accept_quit=false
	cfg.load(SAVE)
	opts=cfg.get_value("settings","values",opts)
	unlocked=cfg.get_value("settings","nightmare",false)
	state=cfg.get_value("campaign","checkpoint",{})
	AudioServer.add_bus()
	AudioServer.set_bus_name(1,"Nave")
	var verb=AudioEffectReverb.new()
	verb.room_size=.82
	verb.damping=.52
	verb.wet=.19
	AudioServer.add_bus_effect(1,verb)
	AudioServer.add_bus_effect(0,AudioEffectHardLimiter.new())
	add_child(cam)
	cam.near=.025
	cam.far=112
	cam.environment=env
	cam.current=true
	cam.add_child(torch)
	torch.position=Vector3(.12,-.06,0)
	torch.spot_angle=36
	torch.spot_angle_attenuation=2.1
	torch.spot_range=23
	torch.light_energy=2.7
	torch.light_color=Color("ffeed9")
	torch.light_volumetric_fog_energy=.13
	torch.shadow_enabled=true
	flash=k.light(cam,Vector3(.2,-.066,-.68),"ff9e48",0,5)
	env.background_mode=Environment.BG_COLOR
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("bccbe5")
	env.ambient_light_energy=.146
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=.96
	env.glow_enabled=true
	env.glow_intensity=.58
	env.glow_bloom=.08
	env.ssao_radius=1.35
	env.ssao_intensity=3
	env.volumetric_fog_length=42
	env.volumetric_fog_detail_spread=2
	env.volumetric_fog_albedo=Color("ccd5df")
	env.volumetric_fog_ambient_inject=.32
	env.fog_enabled=true
	env.fog_density=.011
	env.fog_light_energy=.49
	env.adjustment_enabled=true
	env.adjustment_contrast=1.09
	var layer=CanvasLayer.new()
	add_child(layer)
	lens.shader=preload("res://lens.gdshader")
	var post=ColorRect.new()
	post.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	post.material=lens
	post.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(post)
	ui=Hud.new()
	ui.g=self
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for file in ["vespers.ogg","wrath.ogg","ambient.mp3"]:
		var a=AudioStreamPlayer.new()
		add_child(a)
		a.stream=load("res://audio/"+file)
		a.stream.loop=true
		a.volume_db=-65
		a.play()
		music.append(a)
	voice=AudioStreamPlayer.new()
	add_child(voice)
	apply_settings()
	if test:tour()

func _exit_tree():
	k.release()

func shutdown():
	if mode=="exit":return
	mode="exit"
	set_process(false)
	set_process_input(false)
	for player in find_children("*","AudioStreamPlayer",true,false)+find_children("*","AudioStreamPlayer3D",true,false):player.stop()
	await get_tree().create_timer(.17).timeout
	get_tree().quit()

func apply_settings():
	env.volumetric_fog_enabled=opts[4]>.5
	env.ssao_enabled=opts[4]>.5
	get_viewport().scaling_3d_scale=opts[5]
	lens.set_shader_parameter("fx",opts[3])
	AudioServer.set_bus_volume_db(0,linear_to_db(opts[1]))
	voice.volume_db=2.
	if not test:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if opts[6]>.5 else DisplayServer.WINDOW_MODE_WINDOWED)
	cfg.set_value("settings","values",opts)
	if not test:cfg.save(SAVE)

func play(s,db=0.,at=null,speed=1.):
	if not soundbank.has(s):
		soundbank[s]=load("res://audio/"+s+(".ogg" if s.begins_with("vale") or s.begins_with("lucifer") else ".wav"))
	var a
	if s in Book.VO:
		voice.stream=soundbank[s]
		voice.play()
		dialogue=s
		return
	if at==null:
		a=AudioStreamPlayer.new()
		add_child(a)
	else:
		a=AudioStreamPlayer3D.new()
		world.add_child(a)
		a.position=at
		a.bus="Nave"
		a.unit_size=5
		a.max_distance=40
	a.stream=soundbank[s]
	a.volume_db=db
	a.pitch_scale=speed
	a.finished.connect(a.queue_free)
	a.play()

func say(text,seconds=3.):
	msg=text
	msg_t=seconds

func switch(m):
	mode=m
	fire_lock=Input.is_mouse_button_pressed(1)
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if m in ["game","cut"] else Input.MOUSE_MODE_VISIBLE
	ui.hover=-1
	if m=="title":
		voice.stop()
		combat=0
		if is_instance_valid(world):
			world.queue_free()
			world=null
		if is_instance_valid(gun): gun.queue_free()

func save_game():
	state={"stage":stage,"difficulty":difficulty,"marrow":marrow,"corrupt":corrupt,"mods":mods.duplicate(),"pages":pages.duplicate(),"hp":hp,"kills":kills}
	cfg.set_value("campaign","checkpoint",state)
	if not test:cfg.save(SAVE)

func restore():
	for key in state:
		var v=state[key]
		set(key,v.duplicate() if v is Array else v)
	load_stage(false)

func start_new(d):
	stage=0
	difficulty=d
	pages=[]
	mods=[]
	marrow=0
	kills=0
	corrupt=0
	hp=100
	save_game()
	load_stage()

func maxhp():
	return 140 if 2 in mods else 100

func load_stage(story=true):
	voice.stop()
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
	world=k.node(self)
	for a in [enemies,walls,spawns,items,shots,flickers,debris,splats,warnings]:a.clear()
	seen.clear()
	blackout=0.
	phantom=null
	witness_boss=false
	hazard_timer=4.2
	quiet_timer=6.8
	zone=ROUTE[stage]
	depth=int((stage+1)/2)
	bars=null
	fence=null
	active=null
	seals=false
	veil=false
	boss_phase=0
	boss_dead=false
	secret_count=0
	for p in pages:
		if p>=4:secret_count+=1
	velocity=Vector3.ZERO
	age=0
	energy=100
	hp=clampf(hp,75,maxhp())
	yaw=0
	pitch=0
	combat=0
	safe=1
	sway=Vector2.ZERO
	for key in ["veil_fx","reflex","dash","shoot_cd","kick","hurt","hit","swap","focus","reload","stalk","tremor","msg_t"]:set(key,0.)
	mags=MAG.duplicate()
	ammo=[84,32,180,18]
	env.background_color=Color(["162536","2a1a18","421708","20132e","9b210e"][zone])
	env.fog_light_color=Color(["476b7b","734035","974025","584059","b32d12"][zone])
	env.volumetric_fog_density=[.026,.033,.033,.038,.029][zone]
	Level.new().build(self)
	make_paths()
	make_dust()
	equip(depth)
	if zone==4: summon(spawns[0][0],4)
	var lines=[["vale0","vale1"],["lucifer0"],["vale3"],["lucifer1"],["lucifer2","vale4"],["lucifer3"],[]][stage]
	if story and not lines.is_empty():
		begin_cut(lines)
	else:resume_stage()
	update_cam(.016)

func make_dust():
	muzzle_smoke=GPUParticles3D.new()
	world.add_child(muzzle_smoke)
	muzzle_smoke.amount=12
	muzzle_smoke.one_shot=true
	muzzle_smoke.lifetime=.46
	muzzle_smoke.explosiveness=.86
	muzzle_smoke.emitting=false
	var mist=ParticleProcessMaterial.new()
	mist.direction=Vector3.UP
	mist.spread=46
	mist.initial_velocity_min=.19
	mist.initial_velocity_max=.65
	mist.gravity=Vector3(.06,.34,0)
	var ramp=GradientTexture1D.new()
	ramp.gradient=Gradient.new()
	ramp.gradient.colors=PackedColorArray([Color(.33,.32,.31,.12),Color(.46,.44,.43,0)])
	mist.color_ramp=ramp
	muzzle_smoke.process_material=mist
	var puff=SphereMesh.new()
	puff.radius=.073
	puff.height=.135
	puff.rings=4
	puff.radial_segments=7
	var mistmat=StandardMaterial3D.new()
	mistmat.vertex_color_use_as_albedo=true
	mistmat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	puff.material=mistmat
	muzzle_smoke.draw_pass_1=puff
	particles=GPUParticles3D.new()
	world.add_child(particles)
	particles.amount=780
	particles.lifetime=6
	particles.preprocess=2
	particles.visibility_aabb=AABB(Vector3(-15,-10,-15),Vector3(30,20,30))
	var mat=ParticleProcessMaterial.new()
	mat.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents=Vector3(11,5,11)
	mat.gravity=Vector3(.08,.09 if zone else -.09,0)
	mat.scale_min=.25
	mat.scale_max=1.5
	particles.process_material=mat
	var mesh=BoxMesh.new()
	mesh.size=Vector3(.013,.024,.012)
	mesh.material=k.mats.fire if zone else k.mats.bone
	particles.draw_pass_1=mesh

func begin_cut(lines):
	cut=lines.duplicate()
	take=0
	switch("cut")
	play(cut[0])

func resume_stage():
	switch("game")
	say("  •  ".join([Level.NAMES[zone],"CHECKPOINT"]),3.7)
	if zone==1:say(["","VESPER   /   REAVE + REFLEX","ARC   /   POSSESSION","THE MAW   /   JUDGEMENT"][depth]+"    UNLOCKED",5)
	if zone==4:play("bell",-6)

func equip(id):
	if is_instance_valid(gun):gun.queue_free()
	gun_id=id
	gun=k.weapon(cam,id)
	gun.scale=Vector3.ONE*.43
	swap=.34
	reload=0
	play("click",-13,null,.65)

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="game" and not test:switch("pause")

func _input(e):
	if not is_instance_valid(ui):return
	if e is InputEventMouseButton and not e.pressed and e.button_index==1:fire_lock=false
	if mode=="cut":
		if e is InputEventKey and e.pressed and e.keycode in [KEY_SPACE,KEY_ESCAPE,KEY_ENTER]:
			voice.stop()
			if boss_dead:switch("choice")
			else:resume_stage()
		return
	if mode!="game":
		ui.handle(e)
		return
	if e is InputEventMouseMotion:
		var v=e.screen_relative*.0018*opts[0]*(1.-.38*focus)
		yaw-=v.x
		pitch=clamp(pitch-v.y,-1.38,1.38)
		sway=(sway+v).limit_length(.08)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index in [4,5] and depth>0:equip(posmod(gun_id+(1 if e.button_index==5 else -1),depth+1))
		if e.button_index==1:fire()
		if e.button_index==3:fire(true)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE:switch("pause")
			KEY_TAB:
				journal=maxi(0,pages.size()-1)
				switch("archive")
			KEY_E:use()
			KEY_R:start_reload()
			KEY_G:fire(true)
			KEY_V:cross()
			KEY_L:torch.visible=not torch.visible
			KEY_1,KEY_2,KEY_3,KEY_4:
				if e.keycode-KEY_1<=depth:equip(e.keycode-KEY_1)
			KEY_SPACE,KEY_F,KEY_C,KEY_X,KEY_Q:power(e.keycode)

func cross():
	if zone in [1,4]:
		say("The two worlds already touch here.")
		return
	if veil and fence and fence.grow(.43).has_point(pos):
		say("Move clear of the gate first.")
		return
	veil=not veil
	play("rift",-8,null,.84 if veil else 1.18)
	pulse=.84
	echoes.visible=veil
	bars.visible=not veil
	for item in items:
		if item.type=="h":item.n.visible=veil
	make_paths()

func make_paths():
	pathgrid=AStarGrid2D.new()
	pathgrid.region=Rect2i(0,0,84,96)
	pathgrid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	pathgrid.update()
	for a in barriers():
		var v=a.grow(.49)
		for x in range(ceili(v.position.x),floori(v.end.x)+1):
			for z in range(ceili(v.position.z),floori(v.end.z)+1):
				if pathgrid.is_in_bounds(x,z):pathgrid.set_point_solid(Vector2i(x,z))

func barriers():
	return walls+[fence] if fence and not veil else walls

func blocked(p,r):
	for box in barriers():
		if box.grow(r).has_point(p):return true
	return false

func slide(p,delta,r):
	var steps=maxi(1,ceili(delta.length()/.23))
	for i in steps:
		var a=p+Vector3.RIGHT*delta.x/steps
		if not blocked(a,r):p=a
		a=p+Vector3.BACK*delta.z/steps
		if not blocked(a,r):p=a
	return p

func ray(a,b):
	var pt=b
	for box in barriers():
		var hitpt=box.intersects_segment(a,pt)
		if hitpt!=null:pt=hitpt
	return pt

func visible_to(a,b):
	return ray(a,b).distance_squared_to(b)<.005

func use():
	if not active:return
	var item=active
	var id=[0,3,1,2,0][zone]
	match item.type:
		"E":
			if zone!=1 and not seals:
				say("Find the red seal first.")
				return
			if danger():
				say("Silence nearby demons to descend.")
				return
			hp=minf(hp+32,maxhp())
			stage+=1
			save_game()
			load_stage()
			return
		"p":
			hp=minf(hp+35,maxhp())
			energy=100
			for i in 4:ammo[i]+=MAG[i]*2
			marrow+=1
			say("SUPPLIES   /   Vitality · ammunition · 1 marrow")
		"T","B":
			ui.shopidx=0 if item.type=="T" else 4
			switch("forge")
			return
		"l","h":
			if item.type=="h":
				id+=4
				secret_count+=1
				marrow+=4
				corrupt=maxf(0,corrupt-12)
				play("bell",-7)
			if id not in pages:pages.append(id)
			if item.type=="h" and zone==3:
				var guard=summon(Vector3(60,0,17),3)
				guard.size=1.87
				guard.n.scale=Vector3.ONE*guard.size
				guard.hp=610.
				guard.elite=true
				witness_boss=true
				say("THE CONFESSOR    /    Witness guardian",5)
			journal=pages.find(id)
			switch("archive")
			if zone==1:save_game()
		"R":
			seals=true
			marrow+=3
			say("SEAL BROKEN    /    Cross the blue gate in the Veil",5)
			play("bell",-6)
			for s in [-1,1]:
				var a=pos+Vector3(-s*4,0,4)
				if not blocked(a,.5) and visible_to(pos,a):summon(a,0 if zone==0 else 2)
	play("click",-6)
	item.n.queue_free()
	items.erase(item)
	active=null

func buy(i):
	var price=Book.MODS[i][2]
	if i in mods or marrow<price or (i==6 and hp>=maxhp()) or (i==7 and corrupt<=0):
		play("click",-5,null,.44)
		return
	marrow-=price
	if i<6:mods.append(i)
	if i==2:hp+=40
	if i==6:hp=minf(hp+55,maxhp())
	if i==7:corrupt=maxf(0,corrupt-25)
	play("bell",-9,null,1.55)
	save_game()

func finish(crown):
	ending=1 if crown else (3 if corrupt>=70 else (2 if secret_count==3 else 0))
	unlocked=true
	cfg.set_value("settings","nightmare",true)
	cfg.set_value("campaign","ending",ending)
	if not test:cfg.save(SAVE)
	play("bell",-2,null,.71)
	switch("end")

func direction():
	var v=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	return v.normalized().rotated(Vector3.UP,yaw)

func power(key):
	var id=[KEY_SPACE,KEY_Q,KEY_F,KEY_C,KEY_X].find(key)
	if depth<[0,1,1,2,3][id]:
		say("Descend further to awaken this gift.")
		return
	var cost=[19,34,14,48,65][id]
	if energy<cost:
		say("Insufficient essence")
		return
	match key:
		KEY_SPACE:
			if dash>0:return
			dash_dir=direction()
			if dash_dir==Vector3.ZERO:dash_dir=Vector3.FORWARD.rotated(Vector3.UP,yaw)
			dash=.158
			safe=maxf(safe,.24)
		KEY_Q:
			if reflex>0:return
			reflex=4.6
		KEY_X:
			for e in enemies.duplicate():
				if e.p.distance_to(pos)<14 and visible_to(pos,e.p):damage(e,380,false)
			tremor=.49
			burst(pos+Vector3.UP,"fire",30,8.)
			play("bell",-4)
		KEY_F,KEY_C:
			var target=null
			var best=.89
			for e in enemies:
				var dotp=-cam.global_basis.z.dot(cam.position.direction_to(e.p+Vector3.UP*e.size))
				if dotp>best and visible_to(pos,e.p) and pos.distance_to(e.p)<(9 if key==KEY_F else 26):
					target=e
					best=dotp
			if not target or target.kind>=4 or target.ally>0 or target.has("elite"):
				say("Aim at a lesser demon.")
				return
			if key==KEY_F:
				if target.hp>HP[target.kind]*.53:
					say("Weaken the demon below half health.")
					return
				damage(target,500,false)
				hp=minf(hp+29,maxhp())
				corrupt=minf(corrupt+3,100)
			else:
				target.ally=10.
				corrupt=minf(corrupt+5,100)
				target.aura=k.light(target.n,Vector3.UP*1.7,"30ffb0",2.,3.)
	energy-=cost
	pulse=.8
	play("rift",-7,null,1.24 if id==0 else .81)

func start_reload():
	if reload>0 or mags[gun_id]>=MAG[gun_id]:return
	if ammo[gun_id]<=0:
		if gun_id!=0:
			say("Out of ammunition    /    1   Vigil")
			return
		ammo[0]=12
	reload=RELOAD[gun_id]
	play("reload",-6,null,1.13/reload)

func fire(alt=false):
	if reload>0 or swap>.12 or shoot_cd>0 or boss_dead:return
	if mags[gun_id]==0:
		start_reload()
		return
	var cost=[3,2,8,2][gun_id] if alt else 1
	if mags[gun_id]<cost:
		start_reload()
		return
	mags[gun_id]-=cost
	shoot_cd=RATE[gun_id]*(2.8 if alt else 1.)
	if alt:
		play("rift",-10,null,1.7)
		tremor=.19
	kick=1
	var muzzle=cam.global_transform*Vector3(.115*(1-focus),-.093,-.55)
	var tint=["fire","fire","soul","red"][gun_id]
	flash.light_color=k.mats[tint].albedo_color
	flash.light_energy=7.
	play("gun"+str(gun_id),-4,null,randf_range(.95,1.055))
	chip(cam.position+cam.global_basis*Vector3(.21,-.1,-.38),cam.global_basis*Vector3(2,1.15,.4),"gold",.024,.61)
	burst(muzzle,tint,4,1.2)
	muzzle_smoke.position=muzzle
	muzzle_smoke.restart()
	muzzle_smoke.emitting=true
	for j in (10 if gun_id==1 and not alt else 1):
		var spread=(.092 if gun_id==1 else .008)*(1.-.57*focus)
		if alt:spread=.001
		var dir=(-cam.global_basis.z+cam.global_basis.x*randfn(0,spread*.58)+cam.global_basis.y*randfn(0,spread*.58)).normalized()
		var a=cam.position
		var b=ray(a,a+dir*80)
		if b.y<0:b=a.lerp(b,a.y/(a.y-b.y))
		var who=null
		var head=false
		for e in enemies:
			var v=e.p
			var size=e.size
			for h in [false,true]:
				var ext=Vector3(.265,.254,.268) if h else Vector3(.405,.747,.395)
				var center=v+Vector3.UP*(1.63 if h else .748)*size
				if h:center+=e.n.basis.z.normalized()*.127*size
				var contact=AABB(center-ext*size,2*ext*size).intersects_segment(a,b)
				if contact!=null:
					b=contact
					who=e
					head=h
		var amt=DAMAGE[gun_id]*(1.3 if 1 in mods else 1.)
		if alt:amt*=[2.8,12.,4.,1.36][gun_id]
		if who:
			if alt and gun_id==2:
				for t in enemies.duplicate():
					if t!=who and t.p.distance_to(who.p)<10 and visible_to(t.p,who.p):
						var arc=k.node(world)
						k.line(arc,b,t.p+Vector3.UP*t.size,.057,"soul")
						k.flush()
						debris.append([arc,Vector3.ZERO,.16,false])
						damage(t,amt,false)
			if alt and gun_id==3:
				hp=minf(maxhp(),hp+18)
				corrupt=minf(100,corrupt+4)
			damage(who,amt*((3. if 0 in mods else 1.88) if head else 1.),head)
			burst(b,"blood",5,3.)
			if j==0:play("flesh",-7,b)
		else:
			burst(b-dir*.056,"fire",3,2.6)
			if j==0:play("crack",-10,b)
		if gun_id==3:
			burst(b,tint,22,6.)
			for e in enemies.duplicate():
				if e!=who and e.p.distance_to(b)<5 and visible_to(b-dir*.07,e.p+Vector3.UP):damage(e,118,false)
		if j==0 or gun_id==2:
			var tracer=k.node(world)
			k.line(tracer,muzzle,b,.058 if alt else (.009 if gun_id<2 else .041),tint)
			k.flush()
			debris.append([tracer,Vector3.ZERO,.047,false])
	pitch=minf(1.36,pitch+[.022,.062,.009,.043][gun_id]*(1.-.55*focus))
	if mags[gun_id]==0 and (ammo[gun_id]>0 or gun_id==0):start_reload()

func chip(p,v,m,r,life):
	var n=MeshInstance3D.new()
	n.mesh=k.shapes["orb" if m=="blood" else "box"]
	n.material_override=k.mats[m]
	n.cast_shadow=0
	world.add_child(n)
	n.position=p
	n.scale=Vector3(r,.63*r,r*1.7)
	debris.append([n,v,life,true])

func burst(p,m,num,speed):
	for i in num:
		chip(p,Vector3(randf_range(-1,1),randf_range(-.45,1.33),randf_range(-1,1))*speed,m,randf_range(.02,.094) if m=="blood" else randf_range(.008,.04),randf_range(.21,.54))

func debris_tick(dt):
	for i in range(debris.size()-1,-1,-1):
		var d=debris[i]
		d[2]-=dt
		if d[2]<0:
			d[0].queue_free()
			debris.remove_at(i)
			continue
		if d[3]:
			d[1].y-=dt*11.
			d[0].position+=dt*d[1]
			d[0].rotation+=Vector3(4,7,3)*dt
			if d[0].position.y<.032:
				d[0].position.y=.035
				d[1].y=absf(d[1].y)*.39

func summon(p,id):
	var n=k.demon(world,id)
	n.position=p
	n.scale=Vector3.ONE*SCALE[id]
	var e={"n":n,"kind":id,"p":p,"hp":float(HP[id]),"size":SCALE[id],"cd":1.1,"wind":0.,"ally":0.,"stun":0.,"timer":0.,"path":p,"walk":randf()*4.,"side":1 if randf()>.5 else -1,"alert":false,"target":null}
	enemies.append(e)
	if id>=4 or id==2:play("roar"+str(id%3),-2,p,.77)
	burst(p+Vector3.UP,"red",12,3.)
	return e

func damage(e,amt,head):
	if not enemies.has(e):return
	e.alert=true
	e.hp-=amt
	e.stun=.14 if e.kind<4 else .06
	hit=.245 if head else .153
	if e.hp>0:return
	enemies.erase(e)
	play("roar"+str(e.kind%3),-7,e.p,1.31)
	var a=e.p+Vector3.UP*e.size
	burst(a,"blood",22,4.)
	for j in 7:
		chip(a,Vector3(randf_range(-3,3),randf_range(1,5),randf_range(-3,3)),["hide","bone","blood"][j%3],randf_range(.08,.214),2.7)
	for name in ["Spine/Skull","Spine/Arm-1","Spine/Arm1","Leg1","Leg-1"]:
		var limb=e.n.get_node(name)
		limb.reparent(world)
		debris.append([limb,Vector3(randf_range(-2,2),randf_range(1,4),randf_range(-2,2)),1.8,true])
	e.n.queue_free()
	var stain=k.node(world,e.p+Vector3.UP*.022)
	for j in 12:
		k.part(stain,Vector3(randfn(0,.46),0,randfn(0,.49)),Vector3(.89,.015,1.28)/(1+j*.42),"blood","orb")
	k.flush()
	splats.append(stain)
	if splats.size()>28:splats.pop_front().queue_free()
	marrow+=1
	kills+=1
	if 3 in mods:hp=minf(maxhp(),hp+6)
	energy=minf(100,energy+13)
	ammo[gun_id]+=int(MAG[gun_id]*.45)
	if e.has("elite"):
		witness_boss=false
		marrow+=10
		corrupt=maxf(0,corrupt-35)
		say("CONFESSOR SILENCED   /   +10 marrow   −35 corruption",5)
	if e.kind==4:
		boss_phase=1
		tremor=.6
		summon(e.p,5)
		for v in [Vector3(24,0,19),Vector3(36,0,19)]:summon(v,1)
		say("THE ADVERSARY    /    II",4)
		play("bell",-5)
	if e.kind==5:
		boss_dead=true
		for w in warnings:w.n.queue_free()
		warnings.clear()
		combat=0
		for other in enemies:other.n.queue_free()
		enemies.clear()
		for s in shots:s.n.queue_free()
		shots.clear()
		begin_cut(["lucifer4"])

func wound(amount):
	if safe>0 or boss_dead or mode!="game":return
	hp-=amount*[.54,1.,1.39,1.91][difficulty]
	hurt=1
	safe=.37
	tremor=.21
	play("flesh",-4,null,.72)
	if hp<=0:
		hp=0
		play("pulse",-4,null,.62)
		switch("dead")

func danger():
	for e in enemies:
		if e.ally<=0 and e.p.distance_to(pos)<15 and visible_to(pos,e.p):return true
	return false

func launch(e,target):
	var a=e.p+Vector3.UP*1.33*e.size
	var dir=a.direction_to(target+Vector3.UP*1.19)
	play("rift",-6,a,.88)
	for j in range(-boss_spread(e.kind),boss_spread(e.kind)+1):
		var n=k.node(world,a)
		k.part(n,Vector3.ZERO,Vector3.ONE*.34,"fire" if e.ally<=0 else "soul","orb")
		k.ring(n,Vector3.ZERO,.26,.025,"red",9)
		k.flush()
		k.light(n,Vector3.ZERO,"ff4612",1.4,2.7)
		shots.append({"n":n,"v":dir.rotated(Vector3.UP,j*.168)*(8.6+e.kind*.72),"ally":e.ally>0,"life":4.})

func boss_spread(id):
	return 2 if id==5 else (1 if id==4 else 0)

func enemy_tick(e,dt):
	var goal=pos
	var victim=null
	var kind=e.kind
	for t in enemies:
		if t==e or (t.ally>0)==(e.ally>0):continue
		if (e.ally>0 or t.p.distance_to(e.p)<goal.distance_to(e.p)) and visible_to(e.p,t.p):
			victim=t
			goal=t.p
			break
	e.ally=maxf(0,e.ally-dt)
	if e.ally<=0 and e.has("aura"):
		e.aura.queue_free()
		e.erase("aura")
	if e.ally>0 and not victim:return
	var delta=goal-e.p
	var dist=delta.length()
	var dir=delta.normalized()
	var sight=visible_to(e.p,goal)
	if not e.alert and sight and dist<26:
		e.alert=true
		play("roar"+str(kind%3),-9,e.p)
	if not e.alert:return
	if dist<21 and sight:combat=3.8
	var ranged=kind in [1,4,5]
	var reach=1.13+.57*e.size
	e.cd-=dt
	e.stun=maxf(0,e.stun-dt)
	e.timer-=dt
	var speed=SPEED[kind]*(1.+.065*difficulty)
	if e.wind>0:
		speed=.16
		e.wind-=dt
		if e.wind<=0 and sight:
			if ranged and dist>reach:launch(e,goal)
			elif dist<reach+.43:
				if victim:damage(victim,64,false)
				else:wound(12+kind*4)
			e.cd=1.44 if kind!=5 else 1.02
	elif sight and e.cd<=0 and (dist<reach or (ranged and dist<25)):
		e.wind=.53 if kind!=5 else .34
		play("roar"+str(kind%3),-12,e.p,1.3)
		speed=0
	elif not sight:
		if e.timer<=0:
			e.timer=.33
			var a=Vector2i(roundi(e.p.x),roundi(e.p.z))
			var b=Vector2i(roundi(goal.x),roundi(goal.z))
			var route=pathgrid.get_id_path(a,b,true)
			if route.size()>1:
				var v=route[mini(2,route.size()-1)]
				e.path=Vector3(v.x,0,v.y)
		dir=e.p.direction_to(e.path)
	else:
		if ranged and dist<14:
			dir=dir.rotated(Vector3.UP,e.side*(2.25 if dist<7 else 1.34))
		elif dist<reach*.84:speed=0
		elif dist>5 and kind in [0,2]:dir=dir.rotated(Vector3.UP,.43*e.side)
		if kind==2 and dist>4 and -cam.global_basis.z.dot(-dir)>.82 and not veil:
			speed=0
	if e.stun>0:speed*=.14
	for t in enemies:
		if t!=e and e.p.distance_squared_to(t.p)<.91:dir+=t.p.direction_to(e.p)*1.55
	if dist<.89:dir=-delta.normalized()
	e.p=slide(e.p,dir.normalized()*speed*dt,.38)
	e.n.position=e.p
	e.n.rotation.y=lerp_angle(e.n.rotation.y,atan2(delta.x,delta.z),minf(1,dt*10))
	e.walk+=dt*(2+speed*2.54)
	var body=e.n.get_node("Spine")
	body.position.y=1.19+.036*sin(e.walk*2)
	body.rotation.x=.14-e.stun*2.-e.wind*.42
	body.rotation.z=.064*sin(e.walk)
	var gait=sin(e.walk)*minf(speed*.18,.52)
	for s in [-1,1]:
		e.n.get_node("Leg"+str(s)).rotation.x=s*gait
		body.get_node("Arm"+str(s)).rotation.x=-.26-s*gait-e.wind*3.7-(.79 if kind>=4 else 0.)
	if kind==1:
		e.n.position.y=.34+.16*sin(time*2.7)
		body.rotation.x=-.14
		for s in [-1,1]:e.n.get_node("Leg"+str(s)).rotation.x=.34
	if kind==2:
		body.rotation.z+=.25
		body.get_node("Skull").rotation.z=-.54
	if kind==3:body.rotation.x+=.26
	if e.wind>0 and randf()<dt*24:chip(e.p+Vector3.UP*1.5*e.size,Vector3(randf(),1,randf()),"fire",.065,.25)

func battle(dt):
	for s in spawns.duplicate():
		if s[1]==4:continue
		if pos.distance_to(s[0])<19 and (visible_to(pos,s[0]) or pos.distance_to(s[0])<9):
			spawns.erase(s)
			var e=summon(s[0],s[1])
			e.alert=true
	for e in enemies.duplicate():
		if mode!="game":return
		if enemies.has(e):enemy_tick(e,dt)
	for s in shots.duplicate():
		var a=s.n.position
		var b=a+s.v*dt
		s.life-=dt
		s.n.position=b
		s.n.rotation.y+=dt*7
		if not s.ally and b.distance_to(pos+Vector3.UP*1.19)<.81:
			wound(17+boss_phase*4)
			s.life=0
		elif s.ally:
			for e in enemies:
				if e.ally<=0 and b.distance_to(e.p+Vector3.UP*e.size)<e.size:
					damage(e,110,false)
					s.life=0
					break
		if s.life<=0 or b.y<0 or not visible_to(a,b):
			burst(a,"fire",7,3.)
			shots.erase(s)
			s.n.queue_free()

func update_cam(dt):
	sway=sway.lerp(Vector2.ZERO,minf(1.,dt*12.))
	var shake=opts[3]*(tremor*.035+kick*.004)
	cam.position=pos+Vector3(0,1.59+.046*sin(stride*2)*step,0)
	cam.rotation=Vector3(pitch+randf_range(-shake,shake),yaw+randf_range(-shake,shake),.008*step*sin(stride)+sway.x*.16)
	cam.fov=73.-focus*18.+dash*65.-minf(reflex,1.)*4
	var bend=sin(reload/RELOAD[gun_id]*PI)
	var aim=Vector3(.215,-.181,-.391).lerp(Vector3(.0,-.086,-.349),focus)
	if gun_id==0:aim.z-=.044
	var bob=Vector3(.024*cos(stride),.017*sin(2*stride),.012*sin(stride))*step
	gun.position=aim+bob+Vector3(-sway.x*.48,-sway.y*.39+.006*sin(3*time)-.15*bend-swap, .063*kick)
	gun.position*=.43
	gun.rotation=Vector3(kick*.165+.26*bend+sway.y,.115*(1-focus)+sway.x-.36*bend,-.065*(1-focus)+.95*bend-swap)
	gun.visible=mode=="game"
	flash.light_energy=move_toward(flash.light_energy,0,dt*91)
	particles.position=pos+Vector3.UP*2
	lens.set_shader_parameter("motion",sway*.059)
	lens.set_shader_parameter("veil",veil_fx)
	lens.set_shader_parameter("hurt",hurt)
	lens.set_shader_parameter("rush",maxf(dash*6,minf(1.,reflex)*.38))
	lens.set_shader_parameter("pulse",pulse)
	lens.set_shader_parameter("low",1-clampf(hp/35.,0,1))

func guide():
	active=null
	var best=2.65
	for it in items:
		if not it.n.visible:continue
		var d=pos.distance_to(it.p)
		if d<best and visible_to(pos,it.p):
			active=it
			best=d
	if zone==1:
		objective="Visit the benches or descend through the rift"
	elif zone==4:
		objective="End the ringing"
	elif not seals:objective="Recover the red seal"
	elif not veil and pos.z>fence.position.z:objective="V   Enter the Veil to cross the blue gate"
	else:objective="Reach the rift and descend"
	if zone in [0,2,3]:
		if pos.z<fence.position.z-1.1 and not seen.has("cross"):
			seen.cross=true
			say("V    Leave the Veil to stop corruption",4.)
		if zone==0 and age>7.8 and not seen.has("intro"):
			seen.intro=true
			play("vale2")
	if age>2 and zone==1 and not seen.has("priest"):
		seen.priest=true
		say(["","SACRISTAN    /    You still have his hands. Try the benches.","SACRISTAN    /    I forget which one of you I buried.","SACRISTAN    /    Three witnesses can give you a way out."][depth],6)

func _process(delta):
	var dt=minf(delta,.06)
	time+=delta
	ui.queue_redraw()
	var speaking=voice.playing
	var track=0 if mode=="title" or zone==1 else 2
	for i in music.size():
		var loud=0.
		if (i==1 and combat>0 and mode=="game") or (i==track and (combat<=0 or mode!="game")):
			loud=opts[2]*(.14 if speaking else (.37 if i==1 else .62))
		music[i].volume_db=linear_to_db(maxf(.0001,move_toward(db_to_linear(music[i].volume_db),loud,delta*(1.4 if speaking else .48))))
	if mode=="cut":
		take+=delta
		if boss_dead:
			cam.position=Vector3(30,1.36+take*.16,32-take*.67)
		else:
			cam.position=pos+Vector3(.65*sin(take*.28),1.04+take*.061,-take*.27)
		cam.rotation=Vector3(.092-.016*take,.065*sin(take*.34),.02*cos(take*.27))
		if boss_dead:cam.rotation.x=.29
		gun.visible=false
		if take>=8.05:
			cut.pop_front()
			if cut.is_empty():
				if boss_dead:switch("choice")
				else:resume_stage()
			else:
				play(cut[0])
				take=0
		return
	if mode!="game":return
	age+=dt
	for key in ["safe","reload","shoot_cd","hit","dash","combat","msg_t","swap","reflex"]:
		var old=get(key)
		set(key,maxf(0,old-dt))
		if key=="reload" and old>0 and reload==0:
			var count=mini(ammo[gun_id],MAG[gun_id]-mags[gun_id])
			mags[gun_id]+=count
			ammo[gun_id]-=count
	kick=move_toward(kick,0,dt*6)
	hurt=move_toward(hurt,0,dt*2.1)
	pulse=move_toward(pulse,0,dt*3)
	tremor=move_toward(tremor,0,dt*1.5)
	focus=move_toward(focus,1 if Input.is_mouse_button_pressed(2) and reload==0 else 0,dt*6)
	veil_fx=move_toward(veil_fx,1. if veil else 0.,dt*3.4)
	energy=minf(100,energy+dt*(10 if 4 in mods else 5))
	if veil:
		corrupt=minf(100,corrupt+dt*(.78 if 5 in mods else 1.56))
		stalk+=dt
		if stalk>9:
			stalk=0
			var a=pos+Vector3.BACK.rotated(Vector3.UP,yaw)*4
			if not blocked(a,.5) and visible_to(pos,a):
				summon(a,2)
				say("Something has crossed with you.")
			else:wound(11)
	else:stalk=maxf(0,stalk-dt)
	var d=direction()
	var speed=3.5 if focus>.2 else (8.45 if Input.is_key_pressed(KEY_SHIFT) else 5.7)
	velocity=velocity.move_toward(d*speed,dt*47)
	var before=pos
	pos=slide(pos,(dash_dir*30 if dash>0 else velocity)*dt,.34)
	if fence and absf(pos.x-fence.get_center().x)<3.15 and not seals and pos.z<fence.end.z+.52 and before.z>=fence.end.z+.52:
		pos=before
		say("Break the red seal before crossing.",1.5)
	step=move_toward(step,minf(1,velocity.length()*.2),dt*6)
	var old=stride
	stride+=pos.distance_to(before)*1.41
	if int(stride/PI)!=int(old/PI):play("step",-14,null,randf_range(.81,1.02))
	if hp<31 and int(age)!=int(age-dt):play("pulse",-10)
	for l in flickers:l.light_energy=3.2 if sin(time*19+l.position.x)*cos(time*8)>.0 or sin(time*2)>.0 else .52
	update_cam(dt)
	if Input.is_mouse_button_pressed(1) and not fire_lock:fire()
	var scaled=dt*(.26 if reflex>0 else 1.)
	debris_tick(scaled)
	if zone!=1 and mode=="game":battle(scaled)
	if mode=="game":omens(scaled)
	guide()

# Editor-only automated walkthrough. No save writes during QA.
func tour():
	var render=DisplayServer.get_name()!="headless"
	print("TOUR START")
	await get_tree().process_frame
	if render:await capture("title")
	start_new(1)
	for j in ROUTE.size():
		if j:
			stage=j
			save_game()
			load_stage(false)
		switch("game")
		voice.stop()
		age=4.
		guide()
		print("ZONE ",zone," @ ",pos,"  solids ",walls.size())
		for i in items:
			var a=Vector2i(pos.x,pos.z)
			var b=Vector2i(i.p.x,roundi(i.p.z))
			if i.type in ["p","E","h"] and zone in [0,2,3]:cross()
			if pathgrid.get_id_path(a,b).is_empty():push_error("No route to "+i.type+" at "+str(i.p))
			if veil:cross()
		if zone==1 and j>1:continue
		if render:
			if zone==2:pos=Vector3(36,0,60)
			if zone==3:pos=Vector3(24,0,36)
			if zone==4:pos=Vector3(30,0,37)
			update_cam(.01)
			await capture("zone"+str(zone))
		if zone==1:
			marrow+=4
			buy(0)
		if zone==0:
			pos=Vector3(30,0,55)
			var target=summon(Vector3(30,0,49),0)
			swap=0
			update_cam(.01)
			if render:await capture("close")
			target.p=Vector3(30,0,49)
			cam.rotation=Vector3.ZERO
			fire()
			if target.hp==HP[0]:push_error("Training shot missed")
			damage(target,500,true)
			start_reload()
			cross()
			if render:await capture("veil")
			cross()
		if zone==4:
			damage(enemies[0],2000,false)
			damage(enemies[0],2000,false)
			assert(boss_dead)
			finish(false)
			assert(unlocked)
		await get_tree().process_frame
	for player in find_children("*","AudioStreamPlayer",true,false)+find_children("*","AudioStreamPlayer3D",true,false):player.stop()
	await get_tree().create_timer(.35).timeout
	print("TOUR COMPLETE")
	get_tree().quit()

func capture(file):
	for i in 3:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/workspace/scratch/"+file+".png")

# Omen timing uses world time so Reflex opens a wider dodge window.
func omens(dt):
	quiet_timer-=dt
	if quiet_timer<=0:
		quiet_timer=randf_range(11,18)
		if combat<=0 and zone!=1:
			var source=pos+Vector3(randf_range(-6,6),1,3)
			play("roar1",-23,source,.44)
			play("step",-8,source,.76)
	if zone==0 and not seen.has("blackout") and pos.z<65:
		seen.blackout=true
		blackout=2.6
		play("bell",-4,null,.55)
		phantom=k.demon(world,2)
		phantom.position=Vector3(30,0,53)
		phantom.scale=Vector3(.84,1.53,.84)
		for lamp in world.get_child(0).get_children():
			if lamp is OmniLight3D:lamp.visible=false
	if blackout>0:
		blackout-=dt
		torch.light_energy=1. if sin(blackout*23)>.05 else .057
		if blackout<.85 and phantom:
			phantom.queue_free()
			phantom=null
			play("rift",-6,null,.58)
		if blackout<=0:
			torch.light_energy=2.7
			for lamp in world.get_child(0).get_children():
				if lamp is OmniLight3D:lamp.visible=true
	if zone==1 and not seen.has("confession") and pos.distance_to(Vector3(30,0,17))<3.:
		seen.confession=true
		say(["","ROWAN    /    How long have you been keeping my bed warm?","ROWAN    /    I remember the rain. I remember both of us.","ROWAN    /    No more borrowed breath."][depth],4.)
		play("pulse",-3)
	if zone==3 and not seen.has("stalk") and pos.z<62:
		seen.stalk=true
		say("VALE    /    Keep the pale ones in sight. They move when you turn away.",6.)
	if zone==4 or (zone==2 and seals):
		hazard_timer-=dt
		if hazard_timer<0:
			hazard_timer=3.4 if boss_phase==1 else 5.7
			play("bell",-7,null,1.32)
			for offset in ([Vector3.ZERO,Vector3.LEFT*5,Vector3.RIGHT*5] if boss_phase==1 else [Vector3.ZERO]):
				var a=pos+offset+Vector3.UP*.062
				var n=k.node(world,a)
				k.ring(n,Vector3.ZERO,2.85,.057,"red",40,true)
				k.ring(n,Vector3.ZERO,2.71,.033,"fire",3,true)
				k.ring(n,Vector3.ZERO,2.71,.033,"red",5,true)
				k.light(n,Vector3.UP*.7,"ff3614",2.,4.)
				k.flush()
				warnings.append({"n":n,"left":1.63})
			if not seen.has("warning"):
				seen.warning=true
				say("SPACE    Riftstep out of burning circles",2.)
	for w in warnings.duplicate():
		w.left-=dt
		w.n.rotation.y+=dt*(3.-w.left)
		if w.left<0:
			var a=w.n.position
			if a.distance_to(pos)<2.9:wound(32)
			burst(a,"fire",28,6.)
			play("gun3",-7,a,.71)
			for j in 15:
				var p=Vector3(randf_range(-1.84,1.84),0,randf_range(-1.84,1.84))
				k.line(w.n,p,p+Vector3.UP*randf_range(1,5),.29,"fire","spike")
			k.flush()
			debris.append([w.n,Vector3.ZERO,.18,false])
			warnings.erase(w)
