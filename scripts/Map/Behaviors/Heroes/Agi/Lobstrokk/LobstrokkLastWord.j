scope LobstrokkLastWord

    // 遗言 A33Q
    private function OnSpellEnd takes nothing returns nothing
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit whichUnit = LoadUnitHandle(HY, h, 0)
        local unit QTA = LoadUnitHandle(HY, h, 1)
        local unit d
        if GetTriggerEventId() == EVENT_UNIT_SPELL_ENDCAST then
            set d = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(whichUnit), GetUnitY(whichUnit), 0)
            call UnitAddAbility(d,'A33T')
            call SetUnitAbilityLevel(d,'A33T', GetUnitAbilityLevel(QTA,'A33O'))
            call IssueTargetOrderById(d, 852585, whichUnit)
            set d = null
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)
        set t = null
        set whichUnit = null
        set QTA = null
    endfunction

    private function IsAuraSource takes nothing returns boolean
        return IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitDeath(GetFilterUnit()) == false and IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(GetTriggerUnit())) and GetUnitAbilityLevel(GetFilterUnit(),'A33O')> 0
    endfunction

    private function TrackCast takes unit whichUnit, integer T0V returns nothing
        local trigger t
        local integer h
        local group g
        local unit QTA
        if OER(T0V) == false then
            return
        endif
        set t = CreateTrigger()
        set h = GetHandleId(t)
        set g = AllocationGroup(489)
        call GroupEnumUnitsInArea(g, GetUnitX(whichUnit), GetUnitY(whichUnit), 800, Condition(function IsAuraSource))
        set QTA = FirstOfGroup(g)
        call DeallocateGroup(g)
        set g = null
        call TriggerRegisterTimerEvent(t, 10, false)
        call TriggerRegisterUnitEvent(t, whichUnit, EVENT_UNIT_SPELL_ENDCAST)
        call TriggerAddCondition(t, Condition(function OnSpellEnd))
        call SaveUnitHandle(HY, h, 0, whichUnit)
        call SaveUnitHandle(HY, h, 1, QTA)
        set QTA = null
        set t = null
    endfunction

    function LobstrokkLastWordOnSpellEffect takes nothing returns nothing
        if GetUnitAbilityLevel(GetTriggerUnit(),'B0H0')> 0 then
            call TrackCast(GetTriggerUnit(), GetSpellAbilityId())
        endif
    endfunction

    function LobstrokkLastWordOnInit takes nothing returns nothing
        call RegisterSpellEffectFunc("LobstrokkLastWordOnSpellEffect")
    endfunction

endscope
