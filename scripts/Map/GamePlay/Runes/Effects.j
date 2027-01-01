function OQO takes unit trigUnit, integer OSO, boolean OTO returns nothing
	local string OUO
	local string s
	local player p = GetOwningPlayer(trigUnit)
	local real d = 2
	local string OWO = "Use"
	if OTO then
		set OWO = "Store"
	endif
	if OSO =='I006'or OSO == ZIX('I006') then
		set OUO = "|c00ff0000" + GetObjectName('n0JQ') + "|r"
		call StoreDrCacheData("Rune" + OWO + "1", GetPlayerId(p))
	elseif OSO =='I008'or OSO == ZIX('I008') then
		set OUO = "|c0000ff00" + GetObjectName('n0JN') + "|r"
		call StoreDrCacheData("Rune" + OWO + "2", GetPlayerId(p))
	elseif OSO =='I00K'or OSO == ZIX('I00K') then
		set OUO = "|c000000ff" + GetObjectName('n0K3') + "|r"
		call StoreDrCacheData("Rune" + OWO + "3", GetPlayerId(p))
	elseif OSO =='I007'or OSO == ZIX('I007') then
		set OUO = "|c00afaf00" + GetObjectName('n0K2') + "|r"
		call StoreDrCacheData("Rune" + OWO + "4", GetPlayerId(p))
	elseif OSO =='I00J'or OSO == ZIX('I00J') then
		set OUO = "|c00652DC1" + GetObjectName('n0K4') + "|r"
		call StoreDrCacheData("Rune" + OWO + "5", GetPlayerId(p))
	elseif OSO =='I0QA'or OSO == ZIX('I0QA') then
		set OUO = "|c00ffff01" + "赏金神符" + "|r"
		call StoreDrCacheData("Rune" + OWO + "6", GetPlayerId(p))
	endif
	if OTO then
		set s = PlayerColorHex[GetPlayerId(p)] + GetUnitName(trigUnit) + "|r " + GetObjectName('n0GU') + "|r " + OUO + " " + GetObjectName('n0GW')
		set d = 1
	else
		if C2V then
			set s = PlayerColorHex[GetPlayerId(p)] + GetUnitName(trigUnit) + "|r " + GetObjectName('n0GV') + "|r " + OUO + " " + GetObjectName('n0GW')
		else
			set s = PlayerColorHex[GetPlayerId(p)] + GetUnitName(trigUnit) + "|r " + GetObjectName('n0GT') + "|r " + OUO + " " + GetObjectName('n0GW')
		endif
	endif
	if (IsPlayerAlly(LocalPlayer, p) and LocalPlayer!= p) or IsPlayerObserverEx(LocalPlayer) or TEST_MODE then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, d, s)
	endif
	set p = null
