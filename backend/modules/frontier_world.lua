-- Small authoritative world shard. Server owns positions; clients send direction only.
local nk = require('nakama')
local M = {}
local RATE=10
local LIMIT=20
local SPEED=4.0
local HALF=30.0
local function valid_number(n) return type(n)=='number' and n==n and math.abs(n)<1000000 end
local function clamp(n,lo,hi) return math.max(lo,math.min(hi,n)) end

function M.match_init(_ctx,_params)
    return {players={},pending={},empty_since=0},RATE,nk.json_encode({zone='straznica',prototype=true})
end

function M.match_join_attempt(_ctx,_dispatcher,tick,state,presence,metadata)
    if state.players[presence.user_id] or state.pending[presence.user_id] then return state,false,'account_already_active' end
    local count=0
    for _ in pairs(state.players) do count=count+1 end
    for _ in pairs(state.pending) do count=count+1 end
    if count>=LIMIT then return state,false,'instance_full' end
    local slot=metadata and tonumber(metadata.slot)
    if not slot or slot%1~=0 or slot<1 or slot>4 then return state,false,'invalid_slot' end
    local items=nk.storage_read({{collection='pogranicze_character',key='slot_' .. slot,user_id=presence.user_id}})
    if not items or #items~=1 then return state,false,'character_not_found' end
    state.pending[presence.user_id]={name=items[1].value.name,session_id=presence.session_id,expires=tick+30}
    return state,true
end

function M.match_join(_ctx,_dispatcher,_tick,state,presences)
    for _,presence in ipairs(presences) do
        local p=state.pending[presence.user_id]
        if p and p.session_id==presence.session_id then
            state.players[presence.user_id]={name=p.name,session_id=p.session_id,x=0,z=0,dx=0,dz=0,seq=0,input_tick=-100}
            state.pending[presence.user_id]=nil
        end
    end
    return state
end

function M.match_leave(_ctx,_dispatcher,_tick,state,presences)
    for _,presence in ipairs(presences) do
        local p=state.players[presence.user_id]
        if p and p.session_id==presence.session_id then state.players[presence.user_id]=nil end
    end
    return state
end

function M.match_loop(_ctx,dispatcher,tick,state,messages)
    for uid,p in pairs(state.pending) do if tick>p.expires then state.pending[uid]=nil end end
    for _,msg in ipairs(messages) do
        local p=state.players[msg.sender.user_id]
        if p and p.session_id==msg.sender.session_id and msg.op_code==1 and #msg.data<=256 then
            local ok,input=pcall(nk.json_decode,msg.data)
            if ok and type(input)=='table' and valid_number(input.dx) and valid_number(input.dz) and valid_number(input.seq) and input.seq%1==0 and input.seq>p.seq then
                local dx,dz=clamp(input.dx,-1,1),clamp(input.dz,-1,1)
                local len=math.sqrt(dx*dx+dz*dz)
                if len>1 then dx,dz=dx/len,dz/len end
                p.dx,p.dz,p.seq,p.input_tick=dx,dz,input.seq,tick
            end
        end
    end
    local players={}
    for uid,p in pairs(state.players) do
        if tick-p.input_tick>3 then p.dx,p.dz=0,0 end
        p.x=clamp(p.x+p.dx*SPEED/RATE,-HALF,HALF)
        p.z=clamp(p.z+p.dz*SPEED/RATE,-HALF,HALF)
        players[#players+1]={user_id=uid,name=p.name,x=p.x,z=p.z,seq=p.seq}
    end
    if #players>0 then
        state.empty_since=tick
        dispatcher.broadcast_message(2,nk.json_encode({tick=tick,players=players}),nil,nil,true)
    elseif tick-state.empty_since>300 then return nil end
    return state
end

function M.match_terminate(_ctx,_dispatcher,_tick,state,_grace) return state end
function M.match_signal(_ctx,_dispatcher,_tick,state,_data) return state,'' end
return M
