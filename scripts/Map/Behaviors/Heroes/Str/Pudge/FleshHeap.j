scope FleshHeap

    //***************************************************************************
    //*
    //*  腐肉堆积
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_FLESH_HEAP = GetHeroSKillIndexBySlot(HERO_INDEX_PUDGE, 3)

        private constant integer HY_KEY_OWNER = 2
    endglobals

    function FleshHeapOnHeroDeath takes nothing returns nothing
        local unit victim = TempUnit
        local unit killer = MissileHitTargetUnit
        local integer i = 1
        local integer maxIdx = 5
        local integer pid

        if IsPlayerSentinel(GetOwningPlayer(victim)) then
            loop
                set pid = GetPlayerId(ScourgePlayers[i])
                if IsUnitDeath(PlayerHeroes[pid]) == false and (GetPlayerId(GetOwningPlayer(killer)) == pid or GetUnitDistanceEx(victim, PlayerHeroes[pid]) < 725) then
                    set SI[pid] = SI[pid] + 1
                endif
                set i = i + 1
                exitwhen i > maxIdx
            endloop
        elseif IsPlayerScourge(GetOwningPlayer(victim)) then
            loop
                set pid = GetPlayerId(SentinelPlayers[i])
                if IsUnitDeath(PlayerHeroes[pid]) == false and (GetPlayerId(GetOwningPlayer(killer)) == pid or GetUnitDistanceEx(victim, PlayerHeroes[pid]) < 725) then
                    set SI[pid] = SI[pid] + 1
                endif
                set i = i + 1
                exitwhen i > maxIdx
            endloop
        endif

        set killer = null
        set victim = null
    endfunction

    private function OnSyncTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local unit owner = LoadUnitHandle(HY, GetHandleId(trig), HY_KEY_OWNER)
        local integer ownerH = GetHandleId(owner)
        local integer oldBonus = LoadInteger(ObjectHashTable, ownerH, 'A06D')
        local integer level = GetUnitAbilityLevel(owner, 'A06D')
        local integer newBonus = R2I(I2R(SI[GetPlayerId(GetOwningPlayer(owner))]) * (.5 * level))

        if owner == null then
            call FlushChildHashtable(HY, GetHandleId(trig))
            call DestroyTrigger(trig)
        endif
        if newBonus > oldBonus then
            call ModifyHeroStat(0, owner, 0, newBonus - oldBonus)
            call SetAbilitydataD(owner, 'QP13', newBonus)
            call SaveInteger(ObjectHashTable, ownerH, 'A06D', newBonus)
            call CommonTextTag("+" + I2S(newBonus - oldBonus) + " " + GetObjectName('n0MJ'), 3, owner, .023, 0, 255, 0, 230)
            if GetHeroMainAttributesType(owner) != HERO_ATTRIBUTE_STR then
                call SaveInteger(HY, ownerH, 'axxx', newBonus)
                call UnitUpdateCommonAttackDamageBonus(owner)
            endif
        endif

        set trig = null
        set owner = null
        return false
    endfunction

    function FleshHeapOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call TriggerRegisterTimerEvent(trig, .5, true)
        call TriggerAddCondition(trig, Condition(function OnSyncTick))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)

        set owner = null
        set trig = null
    endfunction

endscope
