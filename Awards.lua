local _, N = ...
local A={}; N.A=A
A.metrics={damage="DamageDone",healing="HealingDone",absorbs="Absorbs",interrupts="Interrupts",dispels="Dispels",taken="DamageTaken",avoidable="AvoidableDamageTaken",deaths="Deaths"}
local rules={}; A.rules=rules
local function add(id,title,metric,kind,threshold,description,rarity)
  rules[#rules+1]={id=id,title=title,metric=metric,kind=kind,target=threshold,desc=description,rarity=rarity or "Common"}
end
local categories={
 {"damage","Damage Dealer","recorded damage",{1000,5000,10000,25000,50000,100000,250000,500000,1000000,2000000},{"First Strike","Heavy Hitter","The Bruiser","Walking Arsenal","War Machine","Siege Engine","Wrecking Ball","Avatar of Ruin","Million Damage Club","Cataclysm"}},
 {"healing","Guardian Angel","recorded healing",{1000,5000,10000,25000,50000,100000,250000,500000,1000000,2000000},{"Field Medic","Healing Hands","Life Support","Patch Work","Miracle Worker","Guardian of Life","Mercy Incarnate","Hospital on Legs","Million Heals Club","Font of Life"}},
 {"absorbs","Bubble Wrap","recorded absorbs",{100,500,1000,2500,5000,10000,25000,50000,100000,250000},{"Safety First","Cushioned Blow","Bubble Buddy","Shield Bearer","Barrier Builder","Insurance Policy","Living Fortress","Iron Dome","Impenetrable","The Aegis"}},
 {"interrupts","Silence Is Golden","recorded interrupts",{1,2,3,5,8,10,15,20,30,50},{"Quiet Please","Double Silence","No Comment","Spell Police","Censor","Hush Money","The Interrupter","Spellbreaker","Absolute Silence","Cast Denied"}},
 {"dispels","Clean Sweep","recorded dispels",{1,2,3,5,8,10,15,20,30,50},{"Spring Cleaning","Double Cleanse","Dust Buster","Clean Slate","Curse Control","Dispel Dealer","Purifier","Deep Clean","Exorcist","Spotless"}},
 {"taken","Human Shield","recorded damage taken",{1000,5000,10000,25000,50000,100000,250000,500000,1000000,2000000},{"Punching Bag","Tough Cookie","Thick Skin","Bruised Not Broken","Ironhide","Damage Sponge","Living Wall","Unyielding","Titan","Mountain of Might"}},
 {"avoidable","Floor Enthusiast","recorded avoidable damage",{100,500,1000,2500,5000,10000,25000,50000,100000,250000},{"Warm Toes","Hot Feet","Floor Tourist","Standing Ovation","Lava Walker","Fireproof-ish","Heat Seeker","Molten Footwear","Lava Lord","Volcanic Vacation"}},
 {"deaths","Frequent Flyer","recorded deaths",{1,2,3,4,5,6,7,8,9,10},{"Taking a Nap","Second Chance","Graveyard Regular","Spirit Walk","Death Happens","Frequent Resurrection","Undying Spirit","Eight Lives Down","Nine Lives","Back Again"}},
 {"quests","Here for the Story","quests completed while inside",{1,2,3,4,5,6,7,8,9,10},{"Side Quest","Double Duty","Quest Junkie","Story Seeker","Fivefold Fortune","Quest Marathon","Lore Hunter","Taskmaster","Quest Machine","Adventure Scholar"}},
 {"turnins","Paperwork Champion","quests turned in while inside",{1,2,3,4,5,6,7,8,9,10},{"Signed and Sealed","Double Delivery","Inbox Zero-ish","Clerk of Azeroth","Efficient Adventurer","Paper Trail","Seven Signatures","Bureaucratic Hero","Perfect Paperwork","Quest Secretary"}},
 {"pulls","Always Ready","recorded fights with damage or healing",{1,3,5,8,10,15,20,25,35,50},{"First Encounter","Hat Trick","Five Alive","Eightfold","Tenacious","Veteran","On a Roll","Marathon Fighter","Endurance Trial","Never Clocked Out"}},
 {"dps","Blazing Speed","damage per recorded combat second",{10,25,50,75,100,150,250,400,600,1000},{"Quick Strike","Fast Hands","Swift Blade","Rapid Fire","Triple Digits","Accelerator","Speed Demon","Afterburner","Lightning Fast","Meteor"}},
 {"hps","Rapid Response","healing per recorded combat second",{10,25,50,75,100,150,250,400,600,1000},{"Quick Fix","Fast Aid","Rapid Recovery","Emergency Room","Healing Sprint","First Responder","Lifesaver","Rapid Remedy","Healing Hurricane","Miracle Pace"}},
}
for _,c in ipairs(categories) do
  add(c[1].."_top",c[2],c[1],"top",1,"Highest observed "..c[3],"Rare")
  for i,v in ipairs(c[4]) do add(c[1].."_"..i,c[5][i],c[1],"min",v,"At least "..v.." "..c[3],i>=9 and "Epic" or i>=5 and "Rare" or "Common") end
end
for _,r in ipairs({
 {"balanced","Jack of All Trades","damage","combo",1,"Recorded damage, healing and interrupts","Rare"},
 {"support","Unsung Hero","healing","combo",1,"Recorded healing and dispels","Rare"},
 {"bulwark","Shield and Sword","absorbs","combo",1,"Recorded absorbs and damage","Rare"},
 {"cleaner","Clean Cut","dispels","combo",1,"Recorded dispels and interrupts","Epic"},
 {"back","Back in Business","deaths","combo",1,"Recorded death and combat contribution","Common"},
 {"boss1","Boss Business","bosses","group",1,"At least one observed boss victory","Common"},
 {"boss3","Triple Threat","bosses","group",3,"Three observed boss victories","Rare"},
 {"boss5","Boss Rush","bosses","group",5,"Five observed boss victories","Epic"},
 {"run1","First Adventure","completed","group",1,"A completed dungeon recap","Common"},
 {"pull5","Five Fights","sessions","group",5,"Five captured combat sessions","Common"},
 {"pull10","Ten Rounds","sessions","group",10,"Ten captured combat sessions","Rare"},
 {"pull20","Dungeon Marathon","sessions","group",20,"Twenty captured combat sessions","Epic"},
 {"retry","Second Chances","wipes","group",1,"At least one observed failed boss encounter","Rare"},
 {"loot","Shiny Things","loot","min",1,"Loot messages received during the run","Common"},
 {"loot5","Bag of Tricks","loot","min",5,"Five loot messages received during the run","Rare"},
 {"loot15","Bag Space Emergency","loot","min",15,"Fifteen loot messages received during the run","Epic"}
}) do add(unpack(r)) end
for _,r in ipairs({
 {"peakdamage_top","Big Bang","peakdamage","top",1,"Largest recorded single-fight damage total","Rare"},
 {"peakheal_top","Emergency Room","peakheal","top",1,"Largest recorded single-fight healing total","Rare"},
 {"peakdps_top","Flash of Fury","peakdps","top",1,"Highest recorded single-fight damage per second","Rare"},
 {"peakhps_top","Miracle Minute","peakhps","top",1,"Highest recorded single-fight healing per second","Rare"},
 {"peakinterrupts_top","Silence the Room","peakinterrupts","top",1,"Most interrupts in one recorded fight","Rare"},
 {"peakdispels_top","Cleanse the Room","peakdispels","top",1,"Most dispels in one recorded fight","Rare"},
 {"spelltypes_top","Spellbook Scholar","spelltypes","top",1,"Most distinct damaging spells in one readable fight","Rare"},
 {"overkill_top","Overkill Is Underrated","overkill","top",1,"Highest observed spell overkill amount (not killing blows)","Rare"},
 {"peakspell_top","Signature Move","peakspell","top",1,"Largest aggregate damage from a single spell in one fight","Rare"},
 {"spelltypes5","Five Tricks","spelltypes","min",5,"Five distinct damaging spells in one fight","Common"},
 {"spelltypes10","Deep Spellbook","spelltypes","min",10,"Ten distinct damaging spells in one fight","Rare"},
 {"spelltypes15","Full Arsenal","spelltypes","min",15,"Fifteen distinct damaging spells in one fight","Epic"},
 {"peakint3","Cast Cancellation Service","peakinterrupts","min",3,"Three interrupts in a single fight","Rare"},
 {"peakint5","Nobody Speaks","peakinterrupts","min",5,"Five interrupts in a single fight","Epic"},
 {"peakdisp3","Emergency Cleanup","peakdispels","min",3,"Three dispels in a single fight","Rare"},
 {"peakdisp5","Super Scrubber","peakdispels","min",5,"Five dispels in a single fight","Epic"},
 {"overkill1000","Adding Insult","overkill","min",1000,"At least 1,000 observed overkill damage","Common"},
 {"overkill10000","Excessive Force","overkill","min",10000,"At least 10,000 observed overkill damage","Rare"},
 {"overkill100000","Utter Annihilation","overkill","min",100000,"At least 100,000 observed overkill damage","Epic"},
 {"boss2","Two Down","bosses","group",2,"Two observed boss victories","Common"},
 {"boss4","Four Corners","bosses","group",4,"Four observed boss victories","Rare"},
 {"retry2","Persistence Pays","wipes","group",2,"Two failed encounter attempts observed","Rare"},
 {"retry3","Never Say Die","wipes","group",3,"Three failed encounter attempts observed","Epic"}
}) do add(unpack(r)) end
A.count=#rules
local combos={balanced={"damage","healing","interrupts"},support={"healing","dispels"},bulwark={"absorbs","damage"},cleaner={"dispels","interrupts"},back={"deaths","pulls"}}
local function value(p,m) return p.stats and p.stats[m] end
function A.evaluate(run)
  local out={}
  for _,r in ipairs(rules) do
    local highest=0; local winners={}
    if r.kind=="group" then
      if (run[r.metric] or 0)>=r.target then out[#out+1]={id=r.id,title=r.title,name="Entire party",desc=r.desc,value=run[r.metric],rarity=r.rarity,group=true} end
    else
      for id,p in pairs(run.players) do
        local v=value(p,r.metric); local yes=false
        if r.kind=="combo" then yes=true; for _,m in ipairs(combos[r.id]) do if not value(p,m) or value(p,m)<=0 then yes=false end end
        elseif r.kind=="min" then yes=v and v>=r.target
        elseif r.kind=="top" and v and v>0 then
          if v>highest then highest=v; winners={} end
          if v==highest then yes=true end
        end
        if yes then winners[#winners+1]={id=r.id,title=r.title,name=p.name,player=id,desc=r.desc,value=v,rarity=r.rarity,class=p.class,metric=r.metric,kind=r.kind} end
      end
      table.sort(winners,function(a,b) return a.name<b.name end)
      for _,w in ipairs(winners) do out[#out+1]=w end
    end
  end
  return out
end
function A.feature(all,seed)
  local order={}; for i,a in ipairs(all) do order[i]=a end
  local weight={Common=1,Rare=2,Epic=3}; local function rank(a) return (weight[a.rarity] or 1)*10+(a.kind=="top" and 4 or 0) end
  table.sort(order,function(a,b) if rank(a)~=rank(b) then return rank(a)>rank(b) end; local x=a.id..a.name; local y=b.id..b.name; return x<y end)
  local chosen,people,keys,used={}, {},{},{}
  -- First pass: one trophy per person; then diversify categories, up to nine cards.
  local function select(a,i)
    chosen[#chosen+1]=a; people[a.player or "group"]=true; keys[a.metric or a.id]=true; used[i]=true
  end
  for i,a in ipairs(order) do if #chosen<9 and not people[a.player or "group"] then select(a,i) end end
  if #order>0 then
    for k=1,#order do local i=((k+(seed or 0)-1)%#order)+1; local a=order[i]; if #chosen<9 and not used[i] and not keys[a.metric or a.id] then select(a,i) end end
    for i,a in ipairs(order) do if #chosen<9 and not used[i] then select(a,i) end end
  end
  return chosen
end
