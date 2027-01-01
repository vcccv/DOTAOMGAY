scope ChaosBolt

    //***************************************************************************
    //*
    //*  混乱之箭
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_CHAOS_BOLT = GetHeroSKillIndexBySlot(HERO_INDEX_CHAOS_KNIGHT, 1)

        private constant integer HT_KEY_DUMMY = 0
        private constant integer HT_KEY_CASTER = 1
        private constant integer HT_KEY_TARGET = 2
        private constant integer HT_KEY_STUN_DUR = 0
        private constant integer HT_KEY_DAMAGE = 1
        private constant integer HT_KEY_LEVEL = 1
        private constant integer HT_KEY_IS_REFLECTED = 0
    endglobals

    private function OnMissileHit takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local texttag tag
        local unit caster
        local unit target
        local real stunDur
        local real damage

        if GetTriggerEventId() != EVENT_UNIT_DAMAGED then
            call FlushChildHashtable(ObjectHashTable, h)
            call DestroyTrigger(trig)
        elseif GetEventDamageSource() == LoadUnitHandle(ObjectHashTable, h, HT_KEY_DUMMY) then
            call DisableTrigger(trig)
            set tag = CreateTextTag()
            set damage = LoadReal(ObjectHashTable, h, HT_KEY_DAMAGE)
            set stunDur = LoadReal(ObjectHashTable, h, HT_KEY_STUN_DUR)
            set caster = LoadUnitHandle(ObjectHashTable, h, HT_KEY_CASTER)
            set target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET)

            if GetUnitAbilityLevel(target, 'A3E9') == 1 and IsUnitMagicImmune(caster) == false and GetUnitAbilityLevel(caster, 'Aloc') == 0 then
                if LoadBoolean(ObjectHashTable, h, HT_KEY_IS_REFLECTED) == false then
                    call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
                    call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
                    call SaveInteger(OtherHashTable2, 'A3E9', 0, LoadInteger(ObjectHashTable, h, HT_KEY_LEVEL))
                    call ExecuteFunc("ChaosBoltOnEchoShellReflect")
                endif
            endif

            call CommonUnitAddStun(target, stunDur, false)
            call SetTextTagText(tag, "+" + I2S(R2I(damage)), .025)
            call SetTextTagPosUnit(tag, target, 10)
            call SetTextTagColor(tag, 255, 0, 0, 255)
            call SetTextTagVelocity(tag, 0, .0355)
            call SetTextTagFadepoint(tag, 2)
            call SetTextTagPermanent(tag, false)
            call SetTextTagLifespan(tag, 2)
            call CommonTextTag(R2SW(stunDur, 1, 1), stunDur, target, .03, 127, 127, 255, 255)
            call UnitDamageTargetEx(caster, target, 1, damage)
            call FlushChildHashtable(ObjectHashTable, h)
            call DestroyTrigger(trig)

            set tag = null
            set caster = null
            set target = null
        endif

        set trig = null
        return false
    endfunction

    private function Launch takes unit caster, unit target, integer level, boolean isReflected returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetWidgetX(caster), GetWidgetY(caster), 0)
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real stunDur = GetRandomInt(25 + 50 * level, 100 + 50 * level) * 1. / 100.
        local real damage = (175 + 25 * level) * 1. - 15.625 * R2I(RAbsBJ((25 + 50 * level) * 1. / 100. - stunDur) * 10)

        call SaveReal(ObjectHashTable, h, HT_KEY_DAMAGE, damage)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_DUMMY, dummy)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_CASTER, caster)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, target)
        call SaveReal(ObjectHashTable, h, HT_KEY_STUN_DUR, stunDur)
        call SaveInteger(ObjectHashTable, h, HT_KEY_LEVEL, level)
        call SaveBoolean(ObjectHashTable, h, HT_KEY_IS_REFLECTED, isReflected)

        call TriggerRegisterTimerEvent(trig, 10, false)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnMissileHit))

        call UnitAddAbility(dummy, 'A04U')
        call IssueTargetOrderById(dummy, 852095, target)

        set trig = null
        set dummy = null
    endfunction

    function ChaosBoltOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        if not UnitHasSpellShield(target) then
            call Launch(caster, target, GetUnitAbilityLevel(caster, 'A055') + GetUnitAbilityLevel(caster, 'QB00'), false)
        endif

        set caster = null
        set target = null
    endfunction

    function ChaosBoltOnEchoShellReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)

        call PlayLotusReflectEffect(caster)
        if UnitHasSpellShield(target) == false then
            call Launch(caster, target, LoadInteger(OtherHashTable2, 'A3E9', 0), true)
        else
            call UnitRemoveSpellShield(target)
        endif
        call FlushChildHashtable(OtherHashTable2, 'A3E9')

        set caster = null
        set target = null
    endfunction

endscope
