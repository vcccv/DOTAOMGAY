scope StickyNapalm

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_REENTRANT_LOCK = 280
        // 保存在受影响单位句柄上，记录粘性燃油叠层与最后叠加时间
        private constant integer HY_KEY_STACK_COUNT = 281
        private constant integer HY_KEY_LAST_APPLY_TIME = 675
    endglobals

    private function OnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer count = LoadInteger(HY, GetHandleId(target), HY_KEY_STACK_COUNT)
        local boolean locked = LoadBoolean(HY, h, HY_KEY_REENTRANT_LOCK)
        local real damageValue = 0.5
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call SetUnitTurnSpeed(target, GetUnitDefaultTurnSpeed(target))
            call SaveInteger(HY, GetHandleId(target), HY_KEY_STACK_COUNT, 0)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call SetStickyNapalmStack(target, 0, 0)
        elseif count == 0 then
            call SetUnitTurnSpeed(target, GetUnitDefaultTurnSpeed(target))
            call SaveInteger(HY, GetHandleId(target), HY_KEY_STACK_COUNT, 0)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED and locked == false then
            if count > 0 and GetUnitAbilityLevel(GetEventDamageSource(), 'A1EL') > 0 and caster == GetEventDamageSource() and FK then
                call SaveBoolean(HY, h, HY_KEY_REENTRANT_LOCK, true)
                set damageValue = (3 + 5 * GetUnitAbilityLevel(caster, 'A1EL')) * count
                if BatriderFireflyDamaging then
                    set damageValue = damageValue * 0.5
                endif
                if IsHeroUnitId(GetUnitTypeId(target)) then
                    set damageValue = damageValue * 1
                endif
                if GetEventDamage() > 10 or BatriderFireflyDamaging then
                    call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\LordofFlameMissile\\LordofFlameMissile.mdl", target, "chest"))
                    call UnitDamageTargetEx(caster, target, 1, damageValue)
                endif
                call SaveBoolean(HY, h, HY_KEY_REENTRANT_LOCK, false)
            endif
        else
            call SetUnitTurnSpeed(target, GetUnitDefaultTurnSpeed(target) * .3)
        endif
        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function OnStackExpire takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real lastApplyTime = LoadReal(HY, GetHandleId(target), HY_KEY_LAST_APPLY_TIME)
        if GetGameTime() - lastApplyTime >= 8 then
            call SetUnitTurnSpeed(target, GetUnitDefaultTurnSpeed(target))
            call SaveInteger(HY, GetHandleId(target), HY_KEY_STACK_COUNT, 0)
            call SetStickyNapalmStack(target, 0, 0)
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)
        set t = null
        set target = null
        return false
    endfunction

    private function ApplyToEnumTarget takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetEnumUnit()
        local trigger t
        local integer h
        local integer level = GetUnitAbilityLevel(caster, 'A1EL')
        local integer count = IMinBJ(LoadInteger(HY, GetHandleId(target), HY_KEY_STACK_COUNT) + 1, 10)
        if IsUnitMagicImmune(target) then
            set caster = null
            set target = null
            return
        endif
        call SetStickyNapalmStack(target, level, count)
        call SaveInteger(HY, GetHandleId(target), HY_KEY_STACK_COUNT, count)
        call SaveReal(HY, GetHandleId(target), HY_KEY_LAST_APPLY_TIME, GetGameTime() * 1.)
        call SetUnitTurnSpeed(target, GetUnitDefaultTurnSpeed(target) * .3)
        if IsUnitType(target, UNIT_TYPE_HERO) then
            call AYX(GetOwningPlayer(caster), I2S(count) + "!", 2, target, .026, 50, 0, 255, 216)
        endif
        if count == 1 then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveBoolean(HY, h, HY_KEY_REENTRANT_LOCK, false)
            call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
            call TriggerRegisterDeathEvent(t, target)
            call TriggerRegisterTimerEvent(t, 1, true)
            call TriggerAddCondition(t, Condition(function OnEvent))
        endif
        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerRegisterTimerEvent(t, 8, false)
        call TriggerAddCondition(t, Condition(function OnStackExpire))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        set t = null
        set caster = null
        set target = null
    endfunction

    function StickyNapalmOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(305)
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local unit caster = GetTriggerUnit()
        local string sfx = "Objects\\Spawnmodels\\Undead\\UndeadBlood\\UndeadBloodGargoyle.mdl"
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, 375, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(g, function ApplyToEnumTarget)
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 2, x, y, 500)
        call DestroyEffect(AddSpecialEffect(sfx, x, y))
        call DestroyEffect(AddSpecialEffect(sfx, x, y + 130))
        call DestroyEffect(AddSpecialEffect(sfx, x, y - 130))
        call DestroyEffect(AddSpecialEffect(sfx, x + 130, y))
        call DestroyEffect(AddSpecialEffect(sfx, x + 130, y + 130))
        call DestroyEffect(AddSpecialEffect(sfx, x + 130, y - 130))
        call DestroyEffect(AddSpecialEffect(sfx, x - 130, y))
        call DestroyEffect(AddSpecialEffect(sfx, x - 130, y + 130))
        call DestroyEffect(AddSpecialEffect(sfx, x - 130, y - 130))
        call DeallocateGroup(g)
        set g = null
        set caster = null
    endfunction

    function StickyNapalmOnHeroInit takes nothing returns nothing
        local integer i
        // K2V~K5V 在 BuffSystem.j 的 SetStickyNapalmStack 中读取，故保留在 war3map.j 全局表
        set K2V[1] = 'A1XC'
        set K2V[2] = 'A1XB'
        set K2V[3] = 'A1X4'
        set K2V[4] = 'A1X5'
        set K2V[5] = 'A1X6'
        set K2V[6] = 'A1X7'
        set K2V[7] = 'A1XA'
        set K2V[8] = 'A1X8'
        set K2V[9] = 'A1X9'
        set K2V[10] = 'A1XD'
        set K3V[1] = 'A1XM'
        set K3V[2] = 'A1XE'
        set K3V[3] = 'A1XF'
        set K3V[4] = 'A1XG'
        set K3V[5] = 'A1XH'
        set K3V[6] = 'A1XI'
        set K3V[7] = 'A1XJ'
        set K3V[8] = 'A1XK'
        set K3V[9] = 'A1XN'
        set K3V[10] = 'A1XL'
        set K4V[1] = 'A1XO'
        set K4V[2] = 'A1XV'
        set K4V[3] = 'A1XW'
        set K4V[4] = 'A1XQ'
        set K4V[5] = 'A1XR'
        set K4V[6] = 'A1XS'
        set K4V[7] = 'A1XX'
        set K4V[8] = 'A1XT'
        set K4V[9] = 'A1XU'
        set K4V[10] = 'A1XP'
        set K5V[1] = 'A1XY'
        set K5V[2] = 'A1XZ'
        set K5V[3] = 'A1Y5'
        set K5V[4] = 'A1Y6'
        set K5V[5] = 'A1Y7'
        set K5V[6] = 'A1Y1'
        set K5V[7] = 'A1Y2'
        set K5V[8] = 'A1Y3'
        set K5V[9] = 'A1Y4'
        set K5V[10] = 'A1Y0'
        set i = 1
        loop
        exitwhen i > 10
            call AddAbilityIDToPreloadQueue(K2V[i])
            set i = i + 1
        endloop
        set i = 1
        loop
        exitwhen i > 10
            call AddAbilityIDToPreloadQueue(K3V[i])
            set i = i + 1
        endloop
        set i = 1
        loop
        exitwhen i > 10
            call AddAbilityIDToPreloadQueue(K4V[i])
            set i = i + 1
        endloop
        set i = 1
        loop
        exitwhen i > 10
            call AddAbilityIDToPreloadQueue(K5V[i])
            set i = i + 1
        endloop
    endfunction

endscope