endfunction
/*
function OYO takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit targetUnit = LoadUnitHandle(HY, h, 0)
	local integer buffId = LoadInteger(HY, h, 0)
	local real OZO = LoadReal(HY, h, 0)
	local real O_O = LoadReal(HY, h, 1)
	local real WLV = LoadReal(HY, h, 2)
	if UnitAlive(targetUnit) and GetUnitAbilityLevel(targetUnit, buffId)> 0 then
		if O_O > 0 then
			call SetUnitState(targetUnit, UNIT_STATE_MANA, GetUnitState(targetUnit, UNIT_STATE_MANA) + O_O / WLV * .1)
		endif
		if OZO > 0 and OYX(targetUnit) == false then
			call SetWidgetLife(targetUnit, GetWidgetLife(targetUnit) + OZO / WLV * .1)
		endif
	else
		call SaveBoolean(ObjectHashTable, GetHandleId(targetUnit), buffId, false)
		call PauseTimer(t)
		call FlushChildHashtable(HY, h)
		call DestroyTimer(t)
	endif
	set t = null
	set targetUnit = null
endfunction
function AddUnitBuffHealing takes unit sourceUnit, unit targetUnit, ability targetBuff, real hp, real mp, real durtaion, integer buffId returns nothing
	local SimpleTick tick
	local TableArray table = SimpleTickTable
	local integer    h 	   = tick

	set table[h].unit['s'] = sourceUnit
	set table[h].unit['t'] = targetUnit

	set table[h].real['h'] = hp / duration * 0.1
	set table[h].real['m'] = mp / duration * 0.1
	set table[h].real['d'] = duration
	
	set table[h].integer['b'] = buffId

	call tick.Start(0.1, true, function UnitBuffHealingOnUpdate)

	
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, .1, true, function OYO)
	call SaveUnitHandle(HY, h, 0, targetUnit)
	call SaveBoolean(ObjectHashTable, GetHandleId(targetUnit), buffId, true)
	call SaveInteger(HY, h, 0, buffId)
	call SaveReal(HY, h, 0, hp)
	call SaveReal(HY, h, 1, mp)
	call SaveReal(HY, h, 2, durtaion)
	set t = null
endfunction
*/
function O1O takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit targetUnit = LoadUnitHandle(HY, h, 0)
	local integer O2O = LoadInteger(HY, h, 1)
	local integer buffId = LoadInteger(HY, h, 0)
	local real O3O = LoadReal(HY, h, 0)
	local real WLV = LoadReal(HY, h, 1)
	if UnitAlive(targetUnit) and GetUnitAbilityLevel(targetUnit, buffId)> 0 then
		if O2O =='00MP' then
			call SetUnitState(targetUnit, UNIT_STATE_MANA, GetUnitState(targetUnit, UNIT_STATE_MANA) + O3O / WLV * .1)
		elseif O2O =='00HP' then
			if OYX(targetUnit) == false then
				call SetWidgetLife(targetUnit, GetWidgetLife(targetUnit) + O3O / WLV * .1)
			endif
		endif
	else
		call PauseTimer(t)
		call FlushChildHashtable(HY, h)
		call DestroyTimer(t)
	endif
	set t = null
	set targetUnit = null
endfunction
function SmoothHealingSystem takes nothing returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	local unit targetUnit = GetSpellTargetUnit()
	call TimerStart(t, .1, true, function O1O)
	call SaveUnitHandle(HY, h, 0, targetUnit)
	if GetSpellAbilityId()=='AIpl' or GetSpellAbilityId()=='A1WA' then
		call SaveInteger(HY, h, 0,'BIrm')
		call SaveInteger(HY, h, 1,'00MP')
		call SaveReal(HY, h, 0, 170)
		call SaveReal(HY, h, 1, 45)
	else
		call SaveInteger(HY, h, 0,'B02Z')
		call SaveInteger(HY, h, 1,'00HP')
		call SaveReal(HY, h, 0, 400)
		call SaveReal(HY, h, 1, 10)
	endif
	set t = null
	set targetUnit = null
endfunction
function O4O takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit trigUnit =(LoadUnitHandle(HY, h, 14))
	if GetUnitAbilityLevel(trigUnit,'B01S') == 0 or(GetWidgetLife(trigUnit) == GetUnitState(trigUnit, UNIT_STATE_MAX_LIFE) and GetUnitState(trigUnit, UNIT_STATE_MANA) == GetUnitState(trigUnit, UNIT_STATE_MAX_MANA)) then
		call UnitRemoveAbility(trigUnit,'B01S')
		call UnitRemoveAbility(trigUnit,'B04A')
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set trigUnit = null
	return false
endfunction
function O5O takes unit trigUnit, item whichItem returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, .5, true)
	call TriggerAddCondition(t, Condition(function O4O))
	call SaveUnitHandle(HY, h, 14, trigUnit)
	set t = null
	if LoadBoolean(ObjectHashTable, GetHandleId(trigUnit),'B01S') == false then
		//call O0O( 3000, 2000, 30,'B01S', trigUnit)
 		call UnitAddBuffByPolarity(trigUnit, trigUnit, 'B01S', 1, 30., true, BUFF_LEVEL1)
	endif
endfunction
function O6O takes unit trigUnit, item whichItem returns nothing
	local unit u = trigUnit
	local real x = GetUnitX(u)
	local real y = GetUnitY(u)
	local unit dummyCaster = CreateUnit(GetOwningPlayer(u),'e00E', x, y, 0)
	call UnitAddAbility(dummyCaster,'A0GR')
	call IssueTargetOrderById(dummyCaster, 852274, u)
	call IssueTargetOrderById(dummyCaster, 852274, u)
	set u = null
	set dummyCaster = null
