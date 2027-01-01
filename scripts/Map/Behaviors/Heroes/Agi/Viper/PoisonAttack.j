scope PoisonAttack

    globals
        private constant integer POISON_ATTACK_ABILITY_ID = 'A09V'
        private constant integer POISON_ATTACK_BUFF_ID = 'B06D'

        private constant integer HY_KEY_ATTACKER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_TARGET_HANDLE = -1
    endglobals

    private function OnTickDamage takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)

        if IsUnitDeath(target) or GetUnitAbilityLevel(target, POISON_ATTACK_BUFF_ID) == 0 then
            call RemoveSavedHandle(HY, LoadInteger(HY, h, HY_KEY_TARGET_HANDLE), POISON_ATTACK_ABILITY_ID)
            call PauseTimer(t)
            call DestroyTimer(t)
            call FlushChildHashtable(HY, h)
        else
            call UnitDamageTargetEx(attacker, target, 1, 8 + 6 * LoadInteger(HY, h, HY_KEY_LEVEL))
        endif

        set attacker = null
        set target = null
        set t = null
    endfunction

    private function ApplyPoisonAttack takes unit attacker, unit target returns nothing
        local timer t
        local integer h
        local integer targetH = GetHandleId(target)

        if HaveSavedHandle(HY, targetH, POISON_ATTACK_ABILITY_ID) then
            set t = LoadTimerHandle(HY, targetH, POISON_ATTACK_ABILITY_ID)
            set h = GetHandleId(t)
        else
            set t = CreateTimer()
            set h = GetHandleId(t)
            call SaveTimerHandle(HY, targetH, POISON_ATTACK_ABILITY_ID, t)
            call TimerStart(t, 1, true, function OnTickDamage)
            call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveInteger(HY, h, HY_KEY_TARGET_HANDLE, targetH)
        endif
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(attacker, POISON_ATTACK_ABILITY_ID))

        set t = null
    endfunction

    function PoisonAttackOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, POISON_ATTACK_ABILITY_ID) > 0 and GetUnitAbilityLevel(DETarget, POISON_ATTACK_BUFF_ID) > 0 then
            call ApplyPoisonAttack(DESource, DETarget)
        endif
    endfunction

    function PoisonAttackOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("PoisonAttackOnAttack", 4)
    endfunction

endscope
