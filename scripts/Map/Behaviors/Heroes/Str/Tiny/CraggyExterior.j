scope CraggyExterior

    //***************************************************************************
    //*
    //*  崎岖外表
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_CRAGGY_EXTERIOR = GetHeroSKillIndexBySlot(HERO_INDEX_TINY, 3)

        private constant integer HY_KEY_OWNER = 0
    endglobals

    private function OnAttacked takes nothing returns boolean
        local unit owner
        local unit attacker
        local integer level

        if GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if IsAutocastOrb(GetSpellAbilityId()) and GetSpellTargetUnit() == LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_OWNER) then
                set attacker = GetSpellTargetUnit()
                set owner = GetTriggerUnit()
            else
                return false
            endif
        else
            set owner = GetTriggerUnit()
            set attacker = GetAttacker()
        endif

        set level = GetUnitAbilityLevel(owner, 'A19Q')
        if level > 0 and not IsUnitBroken(owner) and IsAliveNotStrucNotWard(attacker) and GetUnitDistanceEx(owner, attacker) < 500 and GetUnitPseudoRandom(owner, 'A19Q', 15) then
            call UnitDamageTargetEx(owner, attacker, 1, 25 + 25 * level)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\RockBoltMissile\\RockBoltMissile.mdl", attacker, "origin"))
            call CommonUnitAddStun(attacker, 1.1 + .1 * level, false)
        endif

        set owner = null
        set attacker = null
        return false
    endfunction

    function CraggyExteriorOnReapply takes nothing returns nothing
        call UnitAddStateBonus(GetTriggerUnit(), 1, UNIT_BONUS_ARMOR)
    endfunction

    function CraggyExteriorOnLearn takes nothing returns nothing
        local trigger trig
        local unit owner = GetTriggerUnit()

        if GetUnitAbilityLevel(owner, 'A19Q') == 1 then
            set trig = CreateTrigger()
            call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_ATTACKED)
            call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SPELL_EFFECT)
            call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_OWNER, owner)
            call TriggerAddCondition(trig, Condition(function OnAttacked))
            call UnitAddStateBonus(owner, 1, UNIT_BONUS_ARMOR)
            set trig = null
        endif
        call UnitAddStateBonus(owner, 1, UNIT_BONUS_ARMOR)

        set owner = null
    endfunction

endscope
