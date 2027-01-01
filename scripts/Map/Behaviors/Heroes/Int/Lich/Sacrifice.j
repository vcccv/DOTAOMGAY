scope Sacrifice

    globals
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_MANA_GAIN = 0
    endglobals

    private function ShowManaText takes unit target, integer manaGain returns nothing
        local texttag tt = CreateTextTag()
        call SetTextTagText(tt, "+" + I2S(manaGain) + " " + GetObjectName('n0LQ'), .03)
        call SetTextTagPosUnit(tt, target, 0)
        call SetTextTagColorBJ(tt, 50, 75, 255, 15)
        call SetTextTagVelocity(tt, 0, .035)
        call SetTextTagFadepoint(tt, 3)
        call SetTextTagLifespan(tt, 2.5)
        call SetTextTagPermanent(tt, false)
        call SetTextTagVisibility(tt, IsUnitVisibleToPlayer(target, LocalPlayer) or IsPlayerObserverEx(LocalPlayer))
        set tt = null
    endfunction

    private function OnRestoreMana takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real manaGain = LoadReal(HY, h, HY_KEY_MANA_GAIN)
        call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) + manaGain)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        return false
    endfunction

    private function Apply takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger trig
        local integer h
        if GetUnitTypeId(caster) == 'e00C' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        if GetWidgetLife(caster) > 1 then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, 0, false)
            call TriggerAddCondition(trig, Condition(function OnRestoreMana))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveReal(HY, h, HY_KEY_MANA_GAIN, GetWidgetLife(target) * (GetUnitAbilityLevel(caster, 'A053') * .15 + .1))
            call ShowManaText(target, R2I(GetWidgetLife(target) * (GetUnitAbilityLevel(caster, 'A053') * .15 + .1)))
            set YB = true
            call UnitDamageTargetEx(caster, target, 1, 99999)
            call UnitDamageTargetEx(caster, target, 2, 99999)
            call UnitDamageTargetEx(caster, target, 3, 99999)
            set trig = null
        endif
        set caster = null
        set target = null
    endfunction

    function SacrificeOnSpellEffect takes nothing returns nothing
        if IsUnitCourier(GetSpellTargetUnit()) == false then
            call Apply()
        endif
    endfunction

endscope
