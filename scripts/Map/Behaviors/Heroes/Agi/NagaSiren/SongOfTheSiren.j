scope SongOfTheSiren

    //***************************************************************************
    //*
    //*  海妖之歌
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SONG_OF_THE_SIREN = GetHeroSKillIndexBySlot(HERO_INDEX_NAGA_SIREN, 4)

        private constant integer SONG_ABILITY_ID = 'A07U'
        private constant integer SONG_SCEPTER_ABILITY_ID = 'A38E'
        private constant integer SONG_END_ABILITY_ID = 'A24E'
        private constant integer SONG_SLEEP_DUMMY_ABIL_ID = 'A07T'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_EFFECT = 32
        private constant integer HY_KEY_SLEPT_GROUP = 187

        private unit enumSleepDummy = null
        private group enumSleptGroup = null
        private group enumNearbyGroup = null
        private group enumLeavingGroup = null
    endglobals

    private function OnEnumWakeLeavingUnit takes nothing returns nothing
        local unit target = GetEnumUnit()

        if not IsUnitInGroup(target, enumNearbyGroup) then
            call GroupAddUnit(enumLeavingGroup, target)
            call UnitRemoveAbility(target, 'B02J')
            call UnitRemoveAbility(target, 'BUsp')
            call UnitRemoveAbility(target, 'Bust')
        endif

        set target = null
    endfunction

    private function OnEnumWakeAll takes nothing returns nothing
        local unit target = GetEnumUnit()

        call UnitRemoveAbility(target, 'B02J')
        call UnitRemoveAbility(target, 'BUsp')
        call UnitRemoveAbility(target, 'Bust')

        set target = null
    endfunction

    private function OnEnumSleepUnit takes nothing returns nothing
        local unit target = GetEnumUnit()

        if not IsUnitInGroup(target, enumSleptGroup) then
            call SetUnitOwner(enumSleepDummy, GetOwningPlayer(target), false)
            if IssueTargetOrderById(enumSleepDummy, 852227, target) then
                call GroupAddUnit(enumSleptGroup, target)
            endif
        endif

        set target = null
    endfunction

    private function OnEnumScepterHeal takes nothing returns nothing
        local unit ally = GetEnumUnit()
        call SetWidgetLife(ally, GetWidgetLife(ally) + .08 * GetUnitState(ally, UNIT_STATE_MAX_LIFE) * .05)
        set ally = null
    endfunction

    private function IsAliveAllyFilter takes nothing returns boolean
        return IsUnitAlly(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit())
    endfunction

    private function OnSongUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local group g
        local group sleptGroup = LoadGroupHandle(HY, h, HY_KEY_SLEPT_GROUP)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEvalCount(trig) > 140 or (GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and GetSpellAbilityId() == SONG_END_ABILITY_ID) then
            call ToggleSkill.SetState(caster, SONG_ABILITY_ID, false)
            call ForGroup(sleptGroup, function OnEnumWakeAll)
            call DeallocateGroup(sleptGroup)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set g = AllocationGroup(226)
            set TempUnit = caster
            set enumSleepDummy = dummy
            set enumSleptGroup = sleptGroup
            // DCX 为公共敌方非魔免非建筑可催眠目标过滤器
            call GroupEnumUnitsInArea(g, x, y, 1250, Condition(function DCX))
            call ForGroup(g, function OnEnumSleepUnit)

            set enumNearbyGroup = g
            set enumLeavingGroup = AllocationGroup(227)
            call ForGroup(sleptGroup, function OnEnumWakeLeavingUnit)
            call GroupRemoveGroup(enumLeavingGroup, sleptGroup)

            set TempUnit = caster
            if GetUnitAbilityLevel(caster, SONG_SCEPTER_ABILITY_ID) > 0 then
                call GroupEnumUnitsInArea(g, x, y, 1250, Condition(function IsAliveAllyFilter))
                call ForGroup(g, function OnEnumScepterHeal)
            endif

            call DeallocateGroup(g)
            call DeallocateGroup(enumLeavingGroup)
        endif

        set trig = null
        set g = null
        set caster = null
        set sleptGroup = null
        set dummy = null
        return false
    endfunction

    function SongOfTheSirenOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)

        call UnitAddAbility(dummy, SONG_SLEEP_DUMMY_ABIL_ID)
        call ToggleSkill.SetState(caster, SONG_ABILITY_ID, true)
        call SetUnitAbilityCooldownAbsolute(caster, SONG_END_ABILITY_ID, 1.)

        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnSongUpdate))
        call SaveGroupHandle(HY, h, HY_KEY_SLEPT_GROUP, AllocationGroup(228))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\SongOfTheSiren_2.mdx", caster, "origin"))

        set trig = null
        set caster = null
        set dummy = null
    endfunction

endscope
