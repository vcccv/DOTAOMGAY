scope SpawnSpiderlings

    globals
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TARGET = 1
    endglobals

    function SpawnSpiderlingsOnMissileHit takes nothing returns boolean
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local integer level = GetUnitAbilityLevel(caster, 'A0BH')
        local boolean isReflected = false
        if level == 0 then
            set level = GetUnitAbilityLevel(target, 'A0BH')
            set isReflected = true
        endif
        if level != 0 then
            call UnitAddAbilityToTimed(target, 'A3B8', level, 2, 'B3B8')
            call EUX(target, 'A3B8', GetPlayerId(GetOwningPlayer(caster)), 2)
            call UnitDamageTargetEx(caster, target, 1, level * 75)
            // 莲花清莲宝珠反射
            if GetUnitAbilityLevel(target, 'A3E9') == 1 and IsUnitType(caster, UNIT_TYPE_HERO) and isReflected == false and IsUnitMagicImmune(caster) == false then
                if UnitHasSpellShield(caster) == false then
                    call PlayLotusReflectEffect(target)
                    call LaunchMissileDummyById(target, caster, 'h07V', "SpawnSpiderlingsOnMissileHit", 1200, true, true)
                else
                    call UnitRemoveSpellShield(caster)
                endif
            endif
        endif
        set caster = null
        set target = null
        return false
    endfunction

    private function OnDelayedLaunch takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        call LaunchMissileDummyById(LoadUnitHandle(HY, h, HY_KEY_CASTER), LoadUnitHandle(HY, h, HY_KEY_TARGET), 'h07V', "SpawnSpiderlingsOnMissileHit", 1200, true, true)
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)
        set tm = null
    endfunction

    function SpawnSpiderlingsOnSpellEffect takes nothing returns nothing
        local timer tm = null
        local integer h
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, GetSpellTargetUnit())
            call TimerStart(tm, 0, false, function OnDelayedLaunch)
            set tm = null
        endif
    endfunction

    private function SpawnFromDyingTarget takes nothing returns nothing
        local integer h = GetHandleId(UEDyingUnit)
        local integer count = GetUnitAbilityLevel(UEDyingUnit, 'A3B8')
        local real x = GetUnitX(UEDyingUnit)
        local real y = GetUnitY(UEDyingUnit)
        local integer ownerPid = LoadInteger(HY, h, 'A3B8')
        local player ownerPlayer = Player(ownerPid)
        local unit spiderling
        if ownerPlayer == Player(0) then
            set ownerPlayer = null
            return
        endif
        if count == 0 then
            set count = GetUnitAbilityLevel(PlayerHeroes[ownerPid], 'A0BH')
        endif
        if count == 0 then
            set count = 4
        endif
        loop
            set spiderling = CreateUnit(ownerPlayer, 'n019', x, y, 0)
            call UnitApplyTimedLife(spiderling, 'BTLF', 60)
            set count = count - 1
            exitwhen count == 0
        endloop
        set spiderling = null
        set ownerPlayer = null
    endfunction

    function SpawnSpiderlingsOnUnitDeath takes nothing returns nothing
        // 'A3B8' 由共享计时记录函数 EUX 写入
        if LoadInteger(HY, GetHandleId(UEDyingUnit), 'A3B8') > 0 then
            call SpawnFromDyingTarget()
        endif
    endfunction

    function SpawnSpiderlingsOnInitializer takes nothing returns nothing
        call RegisterUnitDeathMethod("SpawnSpiderlingsOnUnitDeath")
    endfunction

endscope
