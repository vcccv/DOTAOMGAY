scope FreezingField

    globals
        private constant integer HY_KEY_SCEPTER_ENDED = 0
        private constant integer HY_KEY_SCEPTER_FX = 0
        private constant integer HY_KEY_IS_UPGRADED = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_INTERVAL = 5
        private constant integer HY_KEY_CASTER = 14

        private unit enumCaster
        private integer enumDamage
    endglobals

    private function OnEnumDamage takes nothing returns nothing
        call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 1, enumDamage)
    endfunction

    private function TriggerExplosion takes unit caster, real x, real y, integer level, boolean isUpgraded returns nothing
        local group g = AllocationGroup(155)
        set enumDamage = 20 + 50 * level
        if isUpgraded then
            set enumDamage = enumDamage + 50
        endif
        set enumCaster = caster
        set TempUnit = caster
        // 单次冰爆沿用原来的中心判定；扩大的是减速光环和冰爆生成区域。
        call GroupEnumUnitsInRange(g, x, y, 275, Condition(function FilterLivingEnemyNotMagicImmune))
        call ForGroup(g, function OnEnumDamage)
        call DeallocateGroup(g)
        set g = null
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer evalCount = GetTriggerEvalCount(trig)
        local integer quadrant = ModuloInteger(evalCount, 4) + 1
        local real angle
        local real distance
        local real x
        local real y
        set TempUnit = caster
        if quadrant == 1 then
            set angle = GetRandomReal(0, 90)
        elseif quadrant == 2 then
            set angle = GetRandomReal(90, 180)
        elseif quadrant == 3 then
            set angle = GetRandomReal(180, 270)
        else
            set angle = GetRandomReal(270, 360)
        endif
        set distance = GetRandomReal(140, 785)
        if evalCount > 150 or GetUnitAbilityLevel(caster, 'A03R') + GetUnitAbilityLevel(caster, 'A0AV') == 0 or (GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST and (GetSpellAbilityId() == 'A03R' or GetSpellAbilityId() == 'A0AV')) then
            if LoadBoolean(HY, h, HY_KEY_IS_UPGRADED) and not LoadBoolean(HY, h, HY_KEY_SCEPTER_ENDED) then
                call UnitRemoveAbility(caster, 'A0ST')
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_SCEPTER_FX))
            endif
            call UnitRemoveAbility(caster, 'A347')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call StopSound(snd_FreezingFieldLoop, false, true)
        else
            if LoadBoolean(HY, h, HY_KEY_IS_UPGRADED) and not LoadBoolean(HY, h, HY_KEY_SCEPTER_ENDED) and evalCount * LoadReal(HY, h, HY_KEY_INTERVAL) >= 2. then
                call UnitRemoveAbility(caster, 'A0ST')
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_SCEPTER_FX))
                call SaveBoolean(HY, h, HY_KEY_SCEPTER_ENDED, true)
            endif
            set x = GetUnitX(caster) + distance * Cos(angle * bj_DEGTORAD)
            set y = GetUnitY(caster) + distance * Sin(angle * bj_DEGTORAD)
            call DestroyEffect(AddSpecialEffect("effects\\SnowyBlizzardTarget.mdx", x, y))
            call TriggerExplosion(caster, x, y, level, LoadBoolean(HY, h, HY_KEY_IS_UPGRADED))
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    function FreezingFieldOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig
        local integer h
        local integer level
        local real interval = .07
        if not UnitAlive(caster) then
            set caster = null
            return
        endif
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call PlaySoundAtPosition(snd_FreezingFieldLoop, GetUnitX(caster), GetUnitY(caster))
        call UnitAddAbility(caster, 'A347')
        if GetSpellAbilityId() == 'A03R' then
            set level = GetUnitAbilityLevel(caster, 'A03R')
            call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, false)
        else
            call SetUnitAbilityLevel(caster, 'A347', 2)
            call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, true)
            set level = GetUnitAbilityLevel(caster, 'A0AV')
            call UnitAddPermanentAbility(caster, 'A0ST')
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Avatar\\AvatarCaster.mdl", caster, "origin"))
            call SaveEffectHandle(HY, h, HY_KEY_SCEPTER_FX, AddSpecialEffectTarget("Abilities\\Spells\\Human\\DivineShield\\DivineShieldTarget.mdl", caster, "origin"))
            call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'A0ST', false)
        endif
        call TriggerRegisterTimerEvent(trig, interval, true)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_INTERVAL, interval)
        set trig = null
        set caster = null
    endfunction

endscope
