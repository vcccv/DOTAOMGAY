function STV takes nothing returns nothing
	local integer id = LoadInteger(HY, GetHandleId(GetExpiredTimer()), 0)
	set IsAttackEffectEnabled[id] = false
endfunction

function EnableAttackEffectByTime takes integer i, real time returns nothing
	set IsAttackEffectEnabled[i] = true
	if time == 0 then
		return
	endif
	if O[i]== null then
		set O[i] = CreateTimer()
		call SaveInteger(HY, GetHandleId(O[i]), 0, i)
	endif
	if TimerGetRemaining(O[i])< time then
		call TimerStart(O[i], time, false, function STV)
	endif
endfunction
