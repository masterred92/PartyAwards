std = "lua51"
max_line_length = false
exclude_files = { "tests/**", ".release/**", ".lua/**", ".luarocks/**" }
-- Our own globals.
globals = { "PartyAwardsDB", "SLASH_PARTYAWARDS1", "SLASH_PARTYAWARDS2", "SlashCmdList" }
-- WoW API.
read_globals = { "C_ChatInfo", "C_DamageMeter", "C_QuestLog", "C_Timer", "CreateFrame", "Enum", "GetInstanceInfo", "GetNumSubgroupMembers", "InCombatLockdown", "IsInGroup", "UIParent", "UnitClass", "UnitFullName", "UnitGUID", "UnitName", "date", "issecretvalue", "time" }
-- Intentional: empty branch skips spell-ID metadata; tabs/a are reserved locals.
ignore = { "542", "241/tabs", "211/a" }
