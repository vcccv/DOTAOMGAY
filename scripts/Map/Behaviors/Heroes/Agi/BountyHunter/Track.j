scope Track

    // Hero death bounty payout hooks (GBR / GCR) remain in war3map.j because hero death
    // trigger initialization binds Condition(function GCR) directly before Heroes/_include.

    globals
        private constant integer TRACK_BUFF_ID = 'B00L'

        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_VISION_DUMMY = 19
        private constant integer HY_KEY_OVERHEAD_FX = 32

        // Shared HY keys on target read by GCR / GBR in war3map.j
        private constant integer HY_KEY_TARGET_LEVEL = 5
        private constant integer HY_KEY_TARGET_OWNER = 54
        private constant integer HY_KEY_TARGET_EXPIRE = 314
    endglobals

    private function OnTrackTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_VISION_DUMMY)

        call SetUnitX(dummy, GetUnitX(target))
        call SetUnitY(dummy, GetUnitY(target))
        if (GetTriggerEvalCount(t) > 10 and GetUnitAbilityLevel(target, TRACK_BUFF_ID) == 0) or LoadReal(HY, GetHandleId(target), HY_KEY_TARGET_EXPIRE) == 0 then
            call UnitRemoveAbility(target, TRACK_BUFF_ID)
            call RemoveSavedHandle(HY, GetHandleId(target), TRACK_BUFF_ID)
            call SaveReal(HY, GetHandleId(target), HY_KEY_TARGET_EXPIRE, 0)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_OVERHEAD_FX))
            call KillUnit(dummy)
            call RemoveUnit(dummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set target = null
        set dummy = null
        return false
    endfunction

    function TrackOnSpellEffect takes nothing returns nothing
        local trigger t
        local integer h
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local unit dummy
        local string effectPath = "war3mapImported\\TrackBuff.mdx"

        if IsPlayerAlly(LocalPlayer, GetOwningPlayer(target)) and IsPlayerObserverEx(LocalPlayer) == false then
            set effectPath = ""
        endif
        if HaveSavedHandle(HY, GetHandleId(target), TRACK_BUFF_ID) then
            set t = LoadTriggerHandle(HY, GetHandleId(target), TRACK_BUFF_ID)
            set h = GetHandleId(t)
            call UnitRemoveAbility(target, TRACK_BUFF_ID)
        else
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call SaveTriggerHandle(HY, GetHandleId(target), TRACK_BUFF_ID, t)
            set dummy = CreateUnit(GetOwningPlayer(target), 'e01V', GetUnitX(target), GetUnitY(target), 0)
            call UnitAddPermanentAbility(dummy, 'A115')
            call TriggerRegisterTimerEvent(t, .02, true)
            call TriggerAddCondition(t, Condition(function OnTrackTick))
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveUnitHandle(HY, h, HY_KEY_VISION_DUMMY, dummy)
            call SaveEffectHandle(HY, h, HY_KEY_OVERHEAD_FX, AddSpecialEffectTarget(effectPath, target, "overhead"))
        endif
        call SaveReal(HY, GetHandleId(target), HY_KEY_TARGET_EXPIRE, GetGameTime() + 30 * 1.)
        call SavePlayerHandle(HY, GetHandleId(target), HY_KEY_TARGET_OWNER, GetOwningPlayer(caster))
        call SaveInteger(HY, GetHandleId(target), HY_KEY_TARGET_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))

        set t = null
        set target = null
        set caster = null
        set dummy = null
    endfunction

endscope
