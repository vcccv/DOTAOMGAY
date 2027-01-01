#pragma once

library WidescreenCompat127a initializer Init requires WidescreenBridge127a

    globals
        private constant integer WS_SPAN_DZ_S0 = 0
        private constant integer WS_SPAN_DZ_S1 = 1
        private constant integer WS_SPAN_DZ_S2 = 2
        private constant integer WS_SPAN_LOADER_S0 = 3
        private constant integer WS_SPAN_DZ127_S0 = 4
        private constant integer WS_SPAN_DZ127_S1 = 5
        private constant integer WS_SPAN_DZ127_S2 = 6
        private constant integer WS_SPAN_DZ127_S3 = 7
        private constant integer WS_SPAN_DZ127_S4 = 8
        private constant integer WS_SPAN_DZ127_S5 = 9
        private constant integer WS_SPAN_DZ127_S6 = 10
        private constant integer WS_SPAN_NATIVE_PROJ = 11
        private constant integer WS_SPAN_KK_PROJ_S0 = 12
        private constant integer WS_SPAN_KK_PROJ_S1 = 13
        private constant integer WS_SPAN_KK_PRE_S0 = 14
        private constant integer WS_SPAN_KK_PRE_S1 = 15
        private constant integer WS_SPAN_KK_LATE_S0 = 16
        private constant integer WS_SPAN_KK_LATE_S1 = 17
        private constant integer WS_SPAN_KK_LATE_S2 = 18

        // Persistent core offsets reserved for ydwe_compat (0x12880..0x129FF, after 66B takeover_code at 0x12800)
        private constant integer WS_COMPAT_BRIDGE_OFF   = 0x12880
        private constant integer WS_COMPAT_PROJ_OUT_OFF = 0x12890
        private constant integer WS_COMPAT_HP_OUT_OFF   = 0x12898
        private constant integer WS_COMPAT_SUMMARY_OFF  = 0x128A0
        private constant integer WS_COMPAT_KPS_ARGS_OFF = 0x128C0
        private constant integer WS_COMPAT_KPS_STUB_OFF = 0x12900

        // Audited PE stamps & image sizes
        private constant integer WS_GAME127A_LFANEW     = 0x00000138
        private constant integer WS_GAME127A_STAMP      = 0x56BD0E1C
        private constant integer WS_GAME127A_SIZE       = 0x00CD8000
        private constant integer WS_DZ_STAMP            = 0x60CAD761
        private constant integer WS_DZ_SIZE             = 0x00115000
        private constant integer WS_LOADER_STAMP        = 0x5B74E683
        private constant integer WS_LOADER_SIZE         = 0x00013000
        private constant integer WS_DZ127_STAMP         = 0x5C931778
        private constant integer WS_DZ127_SIZE          = 0x0008F000

        // Profile span storage
        private boolean wsTablesReady = false
        private integer array wsSpanRva
        private integer array wsSpanLen
        private integer array wsSpanByteBase
        private integer array wsSpanFixBase
        private integer array wsSpanFixCount
        private integer array wsSpanPrefBase
        private integer array wsSpanWords
        private integer array wsFixOff
        private integer array wsFixVal

        // CBR6 site metadata for ChainTarget validation
        private integer array wsCbrSiteRva
        private integer array wsCbrSiteSize
        private integer wsResolvedChainTarget = 0

        // Foreign hook state & transactional edit ledger (max 2 foreign edits)
        private integer wsCompatError = 0
        private integer wsCompatCore = 0
        private integer wsCompatExt = 0
        private integer wsCompatTarget = 0
        private integer wsCompatDzBase = 0
        private integer wsCompatLoaderBase = 0
        private integer wsCompatDz127Base = 0
        private integer wsCompatKkBase = 0
        private boolean wsCompatKkRelocated = false
        private integer wsCompatBridgeAddr = 0
        private boolean wsCompatBridgeUsed = false
        private boolean wsCompatKeepProjection = false
        private boolean wsCompatHpPreserved = false
        private boolean wsCompatHpLateReady = false
        private integer wsCompatHpSaved = 0
        private integer wsCompatHpLateSavedInit = 0
        private integer array wsFollowSeen

        private integer wsEditCount = 0
        private integer wsEditPublished = 0
        private integer array wsEditVa
        private integer array wsEditLen
        private integer array wsEditBeforeLo
        private integer array wsEditBeforeHi
        private integer array wsEditAfterLo
        private integer array wsEditAfterHi

        // Relocated KK contract state (ExecuteFunc-chunked scanner)
        private integer wsKkBase = 0
        private integer wsKkSize = 0
        private integer wsKkSecCount = 0
        private integer array wsKkSecAt
        private integer array wsKkSecLen
        private integer array wsKkSecFlags
        private integer wsKkRoleCount = 0
        private integer array wsKkRoleOld
        private integer array wsKkRoleAt
        private integer wsKkTrialCount = 0
        private integer array wsKkTrialOld
        private integer array wsKkTrialAt
        private integer wsKkChosenCount = 0
        private integer array wsKkChosenOld
        private integer array wsKkChosenAt
        private integer array wsKkSpanAt
        private integer wsKkForward = 0
        private integer wsKkSavedProj = 0
        private integer wsKkEarlyCb = 0
        private integer wsKkEarlySaved = 0
        private integer wsKkLateCb = 0
        private integer wsKkLateSaved = 0

        // ExecuteFunc chunked scan cursor
        private integer wsScanKind = 0
        private integer wsScanOldCb = 0
        private integer wsScanSecIdx = 0
        private integer wsScanOff = 0
        private integer wsScanEndOff = 0
        private integer wsScanFound = 0
        private integer wsScanWhere = 0
        private integer wsScanCandidates = 0
        private boolean wsScanAborted = false
    endglobals

    private function WS_InitWords_0 takes nothing returns nothing
        set wsSpanWords[0] = 0x83EC8B55
        set wsSpanWords[1] = 0x558908EC
        set wsSpanWords[2] = 0xF84D89FC
        set wsSpanWords[3] = 0x3BC03D83
        set wsSpanWords[4] = 0x74001010
        set wsSpanWords[5] = 0x0FF35142
        set wsSpanWords[6] = 0xF3144510
        set wsSpanWords[7] = 0x2404110F
        set wsSpanWords[8] = 0x100FF351
        set wsSpanWords[9] = 0x0FF31045
        set wsSpanWords[10] = 0x51240411
        set wsSpanWords[11] = 0x45100FF3
        set wsSpanWords[12] = 0x110FF30C
        set wsSpanWords[13] = 0xF3512404
        set wsSpanWords[14] = 0x0845100F
        set wsSpanWords[15] = 0x04110FF3
        set wsSpanWords[16] = 0xFC558B24
        set wsSpanWords[17] = 0xE8F84D8B
        set wsSpanWords[18] = 0xFFFFFDD4
        set wsSpanWords[19] = 0x85C0B60F
        set wsSpanWords[20] = 0x330474C0
        set wsSpanWords[21] = 0x5142EBC0
        set wsSpanWords[22] = 0x45100FF3
        set wsSpanWords[23] = 0x110FF314
        set wsSpanWords[24] = 0xF3512404
        set wsSpanWords[25] = 0x1045100F
        set wsSpanWords[26] = 0x04110FF3
        set wsSpanWords[27] = 0x0FF35124
        set wsSpanWords[28] = 0xF30C4510
        set wsSpanWords[29] = 0x2404110F
        set wsSpanWords[30] = 0x100FF351
        set wsSpanWords[31] = 0x0FF30845
        set wsSpanWords[32] = 0x8B240411
        set wsSpanWords[33] = 0x8B51FC4D
        set wsSpanWords[34] = 0xA152F855
        set wsSpanWords[35] = 0x10103BCC
        set wsSpanWords[36] = 0x4E7AE850
        set wsSpanWords[37] = 0xC4830000
        set wsSpanWords[38] = 0x5DE58B1C
        set wsSpanWords[39] = 0x000010C2
        set wsSpanWords[40] = 0x56EC8B55
        set wsSpanWords[41] = 0xF351006A
        set wsSpanWords[42] = 0x2045100F
        set wsSpanWords[43] = 0x04110FF3
        set wsSpanWords[44] = 0x830AE824
        set wsSpanWords[45] = 0xC483FFFF
        set wsSpanWords[46] = 0x006A5008
        set wsSpanWords[47] = 0x100FF351
        set wsSpanWords[48] = 0x0FF31C45
        set wsSpanWords[49] = 0xE8240411
        set wsSpanWords[50] = 0xFFFF82F4
        set wsSpanWords[51] = 0x5008C483
        set wsSpanWords[52] = 0xF351006A
        set wsSpanWords[53] = 0x1845100F
        set wsSpanWords[54] = 0x04110FF3
        set wsSpanWords[55] = 0x82DEE824
        set wsSpanWords[56] = 0xC483FFFF
        set wsSpanWords[57] = 0x006A5008
        set wsSpanWords[58] = 0x100FF351
        set wsSpanWords[59] = 0x0FF31445
        set wsSpanWords[60] = 0xE8240411
        set wsSpanWords[61] = 0xFFFF82C8
        set wsSpanWords[62] = 0x5008C483
        set wsSpanWords[63] = 0x458B006A
        set wsSpanWords[64] = 0x09E85010
        set wsSpanWords[65] = 0x83FFFE58
        set wsSpanWords[66] = 0xF08B08C4
        set wsSpanWords[67] = 0x4D8B006A
        set wsSpanWords[68] = 0xF9E8510C
        set wsSpanWords[69] = 0x83FFFE57
        set wsSpanWords[70] = 0xD68B08C4
        set wsSpanWords[71] = 0x55FFC88B
        set wsSpanWords[72] = 0xC35D5E08
        set wsSpanWords[73] = 0x8BEC8B55
        set wsSpanWords[74] = 0xC0A30845
        set wsSpanWords[75] = 0x5D10103B
        set wsSpanWords[76] = 0x000000C3
        set wsSpanWords[77] = 0x83EC8B55
        set wsSpanWords[78] = 0x08A124EC
        set wsSpanWords[79] = 0x33100100
        set wsSpanWords[80] = 0xFC4589C5
        set wsSpanWords[81] = 0x458D5756
        set wsSpanWords[82] = 0x50F28BEC
        set wsSpanWords[83] = 0x08EC35FF
        set wsSpanWords[84] = 0xF98B1001
        set wsSpanWords[85] = 0xC10015FF
        set wsSpanWords[86] = 0xC0851000
        set wsSpanWords[87] = 0x458B3574
        set wsSpanWords[88] = 0xEC452BF4
        set wsSpanWords[89] = 0xC86E0F66
        set wsSpanWords[90] = 0x2BF8458B
        set wsSpanWords[91] = 0x5B0FF045
        set wsSpanWords[92] = 0x6E0F66C9
        set wsSpanWords[93] = 0xC05B0FC0
        set wsSpanWords[94] = 0xC85E0FF3
        set wsSpanWords[95] = 0x0D5E0FF3
        set wsSpanWords[96] = 0x1000CBD8
        set wsSpanWords[97] = 0xF3D1280F
        set wsSpanWords[98] = 0x0C4D590F
        set wsSpanWords[99] = 0x55590FF3
        set wsSpanWords[100] = 0xF30AEB08
        set wsSpanWords[101] = 0x0C4D100F
        set wsSpanWords[102] = 0x55100FF3
        set wsSpanWords[103] = 0x100FF308
        set wsSpanWords[104] = 0xD68B1445
        set wsSpanWords[105] = 0x45110FF3
        set wsSpanWords[106] = 0xFFCF8BE8
        set wsSpanWords[107] = 0x0FF3E875
        set wsSpanWords[108] = 0xF3104510
        set wsSpanWords[109] = 0xE445110F
        set wsSpanWords[110] = 0xF3E475FF
        set wsSpanWords[111] = 0xE04D110F
        set wsSpanWords[112] = 0xF3E075FF
        set wsSpanWords[113] = 0xDC55110F
        set wsSpanWords[114] = 0xFFDC75FF
        set wsSpanWords[115] = 0x0108A815
        set wsSpanWords[116] = 0xFC4D8B10
        set wsSpanWords[117] = 0x5ECD335F
        set wsSpanWords[118] = 0x000193E8
        set wsSpanWords[119] = 0x5DE58B00
        set wsSpanWords[120] = 0x000010C2
        set wsSpanWords[121] = 0x83EC8B55
        set wsSpanWords[122] = 0x558908EC
        set wsSpanWords[123] = 0xF84D89FC
        set wsSpanWords[124] = 0x3EB03D83
        set wsSpanWords[125] = 0x74001008
        set wsSpanWords[126] = 0x0FF35142
        set wsSpanWords[127] = 0xF3144510
        set wsSpanWords[128] = 0x2404110F
        set wsSpanWords[129] = 0x100FF351
        set wsSpanWords[130] = 0x0FF31045
        set wsSpanWords[131] = 0x51240411
        set wsSpanWords[132] = 0x45100FF3
        set wsSpanWords[133] = 0x110FF30C
        set wsSpanWords[134] = 0xF3512404
        set wsSpanWords[135] = 0x0845100F
        set wsSpanWords[136] = 0x04110FF3
        set wsSpanWords[137] = 0xFC558B24
        set wsSpanWords[138] = 0xE8F84D8B
        set wsSpanWords[139] = 0xFFFFFDD4
        set wsSpanWords[140] = 0x85C0B60F
        set wsSpanWords[141] = 0x330474C0
        set wsSpanWords[142] = 0x5142EBC0
        set wsSpanWords[143] = 0x45100FF3
        set wsSpanWords[144] = 0x110FF314
        set wsSpanWords[145] = 0xF3512404
        set wsSpanWords[146] = 0x1045100F
        set wsSpanWords[147] = 0x04110FF3
        set wsSpanWords[148] = 0x0FF35124
        set wsSpanWords[149] = 0xF30C4510
        set wsSpanWords[150] = 0x2404110F
        set wsSpanWords[151] = 0x100FF351
        set wsSpanWords[152] = 0x0FF30845
        set wsSpanWords[153] = 0x8B240411
        set wsSpanWords[154] = 0x8B51FC4D
        set wsSpanWords[155] = 0xA152F855
        set wsSpanWords[156] = 0x10083EBC
        set wsSpanWords[157] = 0x5A1AE850
        set wsSpanWords[158] = 0xC4830000
        set wsSpanWords[159] = 0x5DE58B1C
        set wsSpanWords[160] = 0x000010C2
        set wsSpanWords[161] = 0x56EC8B55
        set wsSpanWords[162] = 0xF351006A
        set wsSpanWords[163] = 0x2045100F
        set wsSpanWords[164] = 0x04110FF3
        set wsSpanWords[165] = 0x772AE824
        set wsSpanWords[166] = 0xC483FFFF
        set wsSpanWords[167] = 0x006A5008
        set wsSpanWords[168] = 0x100FF351
        set wsSpanWords[169] = 0x0FF31C45
        set wsSpanWords[170] = 0xE8240411
        set wsSpanWords[171] = 0xFFFF7714
        set wsSpanWords[172] = 0x5008C483
        set wsSpanWords[173] = 0xF351006A
        set wsSpanWords[174] = 0x1845100F
        set wsSpanWords[175] = 0x04110FF3
        set wsSpanWords[176] = 0x76FEE824
        set wsSpanWords[177] = 0xC483FFFF
        set wsSpanWords[178] = 0x006A5008
        set wsSpanWords[179] = 0x100FF351
        set wsSpanWords[180] = 0x0FF31445
        set wsSpanWords[181] = 0xE8240411
        set wsSpanWords[182] = 0xFFFF76E8
        set wsSpanWords[183] = 0x5008C483
        set wsSpanWords[184] = 0x458B006A
        set wsSpanWords[185] = 0xF9E85010
        set wsSpanWords[186] = 0x83FFFEC3
        set wsSpanWords[187] = 0xF08B08C4
        set wsSpanWords[188] = 0x4D8B006A
        set wsSpanWords[189] = 0xE9E8510C
        set wsSpanWords[190] = 0x83FFFEC3
        set wsSpanWords[191] = 0xD68B08C4
        set wsSpanWords[192] = 0x55FFC88B
        set wsSpanWords[193] = 0xC35D5E08
        set wsSpanWords[194] = 0x83EC8B55
        set wsSpanWords[195] = 0x558924EC
        set wsSpanWords[196] = 0xFC4D89DC
        set wsSpanWords[197] = 0x3EB83D83
        set wsSpanWords[198] = 0x74001008
        set wsSpanWords[199] = 0xB43D8309
        set wsSpanWords[200] = 0x0010083E
        set wsSpanWords[201] = 0xC0320775
        set wsSpanWords[202] = 0x0001A7E9
        set wsSpanWords[203] = 0x3EB8A100
        set wsSpanWords[204] = 0x0FF31008
        set wsSpanWords[205] = 0x0FF30010
        set wsSpanWords[206] = 0x8BE84511
        set wsSpanWords[207] = 0x083EB40D
        set wsSpanWords[208] = 0x100FF310
        set wsSpanWords[209] = 0x110FF301
        set wsSpanWords[210] = 0x0FF3E445
        set wsSpanWords[211] = 0xF30C4510
        set wsSpanWords[212] = 0x0C45590F
        set wsSpanWords[213] = 0x05580FF3
        set wsSpanWords[214] = 0x100787E8
        set wsSpanWords[215] = 0x110FF351
        set wsSpanWords[216] = 0x21E82404
        set wsSpanWords[217] = 0x83000085
        set wsSpanWords[218] = 0x5DD904C4
        set wsSpanWords[219] = 0x100FF3F4
        set wsSpanWords[220] = 0x0787E805
        set wsSpanWords[221] = 0x5E0FF310
        set wsSpanWords[222] = 0x0FF3F445
        set wsSpanWords[223] = 0xF3F04511
        set wsSpanWords[224] = 0xF045100F
        set wsSpanWords[225] = 0x45590FF3
        set wsSpanWords[226] = 0x590FF308
        set wsSpanWords[227] = 0x0787E405
        set wsSpanWords[228] = 0x0FF35110
        set wsSpanWords[229] = 0xE8240411
        set wsSpanWords[230] = 0x000084AC
        set wsSpanWords[231] = 0xD904C483
        set wsSpanWords[232] = 0x0FF3EC5D
        set wsSpanWords[233] = 0xF3EC4510
        set wsSpanWords[234] = 0x1045590F
        set wsSpanWords[235] = 0x45110FF3
        set wsSpanWords[236] = 0x100FF3F8
        set wsSpanWords[237] = 0x0FF3F845
        set wsSpanWords[238] = 0xF30C4559
        set wsSpanWords[239] = 0xE045110F
        set wsSpanWords[240] = 0x45100FF3
        set wsSpanWords[241] = 0x590FF310
        set wsSpanWords[242] = 0x0787EC05
        set wsSpanWords[243] = 0x100FF310
        set wsSpanWords[244] = 0x0FF3E84D
        set wsSpanWords[245] = 0xF3E44D5E
        set wsSpanWords[246] = 0xF3C15E0F
        set wsSpanWords[247] = 0xC805590F
        set wsSpanWords[248] = 0xF3100829
        set wsSpanWords[249] = 0xE0455E0F
    endfunction

    private function WS_InitWords_1 takes nothing returns nothing
        set wsSpanWords[250] = 0xF3FC558B
        set wsSpanWords[251] = 0x8B02110F
        set wsSpanWords[252] = 0x570FFC45
        set wsSpanWords[253] = 0x110FF3C0
        set wsSpanWords[254] = 0x4D8B0440
        set wsSpanWords[255] = 0xC0570FFC
        set wsSpanWords[256] = 0x41110FF3
        set wsSpanWords[257] = 0xFC558B08
        set wsSpanWords[258] = 0xF3C0570F
        set wsSpanWords[259] = 0x0C42110F
        set wsSpanWords[260] = 0x0FFC458B
        set wsSpanWords[261] = 0x0FF3C057
        set wsSpanWords[262] = 0xF3104011
        set wsSpanWords[263] = 0x1045100F
        set wsSpanWords[264] = 0x455E0FF3
        set wsSpanWords[265] = 0xFC4D8BF8
        set wsSpanWords[266] = 0x41110FF3
        set wsSpanWords[267] = 0xFC558B14
        set wsSpanWords[268] = 0xF3C0570F
        set wsSpanWords[269] = 0x1842110F
        set wsSpanWords[270] = 0x0FFC458B
        set wsSpanWords[271] = 0x0FF3C057
        set wsSpanWords[272] = 0x8B1C4011
        set wsSpanWords[273] = 0x570FFC4D
        set wsSpanWords[274] = 0x110FF3C0
        set wsSpanWords[275] = 0x558B2041
        set wsSpanWords[276] = 0xC0570FFC
        set wsSpanWords[277] = 0x42110FF3
        set wsSpanWords[278] = 0x100FF324
        set wsSpanWords[279] = 0x0FF31045
        set wsSpanWords[280] = 0xF3144558
        set wsSpanWords[281] = 0x144D100F
        set wsSpanWords[282] = 0x4D5C0FF3
        set wsSpanWords[283] = 0x5E0FF310
        set wsSpanWords[284] = 0xFC458BC1
        set wsSpanWords[285] = 0x40110FF3
        set wsSpanWords[286] = 0xFC4D8B28
        set wsSpanWords[287] = 0x05100FF3
        set wsSpanWords[288] = 0x100787E8
        set wsSpanWords[289] = 0x41110FF3
        set wsSpanWords[290] = 0xFC558B2C
        set wsSpanWords[291] = 0xF3C0570F
        set wsSpanWords[292] = 0x3042110F
        set wsSpanWords[293] = 0x0FFC458B
        set wsSpanWords[294] = 0x0FF3C057
        set wsSpanWords[295] = 0xF3344011
        set wsSpanWords[296] = 0x1445100F
        set wsSpanWords[297] = 0x05590FF3
        set wsSpanWords[298] = 0x1007880C
        set wsSpanWords[299] = 0x45590FF3
        set wsSpanWords[300] = 0x100FF310
        set wsSpanWords[301] = 0x0FF3144D
        set wsSpanWords[302] = 0xF3104D5C
        set wsSpanWords[303] = 0x8BC15E0F
        set wsSpanWords[304] = 0x0FF3FC4D
        set wsSpanWords[305] = 0x8B384111
        set wsSpanWords[306] = 0x570FFC55
        set wsSpanWords[307] = 0x110FF3C0
        set wsSpanWords[308] = 0x01B03C42
        set wsSpanWords[309] = 0xC25DE58B
        set wsSpanWords[310] = 0x00000010
        set wsSpanWords[311] = 0x51EC8B55
        set wsSpanWords[312] = 0x45100FF3
        set wsSpanWords[313] = 0x110FF308
        set wsSpanWords[314] = 0x458BFC45
        set wsSpanWords[315] = 0x5DE58BFC
        set wsSpanWords[316] = 0x000000C3
        set wsSpanWords[317] = 0x51EC8B55
        set wsSpanWords[318] = 0x8908458B
        set wsSpanWords[319] = 0x458BFC45
        set wsSpanWords[320] = 0x5DE58BFC
        set wsSpanWords[321] = 0x000000C3
        set wsSpanWords[322] = 0x8BEC8B55
        set wsSpanWords[323] = 0xB0A30845
        set wsSpanWords[324] = 0x5D10083E
        set wsSpanWords[325] = 0x000000C3
        set wsSpanWords[326] = 0x8B18EC83
        set wsSpanWords[327] = 0x906589CC
        set wsSpanWords[328] = 0x076F3068
        set wsSpanWords[329] = 0xA826E810
        set wsSpanWords[330] = 0x41E8FFFD
        set wsSpanWords[331] = 0x83FFFD81
        set wsSpanWords[332] = 0x458918C4
        set wsSpanWords[333] = 0xCC4D8BCC
        set wsSpanWords[334] = 0xB232E851
        set wsSpanWords[335] = 0x4589FFFD
        set wsSpanWords[336] = 0x5AB068FC
        set wsSpanWords[337] = 0x558B1002
        set wsSpanWords[338] = 0x31E852FC
        set wsSpanWords[339] = 0x83FFFF32
        set wsSpanWords[340] = 0xBCA308C4
        set wsSpanWords[341] = 0x0010083E
        set wsSpanWords[342] = 0x100FF351
        set wsSpanWords[343] = 0x0FF30C45
        set wsSpanWords[344] = 0x8B56C059
        set wsSpanWords[345] = 0x580FF3F1
        set wsSpanWords[346] = 0x950D8C05
        set wsSpanWords[347] = 0x5A0FF36F
        set wsSpanWords[348] = 0xED86E8C0
        set wsSpanWords[349] = 0x0FF30069
        set wsSpanWords[350] = 0x0D8C0D10
        set wsSpanWords[351] = 0x0FF26F95
        set wsSpanWords[352] = 0x0FF3C05A
        set wsSpanWords[353] = 0x0FF3C85E
        set wsSpanWords[354] = 0xF3084D59
        set wsSpanWords[355] = 0x880D590F
        set wsSpanWords[356] = 0x0F6F950D
        set wsSpanWords[357] = 0x67E8C15A
        set wsSpanWords[358] = 0xF30069ED
        set wsSpanWords[359] = 0x105D100F
        set wsSpanWords[360] = 0xF2D2570F
        set wsSpanWords[361] = 0xC7D05A0F
        set wsSpanWords[362] = 0x00001046
        set wsSpanWords[363] = 0x46C70000
        set wsSpanWords[364] = 0x00000020
        set wsSpanWords[365] = 0x3046C700
        set wsSpanWords[366] = 0x00000000
        set wsSpanWords[367] = 0x000446C7
        set wsSpanWords[368] = 0x0F000000
        set wsSpanWords[369] = 0x46C7C328
        set wsSpanWords[370] = 0x00000024
        set wsSpanWords[371] = 0x590FF300
        set wsSpanWords[372] = 0x3446C7D3
        set wsSpanWords[373] = 0x00000000
        set wsSpanWords[374] = 0x000846C7
        set wsSpanWords[375] = 0xC7000000
        set wsSpanWords[376] = 0x00001846
        set wsSpanWords[377] = 0x280F0000
        set wsSpanWords[378] = 0x0C46C7CA
        set wsSpanWords[379] = 0x00000000
        set wsSpanWords[380] = 0x4D590FF3
        set wsSpanWords[381] = 0x1C46C70C
        set wsSpanWords[382] = 0x00000000
        set wsSpanWords[383] = 0x002C46C7
        set wsSpanWords[384] = 0xC73F8000
        set wsSpanWords[385] = 0x00003C46
        set wsSpanWords[386] = 0x0FF30000
        set wsSpanWords[387] = 0x0FF3C15E
        set wsSpanWords[388] = 0x280F0611
        set wsSpanWords[389] = 0x5E0FF3C3
        set wsSpanWords[390] = 0x100FF3C2
        set wsSpanWords[391] = 0x0FF31455
        set wsSpanWords[392] = 0x0F144611
        set wsSpanWords[393] = 0x280FCA28
        set wsSpanWords[394] = 0x5C0FF3C3
        set wsSpanWords[395] = 0x580FF3CB
        set wsSpanWords[396] = 0x590FF3C2
        set wsSpanWords[397] = 0x95D54C15
        set wsSpanWords[398] = 0x590FF36F
        set wsSpanWords[399] = 0x5E0FF3D3
        set wsSpanWords[400] = 0x5E0FF3C1
        set wsSpanWords[401] = 0x110FF3D1
        set wsSpanWords[402] = 0x0FF32846
        set wsSpanWords[403] = 0x5E385611
        set wsSpanWords[404] = 0xC25DE58B
        set wsSpanWords[405] = 0x00000010
        set wsSpanWords[406] = 0x83EC8B55
        set wsSpanWords[407] = 0xEC83C0E4
        set wsSpanWords[408] = 0x8C3D833C
        set wsSpanWords[409] = 0x00102656
        set wsSpanWords[410] = 0x0FF18B56
        set wsSpanWords[411] = 0x00017184
        set wsSpanWords[412] = 0x5690A100
        set wsSpanWords[413] = 0xC0851026
        set wsSpanWords[414] = 0x0164840F
        set wsSpanWords[415] = 0x0D8B0000
        set wsSpanWords[416] = 0x10265694
        set wsSpanWords[417] = 0x840FC985
        set wsSpanWords[418] = 0x00000156
        set wsSpanWords[419] = 0x00100FF3
        set wsSpanWords[420] = 0xF308EC83
        set wsSpanWords[421] = 0x2444110F
        set wsSpanWords[422] = 0x100FF33C
        set wsSpanWords[423] = 0x110FF301
        set wsSpanWords[424] = 0xF3402444
        set wsSpanWords[425] = 0x0C45100F
        set wsSpanWords[426] = 0xC0590FF3
        set wsSpanWords[427] = 0x05580FF3
        set wsSpanWords[428] = 0x1022C6B0
        set wsSpanWords[429] = 0xF2C05A0F
        set wsSpanWords[430] = 0x2404110F
        set wsSpanWords[431] = 0x373C15FF
        set wsSpanWords[432] = 0x0FF31020
        set wsSpanWords[433] = 0xC6B00510
        set wsSpanWords[434] = 0x5CD91022
        set wsSpanWords[435] = 0x0FF33824
        set wsSpanWords[436] = 0x3824445E
        set wsSpanWords[437] = 0x45590FF3
        set wsSpanWords[438] = 0x590FF308
        set wsSpanWords[439] = 0x22C67005
        set wsSpanWords[440] = 0xC05A0F10
        set wsSpanWords[441] = 0x04110FF2
        set wsSpanWords[442] = 0x4015FF24
        set wsSpanWords[443] = 0xF3102037
        set wsSpanWords[444] = 0xE805100F
        set wsSpanWords[445] = 0x831022C6
        set wsSpanWords[446] = 0x0FF308C4
        set wsSpanWords[447] = 0xC6D0055E
        set wsSpanWords[448] = 0xC0331022
        set wsSpanWords[449] = 0x000446C7
        set wsSpanWords[450] = 0xC7000000
        set wsSpanWords[451] = 0x00000846
        set wsSpanWords[452] = 0x46C70000
        set wsSpanWords[453] = 0x0000000C
        set wsSpanWords[454] = 0x1046C700
        set wsSpanWords[455] = 0x00000000
        set wsSpanWords[456] = 0x001846C7
        set wsSpanWords[457] = 0xC7000000
        set wsSpanWords[458] = 0x00001C46
        set wsSpanWords[459] = 0x46C70000
        set wsSpanWords[460] = 0x00000020
        set wsSpanWords[461] = 0x2446C700
        set wsSpanWords[462] = 0x00000000
        set wsSpanWords[463] = 0x002C46C7
        set wsSpanWords[464] = 0xC73F8000
        set wsSpanWords[465] = 0x00003046
        set wsSpanWords[466] = 0x46C70000
        set wsSpanWords[467] = 0x00000034
        set wsSpanWords[468] = 0x3C46C700
        set wsSpanWords[469] = 0x00000000
        set wsSpanWords[470] = 0x64100FF3
        set wsSpanWords[471] = 0x0FF33424
        set wsSpanWords[472] = 0x3824645E
        set wsSpanWords[473] = 0x5D100FF3
        set wsSpanWords[474] = 0x590FF310
        set wsSpanWords[475] = 0x245CD9C3
        set wsSpanWords[476] = 0x100FF330
        set wsSpanWords[477] = 0xF3302454
        set wsSpanWords[478] = 0xF3C45E0F
        set wsSpanWords[479] = 0xF3D3590F
        set wsSpanWords[480] = 0x4C05590F
        set wsSpanWords[481] = 0x0F102568
        set wsSpanWords[482] = 0x0FF3CA28
        set wsSpanWords[483] = 0xF30C4D59
        set wsSpanWords[484] = 0x0FC15E0F
        set wsSpanWords[485] = 0x0FF3CB28
        set wsSpanWords[486] = 0x280F0611
        set wsSpanWords[487] = 0x5E0FF3C3
        set wsSpanWords[488] = 0x100FF3C2
        set wsSpanWords[489] = 0x0FF31455
        set wsSpanWords[490] = 0xF3144611
        set wsSpanWords[491] = 0x0FCA580F
        set wsSpanWords[492] = 0x0FF3C228
        set wsSpanWords[493] = 0x0FF3C35C
        set wsSpanWords[494] = 0x280FC85E
        set wsSpanWords[495] = 0x5C0FF3C2
        set wsSpanWords[496] = 0x590FF3D3
        set wsSpanWords[497] = 0x22C70C05
        set wsSpanWords[498] = 0x110FF310
        set wsSpanWords[499] = 0x0FF3284E
    endfunction

    private function WS_InitWords_2 takes nothing returns nothing
        set wsSpanWords[500] = 0x0FF3C359
        set wsSpanWords[501] = 0x0FF3C25E
        set wsSpanWords[502] = 0x5E384611
        set wsSpanWords[503] = 0xC25DE58B
        set wsSpanWords[504] = 0x0FF30010
        set wsSpanWords[505] = 0x8B144510
        set wsSpanWords[506] = 0x569CA1CE
        set wsSpanWords[507] = 0x0FF31026
        set wsSpanWords[508] = 0x38244411
        set wsSpanWords[509] = 0x45100FF3
        set wsSpanWords[510] = 0x2474FF10
        set wsSpanWords[511] = 0x110FF338
        set wsSpanWords[512] = 0xF3382444
        set wsSpanWords[513] = 0x0C45100F
        set wsSpanWords[514] = 0x382474FF
        set wsSpanWords[515] = 0x44110FF3
        set wsSpanWords[516] = 0x0FF33824
        set wsSpanWords[517] = 0xFF084510
        set wsSpanWords[518] = 0xF3382474
        set wsSpanWords[519] = 0x2444110F
        set wsSpanWords[520] = 0x2474FF48
        set wsSpanWords[521] = 0x5ED0FF48
        set wsSpanWords[522] = 0xC25DE58B
        set wsSpanWords[523] = 0x00000010
        set wsSpanWords[524] = 0xE8F04589
        set wsSpanWords[525] = 0x00074D5D
        set wsSpanWords[526] = 0xE850D3FF
        set wsSpanWords[527] = 0x00075295
        set wsSpanWords[528] = 0x0C109068
        set wsSpanWords[529] = 0xF0458D10
        set wsSpanWords[530] = 0x46B7E850
        set wsSpanWords[531] = 0xC2E80007
        set wsSpanWords[532] = 0x8B00074D
        set wsSpanWords[533] = 0x9CA3F045
        set wsSpanWords[534] = 0x00102656
        set wsSpanWords[535] = 0x56EC8B55
        set wsSpanWords[536] = 0x0C75FF57
        set wsSpanWords[537] = 0x75FFF98B
        set wsSpanWords[538] = 0x0C778B08
        set wsSpanWords[539] = 0x538815FF
        set wsSpanWords[540] = 0xF6851026
        set wsSpanWords[541] = 0x0088850F
        set wsSpanWords[542] = 0x778B0000
        set wsSpanWords[543] = 0x0FF6850C
        set wsSpanWords[544] = 0x00011984
        set wsSpanWords[545] = 0x9D32E800
        set wsSpanWords[546] = 0x0FF3FFFA
        set wsSpanWords[547] = 0x68400510
        set wsSpanWords[548] = 0x2F0F1025
        set wsSpanWords[549] = 0x22C65805
        set wsSpanWords[550] = 0x8B357710
        set wsSpanWords[551] = 0xC0850840
        set wsSpanWords[552] = 0xF8834D74
        set wsSpanWords[553] = 0xF30A7501
        set wsSpanWords[554] = 0x6005100F
        set wsSpanWords[555] = 0xEB1022C6
        set wsSpanWords[556] = 0x02F88317
        set wsSpanWords[557] = 0x0FF30A75
        set wsSpanWords[558] = 0xC6640510
        set wsSpanWords[559] = 0x08EB1022
        set wsSpanWords[560] = 0x05100FF3
        set wsSpanWords[561] = 0x1022C668
        set wsSpanWords[562] = 0x05110FF3
        set wsSpanWords[563] = 0x10256840
        set wsSpanWords[564] = 0xF3CE8B51
        set wsSpanWords[565] = 0x2404110F
        set wsSpanWords[566] = 0x531015FF
        set wsSpanWords[567] = 0x026A1026
        set wsSpanWords[568] = 0x2260A068
        set wsSpanWords[569] = 0xFFCE8B10
        set wsSpanWords[570] = 0x26523415
        set wsSpanWords[571] = 0xA113EB10
        set wsSpanWords[572] = 0x10265210
        set wsSpanWords[573] = 0x4589CE8B
        set wsSpanWords[574] = 0x0C55FF0C
        set wsSpanWords[575] = 0x68401DD9
        set wsSpanWords[576] = 0x85E81025
        set wsSpanWords[577] = 0xB9FFFF77
        set wsSpanWords[578] = 0x00000002
        set wsSpanWords[579] = 0x45110FF3
        set wsSpanWords[580] = 0x9DF6E80C
        set wsSpanWords[581] = 0xC084FFFA
        set wsSpanWords[582] = 0x9DE87474
        set wsSpanWords[583] = 0x80FFFA9C
        set wsSpanWords[584] = 0x75000D78
        set wsSpanWords[585] = 0x0006B90E
        set wsSpanWords[586] = 0xDDE80000
        set wsSpanWords[587] = 0x84FFFA9D
        set wsSpanWords[588] = 0xF35B75C0
        set wsSpanWords[589] = 0x0C45100F
        set wsSpanWords[590] = 0x00052F0F
        set wsSpanWords[591] = 0x761022C7
        set wsSpanWords[592] = 0x5214A14D
        set wsSpanWords[593] = 0xCE8B1026
        set wsSpanWords[594] = 0xFF084589
        set wsSpanWords[595] = 0x0FF30855
        set wsSpanWords[596] = 0xF30C4D10
        set wsSpanWords[597] = 0x000D5E0F
        set wsSpanWords[598] = 0x511022C7
        set wsSpanWords[599] = 0x5DD9CE8B
        set wsSpanWords[600] = 0x590FF308
        set wsSpanWords[601] = 0x22C6B40D
        set wsSpanWords[602] = 0xC15A0F10
        set wsSpanWords[603] = 0x05110FF2
        set wsSpanWords[604] = 0x10256898
        set wsSpanWords[605] = 0x45100FF3
        set wsSpanWords[606] = 0x5E0FF308
        set wsSpanWords[607] = 0x110FF3C1
        set wsSpanWords[608] = 0x15FF2404
        set wsSpanWords[609] = 0x1026530C
        set wsSpanWords[610] = 0xC25D5E5F
        set wsSpanWords[611] = 0x0FF20008
        set wsSpanWords[612] = 0xC6B80510
        set wsSpanWords[613] = 0x0FF21022
        set wsSpanWords[614] = 0x68980511
        set wsSpanWords[615] = 0x5E5F1025
        set wsSpanWords[616] = 0x0008C25D
        set wsSpanWords[617] = 0x121665E8
        set wsSpanWords[618] = 0x50D3FF00
        set wsSpanWords[619] = 0x121B9DE8
        set wsSpanWords[620] = 0x22E06800
        set wsSpanWords[621] = 0x458D1009
        set wsSpanWords[622] = 0xBFE850F0
        set wsSpanWords[623] = 0xE800120F
        set wsSpanWords[624] = 0x001216CA
        set wsSpanWords[625] = 0x83F0458B
        set wsSpanWords[626] = 0xCC8B18EC
        set wsSpanWords[627] = 0x265388A3
        set wsSpanWords[628] = 0x00000010
        set wsSpanWords[629] = 0x56EC8B55
        set wsSpanWords[630] = 0x0C75FF57
        set wsSpanWords[631] = 0x8B087D8B
        set wsSpanWords[632] = 0x15FF57F1
        set wsSpanWords[633] = 0x10265664
        set wsSpanWords[634] = 0x850C468B
        set wsSpanWords[635] = 0x834074C0
        set wsSpanWords[636] = 0x2569B83D
        set wsSpanWords[637] = 0x37740010
        set wsSpanWords[638] = 0x69BC3D83
        set wsSpanWords[639] = 0xB9101025
        set wsSpanWords[640] = 0x102569A8
        set wsSpanWords[641] = 0x2656ACA3
        set wsSpanWords[642] = 0x0D430F10
        set wsSpanWords[643] = 0x102569A8
        set wsSpanWords[644] = 0x56B03D89
        set wsSpanWords[645] = 0xA9E81026
        set wsSpanWords[646] = 0xC7FFFC04
        set wsSpanWords[647] = 0x2656AC05
        set wsSpanWords[648] = 0x00000010
        set wsSpanWords[649] = 0xB005C700
        set wsSpanWords[650] = 0x00102656
        set wsSpanWords[651] = 0x5F000000
        set wsSpanWords[652] = 0x08C25D5E
        set wsSpanWords[653] = 0x00000000
        set wsSpanWords[654] = 0xE8D44589
        set wsSpanWords[655] = 0x00075589
        set wsSpanWords[656] = 0x308015FF
        set wsSpanWords[657] = 0xE8501020
        set wsSpanWords[658] = 0x00075ABD
        set wsSpanWords[659] = 0x0CBF6068
        set wsSpanWords[660] = 0xD4458D10
        set wsSpanWords[661] = 0x4EDFE850
        set wsSpanWords[662] = 0xEAE80007
        set wsSpanWords[663] = 0x8B000755
        set wsSpanWords[664] = 0x64A3D445
        set wsSpanWords[665] = 0x00102656
        set wsSpanWords[666] = 0x265664A1
        set wsSpanWords[667] = 0x0FC08510
        set wsSpanWords[668] = 0x0001D384
        set wsSpanWords[669] = 0xD4458900
        set wsSpanWords[670] = 0x07569FE8
        set wsSpanWords[671] = 0x8015FF00
        set wsSpanWords[672] = 0x50102030
        set wsSpanWords[673] = 0x075BD3E8
        set wsSpanWords[674] = 0xBF606800
        set wsSpanWords[675] = 0x458D100C
        set wsSpanWords[676] = 0x45E850D4
        set wsSpanWords[677] = 0xE8000755
        set wsSpanWords[678] = 0x00075700
        set wsSpanWords[679] = 0x566405C7
        set wsSpanWords[680] = 0x00001026
        set wsSpanWords[681] = 0x00000000
    endfunction

    private function WS_InitMetaAndFixes takes nothing returns nothing
        set wsSpanRva[0] = 0x0005D7E0
        set wsSpanLen[0] = 159
        set wsSpanByteBase[0] = 0
        set wsSpanFixBase[0] = 0
        set wsSpanFixCount[0] = 2
        set wsSpanPrefBase[0] = 0x10000000
        set wsSpanRva[1] = 0x000626F0
        set wsSpanLen[1] = 132
        set wsSpanByteBase[1] = 160
        set wsSpanFixBase[1] = 2
        set wsSpanFixCount[1] = 0
        set wsSpanPrefBase[1] = 0x10000000
        set wsSpanRva[2] = 0x0005F380
        set wsSpanLen[2] = 13
        set wsSpanByteBase[2] = 292
        set wsSpanFixBase[2] = 2
        set wsSpanFixCount[2] = 1
        set wsSpanPrefBase[2] = 0x10000000
        set wsSpanRva[3] = 0x00009689
        set wsSpanLen[3] = 175
        set wsSpanByteBase[3] = 308
        set wsSpanFixBase[3] = 3
        set wsSpanFixCount[3] = 5
        set wsSpanPrefBase[3] = 0x10000000
        set wsSpanRva[4] = 0x00025AB0
        set wsSpanLen[4] = 159
        set wsSpanByteBase[4] = 484
        set wsSpanFixBase[4] = 8
        set wsSpanFixCount[4] = 2
        set wsSpanPrefBase[4] = 0x10000000
        set wsSpanRva[5] = 0x0002B560
        set wsSpanLen[5] = 132
        set wsSpanByteBase[5] = 644
        set wsSpanFixBase[5] = 10
        set wsSpanFixCount[5] = 0
        set wsSpanPrefBase[5] = 0x10000000
        set wsSpanRva[6] = 0x000258D0
        set wsSpanLen[6] = 466
        set wsSpanByteBase[6] = 776
        set wsSpanFixBase[6] = 10
        set wsSpanFixCount[6] = 11
        set wsSpanPrefBase[6] = 0x10000000
        set wsSpanRva[7] = 0x00022CA0
        set wsSpanLen[7] = 21
        set wsSpanByteBase[7] = 1244
        set wsSpanFixBase[7] = 21
        set wsSpanFixCount[7] = 0
        set wsSpanPrefBase[7] = 0x10000000
        set wsSpanRva[8] = 0x000179C0
        set wsSpanLen[8] = 17
        set wsSpanByteBase[8] = 1268
        set wsSpanFixBase[8] = 21
        set wsSpanFixCount[8] = 0
        set wsSpanPrefBase[8] = 0x10000000
        set wsSpanRva[9] = 0x000279B0
        set wsSpanLen[9] = 13
        set wsSpanByteBase[9] = 1288
        set wsSpanFixBase[9] = 21
        set wsSpanFixCount[9] = 1
        set wsSpanPrefBase[9] = 0x10000000
        set wsSpanRva[10] = 0x000295A8
        set wsSpanLen[10] = 63
        set wsSpanByteBase[10] = 1304
        set wsSpanFixBase[10] = 22
        set wsSpanFixCount[10] = 3
        set wsSpanPrefBase[10] = 0x10000000
        set wsSpanRva[11] = 0x000D31D6
        set wsSpanLen[11] = 254
        set wsSpanByteBase[11] = 1368
        set wsSpanFixBase[11] = 25
        set wsSpanFixCount[11] = 4
        set wsSpanPrefBase[11] = 0x6F000000
        set wsSpanRva[12] = 0x000C1090
        set wsSpanLen[12] = 470
        set wsSpanByteBase[12] = 1624
        set wsSpanFixBase[12] = 29
        set wsSpanFixCount[12] = 13
        set wsSpanPrefBase[12] = 0x10000000
        set wsSpanRva[13] = 0x000CC96B
        set wsSpanLen[13] = 43
        set wsSpanByteBase[13] = 2096
        set wsSpanFixBase[13] = 42
        set wsSpanFixCount[13] = 2
        set wsSpanPrefBase[13] = 0x10000000
        set wsSpanRva[14] = 0x000922E0
        set wsSpanLen[14] = 328
        set wsSpanByteBase[14] = 2140
        set wsSpanFixBase[14] = 44
        set wsSpanFixCount[14] = 20
        set wsSpanPrefBase[14] = 0x10000000
        set wsSpanRva[15] = 0x00020066
        set wsSpanLen[15] = 45
        set wsSpanByteBase[15] = 2468
        set wsSpanFixBase[15] = 64
        set wsSpanFixCount[15] = 2
        set wsSpanPrefBase[15] = 0x10000000
        set wsSpanRva[16] = 0x000CBF60
        set wsSpanLen[16] = 97
        set wsSpanByteBase[16] = 2516
        set wsSpanFixBase[16] = 66
        set wsSpanFixCount[16] = 9
        set wsSpanPrefBase[16] = 0x10000000
        set wsSpanRva[17] = 0x000CC13F
        set wsSpanLen[17] = 47
        set wsSpanByteBase[17] = 2616
        set wsSpanFixBase[17] = 75
        set wsSpanFixCount[17] = 3
        set wsSpanPrefBase[17] = 0x10000000
        set wsSpanRva[18] = 0x000CC01C
        set wsSpanLen[18] = 62
        set wsSpanByteBase[18] = 2664
        set wsSpanFixBase[18] = 78
        set wsSpanFixCount[18] = 4
        set wsSpanPrefBase[18] = 0x10000000
        set wsFixOff[0] = 14
        set wsFixVal[0] = 0x10103BC0
        set wsFixOff[1] = 140
        set wsFixVal[1] = 0x10103BCC
        set wsFixOff[2] = 7
        set wsFixVal[2] = 0x10103BC0
        set wsFixOff[3] = 7
        set wsFixVal[3] = 0x10010008
        set wsFixOff[4] = 26
        set wsFixVal[4] = 0x100108EC
        set wsFixOff[5] = 34
        set wsFixVal[5] = 0x1000C100
        set wsFixOff[6] = 76
        set wsFixVal[6] = 0x1000CBD8
        set wsFixOff[7] = 153
        set wsFixVal[7] = 0x100108A8
        set wsFixOff[8] = 14
        set wsFixVal[8] = 0x10083EB0
        set wsFixOff[9] = 140
        set wsFixVal[9] = 0x10083EBC
        set wsFixOff[10] = 14
        set wsFixVal[10] = 0x10083EB8
        set wsFixOff[11] = 23
        set wsFixVal[11] = 0x10083EB4
        set wsFixOff[12] = 38
        set wsFixVal[12] = 0x10083EB8
        set wsFixOff[13] = 53
        set wsFixVal[13] = 0x10083EB4
        set wsFixOff[14] = 80
        set wsFixVal[14] = 0x100787E8
        set wsFixOff[15] = 105
        set wsFixVal[15] = 0x100787E8
        set wsFixOff[16] = 133
        set wsFixVal[16] = 0x100787E4
        set wsFixOff[17] = 193
        set wsFixVal[17] = 0x100787EC
        set wsFixOff[18] = 215
        set wsFixVal[18] = 0x100829C8
        set wsFixOff[19] = 376
        set wsFixVal[19] = 0x100787E8
        set wsFixOff[20] = 416
        set wsFixVal[20] = 0x1007880C
        set wsFixOff[21] = 7
        set wsFixVal[21] = 0x10083EB0
        set wsFixOff[22] = 9
        set wsFixVal[22] = 0x10076F30
        set wsFixOff[23] = 42
        set wsFixVal[23] = 0x10025AB0
        set wsFixOff[24] = 59
        set wsFixVal[24] = 0x10083EBC
        set wsFixOff[25] = 17
        set wsFixVal[25] = 0x6F950D8C
        set wsFixOff[26] = 34
        set wsFixVal[26] = 0x6F950D8C
        set wsFixOff[27] = 55
        set wsFixVal[27] = 0x6F950D88
        set wsFixOff[28] = 221
        set wsFixVal[28] = 0x6F95D54C
        set wsFixOff[29] = 11
        set wsFixVal[29] = 0x1026568C
        set wsFixOff[30] = 26
        set wsFixVal[30] = 0x10265690
        set wsFixOff[31] = 40
        set wsFixVal[31] = 0x10265694
        set wsFixOff[32] = 88
        set wsFixVal[32] = 0x1022C6B0
        set wsFixOff[33] = 102
        set wsFixVal[33] = 0x1020373C
        set wsFixOff[34] = 110
        set wsFixVal[34] = 0x1022C6B0
        set wsFixOff[35] = 133
        set wsFixVal[35] = 0x1022C670
        set wsFixOff[36] = 147
        set wsFixVal[36] = 0x10203740
        set wsFixOff[37] = 155
        set wsFixVal[37] = 0x1022C6E8
        set wsFixOff[38] = 166
        set wsFixVal[38] = 0x1022C6D0
        set wsFixOff[39] = 299
        set wsFixVal[39] = 0x1025684C
        set wsFixOff[40] = 365
        set wsFixVal[40] = 0x1022C70C
        set wsFixOff[41] = 402
        set wsFixVal[41] = 0x1026569C
        set wsFixOff[42] = 17
        set wsFixVal[42] = 0x100C1090
        set wsFixOff[43] = 39
        set wsFixVal[43] = 0x1026569C
        set wsFixOff[44] = 18
        set wsFixVal[44] = 0x10265388
        set wsFixOff[45] = 50
        set wsFixVal[45] = 0x10256840
        set wsFixOff[46] = 57
        set wsFixVal[46] = 0x1022C658
        set wsFixOff[47] = 79
        set wsFixVal[47] = 0x1022C660
        set wsFixOff[48] = 94
        set wsFixVal[48] = 0x1022C664
        set wsFixOff[49] = 104
        set wsFixVal[49] = 0x1022C668
        set wsFixOff[50] = 112
        set wsFixVal[50] = 0x10256840
        set wsFixOff[51] = 126
        set wsFixVal[51] = 0x10265310
        set wsFixOff[52] = 133
        set wsFixVal[52] = 0x102260A0
        set wsFixOff[53] = 141
        set wsFixVal[53] = 0x10265234
        set wsFixOff[54] = 148
        set wsFixVal[54] = 0x10265210
        set wsFixOff[55] = 162
        set wsFixVal[55] = 0x10256840
        set wsFixOff[56] = 223
        set wsFixVal[56] = 0x1022C700
        set wsFixOff[57] = 230
        set wsFixVal[57] = 0x10265214
        set wsFixOff[58] = 251
        set wsFixVal[58] = 0x1022C700
        set wsFixOff[59] = 265
        set wsFixVal[59] = 0x1022C6B4
        set wsFixOff[60] = 276
        set wsFixVal[60] = 0x10256898
        set wsFixOff[61] = 296
        set wsFixVal[61] = 0x1026530C
        set wsFixOff[62] = 310
        set wsFixVal[62] = 0x1022C6B8
        set wsFixOff[63] = 318
        set wsFixVal[63] = 0x10256898
        set wsFixOff[64] = 14
        set wsFixVal[64] = 0x100922E0
        set wsFixOff[65] = 41
        set wsFixVal[65] = 0x10265388
        set wsFixOff[66] = 16
        set wsFixVal[66] = 0x10265664
        set wsFixOff[67] = 29
        set wsFixVal[67] = 0x102569B8
        set wsFixOff[68] = 38
        set wsFixVal[68] = 0x102569BC
        set wsFixOff[69] = 44
        set wsFixVal[69] = 0x102569A8
        set wsFixOff[70] = 49
        set wsFixVal[70] = 0x102656AC
        set wsFixOff[71] = 56
        set wsFixVal[71] = 0x102569A8
        set wsFixOff[72] = 62
        set wsFixVal[72] = 0x102656B0
        set wsFixOff[73] = 73
        set wsFixVal[73] = 0x102656AC
        set wsFixOff[74] = 83
        set wsFixVal[74] = 0x102656B0
        set wsFixOff[75] = 10
        set wsFixVal[75] = 0x10203080
        set wsFixOff[76] = 21
        set wsFixVal[76] = 0x100CBF60
        set wsFixOff[77] = 43
        set wsFixVal[77] = 0x10265664
        set wsFixOff[78] = 1
        set wsFixVal[78] = 0x10265664
        set wsFixOff[79] = 23
        set wsFixVal[79] = 0x10203080
        set wsFixOff[80] = 34
        set wsFixVal[80] = 0x100CBF60
        set wsFixOff[81] = 54
        set wsFixVal[81] = 0x10265664
        set wsCbrSiteRva[0] = 0x00374F9E
        set wsCbrSiteSize[0] = 5
        set wsCbrSiteRva[1] = 0x000A1870
        set wsCbrSiteSize[1] = 7
        set wsCbrSiteRva[2] = 0x000B6D30
        set wsCbrSiteSize[2] = 5
        set wsCbrSiteRva[3] = 0x000B6DEB
        set wsCbrSiteSize[3] = 10
        set wsCbrSiteRva[4] = 0x0034B76B
        set wsCbrSiteSize[4] = 5
        set wsCbrSiteRva[5] = 0x0009BE77
        set wsCbrSiteSize[5] = 5
        set wsCbrSiteRva[6] = 0x00153710
        set wsCbrSiteSize[6] = 6
    endfunction

    private function WS_EnsureTables takes nothing returns nothing
        if wsTablesReady then
            return
        endif
        call WS_InitWords_0()
        call WS_InitWords_1()
        call WS_InitWords_2()
        call WS_InitMetaAndFixes()
        set wsTablesReady = true
    endfunction

    private function WS_GetSpanByte takes integer spanIdx, integer offset returns integer
        local integer absByte = wsSpanByteBase[spanIdx] + offset
        return GetUnsignedByte127a(wsSpanWords[absByte / 4], MHMath_BitwiseAnd(absByte, 3))
    endfunction

    private function WS_GetSpanDword takes integer spanIdx, integer offset returns integer
        return PackBytes127a(WS_GetSpanByte(spanIdx, offset), WS_GetSpanByte(spanIdx, offset + 1), WS_GetSpanByte(spanIdx, offset + 2), WS_GetSpanByte(spanIdx, offset + 3))
    endfunction

    // =========================================================================
    // 1. External War3WideNative.mix Yield Gate & 1.27.0.52240 PE Identity Check
    // =========================================================================

    function WS_Compat_IsExternalMixPresent takes nothing returns boolean
        local integer opWord
        if GetModuleHandleA("War3WideNative.mix") != 0 then
            return true
        endif
        if pGameDLL == 0 or not IsReadableRange127a(pGameDLL + 0x15336E, 6) then
            return false
        endif
        set opWord = MHMath_BitwiseAnd(ReadRealMemory(pGameDLL + 0x15336E), 0xFFFF)
        if opWord != 0x358B then
            return true
        endif
        if ReadRealMemory(pGameDLL + 0x153370) != pGameDLL + 0x94E884 then
            return true
        endif
        return false
    endfunction

    function WS_Compat_CheckGame127aIdentity takes nothing returns boolean
        local string ver
        local integer pe
        if pGameDLL == 0 or not WS_IsBridgeReady() then
            return false
        endif
        set ver = MHGame_GetGameVersion()
        if ver == null or SubString(ver, 0, 5) != "1.27a" then
            return false
        endif
        if not IsReadableRange127a(pGameDLL, 0x1000) then
            return false
        endif
        if MHMath_BitwiseAnd(ReadRealMemory(pGameDLL), 0xFFFF) != 0x5A4D then
            return false
        endif
        set pe = ReadRealMemory(pGameDLL + 0x3C)
        if pe != WS_GAME127A_LFANEW then
            return false
        endif
        if ReadRealMemory(pGameDLL + pe) != 0x00004550 then
            return false
        endif
        if MHMath_BitwiseAnd(ReadRealMemory(pGameDLL + pe + 0x04), 0xFFFF) != 0x014C then
            return false
        endif
        if ReadRealMemory(pGameDLL + pe + 0x08) != WS_GAME127A_STAMP then
            return false
        endif
        if MHMath_BitwiseAnd(ReadRealMemory(pGameDLL + pe + 0x18), 0xFFFF) != 0x010B then
            return false
        endif
        if ReadRealMemory(pGameDLL + pe + 0x50) != WS_GAME127A_SIZE then
            return false
        endif
        return true
    endfunction

    // =========================================================================
    // 2. CBR6 Pre-Existing Detour Chain Resolver (e.g. dz_w3_plugin 0xA1870 / 0x34B76B)
    // =========================================================================

    function WS_Compat_ResolveChainTarget takes integer siteIndex, integer siteRva, integer siteSize returns boolean
        local integer siteAddr
        local integer expectedOp = 0xE9
        local integer cur
        local integer hop = 0
        local integer j
        local integer sAddr
        local integer array seen
        set wsResolvedChainTarget = 0
        if pGameDLL == 0 or siteIndex < 0 or siteIndex > 6 or siteIndex == 3 or siteSize < 5 then
            return false
        endif
        call WS_EnsureTables()
        set siteAddr = pGameDLL + siteRva
        if not IsReadableRange127a(siteAddr, siteSize) then
            return false
        endif
        if siteIndex == 5 then
            set expectedOp = 0xE8
        endif
        if ReadByte(siteAddr) != expectedOp then
            return false
        endif
        set cur = siteAddr + 5 + ReadRealMemory(siteAddr + 1)
        set wsResolvedChainTarget = cur
        loop
            exitwhen hop >= 16
            if not IsExecutableRange127a(cur, 5) then
                set wsResolvedChainTarget = 0
                return false
            endif
            set j = 0
            loop
                exitwhen j >= hop
                if seen[j] == cur then
                    set wsResolvedChainTarget = 0
                    return false
                endif
                set j = j + 1
            endloop
            set j = 0
            loop
                exitwhen j >= 7
                set sAddr = pGameDLL + wsCbrSiteRva[j]
                if WS_U32Ge(cur, sAddr) and WS_U32Lt(cur, sAddr + wsCbrSiteSize[j]) then
                    set wsResolvedChainTarget = 0
                    return false
                endif
                set j = j + 1
            endloop
            set seen[hop] = cur
            if ReadByte(cur) != 0xE9 then
                return true
            endif
            set cur = cur + 5 + ReadRealMemory(cur + 1)
            set hop = hop + 1
        endloop
        set wsResolvedChainTarget = 0
        return false
    endfunction

    function WS_Compat_GetResolvedChainTarget takes nothing returns integer
        return wsResolvedChainTarget
    endfunction

    // =========================================================================
    // 3. PE & Profile Matching Helpers (ydwe_compat.h)
    // =========================================================================

    private function WS_MakeRelBranch takes integer dstBuf, integer siteVa, integer targetVa, integer spanSize, integer opcode returns nothing
        local integer rel = targetVa - (siteVa + 5)
        local integer i = 5
        call WriteByte(dstBuf + 0, opcode)
        call WriteByte(dstBuf + 1, GetUnsignedByte127a(rel, 0))
        call WriteByte(dstBuf + 2, GetUnsignedByte127a(rel, 1))
        call WriteByte(dstBuf + 3, GetUnsignedByte127a(rel, 2))
        call WriteByte(dstBuf + 4, GetUnsignedByte127a(rel, 3))
        loop
            exitwhen i >= spanSize
            call WriteByte(dstBuf + i, 0x90)
            set i = i + 1
        endloop
    endfunction

    private function WS_CheckPeIdentity takes integer modBase, integer stamp, integer imgSize returns boolean
        local integer pe
        if modBase == 0 or not IsReadableRange127a(modBase, 0x1000) then
            return false
        endif
        if ReadByte(modBase) != 0x4D or ReadByte(modBase + 1) != 0x5A then
            return false
        endif
        set pe = ReadRealMemory(modBase + 0x3C)
        if pe < 0x40 or pe > 0x800 then
            return false
        endif
        return ReadRealMemory(modBase + pe) == 0x00004550 and ReadByte(modBase + pe + 4) == 0x4C and ReadByte(modBase + pe + 5) == 0x01 and ReadByte(modBase + pe + 24) == 0x0B and ReadByte(modBase + pe + 25) == 0x01 and ReadRealMemory(modBase + pe + 8) == stamp and ReadRealMemory(modBase + pe + 80) == imgSize
    endfunction

    private function WS_CheckCandidateModule takes integer modBase, integer stamp, integer imgSize returns boolean
        local integer i = 0
        if modBase == 0 or MHMath_BitwiseAnd(modBase, 0xFFFF) != 0 or WS_U32AddOverflows(modBase, imgSize) then
            return false
        endif
        if GetAllocationBase127a(modBase) != modBase or not IsReadableRange127a(modBase, 64) then
            return false
        endif
        if ReadByte(modBase) == 0x4D and ReadByte(modBase + 1) == 0x5A then
            return WS_CheckPeIdentity(modBase, stamp, imgSize)
        endif
        // Zeroed MZ header fallback (manual-mapped DLLs)
        loop
            exitwhen i >= 64
            if ReadByte(modBase + i) != 0 then
                return false
            endif
            set i = i + 1
        endloop
        return true
    endfunction

    private function WS_MatchSpan takes integer modBase, integer spanIdx returns boolean
        local integer rva = wsSpanRva[spanIdx]
        local integer len = wsSpanLen[spanIdx]
        local integer fBase = wsSpanFixBase[spanIdx]
        local integer fCount = wsSpanFixCount[spanIdx]
        local integer pref = wsSpanPrefBase[spanIdx]
        local integer startVa
        local integer i = 0
        local integer k = 0
        local integer expected
        if modBase == 0 or WS_U32AddOverflows(modBase, rva) then
            return false
        endif
        set startVa = modBase + rva
        if not IsExecutableRange127a(startVa, len) then
            return false
        endif
        loop
            exitwhen i >= len
            if k < fCount and wsFixOff[fBase + k] == i then
                set expected = wsFixVal[fBase + k] - pref + modBase
                if ReadRealMemory(startVa + i) != expected then
                    return false
                endif
                set i = i + 4
                set k = k + 1
            else
                if ReadByte(startVa + i) != WS_GetSpanByte(spanIdx, i) then
                    return false
                endif
                set i = i + 1
            endif
        endloop
        return k == fCount
    endfunction

    private function WS_DzProfile takes integer m returns boolean
        return WS_CheckCandidateModule(m, WS_DZ_STAMP, WS_DZ_SIZE) and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_DZ_S0], wsSpanLen[WS_SPAN_DZ_S0]) and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_DZ_S1], wsSpanLen[WS_SPAN_DZ_S1]) and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_DZ_S2], wsSpanLen[WS_SPAN_DZ_S2]) and IsSameAllocationRange127a(m, 0x103BCC, 4) and IsReadableRange127a(m + 0x103BCC, 4) and WS_MatchSpan(m, WS_SPAN_DZ_S0) and WS_MatchSpan(m, WS_SPAN_DZ_S1) and WS_MatchSpan(m, WS_SPAN_DZ_S2)
    endfunction

    private function WS_LoaderProfile takes integer m returns boolean
        return WS_CheckCandidateModule(m, WS_LOADER_STAMP, WS_LOADER_SIZE) and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_LOADER_S0], wsSpanLen[WS_SPAN_LOADER_S0]) and IsSameAllocationRange127a(m, 0x108A8, 4) and IsReadableRange127a(m + 0x108A8, 4) and WS_MatchSpan(m, WS_SPAN_LOADER_S0)
    endfunction

    private function WS_Dz127Profile takes integer m returns boolean
        local integer idx = WS_SPAN_DZ127_S0
        if m == 0 or MHMath_BitwiseAnd(m, 0xFFFF) != 0 or WS_U32AddOverflows(m, WS_DZ127_SIZE) then
            return false
        endif
        if GetAllocationBase127a(m) != m or not WS_CheckPeIdentity(m, WS_DZ127_STAMP, WS_DZ127_SIZE) then
            return false
        endif
        if not IsSameAllocationRange127a(m, 0x83EBC, 4) or not IsReadableRange127a(m + 0x83EBC, 4) then
            return false
        endif
        if not IsSameAllocationRange127a(m, 0x83EB0, 4) or not IsReadableRange127a(m + 0x83EB0, 4) then
            return false
        endif
        loop
            exitwhen idx > WS_SPAN_DZ127_S6
            if not IsSameAllocationRange127a(m, wsSpanRva[idx], wsSpanLen[idx]) or not WS_MatchSpan(m, idx) then
                return false
            endif
            set idx = idx + 1
        endloop
        return true
    endfunction

    private function WS_NativeProjectionBody takes nothing returns boolean
        return WS_MatchSpan(pGameDLL, WS_SPAN_NATIVE_PROJ)
    endfunction

    // =========================================================================
    // 4. KK Fixed & Relocated Contract Resolver (kk_relocated_contract.h)
    // =========================================================================

    private function WS_KkBuildIdentity takes integer m returns boolean
        local integer pe
        local integer machineWord
        local integer sections
        local integer optionalSize
        local integer alignment
        local integer size
        local integer headers
        local integer idx
        if m == 0 or MHMath_BitwiseAnd(m, 0xFFFF) != 0 or GetAllocationBase127a(m) != m or not IsReadableRange127a(m, 0x1000) then
            return false
        endif
        if MHMath_BitwiseAnd(ReadRealMemory(m), 0xFFFF) != 0x5A4D then
            return false
        endif
        set pe = ReadRealMemory(m + 0x3C)
        if pe < 0x40 or pe > 0x800 or ReadRealMemory(m + pe) != 0x00004550 then
            return false
        endif
        set machineWord = ReadRealMemory(m + pe + 4)
        if MHMath_BitwiseAnd(machineWord, 0xFFFF) != 0x014C then
            return false
        endif
        set sections = WS_U32Shr(machineWord, 16)
        set optionalSize = MHMath_BitwiseAnd(ReadRealMemory(m + pe + 20), 0xFFFF)
        if sections <= 0 or sections > 96 or optionalSize < 0xE0 or optionalSize > 0x1000 - pe - 24 then
            return false
        endif
        if MHMath_BitwiseAnd(ReadRealMemory(m + pe + 24), 0xFFFF) != 0x010B then
            return false
        endif
        set alignment = ReadRealMemory(m + pe + 56)
        set size = ReadRealMemory(m + pe + 80)
        set headers = ReadRealMemory(m + pe + 84)
        if alignment < 0x1000 or MHMath_BitwiseAnd(alignment, alignment - 1) != 0 then
            return false
        endif
        if WS_U32Lt(size, 0x2656A0) or MHMath_BitwiseAnd(size, 0xFFF) != 0 or WS_U32AddOverflows(m, size) then
            return false
        endif
        if headers < pe + 24 + optionalSize + sections * 40 or WS_U32Gt(headers, size) then
            return false
        endif
        set idx = WS_SPAN_KK_PROJ_S0
        loop
            exitwhen idx > WS_SPAN_KK_LATE_S2
            if WS_U32Gt(wsSpanRva[idx], size) or WS_U32Gt(wsSpanLen[idx], size - wsSpanRva[idx]) then
                return false
            endif
            set idx = idx + 1
        endloop
        return true
    endfunction

    private function WS_KkFixedProfile takes integer m returns boolean
        return WS_KkBuildIdentity(m) and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_KK_PROJ_S0], wsSpanLen[WS_SPAN_KK_PROJ_S0]) and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_KK_PROJ_S1], wsSpanLen[WS_SPAN_KK_PROJ_S1]) and IsSameAllocationRange127a(m, 0x26569C, 4) and IsReadableRange127a(m + 0x26569C, 4) and WS_MatchSpan(m, WS_SPAN_KK_PROJ_S0) and WS_MatchSpan(m, WS_SPAN_KK_PROJ_S1)
    endfunction

    private function WS_KkRelOffset takes integer k, integer i returns integer
        if k == 1 then
            if i == 0 then
                return 3
            elseif i == 1 then
                return 11
            elseif i == 2 then
                return 25
            elseif i == 3 then
                return 30
            endif
        elseif k == 2 then
            if i == 0 then
                return 0x29
            elseif i == 1 then
                return 0xA6
            elseif i == 2 then
                return 0xB5
            elseif i == 3 then
                return 0xBE
            elseif i == 4 then
                return 0xCE
            endif
        elseif k == 3 then
            if i == 0 then
                return 0
            elseif i == 1 then
                return 8
            elseif i == 2 then
                return 0x16
            elseif i == 3 then
                return 0x1B
            endif
        elseif k == 4 then
            if i == 0 then
                return 0x42
            endif
        elseif k == 5 then
            if i == 0 then
                return 3
            elseif i == 1 then
                return 0x0F
            elseif i == 2 then
                return 0x1D
            elseif i == 3 then
                return 0x22
            endif
        elseif k == 6 then
            if i == 0 then
                return 0x10
            elseif i == 1 then
                return 0x1C
            elseif i == 2 then
                return 0x2A
            elseif i == 3 then
                return 0x2F
            endif
        endif
        return -1
    endfunction

    private function WS_KkInside takes integer p, integer n returns boolean
        return WS_U32Ge(p, wsKkBase) and WS_U32Le(n, wsKkSize) and WS_U32Le(p - wsKkBase, wsKkSize - n)
    endfunction

    private function WS_KkMem takes integer p, integer n, boolean exe returns boolean
        local integer page
        local integer endAddr
        if n <= 0 or not WS_KkInside(p, n) then
            return false
        endif
        if exe then
            if not IsExecutableRange127a(p, n) then
                return false
            endif
        else
            if not IsReadableRange127a(p, n) then
                return false
            endif
        endif
        if GetAllocationBase127a(p) != wsKkBase or GetAllocationBase127a(p + n - 1) != wsKkBase then
            return false
        endif
        set page = MHMath_BitwiseAnd(p, -4096) + 4096
        set endAddr = p + n
        loop
            exitwhen not WS_U32Lt(page, endAddr)
            if GetAllocationBase127a(page) != wsKkBase then
                return false
            endif
            set page = page + 4096
        endloop
        return true
    endfunction

    private function WS_KkSec takes integer p, integer n, integer yesMask, integer noMask returns boolean
        local integer i = 0
        local integer qAt
        local integer qLen
        local integer qFlags
        loop
            exitwhen i >= wsKkSecCount
            set qAt = wsKkSecAt[i]
            set qLen = wsKkSecLen[i]
            set qFlags = wsKkSecFlags[i]
            if WS_U32Ge(p, qAt) and WS_U32Le(n, qLen) and WS_U32Le(p - qAt, qLen - n) then
                return MHMath_BitwiseAnd(qFlags, yesMask) == yesMask and MHMath_BitwiseAnd(qFlags, noMask) == 0
            endif
            set i = i + 1
        endloop
        return false
    endfunction

    private function WS_KkCode takes integer p, integer n returns boolean
        return WS_KkMem(p, n, true) and WS_KkSec(p, n, 0x20000000, 0)
    endfunction

    private function WS_KkTextEquals takes integer atAddr, string expected returns boolean
        local integer pExp = GetStringAddress(expected)
        local integer len = StringLength(expected) + 1
        if pExp == 0 or not WS_KkMem(atAddr, len, false) then
            return false
        endif
        return EqualMemoryBytes(atAddr, pExp, len)
    endfunction

    private function WS_KkOperandValid takes integer oldVal, integer atAddr returns boolean
        local integer roMask = 0x40000000
        local integer noExecWrite = 0xA0000000
        local integer rwMask = -0x7FFFFFFF - 1 // 0x80000000
        local integer execMask = 0x20000000

        // Literal float/double constants in .rdata
        if oldVal == 0x1022C658 then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0
        elseif oldVal == 0x1022C660 then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0x3B03126F
        elseif oldVal == 0x1022C664 then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0x3B449BA6
        elseif oldVal == 0x1022C668 then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0x3B656042
        elseif oldVal == 0x1022C670 then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0x3F000000
        elseif oldVal == 0x1022C6B0 then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0x3F800000
        elseif oldVal == 0x1022C6B4 then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0x3FC00000
        elseif oldVal == 0x1022C6B8 then
            return WS_KkMem(atAddr, 8, false) and WS_KkSec(atAddr, 8, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0 and ReadRealMemory(atAddr + 4) == 0x3FF00000
        elseif oldVal == 0x1022C6D0 then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0x40400000
        elseif oldVal == 0x1022C6E8 then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0x40800000
        elseif oldVal == 0x1022C700 then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0x44CE4000
        elseif oldVal == 0x1022C70C then
            return WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, noExecWrite) and ReadRealMemory(atAddr) == 0xC0000000
        endif

        // Mutable .data globals
        if oldVal == 0x10256898 then
            return MHMath_BitwiseAnd(atAddr, 3) == 0 and WS_KkMem(atAddr, 8, false) and WS_KkSec(atAddr, 8, rwMask, execMask)
        elseif oldVal == 0x10256840 or oldVal == 0x1025684C or oldVal == 0x102569A8 or oldVal == 0x102569B8 or oldVal == 0x102569BC or oldVal == 0x10265210 or oldVal == 0x10265214 or oldVal == 0x10265234 or oldVal == 0x1026530C or oldVal == 0x10265310 or oldVal == 0x10265388 or oldVal == 0x10265664 or oldVal == 0x1026568C or oldVal == 0x10265690 or oldVal == 0x10265694 or oldVal == 0x1026569C or oldVal == 0x102656AC or oldVal == 0x102656B0 then
            return MHMath_BitwiseAnd(atAddr, 3) == 0 and WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, rwMask, execMask)
        endif

        if oldVal == 0x102260A0 then
            return WS_KkSec(atAddr, 16, roMask, noExecWrite) and WS_KkTextEquals(atAddr, "GameUI\\hbar.blp")
        endif
        if oldVal == 0x1020373C or oldVal == 0x10203740 or oldVal == 0x10203080 then
            return MHMath_BitwiseAnd(atAddr, 3) == 0 and WS_KkMem(atAddr, 4, false) and WS_KkSec(atAddr, 4, roMask, execMask)
        endif
        if oldVal == 0x100C1090 or oldVal == 0x100922E0 or oldVal == 0x100CBF60 then
            return WS_KkCode(atAddr, 1)
        endif
        return false
    endfunction

    private function WS_KkCopyMasterToTrial takes nothing returns nothing
        local integer i = 0
        set wsKkTrialCount = wsKkRoleCount
        loop
            exitwhen i >= wsKkRoleCount
            set wsKkTrialOld[i] = wsKkRoleOld[i]
            set wsKkTrialAt[i] = wsKkRoleAt[i]
            set i = i + 1
        endloop
    endfunction

    private function WS_KkCopyTrialToChosen takes nothing returns nothing
        local integer i = 0
        set wsKkChosenCount = wsKkTrialCount
        loop
            exitwhen i >= wsKkTrialCount
            set wsKkChosenOld[i] = wsKkTrialOld[i]
            set wsKkChosenAt[i] = wsKkTrialAt[i]
            set i = i + 1
        endloop
    endfunction

    private function WS_KkCommitChosenToMaster takes nothing returns nothing
        local integer i = 0
        set wsKkRoleCount = wsKkChosenCount
        loop
            exitwhen i >= wsKkChosenCount
            set wsKkRoleOld[i] = wsKkChosenOld[i]
            set wsKkRoleAt[i] = wsKkChosenAt[i]
            set i = i + 1
        endloop
    endfunction

    private function WS_KkTrialBound takes integer oldVal returns integer
        local integer i = 0
        loop
            exitwhen i >= wsKkTrialCount
            if wsKkTrialOld[i] == oldVal then
                return wsKkTrialAt[i]
            endif
            set i = i + 1
        endloop
        return 0
    endfunction

    private function WS_KkMasterBound takes integer oldVal returns integer
        local integer i = 0
        loop
            exitwhen i >= wsKkRoleCount
            if wsKkRoleOld[i] == oldVal then
                return wsKkRoleAt[i]
            endif
            set i = i + 1
        endloop
        return 0
    endfunction

    private function WS_KkTrialBind takes integer oldVal, integer atAddr returns boolean
        local integer i = 0
        loop
            exitwhen i >= wsKkTrialCount
            if wsKkTrialOld[i] == oldVal then
                return wsKkTrialAt[i] == atAddr
            endif
            if wsKkTrialAt[i] == atAddr then
                return false
            endif
            set i = i + 1
        endloop
        if wsKkTrialCount >= 96 then
            return false
        endif
        set wsKkTrialOld[wsKkTrialCount] = oldVal
        set wsKkTrialAt[wsKkTrialCount] = atAddr
        set wsKkTrialCount = wsKkTrialCount + 1
        return true
    endfunction

    private function WS_KkMatchTrial takes integer k, integer atAddr, boolean allowAdd returns boolean
        local integer spanIdx = WS_SPAN_KK_PROJ_S0 + k
        local integer len = wsSpanLen[spanIdx]
        local integer fBase = wsSpanFixBase[spanIdx]
        local integer fCount = wsSpanFixCount[spanIdx]
        local integer f = 0
        local integer r = 0
        local integer j = 0
        local integer rel
        local integer oldVal
        local integer nowVal
        local integer off

        if not WS_KkCode(atAddr, len) then
            return false
        endif
        loop
            exitwhen j >= len
            if f < fCount and j == wsFixOff[fBase + f] then
                set j = j + 4
                set f = f + 1
            else
                set rel = WS_KkRelOffset(k, r)
                if rel != -1 and j == rel + 1 then
                    set j = j + 4
                    set r = r + 1
                else
                    if ReadByte(atAddr + j) != WS_GetSpanByte(spanIdx, j) then
                        return false
                    endif
                    set j = j + 1
                endif
            endif
        endloop

        set j = 0
        loop
            exitwhen j >= fCount
            set oldVal = wsFixVal[fBase + j]
            set nowVal = ReadRealMemory(atAddr + wsFixOff[fBase + j])
            if not WS_KkOperandValid(oldVal, nowVal) then
                return false
            endif
            if allowAdd then
                if not WS_KkTrialBind(oldVal, nowVal) then
                    return false
                endif
            else
                if WS_KkTrialBound(oldVal) != nowVal then
                    return false
                endif
            endif
            set j = j + 1
        endloop

        set j = 0
        loop
            set off = WS_KkRelOffset(k, j)
            exitwhen off == -1
            set oldVal = 0x10000000 + wsSpanRva[spanIdx] + off + 5 + WS_GetSpanDword(spanIdx, off + 1)
            set nowVal = atAddr + off + 5 + ReadRealMemory(atAddr + off + 1)
            if not WS_KkCode(nowVal, 1) then
                return false
            endif
            if allowAdd then
                if not WS_KkTrialBind(oldVal, nowVal) then
                    return false
                endif
            else
                if WS_KkTrialBound(oldVal) != nowVal then
                    return false
                endif
            endif
            set j = j + 1
        endloop
        return true
    endfunction

    private function WS_KkParseSections takes integer baseAddr returns boolean
        local integer pe
        local integer machineWord
        local integer count
        local integer opt
        local integer tab
        local integer size
        local integer headers
        local integer align
        local integer i = 0
        local integer j
        local integer h
        local integer secN
        local integer secR
        local integer flags
        local integer executable = 0
        local integer qR

        if baseAddr == 0 or MHMath_BitwiseAnd(baseAddr, 0xFFFF) != 0 or GetAllocationBase127a(baseAddr) != baseAddr or not IsReadableRange127a(baseAddr, 0x1000) then
            return false
        endif
        if MHMath_BitwiseAnd(ReadRealMemory(baseAddr), 0xFFFF) != 0x5A4D then
            return false
        endif
        set pe = ReadRealMemory(baseAddr + 0x3C)
        if pe < 0x40 or pe > 0x800 or ReadRealMemory(baseAddr + pe) != 0x00004550 then
            return false
        endif
        set machineWord = ReadRealMemory(baseAddr + pe + 4)
        if MHMath_BitwiseAnd(machineWord, 0xFFFF) != 0x014C then
            return false
        endif
        set count = WS_U32Shr(machineWord, 16)
        set opt = MHMath_BitwiseAnd(ReadRealMemory(baseAddr + pe + 20), 0xFFFF)
        if count <= 0 or count > 32 or opt < 0xE0 or opt > 0x1000 - pe - 24 then
            return false
        endif
        if MHMath_BitwiseAnd(ReadRealMemory(baseAddr + pe + 24), 0xFFFF) != 0x010B then
            return false
        endif
        set tab = pe + 24 + opt
        set size = ReadRealMemory(baseAddr + pe + 80)
        set headers = ReadRealMemory(baseAddr + pe + 84)
        set align = ReadRealMemory(baseAddr + pe + 56)
        if align < 0x1000 or MHMath_BitwiseAnd(align, align - 1) != 0 then
            return false
        endif
        if WS_U32Lt(size, 0x10000) or WS_U32Gt(size, 0x2000000) or MHMath_BitwiseAnd(size, 0xFFF) != 0 or WS_U32AddOverflows(baseAddr, size) then
            return false
        endif
        if headers < tab + count * 40 or headers > 0x1000 then
            return false
        endif
        set wsKkBase = baseAddr
        set wsKkSize = size
        set wsKkSecCount = count
        loop
            exitwhen i >= count
            set h = baseAddr + tab + i * 40
            set secN = ReadRealMemory(h + 8)
            set secR = ReadRealMemory(h + 12)
            set flags = ReadRealMemory(h + 36)
            if secN <= 0 or WS_U32Lt(secR, headers) or WS_U32Ge(secR, size) or WS_U32Gt(secN, size - secR) then
                return false
            endif
            set j = 0
            loop
                exitwhen j >= i
                set qR = wsKkSecAt[j] - baseAddr
                if WS_U32Lt(secR, qR + wsKkSecLen[j]) and WS_U32Lt(qR, secR + secN) then
                    return false
                endif
                set j = j + 1
            endloop
            set wsKkSecAt[i] = baseAddr + secR
            set wsKkSecLen[i] = secN
            set wsKkSecFlags[i] = flags
            if MHMath_BitwiseAnd(flags, 0x20000000) != 0 then
                if secN > 0x800000 - executable then
                    return false
                endif
                set executable = executable + secN
            endif
            set i = i + 1
        endloop
        return executable != 0
    endfunction

    // Public worker name required for JASS ExecuteFunc op-budget chunking (16 KiB per worker invocation)
    function WS_Compat_KKScanChunkWorker takes nothing returns nothing
        local integer spanIdx = WS_SPAN_KK_PROJ_S0 + wsScanKind
        local integer b0 = WS_GetSpanByte(spanIdx, 0)
        local integer b1 = WS_GetSpanByte(spanIdx, 1)
        local integer b2 = WS_GetSpanByte(spanIdx, 2)
        local boolean check3 = (wsScanKind != 3 and wsScanKind != 6)
        local integer secAt = wsKkSecAt[wsScanSecIdx]
        local integer off = wsScanOff
        local integer limit = off + 16384
        local integer atAddr
        local boolean prefixOk

        if limit > wsScanEndOff then
            set limit = wsScanEndOff
        endif
        loop
            exitwhen off > limit
            set atAddr = secAt + off
            if ReadByte(atAddr) == b0 then
                set prefixOk = true
                if check3 then
                    if ReadByte(atAddr + 1) != b1 or ReadByte(atAddr + 2) != b2 then
                        set prefixOk = false
                    endif
                endif
                if prefixOk then
                    set wsScanCandidates = wsScanCandidates + 1
                    if wsScanCandidates > 65536 then
                        set wsScanAborted = true
                        set wsScanOff = wsScanEndOff + 1
                        return
                    endif
                    call WS_KkCopyMasterToTrial()
                    if wsScanOldCb == 0 or WS_KkTrialBind(wsScanOldCb, atAddr) then
                        if WS_KkMatchTrial(wsScanKind, atAddr, true) then
                            set wsScanFound = wsScanFound + 1
                            if wsScanFound > 1 then
                                set wsScanAborted = true
                                set wsScanOff = wsScanEndOff + 1
                                return
                            endif
                            call WS_KkCopyTrialToChosen()
                            set wsScanWhere = atAddr
                        endif
                    endif
                endif
            endif
            set off = off + 1
        endloop
        set wsScanOff = off
    endfunction

    private function WS_KkFindRelocated takes integer k, integer oldCallback returns boolean
        local integer spanIdx = WS_SPAN_KK_PROJ_S0 + k
        local integer tLen = wsSpanLen[spanIdx]
        local integer j = 0
        set wsScanKind = k
        set wsScanOldCb = oldCallback
        set wsScanFound = 0
        set wsScanWhere = 0
        set wsScanCandidates = 0
        set wsScanAborted = false

        loop
            exitwhen j >= wsKkSecCount
            if MHMath_BitwiseAnd(wsKkSecFlags[j], 0x20000000) != 0 and wsKkSecLen[j] >= tLen then
                if not WS_KkMem(wsKkSecAt[j], wsKkSecLen[j], true) then
                    return false
                endif
                set wsScanSecIdx = j
                set wsScanOff = 0
                set wsScanEndOff = wsKkSecLen[j] - tLen
                loop
                    exitwhen wsScanOff > wsScanEndOff or wsScanAborted
                    call ExecuteFunc("WS_Compat_KKScanChunkWorker")
                endloop
                if wsScanAborted then
                    return false
                endif
            endif
            set j = j + 1
        endloop

        if wsScanFound != 1 then
            return false
        endif
        call WS_KkCommitChosenToMaster()
        set wsKkSpanAt[k] = wsScanWhere
        return true
    endfunction

    private function WS_KkVerifyImports takes nothing returns boolean
        local integer pe = ReadRealMemory(wsKkBase + 0x3C)
        local integer opt = wsKkBase + pe + 24
        local integer impRva = ReadRealMemory(opt + 104)
        local integer impLen = ReadRealMemory(opt + 108)
        local integer wanted0 = WS_KkMasterBound(0x1020373C)
        local integer wanted1 = WS_KkMasterBound(0x10203740)
        local integer wanted2 = WS_KkMasterBound(0x10203080)
        local boolean seen0 = false
        local boolean seen1 = false
        local boolean seen2 = false
        local boolean endSeen = false
        local integer thunks = 0
        local integer z = 0
        local integer d
        local integer oft
        local integer nameRva
        local integer ft
        local boolean terminated
        local integer index
        local integer thunkAddr
        local integer slotAddr
        local integer hint

        if impRva <= 0 or impLen < 20 or impLen > 0x10000 or not WS_KkMem(wsKkBase + impRva, impLen, false) then
            return false
        endif
        loop
            exitwhen z + 20 > impLen
            set d = wsKkBase + impRva + z
            set oft = ReadRealMemory(d)
            set nameRva = ReadRealMemory(d + 12)
            set ft = ReadRealMemory(d + 16)
            if oft == 0 and ReadRealMemory(d + 4) == 0 and ReadRealMemory(d + 8) == 0 and nameRva == 0 and ft == 0 then
                set endSeen = true
                exitwhen true
            endif
            if oft == 0 or nameRva == 0 or ft == 0 or WS_U32Ge(oft, wsKkSize) or WS_U32Ge(nameRva, wsKkSize) or WS_U32Ge(ft, wsKkSize) then
                return false
            endif
            set terminated = false
            set index = 0
            loop
                exitwhen index >= 4096
                set thunks = thunks + 1
                if thunks > 16384 then
                    return false
                endif
                set thunkAddr = wsKkBase + oft + index * 4
                set slotAddr = wsKkBase + ft + index * 4
                if not WS_KkMem(thunkAddr, 4, false) or not WS_KkMem(slotAddr, 4, false) then
                    return false
                endif
                set hint = ReadRealMemory(thunkAddr)
                if hint == 0 then
                    if ReadRealMemory(slotAddr) != 0 then
                        return false
                    endif
                    set terminated = true
                    exitwhen true
                endif
                if slotAddr == wanted0 then
                    if seen0 or hint < 0 or WS_U32Gt(hint, wsKkSize - 3) or not WS_KkTextEquals(wsKkBase + nameRva, "api-ms-win-crt-math-l1-1-0.dll") or not WS_KkTextEquals(wsKkBase + hint + 2, "sqrt") then
                        return false
                    endif
                    set seen0 = true
                elseif slotAddr == wanted1 then
                    if seen1 or hint < 0 or WS_U32Gt(hint, wsKkSize - 3) or not WS_KkTextEquals(wsKkBase + nameRva, "api-ms-win-crt-math-l1-1-0.dll") or not WS_KkTextEquals(wsKkBase + hint + 2, "tan") then
                        return false
                    endif
                    set seen1 = true
                elseif slotAddr == wanted2 then
                    if seen2 or hint < 0 or WS_U32Gt(hint, wsKkSize - 3) or not WS_KkTextEquals(wsKkBase + nameRva, "KERNEL32.dll") or not WS_KkTextEquals(wsKkBase + hint + 2, "GetCurrentThread") then
                        return false
                    endif
                    set seen2 = true
                endif
                set index = index + 1
            endloop
            if not terminated then
                return false
            endif
            set z = z + 20
        endloop
        return endSeen and seen0 and seen1 and seen2
    endfunction

    private function WS_KkResolveRelocated takes integer baseAddr, integer rootTarget returns boolean
        local integer lateObj
        local integer rwMask = -0x7FFFFFFF - 1
        set wsKkRoleCount = 0
        if not WS_KkParseSections(baseAddr) then
            return false
        endif
        call WS_KkCopyMasterToTrial()
        if not WS_KkTrialBind(0x100C1090, rootTarget) or not WS_KkMatchTrial(0, rootTarget, true) then
            return false
        endif
        call WS_KkCopyTrialToChosen()
        call WS_KkCommitChosenToMaster()
        set wsKkSpanAt[0] = rootTarget

        if not WS_KkFindRelocated(1, 0) then
            return false
        endif
        if not WS_KkFindRelocated(2, 0x100922E0) then
            return false
        endif
        if not WS_KkFindRelocated(3, 0) then
            return false
        endif
        if not WS_KkFindRelocated(4, 0x100CBF60) then
            return false
        endif
        if not WS_KkFindRelocated(5, 0) then
            return false
        endif
        if not WS_KkFindRelocated(6, 0) then
            return false
        endif
        if not WS_KkVerifyImports() then
            return false
        endif

        set wsKkForward = rootTarget + 3
        set wsKkSavedProj = WS_KkMasterBound(0x1026569C)
        set wsKkEarlyCb = WS_KkMasterBound(0x100922E0)
        set wsKkEarlySaved = WS_KkMasterBound(0x10265388)
        set wsKkLateCb = WS_KkMasterBound(0x100CBF60)
        set wsKkLateSaved = WS_KkMasterBound(0x10265664)
        if wsKkSavedProj == 0 or wsKkEarlyCb == 0 or wsKkEarlySaved == 0 or wsKkLateCb == 0 or wsKkLateSaved == 0 then
            return false
        endif
        set lateObj = WS_KkMasterBound(0x102569A8)
        if WS_KkMasterBound(0x102569B8) != lateObj + 16 or WS_KkMasterBound(0x102569BC) != lateObj + 20 then
            return false
        endif
        if not WS_KkMem(lateObj, 24, false) or not WS_KkSec(lateObj, 24, rwMask, 0x20000000) then
            return false
        endif
        return true
    endfunction

    private function WS_KkPreselectProfile takes nothing returns boolean
        local integer m = wsCompatKkBase
        if wsCompatKkRelocated then
            call WS_KkCopyMasterToTrial()
            return m == wsKkBase and GetAllocationBase127a(m) == m and WS_KkMatchTrial(2, wsKkSpanAt[2], false) and WS_KkMatchTrial(3, wsKkSpanAt[3], false)
        endif
        return m != 0 and WS_KkBuildIdentity(m) and GetAllocationBase127a(m) == m and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_KK_PRE_S0], wsSpanLen[WS_SPAN_KK_PRE_S0]) and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_KK_PRE_S1], wsSpanLen[WS_SPAN_KK_PRE_S1]) and IsSameAllocationRange127a(m, 0x265388, 4) and IsReadableRange127a(m + 0x265388, 4) and WS_MatchSpan(m, WS_SPAN_KK_PRE_S0) and WS_MatchSpan(m, WS_SPAN_KK_PRE_S1)
    endfunction

    private function WS_KkLatePreselectProfile takes nothing returns boolean
        local integer m = wsCompatKkBase
        if wsCompatKkRelocated then
            call WS_KkCopyMasterToTrial()
            return m == wsKkBase and GetAllocationBase127a(m) == m and WS_KkMatchTrial(4, wsKkSpanAt[4], false) and WS_KkMatchTrial(5, wsKkSpanAt[5], false) and WS_KkMatchTrial(6, wsKkSpanAt[6], false)
        endif
        return m != 0 and WS_KkBuildIdentity(m) and GetAllocationBase127a(m) == m and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_KK_LATE_S0], wsSpanLen[WS_SPAN_KK_LATE_S0]) and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_KK_LATE_S1], wsSpanLen[WS_SPAN_KK_LATE_S1]) and IsSameAllocationRange127a(m, wsSpanRva[WS_SPAN_KK_LATE_S2], wsSpanLen[WS_SPAN_KK_LATE_S2]) and IsSameAllocationRange127a(m, 0x265664, 4) and IsReadableRange127a(m + 0x265664, 4) and WS_MatchSpan(m, WS_SPAN_KK_LATE_S0) and WS_MatchSpan(m, WS_SPAN_KK_LATE_S1) and WS_MatchSpan(m, WS_SPAN_KK_LATE_S2)
    endfunction

    // =========================================================================
    // 5. Foreign Edit Ledger, Projection Routes & Preselect Entry Setup
    // =========================================================================

    private function WS_PlanForeignEdit takes integer va, integer len, integer afterLo, integer afterHi returns boolean
        local integer i = 0
        local integer b0 = 0
        local integer b1 = 0
        local integer b2 = 0
        local integer b3 = 0
        local integer b4 = 0
        local integer b5 = 0
        local integer b6 = 0
        local integer b7 = 0
        if len <= 0 or len > 8 or wsEditCount >= 2 or not IsExecutableRange127a(va, len) then
            return false
        endif
        if MHMath_BitwiseAnd(va, 0xFFF) + len > 4096 then
            return false
        endif
        loop
            exitwhen i >= wsEditCount
            if WS_U32Lt(va, wsEditVa[i] + wsEditLen[i]) and WS_U32Lt(wsEditVa[i], va + len) then
                return false
            endif
            set i = i + 1
        endloop

        if len > 0 then
            set b0 = ReadByte(va + 0)
        endif
        if len > 1 then
            set b1 = ReadByte(va + 1)
        endif
        if len > 2 then
            set b2 = ReadByte(va + 2)
        endif
        if len > 3 then
            set b3 = ReadByte(va + 3)
        endif
        if len > 4 then
            set b4 = ReadByte(va + 4)
        endif
        if len > 5 then
            set b5 = ReadByte(va + 5)
        endif
        if len > 6 then
            set b6 = ReadByte(va + 6)
        endif
        if len > 7 then
            set b7 = ReadByte(va + 7)
        endif

        set wsEditVa[wsEditCount] = va
        set wsEditLen[wsEditCount] = len
        set wsEditBeforeLo[wsEditCount] = PackBytes127a(b0, b1, b2, b3)
        set wsEditBeforeHi[wsEditCount] = PackBytes127a(b4, b5, b6, b7)
        set wsEditAfterLo[wsEditCount] = afterLo
        set wsEditAfterHi[wsEditCount] = afterHi
        set wsEditCount = wsEditCount + 1
        return true
    endfunction

    private function WS_WriteEditBytes takes integer dst, integer len, integer lo, integer hi returns nothing
        local integer i = 0
        loop
            exitwhen i >= len
            if i < 4 then
                call WriteByte(dst + i, GetUnsignedByte127a(lo, i))
            else
                call WriteByte(dst + i, GetUnsignedByte127a(hi, i - 4))
            endif
            set i = i + 1
        endloop
    endfunction

    private function WS_EqualEditBytes takes integer addr, integer len, integer lo, integer hi returns boolean
        local integer i = 0
        local integer expected
        loop
            exitwhen i >= len
            if i < 4 then
                set expected = GetUnsignedByte127a(lo, i)
            else
                set expected = GetUnsignedByte127a(hi, i - 4)
            endif
            if ReadByte(addr + i) != expected then
                return false
            endif
            set i = i + 1
        endloop
        return true
    endfunction

    private function WS_EmitNativeProjectionBridge takes integer whereAddr returns nothing
        // 14-byte bridge: 8B E5 5D | 55 8B EC 83 E4 F8 | E9 <rel32 -> pGameDLL + 0x0D31D6>
        call WriteByte(whereAddr + 0, 0x8B)
        call WriteByte(whereAddr + 1, 0xE5)
        call WriteByte(whereAddr + 2, 0x5D)
        call WriteByte(whereAddr + 3, 0x55)
        call WriteByte(whereAddr + 4, 0x8B)
        call WriteByte(whereAddr + 5, 0xEC)
        call WriteByte(whereAddr + 6, 0x83)
        call WriteByte(whereAddr + 7, 0xE4)
        call WriteByte(whereAddr + 8, 0xF8)
        call WS_MakeRelBranch(whereAddr + 9, whereAddr + 9, pGameDLL + 0x0D31D6, 5, 0xE9)
    endfunction

    private function WS_IsLegacyProjectionPrologue takes integer addr returns boolean
        return ReadByte(addr + 0) == 0x55 and ReadByte(addr + 1) == 0x8B and ReadByte(addr + 2) == 0xEC and ReadByte(addr + 3) == 0x83 and ReadByte(addr + 4) == 0xE4 and ReadByte(addr + 5) == 0xF8
    endfunction

    private function WS_IsLegacyPreselectPrologue takes integer addr returns boolean
        return ReadByte(addr + 0) == 0x55 and ReadByte(addr + 1) == 0x8B and ReadByte(addr + 2) == 0xEC and ReadByte(addr + 3) == 0x6A and ReadByte(addr + 4) == 0xFF
    endfunction

    private function WS_FollowProjectionChain takes integer p, integer depth returns boolean
        local integer i = 0
        local integer m
        if depth >= 12 or not IsExecutableRange127a(p, 6) then
            return false
        endif
        loop
            exitwhen i >= depth
            if wsFollowSeen[i] == p then
                return false
            endif
            set i = i + 1
        endloop
        set wsFollowSeen[depth] = p
        if p == pGameDLL + 0x0D31D0 then
            return false
        endif

        set m = GetAllocationBase127a(p)
        if m != 0 and WS_U32Ge(p, m) then
            if p - m == 0x5D7E0 and WS_DzProfile(m) then
                set wsCompatDzBase = m
            elseif p - m == 0x9689 and WS_LoaderProfile(m) then
                set wsCompatLoaderBase = m
            endif
        endif

        if wsCompatDzBase != 0 and p == wsCompatDzBase + 0x5D7E0 then
            if not WS_DzProfile(wsCompatDzBase) then
                return false
            endif
            if not WS_PlanForeignEdit(wsCompatDzBase + 0x5D7F3, 2, PackBytes127a(0xEB, 0x42, 0, 0), 0) then
                return false
            endif
            return WS_FollowProjectionChain(ReadRealMemory(wsCompatDzBase + 0x103BCC), depth + 1)
        endif

        if wsCompatLoaderBase != 0 and p == wsCompatLoaderBase + 0x9689 then
            if not WS_LoaderProfile(wsCompatLoaderBase) then
                return false
            endif
            if not WS_PlanForeignEdit(wsCompatLoaderBase + 0x96B1, 2, PackBytes127a(0xEB, 0x35, 0, 0), 0) then
                return false
            endif
            return WS_FollowProjectionChain(ReadRealMemory(wsCompatLoaderBase + 0x108A8), depth + 1)
        endif

        if WS_IsLegacyProjectionPrologue(p) then
            if not IsExecutableRange127a(p, 11) or ReadByte(p + 6) != 0xE9 then
                return false
            endif
            return p + 11 + ReadRealMemory(p + 7) == pGameDLL + 0x0D31D6
        endif

        if ReadByte(p) == 0xE9 then
            return WS_FollowProjectionChain(p + 5 + ReadRealMemory(p + 1), depth + 1)
        endif
        return false
    endfunction

    private function WS_PlanDirectBranch6 takes integer siteVa, integer destVa returns boolean
        local integer rel = destVa - (siteVa + 5)
        local integer lo = PackBytes127a(0xE9, GetUnsignedByte127a(rel, 0), GetUnsignedByte127a(rel, 1), GetUnsignedByte127a(rel, 2))
        local integer hi = PackBytes127a(GetUnsignedByte127a(rel, 3), 0x90, 0, 0)
        return WS_PlanForeignEdit(siteVa, 6, lo, hi)
    endfunction

    private function WS_KnownDzNativeRoute takes integer coreAddr, integer target returns boolean
        local integer baseAddr = GetAllocationBase127a(target)
        if baseAddr == 0 or target != baseAddr + 0x5D7E0 or not WS_DzProfile(baseAddr) then
            return false
        endif
        if not WS_NativeProjectionBody() then
            set wsCompatError = 466
            return false
        endif
        set wsCompatDzBase = baseAddr
        set wsCompatBridgeAddr = coreAddr + WS_COMPAT_BRIDGE_OFF
        set wsCompatBridgeUsed = true
        call WS_EmitNativeProjectionBridge(wsCompatBridgeAddr)
        if not WS_PlanForeignEdit(baseAddr + 0x5D7F3, 2, PackBytes127a(0xEB, 0x42, 0, 0), 0) then
            set wsCompatError = 469
            return false
        endif
        if not WS_PlanDirectBranch6(baseAddr + 0x5D837, wsCompatBridgeAddr) then
            set wsCompatError = 469
            return false
        endif
        return true
    endfunction

    private function WS_KnownDz127NativeRoute takes integer coreAddr, integer target returns boolean
        local integer baseAddr = GetAllocationBase127a(target)
        if baseAddr == 0 or target != baseAddr + 0x25AB0 or not WS_Dz127Profile(baseAddr) then
            return false
        endif
        if not WS_NativeProjectionBody() then
            set wsCompatError = 466
            return false
        endif
        set wsCompatDz127Base = baseAddr
        set wsCompatBridgeAddr = coreAddr + WS_COMPAT_BRIDGE_OFF
        set wsCompatBridgeUsed = true
        call WS_EmitNativeProjectionBridge(wsCompatBridgeAddr)
        if not WS_PlanForeignEdit(baseAddr + 0x25AC3, 2, PackBytes127a(0xEB, 0x42, 0, 0), 0) then
            set wsCompatError = 469
            return false
        endif
        if not WS_PlanDirectBranch6(baseAddr + 0x25B07, wsCompatBridgeAddr) then
            set wsCompatError = 469
            return false
        endif
        return true
    endfunction

    private function WS_KnownKkNativeRoute takes integer coreAddr, integer target returns boolean
        local integer baseAddr = GetAllocationBase127a(target)
        local integer forwardVa
        if baseAddr == 0 then
            return false
        endif
        set wsCompatKkRelocated = false
        if target == baseAddr + 0xC1090 and WS_KkFixedProfile(baseAddr) then
            set forwardVa = baseAddr + 0xC1093
            set wsKkEarlyCb = baseAddr + 0x922E0
            set wsKkEarlySaved = baseAddr + 0x265388
            set wsKkLateCb = baseAddr + 0xCBF60
            set wsKkLateSaved = baseAddr + 0x265664
        else
            if not WS_KkResolveRelocated(baseAddr, target) then
                return false
            endif
            set wsCompatKkRelocated = true
            set forwardVa = wsKkForward
        endif
        if not WS_NativeProjectionBody() then
            set wsCompatError = 466
            return false
        endif
        set wsCompatKkBase = baseAddr
        set wsCompatBridgeAddr = coreAddr + WS_COMPAT_BRIDGE_OFF
        set wsCompatBridgeUsed = true
        call WS_EmitNativeProjectionBridge(wsCompatBridgeAddr)
        if not WS_PlanDirectBranch6(forwardVa, wsCompatBridgeAddr) then
            set wsCompatError = 469
            return false
        endif
        return true
    endfunction

    private function WS_PreselectSavedValid takes integer saved, boolean isLate returns boolean
        if saved == 0 or saved == pGameDLL + 0x374E60 or saved == wsKkLateCb then
            return false
        endif
        if not isLate and saved == wsKkEarlyCb then
            return false
        endif
        return IsExecutableRange127a(saved, 5)
    endfunction

    private function WS_EmitPreselectAcceptStub takes integer coreAddr, integer extAddr returns nothing
        local integer argsAddr = coreAddr + WS_COMPAT_KPS_ARGS_OFF
        local integer stubAddr = coreAddr + WS_COMPAT_KPS_STUB_OFF
        call WriteRealMemory(argsAddr + 0x00, extAddr)
        call WriteRealMemory(argsAddr + 0x04, extAddr + 0xE000)
        call WriteRealMemory(argsAddr + 0x08, pGameDLL + 0x374E60)
        call WriteRealMemory(argsAddr + 0x0C, wsKkEarlyCb)
        call WriteRealMemory(argsAddr + 0x10, wsKkLateCb)
        call WriteRealMemory(argsAddr + 0x14, wsKkEarlySaved)
        call WriteRealMemory(argsAddr + 0x18, wsCompatHpSaved)
        call WriteRealMemory(argsAddr + 0x1C, wsKkLateSaved)
        call WriteRealMemory(stubAddr + 0x00, 0x223344B9)
        call WriteRealMemory(stubAddr + 0x04, 0x24448B11)
        call WriteRealMemory(stubAddr + 0x08, 0x75013B04)
        call WriteRealMemory(stubAddr + 0x0C, 0x24448B44)
        call WriteRealMemory(stubAddr + 0x10, 0x04413B08)
        call WriteRealMemory(stubAddr + 0x14, 0x518B3B75)
        call WriteRealMemory(stubAddr + 0x18, 0x3B028B14)
        call WriteRealMemory(stubAddr + 0x1C, 0x31751841)
        call WriteRealMemory(stubAddr + 0x20, 0x8008518B)
        call WriteRealMemory(stubAddr + 0x24, 0x2975E93A)
        call WriteRealMemory(stubAddr + 0x28, 0x8D01428B)
        call WriteRealMemory(stubAddr + 0x2C, 0x3B050244)
        call WriteRealMemory(stubAddr + 0x30, 0x17740C41)
        call WriteRealMemory(stubAddr + 0x34, 0x7510413B)
        call WriteRealMemory(stubAddr + 0x38, 0x1C418B18)
        call WriteRealMemory(stubAddr + 0x3C, 0xC085008B)
        call WriteRealMemory(stubAddr + 0x40, 0xD0390F74)
        call WriteRealMemory(stubAddr + 0x44, 0x413B0B74)
        call WriteRealMemory(stubAddr + 0x48, 0xB8067410)
        call WriteRealMemory(stubAddr + 0x4C, 0x00000001)
        call WriteRealMemory(stubAddr + 0x50, 0xC3C031C3)
        // Patch immediate of 'mov ecx, imm32' at stubAddr + 1 -> argsAddr
        call WriteByte(stubAddr + 1, GetUnsignedByte127a(argsAddr, 0))
        call WriteByte(stubAddr + 2, GetUnsignedByte127a(argsAddr, 1))
        call WriteByte(stubAddr + 3, GetUnsignedByte127a(argsAddr, 2))
        call WriteByte(stubAddr + 4, GetUnsignedByte127a(argsAddr, 3))
    endfunction

    private function WS_PreparePreselectEntry takes integer coreAddr, integer extAddr returns boolean
        local integer outHp = coreAddr + WS_COMPAT_HP_OUT_OFF
        local integer site = pGameDLL + 0x374E60
        local integer target
        local integer saved

        call WriteByte(outHp + 0, 0x55)
        call WriteByte(outHp + 1, 0x8B)
        call WriteByte(outHp + 2, 0xEC)
        call WriteByte(outHp + 3, 0x6A)
        call WriteByte(outHp + 4, 0xFF)
        call WriteRealMemory(extAddr + 0x3AC, 0)
        call WriteRealMemory(extAddr + 0x3B0, 0)

        set wsCompatHpPreserved = false
        set wsCompatHpLateReady = false
        set wsCompatHpSaved = 0
        set wsCompatHpLateSavedInit = 0

        if not IsExecutableRange127a(site, 5) then
            set wsCompatError = 470
            return false
        endif
        if WS_IsLegacyPreselectPrologue(site) then
            return true
        endif
        if wsCompatKkBase == 0 then
            // Non-KK takeover: restores stock 55 8B EC 6A FF at Game + 0x374E60
            return true
        endif
        if ReadByte(site) != 0xE9 then
            set wsCompatError = 470
            return false
        endif
        set target = site + 5 + ReadRealMemory(site + 1)
        if (target != wsKkEarlyCb and target != wsKkLateCb) or not WS_KkPreselectProfile() then
            set wsCompatError = 470
            return false
        endif
        set saved = ReadRealMemory(wsKkEarlySaved)
        if not WS_PreselectSavedValid(saved, false) then
            set wsCompatError = 471
            return false
        endif
        set wsCompatHpLateReady = WS_KkLatePreselectProfile()
        if target == wsKkLateCb then
            if not wsCompatHpLateReady then
                set wsCompatError = 470
                return false
            endif
            set wsCompatHpLateSavedInit = ReadRealMemory(wsKkLateSaved)
            if not WS_PreselectSavedValid(wsCompatHpLateSavedInit, true) then
                set wsCompatError = 471
                return false
            endif
        endif
        set wsCompatHpSaved = saved
        set wsCompatHpPreserved = true
        call CopyMemoryBytes(outHp, site, 5)
        if wsCompatHpLateReady then
            call WS_EmitPreselectAcceptStub(coreAddr, extAddr)
            call WriteRealMemory(extAddr + 0x3AC, coreAddr + WS_COMPAT_KPS_STUB_OFF)
            call WriteRealMemory(extAddr + 0x3B0, 0x3153504B) // "KPS1"
        endif
        return true
    endfunction

    function WS_Compat_PrepareHooks takes integer coreAddr, integer extAddr returns boolean
        local integer outProj
        local integer projSite
        if pGameDLL == 0 or coreAddr == 0 or extAddr == 0 then
            return false
        endif
        call WS_EnsureTables()

        set wsCompatError = 0
        set wsCompatCore = coreAddr
        set wsCompatExt = extAddr
        set wsCompatTarget = 0
        set wsCompatDzBase = 0
        set wsCompatLoaderBase = 0
        set wsCompatDz127Base = 0
        set wsCompatKkBase = 0
        set wsCompatKkRelocated = false
        set wsCompatBridgeAddr = 0
        set wsCompatBridgeUsed = false
        set wsCompatKeepProjection = false
        set wsEditCount = 0
        set wsEditPublished = 0

        set outProj = coreAddr + WS_COMPAT_PROJ_OUT_OFF
        call WriteByte(outProj + 0, 0x55)
        call WriteByte(outProj + 1, 0x8B)
        call WriteByte(outProj + 2, 0xEC)
        call WriteByte(outProj + 3, 0x83)
        call WriteByte(outProj + 4, 0xE4)
        call WriteByte(outProj + 5, 0xF8)

        set projSite = pGameDLL + 0x0D31D0
        if not IsExecutableRange127a(projSite, 6) then
            set wsCompatError = 450
            return false
        endif

        if not WS_IsLegacyProjectionPrologue(projSite) then
            if ReadByte(projSite) != 0xE9 then
                set wsCompatError = 452
                return false
            endif
            set wsCompatTarget = projSite + 5 + ReadRealMemory(projSite + 1)
            if not WS_FollowProjectionChain(wsCompatTarget, 0) or wsEditCount == 0 then
                set wsEditCount = 0
                set wsCompatDzBase = 0
                set wsCompatLoaderBase = 0
                if not WS_KnownDzNativeRoute(coreAddr, wsCompatTarget) and not WS_KnownDz127NativeRoute(coreAddr, wsCompatTarget) and not WS_KnownKkNativeRoute(coreAddr, wsCompatTarget) then
                    set wsEditCount = 0
                    if wsCompatError == 0 then
                        set wsCompatError = 452
                    endif
                    return false
                endif
            endif
            call CopyMemoryBytes(outProj, projSite, 6)
            set wsCompatKeepProjection = true
        endif

        if not WS_PreparePreselectEntry(coreAddr, extAddr) then
            return false
        endif

        // Persist diagnostic summary inside coreAddr + 0x128A0
        call WriteRealMemory(coreAddr + WS_COMPAT_SUMMARY_OFF + 0x00, wsEditCount)
        call WriteRealMemory(coreAddr + WS_COMPAT_SUMMARY_OFF + 0x04, wsCompatDzBase)
        call WriteRealMemory(coreAddr + WS_COMPAT_SUMMARY_OFF + 0x08, wsCompatLoaderBase)
        call WriteRealMemory(coreAddr + WS_COMPAT_SUMMARY_OFF + 0x0C, wsCompatDz127Base)
        call WriteRealMemory(coreAddr + WS_COMPAT_SUMMARY_OFF + 0x10, wsCompatKkBase)
        call WriteRealMemory(coreAddr + WS_COMPAT_SUMMARY_OFF + 0x14, wsCompatBridgeAddr)
        return true
    endfunction

    function WS_Compat_GetProjectionAfterAddr takes integer coreAddr returns integer
        return coreAddr + WS_COMPAT_PROJ_OUT_OFF
    endfunction

    function WS_Compat_GetPreselectAfterAddr takes integer coreAddr returns integer
        return coreAddr + WS_COMPAT_HP_OUT_OFF
    endfunction

    function WS_Compat_GetLastError takes nothing returns integer
        return wsCompatError
    endfunction

    function WS_Compat_VerifyBeforePublish takes nothing returns boolean
        local integer i = 0
        if wsCompatHpPreserved then
            if not EqualMemoryBytes(pGameDLL + 0x374E60, wsCompatCore + WS_COMPAT_HP_OUT_OFF, 5) then
                set wsCompatError = 472
                return false
            endif
            if ReadRealMemory(wsKkEarlySaved) != wsCompatHpSaved then
                set wsCompatError = 472
                return false
            endif
        endif
        if wsCompatBridgeUsed then
            if not WS_NativeProjectionBody() then
                set wsCompatError = 466
                return false
            endif
        endif
        loop
            exitwhen i >= wsEditCount
            if not WS_EqualEditBytes(wsEditVa[i], wsEditLen[i], wsEditBeforeLo[i], wsEditBeforeHi[i]) then
                set wsCompatError = 456
                return false
            endif
            set i = i + 1
        endloop
        return true
    endfunction

    function WS_Compat_RollbackForeignEdits takes nothing returns boolean
        local integer i = wsEditPublished
        local integer va
        local integer len
        local integer oldProt
        local boolean ok = true
        loop
            exitwhen i <= 0
            set i = i - 1
            set va = wsEditVa[i]
            set len = wsEditLen[i]
            if WS_EqualEditBytes(va, len, wsEditAfterLo[i], wsEditAfterHi[i]) then
                set oldProt = ChangeMemoryProtection(va, len, 0x40)
                if oldProt == 0 then
                    set ok = false
                else
                    call WS_WriteEditBytes(va, len, wsEditBeforeLo[i], wsEditBeforeHi[i])
                    if not WS_EqualEditBytes(va, len, wsEditBeforeLo[i], wsEditBeforeHi[i]) then
                        set ok = false
                    endif
                    if not FlushCodeRange(va, len) then
                        set ok = false
                    endif
                    if ChangeMemoryProtection(va, len, oldProt) == 0 then
                        set ok = false
                    endif
                endif
            elseif not WS_EqualEditBytes(va, len, wsEditBeforeLo[i], wsEditBeforeHi[i]) then
                set ok = false
            endif
        endloop
        set wsEditPublished = 0
        return ok
    endfunction

    function WS_Compat_CommitForeignEdits takes nothing returns boolean
        local integer i = 0
        local integer va
        local integer len
        local integer oldProt
        set wsEditPublished = 0
        if not WS_Compat_VerifyBeforePublish() then
            return false
        endif
        loop
            exitwhen i >= wsEditCount
            set va = wsEditVa[i]
            set len = wsEditLen[i]
            set oldProt = ChangeMemoryProtection(va, len, 0x40)
            if oldProt == 0 then
                set wsCompatError = 457
                call WS_Compat_RollbackForeignEdits()
                return false
            endif
            set wsEditPublished = i + 1
            call WS_WriteEditBytes(va, len, wsEditAfterLo[i], wsEditAfterHi[i])
            if not WS_EqualEditBytes(va, len, wsEditAfterLo[i], wsEditAfterHi[i]) or not FlushCodeRange(va, len) or ChangeMemoryProtection(va, len, oldProt) == 0 then
                set wsCompatError = 457
                call ChangeMemoryProtection(va, len, oldProt)
                call WS_Compat_RollbackForeignEdits()
                return false
            endif
            set i = i + 1
        endloop
        return true
    endfunction

    private function Init takes nothing returns nothing
    endfunction

endlibrary
