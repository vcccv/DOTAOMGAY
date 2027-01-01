function GetHeroRevivalPointX takes unit trigUnit returns real
	local real x
	if IsPlayerSentinel(GetOwningPlayer(trigUnit)) then
		set x = GetRectCenterX(gg_rct_SentinelRevivalPoint)
	else
		set x = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
	endif
	return x
endfunction
function GetHeroRevivalPointY takes unit trigUnit returns real
	local real y
	if IsPlayerSentinel(GetOwningPlayer(trigUnit)) then
		set y = GetRectCenterY(gg_rct_SentinelRevivalPoint)
	else
		set y = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
	endif
	return y
endfunction
