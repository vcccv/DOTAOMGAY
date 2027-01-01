scope Overload

    //***************************************************************************
    //*
    //*  超负荷
    //*
    //***************************************************************************
    globals
        private unit OverloadCaster
        private real OverloadDamage

        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_RIGHT_HAND_FX = 200
        private constant integer HY_KEY_LEFT_HAND_FX = 201
        private constant integer HY_KEY_ATTACK_TRIGGER = 202
        private constant integer HY_KEY_CHARGE_STATE = 4264
    endglobals

    private function OverloadSplashEnumUnit takes nothing returns nothing
        local unit target = GetEnumUnit()

        call UnitDamageTargetEx(OverloadCaster, target, 1, OverloadDamage)
        call UnitAddAbilityToTimed(target, 'A335', 1, 0.6, 'B08B')

        set target = null
    endfunction

    private function TriggerOverloadDischarge takes unit owner, unit target returns nothing
        local integer ownerHandle = GetHandleId(owner)
        local group g = AllocationGroup(165)

        call DestroyEffect(LoadEffectHandle(HY, ownerHandle, HY_KEY_RIGHT_HAND_FX))
        call DestroyEffect(LoadEffectHandle(HY, ownerHandle, HY_KEY_LEFT_HAND_FX))
        call SaveInteger(HY, ownerHandle, HY_KEY_CHARGE_STATE, 2)
        set TempUnit = owner
        set OverloadCaster = owner
        set OverloadDamage = GetUnitAbilityLevel(owner, 'A0QW') * 20 + 10
        call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 275, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(g, function OverloadSplashEnumUnit)
        call DeallocateGroup(g)
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\Thunderclap\\ThunderClapCaster.mdl", GetUnitX(target), GetUnitY(target)))

        set g = null
    endfunction

    private function OverloadOnTargetDamaged takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local trigger attackTrig = LoadTriggerHandle(HY, h, HY_KEY_ATTACK_TRIGGER)

        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == owner and LoadInteger(HY, GetHandleId(owner), HY_KEY_CHARGE_STATE) == 1 then
                call DisableTrigger(t)
                call TriggerOverloadDischarge(owner, target)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                call FlushChildHashtable(HY, GetHandleId(attackTrig))
                call DestroyTrigger(attackTrig)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set target = null
        set owner = null
        set attackTrig = null
        return false
    endfunction

    private function RegisterOverloadHitWatcher takes nothing returns nothing
        local trigger t = CreateTrigger()
        local unit target = GetTriggerUnit()
        local unit attacker = GetAttacker()
        local integer h = GetHandleId(t)

        call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
        call TriggerRegisterTimerEvent(t, 2.5, false)
        call TriggerAddCondition(t, Condition(function OverloadOnTargetDamaged))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, attacker)
        call SaveTriggerHandle(HY, h, HY_KEY_ATTACK_TRIGGER, GetTriggeringTrigger())

        set t = null
        set target = null
        set attacker = null
    endfunction

    private function OverloadOnAttacked takes nothing returns boolean
        if GetAttacker() == LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_OWNER) and IsUnitType(GetTriggerUnit(), UNIT_TYPE_STRUCTURE) == false and IsUnitAlly(GetAttacker(), GetOwningPlayer(GetTriggerUnit())) == false then
            call RegisterOverloadHitWatcher()
        endif
        return false
    endfunction

    private function ActivateOverloadCharge takes nothing returns nothing
        local trigger t = CreateTrigger()
        local unit owner = GetTriggerUnit()
        local integer ownerHandle = GetHandleId(owner)
        local string fx = ""

        if IsUnitAlly(owner, LocalPlayer) or IsPlayerObserverEx(LocalPlayer) then
            set fx = "Abilities\\Weapons\\FarseerMissile\\FarseerMissile.mdl"
        endif
        call SaveEffectHandle(HY, ownerHandle, HY_KEY_RIGHT_HAND_FX, AddSpecialEffectTarget(fx, owner, "right hand"))
        call SaveEffectHandle(HY, ownerHandle, HY_KEY_LEFT_HAND_FX, AddSpecialEffectTarget(fx, owner, "left hand"))
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerAddCondition(t, Condition(function OverloadOnAttacked))
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, owner)

        set t = null
        set owner = null
    endfunction

    private function OverloadOnUnitSpellEffect takes nothing returns boolean
        local integer abilityId = GetSpellAbilityId()
        local unit owner = GetTriggerUnit()

        if (abilityId == 'A14O' or abilityId == 'A3FJ' or abilityId == 'A0SB' or X8R(abilityId)) and LoadInteger(HY, GetHandleId(owner), HY_KEY_CHARGE_STATE) != 1 and not IsUnitBroken(owner) and IsNotItemAbility(abilityId) then
            call SaveInteger(HY, GetHandleId(owner), HY_KEY_CHARGE_STATE, 1)
            call ActivateOverloadCharge()
        endif

        set owner = null
        return false
    endfunction

    function OverloadOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local trigger t = CreateTrigger()

        call TriggerRegisterUnitEvent(t, owner, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(t, Condition(function OverloadOnUnitSpellEffect))

        set owner = null
        set t = null
    endfunction

endscope
