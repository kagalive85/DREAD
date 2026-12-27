extends RefCounted
const MAPS=[
[
"###########",
"####.E.####",
"####.b.####",
"##.a...a.##",
"##.##.##.##",
"##p.#V#.h##",
"#####.#####",
"#..a...o.R#",
"#l.o...a..#",
"#..##.#####",
"#####.#####",
"####..p####",
"####.S.####",
"###########"],
[
"###########",
"####.E.####",
"####...####",
"##..o.o..##",
"##l.T.B.p##",
"##..o.o..##",
"####.S.####",
"###########"],
[
"#############",
"#####.E.#####",
"###.b...a.###",
"###.o.d.o.###",
"###..p....###",
"######V######",
"#h#.b...#.l.#",
"#.#.##.##.o.#",
"#...##.##..R#",
"#.a....c..b.#",
"###.o...o.###",
"###...a.p.###",
"######.######",
"#####.S.#####",
"#############"],
[
"#############",
"###l.#.E.#h.#",
"###..#...##.#",
"####.#.d.##.#",
"##.c.#...#.c#",
"##.o.#V###..#",
"##.p...b..o.#",
"##.##.o.o...#",
"##.##.d..##.#",
"#.a.#...b##R#",
"#.o.###.#####",
"#...c...#####",
"###.###p#####",
"###...S.#####",
"#############"],
[
"###########",
"###.....###",
"##..o.o..##",
"#....F....#",
"#..o...o..#",
"#p.......p#",
"#..o...o..#",
"##.......##",
"###.....###",
"#####S#####",
"###########"]]
const NAMES=["LAZARUS  /  RECOVERY","THE OSSUARY","THE BELL FOUNDRY","CHOIR OF THE HOLLOW","THE LAST BELL"]
const FLOOR=["dirty_tiles","cobblestone_floor_01","metal_plate","cobblestone_floor_01","dark_rock"]
const WALL=["concrete_panels","church_bricks_02","rusty_metal_02","church_bricks_02","dark_rock"]
const TONE=["76d6ff","ffb870","ff6530","b590ff","ff401b"]
const ACC=["ice","fire","fire","violet","red"]
var g
var k
var geo
var other
var zone
var h
var rot=Vector3.ZERO
var grid
var industrial
var rng=RandomNumberGenerator.new()

