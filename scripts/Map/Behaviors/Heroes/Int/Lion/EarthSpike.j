scope EarthSpike

    //***************************************************************************
    //*
    //*  裂地尖刺
    //*
    //***************************************************************************
    function EarthSpikeOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit spellTarget = GetSpellTargetUnit()
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real angle
        local real tx
        local real ty
        local integer level = GetUnitAbilityLevel(caster, 'A0X5')
        local real damage
        local real stunDuration
        local unit blockedTarget = null
        local real distance = 700. + GetUnitCastRangeBonus(caster)

        if spellTarget != null then
            set tx = GetUnitX(spellTarget)
            set ty = GetUnitY(spellTarget)
        else
            set tx = GetSpellTargetX()
            set ty = GetSpellTargetY()
        endif

        set angle = Atan2(ty - sy, tx - sx)
        set tx = sx + distance * Cos(angle)
        set ty = sy + distance * Sin(angle)

        if level == 1 then
            set damage = 60
            set stunDuration = 0.5
        elseif level == 2 then
            set damage = 130
            set stunDuration = 1
        elseif level == 3 then
            set damage = 200
            set stunDuration = 1.5
        elseif level == 4 then
            set damage = 260
            set stunDuration = 2
        endif

        if spellTarget != null and UnitHasSpellShield(spellTarget) then
            set blockedTarget = spellTarget
        endif

        call UnitSpellEffectImpale(caster, blockedTarget, damage, stunDuration, 0.52, sx, sy, tx, ty, 150, null, true, 1600)

        set caster = null
        set spellTarget = null
        set blockedTarget = null
    endfunction

endscope
