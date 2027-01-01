scope GlaivesOfWisdom

    globals
        private constant integer GLAIVES_ABILITY_ID = 'A0LZ'
        private constant integer GLAIVES_BUFF_ID = 'B05X'
    endglobals

    private function ApplyGlaivesDamage takes unit attacker, unit target returns nothing
        local real damage = (.15 + .1 * I2R(GetUnitAbilityLevel(attacker, GLAIVES_ABILITY_ID))) * GetHeroMaxAttributeValue(attacker)

        call UnitRemoveAbility(target, GLAIVES_BUFF_ID)
        call CommonTextTag("+" + I2S(R2I(damage)), 1, target, .023, 3, 216, 216, 216)
        call UnitDamageTargetEx(attacker, target, 3, damage)
    endfunction

    function GlaivesOfWisdomOnAttack takes nothing returns nothing
        if GetUnitAbilityLevel(DETarget, GLAIVES_BUFF_ID) > 0 then
            call ApplyGlaivesDamage(DESource, DETarget)
        endif
    endfunction

    function GlaivesOfWisdomOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("GlaivesOfWisdomOnAttack", 3)
    endfunction

    function GlaivesOfWisdomOnIntMissileHit takes nothing returns nothing
        local unit owner = MissileHitTargetUnit
        call SetHeroInt(owner, GetHeroInt(owner, false) + 2, true)
        call CommonTextTag("+2 " + GetObjectName('n0JP'), 3, owner, .023, 0, 255, 0, 230)
        set owner = null
    endfunction

    private function OnEnumStealInt takes nothing returns nothing
        local unit beneficiary = GetEnumUnit()
        local unit victim = GetTriggerUnit()

        set JZV[GetPlayerId(GetOwningPlayer(beneficiary))] = JZV[GetPlayerId(GetOwningPlayer(beneficiary))] + 2
        call CommonTextTag("-2 " + GetObjectName('n0JP'), 3, victim, .023, 255, 0, 0, 230)
        call SetHeroInt(victim, GetHeroInt(victim, false) - 2, true)
        call LaunchMissileDummyById(victim, beneficiary, 'h0CP', "GlaivesOfWisdomOnIntMissileHit", 2400, false, true)

        set beneficiary = null
        set victim = null
    endfunction

    private function IsIntStealBeneficiary takes nothing returns boolean
        return IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and GetUnitAbilityLevel(GetFilterUnit(), GLAIVES_ABILITY_ID) > 0 and IsUnitDeath(GetFilterUnit()) == false and IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(TempUnit))
    endfunction

    private function HandleHeroDeathIntSteal takes unit killer, unit victim returns nothing
        local group g

        if IsUnitType(victim, UNIT_TYPE_HERO) == false or LoadBoolean(HY, GetHandleId(victim), TempestHash) then
            return
        endif
        set g = AllocationGroup(254)
        set TempUnit = victim
        call GroupEnumUnitsInArea(g, GetUnitX(victim), GetUnitY(victim), 925, Condition(function IsIntStealBeneficiary))
        if IsUnitType(killer, UNIT_TYPE_HERO) == false then
            set killer = PlayerHeroes[GetPlayerId(GetOwningPlayer(killer))]
        endif
        if GetUnitAbilityLevel(killer, GLAIVES_ABILITY_ID) > 0 and IsUnitDeath(killer) == false and IsUnitEnemy(killer, GetOwningPlayer(victim)) then
            call GroupAddUnit(g, killer)
        endif
        if FirstOfGroup(g) != null then
            call ForGroup(g, function OnEnumStealInt)
        endif
        call DeallocateGroup(g)

        set g = null
    endfunction

    function GlaivesOfWisdomOnUnitDeath takes nothing returns nothing
        call HandleHeroDeathIntSteal(UEKillingUnit, UEDyingUnit)
    endfunction

    function GlaivesOfWisdomDeathOnInitializer takes nothing returns nothing
        call RegisterUnitDeathMethod("GlaivesOfWisdomOnUnitDeath")
    endfunction

endscope
