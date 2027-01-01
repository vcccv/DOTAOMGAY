scope WarDrumsPower

    globals
        private constant integer HY_KEY_MAX_TICKS = -1
        private constant integer HY_KEY_OWNER = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_IS_SCOURGE = 0
        private constant integer HY_KEY_TICKS = 1

        private constant integer HT_KEY_BONUS_DAMAGE = 'A32G'
        private constant integer HT_KEY_BONUS_AS = 'A32G' + 1
        private constant key HT_KEY_AURA_ACTIVE
        private constant key HT_KEY_AURA_BONUS
    endglobals

    private function OnPassiveTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer itemCount = 0
        local integer level = GetUnitAbilityLevel(owner, 'A32G')
        local integer dmgPerItem = 5 + 5 * level
        local integer asPerItem = 4 + 2 * level
        local integer prevDmg = LoadInteger(ObjectHashTable, GetHandleId(owner), HT_KEY_BONUS_DAMAGE)
        local integer prevAs = LoadInteger(ObjectHashTable, GetHandleId(owner), HT_KEY_BONUS_AS)
        local integer i = 0
        local integer itemId = 0
        local integer nextDmg = 0
        local integer nextAs = 0
        if level == 0 then
            if prevDmg > 0 then
                call UnitSubStateBonus(owner, prevDmg, UNIT_BONUS_ATTACK_DAMAGE)
                call UnitSubStateBonus(owner, prevAs, UNIT_BONUS_ATTACK_SPEED)
            endif
            call RemoveSavedInteger(ObjectHashTable, GetHandleId(owner), HT_KEY_BONUS_DAMAGE)
            call RemoveSavedInteger(ObjectHashTable, GetHandleId(owner), HT_KEY_BONUS_AS)
            call PauseTimer(t)
            call DestroyTimer(t)
            call FlushChildHashtable(HY, h)
        else
            loop
                set itemId = GetItemTypeId(UnitItemInSlot(owner, i))
                if itemId > 0 then
                    if GetItemGoldCostById(itemId) > 2000 then
                        set itemCount = itemCount + 1
                    endif
                endif
                set i = i + 1
            exitwhen i > 5
            endloop
            set nextDmg = itemCount * dmgPerItem
            set nextAs = itemCount * asPerItem
            if nextDmg != prevDmg or nextAs != prevAs then
                call UnitSubStateBonus(owner, prevDmg, UNIT_BONUS_ATTACK_DAMAGE)
                call UnitSubStateBonus(owner, prevAs, UNIT_BONUS_ATTACK_SPEED)
                call UnitAddStateBonus(owner, nextDmg, UNIT_BONUS_ATTACK_DAMAGE)
                call UnitAddStateBonus(owner, nextAs, UNIT_BONUS_ATTACK_SPEED)
                call SaveInteger(ObjectHashTable, GetHandleId(owner), HT_KEY_BONUS_DAMAGE, nextDmg)
                call SaveInteger(ObjectHashTable, GetHandleId(owner), HT_KEY_BONUS_AS, nextAs)
            endif
        endif
        set t = null
        set owner = null
    endfunction

    function WarDrumsPowerOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local timer t = CreateTimer()
        call TimerStart(t, 1, true, function OnPassiveTick)
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, owner)
        call SaveInteger(HY, GetHandleId(t), HY_KEY_LEVEL, GetUnitAbilityLevel(owner, GetSpellAbilityId()) + 1)
        set t = null
        set owner = null
    endfunction

    private function SetStrengthBonus takes unit target, integer strBonus returns nothing
        local integer array bits
        local integer rem = strBonus
        local integer quot = 1
        local integer i = 0
        local integer maxBit = 5
        local integer array abilIds
        set abilIds[0] = 'A32N'
        set abilIds[1] = 'A32O'
        set abilIds[2] = 'A32P'
        set abilIds[3] = 'A32Q'
        set abilIds[4] = 'A32R'
        set abilIds[5] = 'A32S'
        if strBonus < 1 then
            call UnitRemoveAbility(target, abilIds[0])
            call UnitRemoveAbility(target, abilIds[1])
            call UnitRemoveAbility(target, abilIds[2])
            call UnitRemoveAbility(target, abilIds[3])
            call UnitRemoveAbility(target, abilIds[4])
            call UnitRemoveAbility(target, abilIds[5])
            return
        endif
        loop
            set quot = rem / 2
            set bits[i] = rem - quot * 2
            set rem = quot
            set i = i + 1
        exitwhen quot == 0
        endloop
        set i = 0
        loop
        exitwhen i > maxBit
            if bits[i] == 1 then
                call UnitAddPermanentAbility(target, abilIds[i])
            else
                call UnitRemoveAbility(target, abilIds[i])
            endif
            set i = i + 1
        endloop
    endfunction

    private function SetAllStatsBonus takes unit target, integer strBonus, integer agiIntBonus returns nothing
        local integer array bits
        local integer rem = agiIntBonus
        local integer quot = 1
        local integer i = 0
        local integer maxBit
        local integer array abilIds
        set abilIds[0] = 'A32H'
        set abilIds[1] = 'A32I'
        set abilIds[2] = 'A32J'
        set abilIds[3] = 'A32K'
        set abilIds[4] = 'A32L'
        set abilIds[5] = 'A32M'
        if agiIntBonus < 1 then
            call UnitRemoveAbility(target, abilIds[0])
            call UnitRemoveAbility(target, abilIds[1])
            call UnitRemoveAbility(target, abilIds[2])
            call UnitRemoveAbility(target, abilIds[3])
            call UnitRemoveAbility(target, abilIds[4])
            call UnitRemoveAbility(target, abilIds[5])
            call SetStrengthBonus(target, 0)
            return
        endif
        loop
            set quot = rem / 2
            set bits[i] = rem - quot * 2
            set rem = quot
            set i = i + 1
        exitwhen quot == 0
        endloop
        set maxBit = 5
        set i = 0
        loop
        exitwhen i > maxBit
            if bits[i] == 1 then
                call UnitAddPermanentAbility(target, abilIds[i])
            else
                call UnitRemoveAbility(target, abilIds[i])
            endif
            set i = i + 1
        endloop
        call SetStrengthBonus(target, strBonus)
    endfunction

    private function OnActiveTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local integer hu = 0
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer i = 1
        local unit ally = null
        local boolean isScourge = LoadBoolean(HY, h, HY_KEY_IS_SCOURGE)
        local integer pid = 0
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS) + 1
        local integer allyCount = 0
        local integer prevBonus = 0
        local integer nextBonus = 0
        local integer maxTicks = LoadInteger(HY, h, HY_KEY_MAX_TICKS)
        local unit array allies
        loop
            if isScourge then
                set pid = GetPlayerId(ScourgePlayers[i])
            else
                set pid = GetPlayerId(SentinelPlayers[i])
            endif
            set ally = PlayerHeroes[pid]
            if ally != null then
                set hu = GetHandleId(ally)
                if GetDistanceBetween(GetUnitX(caster), GetUnitY(caster), GetUnitX(ally), GetUnitY(ally)) < 925 or LoadBoolean(ObjectHashTable, hu, HT_KEY_AURA_ACTIVE) then
                    call SaveBoolean(ObjectHashTable, hu, HT_KEY_AURA_ACTIVE, true)
                    set allyCount = allyCount + 1
                    set allies[allyCount] = ally
                elseif GetDistanceBetween(GetUnitX(caster), GetUnitY(caster), GetUnitX(ally), GetUnitY(ally)) > 925 then
                    call SetAllStatsBonus(ally, 0, 0)
                    call SaveInteger(ObjectHashTable, hu, HT_KEY_AURA_BONUS, 0)
                    call SaveBoolean(ObjectHashTable, hu, HT_KEY_AURA_ACTIVE, false)
                endif
            endif
            set i = i + 1
        exitwhen i > 5
        endloop
        set nextBonus = (6 + 2 * LoadInteger(HY, h, HY_KEY_LEVEL)) * allyCount
        set i = 1
        loop
            set ally = allies[i]
            set hu = GetHandleId(ally)
            if ticks < maxTicks and GetDistanceBetween(GetUnitX(caster), GetUnitY(caster), GetUnitX(ally), GetUnitY(ally)) < 925 and LoadBoolean(ObjectHashTable, hu, HT_KEY_AURA_ACTIVE) then
                set prevBonus = LoadInteger(ObjectHashTable, hu, HT_KEY_AURA_BONUS)
                if prevBonus != nextBonus then
                    call SetAllStatsBonus(ally, 0, 0)
                    if ally != caster then
                        call SetAllStatsBonus(ally, R2I(nextBonus / 2), nextBonus)
                    else
                        call SetAllStatsBonus(ally, nextBonus, nextBonus)
                    endif
                    call SaveInteger(ObjectHashTable, hu, HT_KEY_AURA_BONUS, nextBonus)
                endif
            else
                call SetAllStatsBonus(ally, 0, 0)
                call SaveInteger(ObjectHashTable, hu, HT_KEY_AURA_BONUS, 0)
                call SaveBoolean(ObjectHashTable, hu, HT_KEY_AURA_ACTIVE, false)
            endif
            set i = i + 1
        exitwhen i > allyCount
        endloop
        call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
        if ticks == maxTicks then
            call FlushChildHashtable(HY, h)
            call PauseTimer(t)
            call DestroyTimer(t)
        endif
        set caster = null
        set t = null
        set ally = null
        set allies[1] = null
        set allies[2] = null
        set allies[3] = null
        set allies[4] = null
        set allies[5] = null
    endfunction

    function WarDrumsPowerOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local timer t = CreateTimer()
        call TimerStart(t, .25, true, function OnActiveTick)
        call SaveInteger(HY, GetHandleId(t), HY_KEY_MAX_TICKS, R2I(8 / .25) + 1)
        call SaveUnitHandle(HY, GetHandleId(t), HY_KEY_OWNER, caster)
        call SaveInteger(HY, GetHandleId(t), HY_KEY_LEVEL, level)
        call SaveBoolean(HY, GetHandleId(t), HY_KEY_IS_SCOURGE, IsPlayerScourge(GetOwningPlayer(caster)))
        set t = null
        set caster = null
    endfunction

endscope
