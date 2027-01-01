scope EarthSpiritHero

    globals
        constant integer HERO_INDEX_EARTH_SPIRIT = 111

        constant key STONE_REMAN_KEY
        constant integer EARTH_SPIRIT_STONE_REMNANT = 'A2TH'
        constant integer EARTH_SPIRIT_STONE_UNIT_ID = 'o01X'
        constant integer EARTH_SPIRIT_ROLLING_STONE_ID = 'o020'

        // 跨技能共享的 HY 键（残岩数组、磁化标记、推拉位移冲突标记）
        constant integer EARTH_SPIRIT_HY_STONE_COUNT = 279
        constant integer EARTH_SPIRIT_HY_MAGNETIZE_FLAG = 809
        constant integer EARTH_SPIRIT_HY_STONE_BASE = 1400
        constant integer EARTH_SPIRIT_HY_SMASH_MOVING = 4335
        constant integer EARTH_SPIRIT_HY_GRIP_MOVING = 4336
        constant integer EARTH_SPIRIT_HY_MAGNETIZE_CONSUMED = 4340
    endglobals

    // 供巨石猛击、翻滚巨石、地磁之握共用的己方残岩过滤器（调用前须设置 TempUnit）
    function EarthSpiritIsOwnedStoneFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = GetUnitTypeId(candidate) == EARTH_SPIRIT_STONE_UNIT_ID and GetOwningPlayer(candidate) == GetOwningPlayer(TempUnit)

        set candidate = null
        return ok
    endfunction

    // -------------------------------------------------------------------------
    // 残岩死亡时压缩英雄身上的残岩记录队列（上限 6 块）
    // -------------------------------------------------------------------------
    private function CompactStoneList takes unit deadStone returns nothing
        local unit owner = PlayerHeroes[GetPlayerId(GetOwningPlayer(deadStone))]
        local integer uh = GetHandleId(owner)
        local integer stoneCount = LoadInteger(HY, uh, EARTH_SPIRIT_HY_STONE_COUNT)
        local integer i = 1
        local integer k = 1
        local unit stone

        loop
            exitwhen i > stoneCount
            set stone = LoadUnitHandle(HY, uh, EARTH_SPIRIT_HY_STONE_BASE + i)
            if not IsUnitDeath(stone) then
                call SaveUnitHandle(HY, uh, EARTH_SPIRIT_HY_STONE_BASE + k, stone)
                set k = k + 1
            endif
            set i = i + 1
        endloop

        set stoneCount = stoneCount - 1
        call SaveInteger(HY, uh, EARTH_SPIRIT_HY_STONE_COUNT, stoneCount)

        set stone = null
        set owner = null
    endfunction

    private function OnAnyStoneDeath takes nothing returns boolean
        if GetUnitTypeId(GetTriggerUnit()) == EARTH_SPIRIT_STONE_UNIT_ID then
            call CompactStoneList(GetTriggerUnit())
        endif
        return false
    endfunction

    function EarthSpiritStoneDeathOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()

        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_DEATH)
        call TriggerAddCondition(trig, Condition(function OnAnyStoneDeath))

        set trig = null
    endfunction

    // -------------------------------------------------------------------------
    // 死亡竞赛（DM）模式下英雄阵亡时清理其所有残岩
    // -------------------------------------------------------------------------
    private function KillOwnedStoneFilter takes nothing returns boolean
        if GetUnitTypeId(GetFilterUnit()) == EARTH_SPIRIT_STONE_UNIT_ID then
            call KillUnit(GetFilterUnit())
        endif
        return false
    endfunction

    private function CleanupStonesOnHeroDeath takes unit victim returns nothing
        local group g
        local player ownerPlayer

        if not Mode__DeathMatch or not IsUnitType(victim, UNIT_TYPE_HERO) or LoadBoolean(HY, GetHandleId(victim), TempestHash) then
            return
        endif

        if Mode__DeathMatch and GetUnitAbilityLevel(victim, EARTH_SPIRIT_STONE_REMNANT) > 0 then
            set g = AllocationGroup(188)
            set ownerPlayer = GetOwningPlayer(victim)
            call GroupEnumUnitsOfPlayer(g, ownerPlayer, Condition(function KillOwnedStoneFilter))
            call DeallocateGroup(g)
            set g = null
            set ownerPlayer = null
        endif
    endfunction

    function EarthSpiritOnUnitDeath takes nothing returns nothing
        call CleanupStonesOnHeroDeath(UEDyingUnit)
    endfunction

    function EarthSpiritOnDeathCleanupInit takes nothing returns nothing
        call RegisterUnitDeathMethod("EarthSpiritOnUnitDeath")
    endfunction

endscope
