scope Flux

    globals
        private constant integer HT_KEY_TARGET = 0
        private constant integer HT_KEY_CASTER = 1
        private constant integer HT_KEY_FX = 2
        private constant integer HT_KEY_TICKS = 0
        private constant integer HT_KEY_TICK_DAMAGE = 0
    endglobals

    private function OnCheckAllyFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        if UnitAlive(candidate) and IsUnitAlly(Temp__ArrayUnit[0], GetOwningPlayer(candidate)) and not IsUnitWard(candidate) and IsUnitType(candidate, UNIT_TYPE_STRUCTURE) == false and candidate != Temp__ArrayUnit[0] then
            call SaveBoolean(ObjectHashTable, 99999, 99999, false)
            set candidate = null
        endif
        set candidate = null
        return false
    endfunction

    private function OnTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer ticks = LoadInteger(ObjectHashTable, h, HT_KEY_TICKS)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET)
        if ticks == 120 or IsUnitDeath(target) then
            call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, HT_KEY_FX))
            call DestroyTimerAndFlushHT_P(tm)
            set tm = null
            set target = null
            return
        endif
        call SaveInteger(ObjectHashTable, h, HT_KEY_TICKS, ticks + 1)
        set Temp__ArrayUnit[0] = target
        call SaveBoolean(ObjectHashTable, 99999, 99999, true)
        call GroupEnumUnitsInArea(AK, GetWidgetX(target), GetWidgetY(target), 225, Condition(function OnCheckAllyFilter))
        if LoadBoolean(ObjectHashTable, 99999, 99999) then
            if GetUnitAbilityLevel(target, 'D027') == 0 then
                call UnitAddAbilityLevel1ToTimed(target, 'C027', 'D027', 6 - ticks * .05)
            endif
            if ticks / 10 == ticks / 10. then
                call UnitDamageTargetEx(LoadUnitHandle(ObjectHashTable, h, HT_KEY_CASTER), target, 1, LoadReal(ObjectHashTable, h, HT_KEY_TICK_DAMAGE))
            endif
        else
            call WHV(target, 'D027')
        endif
        set tm = null
        set target = null
    endfunction

    function FluxOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer h = GetHandleId(tm)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, target)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_CASTER, caster)
        call SaveEffectHandle(ObjectHashTable, h, HT_KEY_FX, AddSpecialEffectTarget("war3mapImported\\Flux3.mdx", target, "origin"))
        call SaveInteger(ObjectHashTable, h, HT_KEY_TICKS, 0)
        call SaveReal(ObjectHashTable, h, HT_KEY_TICK_DAMAGE, GetUnitAbilityLevel(caster, 'A2M1') * 7.5)
        call TimerStart(tm, .05, true, function OnTick)
        call UnitAddAbilityLevel1ToTimed(target, 'C027', 'D027', 6)
        set target = null
        set caster = null
        set tm = null
    endfunction

endscope
