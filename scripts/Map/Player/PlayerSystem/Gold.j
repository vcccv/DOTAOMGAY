function AddPlayerResourceGold takes player p, integer goldBonus returns integer
	if LoadReal(OtherHashTable, GetHandleId(p), 25)> GetGameTime() then
		set goldBonus = R2I(goldBonus * .4)
	endif
	call SetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD, goldBonus + GetPlayerState(p, PLAYER_STATE_RESOURCE_GOLD))
	return goldBonus
endfunction

function GivePlayerGoldBonus takes player whichPlayer, integer goldBonus returns nothing
	local texttag t
	if goldBonus > 0 then
		set goldBonus = AddPlayerResourceGold(whichPlayer, goldBonus)
		set t = CreateTextTag()
		call SetTextTagText(t, "+" + I2S(goldBonus), .025)
		call SetTextTagPosUnit(t, PlayerHeroes[GetPlayerId(whichPlayer)], 0)
		call SetTextTagColor(t, 255, 220, 0, 255)
		call SetTextTagVelocity(t, 0, .03)
		call SetTextTagVisibility(t, LocalPlayer == whichPlayer)
		call SetTextTagFadepoint(t, 2)
		call SetTextTagLifespan(t, 3)
		call SetTextTagPermanent(t, false)
		set t = null
	endif
endfunction
function AddPlayerReliableGold takes player p, integer goldBonus returns nothing
	call GivePlayerGoldBonus(p, goldBonus)
	set PlayersReliableGold[GetPlayerId(p)] = PlayersReliableGold[GetPlayerId(p)] + goldBonus // EUV = 可靠金钱？
endfunction
function AddReliableGoldToTeam takes integer team, integer goldBonus returns nothing
	if team == 0 then
		call AddPlayerReliableGold(SentinelPlayers[1], goldBonus)
		call AddPlayerReliableGold(SentinelPlayers[2], goldBonus)
		call AddPlayerReliableGold(SentinelPlayers[3], goldBonus)
		call AddPlayerReliableGold(SentinelPlayers[4], goldBonus)
		call AddPlayerReliableGold(SentinelPlayers[5], goldBonus)
	else
		call AddPlayerReliableGold(ScourgePlayers[1], goldBonus)
		call AddPlayerReliableGold(ScourgePlayers[2], goldBonus)
		call AddPlayerReliableGold(ScourgePlayers[3], goldBonus)
		call AddPlayerReliableGold(ScourgePlayers[4], goldBonus)
		call AddPlayerReliableGold(ScourgePlayers[5], goldBonus)
	endif
endfunction
function RaxDeathGoldBouns takes unit u, boolean ranged returns nothing
	local integer goldBonus
	if ranged then
		set goldBonus = 225
	else
		set goldBonus = 275
	endif
	if IsUnitAlly(GetDyingUnit(), GetOwningPlayer(u)) then
		set goldBonus = goldBonus / 2
	endif
	if GetOwningPlayer(GetDyingUnit()) == ScourgePlayers[0] then
		call AddReliableGoldToTeam(0, goldBonus)
	else
		call AddReliableGoldToTeam(1, goldBonus)
	endif
endfunction

// 玩家p给单位u提供不可靠金钱
// 钱加给玩家p 特效创给单位u 其实玩家p变量不太需要只用传个单位就完了
function PlayerAddUnitUnreliableGold takes player p, unit u, integer g returns nothing
	local texttag t
	local string s = ""
	local boolean b = LocalPlayer== p
	local boolean bb = IsPlayerObserverEx(LocalPlayer)
	set g = AddPlayerResourceGold(p, g)
	set t = CreateTextTag()
	if GetHandleId(t)> 0 then
		call SetTextTagText(t, "+" + I2S(g), .025)
		call SetTextTagPosUnit(t, u,-0.4)
		if bb then
			call SetTextTagColorBJ(t, VQV[GetPlayerId(p)], VSV[GetPlayerId(p)], VTV[GetPlayerId(p)], 15)
		else
			call SetTextTagColor(t, 255, 220, 0, 255)
		endif
		call SetTextTagVelocity(t, 0, .03)
		call SetTextTagVisibility(t, b)
		call SetTextTagFadepoint(t, 2)
		call SetTextTagLifespan(t, 3)
		call SetTextTagPermanent(t, false)
	else
		call DestroyTextTag(t)
	endif
	if b or bb then
		set s = "UI\\Feedback\\GoldCredit\\GoldCredit.mdl"
	endif
	call DestroyEffect(AddSpecialEffectTarget(s, u, "overhead"))
	set t = null
endfunction

function B8X takes player p, integer goldBonus, unit u returns nothing
	local texttag t = CreateTextTag()
	local string s = "UI\\Feedback\\GoldCredit\\GoldCredit.mdl"
	set goldBonus = AddPlayerResourceGold(p, goldBonus)
	call SetTextTagText(t, "+" + I2S(goldBonus), .025)
	call SetTextTagPosUnit(t, u, 0)
	call SetTextTagColor(t, 255, 220, 0, 255)
	call SetTextTagVelocity(t, 0, .03)
	if LocalPlayer!= p then
		set s = ""
	endif
	call SetTextTagVisibility(t, LocalPlayer== p)
	if GetWidgetLife(u)> .5 then
		call DestroyEffect(AddSpecialEffectTarget(s, u, "overhead"))
	endif
	call SetTextTagFadepoint(t, 2)
	call SetTextTagLifespan(t, 3)
	call SetTextTagPermanent(t, false)
	set t = null
endfunction
