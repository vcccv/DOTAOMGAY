scope Shadowraze

    //***************************************************************************
    //*
    //*  毁灭阴影
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SHADOWRAZE = GetHeroSKillIndexBySlot(HERO_INDEX_SHADOW_FIEND, 1)
        constant integer SHADOWRAZE_Z_ABILITY_ID = 'A0EY'
        constant integer SHADOWRAZE_X_ABILITY_ID = 'A0FH'
        constant integer SHADOWRAZE_C_ABILITY_ID = 'A0F0'

        private constant integer SHADOWRAZE_FX_DUMMY_ID = 'e006'

        private unit enumCaster = null
        private integer enumLevel = 0
    endglobals

    private function IsValidTarget takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = not IsUnitType(candidate, UNIT_TYPE_STRUCTURE) and IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(candidate)) and not IsUnitWard(candidate)

        set candidate = null
        return ok
    endfunction

    private function OnEnumDealDamage takes nothing returns nothing
        call UnitDamageTargetEx(enumCaster, GetEnumUnit(), 1, 25 + 75 * enumLevel)
    endfunction

    function ShadowrazeOnSpellEffect takes nothing returns boolean
        local unit caster = GetTriggerUnit()
        local real distance = 0.
        local real facingDeg
        local real x
        local real y
        local group g = AllocationGroup(369)

        if IsUnitWard(caster) then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif

        if GetSpellAbilityId() == SHADOWRAZE_Z_ABILITY_ID then
            set distance = 200
        elseif GetSpellAbilityId() == SHADOWRAZE_X_ABILITY_ID then
            set distance = 450
        elseif GetSpellAbilityId() == SHADOWRAZE_C_ABILITY_ID then
            set distance = 700
        endif

        set facingDeg = GetUnitFacing(caster)
        set x = GetWidgetX(caster) + distance * Cos(facingDeg * bj_DEGTORAD)
        set y = GetWidgetY(caster) + distance * Sin(facingDeg * bj_DEGTORAD)
        set enumCaster = caster
        set enumLevel = GetUnitAbilityLevel(caster, GetSpellAbilityId())

        call UnitApplyTimedLife(CreateUnit(GetOwningPlayer(caster), SHADOWRAZE_FX_DUMMY_ID, x, y, 0), 'BTLF', 2)
        call GroupEnumUnitsInArea(g, x, y, 275, Condition(function IsValidTarget))
        call ForGroup(g, function OnEnumDealDamage)
        call DeallocateGroup(g)

        set caster = null
        set g = null
        return false
    endfunction

    function ShadowrazeOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, SHADOWRAZE_Z_ABILITY_ID)

        if level == 1 then
            call UnitAddPermanentAbility(owner, SHADOWRAZE_C_ABILITY_ID)
            call UnitAddPermanentAbility(owner, SHADOWRAZE_X_ABILITY_ID)
        else
            call SetUnitAbilityLevel(owner, SHADOWRAZE_C_ABILITY_ID, level)
            call SetUnitAbilityLevel(owner, SHADOWRAZE_X_ABILITY_ID, level)
        endif

        set owner = null
    endfunction

endscope
