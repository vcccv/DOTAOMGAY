function XNO takes nothing returns nothing
	local unit u = GetSoldUnit()
	local player p = GetOwningPlayer(u)
	local integer itemIndex = GetItemIndexBySellUnit(u)
	local real x
	local real y
	local integer i
	call UnitAddAbility(u,'Aloc')
	call ShowUnit(u, false)
	call UnitApplyTimedLife(u,'BTLF', 2)
	if GetUnitTypeId(u)=='h03Q' and not WN then
		call InterfaceErrorForPlayer(p, "开局3分钟内无法购买小鸟.")
		call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD) + 150)
		set u = null
		return
	endif
	if IsItemPerishableByIndex(itemIndex) == false and ItemRealId[itemIndex]!= 0 then
		call SaveInteger(ObjectHashTable,'ITEM', GetPlayerId(p), ItemRealId[itemIndex])
		call SaveReal(ObjectHashTable,'ITEM', GetPlayerId(p), GetGameTime())
	endif
	if EQO(GetSellingUnit(), u) then
		call InterfaceErrorForPlayer(p, GetObjectName('n02G'))
		if IsUnitAlly(u, SentinelPlayers[0]) then
			set p = ScourgePlayers[0]
		else
			set p = SentinelPlayers[0]
		endif
		set x = E2O(GetSellingUnit(), u)
		set y = E3O(GetSellingUnit(), u)
		call DeferredCreateItem(ItemPowerUpId[GetItemIndexBySellUnit(u)], x, y, p, true, GetPerishableItemChargesByIndex(GetItemIndexBySellUnit(u)))
	else
		call EPO(p, GetRealItemIndex(itemIndex))
		if ItemRealId[itemIndex] == 0 then
			set i = GetCombinedIndexByItemIndex(itemIndex, false)
			if i == -1 then
				call InterfaceErrorForPlayer(p, GetObjectName('n02H'))
			else
				call UnitOnFastCombine(PlayerHeroes[GetPlayerId(p)], i, p)
			endif
		else
			set x = E_O(GetSellingUnit(), u)
			set y = E1O(GetSellingUnit(), u)
			if itemIndex == Item_DustOfAppearance then
				call EJO(p, u, GetSellingUnit(), GetRealItemIndex(itemIndex), x, y, 2, 0)
			else
				call EJO(p, u, GetSellingUnit(), GetRealItemIndex(itemIndex), x, y, 0, 0)
			endif
		endif
	endif
	set u = null
	set p = null
endfunction
function B1E takes nothing returns nothing
	set VE = true
endfunction
function XDO takes player p returns nothing
	if IsPickingHero and TimerGetRemaining(NK)> 0 and((IsPlayerSentinel(p) and CK[0]> 0) or(IsPlayerScourge(p) and CK[1]> 0)) then
		if IsPlayerSentinel(p) then
			set CK[0] = CK[0]-1
		else
			set CK[1] = CK[1]-1
		endif
		call ExecuteFunc("XCO")
		call DisplayTimedTextToPlayer(LocalPlayer, .0, .0, DisplayTextDuration[LocalPlayerId], PlayerColorHex[GetPlayerId(p)] + GetPlayerName(p) + "|r增加了45秒的选择时间.")
	endif
