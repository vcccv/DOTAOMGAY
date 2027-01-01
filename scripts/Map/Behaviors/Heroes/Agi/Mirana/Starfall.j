
scope Starfall

    globals
        constant integer SKILL_INDEX_STARFALL = GetHeroSKillIndexBySlot(HERO_INDEX_MIRANA, 1)
        constant integer STARFALL_UPGRADE_ABILITY_ID = 'A3UF'
        private constant real MAIN_RADIUS = 625.
        private constant real EXTRA_RADIUS = 425.
    endglobals

    private function IsStarfallTarget takes unit caster, unit target, real x, real y, real radius returns boolean
        return IsUnitInRangeXY(target, x, y, radius) and UnitAlive(target) /*
            */ and IsUnitEnemy(caster, GetOwningPlayer(target)) /*
            */ and not IsUnitStructure(target) and not IsUnitWard(target) /*
            */ and IsUnitVisibleToPlayer(target, GetOwningPlayer(caster))
    endfunction

    private function OnDelayDamageExpired takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local unit caster = SimpleTickTable[tick].unit['u']
        local group targGroup = SimpleTickTable[tick].group['g']
        local real damage = SimpleTickTable[tick].real['d']
        local unit first

        loop
            set first = FirstOfGroup(targGroup)
            exitwhen first == null
            call GroupRemoveUnit(targGroup, first)

            if UnitAlive(first) then
                call UnitDamageTargetEx(caster, first, 1, damage)
            endif
        endloop

        call DeallocateGroup(targGroup)
        call tick.Destroy()

        set caster = null
        set targGroup = null
        set first = null
    endfunction

    private function OnExtraStarfallExpired takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local unit caster = SimpleTickTable[tick].unit['u']
        local unit target = SimpleTickTable[tick].unit['t']
        local real damage = SimpleTickTable[tick].real['d']
        local unit first
        local real minDist = 99999.
        local real distance
        local group g
        local real x
        local real y

        if tick.data == 1 then
            if target == null or not UnitAlive(target) then
                set x = GetUnitX(caster)
                set y = GetUnitY(caster)
                set target = null
                set g = AllocationGroup(218)
                call GroupEnumUnitsInRange(g, x, y, EXTRA_RADIUS + MAX_UNIT_COLLISION, null)
                loop
                    set first = FirstOfGroup(g)
                    exitwhen first == null
                    call GroupRemoveUnit(g, first)

                    if IsStarfallTarget(caster, first, x, y, EXTRA_RADIUS) then
                        set distance = GetDistanceBetween(GetUnitX(first), GetUnitY(first), x, y)
                        if distance < minDist then
                            set target = first
                            set minDist = distance
                        endif
                    endif
                endloop
                call DeallocateGroup(g)
                set g = null
            endif

            call DestroyEffect(SimpleTickTable[tick].effect['e'])
            if target != null then
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\NightElf\\Starfall\\StarfallTarget.mdl", target, "origin"))
                set SimpleTickTable[tick].unit['t'] = target
                set tick.data = 2
                call tick.Start(0.5, false, function OnExtraStarfallExpired)
            else
                call tick.Destroy()
            endif
        elseif tick.data == 2 then
            if UnitAlive(target) then
                call UnitDamageTargetEx(caster, target, 1, damage)
            endif
            call tick.Destroy()
        endif

        set target = null
        set caster = null
        set first = null
    endfunction

    private function CastStarfall takes unit caster returns nothing
        local integer level = GetUnitAbilityLevel(caster, 'A0KV') + GetUnitAbilityLevel(caster, 'A3UG')
        local real minDist = 99999.
        local real distance
        local unit nearest = null
        local unit first
        local group g = AllocationGroup(218)
        local group targGroup = AllocationGroup(219)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real damage = level * 75.
        local SimpleTick delayTick
        local SimpleTick extraTick

        call GroupEnumUnitsInRange(g, x, y, MAIN_RADIUS + MAX_UNIT_COLLISION, null)
        loop
            set first = FirstOfGroup(g)
            exitwhen first == null
            call GroupRemoveUnit(g, first)

            if IsStarfallTarget(caster, first, x, y, MAIN_RADIUS) then
                if IsUnitInRangeXY(first, x, y, EXTRA_RADIUS) then
                    set distance = GetDistanceBetween(GetUnitX(first), GetUnitY(first), x, y)
                    if distance < minDist then
                        set nearest = first
                        set minDist = distance
                    endif
                endif
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\NightElf\\Starfall\\StarfallTarget.mdl", first, "origin"))
                call GroupAddUnit(targGroup, first)
            endif
        endloop
        call DeallocateGroup(g)

        set delayTick = SimpleTick.CreateEx()
        call delayTick.Start(0.5, false, function OnDelayDamageExpired)
        set SimpleTickTable[delayTick].real['d'] = damage
        set SimpleTickTable[delayTick].unit['u'] = caster
        set SimpleTickTable[delayTick].group['g'] = targGroup

        set extraTick = SimpleTick.Create(1)
        call extraTick.Start(1., false, function OnExtraStarfallExpired)
        set SimpleTickTable[extraTick].unit['u'] = caster
        set SimpleTickTable[extraTick].unit['t'] = nearest
        set SimpleTickTable[extraTick].real['d'] = damage * 0.75
        set SimpleTickTable[extraTick].effect['e'] = AddSpecialEffectTarget("Abilities\\Spells\\NightElf\\Starfall\\StarfallCaster.mdl", caster, "origin")

        set g = null
        set targGroup = null
        set nearest = null
        set first = null
    endfunction

    // 群星坠落
    function StarfallOnSpellEffect takes nothing returns nothing
        call CastStarfall(GetTriggerUnit())
    endfunction

    private function OnScepterUpdate takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local unit owner = SimpleTickTable[tick].unit['u']
        local group g
        local unit first
        local real x
        local real y
        local integer count

        if UnitAlive(owner) and IsUnitScepterUpgraded(owner) /*
            */ and GetUnitAbilityCooldownRemaining(owner, STARFALL_UPGRADE_ABILITY_ID) == 0. /*
            */ and ((GetUnitAbilityLevel(owner, 'A0KV') + GetUnitAbilityLevel(owner, 'A3UG')) > 0) /*
            */ and not IsUnitBroken(owner) then

            set g = AllocationGroup(220)
            set x = GetUnitX(owner)
            set y = GetUnitY(owner)
            set count = 0

            call GroupEnumUnitsInRange(g, x, y, MAIN_RADIUS + MAX_UNIT_COLLISION, null)
            loop
                set first = FirstOfGroup(g)
                exitwhen first == null
                call GroupRemoveUnit(g, first)

                if IsStarfallTarget(owner, first, x, y, MAIN_RADIUS) then
                    set count = count + 1
                endif
            endloop

            if count > 0 then
                call StartUnitAbilityCooldown(owner, STARFALL_UPGRADE_ABILITY_ID)
                call CastStarfall(owner)
            endif

            call DeallocateGroup(g)
            set g = null
        endif

        set owner = null
        set first = null
    endfunction

    function StarfallUpgradeAbilityOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        local ability abil = Event.GetTriggerAbility()
        local SimpleTick tick = SimpleTick.CreateEx()

        call tick.Start(1., true, function OnScepterUpdate)
        set SimpleTickTable[tick].unit['u'] = owner
        set Table[GetHandleId(abil)].integer[GetHandleId(owner)] = tick

        set abil = null
        set owner = null
    endfunction

    function StarfallUpgradeAbilityOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        local ability abil = Event.GetTriggerAbility()
        local SimpleTick tick = Table[GetHandleId(abil)].integer[GetHandleId(owner)]

        call tick.Destroy()
        call Table[GetHandleId(abil)].integer.remove(GetHandleId(owner))

        set abil = null
        set owner = null
    endfunction

    function StarfallOnGetScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not UnitAddPermanentAbility(owner, STARFALL_UPGRADE_ABILITY_ID) then
            call UnitEnableAbility(owner, STARFALL_UPGRADE_ABILITY_ID, true)
        endif
        set owner = null
    endfunction

    function StarfallOnLostScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitDisableAbility(owner, STARFALL_UPGRADE_ABILITY_ID, true)
        set owner = null
    endfunction

endscope
