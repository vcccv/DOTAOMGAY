
scope AtrophyAura

    globals
        constant integer SKILL_INDEX_ATROPHY_AURA = GetHeroSKillIndexBySlot(HERO_INDEX_PIT_LORD, 3)
    endglobals

    private function OnBonusExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        call UnitSubStateBonus(LoadUnitHandle(ObjectHashTable, h, 0), LoadInteger(ObjectHashTable, h, 0), UNIT_BONUS_ATTACK_DAMAGE)
        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
    endfunction

    private function GrantDamageBonus takes unit owner, boolean isHeroVictim returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        local integer bonusDmg = 5
        local integer level = GetUnitAbilityLevel(owner, 'AIcd')
        if isHeroVictim then
            set bonusDmg = 30
        endif
        call SaveUnitHandle(ObjectHashTable, h, 0, owner)
        call SaveInteger(ObjectHashTable, h, 0, bonusDmg)
        call UnitAddStateBonus(owner, bonusDmg, UNIT_BONUS_ATTACK_DAMAGE)
        call TimerStart(tm, level * 5 + 25, false, function OnBonusExpired)
        set tm = null
    endfunction

    private function OnAuraHolderFilter takes nothing returns boolean
        local unit owner = GetFilterUnit()
        if LoadBoolean(ObjectHashTable, GetHandleId(owner), 'AIcd') and UnitAlive(owner) and IsUnitEnemy(owner, Temp__Player) then
            call GrantDamageBonus(owner, IsUnitType(Temp__ArrayUnit[0], UNIT_TYPE_HERO))
        endif
        set owner = null
        return false
    endfunction

    private function OnAnyUnitDeath takes nothing returns boolean
        local unit victim = GetTriggerUnit()
        local integer typeId = GetUnitTypeId(victim)
        if not IsUnitWard(victim) and typeId != 'n0F5' and typeId != 'N0MM' and IsUnitIllusion(victim) == false and IsUnitDeath(victim) then
            set Temp__Player = GetOwningPlayer(victim)
            set Temp__ArrayUnit[0] = victim
            call GroupEnumUnitsInArea(AK, GetWidgetX(victim), GetWidgetY(victim), 900, Condition(function OnAuraHolderFilter))
        endif
        set victim = null
        return false
    endfunction

    // 衰退光环
    function AtrophyAuraOnLearn takes nothing returns nothing
        local trigger trig = null
        call SaveBoolean(ObjectHashTable, GetHandleId(GetTriggerUnit()), 'AIcd', true)
        if LoadBoolean(ObjectHashTable, 'AIcd', 0) then
            return
        endif
        set trig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_DEATH)
        call TriggerAddCondition(trig, Condition(function OnAnyUnitDeath))
        call SaveBoolean(ObjectHashTable, 'AIcd', 0, true)
        set trig = null
    endfunction

endscope
