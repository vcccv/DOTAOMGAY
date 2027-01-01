scope BurningSpear

    globals
        // Shared ObjectHashTable keys ('A0QN' and 'A0QN' + 1) are written by orb order hook UUA in war3map.j.
        private constant integer BURNING_SPEAR_ABILITY_ID = 'A0QN'
        private constant integer BURNING_SPEAR_MANUAL_KEY = 'A0QN' + 1
        private constant integer BURNING_SPEAR_ORB_ABILITY_ID = 'A40H'

        private constant integer HY_KEY_ATTACKER = 2
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_BURN_FX = 31
    endglobals

    private function OnBurnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)

        if GetTriggerEvalCount(t) > 8 or IsUnitDeath(target) then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_BURN_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call UnitDamageTargetEx(attacker, target, 1, 5 * GetUnitAbilityLevel(attacker, BURNING_SPEAR_ABILITY_ID))
        endif

        set t = null
        set target = null
        set attacker = null
        return false
    endfunction

    private function ApplyBurningSpear takes unit attacker, unit target returns nothing
        local integer attackerH = GetHandleId(attacker)
        local integer h
        local trigger t

        if LoadBoolean(ObjectHashTable, attackerH, BURNING_SPEAR_MANUAL_KEY) then
            call UnitRemoveAbility(attacker, BURNING_SPEAR_ORB_ABILITY_ID)
            call SaveBoolean(ObjectHashTable, attackerH, BURNING_SPEAR_MANUAL_KEY, false)
        endif
        set t = CreateTrigger()
        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerAddCondition(t, Condition(function OnBurnTick))
        set h = GetHandleId(t)
        call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SetWidgetLife(attacker, RMaxBJ(GetWidgetLife(attacker) - 15, 1))
        call SaveEffectHandle(HY, h, HY_KEY_BURN_FX, AddSpecialEffectTarget("Abilities\\Spells\\Other\\BreathOfFire\\BreathOfFireDamage.mdl", target, "chest"))

        set t = null
    endfunction

    private function EvaluateBurningSpearHit takes unit attacker, unit target returns nothing
        if GetUnitAbilityLevel(attacker, BURNING_SPEAR_ABILITY_ID) > 0 and not IsUnitSilenced(attacker) and IsUnitType(target, UNIT_TYPE_MECHANICAL) == false then
            if LoadBoolean(ObjectHashTable, GetHandleId(attacker), BURNING_SPEAR_ABILITY_ID) then
                call ApplyBurningSpear(attacker, target)
            endif
            if LoadBoolean(ObjectHashTable, GetHandleId(attacker), BURNING_SPEAR_MANUAL_KEY) then
                if LoadUnitHandle(ObjectHashTable, GetHandleId(attacker), BURNING_SPEAR_MANUAL_KEY) == target then
                    call ApplyBurningSpear(attacker, target)
                else
                    call SaveBoolean(ObjectHashTable, GetHandleId(attacker), BURNING_SPEAR_MANUAL_KEY, false)
                    call UnitRemoveAbility(attacker, BURNING_SPEAR_ORB_ABILITY_ID)
                endif
            endif
        endif
    endfunction

    private function ClearManualCastOnOtherTarget takes unit attacker, unit target returns nothing
        if LoadBoolean(ObjectHashTable, GetHandleId(attacker), BURNING_SPEAR_MANUAL_KEY) then
            if LoadUnitHandle(ObjectHashTable, GetHandleId(attacker), BURNING_SPEAR_MANUAL_KEY) != target then
                call SaveBoolean(ObjectHashTable, GetHandleId(attacker), BURNING_SPEAR_MANUAL_KEY, false)
                call UnitRemoveAbility(attacker, BURNING_SPEAR_ORB_ABILITY_ID)
            endif
        endif
    endfunction

    function BurningSpearOnAttackHit takes nothing returns nothing
        call EvaluateBurningSpearHit(DESource, DETarget)
    endfunction

    function BurningSpearOnAttackStart takes nothing returns nothing
        call ClearManualCastOnOtherTarget(DESource, DETarget)
    endfunction

    function BurningSpearOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("BurningSpearOnAttackHit", 4)
        call RegisterUnitAttackFunc("BurningSpearOnAttackStart", -2)
    endfunction

endscope
