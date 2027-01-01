scope SkeletonWalk

    globals
        private constant integer HY_KEY_CASTER = 0
    endglobals

    private function OnApplyWindWalk takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        call L6X(LoadUnitHandle(HY, h, HY_KEY_CASTER))
        call UZV(LoadUnitHandle(HY, h, HY_KEY_CASTER), 'I0TH') // 通过吃书来让单位有2个疾风步技能 不知道为什么用意
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)
        set tm = null
    endfunction

    function SkeletonWalkOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, GetTriggerUnit())
        call TimerStart(tm, 0, false, function OnApplyWindWalk)
        set tm = null
    endfunction

endscope
