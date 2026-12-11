local addon,N=...; local C,A,M=N.C,N.A,N.M
local P={}; N.P=P
local run,pull,db,pendingFinish
function P.newRun(name,map,roster)
  local r={name=name,map=map,started=C.now(),players={},seen={},sessions=0,bosses=0,wipes=0,partial=false,completed=0,questSeen={},bossSeen={}}
  for id,p in pairs(roster) do r.players[id]={name=p.name,class=p.class,me=p.me,stats={},cover={},seconds={},rateAmount={}} end
  return r
end
function P.init(saved)
  db=type(saved)=="table" and saved or {}; db.history=db.history or {}; db.trophies=db.trophies or {}; db.settings=db.settings or {}; db.total=db.total or 0; db.schema=1
  if db.settings.popup==nil then db.settings.popup=true end
  if db.settings.auto==nil then db.settings.auto=true end
  P.db=db; return db
end
function P.active() return run end
function P.start()
  local name,map=C.instance(); if not name then C.say("Enter a five-player dungeon first."); return end
  if run and run.map==map then return end
  run=P.newRun(name,map,C.party()); pull=nil; pendingFinish=nil; run.questBaseline=C.quests(); run.localID=C.player(); C.say("Recording "..name..". /pa finish for manual completion.")
  if C.combat() then run.partial=true end
end
function P.roster()
  if not run then return end
  for id,p in pairs(C.party()) do if not run.players[id] then run.players[id]={name=p.name,class=p.class,me=p.me,stats={},cover={},seconds={},rateAmount={}} end end
end
local function localstat(k,n)
  if run and run.localID and run.players[run.localID] then local s=run.players[run.localID].stats; s[k]=(s[k] or 0)+(n or 1) end
end
function P.quests()
  if not run then return end
  local q=C.quests()
  for id,new in pairs(q) do local old=run.questBaseline[id]; if old and old.complete==false and new.complete==true and not run.questSeen[id] then run.questSeen[id]=true; localstat("quests") end end
  run.questBaseline=q
