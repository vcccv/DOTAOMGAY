scope LightningBolt

    //***************************************************************************
    //*
    //*  雷击
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_LIGHTNING_BOLT = GetHeroSKillIndexBySlot(HERO_INDEX_ZEUS, 2)

        private constant integer LIGHTNING_BOLT_ABILITY_ID = 'A0JC'
        private constant integer LIGHTNING_BOLT_DUMMY_ID = 'e000'
        private constant integer LIGHTNING_BOLT_GROUND_DUMMY_ID = 'e00C'
        private constant integer LIGHTNING_BOLT_VISUAL_ABIL_ID = 'A3FR'
    endglobals

    private function IsValidAutoTarget takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitType(candidate, UNIT_TYPE_HERO) and IsAliveNotStrucNotWard(candidate) and IsUnitEnemy(candidate, GetOwningPlayer(TempUnit)) and not IsUnitMagicImmune(candidate)

        set candidate = null
        return ok
    endfunction

    private function CastLightningBolt takes unit caster, unit target, integer level, boolean isReflected, real x, real y returns nothing
        local unit dummy
        local real damageValue = 25 + level * 75
        local group g

        if level == 3 then
            set damageValue = 275
        endif
        if level == 4 then
            set damageValue = 350
        endif

        if target == null then
            set g = AllocationGroup(299)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, x, y, 425, Condition(function IsValidAutoTarget))
            set target = GetClosestUnitInGroup(g, x, y)
            call DeallocateGroup(g)
            set g = null
        endif

        if target != null and not UnitHasSpellShield(target) then
            // A3E9 为莲花球反弹状态
            if GetUnitAbilityLevel(target, 'A3E9') == 1 and not IsUnitMagicImmune(caster) and not isReflected then
                call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
                call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
                call SaveInteger(OtherHashTable2, 'A3E9', 0, level)
                call ExecuteFunc("LightningBoltOnEchoShellReflect")
            endif
            set x = GetUnitX(target)
            set y = GetUnitY(target)
            // TDV 施加短暂微型眩晕，IOX 延迟 0.25s 结算魔法伤害
            call TDV(target)
            call IOX(caster, target, 1, damageValue, .25)
        endif

        set dummy = CreateUnit(GetOwningPlayer(caster), LIGHTNING_BOLT_DUMMY_ID, x, y, 0)
        call UnitAddAbility(dummy, 'Aloc')
        call UnitAddAbility(dummy, LIGHTNING_BOLT_VISUAL_ABIL_ID)
        call UnitApplyTimedLife(dummy, 'BTLF', 4.5)
        call SetUnitPathing(dummy, false)

        if target == null or not IssueTargetOrderById(dummy, 852119, target) then
            set target = CreateUnit(GetOwningPlayer(caster), LIGHTNING_BOLT_GROUND_DUMMY_ID, x, y, 0)
            call UnitApplyTimedLife(target, 'BTLF', .2)
            call UnitAddAbility(target, 'Aetl')
            call IssueTargetOrderById(dummy, 852119, target)
            call DestroyEffect(AddSpellEffectById(LIGHTNING_BOLT_VISUAL_ABIL_ID, EFFECT_TYPE_TARGET, x, y))
        endif

        set g = null
        set dummy = null
        set target = null
    endfunction

    function LightningBoltOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        call CastLightningBolt(caster, target, GetUnitAbilityLevel(caster, LIGHTNING_BOLT_ABILITY_ID), false, GetSpellTargetX(), GetSpellTargetY())

        set caster = null
        set target = null
    endfunction

    function LightningBoltOnEchoShellReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)
        local integer level = LoadInteger(OtherHashTable2, 'A3E9', 0)

        // 先在反弹者身上播放清莲宝珠特效，再施放雷击。
        call PlayLotusReflectEffect(caster)
        call CastLightningBolt(caster, target, level, true, GetUnitX(target), GetUnitY(target))
        call FlushChildHashtable(OtherHashTable2, 'A3E9')

        set caster = null
        set target = null
    endfunction

    // 供多重施法对地施放雷击时通过 ExecuteFunc 回调
    function LightningBoltOnMultiCastGround takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local integer level = LoadInteger(OtherHashTable2, 'A3E9', 0)
        local real x = LoadReal(OtherHashTable2, 'A3E9', 0)
        local real y = LoadReal(OtherHashTable2, 'A3E9', 1)

        call CastLightningBolt(caster, null, level, true, x, y)
        call FlushChildHashtable(OtherHashTable2, 'A3E9')

        set caster = null
    endfunction

endscope
