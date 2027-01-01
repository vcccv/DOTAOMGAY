scope Empower

    //***************************************************************************
    //*
    //*  授予力量
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_EMPOWER = GetHeroSKillIndexBySlot(HERO_INDEX_MAGNUS, 2)

        private constant integer EMPOWER_ABILITY_ID = 'A037'
    endglobals

    function EmpowerOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, EMPOWER_ABILITY_ID)
        local integer cleaveBookId
        local integer cleaveAbilId

        if level == 1 then
            set cleaveBookId = 'A1Q0'
            set cleaveAbilId = 'A1PZ'
        elseif level == 2 then
            set cleaveBookId = 'A1Q1'
            set cleaveAbilId = 'A1PI'
        elseif level == 3 then
            set cleaveBookId = 'A1Q2'
            set cleaveAbilId = 'A1PY'
        elseif level == 4 then
            set cleaveBookId = 'A1Q3'
            set cleaveAbilId = 'A1PX'
        endif

        call UnitRemoveAbility(target, 'A1Q0')
        call UnitRemoveAbility(target, 'A1Q1')
        call UnitRemoveAbility(target, 'A1Q2')
        call UnitRemoveAbility(target, 'A1Q3')
        call UnitAddAbilityToTimed(target, cleaveBookId, 1, 40, 0)
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(target), cleaveBookId, false)
        call UnitMakeAbilityPermanent(target, true, cleaveAbilId)

        set caster = null
        set target = null
    endfunction

endscope