func build(game):
	g=game
	zone=g.zone
	k=g.k
	h=[5.4,15.,10.,18.,23.][zone]
	industrial=zone in [0,2]
	geo=k.node(g.world)
	other=k.node(g.world)
	other.visible=false
	g.echoes=other
	grid=MAPS[zone]
	rng.seed=574+zone
	var index=0
	for z in grid.size():
		for x in grid[z].length():
			var code=grid[z][x]
			var p=Vector3(x*6,0,z*6)
			if code=="#":continue
			index+=1
			block(p+Vector3.DOWN*.125,Vector3(6,.25,6),FLOOR[zone])
			if zone!=4:block(p+Vector3.UP*(h+.25),Vector3(6,.5,6),WALL[zone])
			var sides=0
			for d in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
				if grid[z+int(d.z)][x+int(d.x)]=="#":
					wall(p+d*3,d,index+sides)
					sides+=1
			if code=="o":
				pillar(p)
				g.walls.append(AABB(p-Vector3(1,0,1),Vector3(2,h,2)))
			if zone==0 and x==5 and z in [10,12]:
				for s in [-1,1]:
					var v=p+Vector3(2.1*s,0,0)
					k.part(geo,v+Vector3.UP*.84,Vector3(1.07,.17,2.22),"steel")
					k.part(geo,v+Vector3.UP*.95,Vector3(.99,.116,2.1),"bone")
					for t in [-1,1]:
						k.line(geo,v+Vector3(0,0,t*.77),v+Vector3(0,.89,t*.77),.13,"iron")
						block(v+Vector3(.0,.09,t*.77),Vector3(.84,.14,.2),"steel")
					if s==1 or z==10:
						k.part(geo,v+Vector3.UP*1.134,Vector3(.66,.5,1.84),"black","orb")
						for j in 4:
							k.ring(geo,v+Vector3.UP*1.077+Vector3.BACK*(j*.34-.52),.32,.026,"hide",12)
						stain(v+Vector3.UP*.017)
					g.walls.append(AABB(v-Vector3(.54,0,1.11),Vector3(1.08,1.17,2.22)))
			if code=="S":
				g.pos=p
				g.spawn=p
			if code=="V":
				g.fence=AABB(p-Vector3(3,0,.16),Vector3(6,5,.32))
				g.bars=k.node(g.world,p)
				for i in range(-10,11):
					k.line(g.bars,Vector3(i*.3,0,0),Vector3(i*.3,6,0),.112,"iron")
				for y in [.25,2.8,3.2,4.8]:
					k.part(g.bars,Vector3(0,y,0),Vector3(6,.18,.18),"rusty_metal_02")
				k.ring(g.bars,Vector3(0,1.56,.16),.65,.028,"ice")
				k.light(g.bars,Vector3(0,1.9,.59),"43bcff",2.,4.)
			if code in ["E","R","p","l","h","T","B"]:
				prop(code,p)
			if code in ["a","b","c","d","F"]:
				g.spawns.append([p,"abcdF".find(code)])
			if industrial:
				industrial_tile(p,index)
			else:
				if (x+z)%2==0 and zone!=4:
					for s in [-1,1]:
						k.line(geo,p+Vector3(3*s,h-2,-3),p+Vector3(0,h,0),.36,"church_bricks_02")
						k.line(geo,p+Vector3(3*s,h-2,3),p+Vector3(0,h,0),.36,"church_bricks_02")
				if index%4==0 or code=="S":
					k.light(geo,p+Vector3.UP*5,TONE[zone],3.5,10.)
				if zone==1 and x==5:
					block(p+Vector3.UP*.013,Vector3(2.6,.018,6),"hide")
					for s in [-1,1]:
						block(p+Vector3(s*1.26,.027,0),Vector3(.041,.01,6),"gold")
						candles(p+Vector3(s*1.63,0,1.9))
			for i in 12:
				var v=Vector3(rng.randf_range(-3,3),.014,rng.randf_range(-3,3))
				k.part(geo,p+v,Vector3(.068,.046,.23)*rng.randf_range(.24,1.6),["iron","concrete_panels","dark_rock"][i%3],"box",Vector3(.1,rng.randf()*6,.05))
			if index%4==1:
				stain(p+Vector3(.63,.017,.68))
			if code not in ["E","R","S","o"]:
				for j in 3:
					var a=p+Vector3(rng.randf_range(-3,3),0,2.54 if j%2 else -2.54)
					k.horn(other,a,Vector3(.6,.39,.2),Vector3(-.45,rng.randf()*.44,.26),.13,"blood")
			if zone in [3,4] and index%3==2:
				suspend(p+Vector3(1.4,rng.randf_range(4.2,9.0),-.7))
	# The halo can be seen through the open roof.
	if zone==4:
		var p=Vector3(30,13,3.7)
		k.part(geo,p,Vector3(12,12,2),"black","orb")
		for r in [6.03,6.15,6.73]:
			k.ring(geo,p,r,.135 if r<6.1 else .04,"fire",84)
		for j in 48:
			var a=Vector3(sin(j*PI/24),cos(j*PI/24),0)
			k.line(geo,p+a*6.8,p+a*(7.1+j%4),.064,"red","spike")
		k.light(geo,p+Vector3.BACK*2,"ff3412",19.,22.,true)
		k.light(geo,Vector3(30,5,23),"ffbb8a",7.,14.)
	if zone==1:
		for i in g.depth:
			suspend(Vector3(26+4*i,5.,13))
		var priest=k.demon(g.world,2)
		priest.position=Vector3(30,0,17)
		priest.rotation.y=PI if g.depth>1 else 0
		k.ring(geo,Vector3(30,2,16.9),.85,.024,"fire")
	k.flush()
	g=null

func block(p,size,m,ang=Vector3.ZERO):
	k.part(geo,p,size,m,"box",ang)

func stain(p):
	for i in 17:
		var v=Vector3(rng.randfn()*.39,0,rng.randfn()*.76)
		var r=.67/(1+i*.42)
		k.part(geo,p+v,Vector3(r,.009,r*1.42),"blood","orb")

