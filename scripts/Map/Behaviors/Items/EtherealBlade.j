function C7O takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	if (GetTriggerEvalCount(t)> 30) or GetTriggerEventId() == EVENT_WIDGET_DEATH then
		call UnitRemoveAbility(whichUnit,'A1QC')
		call UnitRemoveAbility(whichUnit,'B0CY')
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set whichUnit = null
	set t = null
	return false
endfunction
function C8O takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	if (GetTriggerEvalCount(t)> LoadInteger(HY, h, 2)) then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	set whichUnit = null
	set t = null
	return false
endfunction
function C9O takes unit u, boolean DVO returns nothing
	local unit whichUnit = u
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local integer c = 40
	if DVO then
		set c = 30
	endif
	call UnitAddAbilityToTimed(whichUnit,'Aetl', 1, R2I(c / 10), 0)
	call SetPlayerAbilityAvailableEx(GetOwningPlayer(whichUnit),'Aetl', false)
	call TriggerRegisterTimerEvent(t, .1, true)
	call TriggerAddCondition(t, Condition(function C8O))
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	call SaveInteger(HY, h, 2, c)
	set whichUnit = null
	set t = null
endfunction
function DEO takes nothing returns nothing
	local integer h = GetHandleId(GetTriggeringTrigger())
	local unit whichUnit = TempUnit
	local unit targetUnit = MissileHitTargetUnit
	local real damage =(LoadReal(HY, h, 20))
	local trigger t
	if whichUnit != targetUnit then
		call C9O(targetUnit, LoadBoolean(HY, h, 0))
		if LoadBoolean(HY, h, 0) then
			set t = CreateTrigger()
			set h = GetHandleId(t)
			call UnitAddAbilityToTimed(targetUnit,'A1QB', 1, 4,'B0CY')
			call TriggerRegisterTimerEvent(t, .1, true)
			call TriggerRegisterDeathEvent(t, targetUnit)
			call TriggerAddCondition(t, Condition(function C7O))
			call SaveUnitHandle(HY, h, 2,(targetUnit))
			call CommonTextTag("+" + I2S(R2I(damage)), 2, targetUnit, .027, 3, 216, 120, 216)
			call UnitDamageTargetEx(whichUnit, targetUnit, 1, damage)
		endif
	endif
	call C9O(whichUnit, LoadBoolean(HY, h, 0))
	set t = null
	set whichUnit = null
	set targetUnit = null
endfunction
function DXO takes boolean b, unit targetUnit returns nothing
	local unit whichUnit = GetTriggerUnit()
	local trigger t2
	local integer DOO
	local integer DRO
	local real O3O
	set t2 = LaunchMissileDummyById(whichUnit, targetUnit,'h0BS', "DEO", 1200, false, true)
	set DOO = GetHandleId(t2)
	set DRO = GetHeroMainAttributesType(whichUnit)
	if b then
		if DRO == HERO_ATTRIBUTE_INT then
			set O3O = GetHeroInt(whichUnit, true)* 2. + 75
		elseif DRO == HERO_ATTRIBUTE_AGI then
			set O3O = GetHeroAgi(whichUnit, true)* 2. + 75
		elseif DRO == HERO_ATTRIBUTE_STR then
			set O3O = GetHeroStr(whichUnit, true)* 2. + 75
		endif
		call SaveReal(HY,(DOO), 20, O3O)
	endif
	call SaveBoolean(HY, DOO, 0, b)
	set whichUnit = null
	set t2 = null
endfunction
function HKE takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local unit t = GetSpellTargetUnit()
	local item it = GetSpellTargetItem()
	local boolean b
	if it != null then
		set t = u
	endif
	set it = null
	if GetSpellAbilityId()=='A1QD' and(UnitHasSpellShield(t) == false or IsUnitAlly(u, GetOwningPlayer(t))) and IsUnitMagicImmune(t) == false then
		call DXO(IsUnitEnemy(u, GetOwningPlayer(t)), t)
	endif
	set u = null
	set t = null
endfunction
