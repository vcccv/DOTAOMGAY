// 限时标记以触发器或单位为主体，HY 中 1 表示生效，2 表示已到期。
// 每次调用独立计时。同一主体和键再次启动时，之前的计时仍会写回 2。
function OnTimedTriggerFlagExpired takes nothing returns boolean
	local trigger expiryTrigger = GetTriggeringTrigger()
	local integer triggerId = GetHandleId(expiryTrigger)
	call SaveInteger(HY, GetHandleId(LoadTriggerHandle(HY, triggerId, 35)), LoadInteger(HY, triggerId, 33), 2)
	call FlushChildHashtable(HY, triggerId)
	call DestroyTrigger(expiryTrigger)
	set expiryTrigger = null
	return false
endfunction
function StartTimedTriggerFlag takes trigger ownerTrigger, integer flagKey, real duration returns nothing
	local trigger expiryTrigger = CreateTrigger()
	call TriggerAddCondition(expiryTrigger, Condition(function OnTimedTriggerFlagExpired))
	call TriggerRegisterTimerEvent(expiryTrigger, duration, false)
	call SaveInteger(HY, GetHandleId(ownerTrigger), flagKey, 1)
	call SaveTriggerHandle(HY, GetHandleId(expiryTrigger), 35, ownerTrigger)
	call SaveInteger(HY, GetHandleId(expiryTrigger), 33, flagKey)
	set expiryTrigger = null
endfunction

// 到期触发器用键 33 保存标记键，键 14 保存单位，键 35 保存所属触发器。
function OnTimedUnitFlagExpired takes nothing returns boolean
	local trigger expiryTrigger = GetTriggeringTrigger()
	local integer triggerId = GetHandleId(expiryTrigger)
	call SaveInteger(HY, GetHandleId(LoadUnitHandle(HY, triggerId, 14)), LoadInteger(HY, triggerId, 33), 2)
	call FlushChildHashtable(HY, triggerId)
	call DestroyTrigger(expiryTrigger)
	set expiryTrigger = null
	return false
endfunction
function StartTimedUnitFlag takes unit whichUnit, integer flagKey, real duration returns nothing
	local trigger expiryTrigger = CreateTrigger()
	call TriggerAddCondition(expiryTrigger, Condition(function OnTimedUnitFlagExpired))
	call TriggerRegisterTimerEvent(expiryTrigger, duration, false)
	call SaveInteger(HY, GetHandleId(whichUnit), flagKey, 1)
	call SaveUnitHandle(HY, GetHandleId(expiryTrigger), 14, whichUnit)
	call SaveInteger(HY, GetHandleId(expiryTrigger), 33, flagKey)
	set expiryTrigger = null
endfunction
