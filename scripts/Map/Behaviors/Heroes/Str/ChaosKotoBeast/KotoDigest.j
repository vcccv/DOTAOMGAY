scope KotoDigest

    globals
        constant integer SKILL_INDEX_KOTO_DIGEST = GetHeroSKillIndexBySlot(HERO_INDEX_CHAOS_KOTO_BEAST, 3)
        constant integer KOTO_DIGEST_THROW_ABILITY_ID = 'A32D'
        constant key KOTO_DIGEST_CHAGRES

        private constant integer HY_KEY_TREE = 0
    endglobals

    function DigestThrowOnMissileHit takes nothing returns nothing
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local integer level = GetUnitAbilityLevel(caster, 'A32E')
        local real damage = level * 40 + 40
        call UnitDamageTargetEx(caster, target, 1, damage)
        call CNX(target, 'A32F', 1, 4, 'B32F')
        set caster = null
        set target = null
    endfunction

    private function LaunchThrowMissile takes nothing returns nothing
        local trigger t = LaunchMissileDummyById(GetTriggerUnit(), GetSpellTargetUnit(), 'hKOD', "DigestThrowOnMissileHit", 1000, true, true)
        set t = null
    endfunction

    function DigestThrowOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local integer count = Table[GetHandleId(caster)].integer[KOTO_DIGEST_CHAGRES]
        if count > 0 then
            set count = count - 1
            set Table[GetHandleId(caster)].integer[KOTO_DIGEST_CHAGRES] = count
            call SetUnitAbilityCharges(caster, KOTO_DIGEST_THROW_ABILITY_ID, count)
            if count == 0 then
                call UnitDisableAbility(caster, KOTO_DIGEST_THROW_ABILITY_ID, false)
            endif
        endif
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call LaunchThrowMissile()
        endif
        set caster = null
    endfunction

    function DigestThrowOnSpellCast takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local integer count = Table[GetHandleId(caster)].integer[KOTO_DIGEST_CHAGRES]
        if count <= 0 then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), "没有树木可使用")
        endif
        set caster = null
    endfunction

    // 间接的给哨兵技能
    function KotoDigestOnLearn takes nothing returns nothing
        call UnitAddPermanentAbility(GetTriggerUnit(), 'A32E')
        call SetUnitAbilityLevel(GetTriggerUnit(), 'A32E', GetUnitAbilityLevel(GetTriggerUnit(), 'A32Y'))
    endfunction

    private function OnDestroyTreeExpire takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local destructable tree = LoadDestructableHandle(HY, GetHandleId(t), HY_KEY_TREE)
        local unit dummy = CreateUnit(Player(15), 'e00E', GetDestructableX(tree), GetDestructableY(tree), 0)
        call UnitAddAbility(dummy, 'A1FD')
        call IssueTargetOrderById(dummy, 852146, tree)
        call FlushChildHashtable(HY, GetHandleId(t))
        call PauseTimer(t)
        call DestroyTimer(t)
        set dummy = null
        set tree = null
        set t = null
    endfunction

    private function ScheduleDestroyTree takes destructable tree returns nothing
        local timer t = CreateTimer()
        call TimerStart(t, .3, false, function OnDestroyTreeExpire)
        call SaveDestructableHandle(HY, GetHandleId(t), HY_KEY_TREE, tree)
        set t = null
    endfunction

    function KotoDigestOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer count = Table[GetHandleId(caster)].integer[KOTO_DIGEST_CHAGRES]
        if count == 0 then
            call UnitEnableAbility(caster, KOTO_DIGEST_THROW_ABILITY_ID, false)
        endif
        set count = count + 1
        set Table[GetHandleId(caster)].integer[KOTO_DIGEST_CHAGRES] = count
        call SetUnitAbilityCharges(caster, KOTO_DIGEST_THROW_ABILITY_ID, count)
        call ScheduleDestroyTree(GetSpellTargetDestructable())
        set caster = null
    endfunction

    function KotoDigestOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif
        if UnitAddPermanentAbility(owner, KOTO_DIGEST_THROW_ABILITY_ID) then
            call SetUnitAbilityCharges(owner, KOTO_DIGEST_THROW_ABILITY_ID, Table[GetHandleId(owner)].integer[KOTO_DIGEST_CHAGRES])
            if Table[GetHandleId(owner)].integer[KOTO_DIGEST_CHAGRES] == 0 then
                call UnitDisableAbility(owner, KOTO_DIGEST_THROW_ABILITY_ID, false)
            endif
        endif
        set owner = null
    endfunction

    function KotoDigestOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif
        call UnitRemoveAbility(owner, KOTO_DIGEST_THROW_ABILITY_ID)
        set owner = null
    endfunction

endscope
