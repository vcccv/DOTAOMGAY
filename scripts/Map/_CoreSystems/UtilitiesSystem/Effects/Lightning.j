function AKX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	call DestroyLightning((LoadLightningHandle(HY, GetHandleId(t), 41)))
	call DestroyTimerAndFlushHT_HY(t)
	set t = null
endfunction
function ALX takes string AMX, real x1, real y1, real x2, real y2, real r, real g, real b, real a, real EHX returns nothing
	local timer t = CreateTimer()
	local lightning APX = AddLightning(AMX, true, x1, y1, x2, y2)
	call SetLightningColor(APX, r, g, b, a)
	call SaveLightningHandle(HY,(GetHandleId(t)), 41,(APX))
	call TimerStart(t, EHX, false, function AKX)
	set t = null
	set APX = null
endfunction

function CGX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u1 = LoadUnitHandle(HY, h, 61)
	local unit u2 = LoadUnitHandle(HY, h, 62)
	local real EHX =(LoadReal(HY, h, 57))
	local lightning APX =(LoadLightningHandle(HY, h, 41))
	if I2R(GetTriggerEvalCount(t))* .025 > EHX then
		call DestroyLightning(APX)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		call MoveLightning(APX, true, GetUnitX(u1), GetUnitY(u1), GetUnitX(u2), GetUnitY(u2))
	endif
	set t = null
	set u1 = null
	set u2 = null
	set APX = null
	return false
endfunction
function CHX takes string AMX, unit u1, unit u2, real r, real g, real b, real a, real EHX returns nothing
	local real x1 = GetUnitX(u1)
	local real y1 = GetUnitY(u1)
	local real x2 = GetUnitX(u2)
	local real y2 = GetUnitY(u2)
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local lightning APX = AddLightning(AMX, true, x1, y1, x2, y2)
	call SetLightningColor(APX, r, g, b, a)
	call SaveLightningHandle(HY, h, 41,(APX))
	call SaveUnitHandle(HY, h, 61,((u1)))
	call SaveUnitHandle(HY, h, 62,((u2)))
	call SaveReal(HY, h, 57,((EHX)* 1.))
	call TriggerRegisterTimerEvent(t, .025, true)
	call TriggerAddCondition(t, Condition(function CGX))
	set t = null
	set APX = null
endfunction
