scope MindControl

    // 心灵控制 A46J
    private function ChangeOwner takes unit u, player p, real dur returns nothing
        call K7R(u)
        call SetUnitOwner(u, p, true)
        call UnitApplyTimedLife(u,'BTLF', dur)
        call UnitAddPermanentAbility(u,'A46M')
        call DestroyEffect(AddSpecialEffectTarget(GetAbilityEffectById('A46K', EFFECT_TYPE_TARGET, 0), u, GetAbilityEffectById('A46K', EFFECT_TYPE_TARGET, 1)))
    endfunction

    private function ControlTarget takes unit d, unit t, real dur, integer life returns nothing
        //call BJDebugMsg(GetUnitName(t))
        if IsUnitIllusion(t) then
            call ChangeOwner(t, GetOwningPlayer(d), dur)
        elseif not IssueTargetOrderById(d, 852581, t) then
            call UnitShareVision(t, GetOwningPlayer(d), true)
            if not IssueTargetOrderById(d, 852581, t) then
                call UnitShareVision(t, GetOwningPlayer(d), false)
            else
                call UnitApplyTimedLife(t,'BTLF', dur)
                call I8X(t)
                call UnitAddPermanentAbility(t,'A46M')
                call UnitAddMaxLife(t, life)
            endif
        else
            call UnitApplyTimedLife(t,'BTLF', dur)
            call I8X(t)
            call UnitAddPermanentAbility(t,'A46M')
            call UnitAddMaxLife(t, life)
        endif
    endfunction

    function MindControl_Filter takes unit u returns boolean
        return (IsUnitEnemy(u, GetOwningPlayer(TempUnit)) and IsAliveNotStrucNotWard(u) and not IsUnitType(u, UNIT_TYPE_HERO) and not IsUnitSpiritBear(u) and not IsUnitBrewmasterElementById(GetUnitTypeId(u)) and not IsUnitFamiliarById(GetUnitTypeId(u)) and not CSX(u))
    endfunction

    private function FilterTarget takes nothing returns boolean
        return MindControl_Filter(GetFilterUnit())
    endfunction

    function MindControlOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(157)
        local unit whichUnit = GetTriggerUnit()
        local unit d = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(whichUnit), GetUnitY(whichUnit), 0)
        local unit u
        local integer lv = GetUnitAbilityLevel(whichUnit,'A46J')
        local boolean b = IsPlayerSentinel(GetOwningPlayer(whichUnit))
        local integer c
        local integer GOX = 0
        local integer LAR = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetTriggerPlayer())],'A0A8')
        local real dur = 30 + 5 * LAR
        local integer life = LAR * 50
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        call UnitAddAbility(d,'A46K')
        call DestroyEffect(AddSpecialEffect("MindControl.mdx", x, y))
        set TempUnit = whichUnit
        call GroupEnumUnitsInArea(g, x, y, 350, Condition(function FilterTarget))
        loop
            set u = FirstOfGroup(g)
        exitwhen u == null
            if IsUnitType(u, UNIT_TYPE_ANCIENT) then
                if lv == 3 then
                    call ControlTarget(d, u, dur, life)
                endif
            elseif IsUnitIllusion(u) or(GetOwningPlayer(u) != SentinelPlayers[0]and GetOwningPlayer(u) != ScourgePlayers[0]and GetOwningPlayer(u) != NeutralCreepPlayer) then
                if lv > 1 then
                    call ControlTarget(d, u, dur, life)
                endif
            else
                call ControlTarget(d, u, dur, life)
            endif
            call GroupRemoveUnit(g, u)
        endloop
        call DeallocateGroup(g)
        set g = null
        set d = null
        set whichUnit = null
        set u = null
    endfunction

endscope
