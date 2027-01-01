globals
	string array HerosIconFilePath
endglobals
function SaveHeroModelData takes integer id, integer heroId, integer KLX, integer cmid, string Z4A, real Z5A returns nothing
	set HeroListTypeId[id] = heroId
	set RX[id] = KLX
	if heroId > 0 then
		set HerosIconFilePath[id] = GetAbilitySoundById(heroId, SOUND_TYPE_EFFECT_LOOPED)
	endif
	call SaveUnitVictoryAnimation(heroId, Z4A)
	call SaveHeroModelScale(heroId, Z5A, KLX)
	if IsUnitIdType(heroId, UNIT_TYPE_MELEE_ATTACKER) then
		set MeleeHeroMax = MeleeHeroMax + 1
		set MeleeHeroList[MeleeHeroMax] = heroId
	else
		set RangeHeroMax = RangeHeroMax + 1
		set RangeHeroList[RangeHeroMax] = heroId
	endif
endfunction

function SaveHerosData takes nothing returns nothing
	call SaveHeroModelData(1,'Hvwd','h03Z','n09U', "stand 4", 1.35)
	call SaveHeroModelData(2,'Hmbr','h040','n09A', "attack slam alternate", 1.30)
	call SaveHeroModelData(3,'Emoo','h041','n099', "stand 4", 1.)
	call SaveHeroModelData(4,'O00P','h042','n098', "stand 2", 1.)
	call SaveHeroModelData(5,'Hjai','h043','n09W', "stand victory", 1.)
	call SaveHeroModelData(6,'H001','h044','n096', "spell", 1.)
	call SaveHeroModelData(7,'HC49','h045','n09P', "spell", 1.)
	call SaveHeroModelData(8,'Otch','h046','n09D', "attack slam", 1.1)
	call SaveHeroModelData(9,'HC92','h047','n09X', "stand 4", 1.)
	call SaveHeroModelData(10,'N01O','h048','n09Y', "spell slam", 1.)
	call SaveHeroModelScale('N013', 1.0, 0)
	call SaveHeroModelScale('N014', 1.05, 0)
	call SaveHeroModelScale('N015', 1.1, 0)
	call SaveHeroModelScale('n004', 0.9, 0)
	call SaveHeroModelScale('n018', 0.95, 0)
	call SaveHeroModelScale('n01C', 1, 0)
	call SaveHeroModelScale('n01G', 1.050, 0)
	call SaveHeroModelData(11,'H004','h049','n09Z', "stand victory", 1.2)
	call SaveHeroModelData(12,'Nbbc','h04A','n0A5', "stand victory", 1.)
	call SaveHeroModelData(13,'N01A','h04B','n097', "stand ready", 1.)
	call SaveHeroModelData(14,'Hamg','h04C','n09F', "stand 3", .72)
	call SaveHeroModelData(15,'O015','h07P','n0GC', "stand victory", 1.1)
	call SaveHeroModelData(16,'Hblm','h04E','n09G', "stand victory", 1.2)
	call SaveHeroModelScale('H06X', 1.2, 0)
	call SaveHeroModelScale('H06Y', 1.2, 0)
	call SaveHeroModelScale('H06W', 1.2, 0)
	call SaveHeroModelData(17,'Huth','h04F','n09V', "stand spell", 1.2)
	call SaveHeroModelData(18,'Hmkg','h04G','n0A1', "sleep", 1.4)
	call SaveHeroModelData(19,'Ntin','h04H','n0AA', "stand 2", 1.)
	call SaveHeroModelData(20,'Emns','h04I','n0A4', "spell", 1.2)
	call SaveHeroModelData(21,'Ogrh','h04J','n0A3', "stand victory", 1.)
	call SaveHeroModelData(22,'Ucrl','h04K','n0A7', "spell", .5)
	call SaveHeroModelScale('U01X', .5, 0)
	call SaveHeroModelData(23,'H00K','h04L','n0A9', "stand 2", 1.)
	call SaveHeroModelData(24,'H00A','h04M','n0AB', "spell chain lightning", 1.)
	call SaveHeroModelData(25,'E005','h04N','n0BE', "spell", 1.)
	call SaveHeroModelData(26,'Usyl','h04O','n0BD', "spell", 1.1)
	call SaveHeroModelData(27,'N016','h04P','n0A8', "stand 3", 1.25)
	call SaveHeroModelScale('N02B', 1.25, 0)
	call SaveHeroModelScale('QTW2', 1.25, 0)
	call SaveHeroModelScale('QTW3', 1.25, 0)
	call SaveHeroModelScale('N017', 1.25, 0)
	call SaveHeroModelData(28,'Orkn','h057','n094', "stand victory", 1.)
	call SaveHeroModelData(29,'O01F','h0CI','n0KS', "stand 3", 1.3)
	call SaveHeroModelData(30,'Npbm','h053','n0AO', "stand ready", 1.)
	call SaveHeroModelData(31,'H000','h04X','n0AN', "stand 3", 1.75)
	call SaveHeroModelData(32,'Naka','h052','n0AM', "stand var4", 1.2)
	call SaveHeroModelData(33,'Hlgr','h04V','n0AQ', "stand victory", 1.35)
	call SaveHeroModelScale('H00F', 1, 0)
	call SaveHeroModelScale('H00G', 1, 0)
	call SaveHeroModelScale('H00E', 1, 0)
	call JDX('H00G', 255, 255, 200)
	call JDX('H00F', 255, 255, 200)
	call JDX('H00G', 255, 200, 200)
	call SaveHeroModelData(34,'Edem','h04T','n0AR', "stand channel", 1.)
	call SaveHeroModelData(35,'Nbrn','h055','n0AL', "spell", 1.)
	call SaveHeroModelData(36,'Harf','h04Z','n0AS', "stand victory", 1.1)
	call SaveHeroModelData(37,'H00D','h04S','n0AK', "spell slam", 1.)
	call SaveHeroModelData(38,'E00P','h04R','n0AJ', "stand 3", 1.)
	call SaveHeroModelData(39,'N01I','h054','n0AI', "stand 2", 1.)
	call SaveHeroModelScale('N01J', 1, 0)
	call SaveHeroModelScale('N01H', 1, 0)
	call SaveHeroModelScale('N01T', 1, 0)
	// 炼金变身
	call SaveHeroModelScale('H600', 1, 0)
	call SaveHeroModelScale('H601', 1, 0)
	call SaveHeroModelScale('H602', 1, 0)
	call SaveHeroModelData(40,'N01V','h04W','n0AH', "stand ready", 1.)
	call SaveHeroModelData(41,'H00S','h04Q','n0AT', "spell", 1.)
	call SaveHeroModelData(42,'H00Q','h04Y','n0AG', "stand alternate 3", 1.15)
	call SaveHeroModelData(43,'E01Y','h058','n0AF', "stand victory", 1.2)
	call SaveHeroModelData(44,'N00B','h050','n0AE', "attack spell", 1.1)
	call SaveHeroModelData(45,'H00T','h051','n0AU', "Birth", 1.5)
	call SaveHeroModelData(46,'H06S','h06T','n0EE', "stand victory", 1.1)
	call SaveHeroModelData(47,'N0EG','h07A','n0EH', "stand victory", 1.1)
	call SaveHeroModelData(48,'E02N','h0CC','n0KN', "stand 3", 1.1)
	call SaveHeroModelScale('E02O', 1.1, 0)
	call SaveHeroModelData(49,'E02J','h0CD','n0KR', "stand 3", 1.1)
	call SaveHeroModelData(50,'E02I','h0C9','n0KK', "stand 3", 1.)
	call SaveHeroModelData(51,'E02F','h0C8','n0KM', "stand 3", 1.05)
	call SaveHeroModelData(52,'H008','h04U','n0AC', "stand", 1.65)
	call SaveHeroModelData(53,'E02X','h0CT','n0LK', "stand 3", 1.15)
	call SaveHeroModelData(54,'N0M0','h0DG','n0M1', "stand 3", 1.)
	call SaveHeroModelScale('N0MH', 1., 0)
	call SaveHeroModelData(55,'E02K','h0CA','n0KJ', "stand 3", 1.3)
	call SaveHeroModelData(56,'H0DO','h0DH','n0M6', "stand 3", 1.1)
	call SaveHeroModelData(57,'E032','h0EB','n0ME', "stand 3", 1.)
	set VWV = 57
	set VYV = 58
	call SaveHeroModelData(58,'U008','h05H','n0B3', "spell", 1.2)
	call SaveHeroModelScale('E015', 1, 0)
	call JDX(HeroListTypeId[58], 255, 75, 255)
	call SaveHeroModelData(59,'U006','h05I','n0B4', "walk", 1.36)
	call SaveHeroModelData(60,'Ewar','h05J','n0B5', "spell slam", 1.)
	call SaveHeroModelData(61,'H00V','h05K','n0B6', "stand ready", 1.)
	call SaveHeroModelScale('H08D', 1, 0)
	call SaveHeroModelScale('H08C', 1, 0)
	call SaveHeroModelScale('H084', 1, 0)
	call SaveHeroModelScale('H08B', 1, 0)
	call SaveHeroModelData(62,'Udre','h05L','n0B7', "spell slam", 1.)
	call SaveHeroModelData(63,'NC00','h05M','n0C0', "stand victory", 1.8)
	call JDX(HeroListTypeId[63], 100, 125, 100)
	call SaveHeroModelData(64,'UC42','h05N','n0BV', "stand victory", 1.1)
	call SaveHeroModelData(65,'U000','h05O','n0BU', "spell throw", .8)
	call SaveHeroModelData(66,'UC91','h05P','n0C1', "spell", 1.)
	call JDX(HeroListTypeId[66], 175, 75, 200)
	call SaveHeroModelData(67,'UC01','h05Q','n0C2', "spell slam", 1.3)
	call SaveHeroModelData(68,'E004','h05R','n0BW', "stand victory", 1.)
	call SaveHeroModelData(69,'EC45','h05S','n0BS', "spell slam", 1.3)
	call JDX(HeroListTypeId[69], 0, 255, 150)
	call SaveHeroModelData(70,'EC77','h05T','n0BR', "spell slam", 1.2)
	call JDX(HeroListTypeId[70], 75, 255, 25)
	call SaveHeroModelData(71,'E002','h05U','n0BY', "spell", 1.)
	call SaveHeroModelData(72,'U00C','h05V','n0BQ', "victory", 1.5)
	call JDX(HeroListTypeId[72], 100, 100, 100)
	call SaveHeroModelData(73,'H00H','h05W','n0BT', "stand ready", 1.)
	call SaveHeroModelData(74,'Ofar','h05X','n0BP', "attack slam", 1.)
	call SaveHeroModelData(75,'Oshd','h05Y','n0BO', "spell", 1.5)
	call JDX(HeroListTypeId[75], 150, 0, 150)
	call SaveHeroModelData(76,'U00E','h05Z','n0B8', "stand victory", 1.3)
	call SaveHeroModelData(77,'U00F','h060','n0C5', "stand 3", 1.)
	call SaveHeroModelData(78,'O00J','h061','n0C3', "stand ready", 1.2)
	call SaveHeroModelData(79,'Ubal','h062','n0BX', "attack", 1.)
	call JDX(HeroListTypeId[79], 255, 200, 200)
	call SaveHeroModelData(80,'Nfir','h063','n0BN', "stand channel", 1.15)
	call JDX(HeroListTypeId[80], 0, 0, 0)
	call SaveHeroModelData(81,'U00K','h064','n0C4', "attack 3", 1.)
	call SaveHeroModelData(82,'Opgh','h065','n0BM', "stand victory", 1.)
	call SaveHeroModelData(83,'Hvsh','h066','n0BZ', "stand victory", 1.25)
	call JDX(HeroListTypeId[83], 250, 150, 150)
	call SaveHeroModelData(84,'Udea','h067','n0BL', "stand ready", 1.)
	call SaveHeroModelData(85,'E01B','h068','n0B9', "stand ready", .8)
	call SaveHeroModelData(86,'E01A','h069','n0BK', "stand victory", 1.25)
	call SaveHeroModelData(87,'U00P','h06A','n0BA', "stand alternate 2", .85)
	call SaveHeroModelData(88,'E01C','h06C','n0BB', "spell", 1.5)
	call SaveHeroModelData(89,'H00I','h06D','n0BJ', "spell", 1.85)
	call SaveHeroModelScale('H00J', 1.4, 0)
	call SaveHeroModelData(90,'N01W','h06E','n0BI', "spell", 1.2)
	call SaveHeroModelData(91,'N00R','h06F','n0BC', "stand channel", .95)
	call SaveHeroModelData(92,'H00R','h06G','n0BH', "stand", 2.)
	call SaveHeroModelScale('H07I', 1.3, 0)
	call SaveHeroModelData(93,'H00N','h06H','n0BG', "spell", 1.15)
	call SaveHeroModelData(94,'KODO','ho0E', 0, "stand victory", 0.9)
	call SaveHeroModelData(95,'Uktl','h04D','n0A6', "stand", 1.5)
	call SaveHeroModelData(96,'O016','h07R','n0G9', "stand", 1.2)
	call SaveHeroModelScale('O017', 1.2, 0)
	call SaveHeroModelData(97,'N0HP','h0B0','n0HR', "stand", 1.2)
	// call SaveHeroModelScale('N0HP', 1.2, 0)
	call SaveHeroModelData(98,'H071','h072','n0EF', "stand 3", 1.25)
	call SaveHeroModelData(99,'Eevi','h056','n0AV', "spell channel", 1.)
	call SaveHeroModelScale('Eevm', 1.1, 0)
	call SaveHeroModelScale('E02V', 1.1, 0)
	call SaveHeroModelScale('E02W', 1.1, 0)
	call SaveHeroModelScale('E02U', 1.1, 0)
	call SaveHeroModelData( 100 ,'Ekee','h059','n0AW', "stand victory", 1.)
	call SaveHeroModelData(101,'E02H','h0CB','n0KL', "stand 3", 1.25)
	call SaveHeroModelData(102,'Ulic','h05A','n0AX', "stand channel", 1.3)
	call SaveHeroModelData(103,'UC76','h05B','n0AY', "spell wail", 1.35)
	call SaveHeroModelData(104,'UC18','h05C','n0AZ', "spell callstorm", 1.3)
	call JDX(HeroListTypeId[104], 50, 100, 255)
	call SaveHeroModelData( 105,'EC57','h05D','n0B0', "attack", 1.)
	call JDX(HeroListTypeId[ 105], 150, 200, 255)
	call SaveHeroModelData(106,'UC11','h05E','n0A2', "stand channel", 1.)
	call JDX(HeroListTypeId[106], 150, 150, 100)
	call SaveHeroModelData( 107,'UC60','h05F','n0B1', "stand victory", 1.)
	call JDX(HeroListTypeId[ 107], 150, 150, 150)
	call SaveHeroModelData(108,'U00A','h05G','n0B2', "stand victory", 1.05)
	call SaveHeroModelData(110,'N0MK','h0EF','n0ML', "stand victory", 1.5)
	call SaveHeroModelData(111,'N0MU','ho04', 0, "stand 3", 1.)
	call SaveHeroModelData(112,'N0MD','ho05', 0, "stand victory", 1.25)
	call SaveHeroModelData('q','H503','ho06', 0, "spell", 1.)
	call SaveHeroModelData(114,'H501','ho07', 0, "attack", 1.0)
	call SaveHeroModelData(115,'H502','ho08', 0, "spell channel", 1.)
	call SaveHeroModelData(116,'H00U','ho09', 0, "spell", 1.250)
	call SaveHeroModelData( 117,'H500','ho0A', 0, "attack", 1)
	call SaveHeroModelData( 118,'H504','ho0B', 0, "spell", 1.300)
	call SaveHeroModelData( 119,'H505','ho0C', 0, "sleep", 1.7)
	call SaveHeroModelData( 120,'H506','ho0D', 0, "spell", 1.200)
	call SaveHeroModelData( 121,'H507','ho0F', 0, "attack", 1.)

	// 冰龙变身
	call SaveHeroModelData(109,'N0M7','h0DW','n0M8', "stand victory", .9)
	call SaveHeroModelScale('N0MB', 1.1, 0)
	call SaveHeroModelScale('N0MC', 1.2, 0)
	call SaveHeroModelScale('N0MO', 1.3, 0)
	call SaveHeroModelScale('N0MA', 1.4, 0)

	set HeroTypeMaxCount = 121
	set V_V[1]='Nbrn'
	set V_V[2]='Edem'
	set V_V[3]='N016'
	set V_V[4]='Nbbc'
	set V_V[5]='Naka'
	set V_V[6]='O00P'
	set V_V[7]='Usyl'
	set V_V[8]='E005'
	set V_V[9]='N01O'
	set V_V[10]='HC92'
	set V_V[11]='Hvwd'
	set V_V[12]='HC49'
	set V_V[13]='Huth'
	set V_V[14]='Ogrh'
	set V_V[15]='U006'
	set V_V[16]='EC57'
	set V_V[17]='Eevi'
	set V_V[18]='Ubal'
	set V_V[19]='E004'
	set V_V[20]='EC77'
	set V_V[21]='Hvsh'
	set V_V[22]='Nfir'
	set V_V[23]='E002'
	set V_V[24]='EC45'
	set V_V[25]='Ewar'
	set V_V[26]='U000'
	set V_V[27]='H00V'
	set V_V[28]='E01B'
	set V_V[29]='N01V'
	set V_V[30]='H00I'
	set V_V[31]='E01Y'
	set V_V[32]='H071'
	set V_V[33]='E02N'
	set V_V[34]='N0M0'
	set V_V[35] = HeroListTypeId[110]
	set V_V[36] = HeroListTypeId['q']
	set V_V[37] = HeroListTypeId[ 121]
	set V0V = 37
	set V1V[1]='Npbm'
	set V1V[2]='Hlgr'
	set V1V[3]='Harf'
	set V1V[4]='H000'
	set V1V[5]='H001'
	set V1V[6]='Hamg'
	set V1V[7]='H008'
	set V1V[8]='Ucrl'
	set V1V[9]='Otch'
	set V1V[10]='NC00'
	set V1V[11]='Udre'
	set V1V[12]='UC11'
	set V1V[13]='Ofar'
	set V1V[14]='U00F'
	set V1V[15]='U00K'
	set V1V[16]='O00J'
	set V1V[17]='Udea'
	set V1V[18]='Opgh'
	set V1V[19]='U00A'
	set V1V[20]='U00C'
	set V1V[21]='UC91'
	set V1V[22]='UC42'
	set V1V[23]='U008'
	set V1V[24]='H00D'
	set V1V[25]='N01I'
	set V1V[26]='H00Q'
	set V1V[27]='N00R'
	set V1V[28]='H00T'
	set V1V[29]='H06S'
	set V1V[30]='H00R'
	set V1V[31]='O015'
	set V1V[32]='E02I'
	set V1V[33]='E02F'
	set V1V[34]='O01F'
	set V1V[35]='E032'
	set V1V[36]='E02K'
	set V1V[37]='N0MU'
	set V1V[38]='KODO'
	set V1V[39]='H501'
	set V1V[40]='H504'
	set V1V[41]='H505'
	set V1V[42]='H506'
	set V2V = 42
	set V3V[1]='Orkn'
	set V3V[2]='Emoo'
	set V3V[3]='Emns'
	set V3V[4]='H004'
	set V3V[5]='Hjai'
	set V3V[6]='Uktl'
	set V3V[7]='Hmbr'
	set V3V[8]='H00K'
	set V3V[9]='Ntin'
	set V3V[10]='Hmkg'
	set V3V[11]='Hblm'
	set V3V[12]='N01A'
	set V3V[13]='H00A'
	set V3V[14]='Ulic'
	set V3V[15]='Ekee'
	set V3V[16]='UC76'
	set V3V[17]='UC18'
	set V3V[18]='UC01'
	set V3V[19]='UC60'
	set V3V[20]='H00H'
	set V3V[21]='Oshd'
	set V3V[22]='U00E'
	set V3V[23]='E01A'
	set V3V[24]='U00P'
	set V3V[25]='E00P'
	set V3V[26]='E01C'
	set V3V[27]='N01W'
	set V3V[28]='H00N'
	set V3V[29]='N0EG'
	set V3V[30]='H00S'
	set V3V[31]='N00B'
	set V3V[32]='H00U'
	set V3V[33]='O016'
	set V3V[34]='N0HP'
	set V3V[35]='E02H'
	set V3V[36]='E02J'
	set V3V[37]='E02X'
	set V3V[38]='H0DO'
	set V3V[39]='N0M7'
	set V3V[40]='N0MD'
	set V3V[41]='H500'
	set V3V[42]='H502'
	set V4V = 42
	call SaveUnitVictoryAnimation('esen', "stand 4")
	call SaveUnitVictoryAnimation('e00V', "stand 4")
	call SaveUnitVictoryAnimation('edry', "spell")
	call SaveUnitVictoryAnimation('e00W', "spell")
	call SaveUnitVictoryAnimation('ugho', "stand victory")
	call SaveUnitVictoryAnimation('u001', "stand victory")
	call SaveUnitVictoryAnimation('unec', "stand channel")
	call SaveUnitVictoryAnimation('u002', "stand channel")
	call SaveHeroModelScale('n00M', .45,'n00M')
	call SaveHeroModelScale('e02R', .5,'e02R')
	call SaveHeroModelScale('e02T', 1.200,'e02T')
	call SaveHeroModelScale('e02S', .5,'e02S')
	call SaveHeroModelScale('e030', .5,'e030')
	call SaveHeroModelScale('n0LS', 1,'n0LS')
	call SaveHeroModelScale('np01', 0.5,'np01')
endfunction
