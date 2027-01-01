scope Assassinate

    globals
        private constant integer TARGET_VISION_ABILITY_ID = 'A313'
        private constant integer TARGET_BUFF_ID = 'B06H'

        private constant integer HY_KEY_MISSILE_FX = -1
        private constant integer HY_KEY_LEVEL = 10
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_VISION_DUMMY = 19
        private constant integer HY_KEY_OVERHEAD_FX = 32
        private constant integer HY_KEY_MISSILE_DUMMY = 45
    endglobals

    function AssassinateOnMissileHit takes nothing returns nothing
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local integer h = GetHandleId(GetTriggeringTrigger())
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real damageValue = 205 + 150 * level
        local group g = AllocationGroup(258)
        local unit first

        call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 275, Condition(function FilterLivingEnemyNotMagicImmune))
        call GroupRemoveUnit(g, target)
        call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\Mortar\\MortarMissile.mdl", GetUnitX(target), GetUnitY(target)))
        loop
            set first = FirstOfGroup(g)
        exitwhen first == null
            call UnitDamageTargetEx(caster, first, 1, damageValue)
            call GroupRemoveUnit(g, first)
        endloop
        call DestroyEffect(LoadEffectHandle(HY, GetHandleId(LoadUnitHandle(HY, h, HY_KEY_MISSILE_DUMMY)), HY_KEY_MISSILE_FX))
        call DeallocateGroup(g)

        set g = null
        set caster = null
        set target = null
    endfunction

    function AssassinateUpgradedOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger t = LaunchMissileDummyById(caster, target, 'n07D', "AssassinateOnMissileHit", 2500, false, true)
        local integer h = GetHandleId(t)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_MISSILE_DUMMY)
        local effect missileFx = AddSpecialEffectTarget("Abilities\\Weapons\\CannonTowerMissile\\CannonTowerMissile.mdl", dummy, "origin")

        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveEffectHandle(HY, GetHandleId(dummy), HY_KEY_MISSILE_FX, missileFx)

        set missileFx = null
        set dummy = null
        set t = null
        set caster = null
        set target = null
    endfunction

    private function OnChannelCleanup takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_VISION_DUMMY)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local effect markerFx = LoadEffectHandle(HY, h, HY_KEY_OVERHEAD_FX)
        local player ownerPlayer = GetOwningPlayer(caster)

        call DestroyEffect(markerFx)
        call RemoveUnit(dummy)
        call UnitRemoveAbility(target, TARGET_BUFF_ID)
        call UnitRemoveAbility(target, TARGET_VISION_ABILITY_ID)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        set caster = null
        set dummy = null
        set target = null
        set markerFx = null
        set ownerPlayer = null
        return false
    endfunction

    function AssassinateOnSpellChannel takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local player ownerPlayer = GetOwningPlayer(caster)
        local unit dummy
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local string effectPath = "effects\\Snipe Target.mdx"

        if IsPlayerAlly(LocalPlayer, ownerPlayer) or IsPlayerObserverEx(LocalPlayer) then
            set effectPath = ""
        endif
        call UnitAddPermanentAbility(target, TARGET_VISION_ABILITY_ID)
        call GHX(target, caster, TARGET_VISION_ABILITY_ID)
        set dummy = CreateUnit(GetOwningPlayer(target), 'e01R', 0, 0, 0)
        call UnitAddPermanentAbility(dummy, 'A0NI')
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_VISION_DUMMY, dummy)
        call SaveEffectHandle(HY, h, HY_KEY_OVERHEAD_FX, AddSpecialEffectTarget(effectPath, target, "overhead"))
        call TriggerRegisterTimerEvent(t, 4, false)
        call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerAddCondition(t, Condition(function OnChannelCleanup))

        set t = null
        set caster = null
        set target = null
        set dummy = null
        set ownerPlayer = null
    endfunction

endscope
