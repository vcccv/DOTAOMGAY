scope Gust

    //***************************************************************************
    //*
    //*  阵风
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_GUST = GetHeroSKillIndexBySlot(HERO_INDEX_DROW_RANGER, 2)
        constant integer DROW_RANGER_GUST_BUFF_ID = 'B07V'

        private constant integer HY_KEY_MAX_TICKS = 0
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_REPEL_DIST = 138
    endglobals

    // 击退逐帧位移
    private function OnRepelUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real totalDist = LoadReal(HY, h, HY_KEY_REPEL_DIST)
        local real maxTicks = LoadInteger(HY, h, HY_KEY_MAX_TICKS)
        local real stepDist = totalDist / maxTicks
        local real nextX
        local real nextY
        local integer tickCount = GetTriggerEvalCount(trig)

        if tickCount > maxTicks or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call KillTreeByCircle(GetUnitX(target), GetUnitY(target), 100)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            set nextX = CoordinateX50(GetUnitX(target) + stepDist * Cos(angle))
            set nextY = CoordinateY50(GetUnitY(target) + stepDist * Sin(angle))
            call SetUnitX(target, nextX)
            call SetUnitY(target, nextY)
        endif

        set trig = null
        set target = null
        return false
    endfunction

    private function ApplyRepel takes real startX, real startY, unit target, real waveX, real waveY, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real angle = Atan2(GetUnitY(target) - startY, GetUnitX(target) - startX)
        local real distFromWave = GetDistanceBetween(waveX, waveY, GetUnitX(target), GetUnitY(target))
        local real repelDist = RMaxBJ(1, 350 * (1 - distFromWave / 900))

        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveReal(HY, h, HY_KEY_REPEL_DIST, repelDist * 1.)
        call SaveInteger(HY, h, HY_KEY_MAX_TICKS, 25 + 5 * level)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnRepelUpdate))

        set trig = null
    endfunction

    private struct GustWave extends array
        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 敌对存活非魔免非无敌非守卫非建筑
            if IsUnitAlive(target) and IsUnitEnemy(sw.owner, GetOwningPlayer(target)) and not IsUnitMagicImmune(target) and not IsUnitInvulnerable(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                call UnitAddAreaBuffEx(sw.owner, target, DROW_RANGER_GUST_BUFF_ID, sw.level, sw.duration, sw.herodur, false)
                call ApplyRepel(sw.startX, sw.startY, target, sw.x, sw.y, sw.level)
            endif
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    function DrowSilenceBuffOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitIncSilenceCount(owner)
        set owner = null
    endfunction

    function DrowSilenceBuffOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitDecSilenceCount(owner)
        set owner = null
    endfunction

    function DrowRangerGustOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real distance = 900. + GetUnitCastRangeBonus(caster)
        local real angle = RadianBetweenXY(sx, sy, tx, ty)
        local Shockwave sw = Shockwave.CreateFromUnit(caster, angle, distance)

        call sw.SetSpeed(2000.)
        set sw.minRadius = 250.
        set sw.maxRadius = 250.
        set sw.model = "war3mapImported\\Gust.mdl"
        set sw.duration = 2. + level
        set sw.herodur = 2. + level
        set sw.level = level
        call GustWave.Launch(sw)

        set caster = null
    endfunction

endscope
