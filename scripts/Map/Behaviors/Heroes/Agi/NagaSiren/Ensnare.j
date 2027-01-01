scope Ensnare

    //***************************************************************************
    //*
    //*  诱捕
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ENSNARE = GetHeroSKillIndexBySlot(HERO_INDEX_NAGA_SIREN, 2)

        private constant integer ENSNARE_ABILITY_ID = 'A24D'
        private constant integer ENSNARE_DUMMY_ABILITY_ID = 'A0BA'

        private unit castTarget = null
    endglobals

    private function LaunchEnsnareFromUnit takes unit caster, unit target, integer level returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)

        call UnitAddAbility(dummy, ENSNARE_DUMMY_ABILITY_ID)
        call SetUnitAbilityLevel(dummy, ENSNARE_DUMMY_ABILITY_ID, level)
        call IssueTargetOrderById(dummy, 852106, target)

        set dummy = null
    endfunction

    private function OnEnumIllusionCastFilter takes nothing returns boolean
        local unit illusion = GetFilterUnit()
        if IsUnitIllusion(illusion) and GetOwningPlayer(illusion) == GetOwningPlayer(GetTriggerUnit()) then
            call LaunchEnsnareFromUnit(illusion, castTarget, GetUnitAbilityLevel(GetTriggerUnit(), ENSNARE_ABILITY_ID))
        endif
        set illusion = null
        return false
    endfunction

    private function OnEnumIllusionFaceFilter takes nothing returns boolean
        local unit illusion = GetFilterUnit()
        if IsUnitAlive(illusion) and IsUnitIllusion(illusion) and GetOwningPlayer(illusion) == GetOwningPlayer(GetTriggerUnit()) then
            call SetUnitFacing(illusion, TempReal1)
            call SetUnitAnimation(illusion, "spell")
        endif
        set illusion = null
        return false
    endfunction

    // 施法前摇时让周围 700 范围内的己方幻象同步转向并播放施法动画
    function EnsnareOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(233)

        set castTarget = GetSpellTargetUnit()
        set TempReal1 = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), GetUnitX(castTarget), GetUnitY(castTarget))
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 700, Condition(function OnEnumIllusionFaceFilter))
        call DeallocateGroup(g)

        set caster = null
        set g = null
    endfunction

    private function CastFromNearbyIllusions takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(234)

        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 700, Condition(function OnEnumIllusionCastFilter))
        call DeallocateGroup(g)

        set caster = null
        set g = null
    endfunction

    function EnsnareOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        if not UnitHasSpellShield(target) then
            set castTarget = target
            call LaunchEnsnareFromUnit(caster, target, GetUnitAbilityLevel(caster, ENSNARE_ABILITY_ID))
            call CastFromNearbyIllusions()
        endif

        set caster = null
        set target = null
    endfunction

endscope
