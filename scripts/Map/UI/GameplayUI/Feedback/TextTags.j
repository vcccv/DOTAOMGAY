function AQX takes string s, real durtaion, unit u, real ILX, real IMX, integer r, integer g, integer b, integer a returns nothing
	local texttag tt = CreateTextTag()
	call SetTextTagText(tt, s, ILX)
	call SetTextTagPosUnit(tt, u, IMX)
	call SetTextTagColor(tt, r, g, b, a)
	call SetTextTagVelocity(tt, 0, .0355)
	call SetTextTagFadepoint(tt, 2)
	call SetTextTagPermanent(tt, false)
	call SetTextTagLifespan(tt, durtaion)
	if IsPlayerObserverEx(LocalPlayer) then
		call SetTextTagVisibility(tt, true)
	else
		call SetTextTagVisibility(tt, false)
	endif
	set tt = null
endfunction
function CommonTextTag takes string ATX, real EHX, unit AUX, real AWX, integer r, integer g, integer b, integer a returns nothing
	local texttag tt = CreateTextTag()
	call SetTextTagText(tt, ATX, AWX)
	call SetTextTagPosUnit(tt, AUX, 64)
	call SetTextTagColor(tt, r, g, b, a)
	call SetTextTagVelocity(tt, 0, .0355)
	call SetTextTagFadepoint(tt, 2)
	call SetTextTagPermanent(tt, false)
	call SetTextTagLifespan(tt, EHX)
	call SetTextTagVisibility(tt, IsUnitVisibleToPlayer(AUX, LocalPlayer) or IsPlayerObserverEx(LocalPlayer))
	set tt = null
endfunction
function AYX takes player p, string ATX, real EHX, unit AUX, real AWX, integer r, integer g, integer b, integer a returns nothing
	local texttag tt = CreateTextTag()
	call SetTextTagText(tt, ATX, AWX)
	call SetTextTagPosUnit(tt, AUX, 64)
	call SetTextTagColor(tt, r, g, b, a)
	call SetTextTagVelocity(tt, 0, .0355)
	call SetTextTagFadepoint(tt, 2)
	call SetTextTagPermanent(tt, false)
	call SetTextTagLifespan(tt, EHX)
	call SetTextTagVisibility(tt, IsPlayerAlly(LocalPlayer, p) or IsPlayerObserverEx(LocalPlayer))
	set tt = null
endfunction
