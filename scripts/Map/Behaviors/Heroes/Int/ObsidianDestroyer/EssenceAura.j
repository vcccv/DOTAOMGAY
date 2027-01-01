
scope EssenceAura

    globals
        constant integer SKILL_INDEX_ESSENCE_AURA = GetHeroSKillIndexBySlot(HERO_INDEX_OBSIDIAN_DESTROYER, 3)

        private constant integer HY_KEY_RESTORE_LEVEL = 0
        private constant integer HY_KEY_RESTORE_UNIT = 0
        private constant integer HY_KEY_OWNER = 254
    endglobals

    private function IsExcludedAbility takes integer abilId returns boolean
        return abilId == 'A3FJ' or abilId == 'A06X' or abilId == 'A0AQ' or abilId == 'A14O' or abilId == 'A0NE' or abilId == 'A1C0' or abilId == 'A0SB' or abilId == 'A418'
    endfunction

    private function CanTriggerManaRestore takes nothing returns boolean
        return GetUnitAbilityLevel(GetTriggerUnit(), 'B06X') > 0 and IsExcludedAbility(GetSpellAbilityId()) == false and LNX(GetSpellAbilityId()) == false and X5R(GetSpellAbilityId()) == false and IsNotItemAbility(GetSpellAbilityId())
    endfunction

    private function OnManaRestoreDelay takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer level = LoadInteger(HY, h, HY_KEY_RESTORE_LEVEL)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_RESTORE_UNIT)
        if not Mode__RearmCombos and (GetUnitAbilityLevel(caster, 'A14O') > 0 or GetUnitAbilityLevel(caster, 'A3FJ') > 0) then
            call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) + (.06 + .02 * level) * GetUnitState(caster, UNIT_STATE_MAX_MANA))
        else
            call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) + (.05 + .05 * level) * GetUnitState(caster, UNIT_STATE_MAX_MANA))
        endif
        call FlushChildHashtable(HY, h)
        call PauseTimer(tm)
        call DestroyTimer(tm)
        set tm = null
        set caster = null
    endfunction

    private function OnAllySpellEffect takes nothing returns nothing
        local integer h = GetHandleId(GetTriggeringTrigger())
        local unit caster = GetTriggerUnit()
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer level = GetUnitAbilityLevel(owner, 'P347')
        local timer tm
        if not IsUnitBroken(owner) and GetUnitDistanceEx(caster, owner) < 1400 and GetUnitPseudoRandom(caster, 'P347', 40) then
            set tm = CreateTimer()
            call TimerStart(tm, 0, false, function OnManaRestoreDelay)
            call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_RESTORE_UNIT, caster)
            call SaveInteger(HY, GetHandleId(tm), HY_KEY_RESTORE_LEVEL, level)
            set tm = null
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ReplenishMana\\ReplenishManaCasterOverhead.mdl", caster, "overhead"))
        endif
        set caster = null
        set owner = null
        set tm = null
    endfunction

    // 精气光环
    function EssenceAuraOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, 'A0IF')
        local trigger trig
        if level == 1 then
            set trig = CreateTrigger()
            call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SPELL_EFFECT)
            call TriggerAddCondition(trig, Condition(function CanTriggerManaRestore))
            call TriggerAddAction(trig, function OnAllySpellEffect)
            call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_OWNER, owner)
        endif
        if level == 1 then
            call UnitAddPermanentAbility(owner, 'A0OL')
        elseif level == 2 then
            call UnitAddPermanentAbility(owner, 'A0OM')
        elseif level == 3 then
            call UnitAddPermanentAbility(owner, 'A0ON')
        elseif level == 4 then
            call UnitAddPermanentAbility(owner, 'A0OH')
        endif
        set owner = null
        set trig = null
    endfunction

endscope
