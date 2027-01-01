scope SuicideSquadAttack

    //***************************************************************************
    //*
    //*  自爆
    //*
    //***************************************************************************
    private function PlaySuicideOrderSound takes nothing returns nothing
        local real tx
        local real ty

        if GetTriggerEventId() == EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER then
            set tx = GetUnitX(GetOrderTargetUnit())
            set ty = GetUnitY(GetOrderTargetUnit())
        else
            set tx = GetOrderPointX()
            set ty = GetOrderPointY()
        endif

        if GetDistanceBetween(GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit()), tx, ty) < 700 then
            call PlaySoundAtPosition(snd_SuicideSquadAttack, tx, ty)
        endif
    endfunction

    private function SuicideSquadOnOrder takes nothing returns boolean
        if GetIssuedOrderId() == 852040 then
            call PlaySuicideOrderSound()
        endif
        return false
    endfunction

    function SuicideSquadOnLearn takes nothing returns nothing
        local trigger t = CreateTrigger()

        call TriggerRegisterPlayerUnitEvent(t, GetOwningPlayer(GetTriggerUnit()), EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER, null)
        call TriggerRegisterPlayerUnitEvent(t, GetOwningPlayer(GetTriggerUnit()), EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER, null)
        call TriggerAddCondition(t, Condition(function SuicideSquadOnOrder))

        set t = null
    endfunction

    private function SuicideSquadTargetFilter takes nothing returns boolean
        return IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and not IsUnitWard(GetFilterUnit()) and not IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) and UnitAlive(GetFilterUnit())
    endfunction

    private function DetonateSuicideSquad takes unit caster returns nothing
        local integer level = GetUnitAbilityLevel(caster, 'A06B') + GetUnitAbilityLevel(caster, 'A471')
        local real fullDamage = 0
        local real partialDamage = 0
        local group g = AllocationGroup(274)
        local unit first
        local unit owner = I_X(caster)

        if level == 1 then
            set fullDamage = 500
            set partialDamage = 260
        elseif level == 2 then
            set fullDamage = 650
            set partialDamage = 300
        elseif level == 3 then
            set fullDamage = 850
            set partialDamage = 340
        elseif level == 4 then
            set fullDamage = 1150
            set partialDamage = 380
        endif

        set TempUnit = caster
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 500, Condition(function SuicideSquadTargetFilter))
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            if IsUnitInRange(first, caster, 205) then
                call IOX(owner, first, 2, fullDamage, 0)
            else
                call IOX(owner, first, 2, partialDamage, 0)
            endif
            call GroupRemoveUnit(g, first)
        endloop
        call DeallocateGroup(g)

        // 共享 HY 键 'suic'（自杀死亡判定）与 'A06B'（自爆击杀经验判定）
        call SaveBoolean(HY, GetHandleId(caster), 'suic', true)
        call StartTimedUnitFlag(caster, 'A06B', 0.1)

        set owner = null
        set g = null
        set first = null
    endfunction

    function SuicideSquadOnSpellEffect takes nothing returns nothing
        call DetonateSuicideSquad(GetTriggerUnit())
    endfunction

    function SuicideSquadOnForcedDetonate takes nothing returns nothing
        call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Other\\NeutralBuildingExplosion\\NeutralBuildingExplosion.mdl", GetUnitX(TempUnit), GetUnitY(TempUnit)))
        call DetonateSuicideSquad(TempUnit)
    endfunction

endscope
