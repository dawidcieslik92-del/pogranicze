-- POGRANICZE: account character slots. Nakama owns auth and storage.
local nk = require('nakama')
local COLLECTION = 'pogranicze_character'
local CLASSES = {warrior=true, assassin=true, mage=true, mystic=true}

local function response(ok, data)
    data = data or {}
    data.ok = ok
    return nk.json_encode(data)
end

local function list_characters(context, _payload)
    if not context.user_id then return response(false, {reason='unauthenticated'}) end
    local keys = {}
    for i=1,4 do keys[i]={collection=COLLECTION,key='slot_' .. i,user_id=context.user_id} end
    local stored = nk.storage_read(keys)
    local slots = {}
    for i=1,4 do slots[i]={slot=i,occupied=false} end
    for _,obj in ipairs(stored) do
        local i = tonumber(string.match(obj.key,'^slot_([1-4])$'))
        if i then slots[i]={slot=i,occupied=true,character=obj.value} end
    end
    return response(true,{slots=slots})
end

local function create_character(context, payload)
    if not context.user_id then return response(false,{reason='unauthenticated'}) end
    if type(payload)~='string' or #payload>1024 then return response(false,{reason='invalid_payload'}) end
    local valid, req = pcall(nk.json_decode,payload)
    if not valid or type(req)~='table' then return response(false,{reason='invalid_payload'}) end
    local slot,name,class = req.slot,req.name,req.class
    if type(slot)~='number' or slot%1~=0 or slot<1 or slot>4 then return response(false,{reason='invalid_slot'}) end
    -- Prototype names are ASCII until international name normalization is implemented.
    if type(name)~='string' or #name<3 or #name>20 or not string.match(name,'^[A-Za-z][A-Za-z0-9_]*$') then
        return response(false,{reason='invalid_name'})
    end
    if type(class)~='string' or not CLASSES[class] then return response(false,{reason='invalid_class'}) end
    local char={name=name,class=class,level=1,xp=0,gold=20,hp=100,zone='straznica',created_at=nk.time()}
    -- CAS '*' means insert only. No overwrite even under simultaneous requests.
    local key='slot_' .. slot
    local ok, acks = pcall(nk.storage_write,{{collection=COLLECTION,key=key,user_id=context.user_id,value=char,version='*',permission_read=0,permission_write=0}})
    if not ok or not acks or #acks~=1 then return response(false,{reason='slot_occupied_or_write_failed'}) end
    return response(true,{slot=slot,character=char})
end

nk.register_rpc(list_characters,'pogranicze_characters_list')
nk.register_rpc(create_character,'pogranicze_character_create')

-- Local proof-of-concept only. Production shard allocation must be server controlled.
local function create_world(context,_payload)
    if not context.user_id then return response(false,{reason='unauthenticated'}) end
    return response(true,{match_id=nk.match_create('frontier_world',{})})
end
nk.register_rpc(create_world,'pogranicze_test_world_create')
