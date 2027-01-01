
scope SlardarSprint

    globals
        constant integer SKILL_INDEX_SLARDAR_SPRINT = GetHeroSKillIndexBySlot(HERO_INDEX_SLARDAR, 1)
    endglobals

    function SlardarSprintBuffOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitIncPhasedMovementCount(owner)
        set owner = null
    endfunction

    function SlardarSprintBuffOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitDecPhasedMovementCount(owner)
        set owner = null
    endfunction

    // 冲刺
    function SlardarSprintOnSpellEffect takes nothing returns nothing
        call RegisterAbilityAddMethod('B013', "SlardarSprintBuffOnAdd")
        call RegisterAbilityRemoveMethod('B013', "SlardarSprintBuffOnRemove")
    endfunction

endscope
