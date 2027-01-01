function CQO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit CSO =(LoadUnitHandle(HY, h, 134))
	if GetTriggerEventId() == EVENT_UNIT_DEATH then
		call DestroyEffect((LoadEffectHandle(HY, h, 32)))
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		call UnitRemoveAbility(CSO,'A17R')
		call UnitRemoveAbility(CSO,'A24F')
		call DestroyEffect((LoadEffectHandle(HY, h, 32)))
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set CSO = null
	return false
endfunction
function CTO takes nothing returns boolean
	return((IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) and GetWidgetLife(GetFilterUnit())> .5 and IsUnitAlly(GetFilterUnit(), DJV) and GetOwningPlayer(GetFilterUnit()) != NEUTRAL_PASSIVE_PLAYER and GetUnitTypeId(GetFilterUnit())!='ncop' and GetUnitTypeId(GetFilterUnit())!='n0FJ' and GetUnitTypeId(GetFilterUnit())!='n0FI' and GetUnitTypeId(GetFilterUnit())!='n0F6' and GetUnitTypeId(GetFilterUnit())!='n0FH'))
endfunction
function CUO takes nothing returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local unit CSO = GetEnumUnit()
	local string s
	call UnitAddAbility(CSO,'A17R')
	call UnitAddAbility(CSO,'A24F')
	if IsPlayerSentinel(DJV) then
		set s = "effects\\GlyphSent.mdx"
	else
		set s = "effects\\GlyphScourge.mdx"
	endif
	call SaveEffectHandle(HY, h, 32,(AddSpecialEffectTarget(s, CSO, "origin")))
	call SaveUnitHandle(HY, h, 134,(CSO))
	call TriggerRegisterUnitEvent(t, CSO, EVENT_UNIT_DEATH)
	call TriggerRegisterTimerEvent(t, 4, false)
	call TriggerAddCondition(t, Condition(function CQO))
	set t = null
	set CSO = null
endfunction
function CWO takes unit u, player p returns nothing
	local integer i
	local integer x = 1
	if IsPlayerSentinel(p) then
		loop
		exitwhen x > 5
			set i = GetPlayerId(SentinelPlayers[x])
			if u != CirclesUnit[i] then
				call StartUnitAbilityCooldown(CirclesUnit[i], 'A141')
			endif
			set x = x + 1
		endloop
	else
		loop
		exitwhen x > 5
			set i = GetPlayerId(ScourgePlayers[x])
			if u != CirclesUnit[i] then
				call StartUnitAbilityCooldown(CirclesUnit[i], 'A141')
			endif
			set x = x + 1
		endloop
	endif
endfunction
function G8E takes nothing returns nothing
	local group g
	local unit u = GetTriggerUnit()
	local player p = GetOwningPlayer(u)
	if (IsPlayerSentinel(p) and DKV == false) or(IsPlayerSentinel(p) == false and DLV == false) then
		set g = AllocationGroup(34)
		set DJV = p
		call GroupEnumUnitsInRange(g, 0, 0, 12000, Condition(function CTO))
		call ForGroup(g, function CUO)
		call DeallocateGroup(g)
		if IsPlayerSentinel(p) then
			set DKV = true
			call CWO(u, p)
			set DKV = false
		else
			set DLV = true
			call CWO(u, p)
			set DLV = false
		endif
		if (IsPlayerAlly(p, LocalPlayer) or(GameHasObservers and IsPlayerObserverEx(LocalPlayer))) and p != LocalPlayer then
			call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 5, PlayerColorHex[GetPlayerId(p)] + PlayersName[GetPlayerId((p))] + "|r 开启了防御符文")
		endif
	endif
	set g = null
	set u = null
	set p = null
endfunction
