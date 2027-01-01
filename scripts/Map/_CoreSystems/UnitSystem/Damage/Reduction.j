function IHX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(GetExpiredTimer())
	local unit u = LoadUnitHandle(HY, h, 26)
	call SetWidgetLife(u, GetWidgetLife(u) + LoadReal(HY, h, 20))
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set u = null
	set t = null
endfunction
// 延迟0.秒再减免伤害
function UnitToDelaySetLife takes unit whichUnit, real damage returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call SaveReal(HY, h, 20, damage * 1.)
	call SaveUnitHandle(HY, h, 26, whichUnit)
	call TimerStart(t, 0, false, function IHX)
	set t = null
endfunction
function ReduceDamageTextTag takes string s, real durtaion, unit u, real ILX, real IMX, integer r, integer g, integer b, integer a returns nothing
	local texttag tt = CreateTextTag()
	call SetTextTagText(tt, s, ILX)
	call SetTextTagPosUnit(tt, u, IMX)
	call SetTextTagColor(tt, r, g, b, a)
	call SetTextTagVelocity(tt, 0, .0355)
	call SetTextTagFadepoint(tt, 2)
	call SetTextTagPermanent(tt, false)
	call SetTextTagLifespan(tt, durtaion)
	if IsPlayerObserverEx(LocalPlayer) then
		call SetTextTagVisibility(tt, true)
	else
		call SetTextTagVisibility(tt, false)
	endif
	set tt = null
endfunction
// 设置单位减免伤害值
function SetUnitToReduceDamage takes unit whichUnit, real reduceValue returns nothing
	local real maxLife = GetUnitState(whichUnit, UNIT_STATE_MAX_LIFE)
	local real currentLife = GetWidgetLife(whichUnit)
	if reduceValue < 0.1 then
		return
	endif
	if (GetWidgetLife(whichUnit)> .5) then
		if reduceValue > (maxLife - currentLife) then
			if reduceValue >= currentLife then
				call SetWidgetLife(whichUnit, maxLife)
				call UnitToDelaySetLife(whichUnit, reduceValue - (maxLife -currentLife) )
			else
				call UnitToDelaySetLife(whichUnit, reduceValue)
			endif
		else
			call SetWidgetLife(whichUnit, GetWidgetLife(whichUnit) + reduceValue)
		endif
	endif
	// call BJDebugMsg( "原伤害" +R2S(GetEventDamage()) +" "+ GetUnitName(whichUnit) + "减免伤害:" + R2S(reduceValue))
	if GameHasObservers then
		call ReduceDamageTextTag("+" + I2S(R2I(reduceValue)), 4, whichUnit, .028, 128, 0, 216, 0, 216)
	endif
endfunction
