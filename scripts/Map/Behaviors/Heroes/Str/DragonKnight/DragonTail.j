scope DragonTail

    //***************************************************************************
    //*
    //*  神龙摆尾
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_DRAGON_TAIL = GetHeroSKillIndexBySlot(HERO_INDEX_DRAGON_KNIGHT, 2)

        private constant integer HY_KEY_DUMMY = 0
        private constant integer HY_KEY_CASTER = 1
        private constant integer HY_KEY_LEVEL_REAL = 0
    endglobals

    function DragonTailSyncLevel takes unit owner returns nothing
        local integer level = GetUnitAbilityLevel(owner, 'A2AI')

        call SetUnitAbilityLevel(owner, 'A0AR', level)
    endfunction

    function DragonTailOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, 'A2AI')

        if level == 1 then
            call UnitAddPermanentAbility(owner, 'A0AR')
        endif
        call DragonTailSyncLevel(owner)
        set owner = null
    endfunction

    private function OnMissileHit takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)

        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == LoadUnitHandle(HY, h, HY_KEY_DUMMY) then
                call CommonUnitAddStun(GetTriggerUnit(), LoadReal(HY, h, HY_KEY_LEVEL_REAL) * .25 + 2.25, false)
                call UnitDamageTargetEx(LoadUnitHandle(HY, h, HY_KEY_CASTER), GetTriggerUnit(), 1, 25 * LoadReal(HY, h, HY_KEY_LEVEL_REAL))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        return false
    endfunction

    private function Launch takes nothing returns nothing
        local trigger trig
        local integer h
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)

        call UnitAddAbility(dummy, 'A42F')
        if IssueTargetOrderById(dummy, 852095, target) then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, 3.5, false)
            call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
            call TriggerAddCondition(trig, Condition(function OnMissileHit))
            call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveReal(HY, h, HY_KEY_LEVEL_REAL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
            set trig = null
        endif

        set dummy = null
        set caster = null
        set target = null
    endfunction

    function DragonTailOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer unitTypeId = GetUnitTypeId(caster)

        if unitTypeId == 'H00G' or unitTypeId == 'H00F' or unitTypeId == 'H00E' then
            call SetUnitAnimation(caster, "stand")
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Defend\\DefendCaster.mdl", caster, "head"))
        elseif unitTypeId == 'Hlgr' then
            call SetUnitAnimation(caster, "stand defend")
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Defend\\DefendCaster.mdl", caster, "origin"))
        endif
        set caster = null

        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call Launch()
        endif
    endfunction

endscope
