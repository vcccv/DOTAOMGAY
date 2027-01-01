scope Thirst

    globals
        private constant integer HY_KEY_HAS_BONUS = 0
        private constant integer HY_KEY_LAST_DAMAGE = 0
        private constant integer HY_KEY_LAST_MS = 1
        private constant integer HY_KEY_OWNER = 2
    endglobals

    private function CreateVisionDummy takes unit target, unit owner returns nothing
        local unit dummy
        local integer h = GetHandleId(target)
        if LoadBoolean(OtherHashTable, h, 24) == false then
            call SaveBoolean(OtherHashTable, h, 24, true)
            set dummy = CreateUnit(GetOwningPlayer(owner), 'hBST', GetUnitX(target), GetUnitY(target), 0)
            call SaveUnitHandle(OtherHashTable, h, 24, dummy)
            call SetUnitMoveSpeed(dummy, 522)
            call IssueTargetOrderById(dummy, 851986, target)
        else
            set dummy = LoadUnitHandle(OtherHashTable, h, 24)
            call SetUnitX(dummy, GetUnitX(target))
            call SetUnitY(dummy, GetUnitY(target))
            if IsUnitCloaked(target) then
                if GetUnitAbilityLevel(target, 'A1HX') > 0 then
                    call UnitRemoveAbility(dummy, 'A30X')
                elseif GetUnitAbilityLevel(dummy, 'A30X') == 0 then
                    call UnitAddAbility(dummy, 'A30X')
                endif
            else
                if GetUnitAbilityLevel(dummy, 'A30X') > 0 then
                    call UnitRemoveAbility(dummy, 'A30X')
                endif
            endif
        endif
        set dummy = null
    endfunction

    private function RemoveVisionDummy takes unit target, unit owner returns nothing
        local integer h = GetHandleId(target)
        if LoadBoolean(OtherHashTable, h, 24) then
            call SaveBoolean(OtherHashTable, h, 24, false)
            call SetUnitPosition(LoadUnitHandle(OtherHashTable, h, 24), 7536, -7632)
            call KillUnit(LoadUnitHandle(OtherHashTable, h, 24))
            call UnitRemoveAbility(target, 'B0EY')
        endif
    endfunction

    private function IsLowLifeHero takes unit owner, unit hero returns boolean
        local real lifePercent
        local real threshold = 30.
        if UnitAlive(owner) and UnitAlive(hero) then
            set lifePercent = GetUnitLifePercent(hero)
            // 25%~30% 时不显隐身目标
            return 25. > lifePercent or (lifePercent < threshold and not IsUnitCloaked(hero))
        endif
        return false
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer level = GetUnitAbilityLevel(owner, 'A0I8')
        local integer damageBonus = level * 10 - 5
        local integer moveSpeedBonus = 10 * level - 5
        local boolean hasBonus = LoadBoolean(HY, h, HY_KEY_HAS_BONUS)
        local integer lastDamageBonus = LoadInteger(HY, h, HY_KEY_LAST_DAMAGE)
        local integer lastMoveSpeedBonus = LoadInteger(HY, h, HY_KEY_LAST_MS)
        local integer count = 0
        local integer i = 1
        local unit enemyHero
        local boolean isSentinel = IsPlayerSentinel(GetOwningPlayer(owner))
        local boolean isBroken = IsUnitBroken(owner)

        loop
            if isSentinel then
                set enemyHero = PlayerHeroes[GetPlayerId(ScourgePlayers[i])]
            else
                set enemyHero = PlayerHeroes[GetPlayerId(SentinelPlayers[i])]
            endif
            if enemyHero != null then
                if not isBroken and IsLowLifeHero(owner, enemyHero) then
                    call CreateVisionDummy(enemyHero, owner)
                    set count = count + 1
                elseif LoadBoolean(OtherHashTable, GetHandleId(enemyHero), 24) then
                    call RemoveVisionDummy(enemyHero, owner)
                endif
            endif
            set i = i + 1
            exitwhen i > 5
        endloop

        if count == 0 then
            call UnitRemoveAbility(owner, 'A214')
            if hasBonus then
                call UnitSubStateBonus(owner, lastDamageBonus, UNIT_BONUS_ATTACK_DAMAGE)
                call UnitSubMoveSpeedBonusPercent(owner, lastMoveSpeedBonus)
                call SaveBoolean(HY, h, HY_KEY_HAS_BONUS, false)
            endif
            call SaveInteger(OtherHashTable, GetHandleId(owner), 'A214', 0)
        else
            set damageBonus = damageBonus * count
            set moveSpeedBonus = moveSpeedBonus * count
            if not hasBonus then
                call UnitAddStateBonus(owner, damageBonus, UNIT_BONUS_ATTACK_DAMAGE)
                call UnitAddMoveSpeedBonusPercent(owner, moveSpeedBonus)
                call SaveBoolean(HY, h, HY_KEY_HAS_BONUS, true)
                call SaveInteger(HY, h, HY_KEY_LAST_DAMAGE, damageBonus)
                call SaveInteger(HY, h, HY_KEY_LAST_MS, moveSpeedBonus)
            elseif lastDamageBonus != damageBonus then
                call UnitSubMoveSpeedBonusPercent(owner, lastMoveSpeedBonus)
                call UnitAddMoveSpeedBonusPercent(owner, moveSpeedBonus)
                call UnitSubStateBonus(owner, lastDamageBonus, UNIT_BONUS_ATTACK_DAMAGE)
                call UnitAddStateBonus(owner, damageBonus, UNIT_BONUS_ATTACK_DAMAGE)
                call SaveInteger(HY, h, HY_KEY_LAST_DAMAGE, damageBonus)
                call SaveInteger(HY, h, HY_KEY_LAST_MS, moveSpeedBonus)
            endif

            call SaveInteger(OtherHashTable, GetHandleId(owner), 'A214', count)
            call SaveInteger(OtherHashTable, GetHandleId(owner), 'A215', level)
            call UnitAddPermanentAbility(owner, 'A214')
        endif

        set i = 1
        loop
            if LoadBoolean(OtherHashTable, GetHandleId(PlayerHeroes[i]), 24) then
                call SetUnitX(LoadUnitHandle(OtherHashTable, GetHandleId(PlayerHeroes[i]), 24), GetUnitX(PlayerHeroes[i]))
                call SetUnitY(LoadUnitHandle(OtherHashTable, GetHandleId(PlayerHeroes[i]), 24), GetUnitY(PlayerHeroes[i]))
                // 让视野马甲跟随英雄
                call IssueTargetOrderById(LoadUnitHandle(OtherHashTable, GetHandleId(PlayerHeroes[i]), 24), 851986, PlayerHeroes[i])
            endif
            set i = i + 1
            if i == 6 then
                set i = 7
            endif
            exitwhen i > 11
        endloop

        set trig = null
        set owner = null
        set enemyHero = null
        return false
    endfunction

    function StrygwyrThirstOnGet takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = GetTriggerUnit()
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        set trig = null
        set owner = null
    endfunction

endscope
