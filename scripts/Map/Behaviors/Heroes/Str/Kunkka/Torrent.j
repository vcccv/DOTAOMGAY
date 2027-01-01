
scope Torrent

    globals
        constant integer SKILL_INDEX_TORRENT = GetHeroSKillIndexBySlot(HERO_INDEX_KUNKKA, 1)

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_X = 6
        private constant integer HY_KEY_Y = 7
        private constant integer HY_KEY_OWNER = 14
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_FX_BASE = 175

        private integer enumLevel = 0
    endglobals

    private function OnKnockupTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer count = GetTriggerEvalCount(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real dropOffset = .6 * (count - 25) * (count - 25)
        local unit dummy
        if count < 51 and GetTriggerEventId() != EVENT_WIDGET_DEATH then
            if ModuloInteger(count, 5) == 0 then
                call UnitDamageTargetEx(caster, target, 1, 3 + 3 * level)
            endif
            if IsUnitModelFlying(target) == false then
                call SetUnitFlyHeight(target, 500 - dropOffset, 0)
            endif
        else
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
            call UnitAddPermanentAbility(dummy, 'A11L')
            call SetUnitAbilityLevel(dummy, 'A11L', level)
            call IssueTargetOrderById(dummy, 852075, target)
            if IsUnitModelFlying(target) == false then
                call SetUnitFlyHeight(target, GetUnitDefaultFlyHeight(target), 0)
            endif
            if IsGameEnd == false then
                call PauseUnit(target, false)
            endif
            call SetUnitPathing(target, true)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        set target = null
        set dummy = null
        return false
    endfunction

    private function OnEnumApply takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = TempUnit
        local unit target = GetEnumUnit()
        local integer level = enumLevel
        call PauseUnit(target, true)
        call SetUnitPathing(target, false)
        if IsUnitModelFlying(target) == false then
            call UnitAddPermanentAbility(target, 'Amrf')
            call UnitRemoveAbility(target, 'Amrf')
        endif
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnKnockupTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call UnitDamageTargetEx(caster, target, 1, 30 + 30 * level)
        set trig = null
        set caster = null
        set target = null
    endfunction

    private function OnErupt takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group g = AllocationGroup(122)
        local ubersplat splat = CreateUbersplat(x, y, "THNN", 255, 255, 255, 255, false, false)
        call SetUbersplatRenderAlways(splat, true)
        call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 4, x, y, 400)
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_BASE))
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_BASE + 1))
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_BASE + 2))
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_BASE + 3))
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_BASE + 4))
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_BASE + 5))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", x, y))
        call DestroyEffect(AddSpecialEffect("effects\\TidalErruption.mdx", x, y))
        set TempUnit = caster
        set enumLevel = level
        call GroupEnumUnitsInArea(g, x, y, 225, Condition(function FilterNonMagicImmuneLivingEnemy))
        call ForGroup(g, function OnEnumApply)
        call DeallocateGroup(g)
        set trig = null
        set caster = null
        set g = null
        set splat = null
        return false
    endfunction

    // 洪流
    function TorrentOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer level = GetUnitAbilityLevel(caster, 'A136')
        local string fxPath = ""
        local real idx
        local real stepRad
        if IsPlayerAlly(LocalPlayer, GetOwningPlayer(caster)) or IsPlayerObserverEx(LocalPlayer) then
            set fxPath = "Objects\\Spawnmodels\\Other\\IllidanFootprint\\IllidanWaterSpawnFootPrint.mdl"
        endif
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, caster)
        call SaveReal(HY, h, HY_KEY_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_Y, y * 1.)
        set stepRad = 60 * bj_DEGTORAD
        set idx = 0
        call SaveEffectHandle(HY, h, HY_KEY_FX_BASE, AddSpecialEffect(fxPath, x + 40 * Cos(idx / stepRad), y + 40 * Sin(idx / stepRad)))
        set idx = 1
        call SaveEffectHandle(HY, h, HY_KEY_FX_BASE + 1, AddSpecialEffect(fxPath, x + 40 * Cos(idx / stepRad), y + 40 * Sin(idx / stepRad)))
        set idx = 2
        call SaveEffectHandle(HY, h, HY_KEY_FX_BASE + 2, AddSpecialEffect(fxPath, x + 40 * Cos(idx / stepRad), y + 40 * Sin(idx / stepRad)))
        set idx = 3
        call SaveEffectHandle(HY, h, HY_KEY_FX_BASE + 3, AddSpecialEffect(fxPath, x + 40 * Cos(idx / stepRad), y + 40 * Sin(idx / stepRad)))
        set idx = 4
        call SaveEffectHandle(HY, h, HY_KEY_FX_BASE + 4, AddSpecialEffect(fxPath, x + 40 * Cos(idx / stepRad), y + 40 * Sin(idx / stepRad)))
        set idx = 5
        call SaveEffectHandle(HY, h, HY_KEY_FX_BASE + 5, AddSpecialEffect(fxPath, x + 40 * Cos(idx / stepRad), y + 40 * Sin(idx / stepRad)))
        call TriggerRegisterTimerEvent(trig, 1.6, false)
        call TriggerAddCondition(trig, Condition(function OnErupt))
        set caster = null
        set trig = null
    endfunction

endscope
