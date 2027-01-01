
scope CallOfTheWild

    globals
        constant integer SKILL_INDEX_CALL_OF_THE_WILD = GetHeroSKillIndexBySlot(HERO_INDEX_BEAST_MASTER, 2)
        constant integer CALL_OF_THE_WILD_HAWK_ABILITY_ID = 'A300'
        constant integer CALL_OF_THE_WILD_BOAR_ABILITY_ID = 'A301'

        private constant integer HY_KEY_HAWK = 2
        private constant integer HY_KEY_LAST_X = 6
        private constant integer HY_KEY_LAST_Y = 7
    endglobals

    private function OnHawkInvisTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit hawk = LoadUnitHandle(HY, h, HY_KEY_HAWK)
        local real prevX = LoadReal(HY, h, HY_KEY_LAST_X)
        local real prevY = LoadReal(HY, h, HY_KEY_LAST_Y)
        local real curX = GetUnitX(hawk)
        local real curY = GetUnitY(hawk)
        call SaveReal(HY, h, HY_KEY_LAST_X, curX * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, curY * 1.)
        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            if prevX == curX and prevY == curY then
                if GetUnitAbilityLevel(hawk, 'A1WG') == 0 then
                    call UnitAddPermanentAbility(hawk, 'A1WG')
                endif
            else
                if GetUnitAbilityLevel(hawk, 'A1WG') > 0 then
                    call UnitRemoveAbility(hawk, 'A1WG')
                endif
            endif
        endif
        set trig = null
        set hawk = null
        return false
    endfunction

    // 野性呼唤 - 豪猪
    function CallOfTheWildBoarOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, CALL_OF_THE_WILD_BOAR_ABILITY_ID)
        local unit boar = null
        local integer unitId
        local integer synergyLevel
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        if level == 1 then
            set unitId = 'h30A'
        elseif level == 2 then
            set unitId = 'n01M'
        elseif level == 3 then
            set unitId = 'n01S'
        else
            set unitId = 'h30B'
        endif
        set boar = CreateUnit(GetOwningPlayer(caster), unitId, GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))
        call UnitApplyTimedLife(boar, 'BTLF', 60)
        call SetUnitAbilityLevel(boar, 'A0OP', level)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspiritdone.mdl", boar, "chest"))
        set synergyLevel = GetUnitAbilityLevel(caster, 'A0A8')
        if synergyLevel > 0 then
            call UnitAddMaxLife(boar, 100 * synergyLevel)
            call UnitAddPermanentAbilitySetLevel(boar, 'A3IM', synergyLevel)
        endif
        set boar = null
        set caster = null
    endfunction

    // 野性呼唤 - 战鹰
    function CallOfTheWildHawkOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, CALL_OF_THE_WILD_HAWK_ABILITY_ID)
        local trigger trig
        local integer h
        local unit hawk
        local integer unitId
        local integer synergyLevel
        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        if level == 1 then
            set unitId = 'h308'
        elseif level == 2 then
            set unitId = 'n01Q'
        elseif level == 3 then
            set unitId = 'n01R'
        else
            set unitId = 'h309'
        endif
        set hawk = CreateUnit(GetOwningPlayer(caster), unitId, GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))
        call UnitApplyTimedLife(hawk, 'BTLF', 60)
        if level > 2 then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, .05, true)
            call TriggerRegisterUnitEvent(trig, hawk, EVENT_UNIT_DEATH)
            call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(hawk) * 1.)
            call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(hawk) * 1.)
            call SaveUnitHandle(HY, h, HY_KEY_HAWK, hawk)
            call TriggerAddCondition(trig, Condition(function OnHawkInvisTick))
            set trig = null
        endif
        set synergyLevel = GetUnitAbilityLevel(caster, 'A0A8')
        if synergyLevel > 0 then
            call SetUnitMoveSpeed(hawk, GetUnitDefaultMoveSpeed(hawk) + 50 * synergyLevel)
            call UnitAddPermanentAbility(hawk, 'Amim')
        endif
        set caster = null
        set hawk = null
    endfunction

    function CallOfTheWildOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, 'A0OO')
        if level == 1 then
            call UnitAddPermanentAbility(owner, CALL_OF_THE_WILD_HAWK_ABILITY_ID)
            call UnitAddPermanentAbility(owner, CALL_OF_THE_WILD_BOAR_ABILITY_ID)
        endif
        call SetUnitAbilityLevel(owner, CALL_OF_THE_WILD_HAWK_ABILITY_ID, level)
        call SetUnitAbilityLevel(owner, CALL_OF_THE_WILD_BOAR_ABILITY_ID, level)
        set owner = null
    endfunction

endscope
