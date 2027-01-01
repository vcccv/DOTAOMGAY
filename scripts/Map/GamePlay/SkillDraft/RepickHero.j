function ZCO takes nothing returns boolean
	local unit trigUnit
	if GUV then
		call InterfaceErrorForPlayer(GetTriggerPlayer(), GetObjectName('n030'))
		return false
	endif
	if IY == false then
		if Mode__SingleDraft == false and Mode__RandomDraft2 == false and V4 == false then
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, "-repick " + GetObjectName('n05B'))
		endif
		return false
	endif
	if (KS[GetPlayerId(GetTriggerPlayer())]) or(PlayerHeroes[GetPlayerId(GetTriggerPlayer())]== null) then
		return false
	endif
	if Mode__DeathMatch then
		return false
	endif
	if (Z3) then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n050'))
		return false
	endif
	if (GetPlayerState(GetTriggerPlayer(), PLAYER_STATE_RESOURCE_GOLD)< GT) or(GetPlayerState(GetTriggerPlayer(), PLAYER_STATE_RESOURCE_GOLD)< 400 and(Mode__AllPick or Mode__SingleDraft) and FT[GetPlayerId(GetTriggerPlayer())]) then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n059'))
		return false
	endif
	if GetPlayerState(GetTriggerPlayer(), PLAYER_STATE_RESOURCE_GOLD)< 250 and Mode__AllPick then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n05U'))
		return false
	endif
	set trigUnit = PlayerHeroes[GetPlayerId(GetTriggerPlayer())]
	if GetUnitState(trigUnit, UNIT_STATE_MANA) != GetUnitState(trigUnit, UNIT_STATE_MAX_MANA) or GetWidgetLife(trigUnit) != GetUnitState(trigUnit, UNIT_STATE_MAX_LIFE) then
		set trigUnit = null
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n05J'))
		return false
	endif
	set trigUnit = null
	return true
endfunction
function ZDO takes nothing returns nothing
	local unit u = GetEnumUnit()
	local integer i = GetUnitTypeId(u)
	if (IsUnitType(u, UNIT_TYPE_HERO)) then
		if (GetUnitAbilityLevel(u,'Z234')> 0) then
			call ExecuteFunc("SpinWebOnCleanupAll")
		elseif GetUnitAbilityLevel(u,'Q231')> 0 then
			set VK = u
			call ExecuteFunc("W4X")
		elseif GetUnitAbilityLevel(u,'A0CY')> 0 then
			set VK = u
			call ExecuteFunc("GrowOnHeroCleanup")
		endif
		call DisplayTimedTextToAllPlayer(VNX(GetTriggerPlayer()), 10., GetObjectName('n05L') + " " + GetHeroName(u) + ".")
	endif
	if IsUnitSpiritBear(u) or GetUnitTypeId(u)=='o01X' then
		call RemoveUnit(u)
	endif
	set u = null
endfunction
function ZFO takes player p, integer i returns nothing
	local integer k = 1
	local integer h = GetHandleId(p)
	local integer playerIndex = GetPlayerId(p)
	if Mode__SingleDraft or Mode__MirrorDraft then
		set k = 1
		loop
			if LoadBoolean(HY, h, HeroListTypeId[k]) and DP[playerIndex * MAX_HERO_INDEX + k]and ZQ[k]== false and YQ[k]== false then
				call SetPlayerTechMaxAllowed(p, HeroListTypeId[k], 999)
			else
				call SetPlayerTechMaxAllowed(p, HeroListTypeId[k], 0)
			endif
			set k = k + 1
		exitwhen k > MAX_HERO_INDEX
		endloop
	endif
	if i == 0 then
		return
	endif
	set k = 1
	if i == 1 then
		loop
			call SetPlayerTechMaxAllowed(p, RangeHeroList[k], 0)
			set k = k + 1
		exitwhen k > RangeHeroMax
		endloop
	elseif i == 2 then
		loop
			call SetPlayerTechMaxAllowed(p, MeleeHeroList[k], 0)
			set k = k + 1
		exitwhen k > MeleeHeroMax
		endloop
	endif
endfunction
function ZGO takes nothing returns nothing
	if GetUnitTypeId(GetFilterUnit())=='ntav' then
		call UnitAddAbility(GetFilterUnit(),'A1HX')
		call ShowUnit(GetFilterUnit(), true)
	elseif GetUnitTypeId(GetFilterUnit())=='n12C' then
		if LocalPlayer== GetOwningPlayer(GetFilterUnit()) then
			call SetUnitVertexColor(GetFilterUnit(), 255, 255, 255, 255)
		endif
	endif
endfunction
function ZHO takes player p returns nothing
	local group g = AllocationGroup(103)
	call GroupEnumUnitsOfPlayer(g, p, Condition(function ZGO))
	call DeallocateGroup(g)
	set g = null
