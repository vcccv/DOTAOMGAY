
scope SummonWolves

    globals
        constant integer SKILL_INDEX_SUMMON_WOLVES = GetHeroSKillIndexBySlot(HERO_INDEX_BANEHALLOW, 1)
    endglobals

    // 召狼
    function SummonWolvesOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit wolf
        local integer wolfId = 0
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real facing = GetUnitFacing(caster)
        if level == 1 then
            set wolfId = 'o005'
        elseif level == 2 then
            set wolfId = 'o006'
        elseif level == 3 then
            set wolfId = 'o007'
        else
            set wolfId = 'o00F'
        endif
        set wolf = CreateUnit(GetTriggerPlayer(), wolfId, x + 30 * Cos(facing * bj_DEGTORAD), y + 30 * Sin(facing * bj_DEGTORAD), facing)
        call UnitApplyTimedLife(wolf, 'BTLF', 55)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspirittarget.mdl", wolf, "origin"))
        set wolf = CreateUnit(GetTriggerPlayer(), wolfId, x + 30 * Cos(facing * bj_DEGTORAD), y + 30 * Sin(facing * bj_DEGTORAD), facing)
        call UnitApplyTimedLife(wolf, 'BTLF', 55)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspirittarget.mdl", wolf, "origin"))
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A03B', true)
        set wolf = null
        set caster = null
    endfunction

endscope
