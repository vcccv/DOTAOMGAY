function ZTO takes nothing returns nothing
	if GetUnitTypeId(GetEnumUnit())=='n004' then
		call RemoveUnit(GetEnumUnit())
	endif
	if GetUnitTypeId(GetEnumUnit())=='o003' then
		call RemoveUnit(GetEnumUnit())
	endif
endfunction

function ZTJ takes nothing returns nothing
	local integer h = GetHandleId(GetExpiredTimer())
	set TempPlayer = LoadPlayerHandle(HY, h, 0)
	call ExecuteFunc("Reset_Ability")
	set TempPlayer = LoadPlayerHandle(HY, h, 1)
	call ExecuteFunc("Reset_Ability")
	call DestroyTimerAndFlushHT_HY(GetExpiredTimer())
endfunction

function ZTQ takes player p1, player p2 returns nothing
	local integer h = TimerStartSingle(0.5, function ZTJ)
	call SavePlayerHandle(HY, h, 0, p1)
	call SavePlayerHandle(HY, h, 1, p2)
endfunction

function PlayerSwap takes player p1, player p2 returns nothing
	local integer h1 = GetHandleId(p1)
	local integer h2 = GetHandleId(p2)
	local integer id1 = GetPlayerId(p1)
	local integer id2 = GetPlayerId(p2)
	local integer pidd = id1 -id2
	local unit u1
	local unit u2
	local unit u3
	local integer i = 0
	local integer h
	local integer k
	local integer j
	set TempPlayer = p1
	call ExecuteFunc("Reset_Ability")
	set TempPlayer = p2
	call ExecuteFunc("Reset_Ability")
	call ZTQ(p1, p2)
	loop
	exitwhen not HaveSavedHandle(OtherHashTable, h1, 32 + i)
		set u1 = LoadUnitHandle(OtherHashTable, h1, 32 + i)
		set u2 = LoadUnitHandle(OtherHashTable, h2, 32 + i)
		call SetUnitOwner(u1, p2, true)
		call SetUnitOwner(u2, p1, true)
		if LocalPlayer== p2 then
			call SetUnitScale(u1, 0.5, 0.5, 0.5)
			call SetUnitScale(u2, 0.3, 0.3, 0.3)
		elseif LocalPlayer== p1 then
			call SetUnitScale(u2, 0.5, 0.5, 0.5)
			call SetUnitScale(u1, 0.3, 0.3, 0.3)
		endif
		set u1 = LoadUnitHandle(OtherHashTable, h1, 32 + i)
		call SaveUnitHandle(OtherHashTable, h1, 32 + i, LoadUnitHandle(OtherHashTable, h2, 32 + i))
		call SaveUnitHandle(OtherHashTable, h2, 32 + i, u1)
		set u2 = u1
		set u1 = LoadUnitHandle(OtherHashTable, h1, 32 + i)
		set h = GetHandleId(u2)
		set u3 = LoadUnitHandle(HY, h, 32 + i)
		call SetUnitPosition(u3, GetUnitX(u1), GetUnitY(u1))
		set h = GetHandleId(u1)
		set u3 = LoadUnitHandle(HY, h, 32 + i)
		call SetUnitPosition(u3, GetUnitX(u2), GetUnitY(u2))
		call SaveUnitHandle(HY, GetHandleId(u1), 32 + i, LoadUnitHandle(HY, GetHandleId(u2), 32 + i))
		call SaveUnitHandle(HY, GetHandleId(u2), 32 + i, u3)
		set i = i + 1
	endloop
	call SelectUnitForPlayerSingle(LoadUnitHandle(OtherHashTable, h1, 32), p1)
	call SelectUnitForPlayerSingle(LoadUnitHandle(OtherHashTable, h2, 32), p2)
	set i = LoadInteger(OtherHashTable, h1, 32)
	loop
		set k = LoadInteger(HY, h1,'hrpl'+ i)
		set j = LoadInteger(HY, h2,'hrpl'+ i)
		call RemoveSavedBoolean(HY, h1, k)
		call RemoveSavedBoolean(HY, h2, j)
		set DP[LoadInteger(HY, h1,'bapl'+ i) + GetPlayerId(p1)* MAX_HERO_INDEX] = false
		set DP[LoadInteger(HY, h2,'bapl'+ i) + GetPlayerId(p2)* MAX_HERO_INDEX] = false
		set i = i -1
	exitwhen i < 0
	endloop
	set i = LoadInteger(OtherHashTable, h1, 32)
	loop
		set k = LoadInteger(HY, h1,'hrpl'+ i)
		set j = LoadInteger(HY, h2,'hrpl'+ i)
		call SaveBoolean(HY, h2, k, true)
		call SaveBoolean(HY, h1, j, true)
		set id1 = LoadInteger(HY, h1,'bapl'+ i)
		set id2 = LoadInteger(HY, h2,'bapl'+ i)
		set DP[id1 + GetPlayerId(p2)* MAX_HERO_INDEX] = true
		set DP[id2 + GetPlayerId(p1)* MAX_HERO_INDEX] = true
		call SaveInteger(HY, h1,'hrpl'+ i, j)
		call SaveInteger(HY, h2,'hrpl'+ i, k)
		call SaveInteger(HY, h1,'bapl'+ i, id2)
		call SaveInteger(HY, h2,'bapl'+ i, id1)
		set i = i -1
	exitwhen i < 0
	endloop
	set u3 = null
	set u2 = null
	set u1 = null