endfunction
function XFO takes nothing returns boolean
	local unit u = GetSoldUnit()
	local player p = LocalPlayer
	local player ETO = GetOwningPlayer(u)
	local integer pid = GetPlayerId(ETO)
	local integer unitTypeId = GetItemIndexBySellUnit(u)
	if GetUnitTypeId(u)=='h304' or GetUnitTypeId(u)=='h305' then
		if (IsPlayerSentinel(ETO) and GetUnitTypeId(u)=='h304') or(IsPlayerScourge(ETO) and GetUnitTypeId(u)=='h305') then
			call KillUnit(GetSellingUnit())
			call XDO(GetOwningPlayer(u))
		else
			call InterfaceErrorForPlayer(ETO, "这是对方的加时器，请用你自己的.")
		endif
		call RemoveUnit(u)
	elseif GetUnitTypeId(u)=='h307' then
		set TempPlayer = GetOwningPlayer(u)
		call ExecuteFunc("XGO")
		call RemoveUnit(u)
	endif
	if GetUnitPointValue(u)>= 200 then
		call XNO()
		if IsPlayerAlly(p, ETO) or(GameHasObservers and(p == ObserverPlayer1 or p == ObserverPlayer2)) then
			if unitTypeId == Item_AnimalCourier then
				call PingMinimapEx(GetUnitX(u), GetUnitY(u), 3, 255, 255, 255, false)
				call DisplayTimedTextToPlayer(p, 0, 0, 20, PlayerColorHex[pid] +(PlayersName[pid]) + "|r |c00ffff00" + GetObjectName('n0HU') + "|r")
			elseif unitTypeId == Recipe_FlyingCourier and WN then
				call PingMinimapEx(GetUnitX(u), GetUnitY(u), 3, 255, 255, 255, false)
				call DisplayTimedTextToPlayer(p, 0, 0, DisplayTextDuration[LocalPlayerId], PlayerColorHex[pid] +(PlayersName[pid]) + "|r |c00ffff00" + GetObjectName('n0KG') + "|r")
			elseif unitTypeId == Item_DustOfAppearance then
				call DisplayTimedTextToPlayer(p, 0, 0, 4, PlayerColorHex[pid] +(PlayersName[pid]) + "|r |c00ffff00" + GetObjectName('n0KO') + "|r")
			elseif unitTypeId == Item_ObserverWard then
				call PingMinimapEx(GetUnitX(u), GetUnitY(u), 3, 255, 255, 255, false)
				call DisplayTimedTextToPlayer(p, 0, 0, 4, PlayerColorHex[pid] +(PlayersName[pid]) + "|r |c00ffff00" + GetObjectName('n0KP') + "|r")
			elseif unitTypeId == Item_SentryWard then
				call PingMinimapEx(GetUnitX(u), GetUnitY(u), 3, 255, 255, 255, false)
				call DisplayTimedTextToPlayer(p, 0, 0, 4, PlayerColorHex[pid] +(PlayersName[pid]) + "|r |c00ffff00" + GetObjectName('n0KQ') + "|r")
			elseif unitTypeId == Recipe_UrnOfShadows then
				call PingMinimapEx(GetUnitX(u), GetUnitY(u), 3, 255, 255, 255, false)
				call DisplayTimedTextToPlayer(p, 0, 0, 4, PlayerColorHex[pid] +(PlayersName[pid]) + "|r |c00ffff00" + GetObjectName('n0KT') + "|r")
			elseif unitTypeId == Item_GemOfTrueSight then
				call PingMinimapEx(GetUnitX(u), GetUnitY(u), 3, 255, 255, 255, false)
				call DisplayTimedTextToPlayer(p, 0, 0, 4, PlayerColorHex[pid] +(PlayersName[pid]) + "|r |c00ffff00" + GetObjectName('n0LB') + "|r")
			elseif unitTypeId == Item_SmokeOfDeceit then
				call PingMinimapEx(GetUnitX(u), GetUnitY(u), 3, 255, 255, 255, false)
				call DisplayTimedTextToPlayer(p, 0, 0, 4, PlayerColorHex[pid] +(PlayersName[pid]) + "|r |c00ffff00" + GetObjectName('n0LP') + "|r")
			elseif unitTypeId == Item_TomeOfKnowledge then
				call PingMinimapEx(GetUnitX(u), GetUnitY(u), 3, 255, 255, 255, false)
				call DisplayTimedTextToPlayer(p, 0, 0, 4, PlayerColorHex[pid] +(PlayersName[pid]) + "|r |c00ffff00购买了知识之书|r")
			endif
		endif
		if unitTypeId == Item_EmptyBottleStore then
			if XI[pid]== false then
				call DisplayTimedTextToPlayer(ETO, 0, 0, DisplayTextDuration[LocalPlayerId], "|c00FF0000注意|r: 你可以输入 -orp 指令来恢复旧版魔瓶模式.")
			endif
		endif
	else
		call VDO()
	endif
	set u = null
	return false
endfunction
