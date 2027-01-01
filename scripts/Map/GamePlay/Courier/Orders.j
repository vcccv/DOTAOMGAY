function HIE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local real x
	local real y
	if GetPlayerTeam(GetOwningPlayer(whichUnit)) == 0 then
		set x = GetRectCenterX(gg_rct_SentinelRevivalPoint)
		set y = GetRectCenterY(gg_rct_SentinelRevivalPoint)
	else
		set x = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
		set y = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
	endif
	call USV(whichUnit, 851986, x, y)
	call UPV(whichUnit, "回家")
	set whichUnit = null
endfunction
function HNE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local real x
	local real y
	if GetPlayerTeam(GetOwningPlayer(whichUnit)) == 0 then
		set x =-4533
		set y = 1158
	else
		set x = 3190
		set y =-35
	endif
	call USV(whichUnit, 851986, x, y)
	call UPV(whichUnit, "前往神秘商店")
	set whichUnit = null
endfunction

function FKO takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call SetUnitNoLimitMoveSpeed(LoadUnitHandle(HY, h, 0), 0)
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set t = null
endfunction
function FLO takes unit u returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 0, u)
	call SetUnitNoLimitMoveSpeed(u, 800)
	call TimerStart(t, 4., false, function FKO)
	set t = null
endfunction
function SpeedBurstOnSpellEffect takes nothing returns nothing
	call FLO(GetTriggerUnit())
endfunction
