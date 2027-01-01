scope SplinterBlast

    globals
        private unit enumCaster = null
        private unit enumPrimaryTarget = null
        private integer enumLevel = 0

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_IS_REFLECTED = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_PROJECTILE = 45
    endglobals

    private function ShardTargetFilter takes nothing returns boolean
        return IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit()) and IsNotAncientOrBear(GetFilterUnit())
    endfunction

    function SplinterBlastOnShardHit takes nothing returns nothing
        local integer h = GetHandleId(GetTriggeringTrigger())
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        // ZG 为 N6X 弹道命中时传递目标的公共全局
        local unit target = ZG
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        if IsUnitMagicImmune(target) == false then
            call UnitDamageTargetEx(caster, target, 1, 20 + 80 * level)
            call UnitAddAbilityLevel1ToTimed(target, 'C030', 'D030', 4)
            call CXX(target, 'A2MJ', 1, 4)
        endif
        set caster = null
        set target = null
    endfunction

    private function LaunchShardEnum takes nothing returns nothing
        local unit caster = enumCaster
        local unit target = GetEnumUnit()
        local trigger t = N6X(enumPrimaryTarget, target, 'h0EC', "SplinterBlastOnShardHit", 600)
        local integer h = GetHandleId(t)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, enumLevel)
        set caster = null
        set target = null
        set t = null
    endfunction

    private function OnPrimaryImpact takes unit caster, unit target, integer level, boolean isReflected returns nothing
        local group g = AllocationGroup(484)
        set TempUnit = caster
        set enumCaster = caster
        set enumPrimaryTarget = target
        set enumLevel = level
        call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 500, Condition(function ShardTargetFilter))
        call GroupRemoveUnit(g, target)
        call ForGroup(g, function LaunchShardEnum)
        call DeallocateGroup(g)
        if GetUnitAbilityLevel(target, 'A3E9') == 1 and isReflected == false and not IsUnitMagicImmune(caster) then
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
            call SaveInteger(OtherHashTable2, 'A3E9', 0, level)
            call ExecuteFunc("SplinterBlastOnLotusReflect")
        endif
        set caster = null
        set target = null
        set g = null
    endfunction

    private function OnProjectileTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit projectile = LoadUnitHandle(HY, h, HY_KEY_PROJECTILE)
        local real px = GetUnitX(projectile)
        local real py = GetUnitY(projectile)
        local real tx = GetUnitX(target)
        local real ty = GetUnitY(target)
        local real dist = GetDistanceBetween(tx, ty, px, py)
        local integer ticks = GetTriggerEvalCount(t)
        local real angleDeg = AngleBetweenXY(px, py, tx, ty)
        local real nextX
        local real nextY
        local real step = dist / ((1. / .02) - ticks)
        if step < 650 * .02 then
            set step = 650 * .02
        endif
        set nextX = px + step * Cos(angleDeg * bj_DEGTORAD)
        set nextY = py + step * Sin(angleDeg * bj_DEGTORAD)
        call SetUnitX(projectile, nextX)
        call SetUnitY(projectile, nextY)
        call SetUnitFacing(projectile, angleDeg)
        if GetDistanceBetween(tx, ty, nextX, nextY) <= step then
            call KillUnit(projectile)
            call OnPrimaryImpact(caster, target, LoadInteger(HY, h, HY_KEY_LEVEL), LoadBoolean(HY, h, HY_KEY_IS_REFLECTED))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif
        set t = null
        set target = null
        set caster = null
        set projectile = null
        return false
    endfunction

    private function LaunchProjectile takes unit caster, unit target, integer level, boolean isReflected returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit projectile = CreateUnit(GetOwningPlayer(caster), 'e01E', GetUnitX(caster), GetUnitY(caster), 0)
        call TriggerRegisterTimerEvent(t, .02, true)
        call TriggerAddCondition(t, Condition(function OnProjectileTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveBoolean(HY, h, HY_KEY_IS_REFLECTED, isReflected)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_PROJECTILE, projectile)
        set projectile = null
        set t = null
    endfunction

    function SplinterBlastOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        if UnitHasSpellShield(target) == false then
            call LaunchProjectile(caster, target, level, false)
        endif
        set caster = null
        set target = null
    endfunction

    function SplinterBlastOnLotusReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)
        local integer level = LoadInteger(OtherHashTable2, 'A3E9', 0)
        call PlayLotusReflectEffect(LoadUnitHandle(OtherHashTable2, 'A3E9', 0))
        if UnitHasSpellShield(target) == false then
            call LaunchProjectile(caster, target, level, true)
        endif
        set caster = null
        set target = null
        call FlushChildHashtable(OtherHashTable2, 'A3E9')
    endfunction

endscope
