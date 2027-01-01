
scope FalsePromise

    globals
        constant integer SKILL_INDEX_FALSE_PROMISE = GetHeroSKillIndexBySlot(HERO_INDEX_ORACLE, 4)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_SHORT_DURATION = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_TICKS = 25
        private constant integer HY_KEY_DAMAGE_COUNT = 34
        private constant integer HY_KEY_LOCKED_HP = 697
        private constant integer HY_KEY_HEAL_POOL = 808
        private constant integer HY_KEY_LAST_MAX_HP = 811
        private constant integer HY_KEY_DAMAGE_BASE = 20000
        private constant integer HY_KEY_ATTACKER_BASE = 22000
    endglobals

    private function OnPromiseTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer damagedCount = LoadInteger(HY, h, HY_KEY_DAMAGE_COUNT)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer i = 0
        local real lockedHp = LoadReal(HY, h, HY_KEY_LOCKED_HP)
        local real lastMaxHp = LoadReal(HY, h, HY_KEY_LAST_MAX_HP)
        local real curHp = GetWidgetLife(target)
        local real maxHp = GetUnitState(target, UNIT_STATE_MAX_LIFE)
        local real healPool = LoadReal(HY, h, HY_KEY_HEAL_POOL)
        local real healStep
        local real damage
        local boolean shortDuration = LoadBoolean(HY, h, HY_KEY_SHORT_DURATION)
        local integer duration = level + 6
        if shortDuration then
            set duration = duration - 2
        endif
        if ticks > duration * 50 or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call DisableTrigger(trig)
            call UnitRemoveAbility(target, 'A3KN')
            call UnitRemoveAbility(target, 'B3KN')
            if GetTriggerEventId() != EVENT_WIDGET_DEATH then
                set healPool = healPool * 2
                loop
                exitwhen i > damagedCount
                    set i = i + 1
                    set curHp = GetWidgetLife(target)
                    set healStep = RMinBJ(maxHp - curHp, healPool)
                    call SetWidgetLife(target, curHp + healStep)
                    set healPool = healPool - healStep
                    set damage = LoadReal(HY, h, HY_KEY_DAMAGE_BASE + i)
                    // 2485: 薄葬等免死标记，结算时保留至少 2 点生命
                    if LoadUnitHandle(HY, h, HY_KEY_ATTACKER_BASE + i) == caster or LoadInteger(HY, GetHandleId(target), 2485) == 1 then
                        if GetWidgetLife(target) <= damage + 2 then
                            set damage = GetWidgetLife(target) - 2
                        endif
                    endif
                    call UnitDamageTargetEx(LoadUnitHandle(HY, h, HY_KEY_ATTACKER_BASE + i), target, 6, damage)
                endloop
                set curHp = GetWidgetLife(target)
                set healStep = RMinBJ(maxHp - curHp, healPool)
                call SetWidgetLife(target, curHp + healStep)
                set healPool = healPool - healStep
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED and IsDamageValidForProcessing(GetEventDamage()) then
            set damagedCount = damagedCount + 1
            call SaveInteger(HY, h, HY_KEY_DAMAGE_COUNT, damagedCount)
            call SaveUnitHandle(HY, h, HY_KEY_ATTACKER_BASE + damagedCount, GetEventDamageSource())
            call SaveReal(HY, h, HY_KEY_DAMAGE_BASE + damagedCount, GetEventDamage() * 1.)
        elseif GetTriggerEventId() != EVENT_UNIT_DAMAGED and GetTriggerEventId() != EVENT_WIDGET_DEATH then
            set ticks = ticks + 1
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
            if maxHp != lastMaxHp then
                set lastMaxHp = maxHp
                set lockedHp = curHp
                call SaveReal(HY, h, HY_KEY_LOCKED_HP, lockedHp * 1.)
                call SaveReal(HY, h, HY_KEY_LAST_MAX_HP, lastMaxHp * 1.)
            endif
            if curHp > lockedHp then
                // 4298: 冰晶爆轰禁疗标记
                if LoadInteger(HY, GetHandleId(target), 4298) != 1 then
                    set healPool = healPool + curHp - lockedHp
                    call SaveReal(HY, h, HY_KEY_HEAL_POOL, healPool * 1.)
                else
                    call SetWidgetLife(target, curHp)
                endif
            endif
            call SetWidgetLife(target, lockedHp)
            call GBX(target)
        endif
        set trig = null
        set target = null
        set caster = null
        return false
    endfunction

    // 虚妄诺言
    function FalsePromiseOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer level = GetUnitAbilityLevel(caster, 'A2TF')
        call UnitAddPermanentAbility(target, 'A3KN')
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerAddCondition(trig, Condition(function OnPromiseTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_DAMAGE_COUNT, 0)
        call SaveInteger(HY, h, HY_KEY_TICKS, 0)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveBoolean(HY, h, HY_KEY_SHORT_DURATION, false)
        call SaveReal(HY, h, HY_KEY_HEAL_POOL, .0)
        call SaveReal(HY, h, HY_KEY_LOCKED_HP, GetWidgetLife(target) * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_MAX_HP, GetUnitState(target, UNIT_STATE_MAX_LIFE) * 1.)
        call GBX(target)
        set caster = null
        set target = null
        set trig = null
    endfunction

endscope
