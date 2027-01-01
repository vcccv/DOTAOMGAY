scope RaiseDead

    // 召唤死尸 A0QV
    function RaiseDeadOnMissileHit takes nothing returns nothing
        local integer h = GetHandleId(GetTriggeringTrigger())
        if IsUnitDeath(MissileHitTargetUnit) == false then
            call SetWidgetLife(MissileHitTargetUnit, GetWidgetLife(MissileHitTargetUnit) + LoadReal(HY, h,'n020')* .2)
        endif
    endfunction

    private function HealOwner takes unit u returns nothing
        local trigger t
        if GetUnitTypeId(u)=='n020' and IsUnitDeath(PlayerHeroes[GetPlayerId(GetOwningPlayer(u))]) == false then
            set t = LaunchMissileDummyById(u, PlayerHeroes[GetPlayerId(GetOwningPlayer(u))],'h00W', "RaiseDeadOnMissileHit", 400, false, true)
            call SaveReal(HY, GetHandleId(t),'n020', GetUnitState(u, UNIT_STATE_MAX_LIFE))
            set t = null
        endif
    endfunction

    function RaiseDeadOnDeath takes nothing returns nothing
        call HealOwner(UEDyingUnit)
    endfunction

    function RaiseDeadOnInit takes nothing returns nothing
        call RegisterUnitDeathMethod("RaiseDeadOnDeath")
    endfunction

    function RaiseDeadOnEnter takes unit summon returns nothing
        local unit owner = PlayerHeroes[GetPlayerId(GetOwningPlayer(summon))]
        local integer level = GetUnitAbilityLevel(owner, 'A0A8')
        if level > 0 then
            call UnitAddPermanentAbilitySetLevel(summon, 'A3J8', level)
            call UnitAddPermanentAbilitySetLevel(summon, 'A3J9', level)
        endif
        call UnitAddMaxLife(summon, R2I(GetUnitState(owner, UNIT_STATE_MAX_LIFE) * (.2 + .05 * level)))
        set owner = null
    endfunction

endscope
