function P8X takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	set IsChooseHeroEnd = true
	call DestroyTrigger(t)
	call DestroyFogModifier(CreateFogModifierRadius(SentinelPlayers[0], FOG_OF_WAR_MASKED,-6950, 6750, 700, false, false))
	call DestroyFogModifier(CreateFogModifierRadius(ScourgePlayers[0], FOG_OF_WAR_MASKED,-6950, 6750, 700, false, false))
	set t = null
	return false
endfunction


function QEX takes nothing returns boolean
	if GetUnitTypeId(GetFilterUnit())=='n00C' then
		call KillUnit(GetFilterUnit())
	endif
	return false
endfunction
function KillPlayerAllZoneIndicator takes player p returns nothing
	local group g = AllocationGroup(9)
	call GroupEnumUnitsOfPlayer(g, p, Condition(function QEX))
	call DeallocateGroup(g)
	set g = null
endfunction
function QOX takes nothing returns boolean
	return GetUnitTypeId(GetFilterUnit())=='ncop'
endfunction
function QRX takes nothing returns nothing
	if Mode__SingleDraft then
		call UnitRemoveAbility(CirclesUnit[GetPlayerId(GetOwningPlayer(GetEnumUnit()))],'A14F')
		call UnitRemoveAbility(CirclesUnit[GetPlayerId(GetOwningPlayer(GetEnumUnit()))],'A14E')
		//call UnitRemoveAbility(CirclesUnit[GetPlayerId(GetOwningPlayer(GetEnumUnit()))],'A14H')
	endif
	if GetUnitAbilityLevel(GetEnumUnit(),'A0I4') == 0 then
		call UnitAddAbility(GetEnumUnit(),'A0I4')
	endif
endfunction
function EnableCircle takes player p returns nothing
	local group g = AllocationGroup(10)
	call GroupEnumUnitsOfPlayer(g, p, Condition(function QOX))
	call ForGroup(g, function QRX)
	call DeallocateGroup(g)
	set g = null
endfunction
