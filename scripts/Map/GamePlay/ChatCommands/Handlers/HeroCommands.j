function NXX takes nothing returns nothing
	local integer pid = GetPlayerId(GetTriggerPlayer())
	local integer i = 1
	local integer level
	local unit u = PlayerHeroes[pid]
	if u != null and UnitAlive(u) then
		loop
			set level = GetUnitAbilityLevel(u, PassiveSkill_Learned[i])
			if level == 0 then
				set level = GetUnitAbilityLevel(u, PassiveSkill_Show[i])
			endif
			if level == 0 and(GetUnitAbilityLevel(u, PassiveSkill_Real[i])> 0 or GetUnitAbilityLevel(u, PassiveSkill_SpellBook[i])> 0) then
				call UnitRemoveAbility(u, PassiveSkill_Real[i])
				call UnitRemoveAbility(u, PassiveSkill_SpellBook[i])
				call UnitRemoveAbility(u, PassiveSkill_Buff[i])
				call UnitRemoveAbility(u, PassiveSkill_Show[i])
			endif
			set i = i + 1
		exitwhen i > PassiveAbilityMaxCount
		endloop
	endif
	set u = null
endfunction

function TPO takes nothing returns nothing
	call RemoveUnit(GetEnumUnit())
endfunction
function TQO takes nothing returns nothing
	local group g
	if bj_isSinglePlayer then
		set g = AllocationGroup(83)
		call GroupEnumUnitsSelected(g, GetTriggerPlayer(), null)
		call ForGroup(g, function TPO)
		call DeallocateGroup(g)
	endif
	set g = null
endfunction

function TUO takes nothing returns nothing
	local integer pid = GetPlayerId(GetTriggerPlayer())
	local unit u = PlayerHeroes[pid]
	if (u != null and UnitAlive(u)) then
		if GetUnitAbilityLevel(u,ATTRIBUTESHIFT_STRENGTH_GAIN_ABILITY_ID)> 0 then
			call SetPlayerAbilityAvailable(Player(pid),ATTRIBUTESHIFT_STRENGTH_GAIN_ABILITY_ID, XA[pid])
			call SetPlayerAbilityAvailable(Player(pid),ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID, XA[pid])
			set XA[pid] = not XA[pid]
		else
			call InterfaceErrorForPlayer(GetTriggerPlayer(), "你没有属性转换")
		endif
	else
		call InterfaceErrorForPlayer(GetTriggerPlayer(), "你没有英雄")
	endif
	set u = null
endfunction
function TWO takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local integer i = 1
	if IsPlayerScourge(p) then
		set i = 7
	endif
	call SetPlayerAlliance(Player(i + 0), p, ALLIANCE_SHARED_ADVANCED_CONTROL, not GetPlayerAlliance(Player(i + 0), p, ALLIANCE_SHARED_ADVANCED_CONTROL))
	call SetPlayerAlliance(Player(i + 1), p, ALLIANCE_SHARED_ADVANCED_CONTROL, not GetPlayerAlliance(Player(i + 1), p, ALLIANCE_SHARED_ADVANCED_CONTROL))
	call SetPlayerAlliance(Player(i + 2), p, ALLIANCE_SHARED_ADVANCED_CONTROL, not GetPlayerAlliance(Player(i + 2), p, ALLIANCE_SHARED_ADVANCED_CONTROL))
	call SetPlayerAlliance(Player(i + 3), p, ALLIANCE_SHARED_ADVANCED_CONTROL, not GetPlayerAlliance(Player(i + 3), p, ALLIANCE_SHARED_ADVANCED_CONTROL))
	call SetPlayerAlliance(Player(i + 4), p, ALLIANCE_SHARED_ADVANCED_CONTROL, not GetPlayerAlliance(Player(i + 4), p, ALLIANCE_SHARED_ADVANCED_CONTROL))
endfunction

function VER takes nothing returns boolean
	local integer VXR = GetUnitTypeId(PlayerHeroes[GetPlayerId(GetTriggerPlayer())])
	return(VXR =='U008' or VXR =='U007' or VXR =='Hlgr' or VXR =='Eevi' or VXR =='Ekee') and(RectContainsUnit(gg_rct_SentinelFountainOfLifeRange, PlayerHeroes[GetPlayerId(GetTriggerPlayer())]) or RectContainsUnit(gg_rct_ScourgeFountainOfLifeRange, PlayerHeroes[GetPlayerId(GetTriggerPlayer())]))
