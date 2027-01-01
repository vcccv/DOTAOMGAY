function RDO takes item whichItem, unit whichUnit, boolean RFO returns nothing
	local integer itemIndex = GetItemIndexEx(whichItem)
	local integer h = GetHandleId(whichUnit)
	local string s = ""
	// 宝石
	if (itemIndex == Item_GemOfTrueSight and GZX(whichUnit, Item_GemOfTrueSight, whichItem) == null) or(itemIndex == Item_GemOfTrueSight_CourierEdition and GZX(whichUnit, Item_GemOfTrueSight_CourierEdition, whichItem) == null) then
		if IsPlayerAlly(LocalPlayer, GetOwningPlayer(whichUnit)) or IsPlayerObserverEx(LocalPlayer) then
			set s = "Abilities\\Spells\\Human\\MagicSentry\\MagicSentryCaster.mdl"
		endif
		if RFO then
			if GetUnitEmptyInventorySlotCount(whichUnit)> 0 or GetItemType(whichItem) == ITEM_TYPE_PERMANENT or GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN then
				if GetUnitAbilityLevel(whichUnit,'A26A') == 0 and GetUnitAbilityLevel(whichUnit,'A26B') == 0 then
					if s == "Abilities\\Spells\\Human\\MagicSentry\\MagicSentryCaster.mdl" then
						call UnitAddPermanentAbility(whichUnit,'A26A')
					else
						call UnitAddPermanentAbility(whichUnit,'A26B')
					endif
				endif
			endif
		else
			if not(GetUnitAbilityLevel(whichUnit,'A26A') == 0 and GetUnitAbilityLevel(whichUnit,'A26B') == 0) then
				call UnitRemoveAbility(whichUnit,'A26B')
				call UnitRemoveAbility(whichUnit,'A26A')
				call RemoveSavedHandle(HY, h, 670)
			endif
		endif
	endif
endfunction
function RGO takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local integer i = 0
	local integer k = UnitInventorySize(u)
	local item it
	local integer pid = GetPlayerId(GetOwningPlayer(u))
	call RemoveSavedHandle(HY, GetHandleId(u),'INVR')
	call DestroyTimer(t)
	loop
		set it = UnitItemInSlot(u, i)
		if it != null then
			call StoreDrCacheData("LoD_INV_" + I2S(pid), GetItemTypeId(it))
		endif
		set i = i + 1
	exitwhen i > k
	endloop
	set it = null
	set t = null
	set u = null
endfunction
function RHO takes unit u returns nothing
	local timer t
	local integer h
	local integer hu = GetHandleId(u)
	if GV == false then
		return
	endif
	if not HaveSavedHandle(HY, hu,'INVR') then
		set t = CreateTimer()
		set h = GetHandleId(t)
		call SaveTimerHandle(HY, hu,'INVR', t)
		call TimerStart(t, .1, false, function RGO)
		call SaveUnitHandle(HY, h, 0, u)
		set t = null
	else
		call TimerStart(LoadTimerHandle(HY, hu,'INVR'), .1, false, function RGO)
	endif
endfunction

function RJO takes nothing returns boolean
	local unit whichUnit = GetTriggerUnit()
	local item whichItem = GetManipulatedItem()
	local integer id = GetItemTypeId(whichItem)
	if whichItem == null or IsUnitIllusion(whichUnit) or not IsUnitType(whichUnit, UNIT_TYPE_HERO) or GetItemTypeId(whichItem)=='I02M' then
		set whichUnit = null
		set whichItem = null
		return false
	endif
	if GetItemIndexEx(whichItem)> 0 then
		if (GetTriggerEventId() == EVENT_PLAYER_UNIT_DROP_ITEM and GetItemType(whichItem) != ITEM_TYPE_PURCHASABLE) or GetTriggerEventId() == EVENT_PLAYER_UNIT_PAWN_ITEM then
			call RDO(whichItem, whichUnit, false)
			call StoreDrCacheData("DRI_" + I2S(GetPlayerId(GetOwningPlayer(whichUnit))), ItemRealId[GetRealItemIndex(GetItemIndexEx(whichItem))])
			call RHO(whichUnit)
		elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_PICKUP_ITEM then
			call RDO(whichItem, whichUnit, true)
			call StoreDrCacheData("PUI_" + I2S(GetPlayerId(GetOwningPlayer(whichUnit))), ItemRealId[GetRealItemIndex(GetItemIndexEx(whichItem))])
			call RHO(whichUnit)
		endif
	endif
	set whichUnit = null
	set whichItem = null
	return false
endfunction
