function AVO takes unit u, integer d returns nothing
	local integer array b
	local integer a = d
	local integer c = 1
	local integer i = 0
	local integer z
	local real hp
	if d == 0 then
		set hp = GetUnitState(u, UNIT_STATE_MAX_LIFE)-GetWidgetLife(u)
	endif
	if d < 1 then
		call UnitRemoveAbility(u, PB[0])
		call UnitRemoveAbility(u, PB[1])
		call UnitRemoveAbility(u, PB[2])
		call UnitRemoveAbility(u, PB[3])
		call UnitRemoveAbility(u, PB[4])
		call SetWidgetLife(u, RMaxBJ(GetUnitState(u, UNIT_STATE_MAX_LIFE)-hp, 1))
		return
	endif
	loop
	exitwhen c == 0
		set c = a / 2
		set b[i] = a -c * 2
		set a = c
		set i = i + 1
	endloop
	set z = 4
	set i = 0
	loop
	exitwhen i > z
		if b[i]== 1 then
			call UnitAddPermanentAbility(u, PB[i])
		else
			call UnitRemoveAbility(u, PB[i])
		endif
		set i = i + 1
	endloop
endfunction
function AEO takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(ObjectHashTable, h, 0)
	local real AXO = LoadReal(ObjectHashTable, h, 0)
	if GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
		if GetItemOfTypeFromUnit(u, ItemRealId[Item_ArmletOfMordiggianActivated]) == null then
			call SetHeroStr(u, IMaxBJ(GetHeroStr(u, false)-LoadInteger(OtherHashTable, GetHandleId(u),'ARML'), 1), true)
			call SaveInteger(OtherHashTable, GetHandleId(u),'ARML', 0)
			if IsTriggerEnabled(t) then
				call FlushChildHashtable(ObjectHashTable, h)
				call DestroyTrigger(t)
			endif
			set t = null
			set u = null
			return
		endif
		if GetTriggerEvalCount(t)<= 25 then
			call SetHeroStr(u, GetHeroStr(u, false) + 1, true)
			call SaveInteger(OtherHashTable, GetHandleId(u),'ARML', GetTriggerEvalCount(t))
			if UnitAlive(u) then
			endif
		endif
	else
		call SetHeroStr(u, IMaxBJ(GetHeroStr(u, false)-LoadInteger(OtherHashTable, GetHandleId(u),'ARML'), 1), true)
		call SaveInteger(OtherHashTable, GetHandleId(u),'ARML', 0)
		if IsTriggerEnabled(t) then
			call FlushChildHashtable(ObjectHashTable, h)
			call DestroyTrigger(t)
		endif
	endif
	set t = null
	set u = null
endfunction
function AOO takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local trigger t
	local real AXO
	if GetTriggerEventId() == EVENT_PLAYER_UNIT_DROP_ITEM then
		if GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianDeactivated or GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianDeactivated_CourierEdition then
			call UnitRemoveAbility(u,'A44Q')
			if GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianDeactivated then
				call AVO(u, 0)
			endif
		endif
		if GetItemIndex(GetManipulatedItem()) == Item_Satanic then
			call UnitRemoveAbility(u,'A1BW')
		endif
		if GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianActivated or GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianActivated_CourierEdition then
			call UnitRemoveAbility(u,'A44Q')
			call UnitRemoveAbility(u,'A0UK')
			if HaveSavedHandle(HY, GetHandleId(u),'ARML') then
				call TriggerEvaluate(LoadTriggerHandle(HY, GetHandleId(u),'ARML'))
			endif
			if GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianActivated then
			endif
		endif
	endif
	if GetTriggerEventId() == EVENT_PLAYER_UNIT_PICKUP_ITEM then
		if GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianDeactivated or GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianDeactivated_CourierEdition then
			call UnitAddPermanentAbility(u,'A44Q')
			if GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianDeactivated then
				call AVO(u, 0)
			endif
		endif
		if GetItemIndex(GetManipulatedItem()) == Item_Satanic then
			call UnitAddPermanentAbility(u,'A1BW')
		endif
		if GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianActivated or GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianActivated_CourierEdition then
			call UnitAddPermanentAbility(u,'A44Q')
			call UnitAddPermanentAbility(u,'A0UK')
			if GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianActivated then
				set t = CreateTrigger()
				call TriggerRegisterTimerEvent(t, .6 / 25, true)
				set AXO = GetUnitState(GetTriggerUnit(), UNIT_STATE_MAX_LIFE)-GetWidgetLife(GetTriggerUnit())
				call SaveUnitHandle(ObjectHashTable, GetHandleId(t), 0, u)
				call SaveBoolean(OtherHashTable, GetHandleId(u), 20, true)
				call SaveReal(ObjectHashTable, GetHandleId(t), 0, AXO)
				call TriggerAddCondition(t, Condition(function AEO))
				if HaveSavedHandle(HY, GetHandleId(u),'ARML') then
					call TriggerEvaluate(LoadTriggerHandle(HY, GetHandleId(u),'ARML'))
				endif
				call SaveTriggerHandle(HY, GetHandleId(u),'ARML', t)
				set t = null
				call StartTimedUnitFlag(u, 4298, .6)
			endif
		endif
	endif
	set u = null
endfunction
function ARO takes nothing returns boolean
	local integer itemIndex = GetItemIndex(GetManipulatedItem())
	if GetItemType(GetManipulatedItem()) == ITEM_TYPE_PERMANENT  	/*
		*/ and (itemIndex == Item_ArmletOfMordiggianActivated 	 	/*
		*/ 	 or itemIndex == Item_ArmletOfMordiggianDeactivated 	/*
		*/ 	 or itemIndex == Item_Satanic 							/*
		*/ 	 or itemIndex == Item_Bloodstone) then
		call AOO()
	endif
	return false
endfunction
function AIO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit trigUnit =(LoadUnitHandle(HY, h, 14))
	local item whichItem =(LoadItemHandle(HY, h, 96))
	if GetTriggerEventId() == EVENT_UNIT_DROP_ITEM and GetManipulatedItem() == whichItem then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	elseif GetTriggerEventId() != EVENT_UNIT_DROP_ITEM then
		if LoadInteger(HY, GetHandleId(trigUnit), 4310) != 1 and IsUnitCourier(trigUnit) == false and RFX(trigUnit) == false then
			call SetWidgetLife(trigUnit, RMaxBJ(GetWidgetLife(trigUnit)-40., 1))
		endif
	endif
	set t = null
	set trigUnit = null
	set whichItem = null
	return false
endfunction
function AAO takes nothing returns nothing
	local unit trigUnit = GetTriggerUnit()
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, 1, true)
	call TriggerRegisterUnitEvent(t, trigUnit, EVENT_UNIT_DROP_ITEM)
	call TriggerAddCondition(t, Condition(function AIO))
	call SaveUnitHandle(HY, h, 14,(trigUnit))
	call SaveItemHandle(HY, h, 96,(GetManipulatedItem()))
	set t = null
	set trigUnit = null
endfunction
function ANO takes nothing returns boolean
	if GetItemType(GetManipulatedItem()) == ITEM_TYPE_PERMANENT and(GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianActivated or(GetItemIndex(GetManipulatedItem()) == Item_ArmletOfMordiggianActivated_CourierEdition and DRX(GetTriggerUnit()))) then
		call AAO()
	endif
	return false
endfunction
