scope AnchorSmash

    //***************************************************************************
    //*
    //*  锚击
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ANCHOR_SMASH = GetHeroSKillIndexBySlot(HERO_INDEX_TIDEHUNTER, 3)

        private constant integer HY_KEY_CASTER = 2
    endglobals

    function AnchorSmashOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(400)
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A226')
        local real damage = 50 * level + 25
        local unit first

        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 500, Condition(function FilterLivingEnemyNonStructureNonWard))
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\CrushingWave\\CrushingWaveDamage.mdl", first, "chest"))
            call UnitDamageTargetEx(caster, first, 2, damage)
            call UnitAddAbilityToTimed(first, 'A228', 1, 6, 'B0E8')
            call UnitMakeAbilityPermanent(first, true, 'A227')
            call GroupRemoveUnit(g, first)
        endloop

        call DeallocateGroup(g)
        set g = null
        set first = null
        set caster = null
    endfunction

    private function OnAnimReset takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)

        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        call SetUnitTimeScale(caster, 1)

        set trig = null
        set caster = null
        return false
    endfunction

    function AnchorSmashOnSpellCast takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()

        call TriggerRegisterTimerEvent(trig, .3, false)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnAnimReset))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SetUnitTimeScale(caster, 2)

        set trig = null
        set caster = null
    endfunction

endscope
