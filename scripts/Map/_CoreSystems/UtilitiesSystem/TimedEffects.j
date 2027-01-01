function OnAttachedEffectEnd takes nothing returns boolean
	local trigger cleanupTrigger = GetTriggeringTrigger()
	local integer triggerId = GetHandleId(cleanupTrigger)
	call DestroyEffect((LoadEffectHandle(HY, triggerId, 32)))
	call FlushChildHashtable(HY, triggerId)
	call DestroyTrigger((cleanupTrigger))
	set cleanupTrigger = null
	return false
endfunction
function AttachEffectUntilDeathOrTimeout takes string modelName, unit target, string attachPointName, real duration returns nothing
	local effect fx = AddSpecialEffectTarget(modelName, target, attachPointName)
	local trigger cleanupTrigger = CreateTrigger()
	local integer triggerId = GetHandleId(cleanupTrigger)
	call SaveEffectHandle(HY, triggerId, 32,(fx))
	call TriggerRegisterDeathEvent(cleanupTrigger, target)
	call TriggerRegisterTimerEvent(cleanupTrigger, duration, false)
	call TriggerAddCondition(cleanupTrigger, Condition(function OnAttachedEffectEnd))
	set fx = null
	set cleanupTrigger = null
endfunction
function OnPointEffectExpired takes nothing returns boolean
	local trigger cleanupTrigger = GetTriggeringTrigger()
	local integer triggerId = GetHandleId(cleanupTrigger)
	call DestroyEffect((LoadEffectHandle(HY, triggerId, 32)))
	call FlushChildHashtable(HY, triggerId)
	call DestroyTrigger((cleanupTrigger))
	set cleanupTrigger = null
	return false
endfunction
function CreateTimedPointEffect takes string modelName, real x, real y, real duration returns nothing
	local effect fx = AddSpecialEffect(modelName, x, y)
	local trigger cleanupTrigger = CreateTrigger()
	local integer triggerId = GetHandleId(cleanupTrigger)
	call SaveEffectHandle(HY, triggerId, 32,(fx))
	call TriggerRegisterTimerEvent(cleanupTrigger, duration, false)
	call TriggerAddCondition(cleanupTrigger, Condition(function OnPointEffectExpired))
	set fx = null
	set cleanupTrigger = null
endfunction
