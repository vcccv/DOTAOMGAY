scope Warpath

    globals
        private constant integer HT_KEY_OWNER = 0
        private constant integer HT_KEY_OWNER_HANDLE = 0
        private constant integer HT_KEY_BONUS_DAMAGE = 1
    endglobals

    private function UpdateMoveBonus takes unit owner, integer stacks, integer level returns nothing
        local integer h = GetHandleId(owner)
        local integer oldBonus = LoadInteger(ObjectHashTable, h, 'WARP')
        local integer bonus = stacks * (level + 2)

        if oldBonus > 0 then
            call J8X(owner, oldBonus)
        endif
        if bonus > 0 then
            call J6X(owner, bonus)
        endif
        call SaveInteger(ObjectHashTable, h, 'WARP', bonus)
    endfunction

    function WarpathOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer stacks = LoadInteger(ObjectHashTable, GetHandleId(owner), 'A0FV')
        if stacks > 0 then
            call UpdateMoveBonus(owner, stacks, GetLearnedSkillLevel())
        endif
        set owner = null
    endfunction

    private function OnStackExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer ownerH = LoadInteger(ObjectHashTable, h, HT_KEY_OWNER_HANDLE)
        local integer stacks = LoadInteger(ObjectHashTable, ownerH, 'A0FV') - 1
        local unit owner = LoadUnitHandle(ObjectHashTable, h, HT_KEY_OWNER)
        call UpdateMoveBonus(owner, stacks, GetUnitAbilityLevel(owner, 'A0FV'))
        if stacks == 0 then
            call UnitRemoveAbility(owner, 'A30P')
        endif
        call SaveInteger(ObjectHashTable, ownerH, 'A0FV', stacks)
        call UnitSubStateBonus(owner, LoadInteger(ObjectHashTable, h, HT_KEY_BONUS_DAMAGE), UNIT_BONUS_ATTACK_DAMAGE)
        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
        set owner = null
    endfunction

    private function AddStack takes unit owner, integer abilLevel returns nothing
        local timer tm = null
        local integer th
        local integer dmgBonus
        local integer h = GetHandleId(owner)
        local integer stacks = LoadInteger(ObjectHashTable, h, 'A0FV') + 1
        set dmgBonus = 15 + 5 * abilLevel
        if stacks > 4 + abilLevel then
            return
        endif
        set tm = CreateTimer()
        set th = GetHandleId(tm)
        call UpdateMoveBonus(owner, stacks, abilLevel)
        call UnitAddStateBonus(owner, dmgBonus, UNIT_BONUS_ATTACK_DAMAGE)
        call SaveInteger(ObjectHashTable, h, 'A0FV', stacks)
        call SaveUnitHandle(ObjectHashTable, th, HT_KEY_OWNER, owner)
        call SaveInteger(ObjectHashTable, th, HT_KEY_OWNER_HANDLE, h)
        call SaveInteger(ObjectHashTable, th, HT_KEY_BONUS_DAMAGE, dmgBonus)
        call TimerStart(tm, 14., false, function OnStackExpired)
        call UnitAddPermanentAbility(owner, 'A30P')
        call UnitMakeAbilityPermanent(owner, true, 'A0EF')
        set tm = null
    endfunction

    private function TryTrigger takes unit caster, integer abilId returns nothing
        local integer abilLevel = GetUnitAbilityLevel(caster, 'A0FV')
        if abilLevel > 0 and (abilId == 'A0FW' or abilId == 'A3OD' or abilId == 'A0GP' or X8R(abilId)) then
            call AddStack(caster, abilLevel)
        endif
    endfunction

    function WarpathOnSpellEffect takes nothing returns nothing
        call TryTrigger(GetTriggerUnit(), GetSpellAbilityId())
    endfunction

    function WarpathOnInitializer takes nothing returns nothing
        call SaveStr(ObjectHashTable, 'A0FV', 5, "WarpathOnLearn")
        call RegisterSpellEffectFunc("WarpathOnSpellEffect")
        call SetAllPlayerAbilityUnavailable('A30P')
    endfunction

endscope
