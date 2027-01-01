
scope CullingBlade

    globals
        constant integer SKILL_INDEX_CULLING_BLADE = GetHeroSKillIndexBySlot(HERO_INDEX_AXE, 4)

        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_HAS_SCEPTER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_ABIL_ID = 1

        private real enumBuffDuration = 0.
    endglobals

    private function OnGrantHasteBuff takes nothing returns nothing
        call UnitAddAbilityToTimed(GetEnumUnit(), 'A2IB', 1, enumBuffDuration, 'B0FV')
    endfunction

    private function OnExecuteDelay takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real curHp = GetWidgetLife(target)
        local integer abilId = LoadInteger(HY, h, HY_KEY_ABIL_ID)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit dummy
        local boolean hasScepter = LoadBoolean(HY, h, HY_KEY_HAS_SCEPTER)
        local group g
        local real killThreshold = 999
        if hasScepter then
            if level == 1 then
                set killThreshold = 300
            elseif level == 2 then
                set killThreshold = 450
            else
                set killThreshold = 625
            endif
            set enumBuffDuration = 10.
        else
            set killThreshold = 150 + 100 * level
            set enumBuffDuration = 6.
        endif
        if curHp <= killThreshold then
            call PlaySoundOnUnitBJ(snd_CullingBladeKill, 100, target)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile.mdl", target, "overhead"))
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', 0, 0, 0)
            if IsUnitType(target, UNIT_TYPE_SUMMONED) == false then
                call UnitRemoveBuffs(target, true, true)
            endif
            call UnitRemoveAbility(target, 'Aetl')
            call UnitDamageTargetEx(dummy, target, 4, 100000000)
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\AxeUltiMSFX_01.mdx", caster, "origin"))
            set g = AllocationGroup(304)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 925, Condition(function B7O))
            call ForGroup(g, function OnGrantHasteBuff)
            call DeallocateGroup(g)
            if IsUnitType(target, UNIT_TYPE_HERO) and IsUnitType(caster, UNIT_TYPE_HERO) then
                call EndUnitAbilityCooldown(caster, abilId)
            endif
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)
        set caster = null
        set target = null
        set dummy = null
        set g = null
        set tm = null
    endfunction

    // 淘汰之刃
    function CullingBladeOnSpellEffect takes nothing returns nothing
        local timer tm
        local integer h
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, GetSpellTargetUnit())
            call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(GetTriggerUnit(), GetSpellAbilityId()))
            call SaveInteger(HY, h, HY_KEY_ABIL_ID, GetSpellAbilityId())
            if GetSpellAbilityId() == 'A1MR' then
                call SaveBoolean(HY, h, HY_KEY_HAS_SCEPTER, true)
            endif
            call TimerStart(tm, 0, false, function OnExecuteDelay)
            set tm = null
        endif
    endfunction

endscope
