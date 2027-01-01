function YBA takes nothing returns nothing
	local unit t = GetEnumUnit()
	if LoadInteger(HY, GetHandleId(t), 4341) != 1 then
		call StartTimedUnitFlag(t, 4341, .99)
		call UnitDamageTargetEx(SQX(H), t, 1, 50)
	endif
	call UnitAddAbilityToTimed(t,'A3Q1', 1, 1.,'B3DJ')
	set t = null
endfunction
function YCA takes nothing returns boolean //辉耀，此物品本身自带龙卷风破坏光环'A04I'，看情况可删除。
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 14)
	local group g = null
	if GetTriggerEventId() == EVENT_UNIT_DROP_ITEM then
		if GetManipulatedItem() == LoadItemHandle(HY, h , 96) then
			call FlushChildHashtable(HY,(h))
			call DestroyTrigger(t)
		endif
	else
		if u == null then
			call FlushChildHashtable(HY,(h))
			call DestroyTrigger(t)
		endif
		if UnitAlive(u) then
			set g = AllocationGroup(495)
			set TempUnit = u
			call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 725, Condition(function FilterNonMagicImmuneLivingEnemy))
			set H = u
			call EnableAttackEffectByTime(N, 2.)
			//set bj_makeUnitRescuableUnit = CreateUnit(GetOwningPlayer(u),'e00E', 0, 0, 0)
			//call UnitAddAbility(bj_makeUnitRescuableUnit,'A3DJ')
			call ForGroup(g, function YBA)
			//call UnitRemoveAbility(bj_makeUnitRescuableUnit,'A3DJ')
			call DeallocateGroup(g)
			set g = null
		endif
	endif
	set t = null
	set u = null
	return false
endfunction
// 获得辉耀
function PickRadianceItem takes unit u returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, 1, true)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DROP_ITEM)
	call TriggerAddCondition(t, Condition(function YCA))
	call SaveUnitHandle(HY, h, 14, u)
	call SaveItemHandle(HY, h, 96, GetManipulatedItem() )
	set t = null
endfunction
function YFA takes nothing returns boolean
	return IsUnitAlly(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit())
endfunction
function YGA takes nothing returns nothing
	call UnitRemoveAbility(GetEnumUnit(),'A393')
	call UnitRemoveAbility(GetEnumUnit(),'A394')
	call UnitRemoveAbility(GetEnumUnit(),'A3E2')
endfunction
function YHA takes nothing returns nothing
	if GetUnitAbilityLevel(GetEnumUnit(),'A393') == 0 then
		call UnitAddPermanentAbility(GetEnumUnit(),'A393')
		call UnitAddPermanentAbility(GetEnumUnit(),'A394')
	endif
	if IsHeroUnitId(GetUnitTypeId(GetEnumUnit())) then
		if GetWidgetLife(GetEnumUnit())/ GetUnitState(GetEnumUnit(), UNIT_STATE_MAX_LIFE)<= .2 then
			call SetUnitAbilityLevel(GetEnumUnit(),'A393', 2)
			call UnitAddPermanentAbility(GetEnumUnit(),'A3E2')
		elseif GetUnitAbilityLevel(GetEnumUnit(),'A393') == 2 then
			call SetUnitAbilityLevel(GetEnumUnit(),'A393', 1)
			call UnitRemoveAbility(GetEnumUnit(),'A3E2')
		endif
	endif
endfunction
function YJA takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY,(h), 2))
	local group g =(LoadGroupHandle(HY,(h), 340))
	local real x = GetUnitX(u)
	local real y = GetUnitY(u)
	local group gg
	if u == null or(GetTriggerEventId() == EVENT_UNIT_DROP_ITEM and GetManipulatedItem() == LoadItemHandle(HY,(h), 96)) then
		call FlushChildHashtable(HY,(h))
		call DestroyTrigger(t)
		call ForGroup(g, function YGA)
		call DeallocateGroup(g)
		set t = null
		return false
	endif
	set gg = AllocationGroup(496)
	set TempUnit = u
	if UnitAlive(u) then
		set TempUnit = u
		call GroupEnumUnitsInRange(gg, x, y, 925, Condition(function YFA))
	endif
	call GroupRemoveGroup(gg, g)
	call ForGroup(g, function YGA)
	if UnitAlive(u) then
		call ForGroup(gg, function YHA)
	endif
	call SaveGroupHandle(HY,(h), 340,(gg))
	call DeallocateGroup(g)
	set t = null
	set u = null
	set g = null
	set gg = null
	return false
