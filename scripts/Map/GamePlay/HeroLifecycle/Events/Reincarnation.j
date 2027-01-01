// 0秒后修正路径可通行状态
function U3A takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call FixUnitSkillsBug(LoadUnitHandle(HY, h, 0))
	call SetTerrainPathable(LoadReal(HY, h, 0), LoadReal(HY, h, 1), PATHING_TYPE_WALKABILITY, false)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
endfunction

//function U4A takes nothing returns nothing
//	local timer t = GetExpiredTimer()
//	local integer h = GetHandleId(t)
//	local unit u = LoadUnitHandle(HY, h, 0)
//	call FixUnitSkillsBug(u)
//	call FlushChildHashtable(HY, h)
//	call DestroyTimer(t)
//	set t = null
//	set u = null
//endfunction
//
//function WaitToFixUnitSkills takes unit whichUnit, real timeout returns nothing
//	local integer h = TimerStartSingle(timeout, function U4A)
//	call SaveUnitHandle(HY, h, 0, whichUnit)
//endfunction

function UnitUpdateDamagedItemsToTimedOnExpired takes nothing returns nothing
	local SimpleTick tick = SimpleTick.GetExpired()

	call UnitUpdateDamagedItems(SimpleTickTable[tick].unit['u'], false)

	call tick.Destroy()
endfunction

function UnitUpdateDamagedItemsToTimed takes unit whichUnit, real timeout returns nothing
	local SimpleTick tick = SimpleTick.CreateEx()
	call tick.Start(timeout, false, function UnitUpdateDamagedItemsToTimedOnExpired)
	set SimpleTickTable[tick].unit['u'] = whichUnit
endfunction

// 英雄单位死亡
function HeroReincarnationEvent takes nothing returns boolean
	local unit whichUnit = GetTriggerUnit()
	local integer iHandleId
	local real x
	local real y
	local real duration = .0
	local integer reincarnationLevel = GetUnitAbilityLevel(whichUnit,'A01Y') + GetUnitAbilityLevel(whichUnit,'A1AZ')
	
	// call DisableUnitSpecialPassiveAbility(whichUnit)
	// debug call SingleDebug("英雄单位死亡 包括重生U6A" + GetUnitName( whichUnit ) + YDWEId2S(GetUnitTypeId( whichUnit )) )
	// 清除一些buff
	call GBX(whichUnit) // 死亡驱散
	// 不朽盾(AIrc) 骷髅王冥魂(A3DK) 重生和A杖(A01Y,A1AZ) 真实视野(A14K)?
	if reincarnationLevel > 0 or GetUnitAbilityLevel(whichUnit,'AIrc') == 1 or GetUnitAbilityLevel(whichUnit,'A3DK')> 0 or GetUnitAbilityLevel(whichUnit,'A46S') == 1 or GetUnitAbilityLevel(whichUnit,'A14K') == 1 then
		if GetUnitAbilityLevel(whichUnit,'AIrc') == 1 then
			set duration = 5.01
		elseif reincarnationLevel > 0 and GetUnitState(whichUnit, UNIT_STATE_MANA) >= 120 + 40 * reincarnationLevel and ( GetUnitAbilityCooldownRemaining(whichUnit, 'A01Y') + GetUnitAbilityCooldownRemaining(whichUnit, 'A1AZ') ) == 0 then
			set duration = 3.01
		// 骷髅王绿魂 秒活
		elseif GetUnitAbilityLevel(whichUnit,'A3DK')> 0 then
			set duration = .01
		endif
		// 等待一段时间后修正单位的技能
		//call WaitToFixUnitSkills(whichUnit, duration)
		// 复活后更新破碎物品状态
		if duration != 0. then
			call UnitUpdateDamagedItemsToTimed(whichUnit, duration)
		endif

		set x = GetUnitX(whichUnit)
		set y = GetUnitY(whichUnit)
		// 视野马甲修正
		call KPX(whichUnit)
		if IsTerrainPathable(x, y, PATHING_TYPE_WALKABILITY) then
			call Y_X(whichUnit)
		endif
	endif
	set whichUnit = null
	return false
endfunction
