scope FrostBlast

    globals
        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_TIMER = 1
        private unit enumCaster
    endglobals

    // 死亡、到期和 BuffSystem 的负面驱散共用单体清理入口。
    private function OnDebuffExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        call DisableTrigger(trig)
        call RemoveSavedHandle(HY, GetHandleId(target), 'A07F')
        call DestroyTimer(LoadTimerHandle(HY, h, HY_KEY_TIMER))
        call UnitRemoveAbility(target, 'A30A')
        call UnitRemoveAbility(target, 'B30A')
        call ResetUnitVertexColor(target)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set target = null
        set trig = null
        return false
    endfunction

    private function ApplySlow takes unit target returns nothing
        local integer targetH = GetHandleId(target)
        local trigger trig = LoadTriggerHandle(HY, targetH, 'A07F')
        local integer h
        local timer timeout

        if trig == null then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            set timeout = CreateTimer()
            call SaveTriggerHandle(HY, targetH, 'A07F', trig)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveTimerHandle(HY, h, HY_KEY_TIMER, timeout)
            call TriggerRegisterTimerExpireEvent(trig, timeout)
            call TriggerRegisterDeathEvent(trig, target)
            call TriggerAddCondition(trig, Condition(function OnDebuffExpired))
        else
            set timeout = LoadTimerHandle(HY, GetHandleId(trig), HY_KEY_TIMER)
        endif
        call UnitAddPermanentAbility(target, 'A30A')
        call JFX(target)
        call TimerStart(timeout, 4., false, null)
        set timeout = null
        set trig = null
    endfunction

    private function IsValidTarget takes nothing returns boolean
        return IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(enumCaster)) and IsAliveNotStrucNotWard(GetFilterUnit()) and not IsUnitMagicImmune(GetFilterUnit())
    endfunction

    private function Apply takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A07F')
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local group g = AllocationGroup(240)
        local unit first

        call UnitDamageTargetEx(caster, target, 1, 50 * level)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\FrostNova\\FrostNovaTarget.mdl", target, "origin"))
        set enumCaster = caster
        call GroupEnumUnitsInArea(g, x, y, 200, Condition(function IsValidTarget))
        set enumCaster = null
        call GroupAddUnit(g, target)
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            call GroupRemoveUnit(g, first)
            call UnitDamageTargetEx(caster, first, 1, 50 + 25 * level)
            if UnitAlive(first) then
                call ApplySlow(first)
            endif
        endloop
        call DeallocateGroup(g)
        set g = null
        set target = null
        set caster = null
    endfunction

    function FrostBlastOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call Apply()
        endif
    endfunction

endscope
