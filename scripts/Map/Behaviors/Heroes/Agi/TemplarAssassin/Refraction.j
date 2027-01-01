scope Refraction

    globals
        private constant integer HY_KEY_STACK_COUNT = 0
        private constant integer HY_KEY_OWNER = 14
        // 351 为折光攻击层数键，352 为折光防御层数键（与 DamageSystem.j 共享）
        private constant integer HY_KEY_ATTACK_CHARGES = 351
        private constant integer HY_KEY_DEFENSE_CHARGES = 352
    endglobals

    private function OnDamaged takes nothing returns boolean
        local unit owner = GetTriggerUnit()
        local integer h = GetHandleId(owner)
        local integer charges = LoadInteger(HY, h, HY_KEY_DEFENSE_CHARGES)
        if charges > 0 and GetTriggerEventId() != EVENT_WIDGET_DEATH then
            if GetEventDamage() > 5 and FK then
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\PriestMissile\\PriestMissile.mdl", owner, "right hand"))
                call SaveInteger(HY, h, HY_KEY_DEFENSE_CHARGES, charges - 1)
            endif
        else
            call UnitRemoveAbility(owner, 'A0RN')
            call UnitRemoveAbility(owner, 'B08J')
            call SaveInteger(HY, h, HY_KEY_DEFENSE_CHARGES, 0)
        endif
        set owner = null
        return false
    endfunction

    private function OnAttacked takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local unit owner = LoadUnitHandle(HY, GetHandleId(trig), HY_KEY_OWNER)
        local integer h = GetHandleId(owner)
        local integer charges = LoadInteger(HY, h, HY_KEY_ATTACK_CHARGES)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or (GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED and GetAttacker() == owner and IsUnitAlly(GetAttacker(), GetOwningPlayer(GetTriggerUnit())) == false) then
            if GetTriggerEventId() != EVENT_WIDGET_DEATH and charges > 0 and GetEventDamage() > 0 then
                call SaveInteger(HY, h, HY_KEY_ATTACK_CHARGES, charges - 1)
            else
                call UnitRemoveAbility(owner, 'A0RF')
                call UnitRemoveAbility(owner, 'A0RM')
                call UnitRemoveAbility(owner, 'B08I')
                call SaveInteger(HY, h, HY_KEY_ATTACK_CHARGES, 0)
            endif
        endif
        set trig = null
        set owner = null
        return false
    endfunction

    private function OnDurationExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer ownerH = GetHandleId(owner)
        if LoadInteger(HY, h, HY_KEY_STACK_COUNT) <= 1 then
            call RemoveSavedHandle(HY, ownerH, 'A0RN')
            call SaveInteger(HY, ownerH, HY_KEY_DEFENSE_CHARGES, 0)
            call SaveInteger(HY, ownerH, HY_KEY_ATTACK_CHARGES, 0)
            call UnitRemoveAbility(owner, 'A0RF')
            call UnitRemoveAbility(owner, 'A0RM')
            call UnitRemoveAbility(owner, 'A0RN')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call SaveInteger(HY, h, HY_KEY_STACK_COUNT, LoadInteger(HY, h, HY_KEY_STACK_COUNT) - 1)
        endif
        set trig = null
        set owner = null
        return false
    endfunction

    function RefractionOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer casterH = GetHandleId(caster)
        local trigger trig
        local integer h
        local integer charges = GetUnitAbilityLevel(caster, GetSpellAbilityId()) + 2
        if HaveSavedHandle(HY, casterH, 'A0RN') then
            set trig = LoadTriggerHandle(HY, casterH, 'A0RN')
            set h = GetHandleId(trig)
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerAddCondition(trig, Condition(function OnDurationExpired))
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, caster)
            call SaveTriggerHandle(HY, casterH, 'A0RN', trig)
        endif
        call SaveInteger(HY, h, HY_KEY_STACK_COUNT, LoadInteger(HY, h, HY_KEY_STACK_COUNT) + 1)
        call TriggerRegisterTimerEvent(trig, 17, false)
        call PlaySoundAtPosition(snd_DivineShieldDeath, GetUnitX(caster), GetUnitY(caster))
        call UnitAddPermanentAbility(caster, 'A0RN')
        call SaveInteger(HY, casterH, HY_KEY_DEFENSE_CHARGES, charges)
        call UnitAddPermanentAbility(caster, 'A0RF')
        call SetUnitAbilityLevel(caster, 'A0RF', GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call UnitAddPermanentAbility(caster, 'A0RM')
        call SaveInteger(HY, casterH, HY_KEY_ATTACK_CHARGES, charges)
        set caster = null
        set trig = null
    endfunction

    function RefractionOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_DAMAGED)
        call TriggerRegisterDeathEvent(trig, owner)
        call TriggerAddCondition(trig, Condition(function OnDamaged))
        call SaveInteger(HY, GetHandleId(owner), HY_KEY_DEFENSE_CHARGES, 0)
        set trig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerRegisterDeathEvent(trig, owner)
        call TriggerAddCondition(trig, Condition(function OnAttacked))
        call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_OWNER, owner)
        call SaveInteger(HY, GetHandleId(owner), HY_KEY_ATTACK_CHARGES, 0)
        set trig = null
        set owner = null
    endfunction

endscope
