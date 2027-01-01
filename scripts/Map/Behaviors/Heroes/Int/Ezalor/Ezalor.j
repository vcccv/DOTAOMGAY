scope Ezalor

    globals
        constant integer HERO_INDEX_EZALOR = 16
    endglobals

    function IsUnitInSpiritForm takes unit u returns boolean
        local integer formId = GetUnitTypeId(u)
        return formId == 'H06X' or formId == 'H06Y' or formId == 'H06W'
    endfunction

endscope