endfunction
function ZUO takes unit u1, unit u2, player p1, player p2 returns nothing
	local unit d= null
	local group g = null
	local item NKO = null
	local integer ZZO
	local integer i = 1
	local integer array Z_O
	if u1 == null and u2 == null then
		set d = null
		call PlayerSwap(p1, p2)
		call FlushChildHashtable(HY, 800 + GetPlayerId(p2))
		call FlushChildHashtable(HY, 800 + GetPlayerId(p1))
		return
	endif
	set d = CreateUnit(p1,'e01F', 0, 0, 0)
	if FT[GetPlayerId(p1)] then
		if GetPlayerState(p1, PLAYER_STATE_RESOURCE_GOLD)< 100 then
			return
		endif
	endif
	if FT[GetPlayerId(p2)] then
		if GetPlayerState(p2, PLAYER_STATE_RESOURCE_GOLD)< 100 then
			return
		endif
	endif
	if FT[GetPlayerId(p1)]and KS[GetPlayerId(p1)]== false and TF[GetPlayerId(p1)]== 0 then
		set TF[GetPlayerId(p1)] = 1
		call SetPlayerState(p1, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p1, PLAYER_STATE_RESOURCE_GOLD)- 100 )
	endif
	if FT[GetPlayerId(p2)]and KS[GetPlayerId(p2)]== false and TF[GetPlayerId(p2)]== 0 then
		set TF[GetPlayerId(p2)] = 1
		call SetPlayerState(p2, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p2, PLAYER_STATE_RESOURCE_GOLD)- 100 )
	endif
	set ZZO = PlayersReliableGold[GetPlayerId(p1)]
	set PlayersReliableGold[GetPlayerId(p1)] = PlayersReliableGold[GetPlayerId(p2)]
	set PlayersReliableGold[GetPlayerId(p2)] = ZZO
	call DisableTrigger(UnitManipulatItemTrig)
	if GetUnitAbilityLevel(u1,'A03E')> 0 then
		set IM = u1
		set AM = u2
		call ExecuteFunc("Z0O")
	elseif GetUnitAbilityLevel(u2,'A03E')> 0 then
		set IM = u2
		set AM = u1
		call ExecuteFunc("Z0O")
	endif
	if GetUnitAbilityLevel(u1,'A0CY')> 0 then
		set IM = u1
		set AM = u2
		call ExecuteFunc("GrowOnHeroSwap")
	endif
	if GetUnitAbilityLevel(u2,'A0CY')> 0 then
		set IM = u2
		set AM = u1
		call ExecuteFunc("GrowOnHeroSwap")
	endif
	call FlushChildHashtable(HY,(800 + GetPlayerId(GetOwningPlayer(u1))))
	call FlushChildHashtable(HY,(800 + GetPlayerId(GetOwningPlayer(u2))))
	set g = AllocationGroup(105)
	set bj_groupEnumOwningPlayer = p1
	call GroupEnumUnitsInRect(g, GetWorldBounds(), filterGetUnitsInRectOfPlayer)
	call ForGroup(g, function ZTO)
	call DeallocateGroup(g)
	set g = AllocationGroup(106)
	set bj_groupEnumOwningPlayer = p2
	call GroupEnumUnitsInRect(g, GetWorldBounds(), filterGetUnitsInRectOfPlayer)
	call ForGroup(g, function ZTO)
	call DeallocateGroup(g)
	call SetUnitOwner(u2, p1, true)
	call SetUnitOwner(u1, p2, true)
	set PlayerHeroes[GetPlayerId(p1)] = u2
	set PlayerHeroTypeId[GetPlayerId(p1)] = GetUnitTypeId(u2)
	call SaveInteger(HY, GetPlayerId(p1),'hHid', GetUnitPointValue(u2))
	set PlayerHeroes[GetPlayerId(p2)] = u1
	call SaveInteger(HY, GetPlayerId(p2),'hHid', GetUnitPointValue(u1))
	set PlayerHeroTypeId[GetPlayerId(p2)] = GetUnitTypeId(u1)
	call SetPlayerName(p1,(PlayersName[GetPlayerId((p1))]) + " (" + GetHeroName(PlayerHeroes[GetPlayerId(p1)]) + ")")
	call SetPlayerName(p2,(PlayersName[GetPlayerId((p2))]) + " (" + GetHeroName(PlayerHeroes[GetPlayerId(p2)]) + ")")
	call UnitAddItem(d, UnitItemInSlot(u2, 0))
	call UnitAddItem(d, UnitItemInSlot(u2, 1))
	call UnitAddItem(d, UnitItemInSlot(u2, 2))
	call UnitAddItem(d, UnitItemInSlot(u2, 3))
	call UnitAddItem(d, UnitItemInSlot(u2, 4))
	call UnitAddItem(d, UnitItemInSlot(u2, 5))
	set NKO = UnitItemInSlot(u1, 0)
	if NKO != null then
		call SetItemPlayer(NKO, p1, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u2, NKO)
	endif
	set NKO = UnitItemInSlot(u1, 1)
	if NKO != null then
		call SetItemPlayer(NKO, p1, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u2, NKO)
	endif
	set NKO = UnitItemInSlot(u1, 2)
	if NKO != null then
		call SetItemPlayer(NKO, p1, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u2, NKO)
	endif
	set NKO = UnitItemInSlot(u1, 3)
	if NKO != null then
		call SetItemPlayer(NKO, p1, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u2, NKO)
	endif
	set NKO = UnitItemInSlot(u1, 4)
	if NKO != null then
		call SetItemPlayer(NKO, p1, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u2, NKO)
	endif
	set NKO = UnitItemInSlot(u1, 5)
	if NKO != null then
		call SetItemPlayer(NKO, p1, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u2, NKO)
	endif
	set NKO = UnitItemInSlot(d, 0)
	if NKO != null then
		call SetItemPlayer(NKO, p2, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u1, NKO)
	endif
	set NKO = UnitItemInSlot(d, 1)
	if NKO != null then
		call SetItemPlayer(NKO, p2, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u1, NKO)
	endif
	set NKO = UnitItemInSlot(d, 2)
	if NKO != null then
		call SetItemPlayer(NKO, p2, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u1, NKO)
	endif
	set NKO = UnitItemInSlot(d, 3)
	if NKO != null then
		call SetItemPlayer(NKO, p2, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u1, NKO)
	endif
	set NKO = UnitItemInSlot(d, 4)
	if NKO != null then
		call SetItemPlayer(NKO, p2, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u1, NKO)
	endif
	set NKO = UnitItemInSlot(d, 5)
	if NKO != null then
		call SetItemPlayer(NKO, p2, false)
		call SetItemUserData(NKO, 1)
		call UnitAddItem(u1, NKO)
	endif
	call RemoveUnit(d)
	call EnableTrigger(UnitManipulatItemTrig)
	call SetPlayerAbilityAvailableEx(p1, HeroSkill_Modify[PlayerSkillIndices[GetPlayerId(p2)* MAX_SKILL_SLOTS + 1]], false)
	call SetPlayerAbilityAvailableEx(p1, HeroSkill_Modify[PlayerSkillIndices[GetPlayerId(p2)* MAX_SKILL_SLOTS + 2]], false)
	call SetPlayerAbilityAvailableEx(p1, HeroSkill_Modify[PlayerSkillIndices[GetPlayerId(p2)* MAX_SKILL_SLOTS + 3]], false)
	call SetPlayerAbilityAvailableEx(p1, HeroSkill_Modify[PlayerSkillIndices[GetPlayerId(p2)* MAX_SKILL_SLOTS + 4]], false)
	call SetPlayerAbilityAvailableEx(p2, HeroSkill_Modify[PlayerSkillIndices[GetPlayerId(p1)* MAX_SKILL_SLOTS + 1]], false)
	call SetPlayerAbilityAvailableEx(p2, HeroSkill_Modify[PlayerSkillIndices[GetPlayerId(p1)* MAX_SKILL_SLOTS + 2]], false)
	call SetPlayerAbilityAvailableEx(p2, HeroSkill_Modify[PlayerSkillIndices[GetPlayerId(p1)* MAX_SKILL_SLOTS + 3]], false)
	call SetPlayerAbilityAvailableEx(p2, HeroSkill_Modify[PlayerSkillIndices[GetPlayerId(p1)* MAX_SKILL_SLOTS + 4]], false)
	loop
	exitwhen i > 4 + ExtraSkillsCount
		set Z_O[i] = PlayerSkillIndices[GetPlayerId(p1)* MAX_SKILL_SLOTS + i]
		set PlayerSkillIndices[GetPlayerId(p1)* MAX_SKILL_SLOTS + i] = PlayerSkillIndices[GetPlayerId(p2)* MAX_SKILL_SLOTS + i]
		set PlayerSkillIndices[GetPlayerId(p2)* MAX_SKILL_SLOTS + i] = Z_O[i]
		set i = i + 1
	endloop
	call ClearSelectionForPlayer(p1)
	call SelectUnitAddForPlayer(u2, p1)
	call ClearSelectionForPlayer(p2)
	call SelectUnitAddForPlayer(u1, p2)
	call FlushChildHashtable(HY,(800 + GetPlayerId(p1)))
	call FlushChildHashtable(HY,(800 + GetPlayerId(p2)))
	call StoreDrCacheDataToPlayer(GetOwningPlayer(u1), "9", GetUnitTypeId(u1))
	call StoreDrCacheDataToPlayer(GetOwningPlayer(u2), "9", GetUnitTypeId(u2))
	call StoreDrCacheData("SWAP_" + I2S(GetPlayerId(GetOwningPlayer(u1))) + "_" + I2S(GetPlayerId(GetOwningPlayer(u2))), GetUnitTypeId(u1))
	call StoreDrCacheData("SWAP_" + I2S(GetPlayerId(GetOwningPlayer(u2))) + "_" + I2S(GetPlayerId(GetOwningPlayer(u1))), GetUnitTypeId(u2))
	call KTX(p1)
	call KTX(p2)
	if Mode__SingleDraft or Mode__MirrorDraft then
		set KS[GetPlayerId(p1)] = true
		set KS[GetPlayerId(p2)] = true
	endif
	set p1 = null
	set p2 = null
	set g = null
	set d = null
	set NKO = null
