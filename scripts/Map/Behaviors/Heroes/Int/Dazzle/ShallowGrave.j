scope ShallowGrave

    globals
        private constant integer SHALLOW_GRAVE_BUFF_ABILITY_ID = 'A21I'
        private constant integer SHALLOW_GRAVE_BUFF_ID = 'B07D'

        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_PENDING_DAMAGE = 20
        private constant integer HY_KEY_FX = 32
        private constant integer HY_KEY_BUFFERED_DAMAGE = 243
        private constant integer HY_KEY_LAST_TIME = 389
        private constant integer HY_KEY_FRAME_DAMAGE = 390
        private constant integer HY_KEY_GRAVE_STATE = 2485
    endglobals

    private function ShowCountdownTag takes string text, unit target, unit owner returns nothing
        local texttag tag = CreateTextTag()

        if GetHandleId(tag) > 0 then
            call SetTextTagText(tag, text, .033)
            call SetTextTagPosUnit(tag, target, 64)
            call SetTextTagColor(tag, 160, 0, 255, 255)
            call SetTextTagVelocity(tag, 0, .0355)
            call SetTextTagFadepoint(tag, .15)
            call SetTextTagPermanent(tag, false)
            call SetTextTagLifespan(tag, .65)
            call SetTextTagVisibility(tag, IsUnitAlly(owner, LocalPlayer) or IsPlayerObserverEx(LocalPlayer))
        else
            call DestroyTextTag(tag)
        endif

        set tag = null
    endfunction

    private function FormatRemainingTime takes real remaining returns string
        if remaining > 4.5 then
            return "5.0"
        elseif remaining > 4. then
            return "4.5"
        elseif remaining > 3.5 then
            return "4.0"
        elseif remaining > 3. then
            return "3.5"
        elseif remaining > 2.5 then
            return "3.0"
        elseif remaining > 2. then
            return "2.5"
        elseif remaining > 1.5 then
            return "2.0"
        elseif remaining > 1. then
            return "1.5"
        elseif remaining > .5 then
            return "1.0"
        elseif remaining > .0 then
            return "0.5"
        else
            return "0.0"
        endif
        return " "
    endfunction

    private function OnCountdownTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer count = GetTriggerEvalCount(t)

        if count > 11 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call ShowCountdownTag(FormatRemainingTime(5.5 - 0.5 * count), target, target)
        endif

        set t = null
        set target = null
        return false
    endfunction

    private function OnRestoreBufferedLife takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real damage = LoadReal(HY, h, HY_KEY_PENDING_DAMAGE)
        local real clampedLife = RMaxBJ(GetWidgetLife(target) - damage, 1)
        local real buffered = LoadReal(HY, GetHandleId(target), HY_KEY_BUFFERED_DAMAGE)

        call SetWidgetLife(target, clampedLife)
        call SaveReal(HY, GetHandleId(target), HY_KEY_BUFFERED_DAMAGE, (buffered - damage) * 1.)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = null
        set target = null
        return false
    endfunction

    private function ScheduleBufferedDamage takes unit target, real damage returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local real buffered = LoadReal(HY, GetHandleId(target), HY_KEY_BUFFERED_DAMAGE)

        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_PENDING_DAMAGE, damage * 1.)
        call SaveReal(HY, GetHandleId(target), HY_KEY_BUFFERED_DAMAGE, (buffered + damage) * 1.)
        call TriggerRegisterTimerEvent(t, 0, false)
        call TriggerAddCondition(t, Condition(function OnRestoreBufferedLife))

        set t = null
    endfunction

    private function OnGraveEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target
        local real currentLife
        local real damage
        local real buffered
        local real lastTime = LoadReal(HY, h, HY_KEY_LAST_TIME)
        local real frameDamage = LoadReal(HY, h, HY_KEY_FRAME_DAMAGE)

        if lastTime != GetGameTime() then
            set lastTime = GetGameTime()
            set frameDamage = 0
            call SaveReal(HY, h, HY_KEY_LAST_TIME, lastTime * 1.)
            call SaveReal(HY, h, HY_KEY_FRAME_DAMAGE, frameDamage * 1.)
        endif
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if FK then
                set target = GetTriggerUnit()
                set buffered = LoadReal(HY, GetHandleId(target), HY_KEY_BUFFERED_DAMAGE)
                set currentLife = GetWidgetLife(target)
                set damage = GetEventDamage()
                if (currentLife - buffered - frameDamage) - damage < 1 then
                    call SetWidgetLife(target, currentLife + damage + frameDamage)
                    call ScheduleBufferedDamage(target, damage)
                else
                    set frameDamage = frameDamage + damage
                    call SaveReal(HY, h, HY_KEY_FRAME_DAMAGE, frameDamage * 1.)
                endif
            endif
        else
            set target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
            call SaveInteger(HY, GetHandleId(target), HY_KEY_GRAVE_STATE, 2)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX))
            call UnitRemoveAbility(target, SHALLOW_GRAVE_BUFF_ABILITY_ID)
            call UnitRemoveAbility(target, SHALLOW_GRAVE_BUFF_ID)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set target = null
        set t = null
        return false
    endfunction

    function ShallowGraveOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        call UnitAddPermanentAbility(target, SHALLOW_GRAVE_BUFF_ABILITY_ID)
        call TriggerRegisterTimerEvent(t, 5, false)
        call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(t, Condition(function OnGraveEvent))
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("war3mapImported\\DarkHands.mdx", target, "overhead"))
        call SaveReal(HY, GetHandleId(target), HY_KEY_BUFFERED_DAMAGE, 0 * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_TIME, GetGameTime() * 1.)
        call SaveReal(HY, h, HY_KEY_FRAME_DAMAGE, 0 * 1.)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, GetHandleId(target), HY_KEY_GRAVE_STATE, 1)

        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerRegisterTimerEvent(t, .5, true)
        call TriggerRegisterTimerEvent(t, 0, false)
        call TriggerAddCondition(t, Condition(function OnCountdownTick))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)

        set t = null
        set caster = null
        set target = null
    endfunction

endscope
