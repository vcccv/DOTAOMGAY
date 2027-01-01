scope MortalStrike

    //***************************************************************************
    //*
    //*  致命一击
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_MORTAL_STRIKE = GetHeroSKillIndexBySlot(HERO_INDEX_SKELETON_KING, 3)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_CASTER_FX = 175
        private constant integer HY_KEY_TARGET_FX = 176
        private constant integer HY_KEY_GAINED_HP = 797
        private constant integer HY_KEY_DRAINED_HP = 798
    endglobals

    private function OnDrainTimer takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real gainedHp = LoadReal(HY, h, HY_KEY_GAINED_HP)
        local real drainedHp = LoadReal(HY, h, HY_KEY_DRAINED_HP)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            // 共享主动吸血期间禁用暴击标记
            call SaveInteger(HY, GetHandleId(caster), 4338, 2)
            call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'AOcr', true)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_CASTER_FX))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TARGET_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif gainedHp > 0 then
            call SaveInteger(HY, GetHandleId(caster), 4338, 2)
            call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'AOcr', true)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_CASTER_FX))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TARGET_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            if IsUnitDeath(caster) == false then
                call SetWidgetLife(caster, RMaxBJ(1, GetWidgetLife(caster) - gainedHp))
            endif
            if UnitAlive(target) then
                call SetWidgetLife(target, GetWidgetLife(target) + drainedHp)
            endif
        else
            set gainedHp = GetUnitState(target, UNIT_STATE_MAX_LIFE) * .2
            call SaveReal(HY, h, HY_KEY_DRAINED_HP, gainedHp * 1.)
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call SetWidgetLife(target, RMaxBJ(1, GetWidgetLife(target) - gainedHp))
            endif
            if gainedHp + GetWidgetLife(caster) > GetUnitState(caster, UNIT_STATE_MAX_LIFE) then
                set gainedHp = GetUnitState(caster, UNIT_STATE_MAX_LIFE) - GetWidgetLife(caster)
            endif
            if gainedHp == 0 then
                set gainedHp = .01
            endif
            call SetWidgetLife(caster, GetWidgetLife(caster) + gainedHp)
            call SaveReal(HY, h, HY_KEY_GAINED_HP, gainedHp * 1.)
        endif

        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function ApplyDrain takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        call TriggerRegisterTimerEvent(trig, .01, false)
        call TriggerRegisterTimerEvent(trig, 7, false)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnDrainTimer))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_GAINED_HP, 0)
        call SaveReal(HY, h, HY_KEY_DRAINED_HP, 0)
        call SaveEffectHandle(HY, h, HY_KEY_CASTER_FX, AddSpecialEffectTarget("war3mapImported\\MortalStrikeCaster.mdx", caster, "overhead"))
        call SaveEffectHandle(HY, h, HY_KEY_TARGET_FX, AddSpecialEffectTarget("war3mapImported\\MortalStrikeTarget.mdx", target, "overhead"))
        // 共享主动吸血期间禁用暴击标记
        call SaveInteger(HY, GetHandleId(caster), 4338, 1)
        call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'AOcr', false)

        set trig = null
        set caster = null
        set target = null
    endfunction

    function MortalStrikeOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, 'A2S0')

        if level == 1 then
            call UnitAddPermanentAbility(owner, 'Q251')
            call UnitMakeAbilityPermanent(owner, true, 'AOcr')
        endif
        call SetUnitAbilityLevel(owner, 'AOcr', level)

        set owner = null
    endfunction

    function MortalStrikeOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyDrain()
        endif
    endfunction

endscope
