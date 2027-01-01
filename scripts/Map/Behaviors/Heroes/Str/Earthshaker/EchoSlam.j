scope EchoSlam

    //***************************************************************************
    //*
    //*  回音击
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ECHO_SLAM = GetHeroSKillIndexBySlot(HERO_INDEX_EARTHSHAKER, 4)

        private constant integer ECHO_SLAM_ABILITY_ID         = 'A0DH'
        private constant integer ECHO_SLAM_SCEPTER_ABILITY_ID = 'A1OB'
        private constant integer ECHO_SLAM_INITIAL_DUMMY_ID   = 'A3L6'
        private constant integer ECHO_SLAM_WAVE_DUMMY_ID      = 'A0DM'

        private constant integer HY_KEY_VISION_GROUP  = 0
        private constant integer HY_KEY_VISION_CASTER = 1

        private unit array echoDummy
        private unit       visionCaster
    endglobals

    private function OnEnumEmitWave takes nothing returns nothing
        local unit    target = GetEnumUnit()
        local integer pid    = GetPlayerId(GetOwningPlayer(GetTriggerUnit()))

        call SetUnitX(echoDummy[pid], GetUnitX(target))
        call SetUnitY(echoDummy[pid], GetUnitY(target))
        call IssueImmediateOrderById(echoDummy[pid], 852526)

        set target = null
    endfunction

    private function OnEnumEmitHeroWave takes nothing returns nothing
        local unit    target = GetEnumUnit()
        local integer pid    = GetPlayerId(GetOwningPlayer(GetTriggerUnit()))

        if IsUnitType(target, UNIT_TYPE_HERO) or IsUnitIllusion(target) then
            call SetUnitX(echoDummy[pid], GetUnitX(target))
            call SetUnitY(echoDummy[pid], GetUnitY(target))
            call IssueImmediateOrderById(echoDummy[pid], 852526)
        endif

        set target = null
    endfunction

    private function IsValidEchoTarget takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok     = not IsUnitWard(candidate) and not IsUnitType(candidate, UNIT_TYPE_STRUCTURE) and IsUnitEnemy(candidate, GetOwningPlayer(GetTriggerUnit())) and not IsUnitDeath(candidate)

        set candidate = null
        return ok
    endfunction

    private function OnEnumUnshareVision takes nothing returns nothing
        call UnitShareVision(GetEnumUnit(), GetOwningPlayer(visionCaster), false)
    endfunction

    private function OnEnumShareVision takes nothing returns nothing
        call UnitShareVision(GetEnumUnit(), GetOwningPlayer(visionCaster), true)
    endfunction

    private function OnUnshareVisionExpired takes nothing returns nothing
        local timer   expired = GetExpiredTimer()
        local integer h       = GetHandleId(expired)
        local group   g       = LoadGroupHandle(HY, h, HY_KEY_VISION_GROUP)

        set visionCaster = LoadUnitHandle(HY, h, HY_KEY_VISION_CASTER)
        call ForGroup(g, function OnEnumUnshareVision)
        call DeallocateGroup(g)
        call DestroyTimerAndFlushHT_HY(expired)

        set g       = null
        set expired = null
    endfunction

    // 临时共享视野 0 秒，确保回音马甲能命中战争迷雾中的敌方单位
    private function ScheduleUnshareVision takes group sourceGroup, unit caster returns nothing
        local group copyGroup = AllocationGroup(193)
        local timer tm        = CreateTimer()
        local integer h       = GetHandleId(tm)

        call TimerStart(tm, 0, false, function OnUnshareVisionExpired)
        call GroupAddGroup(sourceGroup, copyGroup)
        call SaveGroupHandle(HY, h, HY_KEY_VISION_GROUP, copyGroup)
        call SaveUnitHandle(HY, h, HY_KEY_VISION_CASTER, caster)

        set copyGroup = null
        set tm        = null
    endfunction

    function EchoSlamOnSpellEffect takes nothing returns nothing
        local unit    caster = GetTriggerUnit()
        local real    x      = GetUnitX(caster)
        local real    y      = GetUnitY(caster)
        local group   g      = AllocationGroup(194)
        local integer pid    = GetPlayerId(GetOwningPlayer(caster))
        local integer level  = GetUnitAbilityLevel(caster, ECHO_SLAM_ABILITY_ID)

        call AftershockOnTriggerByUnit(caster, 4)

        if level == 0 then
            set level = GetUnitAbilityLevel(caster, ECHO_SLAM_SCEPTER_ABILITY_ID)
        endif

        set echoDummy[pid] = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)
        call UnitAddAbility(echoDummy[pid], ECHO_SLAM_INITIAL_DUMMY_ID)
        call SetUnitAbilityLevel(echoDummy[pid], ECHO_SLAM_INITIAL_DUMMY_ID, level)
        call IssueImmediateOrderById(echoDummy[pid], 852526)
        call UnitRemoveAbility(echoDummy[pid], ECHO_SLAM_INITIAL_DUMMY_ID)
        call SetUnitScale(echoDummy[pid], .25, .25, .25)
        call UnitAddPermanentAbility(echoDummy[pid], ECHO_SLAM_WAVE_DUMMY_ID)
        call SetUnitAbilityLevel(echoDummy[pid], ECHO_SLAM_WAVE_DUMMY_ID, level)

        set visionCaster = caster
        call GroupEnumUnitsInRange(g, x, y, 1200, Condition(function IsValidEchoTarget))
        call ForGroup(g, function OnEnumShareVision)
        call ScheduleUnshareVision(g, caster)

        call GroupEnumUnitsInArea(g, x, y, 575, Condition(function IsValidEchoTarget))
        call ForGroup(g, function OnEnumEmitWave)
        if GetUnitAbilityLevel(caster, ECHO_SLAM_SCEPTER_ABILITY_ID) > 0 then
            call ForGroup(g, function OnEnumEmitHeroWave)
        endif

        call DeallocateGroup(g)

        set caster = null
        set g      = null
    endfunction

endscope
