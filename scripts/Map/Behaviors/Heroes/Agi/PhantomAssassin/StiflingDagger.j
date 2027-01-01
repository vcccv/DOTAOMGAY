scope StiflingDagger

    globals
        constant integer SKILL_INDEX_STIFLING_DAGGER = GetHeroSKillIndexBySlot(HERO_INDEX_PHANTOM_ASSASSIN, 1)

        private constant integer HY_KEY_MELEE_ATTACK = 0
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CRIT_DATA = 6
    endglobals

    function StiflingDaggerOnMissileHit takes nothing returns nothing
        local integer h = GetHandleId(GetTriggeringTrigger())
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real damage = level * 40 + 20
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local boolean isCrit = LoadBoolean(HY, h, HY_KEY_CRIT_DATA)
        local boolean isDummyOwner = false
        if isCrit then
            set damage = damage * LoadReal(HY, h, HY_KEY_CRIT_DATA)
        endif
        call UnitAddPermanentAbility(dummy, 'A0YL')
        call SetUnitAbilityLevel(dummy, 'A0YL', level)
        call IssueTargetOrderById(dummy, 852075, target)
        if IsUnitType(target, UNIT_TYPE_HERO) then
            set damage = damage / 2
        endif

        if UnitAlive(target) and LoadBoolean(HY, h, HY_KEY_MELEE_ATTACK) then
            call UnitLaunchAttack(caster, target)
        endif

        call UnitDamageTargetEx(caster, target, 3, damage)

        if isCrit then
            call CommonTextTag(I2S(R2I(damage)) + "!", 3, target, .02, 255, 0, 0, 255)
        endif

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
            set isDummyOwner = true
        endif
        // 莲花清莲宝珠反射
        if isDummyOwner == false and GetUnitAbilityLevel(target, 'A3E9') == 1 and IsUnitMagicImmune(caster) == false then
            set Q2 = level
            set TempUnit = caster
            set MissileHitTargetUnit = target
            call ExecuteFunc("StiflingDaggerOnEchoShellReflect")
        endif
        set caster = null
        set target = null
        set dummy = null
    endfunction

    private function LaunchDagger takes unit caster, unit target, integer level returns nothing
        local trigger trig
        local integer h
        if IsUnitDummy(caster) then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        set trig = LaunchMissileDummyById(caster, target, 'h010', "StiflingDaggerOnMissileHit", 1200, false, true)
        set h = GetHandleId(trig)

        if IsUnitType(caster, UNIT_TYPE_MELEE_ATTACKER) then
            call SaveBoolean(HY, h, HY_KEY_MELEE_ATTACK, true)
        else
            call UnitLaunchAttack(caster, target)
        endif

        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_CRIT_DATA, level - 1)
        set trig = null
        set caster = null
    endfunction

    function StiflingDaggerOnEchoShellReflect takes nothing returns nothing
        call PlayLotusReflectEffect(MissileHitTargetUnit)
        if UnitHasSpellShield(TempUnit) == false then
            call LaunchDagger(MissileHitTargetUnit, TempUnit, Q2)
        endif
    endfunction

    function StiflingDaggerOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call LaunchDagger(GetTriggerUnit(), GetSpellTargetUnit(), GetUnitAbilityLevel(GetTriggerUnit(), 'A0YM'))
        endif
    endfunction

endscope
