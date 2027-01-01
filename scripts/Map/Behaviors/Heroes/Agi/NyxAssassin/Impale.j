scope Impale

    globals
        private constant integer IMPALE_ABILITY_ID = 'A0X7'
    endglobals

    function ImpaleOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x1 = GetUnitX(caster)
        local real y1 = GetUnitY(caster)
        local real angle
        local real x2
        local real y2
        local integer level = GetUnitAbilityLevel(caster, IMPALE_ABILITY_ID)
        local real damage
        local real duration
        local unit blockedTarget = null
        local real distance = 700. + GetUnitCastRangeBonus(caster)

        if GetSpellTargetUnit() != null then
            set x2 = GetUnitX(GetSpellTargetUnit())
            set y2 = GetUnitY(GetSpellTargetUnit())
        else
            set x2 = GetSpellTargetX()
            set y2 = GetSpellTargetY()
        endif
        set angle = Atan2(y2 - y1, x2 - x1)
        set x2 = x1 + distance * Cos(angle)
        set y2 = y1 + distance * Sin(angle)

        if level == 1 then
            set damage = 80
            set duration = .75
        elseif level == 2 then
            set damage = 140
            set duration = 1.25
        elseif level == 3 then
            set damage = 200
            set duration = 1.75
        elseif level == 4 then
            set damage = 260
            set duration = 2.25
        endif

        if GetSpellTargetUnit() != null and UnitHasSpellShield(GetSpellTargetUnit()) then
            set blockedTarget = GetSpellTargetUnit()
        endif
        call UnitSpellEffectImpale(caster, blockedTarget, damage, duration, .52, x1, y1, x2, y2, 150, null, true, 1600)

        set caster = null
        set blockedTarget = null
    endfunction

endscope
