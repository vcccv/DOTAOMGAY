
library GroupUtils

    globals
        group ENUM_GROUP = CreateGroup()
        private real areaX = 0.
        private real areaY = 0.
        private real areaRadius = 0.
    endglobals

    private function InArea takes nothing returns boolean
        return IsUnitInRangeXY(GetFilterUnit(), areaX, areaY, areaRadius)
    endfunction

    // 原生枚举按单位中心粗筛。先判碰撞边缘，再执行调用方过滤器（可能计数、随机或施加效果）。
    function GroupEnumUnitsInArea takes group result, real x, real y, real radius, boolexpr predicate returns nothing
        local real oldX = areaX
        local real oldY = areaY
        local real oldRadius = areaRadius
        local boolexpr combined
        set areaX = x
        set areaY = y
        set areaRadius = radius
        if predicate == null then
            call GroupEnumUnitsInRange(result, x, y, radius + MAX_UNIT_COLLISION, Condition(function InArea))
        else
            set combined = And(Condition(function InArea), predicate)
            call GroupEnumUnitsInRange(result, x, y, radius + MAX_UNIT_COLLISION, combined)
            call DestroyBoolExpr(combined)
            set combined = null
        endif
        // 过滤器可能同步触发另一次枚举，返回时恢复外层的圆心和半径。
        set areaX = oldX
        set areaY = oldY
        set areaRadius = oldRadius
    endfunction
   
    function GroupGetSize takes group whichGroup returns integer
        return MHGroup_GetSize(whichGroup)
    endfunction

    function GroupUnitAt takes group whichGroup, integer index returns unit
        return MHGroup_GetUnit(whichGroup, index)
    endfunction

    function GroupAddGroupFast takes group whichGroup, group addGroup returns nothing
        call MHGroup_AddGroup(addGroup, whichGroup)
    endfunction
    function GroupRemoveGroupFast takes group whichGroup, group removeGroup returns nothing
        call MHGroup_RemoveGroup(removeGroup, whichGroup)
    endfunction

endlibrary
