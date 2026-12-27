extends RefCounted

var mats={}
var shapes={}
var batches={}
var rigs={}

func _init():
	for name in ["concrete_panels","dirty_tiles","church_bricks_02","cobblestone_floor_01","rusty_metal_02","dark_rock","metal_plate"]:
		var m=StandardMaterial3D.new()
		var path="res://art/"+name+"_"
		m.albedo_texture=load(path+"diff_1k.jpg")
		m.normal_enabled=true
		m.normal_texture=load(path+"nor_gl_1k.jpg")
		m.roughness_texture=load(path+"rough_1k.jpg")
		m.roughness=.49 if name in ["dirty_tiles","cobblestone_floor_01"] else .79
		m.metallic=.57 if "metal" in name else .07
		m.uv1_triplanar=true
		m.uv1_world_triplanar=true
		m.uv1_scale=Vector3.ONE*(.46 if "metal" in name else .26)
		m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mats[name]=m
	for a in [["steel","50545b",.78],["iron","24232a",.72],["bone","c5ad8e",.12],["gold","ba7941",.74],["black","121015",.15],["hide","452027",.04],["blood","650806",.1],["wax","edc695",0],["red","ff2109",0,5],["fire","ff8e36",0,6],["ice","6ddfff",0,4],["soul","33ffc6",0,3],["lamp","fff3dd",0,7],["violet","aa64ff",0,4]]:
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(a[1])
		m.metallic=a[2]
		m.roughness=.26 if a[0] in ["hide","blood","gold"] else .42
		if a.size()>3:
			m.emission_enabled=true
			m.emission=m.albedo_color
			m.emission_energy_multiplier=a[3]
		elif a[0]!="black":
			m.uv1_triplanar=true
			m.uv1_scale=Vector3.ONE*1.5
			m.normal_enabled=true
			m.normal_scale=.32
			m.normal_texture=mats.dark_rock.normal_texture if a[2]<.5 else mats.rusty_metal_02.normal_texture
			m.roughness_texture=mats.rusty_metal_02.roughness_texture
		mats[a[0]]=m
	var b=BoxMesh.new()
	var o=SphereMesh.new()
	o.radial_segments=16
	o.rings=9
	shapes={"box":b,"orb":o,"skull":load("res://art/skull.obj"),"torso":load("res://art/torso.obj")}
	for i in 3:
		var c=CylinderMesh.new()
		c.radial_segments=14
		c.rings=1
		c.height=1
		c.top_radius=[.5,.012,.31][i]
		shapes[["rod","spike","limb"][i]]=c

func node(parent,p=Vector3.ZERO):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=p
	return n

func part(n,p,size,m,shape="box",rot=Vector3.ZERO):
	var key=m+" "+shape
	if not batches.has(n): batches[n]={}
	if not batches[n].has(key): batches[n][key]=[]
	var basis=rot if rot is Basis else Basis.from_euler(rot)
	batches[n][key].append(Transform3D(basis.scaled_local(size),p))

func flush():
	for n in batches:
		for key in batches[n]:
			var k=key.split(" ")
			var parts=batches[n][key]
			var ins
			if parts.size()==1:
				ins=MeshInstance3D.new()
				ins.mesh=shapes[k[1]]
				ins.transform=parts[0]
			else:
				ins=MultiMeshInstance3D.new()
				var mm=MultiMesh.new()
				mm.transform_format=MultiMesh.TRANSFORM_3D
				mm.mesh=shapes[k[1]]
				mm.instance_count=parts.size()
				for i in parts.size(): mm.set_instance_transform(i,parts[i])
				ins.multimesh=mm
			n.add_child(ins)
			ins.material_override=mats[k[0]]
			if mats[k[0]].emission_enabled: ins.cast_shadow=0
	batches.clear()

func line(n,a,b,d,m,shape="rod"):
	var v=b-a
	if v.length()<.0001:return
	part(n,(a+b)*.5,Vector3(d,v.length(),d),m,shape,Basis(Quaternion(Vector3.UP,v.normalized())))

func ring(n,p,r,d,m,count=40,flat=false):
	var a=p+Vector3.RIGHT*r
	for i in range(1,count+1):
		var t=TAU*i/count
		var b=p+Vector3(cos(t),0 if flat else sin(t),sin(t) if flat else 0)*r
		line(n,a,b,d,m)
		a=b

