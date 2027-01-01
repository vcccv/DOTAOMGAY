scope Enfeeble

    //***************************************************************************
    //*
    //*  虚弱
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ENFEEBLE = GetHeroSKillIndexBySlot(HERO_INDEX_BANE_ELEMENTAL, 1)

        private constant integer ENFEEBLE_ABILITY_ID = 'A04V'
        private constant integer ENFEEBLE_BUFF_ABIL_ID = 'C018'
        private constant integer ENFEEBLE_BUFF_ID = 'D018'
    endglobals

    private function OnEnfeebleExpired takes nothing returns nothing
        local timer expired = GetExpiredTimer()
        local integer h = GetHandleId(expired)
        local unit owner = LoadUnitHandle(ObjectHashTable, h, 0)

        call UnitAddStateBonus(owner, LoadInteger(ObjectHashTable, h, 0), UNIT_BONUS_ATTACK_DAMAGE)
        call RemoveSavedHandle(ObjectHashTable, GetHandleId(owner), ENFEEBLE_ABILITY_ID)
        call DestroyTimerAndFlushHT_P(expired)

        set expired = null
        set owner = null
    endfunction

    private function ApplyEnfeeble takes unit target returns nothing
        local unit caster = GetTriggerUnit()
        local integer uh = GetHandleId(target)
        local timer tm = LoadTimerHandle(ObjectHashTable, uh, ENFEEBLE_ABILITY_ID)
        local integer h = GetHandleId(tm)
        local integer damageReduction = 30 * GetUnitAbilityLevel(caster, ENFEEBLE_ABILITY_ID)

        if tm == null or GetUnitAbilityLevel(target, ENFEEBLE_BUFF_ID) == 0 or GetUnitTypeId(caster) == 'e00E' then
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call SaveTimerHandle(ObjectHashTable, uh, ENFEEBLE_ABILITY_ID, tm)
            call SaveUnitHandle(ObjectHashTable, h, 0, target)
        else
            call UnitAddStateBonus(target, LoadInteger(ObjectHashTable, h, 0), UNIT_BONUS_ATTACK_DAMAGE)
        endif

        call SaveInteger(ObjectHashTable, h, 0, damageReduction)
        call TimerStart(tm, 20, false, function OnEnfeebleExpired)
        call UnitSubStateBonus(target, damageReduction, UNIT_BONUS_ATTACK_DAMAGE)
        call UnitAddAbilityLevel1ToTimed(target, ENFEEBLE_BUFF_ABIL_ID, ENFEEBLE_BUFF_ID, 20)

        set caster = null
        set tm = null
    endfunction

    function EnfeebleOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyEnfeeble(GetSpellTargetUnit())
        endif
    endfunction

endscope
