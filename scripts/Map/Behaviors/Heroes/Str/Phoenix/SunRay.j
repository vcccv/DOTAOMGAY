
scope SunRay

    globals
        constant integer SKILL_INDEX_SUN_RAY = GetHeroSKillIndexBySlot(HERO_INDEX_PHOENIX, 3)
    endglobals

    private function OnBeamFilter takes nothing returns boolean
        local unit target = GetFilterUnit()
        if not IsUnitWard(target) and UnitAlive(target) and IsUnitType(target, UNIT_TYPE_STRUCTURE) == false and target != Temp__ArrayUnit[0] and (IsUnitType(target, UNIT_TYPE_ANCIENT) == false or DRX(target) != null) then
            call GroupAddUnit(LoadGroupHandle(ObjectHashTable, XK[0], 1), target)
        endif
        set target = null
        return false
    endfunction

    private function OnBeamApply takes nothing returns nothing
        local unit target = GetEnumUnit()
        local real amount = (Temp__ArrayReal[0] + Temp__ArrayReal[1] * GetUnitState(target, UNIT_STATE_MAX_LIFE)) / 5.
        if IsUnitAlly(Temp__ArrayUnit[0], GetOwningPlayer(target)) then
            call SetWidgetLife(target, GetWidgetLife(target) + amount * .5)
        else
            call UnitDamageTargetEx(Temp__ArrayUnit[0], target, 3, amount)
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\FireRayTarget.mdx", target, "origin"))
            call CreateFogModifierTimedForPlayer(GetOwningPlayer(target), 2, GetUnitX(Temp__ArrayUnit[0]), GetUnitY(Temp__ArrayUnit[0]), 500)
        endif
        set target = null
    endfunction

    private function StopBeam takes unit caster, timer tm, integer h returns nothing
        local integer uh = GetHandleId(caster)

        call DestroyLightning(LoadLightningHandle(ObjectHashTable, h, 6))
        call DestroyLightning(LoadLightningHandle(ObjectHashTable, h, 5))
        call DestroyLightning(LoadLightningHandle(ObjectHashTable, h, 4))
        call DestroyLightning(LoadLightningHandle(ObjectHashTable, h, 3))
        call DestroyLightning(LoadLightningHandle(ObjectHashTable, h, 2))
        call DeallocateGroup(LoadGroupHandle(ObjectHashTable, h, 1))
        call SaveInteger(HY, uh, 4312, 2)

        call SaveBoolean(ObjectHashTable, uh, 'A1YY', false)
        call SaveBoolean(ObjectHashTable, uh, 'A205', false)
        call UnitRemoveAbility(caster, 'A205')
        // 隐藏切换技能，恢复正常状态
        call ToggleSkill.SetState(caster, 'A1YY', false)

        call UnitDecDisableAttackCount(caster)
        call UnitDecNoPathingCount(caster)

        call SetUnitAnimation(caster, "stand")
        call StopSound(snd_SunRayLoop, false, true)
        call DestroyTimerAndFlushHT_P(tm)
    endfunction

    // 烈日炙烤周期更新（转向/推进/光束判定，与 war3map.j 中的 DSA 指令钩子共享 ObjectHashTable）
    private function OnBeamUpdate takes nothing returns nothing
        local group g = null
        local lightning link = null
        local timer tm = GetExpiredTimer()
        local integer uh
        local integer level
        local integer i = 2
        local integer h = GetHandleId(tm)
        local integer tick = LoadInteger(ObjectHashTable, h, 0)
        local unit caster = LoadUnitHandle(ObjectHashTable, h, 0)
        local real curAngle
        local real angle
        local real delta
        local real facingDelta
        local real dirX
        local real dirY
        local real x2
        local real y2
        local real z2
        local real x1
        local real y1
        local real z1
        local real range

        set uh = GetHandleId(caster)
        if IsUnitDeath(caster) or C5X(caster) or IsUnitSilenced(caster) or IsUnitPaused(caster) or IsUnitCyclone(caster) or tick > 239 or LoadBoolean(ObjectHashTable, uh, 'A1YY') then
            call StopBeam(caster, tm, h)
            set tm = null
            set caster = null
            return
        endif
        set x1 = GetWidgetX(caster)
        set y1 = GetWidgetY(caster)
        set delta = GetWidgetLife(caster)
        set angle = GetUnitFacing(caster) * bj_DEGTORAD
        call SetWidgetLife(caster, delta - delta * .0015)
        if LoadBoolean(ObjectHashTable, h, 0) then
            set angle = LoadReal(ObjectHashTable, h, 0)
            set facingDelta = angle - GetUnitFacing(caster) * bj_DEGTORAD
            set curAngle = LoadReal(ObjectHashTable, h, 1)
            set delta = angle - curAngle
            if delta > 0 then
                set dirX = bj_DEGTORAD / 2
            else
                set dirX = -bj_DEGTORAD / 2
            endif
            if -180 * bj_DEGTORAD > delta or delta > 180 * bj_DEGTORAD then
                set dirX = -dirX
            endif
            set angle = curAngle + dirX
            call SaveReal(ObjectHashTable, h, 1, angle)
            if HaveSavedReal(ObjectHashTable, h, 2) then
                if 0 > facingDelta then
                    set facingDelta = -facingDelta
                endif
                if .02 > facingDelta then
                    call SaveBoolean(ObjectHashTable, h, 0, false)
                    call RemoveSavedReal(ObjectHashTable, h, 2)
                endif
            endif
            if LoadBoolean(ObjectHashTable, h, 0) then
                call SaveReal(ObjectHashTable, h, 2, facingDelta)
            endif
            if LoadInteger(HY, uh, 4301) != 1 then
                call SetUnitFacing(caster, angle * bj_RADTODEG)
            endif
        endif
        if LoadBoolean(ObjectHashTable, h, 1) then
            set x1 = CoordinateX50(x1 + 5 * Cos(angle))
            set y1 = CoordinateY50(y1 + 5 * Sin(angle))
            call KillTreeByCircle(x1, y1, 200)
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            endif
            call SetUnitX(caster, x1)
            call SetUnitY(caster, y1)
        endif
        if tick == 1 then
            call DisableTrigger(UnitEventMainTrig)
            call EXStopUnit(caster)
            call EnableTrigger(UnitEventMainTrig)
        endif
        set dirX = Cos(angle)
        set dirY = Sin(angle)
        set angle = (GetUnitFacing(caster) + 90) * bj_DEGTORAD
        set delta = Cos(angle)
        set facingDelta = Sin(angle)
        set x1 = GetWidgetX(caster) + 50 * dirX
        set y1 = GetWidgetY(caster) + 50 * dirY
        call MoveLocation(Temp__Location, x1, y1)
        set z1 = GetUnitFlyHeight(caster)
        if 50 > z1 then
            set z1 = 50
        endif
        set range = LoadReal(ObjectHashTable, h, 10)
        set z1 = z1 + GetLocationZ(Temp__Location)
        set x2 = x1 + range * dirX
        set y2 = y1 + range * dirY
        call MoveLocation(Temp__Location, x2, y2)
        set z2 = GetLocationZ(Temp__Location)
        loop
        exitwhen i == 7
            set angle = 30 * (i / 5) * Pow(-1, i)
            set curAngle = 30 * ((8 - i) / 5) * Pow(-1, i)
            set link = LoadLightningHandle(ObjectHashTable, h, i)
            call MoveLightningEx(link, false, x1 + angle * delta, y1 + angle * facingDelta, z1 + curAngle, x2, y2, z2)
            set i = i + 1
        endloop
        call DestroyEffect(AddSpecialEffect("war3mapImported\\FireRayTarget.mdx", x2, y2))
        call SaveInteger(ObjectHashTable, h, 0, tick + 1)
        if tick / 10 == tick / 10. then
            set x2 = x1
            set y2 = y1
            set i = 0
            set g = LoadGroupHandle(ObjectHashTable, h, 1)
            set Temp__ArrayUnit[0] = caster
            set XK[0] = h
            loop
            exitwhen i == LoadInteger(ObjectHashTable, h, 11)
                set x2 = x2 + 50 * dirX
                set y2 = y2 + 50 * dirY
                call GroupEnumUnitsInArea(AK, x2, y2, 130, Condition(function OnBeamFilter))
                if i / 3 == i / 3. then
                    call CreateFogModifierTimedForPlayer(GetOwningPlayer(caster), 2, x2, y2, 225)
                endif
                set i = i + 1
            endloop
            set level = LoadInteger(ObjectHashTable, h, -1)
            set angle = tick / 239.
            set curAngle = 8 * level + 8
            set Temp__ArrayReal[0] = curAngle + curAngle * angle
            set Temp__ArrayReal[1] = (level * 1.25 + angle * (level * 1.25)) / 100
            call ForGroup(g, function OnBeamApply)
            call GroupClear(g)
        endif
        set g = null
        set caster = null
        set tm = null
        set link = null
    endfunction

    // 烈日炙烤
    function SunRayOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local timer tm = CreateTimer()
        local integer i = 2
        local integer h = GetHandleId(tm)
        local integer uh = GetHandleId(caster)
        local real range = 1300. + GetUnitCastRangeBonus(caster)

        call UnitIncDisableAttackCount(caster)
        call UnitIncNoPathingCount(caster)
        call ToggleSkill.SetState(caster, 'A1YY', true)
        call UnitAddPermanentAbility(caster, 'A205')

        call SaveInteger(ObjectHashTable, uh, 'A1YY', h)
        call SaveBoolean(ObjectHashTable, uh, 'A1YY', false)
        call SaveUnitHandle(ObjectHashTable, h, 0, caster)
        call SaveGroupHandle(ObjectHashTable, h, 1, AllocationGroup(435))
        call SaveBoolean(ObjectHashTable, h, 0, false)
        call SaveBoolean(ObjectHashTable, h, 1, false)
        call SaveInteger(ObjectHashTable, h, -1, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call SaveReal(ObjectHashTable, h, 10, range)
        call SaveInteger(ObjectHashTable, h, 11, R2I(range / 50))

        call StartSound(snd_SunRayLoop)
        call SetSoundPosition(snd_SunRayLoop, GetWidgetX(caster), GetWidgetY(caster), 100)
        call SetUnitAnimationByIndex(caster, LoadInteger(ObjectHashTable, GetUnitTypeId(caster), 'A1P8'))

        loop
        exitwhen i == 7
            call SaveLightningHandle(ObjectHashTable, h, i, AddLightning("SRAY", false, 0, 0, 0, 0))
            set i = i + 1
        endloop

        call TimerStart(tm, .025, true, function OnBeamUpdate)
        set caster = null
        set tm = null
    endfunction

    private function CheckStopAbility takes unit caster, integer abilId returns nothing
        if abilId == 'A1Z3' or abilId == 'A1RK' or abilId == 'A43H' or abilId == 'A27H' or abilId == 'A30J' then
            call SaveBoolean(ObjectHashTable, GetHandleId(caster), 'A1YY', true)
        endif
    endfunction

    function SunRayOnAnySpellEffect takes nothing returns nothing
        call CheckStopAbility(GetTriggerUnit(), GetSpellAbilityId())
    endfunction

    function SunRayOnInitializer takes nothing returns nothing
        call RegisterSpellEffectFunc("SunRayOnAnySpellEffect")
    endfunction

endscope