func light(n,p,color,power,r,shadow=false):
	var l=OmniLight3D.new()
	n.add_child(l)
	l.position=p
	l.omni_range=r
	l.light_color=Color(color)
	l.light_energy=power
	l.shadow_enabled=shadow
	l.light_volumetric_fog_energy=.63
	l.distance_fade_enabled=true
	l.distance_fade_begin=26
	l.distance_fade_shadow=16
	l.distance_fade_length=10
	return l

func horn(n,p,v,curve,d,m):
	var a=p
	for i in range(1,10):
		var t=i/9.0
		var b=p+t*v+t*t*curve
		line(n,a,b,d*pow(1.1-t,.7),m,"limb" if i<9 else "spike")
		a=b

# The local forward axis of an enemy is +Z. Limbs pivot at hips and shoulders.
func demon(parent,kind):
	if rigs.has(kind):
		var copy=rigs[kind].duplicate()
		parent.add_child(copy)
		return copy
	var root=node(parent)
	var body=node(root,Vector3(0,1.2,0))
	body.name="Spine"
	var head=node(body,Vector3(0,.41,.147))
	head.name="Skull"
	var big=kind>=3
	var skin=["hide","blood","black","hide","blood","black"][kind]
	var trim=["bone","gold","bone","steel","gold","bone"][kind]
	var glow=["fire","red","ice","fire","red","violet"][kind]
	part(body,Vector3.ZERO,Vector3(1.23 if big else 1.0,1,1),skin,"torso")
	part(body,Vector3(0,.33,.04),Vector3(.21,.33,.24),skin,"orb")
	part(head,Vector3.ZERO,Vector3.ONE,trim,"skull")
	part(head,Vector3(0,-.094,.098),Vector3(.154,.194,.097),"black","orb")
	for s in [-1,1]:
		part(head,Vector3(.063*s,.036,.131),Vector3(.078,.03,.059),glow,"orb",Vector3(0,0,.29*s))
		for j in range(5):
			var x=(.009+j*.014)*s
			line(head,Vector3(x,-.047,.174-abs(x)*.37),Vector3(x,-.087-.038*(j%2),.169-abs(x)*.32),.018,"bone","spike")
			line(head,Vector3(x,-.158,.151-abs(x)*.21),Vector3(x,-.12,.167-abs(x)*.3),.017,"bone","spike")
		for j in range(1+int(big)*2):
			horn(head,Vector3(.11*s,.105-j*.06,0),Vector3(s*(.32+j*.18),.15,-.14),Vector3(-.22*s,.17+.27*int(big)-j*.18,.08),.09 if big else .064,trim)
		for j in 6:
			var a=Vector3(0,.25-j*.063,.19)
			var b=a+Vector3((.24-j*.017)*s,.03,-.063)
			line(body,a,b,.033 if not big else .055,trim,"limb")
			line(body,b,b+Vector3(s*.038,.008,-.235),.031,trim,"limb")
		var arm=node(body,Vector3(s*(.36 if big else .31),.215,0))
		arm.name="Arm"+str(s)
		var leg=node(root,Vector3(.13*s,.93,0))
		leg.name="Leg"+str(s)
		var w=.245 if big else .148
		part(arm,Vector3.ZERO,Vector3(w*1.42,w*1.46,w*1.5),skin,"orb")
		var reach=.22 if kind!=2 else .45
		var elbow=Vector3(s*.116,-.377,-.091)
		var fist=Vector3(s*.134,-.779,reach)
		line(arm,Vector3.ZERO,elbow,w,skin,"limb")
		line(arm,elbow,fist,w*1.16,skin,"limb")
		line(arm,elbow,fist.lerp(elbow,.9),w*1.27,trim)
		part(arm,fist,Vector3(.163,.221,.142),skin,"orb")
		for j in 4:
			horn(arm,fist+Vector3(j*.036-.057,-.04,.044),Vector3(0,-.32,j*.026),Vector3(-s*.04,.047,.11),.042,trim)
		var knee=Vector3(.078*s,-.42,.14)
		var heel=Vector3(.1*s,-.757,-.106)
		line(leg,Vector3.ZERO,knee,w*1.45,skin,"limb")
		part(leg,knee,Vector3(.145,.186,.153),trim,"orb")
		line(leg,knee,heel,w*.85,skin,"limb")
		line(leg,heel,Vector3(.1*s,-.885,.088),.124,skin)
		part(leg,Vector3(.1*s,-.871,.093),Vector3(.175,.12,.268),"black","limb")
		for j in range(2+int(big)*3):
			line(arm,Vector3(0,.075,-j*.023),Vector3(s*(.17+.082*j),.27-j*.051,-.13*j),.099,trim,"spike")
		if kind>=4 or kind==1:
			for j in 9:
				var a=Vector3(s*.235,.22,-.143)
				var b=Vector3(s*(.62+.088*j),1.21-.103*j,-.51)
				line(body,a,b,.096,trim,"limb")
				line(body,b,b+Vector3(.16*s,-j*.171,-.31),.124,skin,"spike")
				line(body,b,b+Vector3(.12*s,.19,-.05),.043,glow,"spike")
	for j in 5:
		part(body,Vector3(0,.192-.059*j,.188),Vector3(.036,.042,.046),glow,"orb")
	if kind in [1,4,5]:
		ring(body,Vector3(0,.51,-.21),.47,.021,glow)
		ring(body,Vector3(0,.51,-.21),.53,.044,"gold",12)
		for j in 16:
			var v=Vector3(cos(j*PI/8),sin(j*PI/8),0)
			line(body,Vector3(0,.51,-.21)+v*.48,Vector3(0,.51,-.21)+v*.68,.043,"gold","spike")
	if kind==2:
		# Stalkers have a blank face and a veil of hanging tendons.
		part(head,Vector3(0,.034,.123),Vector3(.267,.292,.126),"bone","orb")
		for j in 11:
			var x=(j-5)*.021
			line(head,Vector3(x,.021,.19),Vector3(x*1.18,-.24-.11*sin(j*1.7),.21),.014,"blood","spike")
		for s in [-1,1]:
			for j in 7:
				horn(body,Vector3(s*.17,.23-j*.069,-.06),Vector3(s*.75,.45,-.34),Vector3(-s*.12,-.9,.62),.06,"black")
	if kind==3:
		# The bell is fused to its shoulders. Two smaller faces look out laterally.
		for s in [-1,1]:
			part(body,Vector3(s*.328,.31,.081),Vector3.ONE*.76,"bone","skull",Vector3(.15,s*.85,-s*.37))
			part(body,Vector3(s*.274,.12,0),Vector3(.4,.47,.369),"rusty_metal_02","orb")
		part(body,Vector3(0,.382,-.206),Vector3(.77,.6,.51),"gold","limb")
		ring(body,Vector3(0,.374,-.16),.55,.06,"iron",12)
	if kind==1:
		for j in 9:
			var a=Vector3(cos(j*.698),0,sin(j*.698))
			horn(body,a*.137-Vector3.UP*.26,a*.35-Vector3.UP*.66,-a*.11-Vector3.UP*.11,.136,"hide")
	if kind==5:
		for s in [-1,1]:
			for j in 3:
				var side=Vector3(s*(.32+j*.151),.36-j*.2,-.022)
				part(body,side,Vector3.ONE*.84,"bone","skull",Vector3(-.24,s*.4,s*.48))
				horn(body,side,Vector3(s*.63,-.26,-.2),Vector3(-s*.27,-.39,.77),.141,"blood")
		ring(body,Vector3(0,.51,-.32),.83,.014,"fire")
		for j in 10:
			part(body,Vector3(sin(j*2.4)*.31,cos(j*2.4)*.33,.1),Vector3(.086,.055,.154),"fire","orb")
	flush()
	rigs[kind]=root.duplicate()
	return root

