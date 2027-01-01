function N2A takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local unit u =(LoadUnitHandle(HY,(GetHandleId(t)), 221))
	local integer h = GetHandleId(u)
	local integer i = 1
	local integer k = 10
	if h == 0 then
		call FlushChildHashtable(HY, LoadInteger(HY, GetHandleId(t), 0))
		call DestroyTrigger(t)
		return
	endif
	loop
	exitwhen i > k
		call SaveReal(HY, h,(7300 +(i -1)),(((LoadReal(HY, h,(7300 +(i)))))* 1.))
		call SaveReal(HY, h,(7350 +(i -1)),(((LoadReal(HY, h,(7350 +(i)))))* 1.))
		call SaveReal(HY, h,(7200 +(i -1)),(((LoadReal(HY, h,(7200 +(i)))))* 1.))
		call SaveReal(HY, h,(7250 +(i -1)),(((LoadReal(HY, h,(7250 +(i)))))* 1.))
		set i = i + 1
	endloop
	call SaveReal(HY, h,(7300 + 10),((GetUnitX(u))* 1.))
	call SaveReal(HY, h,(7350 + 10),((GetUnitY(u))* 1.))
	call SaveReal(HY, h,(7200 + 10),((GetWidgetLife(u))* 1.))
	call SaveReal(HY, h,(7250 + 10),((GetUnitState(u, UNIT_STATE_MANA))* 1.))
	set t = null
	set u = null
endfunction

// 单位的视野马甲
function ZPI takes nothing returns boolean
	local integer h = GetHandleId(GetTriggeringTrigger())
	local unit ZQI = LoadUnitHandle(HY, h, 304)
	local unit dummyUnit = LoadUnitHandle(HY, h, 305)
	if GetTriggerEvalCount(GetTriggeringTrigger()) == 1 then
		call UnitAddAbility(dummyUnit,'Aloc')
	endif
	if ZQI == null or not UnitAlive(ZQI) or O6X() or GetUnitAbilityLevel(ZQI,'DRKN') + GetUnitAbilityLevel(ZQI,'DRKU') == 0 then
		call ShowUnit(dummyUnit, false)
		call SetUnitX(dummyUnit, GetUnitX(ZQI))
		call SetUnitY(dummyUnit, GetUnitY(ZQI))
		call UnitRemoveAbility(ZQI,'A1VA')
	else
		call ShowUnit(dummyUnit, true)
		call UnitRemoveAbility(dummyUnit, 'Aloc')
		call UnitAddAbility(dummyUnit, 'Aloc')
		call SetUnitX(dummyUnit, GetUnitX(ZQI))
		call SetUnitY(dummyUnit, GetUnitY(ZQI))
		call UnitAddPermanentAbility(ZQI,'A1VA')
	endif
	if GetOwningPlayer(dummyUnit) != GetOwningPlayer(ZQI) then
		call SetUnitOwner(dummyUnit, GetOwningPlayer(ZQI), true)
	endif
	set ZQI = null
	set dummyUnit = null
	return false
endfunction

// 视野马甲和状态记录
function RegisterHeroVisionAndState takes unit u returns nothing
	local trigger t = CreateTrigger()
	local unit d = null
	local integer h
	call TriggerRegisterTimerEvent(t, .5, true)
	call TriggerAddAction(t, function N2A)
	call SaveUnitHandle(HY, GetHandleId(t), 221, u)
	call SaveInteger(HY, GetHandleId(t), 0, GetHandleId(u))
	// 创建视野马甲
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, .5, true)
	call TriggerAddCondition(t, Condition(function ZPI))
	call SaveUnitHandle(HY, h, 304, u)
	set d = CreateUnit(GetOwningPlayer(u),'o01A', GetUnitX(u), GetUnitY(u), 0)
	call SaveUnitHandle(HY, h, 305, d)
	call SaveUnitHandle(OtherHashTable, GetHandleId(u),'DUMM', d)
	// debug call SingleDebug("给" + GetUnitName( u ) + YDWEId2S(GetUnitTypeId( u )) + " 注册视野和坐标记录触发器。")
	set d = null
	set t = null
endfunction