endfunction
function ZJO takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local group g = AllocationGroup(104)
	local integer ZKO
	local integer ZLO
	local location ZMO
	local integer X1X
	local integer loop_i
	local integer loop_max
	local unit ZPO
	local integer playerIndex = GetPlayerId(p)
	local location LIX = GetRectCenter(gg_rct_SentinelTavernCamera)
	local location LAX = GetRectCenter(gg_rct_ScourgeTavernCamera)
	local integer i = 0
	set Q2 = playerIndex
	set bj_groupEnumOwningPlayer = p
	call GroupEnumUnitsInRect(g, GetWorldBounds(), filterGetUnitsInRectOfPlayer)
	if (IsPlayerSentinel(p)) then
		set ZKO = 1
		set ZLO = VWV
		set ZMO = GetRectCenter(gg_rct_SentinelBuyArea)
	else
		set ZKO = VYV
		set ZLO = HeroTypeMaxCount
		set ZMO = GetRectCenter(gg_rct_ScourgeBuyArea)
	endif
	if Mode__AllRandom then
		if (GetRandomInt(1, 2) == 1) then
			set ZKO = 1
			set ZLO = VWV
		else
			set ZKO = VYV
			set ZLO = HeroTypeMaxCount
		endif
	endif
	if Mode__AllPick or Mode__SingleDraft then
		set GT = 0
	endif
	set ZPO =(LoadUnitHandle(HY,(GetHandleId(GetTriggerPlayer())), 147))
	if ZPO != null and GetUnitTypeId(ZPO)=='e00C' then
		call RemoveUnit(ZPO)
	endif
	call AdjustPlayerStateBJ(-1 * GT, p, PLAYER_STATE_RESOURCE_GOLD)
	if (Mode__AllPick or Mode__SingleDraft) and FT[GetPlayerId(GetTriggerPlayer())] then
		call AdjustPlayerStateBJ( -150, p, PLAYER_STATE_RESOURCE_GOLD)
	endif
	set KS[playerIndex] = true
	set IN[playerIndex] = false
	call ForGroup(g, function ZDO)
	set i = GetUnitPointValueByType(GetUnitTypeId(PlayerHeroes[playerIndex]))
	set YQ[i] = false
	set ZQ[i] = false
	set DP[playerIndex * MAX_HERO_INDEX + i] = false
	call EXRemoveHero(PlayerHeroes[playerIndex])
	set PlayerHeroTypeId[playerIndex] = 0
	set PlayerHeroes[GetPlayerId(GetTriggerPlayer())] = null
	if Mode__AllPick or Mode__SingleDraft or Mode__MirrorDraft then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 60, GetObjectName('n05Y'))
		if Mode__AllPick or Mode__SingleDraft or Mode__MirrorDraft then
			set loop_i = 1
			set loop_max = HeroTypeMaxCount
		endif
		call YCE(p)
		if IsPlayerSentinel(p) then
			call PanCameraToTimedLocForPlayer(p, LIX, 0)
		else
			call PanCameraToTimedLocForPlayer(p, LAX, 0)
		endif
		if Mode__SingleDraft or Mode__MirrorDraft then
			call ZHO(p)
		endif
		loop
		exitwhen loop_i > loop_max
			if Mode__AllPick then
				if ZQ[loop_i]== false then
					call SetPlayerTechMaxAllowed(p, HeroListTypeId[loop_i], 999)
				else
					call SetPlayerTechMaxAllowed(p, HeroListTypeId[loop_i], 0)
				endif
			elseif Mode__SingleDraft or Mode__MirrorDraft then
				if DP[playerIndex * MAX_HERO_INDEX + loop_i]and ZQ[loop_i]== false and YQ[loop_i]== false then
					call SetPlayerTechMaxAllowed(p, HeroListTypeId[loop_i], 999)
				else
					call SetPlayerTechMaxAllowed(p, HeroListTypeId[loop_i], 0)
				endif
			endif
			set loop_i = loop_i + 1
		endloop
		call ZFO(Player(playerIndex), PP[playerIndex])
		call RemoveLocation(LIX)
		call RemoveLocation(LAX)
		return
	endif
	loop
		set X1X = GetRandomInt(ZKO, ZLO)
		if (ZQ[X1X]== false) then
			set YQ[X1X] = true
			set ZQ[X1X] = true
			set PlayerHeroes[playerIndex] = CreateUnitAtLoc(p, HeroListTypeId[X1X], ZMO, bj_UNIT_FACING)
			set PlayerHeroTypeId[playerIndex] = HeroListTypeId[X1X]
			call XSX(HeroListTypeId[X1X])
		endif
	exitwhen PlayerHeroes[playerIndex]!= null
	endloop
	call DeallocateGroup(g)
	call RemoveLocation(ZMO)
	call RemoveLocation(LIX)
	call RemoveLocation(LAX)
	set ZPO = null
	set ZMO = null
	set LIX = null
	set LAX = null
endfunction
function UBO takes nothing returns nothing
	if ZCO() then
		call ZJO()
	endif
endfunction
