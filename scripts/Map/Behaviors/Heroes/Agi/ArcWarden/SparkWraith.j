scope SparkWraith

    globals
        private constant integer HT_KEY_WRAITH = 0
        private constant integer HT_KEY_TARGET = 1
        private constant integer HT_KEY_OWNER_PLAYER = 2
        private constant integer HT_KEY_CASTER = 3
        private constant integer HT_KEY_TICKS = 0
        private constant integer HT_KEY_DAMAGE = 1
        private constant integer HT_KEY_CENTER_X = 0
        private constant integer HT_KEY_CENTER_Y = 1
    endglobals

    private function ConsiderCandidate takes unit candidate returns nothing
        local real dx = GetWidgetX(candidate) - Temp__ArrayReal[0]
        local real dy = GetWidgetY(candidate) - Temp__ArrayReal[1]
        local real dist = SquareRoot(dx * dx + dy * dy)
        if Temp__ArrayUnit[0] == null or Temp__ArrayReal[2] > dist then
            set Temp__ArrayReal[2] = dist
            set Temp__ArrayUnit[0] = candidate
        endif
    endfunction

    private function OnSearchFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        if IsUnitEnemy(candidate, Temp__Player) and not IsUnitWard(candidate) and IsUnitMagicImmune(candidate) == false and UnitAlive(candidate) and IsUnitType(candidate, UNIT_TYPE_STRUCTURE) == false and (IsUnitType(candidate, UNIT_TYPE_ANCIENT) == false or DRX(candidate)) then
            call ConsiderCandidate(candidate)
        endif
        set candidate = null
        return false
    endfunction

    private function OnChaseTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit wraith = LoadUnitHandle(ObjectHashTable, h, HT_KEY_WRAITH)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET)
        local real dx
        local real dy
        local real wx
        local real wy
        local real angle
        if IsUnitDeath(target) then
            call KillUnit(wraith)
            call DestroyTimerAndFlushHT_P(tm)
            set target = null
            set wraith = null
            set tm = null
            return
        endif
        set wx = GetWidgetX(wraith)
        set wy = GetWidgetY(wraith)
        set dx = wx - GetWidgetX(target)
        set dy = wy - GetWidgetY(target)
        if 15 > SquareRoot(dx * dx + dy * dy) then
            call UnitDamageTargetEx(LoadUnitHandle(ObjectHashTable, h, HT_KEY_CASTER), target, 1, LoadInteger(ObjectHashTable, h, HT_KEY_DAMAGE))
            call KillUnit(wraith)
            call DestroyTimerAndFlushHT_P(tm)
            set target = null
            set wraith = null
            set tm = null
            return
        endif
        set angle = Atan2(-dy, -dx)
        call SetUnitX(wraith, wx + 10.625 * Cos(angle))
        call SetUnitY(wraith, wy + 10.625 * Sin(angle))
        set target = null
        set wraith = null
        set tm = null
    endfunction

    private function OnWaitTick takes nothing returns nothing
        local unit wraith = null
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer ticks = LoadInteger(ObjectHashTable, h, HT_KEY_TICKS)
        if ticks == 1000 then
            call KillUnit(LoadUnitHandle(ObjectHashTable, h, HT_KEY_WRAITH))
            call DestroyTimerAndFlushHT_P(tm)
            set tm = null
            return
        endif
        set Temp__Player = LoadPlayerHandle(ObjectHashTable, h, HT_KEY_OWNER_PLAYER)
        set Temp__ArrayUnit[0] = null
        set Temp__ArrayReal[0] = LoadReal(ObjectHashTable, h, HT_KEY_CENTER_X)
        set Temp__ArrayReal[1] = LoadReal(ObjectHashTable, h, HT_KEY_CENTER_Y)
        call GroupEnumUnitsInArea(AK, Temp__ArrayReal[0], Temp__ArrayReal[1], 375, Condition(function OnSearchFilter))
        call SaveInteger(ObjectHashTable, h, HT_KEY_TICKS, ticks + 1)
        if Temp__ArrayUnit[0] != null then
            set wraith = LoadUnitHandle(ObjectHashTable, h, HT_KEY_WRAITH)
            call SetUnitAnimationByIndex(wraith, 2)
            call SetUnitVertexColorEx(wraith, -1, -1, -1, 150)
            call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, Temp__ArrayUnit[0])
            call TimerStart(tm, .025, true, function OnChaseTick)
            set wraith = null
        endif
        set tm = null
    endfunction

    private function OnActivated takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        call TimerStart(tm, .05, true, function OnWaitTick)
        call SetUnitAnimationByIndex(LoadUnitHandle(ObjectHashTable, h, HT_KEY_WRAITH), 1)
        set tm = null
    endfunction

    function SparkWraithOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local unit caster = GetTriggerUnit()
        local player ownerPlayer = GetOwningPlayer(caster)
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local unit wraith = CreateUnit(ownerPlayer, 'h0EG', x, y, 270)
        local integer h = GetHandleId(tm)
        call UnitAddAbility(wraith, 'Aloc')
        call UnitAddAbility(wraith, 'A04R')
        call UnitAddAbility(wraith, 'Arav')
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_WRAITH, wraith)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_CASTER, caster)
        call SavePlayerHandle(ObjectHashTable, h, HT_KEY_OWNER_PLAYER, ownerPlayer)
        call SaveInteger(ObjectHashTable, h, HT_KEY_TICKS, 0)
        call SaveInteger(ObjectHashTable, h, HT_KEY_DAMAGE, 100 + 50 * GetUnitAbilityLevel(caster, 'A2LL'))
        call SaveReal(ObjectHashTable, h, HT_KEY_CENTER_X, x)
        call SaveReal(ObjectHashTable, h, HT_KEY_CENTER_Y, y)
        call SetUnitAnimationByIndex(wraith, 0)
        call TimerStart(tm, 3, false, function OnActivated)
        set ownerPlayer = null
        set wraith = null
        set caster = null
        set tm = null
    endfunction

endscope
