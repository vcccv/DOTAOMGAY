function E7O takes integer id returns boolean
	return id == Item_ArcaneBoots or id == Item_SoulBooster or id == Item_DemonEdge or id == Item_Eaglehorn or id == Item_MesserschmidtReaver or id == Item_SacredRelic or id == Item_Hyperstone or id == Item_PlateMail or id == Item_TalismanOfEvasion or id == Item_MysticStaff or id == Item_EnergyBooster or id == Item_PointBooster or id == Item_VitalityBooster or id == Item_UltimateOrb
endfunction
function E8O takes unit u, integer id returns boolean
	local unit d = E6O(u)
	local integer goldCost = GetItemGoldCostById(ItemRealId[id])
	local player p = GetOwningPlayer(u)
	local boolean b = false
	if E7O(id) then
		call DisplayTimedTextToPlayer(p, 0, 0, 10, StringReplace(GetObjectName('TX1A'), "$item", "|c00ffff00" + GetObjectName(ItemRealId[id]) + "|r"))
		set d = null
		return false
	endif
	if GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD)>= goldCost then
		set b = true
		call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD)-goldCost)
		call E5O(d, id)
	else
		call DisplayTimedTextToPlayer(p, 0, 0, 10, StringReplace(GetObjectName('TX1B'), "$item", "|c00ffff00" + GetObjectName(ItemRealId[id]) + "|r"))
	endif
	set d = null
	return b
endfunction
function E9O takes nothing returns boolean
	if Q2 < 6 and GetItemPlayer(GetFilterItem()) == TempPlayer and GetItemUserData(GetFilterItem())>= 0 and GetWidgetLife(GetFilterItem())> 1 then
		set Q2 = Q2 + 1
		return true
	endif
	return false
endfunction
function XVO takes nothing returns nothing
	call SaveItemHandle(OtherHashTable2,'ITEM', Q2, GetEnumItem())
endfunction
function XEO takes unit u returns boolean
	return IsUnitInRange(u, B2, 800) or IsUnitInRange(u, C2, 800)
endfunction
function XXO takes item it returns boolean
	local integer id = GetItemIndexEx(it)
	return id == Item_StoutShieldMelee or id == Item_UltimateOrb or id == Item_GlovesOfHaste or id == Item_BootsOfElvenskin or id == Item_BeltOfGiantStrength or id == Item_BladesOfAttack or id == Item_HelmOfIronWill or id == Item_KelenDagger or id == Item_MaskOfDeath or id == Item_Quarterstaff or id == Item_RingOfHealth or id == Item_RingOfRegeneration or id == Item_RobeOfTheMagi or id == Item_SlippersOfAgility or id == Item_SobiMask or id == Item_MagicStick or id == Item_QuellingBladeMelee or id == Item_TalismanOfEvasion or id == Item_VoidStone or id == Item_TownPortalScroll or id == Item_EnergyBooster or id == Item_BootsOfSpeed or id == Item_OrbOfVenomMelee or id == Item_Chainmail or id == Item_Broadsword or id == Item_PlaneswalkerCloak
