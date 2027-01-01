scope NaturesCall

    globals
        private constant integer HY_KEY_TREE = 0

        private integer enumSpawned
        private integer enumMaxTrees
        private real enumCenterX
        private real enumCenterY
        private boolean enumIsDummy = false
    endglobals

    private function SpawnTreant takes unit caster, real x, real y returns nothing
        local unit treant = CreateUnit(GetOwningPlayer(caster), 'efon', x, y, 0)
        call UnitApplyTimedLife(treant, 'BEfn', 60)
        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\NightElf\\EntBirthTarget\\EntBirthTarget.mdl", treant, "origin"))
        call SetUnitFlyHeight(treant, 0, 0)
        set treant = null
    endfunction

    private function OnTreeMarkExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local destructable tree = LoadDestructableHandle(HY, GetHandleId(tm), HY_KEY_TREE)
        call RemoveSavedBoolean(ObjectHashTable, GetHandleId(tree), '0FON')
        call PauseTimer(tm)
        call DestroyTimer(tm)
        set tree = null
        set tm = null
    endfunction

    private function MarkTreeUsed takes destructable tree returns nothing
        local timer tm = CreateTimer()
        call SaveBoolean(ObjectHashTable, GetHandleId(tree), '0FON', true)
        call SaveDestructableHandle(HY, GetHandleId(tm), HY_KEY_TREE, tree)
        call TimerStart(tm, 5, false, function OnTreeMarkExpired)
        set tm = null
    endfunction

    private function OnEnumTree takes nothing returns nothing
        if (IsTreeDestructable(GetEnumDestructable()) or GetDestructableTypeId(GetEnumDestructable()) == 'B005') and enumSpawned <= enumMaxTrees and (GetDestructableLife(GetEnumDestructable()) > 0 or (enumIsDummy and LoadBoolean(ObjectHashTable, GetHandleId(GetEnumDestructable()), '0FON'))) then
            set enumSpawned = enumSpawned + 1
            call SpawnTreant(GetTriggerUnit(), enumCenterX, enumCenterY)
            if not enumIsDummy then
                call MarkTreeUsed(GetEnumDestructable())
                call KillDestructable(GetEnumDestructable())
            endif
        elseif enumSpawned > enumMaxTrees then
            call KillDestructable(GetEnumDestructable())
        endif
    endfunction

    function NaturesCallOnSpellEffect takes nothing returns nothing
        local integer level = GetUnitAbilityLevel(GetTriggerUnit(), 'A333')
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real radius = 75 + 75 * level + 25
        local rect areaRect = Rect(x - radius, y - radius, x + radius, y + radius)
        set enumCenterX = x
        set enumCenterY = y
        set enumIsDummy = GetUnitTypeId(GetTriggerUnit()) == 'e00E'
        set enumSpawned = 0
        set enumMaxTrees = level
        call EnumDestructablesInRect(areaRect, null, function OnEnumTree)
        call RemoveRect(areaRect)
        set enumIsDummy = false
        set areaRect = null
    endfunction

endscope
