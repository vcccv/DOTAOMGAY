function ABO takes unit u returns boolean
	local item ACO = CreateItem('I0KK', GetUnitX(u), GetUnitY(u))
	local boolean result = UnitAddItem(u, ACO)
	if result == false then
		call RemoveItem(ACO)
	endif
	set ACO = null
	return result
endfunction
function ADO takes unit trigUnit, item whichItem, integer itemSlot returns item
	local real x = GetHeroRevivalPointX(trigUnit)
	local real y = GetHeroRevivalPointY(trigUnit)
	local integer i = 0
	local boolean array hasDummyItem
	local item dummyItem
	loop
	exitwhen i >(UnitInventorySize(trigUnit)-1)
		if UnitItemInSlot(trigUnit, i) == null and i != itemSlot then
			set dummyItem = CreateItem('I02M', x, y)
			call UnitAddItem(trigUnit, dummyItem)
			set hasDummyItem[i] = true
		else
			set hasDummyItem[i] = false
		endif
		if i == itemSlot then
			call UnitAddItem(trigUnit, whichItem)
		endif
		set i = i + 1
	endloop
	set i = 0
	loop
	exitwhen i > 5
		if hasDummyItem[i] then
			call RemoveItem(UnitItemInSlot(trigUnit, i))
		endif
		set i = i + 1
	endloop
	set TempItem = whichItem
	set dummyItem = null
	return TempItem
endfunction
function AFO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY, h, 14))
	local integer i = 0
	local item WNE
	local integer itemIndex
	local unit dummyCaster
	local item RIO
	local item it = null
	if GetTriggerEventId() == EVENT_WIDGET_DEATH then
		call SaveBoolean(HY,(GetHandleId(u)),102,(false))
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	elseif ABO(u) == false then
		call TriggerRegisterTimerEvent(t, 5.5, false)
	else
		call SaveBoolean(HY,(GetHandleId(u)),102,(false))
		call DisableTrigger(UnitManipulatItemTrig)
		if CJV[GetPlayerId(GetOwningPlayer(u))]> 0 then
			set it = UnitAddItemById(u,'I0HM')
			if GetWidgetLife(it)> 0 then
				call RemoveItem(it)
			endif
			set it = null
		endif
		loop
		exitwhen i > 5
			set WNE = UnitItemInSlot(u, i)
			set itemIndex = GetItemIndex(WNE)
			if itemIndex == Item_DisabledLinkenSphere then
				set TempPlayer = GetItemPlayer(WNE)
				call RemoveItem(WNE)
				set dummyCaster = CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
				call UnitAddAbility(dummyCaster,'AInv')
				set RIO = UnitAddItemById(dummyCaster, ItemRealId[Item_LinkenSphere])
				call UnitUseItem(dummyCaster, RIO)
				set TempItem = ADO(u, RIO, i)
				call SetItemPlayer(RIO, TempPlayer, false)
				call SetItemUserData(RIO, 1)
				call UnitRemoveAbility(dummyCaster,'AInv')
				set dummyCaster = null
				set RIO = null
			endif
			set WNE = null
			set i = i + 1
		endloop
		call EnableTrigger(UnitManipulatItemTrig)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set u = null
	set WNE = null
	set dummyCaster = null
	set RIO = null
	return false
endfunction
function AGO takes unit u returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local integer i = 0
	local item WNE = null
	local integer itemIndex
	local unit dummyCaster = null
	local item RIO = null
	call DisableTrigger(UnitManipulatItemTrig)
	call SaveBoolean(HY,(GetHandleId(u)),102,(true))
	call TriggerRegisterTimerEvent(t, 17, false)
	call TriggerRegisterDeathEvent(t, u)
	call TriggerAddCondition(t, Condition(function AFO))
	call SaveUnitHandle(HY, h, 14,(u))
	loop
	exitwhen i > 5
		set WNE = UnitItemInSlot(u, i)
		set itemIndex = GetItemIndex(WNE)
		if itemIndex == Item_LinkenSphere or itemIndex == Item_DisabledLinkenSphere then
			set TempPlayer = GetItemPlayer(WNE)
			call RemoveItem(WNE)
			set dummyCaster = CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
			call UnitAddAbility(dummyCaster,'AInv')
			set RIO = UnitAddItemById(dummyCaster, ItemRealId[Item_DisabledLinkenSphere])
			call UnitUseItem(dummyCaster, RIO)
			set TempItem = ADO(u, RIO, i)
			call SetItemPlayer(RIO, TempPlayer, false)
			call SetItemUserData(RIO, 1)
			call UnitRemoveAbility(dummyCaster,'AInv')
			call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\DispelMagic\\DispelMagicTarget.mdl", u, "origin"))
			set dummyCaster = null
			set RIO = null
		endif
		set WNE = null
		set i = i + 1
	endloop
	call EnableTrigger(UnitManipulatItemTrig)
	set t = null
