function EXRemoveHero takes unit whichUnit returns nothing
	call SaveBoolean(HY,(GetHandleId(whichUnit)), 38,(false))
	call FlushChildHashtable(HY,(GetHandleId(whichUnit)))
	call RemoveUnit(whichUnit)
endfunction

function BPX takes nothing returns boolean
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call FlushChildHashtable(HY,(GetHandleId((LoadUnitHandle(HY, h, 26)))))
	call ShowUnit(LoadUnitHandle(HY, h, 26), false)
	call RemoveUnit(LoadUnitHandle(HY, h, 26))
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set t = null
	return false
endfunction
function RemoveUnitToTimed takes unit u, real d returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, d, false, function BPX)
	call SaveUnitHandle(HY, h, 26, u)
	set t = null
endfunction
function BSX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	call RemoveUnit((LoadUnitHandle(HY, h, 26)))
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	return false
endfunction
function BTX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	call KillUnit((LoadUnitHandle(HY, h, 26)))
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	return false
endfunction
function BUX takes unit u, real d returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, d, false)
	call TriggerAddCondition(t, Condition(function BTX))
	call SaveUnitHandle(HY, h, 26,(u))
	set t = CreateTrigger()
	set h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, d + .01, false)
	call TriggerAddCondition(t, Condition(function BSX))
	call SaveUnitHandle(HY, h, 26,(u))
	set t = null
endfunction
