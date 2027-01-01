scope SpinWeb

    globals
        private key SPIN_WEB_TICK
    endglobals

    function SpinWebOnSpellEffect takes nothing returns nothing
        local player casterPlayer
        local unit caster
        local unit webUnit
        local integer level
        local integer maxCount
        local integer count
        local group enumGroup
        local unit first

        set caster = GetTriggerUnit()
        set casterPlayer = GetOwningPlayer(caster)
        set level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        set maxCount = level * 2
        set count = GetPlayerTechCount(casterPlayer, 'o003', false)

        if count > maxCount then
            set enumGroup = AllocationGroup(1777)
            call GroupEnumUnitsOfPlayer(enumGroup, casterPlayer, null)
            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call GroupRemoveUnit(enumGroup, first)

                if GetUnitTypeId(first) == 'o003' and UnitAlive(first) then
                    call KillUnit(first)
                    set first = null
                    exitwhen true
                endif
            endloop
            call DeallocateGroup(enumGroup)
            set enumGroup = null
        endif

        set webUnit = CreateUnit(casterPlayer, 'o003', GetSpellTargetX(), GetSpellTargetY(), 0)
        call SetUnitAnimation(webUnit, "birth")
        call QueueUnitAnimation(webUnit, "stand")
        call SetUnitVertexColorBJ(webUnit, 100, 100, 100, 85)
        call SetUnitAbilityLevel(webUnit, 'A0BF', level)
        call UnitAddAbility(webUnit, 'Aloc')
        call UnitIncInvulnerableCount(webUnit)

        if User.Local != casterPlayer then
            call UnitIncCantSelectCount(webUnit)
        endif
        set webUnit = null
        set caster = null
        set casterPlayer = null
    endfunction

    private function OnUpdate takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local unit webUnit = SimpleTickTable[tick].unit['u']
        local group enumGroup
        local unit first
        local player ownerPlayer = GetOwningPlayer(webUnit)
        local real x = GetUnitX(webUnit)
        local real y = GetUnitY(webUnit)
        local real area = 900.
        local integer level = GetUnitAbilityLevel(webUnit, 'A0BF')

        if not UnitAlive(webUnit) then
            call tick.Destroy()
            set webUnit = null
            set ownerPlayer = null
            return
        endif

        set enumGroup = AllocationGroup(1977)
        call GroupEnumUnitsInRange(enumGroup, x, y, area + MAX_UNIT_COLLISION, null)
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call GroupRemoveUnit(enumGroup, first)

            if IsUnitInRangeXY(first, x, y, area) and UnitAlive(first) and not IsUnitWard(first) and not IsUnitCourier(first) and not IsUnitStructure(first) and IsUnitOwnedByPlayer(first, ownerPlayer) then
                if MHBuff_GetLevel(first, 'B01G') == 0 then
                    call UnitAddAreaBuff(webUnit, first, 'B01G', level, 0.3 + 0.15, true)
                else
                    call MHBuff_SetRemain(first, 'B01G', 0.3 + 0.15)
                endif
            endif
        endloop

        call DeallocateGroup(enumGroup)
        set enumGroup = null
        set webUnit = null
        set ownerPlayer = null
    endfunction

    private function OnDebuffExpired takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local unit owner = SimpleTickTable[tick].unit['u']

        call UnitIncNoPathingCount(owner)
        call Table[GetHandleId(owner)].remove(SPIN_WEB_TICK)
        call tick.Destroy()

        set owner = null
    endfunction

    private function OnDamaged takes nothing returns nothing
        local SimpleTick tick
        if DEDamage > 0 and MHBuff_GetLevel(DETarget, 'B01G') > 0 then
            set tick = Table[GetHandleId(DETarget)][SPIN_WEB_TICK]
            if tick == 0 then
                set tick = SimpleTick.CreateEx()
                set SimpleTickTable[tick].unit['u'] = DETarget
                set Table[GetHandleId(DETarget)][SPIN_WEB_TICK] = tick
                call UnitDecNoPathingCount(DETarget)
                call UnitModifyPosition(DETarget)
                call KillTreeByCircle(GetUnitX(DETarget), GetUnitY(DETarget), 150.)
            endif
            call tick.Start(6., false, function OnDebuffExpired)
        endif
    endfunction

    function BroodmotherSpinWebBuffOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        local SimpleTick tick

        call UnitRemoveAbility(owner, 'A40E')
        call UnitAddPermanentAbility(owner, 'A021')

        if (GetUnitLastDamagedTime(owner) + 6.) < GameTimer.GetElapsed() then
            call UnitIncNoPathingCount(owner)
        else
            set tick = SimpleTick.CreateEx()
            set SimpleTickTable[tick].unit['u'] = owner
            set Table[GetHandleId(owner)][SPIN_WEB_TICK] = tick
            call tick.Start((GetUnitLastDamagedTime(owner) + 6.) - GameTimer.GetElapsed(), false, function OnDebuffExpired)
        endif

        set owner = null
    endfunction

    function BroodmotherSpinWebBuffOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        local SimpleTick tick

        call UnitRemoveAbility(owner, 'A021')
        call UnitRemoveAbility(owner, 'B01C')

        set tick = Table[GetHandleId(owner)][SPIN_WEB_TICK]
        if tick == 0 then
            call UnitDecNoPathingCount(owner)
            call UnitModifyPosition(owner)
            call KillTreeByCircle(GetUnitX(owner), GetUnitY(owner), 150.)
        else
            call Table[GetHandleId(owner)].remove(SPIN_WEB_TICK)
            call tick.Destroy()
        endif

        set owner = null
    endfunction

    private function RegisterWebUnit takes nothing returns nothing
        local SimpleTick tick = SimpleTick.CreateEx()
        call tick.Start(0.3, true, function OnUpdate)
        set SimpleTickTable[tick].unit['u'] = GetTriggerUnit()
    endfunction

    private function OnWebEnter takes nothing returns boolean
        if GetUnitTypeId(GetTriggerUnit()) == 'o003' then
            call RegisterWebUnit()
        endif
        return false
    endfunction

    function SpinWebOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call YDWETriggerRegisterEnterRectSimpleNull(trig, GetWorldBounds())
        call TriggerAddCondition(trig, Condition(function OnWebEnter))

        call RegisterAbilityAddMethod('B01G', "BroodmotherSpinWebBuffOnAdd")
        call RegisterAbilityRemoveMethod('B01G', "BroodmotherSpinWebBuffOnRemove")

        call AnyUnitEvent.CreateEventByCode(ANY_UNIT_EVENT_DAMAGED, function OnDamaged)
        set trig = null
    endfunction

    private function KillWebFilter takes nothing returns boolean
        if GetUnitTypeId(GetFilterUnit()) == 'o003' then
            call KillUnit(GetFilterUnit())
            return true
        endif
        return false
    endfunction

    // 死亡竞赛失去技能或 repick 时清理全场蜘蛛网
    function SpinWebOnCleanupAll takes nothing returns nothing
        local group enumGroup = AllocationGroup(15)
        call GroupEnumUnitsInRect(enumGroup, bj_mapInitialPlayableArea, Condition(function KillWebFilter))
        call DeallocateGroup(enumGroup)
        set enumGroup = null
    endfunction

endscope