endfunction
function Z2O takes unit u1, unit u2, player p1, player p2 returns boolean
	if u1 != null and u2 != null then
		return(LoadBoolean(HY,(800 + GetPlayerId(GetOwningPlayer(u2))),(GetUnitTypeId(u1) + GetUnitTypeId(u2))))
	endif
	return(LoadBoolean(HY,(800 + GetPlayerId(p2)), GetPlayerId(p1)))
endfunction
function Z3O takes player p returns integer
	local integer i = 1
	loop
	exitwhen i > 5
		if SentinelPlayers[i]== p or ScourgePlayers[i]== p then
			return i
		endif
		set i = i + 1
	endloop
	return - 1
endfunction
function Z4O takes unit u1, unit u2, boolean Z5O, player p1, player p2 returns boolean
	if u1 != null and u2 != null then
		call SaveBoolean(HY,(800 + GetPlayerId(GetOwningPlayer(u1))),(GetUnitTypeId(u1) + GetUnitTypeId(u2)),(true))
		if Z2O(u1, u2, p1, p2) then
			call ZUO(u1, u2, p1, p2)
			return true
		else
			call DisplayTimedTextToPlayer(GetOwningPlayer(u2), 0, 0, 30, "  ")
			call DisplayTimedTextToPlayer(GetOwningPlayer(u2), 0, 0, 30, "						 " + PlayerColorHex[GetPlayerId(GetOwningPlayer(u1))] + GetUnitName(u1) + "|r |cff99ccff" + GetObjectName('n082') + " " + GetObjectName('n083') + "|r |c00ff0303-swap " + I2S(Z3O(GetOwningPlayer(u1))) + "|r |cff99ccff" + GetObjectName('n081') + "|r")
			call DisplayTimedTextToPlayer(GetOwningPlayer(u2), 0, 0, 30, "  ")
			if Mode__SingleDraft or Mode__MirrorDraft then
				call DisplayTimedTextToPlayer(GetOwningPlayer(u2), 0, 0, 30, "|c00ff0000WARNING:|r 所选模式禁止repick之后交换英雄.")
			endif
			if Z5O then
				call DisplayTimedTextToPlayer(GetOwningPlayer(u1), 0, 0, 30, "  ")
				call DisplayTimedTextToPlayer(GetOwningPlayer(u1), 0, 0, 30, "|cff99ccff" + GetObjectName('n08C') + " |r" + PlayerColorHex[GetPlayerId(GetOwningPlayer(u2))] + GetUnitName(u2) + "|r")
				call DisplayTimedTextToPlayer(GetOwningPlayer(u1), 0, 0, 30, "  ")
				if Mode__SingleDraft or Mode__MirrorDraft then
					call DisplayTimedTextToPlayer(GetOwningPlayer(u1), 0, 0, 30, "|c00ff0000WARNING:|r 所选模式禁止repick之后交换英雄.")
				endif
			endif
		endif
	else
		call SaveBoolean(HY,(800 + GetPlayerId(p1)), GetPlayerId(p2),(true))
		if Z2O(u1, u2, p1, p2) then
			call ZUO(u1, u2, p1, p2)
			return true
		else
			call DisplayTimedTextToPlayer(p2, 0, 0, 30, "  ")
			call DisplayTimedTextToPlayer(p2, 0, 0, 30, "						 " + PlayerColorHex[GetPlayerId(p1)] + PlayersName[GetPlayerId(p1)] + "|r |cff99ccff" + GetObjectName('n082') + " " + GetObjectName('n083') + "|r |c00ff0303-swap " + I2S(Z3O(p1)) + "|r |cff99ccff" + GetObjectName('n081') + "|r")
			call DisplayTimedTextToPlayer(p2, 0, 0, 30, "  ")
			if Z5O then
				call DisplayTimedTextToPlayer(p1, 0, 0, 30, "  ")
				call DisplayTimedTextToPlayer(p1, 0, 0, 30, "|cff99ccff" + GetObjectName('n08C') + " |r" + PlayerColorHex[GetPlayerId(p2)] + PlayersName[GetPlayerId(p2)] + "|r")
				call DisplayTimedTextToPlayer(p1, 0, 0, 30, "  ")
			endif
		endif
	endif
	return false
