scope StoneRemnant

    //***************************************************************************
    //*
    //*  残岩
    //*
    //***************************************************************************
    globals
        private constant integer ROLLING_BOULDER_ABILITY_ID = 'A2TJ'

        private constant integer HY_KEY_OWNER              = 2
        private constant integer HY_KEY_RECHARGE_REMAINING = 442
    endglobals

    function StoneRemnantOnSpellEffect takes nothing returns nothing
        local unit    caster     = GetTriggerUnit()
        local unit    target     = GetSpellTargetUnit()
        local integer uh         = GetHandleId(caster)
        local integer stoneCount = LoadInteger(HY, uh, EARTH_SPIRIT_HY_STONE_COUNT)
        local unit    lastStone  = LoadUnitHandle(HY, uh, EARTH_SPIRIT_HY_STONE_BASE + 1)
        local unit    stone
        local real    x
        local real    y
        local integer charges    = GetUnitAbilityCharges(caster, EARTH_SPIRIT_STONE_REMNANT)

        if charges > 0 then
            set charges = IMaxBJ(0, charges - 1)
            if charges < 2 then
                call DisplayTimedTextToPlayer(GetOwningPlayer(caster), 0, 0, 10, I2S(charges) + " 剩余巨石")
            endif
            call SetUnitAbilityCharges(caster, EARTH_SPIRIT_STONE_REMNANT, charges)

            if target == null then
                set x = GetSpellTargetX()
                set y = GetSpellTargetY()
            else
                set x = GetUnitX(target)
                set y = GetUnitY(target)
            endif

            set stone = CreateUnit(GetOwningPlayer(caster), EARTH_SPIRIT_STONE_UNIT_ID, x, y, 0)
            call SaveInteger(HY, GetHandleId(stone), EARTH_SPIRIT_HY_SMASH_MOVING, 0)
            call SaveInteger(HY, GetHandleId(stone), EARTH_SPIRIT_HY_MAGNETIZE_CONSUMED, 0)
            call UnitApplyTimedLife(stone, 'BTLF', 120)
            call SetUnitPathing(stone, false)

            set stoneCount = stoneCount + 1
            call SaveUnitHandle(HY, uh, EARTH_SPIRIT_HY_STONE_BASE + stoneCount, stone)
            call SaveInteger(HY, uh, EARTH_SPIRIT_HY_STONE_COUNT, stoneCount)
            if stoneCount > 6 then
                call KillUnit(lastStone)
            endif
        else
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), "没有可用的石头")
        endif

        set stone     = null
        set target    = null
        set caster    = null
        set lastStone = null
    endfunction

    private function OnUpdateCharges takes nothing returns boolean
        local trigger trig      = GetTriggeringTrigger()
        local integer h         = GetHandleId(trig)
        local unit    owner     = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local real    remaining = LoadReal(HY, h, HY_KEY_RECHARGE_REMAINING)
        local integer charges   = GetUnitAbilityCharges(owner, EARTH_SPIRIT_STONE_REMNANT)

        if GetTriggerEventId() == EVENT_UNIT_SPELL_CAST then
            if GetSpellAbilityId() == EARTH_SPIRIT_STONE_REMNANT and charges <= 0 then
                call InterfaceErrorForPlayer(GetOwningPlayer(owner), "没有足够的巨石了")
                call EXStopUnit(owner)
            endif
        elseif GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if GetSpellAbilityId() == EARTH_SPIRIT_STONE_REMNANT or GetSpellAbilityId() == ROLLING_BOULDER_ABILITY_ID then
                if GetSpellAbilityId() == ROLLING_BOULDER_ABILITY_ID then
                    call RollingBoulderOnSpellEffect(owner, null)
                endif
            endif
        elseif charges < 6 then
            set remaining = remaining - 0.2
            call SaveReal(HY, h, HY_KEY_RECHARGE_REMAINING, remaining * 1.)
            if remaining <= 0.00 then
                set charges = charges + 1
                call SetUnitAbilityCharges(owner, EARTH_SPIRIT_STONE_REMNANT, charges)
                call SaveReal(HY, h, HY_KEY_RECHARGE_REMAINING, 25.)
            endif
        endif

        set owner = null
        set trig  = null
        return false
    endfunction

    private function AttachStoneRemnant takes unit owner returns nothing
        local trigger trig = CreateTrigger()
        local integer h    = GetHandleId(trig)

        call TriggerRegisterTimerEvent(trig, .2, true)
        call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_SPELL_CAST)
        call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnUpdateCharges))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        call SaveReal(HY, h, HY_KEY_RECHARGE_REMAINING, 25.)

        call SetUnitAbilityCharges(owner, EARTH_SPIRIT_STONE_REMNANT, 6)
        set Table[GetHandleId(owner)].trigger[STONE_REMAN_KEY] = trig

        set trig = null
    endfunction

    function StoneRemnantOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        call AttachStoneRemnant(owner)

        set owner = null
    endfunction

    function StoneRemnantOnRemove takes nothing returns nothing
        local unit    owner = Event.GetTriggerUnit()
        local trigger trig  = Table[GetHandleId(owner)].trigger[STONE_REMAN_KEY]

        call FlushChildHashtable(HY, GetHandleId(trig))
        call DestroyTrigger(trig)

        set trig  = null
        set owner = null
    endfunction

    function EarthSpiritAbilityOnAdd takes nothing returns nothing
        local unit    owner = Event.GetTriggerUnit()
        local integer count = Table[GetHandleId(owner)].integer[STONE_REMAN_KEY] + 1

        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif

        set Table[GetHandleId(owner)].integer[STONE_REMAN_KEY] = count
        if count == 1 then
            call UnitAddPermanentAbility(owner, EARTH_SPIRIT_STONE_REMNANT)
        endif

        set owner = null
    endfunction

    function EarthSpiritAbilityOnRemove takes nothing returns nothing
        local unit    owner = Event.GetTriggerUnit()
        local integer count = Table[GetHandleId(owner)].integer[STONE_REMAN_KEY] - 1

        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif

        set Table[GetHandleId(owner)].integer[STONE_REMAN_KEY] = count
        if count == 0 then
            call UnitRemoveAbility(owner, EARTH_SPIRIT_STONE_REMNANT)
        endif

        set owner = null
    endfunction

endscope