endfunction
function VOR takes nothing returns nothing
	local unit trigUnit = PlayerHeroes[GetPlayerId(GetTriggerPlayer())]
	call UnitAddAbility(trigUnit, 'A0FI')
	call IssueImmediateOrderById(trigUnit, 852663)
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 120., "|c00ff0303" + GetObjectName('n08I') + " " + GetHeroName(GetEnumUnit()) + ". " + GetObjectName('n08J') + "|r")
	set trigUnit = null
endfunction
function VRR takes nothing returns nothing
	if VER() then
		call VOR()
	endif
endfunction
function VIR takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit trigUnit =(LoadUnitHandle(HY, h, 14))
	local integer count = GetTriggerEvalCount(t)
	local real x
	local real y
	if GetTriggerEventId() == EVENT_WIDGET_DEATH or count > 60 then
		if ((LoadInteger(HY,(GetHandleId((trigUnit))),(4259))) == 1) == false then
			if IsPlayerSentinel(GetOwningPlayer(trigUnit)) then
				set x = GetRectCenterX(gg_rct_SentinelRevivalPoint)
				set y = GetRectCenterY(gg_rct_SentinelRevivalPoint)
			else
				set x = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
				set y = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
			endif
			call SetUnitPosition(trigUnit, x, y)
			call PauseUnit(trigUnit, false)
			call ShowUnit(trigUnit, true)
		endif
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		call PauseUnit(trigUnit, true)
	endif
	set t = null
	set trigUnit = null
	return false
endfunction
function VAR takes player p returns nothing
	local unit trigUnit = PlayerHeroes[GetPlayerId(p)]
	local trigger t
	if IsUnitDeath(trigUnit) == false then
		set t = CreateTrigger()
		call DisplayTimedTextToPlayer(p, 0, 0, 30., GetObjectName('n08K'))
		call UnitRemoveBuffs(trigUnit, true, false)
		call UnitRemoveAbility(trigUnit,'Bcyc')
		call UnitRemoveAbility(trigUnit,'Bcy2')
		call UnitRemoveAbility(trigUnit,'B02J')
		call UnitRemoveAbility(trigUnit,'BUsp')
		call UnitRemoveAbility(trigUnit,'Bust')
		call UnitRemoveAbility(trigUnit,'B02F')
		call PauseUnit(trigUnit, true)
		call TriggerRegisterTimerEvent(t, 1, true)
		call TriggerRegisterDeathEvent(t, trigUnit)
		call TriggerAddCondition(t, Condition(function VIR))
		call SaveUnitHandle(HY,(GetHandleId(t)), 14,(trigUnit))
	endif
	set p = null
	set trigUnit = null
	set t = null
endfunction
function VNR takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local player p =(LoadPlayerHandle(HY, h, 54))
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	if GetTriggerEventId() != EVENT_UNIT_DAMAGED then
		call VAR(p)
	endif
	set t = null
	set p = null
	return false
endfunction
function VBR takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local unit trigUnit = PlayerHeroes[GetPlayerId(p)]
	local trigger t
	if IsUnitDeath(trigUnit) == false then
		set t = CreateTrigger()
		call TriggerRegisterTimerEvent(t, 3.5, false)
		call TriggerRegisterUnitEvent(t, trigUnit, EVENT_UNIT_DAMAGED)
		call TriggerAddCondition(t, Condition(function VNR))
		call SavePlayerHandle(HY,(GetHandleId(t)), 54,(p))
	endif
	set p = null
	set trigUnit = null
	set t = null
endfunction

function VKR takes nothing returns nothing
	call SaveBoolean(HY, GetHandleId(GetTriggerPlayer()), 139, true)
	call GetSetupText(GetObjectName('n08R'), true)
	//call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n08R'))
endfunction
function VLR takes nothing returns nothing
	call SaveBoolean(HY, GetHandleId(GetTriggerPlayer()), 139, false)
	call GetSetupText(GetObjectName('n08R'), false)
	//call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n08O'))
endfunction
function VMR takes nothing returns nothing
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10., "   " + GetObjectName('n08P') + " " + I2S(PlayerCreepLastHitCount[GetPlayerId(GetTriggerPlayer())]) + " " + GetObjectName('n08Q') + " " + I2S(PlayerCreepDenyCount[GetPlayerId(GetTriggerPlayer())]) + " " + GetObjectName('n08S') + " " + I2S(PlayerNeutralCreepDenyCount[GetPlayerId(GetTriggerPlayer())]))
endfunction
function VPR takes nothing returns nothing
	local integer x = GetPlayerId(GetTriggerPlayer())
	if (GetEventPlayerChatString() == "-cson") then
		set PlayerShowKDA[x] = true
		set F6V[x] = true
	else
		set PlayerShowKDA[x] = false
		set F6V[x] = false
	endif
