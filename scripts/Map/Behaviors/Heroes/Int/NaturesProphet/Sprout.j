scope Sprout

    globals
        private real enumCenterX
        private real enumCenterY
    endglobals

    private function OnEnumPullCenter takes nothing returns nothing
        call SetUnitX(GetEnumUnit(), enumCenterX)
        call SetUnitY(GetEnumUnit(), enumCenterY)
    endfunction

    function SproutOnSpellEffect takes nothing returns nothing
        local integer idx
        local integer maxTrees
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local location targetLoc
        local real x
        local real y
        local group g = AllocationGroup(201)
        if target == null then
            set targetLoc = GetSpellTargetLoc()
        else
            set targetLoc = GetUnitLoc(target)
        endif
        set x = GetLocationX(targetLoc)
        set y = GetLocationY(targetLoc)
        set enumCenterX = x
        set enumCenterY = y
        if IsUnitAlly(caster, GetOwningPlayer(target)) or not UnitHasSpellShield(GetSpellTargetUnit()) then
            set TempUnit = caster
            call GroupEnumUnitsInRange(g, x, y, 150, Condition(function FilterLivingEnemyNonStructureNonWard))
            call BEX(CreateFogModifierRadiusLocBJ(true, GetOwningPlayer(caster), FOG_OF_WAR_VISIBLE, targetLoc, 1000.), 2 + GetUnitAbilityLevel(caster, 'A21E'))
            set idx = 1
            set maxTrees = 8
            loop
            exitwhen idx > maxTrees
                call RemoveDestructableTimed(CreateDestructableLoc('B005', VIX(targetLoc, 150., I2R(idx) * 45.), GetRandomReal(0, 360), 1, 0), 2 + GetUnitAbilityLevel(caster, 'A21E'))
                set idx = idx + 1
            endloop
        endif
        call RemoveLocation(targetLoc)
        call ForGroup(g, function OnEnumPullCenter)
        call DeallocateGroup(g)
        set caster = null
        set target = null
        set targetLoc = null
        set g = null
    endfunction

    function SproutOnSpellCast takes nothing returns nothing
        if IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) and LoadBoolean(HY, GetHandleId(GetOwningPlayer(GetSpellTargetUnit())), 139) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), GetObjectName('n038'))
        endif
    endfunction

endscope