endfunction
function O7O takes nothing returns nothing
	local unit O8O = LoadUnitHandle(HY, 690, 1)
	local integer O9O = 0
	local timer t = GetExpiredTimer()
	loop
	exitwhen O9O > 6
		if GetItemTypeId(UnitItemInSlot(O8O, O9O)) == 0 then
			call UnitRemoveItemFromSlot(O8O, O9O)
		endif
		set O9O = O9O + 1
	endloop
	call DestroyTimerAndFlushHT_P(t)
	set t = null
	set O8O = null
endfunction
function RVO takes unit u returns nothing
	local integer m = IMaxBJ(0, R2I((GetGameTime()-PickModeElapsed)/ 60))
	local integer g
	local integer xp
	if NV then
		set g = 100 
		set xp = 100 
	else
		set g = m * 2 + 50
		set xp = m * 5 + 50
	endif
	if GetUnitAbilityLevel(u,'B00X') != 0 then
		set g = R2I(g *(GetUnitAbilityLevel(u,'A0O3')* .5 + 2.5))
	endif
	call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\ResourceItems\\ResourceEffectTarget.mdl", u, "origin"))
	call PlayerAddUnitUnreliableGold(GetOwningPlayer(u), u, g)
	if IsUnitType(u, UNIT_TYPE_HERO) then
		call AddHeroXPSimple(u, xp, true)
	endif
endfunction
function REO takes unit u, integer id returns nothing
	local item it = CreateItem(ZAX(id), GetUnitX(u), GetUnitY(u))
	if UnitAddItem(u, it) and GetWidgetLife(it)<= 0 then
	else
		call RemoveItem(it)
	endif
	set it = null
endfunction
function RXO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY, h, 26))
	local integer ROO =(LoadInteger(HY, h, 98))
	local item whichItem = UnitItemInSlot(u, ROO)
	local integer RRO =(LoadInteger(HY, h, 105))
	local item RIO
	local integer itemSlot
	local integer id
	local integer TZE = GetItemIndexEx(whichItem)
	if whichItem != null and IsItemRuneMagicalBottleByIndex(TZE) and GetHandleId(whichItem) == RRO and UnitAlive(u) and UnitAlive(u) then
		set id = GWX(TZE)
		set itemSlot = GetUnitItemSlot(u, whichItem)
		set TempPlayer = GetItemPlayer(whichItem)
		call SilentRemoveItem(whichItem)
		set TempItem = CreateItemToUnitSlotByIndex(u, ItemRealId[Item_MagicalBottleCharges3], itemSlot)
		call SetItemPlayer(TempItem, TempPlayer, false)
		call SetItemUserData(TempItem, 1)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		call UZV(u, id)
	endif
	set t = null
	set u = null
	set whichItem = null
	set RIO = null
	return false
endfunction
function RAO takes unit u, item RIO returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local integer ROO = GetUnitItemSlot(u, RIO)
	call SaveInteger(HY, h, 98,(ROO))
	call SaveInteger(HY, h, 105,(GetHandleId(RIO)))
	call SaveUnitHandle(HY, h, 26,(u))
	call TriggerRegisterTimerEvent(t, 120, true)
	call TriggerAddCondition(t, Condition(function RXO))
	set t = null
endfunction
function RNO takes integer itemId returns integer
	if itemId =='I006' then
		return Item_MagicalBottle_Haste
	elseif itemId =='I008' then
		return Item_MagicalBottle_Regeneration
	elseif itemId =='I00J' then
		return Item_MagicalBottle_Invisibility
	elseif itemId =='I00K' then
		return Item_MagicalBottle_DoubleDamage
	elseif itemId =='I007' then
		return Item_MagicalBottle_Illusion
	elseif itemId =='I0QA' then
		return Item_MagicalBottle_Bounty
	endif
	return - 1
endfunction
function RBO takes unit u returns nothing
	call UnitAddAbilityToTimed(u,'A3FL', 1, 45,'B01P')
	call UnitMakeAbilityPermanent(u, true,'A3FK')
	call SetAllPlayerAbilityUnavailable('A3FL')
