function GDO takes boolean GFO returns nothing
	local unit u
	local string s1
	local string s2
	if GFO then
		set s1 = "stand work alternate"
		set s2 = "stand work"
	else
		set s1 = "stand alternate"
		set s2 = "stand"
	endif
	if IsUnitDeath(SentinelTopMeleeRaxUnit) == false then
		call SetUnitAnimation(SentinelTopMeleeRaxUnit, s1)
	endif
	if IsUnitDeath(SentinelMidMeleeRaxUnit) == false then
		call SetUnitAnimation(SentinelMidMeleeRaxUnit, s1)
	endif
	if IsUnitDeath(SentinelBotMeleeRaxUnit) == false then
		call SetUnitAnimation(SentinelBotMeleeRaxUnit, s1)
	endif
	if IsUnitDeath(SentinelTopRangedRaxUnit) == false then
		call SetUnitAnimation(SentinelTopRangedRaxUnit, s1)
	endif
	if IsUnitDeath(SentinelMidRangedRaxUnit) == false then
		call SetUnitAnimation(SentinelMidRangedRaxUnit, s1)
	endif
	if IsUnitDeath(SentinelBotRangedRaxUnit) == false then
		call SetUnitAnimation(SentinelBotRangedRaxUnit, s1)
	endif
	if IsUnitDeath(ScourgeTopMeleeRaxUnit) == false then
		call SetUnitAnimation(ScourgeTopMeleeRaxUnit, s2)
	endif
	if IsUnitDeath(ScourgeMidMeleeRaxUnit) == false then
		call SetUnitAnimation(ScourgeMidMeleeRaxUnit, s2)
	endif
	if IsUnitDeath(ScourgeBotMeleeRaxUnit) == false then
		call SetUnitAnimation(ScourgeBotMeleeRaxUnit, s2)
	endif
	if IsUnitDeath(ScourgeTopRangedRaxUnit) == false then
		call SetUnitAnimation(ScourgeTopRangedRaxUnit, s2)
	endif
	if IsUnitDeath(ScourgeMidRangedRaxUnit) == false then
		call SetUnitAnimation(ScourgeMidRangedRaxUnit, s2)
	endif
	if IsUnitDeath(ScourgeBotRangedRaxUnit) == false then
		call SetUnitAnimation(ScourgeBotRangedRaxUnit, s2)
	endif
	set u = null
endfunction
function GGO takes nothing returns boolean
	call GDO(true)
	return false
endfunction
