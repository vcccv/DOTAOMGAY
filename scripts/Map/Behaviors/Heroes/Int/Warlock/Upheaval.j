scope Upheaval

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_DUMMY = 19

        private unit enumCaster = null
        private integer enumSlowLevel = 0
    endglobals

    private function IsValidTarget takes nothing returns boolean
        return IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(enumCaster)) and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and not IsUnitWard(GetFilterUnit()) and GetWidgetLife(GetFilterUnit()) > 1
    endfunction

    private function ApplyUpheavalSlow takes unit target, integer slowTier returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local integer abilityId
        local integer abilityLevel

        if slowTier > 12 then
            set slowTier = 12
        elseif slowTier < 1 then
            set slowTier = 1
        endif
        set abilityId = 'A3HN' + (slowTier - 1) / 4
        set abilityLevel = ModuloInteger(slowTier, 4)
        if abilityLevel == 0 then
            set abilityLevel = 4
        endif
        call UnitAddAbility(dummy, abilityId)
        call SetUnitAbilityLevel(dummy, abilityId, abilityLevel)
        call IssueTargetOrderById(dummy, 852075, target)
        call EXPauseUnit(dummy, false)

        set dummy = null
    endfunction

    private function OnEnumApplySlow takes nothing returns nothing
        call ApplyUpheavalSlow(GetEnumUnit(), enumSlowLevel)
    endfunction

    private function PulseUpheaval takes unit dummy, unit caster returns nothing
        local group g = AllocationGroup(410)

        set enumCaster = caster
        call GroupEnumUnitsInArea(g, GetUnitX(dummy), GetUnitY(dummy), 675, Condition(function IsValidTarget))
        call ForGroup(g, function OnEnumApplySlow)
        call DeallocateGroup(g)

        set enumCaster = null
        set g = null
    endfunction

    private function OnUpheavalTick takes nothing returns nothing
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)

        if GetTriggerEvalCount(t) > 22 then
            call KillUnit(dummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call EXStopUnit(LoadUnitHandle(HY, h, HY_KEY_CASTER))
        else
            call SetUnitAnimation(dummy, "birth")
            set caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
            set enumSlowLevel = GetTriggerExecCount(t) * LoadInteger(HY, h, HY_KEY_LEVEL) / 2
            call PulseUpheaval(dummy, caster)
        endif

        set t = null
        set dummy = null
        set caster = null
    endfunction

    function UpheavalOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e01G', GetSpellTargetX(), GetSpellTargetY(), 0)

        call TriggerRegisterTimerEvent(t, .5, true)
        call TriggerAddAction(t, function OnUpheavalTick)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))

        set caster = null
        set dummy = null
        set t = null
    endfunction

    function UpheavalOnHeroInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue('A0JE')
    endfunction

endscope
