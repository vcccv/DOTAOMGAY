scope IcePathSkill

    //***************************************************************************
    //*
    //*  冰封路径
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ICE_PATH = GetHeroSKillIndexBySlot(HERO_INDEX_TWIN_HEAD_DRAGON, 2)
    endglobals

    struct IcePath extends array
        // 每个路径节点的间距与刷新周期
        #define TWIN_HEAD_DRAGON_ICE_PATH_INTERVAL 100.
        #define TWIN_HEAD_DRAGON_ICE_PATH_START 12.
        #define TWIN_HEAD_DRAGON_ICE_PATH_FRAME 0.02

        implement Alloc

        unit caster
        real damage
        real duration
        private integer elapsedTicks
        real maxDistance
        real pathDelay

        private integer maxPathCount
        private integer pathCount

        real radian
        real startX
        real startY
        real targetX
        real targetY

        private static key KEY

        private group hitGroup
        private trigger pathTrig
        private SimpleTick delayTick

        static method Create takes nothing returns thistype
            return thistype.allocate()
        endmethod

        private method CheckHits takes real remaining returns nothing
            local group g = AllocationGroup(49)
            local unit first
            local player ownerPlayer = GetOwningPlayer(this.caster)
            call LineSegment.EnumUnitsEx(g, this.startX, this.startY, this.targetX, this.targetY, 150., true, null)

            loop
                set first = FirstOfGroup(g)
                exitwhen first == null
                call GroupRemoveUnit(g, first)

                if IsAliveNotStrucNotWard(first) and IsUnitEnemy(first, ownerPlayer) and not IsUnitMagicImmune(first) and not IsUnitInGroup(first, this.hitGroup) then
                    call GroupAddUnit(this.hitGroup, first)
                    call CommonUnitAddStun(first, remaining, false)
                    call UnitDamageTargetEx(this.caster, first, 1, this.damage)
                    call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Undead\\FreezingBreath\\FreezingBreathMissile.mdl", GetUnitX(first), GetUnitY(first)))
                endif
            endloop

            call DeallocateGroup(g)

            set g = null
            set first = null
            set ownerPlayer = null
        endmethod

        private static method OnIcePathUpdate takes nothing returns nothing
            local thistype this = SimpleTick.GetExpired().data
            local integer i
            local TableArray table
            local real remaining

            set this.elapsedTicks = this.elapsedTicks + 1
            set remaining = this.duration - this.elapsedTicks * TWIN_HEAD_DRAGON_ICE_PATH_FRAME
            if remaining > .0001 then
                call this.CheckHits(remaining)
            else
                set i = 1
                set table = this.delayTick.GetTable()
                loop
                    exitwhen i > this.maxPathCount
                    call DestroyEffect(table[this.delayTick].effect[i])
                    call DestroyUbersplat(table[this.delayTick].ubersplat[JASS_MAX_ARRAY_SIZE + i])
                    set i = i + 1
                endloop

                call DeallocateGroup(this.hitGroup)
                call this.delayTick.Destroy()
                set this.caster = null
                set this.hitGroup = null
                set this.pathTrig = null
                call this.deallocate()
            endif
        endmethod

        private method CreateIcePath takes nothing returns nothing
            local TableArray table = this.delayTick.GetTable()
            local ubersplat ub
            local integer nodeIndex = this.pathCount + 1
            local real distance = RMinBJ(this.maxDistance, TWIN_HEAD_DRAGON_ICE_PATH_START + this.pathCount * TWIN_HEAD_DRAGON_ICE_PATH_INTERVAL)

            set this.pathCount = nodeIndex
            set this.targetX = this.startX + distance * Cos(this.radian)
            set this.targetY = this.startY + distance * Sin(this.radian)
            set ub = CreateUbersplat(this.targetX, this.targetY, "IPTH", 255, 255, 255, 255, false, false)
            call SetUbersplatRenderAlways(ub, true)
            set table[this.delayTick].effect[nodeIndex] = AddSpecialEffect("effects\\IcePath.mdx", this.targetX, this.targetY)
            set table[this.delayTick].ubersplat[JASS_MAX_ARRAY_SIZE + nodeIndex] = ub
            set ub = null
        endmethod

        private static method OnUpdatePath takes nothing returns boolean
            local thistype this = Table[thistype.KEY][GetHandleId(GetTriggeringTrigger())]
            if this.pathCount < this.maxPathCount - 1 then
                call this.CreateIcePath()
            endif
            return false
        endmethod

        private static method OnDelayEnd takes nothing returns nothing
            local thistype this = SimpleTick.GetExpired().data
            call Table[thistype.KEY].remove(GetHandleId(this.pathTrig))
            call DestroyTrigger(this.pathTrig)
            set this.pathTrig = null
            // 末节点由成型事件补齐，避免两个计时器同帧到期时少铺一段。
            loop
                exitwhen this.pathCount >= this.maxPathCount
                call this.CreateIcePath()
            endloop
            set this.elapsedTicks = 0
            call this.CheckHits(this.duration)
            call this.delayTick.Start(TWIN_HEAD_DRAGON_ICE_PATH_FRAME, true, function thistype.OnIcePathUpdate)
        endmethod

        method Launch takes nothing returns nothing
            local real timeout

            set this.maxPathCount = R2I((this.maxDistance - TWIN_HEAD_DRAGON_ICE_PATH_START) / TWIN_HEAD_DRAGON_ICE_PATH_INTERVAL) + 2
            set timeout = this.pathDelay / ((this.maxPathCount - 1) * 1.)

            set this.pathCount = 0
            set this.pathTrig = CreateTrigger()
            set Table[thistype.KEY][GetHandleId(this.pathTrig)] = this
            call TriggerAddCondition(this.pathTrig, Condition(function thistype.OnUpdatePath))
            call TriggerRegisterTimerEvent(this.pathTrig, timeout, true)

            set this.delayTick = SimpleTick.Create(this)
            call this.delayTick.Start(this.pathDelay, false, function thistype.OnDelayEnd)

            call this.CreateIcePath()
            set this.hitGroup = AllocationGroup(120)
        endmethod
    endstruct

    // 0.5 秒内按 maxDistance 铺完路径节点，成型后进入周期冻结检测
    function IcePathOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local real angleDeg = AngleBetweenXY(x, y, GetSpellTargetX(), GetSpellTargetY())
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real maxDistance = 1300. + GetUnitCastRangeBonus(caster)
        local IcePath ip = IcePath.Create()

        set ip.caster = caster
        set ip.startX = x
        set ip.startY = y
        set ip.duration = 1.3 + 0.3 * level
        set ip.maxDistance = maxDistance
        set ip.pathDelay = 0.5
        set ip.damage = 50.
        set ip.radian = angleDeg * bj_DEGTORAD
        call ip.Launch()

        set caster = null
    endfunction

endscope
