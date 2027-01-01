scope BerserkersRage

    globals
        private constant integer HY_KEY_CASTER = 2
    endglobals

    private function IsMeleeForm takes unit caster returns boolean
        local integer unitTypeId = GetUnitTypeId(caster)
        return unitTypeId == 'QTW3' or unitTypeId == 'N017' or unitTypeId == 'N02B' or unitTypeId == 'QTW2'
    endfunction

    private function OnSyncBashLevel takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        call SetUnitAbilityLevel(caster, 'A09E', GetUnitAbilityLevel(caster, 'A0BE'))
        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)
        set tm = null
        set caster = null
    endfunction

    function BerserkersRageOnSpellEffect takes nothing returns nothing
        local timer tm
        local unit caster = GetTriggerUnit()
        if IsMeleeForm(caster) == false then
            set tm = CreateTimer()
            call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_CASTER, caster)
            call TimerStart(tm, 0, false, function OnSyncBashLevel)
            set tm = null
        endif
        set caster = null
    endfunction

endscope
