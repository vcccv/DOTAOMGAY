function EDO takes nothing returns boolean
	if IsUnitAlly(GetFilterUnit(), GetOwningPlayer(TempUnit)) and not IsUnitDummy(GetFilterUnit()) and UnitInventorySize(GetFilterUnit())> 1 and GetUnitTypeId(GetFilterUnit())!='ncop' and GetPlayerAlliance(GetOwningPlayer(GetFilterUnit()), GetOwningPlayer(TempUnit), ALLIANCE_SHARED_CONTROL) and GetOwningPlayer(TempUnit) != GetOwningPlayer(GetFilterUnit()) and IsUnitIllusion(GetFilterUnit()) == false and IsUnitDeath(GetFilterUnit()) == false then
		if IsUnitCourier(GetFilterUnit()) then
			set Q2 = Q2 + 1
			set MissileHitTargetUnit = GetFilterUnit()
		endif
	endif
	return false
endfunction
function EFO takes nothing returns boolean
	if IsUnitAlly(GetFilterUnit(), GetOwningPlayer(TempUnit)) and not IsUnitDummy(GetFilterUnit()) and UnitInventorySize(GetFilterUnit())> 1 and GetUnitTypeId(GetFilterUnit())!='ncop' and IsUnitIllusion(GetFilterUnit()) == false and IsUnitDeath(GetFilterUnit()) == false then
		if GetOwningPlayer(TempUnit) == GetOwningPlayer(GetFilterUnit()) then
			if IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) then
				if not IsUnitWard(GetFilterUnit()) then
					set MissileHitTargetUnit = GetFilterUnit()
				endif
			elseif IsUnitType(MissileHitTargetUnit, UNIT_TYPE_HERO) == false then
				set MissileHitTargetUnit = GetFilterUnit()
			endif
		endif
	endif
	return false
endfunction
function EGO takes unit whichUnit, integer EHO returns unit
	local group g = AllocationGroup(18)
	set TempUnit = whichUnit
	set MissileHitTargetUnit = null
	call GroupEnumUnitsInRange(g, GetUnitX(TempSellingUnit), GetUnitY(TempSellingUnit), 1300+ EHO, Condition(function EFO))
	if MissileHitTargetUnit == null then
		set Q2 = 0
		call DeallocateGroup(g)
		set g = AllocationGroup(19)
		call GroupEnumUnitsInRange(g, GetUnitX(TempSellingUnit), GetUnitY(TempSellingUnit), 1100+ EHO, Condition(function EDO))
		if Q2 > 1 then
			set MissileHitTargetUnit = null
		endif
	endif
	call DeallocateGroup(g)
	set g = null
	return MissileHitTargetUnit
