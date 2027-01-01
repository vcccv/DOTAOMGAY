scope MagicMissile

    globals
        private constant integer HY_KEY_DUMMY = 0
        private constant integer HY_KEY_CASTER = 1
        private constant integer HY_KEY_IS_REFLECTED = 0
        private constant integer HY_KEY_LEVEL = 0
    endglobals

    private function OnDamaged takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit victim
        local unit caster
        local real level
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == LoadUnitHandle(HY, h, HY_KEY_DUMMY) then
                set victim = GetTriggerUnit()
                set caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
                set level = LoadReal(HY, h, HY_KEY_LEVEL)
                call CommonUnitAddStun(victim, 1.35 + level * .1, false)
                call UnitDamageTargetEx(caster, victim, 1, 25 + 75 * level)
                // 莲花清莲宝珠反射
                if GetUnitAbilityLevel(victim, 'A3E9') == 1 and LoadBoolean(HY, h, HY_KEY_IS_REFLECTED) == false and IsUnitMagicImmune(caster) == false then
                    call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, victim)
                    call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
                    call SaveInteger(OtherHashTable2, 'A3E9', 0, R2I(level))
                    call ExecuteFunc("MagicMissileOnEchoShellReflect")
                endif
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                set victim = null
                set caster = null
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        return false
    endfunction

    private function LaunchMissile takes unit caster, unit target, integer level, boolean isReflected returns nothing
        local trigger trig
        local integer h
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        call UnitAddAbility(dummy, 'A42D')
        if isReflected then
            call B0R(dummy, target, 852095)
        endif
        if isReflected or IssueTargetOrderById(dummy, 852095, target) then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, 5, false)
            call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
            call TriggerAddCondition(trig, Condition(function OnDamaged))
            call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveBoolean(HY, h, HY_KEY_IS_REFLECTED, isReflected)
            call SaveReal(HY, h, HY_KEY_LEVEL, level * 1.)
            set trig = null
        endif
        set dummy = null
    endfunction

    function MagicMissileOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\ManaFlare\\ManaFlareMissile.mdl", caster, GetHeroWeaponAttachPointName(caster)))
        set caster = null
    endfunction

    function MagicMissileOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call LaunchMissile(GetTriggerUnit(), GetSpellTargetUnit(), GetUnitAbilityLevel(GetTriggerUnit(), GetSpellAbilityId()), false)
        endif
    endfunction

    function MagicMissileOnEchoShellReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)
        local integer level = LoadInteger(OtherHashTable2, 'A3E9', 0)
        call PlayLotusReflectEffect(caster)
        if UnitHasSpellShield(target) == false then
            call LaunchMissile(caster, target, level, true)
        endif
        set caster = null
        set target = null
        call FlushChildHashtable(OtherHashTable2, 'A3E9')
    endfunction

endscope
