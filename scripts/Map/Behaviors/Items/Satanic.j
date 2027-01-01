function G_E takes nothing returns nothing
	call UnitAddAbilityToTimed(GetTriggerUnit(),'A1CN', 1, 4, 0)
endfunction
function GWE takes nothing returns nothing
	local unit u = GetSpellTargetUnit()
	local integer h
	local integer pid = GetPlayerId(GetOwningPlayer(GetTriggerUnit()))
	if IsPlayerSentinel(Player(pid)) then
		call UnitShareVision(u, ScourgePlayers[0], false)
		call UnitShareVision(u, ScourgePlayers[1], false)
		call UnitShareVision(u, ScourgePlayers[2], false)
		call UnitShareVision(u, ScourgePlayers[3], false)
		call UnitShareVision(u, ScourgePlayers[4], false)
		call UnitShareVision(u, ScourgePlayers[5], false)
	else
		call UnitShareVision(u, SentinelPlayers[0], false)
		call UnitShareVision(u, SentinelPlayers[1], false)
		call UnitShareVision(u, SentinelPlayers[2], false)
		call UnitShareVision(u, SentinelPlayers[3], false)
		call UnitShareVision(u, SentinelPlayers[4], false)
		call UnitShareVision(u, SentinelPlayers[5], false)
	endif
	call UnitAddAbility(u,'ACrk')
	call I8X(u)
	call SetWidgetLife(u, 99999)
	set h = GetHandleId(GetTriggerUnit())
	call KillUnit(LoadUnitHandle(ObjectHashTable, h,'ACch'))
	call SaveUnitHandle(ObjectHashTable, h,'ACch', u)
	if GetUnitState(u, UNIT_STATE_MAX_LIFE)< 1400 then
		call UnitAddMaxLife(u, R2I( 1400-GetUnitState(u, UNIT_STATE_MAX_LIFE)))
	endif
	set u = null
endfunction