endfunction
// 购买物品流程 或者捡起一些非实体物品也会触发
function EJO takes player whichPlayer, unit whichUnit, unit sellingUnit, integer itemIndex, real x, real y, integer charges, integer data returns nothing
	local unit 	  EMO = null
	local item 	  newItem = null
	local integer charges2
	set TempSellingUnit = sellingUnit
	if itemIndex < 0 then
		return
	endif
	if GetUnitPointValue(whichUnit) == 200 then
		set EMO = EGO(whichUnit, 0)
		if EMO == null then
			set EMO = EGO(whichUnit, 300)
		endif
	else
		set EMO = whichUnit
	endif
	if EMO == null or ECO(whichPlayer, EMO, GetRealItemIndex(itemIndex)) == false or X3 == false then
		// 如果合成不了
		if IsItemChargedByIndex(GetRealItemIndex(itemIndex)) then
			if GetUnitEmptyInventorySlotCount(EMO) == 0 or EMO == null then
				if EMO == null then
					call DeferredCreateItem(ItemPowerUpId[itemIndex], x, y, whichPlayer, true, charges)
				else
					if GetDistanceBetween(GetUnitX(EMO), GetUnitY(EMO), x, y)> 2000 then
						set x = GetUnitX(EMO)
						set y = GetUnitY(EMO)
						call InterfaceErrorForPlayer(whichPlayer, "物品栏满了！")
					endif
					call DeferredCreateItem(ItemPowerUpId[itemIndex], x, y, whichPlayer, true, charges)
				endif
			else
				set newItem = UnitAddItemById(EMO, ItemRealId[itemIndex])
				call SetItemCharges(newItem, charges)
				call SetItemPlayer(newItem, whichPlayer, true)
				call SetItemUserData(newItem, data)
			endif
		elseif IsItemPerishableByIndex(GetRealItemIndex(itemIndex)) then
			// 真假眼特殊操作
			if EMO != null and ( itemIndex == Item_ObserverWard or itemIndex == Item_SentryWard ) and GetStackingItemTargetByStackableWard(EMO) != null then
				// 捡取真假眼时，如果身上已有堆叠真假眼则增加充能
				set newItem = GetStackingItemTargetByStackableWard(EMO)
				if itemIndex == Item_ObserverWard then
					call AddObserverWardStack(newItem, GetPerishableItemChargesByIndex(itemIndex), true)
				elseif itemIndex == Item_SentryWard then
					call AddSentryWardStack(newItem, GetPerishableItemChargesByIndex(itemIndex), true)
				endif
			elseif EMO == null or(GetUnitEmptyInventorySlotCount(EMO) == 0 and GetItemOfTypeFromUnit(EMO, ItemRealId[itemIndex]) == null) then
				call DeferredCreateItem(ItemPowerUpId[itemIndex], x, y, whichPlayer, true, GetPerishableItemChargesByIndex(itemIndex))
			else
				set newItem = CreateItem(ItemPowerUpId[itemIndex], x, y)
				call SetItemPlayer(newItem, whichPlayer, true)
				call SetItemUserData(newItem, data)
				call SetItemCharges(newItem, GetPerishableItemChargesByIndex(itemIndex))
				call UnitAddItem(EMO, newItem)
			endif
		else
			if GetUnitEmptyInventorySlotCount(EMO) == 0 or EMO == null then
				if EMO == null then
					call DeferredCreateItem(ItemPowerUpId[itemIndex], x, y, whichPlayer, true, 0)
				else
					if GetDistanceBetween(GetUnitX(EMO), GetUnitY(EMO), x, y)> 2000 then
						set x = GetUnitX(EMO)
						set y = GetUnitY(EMO)
						call InterfaceErrorForPlayer(whichPlayer, "物品栏满了！")
					endif
					call DeferredCreateItem(ItemPowerUpId[itemIndex], x, y, whichPlayer, true, 0)
				endif
			else
				if itemIndex != Item_FlyingCourier then
					set newItem = UnitAddItemById(EMO, ItemRealId[itemIndex])
					call SetItemPlayer(newItem, whichPlayer, true)
					call SetItemUserData(newItem, 0)
				else
					call HMX(newItem, whichPlayer)
				endif
			endif
		endif
	else
		if IsUnitType(EMO, UNIT_TYPE_HERO) then
			if data == 0 then
				call StoreDrCacheData("PUI_" + I2S(GetPlayerId(GetOwningPlayer(EMO))), ItemRealId[GetRealItemIndex(itemIndex)])
			endif
		endif
	endif
	set EMO = null
	set newItem = null
endfunction
// 消耗品计数判定
function EPO takes player p, integer itemIndex returns nothing
	local integer i = GetPlayerId(p)
	if itemIndex == Item_ClarityPotion then
		set PlayerConsumablesCount[i] = PlayerConsumablesCount[i] + 1
	elseif itemIndex == Item_HealingSalve then
		set PlayerConsumablesCount[i] = PlayerConsumablesCount[i] + 1
	elseif itemIndex == Item_AncientTangoOfEssifation then
		set PlayerConsumablesCount[i] = PlayerConsumablesCount[i] + 4
	elseif itemIndex == Item_ObserverWard then
		set PlayerConsumablesCount[i] = PlayerConsumablesCount[i] + 1
		set PlayerWardCount[i] = PlayerWardCount[i] + 1
	elseif itemIndex == Item_SentryWard then
		set PlayerConsumablesCount[i] = PlayerConsumablesCount[i] + 2
		set PlayerWardCount[i] = PlayerWardCount[i] + 2
	elseif itemIndex == Item_TownPortalScroll then
		set PlayerConsumablesCount[i] = PlayerConsumablesCount[i] + 1
	elseif itemIndex == Item_DustOfAppearance then
		set PlayerConsumablesCount[i] = PlayerConsumablesCount[i] + 2
	elseif itemIndex == Item_GhostPotion then
		set PlayerConsumablesCount[i] = PlayerConsumablesCount[i] + 2
	elseif itemIndex == Item_WandOfIllusions then
		set PlayerConsumablesCount[i] = PlayerConsumablesCount[i] + 2
	endif
endfunction
