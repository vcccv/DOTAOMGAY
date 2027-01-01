scope Teleportation

    function TeleportationOnSpellFinish takes nothing returns nothing
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        if IsPlayerAlly(LocalPlayer, GetOwningPlayer(GetTriggerUnit())) then
            call PingMinimapEx(x, y, 3, 255, 255, 255, false)
        endif
        call DestroyEffect(AddSpecialEffect("war3mapImported\\FurionTeleportTarget.mdx", x, y))
        call DestroyEffect(AddSpecialEffect("war3mapImported\\FurionTeleportTarget.mdx", GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit())))
    endfunction

endscope
