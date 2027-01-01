scope ColdEmbrace

    globals
        private constant integer HT_KEY_TARGET = 0
        private constant integer HT_KEY_TICKS = 0
        private constant integer HT_KEY_HEAL_RATIO = 0
        private constant integer HT_KEY_REF_COUNT = 'A516'
    endglobals

    private function OnHealTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local integer ticks = LoadInteger(ObjectHashTable, h, HT_KEY_TICKS)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET)
        if ticks == 40 or IsUnitDeath(target) or IsUnitHidden(target) or (C5X(target) == false and ticks > 4) then
            set ticks = 1
            loop
            exitwhen ticks == 10
                call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, ticks))
                set ticks = ticks + 1
            endloop
            set h = GetHandleId(target)
            set ticks = LoadInteger(ObjectHashTable, h, HT_KEY_REF_COUNT)
            if ticks == 1 then
                call UnitRemoveAbility(target, 'A516')
            endif
            call SaveInteger(ObjectHashTable, h, HT_KEY_REF_COUNT, ticks - 1)
            call DestroyTimerAndFlushHT_P(t)
            set t = null
            set target = null
            return
        endif
        call SetWidgetLife(target, GetWidgetLife(target) + 2 + GetUnitState(target, UNIT_STATE_MAX_LIFE) * LoadReal(ObjectHashTable, h, HT_KEY_HEAL_RATIO))
        call SaveInteger(ObjectHashTable, h, HT_KEY_TICKS, ticks + 1)
        set t = null
        set target = null
    endfunction

    function ColdEmbraceOnSpellEffect takes nothing returns nothing
        local timer t = null
        local integer h
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        call UnitAddAbility(dummy, 'A2LG')
        if IssueTargetOrderById(dummy, 852095, target) then
            set t = CreateTimer()
            set h = GetHandleId(t)
            call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, target)
            call SaveReal(ObjectHashTable, h, HT_KEY_HEAL_RATIO, GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))], 'A2LB') * .001 + .002)
            call SaveInteger(ObjectHashTable, h, HT_KEY_TICKS, 0)
            call SaveEffectHandle(ObjectHashTable, h, 1, AddSpecialEffectTarget("war3mapImported\\Cryofreeze5.mdx", target, "hand right"))
            call SaveEffectHandle(ObjectHashTable, h, 2, AddSpecialEffectTarget("war3mapImported\\Cryofreeze5.mdx", target, "hand left"))
            call SaveEffectHandle(ObjectHashTable, h, 3, AddSpecialEffectTarget("war3mapImported\\Cryofreeze5.mdx", target, "foot right"))
            call SaveEffectHandle(ObjectHashTable, h, 4, AddSpecialEffectTarget("war3mapImported\\Cryofreeze5.mdx", target, "foot left"))
            call SaveEffectHandle(ObjectHashTable, h, 5, AddSpecialEffectTarget("war3mapImported\\Cryofreeze5.mdx", target, "foot right mount rear"))
            call SaveEffectHandle(ObjectHashTable, h, 6, AddSpecialEffectTarget("war3mapImported\\Cryofreeze5.mdx", target, "foot left mount rear"))
            call SaveEffectHandle(ObjectHashTable, h, 7, AddSpecialEffectTarget("war3mapImported\\Cryofreeze5.mdx", target, "head"))
            call SaveEffectHandle(ObjectHashTable, h, 8, AddSpecialEffectTarget("war3mapImported\\Cryofreeze5.mdx", target, "chest"))
            call SaveEffectHandle(ObjectHashTable, h, 9, AddSpecialEffectTarget("war3mapImported\\Cryofreeze5.mdx", target, GetHeroWeaponAttachPointName(target)))
            call UnitAddAbility(target, 'A516')
            call SaveInteger(ObjectHashTable, GetHandleId(target), HT_KEY_REF_COUNT, LoadInteger(ObjectHashTable, GetHandleId(target), HT_KEY_REF_COUNT) + 1)
            call TimerStart(t, .1, true, function OnHealTick)
            set t = null
        endif
        set dummy = null
        set target = null
        set caster = null
        set t = null
    endfunction

endscope
