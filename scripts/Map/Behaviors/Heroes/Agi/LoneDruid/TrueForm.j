scope TrueForm

    globals
        constant integer SKILL_INDEX_TRUE_FORM = GetHeroSKillIndexBySlot(HERO_INDEX_LONE_DRUID, 4)
        constant integer BATTLE_CRY_ABILITY_ID = 'A344'
    endglobals

    function TrueFormOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer unitTypeId = GetUnitTypeId(caster)
        call SetPlayerTechResearched(GetOwningPlayer(caster), 'R001', GetUnitAbilityLevel(caster, GetSpellAbilityId()) + 1)
        if unitTypeId != 'N015' and unitTypeId != 'N014' and unitTypeId != 'N013' then
            call SetPlayerAbilityAvailable(GetOwningPlayer(caster), BATTLE_CRY_ABILITY_ID, true)
        else
            call SetPlayerAbilityAvailable(GetOwningPlayer(caster), BATTLE_CRY_ABILITY_ID, false)
        endif
        call SetUnitAbilityLevel(caster, BATTLE_CRY_ABILITY_ID, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        set caster = null
    endfunction

    // 熊形态与熊灵共用的战斗嚎叫（'A344'/'A34C'）
    function BattleCryOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        call UnitAddAbility(dummy, 'A1ED')
        call SetUnitAbilityLevel(dummy, 'A1ED', GetUnitAbilityLevel(caster, 'A344') + GetUnitAbilityLevel(caster, 'A34C'))
        call IssueImmediateOrderById(dummy, 852599)
        if IsUnitSpiritBear(caster) then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        // 给主英雄单位再放一次
        if UnitAlive(caster) then
            call SetUnitX(dummy, GetUnitX(caster))
            call SetUnitY(dummy, GetUnitY(caster))
            call UnitResetCooldown(dummy)
            call IssueImmediateOrderById(dummy, 852599)
        endif
        set caster = null
        set dummy = null
    endfunction

endscope
