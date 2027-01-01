function ZVO takes nothing returns boolean
	return RY and FT[GetPlayerId(ZW)]== false and GS and PlayerHeroes[GetPlayerId(ZW)]== null and KS[GetPlayerId(ZW)]== false and AY[GetPlayerId(ZW)]== false
endfunction
function ZEO takes player p, integer ZXO returns nothing
	local integer k = 0
	local location l
	local integer TTV = 0
	local integer i = 0
	local boolean ZOO = ZXO == 1
	local boolean ZRO = ZXO == 2
	local boolean ZIO = ZXO == 0
	set FT[GetPlayerId(p)] = true
	if IsPlayerSentinel(p) then
		set l = GetRectCenter(gg_rct_SentinelRevivalPoint)
	else
		set l = GetRectCenter(gg_rct_ScourgeRevivalPoint)
	endif
	loop
		if ZIO then
			set TTV = GetRandomInt(1, HeroTypeMaxCount)
		elseif ZOO then
			set TTV = TVE(MeleeHeroList[GetRandomInt(1, MeleeHeroMax)])
		elseif ZRO then
			set TTV = TVE(RangeHeroList[GetRandomInt(1, RangeHeroMax)])
		endif
	exitwhen GetPlayerTechMaxAllowed(p, HeroListTypeId[TTV])> 0 and ZQ[TTV]== false
		set i = i + 1
	endloop
	if Mode__DuplicateMode == false then
		call XTX(HeroListTypeId[TTV])
		set YQ[TTV] = true
		set ZQ[TTV] = true
	endif
	call CreateUnitAtLoc(p, HeroListTypeId[TTV], l, 0)
	call RemoveLocation(l)
	set l = null
endfunction
function ZAO takes player p, integer ZXO returns integer
	local boolean ZOO = ZXO == 1
	local boolean ZRO = ZXO == 2
	local boolean ZIO = ZXO == 0
	local integer i = 0
	local integer WOV = MAX_HERO_INDEX
	local integer k = 0
	loop
	exitwhen i > WOV
		if GetPlayerTechMaxAllowed(p, HeroListTypeId[i])> 0 then
			if ZOO and IsUnitIdType(HeroListTypeId[i], UNIT_TYPE_MELEE_ATTACKER) then
				set k = k + 1
			elseif ZRO and IsUnitIdType(HeroListTypeId[i], UNIT_TYPE_MELEE_ATTACKER) == false then
				set k = k + 1
			elseif ZIO then
				set k = k + 1
			endif
		endif
		set i = i + 1
	endloop
	return k
endfunction
function ZNO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local player p =(LoadPlayerHandle(HY, h, 54))
	local string chatString =(LoadStr(HY, h, 146))
	set ZW = p
	if ZVO() then
		set FT[GetPlayerId(p)] = true
		if chatString == "-random int"then
			call OFX(p, 1)
			call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) -150)
		elseif chatString == "-random str"then
			call OFX(p, 3)
			call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) -150)
		elseif chatString == "-random agi"then
			call OFX(p, 2)
			call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) -150)
		elseif chatString == "-random melee"then
			call OHX(p, 1)
			call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) -150)
		elseif chatString == "-random range"then
			call OHX(p, 2)
			call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) -150)
		else
			call OKX(p)
			call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD)-50)
		endif
	else
		call DisplayTimedTextToPlayer(p, 0, 0, DisplayTextDuration[LocalPlayerId], GetObjectName('n079'))
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set p = null
	return false
endfunction
function UAO takes nothing returns nothing
	local player p = GetTriggerPlayer()
	local trigger t = null
	local string s = StringCase(GetEventPlayerChatString(), false)
	set ZW = p
	if ZVO() and G3[GetPlayerId(p)]== false then
		if PP[GetPlayerId(p)]== 2 and s == "-random melee" then
			call DisplayTimedTextToPlayer(p, 0, 0, 10, "你选择了至少一个|c00ff0000远程限定|r技能。你不能使用近战英雄模型.")
		elseif PP[GetPlayerId(p)]== 1 and s == "-random range" then
			call DisplayTimedTextToPlayer(p, 0, 0, 10, "你选择了至少一个|c00ff0000近战限定|r技能。你不能使用远程英雄模型.")
		elseif MainModeName =="sd" then
			if s == "-random melee"then
				if ZAO(p, 1)> 0 then
					set G3[GetPlayerId(p)] = true
					call ZEO(p, 1)
					call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD)- 100 )
					return
				else
					call DisplayTimedTextToPlayer(p, 0, 0, 10, "你没有近战英雄可以选择了.")
				endif
			elseif s == "-random range"then
				if ZAO(p, 2)> 0 then
					set G3[GetPlayerId(p)] = true
					call ZEO(p, 2)
					call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD)- 100 )
					return
				else
					call DisplayTimedTextToPlayer(p, 0, 0, 10, "你没有远程英雄可以选择了.")
				endif
			elseif s == "-random"then
				set G3[GetPlayerId(p)] = true
				call ZEO(p, 0)
				return
			endif
		else
			set G3[GetPlayerId(p)] = true
			call XUX(p)
			if s == "-random melee" then
				call DisplayTimedTextToPlayer(p, 0, 0, 10, "你随机选择了一个近战英雄.")
			elseif s == "-random range" then
				call DisplayTimedTextToPlayer(p, 0, 0, 10, "你随机选择了一个远程英雄.")
			else
				call DisplayTimedTextToPlayer(p, 0, 0, 10, GetObjectName('n07A'))
			endif
			set t = CreateTrigger()
			call TriggerRegisterTimerEvent(t, .1, false)
			call TriggerAddCondition(t, Condition(function ZNO))
			call SavePlayerHandle(HY, GetHandleId(t), 54, p)
			call SaveStr(HY, GetHandleId(t), 146, StringCase(GetEventPlayerChatString(), false))
		endif
	endif
	set t = null
	set p = null
endfunction
