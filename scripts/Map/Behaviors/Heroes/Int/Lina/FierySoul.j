scope FierySoul

    //***************************************************************************
    //*
    //*  炽魂
    //*
    //***************************************************************************
    globals
        private constant integer ABILITY_FIERY_SOUL = 'A18X'
        private constant integer HY_KEY_OWNER = 0
        private constant integer HY_KEY_EXPIRE_TIME = 0
        private constant integer HY_KEY_STACK_COUNT = 0
        private constant integer HY_KEY_BONUS_ATTACK_SPEED = 1
        private constant integer HY_KEY_BONUS_MOVE_SPEED = 2
        private constant integer HY_KEY_HEAD_EFFECT_BASE = 10
        private constant integer HY_KEY_CHEST_EFFECT_BASE = 20
    endglobals

    private function FierySoulOnBuffTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit owner
        local integer stackCount

        if GetGameTime() > LoadReal(HY, h, HY_KEY_EXPIRE_TIME) then
            set owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
            call RemoveSavedHandle(HY, GetHandleId(owner), ABILITY_FIERY_SOUL)
            call UnitSubStateBonus(owner, LoadInteger(HY, h, HY_KEY_BONUS_ATTACK_SPEED), UNIT_BONUS_ATTACK_SPEED)
            call J8X(owner, LoadInteger(HY, h, HY_KEY_BONUS_MOVE_SPEED))
            set stackCount = LoadInteger(HY, h, HY_KEY_STACK_COUNT)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_HEAD_EFFECT_BASE + 1))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_CHEST_EFFECT_BASE + 1))
            if stackCount >= 2 then
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_HEAD_EFFECT_BASE + 2))
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_CHEST_EFFECT_BASE + 2))
            endif
            if stackCount >= 3 then
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_HEAD_EFFECT_BASE + 3))
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_CHEST_EFFECT_BASE + 3))
            endif
            call UnitRemoveAbility(owner, 'C021')
            call UnitRemoveAbility(owner, 'D021')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            set owner = null
        endif

        set t = null
        return false
    endfunction

    private function AddFierySoulStack takes unit owner returns nothing
        local trigger t = LoadTriggerHandle(HY, GetHandleId(owner), ABILITY_FIERY_SOUL)
        local integer h
        local integer stackCount
        local integer attackSpeedBonus
        local integer moveSpeedBonus

        if t == null then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterTimerEvent(t, 0.5, true)
            call TriggerAddCondition(t, Condition(function FierySoulOnBuffTick))
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
            call UnitAddPermanentAbility(owner, 'C021')
            call SaveTriggerHandle(HY, GetHandleId(owner), ABILITY_FIERY_SOUL, t)
        else
            set h = GetHandleId(t)
        endif

        call SaveReal(HY, h, HY_KEY_EXPIRE_TIME, GetGameTime() + 9)
        set stackCount = LoadInteger(HY, h, HY_KEY_STACK_COUNT)
        if stackCount < 3 then
            call SaveInteger(HY, h, HY_KEY_STACK_COUNT, stackCount + 1)
            set attackSpeedBonus = 20 + 10 * GetUnitAbilityLevel(owner, ABILITY_FIERY_SOUL)
            set moveSpeedBonus = 4 + 1 * GetUnitAbilityLevel(owner, ABILITY_FIERY_SOUL)
            call UnitAddStateBonus(owner, attackSpeedBonus, UNIT_BONUS_ATTACK_SPEED)
            call J6X(owner, moveSpeedBonus)
            call SaveInteger(HY, h, HY_KEY_BONUS_ATTACK_SPEED, LoadInteger(HY, h, HY_KEY_BONUS_ATTACK_SPEED) + attackSpeedBonus)
            call SaveInteger(HY, h, HY_KEY_BONUS_MOVE_SPEED, LoadInteger(HY, h, HY_KEY_BONUS_MOVE_SPEED) + moveSpeedBonus)
            call SaveEffectHandle(HY, h, HY_KEY_HEAD_EFFECT_BASE + stackCount + 1, AddSpecialEffectTarget("Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile_mini.mdl", owner, "head"))
            call SaveEffectHandle(HY, h, HY_KEY_CHEST_EFFECT_BASE + stackCount + 1, AddSpecialEffectTarget("Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile_mini.mdl", owner, "chest"))
        endif

        set t = null
    endfunction

    private function FierySoulOnUnitSpellEffect takes nothing returns boolean
        if not IsUnitBroken(GetTriggerUnit()) and (X8R(GetSpellAbilityId()) or (Mode__BalanceOff and OER(GetSpellAbilityId()))) then
            call AddFierySoulStack(GetTriggerUnit())
        endif
        return false
    endfunction

    function FierySoulOnLearn takes nothing returns nothing
        local trigger t = CreateTrigger()
        call TriggerRegisterUnitEvent(t, GetTriggerUnit(), EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(t, Condition(function FierySoulOnUnitSpellEffect))
        set t = null
    endfunction

endscope
