scope CripplingFear

    globals
        private constant integer CRIPPLING_FEAR_NIGHT_ABILITY_ID = 'A08Q'
        private constant integer CRIPPLING_FEAR_LEARN_ABILITY_ID = 'A08E'
        private constant integer MORPH_TO_NIGHT_ABILITY_ID = 'A08w'
        private constant integer MORPH_TO_DAY_ABILITY_ID = 'A08q'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_DUMMY = 19
    endglobals

    private function OnEndCast takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)

        call ResetUnitAnimation(caster)
        call RemoveUnit(dummy)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set caster = null
        set dummy = null
        set t = null
        return false
    endfunction

    private function ApplyNightFear takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'u01I', GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call EnableAttackEffectByTime(A, 4 + GetUnitAbilityLevel(caster, CRIPPLING_FEAR_NIGHT_ABILITY_ID))
        call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerAddCondition(t, Condition(function OnEndCast))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SetUnitVertexColorBJ(dummy, 0, 0, 0, 75)
        call SetUnitAnimation(dummy, "spell third")

        set caster = null
        set dummy = null
        set t = null
    endfunction

    function CripplingFearDayOnSpellCast takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call EnableAttackEffectByTime(A, 3)
        endif
    endfunction

    function CripplingFearNightOnSpellCast takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyNightFear()
        endif
    endfunction

    function NightStalkerUpdateCripplingFear takes unit owner, boolean isNight returns nothing
        if isNight then
            call UnitAddAbility(owner, MORPH_TO_NIGHT_ABILITY_ID)
            call UnitRemoveAbility(owner, MORPH_TO_NIGHT_ABILITY_ID)
            call SetUnitAbilityLevel(owner, CRIPPLING_FEAR_NIGHT_ABILITY_ID, GetUnitAbilityLevel(owner, CRIPPLING_FEAR_LEARN_ABILITY_ID))
        else
            call SetUnitAbilityLevel(owner, CRIPPLING_FEAR_NIGHT_ABILITY_ID, 1)
            call UnitAddAbility(owner, MORPH_TO_DAY_ABILITY_ID)
            call UnitRemoveAbility(owner, MORPH_TO_DAY_ABILITY_ID)
        endif
    endfunction

    function CripplingFearOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()

        if GetUnitAbilityLevel(owner, CRIPPLING_FEAR_LEARN_ABILITY_ID) == 1 then
            call UnitAddPermanentAbility(owner, CRIPPLING_FEAR_NIGHT_ABILITY_ID)
        endif
        call SetUnitAbilityLevel(owner, CRIPPLING_FEAR_NIGHT_ABILITY_ID, GetUnitAbilityLevel(owner, CRIPPLING_FEAR_LEARN_ABILITY_ID))
        if O6X() then
            call NightStalkerUpdateCripplingFear(owner, false)
        else
            call NightStalkerUpdateCripplingFear(owner, true)
        endif

        set owner = null
    endfunction

endscope
