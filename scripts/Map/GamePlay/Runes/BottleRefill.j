function GLE takes nothing returns boolean
	local integer id
	local unit u
	local integer h
	if GetSpellAbilityId()=='A0H6' then
		set u = GetTriggerUnit()
		set h = GetHandleId(u)
		call SaveUnitHandle(HY, h,103, null)
		call SaveInteger(HY, h,104, 0)
		if (GetItemOfTypeFromUnit(GetTriggerUnit(), ItemRealId[Item_EmptyBottle]) != null or GetItemOfTypeFromUnit(GetTriggerUnit(), ItemDisabledId[Item_EmptyBottle]) != null) and(GetUnitTypeId(GetSpellTargetUnit())=='nfoh' or GetUnitTypeId(GetSpellTargetUnit())=='ndfl') then
			call SaveUnitHandle(HY, h,103, GetSpellTargetUnit())
		elseif ZNX(GetItemTypeId(GetSpellTargetItem())) then
			set id = ZAX(GetItemTypeId(GetSpellTargetItem()))
			call OQO(GetTriggerUnit(), id, true)
			call SaveInteger(HY, h,104, id)
			call SilentRemoveItem(GetSpellTargetItem())
		endif
	endif
	set u = null
	return false
endfunction
function AKO takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local item whichItem = GetManipulatedItem()
	local integer itemIndex = GetItemIndexEx(whichItem)
	local unit ALO
	local integer AMO
	local integer itemSlot
	local item RIO = null
	local integer APO
	local integer id
	if itemIndex == Item_EmptyBottle then
		set itemSlot = GetUnitItemSlot(u, whichItem)
		set ALO =(LoadUnitHandle(HY,(GetHandleId(u)),103))
		set AMO =(LoadInteger(HY,(GetHandleId(u)),104))
		if GetUnitTypeId(ALO)=='nfoh' or GetUnitTypeId(ALO)=='ndfl' then
			call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ReplenishMana\\SpiritTouchTarget.mdl", u, "overhead"))
			call IRX(GetOwningPlayer(u), "Abilities\\Spells\\Human\\Heal\\HealTarget.wav")
			set TempPlayer = GetItemPlayer(whichItem)
			call SilentRemoveItem(whichItem)
			set TempItem = CreateItemToUnitSlotByIndex(u, ItemRealId[Item_MagicalBottleCharges3], itemSlot)
			call SetItemPlayer(TempItem, TempPlayer, false)
			call SetItemUserData(TempItem, 1)
		elseif ZBX(AMO) then
			set APO = RNO(AMO)
			call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ReplenishMana\\SpiritTouchTarget.mdl", u, "overhead"))
			set TempPlayer = GetItemPlayer(whichItem)
			call SilentRemoveItem(whichItem)
			call DisableTrigger(UnitManipulatItemTrig)
			if GetOwningPlayer(u) == TempPlayer then
				set TempItem = CreateItemToUnitSlotByIndex(u, ItemRealId[APO], itemSlot)
			else
				set TempItem = CreateItemToUnitSlotByIndex(u, ItemDisabledId[APO], itemSlot)
			endif
			call EnableTrigger(UnitManipulatItemTrig)
			call SetItemPlayer(TempItem, TempPlayer, false)
			call SetItemUserData(TempItem, 1)
			set RIO = UnitItemInSlot(u, itemSlot)
			call RAO(u, RIO)
		endif
	elseif itemIndex == Item_MagicalBottleCharges3 then
		set itemSlot = GetUnitItemSlot(u, whichItem)
		set TempPlayer = GetItemPlayer(whichItem)
		call SilentRemoveItem(whichItem)
		set TempItem = CreateItemToUnitSlotByIndex(u, ItemRealId[Item_MagicalBottleCharges2], itemSlot)
		call SetItemPlayer(TempItem, TempPlayer, false)
		call SetItemUserData(TempItem, 1)
	elseif itemIndex == Item_MagicalBottleCharges2 then
		set itemSlot = GetUnitItemSlot(u, whichItem)
		set TempPlayer = GetItemPlayer(whichItem)
		call SilentRemoveItem(whichItem)
		set TempItem = CreateItemToUnitSlotByIndex(u, ItemRealId[Item_MagicalBottleCharges1], itemSlot)
		call SetItemPlayer(TempItem, TempPlayer, false)
		call SetItemUserData(TempItem, 1)
	elseif itemIndex == Item_MagicalBottleCharges1 then
		set itemSlot = GetUnitItemSlot(u, whichItem)
		set TempPlayer = GetItemPlayer(whichItem)
		call SilentRemoveItem(whichItem)
		set TempItem = CreateItemToUnitSlotByIndex(u, ItemRealId[Item_EmptyBottle], itemSlot)
		call SetItemPlayer(TempItem, TempPlayer, false)
		//call SetItemUserData(TempItem, 0) // 我实在不知道这里为什么原来是0，可能依赖于某种bug实现？
		call SetItemUserData(TempItem, 1)
	elseif IsItemRuneMagicalBottleByIndex(itemIndex) then
		// 如果是神符版本的魔瓶 则变为充能3
		set C2V = true
		set itemSlot = GetUnitItemSlot(u, whichItem)
		set id = GWX(itemIndex)
		if id > 0 then
			set RIO = CreateItem(id, GetUnitX(u), GetUnitY(u))
		else
			set RIO = null
		endif
		set TempPlayer = GetItemPlayer(whichItem)
		call SilentRemoveItem(whichItem)
		set TempItem = CreateItemToUnitSlotByIndex(u, ItemRealId[Item_MagicalBottleCharges3], itemSlot)
		call SetItemPlayer(TempItem, TempPlayer, false)
		call SetItemUserData(TempItem, 1)
		call UnitAddItem(u, RIO)
		set C2V = false
	endif
	set u = null
	set whichItem = null
	set ALO = null
	set RIO = null
endfunction
