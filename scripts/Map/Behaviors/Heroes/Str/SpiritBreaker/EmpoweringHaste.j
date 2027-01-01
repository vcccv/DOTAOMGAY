scope EmpoweringHaste

    globals
        private constant integer EMPOWERING_HASTE_ABILITY_ID = 'A0ES'
        private constant integer EMPOWERING_HASTE_PASSIVE_ID = 'P310'
        private constant integer ACTIVE_BOOST_ABILITY_ID = 'A44K'
        private constant integer ACTIVE_BOOST_BUFF_ID = 'B44K'
        private constant integer PENALTY_ABILITY_ID = 'A44M'
        private constant integer PENALTY_BUFF_ID = 'B44M'

        private constant integer HY_KEY_CASTER = 0
    endglobals

    private function OnSpeedBonusPoll takes nothing returns nothing
        local integer i = 1
        local integer savedBonus
        local integer nextBonus
        local unit hero

        loop
            set hero = PlayerHeroes[i]
            if GetUnitAbilityLevel(hero, EMPOWERING_HASTE_PASSIVE_ID) > 0 and hero != null and UnitAlive(hero) and M2[i] == false then
                set savedBonus = LoadInteger(ObjectHashTable, GetHandleId(hero), EMPOWERING_HASTE_PASSIVE_ID)
                set nextBonus = R2I(.03 * GetUnitAbilityLevel(hero, EMPOWERING_HASTE_PASSIVE_ID) * GetHeroMoveSpeed(hero))
                if savedBonus != nextBonus then
                    if savedBonus > nextBonus then
                        call UnitSubStateBonus(hero, savedBonus - nextBonus, UNIT_BONUS_ATTACK_DAMAGE)
                        call SaveInteger(ObjectHashTable, GetHandleId(hero), EMPOWERING_HASTE_PASSIVE_ID, nextBonus)
                    else
                        call UnitAddStateBonus(hero, nextBonus - savedBonus, UNIT_BONUS_ATTACK_DAMAGE)
                        call SaveInteger(ObjectHashTable, GetHandleId(hero), EMPOWERING_HASTE_PASSIVE_ID, nextBonus)
                    endif
                endif
            endif
            set i = i + 1
            if i == 6 then
                set i = 7
            endif
        exitwhen i > 11
        endloop

        set hero = null
    endfunction

    function EmpoweringHasteOnHeroInit takes nothing returns nothing
        call TimerStart(CreateTimer(), .5, true, function OnSpeedBonusPoll)
    endfunction

    private function OnCooldownPenaltyEnd takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)

        call UnitRemoveAbility(caster, PENALTY_ABILITY_ID)
        call UnitRemoveAbility(caster, PENALTY_BUFF_ID)
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)

        set caster = null
        set t = null
    endfunction

    private function OnActiveBoostEnd takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)

        call UnitRemoveAbility(caster, ACTIVE_BOOST_ABILITY_ID)
        call UnitRemoveAbility(caster, ACTIVE_BOOST_BUFF_ID)
        if UnitAlive(caster) then
            call UnitAddPermanentAbilitySetLevel(caster, PENALTY_ABILITY_ID, GetUnitAbilityLevel(caster, EMPOWERING_HASTE_ABILITY_ID))
            call TimerStart(t, 6, false, function OnCooldownPenaltyEnd)
        else
            call FlushChildHashtable(HY, h)
            call DestroyTimer(t)
        endif

        set caster = null
        set t = null
    endfunction

    function EmpoweringHasteOnSpellEffect takes nothing returns nothing
        local timer t
        local integer h
        local unit caster = GetTriggerUnit()

        if not UnitAlive(caster) then
            set caster = null
            return
        endif
        set t = CreateTimer()
        set h = GetHandleId(t)
        call TimerStart(t, 6, false, function OnActiveBoostEnd)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call UnitAddPermanentAbilitySetLevel(caster, ACTIVE_BOOST_ABILITY_ID, GetUnitAbilityLevel(caster, EMPOWERING_HASTE_ABILITY_ID))

        set caster = null
        set t = null
    endfunction

endscope
