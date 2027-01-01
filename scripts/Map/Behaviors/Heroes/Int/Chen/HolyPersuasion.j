scope HolyPersuasion

    //***************************************************************************
    //*
    //*  神圣劝化
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_PERSUADED_TIME = '0age'
    endglobals

    private function PersuadedCreepFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitDeath(candidate) == false and (GetUnitAbilityLevel(candidate, 'A0KO') == 1 or GetUnitAbilityLevel(candidate, 'A0KQ') == 1 or GetUnitAbilityLevel(candidate, 'A0KR') == 1 or GetUnitAbilityLevel(candidate, 'A0KP') == 1)
        set candidate = null
        return ok
    endfunction

    private function PersuadedAncientFilter takes nothing returns boolean
        return PersuadedCreepFilter() and IsUnitType(GetFilterUnit(), UNIT_TYPE_ANCIENT)
    endfunction

    private function FindOldestPersuadedUnit takes group g returns unit
        local unit first
        local real oldestTime = 99999.

        set TempUnit = null
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            if LoadReal(HY, GetHandleId(first), HY_KEY_PERSUADED_TIME) < oldestTime then
                set TempUnit = first
                set oldestTime = LoadReal(HY, GetHandleId(first), HY_KEY_PERSUADED_TIME)
            endif
            call GroupRemoveUnit(g, first)
        endloop

        return TempUnit
    endfunction

    private function ApplyHolyPersuasionBuffs takes unit target returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A28T') + GetUnitAbilityLevel(caster, 'A361')
        local integer maxUnits = level
        local integer curCount
        local integer ancientCount
        local group g = AllocationGroup(142)
        local integer maxAncients
        local integer synergyLevel

        if IsUnitType(target, UNIT_TYPE_ANCIENT) then
            call GroupEnumUnitsOfPlayer(g, GetOwningPlayer(caster), Condition(function PersuadedAncientFilter))
            set ancientCount = CountUnitsInGroup(g)
            set maxAncients = IMinBJ(R2I((GetUnitLevel(caster) - 1) / 5), 3)
            if ancientCount >= maxAncients then
                call KillUnit(FindOldestPersuadedUnit(g))
            endif
        endif

        call GroupEnumUnitsOfPlayer(g, GetOwningPlayer(caster), Condition(function PersuadedCreepFilter))
        set curCount = CountUnitsInGroup(g)
        if curCount == maxUnits then
            call KillUnit(FindOldestPersuadedUnit(g))
        endif
        call DeallocateGroup(g)
        set g = null

        if IsPlayerSentinel(GetOwningPlayer(caster)) then
            call UnitShareVision(target, ScourgePlayers[0], false)
            call UnitShareVision(target, ScourgePlayers[1], false)
            call UnitShareVision(target, ScourgePlayers[2], false)
            call UnitShareVision(target, ScourgePlayers[3], false)
            call UnitShareVision(target, ScourgePlayers[4], false)
            call UnitShareVision(target, ScourgePlayers[5], false)
        else
            call UnitShareVision(target, SentinelPlayers[0], false)
            call UnitShareVision(target, SentinelPlayers[1], false)
            call UnitShareVision(target, SentinelPlayers[2], false)
            call UnitShareVision(target, SentinelPlayers[3], false)
            call UnitShareVision(target, SentinelPlayers[4], false)
            call UnitShareVision(target, SentinelPlayers[5], false)
        endif

        call I8X(target)
        call UnitAddPermanentAbility(target, 'A0KO')
        if GetUnitState(target, UNIT_STATE_MAX_LIFE) < 600 + 100 * level then
            call UnitAddMaxLife(target, R2I(600 + 100 * level - GetUnitState(target, UNIT_STATE_MAX_LIFE)))
        endif
        call SaveReal(HY, GetHandleId(target), HY_KEY_PERSUADED_TIME, GetGameTime())
        call UnitAddPermanentAbility(target, 'A12G')
        set synergyLevel = GetUnitAbilityLevel(caster, 'A0A8')
        if synergyLevel > 0 then
            call SetUnitMoveSpeed(target, GetUnitDefaultMoveSpeed(target) + 20 + 10 * synergyLevel)
        endif

        set caster = null
    endfunction

    private function PersuadeTargetUnit takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy = null

        if IsUnitEnemy(target, GetOwningPlayer(caster)) then
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
            call UnitAddAbility(dummy, 'A069')
            call IssueTargetOrderById(dummy, 852581, target)
            call ApplyHolyPersuasionBuffs(target)
        endif

        set caster = null
        set target = null
        set dummy = null
    endfunction

    function HolyPersuasionOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call PersuadeTargetUnit()
        endif
    endfunction

    function HolyPersuasionOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        if IsUnitEnemy(target, GetOwningPlayer(caster)) then
            if IsUnitType(target, UNIT_TYPE_HERO) or IsUnitIllusion(target) or DRX(target) then
                call EXStopUnit(caster)
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n0K9'))
            elseif IsUnitType(target, UNIT_TYPE_ANCIENT) and GetSpellAbilityId() != 'A361' then
                call EXStopUnit(caster)
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), "只有在拥有蓝杖后才可以劝化远古单位!")
            endif
        endif

        set caster = null
        set target = null
    endfunction

endscope
