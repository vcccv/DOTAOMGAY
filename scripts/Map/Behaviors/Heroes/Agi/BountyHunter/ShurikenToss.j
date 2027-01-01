scope ShurikenToss

    globals
        private constant integer SHURIKEN_TOSS_ABILITY_ID = 'A004'
        private constant integer HT_KEY_BOUNCE_CASTER = 'A004' + 1
        private constant integer HT_KEY_SAVED_LEVEL = 'A005'
        private constant integer LOTUS_ORB_ABILITY_ID = 'A3E9'
    endglobals

    function ShurikenTossOnMissileHit takes nothing returns nothing
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local group hitGroup
        local group searchGroup
        local unit nextTarget
        local integer bouncesLeft
        local real damageValue = .0
        local integer level
        local boolean isBounce = false
        local integer h

        if LoadUnitHandle(ObjectHashTable, GetHandleId(caster), HT_KEY_BOUNCE_CASTER) != null then
            set caster = LoadUnitHandle(ObjectHashTable, GetHandleId(caster), HT_KEY_BOUNCE_CASTER)
            set isBounce = true
            call RemoveSavedHandle(ObjectHashTable, GetHandleId(TempUnit), HT_KEY_BOUNCE_CASTER)
        endif
        set h = GetHandleId(caster)
        set hitGroup = LoadGroupHandle(ObjectHashTable, h, SHURIKEN_TOSS_ABILITY_ID)
        set bouncesLeft = LoadInteger(ObjectHashTable, h, SHURIKEN_TOSS_ABILITY_ID)
        set level = LoadInteger(ObjectHashTable, h, HT_KEY_SAVED_LEVEL)

        call TDV(target)
        call GroupAddUnit(hitGroup, target)
        if isBounce then
            set damageValue = 25 + 50 * level
        else
            set damageValue = 75 * (level + 1)
        endif
        call UnitDamageTargetEx(caster, target, 1, damageValue)

        if GetUnitAbilityLevel(target, LOTUS_ORB_ABILITY_ID) == 1 and LoadBoolean(ObjectHashTable, h, SHURIKEN_TOSS_ABILITY_ID) == false then
            if IsUnitMagicImmune(caster) == false and not IsUnitDummy(caster) then
                call SaveUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0, target)
                call SaveUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 1, caster)
                call SaveInteger(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0, level)
                call ExecuteFunc("ShurikenTossOnLotusReflect")
            endif
        endif

        if bouncesLeft > 0 then
            set searchGroup = AllocationGroup(134)
            set TempUnit = caster
            call GroupEnumUnitsInArea(searchGroup, GetUnitX(target), GetUnitY(target), 425, Condition(function DSX))
            call GroupRemoveGroup(hitGroup, searchGroup)
            set nextTarget = FirstOfGroup(searchGroup)
            if nextTarget != null then
                call LaunchMissileDummyById(target, nextTarget, 'h02K', "ShurikenTossOnMissileHit", 1000, true, true)
                call SaveUnitHandle(ObjectHashTable, GetHandleId(target), HT_KEY_BOUNCE_CASTER, caster)
                call SaveInteger(ObjectHashTable, h, SHURIKEN_TOSS_ABILITY_ID, bouncesLeft - 1)
            else
                call DeallocateGroup(hitGroup)
                call RemoveSavedInteger(ObjectHashTable, h, SHURIKEN_TOSS_ABILITY_ID)
                call RemoveSavedHandle(ObjectHashTable, h, SHURIKEN_TOSS_ABILITY_ID)
                call RemoveSavedBoolean(ObjectHashTable, h, SHURIKEN_TOSS_ABILITY_ID)
                call RemoveSavedInteger(ObjectHashTable, h, HT_KEY_SAVED_LEVEL)
            endif
            call DeallocateGroup(searchGroup)
            set searchGroup = null
        else
            call DeallocateGroup(hitGroup)
            call RemoveSavedInteger(ObjectHashTable, h, SHURIKEN_TOSS_ABILITY_ID)
            call RemoveSavedHandle(ObjectHashTable, h, SHURIKEN_TOSS_ABILITY_ID)
            call RemoveSavedBoolean(ObjectHashTable, h, SHURIKEN_TOSS_ABILITY_ID)
            call RemoveSavedInteger(ObjectHashTable, h, HT_KEY_SAVED_LEVEL)
        endif

        set caster = null
        set target = null
        set nextTarget = null
        set hitGroup = null
        set searchGroup = null
    endfunction

    function ShurikenTossOnLotusReflect takes nothing returns nothing
        local unit reflector = LoadUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0)
        local unit target = LoadUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 1)
        local integer level = LoadInteger(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0)

        call PlayLotusReflectEffect(reflector)
        if UnitHasSpellShield(target) == false then
            call LaunchMissileDummyById(reflector, target, 'h02K', "ShurikenTossOnMissileHit", 1000, true, true)
            call SaveInteger(ObjectHashTable, GetHandleId(reflector), SHURIKEN_TOSS_ABILITY_ID, level - 1)
            call SaveInteger(ObjectHashTable, GetHandleId(reflector), HT_KEY_SAVED_LEVEL, level)
            call SaveGroupHandle(ObjectHashTable, GetHandleId(reflector), SHURIKEN_TOSS_ABILITY_ID, AllocationGroup(135))
            call SaveBoolean(ObjectHashTable, GetHandleId(reflector), SHURIKEN_TOSS_ABILITY_ID, true)
        else
            call UnitRemoveSpellShield(target)
        endif
        call FlushChildHashtable(OtherHashTable2, LOTUS_ORB_ABILITY_ID)

        set reflector = null
        set target = null
    endfunction

    function ShurikenTossOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, SHURIKEN_TOSS_ABILITY_ID)

        if not UnitHasSpellShield(target) then
            call LaunchMissileDummyById(caster, target, 'h02K', "ShurikenTossOnMissileHit", 1000, true, true)
            call SaveInteger(ObjectHashTable, GetHandleId(caster), SHURIKEN_TOSS_ABILITY_ID, level - 1)
            call SaveGroupHandle(ObjectHashTable, GetHandleId(caster), SHURIKEN_TOSS_ABILITY_ID, AllocationGroup(136))
            call SaveInteger(ObjectHashTable, GetHandleId(caster), HT_KEY_SAVED_LEVEL, level)
        endif

        set caster = null
        set target = null
    endfunction

endscope