endfunction
function Z6O takes nothing returns nothing
	local integer i = S2I(SubString(GetEventPlayerChatString(), 6, StringLength(GetEventPlayerChatString())))
	local player p = GetTriggerPlayer()
	if GetEventPlayerChatString() == "-swapall"then
		set i = 1
		set MissileHitTargetUnit = PlayerHeroes[GetPlayerId(p)]
		loop
		exitwhen i > 5
			if IsPlayerSentinel(p) then
				set TempPlayer = SentinelPlayers[i]
			else
				set TempPlayer = ScourgePlayers[i]
			endif
			set TempUnit = PlayerHeroes[GetPlayerId(TempPlayer)]
			if not(MissileHitTargetUnit == null or GetOwningPlayer(MissileHitTargetUnit) != p or TempUnit == null or GetOwningPlayer(TempUnit) != TempPlayer or TempPlayer == p) then
				if Z4O(MissileHitTargetUnit, TempUnit, false, p, TempPlayer) then
					return
				endif
			endif
			set i = i + 1
		endloop
		return
	elseif i < 1 or i > 5 then
		call InterfaceErrorForPlayer(p, GetObjectName('n02Z'))
		return
	elseif IsPickingHero then
		if IsPlayerSentinel(p) then
			set TempPlayer = SentinelPlayers[i]
		else
			set TempPlayer = ScourgePlayers[i]
		endif
		if not IsPlayerPlaying(TempPlayer) or TempPlayer == p then
			call InterfaceErrorForPlayer(p, GetObjectName('n02Z'))
			return
		endif
	endif
	set MissileHitTargetUnit = PlayerHeroes[GetPlayerId(p)]
	if IsPlayerSentinel(p) then
		set TempPlayer = SentinelPlayers[i]
	else
		set TempPlayer = ScourgePlayers[i]
	endif
	set TempUnit = PlayerHeroes[GetPlayerId(TempPlayer)]
	if IsPickingHero then
		if not((Mode__SingleDraft or Mode__MirrorDraft) and IsPlayerPlaying(TempPlayer) and TempPlayer != p) then
			call InterfaceErrorForPlayer(p, GetObjectName('n02Z'))
			return
		endif
	elseif MissileHitTargetUnit == null or GetOwningPlayer(MissileHitTargetUnit) != p or TempUnit == null or GetOwningPlayer(TempUnit) != TempPlayer or TempPlayer == p then
		call InterfaceErrorForPlayer(p, GetObjectName('n02Z'))
		return
	endif
	call Z4O(MissileHitTargetUnit, TempUnit, true, p, TempPlayer)