endfunction
function AHO takes nothing returns boolean
	local integer i = 1
	local unit u = null
	local integer id
	if IsGameEnd then
		return false
	endif
	if CWV > 0 then
		loop
		exitwhen i > 5
			set id = GetPlayerId(SentinelPlayers[i])
			set u = PlayerHeroes[id]
			if CJV[id]> 0 and u != null and UnitAlive(u) and LoadBoolean(HY, GetHandleId(u),102) == false and UnitHasSpellShield(u) == false and LoadBoolean(HY, GetHandleId(u), 129) == false then
				call AGO(u)
			endif
			set id = GetPlayerId(ScourgePlayers[i])
			set u = PlayerHeroes[id]
			if CJV[id]> 0 and u != null and UnitAlive(u) and LoadBoolean(HY, GetHandleId(u),102) == false and UnitHasSpellShield(u) == false and LoadBoolean(HY, GetHandleId(u), 129) == false then
				call AGO(u)
			endif
			set i = i + 1
		endloop
	endif
	set u = null
	return false
endfunction
function UnitRemoveSpellShield takes unit u returns nothing
	call AGO(u)
	call UnitRemoveAbility(u,'B0BI')
endfunction

function D8O takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local item it
	local unit u = LoadUnitHandle(HY, h, 0)
	call DisableTrigger(UnitManipulatItemTrig)
	set it = CreateItem('I0HM', GetUnitX(u), GetUnitY(u))
	call UnitAddItem(u, it)
	if GetWidgetLife(it)> 0 then
		call RemoveItem(it)
	endif
	set it = null
	call EnableTrigger(UnitManipulatItemTrig)
	call PauseTimer(t)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
	set u = null
endfunction
function D9O takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	if GetUnitAbilityLevel(u,'B0BI') == 0 or GetTriggerEvalCount(t)> 160 or GetTriggerEventId() == EVENT_UNIT_DEATH then
		call UnitRemoveAbility(u,'B0BI')
		call DestroyEffect(LoadEffectHandle(HY, h, 1))
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set t = null
	set u = null
endfunction
function FVO takes unit u, boolean b returns nothing
	local trigger t
	local item it
	if IsUnitIllusion(u) == false then
		if b then
			call AGO(GetTriggerUnit())
			call UnitRemoveAbility(GetTriggerUnit(),'B0BI')
		endif
		call DisableTrigger(UnitManipulatItemTrig)
		set it = CreateItem('I0HM', GetUnitX(u), GetUnitY(u))
		if UnitAddItem(u, it) and GetWidgetLife(it)<= 0 then
			set t = CreateTrigger()
			call TriggerRegisterTimerEvent(t, .1, true)
			call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DEATH)
			call TriggerAddCondition(t, Condition(function D9O))
			call SaveEffectHandle(HY, GetHandleId(t), 1, AddSpecialEffectTarget("war3mapImported\\Linkens_Main.mdx", u, "chest"))
			call SaveUnitHandle(HY, GetHandleId(t), 0, u)
		else
			call RemoveItem(it)
		endif
		call EnableTrigger(UnitManipulatItemTrig)
	endif
	set it = null
	set t = null
endfunction
function VDE takes nothing returns nothing
	call FVO(GetSpellTargetUnit(), true)
endfunction
