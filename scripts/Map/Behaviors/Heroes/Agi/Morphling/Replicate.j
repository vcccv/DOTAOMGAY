
scope Replicate

    globals
        constant integer SKILL_INDEX_REPLICATE = GetHeroSKillIndexBySlot(HERO_INDEX_MORPHLING, 4)

        private constant integer HY_KEY_SWAP_CASTER = 0
        private constant integer HY_KEY_SWAP_ILLUSION = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_OWNER = 14
        private constant integer HY_KEY_ILLUSION = 17
        private constant integer HY_KEY_REMAINING = 34
        private constant integer HY_KEY_COPIED_TARGET = 228
        private constant integer HY_KEY_ACTIVE_ILLUSION = 229
    endglobals

    private function OnCountdownTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit illusion = LoadUnitHandle(HY, h, HY_KEY_ILLUSION)
        local integer count = LoadInteger(HY, h, HY_KEY_REMAINING) - 1
        local texttag tt
        call SaveInteger(HY, h, HY_KEY_REMAINING, count)
        if GetTriggerEvalCount(trig) == 1 then
            call RemoveSavedHandle(HY, h, '0ILU')
        endif
        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set tt = CreateTextTag()
            call SetTextTagText(tt, I2S(count), .03)
            call SetTextTagPosUnit(tt, caster, 0)
            call SetTextTagColorBJ(tt, 0, 29, 255, 15)
            call SetTextTagVelocity(tt, 0, .035)
            call SetTextTagFadepoint(tt, 3)
            call SetTextTagLifespan(tt, .9)
            call SetTextTagPermanent(tt, false)
            call SetTextTagVisibility(tt, GetOwningPlayer(caster) == LocalPlayer)
            set tt = CreateTextTag()
            call SetTextTagText(tt, I2S(count), .03)
            call SetTextTagPosUnit(tt, illusion, 0)
            call SetTextTagColorBJ(tt, 0, 29, 255, 15)
            call SetTextTagVelocity(tt, 0, .035)
            call SetTextTagFadepoint(tt, 3)
            call SetTextTagLifespan(tt, .9)
            call SetTextTagPermanent(tt, false)
            call SetTextTagVisibility(tt, GetOwningPlayer(caster) == LocalPlayer)
        endif
        set trig = null
        set tt = null
        set caster = null
        set illusion = null
        return false
    endfunction

    private function OnReplicateOrCasterDeath takes nothing returns nothing
        local trigger trig = GetTriggeringTrigger()
        local unit caster = LoadUnitHandle(HY, GetHandleId(trig), HY_KEY_OWNER)
        local unit illusion = LoadUnitHandle(HY, GetHandleId(caster), HY_KEY_ACTIVE_ILLUSION)
        call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", GetUnitX(illusion), GetUnitY(illusion)))
        call RemoveUnit(illusion)

        call ToggleSkill.SetState(caster, 'A0G8', false)

        call FlushChildHashtable(HY, GetHandleId(trig))
        call DestroyTrigger(trig)
        set caster = null
        set illusion = null
        set trig = null
    endfunction

    private function OnSwapPosition takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_SWAP_CASTER)
        local unit illusion = LoadUnitHandle(HY, h, HY_KEY_SWAP_ILLUSION)
        local real x = GetUnitX(illusion)
        local real y = GetUnitY(illusion)
        if IsUnitDeath(caster) == false and IsUnitDeath(illusion) == false then
            call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", x, y))
            call SetUnitPosition(illusion, GetUnitX(caster), GetUnitY(caster))
            call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", GetUnitX(caster), GetUnitY(caster)))
            call SetUnitPosition(caster, x, y)
            call PanCameraToTimedForPlayer(GetOwningPlayer(caster), x, y, 0)
        endif
        call PauseTimer(tm)
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)
        set caster = null
        set illusion = null
        set tm = null
    endfunction

    private function SwapWithReplicate takes unit caster, unit illusion returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        call TimerStart(tm, 0, false, function OnSwapPosition)
        call SaveUnitHandle(HY, h, HY_KEY_SWAP_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_SWAP_ILLUSION, illusion)
        set tm = null
    endfunction

    // 替换复制体 ('A0GC')
    function MorphReplicateOnSpellEffect takes nothing returns nothing
        call SwapWithReplicate(GetTriggerUnit(), LoadUnitHandle(HY, GetHandleId(GetTriggerUnit()), HY_KEY_ACTIVE_ILLUSION))
    endfunction

    private function IsReplicateSummoned takes nothing returns boolean
        return GetUnitAbilityLevel(GetSummonedUnit(), 'B030') > 0 and GetWidgetLife(GetSummonedUnit()) > 0
    endfunction

    private function OnReplicateSummoned takes nothing returns nothing
        local unit caster = GetSummoningUnit()
        local integer uh
        local unit target
        local unit illusion = GetSummonedUnit()
        local trigger trig
        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        set uh = GetHandleId(caster)
        set target = LoadUnitHandle(HY, uh, HY_KEY_COPIED_TARGET)

        call ToggleSkill.SetState(target, 'A0G8', true)

        call SetUnitColor(illusion, GetPlayerColor(GetOwningPlayer(target)))
        call SaveUnitHandle(HY, uh, HY_KEY_ACTIVE_ILLUSION, illusion)
        set trig = CreateTrigger()
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_DEATH)
        call TriggerRegisterUnitEvent(trig, illusion, EVENT_UNIT_DEATH)
        call TriggerAddAction(trig, function OnReplicateOrCasterDeath)
        call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_OWNER, caster)
        set trig = CreateTrigger()
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_DEATH)
        call TriggerRegisterUnitEvent(trig, illusion, EVENT_UNIT_DEATH)
        call TriggerRegisterTimerEvent(trig, 1, true)
        call TriggerAddCondition(trig, Condition(function OnCountdownTick))
        call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_ILLUSION, illusion)
        call SaveInteger(HY, GetHandleId(trig), HY_KEY_REMAINING, GetUnitAbilityLevel(caster, 'A0G8') * 15 + 15 - 1)
        set caster = null
        set target = null
        set illusion = null
        set trig = null
    endfunction

    // 复制
    function ReplicateOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        call SaveUnitHandle(HY, GetHandleId(caster), HY_KEY_COPIED_TARGET, target)
        if IsUnitIllusion(target) then
            call SaveUnitHandle(HY, GetHandleId(caster), '0ILU', LoadUnitHandle(HY, GetHandleId(target), '0ILU'))
        else
            call SaveUnitHandle(HY, GetHandleId(caster), '0ILU', target)
        endif
        set caster = null
        set target = null
    endfunction

    function ReplicateOnInitializer takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SUMMON)
        call TriggerAddCondition(trig, Condition(function IsReplicateSummoned))
        call TriggerAddAction(trig, function OnReplicateSummoned)
        set trig = null
    endfunction

endscope
