scope ViscousNasalGoo

    globals
        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_TARGET_HANDLE = 0
        private constant integer HY_KEY_GOO_LEVEL = 'GooL'
        private constant integer HY_KEY_GOO_REFLECTABLE = 'GooR'
    endglobals

    private function OnStackExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer targetH = LoadInteger(HY, h, HY_KEY_TARGET_HANDLE)
        local integer armorDebuffId = LoadInteger(HY, targetH, 'A0Fw')
        call RemoveSavedHandle(HY, targetH, 'A0FW')
        call RemoveSavedInteger(HY, targetH, 'A0FW')
        call RemoveSavedInteger(HY, targetH, 'A0Fw')
        if GetHandleId(target) != 0 then
            call UnitRemoveAbility(target, armorDebuffId)
            call UnitRemoveAbility(target, 'B37Y')
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)
        set tm = null
        set target = null
    endfunction

    private function LaunchGoo takes unit caster, unit target, integer level, boolean canReflect returns nothing
        local trigger missile = LaunchMissileDummyById(caster, target, 'h01K', "ViscousNasalGooOnMissileHit", 1000, true, true)
        local integer h = GetHandleId(missile)
        call SaveInteger(HY, h, HY_KEY_GOO_LEVEL, level)
        call SaveBoolean(HY, h, HY_KEY_GOO_REFLECTABLE, canReflect)
        set missile = null
    endfunction

    function ViscousNasalGooOnMissileHit takes nothing returns nothing
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local integer h = GetHandleId(GetTriggeringTrigger())
        local integer level = LoadInteger(HY, h, HY_KEY_GOO_LEVEL)
        local integer slowAbilId
        local integer armorAbilId
        local integer stacks
        local timer tm
        local integer targetH = GetHandleId(target)
        set slowAbilId = 'A37U' - 1 + level
        set armorAbilId = 'A3F0' + 4 * (level - 1) - 1
        if GetUnitAbilityLevel(target, 'B37Y') == 0 then
            set stacks = 0
        else
            set stacks = LoadInteger(HY, targetH, 'A0FW')
        endif
        if level > 0 then
            if stacks > 0 then
                call UnitRemoveAbility(target, 'A37U')
                call UnitRemoveAbility(target, 'A37V')
                call UnitRemoveAbility(target, 'A37W')
                call UnitRemoveAbility(target, 'A37X')
                call UnitRemoveAbility(target, LoadInteger(HY, targetH, 'A0Fw'))
                call UnitRemoveAbility(target, 'B37Y')
            endif
            if HaveSavedHandle(HY, targetH, 'A0FW') then
                set tm = LoadTimerHandle(HY, targetH, 'A0FW')
            else
                set tm = CreateTimer()
                call SaveTimerHandle(HY, targetH, 'A0FW', tm)
                call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_TARGET, target)
                call SaveInteger(HY, GetHandleId(tm), HY_KEY_TARGET_HANDLE, targetH)
            endif
            call SaveInteger(HY, targetH, 'A0FW', IMinBJ(4, stacks + 1))
            call TimerStart(tm, 5., false, function OnStackExpired)
            set tm = null
            set armorAbilId = armorAbilId + IMinBJ(4, stacks + 1)
            call UnitAddPermanentAbility(target, armorAbilId)
            call SaveInteger(HY, targetH, 'A0Fw', armorAbilId)
            call UnitAddAbilityToTimed(target, slowAbilId, stacks + 1, 5, 0)
        endif
        // 只有原始单体鼻液能反弹。神杖群发和反弹弹道均不再触发清莲。
        if LoadBoolean(HY, h, HY_KEY_GOO_REFLECTABLE) and GetUnitAbilityLevel(target, 'A3E9') == 1 and not IsUnitMagicImmune(caster) then
            if UnitHasSpellShield(caster) == false then
                call LaunchGoo(target, caster, level, false)
            else
                call UnitRemoveSpellShield(caster)
            endif
        endif
        set tm = null
        set caster = null
        set target = null
    endfunction

    function ViscousNasalGooOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call LaunchGoo(GetTriggerUnit(), GetSpellTargetUnit(), GetUnitAbilityLevel(GetTriggerUnit(), 'A0FW'), true)
        endif
    endfunction

    function ViscousNasalGooUpgradedOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(138)
        local unit candidate
        set TempUnit = GetTriggerUnit()
        call GroupEnumUnitsInArea(g, GetUnitX(TempUnit), GetUnitY(TempUnit), 700, Condition(function FilterLivingEnemyNotMagicImmune))
        loop
            set candidate = FirstOfGroup(g)
        exitwhen candidate == null
            call LaunchGoo(GetTriggerUnit(), candidate, GetUnitAbilityLevel(GetTriggerUnit(), 'A3OD'), false)
            call GroupRemoveUnit(g, candidate)
        endloop
        call DeallocateGroup(g)
        set g = null
        set candidate = null
    endfunction

endscope
