function PlayLotusReflectEffect takes unit target returns nothing
	call DestroyEffect(AddSpecialEffectTarget(GetAbilityEffectById('A3E9', EFFECT_TYPE_EFFECT, 0), target, GetAbilityEffectById('A3E9', EFFECT_TYPE_EFFECT, 1)))
endfunction

function T9A takes integer id returns boolean
	return id =='A04C' or id =='A0A2' or id =='A0MU' or id =='A0I7' or id =='Z604' or id =='A07F' or id =='A0MN' or id =='A0G6' or id =='A08Q' or id =='A1H5' or id =='A0OJ' or id =='A27G' or id =='A1S8' or id =='A010' or id =='A0RX' or id =='A2HN' or id =='A14R' or id =='A049' or id =='A33G' or id =='A26N' or id =='A0R5' or id =='A020' or id =='A0EC' or id =='A04Y' or id =='AChx' or id =='A1T7' or id =='A02O' or id =='A08Y' or id =='A08Z' or id =='A090' or id =='A092' or id =='A094'
endfunction
function UVA takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call B0R(LoadUnitHandle(HY, h, 0), LoadUnitHandle(HY, h, 1), LoadInteger(HY, h, 0))
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
endfunction
function UEA takes unit d, unit targetUnit, integer orderId returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, 0, false, function UVA)
	call SaveUnitHandle(HY, h, 0, d)
	call SaveUnitHandle(HY, h, 1, targetUnit)
	call SaveInteger(HY, h, 0, orderId)
	set t = null
endfunction
// 莲花的反弹流程
function UXA takes nothing returns nothing
	local unit t = GetSpellTargetUnit()
	local integer id = GetSpellAbilityId()
	local unit whichUnit = GetTriggerUnit()
	local unit u = CreateUnit(GetOwningPlayer(t),'e00E', GetUnitX(t), GetUnitY(t), 0)
	// 获取施法者的命令
	local integer orderId = GetUnitCurrentOrder(whichUnit)
	local integer i
	// 给马甲注册释放技能事件
	call TriggerRegisterUnitEvent(UnitEventMainTrig, u, EVENT_UNIT_SPELL_EFFECT)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, u, EVENT_UNIT_SPELL_CAST)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, u, EVENT_UNIT_SPELL_CHANNEL)
	call TriggerRegisterUnitEvent(UnitEventMainTrig, u, EVENT_UNIT_SPELL_ENDCAST)
	call SaveUnitHandle(HY, GetHandleId(u), 0, t)
	call PlayLotusReflectEffect(t)
	call UnitAddAbility(u, id)
	call SetUnitAbilityLevel(u, id, GetUnitAbilityLevel(whichUnit, id))
	if id =='A04P' then
		call UnitRemoveAbility(u, id)
		set id ='A3E3'
		call UnitAddAbility(u, id)
		call SetUnitAbilityLevel(u, id, GetUnitAbilityLevel(whichUnit,'A04P'))
		set orderId = 852095
	endif
	if LoadBoolean(HY, GetHandleId(whichUnit),'REFL') then
		set whichUnit = LoadUnitHandle(HY, GetHandleId(whichUnit),'REFL')
	endif
	// 如果在使用技能 则读取物品技能表里面的技能
	if orderId >=852008 and orderId <=852013 then
		call UnitRemoveAbility(u, id)
		set i = GetItemTypeId(UnitItemInSlot(whichUnit, orderId -852008))
		set id = LoadInteger(AbilityDataHashTable,'A3E9', i)
		call UnitAddAbility(u, id)
		if LoadBoolean(AbilityDataHashTable,'A3E9', i) then
			set orderId = S2I(LoadStr(AbilityDataHashTable,'A3E9', i))
		else
			set orderId = OrderId(LoadStr(AbilityDataHashTable,'A3E9', i))
		endif
	endif
	if T9A(id) then
		call UEA(u, whichUnit, orderId)
	else
		call B0R(u, whichUnit, orderId)
	endif
	set u = null
	set t = null
	set whichUnit = null
