function UnitRemoveBEimAbilityOnExpired takes nothing returns nothing
	local timer t = GetExpiredTimer()
	call UnitRemoveAbility(LoadUnitHandle(HY, GetHandleId(t), 0),'BEim')
	call FlushChildHashtable(HY, GetHandleId(t))
	call DestroyTimer(t)
	set t = null
endfunction
function UnitRemoveBEimAbility takes unit u returns nothing
	local timer t = CreateTimer()
	call SaveUnitHandle(HY, GetHandleId(t), 0, u)
	call TimerStart(t, 0, false, function UnitRemoveBEimAbilityOnExpired)
	set t = null
endfunction
