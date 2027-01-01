scope LightningGrapple

    // 雷电牵引 A33U
    globals
        private real GrappleMoveAngle
        private unit GrappleCaster
        private real GrappleDamage

        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_REMAINING_STEPS = 0
        private constant integer HY_KEY_ANGLE = 0
        private constant integer HY_KEY_DEST_X = 1
        private constant integer HY_KEY_DEST_Y = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CARRIED_GROUP = 10
        private constant integer HY_KEY_LIGHTNING = 11
    endglobals

    private function LightningGrappleImpactEnumUnit takes nothing returns nothing
        local unit target = GetEnumUnit()

        if IsUnitEnemy(target, GetOwningPlayer(GrappleCaster)) then
            call UnitDamageTargetEx(GrappleCaster, target, 1, GrappleDamage)
            call UnitAddAbilityToTimed(target, 'A3B7', 1, 1., 'B3B7')
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\ManaFlare\\ManaFlareBoltImpact.mdl", target, "origin"))
        endif
        call UnitDecNoPathingCount(target)

        set target = null
    endfunction

    private function LightningGrappleMoveEnumUnit takes nothing returns nothing
        local unit carried = GetEnumUnit()

        call SetUnitPosition(carried, GetUnitX(carried) + 40 * Cos(GrappleMoveAngle), GetUnitY(carried) + 40 * Sin(GrappleMoveAngle))
        call KillTreeByCircle(GetUnitX(carried), GetUnitY(carried), 200)

        set carried = null
    endfunction

    private function LightningGrappleOnTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local integer steps = LoadInteger(HY, h, HY_KEY_REMAINING_STEPS) - 1
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local group g = null
        local group carriedGroup = LoadGroupHandle(HY, h, HY_KEY_CARRIED_GROUP)

        if steps < 1 or GetDistanceBetween(x, y, LoadReal(HY, h, HY_KEY_DEST_X), LoadReal(HY, h, HY_KEY_DEST_Y)) < 50 then
            set GrappleCaster = caster
            set GrappleDamage = LoadInteger(HY, h, HY_KEY_LEVEL) * 50 + 50
            set g = AllocationGroup(168)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, x, y, 275, Condition(function FilterLivingEnemyNonStructureNonWard))
            call GroupAddGroup(g, carriedGroup)
            call ForGroup(carriedGroup, function LightningGrappleImpactEnumUnit)
            call DeallocateGroup(g)
            call KillTreeByCircle(x, y, 200)
            call DestroyLightning(LoadLightningHandle(HY, h, HY_KEY_LIGHTNING))
            call DeallocateGroup(carriedGroup)
            call DestroyTimerAndFlushHT_HY(t)
        else
            set GrappleMoveAngle = angle
            call ForGroup(carriedGroup, function LightningGrappleMoveEnumUnit)
            call MoveLightning(LoadLightningHandle(HY, h, HY_KEY_LIGHTNING), true, x, y, LoadReal(HY, h, HY_KEY_DEST_X), LoadReal(HY, h, HY_KEY_DEST_Y))
            call SaveInteger(HY, h, HY_KEY_REMAINING_STEPS, steps)
        endif

        set caster = null
        set carriedGroup = null
        set g = null
        set t = null
    endfunction

    private function LightningGrappleHeroFilter takes nothing returns boolean
        return IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitDeath(GetFilterUnit()) == false
    endfunction

    function LightningGrappleOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real dx = GetSpellTargetX()
        local real dy = GetSpellTargetY()
        local real angle = AngleBetweenXY(sx, sy, dx, dy) * bj_DEGTORAD
        local group carriedGroup = AllocationGroup(169)
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)
        local lightning bolt
        local real maxDistance = 800 + 200 * GetUnitAbilityLevel(caster, GetSpellAbilityId()) + GetUnitCastRangeBonus(caster)
        local group enumGroup
        local unit first
        local real area = 350.

        if GetDistanceBetween(sx, sy, dx, dy) > maxDistance then
            set dx = sx + maxDistance * Cos(angle)
            set dy = sy + maxDistance * Sin(angle)
        endif

        set bolt = AddLightning("CLPB", true, sx, sy, dx, dy)
        call SetLightningColor(bolt, 0.75, 0.75, 1, 0.75)

        set enumGroup = AllocationGroup(2466)
        call GroupEnumUnitsInRange(enumGroup, sx, sy, area + MAX_UNIT_COLLISION, Condition(function LightningGrappleHeroFilter))
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call GroupRemoveUnit(enumGroup, first)
            if IsUnitType(first, UNIT_TYPE_HERO) and IsUnitInRangeXY(first, sx, sy, area) and UnitAlive(first) then
                call GroupAddUnit(carriedGroup, first)
                call UnitIncNoPathingCount(first)
            endif
        endloop
        call DeallocateGroup(enumGroup)

        call TimerStart(t, 0.03, true, function LightningGrappleOnTick)
        call SaveInteger(HY, h, HY_KEY_REMAINING_STEPS, R2I(GetDistanceBetween(sx, sy, dx, dy) / 40) + 1)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveGroupHandle(HY, h, HY_KEY_CARRIED_GROUP, carriedGroup)
        call SaveLightningHandle(HY, h, HY_KEY_LIGHTNING, bolt)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_DEST_X, dx)
        call SaveReal(HY, h, HY_KEY_DEST_Y, dy)

        set bolt = null
        set t = null
        set caster = null
        set carriedGroup = null
        set enumGroup = null
    endfunction

endscope
