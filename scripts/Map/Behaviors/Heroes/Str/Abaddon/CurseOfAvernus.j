scope CurseOfAvernus

    globals
        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_END_TIME = 0
        private constant integer HY_KEY_DEBUFF_TIMER = 'A0MG'
    endglobals

    private function OnDebuffTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit target
        if GetGameTime() > LoadReal(HY, h, HY_KEY_END_TIME) or GetUnitAbilityLevel(LoadUnitHandle(HY, h, HY_KEY_TARGET), 'QH00') == 0 then
            set target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
            call UnitRemoveAbility(target, 'C104')
            call UnitRemoveAbility(target, 'C105')
            call UnitRemoveAbility(target, 'C106')
            call UnitRemoveAbility(target, 'C107')
            call UnitRemoveAbility(target, 'QH00')
            call UnitRemoveAbility(target, 'D107')
            call RemoveSavedHandle(HY, GetHandleId(target), HY_KEY_DEBUFF_TIMER)
            call FlushChildHashtable(HY, h)
            call PauseTimer(t)
            call DestroyTimer(t)
            set target = null
        endif
        set t = null
    endfunction

    private function ApplyDebuff takes unit attacker, unit target returns nothing
        local timer t = LoadTimerHandle(HY, GetHandleId(target), HY_KEY_DEBUFF_TIMER)
        local integer h
        if t != null then
            set h = GetHandleId(t)
        else
            set t = CreateTimer()
            set h = GetHandleId(t)
            call TimerStart(t, .1, true, function OnDebuffTick)
            call UnitAddPermanentAbility(target, 'C103' + GetUnitAbilityLevel(attacker, 'A0MG'))
            call UnitAddPermanentAbility(target, 'QH00')
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveTimerHandle(HY, GetHandleId(target), HY_KEY_DEBUFF_TIMER, t)
        endif
        call SaveReal(HY, h, HY_KEY_END_TIME, GetGameTime() + 2.5)
        set t = null
    endfunction

    // 霜之哀伤
    private function ApplyAttackSpeedBuff takes unit attacker, unit target returns nothing
        local integer abilLevel = GetUnitAbilityLevel(attacker, 'A0MG')
        if IsUnitType(attacker, UNIT_TYPE_STRUCTURE) or IsUnitType(target, UNIT_TYPE_STRUCTURE) or IsUnitAlly(attacker, GetOwningPlayer(target)) then
            return
        endif
        if abilLevel > 0 then
            call UnitAddAbilityLevel1ToTimed(attacker, 'C107' + abilLevel, 'D105', 4.5)
            return
        endif
        if GetUnitAbilityLevel(target, 'D107') == 1 then
            set abilLevel = GetUnitAbilityLevel(target, 'C104') + 2 * GetUnitAbilityLevel(target, 'C105') + 3 * GetUnitAbilityLevel(target, 'C106') + 4 * GetUnitAbilityLevel(target, 'C107')
            if abilLevel > 4 then
                set abilLevel = 4
            endif
            if abilLevel > 0 then
                call UnitAddAbilityLevel1ToTimed(attacker, 'C107' + abilLevel, 'D105', 4.5)
            endif
        endif
    endfunction

    function CurseOfAvernusOnAttackDamage takes nothing returns nothing
        if not IsUnitBroken(DESource) and GetUnitAbilityLevel(DESource, 'A0MG') > 0 then
            call ApplyDebuff(DESource, DETarget)
        endif
    endfunction

    function CurseOfAvernusOnAttackBuff takes nothing returns nothing
        call ApplyAttackSpeedBuff(DESource, DETarget)
    endfunction

    function CurseOfAvernusOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("CurseOfAvernusOnAttackDamage", 3)
        call RegisterUnitAttackFunc("CurseOfAvernusOnAttackBuff", -1)
    endfunction

endscope
