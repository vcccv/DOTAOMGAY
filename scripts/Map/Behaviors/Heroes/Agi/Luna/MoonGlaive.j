scope MoonGlaive

    globals
        private constant integer MOON_GLAIVE_PASSIVE_ID = 'P098'
        private constant real BOUNCE_DAMAGE_RATIO = .65

        private constant integer HY_KEY_BOUNCES = 0
        private constant integer HY_KEY_DAMAGE = 0
        private constant integer HY_KEY_ATTACKER = 0
        private constant integer HY_KEY_HIT_GROUP = 1
        private constant integer HY_KEY_MISSILE_DUMMY = 45
    endglobals

    private function PickBounceTarget takes unit attacker, unit currentTarget, real range, group hitGroup returns unit
        local player ownerPlayer = GetOwningPlayer(attacker)
        local group g = AllocationGroup(213)
        local real x = GetUnitX(currentTarget)
        local real y = GetUnitY(currentTarget)
        local real distance
        local real minDistance = 9999.
        local unit newTarget = null
        local unit first = null

        call GroupEnumUnitsInRange(g, x, y, range + MAX_UNIT_COLLISION, null)
        call GroupRemoveUnit(g, currentTarget)

        loop
            set first = FirstOfGroup(g)
        exitwhen first == null
            call GroupRemoveUnit(g, first)

            if IsUnitEnemy(first, ownerPlayer) and UnitAlive(first) and not IsUnitInGroup(first, hitGroup) and IsUnitInRangeXY(first, x, y, range) and not IsUnitEthereal(first) and not IsUnitInvulnerable(first) and not IsUnitWard(first) and IsUnitVisibleToPlayer(first, ownerPlayer) then
                set distance = GetUnitDistanceEx(first, currentTarget)
                if distance < minDistance then
                    set minDistance = distance
                    set newTarget = first
                endif
            endif
        endloop

        call DeallocateGroup(g)
        set g = null

        set Temp__ArrayUnit[1] = newTarget
        set newTarget = null
        set first = null
        set ownerPlayer = null
        return Temp__ArrayUnit[1]
    endfunction

    function MoonGlaiveOnMissileHit takes nothing returns nothing
        local integer dummyH
        local trigger t
        local integer trigH
        local unit dummy = LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_MISSILE_DUMMY)
        local integer h = GetHandleId(dummy)
        local integer bouncesLeft = LoadInteger(HY, h, HY_KEY_BOUNCES) - 1
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local unit target = MissileHitTargetUnit
        local real damageValue = LoadReal(HY, h, HY_KEY_DAMAGE)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local real range = 500.
        local unit newTarget = null

        call FlushChildHashtable(HY, h)
        call UnitDamageTargetEx(attacker, target, 2, damageValue)

        if bouncesLeft > 0 then
            call GroupAddUnit(hitGroup, target)
            set newTarget = PickBounceTarget(attacker, target, range, hitGroup)

            if newTarget == null then
                call GroupClear(hitGroup)
                set newTarget = PickBounceTarget(attacker, target, range, hitGroup)
            endif

            if newTarget != null then
                set t = LaunchMissileDummyById(target, newTarget, 'h999', "MoonGlaiveOnMissileHit", 880, true, true)
                set trigH = GetHandleId(t)
                set dummyH = GetHandleId(LoadUnitHandle(HY, trigH, HY_KEY_MISSILE_DUMMY))
                call SaveInteger(HY, dummyH, HY_KEY_BOUNCES, bouncesLeft)
                call SaveReal(HY, dummyH, HY_KEY_DAMAGE, damageValue * BOUNCE_DAMAGE_RATIO)
                call SaveUnitHandle(HY, dummyH, HY_KEY_ATTACKER, attacker)
                call SaveGroupHandle(HY, dummyH, HY_KEY_HIT_GROUP, hitGroup)
                set t = null
            else
                call DeallocateGroup(hitGroup)
            endif
        else
            call DeallocateGroup(hitGroup)
        endif

        set attacker = null
        set target = null
        set dummy = null
        set newTarget = null
        set hitGroup = null
    endfunction

    private function LaunchMoonGlaive takes unit attacker, unit target, real damage returns nothing
        local group hitGroup = AllocationGroup(213)
        local integer dummyH
        local trigger t = null
        local integer trigH
        local real range = 500.
        local unit newTarget

        call GroupAddUnit(hitGroup, target)
        set newTarget = PickBounceTarget(attacker, target, range, hitGroup)

        if newTarget != null then
            set t = LaunchMissileDummyById(target, newTarget, 'h999', "MoonGlaiveOnMissileHit", 880, true, true)
            set trigH = GetHandleId(t)
            set dummyH = GetHandleId(LoadUnitHandle(HY, trigH, HY_KEY_MISSILE_DUMMY))
            call SaveInteger(HY, dummyH, HY_KEY_BOUNCES, GetUnitAbilityLevel(attacker, MOON_GLAIVE_PASSIVE_ID))
            call SaveReal(HY, dummyH, HY_KEY_DAMAGE, damage * BOUNCE_DAMAGE_RATIO)
            call SaveUnitHandle(HY, dummyH, HY_KEY_ATTACKER, attacker)
            call SaveGroupHandle(HY, dummyH, HY_KEY_HIT_GROUP, hitGroup)
            set t = null
        else
            call DeallocateGroup(hitGroup)
        endif

        set newTarget = null
        set hitGroup = null
    endfunction

    function MoonGlaiveOnAttackHit takes nothing returns nothing
        if not IsUnitBroken(DESource) and LoadBoolean(HY, EO, 11) == false and LoadBoolean(HY, EO, 12) == false and LoadBoolean(HY, EO, 14) then
            if GetUnitAbilityLevel(DESource, MOON_GLAIVE_PASSIVE_ID) > 0 then
                call LaunchMoonGlaive(DESource, DETarget, DEDamage)
            endif
        endif
    endfunction

    function MoonGlaiveOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("MoonGlaiveOnAttackHit", 0)
    endfunction

endscope
