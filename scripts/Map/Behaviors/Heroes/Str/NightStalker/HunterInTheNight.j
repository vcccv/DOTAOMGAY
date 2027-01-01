scope HunterInTheNight

    globals
        private constant integer HUNTER_LEARN_ABILITY_ID = 'A086'
        private constant integer HUNTER_PASSIVE_ABILITY_ID = 'P247'
        private constant integer CRIPPLING_FEAR_LEARN_ABILITY_ID = 'A08E'
        private constant integer CRIPPLING_FEAR_NIGHT_ABILITY_ID = 'A08Q'

        private unit array nightAuraDummies
    endglobals

    function HunterInTheNightOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, HUNTER_LEARN_ABILITY_ID)

        call UnitAddPermanentAbility(owner, HUNTER_PASSIVE_ABILITY_ID)
        if O6X() or IsUnitBroken(owner) then
            call SetUnitAbilityLevel(owner, HUNTER_PASSIVE_ABILITY_ID, 5)
        else
            call SetUnitAbilityLevel(owner, HUNTER_PASSIVE_ABILITY_ID, level)
        endif

        set owner = null
    endfunction

    private function OnDayNightPoll takes nothing returns nothing
        local unit hero
        local unit auraDummy
        local integer i = 1
        local integer level = 0
        local boolean hasExtraSlots = Mode__FiveSkills or Mode__SixSkills

        if IsPickingHero then
            return
        endif
        loop
            set hero = PlayerHeroes[i]
            set auraDummy = nightAuraDummies[i]
            set level = GetUnitAbilityLevel(hero, HUNTER_LEARN_ABILITY_ID)
            if level == 0 and hasExtraSlots then
                if HeroSkill_BaseId[PlayerSkillIndices[i * MAX_SKILL_SLOTS + 5]] == HUNTER_PASSIVE_ABILITY_ID then
                    set level = IP[i * 2 + 1]
                endif
            endif
            if level > 0 then
                if O6X() or IsUnitBroken(hero) then
                    if GetUnitAbilityLevel(auraDummy, 'A330') != 0 then
                        call UnitRemoveAbility(auraDummy, 'A330')
                    endif
                    if M2[GetPlayerId(GetOwningPlayer(hero))] == false then
                        if GetUnitAbilityLevel(hero, HUNTER_PASSIVE_ABILITY_ID) > 0 and GetUnitAbilityLevel(hero, HUNTER_PASSIVE_ABILITY_ID) != 5 then
                            call SetUnitAbilityLevel(hero, HUNTER_PASSIVE_ABILITY_ID, 5)
                        endif
                        if GetUnitAbilityLevel(hero, 'A116') > 0 then
                            call UnitRemoveAbility(hero, 'A116')
                            call UnitRemoveAbility(hero, 'A117')
                        endif
                    endif
                else
                    if UnitAlive(auraDummy) and GetUnitAbilityLevel(auraDummy, 'A330') != level then
                        call UnitAddPermanentAbility(auraDummy, 'A330')
                        call SetUnitAbilityLevel(auraDummy, 'A330', level)
                    endif
                    if M2[GetPlayerId(GetOwningPlayer(hero))] == false then
                        if GetUnitAbilityLevel(hero, HUNTER_PASSIVE_ABILITY_ID) != level then
                            call SetUnitAbilityLevel(hero, HUNTER_PASSIVE_ABILITY_ID, level)
                        endif
                        if GetUnitAbilityLevel(hero, 'A116') == 0 then
                            call UnitAddPermanentAbility(hero, 'A116')
                            call UnitAddPermanentAbility(hero, 'A117')
                        endif
                    endif
                endif
            elseif GetUnitAbilityLevel(auraDummy, 'A330') > 0 then
                call UnitRemoveAbility(auraDummy, 'A330')
            endif
            if IsUnitDeath(hero) == false and M2[GetPlayerId(GetOwningPlayer(hero))] == false and (GetUnitAbilityLevel(hero, CRIPPLING_FEAR_LEARN_ABILITY_ID) > 0 or HeroSkill_BaseId[PlayerSkillIndices[GetPlayerId(GetOwningPlayer(hero)) * MAX_SKILL_SLOTS + 5]] == CRIPPLING_FEAR_NIGHT_ABILITY_ID) then
                if O6X() == false then
                    if GetUnitAbilityLevel(hero, CRIPPLING_FEAR_LEARN_ABILITY_ID) > 0 then
                        call NightStalkerUpdateCripplingFear(hero, true)
                    else
                        call NightStalkerUpdateCripplingFear(hero, true)
                    endif
                else
                    call NightStalkerUpdateCripplingFear(hero, false)
                endif
            endif
            set i = i + 1
            if i == 6 then
                set i = 7
            endif
        exitwhen i > 11
        endloop

        set hero = null
        set auraDummy = null
    endfunction

    function HunterInTheNightOnHeroInit takes nothing returns nothing
        local timer t = CreateTimer()
        local integer i = 1

        loop
            set nightAuraDummies[i] = CreateUnit(Player(i), 'e00C', 0, 0, 0)
            call UnitAddPermanentAbility(nightAuraDummies[i], 'Aloc')
            set i = i + 1
            if i == 6 then
                set i = 7
            endif
        exitwhen i > 11
        endloop
        call TimerStart(t, 1, true, function OnDayNightPoll)

        set t = null
    endfunction

endscope
