scope RemoteMines

    //***************************************************************************
    //*
    //*  遥控炸弹
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_REMOTE_MINES = GetHeroSKillIndexBySlot(HERO_INDEX_GOBLIN_TECHIES, 4)
        constant integer GOBLIN_TECHIES_FOCUSED_DETONATE_ABILITY_ID = 'A1WF'
    endglobals

    private function FocusedDetonateMineFilter takes nothing returns boolean
        return GetOwningPlayer(GetFilterUnit()) == LoadPlayerHandle(OtherHashTable2, 'A0AN', 0) and IsUnitDeath(GetFilterUnit()) == false and IsUnitRemoteMines(GetFilterUnit())
    endfunction

    private function FocusedDetonateOrderEnumMine takes nothing returns nothing
        call IssueImmediateOrderById(GetEnumUnit(), 852556)
    endfunction

    function FocusedDetonateOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(276)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()

        call SavePlayerHandle(OtherHashTable2, 'A0AN', 0, GetOwningPlayer(GetTriggerUnit()))
        call GroupEnumUnitsInArea(g, tx, ty, 700, Condition(function FocusedDetonateMineFilter))
        call ForGroup(g, function FocusedDetonateOrderEnumMine)
        call FlushChildHashtable(OtherHashTable2, 'A0AN')
        call DeallocateGroup(g)

        set g = null
    endfunction

    function RemoteMinesOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif
        call UnitAddPermanentAbility(owner, GOBLIN_TECHIES_FOCUSED_DETONATE_ABILITY_ID)
        set owner = null
    endfunction

    function RemoteMinesOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif
        call UnitRemoveAbility(owner, GOBLIN_TECHIES_FOCUSED_DETONATE_ABILITY_ID)
        set owner = null
    endfunction

    private function RemoteMineDamageTargetFilter takes nothing returns boolean
        return IsUnitEnemy(GetFilterUnit(), LoadPlayerHandle(OtherHashTable2, 'A0AM', 1)) and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and not IsUnitWard(GetFilterUnit())
    endfunction

    private function RemoteMineDamageEnumUnit takes nothing returns nothing
        call UnitDamageTargetEx(LoadUnitHandle(OtherHashTable2, 'A0AM', 0), GetEnumUnit(), 1, LoadReal(OtherHashTable2, 'A0AM', 0))
    endfunction

    private function DetonateRemoteMine takes unit mine, boolean isSilent returns nothing
        local real damage = 0.0
        local integer unitTypeId = GetUnitTypeId(mine)
        local group g
        local real x = GetUnitX(mine)
        local real y = GetUnitY(mine)

        if unitTypeId == 'o018' then
            set damage = 300.
        elseif unitTypeId == 'o002' then
            set damage = 450.
        elseif unitTypeId == 'o00B' then
            set damage = 600.
        elseif unitTypeId == 'o01B' then
            set damage = 750.
        endif

        set g = AllocationGroup(275)
        call SaveUnitHandle(OtherHashTable2, 'A0AM', 0, mine)
        call SavePlayerHandle(OtherHashTable2, 'A0AM', 1, GetOwningPlayer(mine))
        call GroupEnumUnitsInArea(g, x, y, 425, Condition(function RemoteMineDamageTargetFilter))
        call CreateTimedPointEffect("Abilities\\Spells\\Human\\FlameStrike\\FlameStrike1.mdl", x, y, 5)
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(mine), 3, x, y, 500)
        call SaveReal(OtherHashTable2, 'A0AM', 0, damage)
        set X4 = isSilent == false
        call ForGroup(g, function RemoteMineDamageEnumUnit)
        set X4 = false
        call FlushChildHashtable(OtherHashTable2, 'A0AM')
        call RemoveUnit(mine)
        call DeallocateGroup(g)

        set g = null
    endfunction

    function PinpointDetonateOnSpellEffect takes nothing returns nothing
        call DetonateRemoteMine(GetTriggerUnit(), false)
    endfunction

    private function RemoteMinesOnEnter takes nothing returns boolean
        if IsUnitRemoteMines(GetSummonedUnit()) then
            call TriggerRegisterUnitEvent(UnitEventMainTrig, GetSummonedUnit(), EVENT_UNIT_SPELL_CAST)
        endif
        return false
    endfunction

    function RemoteMinesOnDeath takes nothing returns nothing
        if IsUnitRemoteMines(UEDyingUnit) then
        endif
    endfunction

    function RemoteMinesOnInitializer takes nothing returns nothing
        local trigger t = CreateTrigger()

        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SUMMON)
        call TriggerAddCondition(t, Condition(function RemoteMinesOnEnter))
        call CJX("Units\\Creeps\\GoblinSapper\\GoblinSapperYesAttack1.wav")
        call RegisterUnitDeathMethod("RemoteMinesOnDeath")

        set t = null
    endfunction

endscope
