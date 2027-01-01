scope GodsStrength

    globals
        private constant integer HY_KEY_CASTER = 0
    endglobals

    private function OnExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        call UnitRemoveAbility(caster, 'A0WO')
        call UnitRemoveAbility(caster, 'A43G')
        call UnitRemoveAbility(caster, 'B009')
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)
        set caster = null
        set tm = null
    endfunction

    function GodsStrengthOnSpellEffect takes nothing returns nothing
        local timer tm
        local integer h
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        if not UnitAlive(caster) then
            set caster = null
            return
        endif
        set tm = CreateTimer()
        set h = GetHandleId(tm)
        call TimerStart(tm, 25, false, function OnExpired)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\BattleCryCaster.mdx", caster, "overhead"))
        call UnitAddPermanentAbility(caster, 'A0WO')
        call UnitMakeAbilityPermanent(caster, true, 'A0WM')
        call SetUnitAbilityLevel(caster, 'A0WM', level)
        call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'A0WO', false)
        if GetSpellAbilityId() == 'A43D' then
            call UnitAddPermanentAbility(caster, 'A43G')
            call UnitMakeAbilityPermanent(caster, true, 'A43F')
            call SetUnitAbilityLevel(caster, 'A43F', level)
            call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'A43G', false)
        endif
        set caster = null
        set tm = null
    endfunction

endscope
