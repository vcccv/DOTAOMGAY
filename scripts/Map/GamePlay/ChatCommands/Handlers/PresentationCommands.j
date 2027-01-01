function TMO takes nothing returns nothing
	local real r = S2R(SubString(GetEventPlayerChatString(), 5, 15))
	call SetCameraFieldForPlayer(GetTriggerPlayer(), CAMERA_FIELD_FARZ, 100000000, 0)
	if r <= 0 then
		call SetCameraFieldForPlayer(GetTriggerPlayer(), CAMERA_FIELD_TARGET_DISTANCE, 1650, 0)
		call SaveReal(OtherHashTable, GetHandleId(GetTriggerPlayer()),'CAMD', 1650)
		call InterfaceErrorForPlayer(GetTriggerPlayer(), "不正确的参数，镜头调整至默认值。")
	elseif r > 0 and r < 3 then
		call SetCameraFieldForPlayer(GetTriggerPlayer(), CAMERA_FIELD_TARGET_DISTANCE, 1650* r, 0)
		call SaveReal(OtherHashTable, GetHandleId(GetTriggerPlayer()),'CAMD', 1650* r)
	elseif r >= 600 and r <= 4500 then
		call SetCameraFieldForPlayer(GetTriggerPlayer(), CAMERA_FIELD_TARGET_DISTANCE, r, 0)
		call SaveReal(OtherHashTable, GetHandleId(GetTriggerPlayer()),'CAMD', r)
	else
		call InterfaceErrorForPlayer(GetTriggerPlayer(), "参数不能低于600或高于4500。")
	endif
endfunction

function Y7O takes nothing returns nothing
	local integer a = S2I(SubString(GetEventPlayerChatString(), 10, StringLength(GetEventPlayerChatString())))
	local integer pid = GetPlayerId(GetTriggerPlayer())
	set FZV[pid] = FZV[pid] + 1
	if FZV[pid]> 10 then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, DisplayTextDuration[LocalPlayerId], GetObjectName('n0DQ'))
		return
	endif
	if a < 1 or a > 8 then
		set a = GetRandomInt(1, 8)
	endif
	if a == 1 then
		call DisplayTimedTextToAllPlayer(AllPlayerForce, 5, PlayerColorHex[GetPlayerId(GetTriggerPlayer())] +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + "|r's never gonna give you up")
	elseif a == 2 then
		call DisplayTimedTextToAllPlayer(AllPlayerForce, 5, PlayerColorHex[GetPlayerId(GetTriggerPlayer())] +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + "|r's never gonna let you down")
	elseif a == 3 then
		call DisplayTimedTextToAllPlayer(AllPlayerForce, 5, PlayerColorHex[GetPlayerId(GetTriggerPlayer())] +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + "|r's never gonna run around")
	elseif a == 4 then
		call DisplayTimedTextToAllPlayer(AllPlayerForce, 5, PlayerColorHex[GetPlayerId(GetTriggerPlayer())] +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + "|r's never gonna desert you")
	elseif a == 5 then
		call DisplayTimedTextToAllPlayer(AllPlayerForce, 5, PlayerColorHex[GetPlayerId(GetTriggerPlayer())] +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + "|r's never gonna make you cry")
	elseif a == 6 then
		call DisplayTimedTextToAllPlayer(AllPlayerForce, 5, PlayerColorHex[GetPlayerId(GetTriggerPlayer())] +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + "|r's never gonna say goodbye")
	elseif a == 7 then
		call DisplayTimedTextToAllPlayer(AllPlayerForce, 5, PlayerColorHex[GetPlayerId(GetTriggerPlayer())] +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + "|r's never gonna tell a lie")
	elseif a == 8 then
		call DisplayTimedTextToAllPlayer(AllPlayerForce, 5, PlayerColorHex[GetPlayerId(GetTriggerPlayer())] +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + "|r's never gonna hurt you")
	endif
endfunction

function V7R takes nothing returns boolean
	local integer x = GetRandomInt(1, 4)
	if x == 1 then
		set WeatherRandom = WeatherSnow
	elseif x == 2 then
		set WeatherRandom = WeatherRain
	elseif x == 3 then
		set WeatherRandom = WeatherMoonlight
	elseif x == 4 then
		set WeatherRandom = WeatherWind
	endif
	if F9V[LocalPlayerId] then
		call EnableWeatherEffect(WeatherSnow, false)
		call EnableWeatherEffect(WeatherRain, false)
		call EnableWeatherEffect(WeatherMoonlight, false)
		call EnableWeatherEffect(WeatherWind, false)
		call EnableWeatherEffect(WeatherRandom, true)
	endif
	return false
