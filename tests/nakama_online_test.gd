extends SceneTree
const Online = preload("res://scripts/net/frontier_online.gd")
var checks := 0
var failures := 0
var messages: Array = []
var snapshots: Array = []

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures += 1
	print(("PASS " if ok else "FAIL ")+label)

func run() -> void:
	var a = Online.new()
	var b = Online.new()
	root.add_child(a)
	root.add_child(b)
	var key := OS.get_environment("POGRANICZE_TEST_SERVER_KEY")
	if key.is_empty(): key = "local-dev-pogranicze"
	var port := int(OS.get_environment("POGRANICZE_TEST_PORT"))
	if port <= 0: port=7350
	if not a.setup("127.0.0.1",port,"http",key) or not b.setup("127.0.0.1",port,"http",key):
		printerr("SDK missing or setup failed")
		quit(2)
		return
	var id := str(Time.get_unix_time_from_system())+"-"+str(randi())
	var a_id := "frontier-a-"+id
	var b_id := "frontier-b-"+id
	if not await a.test_login(a_id) or not await b.test_login(b_id):
		printerr("Nakama login failed (start backend first)")
		quit(2)
		return
	check(a.session.user_id!=b.session.user_id,"two independent server accounts")
	var roster: Dictionary = await a.list_characters()
	check(roster.get("ok",false) and roster.get("slots",[]).size()==4,"four account slots")
	var created: Dictionary = await a.create_character(1,"Aldren","warrior")
	check(created.get("ok",false) and created.get("character",{}).get("level")==1,"server creates level-one character")
	var dup: Dictionary = await a.create_character(1,"Other","mage")
	check(not dup.get("ok",false),"occupied slot cannot overwrite")
	var invalid: Dictionary = await a.create_character(5,"TooMany","mage")
	check(not invalid.get("ok",false),"fifth character refused")
	var bad_class: Dictionary = await a.create_character(2,"Other","undefined")
	check(not bad_class.get("ok",false),"unknown class refused")
	var bad_name: Dictionary = await a.create_character(2,"?","mage")
	check(not bad_name.get("ok",false),"invalid name refused")
	var forged: Dictionary = await a.call_endpoint("pogranicze_character_create",{"slot":2,"name":"Mira","class":"mystic","gold":999999,"level":100,"user_id":b.session.user_id})
	check(forged.get("ok",false) and forged.get("character",{}).get("gold")==20 and forged.get("character",{}).get("level")==1,"client-supplied stats ignored")
	var other: Dictionary = await b.list_characters()
	check(other.get("ok",false) and not other.get("slots",[{}])[0].get("occupied",true) and not other.get("slots",[{},{}])[1].get("occupied",true),"private roster isolated")
	var direct = await a.client.read_storage_objects_async(a.session,[load("res://addons/com.heroiclabs.nakama/api/NakamaStorageObjectId.gd").new("pogranicze_character","slot_1",a.session.user_id)])
	check(not direct.is_exception() and direct.objects.is_empty(),"raw storage read forbidden")
	var again = Online.new()
	root.add_child(again)
	again.setup("127.0.0.1",port,"http",key)
	check(await again.test_login(a_id),"reconnect same account")
	var persisted: Dictionary = await again.list_characters()
	check(persisted.get("ok",false) and persisted.get("slots",[{}])[0].get("character",{}).get("name")=="Aldren", "character survives new session")
	var socket_a = a.sdk.create_socket_from(a.client)
	var socket_b = b.sdk.create_socket_from(b.client)
	var connection_a = await socket_a.connect_async(a.session)
	var connection_b = await socket_b.connect_async(b.session)
	check(not connection_a.is_exception() and not connection_b.is_exception(), "two realtime sockets connected")
	if not connection_a.is_exception() and not connection_b.is_exception():
		var room := "test-"+str(randi())
		var channel_a = await socket_a.join_chat_async(room,1,false)
		var channel_b = await socket_b.join_chat_async(room,1,false)
		check(not channel_a.is_exception() and not channel_b.is_exception() and channel_a.id==channel_b.id,"shared chat room")
		if not channel_a.is_exception() and not channel_b.is_exception():
			socket_b.received_channel_message.connect(func(m): messages.append(m))
			var ack = await socket_a.write_chat_message_async(channel_a.id,{"message":"test POGRANICZE"})
			for i in range(20):
				if not messages.is_empty(): break
				await create_timer(0.1).timeout
			check(not ack.is_exception() and not messages.is_empty() and str(messages[0].content).contains("test POGRANICZE"),"chat actually delivered to second client")
		var b_created: Dictionary = await b.create_character(1,"Torvald","assassin")
		check(b_created.get("ok",false),"second player creates own character")
		var world: Dictionary = await a.call_endpoint("pogranicze_test_world_create")
		check(world.get("ok",false),"authoritative world instance created")
		if world.get("ok",false):
			var match_id: String = world["match_id"]
			var joined_a = await socket_a.join_match_async(match_id,{"slot":"1"})
			var joined_b = await socket_b.join_match_async(match_id,{"slot":"1"})
			check(not joined_a.is_exception() and not joined_b.is_exception(),"two characters in same world")
			if not joined_a.is_exception() and not joined_b.is_exception():
				socket_b.received_match_state.connect(func(m):
					if m.op_code==2:
						var payload = JSON.parse_string(m.data)
						if payload is Dictionary: snapshots.append(payload)
				)
				await socket_a.send_match_state_async(match_id,1,JSON.stringify({"seq":1,"dx":100,"dz":0,"x":99999,"z":99999}))
				await create_timer(0.7).timeout
				var observed := false
				var safe := true
				for snapshot in snapshots:
					for p in snapshot.get("players",[]):
						if p.get("user_id")==a.session.user_id and p.get("seq")==1:
							observed = observed or (p.get("x",0)>0 and p.get("z",0)==0)
							safe = safe and p.get("x",999)<2.0 and absf(p.get("z",999))<0.01
				check(observed and safe,"server clamps movement and ignores forged coordinates, second player receives snapshot")
		socket_a.close()
		socket_b.close()
	var group = await a.client.create_group_async(a.session,"TestGuild"+str(randi()),"test",null,"pl",true,20)
	check(not group.is_exception(),"Nakama social group created")
	if not group.is_exception():
		var joined = await b.client.join_group_async(b.session,group.id)
		var members = await a.client.list_group_users_async(a.session,group.id)
		check(not joined.is_exception() and not members.is_exception() and members.group_users.size()==2,"second account joined group")
	print("Nakama integration: ",checks-failures,"/",checks)
	quit(0 if failures==0 else 1)