endfunction
function Z7O takes nothing returns nothing
	local integer i
	local player p
	local unit u
	local string s
	if LocalPlayer== GetTriggerPlayer() then
		call ClearTextMessages()
	endif
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 45, "|cff99ccff" + GetObjectName('n08B') + "|r")
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 45, " ")
	set i = 1
	loop
	exitwhen i > 5
		set p = SentinelPlayers[i]
		set u = PlayerHeroes[GetPlayerId(p)]
		if IsPlayerAlly(GetTriggerPlayer(), p) and GetTriggerPlayer() != p and u != null and GetOwningPlayer(u) == p then
			set s = " "
			if Z2O(PlayerHeroes[GetPlayerId(GetTriggerPlayer())], u, GetTriggerPlayer(), p) then
				set s = " |c00ff0303(" + GetObjectName('n085') + ")|r"
			endif
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 45, PlayerColorHex[GetPlayerId(p)] + I2S(i) + "|r" + " - " + "|cff99ccff" + GetUnitName(u) + "|r" + s)
		endif
		set p = ScourgePlayers[i]
		set u = PlayerHeroes[GetPlayerId(p)]
		if IsPlayerAlly(GetTriggerPlayer(), p) and GetTriggerPlayer() != p and u != null and GetOwningPlayer(u) == p then
			set s = " "
			if Z2O(PlayerHeroes[GetPlayerId(GetTriggerPlayer())], u, GetTriggerPlayer(), p) then
				set s = " |c00ff0303(" + GetObjectName('n085') + ")|r"
			endif
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 45, PlayerColorHex[GetPlayerId(p)] + I2S(i) + "|r" + " - " + "|cff99ccff" + GetUnitName(u) + "|r" + s)
		endif
		set i = i + 1
	endloop
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 45, " ")
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 45, "|cff99ccff" + GetObjectName('n083') + "|r |c00ff0303-swap #|r |cff99ccff" + GetObjectName('n086') + " -swapcancel " + GetObjectName('n087') + "|r")
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 45, " ")
	set u = null
	set p = null
