scope Burrowstrike

    globals
        private constant integer HY_KEY_STUN_TARGET = 0
        private constant integer HY_KEY_DEST_X = 6
        private constant integer HY_KEY_DEST_Y = 7
        private constant integer HY_KEY_CASTER = 14
    endglobals

    private function OnArrive takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real x = LoadReal(HY, h, HY_KEY_DEST_X)
        local real y = LoadReal(HY, h, HY_KEY_DEST_Y)
        call DzSetUnitPosition(caster, CoordinateX50(x), CoordinateY50(y))
        call SetUnitAnimation(caster, "morph ALTERNATE")
        call QueueUnitAnimation(caster, "stand")
        call YDWEUnitRemoveStun(caster)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        return false
    endfunction

    private function OnAddStun takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        call YDWEUnitAddStun(LoadUnitHandle(HY, h, HY_KEY_STUN_TARGET))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        return false
    endfunction

    private function AddStunAfterZeroSec takes unit caster returns nothing
        local integer h = CreateTimerEventTrigger(0., false, function OnAddStun)
        call SaveUnitHandle(HY, h, HY_KEY_STUN_TARGET, caster)
    endfunction

    function BurrowstrikeOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A06O') + GetUnitAbilityLevel(caster, 'A3NX')
        local real angle
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real tx
        local real ty
        local integer h
        local unit target = GetSpellTargetUnit()
        if target != null then
            set tx = GetUnitX(target)
            set ty = GetUnitY(target)
        else
            set tx = GetSpellTargetX()
            set ty = GetSpellTargetY()
        endif
        set angle = AngleBetweenXY(x, y, tx, ty)
        set h = CreateTimerEventTrigger(GetDistanceBetween(x, y, tx, ty) / 2000, false, function OnArrive)
        call AddStunAfterZeroSec(caster)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_DEST_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_Y, ty * 1.)

        if GetDistanceBetween(x, y, tx, ty) < 150 then
            set tx = x + 150 * Cos(angle * bj_DEGTORAD)
            set ty = y + 150 * Sin(angle * bj_DEGTORAD)
        endif
        if target != null and not UnitHasSpellShield(target) then
            set target = null
        endif
        call UnitSpellEffectImpale(caster, target, 40 + 60 * level, 1.65, .52, x, y, tx, ty, 175, null, true, 1600)
        set caster = null
        set target = null
    endfunction

endscope
