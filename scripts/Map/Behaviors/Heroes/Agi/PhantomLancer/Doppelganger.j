
scope Doppelganger

    globals
        constant integer SKILL_INDEX_DOPPELGANGER = GetHeroSKillIndexBySlot(HERO_INDEX_PHANTOM_LANCER, 2)

        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TICKS = 0
        private constant integer HY_KEY_FACING = 0
        private constant integer HY_KEY_TARGET_X = 10
        private constant integer HY_KEY_TARGET_Y = 11
        private constant integer HY_KEY_PORTAL_DUMMY = -100
    endglobals

    private function IsOwnAliveIllusionFilter takes nothing returns boolean
        return GetOwningPlayer(GetFilterUnit()) == GetOwningPlayer(TempUnit) and IsUnitIllusion(GetFilterUnit()) and IsUnitDeath(GetFilterUnit()) == false
    endfunction

    private function OnReappearTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit iter
        local integer idx = 1
        local real nx
        local real ny
        local real angle
        local integer ticks = LoadInteger(HY, h, HY_KEY_TICKS) + 1
        local real step
        local unit specialIllusion1
        local unit specialIllusion2
        local string fxPath
        local group g
        if ticks == 50 then
            call ClearSelectionForPlayer(GetOwningPlayer(LoadUnitHandle(HY, h, HY_KEY_CASTER)))
            set specialIllusion1 = null
            set specialIllusion2 = null
            set g = AllocationGroup(247)
            loop
            exitwhen HaveSavedHandle(HY, h, idx) == false
                set iter = LoadUnitHandle(HY, h, idx)
                call ShowUnit(iter, true)
                call PauseUnit(iter, false)
                call IssueImmediateOrderById(iter, 851972)
                call UnitRemoveAbility(iter, 'Avul')
                set nx = LoadReal(HY, h, 100 * idx)
                set ny = LoadReal(HY, h, 100 * idx + 1)
                call KillTreeByCircle(nx, ny, 200)
                call SetUnitPosition(iter, nx, ny)
                if IsUnitIllusion(iter) then
                    call UnitPauseTimedLife(iter, false)
                endif
                if IsUnitIllusion(iter) == false or GetUnitAbilityLevel(iter, 'B46G') > 0 or GetUnitAbilityLevel(iter, 'B46H') > 0 then
                    call SetUnitFacing(iter, LoadReal(HY, h, HY_KEY_FACING))
                    if IsUnitIllusion(iter) == false then
                        call SelectUnitAddForPlayer(iter, GetOwningPlayer(iter))
                    elseif specialIllusion1 == null then
                        set specialIllusion1 = iter
                    elseif specialIllusion2 == null then
                        set specialIllusion2 = iter
                    endif
                    if GetUnitAbilityLevel(iter, 'B46H') > 0 then
                        set fxPath = ""
                        if IsUnitAlly(iter, LocalPlayer) or IsPlayerObserverEx(LocalPlayer) then
                            set fxPath = "Abilities\\Spells\\Items\\AIda\\AIdaTarget.mdl"
                        endif
                        call AttachEffectUntilDeathOrTimeout(fxPath, iter, "head", 8)
                    endif
                    if GetUnitAbilityLevel(iter, 'B46G') > 0 then
                        set fxPath = ""
                        if IsUnitAlly(iter, LocalPlayer) or IsPlayerObserverEx(LocalPlayer) then
                            set fxPath = "war3mapImported\\PLPower.mdx"
                        endif
                        call AttachEffectUntilDeathOrTimeout(fxPath, iter, "overhead", 8)
                    endif
                else
                    call GroupAddUnit(g, iter)
                endif
                call KillUnit(LoadUnitHandle(HY, h, 300 + idx))
                set idx = idx + 1
            endloop
            call SelectUnitAddForPlayer(specialIllusion1, GetOwningPlayer(iter))
            call SelectUnitAddForPlayer(specialIllusion2, GetOwningPlayer(iter))
            loop
                set iter = FirstOfGroup(g)
                exitwhen iter == null
                call SelectUnitAddForPlayer(iter, GetOwningPlayer(iter))
                call GroupRemoveUnit(g, iter)
            endloop
            call DeallocateGroup(g)
            set specialIllusion1 = null
            set specialIllusion2 = null
            call RemoveUnit(LoadUnitHandle(HY, h, HY_KEY_PORTAL_DUMMY))
            call FlushChildHashtable(HY, h)
            call DestroyTimer(tm)
        else
            if ticks == 1 then
                loop
                exitwhen HaveSavedHandle(HY, h, idx) == false
                    set iter = LoadUnitHandle(HY, h, 300 + idx)
                    call PauseUnit(iter, true)
                    set idx = idx + 1
                endloop
            elseif ticks >= 30 then
                loop
                exitwhen HaveSavedHandle(HY, h, idx) == false
                    set iter = LoadUnitHandle(HY, h, 300 + idx)
                    set step = LoadReal(HY, h, 100 * idx + 2)
                    set angle = LoadReal(HY, h, 100 * idx + 3)
                    set nx = CoordinateX50(GetUnitX(iter) + step * Cos(angle))
                    set ny = CoordinateY50(GetUnitY(iter) + step * Sin(angle))
                    call SetUnitAnimation(iter, "walk")
                    call SetUnitX(iter, nx)
                    call SetUnitY(iter, ny)
                    set idx = idx + 1
                endloop
            endif
            call SaveInteger(HY, h, HY_KEY_TICKS, ticks)
        endif
        set iter = null
        set g = null
        set tm = null
    endfunction

    // 神行百变
    function DoppelgangerOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(248)
        local integer idx = 0
        local unit iter
        local real facing = GetUnitFacing(caster)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        local real angle
        local real distance
        local real nx
        local real ny
        call UnitDispelBuffs(caster, false)
        call UnitAddAbility(dummy, 'A46G')
        call IssueTargetOrderById(dummy, 852274, caster)
        call SetUnitAbilityLevel(dummy, 'A46G', 2)
        call IssueTargetOrderById(dummy, 852274, caster)
        set dummy = null
        set TempUnit = caster
        call GroupEnumUnitsInRange(g, GetUnitX(caster), GetUnitY(caster), 925, Condition(function IsOwnAliveIllusionFilter))
        call GroupAddUnit(g, caster)
        loop
            set iter = FirstOfGroup(g)
            exitwhen iter == null
            set idx = idx + 1
            call SaveUnitHandle(HY, h, idx, iter)
            call UnitAddAbility(iter, 'Avul')
            call ShowUnit(iter, false)
            if IsUnitIllusion(iter) then
                call UnitPauseTimedLife(iter, true)
            endif
            set dummy = CreateUnit(GetOwningPlayer(iter), 'h07W', GetUnitX(iter), GetUnitY(iter), GetUnitFacing(iter))
            call SaveUnitHandle(HY, h, 300 + idx, dummy)
            set angle = GetRandomReal(0, 360) * bj_DEGTORAD
            set distance = GetRandomReal(10, 325)
            set nx = CoordinateX50(tx + distance * Cos(angle))
            set ny = CoordinateY50(ty + distance * Sin(angle))
            call SaveReal(HY, h, 100 * idx + 0, nx)
            call SaveReal(HY, h, 100 * idx + 1, ny)
            call SaveReal(HY, h, 100 * idx + 2, GetDistanceBetween(GetUnitX(dummy), GetUnitY(dummy), nx, ny) / .4 * .02)
            call SaveReal(HY, h, 100 * idx + 3, AngleBetweenXY(GetUnitX(dummy), GetUnitY(dummy), nx, ny) * bj_DEGTORAD)
            call GroupRemoveUnit(g, iter)
        endloop
        set dummy = null
        call SaveUnitHandle(HY, h, HY_KEY_PORTAL_DUMMY, CreateUnit(GetOwningPlayer(caster), 'o01P', GetUnitX(caster), GetUnitY(caster), 0))
        call SaveReal(HY, h, HY_KEY_FACING, facing)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TimerStart(tm, .02, true, function OnReappearTick)
        call SaveReal(HY, h, HY_KEY_TARGET_X, tx)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, ty)
        call DeallocateGroup(g)
        set g = null
        set tm = null
        set caster = null
    endfunction

    // 旧版神出鬼没 ('QB0B'/'A0D7')
    function DoppelwalkOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)
        call UnitAddPermanentAbility(dummy, 'A0DC')
        call IssueTargetOrderById(dummy, 852274, caster)
        set caster = null
        set dummy = null
    endfunction

    private function OnFindRealHeroFilter takes nothing returns boolean
        if GetUnitTypeId(GetFilterUnit()) == HeroListTypeId[21] and GetOwningPlayer(GetFilterUnit()) == GetOwningPlayer(GetTriggerUnit()) and IsUnitIllusion(GetFilterUnit()) == false then
            set TempUnit = GetFilterUnit()
        endif
        return false
    endfunction

    private function OnDoppelwalkIllusionEnter takes nothing returns nothing
        local unit illusion = GetTriggerUnit()
        local unit owner
        local group g = AllocationGroup(249)
        local real x
        local real y
        set TempUnit = null
        call GroupEnumUnitsInRange(g, GetUnitX(illusion), GetUnitY(illusion), 1000, Condition(function OnFindRealHeroFilter))
        call DeallocateGroup(g)
        set owner = TempUnit
        if owner != null then
            set x = GetUnitX(owner)
            set y = GetUnitY(owner)
            call SetUnitPosition(illusion, x, y)
        endif
        set x = GetUnitX(illusion) + 600 * Cos(GetUnitFacing(illusion) * bj_DEGTORAD)
        set y = GetUnitY(illusion) + 600 * Sin(GetUnitFacing(illusion) * bj_DEGTORAD)
        call IssuePointOrderById(illusion, 851986, x, y)
        set illusion = null
        set owner = null
        set g = null
    endfunction

    private function OnUnitEnterMap takes nothing returns boolean
        if GetUnitAbilityLevel(GetTriggerUnit(), 'B03A') > 0 then
            call OnDoppelwalkIllusionEnter()
        endif
        return false
    endfunction

    function DoppelgangerOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local region reg = CreateRegion()
        call RegionAddRect(reg, bj_mapInitialPlayableArea)
        call TriggerRegisterEnterRegion(trig, reg, null)
        call TriggerAddCondition(trig, Condition(function OnUnitEnterMap))
        set trig = null
        set reg = null
    endfunction

endscope
