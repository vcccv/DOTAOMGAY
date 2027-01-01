scope FiendsGrip

    //***************************************************************************
    //*
    //*  恶魔的掌握
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_FIEND_GRIP = GetHeroSKillIndexBySlot(HERO_INDEX_BANE_ELEMENTAL, 4)

        private constant integer FIENDS_GRIP_SCEPTER_ID = 'A1D9'
        private constant integer NIGHTMARE_ABILITY_ID = 'A04Y'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_FOG = 42
    endglobals

    // 神杖魔爪施法期间遭到敌方英雄普攻时反手对攻击者施加 2 级噩梦
    private function HandleAttackedWhileChanneling takes unit attacker, unit owner returns nothing
        local unit dummy

        if LoadBoolean(ObjectHashTable, GetHandleId(owner), 'Grip') then
            if IsUnitType(attacker, UNIT_TYPE_HERO) and IsUnitEnemy(attacker, GetOwningPlayer(owner)) then
                set dummy = CreateUnit(GetOwningPlayer(attacker), 'e00E', GetUnitX(owner), GetUnitY(owner), 0)
                call UnitAddPermanentAbility(dummy, NIGHTMARE_ABILITY_ID)
                call SetUnitAbilityLevel(dummy, NIGHTMARE_ABILITY_ID, 2)
                call IssueTargetOrderById(dummy, 852227, attacker)
                set dummy = null
            endif
        endif
    endfunction

    function FiendsGripOnAttacked takes nothing returns nothing
        call HandleAttackedWhileChanneling(DESource, DETarget)
    endfunction

    function FiendsGripOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("FiendsGripOnAttacked", -1)
    endfunction

    private function OnChannelUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local fogmodifier fm = LoadFogModifierHandle(HY, h, HY_KEY_FOG)
        local real drainedMana
        local integer maxTicks = 6

        if GetUnitAbilityLevel(caster, FIENDS_GRIP_SCEPTER_ID) > 0 then
            set maxTicks = 8
        endif

        if GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST then
            call FogModifierStop(fm)
            call DestroyFogModifier(fm)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call SaveBoolean(ObjectHashTable, GetHandleId(caster), 'Grip', false)
            // FIX 清除魔爪真视共享
            call FIX(target)
        elseif GetTriggerEvalCount(trig) > maxTicks or (GetTriggerEvalCount(trig) == 1 and GetUnitAbilityLevel(target, 'A3E9') == 1) then
            call FogModifierStop(fm)
            call DestroyFogModifier(fm)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call EXStopUnit(caster)
            call SaveBoolean(ObjectHashTable, GetHandleId(caster), 'Grip', false)
            call FIX(target)
        else
            if GetUnitAbilityLevel(caster, FIENDS_GRIP_SCEPTER_ID) > 0 then
                set drainedMana = RMinBJ(.1 * GetUnitState(target, UNIT_STATE_MAX_MANA), GetUnitState(target, UNIT_STATE_MANA))
            else
                set drainedMana = RMinBJ(.05 * GetUnitState(target, UNIT_STATE_MAX_MANA), GetUnitState(target, UNIT_STATE_MANA))
            endif
            if drainedMana > 0 then
                call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) + drainedMana)
                call SetUnitState(target, UNIT_STATE_MANA, GetUnitState(target, UNIT_STATE_MANA) - drainedMana)
            endif
            if not IsUnitDeath(target) and GetUnitAbilityLevel(target, 'Bdet') == 0 then
                // FAX 附加魔爪真视共享
                call FAX(caster, target)
            endif
        endif

        set trig = null
        set caster = null
        set target = null
        set fm = null
        return false
    endfunction

    private function StartChannel takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local fogmodifier fm = CreateFogModifierRadius(GetOwningPlayer(caster), FOG_OF_WAR_VISIBLE, GetUnitX(target), GetUnitY(target), 350, true, true)

        call FogModifierStart(fm)
        call UnitRemoveAbility(target, 'B02F')
        call UnitRemoveAbility(target, 'BUsp')
        call UnitRemoveAbility(target, 'Bust')

        call TriggerRegisterTimerEvent(trig, 1, true)
        call TriggerRegisterTimerEvent(trig, .1, false)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerAddCondition(trig, Condition(function OnChannelUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveFogModifierHandle(HY, h, HY_KEY_FOG, fm)
        call SaveBoolean(ObjectHashTable, GetHandleId(caster), 'Grip', GetUnitAbilityLevel(caster, FIENDS_GRIP_SCEPTER_ID) > 0)
        call FAX(caster, target)

        set caster = null
        set target = null
        set trig = null
        set fm = null
    endfunction

    function FiendGripOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartChannel()
        endif
    endfunction

endscope