endfunction
function Set_Disableselection takes player p returns nothing
	//call Set_CheckBox_Nothing(p, 7, false)
	set IsPlayerAutoSelectSummoned[GetPlayerId(p)] = false
	call DisplayTimedTextToPlayer(p, 0, 0, 5, GetObjectName('n0JZ'))
endfunction
function VQR takes nothing returns nothing
	call Set_Disableselection(GetTriggerPlayer())
endfunction
function Set_Enableselection takes player p returns nothing
	//call Set_CheckBox_Nothing(p, 7, true)
	set IsPlayerAutoSelectSummoned[GetPlayerId(p)] = true
	call DisplayTimedTextToPlayer(p, 0, 0, 5, GetObjectName('n0K0'))
endfunction
function VSR takes nothing returns nothing
	call Set_Enableselection(GetTriggerPlayer())
endfunction
function VTR takes nothing returns nothing
	local integer i = 0
	local integer id = GetPlayerId(GetTriggerPlayer())
	local integer count = 0
	local integer VUR = 0
	local player p
	if F1V == false or Mode__SwitchOn == false then
		return
	endif
	if F3V + 90 <(GetGameTime()) then
		loop
		exitwhen i > 15
			set F2V[i] = false
			set i = i + 1
		endloop
	endif
	set F3V =(GetGameTime()) + 90
	set F2V[id] = true
	set i = 0
	loop
	exitwhen i > 15
		if IsPlayerSentinel(GetTriggerPlayer()) then
			if IsPlayerSentinel(Player(i)) and IsPlayerPlaying(Player(i)) then
				set VUR = VUR + 1
				if F2V[i] then
					set count = count + 1
				endif
			endif
		else
			if IsPlayerScourge(Player(i)) and IsPlayerPlaying(Player(i)) then
				set VUR = VUR + 1
				if F2V[i] then
					set count = count + 1
				endif
			endif
		endif
		set i = i + 1
	endloop
	if count * 2 > VUR then
		if IsPlayerSentinel(GetTriggerPlayer()) then
			set i = 0
			loop
			exitwhen i > 5
				set p = SentinelPlayers[i]
				if EJV[GetPlayerId(p)]and F0V[GetPlayerId(p)]== false then
					call DisplayTimedTextToAllPlayer(SentinelForce, 10, GetObjectName('n0KD') + " " +(PlayersName[GetPlayerId((p))]))
					call C2X(p)
					set F0V[GetPlayerId(p)] = true
				endif
				set i = i + 1
			endloop
		else
			set i = 0
			loop
			exitwhen i > 5
				set p = ScourgePlayers[i]
				if EJV[GetPlayerId(p)]and F0V[GetPlayerId(p)]== false then
					call DisplayTimedTextToAllPlayer(ScourgeForce, 10, GetObjectName('n0KD') + " " +(PlayersName[GetPlayerId((p))]))
					call C2X(p)
					set F0V[GetPlayerId(p)] = true
				endif
				set i = i + 1
			endloop
		endif
	else
		if IsPlayerSentinel(GetTriggerPlayer()) then
			call DisplayTimedTextToAllPlayer(SentinelForce, 10, GetObjectName('n0KB') + " " + I2S(count) + "/" + I2S(VUR) + " (" +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + ")")
		else
			call DisplayTimedTextToAllPlayer(ScourgeForce, 10, GetObjectName('n0KB') + " " + I2S(count) + "/" + I2S(VUR) + " (" +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + ")")
		endif
	endif
	set p = null
endfunction

function EMR takes nothing returns boolean
	return IsUnitCourier(GetFilterUnit()) and GetOwningPlayer(GetFilterUnit()) == GetTriggerPlayer()
endfunction
function EPR takes nothing returns nothing
	local group g = AllocationGroup(108)
	call GroupEnumUnitsInRange(g, 0, 0, 12000, Condition(function EMR))
	call DeallocateGroup(g)
	set g = null
endfunction

function XWR takes nothing returns nothing
	call SetUnitAnimation(PlayerHeroes[GetPlayerId(GetTriggerPlayer())], "sleep")
endfunction
function XYR takes nothing returns nothing
	call SetUnitAnimationByIndex(PlayerHeroes[GetPlayerId(GetTriggerPlayer())], 23)
endfunction
