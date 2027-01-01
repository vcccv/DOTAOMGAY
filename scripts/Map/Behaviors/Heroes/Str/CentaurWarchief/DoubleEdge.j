scope DoubleEdge

    //***************************************************************************
    //*
    //*  双刃剑
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_DOUBLE_EDGE = GetHeroSKillIndexBySlot(HERO_INDEX_CENTAUR_WARCHIEF, 2)

        private unit doubleEdgeCaster
        private real doubleEdgeDamage
    endglobals

    private function DamageAreaFilter takes nothing returns boolean
        local unit target = GetFilterUnit()
        local unit caster = doubleEdgeCaster

        if IsUnitEnemy(caster, GetOwningPlayer(target)) and UnitAlive(target) and IsUnitMagicImmune(target) == false and not IsUnitWard(target) and IsUnitType(target, UNIT_TYPE_STRUCTURE) == false then
            call UnitDamageTargetEx(caster, target, 1, doubleEdgeDamage)
        endif

        set caster = null
        set target = null
        return false
    endfunction

    private function ApplyDoubleEdge takes unit caster, unit target, integer level, boolean isReflected returns nothing
        local real x = GetWidgetX(target)
        local real y = GetWidgetY(target)
        local group g

        if GetUnitAbilityLevel(target, 'A3E9') == 1 and not isReflected and not IsUnitWard(caster) then
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
            call SaveInteger(OtherHashTable2, 'A3E9', 0, level)
            call ExecuteFunc("DoubleEdgeOnEchoShellReflect")
        endif

        if UnitHasSpellShield(target) == false then
            set g = AllocationGroup(140)
            set doubleEdgeCaster = caster
            set doubleEdgeDamage = 100 + level * 75
            call GroupEnumUnitsInArea(g, x, y, 190, Condition(function DamageAreaFilter))
            call DestroyEffect(AddSpecialEffect("war3mapImported\\DoubleEdgeTarget.mdx", x, y))
            if GetWidgetLife(caster) < doubleEdgeDamage * .75 then
                set doubleEdgeDamage = R2I(GetWidgetLife(caster) / .75) - 10
            endif
            call UnitDamageTargetEx(caster, caster, 1, doubleEdgeDamage)
            call DeallocateGroup(g)
            set g = null
        elseif isReflected then
            call UnitRemoveSpellShield(target)
        endif
    endfunction

    function DoubleEdgeOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()

        call ApplyDoubleEdge(caster, GetSpellTargetUnit(), GetUnitAbilityLevel(caster, 'A00L'), false)
        set caster = null
    endfunction

    function DoubleEdgeOnEchoShellReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)

        call PlayLotusReflectEffect(caster)
        call ApplyDoubleEdge(caster, target, LoadInteger(OtherHashTable2, 'A3E9', 0), true)
        call FlushChildHashtable(OtherHashTable2, 'A3E9')

        set caster = null
        set target = null
    endfunction

    function DoubleEdgeOnSpellCast takes nothing returns nothing
        call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\DoubleEdgeCaster.mdx", GetTriggerUnit(), "hand, right"))
    endfunction

endscope
