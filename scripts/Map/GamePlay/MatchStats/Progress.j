function GCO takes nothing returns nothing
	local integer i = 1
	local integer id
	loop
	exitwhen i > 5
		set id = GetPlayerId(SentinelPlayers[i])
		call StoreDrCacheData("CSK" + I2S(id), PlayerCreepLastHitCount[id])
		call StoreDrCacheData("ConvertSkillData" + I2S(id), PlayerCreepDenyCount[id])
		call StoreDrCacheData("NK" + I2S(id),(LoadInteger(HY,(400 + id), 79)))
		set id = GetPlayerId(ScourgePlayers[i])
		call StoreDrCacheData("CSK" + I2S(id), PlayerCreepLastHitCount[id])
		call StoreDrCacheData("ConvertSkillData" + I2S(id), PlayerCreepDenyCount[id])
		call StoreDrCacheData("NK" + I2S(id),(LoadInteger(HY,(400 + id), 79)))
		set i = i + 1
	endloop
endfunction

function WorldTreeStoreLifeCache takes nothing returns boolean
	local real percent = GetWidgetLife(GetTriggerUnit())/ GetUnitState(GetTriggerUnit(), UNIT_STATE_MAX_LIFE)
	if percent < .75 and D0V == false then
		set D0V = true
		call StoreDrCacheData("Tree", 75)
	endif
	if percent < .5 and D_V == false then
		set D_V = true
		call StoreDrCacheData("Tree", 50)
	endif
	if percent < .25 and DZV == false then
		set DZV = true
		call StoreDrCacheData("Tree", 25)
	endif
	if percent < .1 and DYV == false then
		set DYV = true
		call StoreDrCacheData("Tree", 10)
	endif
	return false
endfunction
function FrozenThroneStoreLifeCache takes nothing returns boolean
	local real percent = GetWidgetLife(GetTriggerUnit())/ GetUnitState(GetTriggerUnit(), UNIT_STATE_MAX_LIFE)
	if percent < .75 and DWV == false then
		set DWV = true
		call StoreDrCacheData("Throne", 75)
	endif
	if percent < .5 and DUV == false then
		set DUV = true
		call StoreDrCacheData("Throne", 50)
	endif
	if percent < .25 and DTV == false then
		set DTV = true
		call StoreDrCacheData("Throne", 25)
	endif
	if percent < .1 and DSV == false then
		set DSV = true
		call StoreDrCacheData("Throne", 10)
	endif
	return false
endfunction
