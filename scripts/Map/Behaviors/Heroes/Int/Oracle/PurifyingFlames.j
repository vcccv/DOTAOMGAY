
scope PurifyingFlames

    globals
        constant integer SKILL_INDEX_PURIFYING_FLAMES = GetHeroSKillIndexBySlot(HERO_INDEX_ORACLE, 3)

        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_FX = 32
        private constant integer HY_KEY_TICKS = 34
    endglobals

    private function OnHealTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or ticks > 9 * 5 or LoadInteger(HY, GetHandleId(target), 'A2SG') == 0 then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call SaveInteger(HY, GetHandleId(target), 'A2SG', IMaxBJ(LoadInteger(HY, GetHandleId(target), 'A2SG') - 1, 0))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set ticks = ticks + 1
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
            if ModuloInteger(ticks, 5) == 0 then
                call SetWidgetLife(target, GetWidgetLife(target) + 11 * level)
            endif
        endif
        set trig = null
        set target = null
        return false
    endfunction

    private function ApplyPurifyingFlames takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A2SG')
        local real damage = level * 90
        local real magicResistFactor = .75
        call SaveInteger(HY, GetHandleId(target), 'A2SG', LoadInteger(HY, GetHandleId(target), 'A2SG') + 1)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterTimerEvent(trig, .2, true)
        call TriggerAddCondition(trig, Condition(function OnHealTick))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("war3mapImported\\DarkMending.mdx", target, "origin"))
        if IsUnitType(target, UNIT_TYPE_HERO) == false then
            set magicResistFactor = 1.
        endif
        // 对友军为非致命伤害
        if GetWidgetLife(target) <= damage * magicResistFactor and IsUnitAlly(target, GetOwningPlayer(caster)) then
            set damage = GetWidgetLife(target) / .75 - 10
        endif
        call UnitDamageTargetEx(caster, target, 1, damage)
        set trig = null
        set caster = null
        set target = null
    endfunction

    // 涤罪之焰
    function PurifyingFlamesOnSpellEffect takes nothing returns nothing
        if IsUnitEnemy(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) == false or not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyPurifyingFlames()
        endif
    endfunction

endscope
