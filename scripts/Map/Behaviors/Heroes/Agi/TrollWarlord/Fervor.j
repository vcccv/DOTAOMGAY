scope Fervor

    globals
        private constant integer HY_KEY_STACKS = 236
        private constant integer HY_KEY_LAST_TARGET = 237
    endglobals

    private function UpdateFervorStacks takes unit attacker, unit target returns nothing
        local integer h = GetHandleId(attacker)
        local unit lastTarget = LoadUnitHandle(HY, h, HY_KEY_LAST_TARGET)
        local integer stacks = IMaxBJ(LoadInteger(HY, h, HY_KEY_STACKS), 0)
        local integer level = GetUnitAbilityLevel(attacker, 'P107')
        local integer newBonus
        local integer curBonus = LoadInteger(ObjectHashTable, h, 'P107')
        if lastTarget != target then
            set stacks = 0
        else
            if stacks == 4 then
                call UnitAddAbilityToTimed(target, 'A468', level, 4, 0)
            else
                set stacks = stacks + 1
            endif
        endif
        set newBonus = (15 + 5 * level) * stacks
        if curBonus != newBonus then
            if curBonus < newBonus then
                call UnitAddStateBonus(attacker, newBonus - curBonus, UNIT_BONUS_ATTACK_SPEED)
            else
                call UnitSubStateBonus(attacker, curBonus - newBonus, UNIT_BONUS_ATTACK_SPEED)
            endif
            call SaveInteger(ObjectHashTable, h, 'P107', newBonus)
        endif
        call SaveInteger(HY, h, HY_KEY_STACKS, stacks)
        if lastTarget != target then
            call SaveUnitHandle(HY, h, HY_KEY_LAST_TARGET, target)
        endif
        // 4271 为热血战魂内置冷却键
        call StartTimedUnitFlag(attacker, 4271, .4)
        set lastTarget = null
    endfunction

    function FervorOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'P107') > 0 and not IsUnitBroken(DESource) and LoadInteger(HY, GetHandleId(DESource), 4271) != 1 then
            call UpdateFervorStacks(DESource, DETarget)
        endif
    endfunction

    function FervorOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("FervorOnAttack", -2)
    endfunction

endscope
