scope PsiBlades

    private function OnDebugBoxFade takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer step = LoadInteger(ObjectHashTable, h, 0)
        local integer i
        local integer alpha = 0
        if LocalPlayer == LoadPlayerHandle(ObjectHashTable, h, 4) then
            set alpha = 1
        endif
        if step == 10 then
            call DestroyLightning(LoadLightningHandle(ObjectHashTable, h, 3))
            call DestroyLightning(LoadLightningHandle(ObjectHashTable, h, 2))
            call DestroyLightning(LoadLightningHandle(ObjectHashTable, h, 1))
            call DestroyLightning(LoadLightningHandle(ObjectHashTable, h, 0))
            call DestroyTimerAndFlushHT_P(tm)
            set tm = null
            return
        endif
        set i = 0
        call SaveInteger(ObjectHashTable, h, 0, step + 1)
        set step = 65 + 15 * step
        loop
            exitwhen i == 4
            call SetLightningColor(LoadLightningHandle(ObjectHashTable, h, i), step, step, step, alpha)
            set i = i + 1
        endloop
        set tm = null
    endfunction

    private function DrawSpillAreaBox takes player ownerPlayer returns nothing
        local lightning link = null
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        local integer alpha = 0
        if LocalPlayer == ownerPlayer then
            set alpha = 1
        endif
        call SaveInteger(ObjectHashTable, h, 0, 0)
        set link = AddLightning("DRAB", false, Temp__ArrayReal[0], Temp__ArrayReal[4], Temp__ArrayReal[1], Temp__ArrayReal[5])
        call SetLightningColor(link, 50, 50, 50, alpha)
        call SaveLightningHandle(ObjectHashTable, h, 0, link)
        set link = AddLightning("DRAB", false, Temp__ArrayReal[0], Temp__ArrayReal[4], Temp__ArrayReal[2], Temp__ArrayReal[6])
        call SetLightningColor(link, 50, 50, 50, alpha)
        call SaveLightningHandle(ObjectHashTable, h, 1, link)
        set link = AddLightning("DRAB", false, Temp__ArrayReal[2], Temp__ArrayReal[6], Temp__ArrayReal[3], Temp__ArrayReal[7])
        call SetLightningColor(link, 50, 50, 50, alpha)
        call SaveLightningHandle(ObjectHashTable, h, 2, link)
        set link = AddLightning("DRAB", false, Temp__ArrayReal[3], Temp__ArrayReal[7], Temp__ArrayReal[1], Temp__ArrayReal[5])
        call SetLightningColor(link, 50, 50, 50, alpha)
        call SaveLightningHandle(ObjectHashTable, h, 3, link)
        call SavePlayerHandle(ObjectHashTable, h, 4, ownerPlayer)
        call TimerStart(tm, .05, true, function OnDebugBoxFade)
        set link = null
        set tm = null
    endfunction

    private function ExecuteSpillDamage takes unit attacker, unit target, real damage returns nothing
        local real sx
        local real sy
        local real tx = GetWidgetX(target)
        local real ty = GetWidgetY(target)
        local integer level = GetUnitAbilityLevel(attacker, 'A0RO')
        local real spillLength = 550. + level * 40.
        local real angle = Atan2(ty - GetWidgetY(attacker), tx - GetWidgetX(attacker))
        local player ownerPlayer = GetOwningPlayer(attacker)
        local real leftAngle = angle + bj_PI / 2
        local real rightAngle = angle - bj_PI / 2
        local real startLeftX = tx + 55 * Cos(leftAngle)
        local real startLeftY = ty + 55 * Sin(leftAngle)
        local real startRightX = tx + 55 * Cos(rightAngle)
        local real startRightY = ty + 55 * Sin(rightAngle)
        local real offsetX = spillLength * Cos(angle)
        local real offsetY = spillLength * Sin(angle)
        local real endLeftX = startLeftX + offsetX
        local real endLeftY = startLeftY + offsetY
        local real endRightX = startRightX + offsetX
        local real endRightY = startRightY + offsetY
        local unit first
        local group enumGroup

        set Temp__ArrayUnit[0] = attacker
        set Temp__ArrayReal[0] = startLeftX
        set Temp__ArrayReal[1] = endLeftX
        set Temp__ArrayReal[2] = startRightX
        set Temp__ArrayReal[3] = endRightX
        set Temp__ArrayReal[4] = startLeftY
        set Temp__ArrayReal[5] = endLeftY
        set Temp__ArrayReal[6] = startRightY
        set Temp__ArrayReal[7] = endRightY
        set Temp__ArrayReal[8] = damage

        if LoadBoolean(ObjectHashTable, GetHandleId(ownerPlayer), 'A0RO') then
            call DrawSpillAreaBox(ownerPlayer)
        endif

        set sx = GetUnitX(target)
        set sy = GetUnitY(target)
        set tx = sx + spillLength * Cos(angle)
        set ty = sy + spillLength * Sin(angle)

        set enumGroup = AllocationGroup(601)
        call LineSegment.EnumUnitsEx(enumGroup, sx, sy, tx, ty, 110., true, null)
        call GroupRemoveUnit(enumGroup, target)
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call GroupRemoveUnit(enumGroup, first)

            if IsUnitEnemy(attacker, GetOwningPlayer(first)) and IsUnitAlive(first) and not IsUnitInvulnerable(first) and not IsUnitWard(first) and not IsUnitStructure(first) then
                call UnitDamageTargetEx(attacker, first, 7, damage)
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\PriestMissile\\PriestMissile.mdl", first, "chest"))
            endif
        endloop

        call DeallocateGroup(enumGroup)
        set enumGroup = null
        set ownerPlayer = null
    endfunction

    function PsiBladesOnDamaged takes nothing returns nothing
        local real damage = DEDamage
        if damage > 1 and GetUnitAbilityLevel(DESource, 'A0RO') > 0 and not IsUnitBroken(DESource) and LoadBoolean(ObjectHashTable, GetHandleId(DESource), 'A0RO') and not IsUnitStructure(DETarget) then
            if IsUnitIllusion(DETarget) then
                set damage = damage / MHUnit_GetIllusionDamageReceive(DETarget)
            endif
            call ExecuteSpillDamage(DESource, DETarget, damage)
        endif
    endfunction

    function PsiBladesOnToggleDisplay takes nothing returns nothing
        local player trigPlayer = GetTriggerPlayer()
        local integer h = GetHandleId(trigPlayer)
        local boolean enabled = LoadBoolean(ObjectHashTable, h, 'A0RO')
        if LocalPlayer == trigPlayer then
            call GetSetupText("灵能之刃作用范围显示", enabled)
        endif
        call SaveBoolean(ObjectHashTable, h, 'A0RO', not enabled)
        set trigPlayer = null
    endfunction

    private function NotifyDisplayCommand takes unit owner returns nothing
        call DisplayTextToPlayer(GetOwningPlayer(owner), 0, 0, "输入 -display 来显示灵能之刃的作用范围")
    endfunction

    // 供 UnitIllusion.j 通过 ExecuteFunc 同步幻象攻击距离
    function SyncIllusionUnitPsiBlades takes nothing returns nothing
        local unit illusion = TempUnit
        local integer level = Q2
        call UnitAddAttackRangeBonus(illusion, 60. * level)
        set illusion = null
    endfunction

    function PsiBladesOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, 'A0RO')
        call UnitAddAttackRangeBonus(owner, 60.)
        if level == 1 then
            call NotifyDisplayCommand(owner)
            call SaveBoolean(ObjectHashTable, GetHandleId(owner), 'A0RO', true)
        endif
        set owner = null
    endfunction

    function PsiBladesOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("PsiBladesOnDamaged", 1)
    endfunction

endscope
