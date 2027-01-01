scope WrathOfNature

    globals
        private unit enumNearest
        private real enumBestDist
        private real enumTargetX
        private real enumTargetY
        private unit enumCaster
    endglobals

    private function OnEnumFindNearest takes nothing returns nothing
        local unit candidate = GetEnumUnit()
        local real dist = GetDistanceBetween(GetUnitX(candidate), GetUnitY(candidate), enumTargetX, enumTargetY)
        if dist < enumBestDist and IsUnitVisibleToPlayer(candidate, GetOwningPlayer(enumCaster)) then
            set enumNearest = GetEnumUnit()
            set enumBestDist = dist
        endif
        set candidate = null
    endfunction

    function WrathOfNatureOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(GetTriggerUnit(), 'A1W8')
        local integer dummyAbilId = 'A07X'
        local group g
        local unit dummyCaster
        call TGV(13)
        if level == 0 then
            set level = GetUnitAbilityLevel(GetTriggerUnit(), 'A1W9')
            set dummyAbilId = 'A0AL'
        endif
        if target == null then
            set enumNearest = null
            set enumCaster = caster
            set enumBestDist = 999999
            set enumTargetX = GetSpellTargetX()
            set enumTargetY = GetSpellTargetY()
            set TempUnit = caster
            set g = AllocationGroup(202)
            call GroupEnumUnitsInRange(g, 0, 0, 9999, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function OnEnumFindNearest)
            call DeallocateGroup(g)
            set target = enumNearest
            set g = null
        endif
        if target != null then
            set dummyCaster = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
            call UnitAddPermanentAbility(dummyCaster, dummyAbilId)
            call SetUnitAbilityLevel(dummyCaster, dummyAbilId, level)
            call IssueTargetOrderById(dummyCaster, 852119, target)
            set dummyCaster = null
        endif
        set caster = null
        set target = null
    endfunction

    function WrathOfNatureOnUnitDeath takes nothing returns nothing
        if LoadInteger(HY, GetHandleId(UEDyingUnit), 'A3JO') > 0 then
            if IsUnitType(UEDyingUnit, UNIT_TYPE_HERO) then
                call UnitApplyTimedLife(CreateUnit(Player(LoadInteger(HY, GetHandleId(UEDyingUnit), 'A3JO')), 'efo2', GetUnitX(UEDyingUnit), GetUnitY(UEDyingUnit), 0), 'BEfn', 60)
            else
                call UnitApplyTimedLife(CreateUnit(Player(LoadInteger(HY, GetHandleId(UEDyingUnit), 'A3JO')), 'efon', GetUnitX(UEDyingUnit), GetUnitY(UEDyingUnit), 0), 'BEfn', 60)
            endif
            call DestroyEffect(AddSpecialEffect("war3mapImported\\NatureExplosion.mdx", GetUnitX(UEDyingUnit), GetUnitY(UEDyingUnit)))
        endif
    endfunction

    function WrathOfNatureOnInitializer takes nothing returns nothing
        call RegisterUnitDeathMethod("WrathOfNatureOnUnitDeath")
    endfunction

    // 自然之怒
    function WrathOfNatureDamagedEvent takes nothing returns nothing
        if GetUnitAbilityLevel(DESource, 'A0AL') > 0 then
            call UnitAddAbilityToTimed(DETarget, 'A3JO', 1, 4, 'B3JO')
            call EUX(DETarget, 'A3JO', GetPlayerId(GetOwningPlayer(DESource)), 4.01)
        endif
    endfunction

endscope
