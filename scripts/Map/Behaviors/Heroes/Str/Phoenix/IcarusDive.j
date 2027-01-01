
scope IcarusDive

    globals
        constant integer SKILL_INDEX_ICARUS_DIVE = GetHeroSKillIndexBySlot(HERO_INDEX_PHOENIX, 1)

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_BURN_LEVEL = 5
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_BURN_FX = 32
        private constant integer HY_KEY_TICK = 34
        private constant integer HY_KEY_CENTER_X = 47
        private constant integer HY_KEY_CENTER_Y = 48
        private constant integer HY_KEY_HIT_GROUP = 133
        private constant integer HY_KEY_START_X = 189
        private constant integer HY_KEY_START_Y = 190
        private constant integer HY_KEY_DISARM_TARGET = 0
        private constant integer HY_KEY_DISARM_TICKS = 0

        private group enumHitGroup = null
        private unit enumCaster = null
        private integer enumLevel = 0
    endglobals

    private function OnBurnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_BURN_LEVEL)
        local boolean interrupted = GetTriggerEventId() == EVENT_WIDGET_DEATH or IsUnitMagicImmune(target)

        // 正常到期由 C011 自身的定时器撤掉减速，不能提前撤掉后一次冲击。
        if interrupted or GetTriggerEvalCount(trig) >= 4 then
            if interrupted and HaveSavedHandle(HY, GetHandleId(target), 'D011') then
                call WHV(target, 'D011')
            endif
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_BURN_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        if not interrupted then
            call UnitDamageTargetEx(caster, target, 1, 10 + (level - 1) * 20)
        endif
        set trig = null
        set target = null
        set caster = null
        return false
    endfunction

    private function OnDisarmTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_DISARM_TARGET)
        local integer tick = LoadInteger(HY, h, HY_KEY_DISARM_TICKS) + 1
        if IsUnitMagicImmune(target) or tick >= 20 or IsUnitDeath(target) then
            call UnitRemoveAbility(target, 'A43V')
            call FlushChildHashtable(HY, h)
            call PauseTimer(tm)
            call DestroyTimer(tm)
        else
            call SaveInteger(HY, h, HY_KEY_DISARM_TICKS, tick)
        endif
        set target = null
        set tm = null
    endfunction

    private function ApplyHeroDisarm takes unit target returns nothing
        local timer tm = CreateTimer()
        call TimerStart(tm, .1, true, function OnDisarmTick)
        call UnitAddPermanentAbility(target, 'A43V')
        call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_DISARM_TARGET, target)
        set tm = null
    endfunction

    private function ApplyBurn takes unit caster, unit target, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, 1, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnBurnTick))
        call UnitAddAbilityLevel1ToTimed(target, 'C011', 'D011', 4)
        if IsUnitType(target, UNIT_TYPE_HERO) then
            call ApplyHeroDisarm(target)
        endif
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_BURN_LEVEL, level)
        call SaveEffectHandle(HY, h, HY_KEY_BURN_FX, AddSpecialEffectTarget("Environment\\LargeBuildingFire\\LargeBuildingFire1.mdl", target, "chest"))
        set trig = null
    endfunction

    private function OnEnumHitUnit takes nothing returns nothing
        local unit target = GetEnumUnit()
        if IsUnitInGroup(target, enumHitGroup) == false and IsUnitMagicImmune(target) == false then
            call GroupAddUnit(enumHitGroup, target)
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\FireBlast.mdx", target, "chest"))
            call ApplyBurn(enumCaster, target, enumLevel)
        endif
        set target = null
    endfunction

    private function OnDiveTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer tick = LoadInteger(HY, h, HY_KEY_TICK)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real tx = LoadReal(HY, h, HY_KEY_CENTER_X)
        local real ty = LoadReal(HY, h, HY_KEY_CENTER_Y)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real phase = (1 - I2R(tick) / 50) * bj_PI
        local real major = 1400 / 2 * Cos(phase)
        local real minor = 500 / 2 * Sin(phase)
        local real x = CoordinateX50(tx + major * Cos(angle) - minor * Sin(angle))
        local real y = CoordinateY50(ty + major * Sin(angle) + minor * Cos(angle))
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group g
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or (GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT and GetSpellAbilityId() != 'A1Z2' and tick > 0) or tick > 100 or C6X(caster) then
            call KillTreeByCircle(x, y, 300)
            call SetUnitVertexColorEx(caster, -1, -1, -1, 255)
            call ToggleSkill.SetState(caster, 'A1RJ', false)
            call UnitDecNoPathingCount(caster)

            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            if ModuloInteger(tick, 10) == 0 then
                call KillTreeByCircle(x, y, 200)
            endif
            call SaveInteger(HY, h, HY_KEY_TICK, tick + 1)
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            endif
            call SetUnitX(caster, x)
            call SetUnitY(caster, y)
            call SetUnitFacing(caster, (angle + phase - bj_PI / 2) * bj_RADTODEG)
            set g = AllocationGroup(432)
            set enumHitGroup = hitGroup
            set TempUnit = caster
            set enumCaster = caster
            set enumLevel = level
            call GroupEnumUnitsInArea(g, x, y, 325, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
            call ForGroup(g, function OnEnumHitUnit)
            call DeallocateGroup(g)
        endif
        set trig = null
        set caster = null
        set g = null
        set hitGroup = null
        return false
    endfunction

    // 凤凰俯冲
    function IcarusDiveOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real angle = AngleBetweenXY(sx, sy, GetSpellTargetX(), GetSpellTargetY()) * bj_DEGTORAD
        local real tx = sx + 1400 / 2 * Cos(angle)
        local real ty = sy + 1400 / 2 * Sin(angle)
        local real hp = GetWidgetLife(caster)
        call SetWidgetLife(caster, hp - hp * .15)
        call StartTimedUnitFlag(caster, 4301, 2)
        call StartTimedUnitFlag(caster, 4415, 2)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnDiveTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_START_X, sx * 1.)
        call SaveReal(HY, h, HY_KEY_START_Y, sy * 1.)
        call SaveReal(HY, h, HY_KEY_CENTER_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_CENTER_Y, ty * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(433))

        call UnitIncNoPathingCount(caster)
        call ToggleSkill.SetState(caster, 'A1RJ', true)
        call SetUnitVertexColorEx(caster, -1, -1, -1, 50)
        call UnitAddPermanentAbility(caster, 'A20N')

        set trig = null
        set caster = null
    endfunction

endscope
