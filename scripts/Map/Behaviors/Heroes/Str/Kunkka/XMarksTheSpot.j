
scope XMarksTheSpot

    globals
        constant integer SKILL_INDEX_X_MARKS_THE_SPOT = GetHeroSKillIndexBySlot(HERO_INDEX_KUNKKA, 3)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_X = 6
        private constant integer HY_KEY_Y = 7
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_FX = 32
        private constant integer HY_KEY_MARK_IMAGE = 185
    endglobals

    private function OnMarkResolve takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local image markImg = LoadImageHandle(HY, h, HY_KEY_MARK_IMAGE)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        if GetTriggerEventId() != EVENT_UNIT_SPELL_EFFECT or (GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and GetSpellAbilityId() == 'A13D') then
            if GetTriggerEventId() != EVENT_WIDGET_DEATH and (IsUnitMagicImmune(target) == false or IsUnitAlly(target, GetOwningPlayer(caster))) then
                if not IsUnitHidden(target) and not IsUnitInvulnerable(target) then
                    call SetUnitPosition(target, x, y)
                endif
            endif
            call ToggleSkill.SetState(caster, HeroSkill_BaseId[SKILL_INDEX_X_MARKS_THE_SPOT], false)

            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call ShowImage(markImg, false)
            call DestroyImage(markImg)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set target = null
        set markImg = null
        set caster = null
        return false
    endfunction

    private function ApplyMark takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local real size = 90
        local image markImg = CreateImage("Fonts\\X.blp", size, size, 0, x - size / 2, y - size / 2, 0, 0, 0, 0, 2)
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local string fxPath = ""
        local real duration = 4.
        if IsPlayerAlly(GetOwningPlayer(caster), GetOwningPlayer(target)) then
            set duration = duration * 2
        endif

        call ToggleSkill.SetState(caster, HeroSkill_BaseId[SKILL_INDEX_X_MARKS_THE_SPOT], true)

        call SetImageRenderAlways(markImg, true)
        if IsUnitAlly(caster, GetOwningPlayer(target)) == false or IsUnitAlly(target, LocalPlayer) or IsPlayerObserverEx(LocalPlayer) then
            set fxPath = "effects\\BlackTide.mdx"
            call ShowImage(markImg, true)
        else
            call ShowImage(markImg, false)
        endif
        call SetImageColor(markImg, 255, 0, 0, 255)
        call UnitApplyTimedLife(CreateUnit(GetOwningPlayer(caster), 'o00G', x, y, 0), 'BTLF', 5)
        call TriggerRegisterTimerEvent(trig, duration, false)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnMarkResolve))
        call SaveImageHandle(HY, h, HY_KEY_MARK_IMAGE, markImg)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_Y, y * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget(fxPath, target, "overhead"))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        set caster = null
        set target = null
        set markImg = null
        set trig = null
    endfunction

    // X标记
    function XMarksTheSpotOnSpellEffect takes nothing returns nothing
        if IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) or not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyMark()
        endif
    endfunction

    function XMarksTheSpotOnSpellCast takes nothing returns nothing
        if LoadBoolean(HY, GetHandleId(GetOwningPlayer(GetSpellTargetUnit())), 139) and IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), GetObjectName('n038'))
        elseif IsUnitMagicImmune(GetSpellTargetUnit()) and IsUnitEnemy(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) then
            call EXStopUnit(GetTriggerUnit())
            call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), "无法作用于魔免的敌人")
        endif
    endfunction

endscope