endfunction
function UOA takes nothing returns nothing
	local trigger t = GetTriggeringTrigger()
	call UnitRemoveAbility(GetTriggerUnit(), LoadInteger(HY, GetHandleId(t), 0))
	call FlushChildHashtable(HY, GetHandleId(t))
	call DestroyTrigger(t)
	set t = null
endfunction
function URA takes nothing returns nothing
	local unit UIA = GetSpellTargetUnit()
	local unit whichUnit = GetTriggerUnit()
	local integer id = GetSpellAbilityId()
	local integer level = GetUnitAbilityLevel(whichUnit, id)
	local trigger t
	local integer h
	if GetUnitAbilityLevel(UIA, id) == 0 then
		call UnitAddPermanentAbilitySetLevel(UIA, id, level)
		set HE = true
		if IssueTargetOrderById(UIA, 852487, whichUnit) then
			set t = CreateTrigger()
			set h = GetHandleId(t)
			call TriggerRegisterUnitEvent(t, UIA, EVENT_UNIT_SPELL_ENDCAST)
			call TriggerRegisterUnitEvent(t, UIA, EVENT_UNIT_ISSUED_ORDER)
			call TriggerRegisterUnitEvent(t, UIA, EVENT_UNIT_ISSUED_TARGET_ORDER)
			call TriggerRegisterUnitEvent(t, UIA, EVENT_UNIT_ISSUED_POINT_ORDER)
			call TriggerAddCondition(t, Condition(function UOA))
			call SaveInteger(HY, h, 0, id)
			set t = null
		else
			call UnitRemoveAbility(UIA, id)
		endif
		set HE = false
	endif
	set UIA = null
	set whichUnit = null
endfunction
function UAA takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call EXStopUnit(LoadUnitHandle(HY, h, 0))
	call PlayLotusReflectEffect(LoadUnitHandle(HY, h, 1))
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
endfunction
function UNA takes nothing returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 0, GetTriggerUnit())
	call SaveUnitHandle(HY, h, 1, GetSpellTargetUnit())
	call TimerStart(t, 0, false, function UAA)
	set t = null
endfunction
function IsSpecialAbility takes integer id returns boolean
	return id =='A06B' or id =='A471' or id =='A0LK' or id =='A27H' or id =='A05S' or id =='A08V' or id =='A1MO' or id =='A1ZI' or id =='A0FN' or id =='A0K9' or id =='A06I' or id =='A0O7' or id =='A0O6' or id =='A0O5' or id =='A1B1' or id =='A0N8' or id =='A01F' or id =='A02S' or id =='A085' or id =='QB06' or id =='A078' or id == CREEPS_SHOCKWAVE_ABILITY_ID
endfunction
// abilityIsDrain
function IsDrainAbility takes integer id returns boolean
	return id =='A02N' or id =='A0CC' or id =='A02Z'
endfunction
function UDA takes integer id returns boolean
	return id =='A10R'
endfunction
function UFA takes integer id returns boolean
	return id =='A02Q' or id =='A1D9'
endfunction
// 是枷锁技能
function UGA takes integer id returns boolean
	return id =='A0FL' or id =='A1CX' or id =='A00P' or id =='A02Q' or id =='A1D9'
endfunction
function UHA takes integer id returns boolean
	return id =='A0IN' or id =='A1AW' or id =='A05T' or id =='A08H' or id =='A0BZ' or id =='A004' or id =='A0FW' or id =='A0BH' or id =='A055' or id =='QB00' or id =='A0YM' or id =='A2QT' or id =='A10D' or id =='A0G4' or id =='A1D8' or id =='A190' or id =='A1NH' or id =='A2BE' or id =='A02A' or id =='A1NA' or id =='A0NM' or id =='A2LA' or id =='AHtb' or id =='QB0H' or id =='A0JC' or id =='A3FR' or id =='A0NQ'
endfunction
