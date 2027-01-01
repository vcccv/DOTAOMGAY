scope Carnage

    // 屠戮 A0LE
    globals
        private unit deadUnit
    endglobals

    private function Heal takes unit whichUnit, unit targetUnit, real J0R returns nothing
        call SetWidgetLife(whichUnit, GetWidgetLife(whichUnit) + GetUnitState(targetUnit, UNIT_STATE_MAX_LIFE)* J0R)
        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\HeroBloodElfBlood.mdl", whichUnit, "overhead"))
    endfunction

    private function HealNearby takes nothing returns boolean
        if IsUnitDeath(GetFilterUnit()) == false and GetUnitAbilityLevel(GetFilterUnit(),'A0LE')> 0 and IsUnitEnemy(deadUnit, GetOwningPlayer(GetFilterUnit())) then
            call Heal(GetFilterUnit(), deadUnit, GetUnitAbilityLevel(GetFilterUnit(),'A0LE')* .1 * .5)
        endif
        return false
    endfunction

    private function ShareHeal takes unit whichUnit, unit targetUnit, integer level returns nothing
        local group g = AllocationGroup(311)
        local unit previous = deadUnit
        set deadUnit = targetUnit
        call GroupEnumUnitsInArea(g, GetUnitX(targetUnit), GetUnitY(targetUnit), 325, Condition(function HealNearby))
        call DeallocateGroup(g)
        set deadUnit = previous
        set previous = null
        set g = null
    endfunction

    private function OnBonusExpired takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit u = LoadUnitHandle(HY, h, 0)
        local integer level = LoadInteger(HY, h, 0)
        local boolean GSI = LoadBoolean(HY, h, 0)
        local integer GTI = level * 10
        local integer GUI = level * 5
        if GSI then
            set GTI = GTI * 2
            set GUI = GUI * 2
        endif
        call UnitSubStateBonus(u, GTI, UNIT_BONUS_ATTACK_SPEED)
        call UnitSubStateBonus(u, GUI, UNIT_BONUS_ATTACK_DAMAGE)
        call UnitRemoveAbility(u,'A33M')
        call UnitRemoveAbility(u,'B0GY')
        call SaveBoolean(ObjectHashTable, GetHandleId(u),'A0LE', false)
        call RemoveSavedHandle(ObjectHashTable, GetHandleId(u),'A0LE')
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)
        set u = null
        set t = null
    endfunction

    private function UpdateBonus takes unit u, integer level, boolean GSI returns nothing
        local integer GYI
        local timer t
        local real r
        local integer h = GetHandleId(u)
        local boolean b = LoadBoolean(ObjectHashTable, h,'A0LE')
        local integer GZI
        local integer G_I
        local real WLV = 5
        local integer G0I = 1
        if GSI then
            set WLV = 20
            set G0I = 2
        endif
        if b then
            set t = LoadTimerHandle(ObjectHashTable, h,'A0LE')
            set GYI = LoadInteger(HY, GetHandleId(t), 0)
            set GZI = GYI * 10
            set G_I = GYI * 5
            if LoadBoolean(HY, GetHandleId(t), 0) then
                set GZI = GZI * 2
                set G_I = G_I * 2
            endif
            if TimerGetRemaining(t)< WLV or GZI < level * 10* G0I then
                call TimerStart(t, WLV, false, function OnBonusExpired)
                if GZI < level * 10* G0I then
                    call UnitAddStateBonus(u, level * 10* G0I -GZI, UNIT_BONUS_ATTACK_SPEED)
                    call UnitAddStateBonus(u, level * 5 * G0I -G_I, UNIT_BONUS_ATTACK_DAMAGE)
                    call SaveInteger(HY, GetHandleId(t), 0, level)
                    call SaveBoolean(HY, GetHandleId(t), 0, GSI)
                endif
            endif
        else
            call SaveBoolean(ObjectHashTable, h,'A0LE', true)
            set t = CreateTimer()
            call TimerStart(t, WLV, false, function OnBonusExpired)
            call SaveBoolean(HY, GetHandleId(t), 0, GSI)
            call SaveInteger(HY, GetHandleId(t), 0, level)
            call SaveUnitHandle(HY, GetHandleId(t), 0, u)
            call SaveTimerHandle(ObjectHashTable, h,'A0LE', t)
            call UnitAddStateBonus(u, level * 10* G0I, UNIT_BONUS_ATTACK_SPEED)
            call UnitAddStateBonus(u, level * 5 * G0I, UNIT_BONUS_ATTACK_DAMAGE)
            call UnitAddPermanentAbility(u,'A33M')
        endif
        set t = null
    endfunction

    private function ProcessDeath takes unit whichUnit, unit targetUnit returns nothing
        local integer level
        local real ratio = 1.
        if GetUnitTypeId(whichUnit)=='e00E' or IsUnitType(whichUnit, UNIT_TYPE_HERO) == false then
            set whichUnit = PlayerHeroes[GetPlayerId(GetOwningPlayer(whichUnit))]
        endif
        set level = GetUnitAbilityLevel(whichUnit,'A0LE')
        if IsUnitIllusion(targetUnit) == false and IsUnitType(targetUnit, UNIT_TYPE_STRUCTURE) == false and targetUnit != Roshan then
            if IsUnitType(whichUnit, UNIT_TYPE_MELEE_ATTACKER) == false then
                set ratio = .5
            endif
            if IsUnitType(targetUnit, UNIT_TYPE_HERO) == false then
                if level > 0 then
                    call UpdateBonus(whichUnit, level, false)
                    call Heal(whichUnit, targetUnit,(level * .05 + .05)* ratio)
                endif
            else
                if level > 0 then
                    call UpdateBonus(whichUnit, level, true)
                    call Heal(whichUnit, targetUnit, level * .1 * ratio)
                else
                    call ShareHeal(whichUnit, targetUnit, level)
                endif
            endif
        endif
    endfunction

    function CarnageOnDeath takes nothing returns nothing
        call ProcessDeath(UEKillingUnit, UEDyingUnit)
    endfunction

    function CarnageOnInit takes nothing returns nothing
        call RegisterUnitDeathMethod("CarnageOnDeath")
    endfunction

endscope
