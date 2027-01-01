scope Rupture

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_LAST_X = 23
        private constant integer HY_KEY_LAST_Y = 24
        private constant integer HY_KEY_TICKS = 25
    endglobals

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real prevX = LoadReal(HY, h, HY_KEY_LAST_X)
        local real prevY = LoadReal(HY, h, HY_KEY_LAST_Y)
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local real dist = SquareRoot((prevX - x) * (prevX - x) + (prevY - y) * (prevY - y))
        local real damage = .2 * level * dist
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS)
        if dist > 1300 then
            set damage = 0
        endif
        if damage > 5 then
            call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\BloodElfSpellThiefBlood.mdl", target, "origin"))
        endif
        if damage > 0 and IsUnitDeath(target) == false then
            call UnitDamageTargetEx(caster, target, 7, damage)
        endif
        call SaveReal(HY, h, HY_KEY_LAST_X, x * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, y * 1.)
        call SaveInteger(HY, h, HY_KEY_TICKS, ticks + 1)
        if IsUnitDeath(target) then
            call UnitRemoveAbility(target, 'A0IH')
            call UnitRemoveAbility(target, 'B08L')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif ticks > 4 * (6 + level) then
            call UnitRemoveAbility(target, 'A0IH')
            call UnitRemoveAbility(target, 'B08L')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function ApplyRupture takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger trig
        local integer h
        local integer level = GetUnitAbilityLevel(caster, 'A0LH')
        if not UnitAlive(target) then
            set caster = null
            set target = null
            return
        endif
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call UnitAddPermanentAbility(target, 'A0IH')
        call SetUnitAbilityLevel(target, 'A0IH', level)
        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\BloodElfSpellThiefBlood.mdl", target, "chest"))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_LAST_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_LAST_Y, GetUnitY(target) * 1.)
        call SaveInteger(HY, h, HY_KEY_TICKS, 0)
        call TriggerRegisterTimerEvent(trig, .25, true)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call UnitDamageTargetEx(caster, target, 6, 50 + 100 * level)
        set caster = null
        set target = null
        set trig = null
    endfunction

    function RuptureOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) and IsUnitCourier(GetSpellTargetUnit()) == false then
            call ApplyRupture()
        endif
    endfunction

endscope
