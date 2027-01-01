// 封装的添加经验
function AddHeroXPSimple takes unit whichHero, integer xpToAdd, boolean showEyeCandy returns nothing
	if Mode__EasyMode then
		set xpToAdd = R2I(xpToAdd * 1.5)
	endif
	call AddHeroXP(whichHero, xpToAdd, showEyeCandy )
endfunction

function SetHeroLevelAndXPOnExpired takes nothing returns nothing
	local timer   t 	= GetExpiredTimer()
	local unit 	  u 	= LoadUnitHandle(HY, GetHandleId(t), 0)
	local integer level = LoadInteger(HY, GetHandleId(t), 0)
	if level > 0 then
		call SetHeroLevel(u, GetHeroLevel(u) + 1, LoadBoolean(HY, GetHandleId(t), 0))
		call SaveInteger(HY, GetHandleId(t), 0, level -1)
	else
		call AddHeroXP(u, IMaxBJ(LoadInteger(HY, GetHandleId(t), 1)-GetHeroXP(u), 0), LoadBoolean(HY, GetHandleId(t), 0))
		call DestroyTimerAndFlushHT_HY(t)
	endif
	set u = null
	set t = null
endfunction

// 设置到某个等级后还再设置一次经验值
function SetHeroLevelAndXP takes unit u, integer level, boolean showEyeCandy, integer xp returns nothing
	local timer t = CreateTimer()
	call TimerStart(t, .01, true, function SetHeroLevelAndXPOnExpired)
	call SaveUnitHandle(HY, GetHandleId(t), 0, u)
	call SaveInteger(HY, GetHandleId(t), 0, level)
	call SaveInteger(HY, GetHandleId(t), 1, xp)
	call SaveBoolean(HY, GetHandleId(t), 0, showEyeCandy)
	set t = null
endfunction