func wall(p,d,i):
	var a=Vector3.UP.cross(d)
	var angle=Vector3(0,atan2(d.x,d.z),0)
	var w=Vector3(6,h,.5)
	var size=Vector3(.5,h,6) if abs(d.x)>0 else w
	g.walls.append(AABB(p+d*.25+Vector3.UP*h*.5-size*.5,size))
	block(p+d*.25+Vector3.UP*h*.5,w,WALL[zone],angle)
	for y in [.21,h-.33]:
		block(p+Vector3.UP*y,Vector3(6,.39,.27),"iron" if industrial else "dark_rock",angle)
	if industrial:
		for s in [-1,1]:
			block(p+a*s*2.72+Vector3.UP*h*.5,Vector3(.28,h,.41),"metal_plate",angle)
			k.line(geo,p+a*s*2.46,p+a*s*2.46+Vector3.UP*h,.104,"steel")
			block(p+a*s*2.61+Vector3.UP*1.37-d*.17,Vector3(.43,2.68,.24),"rusty_metal_02",angle)
			for j in 4:
				block(p+a*s*2.61+Vector3.UP*(1.2+j*.22)-d*.312,Vector3(.44,.076,.02),"gold",angle)
			if i%4==2:
				for j in 5:
					var pt=p+a*(j-2)*.37+Vector3.UP*2.52
					k.line(geo,pt,pt+Vector3.UP*.64,.102,"black")
		for j in 3:
			var v=p+Vector3.UP*(3.55+j*.33)-d*.24
			k.line(geo,v-3*a,v+3*a,.22 if j else .34,"rusty_metal_02")
			for s in [-1,1]:k.line(geo,v+1.8*s*a,v+1.9*s*a,.39,"iron")
		if i%3==0:
			block(p+Vector3.UP*1.59-d*.13,Vector3(3.,2.7,.31),"iron",angle)
			for j in 12:
				block(p+Vector3.UP*(.42+j*.197)-d*.29,Vector3(2.85,.15,.11),"steel",angle)
			block(p+Vector3.UP*3.04-d*.24,Vector3(1.72,.054,.14),"red",angle)
			k.light(geo,p+Vector3.UP*2.87-d*.77,"ff280d",2.7,5.)
		elif i%3==1:
			signage(p-d*.04+Vector3.UP*1.84,-d,("LZR   //   %02d" if zone==0 else "FURNACE   %02d")%i)
		if zone==2 and i%3!=0:
			for j in 5:
				var pt=p+a*(j-2)*.91-d*.13
				k.line(geo,pt+Vector3.UP*4.7,pt+Vector3.UP*9.4,.105,"red" if i%2 else "fire")
	else:
		for s in [-1,1]:
			var v=p+s*2.7*a-d*.17
			k.line(geo,v,v+Vector3.UP*h,.81,"dark_rock")
			for j in 3:
				k.line(geo,v+a*.19*(j-1)-d*.36,v+a*.19*(j-1)-d*.36+Vector3.UP*h,.162,"gold" if j==1 else "church_bricks_02")
			for j in 9:
				var t=j/8.
				var b=p+a*s*(2.5-2.5*t*t)+Vector3.UP*(4+4*t)-d*.36
				if j>0:k.line(geo,v,b,.33,"dark_rock")
				v=b
		if i%2==0:
			for j in range(-3,4):
				var pt=p+a*j*.48-d*.153
				k.line(geo,pt+Vector3.UP*2.5,pt+Vector3.UP*(7.44-.61*abs(j)),.22,"gold")
				k.line(geo,pt+Vector3.UP*2.1,pt+Vector3.UP*2.42,.094,ACC[zone])
			k.light(geo,p+Vector3.UP*3-d*.88,TONE[zone],3.,6.)
		else:
			candles(p-d*.88)
			if zone>=3:
				for j in 5:
					k.horn(geo,p-d*.4+a*(j-2),-d*3+Vector3.UP*3,d*2+Vector3.UP*4,.46,"hide" if j%2 else "bone")
		if zone==3 and i%3==1:suspend(p-d*.85+Vector3.UP*2.6)
	if i%4==0:
		for j in 8:
			k.horn(other,p+a*(j-4)*.63,Vector3.UP*3-d*2,d*1.83+Vector3.UP*2,.37,"bone")

func signage(p,d,msg):
	var label=Label3D.new()
	geo.add_child(label)
	label.position=p
	label.rotation.y=atan2(d.x,d.z)
	label.font=load("res://art/barlowcondensed.ttf")
	label.font_size=136
	label.pixel_size=.0036
	label.modulate=Color("e4b07d")
	label.outline_size=0
	label.shaded=true
	label.text=msg

func industrial_tile(p,i):
	for s in [-1,1]:
		block(p+Vector3(2.35*s,.006,0),Vector3(.072,.01,6),"gold")
		block(p+Vector3(1.83*s,h-.19,0),Vector3(.25,.32,6),"metal_plate")
	block(p+Vector3(0,h-.29,2.77),Vector3(6,.45,.34),"iron")
	if i%3==0:
		for j in 2:
			var a=p+Vector3(-2.8,4.6,2-j*.3)
			for t in range(1,13):
				var b=p+Vector3(-2.8+5.6*t/12,4.6-(1.4+j*.51)*sin(t*PI/12),2-j*.3)
				k.line(geo,a,b,.044,"black")
				a=b
	if i%3==1 or (zone==2 and i%2):
		var a=p+Vector3.UP*(4.46 if zone==0 else 5.5)
		block(a,Vector3(2.42,.19,.61),"iron")
		for s in [-1,1]:
			k.line(geo,a+Vector3(s,0,0),p+Vector3(s,h,0),.036,"iron")
			block(a+Vector3(0,-.12,s*.157),Vector3(2.22,.065,.084),"ice" if zone==0 else "fire")
		var lamp=k.light(geo,a-Vector3.UP*.47,TONE[zone],3.3,8.,i%5==0)
		if i%4==1:g.flickers.append(lamp)
	if zone==2 and i%3==2:
		bell(p+Vector3.UP*6.2)

