function AlarmDamage takes unit s, unit t returns nothing
	call UnitDamageTarget(s, t, 0., false, false, null, null, null)
endfunction

// 1 一般法术伤害(魔法伤害)
// 2 英雄攻击伤害(物理伤害)
// 3 英雄攻击魔法伤害(纯粹伤害)
function UnitDamageTargetEx takes unit u, unit t, integer damageType, real d returns nothing
	local real amp
	if damageType == 0 or d < 0 then
		return
	endif
	set amp = 1. + GetUnitSpellDamageAmplificationBonus(u)
	set d = d * amp

	set SpellDamageCount = SpellDamageCount + 1
	set GX = damageType
	if damageType == 1 then
		// 普通攻击 法术伤害
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_FIRE, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 2 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_NORMAL, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 3 then
		if IsUnitDefenseTypeFort(t) then
			set d = d * 2
		endif
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_MAGIC, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 4 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_PIERCE, DAMAGE_TYPE_NORMAL, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 5 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_NORMAL, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 6 or damageType == 11 then
		// 生命移除
		// 类型6会致死
		call SetWidgetLife(t, RMaxBJ(GetWidgetLife(t)-d, 1))
		if IsUnitType(t, UNIT_TYPE_HERO) then
			call UnitDamageTarget(u, t, 0, true, true, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_FIRE, WEAPON_TYPE_WHOKNOWS)
		endif
		if damageType == 6 or GetUnitAbilityLevel(t,'B07D') == 0 and GetWidgetLife(t)< 2 and RFX(t) == false then
			if IsUnitType(t, UNIT_TYPE_SUMMONED) == false then
				call UnitRemoveBuffs(t, true, true)
			endif
			call UnitRemoveAbility(t,'Aetl')
			call UnitDamageTarget(CreateUnit(GetOwningPlayer(u),'e00E', 0, 0, 0), t, 100000000., true, false, ATTACK_TYPE_MELEE, DAMAGE_TYPE_NORMAL, WEAPON_TYPE_WHOKNOWS)
		endif
	elseif damageType == 7 then
		// 神圣伤害
		if GetUnitAbilityLevel(t,'Aetl')> 0 or GetUnitAbilityLevel(t,'B01N')> 0 then
			// 英雄攻击 魔法伤害
			call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_MAGIC, WEAPON_TYPE_WHOKNOWS)
		else
			// 英雄攻击 通用伤害
			call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_UNIVERSAL, WEAPON_TYPE_WHOKNOWS)
		endif
	elseif damageType == 8 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_ENHANCED, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 9 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_UNIVERSAL, WEAPON_TYPE_WHOKNOWS)
	elseif damageType == 10 then
		call UnitDamageTarget(u, t, d, true, true, ATTACK_TYPE_HERO, DAMAGE_TYPE_ENHANCED, WEAPON_TYPE_WHOKNOWS)
	endif
	set GX = 0
	set SpellDamageCount = SpellDamageCount -1
endfunction

function IVX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit = LoadUnitHandle(HY, h, 2)
	local unit targetUnit = LoadUnitHandle(HY, h, 30)
	local integer IEX = LoadInteger(HY, h, 36)
	local real damage = LoadReal(HY, h, 20)
	call UnitDamageTargetEx(whichUnit, targetUnit, IEX, damage)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set whichUnit = null
	set targetUnit = null
	return false
endfunction
function IOX takes unit whichUnit, unit targetUnit, integer DT, real damage, real timeout returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 2, whichUnit)
	call SaveUnitHandle(HY, h, 30,(targetUnit))
	call SaveInteger(HY, h, 36, DT)
	call SaveReal(HY, h, 20, damage * 1.)
	call TriggerRegisterTimerEvent(t, timeout, false)
	call TriggerAddCondition(t, Condition(function IVX))
	set t = null
endfunction
