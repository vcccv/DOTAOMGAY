function EQO takes unit ESO, unit ETO returns boolean
	local integer itemIndex
	if (ESO == ScourgeTombOfRelics or ESO == ScourgeDemonicArtifacts or ESO == ScourgePigKing) and IsUnitAlly(ETO, ScourgePlayers[0]) then
		return false
	elseif (ESO == SentinelAncientOfWonders or ESO == SentinelCacheOfTheQuelThelan or ESO == SentinelPigKing) and IsUnitAlly(ETO, SentinelPlayers[0]) then
		return false
	endif
	set itemIndex = GetItemIndexBySellUnit(ETO)
	if itemIndex == Item_ObserverWard or itemIndex == Item_GemOfTrueSight or itemIndex == Item_SmokeOfDeceit or itemIndex == Item_TomeOfKnowledge then
		return true
	endif
	return false
endfunction
function IsSentinelMerchantUnit takes unit u returns boolean
	return u == SentinelCacheOfTheQuelThelan or u == SentinelWeaponsDealer or u == SentinelGrylaTheAccessorizer or u == SentinelAncientOfWonders or u == SentinelArcaneSanctum or u == SentinelAncientWeaponry or u == SentinelSupportiveVestments or u == SentinelEnchantedArtifacts or u == SentinelGatewayRelics or u == SentinelProtectorate or u == SentinelBlackMarket1 or u == SentinelBlackMarket2 or u == SentinelPigKing
endfunction
function IsScourgeMerchantUnit takes unit u returns boolean
	return u == ScourgeDemonicArtifacts or u == ScourgeWeaponsDealer or u == ScourgeGrylaTheAccessorizer or u == ScourgeTombOfRelics or u == ScourgeArcaneSanctum or u == ScourgeAncientWeaponry or u == ScourgeSupportiveVestments or u == ScourgeEnchantedArtifacts or u == ScourgeGatewayRelics or u == ScourgeProtectorate or u == ScourgeBlackMarket1 or u == ScourgeBlackMarket2 or u == ScourgePigKing
endfunction
function EYO takes unit u returns boolean
	return u == A2 or u == I2 or u == B2
endfunction
function EZO takes unit u returns boolean
	return u == N2 or u == F2 or u == C2
endfunction
function E_O takes unit EKO, unit E0O returns real
	if IsSentinelMerchantUnit(EKO) or IsScourgeMerchantUnit(EKO) then
		return CirclesX[GetPlayerId(GetOwningPlayer(E0O))]
	elseif EYO(EKO) then
		return -7133.
	elseif EZO(EKO) then
		return 7207.
	endif
	return GetUnitX(E0O)
endfunction
function E1O takes unit EKO, unit E0O returns real
	if IsSentinelMerchantUnit(EKO) or IsScourgeMerchantUnit(EKO) then
		return CirclesY[GetPlayerId(GetOwningPlayer(E0O))]
	elseif EYO(EKO) then
		return 4317.
	elseif EZO(EKO) then
		return -4243.
	endif
	return GetUnitY(E0O)
endfunction
function E2O takes unit EKO, unit E0O returns real
	if IsSentinelMerchantUnit(EKO) then
		return GetRectCenterX(gg_rct_SentinelRevivalPoint)
	elseif IsScourgeMerchantUnit(EKO) then
		return GetRectCenterX(gg_rct_ScourgeRevivalPoint)
	endif
	return GetUnitX(E0O)
endfunction
function E3O takes unit EKO, unit E0O returns real
	if IsSentinelMerchantUnit(EKO) then
		return GetRectCenterY(gg_rct_SentinelRevivalPoint)
	elseif IsScourgeMerchantUnit(EKO) then
		return GetRectCenterY(gg_rct_ScourgeRevivalPoint)
	endif
	return GetUnitY(E0O)
endfunction
function E4O takes unit u returns nothing
	local integer i = 0
	local item it
	local integer pid = GetPlayerId(GetOwningPlayer(u))
	local region r = CreateRegion()
	local boolean b = IsUnitCourier(u) or GetUnitTypeId(u)=='ncop'
	if IsPlayerSentinel(GetOwningPlayer(u)) then
		call RegionAddRect(r, gg_rct_SentinelFountainOfLifeRange)
	else
		call RegionAddRect(r, gg_rct_ScourgeFountainOfLifeRange)
	endif
	loop
	exitwhen i > 5
		set it = UnitItemInSlot(u, i)
		if it != null and GetItemIndexEx(it) != Item_AegisOfTheImmortal then
			set it = UnitRemoveItemFromSlot(u, i)
			if b == false then
				call DisplayTimedTextToPlayer(GetOwningPlayer(u), 0, 0, 8, "|c00ffff00" + GetItemName(it) + "|r 已被放置在你的能量圈中")
			endif
			if (GetUnitTypeId(u)=='ncop' or IsUnitInRegion(r, u)) and IsPlayerAlly(GetItemPlayer(it), GetOwningPlayer(u)) then
				set pid = GetPlayerId(GetItemPlayer(it))
				call SetItemPosition(it, CirclesX[pid], CirclesY[pid])
			endif
		endif
		set i = i + 1
	endloop
	call RemoveRegion(r)
	set it = null
	set r = null
endfunction
function E5O takes unit u, integer id returns nothing
	local player p = GetOwningPlayer(u)
	local real x
	local real y
	set x = GetUnitX(u)
	set y = GetUnitY(u)
	call EJO(p, u, GetSellingUnit(), GetRealItemIndex(id), x, y, 0, 0)
	set u = null
	set p = null
endfunction
function E6O takes unit u returns unit
	local unit d = null
	local player p = GetOwningPlayer(u)
	if HaveSavedHandle(OtherHashTable, GetHandleId(p),'COUR'+ 1) == false or IsUnitDeath(LoadUnitHandle(OtherHashTable, GetHandleId(p),'COUR'+ 1)) then
		set d = CreateUnit(p,'e00E', GetUnitX(CirclesUnit[GetPlayerId(p)]), GetUnitY(CirclesUnit[GetPlayerId(p)]), 0)
		call UnitAddPermanentAbility(d,'AInv')
		call SaveUnitHandle(OtherHashTable, GetHandleId(p),'COUR'+ 1, d)
		call UnitPauseTimedLife(d, true)
		set d = null
	elseif HaveSavedHandle(OtherHashTable, GetHandleId(p),'COUR'+ 1) then
		set d = LoadUnitHandle(OtherHashTable, GetHandleId(p),'COUR'+ 1)
		if p != GetOwningPlayer(d) then
			call SetUnitOwner(d, p, true)
			call SetUnitPosition(d, GetUnitX(CirclesUnit[GetPlayerId(p)]), GetUnitY(CirclesUnit[GetPlayerId(p)]))
		endif
		set d = null
	endif
	return LoadUnitHandle(OtherHashTable, GetHandleId(p),'COUR'+ 1)
endfunction
