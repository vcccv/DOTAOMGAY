
scope ForgeSpirit

    globals
        constant integer SKILL_INDEX_FORGE_SPIRIT = GetHeroSKillIndexBySlot(HERO_INDEX_INVOKER_EXORT, 3)
    endglobals

    private function OnKillExistingFilter takes nothing returns boolean
        if GetUnitTypeId(GetFilterUnit()) == 'fRG1' or GetUnitTypeId(GetFilterUnit()) == 'fRG2' or GetUnitTypeId(GetFilterUnit()) == 'fRG3' or GetUnitTypeId(GetFilterUnit()) == 'fRG4' then
            call KillUnit(GetFilterUnit())
        endif
        return false
    endfunction

    private function KillExistingSpirits takes player ownerPlayer returns nothing
        local group g = AllocationGroup(340)
        call GroupEnumUnitsOfPlayer(g, ownerPlayer, Condition(function OnKillExistingFilter))
        call DeallocateGroup(g)
        set g = null
    endfunction

    // 熔炉精灵
    function ForgeSpiritOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit spirit
        local integer level = GetUnitAbilityLevel(caster, 'Z603')
        local integer synergyLevel = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))], 'A0A8')
        if GetUnitTypeId(caster) != 'e00E' then
            call KillExistingSpirits(GetOwningPlayer(caster))
        endif
        set spirit = CreateUnit(GetOwningPlayer(caster), 'fRG0' + level, GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))
        call SetUnitColor(spirit, GetPlayerColor(SentinelPlayers[0]))
        call AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspiritdone.mdl", spirit, "chest")
        call UnitApplyTimedLife(spirit, 'BTLF', 35)
        call SetUnitAbilityLevel(spirit, 'A0VV', level)
        call L1I(spirit)
        if level > 1 and synergyLevel > 0 then
            call UnitAddPermanentAbilitySetLevel(spirit, 'A3J3', 1)
            call UnitAddPermanentAbilitySetLevel(spirit, 'A3J4', 1)
            call UnitAddPermanentAbilitySetLevel(spirit, 'A3J5', 1)
        endif
        call W1E(spirit)
        if level > 2 then
            set spirit = CreateUnit(GetOwningPlayer(caster), 'fRG0' + level, GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))
            call SetUnitColor(spirit, GetPlayerColor(SentinelPlayers[0]))
            call AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspiritdone.mdl", spirit, "chest")
            call UnitApplyTimedLife(spirit, 'BTLF', 35)
            call SetUnitAbilityLevel(spirit, 'A0VV', level)
            call L1I(spirit)
            call W1E(spirit)
            if synergyLevel > 0 then
                call UnitAddPermanentAbilitySetLevel(spirit, 'A3J3', 1)
                call UnitAddPermanentAbilitySetLevel(spirit, 'A3J4', 1)
                call UnitAddPermanentAbilitySetLevel(spirit, 'A3J5', 1)
            endif
        endif
        set caster = null
        set spirit = null
    endfunction

endscope
