scope Reflection

    globals
        private constant integer HT_KEY_ILLUSION = 0
        private constant integer HT_KEY_TARGET = 1
        private constant integer HT_KEY_EFFECT = 2
    endglobals

    private function OnIllusionUpdate takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit illusion = LoadUnitHandle(ObjectHashTable, h, HT_KEY_ILLUSION)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET)
        if IsUnitDeath(target) or IsUnitDeath(illusion) then
            call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, HT_KEY_EFFECT))
            call KillUnit(illusion)
            call DestroyTimerAndFlushHT_P(tm)
        endif
        call IssueTargetOrderById(illusion, 851983, target)
        set illusion = null
        set target = null
        set tm = null
    endfunction

    function ReflectionOnSummon takes nothing returns nothing
        local integer dummyH = GetHandleId(GetTriggerUnit())
        local unit illusion = GetSummonedUnit()
        local unit target = LoadUnitHandle(ObjectHashTable, dummyH, 0)
        local timer tm = LoadTimerHandle(ObjectHashTable, dummyH, 1)
        local integer h = GetHandleId(tm)
        call SetUnitMoveSpeed(illusion, 522)
        call UnitAddAbility(illusion, 'Aloc')
        call SetUnitOwner(illusion, LoadPlayerHandle(ObjectHashTable, dummyH, 2), false)
        call IssueTargetOrderById(illusion, 851983, target)
        call SetUnitX(illusion, GetWidgetX(target) + 100 * Cos(GetRandomReal(-1.8, 1.8)))
        call SetUnitY(illusion, GetWidgetY(target) + 100 * Sin(GetRandomReal(-1.8, 1.8)))
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_ILLUSION, illusion)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, target)
        call SaveEffectHandle(ObjectHashTable, h, HT_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\UnholyPresence.mdx", target, "overhead"))
        call TimerStart(tm, .2, true, function OnIllusionUpdate)
        call FlushChildHashtable(ObjectHashTable, dummyH)
        set tm = null
        set target = null
        set illusion = null
    endfunction

    private function EnemyHeroFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitType(candidate, UNIT_TYPE_HERO) and IsUnitEnemy(TempUnit, GetOwningPlayer(candidate)) and IsAliveNotStrucNotWard(candidate) and IsUnitMagicImmune(candidate) == false and IsUnitVisibleToPlayer(candidate, GetOwningPlayer(TempUnit))
        set candidate = null
        return ok
    endfunction

    function ReflectionOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit first
        local integer level = GetUnitAbilityLevel(caster, 'A2KZ')
        local unit dummy
        local group enumGroup = AllocationGroup(398)
        set TempUnit = caster
        call GroupEnumUnitsInArea(enumGroup, GetUnitX(caster), GetUnitY(caster), 900, Condition(function EnemyHeroFilter))
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call UnitAddAbilityToTimed(first, 'A26T', 1, 1.5 + level, 'B0EJ')
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
            call SaveInteger(ObjectHashTable, GetHandleId(dummy), 'SPEL', 'A24K')
            call SaveUnitHandle(ObjectHashTable, GetHandleId(dummy), 0, first)
            call SaveTimerHandle(ObjectHashTable, GetHandleId(dummy), 1, CreateTimer())
            call SavePlayerHandle(ObjectHashTable, GetHandleId(dummy), 2, GetOwningPlayer(caster))
            call UnitAddPermanentAbility(dummy, 'A24K')
            call SetUnitAbilityLevel(dummy, 'A24K', level)
            call SaveUnitHandle(HY, GetHandleId(dummy), '0ILU', first)
            call TriggerRegisterUnitEvent(UnitEventMainTrig, dummy, EVENT_UNIT_SUMMON)
            call U1V(dummy, 852274, first)
            set dummy = null
            call GroupRemoveUnit(enumGroup, first)
        endloop
        call DeallocateGroup(enumGroup)
        call PlaySoundAtPosition(snd_Reflection, GetUnitX(caster), GetUnitY(caster))
        set caster = null
        set first = null
        set dummy = null
        set enumGroup = null
    endfunction

endscope
