scope CallDown

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_IS_UPGRADED = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_X = 6
        private constant integer HY_KEY_Y = 7
        private constant integer HY_KEY_MARKER_FX = 32
        private constant integer HY_KEY_FOG = 42
    endglobals

    private function OnStageUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        local group enumGroup
        local integer stage = GetTriggerEvalCount(trig)
        local fogmodifier fog = LoadFogModifierHandle(HY, h, HY_KEY_FOG)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit first
        if stage == 1 then
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\Calldown_FlyUp.mdx", caster, "chest"))
        elseif stage == 2 then
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\Calldown_FlyUp.mdx", caster, "chest"))
        elseif stage == 3 then
            call DestroyEffect(AddSpecialEffect("war3mapImported\\Calldown_FlyDown.mdx", x, y))
        elseif stage == 4 then
            set enumGroup = AllocationGroup(440)
            set TempUnit = caster
            call GroupEnumUnitsInArea(enumGroup, x, y, 600, Condition(function FilterLivingEnemyNonStructureNonWard))
            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call UnitDamageTargetEx(caster, first, 1, level * 50 + 200)
                call UnitAddAbilityToTimed(first, 'A1T3', 1, 2, 'B0DG')
                call GroupRemoveUnit(enumGroup, first)
            endloop
            call DeallocateGroup(enumGroup)
            call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\DemolisherFireMissile\\DemolisherFireMissile.mdl", x, y))
        elseif stage == 5 then
            call DestroyEffect(AddSpecialEffect("war3mapImported\\Calldown_FlyDown.mdx", x, y))
        elseif stage == 6 then
            set enumGroup = AllocationGroup(441)
            set TempUnit = caster
            call GroupEnumUnitsInArea(enumGroup, x, y, 600, Condition(function FilterLivingEnemyNonStructureNonWard))
            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                if LoadBoolean(HY, h, HY_KEY_IS_UPGRADED) then
                    call UnitDamageTargetEx(caster, first, 1, level * 50 + 50 + 75)
                else
                    call UnitDamageTargetEx(caster, first, 1, level * 50 + 50)
                endif
                call UnitAddAbilityToTimed(first, 'A1ST', 1, 4, 'B0DE')
                call GroupRemoveUnit(enumGroup, first)
            endloop
            call DeallocateGroup(enumGroup)
            call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\DemolisherFireMissile\\DemolisherFireMissile.mdl", x, y))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_MARKER_FX))
            call FogModifierStop(fog)
            call DestroyFogModifier(fog)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        set enumGroup = null
        set fog = null
        return false
    endfunction

    function CallDownOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local string markerModel = ""
        local fogmodifier fog = CreateFogModifierRadius(GetOwningPlayer(caster), FOG_OF_WAR_VISIBLE, x, y, 450, true, true)
        call FogModifierStart(fog)
        if IsPlayerAlly(LocalPlayer, GetOwningPlayer(caster)) or IsPlayerObserverEx(LocalPlayer) then
            set markerModel = "war3mapImported\\CallDown_4.mdx"
        endif
        call TriggerRegisterTimerEvent(trig, .1, false)
        call TriggerRegisterTimerEvent(trig, .8, false)
        call TriggerRegisterTimerEvent(trig, 1.6, false)
        call TriggerRegisterTimerEvent(trig, 2, false)
        call TriggerRegisterTimerEvent(trig, 3.6, false)
        call TriggerRegisterTimerEvent(trig, 4, false)
        call TriggerAddCondition(trig, Condition(function OnStageUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, GetSpellAbilityId() == 'A235')
        call SaveReal(HY, h, HY_KEY_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_Y, y * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_MARKER_FX, AddSpecialEffect(markerModel, x, y))
        call SaveFogModifierHandle(HY, h, HY_KEY_FOG, fog)
        set trig = null
        set caster = null
        set fog = null
    endfunction

endscope
