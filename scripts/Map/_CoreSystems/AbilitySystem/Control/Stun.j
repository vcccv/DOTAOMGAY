function FQX takes unit u, real dur returns real
	local integer h
	local real FSX
	local integer c
	local real ratio
	if Mode__BalanceOff or not IsUnitType(u, UNIT_TYPE_HERO) then
		return dur
	endif
	set h 	  = GetHandleId(u)
	set c 	  = LoadInteger(OtherHashTable, h, 32)
	set ratio = 1
	if GetGameTime() - LoadReal(OtherHashTable, h, 32) < 6 and LoadReal(OtherHashTable, h, 32) != 0 then
		if c == 1 then
			set ratio = .75
		elseif c == 2 then
			set ratio = .5
		else
			set ratio = .25
		endif
		call SaveInteger(OtherHashTable, h, 32, c + 1)
		// debug call SingleDebug(" 晕眩限制 "+ R2S(c) )
	else
		call SaveInteger(OtherHashTable, h, 32, 1)
	endif
	call SaveReal(OtherHashTable, h, 32, GetGameTime())
	set FSX = RMaxBJ(R2I(dur * 1. * ratio * 10)* 1. / 10, .01)
	return FSX
endfunction
// 晕眩单位 单位 持续时间 是否无视魔免
function CommonUnitAddStun takes unit whichUnit, real s, boolean isIgnoresMagicImmunity returns real
	local unit dummyUnit = null
	local real dur = 0
	if not isIgnoresMagicImmunity and IsUnitType(whichUnit, UNIT_TYPE_MAGIC_IMMUNE) then//检查是否魔免
		return 0.
	endif
	set dur = FQX(whichUnit, s)
	if dur > 0 then
		set dummyUnit = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(whichUnit), GetUnitY(whichUnit), 0)
		call UnitAddAbility(dummyUnit, 'A420')
		call YDWESetUnitAbilityDataReal(dummyUnit,'A420', 1, 102, dur)
		call YDWESetUnitAbilityDataReal(dummyUnit,'A420', 1, 103, dur)
		// call SetUnitAbilityLevel(d, id, lv)
		call IssueTargetOrderById(dummyUnit, 852095, whichUnit)
		set dummyUnit = null
	endif
	// debug call SingleDebug(" 晕眩时间 "+ R2S(dur) )
	return dur
endfunction
// 对魔免单位生效
function FYX takes unit u, real dur returns real	//japi修改锤子持续时间
	local unit d
	if not UnitAlive(u) then
		return .0
	endif
	if dur > 0 then
		set d = CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
		call UnitAddAbility(d,'A3L0')
		call YDWESetUnitAbilityDataReal(d,'A3L0', 1, 102, dur)
		call YDWESetUnitAbilityDataReal(d,'A3L0', 1, 103, dur)
		call IssueTargetOrderById(d, 852095, u)
		set d = null
	endif
	return dur
endfunction

// 死亡驱散也许 又也许是强驱散
function GBX takes unit u returns nothing
	local integer i = 1
	loop
	exitwhen i > StunBuffCount
		call UnitRemoveAbility(u, StunBuffList[i])
		set i = i + 1
	endloop
	call UnitDispelBuffs(u, false)
endfunction
function GCX takes unit u returns nothing
	call UnitDispelBuffs(u, true)
endfunction
