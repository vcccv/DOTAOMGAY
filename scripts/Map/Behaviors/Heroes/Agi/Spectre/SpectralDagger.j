scope SpectralDagger

    globals
        constant integer SKILL_INDEX_SPECTRAL_DAGGER = GetHeroSKillIndexBySlot(HERO_INDEX_SPECTRE, 1)
    endglobals

    function SpectralDaggerOnHeroInit takes nothing returns nothing
        call CreateSound("Sounds\\Spectral Dagger.mp3", false, false, false, 10, 10, "DefaultEAXON")
        call AddAbilityIDToPreloadQueue('A0I2')
        call AddAbilityIDToPreloadQueue('A0HY')
    endfunction

    private function OnPathCreatorUpdate takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local real sx
        local real sy
        local real tx
        local real ty
        local unit target
        local unit pathUnit
        local integer level

        set target = SimpleTickTable[tick].unit['t']
        if not UnitAlive(target) then
            set target = null
            call tick.Destroy()
            return
        endif

        set level = SimpleTickTable[tick].integer['l']
        set sx = SimpleTickTable[tick].real['x']
        set sy = SimpleTickTable[tick].real['y']
        set tx = GetUnitX(target)
        set ty = GetUnitY(target)

        if GetDistanceBetween(sx, sy, tx, ty) >= 30. then
            set pathUnit = CreateUnit(GetOwningPlayer(SimpleTickTable[tick].unit['s']), 'h002', tx, ty, 0)
            call SetUnitAbilityLevel(pathUnit, 'A0I2', level)
            call SetUnitAbilityLevel(pathUnit, 'A0HY', level)
            call UnitApplyTimedLife(pathUnit, 'BTLF', 7)
            set SimpleTickTable[tick].real['x'] = tx
            set SimpleTickTable[tick].real['y'] = ty
        endif

        set SimpleTickTable[tick].real['t'] = SimpleTickTable[tick].real['t'] + 0.2
        if SimpleTickTable[tick].real['t'] > 7.0 then
            call tick.Destroy()
        endif

        set target = null
        set pathUnit = null
    endfunction

    private function AttachPathCreator takes unit caster, unit target, integer level returns nothing
        local SimpleTick tick
        local sound snd = CreateSound("Sounds\\Spectral Dagger.mp3", false, true, true, 10, 10, "DefaultEAXON")
        call SetSoundPosition(snd, GetUnitX(target), GetUnitY(target), 0)
        call SetSoundDistanceCutoff(snd, 700)
        call StartSound(snd)
        call KillSoundWhenDone(snd)
        set snd = null

        set tick = SimpleTick.CreateEx()
        call tick.Start(0.2, true, function OnPathCreatorUpdate)
        set SimpleTickTable[tick].real['x'] = GetUnitX(target)
        set SimpleTickTable[tick].real['y'] = GetUnitY(target)
        set SimpleTickTable[tick].unit['s'] = caster
        set SimpleTickTable[tick].unit['t'] = target
        set SimpleTickTable[tick].integer['l'] = level
    endfunction

    private function OnTargetDaggerUpdate takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local group enumGroup
        local group hitGroup
        local unit caster
        local unit target
        local unit daggerUnit
        local unit pathUnit
        local integer level
        local unit first
        local real tx
        local real ty
        local real sx
        local real sy
        local real angle
        local real area = 150.

        set hitGroup = SimpleTickTable[tick].group['G']
        set caster = SimpleTickTable[tick].unit['s']
        set target = SimpleTickTable[tick].unit['t']
        set daggerUnit = SimpleTickTable[tick].unit['m']
        set level = SimpleTickTable[tick].integer['l']
        set tx = GetUnitX(target)
        set ty = GetUnitY(target)
        set sx = GetUnitX(daggerUnit)
        set sy = GetUnitY(daggerUnit)
        set angle = Atan2(ty - sy, tx - sx)

        if SimpleTickTable[tick].boolean['B'] then
            set SimpleTickTable[tick].boolean['B'] = false
            set pathUnit = CreateUnit(GetOwningPlayer(caster), 'h002', sx, sy, 0)
            call SetUnitAbilityLevel(pathUnit, 'A0I2', level)
            call SetUnitAbilityLevel(pathUnit, 'A0HY', level)
            call UnitApplyTimedLife(pathUnit, 'BTLF', 12)
        else
            set SimpleTickTable[tick].boolean['B'] = true
        endif

        set sx = CoordinateX50(sx + 30. * Cos(angle))
        set sy = CoordinateY50(sy + 30. * Sin(angle))
        call SetUnitX(daggerUnit, sx)
        call SetUnitY(daggerUnit, sy)
        call SetUnitFacing(daggerUnit, angle * bj_RADTODEG)

        set enumGroup = AllocationGroup(388)
        call GroupEnumUnitsInRange(enumGroup, sx, sy, area + MAX_UNIT_COLLISION, null)
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call GroupRemoveUnit(enumGroup, first)

            if UnitAlive(first) and IsUnitInRangeXY(first, sx, sy, area) and IsUnitEnemy(first, GetOwningPlayer(caster)) and not IsUnitInGroup(first, hitGroup) and not IsUnitWard(first) and not IsUnitStructure(first) then
                call UnitDamageTargetEx(caster, first, 1, 50. + 50. * level)
                call GroupAddUnit(hitGroup, first)
                if IsUnitHeroLevel(first) then
                    call AttachPathCreator(caster, first, level)
                endif
            endif
        endloop
        call DeallocateGroup(enumGroup)
        set enumGroup = null

        if GetUnitDistanceEx(daggerUnit, target) < 30. then
            call KillUnit(daggerUnit)
            call DeallocateGroup(hitGroup)
            call tick.Destroy()
        endif

        set hitGroup = null
        set caster = null
        set target = null
        set daggerUnit = null
        set pathUnit = null
    endfunction

    private function OnPointDaggerUpdate takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local group enumGroup
        local group hitGroup
        local unit caster
        local unit daggerUnit
        local unit pathUnit
        local integer level
        local unit first
        local real sx
        local real sy
        local real angle
        local real maxDist
        local real dist
        local real area = 125.

        set hitGroup = SimpleTickTable[tick].group['G']
        set caster = SimpleTickTable[tick].unit['s']
        set daggerUnit = SimpleTickTable[tick].unit['m']
        set level = SimpleTickTable[tick].integer['l']
        set maxDist = SimpleTickTable[tick].real['m']
        set sx = GetUnitX(daggerUnit)
        set sy = GetUnitY(daggerUnit)
        set angle = SimpleTickTable[tick].real['a']

        if SimpleTickTable[tick].boolean['B'] then
            set SimpleTickTable[tick].boolean['B'] = false
            set pathUnit = CreateUnit(GetOwningPlayer(caster), 'h002', sx, sy, 0)
            call SetUnitAbilityLevel(pathUnit, 'A0I2', level)
            call SetUnitAbilityLevel(pathUnit, 'A0HY', level)
            call UnitApplyTimedLife(pathUnit, 'BTLF', 12)
        else
            set SimpleTickTable[tick].boolean['B'] = true
        endif

        set sx = CoordinateX50(sx + 30. * Cos(angle))
        set sy = CoordinateY50(sy + 30. * Sin(angle))
        call SetUnitX(daggerUnit, sx)
        call SetUnitY(daggerUnit, sy)
        call SetUnitFacing(daggerUnit, angle * bj_RADTODEG)

        set enumGroup = AllocationGroup(388)
        call GroupEnumUnitsInRange(enumGroup, sx, sy, area + MAX_UNIT_COLLISION, null)
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call GroupRemoveUnit(enumGroup, first)

            if UnitAlive(first) and IsUnitInRangeXY(first, sx, sy, area) and IsUnitEnemy(first, GetOwningPlayer(caster)) and not IsUnitInGroup(first, hitGroup) and not IsUnitWard(first) and not IsUnitStructure(first) then
                call UnitDamageTargetEx(caster, first, 1, 50. + 50. * level)
                call GroupAddUnit(hitGroup, first)
                if IsUnitHeroLevel(first) then
                    call AttachPathCreator(caster, first, level)
                endif
            endif
        endloop
        call DeallocateGroup(enumGroup)
        set enumGroup = null

        set dist = SimpleTickTable[tick].real['D'] + 30.
        set SimpleTickTable[tick].real['D'] = dist
        if dist >= maxDist then
            call KillUnit(daggerUnit)
            call DeallocateGroup(hitGroup)
            call tick.Destroy()
        endif

        set hitGroup = null
        set caster = null
        set daggerUnit = null
        set pathUnit = null
    endfunction

    private function LaunchDagger takes unit caster, integer level returns nothing
        local SimpleTick tick
        local unit target
        local unit dummy
        local group hitGroup
        local real sx
        local real sy
        local real angle
        local real tx
        local real ty
        local real maxDist = 1800. + GetUnitCastRangeBonus(caster)

        set sx = CoordinateX50(GetUnitX(caster))
        set sy = CoordinateY50(GetUnitY(caster))
        set dummy = CreateUnit(GetOwningPlayer(caster), 'h003', sx, sy, 0)
        set tick = SimpleTick.CreateEx()
        set hitGroup = AllocationGroup(390)

        set target = GetSpellTargetUnit()

        set SimpleTickTable[tick].group['G'] = hitGroup
        set SimpleTickTable[tick].integer['l'] = level
        set SimpleTickTable[tick].unit['s'] = caster
        set SimpleTickTable[tick].unit['m'] = dummy

        if target != null then
            set SimpleTickTable[tick].unit['t'] = target
            call tick.Start(0.035, true, function OnTargetDaggerUpdate)
        else
            set tx = GetSpellTargetX()
            set ty = GetSpellTargetY()
            set angle = Atan2(ty - sy, tx - sx)
            call SetUnitFacing(dummy, angle * bj_RADTODEG)
            set tx = CoordinateX50(sx + 2000. * Cos(angle))
            set ty = CoordinateY50(sy + 2000. * Sin(angle))
            set SimpleTickTable[tick].real['x'] = tx
            set SimpleTickTable[tick].real['y'] = ty
            set SimpleTickTable[tick].real['a'] = angle
            set SimpleTickTable[tick].real['m'] = maxDist
            call tick.Start(0.035, true, function OnPointDaggerUpdate)
        endif

        set target = null
        set dummy = null
        set hitGroup = null
    endfunction

    function SpectralPathBuffOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitIncNoPathingCount(owner)
        set owner = null
    endfunction

    function SpectralPathBuffOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitDecNoPathingCount(owner)
        call UnitModifyPosition(owner)
        set owner = null
    endfunction

    function SpectralDaggerOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())

        call RegisterAbilityAddMethod('B047', "SpectralPathBuffOnAdd")
        call RegisterAbilityRemoveMethod('B047', "SpectralPathBuffOnRemove")
        call LaunchDagger(caster, level)
        set caster = null
    endfunction

endscope
