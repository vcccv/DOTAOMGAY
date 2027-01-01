scope Haunt

    globals
        constant integer SKILL_INDEX_HAUNT = GetHeroSKillIndexBySlot(HERO_INDEX_SPECTRE, 4)
        constant integer HAUNT_REALITY_ABILITY_ID = 'A0HA'

        private constant integer HY_KEY_ILLUSION_TICKS = 385
        private constant integer HY_KEY_ILLUSION = 386
        private constant integer HY_KEY_TARGET = 387
        private constant integer HY_KEY_ILLUSION_TARGET_BASE = 7100

        private unit s_nearestIllusion = null
        private real s_nearestDist = 0.
        private unit s_realityCaster = null
    endglobals

    private function SpawnIllusionOnEnemy takes nothing returns nothing
        local unit target = GetEnumUnit()
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        call SaveUnitHandle(HY, GetHandleId(dummy), HY_KEY_TARGET, target)
        call UnitAddPermanentAbility(dummy, 'A0N9')
        call SetUnitAbilityLevel(dummy, 'A0N9', GetUnitAbilityLevel(caster, 'A0H9'))
        call IssueTargetOrderById(dummy, 852274, caster)
        set target = null
        set dummy = null
        set caster = null
    endfunction

    private function EnemyHeroFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitDeath(candidate) == false and IsUnitType(candidate, UNIT_TYPE_HERO) and IsUnitEnemy(candidate, GetOwningPlayer(GetTriggerUnit()))
        set candidate = null
        return ok
    endfunction

    private function OnIllusionUpdate takes nothing returns nothing
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit illusion = LoadUnitHandle(HY, h, HY_KEY_ILLUSION)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer ticks = LoadInteger(HY, h, HY_KEY_ILLUSION_TICKS)
        if GetTriggerEventId() != EVENT_WIDGET_DEATH and GetTriggerEventId() != EVENT_UNIT_ISSUED_TARGET_ORDER and GetTriggerEventId() != EVENT_UNIT_ISSUED_POINT_ORDER then
            set ticks = ticks + 1
            call SaveInteger(HY, h, HY_KEY_ILLUSION_TICKS, ticks)
        endif
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call DisableTrigger(trig)
            call FlushChildHashtable(HY, h)
            call SaveInteger(HY, h, HY_KEY_ILLUSION_TICKS, ticks)
            if target == GetTriggerUnit() then
                call KillUnit(illusion)
            endif
            call DestroyTrigger(trig)
        elseif IsUnitPaused(illusion) == false then
            if ticks == 2 then
                call SetUnitVertexColor(illusion, 255, 255, 255, 255)
            endif
            if ticks > 1 then
                call DisableTrigger(trig)
                if GetUnitDistanceEx(illusion, target) < 1200 then
                    call IssueTargetOrderById(illusion, 851983, target)
                endif
                call EnableTrigger(trig)
            else
                call DisableTrigger(trig)
                if GetUnitDistanceEx(illusion, target) < 1200 then
                    call IssueTargetOrderById(illusion, 851986, target)
                endif
                call EnableTrigger(trig)
            endif
        endif
        set target = null
        set trig = null
        set illusion = null
    endfunction

    private function IsHauntIllusion takes nothing returns boolean
        return GetUnitAbilityLevel(GetSummonedUnit(), 'B06L') > 0
    endfunction

    private function OnIllusionSummoned takes nothing returns nothing
        local unit dummy = GetSummoningUnit()
        local unit illusion = GetSummonedUnit()
        local unit target = LoadUnitHandle(HY, GetHandleId(dummy), HY_KEY_TARGET)
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call SaveUnitHandle(HY, GetHandleId(PlayerHeroes[GetPlayerId(GetOwningPlayer(dummy))]), HY_KEY_ILLUSION_TARGET_BASE + GetHandleId(illusion), target)
        call SetUnitPathing(illusion, false)
        call SetUnitMoveSpeed(illusion, 400)
        call SetUnitX(illusion, GetUnitX(target))
        call SetUnitY(illusion, GetUnitY(target))
        call IssueTargetOrderById(illusion, 851986, target)
        call SetUnitVertexColor(illusion, 255, 255, 255, 50)
        call TriggerRegisterUnitEvent(trig, illusion, EVENT_UNIT_ISSUED_TARGET_ORDER)
        call TriggerRegisterUnitEvent(trig, illusion, EVENT_UNIT_ISSUED_POINT_ORDER)
        call TriggerRegisterDeathEvent(trig, illusion)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerRegisterTimerEvent(trig, .5, true)
        call TriggerAddAction(trig, function OnIllusionUpdate)
        call DestroyEffect(AddSpecialEffect("units\\nightelf\\SpiritOfVengeance\\SpiritOfVengeance.mdl", GetUnitX(illusion), GetUnitY(illusion)))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_ILLUSION, illusion)
        call SaveInteger(HY, h, HY_KEY_ILLUSION_TICKS, 0)
        call FlushChildHashtable(HY, GetHandleId(dummy))
        set dummy = null
        set illusion = null
        set target = null
        set trig = null
    endfunction

    function HauntOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group enumGroup = AllocationGroup(393)
        local sound snd
        call UnitAddPermanentAbility(caster, HAUNT_REALITY_ABILITY_ID)
        call SetUnitPathing(caster, false)
        call GroupEnumUnitsInRect(enumGroup, bj_mapInitialPlayableArea, Condition(function EnemyHeroFilter))
        call ForGroup(enumGroup, function SpawnIllusionOnEnemy)
        call SetUnitPathing(caster, true)
        if FirstOfGroup(enumGroup) != null then
            set snd = CreateSound("Abilities\\Spells\\Other\\ANsa\\SacrificeUnit.wav", false, false, false, 10, 10, "DefaultEAXON")
            call StartSound(snd)
            call KillSoundWhenDone(snd)
            set snd = null
        endif
        call DeallocateGroup(enumGroup)
        set enumGroup = null
        set caster = null
    endfunction

    function HauntOnLearn takes nothing returns nothing
        call UnitAddPermanentAbility(GetTriggerUnit(), HAUNT_REALITY_ABILITY_ID)
    endfunction

    function HauntOnInitialize takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SUMMON)
        call TriggerAddCondition(trig, Condition(function IsHauntIllusion))
        call TriggerAddAction(trig, function OnIllusionSummoned)
        call CreateSound("Abilities\\Spells\\Other\\ANsa\\SacrificeUnit.wav", false, false, false, 10, 10, "DefaultEAXON")
        call AddAbilityIDToPreloadQueue('A0N9')
        set trig = null
    endfunction

    //***************************************************************************
    //*
    //*  降临（子技能）
    //*
    //***************************************************************************
    private function HauntIllusionFilter takes nothing returns boolean
        return GetUnitAbilityLevel(GetFilterUnit(), 'B06L') > 0
    endfunction

    private function OnEnumNearestIllusion takes nothing returns nothing
        local unit candidate = GetEnumUnit()
        local real dist = I0X(candidate, GetSpellTargetLoc())
        if dist < s_nearestDist then
            set s_nearestIllusion = candidate
            set s_nearestDist = dist
        endif
        set candidate = null
    endfunction

    private function FindNearestIllusion takes nothing returns unit
        local group enumGroup = AllocationGroup(394)
        set s_nearestIllusion = null
        set s_nearestDist = 9999999
        call GroupEnumUnitsOfPlayer(enumGroup, GetOwningPlayer(GetTriggerUnit()), Condition(function HauntIllusionFilter))
        call ForGroup(enumGroup, function OnEnumNearestIllusion)
        call DeallocateGroup(enumGroup)
        set enumGroup = null
        return s_nearestIllusion
    endfunction

    private function OnEnumRealityDamage takes nothing returns nothing
        local unit victim = GetEnumUnit()
        if LoadInteger(HY, GetHandleId(victim), 'A0H9') != 1 then
            call StartTimedUnitFlag(victim, 'A0H9', 6)
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Orc\\SpiritLink\\SpiritLinkZapTarget.mdl", victim, "chest"))
            call UnitDamageTargetEx(s_realityCaster, victim, 1, GetUnitAbilityLevel(s_realityCaster, 'A0H9') * 50 + 50)
        endif
        set victim = null
    endfunction

    private function ExplodeIllusion takes unit caster, unit illusion returns nothing
        local group enumGroup = AllocationGroup(395)
        set TempUnit = caster
        call GroupEnumUnitsInArea(enumGroup, GetUnitX(illusion), GetUnitY(illusion), 350, Condition(function FilterLivingEnemyNotMagicImmune))
        set s_realityCaster = caster
        call KillUnit(illusion)
        call ForGroup(enumGroup, function OnEnumRealityDamage)
        call DeallocateGroup(enumGroup)
        set enumGroup = null
    endfunction

    function RealityOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit illusion = FindNearestIllusion()
        local unit hauntTarget = LoadUnitHandle(HY, GetHandleId(caster), HY_KEY_ILLUSION_TARGET_BASE + GetHandleId(illusion))
        local real tx
        local real ty
        if illusion == null then
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n03Z'))
        else
            set tx = GetUnitX(illusion)
            set ty = GetUnitY(illusion)
            call ExplodeIllusion(caster, illusion)
            call SetUnitX(illusion, GetUnitX(caster))
            call SetUnitY(illusion, GetUnitY(caster))
            call SetUnitX(caster, tx)
            call SetUnitY(caster, ty)
            if GetDistanceBetween(GetCameraEyePositionX(), GetCameraEyePositionY(), tx, ty) > 1400 then
                call PanCameraToTimedForPlayer(GetOwningPlayer(caster), tx, ty, 0)
            endif
            call IssueTargetOrderById(caster, 851983, hauntTarget)
        endif
        set caster = null
        set illusion = null
        set hauntTarget = null
    endfunction

endscope
