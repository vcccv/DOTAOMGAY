function S_X takes unit SDX returns boolean
	return GetUnitTypeId(SDX)=='H00I' or GetUnitTypeId(SDX)=='H00J'
endfunction
function S0X takes unit SDX, location S1X returns nothing
	local integer h = GetHandleId(GetOwningPlayer(SDX))
	local unit S2X =(LoadUnitHandle(HY, h, 699))
	local unit S3X =(LoadUnitHandle(HY, h, 700))
	local unit S4X =(LoadUnitHandle(HY, h, 701))
	local unit S5X =(LoadUnitHandle(HY, h, 702))
	local unit S6X =(LoadUnitHandle(HY, h, 703))
	if S2X != null then
		call ReviveHeroLoc(S2X, S1X, true)
		call L8X(S2X)
	endif
	if S3X != null then
		call ReviveHeroLoc(S3X, S1X, true)
		call L8X(S3X)
	endif
	if S4X != null then
		call ReviveHeroLoc(S4X, S1X, true)
		call L8X(S4X)
	endif
	if S5X != null then
		call ReviveHeroLoc(S5X, S1X, true)
		call L8X(S5X)
	endif
	if S6X != null then
		call ReviveHeroLoc(S6X, S1X, true)
		call L8X(S6X)
	endif
	set S2X = null
	set S3X = null
	set S4X = null
	set S5X = null
	set S6X = null
endfunction
function HeroReviveTimerExpiredAction takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	local player p
	local real x
	local real y
	if GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
		set p = GetOwningPlayer(u)
		if IsPlayerScourge(p) then
			set x = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
			set y = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
		else
			set x = GetRectCenterX(gg_rct_SentinelRevivalPoint)
			set y = GetRectCenterY(gg_rct_SentinelRevivalPoint)
		endif
		if not IsGameEnd and IsUnitDeath(u) then
			call MEX(u, p, x, y, true)
			call ReviveHero(u, x, y, true)
			call SetUnitState(u, UNIT_STATE_MANA, 99999)
		endif
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set u = null
	set t = null
endfunction
function CreateHeroReviveTimer takes unit u, real timeout returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 0, u)
	call TriggerRegisterTimerEvent(t, timeout, false)
	call TriggerRegisterUnitEvent(t, u, EVENT_UNIT_HERO_REVIVE_FINISH)
	call TriggerAddCondition(t, Condition(function HeroReviveTimerExpiredAction))
	set t = null
endfunction
