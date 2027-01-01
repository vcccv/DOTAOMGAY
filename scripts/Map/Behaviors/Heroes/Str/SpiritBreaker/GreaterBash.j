scope GreaterBash

    globals
        private constant integer GREATER_BASH_ABILITY_ID = 'A0G5'
        private constant integer CHARGE_ABILITY_ID = 'A1P8'
        private constant integer DUMMY_STUN_ABILITY_ID = 'A1WQ'
        private constant integer MOVE_SPEED_BUFF_ABILITY_ID = 'A24G'
        private constant integer MOVE_SPEED_BUFF_ID = 'B0EC'

        private constant integer HY_KEY_ATTACK_ON_START = 0
        private constant integer HY_KEY_ATTACKER = 2
        private constant integer HY_KEY_MAX_TICKS = 12
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_STEP_SPEED = 193
    endglobals

    private function OnKnockbackTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local integer count = GetTriggerEvalCount(t)
        local real speed = LoadReal(HY, h, HY_KEY_STEP_SPEED)
        local integer maxTicks = LoadInteger(HY, h, HY_KEY_MAX_TICKS)

        if count > 35 then
            call SaveReal(HY, h, HY_KEY_STEP_SPEED, speed * .98)
        endif
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or count > maxTicks then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\FlakCannons\\FlakTarget.mdl", x, y))
            call KillTreeByCircle(x, y, 150)
            set x = CoordinateX50(x + speed * Cos(angle))
            set y = CoordinateY50(y + speed * Sin(angle))
            if IsPointInRegion(TerrainCliffRegion, x * 1., y * 1.) == false then
                if IsUnitType(target, UNIT_TYPE_HERO) then
                    call SaveBoolean(OtherHashTable, GetHandleId(target), 99, true)
                endif
                call SetUnitX(target, x)
                call SetUnitY(target, y)
            endif
            if count == 1 and LoadBoolean(HY, h, HY_KEY_ATTACK_ON_START) then
                call IssueTargetOrderById(attacker, 851983, target)
            endif
        endif

        set t = null
        set target = null
        set attacker = null
        return false
    endfunction

    private function StartKnockback takes unit attacker, unit target, integer level, boolean shouldAttack returns nothing
        local trigger t = null
        local integer h

        call UnitAddAbilityToTimed(attacker, MOVE_SPEED_BUFF_ABILITY_ID, 1, 3, MOVE_SPEED_BUFF_ID)
        if target == Roshan then
            return
        endif
        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerRegisterTimerEvent(t, .01, true)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function OnKnockbackTick))
        call SaveInteger(HY, h, HY_KEY_MAX_TICKS, 80 + 20 * level)
        call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveBoolean(HY, h, HY_KEY_ATTACK_ON_START, shouldAttack)
        call SaveReal(HY, h, HY_KEY_STEP_SPEED, 2.)
        call SaveReal(HY, h, HY_KEY_ANGLE, Atan2(GetUnitY(target) - GetUnitY(attacker), GetUnitX(target) - GetUnitX(attacker)))
        call UnitDamageTargetEx(attacker, target, 1, GetHeroMoveSpeed(attacker) * .1 * level)

        set t = null
    endfunction

    function GreaterBashApply takes unit attacker, unit target, boolean shouldAttack, integer sourceMode returns nothing
        local unit dummy = null
        local integer level

        if IsUnitBroken(attacker) then
            return
        endif
        set level = GetUnitAbilityLevel(attacker, GREATER_BASH_ABILITY_ID)
        set dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        if level == 0 then
            if sourceMode == 2 then
                set level = 4
            elseif sourceMode == 3 then
                set level = GetUnitAbilityLevel(attacker, CHARGE_ABILITY_ID)
            endif
        endif
        call UnitAddAbility(dummy, DUMMY_STUN_ABILITY_ID)
        call SetUnitAbilityLevel(dummy, DUMMY_STUN_ABILITY_ID, level)
        if target == Roshan or IssueTargetOrderById(dummy, 852095, target) then
            call StartKnockback(attacker, target, level, shouldAttack)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile_mini.mdl", attacker, GetHeroWeaponAttachPointName(attacker)))
        endif
        call KillUnit(dummy)

        set dummy = null
    endfunction

    private function TryProcGreaterBash takes unit attacker, unit target returns nothing
        if IsUnitIllusion(attacker) == false and (Mode__BalanceOff or LoadReal(ObjectHashTable, GetHandleId(attacker), GREATER_BASH_ABILITY_ID) < GetGameTime()) then
            if not IsUnitBroken(attacker) and GetUnitAbilityLevel(attacker, 'A3L2') == 0 and GetUnitPseudoRandom(attacker, GREATER_BASH_ABILITY_ID, 17) then
                call SaveReal(ObjectHashTable, GetHandleId(attacker), GREATER_BASH_ABILITY_ID, GetGameTime() + 1.5)
                call GreaterBashApply(attacker, target, true, 1)
            endif
        endif
    endfunction

    function GreaterBashOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, GREATER_BASH_ABILITY_ID) > 0 and not IsUnitBroken(DESource) then
            call TryProcGreaterBash(DESource, DETarget)
        endif
    endfunction

    function GreaterBashOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("GreaterBashOnAttack", 3)
    endfunction

endscope
