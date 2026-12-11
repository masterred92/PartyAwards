local _, N=...; local C=N.C; local M={}; N.M=M
function M.ids()
  local api=C_DamageMeter; if not api then return nil end
  local list=C.tab(C.call(api.GetAvailableCombatSessions)); if not list then return nil end
  local out={}; for _,r in ipairs(list) do r=C.tab(r); local id=r and C.num(r.sessionID); if not id then return nil end; out[id]=C.num(r.durationSeconds) or true end
  return out
end
function M.begin() return {before=M.ids(),seen={}} end
function M.observe(p,id)
  id=C.num(id); if p and p.before and id and not p.before[id] then p.seen[id]=true end
end
function M.identify(p,after)
  if not p or not p.before or not after then return nil end
  local found; for id in pairs(after) do if not p.before[id] then if found then return nil end; found=id end end
  if found and p.seen[found] then return found end
end
local function sourceID(src,players)
  local id=C.str(src.sourceGUID); if id then return players[id] and id or nil end
  if C.safe(src.isLocalPlayer)==true then for k,p in pairs(players) do if p.me then return k end end end
  local n=C.str(src.name); if not n then return nil end
  local match; for k,p in pairs(players) do if n==p.name or n==p.name:match("^[^-]+") then if match then return nil end; match=k end end
  return match
end
function M.read(id,players)
  if C.call(InCombatLockdown)~=false or not C_DamageMeter or not Enum or not Enum.DamageMeterType or C.call(C_DamageMeter.IsDamageMeterAvailable)~=true then return nil end
  local snapshot={rows={},duration=nil,partial=false}; local got=false
  for key,enum in pairs(N.A.metrics) do
    local t=Enum.DamageMeterType[enum]
    local s=t and C.tab(C.call(C_DamageMeter.GetCombatSessionFromID,id,t)); local rows=s and C.tab(s.combatSources)
    if rows then
      got=true; snapshot.duration=snapshot.duration or C.num(s.durationSeconds)
      local invalid={}; for _,src in ipairs(rows) do
        src=C.tab(src); local pid=src and sourceID(src,players); local n=src and C.num(src.totalAmount)
        if pid and n then
          snapshot.rows[pid]=snapshot.rows[pid] or {}; local dst=snapshot.rows[pid]
          if dst[key]~=nil or invalid[pid] then dst[key]=nil; invalid[pid]=true; snapshot.partial=true else dst[key]=n end
        else snapshot.partial=true end
      end
    else snapshot.partial=true end
  end
  if got then
    -- Spell breakdowns are optional. Overkill is not a killing-blow count.
    local api=C_DamageMeter.GetCombatSessionSourceFromID
    local damageEnum=Enum.DamageMeterType.DamageDone
    if api and damageEnum then
      for pid,row in pairs(snapshot.rows) do
        if row.damage and row.damage>0 then
          local detail=C.tab(C.call(api,id,damageEnum,pid,nil)); local spells=detail and C.tab(detail.combatSpells)
          if spells then
            local unique,overkill,peak,largest,valid={},0,0,nil,true
            for _,spell in ipairs(spells) do
              spell=C.tab(spell); local sid=spell and C.num(spell.spellID); local n=spell and C.num(spell.totalAmount); local over=spell and C.num(spell.overkillAmount)
              if not sid or not n or not over then valid=false; break end
              if n>0 then unique[sid]=true end; overkill=overkill+over
              if n>peak then peak=n; largest=sid end
            end
            if valid then
              local count=0; for _ in pairs(unique) do count=count+1 end
              row.spelltypes=count; row.overkill=overkill; row.peakspell=peak
              if largest then row.largestSpell=largest end
            end
          end
        end
      end
    end
    return snapshot
  end
end
function M.apply(run,id,snap)
  if not snap or run.seen[id] then return false end
  run.seen[id]=true; run.sessions=run.sessions+1; if snap.partial then run.partial=true end
  for pid,stats in pairs(snap.rows) do
    local p=run.players[pid]
    if p then
      for k,v in pairs(stats) do
        if k=="largestSpell" then -- metadata, never sum spell IDs
        elseif k=="peakspell" or k=="spelltypes" then p.stats[k]=math.max(p.stats[k] or 0,v); p.cover[k]=(p.cover[k] or 0)+1
        else p.stats[k]=(p.stats[k] or 0)+v; p.cover[k]=(p.cover[k] or 0)+1 end
      end
      if stats.damage then p.stats.peakdamage=math.max(p.stats.peakdamage or 0,stats.damage); if snap.duration and snap.duration>0 then p.stats.peakdps=math.max(p.stats.peakdps or 0,stats.damage/snap.duration) end end
      if stats.healing then p.stats.peakheal=math.max(p.stats.peakheal or 0,stats.healing); if snap.duration and snap.duration>0 then p.stats.peakhps=math.max(p.stats.peakhps or 0,stats.healing/snap.duration) end end
      if stats.interrupts then p.stats.peakinterrupts=math.max(p.stats.peakinterrupts or 0,stats.interrupts) end
      if stats.dispels then p.stats.peakdispels=math.max(p.stats.peakdispels or 0,stats.dispels) end
      if (stats.damage or 0)>0 or (stats.healing or 0)>0 then p.stats.pulls=(p.stats.pulls or 0)+1 end
      if snap.duration and snap.duration>0 then
        for _,k in ipairs({"damage","healing"}) do if stats[k]~=nil then p.seconds[k]=(p.seconds[k] or 0)+snap.duration; p.rateAmount[k]=(p.rateAmount[k] or 0)+stats[k] end end
      end
    end
  end
  for _,p in pairs(run.players) do
    if p.seconds.damage and p.seconds.damage>0 then p.stats.dps=p.rateAmount.damage/p.seconds.damage end
    if p.seconds.healing and p.seconds.healing>0 then p.stats.hps=p.rateAmount.healing/p.seconds.healing end
  end
  return true
end