func release():
	for r in rigs.values():r.free()

# Weapon meshes are built in metres around the bore.
func weapon(parent,id):
	var gun=node(parent)
	var glow=["ice","fire","soul","red"][id]
	var trim=["steel","gold","steel","gold"][id]
	var lenz=[.32,.55,.51,.48][id]
	var w=[.077,.11,.1,.113][id]
	var rear=.087 if id==0 else .195
	part(gun,Vector3(0,-.029,0),Vector3(w,.091,rear*2),"iron")
	part(gun,Vector3(0,.006,0),Vector3(w*.85,.06,rear*2+.005),trim)
	part(gun,Vector3(0,-.123,.022),Vector3(.063,.15,.079),"black","box",Vector3(-.24,0,0))
	for s in [-1,1]:
		var x=s*w*.5
		line(gun,Vector3(.62*x,.019,rear),Vector3(.62*x,.019,-rear),.034,"steel")
		part(gun,Vector3(x,-.006,0),Vector3(.018,.049,rear*1.86),"iron")
		for j in 7:
			part(gun,Vector3(x*1.25,.003,rear*.8-j*.014),Vector3(.009,.046,.006),trim,"box",Vector3(-.28,0,0))
		for j in 3:
			line(gun,Vector3(x,-.04,rear*(.69-j*.69)),Vector3(x*1.32,-.04,rear*(.69-j*.69)),.012,trim)
		part(gun,Vector3(s*.024,.048,rear*.56),Vector3(.013,.03,.031),"iron")
		part(gun,Vector3(s*.024,.052,rear*.56+.016),Vector3(.008,.008,.005),glow,"orb")
		if id==1 or id==2:
			line(gun,Vector3(x*.71,0,-.06),Vector3(x*.71,0,-lenz),.067,"steel")
			for j in 8:
				var v=Vector3(x*.71,0,-.225-j*.035)
				line(gun,v,v+Vector3.BACK*.016,.081,glow if id==2 and j%2 else "iron")
		if id==3:
			horn(gun,Vector3(x*.7,0,.032),Vector3(.17*s,.046,-.37),Vector3(-.117*s,.056,-.147),.095,"bone")
			for j in 6:
				line(gun,Vector3(x,0,-j*.065),Vector3(s*.139,.073,-j*.06),.048,"gold","spike")
	for j in 12:
		part(gun,Vector3(0,.034,rear*(.41-j*.12)),Vector3(.045,.012,.011),"iron")
	line(gun,Vector3(0,0,.01),Vector3(0,0,-lenz),w*.75,"iron")
	line(gun,Vector3(0,0,-lenz),Vector3(0,0,-lenz-.083),w*.99,trim)
	for j in 4:
		line(gun,Vector3(0,0,-lenz-j*.019),Vector3(0,0,-lenz-j*.019-.009),w*1.07,"iron")
	part(gun,Vector3(0,.046,-lenz),Vector3(.015,.028,.021),"iron")
	part(gun,Vector3(0,.061,-lenz),Vector3(.009,.009,.021),glow)
	part(gun,Vector3(0,-.011,rear+.005),Vector3(w*.8,.061,.014),"black")
	for j in 5:
		part(gun,Vector3((j-2)*.009,-.011,rear+.013),Vector3(.005,.022-abs(2-j)*.004,.002),glow)
	if id==3:
		part(gun,Vector3(0,.019,.11),Vector3(.12,.108,.109),"gold","skull")
		ring(gun,Vector3(0,.044,.11),.073,.008,"red",24)
	if id==2:
		ring(gun,Vector3(0,.074,0),.045,.015,"iron",16)
		ring(gun,Vector3(0,.074,.004),.038,.003,glow,16)
	# Gloved hands, articulated finger plates and vambraces
	for s in [-1,1]:
		var p=Vector3(.014,-.127,.033) if s==1 else Vector3(-.044,-.089,-.261)
		if id==0 and s==-1:p=Vector3(-.043,-.118,.017)
		var end=p+Vector3(.205*s,-.227,.36)
		line(gun,end,p,.134,"black","limb")
		line(gun,end,p.lerp(end,.31),.145,"steel","limb")
		line(gun,p.lerp(end,.24),p.lerp(end,.31),.128,"iron")
		part(gun,p,Vector3(.106,.113,.158),"black","orb")
		for j in 4:
			var a=p+Vector3(.044*s,.022,j*.027-.052)
			part(gun,a,Vector3(.043,.07,.032),"iron","orb")
			part(gun,a+Vector3(0,.024,0),Vector3(.038,.031,.024),"steel","orb")
	flush()
	return gun
