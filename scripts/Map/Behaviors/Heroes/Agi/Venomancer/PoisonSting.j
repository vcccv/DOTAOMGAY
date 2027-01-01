scope PoisonSting

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_ATTACKER = 0
        private constant integer HY_KEY_TARGET = 1
    endglobals

    private function OnTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_ATTACKER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        if GetUnitAbilityLevel(target, 'Bpoi') + GetUnitAbilityLevel(target, 'Bpsd') == 0 then
            call RemoveSavedHandle(ObjectHashTable, GetHandleId(target), 'Pois')
            call PauseTimer(tm)
            call DestroyTimer(tm)
            call FlushChildHashtable(HY, h)
        else
            call UnitDamageTargetEx(attacker, target, 11, 6 * level * .75)
        endif
        set attacker = null
        set target = null
        set tm = null
    endfunction

    private function ApplyPoisonSting takes unit attacker, unit target returns nothing
        local timer tm
        local integer h
        local integer targetHandle = GetHandleId(target)
        if HaveSavedHandle(ObjectHashTable, targetHandle, 'Pois') then
            set tm = LoadTimerHandle(ObjectHashTable, targetHandle, 'Pois')
            set h = GetHandleId(tm)
        else
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call TimerStart(tm, 1, true, function OnTick)
            call SaveUnitHandle(HY, h, HY_KEY_ATTACKER, attacker)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveTimerHandle(ObjectHashTable, targetHandle, 'Pois', tm)
        endif
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(attacker, 'P418'))
        set tm = null
    endfunction

    function PoisonStingOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'P418') > 0 and GetUnitAbilityLevel(DETarget, 'Bpsd') > 0 and IsAliveNotStrucNotWard(DETarget) and IsUnitEnemy(DESource, GetOwningPlayer(DETarget)) and not IsUnitBroken(DESource) then
            call ApplyPoisonSting(DESource, DETarget)
        endif
    endfunction

    function PoisonStingOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("PoisonStingOnAttack", 0)
    endfunction

endscope
