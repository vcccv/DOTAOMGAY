
scope Howl

    globals
        constant integer SKILL_INDEX_HOWL = GetHeroSKillIndexBySlot(HERO_INDEX_BANEHALLOW, 2)
    endglobals

    // 嚎叫
    function HowlOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy
        local integer i = 1
        local player allyPlayer
        local integer heroBuffAbil
        local integer unitBuffAbil
        local integer level = GetUnitAbilityLevel(caster, 'A0ZF')
        if level == 1 then
            set heroBuffAbil = 'A104'
            set unitBuffAbil = 'A107'
        elseif level == 2 then
            set heroBuffAbil = 'A101'
            set unitBuffAbil = 'A106'
        elseif level == 3 then
            set heroBuffAbil = 'A102'
            set unitBuffAbil = 'A105'
        elseif level == 4 then
            set heroBuffAbil = 'A103'
            set unitBuffAbil = 'A108'
        endif
        loop
        exitwhen i > 5
            if IsPlayerSentinel(GetOwningPlayer(caster)) then
                set allyPlayer = SentinelPlayers[i]
            else
                set allyPlayer = ScourgePlayers[i]
            endif
            set dummy = CreateUnit(allyPlayer, 'e01V', 0, 0, 0)
            call UnitAddPermanentAbility(dummy, heroBuffAbil)
            call UnitAddPermanentAbility(dummy, unitBuffAbil)
            call UnitApplyTimedLife(dummy, 'BTLF', 10)
            set i = i + 1
        endloop
        set caster = null
        set dummy = null
        set allyPlayer = null
    endfunction

endscope
