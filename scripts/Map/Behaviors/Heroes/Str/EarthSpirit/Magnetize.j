scope Magnetize

    //***************************************************************************
    //*
    //*  磁化
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_MAGNETRIZE = GetHeroSKillIndexBySlot(HERO_INDEX_EARTH_SPIRIT, 4)

        private constant integer MAGNETIZE_ABILITY_ID = 'A2TI'

        private constant integer HY_KEY_CASTER   = 2
        private constant integer HY_KEY_TARGET   = 17
        private constant integer HY_KEY_EFFECT   = 32
        private constant integer HY_KEY_END_TIME = 807

        private unit enumCaster
        private unit enumSpreadSource
    endglobals

    private function OnEnumTriggerStoneSpread takes nothing returns nothing
        set enumSpreadSource = GetEnumUnit()
        // 通过 ExecuteFunc 打破 OnMagnetizeTick -> EmitMagnetizePulse 的循环声明依赖
        call ExecuteFunc("MagnetizeSpreadFromStoneCallback")
    endfunction

    private function IsFreshStoneFilter takes nothing returns boolean
        local unit    candidate = GetFilterUnit()
        local integer uh        = GetHandleId(candidate)
        local boolean ok        = not IsUnitDeath(candidate) and GetUnitTypeId(candidate) == EARTH_SPIRIT_STONE_UNIT_ID and LoadInteger(HY, uh, EARTH_SPIRIT_HY_SMASH_MOVING) != 1 and LoadInteger(HY, uh, EARTH_SPIRIT_HY_MAGNETIZE_CONSUMED) != 1

        set candidate = null
        return ok
    endfunction

    private function OnMagnetizeTick takes nothing returns boolean
        local trigger trig      = GetTriggeringTrigger()
        local integer h         = GetHandleId(trig)
        local unit    caster    = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit    owner     = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real    x         = GetUnitX(owner)
        local real    y         = GetUnitY(owner)
        local group   g
        local integer tickCount = GetTriggerEvalCount(trig)
        local integer level     = GetUnitAbilityLevel(caster, MAGNETIZE_ABILITY_ID)
        local real    endTime   = LoadReal(HY, GetHandleId(owner), HY_KEY_END_TIME)

        if ModuloInteger(tickCount, 5) == 0 then
            call UnitDamageTargetEx(caster, owner, 1, (25 + 25 * level) / 2)
        endif

        if IsUnitType(owner, UNIT_TYPE_HERO) and UnitAlive(owner) and GetGameTime() <= endTime then
            set enumCaster = caster
            set g = AllocationGroup(186)
            call GroupEnumUnitsInArea(g, x, y, 300, Condition(function IsFreshStoneFilter))
            call ForGroup(g, function OnEnumTriggerStoneSpread)
            call DeallocateGroup(g)
            // 巨石爆炸也可能刷新引爆者本身。
            set endTime = LoadReal(HY, GetHandleId(owner), HY_KEY_END_TIME)
        endif

        if GetGameTime() > endTime or IsUnitDeath(owner) then
            call SaveInteger(HY, GetHandleId(owner), EARTH_SPIRIT_HY_MAGNETIZE_FLAG, 2)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig   = null
        set caster = null
        set owner  = null
        set g      = null
        return false
    endfunction

    private function ApplyMagnetizeToUnit takes unit caster, unit target returns nothing
        local trigger trig
        local integer h
        local integer uh      = GetHandleId(target)
        local real    endTime = LoadReal(HY, uh, HY_KEY_END_TIME)

        call SaveReal(HY, uh, HY_KEY_END_TIME, (GetGameTime() + 6) * 1.)
        if endTime < GetGameTime() then
            call SaveInteger(HY, uh, EARTH_SPIRIT_HY_MAGNETIZE_FLAG, 1)
            set trig = CreateTrigger()
            set h    = GetHandleId(trig)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\MagnetizeTargetOverhead.mdx", target, "origin"))
            call TriggerRegisterTimerEvent(trig, .1, true)
            call TriggerAddCondition(trig, Condition(function OnMagnetizeTick))
        endif

        set trig = null
    endfunction

    private function OnEnumApplyMagnetize takes nothing returns nothing
        call ApplyMagnetizeToUnit(enumCaster, GetEnumUnit())
    endfunction

    private function EmitMagnetizePulse takes unit caster, unit originUnit returns nothing
        local group g      = AllocationGroup(187)
        local real  x      = GetUnitX(originUnit)
        local real  y      = GetUnitY(originUnit)
        local real  radius = 300

        if GetUnitTypeId(originUnit) == EARTH_SPIRIT_STONE_UNIT_ID then
            call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\DemolisherMissile\\DemolisherMissile.mdx", x, y))
            call UnitApplyTimedLife(originUnit, 'BTLF', 5)
            call SaveInteger(HY, GetHandleId(originUnit), EARTH_SPIRIT_HY_MAGNETIZE_CONSUMED, 1)
            call SetUnitVertexColor(originUnit, 0, 0, 0, 100)
            set radius = 600
        else
            call DestroyEffect(AddSpecialEffect("war3mapImported\\MagnetizeCastAoE.mdx", x, y))
        endif

        set TempUnit         = caster
        set enumCaster       = caster
        set enumSpreadSource = originUnit
        call GroupEnumUnitsInArea(g, x, y, radius, Condition(function FilterLivingEnemyNotMagicImmune))
        call ForGroup(g, function OnEnumApplyMagnetize)
        call DeallocateGroup(g)

        set g = null
    endfunction

    // 公开供 OnEnumTriggerStoneSpread 通过 ExecuteFunc 递归扩散磁化
    function MagnetizeSpreadFromStoneCallback takes nothing returns nothing
        call EmitMagnetizePulse(enumCaster, enumSpreadSource)
    endfunction

    function MagnetrizeOnSpellEffect takes nothing returns nothing
        call EmitMagnetizePulse(GetTriggerUnit(), GetTriggerUnit())
    endfunction

endscope
