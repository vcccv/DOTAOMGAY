scope StaticField

    //***************************************************************************
    //*
    //*  静电场
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_STATIC_FIELD = GetHeroSKillIndexBySlot(HERO_INDEX_ZEUS, 3)

        private constant integer STATIC_FIELD_ABILITY_ID = 'A0N5'
    endglobals

    private function OnEnumApplyStaticDamage takes nothing returns boolean
        local unit target = GetFilterUnit()
        local unit caster = Temp__ArrayUnit[0]

        if IsUnitEnemy(caster, GetOwningPlayer(target)) and UnitAlive(target) and not IsUnitMagicImmune(target) and not IsUnitWard(target) and not IsUnitType(target, UNIT_TYPE_STRUCTURE) and GetUnitTypeId(target) != 'n00L' then
            call UnitDamageTargetEx(caster, target, 1, GetWidgetLife(target) * (.03 + .02 * XK[0]) + .01 * GetUnitState(target, UNIT_STATE_MAX_LIFE))
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\ForkedLightning\\ForkedLightningTarget.mdl", target, "overhead"))
        endif

        set caster = null
        set target = null
        return false
    endfunction

    private function HandleSpellEffect takes unit caster, integer abilId returns nothing
        set XK[0] = GetUnitAbilityLevel(caster, STATIC_FIELD_ABILITY_ID)
        if not IsUnitBroken(caster) and ((not IsAutocastOrb(abilId) and not X5R(abilId) and not LNX(abilId) and IsNotItemAbility(abilId) and not IsUnitWard(caster) and not IsFormlessHeroSkill(abilId)) or (Mode__BalanceOff and OER(abilId))) then
            if XK[0] > 0 then
                set Temp__ArrayUnit[0] = caster
                call GroupEnumUnitsInArea(AK, GetWidgetX(caster), GetWidgetY(caster), 1200, Condition(function OnEnumApplyStaticDamage))
            endif
        endif
    endfunction

    function StaticFieldOnSpellEffect takes nothing returns nothing
        call HandleSpellEffect(GetTriggerUnit(), GetSpellAbilityId())
    endfunction

    function StaticFieldOnInitializer takes nothing returns nothing
        call RegisterSpellEffectFunc("StaticFieldOnSpellEffect")
    endfunction

endscope
