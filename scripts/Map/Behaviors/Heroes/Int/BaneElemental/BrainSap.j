scope BrainSap

    //***************************************************************************
    //*
    //*  蚀脑
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_BRAIN_SAP = GetHeroSKillIndexBySlot(HERO_INDEX_BANE_ELEMENTAL, 2)

        private constant integer BRAIN_SAP_ABILITY_ID = 'A0GK'

        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TARGET = 1
    endglobals

    private function OnBrainSapExpired takes nothing returns nothing
        local timer expired = GetExpiredTimer()
        local integer h = GetHandleId(expired)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = GetUnitAbilityLevel(caster, BRAIN_SAP_ABILITY_ID)
        local real damage = 20 + 70 * level

        if not IsUnitType(caster, UNIT_TYPE_HERO) then
            if HaveSavedHandle(HY, GetHandleId(caster), 0) then
                set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
            endif
        endif

        call UnitDamageTargetEx(caster, target, 3, damage)
        if GetWidgetLife(caster) > 1 then
            call SetWidgetLife(caster, GetWidgetLife(caster) + damage)
        endif

        call FlushChildHashtable(HY, h)
        call DestroyTimer(expired)

        set target = null
        set caster = null
        set expired = null
    endfunction

    function BrainSapOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)

        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, GetSpellTargetUnit())
            call TimerStart(tm, 0, false, function OnBrainSapExpired)
        else
            call DestroyTimer(tm)
        endif

        set tm = null
    endfunction

endscope
