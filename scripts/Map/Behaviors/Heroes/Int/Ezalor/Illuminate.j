scope Illuminate

    //***************************************************************************
    //*
    //*  启明
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ILLUMINATE = GetHeroSKillIndexBySlot(HERO_INDEX_EZALOR, 1)
        constant integer ILLUMINATE_ABILITY_ID = 'A085'
        constant integer ILLUMINATE_RELEASE_ABILITY_ID = 'A121'
    endglobals

    private struct IlluminateWave extends array
        static method OnCollide takes Shockwave sw, unit target returns boolean
            // 存活非守卫非建筑
            if IsUnitAlive(target) and not IsUnitWard(target) and not IsUnitStructure(target) then
                if IsUnitEnemy(sw.owner, GetOwningPlayer(target)) then
                    call UnitDamageTargetEx(sw.owner, target, 1, sw.damage)
                elseif sw.isUpgraded then
                    call UnitRegenLife(sw.owner, target, sw.damage)
                endif
            endif
            return false
        endmethod

        static method OnPeriod takes Shockwave sw returns boolean
            local real scale = sw.GetModelScale()
            if scale < 0.4 then
                set scale = scale + 0.025
            elseif scale < 1.5 and scale > 0.4 then
                set scale = scale + 0.09
            else
                set scale = 1.5
            endif
            call sw.SetModelScale(scale)
            // 路上视野
            call CreateFogModifierTimedForPlayer(GetOwningPlayer(sw.owner), 2.5, sw.x, sw.y, 350)
            return false
        endmethod

        implement ShockwaveStruct
    endstruct

    function IlluminateReleaseOnSpellEffect takes nothing returns nothing
        call SaveBoolean(ObjectHashTable, GetHandleId(GetTriggerUnit()), ILLUMINATE_ABILITY_ID, false)
    endfunction

    function IlluminateOnSpellCast takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        if not LoadBoolean(ObjectHashTable, GetHandleId(caster), ILLUMINATE_RELEASE_ABILITY_ID) then
            call SaveBoolean(ObjectHashTable, GetHandleId(caster), ILLUMINATE_ABILITY_ID, false)
        endif
        set caster = null
    endfunction

    private function IlluminateOnUpdate takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local integer maxCount = SimpleTickTable[tick].integer['m']
        local integer count = tick.data - 1
        local unit orbUnit = SimpleTickTable[tick].unit['d']
        local real scale
        local unit caster = SimpleTickTable[tick].unit['s']
        local boolean isUpgraded = SimpleTickTable[tick].boolean['u']
        local boolean isRelease = not LoadBoolean(ObjectHashTable, GetHandleId(caster), ILLUMINATE_ABILITY_ID)
        local real sx
        local real sy
        local Shockwave sw
        local real distance

        if count == 0 or isRelease then
            call KillUnit(orbUnit)

            set distance = 1550. + GetUnitCastRangeBonus(caster)
            set sx = SimpleTickTable[tick].real['x']
            set sy = SimpleTickTable[tick].real['y']
            set sw = Shockwave.Create(caster, sx, sy, SimpleTickTable[tick].real['a'], distance)
            call sw.SetModelScale(1.0)
            call sw.SetSpeed(900.)
            set sw.minRadius = 350.
            set sw.maxRadius = 350.
            set sw.model = "Abilities\\Spells\\Orc\\Shockwave\\ShockwaveMissile.mdl"
            set sw.isUpgraded = isUpgraded
            set sw.damage = (maxCount - count) * 10
            call IlluminateWave.Launch(sw)

            call RemoveSavedBoolean(ObjectHashTable, GetHandleId(caster), ILLUMINATE_RELEASE_ABILITY_ID)
            call ToggleSkill.SetState(caster, ILLUMINATE_ABILITY_ID, false)
            // 施法马甲
            call RemoveUnit(SimpleTickTable[tick].unit['u'])
            call tick.Destroy()

            set orbUnit = null
            set caster = null
            return
        endif

        set scale = 1 + (maxCount - count) * 0.1
        call SetUnitScale(orbUnit, scale, scale, scale)
        set tick.data = count

        set orbUnit = null
        set caster = null
    endfunction

    function IlluminateOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local player ownerPlayer = GetOwningPlayer(caster)
        local real startX = GetWidgetX(caster)
        local real startY = GetWidgetY(caster)
        local real angle = Atan2(GetSpellTargetY() - startY, GetSpellTargetX() - startX)
        local real orbX
        local real orbY
        local integer maxCount = GetUnitAbilityLevel(caster, GetSpellAbilityId()) * 10 + 10
        local SimpleTick tick
        local unit ghostDummy = null
        local boolean hasScepter = IsUnitScepterUpgraded(caster)
        local boolean independent = hasScepter or IsUnitInSpiritForm(caster)

        set orbX = startX + MHUnit_GetData(caster, UNIT_DATA_LAUNCH_X) * Cos(angle)
        set orbY = startY + MHUnit_GetData(caster, UNIT_DATA_LAUNCH_Y) * Sin(angle)

        set tick = SimpleTick.Create(maxCount)
        call tick.Start(0.1, true, function IlluminateOnUpdate)

        set SimpleTickTable[tick].unit['s'] = caster
        set SimpleTickTable[tick].unit['d'] = CreateUnit(Player(15), 'u00J', orbX, orbY, angle * bj_RADTODEG)
        set SimpleTickTable[tick].real['a'] = angle
        set SimpleTickTable[tick].real['x'] = orbX
        set SimpleTickTable[tick].real['y'] = orbY
        set SimpleTickTable[tick].integer['m'] = maxCount

        // 以施法时的形态和神杖状态决定独立蓄力，治疗只来自神杖。
        call SaveBoolean(ObjectHashTable, GetHandleId(caster), ILLUMINATE_RELEASE_ABILITY_ID, independent)
        call SaveBoolean(ObjectHashTable, GetHandleId(caster), ILLUMINATE_ABILITY_ID, true)
        call ToggleSkill.SetState(caster, ILLUMINATE_ABILITY_ID, true)
        set SimpleTickTable[tick].boolean['u'] = hasScepter
        if independent then
            set ghostDummy = CreateUnit(ownerPlayer, 'h06Z', startX, startY, angle * bj_RADTODEG)
            call SetUnitX(ghostDummy, startX)
            call SetUnitY(ghostDummy, startY)
            call SetUnitAnimation(ghostDummy, "spell")
            call QueueUnitAnimation(ghostDummy, "spell")
            call SetUnitVertexColor(ghostDummy, 255, 255, 255, 75)
            set SimpleTickTable[tick].unit['u'] = ghostDummy
        endif

        set caster = null
        set ghostDummy = null
        set ownerPlayer = null
    endfunction

endscope
