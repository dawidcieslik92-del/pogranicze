extends Node
## Adapter to the official SDK, no duplicate login or storage protocol.
## Dynamic loading keeps the offline Godot project usable without the optional SDK.
const SDK_PATH := "res://addons/com.heroiclabs.nakama/Nakama.gd"
var sdk: Node
var client: RefCounted
var session: RefCounted

func setup(host: String, port: int, scheme: String, server_key: String) -> bool:
	if not ResourceLoader.exists(SDK_PATH): return false
	if scheme != "https" and host not in ["127.0.0.1", "localhost", "::1"]: return false
	if sdk != null: return false
	sdk = load(SDK_PATH).new()
	add_child(sdk)
	client = sdk.create_client(server_key, host, port, scheme, 10, 3)
	return client != null

## Device ID is only for local integration tests, not production user login.
func test_login(device_id: String) -> bool:
	if client == null: return false
	session = await client.authenticate_device_async(device_id, null, true)
	return session != null and not session.is_exception()

func call_endpoint(id: String, body: Dictionary = {}) -> Dictionary:
	if client == null or session == null or session.is_exception(): return {"ok":false,"reason":"no_session"}
	var result = await client.rpc_async(session,id,JSON.stringify(body))
	if result == null or result.is_exception(): return {"ok":false,"reason":"rpc_failed"}
	var parsed: Variant = JSON.parse_string(result.payload)
	return parsed if parsed is Dictionary else {"ok":false,"reason":"invalid_response"}

func list_characters() -> Dictionary:
	return await call_endpoint("pogranicze_characters_list")

func create_character(slot: int, name: String, archetype: String) -> Dictionary:
	return await call_endpoint("pogranicze_character_create",{"slot":slot,"name":name,"class":archetype})