endfunction
function V8R takes nothing returns nothing
	local integer x = GetRandomInt(1, 4)
	local trigger t = CreateTrigger()
	call TriggerRegisterTimerEvent(t, 300, true)
	call TriggerAddCondition(t, Condition(function V7R))
	set F9V[GetPlayerId(SentinelPlayers[1])] = false
	set F9V[GetPlayerId(SentinelPlayers[2])] = false
	set F9V[GetPlayerId(SentinelPlayers[3])] = false
	set F9V[GetPlayerId(SentinelPlayers[4])] = false
	set F9V[GetPlayerId(SentinelPlayers[5])] = false
	set F9V[GetPlayerId(ScourgePlayers[1])] = false
	set F9V[GetPlayerId(ScourgePlayers[2])] = false
	set F9V[GetPlayerId(ScourgePlayers[3])] = false
	set F9V[GetPlayerId(ScourgePlayers[4])] = false
	set F9V[GetPlayerId(ScourgePlayers[5])] = false
	if GameHasObservers then
		set F9V[GetPlayerId(ObserverPlayer1)] = false
		set F9V[GetPlayerId(ObserverPlayer2)] = false
	endif
	if x == 1 then
		set WeatherRandom = WeatherSnow
	elseif x == 2 then
		set WeatherRandom = WeatherRain
	elseif x == 3 then
		set WeatherRandom = WeatherMoonlight
	elseif x == 4 then
		set WeatherRandom = WeatherWind
	endif
	set t = null
endfunction
function V9R takes nothing returns nothing
	local string EVR = StringCase(GetEventPlayerChatString(), false)
	if F7V then
		set F7V = false
		call V8R()
	endif
	if EVR != "-weather random" then
		set F9V[GetPlayerId(GetTriggerPlayer())] = false
	else
		set F9V[GetPlayerId(GetTriggerPlayer())] = true
	endif
	if LocalPlayer== GetTriggerPlayer() then
		call EnableWeatherEffect(WeatherSnow, false)
		call EnableWeatherEffect(WeatherRain, false)
		call EnableWeatherEffect(WeatherMoonlight, false)
		call EnableWeatherEffect(WeatherWind, false)
		if EVR == "-weather snow" then
			call EnableWeatherEffect(WeatherSnow, true)
		elseif EVR == "-weather rain" then
			call EnableWeatherEffect(WeatherRain, true)
		elseif EVR == "-weather moonlight" then
			call EnableWeatherEffect(WeatherMoonlight, true)
		elseif EVR == "-weather wind" then
			call EnableWeatherEffect(WeatherWind, true)
		elseif EVR == "-weather random" then
			call EnableWeatherEffect(WeatherRandom, true)
		endif
	endif
endfunction

function EQR takes string s returns nothing
	call StopMusic(true)
	call PlayMusic(s)
endfunction
function Y5O takes nothing returns nothing
	local string s = GetEventPlayerChatString()
	local integer X1X = GetRandomInt(1, GAV)
	if LocalPlayer== GetTriggerPlayer() then
		if s == "-music off"then
			call StopMusic(false)
		elseif s == "-music random"then
			call EQR(GIV[X1X])
		elseif s == "-music nightelf1"then
			call EQR(music_NightElf1)
		elseif s == "-music nightelf2"then
			call EQR(music_NightElf2)
		elseif s == "-music nightelf3"then
			call EQR(music_NightElf3)
		elseif s == "-music human1"then
			call EQR(music_Human1)
		elseif s == "-music human2"then
			call EQR(music_Human2)
		elseif s == "-music human3"then
			call EQR(music_Human3)
		elseif s == "-music orc1"then
			call EQR(music_Orc1)
		elseif s == "-music orc2"then
			call EQR(music_Orc2)
		elseif s == "-music orc3"then
			call EQR(music_Orc3)
		elseif s == "-music undead1"then
			call EQR(music_Undead1)
		elseif s == "-music undead2"then
			call EQR(music_Undead2)
		elseif s == "-music undead3"then
			call EQR(music_Undead3)
		elseif s == "-music other1"then
			call EQR(music_BloodElfTheme)
		elseif s == "-music other2"then
			call EQR(music_DarkAgents)
		elseif s == "-music other3"then
			call EQR(music_TragicConfrontation)
		elseif s == "-music other4"then
			call EQR(music_SadMystery)
		elseif s == "-music other5"then
			call EQR(music_IllidansTheme)
		elseif s == "-music other6"then
			call EQR(music_Tension)
		elseif s == "-music other7"then
			call EQR(music_ArthasTheme)
		elseif s == "-music other8"then
			call EQR(music_NightElfDefeat)
		elseif s == "-music other9"then
			call EQR(music_NightElfVictory)
		elseif s == "-music special"then
			call EQR(music_PH1)
		else
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n0CW') + " ")
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, "off, random, nightelf1, nightelf2, nightelf3, human1, human2, human3, orc1, orc2, orc3, undead1, undead2, undead3, other1, other2, other3, other4, other5, other6, other7, other8, other9, special")
		endif
	endif
