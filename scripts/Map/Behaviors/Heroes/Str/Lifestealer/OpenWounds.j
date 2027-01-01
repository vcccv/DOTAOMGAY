scope OpenWounds

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_TICK_COUNT = 34
        private constant integer HY_KEY_UNUSED_FLAG = 375
    endglobals

    private function ApplySlowStep takes integer step, unit caster, unit target returns nothing
        if step == 0 then
            call IssueTargetOrderById(caster, 851983, target)
        endif
        if GetUnitAbilityLevel(target, 'A3EC') == 1 and IsUnitMagicImmune(target) == false then
            if step < 3 then
                call UnitAddAbilityToTimed(target, 'A3ED', 1, 1., 'B3ED')
            elseif step == 3 then
                call UnitAddAbilityToTimed(target, 'A3EE', 1, 1., 'B3EE')
            elseif step == 4 then
                call UnitAddAbilityToTimed(target, 'A3EF', 1, 1., 'B3EF')
            elseif step == 5 then
                call UnitAddAbilityToTimed(target, 'A3EG', 1, 1., 'B3EG')
            else
                call UnitAddAbilityToTimed(target, 'A3EH', 1, 1., 'B3EH')
            endif
        endif
    endfunction

    private function OnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local integer count = LoadInteger(HY, h, HY_KEY_TICK_COUNT)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real lifestealRatio = .5
        local unit attacker = GetEventDamageSource()
        if GetTriggerEventId() != EVENT_UNIT_DAMAGED then
            set count = count + 1
            call ApplySlowStep(count, caster, target)
            if count == 9 then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            else
                call SaveInteger(HY, h, HY_KEY_TICK_COUNT, count)
            endif
        elseif IsDamageValidForProcessing(GetEventDamage()) and IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(attacker)) and IsUnitType(attacker, UNIT_TYPE_STRUCTURE) == false then
            if IsUnitType(attacker, UNIT_TYPE_HERO) or not IsUnitWard(attacker) then
                call SetWidgetLife(attacker, GetWidgetLife(attacker) + GetEventDamage() * lifestealRatio)
            else
                set attacker = PlayerHeroes[GetPlayerId(GetOwningPlayer(attacker))]
                call SetWidgetLife(attacker, GetWidgetLife(attacker) + GetEventDamage() * lifestealRatio)
            endif
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\VampiricAura\\VampiricAuraTarget.mdl", attacker, "origin"))
        endif
        set t = null
        set caster = null
        set target = null
        set attacker = null
        return false
    endfunction

    private function StartWounds takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        call ApplySlowStep(0, caster, target)
        call UnitAddPermanentAbility(target, 'A3EC')
        call SaveInteger(HY, h, HY_KEY_UNUSED_FLAG, 0)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A194'))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerRegisterTimerEvent(t, .01, false)
        call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(t, Condition(function OnEvent))
        set t = null
        set caster = null
        set target = null
    endfunction

    function OpenWoundsOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartWounds()
        endif
    endfunction

    function OpenWoundsOnHeroInit takes nothing returns nothing
        call SetBuffAbilityId('A3EC', 'PRGE')
        call SetBuffAbilityId('A3ED', 'PRGE')
        call SetBuffAbilityId('A3EE', 'PRGE')
        call SetBuffAbilityId('A3EF', 'PRGE')
        call SetBuffAbilityId('A3EG', 'PRGE')
        call SetBuffAbilityId('A3EH', 'PRGE')
        call SetBuffAbilityId('B3ED', 'PRGE')
        call SetBuffAbilityId('B3EE', 'PRGE')
        call SetBuffAbilityId('B3EF', 'PRGE')
        call SetBuffAbilityId('B3EG', 'PRGE')
        call SetBuffAbilityId('B3EH', 'PRGE')
    endfunction

endscope