endfunction
// 获得 卫士胫甲
function PickGuardianGreavesItem takes unit u returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, .3, true)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DROP_ITEM)
	call TriggerAddCondition(t, Condition(function YJA))
	call SaveItemHandle(HY,(h), 96,(GetManipulatedItem()))
	call SaveUnitHandle(HY,(h), 2,(u))
	call SaveGroupHandle(HY,(h), 340,(AllocationGroup(497)))
	set t = null
endfunction
function YLA takes nothing returns boolean
	return IsUnitAlly(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit())
endfunction
function YMA takes nothing returns nothing
	call BSR(GetEnumUnit(),'A3AX')
endfunction
function YPA takes nothing returns nothing
	if GetUnitAbilityLevel(GetEnumUnit(),'A3AX') == 0 then
		call UnitAddPermanentAbility(GetEnumUnit(),'A3AX')
	endif
endfunction
function YQA takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY,(h), 2))
	local group g =(LoadGroupHandle(HY,(h), 340))
	local real x = GetUnitX(u)
	local real y = GetUnitY(u)
	local group gg
	if u == null or(GetTriggerEventId() == EVENT_UNIT_DROP_ITEM and GetManipulatedItem() == LoadItemHandle(HY,(h), 96)) then
		call FlushChildHashtable(HY,(h))
		call DestroyTrigger(t)
		call ForGroup(g, function YMA)
		call DeallocateGroup(g)
		set t = null
		return false
	endif
	set gg = AllocationGroup(498)
	set TempUnit = u
	if UnitAlive(u) then
		set TempUnit = u
		call GroupEnumUnitsInRange(gg, x, y, 925, Condition(function YLA))
	endif
	call GroupRemoveGroup(gg, g)
	call ForGroup(g, function YMA)
	if UnitAlive(u) then
		call ForGroup(gg, function YPA)
	endif
	call SaveGroupHandle(HY,(h), 340,(gg))
	call DeallocateGroup(g)
	set t = null
	set u = null
	set g = null
	set gg = null
	return false
endfunction
// 获得 卡德加的洞察烟斗
function PickPipeItem takes unit u returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, .3, true)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DROP_ITEM)
	call TriggerAddCondition(t, Condition(function YQA))
	call SaveItemHandle(HY,(h), 96,(GetManipulatedItem()))
	call SaveUnitHandle(HY,(h), 2,(u))
	call SaveGroupHandle(HY,(h), 340,(AllocationGroup(499)))
	set t = null
endfunction
// 获取物品和单位被召唤
function YTA takes nothing returns boolean
	if GetTriggerEventId() == EVENT_PLAYER_UNIT_PICKUP_ITEM then
		if GetItemType(GetManipulatedItem()) == ITEM_TYPE_PERMANENT then
			if GetItemIndex(GetManipulatedItem()) == Item_RadianceActivated then
				call PickRadianceItem(GetTriggerUnit())
			elseif GetItemIndex(GetManipulatedItem()) == Item_GuardianGreaves then
				// 卫士胫甲
				call PickGuardianGreavesItem(GetTriggerUnit())
			elseif GetItemIndex(GetManipulatedItem()) == Item_KhadgarPipeOfInsight then
				call SetAllPlayerAbilityUnavailable('A3AX')
				call PickPipeItem(GetTriggerUnit())
			endif
		endif
	elseif UnitInventorySize(GetSummonedUnit())> 0 and GetItemOfTypeFromUnit(GetSummonedUnit(), ItemRealId[Item_RadianceActivated]) != null then
		// 幻象获得辉耀
		call PickRadianceItem(GetSummonedUnit())
	endif
	return false
endfunction
