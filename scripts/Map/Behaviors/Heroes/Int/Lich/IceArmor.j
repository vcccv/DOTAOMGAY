scope IceArmor

    globals
        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_SLOW_STATE = 1991
    endglobals

    private function OnSlowExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local unit attacker = LoadUnitHandle(HY, GetHandleId(tm), HY_KEY_TARGET)
        // 霜冻护甲的远程减速单独到期，死亡时也要移除永久技能。
        call UnitRemoveAbility(attacker, 'A308')
        call UnitRemoveAbility(attacker, 'B308')
        if GetUnitAbilityLevel(attacker, 'B308') == 0 then
            call SaveBoolean(HY, GetHandleId(attacker), HY_KEY_SLOW_STATE, false)
            call RemoveSavedHandle(HY, GetHandleId(attacker), HY_KEY_SLOW_STATE)
            call FlushChildHashtable(HY, GetHandleId(tm))
            call DestroyTimer(tm)
        else
            call TimerStart(tm, 1, true, function OnSlowExpired)
        endif
        set tm = null
        set attacker = null
    endfunction

    private function ApplyRangedSlow takes unit attacker, unit owner returns nothing
        local timer tm
        if IsUnitMagicImmune(attacker) == false then
            call UnitAddPermanentAbility(attacker, 'A308')
            if LoadBoolean(HY, GetHandleId(attacker), HY_KEY_SLOW_STATE) then
                set tm = LoadTimerHandle(HY, GetHandleId(attacker), HY_KEY_SLOW_STATE)
                call TimerStart(tm, 2, false, function OnSlowExpired)
            else
                set tm = CreateTimer()
                call TimerStart(tm, 2, false, function OnSlowExpired)
                call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_TARGET, attacker)
                call SaveBoolean(HY, GetHandleId(attacker), HY_KEY_SLOW_STATE, true)
                call SaveTimerHandle(HY, GetHandleId(attacker), HY_KEY_SLOW_STATE, tm)
            endif
        endif
        set tm = null
    endfunction

    function IceArmorOnAttackHit takes nothing returns nothing
        if GetUnitAbilityLevel(DETarget, 'B0H6') > 0 and IsUnitType(DESource, UNIT_TYPE_MELEE_ATTACKER) == false then
            call ApplyRangedSlow(DESource, DETarget)
        endif
    endfunction

    function IceArmorOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("IceArmorOnAttackHit", 0)
    endfunction

endscope