endfunction
function ESR takes nothing returns boolean
	set GAV = GAV + 1
	set GIV[GAV] = music_NightElf1
	set GAV = GAV + 1
	set GIV[GAV] = music_NightElf2
	set GAV = GAV + 1
	set GIV[GAV] = music_NightElf3
	set GAV = GAV + 1
	set GIV[GAV] = music_Human1
	set GAV = GAV + 1
	set GIV[GAV] = music_Human2
	set GAV = GAV + 1
	set GIV[GAV] = music_Human3
	set GAV = GAV + 1
	set GIV[GAV] = music_Orc1
	set GAV = GAV + 1
	set GIV[GAV] = music_Orc2
	set GAV = GAV + 1
	set GIV[GAV] = music_Orc3
	set GAV = GAV + 1
	set GIV[GAV] = music_Undead1
	set GAV = GAV + 1
	set GIV[GAV] = music_Undead2
	set GAV = GAV + 1
	set GIV[GAV] = music_Undead3
	set GAV = GAV + 1
	set GIV[GAV] = music_BloodElfTheme
	set GAV = GAV + 1
	set GIV[GAV] = music_DarkAgents
	set GAV = GAV + 1
	set GIV[GAV] = music_TragicConfrontation
	set GAV = GAV + 1
	set GIV[GAV] = music_SadMystery
	set GAV = GAV + 1
	set GIV[GAV] = music_IllidansTheme
	set GAV = GAV + 1
	set GIV[GAV] = music_Tension
	set GAV = GAV + 1
	set GIV[GAV] = music_ArthasTheme
	set GAV = GAV + 1
	set GIV[GAV] = music_NightElfDefeat
	set GAV = GAV + 1
	set GIV[GAV] = music_NightElfVictory
	set GAV = GAV + 1
	set GIV[GAV] = music_PH1
	return false
endfunction
function ETR takes player p, integer r, integer g, integer b, integer a returns nothing
	if LocalPlayer== p then
		call SetWaterBaseColor(r, g, b, a)
	endif
endfunction
function EUR takes string s returns nothing
	local string EWR = ""
	local string EYR = ""
	local string EZR = ""
	local integer i = 0
	local integer H0X = StringLength(s)
	local integer E_R = 1
	loop
	exitwhen i > H0X
		if SubString(s, i, i + 1) == " "then
			set E_R = E_R + 1
		else
			if E_R == 1 then
				set EWR = EWR + SubString(s, i, i + 1)
			elseif E_R == 2 then
				set EYR = EYR + SubString(s, i, i + 1)
			else
				set EZR = EZR + SubString(s, i, i + 1)
			endif
		endif
		set i = i + 1
	endloop
	set GCV = S2I(EWR)
	set GDV = S2I(EYR)
	set GFV = S2I(EZR)
endfunction
function Y6O takes nothing returns nothing
	local string E0R = SubString(GetEventPlayerChatString(), 7, StringLength(GetEventPlayerChatString()))
	local player p = GetTriggerPlayer()
	local integer r
	local integer g
	local integer b
	set GBV[GetPlayerId(p)] = true
	if E0R == "red"then
		call ETR(p, 255, 0, 0, 255)
	elseif E0R == "blue"then
		call ETR(p, 0, 0, 255, 255)
	elseif E0R == "green"then
		call ETR(p, 0, 255, 0, 255)
	elseif E0R == "default"then
		call ETR(p, 0, 0, 255, 255)
	elseif E0R == "random"then
		set r = GetRandomInt(0, 255)
		set g = GetRandomInt(0, 255)
		set b = GetRandomInt(0, 255)
		call ETR(p, r, g, b, 255)
		call DisplayTimedTextToPlayer(p, 0, 0, 5, GetObjectName('n0HD') + " r=" + I2S(r) + " g=" + I2S(g) + " b=" + I2S(b))
	else
		call EUR(E0R)
		set r = GCV
		set g = GDV
		set b = GFV
		if r == 0 and g == 0 and b == 0 and E0R != "0 0 0"then
			return
		endif
		if r >= 0 and r <= 255 and g >= 0 and g <= 255 and b >= 0 and b <= 255 then
			call ETR(p, r, g, b, 255)
		endif
	endif
	set p = null
endfunction