func bell(p):
	k.line(geo,p,p+Vector3.UP*5,.099,"iron")
	k.part(geo,p,Vector3(1.84,1.73,1.84),"gold","limb")
	k.part(geo,p+Vector3.DOWN*.86,Vector3(2.16,.24,2.16),"gold","rod")
	k.part(geo,p+Vector3.DOWN,.54*Vector3.ONE,"iron","orb")

func suspend(p):
	k.line(geo,p,p+Vector3.UP*h,.028,"iron")
	k.part(geo,p,Vector3(.43,1.71,.43),"hide","limb")
	k.part(geo,p+Vector3.UP*.9,Vector3.ONE,"bone","skull",Vector3(.7,0,0))
	for j in 5:k.ring(geo,p+Vector3.UP*(j*.24-.52),.225-j*.015,.023,"iron",10,true)

func candles(p):
	for i in 6:
		var a=p+Vector3(rng.randf_range(-.52,.52),0,rng.randf_range(-.52,.52))
		var b=a+Vector3.UP*rng.randf_range(.125,.51)
		k.line(geo,a,b,.095,"wax")
		k.line(geo,b,b+Vector3.UP*.126,.054,"fire","spike")
	k.light(geo,p+Vector3.UP*.72,"ffa44e",.92,3.8)

func pillar(p):
	var m="metal_plate" if industrial else "church_bricks_02"
	k.line(geo,p,p+Vector3.UP*h,1.72,m)
	for i in 10:
		var v=p+Vector3(sin(i*.628),0,cos(i*.628))*.83
		k.line(geo,v,v+Vector3.UP*h,.245,"steel" if industrial else "dark_rock")
	for y in [.15,.51,2.58,2.88,h-1]:
		k.part(geo,p+Vector3.UP*y,Vector3(2.13,.175,2.13),"iron","rod")
	k.ring(geo,p+Vector3.UP*2.72,1.,.055,ACC[zone],16,true)

func prop(code,p):
	var n=k.node(g.world,p)
	if code=="E":
		n.position.z-=1.7
		p=n.position
		for s in [-1,1]:
			k.line(n,Vector3(1.89*s,0,0),Vector3(s*1.89,5,0),.57,"dark_rock")
			k.line(n,Vector3(1.56*s,0,0),Vector3(s*1.56,4,0),.07,"red")
		k.ring(n,Vector3.UP*1.97,1.69,.167,"gold")
		var quad=MeshInstance3D.new()
		n.add_child(quad)
		quad.mesh=QuadMesh.new()
		quad.mesh.size=Vector2(4.8,4.8)
		quad.position=Vector3.UP*1.97
		quad.material_override=ShaderMaterial.new()
		quad.material_override.shader=preload("res://gate.gdshader")
		k.light(n,Vector3(0,2,1),"ff3516",6.,8.)
	elif code=="p":
		k.part(n,Vector3.UP*.31,Vector3(1.08,.6,.71),"iron")
		for i in [-1,1]:
			k.part(n,Vector3(i*.32,.33,0),Vector3(.077,.63,.75),"steel")
		k.part(n,Vector3.UP*.66,Vector3(.38,.039,.13),"soul")
		k.part(n,Vector3.UP*.66,Vector3(.13,.039,.38),"soul")
		k.light(n,Vector3.UP,"3affbb",1.,3.)
	else:
		var c={"l":"ice","h":"violet","T":"fire","B":"soul","R":"red"}[code]
		k.part(n,Vector3.UP*.54,Vector3(.65,1.08,.65),"rusty_metal_02","limb")
		k.part(n,Vector3.UP*1.07,Vector3(.83,.17,.83),"gold","rod")
		k.ring(n,Vector3.UP*1.67,.48,.03,c)
		k.ring(n,Vector3.UP*1.67,.41,.016,c,3)
		k.part(n,Vector3.UP*1.67,Vector3(.14,.38,.14),c,"limb")
		k.light(n,Vector3.UP*1.77,k.mats[c].albedo_color,2.,5.)
		if code=="h":n.visible=false
	g.items.append({"p":p,"n":n,"type":code})