endfunction
// 快速合成
function UnitOnFastCombine takes unit KKX, integer XRO, player p returns nothing
	local integer i = 0
	local item it
	local integer k = 0
	local integer Z6X = 0
	local integer j
	local integer Z7X
	local integer Z8X
	local string s
	local unit Y1X = LoadUnitHandle(OtherHashTable, GetHandleId(p),'COUR')
	local integer id
	local unit d
	local real x
	local real y
	if XRO ==-1 or GetPlayerSlotState(p) == PLAYER_SLOT_STATE_LEFT then
		set it = null
		set Y1X = null
		set d = null
		return
	endif
	if Y1X == null then
		set Y1X = HJX(p)
	endif
	call FlushChildHashtable(HY,'ITEM')
	loop
		if Y1X != null then
			set it = UnitItemInSlot(Y1X, i)
			if it != null and GetItemPlayer(it) == p then
				call SaveItemHandle(HY,'ITEM', k, it)
				call SaveInteger(HY,'ITEM', k, GetItemIndexEx(it))
				set k = k + 1
			endif
		endif
		set it = UnitItemInSlot(KKX, i)
		if it != null and GetItemPlayer(it) == p then
			call SaveItemHandle(HY,'ITEM', k, it)
			call SaveInteger(HY,'ITEM', k, GetItemIndexEx(it))
			set k = k + 1
		endif
		if KKX != PlayerHeroes[GetPlayerId(p)] then
			set it = UnitItemInSlot(PlayerHeroes[GetPlayerId(p)], i)
			if it != null and GetItemPlayer(it) == p then
				call SaveItemHandle(HY,'ITEM', k, it)
				call SaveInteger(HY,'ITEM', k, GetItemIndexEx(it))
				set k = k + 1
			endif
		endif
		set i = i + 1
	exitwhen i > 5
	endloop
	set TempPlayer = p
	set Q2 = 0
	if IsPlayerSentinel(p) then
		call EnumItemsInRect(SentinelFountainRect, Condition(function E9O), function XVO)
	else
		call EnumItemsInRect(ScourgeFountainRect, Condition(function E9O), function XVO)
	endif
	set i = Q2
	loop
	exitwhen i < 0
		if HaveSavedHandle(OtherHashTable2,'ITEM', i) then
			call SaveItemHandle(HY,'ITEM', k, LoadItemHandle(OtherHashTable2,'ITEM', i))
			call SaveInteger(HY,'ITEM', k, GetItemIndexEx(LoadItemHandle(OtherHashTable2,'ITEM', i)))
			call RemoveSavedHandle(OtherHashTable2,'ITEM', i)
			set k = k + 1
		endif
		set i = i -1
	endloop
	set it = null
	set Z6X = k
	set k = XRO
	call SaveInteger(HY,'ITEM', 51, CombineIndex1[k])
	call SaveInteger(HY,'ITEM', 52, CombineIndex2[k])
	call SaveInteger(HY,'ITEM', 53, CombineIndex3[k])
	call SaveInteger(HY,'ITEM', 54, CombineIndex4[k])
	call SaveInteger(HY,'ITEM', 55, CombineIndex5[k])
	set Z8X = 0
	set Z7X = 0
	set i = 0
	if CombineIndex1[k]!= 0 then
		set Z7X = Z7X + 1
	endif
	if CombineIndex2[k]!= 0 then
		set Z7X = Z7X + 1
	endif
	if CombineIndex3[k]!= 0 then
		set Z7X = Z7X + 1
	endif
	if CombineIndex4[k]!= 0 then
		set Z7X = Z7X + 1
	endif
	if CombineIndex5[k]!= 0 then
		set Z7X = Z7X + 1
	endif
	loop
		set j = LoadInteger(HY,'ITEM', i)
		if j > 0 and LoadBoolean(HY,'ITEM', i) == false then
			if (j == LoadInteger(HY,'ITEM', 51) and Z2X(HY,'ITEM', 51)) or(j == LoadInteger(HY,'ITEM', 52) and Z2X(HY,'ITEM', 52)) or(j == LoadInteger(HY,'ITEM', 53) and Z2X(HY,'ITEM', 53)) or(j == LoadInteger(HY,'ITEM', 54) and Z2X(HY,'ITEM', 54)) or(j == LoadInteger(HY,'ITEM', 55) and Z2X(HY,'ITEM', 55)) then
				call SaveItemHandle(HY,'ITEM', 100 + Z8X, LoadItemHandle(HY,'ITEM', i))
				call SaveBoolean(HY,'ITEM', i, true)
				call SaveInteger(HY,'ITEM', 200+ Z8X, i)
				set Z8X = Z8X + 1
			endif
		endif
		set i = i + 1
	exitwhen i >= Z6X
	endloop
	if Z8X != Z7X then
		set id = LoadInteger(HY,'ITEM', 51)
		if id != 0 then
			if E8O(KKX, id) then
				set Z7X = Z7X + 1
			endif
		endif
		set id = LoadInteger(HY,'ITEM', 52)
		if id != 0 then
			if E8O(KKX, id) then
				set Z7X = Z7X + 1
			endif
		endif
		set id = LoadInteger(HY,'ITEM', 53)
		if id != 0 then
			if E8O(KKX, id) then
				set Z7X = Z7X + 1
			endif
		endif
		set id = LoadInteger(HY,'ITEM', 54)
		if id != 0 then
			if E8O(KKX, id) then
				set Z7X = Z7X + 1
			endif
		endif
		set id = LoadInteger(HY,'ITEM', 55)
		if id != 0 then
			if E8O(KKX, id) then
				set Z7X = Z7X + 1
			endif
		endif
		if Z8X == Z7X then
			set i = 100 
			loop
				call UnitAddItem(LoadUnitHandle(OtherHashTable, GetHandleId(GetOwningPlayer(KKX)),'COUR'+ 1), LoadItemHandle(HY,'ITEM', i))
				call RemoveSavedHandle(HY,'ITEM', i)
				set i = i + 1
			exitwhen HaveSavedHandle(HY,'ITEM', i) == false
			endloop
		endif
		set d = LoadUnitHandle(OtherHashTable, GetHandleId(GetOwningPlayer(KKX)),'COUR'+ 1)
		if true then
			set x = GetUnitX(d)
			set y = GetUnitY(d)
			call SetUnitX(d, GetUnitX(KKX))
			call SetUnitY(d, GetUnitY(KKX))
			if IsUnitDeath(KKX) == false and IsUnitInRange(KKX, SentinelFountainOfLifeUnit, 1600) or IsUnitInRange(KKX, ScourgeFountainOfLifeUnit, 1600) then
				call Z3X(d, KKX, true, k)
				if GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 0), KKX)
				endif
				if GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 1), KKX)
				endif
				if GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 2), KKX)
				endif
				if GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 3), KKX)
				endif
				if GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 4), KKX)
				endif
				if GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 5), KKX)
				endif
			elseif IsUnitDeath(KKX) == false and XEO(KKX) then
				if XXO(UnitItemInSlot(d, 0)) and GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 0), KKX)
				endif
				if XXO(UnitItemInSlot(d, 1)) and GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 1), KKX)
				endif
				if XXO(UnitItemInSlot(d, 2)) and GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 2), KKX)
				endif
				if XXO(UnitItemInSlot(d, 3)) and GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 3), KKX)
				endif
				if XXO(UnitItemInSlot(d, 4)) and GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 4), KKX)
				endif
				if XXO(UnitItemInSlot(d, 5)) and GetUnitEmptyInventorySlotCount(KKX)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 5), KKX)
				endif
			elseif Y1X != null and IsUnitDeath(Y1X) == false and(IsUnitInRangeXY(Y1X, GetRectCenterX(SentinelFountainRect), GetRectCenterY(SentinelFountainRect), 1600) or IsUnitInRangeXY(Y1X, GetRectCenterX(ScourgeFountainRect), GetRectCenterY(ScourgeFountainRect), 1600)) then
				call SetUnitX(d, GetUnitX(Y1X))
				call SetUnitY(d, GetUnitY(Y1X))
				call Z3X(d, Y1X, true, k)
				if GetUnitEmptyInventorySlotCount(Y1X)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 0), Y1X)
				endif
				if GetUnitEmptyInventorySlotCount(Y1X)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 1), Y1X)
				endif
				if GetUnitEmptyInventorySlotCount(Y1X)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 2), Y1X)
				endif
				if GetUnitEmptyInventorySlotCount(Y1X)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 3), Y1X)
				endif
				if GetUnitEmptyInventorySlotCount(Y1X)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 4), Y1X)
				endif
				if GetUnitEmptyInventorySlotCount(Y1X)> 0 then
					call UnitDropItemTarget(d, UnitItemInSlot(d, 5), Y1X)
				endif
			endif
			call SetUnitX(d, x)
			call SetUnitY(d, y)
		endif
		call E4O(d)
		set d = null
	endif
	call UnitRemoveAbility(LoadUnitHandle(OtherHashTable, GetHandleId(GetOwningPlayer(KKX)),'COUR'+ 1),'AInv')
	call UnitAddAbility(LoadUnitHandle(OtherHashTable, GetHandleId(GetOwningPlayer(KKX)),'COUR'+ 1),'AInv')
	set Y1X = null
	set it = null
	set d = null
endfunction
