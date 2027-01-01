scope ChainFrost

    globals
        private constant integer HY_KEY_INIT_CASTER = 0
        private constant integer HY_KEY_INIT_TARGET = 1
        private constant integer HY_KEY_INIT_LEVEL = 0
        private constant integer HY_KEY_INIT_ABIL_ID = 1
        private constant integer HY_KEY_IS_REFLECTED = 0

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_DUMMY_LEVEL = 6
        private constant integer HY_KEY_MAX_BOUNCES = 12
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_BOUNCE_COUNT = 233
        private constant integer HY_KEY_MISSILE = 374
        private constant integer HY_KEY_WAIT_TICKS = 720
    endglobals

    private function IsValidBounceTarget takes nothing returns boolean
        return IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit()) and (IsUnitCloaked(GetFilterUnit()) == false or IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(TempUnit))) and RFX(GetFilterUnit()) == false
    endfunction

    private function OnMoveUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit missile = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer bounceCount = LoadInteger(HY, h, HY_KEY_BOUNCE_COUNT)
        local integer maxBounces = LoadInteger(HY, h, HY_KEY_MAX_BOUNCES)
        local unit dummyCaster
        local group g
        local real angle
        local real x
        local real y
        local integer waitTicks = LoadInteger(HY, h, HY_KEY_WAIT_TICKS)
        if waitTicks > 0 then
            set waitTicks = waitTicks - 1
            call SaveInteger(HY, h, HY_KEY_WAIT_TICKS, waitTicks)
            set caster = null
            set trig = null
            set target = null
            set missile = null
            return false
        endif
        if GetDistanceBetween(GetUnitX(missile), GetUnitY(missile), GetUnitX(target), GetUnitY(target)) > 20 then
            set angle = AngleBetweenXY(GetUnitX(missile), GetUnitY(missile), GetUnitX(target), GetUnitY(target))
            call SetUnitFacing(missile, angle)
            set x = GetUnitX(missile) + 17 * Cos(angle * bj_DEGTORAD)
            set y = GetUnitY(missile) + 17 * Sin(angle * bj_DEGTORAD)
            call SetUnitX(missile, x)
            call SetUnitY(missile, y)
        else
            if IsUnitDeath(target) == false then
                if IsUnitMagicImmune(target) == false then
                    set dummyCaster = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
                    call UnitAddPermanentAbility(dummyCaster, 'A091')
                    call SetUnitAbilityLevel(dummyCaster, 'A091', LoadInteger(HY, h, HY_KEY_DUMMY_LEVEL))
                    if B0R(dummyCaster, target, 852226) then
                        call UnitAddAbilityToTimed(target, 'A3JM', 1, 4, 0)
                    endif
                endif
                if bounceCount == 1 and not LoadBoolean(HY, h, HY_KEY_IS_REFLECTED) then
                    if GetUnitAbilityLevel(target, 'A3E9') == 1 then
                        if UnitHasSpellShield(caster) == false then
                            call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
                            call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
                            call SaveInteger(OtherHashTable2, 'A3E9', 0, level)
                            if maxBounces > 100 then
                                call SaveInteger(OtherHashTable2, 'A3E9', 1, 'A08H')
                            else
                                call SaveInteger(OtherHashTable2, 'A3E9', 1, 'A05T')
                            endif
                            call ExecuteFunc("ChainFrostOnReflect")
                        else
                            call UnitRemoveSpellShield(caster)
                        endif
                    endif
                endif
            endif
            if bounceCount > maxBounces then
                call RemoveUnit(missile)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            else
                set g = AllocationGroup(355)
                set TempUnit = caster
                call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 600, Condition(function IsValidBounceTarget))
                call GroupRemoveUnit(g, target)
                set target = GroupPickRandomUnit(g)
                call DeallocateGroup(g)
                if target == null then
                    call RemoveUnit(missile)
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(trig)
                else
                    call SaveInteger(HY, h, HY_KEY_WAIT_TICKS, 10)
                    call SaveInteger(HY, h, HY_KEY_BOUNCE_COUNT, bounceCount + 1)
                    call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
                    if bounceCount > 60 then
                        call UnitAddPermanentAbility(missile, 'A3C9')
                    endif
                endif
            endif
        endif
        set trig = null
        set caster = null
        set target = null
        set missile = null
        set dummyCaster = null
        set g = null
        return false
    endfunction

    private function OnDelayedLaunch takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer th = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, th, HY_KEY_INIT_CASTER)
        local unit target = LoadUnitHandle(HY, th, HY_KEY_INIT_TARGET)
        local integer level = LoadInteger(HY, th, HY_KEY_INIT_LEVEL)
        local integer maxBounces = 10
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit missile
        local unit reflectDummy
        local integer dummyLevel = level
        if LoadInteger(HY, th, HY_KEY_INIT_ABIL_ID) == 'A08H' then
            set maxBounces = 99999
            set dummyLevel = 1 + GetUnitAbilityLevel(caster, 'A08H')
        endif
        set missile = CreateUnit(GetOwningPlayer(caster), 'e009', GetUnitX(caster), GetUnitY(caster), 0)
        if GetUnitTypeId(caster) == 'e00E' then
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))])
        else
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        endif
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missile)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_DUMMY_LEVEL, dummyLevel)
        call SaveInteger(HY, h, HY_KEY_BOUNCE_COUNT, 1)
        call SaveInteger(HY, h, HY_KEY_MAX_BOUNCES, maxBounces)
        call SaveInteger(HY, h, HY_KEY_WAIT_TICKS, 0)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerAddCondition(trig, Condition(function OnMoveUpdate))
        if LoadBoolean(HY, th, HY_KEY_IS_REFLECTED) then
            call SaveBoolean(HY, h, HY_KEY_IS_REFLECTED, true)
            set reflectDummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
            call UnitAddAbility(reflectDummy, 'A05T')
            call THV(reflectDummy, "thunderbolt", target)
            set reflectDummy = null
        endif
        call FlushChildHashtable(HY, th)
        call DestroyTimer(tm)
        set caster = null
        set target = null
        set missile = null
        set trig = null
        set tm = null
    endfunction

    function ChainFrostOnReflect takes nothing returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        call PlayLotusReflectEffect(LoadUnitHandle(OtherHashTable2, 'A3E9', 0))
        call TimerStart(tm, 0, false, function OnDelayedLaunch)
        call SaveUnitHandle(HY, h, HY_KEY_INIT_CASTER, LoadUnitHandle(OtherHashTable2, 'A3E9', 0))
        call SaveUnitHandle(HY, h, HY_KEY_INIT_TARGET, LoadUnitHandle(OtherHashTable2, 'A3E9', 1))
        call SaveInteger(HY, h, HY_KEY_INIT_LEVEL, LoadInteger(OtherHashTable2, 'A3E9', 0))
        call SaveInteger(HY, h, HY_KEY_INIT_ABIL_ID, LoadInteger(OtherHashTable2, 'A3E9', 1))
        call SaveBoolean(HY, h, HY_KEY_IS_REFLECTED, true)
        set tm = null
        call FlushChildHashtable(OtherHashTable2, 'A3E9')
    endfunction

    function ChainFrostOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        call TimerStart(tm, 0, false, function OnDelayedLaunch)
        call SaveUnitHandle(HY, h, HY_KEY_INIT_CASTER, GetTriggerUnit())
        call SaveUnitHandle(HY, h, HY_KEY_INIT_TARGET, GetSpellTargetUnit())
        call SaveInteger(HY, h, HY_KEY_INIT_LEVEL, GetUnitAbilityLevel(GetTriggerUnit(), 'A05T'))
        call SaveInteger(HY, h, HY_KEY_INIT_ABIL_ID, GetSpellAbilityId())
        set tm = null
    endfunction

endscope
