scope Fissure

    //***************************************************************************
    //*
    //*  沟壑
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_FISSURE = GetHeroSKillIndexBySlot(HERO_INDEX_EARTHSHAKER, 1)

        private constant integer FISSURE_ABILITY_ID = 'A0SK'
        private constant integer FISSURE_BLOCKER_ID = 'B000'
    endglobals

    function FissureOnSpellEffect takes nothing returns nothing
        local unit    caster      = GetRealSpellUnit(GetTriggerUnit())
        local unit    target      = GetSpellTargetUnit()
        local player  ownerPlayer = GetOwningPlayer(caster)
        local group   enumGroup   = AllocationGroup(191)
        local group   targGroup   = AllocationGroup(192)
        local unit    first
        local real    sx          = GetUnitX(caster)
        local real    sy          = GetUnitY(caster)
        local real    tx
        local real    ty
        local real    x
        local real    y
        local real    radian
        local real    range       = 225.
        local real    damage      = GetUnitAbilityLevel(caster, FISSURE_ABILITY_ID) * 50. + 60.
        local real    duration    = GetUnitAbilityLevel(caster, FISSURE_ABILITY_ID) * .25 + .75
        local real    maxDistance = 1400. + GetUnitCastRangeBonus(caster)
        local real    distance    = 0.

        if target == null then
            set tx = GetSpellTargetX()
            set ty = GetSpellTargetY()
        else
            set tx = GetUnitX(target)
            set ty = GetUnitY(target)
        endif

        set radian = bj_DEGTORAD * AngleBetweenXY(sx, sy, tx, ty)
        loop
            exitwhen distance >= maxDistance

            set distance = RMinBJ(distance + 60., maxDistance)
            set x = CoordinateX50(sx + distance * Cos(radian))
            set y = CoordinateY50(sy + distance * Sin(radian))
            call GroupEnumUnitsInRange(enumGroup, x, y, range + MAX_UNIT_COLLISION, null)

            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call GroupRemoveUnit(enumGroup, first)

                if IsUnitInRangeXY(first, x, y, range) and IsUnitEnemy(first, ownerPlayer) and IsAliveNotStrucNotWard(first) and IsNotAncientOrBear(first) then
                    call GroupAddUnit(targGroup, first)
                endif
            endloop

            call RemoveDestructableTimed(CreateDestructable(FISSURE_BLOCKER_ID, x, y, GetRandomReal(0, 360), .5, GetRandomInt(0, 2)), 8)
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Other\\Volcano\\VolcanoDeath.mdl", x, y))
        endloop

        loop
            set first = FirstOfGroup(targGroup)
            exitwhen first == null
            call GroupRemoveUnit(targGroup, first)

            if UnitAlive(first) then
                call UnitDamageTargetEx(caster, first, 1, damage)
                call CommonUnitAddStun(first, duration, false)
            endif
        endloop

        call DeallocateGroup(enumGroup)
        call DeallocateGroup(targGroup)

        set enumGroup   = null
        set targGroup   = null
        set ownerPlayer = null
        set target      = null
        set caster      = null
    endfunction

endscope
