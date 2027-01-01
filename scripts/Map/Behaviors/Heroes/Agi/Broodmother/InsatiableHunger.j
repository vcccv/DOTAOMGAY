scope InsatiableHunger

    globals
        private constant integer HY_KEY_DAMAGE_BONUS = 0
        private constant integer HY_KEY_TICKS = 1
        private constant integer HY_KEY_CASTER = 14
    endglobals

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS) + 1
        if GetUnitAbilityLevel(caster, 'A0WR') == 0 or ticks > 5 * 14 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call UnitSubStateBonus(caster, LoadInteger(HY, h, HY_KEY_DAMAGE_BONUS), UNIT_BONUS_ATTACK_DAMAGE)
            call UnitRemoveAbility(caster, 'A0WR')
            call UnitRemoveAbility(caster, 'B01E')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    function InsatiableHungerOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0WQ')
        local integer damageBonus
        if IsUnitType(caster, UNIT_TYPE_MELEE_ATTACKER) then
            set damageBonus = 60 + 20 * level
        else
            set damageBonus = 50 + 10 * level
        endif
        call FlushChildHashtable(HY, h)
        call TriggerRegisterTimerEvent(trig, .2, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        // 本次吸血与攻击加成共用施法时的等级。
        call UnitAddPermanentAbilitySetLevel(caster, 'A0WR', level)
        call UnitMakeAbilityPermanent(caster, true, 'A0WW')
        call UnitMakeAbilityPermanent(caster, true, 'A340')
        call UnitAddStateBonus(caster, damageBonus, UNIT_BONUS_ATTACK_DAMAGE)
        call SaveInteger(HY, h, HY_KEY_DAMAGE_BONUS, damageBonus)
        call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'A0WR', false)
        set trig = null
        set caster = null
    endfunction

    private function ApplyLifesteal takes unit attacker, real damage returns nothing
        if IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) then
            call SetWidgetLife(attacker, GetWidgetLife(attacker) + damage * (GetUnitAbilityLevel(attacker, 'A0WR') * .2 + .4))
        else
            call SetWidgetLife(attacker, GetWidgetLife(attacker) + damage * (GetUnitAbilityLevel(attacker, 'A0WR') * .1 + .4))
        endif
    endfunction

    function InsatiableHungerOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'A340') > 0 and IsUnitIllusion(DETarget) == false and not IsUnitWard(DETarget) then
            call ApplyLifesteal(DESource, DEDamage)
        endif
    endfunction

    function InsatiableHungerOnInitializer takes nothing returns nothing
        call ExecuteFunc("OPO")
        call RegisterUnitAttackFunc("InsatiableHungerOnAttack", 3)
    endfunction

endscope
