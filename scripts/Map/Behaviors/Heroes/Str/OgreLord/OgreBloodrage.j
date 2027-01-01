scope OgreBloodrage

    // 血之狂暴 A0EC
    function OgreBloodrageOnSpellEffect takes nothing returns nothing
        local unit targetUnit
        local unit HNI
        if not UnitHasSpellShield(GetSpellTargetUnit()) or IsUnitAlly(GetSpellTargetUnit(), GetTriggerPlayer()) then
            set targetUnit = GetSpellTargetUnit()
            set HNI = CreateUnit(GetOwningPlayer(targetUnit),'e00E', GetUnitX(targetUnit), GetUnitY(targetUnit), 0)
            call UnitAddAbility(HNI,'A2TN')
            call SaveUnitHandle(HY, GetHandleId(HNI), 0, GetTriggerUnit())
            call IssueTargetOrderById(HNI, 852111, targetUnit)
            call RemoveSavedHandle(HY, GetHandleId(HNI), 0)
        endif
        set targetUnit = null
        set HNI = null
    endfunction

    function OgreBloodrageOnSpellCast takes nothing returns nothing
        if GetSpellTargetUnit() != GetTriggerUnit() and IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) and(LoadBoolean(HY, GetHandleId(GetOwningPlayer(GetSpellTargetUnit())), 139)) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), GetObjectName('n038'))
        endif
    endfunction

endscope
