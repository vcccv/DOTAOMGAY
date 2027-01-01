
scope ChaosMeteor

    globals
        constant integer SKILL_INDEX_CHAOS_METEOR = GetHeroSKillIndexBySlot(HERO_INDEX_INVOKER_EXORT, 2)

        private constant integer HY_KEY_IS_FINAL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_X = 6
        private constant integer HY_KEY_Y = 7
        private constant integer HY_KEY_MAX_TICKS = 7
        private constant integer HY_KEY_METEOR_DUMMY = 19
        private constant integer HY_KEY_BURN_DAMAGE = 20
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_FX = 32
        private constant integer HY_KEY_ANGLE = 137

        private boolean enumIsFinal = false
    endglobals

    private function OnBurnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real damage = LoadReal(HY, h, HY_KEY_BURN_DAMAGE)
        local effect fx = LoadEffectHandle(HY, h, HY_KEY_FX)
        local integer count = GetTriggerEvalCount(trig)
        call UnitDamageTargetEx(caster, target, 1, damage)
        if GetUnitAbilityLevel(target, 'A42R') == 0 or count == 3 then
            call SaveInteger(ObjectHashTable, GetHandleId(target), 'A42R', LoadInteger(ObjectHashTable, GetHandleId(target), 'A42R') - 1)
            if LoadInteger(ObjectHashTable, GetHandleId(target), 'A42R') <= 0 then
                call UnitRemoveAbility(target, 'A42R')
                call UnitRemoveAbility(target, 'B0HI')
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call DestroyEffect(fx)
        endif
        set trig = null
        set caster = null
        set target = null
        set fx = null
        return false
    endfunction

    private function ApplyBurnDot takes unit caster, unit target, real damage, boolean isFinal returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_BURN_DAMAGE, damage * 1.)
        call SaveBoolean(HY, h, HY_KEY_IS_FINAL, isFinal)
        call SaveEffectHandle(HY, h, HY_KEY_FX, AddSpecialEffectTarget("Environment\\SmallBuildingFire\\SmallBuildingFire2.mdl", target, "chest"))
        call TriggerRegisterTimerEvent(trig, 1, true)
        call UnitAddPermanentAbility(target, 'A42R')
        call SaveInteger(ObjectHashTable, GetHandleId(target), 'A42R', LoadInteger(ObjectHashTable, GetHandleId(target), 'A42R') + 1)
        call TriggerAddCondition(trig, Condition(function OnBurnTick))
        set trig = null
    endfunction

    private function OnEnumApply takes nothing returns nothing
        call ApplyBurnDot(TempUnit, GetEnumUnit(), TempReal1 / 5, enumIsFinal)
        call UnitDamageTargetEx(TempUnit, GetEnumUnit(), 1, TempReal1)
    endfunction

    private function OnRollTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local real x = LoadReal(HY, h, HY_KEY_X)
        local real y = LoadReal(HY, h, HY_KEY_Y)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer count = GetTriggerEvalCount(trig) - 26
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real nx
        local real ny
        local unit meteorDummy
        local group g
        if count == 1 then
            set meteorDummy = CreateUnit(GetOwningPlayer(caster), 'e01L', x, y, angle * bj_RADTODEG)
            call SaveUnitHandle(HY, h, HY_KEY_METEOR_DUMMY, meteorDummy)
        elseif count > 1 then
            set meteorDummy = LoadUnitHandle(HY, h, HY_KEY_METEOR_DUMMY)
        endif
        if count > 0 then
            set nx = CoordinateX50(GetUnitX(meteorDummy) + 15 * Cos(angle))
            set ny = CoordinateY50(GetUnitY(meteorDummy) + 15 * Sin(angle))
            call SetUnitX(meteorDummy, nx)
            call SetUnitY(meteorDummy, ny)
            if (count > 1 and ModuloInteger(count, 10) == 0) or count == 1 then
                set g = AllocationGroup(341)
                set TempUnit = caster
                set TempReal1 = 40 + 20 * level
                call GroupEnumUnitsInArea(g, nx, ny, 275, Condition(function FilterLivingEnemyNonStructureNonWard))
                set enumIsFinal = count > LoadInteger(HY, h, HY_KEY_MAX_TICKS)
                call ForGroup(g, function OnEnumApply)
                call DeallocateGroup(g)
                call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Other\\NeutralBuildingExplosion\\NeutralBuildingExplosion.mdl", nx, ny))
            endif
            if count > LoadInteger(HY, h, HY_KEY_MAX_TICKS) then
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
                call KillUnit(meteorDummy)
            endif
        endif
        set trig = null
        set g = null
        set meteorDummy = null
        set caster = null
        return false
    endfunction

    // 混沌陨石
    function ChaosMeteorOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real angle = Atan2(y - GetUnitY(caster), x - GetUnitX(caster))
        local unit fallDummy = CreateUnit(GetOwningPlayer(caster), 'e01K', x, y, angle * bj_RADTODEG)
        local integer level = GetUnitAbilityLevel(caster, 'Z602')
        call SetUnitTimeScale(fallDummy, .58)
        call UnitApplyTimedLife(fallDummy, 'BTLF', 1.75)
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerAddCondition(trig, Condition(function OnRollTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_Y, y * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_MAX_TICKS, R2I((350 + 200 * level + GetUnitCastRangeBonus(caster)) / 16.6))
        set trig = null
        set caster = null
        set fallDummy = null
    endfunction

endscope
