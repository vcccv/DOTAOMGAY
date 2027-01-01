scope TheSwarm

    globals
        constant integer SKILL_INDEX_SWARM = GetHeroSKillIndexBySlot(HERO_INDEX_WEAVER, 1)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_ARMOR_LOSS = 2
        private constant integer HY_KEY_ORIGIN_X = 6
        private constant integer HY_KEY_ORIGIN_Y = 7
        private constant integer HY_KEY_MAX_TICKS = 10
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_TARGET_X = 47
        private constant integer HY_KEY_TARGET_Y = 48
        private constant integer HY_KEY_ANGLE = 137
        private constant integer HY_KEY_BEETLE_BASE = 393
        private constant integer HY_KEY_ATTACHED_BASE = 511
        private constant integer HY_KEY_BEETLE_X_BASE = 549
        private constant integer HY_KEY_BEETLE_Y_BASE = 567
    endglobals

    private function OnBeetleUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit beetle = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer armorLoss = LoadInteger(HY, h, HY_KEY_ARMOR_LOSS)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call UnitAddStateBonus(target, armorLoss, UNIT_BONUS_ARMOR)
            // 4290 为蝗虫附着标记键
            call SaveInteger(HY, GetHandleId(target), 4290, 2)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            if GetTriggerUnit() == target then
                call KillUnit(beetle)
            endif
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == beetle then
                call UnitSubStateBonus(target, 1, UNIT_BONUS_ARMOR)
                call SaveInteger(HY, h, HY_KEY_ARMOR_LOSS, armorLoss + 1)
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\SkeletalMageMissile\\SkeletalMageMissile.mdl", target, "chest"))
            endif
        else
            call SetUnitX(beetle, GetUnitX(target) - 40)
            call SetUnitY(beetle, GetUnitY(target) - 40)
            if IsUnitCloaked(target) and IsUnitVisibleToPlayer(target, GetOwningPlayer(beetle)) == false then
                call KillUnit(beetle)
            elseif ModuloInteger(GetTriggerEvalCount(trig), 5) == 0 then
                call IssueTargetOrderById(beetle, 851983, target)
            endif
        endif
        set trig = null
        set beetle = null
        set target = null
        return false
    endfunction

    private function AttachBeetle takes unit beetle, unit target, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer unitTypeId = GetUnitTypeId(beetle)
        local player ownerPlayer = GetOwningPlayer(beetle)
        local real x = GetUnitX(beetle)
        local real y = GetUnitY(beetle)
        local real facing = GetUnitFacing(beetle)
        call KillUnit(beetle)
        set beetle = CreateUnit(ownerPlayer, unitTypeId, x, y, facing)
        call UnitRemoveAbility(beetle, 'Avul')
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, beetle)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerRegisterDeathEvent(trig, beetle)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnBeetleUpdate))
        call TriggerEvaluate(trig)
        call UnitApplyTimedLife(beetle, 'BTLF', 16)
        set trig = null
        set beetle = null
        set ownerPlayer = null
    endfunction

    private function TargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = FilterLivingEnemyNonStructureNonWard() and LoadInteger(HY, GetHandleId(candidate), 4290) != 1 and (IsUnitVisibleToPlayer(candidate, GetOwningPlayer(TempUnit)) or IsUnitCloaked(candidate) == false)
        set candidate = null
        return ok
    endfunction

    private function OnSwarmUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local group enumGroup
        local integer i = 1
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real x = LoadReal(HY, h, HY_KEY_ORIGIN_X)
        local real y = LoadReal(HY, h, HY_KEY_ORIGIN_Y)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local unit beetle
        local unit target
        set x = CoordinateX50(x + 18 * Cos(angle))
        set y = CoordinateY50(y + 18 * Sin(angle))
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, y * 1.)
        if GetTriggerEvalCount(trig) > LoadInteger(HY, h, HY_KEY_MAX_TICKS) then
            loop
                exitwhen i > 12
                if LoadBoolean(HY, h, HY_KEY_ATTACHED_BASE + i - 1) == false then
                    call KillUnit(LoadUnitHandle(HY, h, HY_KEY_BEETLE_BASE + i - 1))
                endif
                set i = i + 1
            endloop
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set enumGroup = AllocationGroup(418)
            set TempUnit = caster
            call GroupEnumUnitsInArea(enumGroup, x, y, 400, Condition(function TargetFilter))
            loop
                exitwhen i > 12
                if LoadBoolean(HY, h, HY_KEY_ATTACHED_BASE + i - 1) == false then
                    set beetle = LoadUnitHandle(HY, h, HY_KEY_BEETLE_BASE + i - 1)
                    set x = LoadReal(HY, h, HY_KEY_BEETLE_X_BASE + i - 1)
                    set y = LoadReal(HY, h, HY_KEY_BEETLE_Y_BASE + i - 1)
                    set x = CoordinateX50(x + 18 * Cos(angle))
                    set y = CoordinateY50(y + 18 * Sin(angle))
                    call SaveReal(HY, h, HY_KEY_BEETLE_X_BASE + i - 1, x * 1.)
                    call SaveReal(HY, h, HY_KEY_BEETLE_Y_BASE + i - 1, y * 1.)
                    call SetUnitX(beetle, x)
                    call SetUnitY(beetle, y)
                    set target = FirstOfGroup(enumGroup)
                    if target != null then
                        call GroupRemoveUnit(enumGroup, target)
                        // 4290 为蝗虫附着标记键
                        call SaveInteger(HY, GetHandleId(target), 4290, 1)
                        call SaveBoolean(HY, h, HY_KEY_ATTACHED_BASE + i - 1, true)
                        call AttachBeetle(beetle, target, LoadInteger(HY, h, HY_KEY_LEVEL))
                    endif
                endif
                set i = i + 1
            endloop
            call DeallocateGroup(enumGroup)
            set enumGroup = null
            set beetle = null
            set target = null
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    function SwarmOnSpellEffect takes nothing returns nothing
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real angle = AngleBetweenXY(x, y, tx, ty) * bj_DEGTORAD
        local unit beetle
        local real targetX = CoordinateX50(x + 3000 * Cos(angle))
        local real targetY = CoordinateY50(y + 3000 * Sin(angle))
        local integer i = 1
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer level = GetUnitAbilityLevel(caster, 'A1QW')
        local integer beetleTypeId
        local real range = 3000 + GetUnitCastRangeBonus(caster)
        if level == 1 then
            set beetleTypeId = 'u01K'
        elseif level == 2 then
            set beetleTypeId = 'u01H'
        elseif level == 3 then
            set beetleTypeId = 'u01J'
        elseif level == 4 then
            set beetleTypeId = 'u01L'
        endif
        loop
            exitwhen i > 12
            set beetle = CreateUnit(GetOwningPlayer(caster), beetleTypeId, x + GetRandomInt(-300, 300), y + GetRandomInt(-300, 300), angle * bj_RADTODEG)
            call SaveUnitHandle(HY, h, HY_KEY_BEETLE_BASE + i - 1, beetle)
            call SaveBoolean(HY, h, HY_KEY_ATTACHED_BASE + i - 1, false)
            call SaveReal(HY, h, HY_KEY_BEETLE_X_BASE + i - 1, GetUnitX(beetle) * 1.)
            call SaveReal(HY, h, HY_KEY_BEETLE_Y_BASE + i - 1, GetUnitY(beetle) * 1.)
            call UnitAddAbility(beetle, 'Aloc')
            call UnitAddAbility(beetle, 'Abun')
            set i = i + 1
        endloop
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerAddCondition(trig, Condition(function OnSwarmUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, y * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_X, targetX * 1.)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, targetY * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_MAX_TICKS, R2I(range / 18))
        set caster = null
        set beetle = null
        set trig = null
    endfunction

    function TheSwarmOnHeroInit takes nothing returns nothing
        call PreloadUnit('u01K')
        call PreloadUnit('u01H')
        call PreloadUnit('u01J')
        call PreloadUnit('u01L')
    endfunction

endscope
