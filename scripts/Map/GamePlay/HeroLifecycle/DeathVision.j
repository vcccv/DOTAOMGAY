function KIX takes unit whichUnit returns integer
	local integer unitTypeId = GetUnitTypeId(whichUnit)
	local integer KAX ='o01P'
	if unitTypeId =='Udre' or unitTypeId =='H071' then
		set KAX ='o01N'
	endif
	return KAX
endfunction
function KNX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local unit dummyCaster =(LoadUnitHandle(HY, h, 19))
	if GetTriggerEventId() == EVENT_UNIT_DEATH then
		call KillUnit(dummyCaster)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		call SetUnitX(dummyCaster, GetUnitX(whichUnit))
		call SetUnitY(dummyCaster, GetUnitY(whichUnit))
	endif
	set t = null
	set whichUnit = null
	set dummyCaster = null
	return false
endfunction
function KCX takes unit whichUnit returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local unit dummyCaster = CreateUnit(GetOwningPlayer(whichUnit), KIX(whichUnit), GetUnitX(whichUnit), GetUnitY(whichUnit), 0)
	call TriggerRegisterTimerEvent(t, .1, true)
	call TriggerRegisterUnitEvent(t, whichUnit, EVENT_UNIT_DEATH)
	call TriggerAddCondition(t, Condition(function KNX))
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	call SaveUnitHandle(HY, h, 19,(dummyCaster))
	set t = null
	set dummyCaster = null
endfunction

function KJX takes unit KKX returns integer
	local integer unitTypeId = GetUnitTypeId(KKX)
	local integer KLX ='o01P'
	if unitTypeId =='Udre' or unitTypeId =='H071' then
		set KLX ='o01N'
	endif
	return KLX
endfunction
function KMX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit KKX =(LoadUnitHandle(HY, h, 2))
	local unit dummyUnit =(LoadUnitHandle(HY, h, 19))
	if GetTriggerEventId() == EVENT_UNIT_DEATH or KKX == null then
		call KillUnit(dummyUnit)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		call SetUnitX(dummyUnit, GetUnitX(KKX))
		call SetUnitY(dummyUnit, GetUnitY(KKX))
	endif
	set t = null
	set KKX = null
	set dummyUnit = null
	return false
endfunction
// 创建死亡时的视野马甲
function KPX takes unit u returns nothing
	local trigger t
	local integer h
	local unit d = null
	if UnitAlive(LoadUnitHandle(HY, GetHandleId(u),'VisD')) then
		return
	endif
	set t = CreateTrigger()
	set h = GetHandleId(t)
	set d = CreateUnit(GetOwningPlayer(u), KJX(u), GetUnitX(u), GetUnitY(u), 0)
	call TriggerRegisterTimerEvent(t, .1, true)
	call SaveUnitHandle(HY, GetHandleId(u),'VisD', d)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_DEATH)
	call TriggerAddCondition(t, Condition(function KMX))
	call SaveUnitHandle(HY, h, 2,(u))
	call SaveUnitHandle(HY, h, 19,(d))
	set t = null
	set d = null
endfunction
