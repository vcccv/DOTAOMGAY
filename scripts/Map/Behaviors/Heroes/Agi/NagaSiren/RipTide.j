scope RipTide

    //***************************************************************************
    //*
    //*  激流
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_RIP_TIDE = GetHeroSKillIndexBySlot(HERO_INDEX_NAGA_SIREN, 3)

        private constant integer RIP_TIDE_ABILITY_ID = 'A2KU'
        private constant integer RIP_TIDE_ARMOR_DEBUFF_ID = 'A240'

        private unit enumCaster = null
        private group enumHitGroup = null
    endglobals

    private function ApplyRipTideDamage takes unit caster, unit target returns nothing
        local integer level = GetUnitAbilityLevel(caster, RIP_TIDE_ABILITY_ID)

        call UnitAddAbilityToTimed(target, RIP_TIDE_ARMOR_DEBUFF_ID, level, 8, 0)
        call UnitDamageTargetEx(caster, target, 1, 60 + 40 * level)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\CrushingWave\\CrushingWaveDamage.mdl", target, "chest"))
    endfunction

    private function OnEnumHitEnemy takes nothing returns nothing
        local unit target = GetEnumUnit()

        if not IsUnitInGroup(target, enumHitGroup) then
            call GroupAddUnit(enumHitGroup, target)
            call ApplyRipTideDamage(enumCaster, target)
        endif

        set target = null
    endfunction

    private function OnEnumEmitWave takes nothing returns nothing
        local unit emitter = GetEnumUnit()
        local real x = GetUnitX(emitter)
        local real y = GetUnitY(emitter)
        local group g = AllocationGroup(229)

        call DestroyEffect(AddSpecialEffect("war3mapImported\\RipTide09.mdx", x, y))
        set TempUnit = emitter
        // 此处枚举包含魔免单位，排除建筑和守卫。
        call GroupEnumUnitsInArea(g, x, y, 350, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(g, function OnEnumHitEnemy)
        call DeallocateGroup(g)

        set g = null
        set emitter = null
    endfunction

    private function IsAliveIllusionFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitIllusion(candidate) and not IsUnitDeath(candidate)

        set candidate = null
        return ok
    endfunction

    function RipTideOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(230)

        set enumHitGroup = AllocationGroup(231)
        set enumCaster = caster
        call GroupEnumUnitsOfPlayer(g, GetOwningPlayer(caster), Condition(function IsAliveIllusionFilter))
        call GroupAddUnit(g, caster)
        call ForGroup(g, function OnEnumEmitWave)
        call DeallocateGroup(g)
        call DeallocateGroup(enumHitGroup)

        set caster = null
        set g = null
    endfunction

endscope