endfunction
function Z8O takes player whichPlayer returns boolean
	local integer loop_i = 1
	local integer Z9O = 0
	loop
	exitwhen loop_i > 5
		if IsPlayerSentinel(whichPlayer) then
			if PlayerHeroes[GetPlayerId(SentinelPlayers[loop_i])]!= null and SentinelPlayers[loop_i]!= whichPlayer and GetHeroLevel(PlayerHeroes[GetPlayerId(SentinelPlayers[loop_i])]) == 1 then
				set Z9O = Z9O + 1
			endif
		else
			if PlayerHeroes[GetPlayerId(ScourgePlayers[loop_i])]!= null and ScourgePlayers[loop_i]!= whichPlayer and GetHeroLevel(PlayerHeroes[GetPlayerId(ScourgePlayers[loop_i])]) == 1 then
				set Z9O = Z9O + 1
			endif
		endif
		set loop_i = loop_i + 1
	endloop
	if Z9O > 0 then
		return true
	else
		return false
	endif
endfunction
function VVR takes nothing returns boolean
	if Mode__NoRepick or Mode__NoSwap then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, "-swaphero " + GetObjectName('n088'))
		return false
	endif
	if FT[GetPlayerId(GetTriggerPlayer())] then
		if GetPlayerState(GetTriggerPlayer(), PLAYER_STATE_RESOURCE_GOLD)< 100  then
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, "在random之后需要至少100大洋才可以swap.")
			return false
		endif
	endif
	// if GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetTriggerPlayer())],'A0CL')> 0 then
	// 	 call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, "由于你选择了某些技能，所以不能swap。")
	// 	 return false
	// endif
	if GetWidgetLife(PlayerHeroes[GetPlayerId(GetTriggerPlayer())])< 1 and(not IsPickingHero or not(Mode__SingleDraft or Mode__MirrorDraft)) then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n08F'))
		return false
	endif
	if B3 then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n08G') + " -swaphero.")
		return false
	endif
	if Z8O(GetTriggerPlayer()) == false and(not IsPickingHero or not(Mode__SingleDraft or Mode__MirrorDraft)) then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n08H'))
		return false
	endif
	return true
endfunction
function Y1O takes nothing returns nothing
	if VVR() then
		if GetEventPlayerChatString() == "-swap"or GetEventPlayerChatString() == "-swaphero"then
			call Z7O()
		elseif GetEventPlayerChatString() == "-swapcancel"then
			call FlushChildHashtable(HY,(800 + GetPlayerId(GetTriggerPlayer())))
		else
			call Z6O()
		endif
	endif
endfunction
