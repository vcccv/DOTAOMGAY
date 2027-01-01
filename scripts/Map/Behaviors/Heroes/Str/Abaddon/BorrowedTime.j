scope BorrowedTime

    // 注：UnitSpellEffect__BorrowedTime / D6I / D4I / D2IIII 因被 war3map.j 前段
    // 命令钩子 UUA（眩晕/吹风手动开启）与受击钩子 W4A（低血量自动触发）直接调用，
    // 按惯例保留在 war3map.j 中；伤害结算链路保留在 DamageSystem.j 中。

    function BorrowedTimeOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        call UnitSpellEffect__BorrowedTime(caster, GetHandleId(caster))
        set caster = null
    endfunction

    function BorrowedTimeOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer h = GetHandleId(owner)
        if (GetUnitAbilityLevel(owner, 'A0NS') == 1 or GetUnitAbilityLevel(owner, 'A1DA') == 1) and IsUnitIllusion(owner) == false then
            call SaveBoolean(ExtraHT, h, HTKEY_HAS_BORROWEDTIME, true)
            call TriggerRegisterUnitEvent(UnitEventMainTrig, owner, EVENT_UNIT_DAMAGED)
        endif
        set owner = null
    endfunction

endscope
