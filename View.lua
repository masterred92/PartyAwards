local _,N=...; local U,P,A,C=N.U,N.P,N.A,N.C
local colors={Rare={.45,.67,1},Epic={.76,.48,1},Common={.92,.78,.49}}
local selected
function U.latest() selected=nil end
local classColors={WARRIOR={.78,.61,.43},PALADIN={.96,.55,.73},HUNTER={.67,.83,.45},ROGUE={1,.96,.41},PRIEST={1,1,1},SHAMAN={.14,.44,.87},MAGE={.25,.78,.92},WARLOCK={.53,.53,.93},DRUID={1,.49,.04}}
local icons={damage="Ability_Warrior_Cleave",dps="Ability_Warrior_Cleave",healing="Spell_Holy_Heal",hps="Spell_Holy_Heal",absorbs="Spell_Holy_PowerWordShield",interrupts="Ability_Kick",dispels="Spell_Holy_DispelMagic",taken="INV_Shield_06",avoidable="Spell_Fire_Fire",deaths="Ability_Rogue_FeignDeath",quests="INV_Misc_Book_09",turnins="INV_Scroll_03",loot="INV_Misc_Bag_10",overkill="Ability_Warrior_Execute",spelltypes="INV_Misc_Book_11"}
local function rec() local h=P.db.history; return h[selected or #h] end
local function render(page)
  if not P.db then return end
  local db=P.db; local r=rec(); local active=P.active()
  if page=="Awards" then
    if not r then U.line("Your adventure awaits","Enter a five-player dungeon to begin recording.") else
      U.line(r.name,(r.completed==1 and "DUNGEON COMPLETE" or "INCOMPLETE RECAP").." | "..math.floor((r.finished-r.started)/60).." minutes | "..r.sessions.." captured fights | "..r.reason..(r.partial and " | Partial combat data" or ""))
      local cards={}; for _,a in ipairs(r.awards) do cards[#cards+1]={title=a.title,name=a.name,nameColor=classColors[a.class],body=a.rarity.." | "..a.desc..(a.value~=nil and " | "..C.short(a.value) or ""),color=colors[a.rarity],icon="Interface/Icons/"..(icons[a.metric] or "INV_Misc_Coin_01")} end
      if #cards>0 then U.tiles(cards) end
      if #r.awards==0 then U.line("No verifiable awards","Unavailable data is not counted as zero.") end
    end
    if active then U.line("Recording: "..active.name,active.sessions.." captured fights; finish after the final boss."); U.action("Finish run",function() P.finish("Player-confirmed completion",true); U.refresh() end) else U.action("Start recording",function() P.start(); U.refresh() end) end
    U.action("Report latest",P.report); U.action("All awards",function() U.select("Stats") end)
  elseif page=="Stats" then
    if not r then U.line("No completed recap","") else
      local names={}; for id,p in pairs(r.players) do names[#names+1]={id=id,p=p} end; table.sort(names,function(a,b)return a.p.name<b.p.name end)
      for _,row in ipairs(names) do local p=row.p; local s=p.stats; local details={}; for _,k in ipairs({"damage","dps","healing","hps","absorbs","interrupts","dispels","taken","avoidable","deaths","quests","turnins","loot","peakdamage","peakheal","peakdps","peakhps","peakinterrupts","peakdispels","spelltypes","overkill","peakspell"}) do details[#details+1]=k..": "..C.short(s[k])..(p.cover[k] and " ("..p.cover[k].."/"..r.sessions..")" or "") end; U.line(p.name,table.concat(details,"  |  ")) end
      for _,a in ipairs(r.all) do U.line(a.title.." - "..a.name,a.desc,colors[a.rarity]) end
    end
  elseif page=="Trophies" then
    local count=0; for _ in pairs(db.trophies) do count=count+1 end
    U.line("Trophy cabinet: "..count.." / "..A.count,db.total.." completed runs across your account. Recorded personal and group awards.")
    for _,a in ipairs(A.rules) do local t=db.trophies[a.id]; U.line((t and "[Earned] " or "[Locked] ")..a.title,a.desc..(t and " | Earned "..t.count.." times" or ""),t and colors[a.rarity] or {.55,.52,.47}) end
  elseif page=="History" then
    for i=#db.history,1,-1 do local v=db.history[i]; U.line(v.name,(v.completed==1 and "Complete" or "Incomplete").." | "..date("%d %b %H:%M",v.finished).." | "..#v.awards.." featured awards"..(i==selected and " | Selected" or "")) end
    U.action("Older",function() selected=math.max(1,(selected or #db.history)-1); U.refresh() end); U.action("Newer",function() selected=math.min(#db.history,(selected or #db.history)+1); U.refresh() end); U.action("View selected",function() U.select("Awards") end); U.action("Latest",function() selected=nil; U.refresh() end)
  else
    U.line("Automatic recording",db.settings.auto and "Enabled" or "Disabled"); U.line("End-of-run window",db.settings.popup and "Enabled" or "Disabled"); U.line("Data policy","Reads the built-in meter outside combat. Local quest and loot observations. Never resets the meter. Reports require a click. Missing or secret data is unknown. Manual completions are labeled. Incomplete recaps do not unlock trophies."); U.line("Unavailable metrics","Last hits and overhealing are not exposed by the verified aggregate meter. Optional spell breakdowns include overkill, not killing blows. No invented awards for unavailable metrics.")
    U.action("Toggle recording",function() db.settings.auto=not db.settings.auto; U.refresh() end); U.action("Toggle popup",function() db.settings.popup=not db.settings.popup; U.refresh() end); U.action("Stop run",function() P.finish("Stopped; incomplete recap",false); U.refresh() end)
  end
end
U.setup({"Awards","Stats","Trophies","History","Settings"},render)