endfunction
function RCO takes unit trigUnit, item whichItem returns nothing
	local item it
	local integer i
	local integer k
	local boolean borrowed = false
	if ZNX(GetItemTypeId(whichItem)) then
		set it = GetItemOfTypeFromUnit(trigUnit, ItemRealId[Item_EmptyBottle])
		if it == null then
			set it = GetItemOfTypeFromUnit(trigUnit, ItemRealId[Item_MagicalBottleCharges1])
		endif
		if it == null then
			set it = GetItemOfTypeFromUnit(trigUnit, ItemRealId[Item_MagicalBottleCharges2])
		endif
		if it == null then
			set it = GetItemOfTypeFromUnit(trigUnit, ItemRealId[Item_MagicalBottleCharges3])
		endif
		if it == null then
			set it = GetItemOfTypeFromUnit(trigUnit, ItemDisabledId[Item_EmptyBottle])
		endif
		if it == null then
			set it = GetItemOfTypeFromUnit(trigUnit, ItemDisabledId[Item_MagicalBottleCharges1])
		endif
		if it == null then
			set it = GetItemOfTypeFromUnit(trigUnit, ItemDisabledId[Item_MagicalBottleCharges2])
		endif
		if it == null then
			set it = GetItemOfTypeFromUnit(trigUnit, ItemDisabledId[Item_MagicalBottleCharges3])
		endif
		if it != null then
			if XI[GetPlayerId(GetOwningPlayer(trigUnit))]== false then
				set i = GetUnitItemSlot(trigUnit, it)
				set k = RNO(ZAX(GetItemTypeId(whichItem)))
				call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ReplenishMana\\SpiritTouchTarget.mdl", trigUnit, "overhead"))
				set TempPlayer = GetItemPlayer(it)
				call SilentRemoveItem(it)
				call DisableTrigger(UnitManipulatItemTrig)
				if GetOwningPlayer(trigUnit) == TempPlayer then
					set TempItem = CreateItemToUnitSlotByIndex(trigUnit, ItemRealId[k], i)
				else
					set TempItem = CreateItemToUnitSlotByIndex(trigUnit, ItemDisabledId[k], i)
				endif
				call EnableTrigger(UnitManipulatItemTrig)
				call SetItemPlayer(TempItem, TempPlayer, false)
				call SetItemUserData(TempItem, 1)
				set it = UnitItemInSlot(trigUnit, i)
				call RAO(trigUnit, it)
				call OQO(trigUnit, GetItemTypeId(whichItem), true)
			else
				set i = GetUnitItemSlot(trigUnit, it)
				set k = Item_MagicalBottleCharges3
				call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ReplenishMana\\SpiritTouchTarget.mdl", trigUnit, "overhead"))
				set TempPlayer = GetItemPlayer(it)
				call SilentRemoveItem(it)
				call DisableTrigger(UnitManipulatItemTrig)
				if GetOwningPlayer(trigUnit) == TempPlayer then
					set TempItem = CreateItemToUnitSlotByIndex(trigUnit, ItemRealId[k], i)
				else
					set TempItem = CreateItemToUnitSlotByIndex(trigUnit, ItemDisabledId[k], i)
				endif
				call EnableTrigger(UnitManipulatItemTrig)
				call SetItemPlayer(TempItem, TempPlayer, false)
				call SetItemUserData(TempItem, 1)
				call REO(trigUnit, GetItemTypeId(whichItem))
			endif
		else
			call REO(trigUnit, GetItemTypeId(whichItem))
		endif
	elseif ZBX(GetItemTypeId(whichItem)) then
		call OQO(trigUnit, GetItemTypeId(whichItem), false)
	endif
	if GetItemTypeId(whichItem)=='I007' then
		call O6O(trigUnit, whichItem)
	elseif GetItemTypeId(whichItem)=='I0QA' then
		call RVO(trigUnit)
	elseif GetItemTypeId(whichItem)=='I00J' then
		if GetUnitAbilityLevel(trigUnit,'B09Y')> 0 then
			call UnitRemoveAbility(trigUnit,'B09Y')
			call UnitRemoveAbility(trigUnit,'B01Q')
			call DisableTrigger(GetTriggeringTrigger())
			call UnitAddItemById(trigUnit,'I00J')
			call EnableTrigger(GetTriggeringTrigger())
		endif
	elseif GetItemTypeId(whichItem)=='I008' then
		call O5O(trigUnit, whichItem)
	elseif GetItemTypeId(whichItem)=='I00K' then
		call RBO(trigUnit)
	endif
	set it = null
endfunction
