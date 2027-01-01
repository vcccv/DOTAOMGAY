scope ReversePolarity

    //***************************************************************************
    //*
    //*  两极反转
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_REVERSE_POLARITY = GetHeroSKillIndexBySlot(HERO_INDEX_MAGNUS, 4)

        private constant integer REVERSE_POLARITY_SCEPTER_ID = 'A447'
        private constant integer REVERSE_POLARITY_STUN_DUMMY_ID = 'A06F'
    endglobals

    function ReversePolarityOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local group g = AllocationGroup(357)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local boolean isUpgraded = GetSpellAbilityId() == REVERSE_POLARITY_SCEPTER_ID
        local real angle = GetUnitFacing(caster) * bj_DEGTORAD
        local unit first
        local real area = 410.
        local real tx = x + 100 * Cos(angle)
        local real ty = y + 100 * Sin(angle)
        local real pullX
        local real pullY

        call GroupEnumUnitsInRange(g, x, y, area + MAX_UNIT_COLLISION, null)
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            call GroupRemoveUnit(g, first)

            if IsUnitInRangeXY(first, x, y, area) and IsUnitEnemy(caster, GetOwningPlayer(first)) and IsAliveNotStrucNotWard(first) and first != Roshan then
                set pullX = tx + GetRandomReal(20, 70) * Cos(angle)
                set pullY = ty + GetRandomReal(20, 70) * Sin(angle)
                call SetUnitPosition(first, pullX, pullY)
            endif
        endloop
        call DeallocateGroup(g)

        call UnitAddPermanentAbility(dummy, REVERSE_POLARITY_STUN_DUMMY_ID)
        call SetUnitAbilityLevel(dummy, REVERSE_POLARITY_STUN_DUMMY_ID, level)
        call IssueImmediateOrderById(dummy, 852127)

        if isUpgraded then
            call MagnusLaunchPolarityWaves(caster, angle)
        endif

        set caster = null
        set g = null
        set dummy = null
    endfunction

endscope
