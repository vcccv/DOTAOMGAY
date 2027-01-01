function VAO takes unit u returns string
	local string s = GetObjectName('n0FO')
	set s = StringReplace(s, "$hero", PlayerColorHex[GetPlayerId(GetOwningPlayer(u))] + GetUnitName(u) + "|r")
	return s
endfunction
function VNO takes unit whichUnit returns boolean
	if GetOwningPlayer(whichUnit) != LocalPlayer or TEST_MODE then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, " ")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, VAO(PlayerHeroes[GetPlayerId(GetOwningPlayer(whichUnit))]))
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 15, " ")
	endif
	return false
endfunction
function VBO takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call UnitRemoveAbility(LoadUnitHandle(HY, h, 0),'A336')
	call UnitRemoveAbility(LoadUnitHandle(HY, h, 0),'B0GU')
	call PauseTimer(t)
	call DestroyTimer(t)
	set t = null
endfunction
function VCO takes unit u, real r returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, r, false, function VBO)
	call UnitAddPermanentAbility(u,'A336')
	call SaveUnitHandle(HY, h, 0, u)
	set t = null
endfunction
function VDO takes nothing returns nothing
	local unit u = GetSoldUnit()
	local player p = GetOwningPlayer(u)
	local integer pid = GetPlayerId(p)
	local real r = 0
	if GetUnitTypeId(u)=='h085' then
		if PlayerHeroes[pid]!= null and IsUnitDeath(PlayerHeroes[pid]) == false then
			call VVO(PlayerHeroes[pid], true)
		endif
		call KillUnit(u)
	elseif GetUnitTypeId(u)=='h0BV' then
		if PlayerHeroes[pid]!= null then
			call VIO(PlayerHeroes[pid])
		endif
		call KillUnit(u)
	elseif GetUnitTypeId(u)=='h0DE' then
		if PlayerHeroes[pid]!= null then
			call VVO(LoadUnitHandle(HY, GetHandleId(GetSellingUnit()), 8002 + LoadInteger(HY, GetHandleId(GetSellingUnit()), 8000)-1), false)
		endif
		call KillUnit(u)
	elseif KDX(GetUnitTypeId(u)) then
		// 买活
		if PlayerHeroes[pid]!= null then
			if IsUnitDeath(PlayerHeroes[pid]) and p == GetOwningPlayer(GetSellingUnit()) and LoadInteger(HY, GetHandleId(PlayerHeroes[pid]), 4304) != 1 and UF[pid]== false then
				set r = TimerGetRemaining(PS[pid])
				call SaveReal(OtherHashTable, GetHandleId(p), 25, r + GetGameTime())
				call SaveReal(OtherHashTable, GetHandleId(p), 26, r * .25)
				call VNO(PlayerHeroes[pid])
				call ReviveHero(PlayerHeroes[pid], GetUnitX(u), GetUnitY(u), true)
				call VCO(PlayerHeroes[pid], r)
				call SetUnitState(PlayerHeroes[pid], UNIT_STATE_MANA, 10000)
				// 扣掉可靠金钱
				set PlayersReliableGold[pid] = IMaxBJ(0, PlayersReliableGold[pid]-BuyBackRequireGoldList[GetBuybackGoldCostByLevel(GetHeroLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(GetSellingUnit()))]))])
				call KYX(p)
			else
				call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) + BuyBackRequireGoldList[GetBuybackGoldCostByLevel(GetHeroLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(GetSellingUnit()))]))])
				if UF[pid] then
					call InterfaceErrorForPlayer(p, "因死神镰刀的诅咒无法买活")
				endif
			endif
		endif
		call KillUnit(u)
	endif
	set u = null
endfunction
