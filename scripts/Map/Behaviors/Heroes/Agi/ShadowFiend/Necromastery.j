scope Necromastery

    //***************************************************************************
    //*
    //*  支配死灵
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_NECROMASTERY = GetHeroSKillIndexBySlot(HERO_INDEX_SHADOW_FIEND, 2)
        constant integer NECROMASTERY_ABILITY_ID = 'A0BR'

        private constant integer SOUL_MISSILE_ID = 'h0CR'
        private constant integer MAX_SOUL_STACK = 20

        private key NECROMASTERY_KEY
    endglobals

    function NecromasteryShowSouls takes player p, unit owner returns nothing
        local integer stack = Table[GetHandleId(owner)].integer[NECROMASTERY_KEY]
        if stack > 0 and GetUnitAbilityLevel(owner, NECROMASTERY_ABILITY_ID) > 0 then
            call DisplayTimedTextToPlayer(p, 0, 0, 10., GetObjectName('n0KE') + " " + I2S(stack) + "/" + I2S(MAX_SOUL_STACK))
        endif
    endfunction

    function NecromasteryGetMissingSouls takes unit owner returns integer
        if GetUnitAbilityLevel(owner, NECROMASTERY_ABILITY_ID) == 0 then
            return 0
        endif
        return IMaxBJ(0, MAX_SOUL_STACK - Table[GetHandleId(owner)].integer[NECROMASTERY_KEY])
    endfunction

    function NecromasteryOnInitCharges takes nothing returns nothing
        call MHAbility_SetChargeCount(GetTriggerUnit(), NECROMASTERY_ABILITY_ID, 0)
    endfunction

    private function UpdateAbilityUberTip takes unit owner returns nothing
        local integer level = GetUnitAbilityLevel(owner, NECROMASTERY_ABILITY_ID)
        local string uberTip = GetAbilityExtendedTooltipById(NECROMASTERY_ABILITY_ID, level)

        set uberTip = MHString_Replace(uberTip, "$attack$", I2S(R2I(Table[GetHandleId(owner)].real[NECROMASTERY_KEY])))
        call MHAbility_SetCustomLevelDataStr(owner, NECROMASTERY_ABILITY_ID, level, ABILITY_LEVEL_DEF_DATA_UBERTIP, uberTip)
    endfunction

    function NecromasteryMissileOnHit takes nothing returns nothing
        local unit owner = GetRealSpellUnit(MissileHitTargetUnit)
        local unit victim = TempUnit
        local integer uh = GetHandleId(owner)
        local real oldBonus = Table[uh].real[NECROMASTERY_KEY]
        local integer stack = Table[uh].integer[NECROMASTERY_KEY]
        local integer level = GetUnitAbilityLevel(owner, NECROMASTERY_ABILITY_ID)

        if not IsUnitType(victim, UNIT_TYPE_HERO) then
            set stack = stack + 1
        else
            set stack = stack + 3
        endif

        set stack = IMinBJ(MAX_SOUL_STACK, stack)
        call UnitAddStateBonus(owner, -oldBonus, UNIT_BONUS_ATTACK_DAMAGE)
        call UnitAddStateBonus(owner, stack * level, UNIT_BONUS_ATTACK_DAMAGE)

        set Table[uh].integer[NECROMASTERY_KEY] = stack
        set Table[uh].real[NECROMASTERY_KEY] = stack * level

        call MHAbility_SetChargeCount(owner, NECROMASTERY_ABILITY_ID, stack)
        call UpdateAbilityUberTip(owner)

        set owner = null
        set victim = null
    endfunction

    function NecromasteryOnFirstLearn takes nothing returns nothing
        call UpdateAbilityUberTip(GetTriggerUnit())
    endfunction

    function NecromasteryOnLevelUpgrade takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer uh = GetHandleId(owner)
        local integer stack = Table[uh].integer[NECROMASTERY_KEY]
        local integer level = GetUnitAbilityLevel(owner, NECROMASTERY_ABILITY_ID)
        local real oldBonus = Table[uh].real[NECROMASTERY_KEY]

        call UnitAddStateBonus(owner, -oldBonus, UNIT_BONUS_ATTACK_DAMAGE)
        call UnitAddStateBonus(owner, stack * level, UNIT_BONUS_ATTACK_DAMAGE)

        set Table[uh].integer[NECROMASTERY_KEY] = stack
        set Table[uh].real[NECROMASTERY_KEY] = stack * level

        call MHAbility_SetChargeCount(owner, NECROMASTERY_ABILITY_ID, stack)
        call UpdateAbilityUberTip(owner)

        set owner = null
    endfunction

    private function HandleKillUnit takes nothing returns nothing
        local unit killer = GetKillingUnit()
        local unit victim = GetTriggerUnit()
        local integer stack
        local trigger trig

        if GetUnitTypeId(killer) == 'e00E' then
            set killer = PlayerHeroes[GetPlayerId(GetOwningPlayer(killer))]
        endif

        set stack = Table[GetHandleId(killer)].integer[NECROMASTERY_KEY]
        if stack <= MAX_SOUL_STACK then
            set trig = LaunchMissileDummyById(victim, killer, SOUL_MISSILE_ID, "NecromasteryMissileOnHit", 3000, false, true)
            set trig = null
            call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\ZigguratMissile\\ZigguratMissile.mdl", GetUnitX(victim), GetUnitY(victim)))
        endif

        set killer = null
        set victim = null
    endfunction

    private function HandleOwnerDeath takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer uh = GetHandleId(owner)
        local integer stack = Table[uh].integer[NECROMASTERY_KEY]
        local integer level = GetUnitAbilityLevel(owner, NECROMASTERY_ABILITY_ID)
        local real oldBonus = Table[uh].real[NECROMASTERY_KEY]

        set stack = R2I(stack * .7)
        call UnitAddStateBonus(owner, -oldBonus, UNIT_BONUS_ATTACK_DAMAGE)
        call UnitAddStateBonus(owner, stack * level, UNIT_BONUS_ATTACK_DAMAGE)

        set Table[uh].integer[NECROMASTERY_KEY] = stack
        set Table[uh].real[NECROMASTERY_KEY] = stack * level

        call MHAbility_SetChargeCount(owner, NECROMASTERY_ABILITY_ID, stack)
        call UpdateAbilityUberTip(owner)

        set owner = null
    endfunction

    private function HandleUnitDeath takes unit killer, unit victim returns nothing
        if IsUnitIllusion(victim) then
            return
        endif
        if not IsUnitType(killer, UNIT_TYPE_HERO) then
            set killer = PlayerHeroes[GetPlayerId(GetOwningPlayer(killer))]
        endif
        if GetUnitAbilityLevel(killer, NECROMASTERY_ABILITY_ID) > 0 then
            call HandleKillUnit()
        endif
        if GetUnitAbilityLevel(victim, NECROMASTERY_ABILITY_ID) > 0 then
            call HandleOwnerDeath()
        endif
    endfunction

    function NecromasteryOnUnitDeath takes nothing returns nothing
        call HandleUnitDeath(UEKillingUnit, UEDyingUnit)
    endfunction

    function NecromasteryOnInitializer takes nothing returns nothing
        call RegisterUnitDeathMethod("NecromasteryOnUnitDeath")
    endfunction

endscope