end
function P.finish(reason,complete)
  if not run then C.say("No active dungeon run."); return end
  if C.combat() or pull then pendingFinish={reason=reason,complete=complete}; return end
  local r=run; run=nil; pendingFinish=nil; r.finished=C.now(); r.reason=reason; r.completed=complete and 1 or 0
  local all=A.evaluate(r); local awards=A.feature(all,r.finished); local mine=0
  for _,a in ipairs(all) do if complete and (a.group or a.player==r.localID) then local t=db.trophies[a.id] or {count=0,first=r.finished}; t.count=t.count+1; t.last=r.finished; db.trophies[a.id]=t; mine=mine+1 end end
  r.awards=awards; r.all=all; r.questBaseline=nil; r.questSeen=nil; r.bossSeen=nil; r.seen=nil; db.history[#db.history+1]=r; C.limit(db.history,40); if complete then db.total=db.total+1 end
  C.say(("%s: %d featured awards, %d personal/group trophies."):format(r.name,#awards,mine)); if N.U and db.settings.popup then if N.U.latest then N.U.latest() end; N.U.show("Awards") end
end
function P.report()
  local r=db.history[#db.history]; if not r or #r.awards==0 then C.say("No recap to share."); return end
  if not C.call(IsInGroup) or C.combat() or not C_ChatInfo or C.call(C_ChatInfo.InChatMessagingLockdown)==true then C.say("Report unavailable; try outside combat in a group."); return end
  local parts={}; for i=1,math.min(3,#r.awards) do local a=r.awards[i]; parts[#parts+1]=a.title..": "..a.name end
  local msg="Party Awards - "..r.name..": "..table.concat(parts,"; "); if #msg>240 then C.say("Report too long; use recap screen."); return end
  C.call(C_ChatInfo.SendChatMessage,msg,"PARTY")
end
local function finishPending() if pendingFinish and not C.combat() then local p=pendingFinish; P.finish(p.reason,p.complete) end end
local function scan(p,r,attempt)
  if run~=r or pull~=p then return end
  local _,map=C.instance(); if map~=r.map then r.partial=true; pull=nil; pendingFinish={reason="Left instance; incomplete recap",complete=false}; finishPending(); return end
  if C.combat() then r.partial=true; pull=nil; return end
  local id=M.identify(p,M.ids()); local snap=id and M.read(id,r.players)
  if snap then M.apply(r,id,snap); pull=nil; finishPending(); if N.U then N.U.refresh() end
  elseif attempt<3 and C_Timer and C_Timer.After then C_Timer.After(1,function() scan(p,r,attempt+1) end)
  else r.partial=true; pull=nil; finishPending() end
end
local f=CreateFrame("Frame")
C.register(f,{"ADDON_LOADED","PLAYER_ENTERING_WORLD","ZONE_CHANGED_NEW_AREA","GROUP_ROSTER_UPDATE","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","DAMAGE_METER_COMBAT_SESSION_UPDATED","DAMAGE_METER_RESET","ENCOUNTER_END","LFG_COMPLETION_REWARD","QUEST_LOG_UPDATE","QUEST_TURNED_IN","CHAT_MSG_LOOT","PLAYER_LOGOUT"})
f:SetScript("OnEvent",function(_,e,a,b,c,d,e5,...)
  if e=="ADDON_LOADED" and a==addon then PartyAwardsDB=P.init(PartyAwardsDB); if db.interrupted then C.say("Previous run ended by reload/logout; start a new recap."); db.interrupted=nil end; return end
  if not db then return end
  if e=="PLAYER_ENTERING_WORLD" or e=="ZONE_CHANGED_NEW_AREA" then
    local _,map=C.instance(); if run and map~=run.map then pull=nil; run.partial=true; P.finish("Left instance; incomplete recap",false) end
    if not run and map and db.settings.auto then P.start() end
  elseif e=="GROUP_ROSTER_UPDATE" then P.roster()
  elseif e=="PLAYER_REGEN_DISABLED" and run then local _,map=C.instance(); if map==run.map and not pendingFinish then if pull then run.partial=true end; P.roster(); pull=M.begin() end
  elseif e=="DAMAGE_METER_COMBAT_SESSION_UPDATED" and run then M.observe(pull,b)
  elseif e=="DAMAGE_METER_RESET" and run then pull=nil; run.partial=true; run.seen={}; finishPending()
  elseif e=="PLAYER_REGEN_ENABLED" and run then if pull and C_Timer and C_Timer.After then local p,r=pull,run; C_Timer.After(1.5,function() scan(p,r,1) end) else finishPending() end
  elseif e=="ENCOUNTER_END" and run then local id=C.num(a); if id and C.num(e5)==1 and not run.bossSeen[id] then run.bossSeen[id]=true; run.bosses=run.bosses+1 elseif C.num(e5)==0 then run.wipes=run.wipes+1 end
  elseif e=="LFG_COMPLETION_REWARD" and run then P.finish("Dungeon finder completion",true)
  elseif e=="QUEST_LOG_UPDATE" and run then P.quests()
  elseif e=="QUEST_TURNED_IN" and run then localstat("turnins")
  elseif e=="CHAT_MSG_LOOT" and run then local args={a,b,c,d,e5,...}; local guid=C.str(args[12]); if guid and guid==run.localID then localstat("loot") end
  elseif e=="PLAYER_LOGOUT" and run then db.interrupted={name=run.name,at=C.now()} end
end)
SLASH_PARTYAWARDS1="/pa"; SLASH_PARTYAWARDS2="/partyawards"
SlashCmdList.PARTYAWARDS=function(msg)
  msg=(msg or ""):lower():match("^%s*(.-)%s*$")
  if msg=="start" then P.start() elseif msg=="finish" then P.finish("Player-confirmed completion",true) elseif msg=="stop" then P.finish("Stopped; incomplete recap",false) elseif msg=="report" then P.report() elseif msg=="help" then C.say("/pa, /pa start, /pa finish, /pa stop, /pa report") elseif N.U then N.U.toggle() end
end
