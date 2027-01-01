scope VengeanceAura

    globals
        private constant integer HY_KEY_KILLER = 0
        private constant integer HY_KEY_VICTIM = 1
        private constant integer HY_KEY_VICTIM_TYPE = 0
        private constant integer HY_KEY_DEBUFF_ABIL = 1
    endglobals

    private function OnDebuffCleanup takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit killer = LoadUnitHandle(HY, h, HY_KEY_KILLER)
        if GetTriggerEventId() == EVENT_UNIT_DEATH or GetTriggerEventId() == EVENT_UNIT_HERO_REVIVE_FINISH or GetUnitTypeId(LoadUnitHandle(HY, h, HY_KEY_VICTIM)) != LoadInteger(HY, h, HY_KEY_VICTIM_TYPE) then
            call UnitRemoveAbility(killer, LoadInteger(HY, h, HY_KEY_DEBUFF_ABIL))
            call UnitRemoveAbility(killer, 'B0HB')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set killer = null
        set trig = null
        return false
    endfunction

    private function ApplyKillerDebuff takes integer level, unit killer, unit victim returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call UnitAddPermanentAbility(killer, 'A3LC' - 1 + level)
        call TriggerRegisterUnitEvent(trig, killer, EVENT_UNIT_DEATH)
        call TriggerRegisterUnitEvent(trig, victim, EVENT_UNIT_HERO_REVIVE_FINISH)
        call TriggerRegisterTimerEvent(trig, 1, false)
        call SaveInteger(HY, h, HY_KEY_VICTIM_TYPE, GetUnitTypeId(victim))
        call TriggerAddCondition(trig, Condition(function OnDebuffCleanup))
        call SaveUnitHandle(HY, h, HY_KEY_KILLER, killer)
        call SaveUnitHandle(HY, h, HY_KEY_VICTIM, victim)
        call SaveInteger(HY, h, HY_KEY_DEBUFF_ABIL, 'A3LC' - 1 + level)
        set trig = null
    endfunction

    function VengeanceAuraOnUnitDeath takes nothing returns nothing
        local unit killerHero
        if IsUnitType(UEDyingUnit, UNIT_TYPE_HERO) and GetUnitAbilityLevel(UEDyingUnit, 'ACac') > 0 and IsPlayerValid(GetOwningPlayer(UEKillingUnit)) and IsUnitEnemy(UEKillingUnit, GetOwningPlayer(UEDyingUnit)) then
            if IsUnitType(UEKillingUnit, UNIT_TYPE_HERO) then
                call ApplyKillerDebuff(GetUnitAbilityLevel(UEDyingUnit, 'ACac'), UEKillingUnit, UEDyingUnit)
            else
                set killerHero = PlayerHeroes[GetPlayerId(GetOwningPlayer(UEKillingUnit))]
                if IsUnitDeath(killerHero) == false then
                    call ApplyKillerDebuff(GetUnitAbilityLevel(UEDyingUnit, 'ACac'), killerHero, UEDyingUnit)
                endif
                set killerHero = null
            endif
        endif
    endfunction

    function VengeanceAuraOnInitializer takes nothing returns nothing
        call RegisterUnitDeathMethod("VengeanceAuraOnUnitDeath")
    endfunction

endscope
