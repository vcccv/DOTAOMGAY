function KDX takes integer H4X returns boolean
	local integer i = 0
	loop
	exitwhen i > 59
		if H4X == U4[i] then
			return true
		endif
		set i = i + 1
	endloop
	return false
endfunction

function KQX takes player p returns nothing
	local integer id = GetPlayerId(p)
	local unit KSX = CirclesUnit[id]
	local unit trigUnit = PlayerHeroes[id]
	local integer level = GetHeroLevel(trigUnit)
	local integer i = 0
	call KPX(trigUnit)
	loop
	exitwhen i > 59
		call RemoveUnitFromStock(KSX, U4[i])
		set i = i + 1
	endloop
	if Mode__DeathMatch then
		return
	endif
	if FRV == false then
		set KSX = null
		set trigUnit = null
		return
	endif
	call AddUnitToStock(KSX, U4[GetBuybackGoldCostByLevel(level)], 1, 1)
	set W4[id] = U4[GetBuybackGoldCostByLevel(level)]
	set trigUnit = null
	set KSX = null
endfunction
function KTX takes player p returns nothing
	local integer id = GetPlayerId(p)
	local unit c = CirclesUnit[id]
	local unit trigUnit = PlayerHeroes[id]
	local integer level = GetHeroLevel(trigUnit)
	local integer i = 0
	if Mode__DeathMatch then
		set c = null
		set trigUnit = null
		return
	endif
	if FRV == false then
		set c = null
		set trigUnit = null
		return
	endif
	if W4[id]=='h0D4' then
		set c = null
		set trigUnit = null
		return
	endif
	if W4[id]!= 0 then
		call RemoveUnitFromStock(c, W4[id])
	endif
	call AddUnitToStock(c, U4[GetBuybackGoldCostByLevel(level)], 1, 1)
	set W4[id] = U4[GetBuybackGoldCostByLevel(level)]
	set trigUnit = null
	set c = null
endfunction
// 死亡竞赛就没有
function KUX takes nothing returns boolean
	if Mode__DeathMatch then
		return false
	endif
	// 刷新买活？
	call KTX(SentinelPlayers[1])
	call KTX(SentinelPlayers[2])
	call KTX(SentinelPlayers[3])
	call KTX(SentinelPlayers[4])
	call KTX(SentinelPlayers[5])
	call KTX(ScourgePlayers[1])
	call KTX(ScourgePlayers[2])
	call KTX(ScourgePlayers[3])
	call KTX(ScourgePlayers[4])
	call KTX(ScourgePlayers[5])
	return false
endfunction
function KWX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local integer id =(LoadInteger(HY, h, 34))
	local unit KSX = CirclesUnit[id]
	local unit trigUnit = PlayerHeroes[id]
	local integer level = GetHeroLevel(trigUnit)
	local integer i = 0
	call RemoveUnitFromStock(KSX, 'h0D4')
	//call UnitRemoveAbility(KSX,'A20U')
	call AddUnitToStock(KSX, U4[GetBuybackGoldCostByLevel(level)], 1, 1)
	set W4[id] = U4[GetBuybackGoldCostByLevel(level)]
	call DestroyTimerAndFlushHT_HY(t) 
	set t = null
	set KSX = null
	set trigUnit = null
endfunction
//function KYX takes player p returns nothing
//	local integer id = GetPlayerId(p)
//	local unit KSX = CirclesUnit[id]
//	local unit trigUnit = PlayerHeroes[id]
//	local integer level = GetHeroLevel(trigUnit)
//	local integer i = 0
//	local trigger t = CreateTrigger()
//	local integer h = GetHandleId(t)
//	call KCX(trigUnit)
//	loop
//	exitwhen i > 59
//		call RemoveUnitFromStock(KSX, U4[i])
//		set i = i + 1
//	endloop
//	call TriggerAddCondition(t, Condition(function KWX))
//	call TriggerRegisterTimerEvent(t, 420, false)
//	call SaveInteger(HY, h, 34,(id))
//	set W4[id]='h0D4'
//	call RemoveUnitFromStock(KSX, 'h0D4')
//	call AddUnitToStock(KSX, 'h0D4', 0, 1)
//	//call UnitAddAbility(KSX,'A20U')
//	//call IssueImmediateOrderById(KSX,852526)
//	set trigUnit = null
//	set KSX = null
//	set t = null
//endfunction
//改成timer 可以得知还需要多久买活冷却结束
function KYX takes player p returns nothing
	local integer id = GetPlayerId(p)
	local unit KSX = CirclesUnit[id]
	local unit trigUnit = PlayerHeroes[id]
	local integer level = GetHeroLevel(trigUnit)
	local integer i = 0
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call KCX(trigUnit)
	loop
	exitwhen i > 59
		call RemoveUnitFromStock(KSX, U4[i])
		set i = i + 1
	endloop

	call TimerStart(t, 420., false, function KWX)
	call SaveInteger(HY, h, 34,(id))
	set W4[id]='h0D4'
	call RemoveUnitFromStock(KSX, 'h0D4')
	call AddUnitToStock(KSX, 'h0D4', 0, 1)
	//call UnitAddAbility(KSX,'A20U')
	//call IssueImmediateOrderById(KSX,852526)
	set trigUnit = null
	set KSX = null
	set t = null
endfunction
