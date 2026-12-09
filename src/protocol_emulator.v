module protocol_emulator (
    uio_in,
    clear,
    clock,
    ui_in,
    uo_out,
    uio_out,
    uio_oe
);

    input [7:0] uio_in;
    input clear;
    input clock;
    input [7:0] ui_in;
    output [7:0] uo_out;
    output [7:0] uio_out;
    output [7:0] uio_oe;

    wire _343;
    wire _344;
    wire [1:0] _341;
    wire [1:0] _340;
    wire _342;
    wire _345;
    wire [1:0] _338;
    wire [1:0] _337;
    wire _339;
    wire _346;
    wire _333;
    wire _334;
    wire [1:0] _330;
    wire _332;
    wire _335;
    wire [1:0] _327;
    wire _329;
    wire _336;
    wire _323;
    wire _324;
    wire [1:0] _320;
    wire _322;
    wire _325;
    wire [1:0] _317;
    wire _319;
    wire _326;
    wire _313;
    wire _314;
    wire [1:0] _310;
    wire _312;
    wire _315;
    wire [1:0] _307;
    wire _309;
    wire _316;
    wire _303;
    wire _304;
    wire [1:0] _300;
    wire _302;
    wire _305;
    wire [1:0] _297;
    wire _299;
    wire _306;
    wire _293;
    wire _294;
    wire [1:0] _290;
    wire _292;
    wire _295;
    wire [1:0] _287;
    wire _289;
    wire _296;
    wire _283;
    wire _284;
    wire [1:0] _280;
    wire _282;
    wire _285;
    wire [1:0] _277;
    wire _279;
    wire _286;
    wire _273;
    wire _274;
    wire [1:0] _267;
    wire _269;
    wire _275;
    wire [1:0] _264;
    wire _266;
    wire _276;
    wire [7:0] _347;
    wire _386;
    wire [1:0] _383;
    wire _385;
    wire _387;
    wire _381;
    wire [1:0] _378;
    wire _380;
    wire _382;
    wire _376;
    wire [1:0] _373;
    wire _375;
    wire _377;
    wire _371;
    wire [1:0] _368;
    wire _370;
    wire _372;
    wire _366;
    wire [1:0] _363;
    wire _365;
    wire _367;
    wire _361;
    wire [1:0] _358;
    wire _360;
    wire _362;
    wire _356;
    wire [1:0] _353;
    wire _355;
    wire _357;
    wire _351;
    wire [1:0] _348;
    wire _350;
    wire _352;
    wire [7:0] _388;
    wire [15:0] _419;
    wire _968;
    wire [14:0] _967;
    wire [15:0] _969;
    wire [15:0] _963;
    wire [15:0] _956;
    wire [15:0] _949;
    wire [15:0] _942;
    wire [1:0] _934;
    wire [13:0] _927;
    wire [15:0] _935;
    wire [7:0] _922;
    wire [15:0] _926;
    wire [15:0] _921;
    wire [6:0] _913;
    wire [15:0] _917;
    wire [5:0] _908;
    wire [15:0] _912;
    wire [15:0] _907;
    wire [11:0] _898;
    wire [15:0] _902;
    wire [15:0] _894;
    wire [15:0] _887;
    wire [15:0] _880;
    wire [15:0] _873;
    wire [9:0] _861;
    wire [15:0] _865;
    wire [15:0] _860;
    wire [15:0] _866;
    wire [15:0] _855;
    wire [15:0] _847;
    wire [15:0] _842;
    wire [15:0] _848;
    wire [15:0] _837;
    wire _825;
    wire [15:0] _829;
    wire _817;
    wire [15:0] _821;
    wire [15:0] _830;
    wire [2:0] _773;
    wire _774;
    wire _775;
    wire [15:0] _812;
    wire _731;
    wire _732;
    wire [15:0] _769;
    wire [15:0] _813;
    wire [14:0] _725;
    wire [15:0] _726;
    wire [15:0] _723;
    wire [15:0] _718;
    wire [15:0] _724;
    wire [10:0] _708;
    wire [15:0] _712;
    wire [15:0] _707;
    wire [15:0] _713;
    wire [12:0] _697;
    wire [15:0] _701;
    wire [15:0] _696;
    wire [15:0] _702;
    wire [15:0] _690;
    wire [15:0] _685;
    wire [15:0] _691;
    wire [15:0] _679;
    wire [15:0] _674;
    wire [15:0] _680;
    wire [15:0] _668;
    wire [15:0] _663;
    wire [15:0] _669;
    wire [15:0] _658;
    wire [15:0] _652;
    wire [15:0] _647;
    wire [15:0] _653;
    wire [15:0] _642;
    wire [15:0] _637;
    wire [15:0] _629;
    wire [15:0] _624;
    wire [15:0] _630;
    wire [15:0] _619;
    wire _607;
    wire [15:0] _611;
    wire _599;
    wire [15:0] _603;
    wire [15:0] _612;
    wire _556;
    wire _557;
    wire [15:0] _594;
    wire _513;
    wire _514;
    wire [15:0] _551;
    wire [15:0] _595;
    wire [15:0] _507;
    wire [15:0] _502;
    wire [15:0] _508;
    wire [15:0] _496;
    wire [15:0] _491;
    wire [15:0] _497;
    wire [15:0] _485;
    wire [15:0] _480;
    wire [15:0] _486;
    wire [15:0] _474;
    wire [15:0] _469;
    wire [15:0] _475;
    wire [15:0] _463;
    wire [15:0] _458;
    wire [15:0] _464;
    wire [15:0] _452;
    wire [15:0] _447;
    wire [15:0] _453;
    wire [15:0] _439;
    reg [15:0] _964;
    wire [15:0] _965;
    wire [15:0] _966;
    wire [4:0] _410;
    wire _411;
    wire _412;
    wire _405;
    wire _400;
    wire _404;
    wire _406;
    wire _413;
    wire [15:0] _970;
    wire [15:0] _971;
    wire [15:0] _3;
    reg [15:0] host_miso_shift;
    wire _8393;
    wire _8392;
    wire _8390;
    wire _8391;
    wire [2:0] _8387;
    wire _8388;
    wire _8386;
    wire _8384;
    wire _8385;
    wire [1:0] _8378;
    wire [2:0] _8379;
    wire _5043;
    wire _5038;
    wire _5033;
    wire _5031;
    wire _5034;
    wire _5035;
    wire [6:0] _5026;
    wire _5027;
    wire _5025;
    wire _5028;
    wire _5029;
    wire _5036;
    wire _5039;
    wire _8373;
    wire [2:0] _8349;
    wire _523;
    wire _8343;
    wire _8341;
    wire _8339;
    wire _8337;
    wire [3:0] _1021;
    wire [3:0] _8300;
    wire [3:0] _8301;
    wire [1:0] _8295;
    wire [3:0] _8296;
    wire [3:0] _8292;
    wire [3:0] _8291;
    wire _8290;
    wire [3:0] _8293;
    wire _8289;
    wire [3:0] _8297;
    wire [3:0] _8298;
    wire _1230;
    wire _522;
    wire _1195;
    wire _1194;
    wire _1196;
    wire _1197;
    wire _1186;
    wire _1188;
    wire _1191;
    wire _1183;
    wire _1170;
    wire [2:0] _1025;
    wire [15:0] _8283;
    wire [5:0] _8273;
    wire [7:0] _988;
    wire [6:0] _981;
    wire _982;
    wire _979;
    wire _983;
    wire _986;
    wire [7:0] _989;
    wire [7:0] _4;
    reg [7:0] cfg_t0_start;
    wire [1:0] _1248;
    wire [1:0] _1242;
    wire [1:0] _1240;
    wire _1241;
    wire [1:0] _1243;
    wire _1238;
    wire [1:0] _1244;
    wire [1:0] _1245;
    wire [1:0] _1246;
    wire [1:0] _1247;
    wire [1:0] _1249;
    wire [1:0] _5;
    wire [1:0] _6;
    reg [1:0] t0_page;
    wire [7:0] _8274;
    wire [7:0] _1255;
    wire [6:0] _1251;
    wire _1252;
    wire _1250;
    wire _1253;
    wire _1254;
    wire [7:0] _1256;
    wire [7:0] _7;
    reg [7:0] cfg_t0_timeout_vector;
    wire _8272;
    wire [7:0] _8275;
    wire [7:0] _8269;
    wire [7:0] _8270;
    wire [15:0] _1264;
    wire [15:0] _1265;
    wire [15:0] _1266;
    wire [15:0] _1267;
    wire [15:0] _1268;
    wire [15:0] _1270;
    wire [15:0] _8;
    wire [15:0] _9;
    reg [15:0] t0_wait_count;
    wire [6:0] _1272;
    wire _1273;
    wire _1271;
    wire _1274;
    wire _1275;
    wire [15:0] _1276;
    wire [15:0] _10;
    reg [15:0] cfg_t0_timeout;
    wire _1277;
    wire _1262;
    wire _1259;
    wire _1258;
    wire _1260;
    wire _1261;
    wire _1263;
    wire _1278;
    wire _1280;
    wire _1281;
    wire _1282;
    wire _1284;
    wire _11;
    wire _12;
    reg t0_waiting;
    wire [15:0] _1179;
    wire _1181;
    wire _1172;
    wire _1182;
    wire _1168;
    wire _1166;
    wire _1165;
    wire _1164;
    wire _1163;
    wire _1162;
    wire _1161;
    wire _1160;
    wire _1159;
    wire [2:0] _1027;
    reg _1167;
    wire _1169;
    wire _8265;
    wire _8264;
    wire _8266;
    wire _8267;
    wire _8260;
    wire _8259;
    wire _8257;
    wire _8258;
    wire _8254;
    wire _8255;
    wire _8256;
    wire [15:0] _8239;
    wire [2:0] _8236;
    wire _8237;
    wire [15:0] _8240;
    wire _8233;
    wire [15:0] _8234;
    wire _8228;
    wire [15:0] _8229;
    wire [15:0] _8230;
    wire _8224;
    wire [15:0] _8225;
    wire [15:0] _8184;
    wire [15:0] _8183;
    wire [15:0] _8182;
    wire [15:0] _8181;
    wire [3:0] _8177;
    wire [15:0] _8178;
    wire [1:0] _8174;
    reg [15:0] _8175;
    wire _8173;
    wire [15:0] _8179;
    wire [15:0] _8180;
    wire [15:0] _8207;
    wire _8205;
    wire [15:0] _8208;
    wire [1:0] _8198;
    wire _8200;
    wire [15:0] _8201;
    wire _1966;
    wire [1:0] _1967;
    wire [3:0] _1968;
    wire [7:0] _1969;
    wire [15:0] _1970;
    wire [31:0] _1971;
    wire [31:0] _1344;
    wire [6:0] _1286;
    wire _1287;
    wire _1285;
    wire _1288;
    wire _1289;
    wire [15:0] _1290;
    wire [15:0] _13;
    reg [15:0] cfg_t0_crc_init_lo;
    wire [6:0] _1292;
    wire _1293;
    wire _1291;
    wire _1294;
    wire _1295;
    wire [15:0] _1296;
    wire [15:0] _14;
    reg [15:0] cfg_t0_crc_init_hi;
    wire [31:0] _1575;
    wire [15:0] _1572;
    wire [31:0] _1573;
    wire [31:0] _1574;
    wire [31:0] _1576;
    wire [31:0] _1577;
    wire _1570;
    wire [31:0] _1578;
    wire _1558;
    wire _1557;
    wire _1556;
    wire _1555;
    wire _1554;
    wire _1553;
    wire _1552;
    wire _1551;
    wire _1550;
    wire _1549;
    wire _1548;
    wire _1547;
    wire _1546;
    wire _1545;
    wire _1544;
    wire _1543;
    wire [4:0] _1540;
    wire [4:0] _1541;
    wire [3:0] _1542;
    reg _1559;
    wire [15:0] _1537;
    wire [15:0] _1538;
    wire _1539;
    wire _1353;
    wire _1560;
    wire _1350;
    wire _1561;
    wire [1:0] _1562;
    wire [3:0] _1563;
    wire [7:0] _1564;
    wire [15:0] _1565;
    wire [31:0] _1566;
    wire [6:0] _1298;
    wire _1299;
    wire _1297;
    wire _1300;
    wire _1301;
    wire [15:0] _1302;
    wire [15:0] _15;
    reg [15:0] cfg_t0_crc_poly_lo;
    wire [6:0] _1304;
    wire _1305;
    wire _1303;
    wire _1306;
    wire _1307;
    wire [15:0] _1308;
    wire [15:0] _16;
    reg [15:0] cfg_t0_crc_poly_hi;
    wire [31:0] _1349;
    wire [31:0] _1567;
    wire [30:0] _1347;
    wire [31:0] _1348;
    wire [31:0] _1568;
    wire _1340;
    wire [2:0] _1337;
    wire _1338;
    wire _1336;
    wire _1341;
    wire [2:0] _1323;
    wire _1324;
    wire _1325;
    wire _1322;
    wire _1327;
    wire _1328;
    wire _1313;
    wire _1329;
    wire _1330;
    wire _1331;
    wire _1332;
    wire _1334;
    wire _17;
    wire _18;
    reg t0_crc_run;
    wire _1335;
    wire _1342;
    wire [31:0] _1569;
    wire [31:0] _1579;
    wire [31:0] _1580;
    wire [31:0] _1581;
    wire [31:0] _1582;
    wire [31:0] _19;
    wire [31:0] _20;
    reg [31:0] t0_crc;
    wire [31:0] _1972;
    wire [15:0] _1973;
    wire _1154;
    wire _1153;
    wire _1152;
    wire [1:0] _1151;
    reg _1155;
    wire [2:0] _1148;
    wire _1149;
    wire _1150;
    wire _1156;
    wire [2:0] _1144;
    wire _1146;
    wire _1147;
    wire _1157;
    wire _1140;
    wire _1139;
    wire _1138;
    wire [1:0] _1137;
    reg _1141;
    wire _1135;
    wire _1136;
    wire _1142;
    wire [2:0] _1130;
    wire _1132;
    wire _1133;
    wire _1143;
    wire _1126;
    wire _1125;
    wire _1124;
    wire [1:0] _1123;
    reg _1127;
    wire _1121;
    wire _1122;
    wire _1128;
    wire [2:0] _1116;
    wire _1118;
    wire _1119;
    wire _1129;
    wire _1112;
    wire _1111;
    wire _1110;
    wire [1:0] _1109;
    reg _1113;
    wire _1107;
    wire _1108;
    wire _1114;
    wire [2:0] _1102;
    wire _1104;
    wire _1105;
    wire _1115;
    wire _1098;
    wire _1097;
    wire _1096;
    wire [1:0] _1095;
    reg _1099;
    wire _1093;
    wire _1094;
    wire _1100;
    wire [2:0] _1088;
    wire _1090;
    wire _1091;
    wire _1101;
    wire _1084;
    wire _1083;
    wire _1082;
    wire [1:0] _1081;
    reg _1085;
    wire _1079;
    wire _1080;
    wire _1086;
    wire [2:0] _1075;
    wire [2:0] _1074;
    wire _1076;
    wire _1077;
    wire _1087;
    wire _1070;
    wire _1069;
    wire _1068;
    wire [1:0] _1067;
    reg _1071;
    wire _1065;
    wire _1066;
    wire _1072;
    wire [2:0] _1060;
    wire _1062;
    wire _1063;
    wire _1073;
    wire _1747;
    wire _1740;
    wire _1741;
    wire _1748;
    wire _1749;
    wire _21;
    reg smp_data;
    wire _1836;
    wire _1734;
    wire _1735;
    wire _1736;
    wire _1733;
    wire _1737;
    wire _1773;
    wire _1769;
    wire _1770;
    wire [7:0] _1754;
    wire [6:0] _1751;
    wire _1752;
    wire _1750;
    wire _1753;
    wire [7:0] _1755;
    wire [7:0] _22;
    reg [7:0] cfg_smp_sync;
    wire [7:0] _1765;
    wire [6:0] _1761;
    wire [7:0] _1762;
    wire [7:0] _1759;
    wire [7:0] _1760;
    wire _1710;
    wire _1703;
    wire _1676;
    wire _1677;
    wire _1678;
    wire _1704;
    wire _1711;
    wire _1712;
    wire _1713;
    wire [7:0] _1763;
    wire [7:0] _1764;
    wire [7:0] _1766;
    wire [7:0] _1767;
    wire [7:0] _23;
    reg [7:0] smp_history;
    wire [6:0] _1727;
    wire [7:0] _1728;
    wire _1729;
    wire _1730;
    wire _1731;
    wire _1732;
    wire _1771;
    wire _1772;
    wire _1774;
    wire _1775;
    wire _24;
    reg smp_synced;
    wire _1738;
    wire _1720;
    wire [3:0] _1793;
    wire [3:0] _1788;
    wire [3:0] _1702;
    wire _1785;
    wire _1786;
    wire [3:0] _1789;
    wire _1708;
    wire _1709;
    wire [3:0] _1790;
    wire [3:0] _1697;
    wire [3:0] _1693;
    wire _1694;
    wire _1695;
    wire [3:0] _1698;
    wire _1779;
    wire _1705;
    wire _1706;
    wire _1707;
    wire _1777;
    wire _1778;
    wire _1780;
    wire _1781;
    wire _25;
    reg smp_slevel;
    wire _1685;
    wire _1686;
    wire _1690;
    wire _1691;
    wire [3:0] _1699;
    wire [3:0] _1700;
    wire [3:0] _1701;
    wire _1672;
    wire _1673;
    wire [3:0] _1791;
    wire [3:0] _1792;
    wire [3:0] _1794;
    wire [3:0] _1795;
    wire [3:0] _26;
    reg [3:0] smp_run;
    wire _1718;
    wire [2:0] _1674;
    wire _1715;
    wire _1716;
    wire _1717;
    wire _1719;
    wire _1721;
    wire _1722;
    wire [4:0] _1671;
    wire _1680;
    wire _1648;
    wire [4:0] _1618;
    wire [4:0] _1818;
    wire [4:0] _1667;
    wire [4:0] _1668;
    wire [4:0] _1620;
    wire [4:0] _1639;
    wire [4:0] _1640;
    wire _1634;
    wire _1635;
    wire _1808;
    wire [2:0] _1656;
    wire [2:0] _1804;
    wire [2:0] _1800;
    wire _1797;
    wire _1798;
    wire [2:0] _1801;
    wire [2:0] _1803;
    wire [2:0] _1805;
    wire [2:0] _1806;
    wire [2:0] _27;
    reg [2:0] smp_missed;
    wire _1630;
    wire _1653;
    wire _1654;
    wire [2:0] _1657;
    wire [2:0] _1659;
    wire _1660;
    wire [2:0] _1628;
    wire _1652;
    wire _1661;
    wire _1650;
    wire _1662;
    wire _1646;
    wire _1647;
    wire _1663;
    wire _1664;
    wire _1809;
    wire _1810;
    wire _28;
    reg smp_carrier;
    wire [14:0] _1815;
    wire [6:0] _1812;
    wire _1813;
    wire _1811;
    wire _1814;
    wire [14:0] _1816;
    wire [14:0] _29;
    reg [14:0] cfg_smp_time;
    wire [4:0] _1624;
    wire _1625;
    wire _1626;
    wire _1627;
    wire _1636;
    wire _1637;
    wire [4:0] _1642;
    wire _1643;
    wire _1644;
    wire _1612;
    wire _1645;
    wire _1665;
    wire [4:0] _1670;
    wire [4:0] _1819;
    wire [4:0] _1820;
    wire [4:0] _30;
    reg [4:0] smp_phase;
    wire _1621;
    wire _1622;
    wire [9:0] _1823;
    wire [9:0] _1824;
    wire _1825;
    wire _1826;
    wire [9:0] _1828;
    wire [9:0] _1829;
    wire [9:0] _1830;
    wire [9:0] _31;
    reg [9:0] smp_pre;
    wire _1746;
    wire _1832;
    wire _1595;
    wire _1594;
    wire _1593;
    wire _1592;
    wire _1591;
    wire _1590;
    wire _1589;
    wire _1588;
    reg _1596;
    reg smp_fall;
    reg smp_mid;
    wire _1833;
    wire _1834;
    wire _32;
    reg smp_last;
    wire _1610;
    wire _1609;
    wire _1608;
    wire _1607;
    wire _1606;
    wire _1605;
    wire _1604;
    wire _1603;
    reg _1611;
    wire _1616;
    wire _1623;
    wire _1649;
    wire _1681;
    wire _1723;
    wire _1739;
    wire _1835;
    wire [9:0] _1584;
    wire _1586;
    wire _1587;
    wire _1837;
    wire _1838;
    wire _33;
    reg smp_strobe;
    wire _1050;
    wire [7:0] _271;
    wire _8128;
    wire _8127;
    wire _8126;
    wire _8125;
    wire _8124;
    wire _8123;
    wire _8122;
    wire _8121;
    reg _8129;
    wire _8120;
    wire [3:0] _8118;
    wire [2:0] _8115;
    wire [3:0] _8116;
    wire _8119;
    wire _8130;
    wire _8111;
    wire _8110;
    wire _8109;
    wire _8108;
    wire _8107;
    wire _8106;
    wire _8105;
    wire _8104;
    reg _8112;
    wire _8103;
    wire [3:0] _8101;
    wire [2:0] _8098;
    wire [3:0] _8099;
    wire _8102;
    wire _8113;
    wire _8094;
    wire _8093;
    wire _8092;
    wire _8091;
    wire _8090;
    wire _8089;
    wire _8088;
    wire _8087;
    reg _8095;
    wire _8086;
    wire [3:0] _8084;
    wire [2:0] _8081;
    wire [3:0] _8082;
    wire _8085;
    wire _8096;
    wire _8077;
    wire _8076;
    wire _8075;
    wire _8074;
    wire _8073;
    wire _8072;
    wire _8071;
    wire _8070;
    reg _8078;
    wire _8069;
    wire [3:0] _8067;
    wire [2:0] _8064;
    wire [3:0] _8065;
    wire _8068;
    wire _8079;
    wire _8060;
    wire _8059;
    wire _8058;
    wire _8057;
    wire _8056;
    wire _8055;
    wire _8054;
    wire _8053;
    reg _8061;
    wire _8052;
    wire [3:0] _8050;
    wire [2:0] _8047;
    wire [3:0] _8048;
    wire _8051;
    wire _8062;
    wire _8043;
    wire _8042;
    wire _8041;
    wire _8040;
    wire _8039;
    wire _8038;
    wire _8037;
    wire _8036;
    reg _8044;
    wire _8035;
    wire [3:0] _8033;
    wire [2:0] _8030;
    wire [3:0] _8031;
    wire _8034;
    wire _8045;
    wire _8026;
    wire _8025;
    wire _8024;
    wire _8023;
    wire _8022;
    wire _8021;
    wire _8020;
    wire _8019;
    reg _8027;
    wire _8018;
    wire [3:0] _8016;
    wire [2:0] _8013;
    wire [3:0] _8014;
    wire _8017;
    wire _8028;
    wire _8009;
    wire _8008;
    wire _8007;
    wire _8006;
    wire _8005;
    wire _8004;
    wire _8003;
    wire [1:0] _7996;
    wire [3:0] _7997;
    wire [2:0] _7992;
    wire [3:0] _7993;
    wire _7990;
    wire [3:0] _7994;
    wire _7989;
    wire [3:0] _7998;
    wire [2:0] _7986;
    wire [2:0] _7987;
    wire _7988;
    wire [3:0] _8000;
    wire [7:0] _8001;
    wire _8002;
    reg _8010;
    wire _7978;
    wire _7977;
    wire _7976;
    wire _7975;
    wire _7974;
    wire _7973;
    wire _7972;
    wire _7971;
    reg _7979;
    wire _7970;
    wire [2:0] _7967;
    wire [4:0] _7968;
    wire _7969;
    wire _7980;
    wire _7962;
    wire _7961;
    wire _7960;
    wire _7959;
    wire _7958;
    wire _7957;
    wire _7956;
    wire _7955;
    reg _7963;
    wire _7954;
    wire [2:0] _7951;
    wire [4:0] _7952;
    wire _7953;
    wire _7964;
    wire _7946;
    wire _7945;
    wire _7944;
    wire _7943;
    wire _7942;
    wire _7941;
    wire _7940;
    wire _7939;
    reg _7947;
    wire _7938;
    wire [2:0] _7935;
    wire [4:0] _7936;
    wire _7937;
    wire _7948;
    wire _7930;
    wire _7929;
    wire _7928;
    wire _7927;
    wire _7926;
    wire _7925;
    wire _7924;
    wire _7923;
    reg _7931;
    wire _7922;
    wire [2:0] _7919;
    wire [4:0] _7920;
    wire _7921;
    wire _7932;
    wire _7914;
    wire _7913;
    wire _7912;
    wire _7911;
    wire _7910;
    wire _7909;
    wire _7908;
    wire _7907;
    reg _7915;
    wire _7906;
    wire [2:0] _7903;
    wire [4:0] _7904;
    wire _7905;
    wire _7916;
    wire _7898;
    wire _7897;
    wire _7896;
    wire _7895;
    wire _7894;
    wire _7893;
    wire _7892;
    wire _7891;
    reg _7899;
    wire _7890;
    wire [2:0] _7887;
    wire [4:0] _7888;
    wire _7889;
    wire _7900;
    wire _7882;
    wire _7881;
    wire _7880;
    wire _7879;
    wire _7878;
    wire _7877;
    wire _7876;
    wire _7875;
    reg _7883;
    wire _7874;
    wire [2:0] _7871;
    wire [4:0] _7872;
    wire _7873;
    wire _7884;
    wire _7866;
    wire _7865;
    wire _7864;
    wire _7863;
    wire _7862;
    wire _7861;
    wire _7860;
    wire _7859;
    reg _7867;
    wire _7858;
    wire [2:0] _7855;
    wire [4:0] _7856;
    wire _7857;
    wire _7868;
    wire [7:0] _7981;
    wire _7848;
    wire _7847;
    wire _7846;
    wire _7845;
    wire _7844;
    wire _7843;
    wire _7842;
    wire _7841;
    reg _7849;
    wire _7840;
    wire [2:0] _7837;
    wire [3:0] _7838;
    wire _7839;
    wire _7850;
    wire _7833;
    wire _7832;
    wire _7831;
    wire _7830;
    wire _7829;
    wire _7828;
    wire _7827;
    wire _7826;
    reg _7834;
    wire _7825;
    wire [2:0] _7822;
    wire [3:0] _7823;
    wire _7824;
    wire _7835;
    wire _7818;
    wire _7817;
    wire _7816;
    wire _7815;
    wire _7814;
    wire _7813;
    wire _7812;
    wire _7811;
    reg _7819;
    wire _7810;
    wire [2:0] _7807;
    wire [3:0] _7808;
    wire _7809;
    wire _7820;
    wire _7803;
    wire _7802;
    wire _7801;
    wire _7800;
    wire _7799;
    wire _7798;
    wire _7797;
    wire _7796;
    reg _7804;
    wire _7795;
    wire [2:0] _7792;
    wire [3:0] _7793;
    wire _7794;
    wire _7805;
    wire _7788;
    wire _7787;
    wire _7786;
    wire _7785;
    wire _7784;
    wire _7783;
    wire _7782;
    wire _7781;
    reg _7789;
    wire _7780;
    wire [2:0] _7777;
    wire [3:0] _7778;
    wire _7779;
    wire _7790;
    wire _7773;
    wire _7772;
    wire _7771;
    wire _7770;
    wire _7769;
    wire _7768;
    wire _7767;
    wire _7766;
    reg _7774;
    wire _7765;
    wire [2:0] _7762;
    wire [3:0] _7763;
    wire _7764;
    wire _7775;
    wire _7758;
    wire _7757;
    wire _7756;
    wire _7755;
    wire _7754;
    wire _7753;
    wire _7752;
    wire _7751;
    reg _7759;
    wire _7750;
    wire [2:0] _7747;
    wire [3:0] _7748;
    wire _7749;
    wire _7760;
    wire _7743;
    wire _7742;
    wire _7741;
    wire _7740;
    wire _7739;
    wire _7738;
    wire _7737;
    wire _7736;
    reg _7744;
    wire _7735;
    wire [3:0] _7733;
    wire [7:0] _677;
    wire [7:0] _1846;
    wire [6:0] _1840;
    wire _1841;
    wire _1839;
    wire _1842;
    wire _1845;
    wire [7:0] _1847;
    wire [7:0] _34;
    reg [7:0] cfg_t3_out_cfg;
    wire [2:0] _7730;
    wire [2:0] _7731;
    wire [3:0] _7732;
    wire _7734;
    wire _7745;
    wire [7:0] _7851;
    wire _7724;
    wire _7723;
    wire _7722;
    wire _7721;
    wire _7720;
    wire _7719;
    wire _7718;
    wire _7717;
    reg _7725;
    wire _7716;
    wire [2:0] _7713;
    wire [3:0] _7714;
    wire _7715;
    wire _7726;
    wire _7709;
    wire _7708;
    wire _7707;
    wire _7706;
    wire _7705;
    wire _7704;
    wire _7703;
    wire _7702;
    reg _7710;
    wire _7701;
    wire [2:0] _7698;
    wire [3:0] _7699;
    wire _7700;
    wire _7711;
    wire _7694;
    wire _7693;
    wire _7692;
    wire _7691;
    wire _7690;
    wire _7689;
    wire _7688;
    wire _7687;
    reg _7695;
    wire _7686;
    wire [2:0] _7683;
    wire [3:0] _7684;
    wire _7685;
    wire _7696;
    wire _7679;
    wire _7678;
    wire _7677;
    wire _7676;
    wire _7675;
    wire _7674;
    wire _7673;
    wire _7672;
    reg _7680;
    wire _7671;
    wire [2:0] _7668;
    wire [3:0] _7669;
    wire _7670;
    wire _7681;
    wire _7664;
    wire _7663;
    wire _7662;
    wire _7661;
    wire _7660;
    wire _7659;
    wire _7658;
    wire _7657;
    reg _7665;
    wire _7656;
    wire [2:0] _7653;
    wire [3:0] _7654;
    wire _7655;
    wire _7666;
    wire _7649;
    wire _7648;
    wire _7647;
    wire _7646;
    wire _7645;
    wire _7644;
    wire _7643;
    wire _7642;
    reg _7650;
    wire _7641;
    wire [2:0] _7638;
    wire [3:0] _7639;
    wire _7640;
    wire _7651;
    wire _7634;
    wire _7633;
    wire _7632;
    wire _7631;
    wire _7630;
    wire _7629;
    wire _7628;
    wire _7627;
    reg _7635;
    wire _7626;
    wire [2:0] _7623;
    wire [3:0] _7624;
    wire _7625;
    wire _7636;
    wire _7619;
    wire _7618;
    wire _7617;
    wire _7616;
    wire _7615;
    wire _7614;
    wire _7613;
    wire _7612;
    reg _7620;
    wire _7611;
    wire [3:0] _7609;
    wire [7:0] _1853;
    wire [6:0] _1849;
    wire _1850;
    wire _1848;
    wire _1851;
    wire _1852;
    wire [7:0] _1854;
    wire [7:0] _35;
    reg [7:0] cfg_t3_set_cfg;
    wire [2:0] _7606;
    wire [2:0] _7607;
    wire [3:0] _7608;
    wire _7610;
    wire _7621;
    wire [7:0] _7727;
    wire _4158;
    wire _4157;
    wire _4156;
    wire _4155;
    wire _4154;
    wire _4153;
    wire _4152;
    wire _4151;
    reg _4159;
    wire _4150;
    wire [3:0] _4148;
    wire [2:0] _4145;
    wire [3:0] _4146;
    wire _4149;
    wire _4160;
    wire _4141;
    wire _4140;
    wire _4139;
    wire _4138;
    wire _4137;
    wire _4136;
    wire _4135;
    wire _4134;
    reg _4142;
    wire _4133;
    wire [3:0] _4131;
    wire [2:0] _4128;
    wire [3:0] _4129;
    wire _4132;
    wire _4143;
    wire _4124;
    wire _4123;
    wire _4122;
    wire _4121;
    wire _4120;
    wire _4119;
    wire _4118;
    wire _4117;
    reg _4125;
    wire _4116;
    wire [3:0] _4114;
    wire [2:0] _4111;
    wire [3:0] _4112;
    wire _4115;
    wire _4126;
    wire _4107;
    wire _4106;
    wire _4105;
    wire _4104;
    wire _4103;
    wire _4102;
    wire _4101;
    wire _4100;
    reg _4108;
    wire _4099;
    wire [3:0] _4097;
    wire [2:0] _4094;
    wire [3:0] _4095;
    wire _4098;
    wire _4109;
    wire _4090;
    wire _4089;
    wire _4088;
    wire _4087;
    wire _4086;
    wire _4085;
    wire _4084;
    wire _4083;
    reg _4091;
    wire _4082;
    wire [3:0] _4080;
    wire [2:0] _4077;
    wire [3:0] _4078;
    wire _4081;
    wire _4092;
    wire _4073;
    wire _4072;
    wire _4071;
    wire _4070;
    wire _4069;
    wire _4068;
    wire _4067;
    wire _4066;
    reg _4074;
    wire _4065;
    wire [3:0] _4063;
    wire [2:0] _4060;
    wire [3:0] _4061;
    wire _4064;
    wire _4075;
    wire _4056;
    wire _4055;
    wire _4054;
    wire _4053;
    wire _4052;
    wire _4051;
    wire _4050;
    wire _4049;
    reg _4057;
    wire _4048;
    wire [3:0] _4046;
    wire [2:0] _4043;
    wire [3:0] _4044;
    wire _4047;
    wire _4058;
    wire _4039;
    wire _4038;
    wire _4037;
    wire _4036;
    wire _4035;
    wire _4034;
    wire _4033;
    wire [1:0] _4026;
    wire [3:0] _4027;
    wire [2:0] _4022;
    wire [3:0] _4023;
    wire _4019;
    wire [3:0] _4024;
    wire _4018;
    wire [3:0] _4028;
    wire [2:0] _4015;
    wire [2:0] _4016;
    wire _4017;
    wire [3:0] _4030;
    wire [7:0] _4031;
    wire _4032;
    reg _4040;
    wire _4007;
    wire _4006;
    wire _4005;
    wire _4004;
    wire _4003;
    wire _4002;
    wire _4001;
    wire _4000;
    reg _4008;
    wire _3999;
    wire [2:0] _3996;
    wire [4:0] _3997;
    wire _3998;
    wire _4009;
    wire _3991;
    wire _3990;
    wire _3989;
    wire _3988;
    wire _3987;
    wire _3986;
    wire _3985;
    wire _3984;
    reg _3992;
    wire _3983;
    wire [2:0] _3980;
    wire [4:0] _3981;
    wire _3982;
    wire _3993;
    wire _3975;
    wire _3974;
    wire _3973;
    wire _3972;
    wire _3971;
    wire _3970;
    wire _3969;
    wire _3968;
    reg _3976;
    wire _3967;
    wire [2:0] _3964;
    wire [4:0] _3965;
    wire _3966;
    wire _3977;
    wire _3959;
    wire _3958;
    wire _3957;
    wire _3956;
    wire _3955;
    wire _3954;
    wire _3953;
    wire _3952;
    reg _3960;
    wire _3951;
    wire [2:0] _3948;
    wire [4:0] _3949;
    wire _3950;
    wire _3961;
    wire _3943;
    wire _3942;
    wire _3941;
    wire _3940;
    wire _3939;
    wire _3938;
    wire _3937;
    wire _3936;
    reg _3944;
    wire _3935;
    wire [2:0] _3932;
    wire [4:0] _3933;
    wire _3934;
    wire _3945;
    wire _3927;
    wire _3926;
    wire _3925;
    wire _3924;
    wire _3923;
    wire _3922;
    wire _3921;
    wire _3920;
    reg _3928;
    wire _3919;
    wire [2:0] _3916;
    wire [4:0] _3917;
    wire _3918;
    wire _3929;
    wire _3911;
    wire _3910;
    wire _3909;
    wire _3908;
    wire _3907;
    wire _3906;
    wire _3905;
    wire _3904;
    reg _3912;
    wire _3903;
    wire [2:0] _3900;
    wire [4:0] _3901;
    wire _3902;
    wire _3913;
    wire _3895;
    wire _3894;
    wire _3893;
    wire _3892;
    wire _3891;
    wire _3890;
    wire _3889;
    wire _3888;
    reg _3896;
    wire _3828;
    wire [2:0] _3825;
    wire [4:0] _3826;
    wire _3827;
    wire _3897;
    wire [7:0] _4010;
    wire _3818;
    wire _3817;
    wire _3816;
    wire _3815;
    wire _3814;
    wire _3813;
    wire _3812;
    wire _3811;
    reg _3819;
    wire _3810;
    wire [2:0] _3807;
    wire [3:0] _3808;
    wire _3809;
    wire _3820;
    wire _3803;
    wire _3802;
    wire _3801;
    wire _3800;
    wire _3799;
    wire _3798;
    wire _3797;
    wire _3796;
    reg _3804;
    wire _3795;
    wire [2:0] _3792;
    wire [3:0] _3793;
    wire _3794;
    wire _3805;
    wire _3788;
    wire _3787;
    wire _3786;
    wire _3785;
    wire _3784;
    wire _3783;
    wire _3782;
    wire _3781;
    reg _3789;
    wire _3780;
    wire [2:0] _3777;
    wire [3:0] _3778;
    wire _3779;
    wire _3790;
    wire _3773;
    wire _3772;
    wire _3771;
    wire _3770;
    wire _3769;
    wire _3768;
    wire _3767;
    wire _3766;
    reg _3774;
    wire _3765;
    wire [2:0] _3762;
    wire [3:0] _3763;
    wire _3764;
    wire _3775;
    wire _3758;
    wire _3757;
    wire _3756;
    wire _3755;
    wire _3754;
    wire _3753;
    wire _3752;
    wire _3751;
    reg _3759;
    wire _3750;
    wire [2:0] _3747;
    wire [3:0] _3748;
    wire _3749;
    wire _3760;
    wire _3743;
    wire _3742;
    wire _3741;
    wire _3740;
    wire _3739;
    wire _3738;
    wire _3737;
    wire _3736;
    reg _3744;
    wire _3735;
    wire [2:0] _3732;
    wire [3:0] _3733;
    wire _3734;
    wire _3745;
    wire _3728;
    wire _3727;
    wire _3726;
    wire _3725;
    wire _3724;
    wire _3723;
    wire _3722;
    wire _3721;
    reg _3729;
    wire _3720;
    wire [2:0] _3717;
    wire [3:0] _3718;
    wire _3719;
    wire _3730;
    wire _3713;
    wire _3712;
    wire _3711;
    wire _3710;
    wire _3709;
    wire _3708;
    wire _3707;
    wire _3706;
    reg _3714;
    wire _3678;
    wire [3:0] _3676;
    wire [7:0] _1862;
    wire [6:0] _1856;
    wire _1857;
    wire _1855;
    wire _1858;
    wire _1861;
    wire [7:0] _1863;
    wire [7:0] _36;
    reg [7:0] cfg_t2_out_cfg;
    wire [2:0] _3673;
    wire [2:0] _3674;
    wire [3:0] _3675;
    wire _3677;
    wire _3715;
    wire [7:0] _3821;
    wire _3667;
    wire _3666;
    wire _3665;
    wire _3664;
    wire _3663;
    wire _3662;
    wire _3661;
    wire _3660;
    reg _3668;
    wire _3659;
    wire [2:0] _3656;
    wire [3:0] _3657;
    wire _3658;
    wire _3669;
    wire _3652;
    wire _3651;
    wire _3650;
    wire _3649;
    wire _3648;
    wire _3647;
    wire _3646;
    wire _3645;
    reg _3653;
    wire _3644;
    wire [2:0] _3641;
    wire [3:0] _3642;
    wire _3643;
    wire _3654;
    wire _3637;
    wire _3636;
    wire _3635;
    wire _3634;
    wire _3633;
    wire _3632;
    wire _3631;
    wire _3630;
    reg _3638;
    wire _3629;
    wire [2:0] _3626;
    wire [3:0] _3627;
    wire _3628;
    wire _3639;
    wire _3622;
    wire _3621;
    wire _3620;
    wire _3619;
    wire _3618;
    wire _3617;
    wire _3616;
    wire _3615;
    reg _3623;
    wire _3614;
    wire [2:0] _3611;
    wire [3:0] _3612;
    wire _3613;
    wire _3624;
    wire _3607;
    wire _3606;
    wire _3605;
    wire _3604;
    wire _3603;
    wire _3602;
    wire _3601;
    wire _3600;
    reg _3608;
    wire _3599;
    wire [2:0] _3596;
    wire [3:0] _3597;
    wire _3598;
    wire _3609;
    wire _3592;
    wire _3591;
    wire _3590;
    wire _3589;
    wire _3588;
    wire _3587;
    wire _3586;
    wire _3585;
    reg _3593;
    wire _3584;
    wire [2:0] _3581;
    wire [3:0] _3582;
    wire _3583;
    wire _3594;
    wire _3577;
    wire _3576;
    wire _3575;
    wire _3574;
    wire _3573;
    wire _3572;
    wire _3571;
    wire _3570;
    reg _3578;
    wire _3569;
    wire [2:0] _3566;
    wire [3:0] _3567;
    wire _3568;
    wire _3579;
    wire _3562;
    wire _3561;
    wire _3560;
    wire _3559;
    wire _3558;
    wire _3557;
    wire _3556;
    wire _3555;
    reg _3563;
    wire _3551;
    wire [3:0] _3549;
    wire [7:0] _1869;
    wire [6:0] _1865;
    wire _1866;
    wire _1864;
    wire _1867;
    wire _1868;
    wire [7:0] _1870;
    wire [7:0] _37;
    reg [7:0] cfg_t2_set_cfg;
    wire [2:0] _3546;
    wire [2:0] _3547;
    wire [3:0] _3548;
    wire _3550;
    wire _3564;
    wire [7:0] _3670;
    wire _3397;
    wire _3396;
    wire _3395;
    wire _3394;
    wire _3393;
    wire _3392;
    wire _3391;
    wire _3390;
    reg _3398;
    wire _3389;
    wire [3:0] _3387;
    wire [2:0] _3384;
    wire [3:0] _3385;
    wire _3388;
    wire _3399;
    wire _3380;
    wire _3379;
    wire _3378;
    wire _3377;
    wire _3376;
    wire _3375;
    wire _3374;
    wire _3373;
    reg _3381;
    wire _3372;
    wire [3:0] _3370;
    wire [2:0] _3367;
    wire [3:0] _3368;
    wire _3371;
    wire _3382;
    wire _3363;
    wire _3362;
    wire _3361;
    wire _3360;
    wire _3359;
    wire _3358;
    wire _3357;
    wire _3356;
    reg _3364;
    wire _3355;
    wire [3:0] _3353;
    wire [2:0] _3350;
    wire [3:0] _3351;
    wire _3354;
    wire _3365;
    wire _3346;
    wire _3345;
    wire _3344;
    wire _3343;
    wire _3342;
    wire _3341;
    wire _3340;
    wire _3339;
    reg _3347;
    wire _3338;
    wire [3:0] _3336;
    wire [2:0] _3333;
    wire [3:0] _3334;
    wire _3337;
    wire _3348;
    wire _3329;
    wire _3328;
    wire _3327;
    wire _3326;
    wire _3325;
    wire _3324;
    wire _3323;
    wire _3322;
    reg _3330;
    wire _3321;
    wire [3:0] _3319;
    wire [2:0] _3316;
    wire [3:0] _3317;
    wire _3320;
    wire _3331;
    wire _3312;
    wire _3311;
    wire _3310;
    wire _3309;
    wire _3308;
    wire _3307;
    wire _3306;
    wire _3305;
    reg _3313;
    wire _3304;
    wire [3:0] _3302;
    wire [2:0] _3299;
    wire [3:0] _3300;
    wire _3303;
    wire _3314;
    wire _3295;
    wire _3294;
    wire _3293;
    wire _3292;
    wire _3291;
    wire _3290;
    wire _3289;
    wire _3288;
    reg _3296;
    wire _3287;
    wire [3:0] _3285;
    wire [2:0] _3282;
    wire [3:0] _3283;
    wire _3286;
    wire _3297;
    wire _3278;
    wire _3277;
    wire _3276;
    wire _3275;
    wire _3274;
    wire _3273;
    wire _3272;
    wire [1:0] _3265;
    wire [3:0] _3266;
    wire [2:0] _3261;
    wire [3:0] _3262;
    wire _3258;
    wire [3:0] _3263;
    wire _3257;
    wire [3:0] _3267;
    wire [2:0] _3254;
    wire [2:0] _3255;
    wire _3256;
    wire [3:0] _3269;
    wire [7:0] _3270;
    wire _3271;
    reg _3279;
    wire _3246;
    wire _3245;
    wire _3244;
    wire _3243;
    wire _3242;
    wire _3241;
    wire _3240;
    wire _3239;
    reg _3247;
    wire _3238;
    wire [2:0] _3235;
    wire [4:0] _3236;
    wire _3237;
    wire _3248;
    wire _3230;
    wire _3229;
    wire _3228;
    wire _3227;
    wire _3226;
    wire _3225;
    wire _3224;
    wire _3223;
    reg _3231;
    wire _3222;
    wire [2:0] _3219;
    wire [4:0] _3220;
    wire _3221;
    wire _3232;
    wire _3214;
    wire _3213;
    wire _3212;
    wire _3211;
    wire _3210;
    wire _3209;
    wire _3208;
    wire _3207;
    reg _3215;
    wire _3206;
    wire [2:0] _3203;
    wire [4:0] _3204;
    wire _3205;
    wire _3216;
    wire _3198;
    wire _3197;
    wire _3196;
    wire _3195;
    wire _3194;
    wire _3193;
    wire _3192;
    wire _3191;
    reg _3199;
    wire _3190;
    wire [2:0] _3187;
    wire [4:0] _3188;
    wire _3189;
    wire _3200;
    wire _3182;
    wire _3181;
    wire _3180;
    wire _3179;
    wire _3178;
    wire _3177;
    wire _3176;
    wire _3175;
    reg _3183;
    wire _3174;
    wire [2:0] _3171;
    wire [4:0] _3172;
    wire _3173;
    wire _3184;
    wire _3166;
    wire _3165;
    wire _3164;
    wire _3163;
    wire _3162;
    wire _3161;
    wire _3160;
    wire _3159;
    reg _3167;
    wire _3158;
    wire [2:0] _3155;
    wire [4:0] _3156;
    wire _3157;
    wire _3168;
    wire _3150;
    wire _3149;
    wire _3148;
    wire _3147;
    wire _3146;
    wire _3145;
    wire _3144;
    wire _3143;
    reg _3151;
    wire _3142;
    wire [2:0] _3139;
    wire [4:0] _3140;
    wire _3141;
    wire _3152;
    wire _3134;
    wire _3133;
    wire _3132;
    wire _3131;
    wire _3130;
    wire _3129;
    wire _3128;
    wire _3127;
    reg _3135;
    wire _3067;
    wire [2:0] _3064;
    wire [4:0] _3065;
    wire _3066;
    wire _3136;
    wire [7:0] _3249;
    wire _3057;
    wire _3056;
    wire _3055;
    wire _3054;
    wire _3053;
    wire _3052;
    wire _3051;
    wire _3050;
    reg _3058;
    wire _3049;
    wire [2:0] _3046;
    wire [3:0] _3047;
    wire _3048;
    wire _3059;
    wire _3042;
    wire _3041;
    wire _3040;
    wire _3039;
    wire _3038;
    wire _3037;
    wire _3036;
    wire _3035;
    reg _3043;
    wire _3034;
    wire [2:0] _3031;
    wire [3:0] _3032;
    wire _3033;
    wire _3044;
    wire _3027;
    wire _3026;
    wire _3025;
    wire _3024;
    wire _3023;
    wire _3022;
    wire _3021;
    wire _3020;
    reg _3028;
    wire _3019;
    wire [2:0] _3016;
    wire [3:0] _3017;
    wire _3018;
    wire _3029;
    wire _3012;
    wire _3011;
    wire _3010;
    wire _3009;
    wire _3008;
    wire _3007;
    wire _3006;
    wire _3005;
    reg _3013;
    wire _3004;
    wire [2:0] _3001;
    wire [3:0] _3002;
    wire _3003;
    wire _3014;
    wire _2997;
    wire _2996;
    wire _2995;
    wire _2994;
    wire _2993;
    wire _2992;
    wire _2991;
    wire _2990;
    reg _2998;
    wire _2989;
    wire [2:0] _2986;
    wire [3:0] _2987;
    wire _2988;
    wire _2999;
    wire _2982;
    wire _2981;
    wire _2980;
    wire _2979;
    wire _2978;
    wire _2977;
    wire _2976;
    wire _2975;
    reg _2983;
    wire _2974;
    wire [2:0] _2971;
    wire [3:0] _2972;
    wire _2973;
    wire _2984;
    wire _2967;
    wire _2966;
    wire _2965;
    wire _2964;
    wire _2963;
    wire _2962;
    wire _2961;
    wire _2960;
    reg _2968;
    wire _2959;
    wire [2:0] _2956;
    wire [3:0] _2957;
    wire _2958;
    wire _2969;
    wire _2952;
    wire _2951;
    wire _2950;
    wire _2949;
    wire _2948;
    wire _2947;
    wire _2946;
    wire _2945;
    reg _2953;
    wire _2917;
    wire [3:0] _2915;
    wire [7:0] _1878;
    wire _1873;
    wire _1871;
    wire _1874;
    wire _1877;
    wire [7:0] _1879;
    wire [7:0] _38;
    reg [7:0] cfg_t1_out_cfg;
    wire [2:0] _2912;
    wire [2:0] _2913;
    wire [3:0] _2914;
    wire _2916;
    wire _2954;
    wire [7:0] _3060;
    wire _2906;
    wire _2905;
    wire _2904;
    wire _2903;
    wire _2902;
    wire _2901;
    wire _2900;
    wire _2899;
    reg _2907;
    wire _2898;
    wire [2:0] _2895;
    wire [3:0] _2896;
    wire _2897;
    wire _2908;
    wire _2891;
    wire _2890;
    wire _2889;
    wire _2888;
    wire _2887;
    wire _2886;
    wire _2885;
    wire _2884;
    reg _2892;
    wire _2883;
    wire [2:0] _2880;
    wire [3:0] _2881;
    wire _2882;
    wire _2893;
    wire _2876;
    wire _2875;
    wire _2874;
    wire _2873;
    wire _2872;
    wire _2871;
    wire _2870;
    wire _2869;
    reg _2877;
    wire _2868;
    wire [2:0] _2865;
    wire [3:0] _2866;
    wire _2867;
    wire _2878;
    wire _2861;
    wire _2860;
    wire _2859;
    wire _2858;
    wire _2857;
    wire _2856;
    wire _2855;
    wire _2854;
    reg _2862;
    wire _2853;
    wire [2:0] _2850;
    wire [3:0] _2851;
    wire _2852;
    wire _2863;
    wire _2846;
    wire _2845;
    wire _2844;
    wire _2843;
    wire _2842;
    wire _2841;
    wire _2840;
    wire _2839;
    reg _2847;
    wire _2838;
    wire [2:0] _2835;
    wire [3:0] _2836;
    wire _2837;
    wire _2848;
    wire _2831;
    wire _2830;
    wire _2829;
    wire _2828;
    wire _2827;
    wire _2826;
    wire _2825;
    wire _2824;
    reg _2832;
    wire _2823;
    wire [2:0] _2820;
    wire [3:0] _2821;
    wire _2822;
    wire _2833;
    wire _2816;
    wire _2815;
    wire _2814;
    wire _2813;
    wire _2812;
    wire _2811;
    wire _2810;
    wire _2809;
    reg _2817;
    wire _2808;
    wire [2:0] _2805;
    wire [3:0] _2806;
    wire _2807;
    wire _2818;
    wire _2801;
    wire _2800;
    wire _2799;
    wire _2798;
    wire _2797;
    wire _2796;
    wire _2795;
    wire _2794;
    reg _2802;
    wire _2790;
    wire [3:0] _2788;
    wire [7:0] _1885;
    wire _1882;
    wire _1880;
    wire _1883;
    wire _1884;
    wire [7:0] _1886;
    wire [7:0] _39;
    reg [7:0] cfg_t1_set_cfg;
    wire [2:0] _2785;
    wire [2:0] _2786;
    wire [3:0] _2787;
    wire _2789;
    wire _2803;
    wire [7:0] _2909;
    wire _2636;
    wire _2635;
    wire _2634;
    wire _2633;
    wire _2632;
    wire _2631;
    wire _2630;
    wire _2629;
    reg _2637;
    wire _2628;
    wire [3:0] _2626;
    wire [2:0] _2623;
    wire [3:0] _2624;
    wire _2627;
    wire _2638;
    wire _2619;
    wire _2618;
    wire _2617;
    wire _2616;
    wire _2615;
    wire _2614;
    wire _2613;
    wire _2612;
    reg _2620;
    wire _2611;
    wire [3:0] _2609;
    wire [2:0] _2606;
    wire [3:0] _2607;
    wire _2610;
    wire _2621;
    wire _2602;
    wire _2601;
    wire _2600;
    wire _2599;
    wire _2598;
    wire _2597;
    wire _2596;
    wire _2595;
    reg _2603;
    wire _2594;
    wire [3:0] _2592;
    wire [2:0] _2589;
    wire [3:0] _2590;
    wire _2593;
    wire _2604;
    wire _2585;
    wire _2584;
    wire _2583;
    wire _2582;
    wire _2581;
    wire _2580;
    wire _2579;
    wire _2578;
    reg _2586;
    wire _2577;
    wire [3:0] _2575;
    wire [2:0] _2572;
    wire [3:0] _2573;
    wire _2576;
    wire _2587;
    wire _2568;
    wire _2567;
    wire _2566;
    wire _2565;
    wire _2564;
    wire _2563;
    wire _2562;
    wire _2561;
    reg _2569;
    wire _2560;
    wire [3:0] _2558;
    wire [2:0] _2555;
    wire [3:0] _2556;
    wire _2559;
    wire _2570;
    wire _2551;
    wire _2550;
    wire _2549;
    wire _2548;
    wire _2547;
    wire _2546;
    wire _2545;
    wire _2544;
    reg _2552;
    wire _2543;
    wire [3:0] _2541;
    wire [2:0] _2538;
    wire [3:0] _2539;
    wire _2542;
    wire _2553;
    wire _2534;
    wire _2533;
    wire _2532;
    wire _2531;
    wire _2530;
    wire _2529;
    wire _2528;
    wire _2527;
    reg _2535;
    wire _2526;
    wire [3:0] _2524;
    wire [2:0] _2521;
    wire [3:0] _2522;
    wire _2525;
    wire _2536;
    wire _2517;
    wire _2516;
    wire _2515;
    wire _2514;
    wire _2513;
    wire _2512;
    wire _2511;
    wire [1:0] _2504;
    wire [3:0] _2505;
    wire [2:0] _2500;
    wire [3:0] _2501;
    wire [3:0] _2498;
    wire _2497;
    wire [3:0] _2502;
    wire _2496;
    wire [3:0] _2506;
    wire [2:0] _2493;
    wire [2:0] _2494;
    wire _2495;
    wire [3:0] _2508;
    wire [7:0] _2509;
    wire _2510;
    reg _2518;
    wire _2485;
    wire _2484;
    wire _2483;
    wire _2482;
    wire _2481;
    wire _2480;
    wire _2479;
    wire _2478;
    reg _2486;
    wire _2477;
    wire [2:0] _2474;
    wire [4:0] _2475;
    wire _2476;
    wire _2487;
    wire _2469;
    wire _2468;
    wire _2467;
    wire _2466;
    wire _2465;
    wire _2464;
    wire _2463;
    wire _2462;
    reg _2470;
    wire _2461;
    wire [2:0] _2458;
    wire [4:0] _2459;
    wire _2460;
    wire _2471;
    wire _2453;
    wire _2452;
    wire _2451;
    wire _2450;
    wire _2449;
    wire _2448;
    wire _2447;
    wire _2446;
    reg _2454;
    wire _2445;
    wire [2:0] _2442;
    wire [4:0] _2443;
    wire _2444;
    wire _2455;
    wire _2437;
    wire _2436;
    wire _2435;
    wire _2434;
    wire _2433;
    wire _2432;
    wire _2431;
    wire _2430;
    reg _2438;
    wire _2429;
    wire [2:0] _2426;
    wire [4:0] _2427;
    wire _2428;
    wire _2439;
    wire _2421;
    wire _2420;
    wire _2419;
    wire _2418;
    wire _2417;
    wire _2416;
    wire _2415;
    wire _2414;
    reg _2422;
    wire _2413;
    wire [2:0] _2410;
    wire [4:0] _2411;
    wire _2412;
    wire _2423;
    wire _2405;
    wire _2404;
    wire _2403;
    wire _2402;
    wire _2401;
    wire _2400;
    wire _2399;
    wire _2398;
    reg _2406;
    wire _2397;
    wire [2:0] _2394;
    wire [4:0] _2395;
    wire _2396;
    wire _2407;
    wire _2389;
    wire _2388;
    wire _2387;
    wire _2386;
    wire _2385;
    wire _2384;
    wire _2383;
    wire _2382;
    reg _2390;
    wire _2381;
    wire [2:0] _2378;
    wire [4:0] _2379;
    wire _2380;
    wire _2391;
    wire _2373;
    wire _2372;
    wire _2371;
    wire _2370;
    wire _2369;
    wire _2368;
    wire _2367;
    wire [15:0] _1410;
    wire [31:0] _1411;
    wire [23:0] _1406;
    wire [31:0] _1407;
    wire [27:0] _1402;
    wire [31:0] _1403;
    wire [29:0] _1398;
    wire [31:0] _1399;
    wire [30:0] _1394;
    wire [31:0] _1395;
    wire [31:0] _1392;
    wire _1390;
    wire [31:0] _1396;
    wire _1389;
    wire [31:0] _1400;
    wire _1388;
    wire [31:0] _1404;
    wire _1387;
    wire [31:0] _1408;
    wire [4:0] _1384;
    wire [4:0] _1385;
    wire _1386;
    wire [31:0] _1412;
    wire [15:0] _1413;
    wire [15:0] _2047;
    wire [31:0] _2049;
    wire [23:0] _2043;
    wire [31:0] _2045;
    wire [27:0] _2039;
    wire [31:0] _2041;
    wire [29:0] _2035;
    wire [31:0] _2037;
    wire [30:0] _2031;
    wire [31:0] _2033;
    wire [31:0] _2030;
    wire _2028;
    wire [31:0] _2034;
    wire _2027;
    wire [31:0] _2038;
    wire _2026;
    wire [31:0] _2042;
    wire _2025;
    wire [31:0] _2046;
    wire _2024;
    wire [31:0] _2050;
    wire [15:0] _2051;
    wire [15:0] _2020;
    wire [31:0] _2021;
    wire [23:0] _2016;
    wire [31:0] _2017;
    wire [27:0] _2012;
    wire [31:0] _2013;
    wire [29:0] _2008;
    wire [31:0] _2009;
    wire [30:0] _2004;
    wire [31:0] _2005;
    wire [31:0] _2002;
    wire _2000;
    wire [31:0] _2006;
    wire _1999;
    wire [31:0] _2010;
    wire _1998;
    wire [31:0] _2014;
    wire _1997;
    wire [31:0] _2018;
    wire _1996;
    wire [31:0] _2022;
    wire [15:0] _2023;
    wire [15:0] _2052;
    wire [15:0] _2053;
    wire [15:0] _1978;
    wire _1959;
    wire [15:0] _1975;
    wire [15:0] _1976;
    wire _1957;
    wire [15:0] _1977;
    wire _1956;
    wire [15:0] _1979;
    wire _1954;
    wire [15:0] _2054;
    wire _1948;
    wire _1949;
    reg [15:0] t0_tx_mem_3;
    wire _1942;
    wire _1943;
    reg [15:0] t0_tx_mem_2;
    wire _1936;
    wire _1937;
    reg [15:0] t0_tx_mem_1;
    wire [1:0] _1913;
    wire [1:0] _1914;
    wire [1:0] _40;
    reg [1:0] t0_tx_wr;
    wire _1930;
    wire _1931;
    wire [15:0] _1926;
    reg [15:0] t0_tx_mem_0;
    wire [1:0] _1921;
    wire [1:0] _1922;
    wire [1:0] _41;
    reg [1:0] t0_tx_rd;
    reg [15:0] _1951;
    wire [15:0] _1952;
    wire [15:0] _2055;
    wire [15:0] _2056;
    wire [15:0] _2057;
    wire [15:0] _2059;
    wire [15:0] _42;
    wire [15:0] _43;
    reg [15:0] t0_osr;
    wire [15:0] _1383;
    wire _1351;
    wire [15:0] _1414;
    wire _2366;
    reg _2374;
    wire _2365;
    wire [2:0] _2362;
    wire [4:0] _2363;
    wire _2364;
    wire _2375;
    wire [7:0] _2488;
    wire _2355;
    wire _2354;
    wire _2353;
    wire _2352;
    wire _2351;
    wire _2350;
    wire _2349;
    wire _2348;
    reg _2356;
    wire _2347;
    wire [2:0] _2344;
    wire [3:0] _2345;
    wire _2346;
    wire _2357;
    wire _2340;
    wire _2339;
    wire _2338;
    wire _2337;
    wire _2336;
    wire _2335;
    wire _2334;
    wire _2333;
    reg _2341;
    wire _2332;
    wire [2:0] _2329;
    wire [3:0] _2330;
    wire _2331;
    wire _2342;
    wire _2325;
    wire _2324;
    wire _2323;
    wire _2322;
    wire _2321;
    wire _2320;
    wire _2319;
    wire _2318;
    reg _2326;
    wire _2317;
    wire [2:0] _2314;
    wire [3:0] _2315;
    wire _2316;
    wire _2327;
    wire _2310;
    wire _2309;
    wire _2308;
    wire _2307;
    wire _2306;
    wire _2305;
    wire _2304;
    wire _2303;
    reg _2311;
    wire _2302;
    wire [2:0] _2299;
    wire [3:0] _2300;
    wire _2301;
    wire _2312;
    wire _2295;
    wire _2294;
    wire _2293;
    wire _2292;
    wire _2291;
    wire _2290;
    wire _2289;
    wire _2288;
    reg _2296;
    wire _2287;
    wire [2:0] _2284;
    wire [3:0] _2285;
    wire _2286;
    wire _2297;
    wire _2280;
    wire _2279;
    wire _2278;
    wire _2277;
    wire _2276;
    wire _2275;
    wire _2274;
    wire _2273;
    reg _2281;
    wire _2272;
    wire [2:0] _2269;
    wire [3:0] _2270;
    wire _2271;
    wire _2282;
    wire _2265;
    wire _2264;
    wire _2263;
    wire _2262;
    wire _2261;
    wire _2260;
    wire _2259;
    wire _2258;
    reg _2266;
    wire _2257;
    wire [2:0] _2254;
    wire [3:0] _2255;
    wire _2256;
    wire _2267;
    wire _2250;
    wire _2249;
    wire _2248;
    wire _2247;
    wire _2246;
    wire _2245;
    wire _2244;
    wire _2243;
    reg _2251;
    wire _2242;
    wire [3:0] _2240;
    wire [7:0] _2065;
    wire _2062;
    wire _2060;
    wire _2063;
    wire _2064;
    wire [7:0] _2066;
    wire [7:0] _44;
    reg [7:0] cfg_t0_out_cfg;
    wire [2:0] _2237;
    wire [2:0] _2238;
    wire [3:0] _2239;
    wire _2241;
    wire _2252;
    wire [7:0] _2358;
    wire _2231;
    wire _2230;
    wire _2229;
    wire _2228;
    wire _2227;
    wire _2226;
    wire _2225;
    wire _2224;
    reg _2232;
    wire _2223;
    wire [2:0] _2220;
    wire [3:0] _2221;
    wire _2222;
    wire _2233;
    wire _2216;
    wire _2215;
    wire _2214;
    wire _2213;
    wire _2212;
    wire _2211;
    wire _2210;
    wire _2209;
    reg _2217;
    wire _2208;
    wire [2:0] _2205;
    wire [3:0] _2206;
    wire _2207;
    wire _2218;
    wire _2201;
    wire _2200;
    wire _2199;
    wire _2198;
    wire _2197;
    wire _2196;
    wire _2195;
    wire _2194;
    reg _2202;
    wire _2193;
    wire [2:0] _2190;
    wire [3:0] _2191;
    wire _2192;
    wire _2203;
    wire _2186;
    wire _2185;
    wire _2184;
    wire _2183;
    wire _2182;
    wire _2181;
    wire _2180;
    wire _2179;
    reg _2187;
    wire _2178;
    wire [2:0] _2175;
    wire [3:0] _2176;
    wire _2177;
    wire _2188;
    wire _2171;
    wire _2170;
    wire _2169;
    wire _2168;
    wire _2167;
    wire _2166;
    wire _2165;
    wire _2164;
    reg _2172;
    wire _2163;
    wire [2:0] _2160;
    wire [3:0] _2161;
    wire _2162;
    wire _2173;
    wire _2156;
    wire _2155;
    wire _2154;
    wire _2153;
    wire _2152;
    wire _2151;
    wire _2150;
    wire _2149;
    reg _2157;
    wire _2148;
    wire [2:0] _2145;
    wire [3:0] _2146;
    wire _2147;
    wire _2158;
    wire _2141;
    wire _2140;
    wire _2139;
    wire _2138;
    wire _2137;
    wire _2136;
    wire _2135;
    wire _2134;
    reg _2142;
    wire _2133;
    wire [2:0] _2130;
    wire [3:0] _2131;
    wire _2132;
    wire _2143;
    wire _2126;
    wire _2125;
    wire _2124;
    wire _2123;
    wire _2122;
    wire _2121;
    wire _2120;
    wire _2119;
    reg _2127;
    wire _2115;
    wire [3:0] _2113;
    wire [7:0] _2072;
    wire _2069;
    wire _2067;
    wire _2070;
    wire _2071;
    wire [7:0] _2073;
    wire [7:0] _45;
    reg [7:0] cfg_t0_set_cfg;
    wire [2:0] _2110;
    wire [2:0] _2111;
    wire [3:0] _2112;
    wire _2114;
    wire _2128;
    wire [7:0] _2234;
    wire _2107;
    wire _2104;
    wire _2105;
    wire _2108;
    wire [7:0] _2235;
    wire _2100;
    wire _2101;
    wire _2097;
    wire _2098;
    wire _2102;
    wire [7:0] _2359;
    wire [1:0] _2092;
    wire _2094;
    wire _2090;
    wire _2091;
    wire _2095;
    wire [7:0] _2489;
    wire _2490;
    wire [1:0] _2086;
    wire [3:0] _2087;
    wire [5:0] _2079;
    wire [6:0] _2075;
    wire _2076;
    wire _2074;
    wire _2077;
    wire _2078;
    wire [5:0] _2080;
    wire [5:0] _46;
    reg [5:0] cfg_t0_sideset;
    wire [2:0] _2082;
    wire [2:0] _2083;
    wire [3:0] _2084;
    wire _2088;
    wire _2519;
    wire [7:0] _2639;
    wire [7:0] _2640;
    wire [7:0] _2641;
    wire [7:0] _2642;
    wire [7:0] _47;
    wire _2782;
    wire _2778;
    wire _2779;
    wire _2783;
    wire [7:0] _2910;
    wire _2774;
    wire _2775;
    wire _2764;
    wire _2765;
    wire _2776;
    wire [7:0] _3061;
    wire [1:0] _2759;
    wire _2761;
    wire _2757;
    wire _2758;
    wire _2762;
    wire [7:0] _3250;
    wire _3251;
    wire [3:0] _2671;
    wire [2:0] _2666;
    wire [2:0] _2667;
    wire [3:0] _2668;
    wire _2672;
    wire _3280;
    wire [7:0] _3400;
    wire [7:0] _3401;
    wire [7:0] _3402;
    wire [7:0] _3403;
    wire [7:0] _48;
    wire _3543;
    wire _3539;
    wire _3540;
    wire _3544;
    wire [7:0] _3671;
    wire _3535;
    wire _3536;
    wire _3525;
    wire _3526;
    wire _3537;
    wire [7:0] _3822;
    wire [1:0] _3520;
    wire _3522;
    wire _3518;
    wire _3519;
    wire _3523;
    wire [7:0] _4011;
    wire _4012;
    wire [3:0] _3432;
    wire [2:0] _3427;
    wire [2:0] _3428;
    wire [3:0] _3429;
    wire _3433;
    wire _4041;
    wire [7:0] _4161;
    wire [7:0] _4162;
    wire [7:0] _4163;
    wire [7:0] _4164;
    wire [7:0] _49;
    wire _7603;
    wire _7600;
    wire _7601;
    wire _7604;
    wire [7:0] _7728;
    wire _7596;
    wire _7597;
    wire _7593;
    wire _7594;
    wire _7598;
    wire [7:0] _7852;
    wire [1:0] _7588;
    wire _7590;
    wire _7586;
    wire _7587;
    wire _7591;
    wire [7:0] _7982;
    wire _7983;
    wire [3:0] _7583;
    wire [2:0] _7579;
    wire [2:0] _7580;
    wire [3:0] _7581;
    wire _7584;
    wire _8011;
    wire [7:0] _8131;
    wire [3:0] _7555;
    wire [1:0] _7549;
    wire [3:0] _7550;
    wire _7544;
    wire [3:0] _7547;
    wire [5:0] _4170;
    wire [6:0] _4166;
    wire _4167;
    wire _4165;
    wire _4168;
    wire _4169;
    wire [5:0] _4171;
    wire [5:0] _50;
    reg [5:0] cfg_t3_sideset;
    wire [1:0] _7542;
    wire _7543;
    wire [3:0] _7551;
    wire [3:0] _7541;
    wire [3:0] _7552;
    wire _4280;
    wire _4245;
    wire _4244;
    wire _4246;
    wire _4247;
    wire _4236;
    wire _4238;
    wire _4241;
    wire _4233;
    wire _4220;
    wire [5:0] _7525;
    wire [7:0] _4177;
    wire [6:0] _4173;
    wire _4174;
    wire _4172;
    wire _4175;
    wire _4176;
    wire [7:0] _4178;
    wire [7:0] _51;
    reg [7:0] cfg_t3_start;
    wire [1:0] _4298;
    wire [1:0] _4292;
    wire _4291;
    wire [1:0] _4293;
    wire _4288;
    wire [1:0] _4294;
    wire [1:0] _4295;
    wire [1:0] _4296;
    wire [1:0] _4297;
    wire [1:0] _4299;
    wire [1:0] _52;
    wire [1:0] _53;
    reg [1:0] t3_page;
    wire [7:0] _7526;
    wire [7:0] _4305;
    wire [6:0] _4301;
    wire _4302;
    wire _4300;
    wire _4303;
    wire _4304;
    wire [7:0] _4306;
    wire [7:0] _54;
    reg [7:0] cfg_t3_timeout_vector;
    wire _7524;
    wire [7:0] _7527;
    wire [7:0] _7522;
    wire [15:0] _4315;
    wire [15:0] _4316;
    wire [15:0] _4317;
    wire [15:0] _4318;
    wire [15:0] _4320;
    wire [15:0] _55;
    wire [15:0] _56;
    reg [15:0] t3_wait_count;
    wire [6:0] _4322;
    wire _4323;
    wire _4321;
    wire _4324;
    wire _4325;
    wire [15:0] _4326;
    wire [15:0] _57;
    reg [15:0] cfg_t3_timeout;
    wire _4312;
    wire _4309;
    wire _4308;
    wire _4310;
    wire _4311;
    wire _4313;
    wire _4328;
    wire _4330;
    wire _4331;
    wire _4332;
    wire _4334;
    wire _58;
    wire _59;
    reg t3_waiting;
    wire [15:0] _4229;
    wire _4231;
    wire _4222;
    wire _4232;
    wire _4218;
    wire _4216;
    wire _4215;
    wire _4214;
    wire _4213;
    wire _4212;
    wire _4211;
    wire _4210;
    wire _4209;
    wire [2:0] _4208;
    reg _4217;
    wire _4219;
    wire _7517;
    wire _7516;
    wire _7518;
    wire _7519;
    wire _7512;
    wire _7511;
    wire _7509;
    wire _7510;
    wire _7506;
    wire _7507;
    wire _7508;
    wire [15:0] _7491;
    wire _7489;
    wire [15:0] _7492;
    wire _7485;
    wire [15:0] _7486;
    wire _7480;
    wire [15:0] _7481;
    wire [15:0] _7482;
    wire _7476;
    wire [15:0] _7477;
    wire [15:0] _7433;
    wire [15:0] _7432;
    wire [15:0] _7431;
    wire [15:0] _7430;
    wire [3:0] _7426;
    wire [15:0] _7427;
    wire [1:0] _7423;
    reg [15:0] _7424;
    wire _7422;
    wire [15:0] _7428;
    wire [15:0] _7429;
    wire [15:0] _7459;
    wire _7457;
    wire [15:0] _7460;
    wire [1:0] _7450;
    wire _7452;
    wire [15:0] _7453;
    wire _7268;
    wire [1:0] _7269;
    wire [3:0] _7270;
    wire [7:0] _7271;
    wire [15:0] _7272;
    wire [31:0] _7273;
    wire [6:0] _4336;
    wire _4337;
    wire _4335;
    wire _4338;
    wire _4339;
    wire [15:0] _4340;
    wire [15:0] _60;
    reg [15:0] cfg_t3_crc_init_lo;
    wire [6:0] _4342;
    wire _4343;
    wire _4341;
    wire _4344;
    wire _4345;
    wire [15:0] _4346;
    wire [15:0] _61;
    reg [15:0] cfg_t3_crc_init_hi;
    wire [31:0] _4625;
    wire [15:0] _4622;
    wire [31:0] _4623;
    wire [31:0] _4624;
    wire [31:0] _4626;
    wire [31:0] _4627;
    wire _4620;
    wire [31:0] _4628;
    wire _4608;
    wire _4607;
    wire _4606;
    wire _4605;
    wire _4604;
    wire _4603;
    wire _4602;
    wire _4601;
    wire _4600;
    wire _4599;
    wire _4598;
    wire _4597;
    wire _4596;
    wire _4595;
    wire _4594;
    wire _4593;
    wire [4:0] _4591;
    wire [3:0] _4592;
    reg _4609;
    wire [15:0] _4587;
    wire [15:0] _4460;
    wire [31:0] _4461;
    wire [23:0] _4456;
    wire [31:0] _4457;
    wire [27:0] _4452;
    wire [31:0] _4453;
    wire [29:0] _4448;
    wire [31:0] _4449;
    wire [30:0] _4444;
    wire [31:0] _4445;
    wire [31:0] _4442;
    wire _4440;
    wire [31:0] _4446;
    wire _4439;
    wire [31:0] _4450;
    wire _4438;
    wire [31:0] _4454;
    wire _4437;
    wire [31:0] _4458;
    wire [4:0] _4435;
    wire _4436;
    wire [31:0] _4462;
    wire [15:0] _4463;
    wire [15:0] _4433;
    wire [15:0] _4464;
    wire [15:0] _4588;
    wire _4589;
    wire _4403;
    wire _4610;
    wire _4400;
    wire _4611;
    wire [1:0] _4612;
    wire [3:0] _4613;
    wire [7:0] _4614;
    wire [15:0] _4615;
    wire [31:0] _4616;
    wire [6:0] _4348;
    wire _4349;
    wire _4347;
    wire _4350;
    wire _4351;
    wire [15:0] _4352;
    wire [15:0] _62;
    reg [15:0] cfg_t3_crc_poly_lo;
    wire [6:0] _4354;
    wire _4355;
    wire _4353;
    wire _4356;
    wire _4357;
    wire [15:0] _4358;
    wire [15:0] _63;
    reg [15:0] cfg_t3_crc_poly_hi;
    wire [31:0] _4399;
    wire [31:0] _4617;
    wire [30:0] _4397;
    wire [31:0] _4398;
    wire [31:0] _4618;
    wire _4390;
    wire _4388;
    wire _4386;
    wire _4391;
    wire _4374;
    wire _4375;
    wire _4372;
    wire _4377;
    wire _4378;
    wire _4363;
    wire _4379;
    wire _4380;
    wire _4381;
    wire _4382;
    wire _4384;
    wire _64;
    wire _65;
    reg t3_crc_run;
    wire _4385;
    wire _4392;
    wire [31:0] _4619;
    wire [31:0] _4629;
    wire [31:0] _4630;
    wire [31:0] _4631;
    wire [31:0] _4632;
    wire [31:0] _66;
    wire [31:0] _67;
    reg [31:0] t3_crc;
    wire [31:0] _7274;
    wire [15:0] _7275;
    wire [15:0] _7333;
    wire [31:0] _7335;
    wire [23:0] _7329;
    wire [31:0] _7331;
    wire [27:0] _7325;
    wire [31:0] _7327;
    wire [29:0] _7321;
    wire [31:0] _7323;
    wire [30:0] _7317;
    wire [31:0] _7319;
    wire [31:0] _7316;
    wire _7314;
    wire [31:0] _7320;
    wire _7313;
    wire [31:0] _7324;
    wire _7312;
    wire [31:0] _7328;
    wire _7311;
    wire [31:0] _7332;
    wire _7310;
    wire [31:0] _7336;
    wire [15:0] _7337;
    wire [15:0] _7306;
    wire [31:0] _7307;
    wire [23:0] _7302;
    wire [31:0] _7303;
    wire [27:0] _7298;
    wire [31:0] _7299;
    wire [29:0] _7294;
    wire [31:0] _7295;
    wire [30:0] _7290;
    wire [31:0] _7291;
    wire [31:0] _7288;
    wire _7286;
    wire [31:0] _7292;
    wire _7285;
    wire [31:0] _7296;
    wire _7284;
    wire [31:0] _7300;
    wire _7283;
    wire [31:0] _7304;
    wire _7282;
    wire [31:0] _7308;
    wire [15:0] _7309;
    wire _4401;
    wire [15:0] _7338;
    wire [15:0] _7339;
    wire [15:0] _7280;
    wire _7264;
    wire [15:0] _7277;
    wire [15:0] _7278;
    wire _7263;
    wire [15:0] _7279;
    wire _7262;
    wire [15:0] _7281;
    wire _7261;
    wire [15:0] _7340;
    wire _7256;
    wire _7257;
    reg [15:0] t3_tx_mem_3;
    wire _7250;
    wire _7251;
    reg [15:0] t3_tx_mem_2;
    wire _7244;
    wire _7245;
    reg [15:0] t3_tx_mem_1;
    wire [1:0] _4657;
    wire [1:0] _4658;
    wire [1:0] _68;
    reg [1:0] t3_tx_wr;
    wire _7238;
    wire _7239;
    wire [15:0] _7234;
    reg [15:0] t3_tx_mem_0;
    wire [1:0] _4665;
    wire [1:0] _4666;
    wire [1:0] _69;
    reg [1:0] t3_tx_rd;
    reg [15:0] _7259;
    wire _4659;
    wire _4671;
    wire _4668;
    wire _4669;
    wire _4670;
    wire _4672;
    wire _4690;
    wire _4693;
    wire _70;
    wire _4660;
    wire [2:0] _7209;
    wire _4651;
    wire _4644;
    wire _4642;
    wire _4645;
    wire _4646;
    wire _4638;
    wire _4636;
    wire _4639;
    wire _4640;
    wire _4647;
    wire _4634;
    wire _4650;
    wire _5042;
    wire _1915;
    wire [4:0] _1989;
    wire [5:0] _1986;
    wire [4:0] _4708;
    wire [4:0] _4705;
    wire _4699;
    wire [4:0] _4701;
    wire [4:0] _4702;
    wire _4698;
    wire [4:0] _4703;
    wire _4697;
    wire [4:0] _4706;
    wire _4696;
    wire [4:0] _4709;
    wire _1924;
    wire _1206;
    wire _1207;
    wire _1200;
    wire _1202;
    wire _1208;
    wire _1923;
    wire _1925;
    wire [4:0] _4695;
    wire [4:0] _4710;
    wire [4:0] _4711;
    wire [4:0] _4712;
    wire [4:0] _4713;
    wire [4:0] _71;
    wire [4:0] _72;
    reg [4:0] t0_osr_count;
    wire [5:0] _1985;
    wire [5:0] _1987;
    wire [5:0] _1984;
    wire _1988;
    wire [4:0] _1991;
    wire _1992;
    wire _1993;
    wire _1201;
    wire _1981;
    wire _1982;
    wire _1983;
    wire _1994;
    wire _1995;
    wire _1190;
    wire _4718;
    wire _4715;
    wire _4716;
    wire _4717;
    wire _4719;
    wire _4720;
    wire _4721;
    wire _73;
    wire _1916;
    wire [2:0] _4726;
    wire _1907;
    wire _1900;
    wire _1898;
    wire _1901;
    wire _1902;
    wire [6:0] _1892;
    wire _1893;
    wire _1891;
    wire _1894;
    wire _1895;
    wire _1903;
    wire _1889;
    wire _1890;
    wire _1904;
    wire _1908;
    wire [2:0] _4723;
    wire [2:0] _4724;
    wire [2:0] _4727;
    wire [2:0] _74;
    reg [2:0] t0_tx_level;
    wire _1906;
    reg _7202;
    wire _7203;
    wire _7198;
    wire _7199;
    wire _7200;
    reg buf_wrote;
    wire _7195;
    wire [9:0] _7179;
    wire [9:0] _7177;
    wire [6:0] _4734;
    wire _4735;
    wire _4731;
    wire _4732;
    wire _4733;
    wire _4736;
    wire _75;
    wire _7174;
    wire [2:0] _7147;
    wire _741;
    wire _7141;
    wire _7139;
    wire _7137;
    wire _7135;
    wire [3:0] _7111;
    wire [1:0] _7105;
    wire [3:0] _7106;
    wire _7100;
    wire [3:0] _7103;
    wire [5:0] _4742;
    wire _4739;
    wire _4737;
    wire _4740;
    wire _4741;
    wire [5:0] _4743;
    wire [5:0] _76;
    reg [5:0] cfg_t1_sideset;
    wire [1:0] _2670;
    wire _7099;
    wire [3:0] _7107;
    wire [3:0] _3259;
    wire [3:0] _7108;
    wire _2752;
    wire _740;
    wire _2717;
    wire _2716;
    wire _2718;
    wire _2719;
    wire _2708;
    wire _2710;
    wire _2713;
    wire _2705;
    wire _2692;
    wire [5:0] _7083;
    wire [7:0] _4749;
    wire _4746;
    wire _4744;
    wire _4747;
    wire _4748;
    wire [7:0] _4750;
    wire [7:0] _77;
    reg [7:0] cfg_t1_start;
    wire [1:0] _4764;
    wire [1:0] _4758;
    wire _4757;
    wire [1:0] _4759;
    wire _4755;
    wire [1:0] _4760;
    wire [1:0] _4761;
    wire [1:0] _4762;
    wire [1:0] _4763;
    wire [1:0] _4765;
    wire [1:0] _78;
    wire [1:0] _79;
    reg [1:0] t1_page;
    wire [7:0] _7084;
    wire [7:0] _4771;
    wire _4768;
    wire _4766;
    wire _4769;
    wire _4770;
    wire [7:0] _4772;
    wire [7:0] _80;
    reg [7:0] cfg_t1_timeout_vector;
    wire _7082;
    wire [7:0] _7085;
    wire [7:0] _7080;
    wire [15:0] _4781;
    wire [15:0] _4782;
    wire [15:0] _4783;
    wire [15:0] _4784;
    wire [15:0] _4786;
    wire [15:0] _81;
    wire [15:0] _82;
    reg [15:0] t1_wait_count;
    wire _4789;
    wire _4787;
    wire _4790;
    wire _4791;
    wire [15:0] _4792;
    wire [15:0] _83;
    reg [15:0] cfg_t1_timeout;
    wire _4778;
    wire _4775;
    wire _4774;
    wire _4776;
    wire _4777;
    wire _4779;
    wire _4794;
    wire _4796;
    wire _4797;
    wire _4798;
    wire _4800;
    wire _84;
    wire _85;
    reg t1_waiting;
    wire [15:0] _2701;
    wire _2703;
    wire _2694;
    wire _2704;
    wire _2690;
    wire _2688;
    wire _2687;
    wire _2686;
    wire _2685;
    wire _2684;
    wire _2683;
    wire _2682;
    wire _2681;
    wire [2:0] _2680;
    reg _2689;
    wire _2691;
    wire _7075;
    wire _7074;
    wire _7076;
    wire _7077;
    wire _7070;
    wire _7069;
    wire _7067;
    wire _7068;
    wire _7064;
    wire _7065;
    wire _7066;
    wire [15:0] _7049;
    wire _7047;
    wire [15:0] _7050;
    wire _7043;
    wire [15:0] _7044;
    wire _7038;
    wire [15:0] _7039;
    wire [15:0] _7040;
    wire _7034;
    wire [15:0] _7035;
    wire [15:0] _6994;
    wire [15:0] _6993;
    wire [15:0] _6992;
    wire [15:0] _6991;
    wire [3:0] _6987;
    wire [15:0] _6988;
    wire [1:0] _6984;
    reg [15:0] _6985;
    wire _6983;
    wire [15:0] _6989;
    wire [15:0] _6990;
    wire [15:0] _7017;
    wire _7015;
    wire [15:0] _7018;
    wire [1:0] _7008;
    wire _7010;
    wire [15:0] _7011;
    wire _2936;
    wire [1:0] _2937;
    wire [3:0] _2938;
    wire [7:0] _2939;
    wire [15:0] _2940;
    wire [31:0] _2941;
    wire _4803;
    wire _4801;
    wire _4804;
    wire _4805;
    wire [15:0] _4806;
    wire [15:0] _86;
    reg [15:0] cfg_t1_crc_init_lo;
    wire _4809;
    wire _4807;
    wire _4810;
    wire _4811;
    wire [15:0] _4812;
    wire [15:0] _87;
    reg [15:0] cfg_t1_crc_init_hi;
    wire [31:0] _5013;
    wire [15:0] _5010;
    wire [31:0] _5011;
    wire [31:0] _5012;
    wire [31:0] _5014;
    wire [31:0] _5015;
    wire _5008;
    wire [31:0] _5016;
    wire _4996;
    wire _4995;
    wire _4994;
    wire _4993;
    wire _4992;
    wire _4991;
    wire _4990;
    wire _4989;
    wire _4988;
    wire _4987;
    wire _4986;
    wire _4985;
    wire _4984;
    wire _4983;
    wire _4982;
    wire _4981;
    wire [4:0] _4979;
    wire [3:0] _4980;
    reg _4997;
    wire [15:0] _4975;
    wire [15:0] _3122;
    wire [31:0] _3123;
    wire [23:0] _3118;
    wire [31:0] _3119;
    wire [27:0] _3114;
    wire [31:0] _3115;
    wire [29:0] _3110;
    wire [31:0] _3111;
    wire [30:0] _3106;
    wire [31:0] _3107;
    wire [31:0] _3104;
    wire _3102;
    wire [31:0] _3108;
    wire _3101;
    wire [31:0] _3112;
    wire _3100;
    wire [31:0] _3116;
    wire _3099;
    wire [31:0] _3120;
    wire [4:0] _3097;
    wire _3098;
    wire [31:0] _3124;
    wire [15:0] _3125;
    wire [15:0] _3095;
    wire [15:0] _3126;
    wire [15:0] _4976;
    wire _4977;
    wire _4858;
    wire _4998;
    wire _4856;
    wire _4999;
    wire [1:0] _5000;
    wire [3:0] _5001;
    wire [7:0] _5002;
    wire [15:0] _5003;
    wire [31:0] _5004;
    wire _4815;
    wire _4813;
    wire _4816;
    wire _4817;
    wire [15:0] _4818;
    wire [15:0] _88;
    reg [15:0] cfg_t1_crc_poly_lo;
    wire _4821;
    wire _4819;
    wire _4822;
    wire _4823;
    wire [15:0] _4824;
    wire [15:0] _89;
    reg [15:0] cfg_t1_crc_poly_hi;
    wire [31:0] _4855;
    wire [31:0] _5005;
    wire [30:0] _4853;
    wire [31:0] _4854;
    wire [31:0] _5006;
    wire _4849;
    wire _4847;
    wire _4845;
    wire _4850;
    wire _4833;
    wire _4834;
    wire _4831;
    wire _4836;
    wire _4837;
    wire _4829;
    wire _4838;
    wire _4839;
    wire _4840;
    wire _4841;
    wire _4843;
    wire _90;
    wire _91;
    reg t1_crc_run;
    wire _4844;
    wire _4851;
    wire [31:0] _5007;
    wire [31:0] _5017;
    wire [31:0] _5018;
    wire [31:0] _5019;
    wire [31:0] _5020;
    wire [31:0] _92;
    wire [31:0] _93;
    reg [31:0] t1_crc;
    wire [31:0] _2942;
    wire [15:0] _2943;
    wire [15:0] _6894;
    wire [31:0] _6896;
    wire [23:0] _6890;
    wire [31:0] _6892;
    wire [27:0] _6886;
    wire [31:0] _6888;
    wire [29:0] _6882;
    wire [31:0] _6884;
    wire [30:0] _6878;
    wire [31:0] _6880;
    wire [31:0] _6877;
    wire _6875;
    wire [31:0] _6881;
    wire _6874;
    wire [31:0] _6885;
    wire _6873;
    wire [31:0] _6889;
    wire _6872;
    wire [31:0] _6893;
    wire _6871;
    wire [31:0] _6897;
    wire [15:0] _6898;
    wire [15:0] _6867;
    wire [31:0] _6868;
    wire [23:0] _6863;
    wire [31:0] _6864;
    wire [27:0] _6859;
    wire [31:0] _6860;
    wire [29:0] _6855;
    wire [31:0] _6856;
    wire [30:0] _6851;
    wire [31:0] _6852;
    wire [31:0] _6849;
    wire _6847;
    wire [31:0] _6853;
    wire _6846;
    wire [31:0] _6857;
    wire _6845;
    wire [31:0] _6861;
    wire _6844;
    wire [31:0] _6865;
    wire _6843;
    wire [31:0] _6869;
    wire [15:0] _6870;
    wire _3068;
    wire [15:0] _6899;
    wire [15:0] _6900;
    wire [15:0] _6841;
    wire _6837;
    wire [15:0] _6838;
    wire [15:0] _6839;
    wire _6836;
    wire [15:0] _6840;
    wire _6835;
    wire [15:0] _6842;
    wire _6834;
    wire [15:0] _6901;
    wire _6829;
    wire _6830;
    reg [15:0] t1_tx_mem_3;
    wire _6823;
    wire _6824;
    reg [15:0] t1_tx_mem_2;
    wire _6817;
    wire _6818;
    reg [15:0] t1_tx_mem_1;
    wire [1:0] _5049;
    wire [1:0] _5050;
    wire [1:0] _94;
    reg [1:0] t1_tx_wr;
    wire _6811;
    wire _6812;
    wire [15:0] _95;
    wire _808;
    wire _809;
    reg [15:0] t3_rx_mem_3;
    wire _802;
    wire _803;
    reg [15:0] t3_rx_mem_2;
    wire _796;
    wire _797;
    reg [15:0] t3_rx_mem_1;
    wire [1:0] _5052;
    wire [1:0] _5053;
    wire [1:0] _96;
    reg [1:0] t3_rx_wr;
    wire _790;
    wire _791;
    wire [15:0] _5233;
    wire [31:0] _5235;
    wire [23:0] _5229;
    wire [31:0] _5231;
    wire [27:0] _5225;
    wire [31:0] _5227;
    wire [29:0] _5221;
    wire [31:0] _5223;
    wire [31:0] _5219;
    wire [31:0] _5218;
    wire _5217;
    wire [31:0] _5220;
    wire _5216;
    wire [31:0] _5224;
    wire _5215;
    wire [31:0] _5228;
    wire _5214;
    wire [31:0] _5232;
    wire _5213;
    wire [31:0] _5236;
    wire [15:0] _5237;
    wire [15:0] _5238;
    wire [15:0] _5239;
    wire [15:0] _5209;
    wire [31:0] _5210;
    wire [23:0] _5205;
    wire [31:0] _5206;
    wire [27:0] _5201;
    wire [31:0] _5202;
    wire [29:0] _5197;
    wire [31:0] _5198;
    wire [30:0] _5193;
    wire [31:0] _5194;
    wire [31:0] _5191;
    wire _5131;
    wire [31:0] _5195;
    wire _5130;
    wire [31:0] _5199;
    wire _5129;
    wire [31:0] _5203;
    wire _5128;
    wire [31:0] _5207;
    wire [4:0] _5126;
    wire _5127;
    wire [31:0] _5211;
    wire [15:0] _5212;
    wire [15:0] _5240;
    wire [15:0] _5109;
    wire [31:0] _5111;
    wire [23:0] _5105;
    wire [31:0] _5107;
    wire [27:0] _5101;
    wire [31:0] _5103;
    wire [29:0] _5097;
    wire [31:0] _5099;
    wire _5093;
    wire [31:0] _5096;
    wire _5092;
    wire [31:0] _5100;
    wire _5091;
    wire [31:0] _5104;
    wire _5090;
    wire [31:0] _5108;
    wire _5089;
    wire [31:0] _5112;
    wire [15:0] _5113;
    wire [15:0] _5114;
    wire [15:0] _5115;
    wire [15:0] _5085;
    wire [31:0] _5086;
    wire [23:0] _5081;
    wire [31:0] _5082;
    wire [27:0] _5077;
    wire [31:0] _5078;
    wire [29:0] _5073;
    wire [31:0] _5074;
    wire [30:0] _5069;
    wire [31:0] _5070;
    wire [31:0] _5067;
    wire _5062;
    wire [31:0] _5071;
    wire _5061;
    wire [31:0] _5075;
    wire _5060;
    wire [31:0] _5079;
    wire _5059;
    wire [31:0] _5083;
    wire [4:0] _5057;
    wire _5058;
    wire [31:0] _5087;
    wire [15:0] _5088;
    wire [15:0] _5116;
    wire _5055;
    wire [15:0] _5241;
    wire [15:0] _97;
    reg [15:0] t3_rx_mem_0;
    wire [1:0] _5286;
    wire _5267;
    wire _5268;
    wire _5263;
    wire _5264;
    wire _5258;
    wire _5256;
    wire _5259;
    wire _5260;
    wire [2:0] _5270;
    wire _784;
    wire _5249;
    wire _783;
    wire _5247;
    wire _5245;
    wire _5243;
    wire _5244;
    wire _5246;
    wire _5248;
    wire _5250;
    wire _98;
    wire _785;
    wire [2:0] _5252;
    wire [2:0] _5253;
    wire [2:0] _5271;
    wire [2:0] _99;
    reg [2:0] t3_rx_level;
    wire _5282;
    wire _5283;
    wire _5279;
    wire [6:0] _5275;
    wire _5276;
    wire _5272;
    wire _5273;
    wire _5274;
    wire _5277;
    wire _5280;
    wire _5284;
    wire _100;
    wire _5261;
    wire _5265;
    wire _5269;
    wire [1:0] _5287;
    wire [1:0] _101;
    reg [1:0] t3_rx_rd;
    reg [15:0] _811;
    wire _590;
    wire _591;
    reg [15:0] t2_rx_mem_3;
    wire _584;
    wire _585;
    reg [15:0] t2_rx_mem_2;
    wire _578;
    wire _579;
    reg [15:0] t2_rx_mem_1;
    wire [1:0] _5289;
    wire [1:0] _5290;
    wire [1:0] _102;
    reg [1:0] t2_rx_wr;
    wire _572;
    wire _573;
    wire [15:0] _5584;
    wire [31:0] _5586;
    wire [23:0] _5580;
    wire [31:0] _5582;
    wire [27:0] _5576;
    wire [31:0] _5578;
    wire [29:0] _5572;
    wire [31:0] _5574;
    wire _5568;
    wire [31:0] _5571;
    wire _5567;
    wire [31:0] _5575;
    wire _5566;
    wire [31:0] _5579;
    wire _5565;
    wire [31:0] _5583;
    wire _5564;
    wire [31:0] _5587;
    wire [15:0] _5588;
    wire [15:0] _5589;
    wire [15:0] _5590;
    wire [15:0] _5560;
    wire [31:0] _5561;
    wire [23:0] _5556;
    wire [31:0] _5557;
    wire [27:0] _5552;
    wire [31:0] _5553;
    wire [29:0] _5548;
    wire [31:0] _5549;
    wire [30:0] _5544;
    wire [31:0] _5545;
    wire [31:0] _5542;
    wire _5366;
    wire [31:0] _5546;
    wire _5365;
    wire [31:0] _5550;
    wire _5364;
    wire [31:0] _5554;
    wire _5363;
    wire [31:0] _5558;
    wire [4:0] _5361;
    wire _5362;
    wire [31:0] _5562;
    wire [15:0] _5563;
    wire [15:0] _5591;
    wire [15:0] _5344;
    wire [31:0] _5346;
    wire [23:0] _5340;
    wire [31:0] _5342;
    wire [27:0] _5336;
    wire [31:0] _5338;
    wire [29:0] _5332;
    wire [31:0] _5334;
    wire _5328;
    wire [31:0] _5331;
    wire _5327;
    wire [31:0] _5335;
    wire _5326;
    wire [31:0] _5339;
    wire _5325;
    wire [31:0] _5343;
    wire _5324;
    wire [31:0] _5347;
    wire [15:0] _5348;
    wire [15:0] _5349;
    wire [15:0] _5350;
    wire [15:0] _5320;
    wire [31:0] _5321;
    wire [23:0] _5316;
    wire [31:0] _5317;
    wire [27:0] _5312;
    wire [31:0] _5313;
    wire [29:0] _5308;
    wire [31:0] _5309;
    wire [30:0] _5304;
    wire [31:0] _5305;
    wire [31:0] _5302;
    wire _5300;
    wire [31:0] _5306;
    wire _5299;
    wire [31:0] _5310;
    wire _5298;
    wire [31:0] _5314;
    wire _5297;
    wire [31:0] _5318;
    wire [4:0] _5295;
    wire _5296;
    wire [31:0] _5322;
    wire [15:0] _5323;
    wire [15:0] _5351;
    wire _5292;
    wire [15:0] _5592;
    wire [15:0] _103;
    reg [15:0] t2_rx_mem_0;
    wire [1:0] _6224;
    wire _6205;
    wire _6206;
    wire _6201;
    wire _6202;
    wire _6196;
    wire _6194;
    wire _6197;
    wire _6198;
    wire [2:0] _6208;
    wire _566;
    wire _6187;
    wire _6185;
    wire _6183;
    wire _6181;
    wire [3:0] _6157;
    wire [1:0] _6151;
    wire [3:0] _6152;
    wire _6146;
    wire [3:0] _6149;
    wire [5:0] _5598;
    wire _5595;
    wire _5593;
    wire _5596;
    wire _5597;
    wire [5:0] _5599;
    wire [5:0] _104;
    reg [5:0] cfg_t2_sideset;
    wire [1:0] _3431;
    wire _6145;
    wire [3:0] _6153;
    wire [3:0] _4020;
    wire [3:0] _6154;
    wire _3513;
    wire _565;
    wire _3478;
    wire _3477;
    wire _3479;
    wire _3480;
    wire _3469;
    wire _3471;
    wire _3474;
    wire _3466;
    wire _3453;
    wire [5:0] _6136;
    wire [1:0] _6135;
    wire [7:0] _6137;
    wire [5:0] _6126;
    wire [7:0] _5605;
    wire _5602;
    wire _5600;
    wire _5603;
    wire _5604;
    wire [7:0] _5606;
    wire [7:0] _105;
    reg [7:0] cfg_t2_start;
    wire [1:0] _5620;
    wire [1:0] _5614;
    wire _5613;
    wire [1:0] _5615;
    wire _5611;
    wire [1:0] _5616;
    wire [1:0] _5617;
    wire [1:0] _5618;
    wire [1:0] _5619;
    wire [1:0] _5621;
    wire [1:0] _106;
    wire [1:0] _107;
    reg [1:0] t2_page;
    wire [7:0] _6127;
    wire [7:0] _5627;
    wire _5624;
    wire _5622;
    wire _5625;
    wire _5626;
    wire [7:0] _5628;
    wire [7:0] _108;
    reg [7:0] cfg_t2_timeout_vector;
    wire _6125;
    wire [7:0] _6128;
    wire [7:0] _6123;
    wire [15:0] _5637;
    wire [15:0] _5638;
    wire [15:0] _5639;
    wire [15:0] _5640;
    wire [15:0] _5642;
    wire [15:0] _109;
    wire [15:0] _110;
    reg [15:0] t2_wait_count;
    wire _5645;
    wire _5643;
    wire _5646;
    wire _5647;
    wire [15:0] _5648;
    wire [15:0] _111;
    reg [15:0] cfg_t2_timeout;
    wire _5634;
    wire _5631;
    wire _5630;
    wire _5632;
    wire _5633;
    wire _5635;
    wire _5650;
    wire _5652;
    wire _5653;
    wire _5654;
    wire _5656;
    wire _112;
    wire _113;
    reg t2_waiting;
    wire [15:0] _3462;
    wire _3464;
    wire _3455;
    wire _3465;
    wire _3451;
    wire _3449;
    wire _3448;
    wire _3447;
    wire _3446;
    wire _3445;
    wire _3444;
    wire _3443;
    wire _3442;
    wire [2:0] _3441;
    reg _3450;
    wire _3452;
    wire _6118;
    wire _6117;
    wire _6119;
    wire _6120;
    wire _6113;
    wire _6112;
    wire _6110;
    wire _6111;
    wire _6107;
    wire _6108;
    wire _6109;
    wire [15:0] _6092;
    wire _6090;
    wire [15:0] _6093;
    wire _6086;
    wire [15:0] _6087;
    wire _6081;
    wire [15:0] _6082;
    wire [15:0] _6083;
    wire _6077;
    wire [15:0] _6078;
    wire [15:0] _6037;
    wire [15:0] _6036;
    wire [15:0] _6035;
    wire [15:0] _6034;
    wire [3:0] _6030;
    wire [15:0] _6031;
    wire [1:0] _6027;
    reg [15:0] _6028;
    wire _6026;
    wire [15:0] _6032;
    wire [15:0] _6033;
    wire [15:0] _6060;
    wire _6058;
    wire [15:0] _6061;
    wire [1:0] _6051;
    wire _6053;
    wire [15:0] _6054;
    wire _3697;
    wire [1:0] _3698;
    wire [3:0] _3699;
    wire [7:0] _3700;
    wire [15:0] _3701;
    wire [31:0] _3702;
    wire _5659;
    wire _5657;
    wire _5660;
    wire _5661;
    wire [15:0] _5662;
    wire [15:0] _114;
    reg [15:0] cfg_t2_crc_init_lo;
    wire _5665;
    wire _5663;
    wire _5666;
    wire _5667;
    wire [15:0] _5668;
    wire [15:0] _115;
    reg [15:0] cfg_t2_crc_init_hi;
    wire [31:0] _5752;
    wire [15:0] _5749;
    wire [31:0] _5750;
    wire [31:0] _5751;
    wire [31:0] _5753;
    wire [31:0] _5754;
    wire _5747;
    wire [31:0] _5755;
    wire _5735;
    wire _5734;
    wire _5733;
    wire _5732;
    wire _5731;
    wire _5730;
    wire _5729;
    wire _5728;
    wire _5727;
    wire _5726;
    wire _5725;
    wire _5724;
    wire _5723;
    wire _5722;
    wire _5721;
    wire _5720;
    wire [4:0] _5718;
    wire [3:0] _5719;
    reg _5736;
    wire [15:0] _5714;
    wire [15:0] _3883;
    wire [31:0] _3884;
    wire [23:0] _3879;
    wire [31:0] _3880;
    wire [27:0] _3875;
    wire [31:0] _3876;
    wire [29:0] _3871;
    wire [31:0] _3872;
    wire [30:0] _3867;
    wire [31:0] _3868;
    wire [31:0] _3865;
    wire _3863;
    wire [31:0] _3869;
    wire _3862;
    wire [31:0] _3873;
    wire _3861;
    wire [31:0] _3877;
    wire _3860;
    wire [31:0] _3881;
    wire [4:0] _3858;
    wire _3859;
    wire [31:0] _3885;
    wire [15:0] _3886;
    wire [15:0] _3856;
    wire [15:0] _3887;
    wire [15:0] _5715;
    wire _5716;
    wire _5713;
    wire _5737;
    wire _5712;
    wire _5738;
    wire [1:0] _5739;
    wire [3:0] _5740;
    wire [7:0] _5741;
    wire [15:0] _5742;
    wire [31:0] _5743;
    wire _5671;
    wire _5669;
    wire _5672;
    wire _5673;
    wire [15:0] _5674;
    wire [15:0] _116;
    reg [15:0] cfg_t2_crc_poly_lo;
    wire _5677;
    wire _5675;
    wire _5678;
    wire _5679;
    wire [15:0] _5680;
    wire [15:0] _117;
    reg [15:0] cfg_t2_crc_poly_hi;
    wire [31:0] _5711;
    wire [31:0] _5744;
    wire [30:0] _5709;
    wire [31:0] _5710;
    wire [31:0] _5745;
    wire _5705;
    wire _5703;
    wire _5701;
    wire _5706;
    wire _5689;
    wire _5690;
    wire _5687;
    wire _5692;
    wire _5693;
    wire _5685;
    wire _5694;
    wire _5695;
    wire _5696;
    wire _5697;
    wire _5699;
    wire _118;
    wire _119;
    reg t2_crc_run;
    wire _5700;
    wire _5707;
    wire [31:0] _5746;
    wire [31:0] _5756;
    wire [31:0] _5757;
    wire [31:0] _5758;
    wire [31:0] _5759;
    wire [31:0] _120;
    wire [31:0] _121;
    reg [31:0] t2_crc;
    wire [31:0] _3703;
    wire [15:0] _3704;
    wire [15:0] _5937;
    wire [31:0] _5939;
    wire [23:0] _5933;
    wire [31:0] _5935;
    wire [27:0] _5929;
    wire [31:0] _5931;
    wire [29:0] _5925;
    wire [31:0] _5927;
    wire [30:0] _5921;
    wire [31:0] _5923;
    wire [31:0] _5920;
    wire _5918;
    wire [31:0] _5924;
    wire _5917;
    wire [31:0] _5928;
    wire _5916;
    wire [31:0] _5932;
    wire _5915;
    wire [31:0] _5936;
    wire _5914;
    wire [31:0] _5940;
    wire [15:0] _5941;
    wire [15:0] _5910;
    wire [31:0] _5911;
    wire [23:0] _5906;
    wire [31:0] _5907;
    wire [27:0] _5902;
    wire [31:0] _5903;
    wire [29:0] _5898;
    wire [31:0] _5899;
    wire [30:0] _5894;
    wire [31:0] _5895;
    wire [31:0] _5892;
    wire _5890;
    wire [31:0] _5896;
    wire _5889;
    wire [31:0] _5900;
    wire _5888;
    wire [31:0] _5904;
    wire _5887;
    wire [31:0] _5908;
    wire _5886;
    wire [31:0] _5912;
    wire [15:0] _5913;
    wire _3829;
    wire [15:0] _5942;
    wire [15:0] _5943;
    wire [15:0] _5884;
    wire _5880;
    wire [15:0] _5881;
    wire [15:0] _5882;
    wire _5879;
    wire [15:0] _5883;
    wire _5878;
    wire [15:0] _5885;
    wire _5877;
    wire [15:0] _5944;
    wire _5872;
    wire _5873;
    reg [15:0] t2_tx_mem_3;
    wire _5866;
    wire _5867;
    reg [15:0] t2_tx_mem_2;
    wire _5860;
    wire _5861;
    reg [15:0] t2_tx_mem_1;
    wire [1:0] _5784;
    wire [1:0] _5785;
    wire [1:0] _122;
    reg [1:0] t2_tx_wr;
    wire _5854;
    wire _5855;
    wire [15:0] _5850;
    reg [15:0] t2_tx_mem_0;
    wire [1:0] _5792;
    wire [1:0] _5793;
    wire [1:0] _123;
    reg [1:0] t2_tx_rd;
    reg [15:0] _5875;
    wire _5786;
    wire _5798;
    wire _5795;
    wire _5796;
    wire _5797;
    wire _5799;
    wire _5817;
    wire _5820;
    wire _124;
    wire _5787;
    wire [2:0] _5825;
    wire _5777;
    wire _5778;
    wire _5771;
    wire _5769;
    wire _5772;
    wire _5773;
    wire _5765;
    wire _5763;
    wire _5766;
    wire _5767;
    wire _5774;
    wire _5761;
    wire _5762;
    wire _5775;
    wire _5779;
    wire [2:0] _5822;
    wire [2:0] _5823;
    wire [2:0] _5826;
    wire [2:0] _125;
    reg [2:0] t2_tx_level;
    wire _3473;
    wire _5815;
    wire [4:0] _5809;
    wire [5:0] _5806;
    wire [5:0] _5805;
    wire [5:0] _5807;
    wire _5808;
    wire [4:0] _5811;
    wire _5812;
    wire _5813;
    wire _5801;
    wire _5802;
    wire _5803;
    wire _5814;
    wire _5816;
    wire [4:0] _5844;
    wire [4:0] _5841;
    wire _5835;
    wire [4:0] _5837;
    wire [4:0] _5838;
    wire _5833;
    wire [4:0] _5839;
    wire _5832;
    wire [4:0] _5842;
    wire _5830;
    wire [4:0] _5845;
    wire [4:0] _5828;
    wire [4:0] _5846;
    wire [4:0] _5847;
    wire [4:0] _5848;
    wire [4:0] _5849;
    wire [4:0] _126;
    wire [4:0] _127;
    reg [4:0] t2_osr_count;
    wire _3489;
    wire _3490;
    wire _3484;
    wire _3483;
    wire _3485;
    wire _3491;
    wire _5818;
    wire _5819;
    wire [15:0] _5876;
    wire [15:0] _5945;
    wire [15:0] _5946;
    wire [15:0] _5947;
    wire [15:0] _5949;
    wire [15:0] _128;
    wire [15:0] _129;
    reg [15:0] t2_osr;
    wire [15:0] _3850;
    wire [31:0] _3852;
    wire [23:0] _3846;
    wire [31:0] _3848;
    wire [27:0] _3842;
    wire [31:0] _3844;
    wire [29:0] _3838;
    wire [31:0] _3840;
    wire _3834;
    wire [31:0] _3837;
    wire _3833;
    wire [31:0] _3841;
    wire _3832;
    wire [31:0] _3845;
    wire _3831;
    wire [31:0] _3849;
    wire _3830;
    wire [31:0] _3853;
    wire [15:0] _3854;
    wire [15:0] _3855;
    wire [15:0] _5539;
    wire [15:0] _5534;
    wire [31:0] _5536;
    wire [23:0] _5530;
    wire [31:0] _5532;
    wire [27:0] _5526;
    wire [31:0] _5528;
    wire [29:0] _5522;
    wire [31:0] _5524;
    wire [30:0] _5518;
    wire [31:0] _5520;
    wire [31:0] _5517;
    wire _5515;
    wire [31:0] _5521;
    wire _5514;
    wire [31:0] _5525;
    wire _5513;
    wire [31:0] _5529;
    wire _5512;
    wire [31:0] _5533;
    wire _5511;
    wire [31:0] _5537;
    wire [15:0] _5538;
    wire [15:0] _5540;
    wire [15:0] _5507;
    wire [31:0] _5508;
    wire [23:0] _5503;
    wire [31:0] _5504;
    wire [27:0] _5499;
    wire [31:0] _5500;
    wire [29:0] _5495;
    wire [31:0] _5496;
    wire [30:0] _5491;
    wire [31:0] _5492;
    wire _5483;
    wire _5480;
    wire _5479;
    wire _5478;
    wire _5477;
    wire _5476;
    wire _5475;
    wire _5474;
    wire _5473;
    reg _5481;
    wire _5484;
    wire _5471;
    wire _5468;
    wire _5467;
    wire _5466;
    wire _5465;
    wire _5464;
    wire _5463;
    wire _5462;
    wire _5461;
    wire [2:0] _5460;
    reg _5469;
    wire _5472;
    wire [4:0] _5456;
    wire _5457;
    wire _5454;
    wire _5453;
    wire _5452;
    wire _5451;
    wire _5450;
    wire _5449;
    wire _5448;
    wire _5447;
    wire [2:0] _5446;
    reg _5455;
    wire _5458;
    wire [4:0] _5442;
    wire _5443;
    wire _5440;
    wire _5439;
    wire _5438;
    wire _5437;
    wire _5436;
    wire _5435;
    wire _5434;
    wire _5433;
    wire [2:0] _5432;
    reg _5441;
    wire _5444;
    wire [4:0] _5428;
    wire _5429;
    wire _5426;
    wire _5425;
    wire _5424;
    wire _5423;
    wire _5422;
    wire _5421;
    wire _5420;
    wire _5419;
    wire [2:0] _5418;
    reg _5427;
    wire _5430;
    wire [4:0] _5414;
    wire _5415;
    wire _5412;
    wire _5411;
    wire _5410;
    wire _5409;
    wire _5408;
    wire _5407;
    wire _5406;
    wire _5405;
    wire [2:0] _5404;
    reg _5413;
    wire _5416;
    wire [4:0] _5400;
    wire _5401;
    wire _5398;
    wire _5397;
    wire _5396;
    wire _5395;
    wire _5394;
    wire _5393;
    wire _5392;
    wire _5391;
    wire [2:0] _5390;
    reg _5399;
    wire _5402;
    wire [4:0] _5386;
    wire _5387;
    wire _5384;
    wire _5383;
    wire _5382;
    wire _5381;
    wire _5380;
    wire _5379;
    wire _5378;
    wire _5377;
    wire [2:0] _5955;
    wire [6:0] _5951;
    wire _5952;
    wire _5950;
    wire _5953;
    wire _5954;
    wire [2:0] _5956;
    wire [2:0] _130;
    reg [2:0] cfg_t2_in_base;
    wire [2:0] _5376;
    reg _5385;
    wire _5388;
    wire [7:0] _5485;
    wire [15:0] _5486;
    wire [1:0] _5373;
    reg [15:0] _5488;
    wire [31:0] _5489;
    wire _5372;
    wire [31:0] _5493;
    wire _5371;
    wire [31:0] _5497;
    wire _5370;
    wire [31:0] _5501;
    wire _5369;
    wire [31:0] _5505;
    wire _5368;
    wire [31:0] _5509;
    wire [15:0] _5510;
    wire _5293;
    wire [15:0] _5541;
    wire [4:0] _494;
    wire [4:0] _5962;
    wire [6:0] _5958;
    wire _5959;
    wire _5957;
    wire _5960;
    wire _5961;
    wire [4:0] _5963;
    wire [4:0] _131;
    reg [4:0] cfg_t2_threshold;
    wire [5:0] _3509;
    wire [5:0] _3507;
    wire [4:0] _5358;
    wire [4:0] _3504;
    wire [3:0] _3501;
    wire _3503;
    wire [4:0] _3506;
    wire [5:0] _5355;
    wire [5:0] _5354;
    wire [5:0] _5356;
    wire _5357;
    wire [4:0] _5360;
    wire [4:0] _5978;
    wire [4:0] _5975;
    wire _5969;
    wire [4:0] _5971;
    wire [4:0] _5972;
    wire _5967;
    wire [4:0] _5973;
    wire _5966;
    wire [4:0] _5976;
    wire _5965;
    wire [4:0] _5979;
    wire [4:0] _5980;
    wire [4:0] _5981;
    wire [4:0] _5982;
    wire [4:0] _5984;
    wire [4:0] _132;
    wire [4:0] _133;
    reg [4:0] t2_isr_count;
    wire [5:0] _3500;
    wire [5:0] _3508;
    wire _3510;
    wire _3511;
    wire [5:0] _5990;
    wire [6:0] _5986;
    wire _5987;
    wire _5985;
    wire _5988;
    wire _5989;
    wire [5:0] _5991;
    wire [5:0] _134;
    reg [5:0] cfg_t2_shift;
    wire _3495;
    wire _3494;
    wire _3496;
    wire _3512;
    wire [15:0] _6003;
    wire _3470;
    wire [15:0] _6000;
    wire _5995;
    wire [15:0] _5996;
    wire [15:0] _5997;
    wire _5994;
    wire [15:0] _5998;
    wire _5993;
    wire [15:0] _6001;
    wire _5992;
    wire [15:0] _6004;
    wire [15:0] _6005;
    wire [15:0] _6006;
    wire [15:0] _6007;
    wire [15:0] _6009;
    wire [15:0] _135;
    wire [15:0] _136;
    reg [15:0] t2_isr;
    wire [15:0] _3686;
    reg [15:0] _3705;
    wire _6047;
    wire [15:0] _6048;
    wire [2:0] _3530;
    wire _3532;
    wire [2:0] _3527;
    wire _3529;
    wire _3533;
    wire [15:0] _6049;
    wire [4:0] _3553;
    wire [15:0] _3554;
    wire [1:0] _3541;
    wire _6043;
    wire [15:0] _6044;
    wire [15:0] _6039;
    wire [15:0] _6040;
    wire _6016;
    wire [15:0] _6041;
    wire _6014;
    wire [15:0] _6045;
    wire _6013;
    wire [15:0] _6050;
    wire _6012;
    wire [15:0] _6055;
    wire _6011;
    wire [15:0] _6062;
    wire [15:0] _6063;
    wire [15:0] _6064;
    wire [15:0] _6065;
    wire [15:0] _6067;
    wire [15:0] _137;
    wire [15:0] _138;
    reg [15:0] t2_y;
    wire [15:0] _6025;
    reg [15:0] _6038;
    wire _6024;
    wire [15:0] _6073;
    wire _6022;
    wire [2:0] _6017;
    wire _6019;
    wire _6020;
    wire _6023;
    wire [15:0] _6074;
    wire _6072;
    wire [15:0] _6075;
    wire _6071;
    wire [15:0] _6079;
    wire _6070;
    wire [15:0] _6084;
    wire _6069;
    wire [15:0] _6088;
    wire _6068;
    wire [15:0] _6094;
    wire [15:0] _6095;
    wire [15:0] _6096;
    wire [15:0] _6097;
    wire [15:0] _6099;
    wire [15:0] _139;
    wire [15:0] _140;
    reg [15:0] t2_x;
    wire _6103;
    wire _6104;
    wire _6105;
    wire [2:0] _6056;
    reg _6114;
    wire _6101;
    wire _6115;
    wire _6121;
    wire [7:0] _6129;
    reg [7:0] t2_pc;
    wire [7:0] _6130;
    wire [7:0] _6131;
    wire [7:0] _6132;
    wire [7:0] _6133;
    wire [7:0] _141;
    wire [7:0] _142;
    wire [7:0] _6138;
    wire _6134;
    wire [15:0] _6144;
    wire [15:0] _143;
    wire [2:0] _3438;
    wire _3440;
    wire _3454;
    wire _3467;
    wire _3475;
    wire _3481;
    wire _3492;
    wire _3514;
    wire _3515;
    wire _3516;
    wire [3:0] _6155;
    wire _3424;
    wire _3425;
    wire [3:0] _6158;
    wire _3419;
    wire [3:0] _6159;
    wire _3413;
    wire [3:0] _6161;
    wire [3:0] _144;
    wire [3:0] _145;
    reg [3:0] t2_delay_left;
    wire _3436;
    wire [15:0] _6174;
    wire _1860;
    wire [6:0] _6163;
    wire _6164;
    wire _6162;
    wire _6165;
    wire _6166;
    wire [15:0] _6167;
    wire [15:0] _146;
    reg [15:0] cfg_t2_clkdiv;
    wire _6172;
    wire [15:0] _6176;
    wire [15:0] _6170;
    wire [15:0] _6177;
    wire _6168;
    wire [15:0] _6179;
    wire [15:0] _147;
    reg [15:0] t2_div_count;
    wire _3418;
    wire _3406;
    wire _3405;
    wire _3407;
    reg t2_loaded;
    wire _3411;
    wire _3404;
    wire _3412;
    wire _3434;
    wire _3437;
    wire _6182;
    wire _6184;
    wire _6186;
    wire _6188;
    wire _148;
    wire _567;
    wire [2:0] _6190;
    wire [2:0] _6191;
    wire [2:0] _6209;
    wire [2:0] _149;
    reg [2:0] t2_rx_level;
    wire _6220;
    wire _6221;
    wire _6217;
    wire [6:0] _6213;
    wire _6214;
    wire _6210;
    wire _6211;
    wire _6212;
    wire _6215;
    wire _6218;
    wire _6222;
    wire _150;
    wire _6199;
    wire _6203;
    wire _6207;
    wire [1:0] _6225;
    wire [1:0] _151;
    reg [1:0] t2_rx_rd;
    reg [15:0] _593;
    wire _765;
    wire _766;
    reg [15:0] t1_rx_mem_3;
    wire _759;
    wire _760;
    reg [15:0] t1_rx_mem_2;
    wire _753;
    wire _754;
    reg [15:0] t1_rx_mem_1;
    wire [1:0] _6227;
    wire [1:0] _6228;
    wire [1:0] _152;
    reg [1:0] t1_rx_wr;
    wire _747;
    wire _748;
    wire [15:0] _6405;
    wire [31:0] _6407;
    wire [23:0] _6401;
    wire [31:0] _6403;
    wire [27:0] _6397;
    wire [31:0] _6399;
    wire [29:0] _6393;
    wire [31:0] _6395;
    wire _6389;
    wire [31:0] _6392;
    wire _6388;
    wire [31:0] _6396;
    wire _6387;
    wire [31:0] _6400;
    wire _6386;
    wire [31:0] _6404;
    wire _6385;
    wire [31:0] _6408;
    wire [15:0] _6409;
    wire [15:0] _6410;
    wire [15:0] _6411;
    wire [15:0] _6381;
    wire [31:0] _6382;
    wire [23:0] _6377;
    wire [31:0] _6378;
    wire [27:0] _6373;
    wire [31:0] _6374;
    wire [29:0] _6369;
    wire [31:0] _6370;
    wire [30:0] _6365;
    wire [31:0] _6366;
    wire [31:0] _6363;
    wire _6303;
    wire [31:0] _6367;
    wire _6302;
    wire [31:0] _6371;
    wire _6301;
    wire [31:0] _6375;
    wire _6300;
    wire [31:0] _6379;
    wire [4:0] _6298;
    wire _6299;
    wire [31:0] _6383;
    wire [15:0] _6384;
    wire [15:0] _6412;
    wire [15:0] _6281;
    wire [31:0] _6283;
    wire [23:0] _6277;
    wire [31:0] _6279;
    wire [27:0] _6273;
    wire [31:0] _6275;
    wire [29:0] _6269;
    wire [31:0] _6271;
    wire _6265;
    wire [31:0] _6268;
    wire _6264;
    wire [31:0] _6272;
    wire _6263;
    wire [31:0] _6276;
    wire _6262;
    wire [31:0] _6280;
    wire _6261;
    wire [31:0] _6284;
    wire [15:0] _6285;
    wire [15:0] _6286;
    wire [15:0] _6287;
    wire [15:0] _6257;
    wire [31:0] _6258;
    wire [23:0] _6253;
    wire [31:0] _6254;
    wire [27:0] _6249;
    wire [31:0] _6250;
    wire [29:0] _6245;
    wire [31:0] _6246;
    wire [30:0] _6241;
    wire [31:0] _6242;
    wire [31:0] _6239;
    wire _6237;
    wire [31:0] _6243;
    wire _6236;
    wire [31:0] _6247;
    wire _6235;
    wire [31:0] _6251;
    wire _6234;
    wire [31:0] _6255;
    wire [4:0] _6232;
    wire _6233;
    wire [31:0] _6259;
    wire [15:0] _6260;
    wire [15:0] _6288;
    wire _6230;
    wire [15:0] _6413;
    wire [15:0] _153;
    reg [15:0] t1_rx_mem_0;
    wire [1:0] _6443;
    wire _6440;
    wire _6435;
    wire _6436;
    wire _6430;
    wire _6428;
    wire _6431;
    wire _6432;
    wire _6424;
    wire _6425;
    wire _6421;
    wire _6418;
    wire _6414;
    wire _6415;
    wire _6416;
    wire _6419;
    wire _6422;
    wire _6426;
    wire _154;
    wire _6433;
    wire _6437;
    wire _6441;
    wire [1:0] _6444;
    wire [1:0] _155;
    reg [1:0] t1_rx_rd;
    reg [15:0] _768;
    wire _547;
    wire _548;
    reg [15:0] t0_rx_mem_3;
    wire _541;
    wire _542;
    reg [15:0] t0_rx_mem_2;
    wire _535;
    wire _536;
    reg [15:0] t0_rx_mem_1;
    wire [1:0] _6446;
    wire [1:0] _6447;
    wire [1:0] _156;
    reg [1:0] t0_rx_wr;
    wire _529;
    wire _530;
    wire [15:0] _6684;
    wire [31:0] _6686;
    wire [23:0] _6680;
    wire [31:0] _6682;
    wire [27:0] _6676;
    wire [31:0] _6678;
    wire [29:0] _6672;
    wire [31:0] _6674;
    wire _6668;
    wire [31:0] _6671;
    wire _6667;
    wire [31:0] _6675;
    wire _6666;
    wire [31:0] _6679;
    wire _6665;
    wire [31:0] _6683;
    wire _6664;
    wire [31:0] _6687;
    wire [15:0] _6688;
    wire [15:0] _6689;
    wire [15:0] _6690;
    wire [15:0] _6660;
    wire [31:0] _6661;
    wire [23:0] _6656;
    wire [31:0] _6657;
    wire [27:0] _6652;
    wire [31:0] _6653;
    wire [29:0] _6648;
    wire [31:0] _6649;
    wire [30:0] _6644;
    wire [31:0] _6645;
    wire [31:0] _6642;
    wire _6640;
    wire [31:0] _6646;
    wire _6639;
    wire [31:0] _6650;
    wire _6638;
    wire [31:0] _6654;
    wire _6637;
    wire [31:0] _6658;
    wire [4:0] _6635;
    wire _6636;
    wire [31:0] _6662;
    wire [15:0] _6663;
    wire [15:0] _6691;
    wire [15:0] _6626;
    wire [31:0] _6628;
    wire [23:0] _6622;
    wire [31:0] _6624;
    wire [27:0] _6618;
    wire [31:0] _6620;
    wire [29:0] _6614;
    wire [31:0] _6616;
    wire _6610;
    wire [31:0] _6613;
    wire _6609;
    wire [31:0] _6617;
    wire _6608;
    wire [31:0] _6621;
    wire _6607;
    wire [31:0] _6625;
    wire _6606;
    wire [31:0] _6629;
    wire [15:0] _6630;
    wire [15:0] _6631;
    wire [15:0] _6632;
    wire [15:0] _6602;
    wire [31:0] _6603;
    wire [23:0] _6598;
    wire [31:0] _6599;
    wire [27:0] _6594;
    wire [31:0] _6595;
    wire [29:0] _6590;
    wire [31:0] _6591;
    wire [30:0] _6586;
    wire [31:0] _6587;
    wire [15:0] _1377;
    wire [31:0] _1379;
    wire [23:0] _1373;
    wire [31:0] _1375;
    wire [27:0] _1369;
    wire [31:0] _1371;
    wire [29:0] _1365;
    wire [31:0] _1367;
    wire _1361;
    wire [31:0] _1364;
    wire _1360;
    wire [31:0] _1368;
    wire _1359;
    wire [31:0] _1372;
    wire _1358;
    wire [31:0] _1376;
    wire _1357;
    wire [31:0] _1380;
    wire [15:0] _1381;
    wire [15:0] _1382;
    wire [15:0] _6522;
    wire [15:0] _6517;
    wire [31:0] _6519;
    wire [23:0] _6513;
    wire [31:0] _6515;
    wire [27:0] _6509;
    wire [31:0] _6511;
    wire [29:0] _6505;
    wire [31:0] _6507;
    wire [30:0] _6501;
    wire [31:0] _6503;
    wire [31:0] _6500;
    wire _6498;
    wire [31:0] _6504;
    wire _6497;
    wire [31:0] _6508;
    wire _6496;
    wire [31:0] _6512;
    wire _6495;
    wire [31:0] _6516;
    wire _6494;
    wire [31:0] _6520;
    wire [15:0] _6521;
    wire [15:0] _6523;
    wire [15:0] _6490;
    wire [31:0] _6491;
    wire [23:0] _6486;
    wire [31:0] _6487;
    wire [27:0] _6482;
    wire [31:0] _6483;
    wire [29:0] _6478;
    wire [31:0] _6479;
    wire [30:0] _6474;
    wire [31:0] _6475;
    wire _1525;
    wire _1522;
    wire _1521;
    wire _1520;
    wire _1519;
    wire _1518;
    wire _1517;
    wire _1516;
    wire _1515;
    reg _1523;
    wire _1526;
    wire _1513;
    wire _1510;
    wire _1509;
    wire _1508;
    wire _1507;
    wire _1506;
    wire _1505;
    wire _1504;
    wire _1503;
    wire [2:0] _1502;
    reg _1511;
    wire _1514;
    wire _1499;
    wire _1496;
    wire _1495;
    wire _1494;
    wire _1493;
    wire _1492;
    wire _1491;
    wire _1490;
    wire _1489;
    wire [2:0] _1488;
    reg _1497;
    wire _1500;
    wire _1485;
    wire _1482;
    wire _1481;
    wire _1480;
    wire _1479;
    wire _1478;
    wire _1477;
    wire _1476;
    wire _1475;
    wire [2:0] _1474;
    reg _1483;
    wire _1486;
    wire _1471;
    wire _1468;
    wire _1467;
    wire _1466;
    wire _1465;
    wire _1464;
    wire _1463;
    wire _1462;
    wire _1461;
    wire [2:0] _1460;
    reg _1469;
    wire _1472;
    wire _1457;
    wire _1454;
    wire _1453;
    wire _1452;
    wire _1451;
    wire _1450;
    wire _1449;
    wire _1448;
    wire _1447;
    wire [2:0] _1446;
    reg _1455;
    wire _1458;
    wire _1443;
    wire _1440;
    wire _1439;
    wire _1438;
    wire _1437;
    wire _1436;
    wire _1435;
    wire _1434;
    wire _1433;
    wire [2:0] _1432;
    reg _1441;
    wire _1444;
    wire _1429;
    wire _1426;
    wire _1425;
    wire _1424;
    wire _1423;
    wire _1422;
    wire _1421;
    wire _1420;
    wire _1419;
    wire [2:0] _6453;
    wire _6450;
    wire _6448;
    wire _6451;
    wire _6452;
    wire [2:0] _6454;
    wire [2:0] _157;
    reg [2:0] cfg_t0_in_base;
    wire [2:0] _1418;
    reg _1427;
    wire _1430;
    wire [7:0] _1527;
    wire [15:0] _1528;
    wire [1:0] _1415;
    reg [15:0] _1536;
    wire [31:0] _6472;
    wire _6471;
    wire [31:0] _6476;
    wire _6470;
    wire [31:0] _6480;
    wire _6469;
    wire [31:0] _6484;
    wire _6468;
    wire [31:0] _6488;
    wire _6467;
    wire [31:0] _6492;
    wire [15:0] _6493;
    wire [15:0] _6524;
    wire [15:0] _6526;
    wire [15:0] _6465;
    wire _6460;
    wire [15:0] _6461;
    wire [15:0] _6462;
    wire _6458;
    wire [15:0] _6463;
    wire _6457;
    wire [15:0] _6466;
    wire _6456;
    wire [15:0] _6527;
    wire [15:0] _6528;
    wire [15:0] _6529;
    wire [15:0] _6530;
    wire [15:0] _6532;
    wire [15:0] _158;
    wire [15:0] _159;
    reg [15:0] t0_isr;
    wire [31:0] _6584;
    wire _6582;
    wire [31:0] _6588;
    wire _6581;
    wire [31:0] _6592;
    wire _6580;
    wire [31:0] _6596;
    wire _6579;
    wire [31:0] _6600;
    wire [4:0] _6556;
    wire [5:0] _6553;
    wire [5:0] _6552;
    wire [5:0] _6554;
    wire _6555;
    wire [4:0] _6558;
    wire [4:0] _6538;
    wire _6535;
    wire _6533;
    wire _6536;
    wire _6537;
    wire [4:0] _6539;
    wire [4:0] _160;
    reg [4:0] cfg_t0_threshold;
    wire [5:0] _1226;
    wire [4:0] _1221;
    wire [3:0] _1218;
    wire _1220;
    wire [4:0] _1223;
    wire [5:0] _1224;
    wire [5:0] _1217;
    wire [5:0] _1225;
    wire _1227;
    wire _1228;
    wire _1212;
    wire _1211;
    wire _1213;
    wire _1229;
    wire [4:0] _6560;
    wire _1187;
    wire [4:0] _6549;
    wire _6543;
    wire [4:0] _6545;
    wire [4:0] _6546;
    wire _6542;
    wire [4:0] _6547;
    wire _6541;
    wire [4:0] _6550;
    wire _6540;
    wire [4:0] _6561;
    wire [4:0] _6562;
    wire [4:0] _6563;
    wire [4:0] _6564;
    wire [4:0] _6566;
    wire [4:0] _161;
    wire [4:0] _162;
    reg [4:0] t0_isr_count;
    wire [4:0] _6577;
    wire _6578;
    wire [31:0] _6604;
    wire [15:0] _6605;
    wire [5:0] _6572;
    wire _6569;
    wire _6567;
    wire _6570;
    wire _6571;
    wire [5:0] _6573;
    wire [5:0] _163;
    reg [5:0] cfg_t0_shift;
    wire _1352;
    wire [15:0] _6633;
    wire _6575;
    wire [15:0] _6692;
    wire [15:0] _164;
    reg [15:0] t0_rx_mem_0;
    wire [1:0] _6725;
    wire _6722;
    wire _6717;
    wire _6718;
    wire _6713;
    wire _6709;
    wire _6707;
    wire _6710;
    wire _6711;
    wire _6703;
    wire _6704;
    wire _6700;
    wire [6:0] _433;
    wire _6697;
    wire _6693;
    wire _6694;
    wire _4729;
    wire _4730;
    wire _6695;
    wire _6698;
    wire _6701;
    wire _6705;
    wire _165;
    wire _6712;
    wire _6714;
    wire _6715;
    wire _6719;
    wire _6723;
    wire [1:0] _6726;
    wire [1:0] _166;
    reg [1:0] t0_rx_rd;
    reg [15:0] _550;
    reg [15:0] _6740;
    wire [15:0] _6741;
    wire [9:0] _6739;
    wire _6738;
    wire _6734;
    wire _6732;
    wire _6735;
    wire _6729;
    wire _6727;
    wire _6730;
    wire _6736;
    wire _6737;
    wire _167;
    wire [15:0] _6747;
    wire [15:0] _168;
    wire [15:0] _169;
    wire _5022;
    wire _5023;
    wire [15:0] _6806;
    wire [15:0] _6807;
    reg [15:0] t1_tx_mem_0;
    wire [1:0] _6781;
    wire _6775;
    wire _6752;
    wire _6749;
    wire _6750;
    wire _6751;
    wire _6753;
    wire _6771;
    wire _6774;
    wire _170;
    wire _6776;
    wire [1:0] _6782;
    wire [1:0] _171;
    reg [1:0] t1_tx_rd;
    reg [15:0] _6832;
    wire _2712;
    wire _6769;
    wire [4:0] _6763;
    wire [5:0] _6760;
    wire [5:0] _6759;
    wire [5:0] _6761;
    wire _6762;
    wire [4:0] _6765;
    wire _6766;
    wire _6767;
    wire _6755;
    wire _6756;
    wire _6757;
    wire _6768;
    wire _6770;
    wire [4:0] _6800;
    wire [4:0] _6797;
    wire _6791;
    wire [4:0] _6793;
    wire [4:0] _6794;
    wire _6789;
    wire [4:0] _6795;
    wire _6788;
    wire [4:0] _6798;
    wire _6786;
    wire [4:0] _6801;
    wire [4:0] _6784;
    wire [4:0] _6802;
    wire [4:0] _6803;
    wire [4:0] _6804;
    wire [4:0] _6805;
    wire [4:0] _172;
    wire [4:0] _173;
    reg [4:0] t1_osr_count;
    wire _2728;
    wire _2729;
    wire _2723;
    wire _2722;
    wire _2724;
    wire _2730;
    wire _6772;
    wire _6773;
    wire [15:0] _6833;
    wire [15:0] _6902;
    wire [15:0] _6903;
    wire [15:0] _6904;
    wire [15:0] _6906;
    wire [15:0] _174;
    wire [15:0] _175;
    reg [15:0] t1_osr;
    wire [15:0] _3089;
    wire [31:0] _3091;
    wire [23:0] _3085;
    wire [31:0] _3087;
    wire [27:0] _3081;
    wire [31:0] _3083;
    wire [29:0] _3077;
    wire [31:0] _3079;
    wire _3073;
    wire [31:0] _3076;
    wire _3072;
    wire [31:0] _3080;
    wire _3071;
    wire [31:0] _3084;
    wire _3070;
    wire [31:0] _3088;
    wire _3069;
    wire [31:0] _3092;
    wire [15:0] _3093;
    wire [15:0] _3094;
    wire [15:0] _6360;
    wire [15:0] _6355;
    wire [31:0] _6357;
    wire [23:0] _6351;
    wire [31:0] _6353;
    wire [27:0] _6347;
    wire [31:0] _6349;
    wire [29:0] _6343;
    wire [31:0] _6345;
    wire [30:0] _6339;
    wire [31:0] _6341;
    wire [31:0] _6338;
    wire _6336;
    wire [31:0] _6342;
    wire _6335;
    wire [31:0] _6346;
    wire _6334;
    wire [31:0] _6350;
    wire _6333;
    wire [31:0] _6354;
    wire _6332;
    wire [31:0] _6358;
    wire [15:0] _6359;
    wire [15:0] _6361;
    wire [15:0] _6328;
    wire [31:0] _6329;
    wire [23:0] _6324;
    wire [31:0] _6325;
    wire [27:0] _6320;
    wire [31:0] _6321;
    wire [29:0] _6316;
    wire [31:0] _6317;
    wire [30:0] _6312;
    wire [31:0] _6313;
    wire _4969;
    wire _4966;
    wire _4965;
    wire _4964;
    wire _4963;
    wire _4962;
    wire _4961;
    wire _4960;
    wire _4959;
    reg _4967;
    wire _4970;
    wire _4957;
    wire _4954;
    wire _4953;
    wire _4952;
    wire _4951;
    wire _4950;
    wire _4949;
    wire _4948;
    wire _4947;
    wire [2:0] _4946;
    reg _4955;
    wire _4958;
    wire _4943;
    wire _4940;
    wire _4939;
    wire _4938;
    wire _4937;
    wire _4936;
    wire _4935;
    wire _4934;
    wire _4933;
    wire [2:0] _4932;
    reg _4941;
    wire _4944;
    wire _4929;
    wire _4926;
    wire _4925;
    wire _4924;
    wire _4923;
    wire _4922;
    wire _4921;
    wire _4920;
    wire _4919;
    wire [2:0] _4918;
    reg _4927;
    wire _4930;
    wire _4915;
    wire _4912;
    wire _4911;
    wire _4910;
    wire _4909;
    wire _4908;
    wire _4907;
    wire _4906;
    wire _4905;
    wire [2:0] _4904;
    reg _4913;
    wire _4916;
    wire _4901;
    wire _4898;
    wire _4897;
    wire _4896;
    wire _4895;
    wire _4894;
    wire _4893;
    wire _4892;
    wire _4891;
    wire [2:0] _4890;
    reg _4899;
    wire _4902;
    wire _4887;
    wire _4884;
    wire _4883;
    wire _4882;
    wire _4881;
    wire _4880;
    wire _4879;
    wire _4878;
    wire _4877;
    wire [2:0] _4876;
    reg _4885;
    wire _4888;
    wire _4873;
    wire _4870;
    wire _4869;
    wire _4868;
    wire _4867;
    wire _4866;
    wire _4865;
    wire _4864;
    wire _4863;
    wire [2:0] _6912;
    wire [6:0] _6908;
    wire _6909;
    wire _6907;
    wire _6910;
    wire _6911;
    wire [2:0] _6913;
    wire [2:0] _176;
    reg [2:0] cfg_t1_in_base;
    wire [2:0] _4862;
    reg _4871;
    wire _4874;
    wire [7:0] _4971;
    wire [15:0] _4972;
    wire [1:0] _4859;
    reg [15:0] _4974;
    wire [31:0] _6310;
    wire _6309;
    wire [31:0] _6314;
    wire _6308;
    wire [31:0] _6318;
    wire _6307;
    wire [31:0] _6322;
    wire _6306;
    wire [31:0] _6326;
    wire _6305;
    wire [31:0] _6330;
    wire [15:0] _6331;
    wire _4857;
    wire [15:0] _6362;
    wire [4:0] _6919;
    wire [6:0] _6915;
    wire _6916;
    wire _6914;
    wire _6917;
    wire _6918;
    wire [4:0] _6920;
    wire [4:0] _177;
    reg [4:0] cfg_t1_threshold;
    wire [5:0] _2748;
    wire [5:0] _2746;
    wire [4:0] _6295;
    wire [4:0] _2743;
    wire [3:0] _2740;
    wire _2742;
    wire [4:0] _2745;
    wire [5:0] _6292;
    wire [5:0] _6291;
    wire [5:0] _6293;
    wire _6294;
    wire [4:0] _6297;
    wire [4:0] _6935;
    wire [4:0] _6932;
    wire _6926;
    wire [4:0] _6928;
    wire [4:0] _6929;
    wire _6924;
    wire [4:0] _6930;
    wire _6923;
    wire [4:0] _6933;
    wire _6922;
    wire [4:0] _6936;
    wire [4:0] _6937;
    wire [4:0] _6938;
    wire [4:0] _6939;
    wire [4:0] _6941;
    wire [4:0] _178;
    wire [4:0] _179;
    reg [4:0] t1_isr_count;
    wire [5:0] _2739;
    wire [5:0] _2747;
    wire _2749;
    wire _2750;
    wire [5:0] _6947;
    wire [6:0] _6943;
    wire _6944;
    wire _6942;
    wire _6945;
    wire _6946;
    wire [5:0] _6948;
    wire [5:0] _180;
    reg [5:0] cfg_t1_shift;
    wire _2734;
    wire _2733;
    wire _2735;
    wire _2751;
    wire [15:0] _6960;
    wire _2709;
    wire [15:0] _6957;
    wire _6952;
    wire [15:0] _6953;
    wire [15:0] _6954;
    wire _6951;
    wire [15:0] _6955;
    wire _6950;
    wire [15:0] _6958;
    wire _6949;
    wire [15:0] _6961;
    wire [15:0] _6962;
    wire [15:0] _6963;
    wire [15:0] _6964;
    wire [15:0] _6966;
    wire [15:0] _181;
    wire [15:0] _182;
    reg [15:0] t1_isr;
    wire [15:0] _2925;
    reg [15:0] _2944;
    wire _7004;
    wire [15:0] _7005;
    wire [2:0] _2769;
    wire _2771;
    wire [2:0] _2766;
    wire _2768;
    wire _2772;
    wire [15:0] _7006;
    wire [4:0] _2792;
    wire [15:0] _2793;
    wire [1:0] _2780;
    wire _7000;
    wire [15:0] _7001;
    wire [15:0] _6996;
    wire [15:0] _6997;
    wire _6973;
    wire [15:0] _6998;
    wire _6971;
    wire [15:0] _7002;
    wire _6970;
    wire [15:0] _7007;
    wire _6969;
    wire [15:0] _7012;
    wire _6968;
    wire [15:0] _7019;
    wire [15:0] _7020;
    wire [15:0] _7021;
    wire [15:0] _7022;
    wire [15:0] _7024;
    wire [15:0] _183;
    wire [15:0] _184;
    reg [15:0] t1_y;
    wire [15:0] _6982;
    reg [15:0] _6995;
    wire _6981;
    wire [15:0] _7030;
    wire _6979;
    wire [2:0] _6974;
    wire _6976;
    wire _6977;
    wire _6980;
    wire [15:0] _7031;
    wire _7029;
    wire [15:0] _7032;
    wire _7028;
    wire [15:0] _7036;
    wire _7027;
    wire [15:0] _7041;
    wire _7026;
    wire [15:0] _7045;
    wire _7025;
    wire [15:0] _7051;
    wire [15:0] _7052;
    wire [15:0] _7053;
    wire [15:0] _7054;
    wire [15:0] _7056;
    wire [15:0] _185;
    wire [15:0] _186;
    reg [15:0] t1_x;
    wire _7060;
    wire _7061;
    wire _7062;
    wire [2:0] _7013;
    reg _7071;
    wire _7058;
    wire _7072;
    wire _7078;
    wire [7:0] _7086;
    reg [7:0] t1_pc;
    wire [7:0] _7087;
    wire [7:0] _7088;
    wire [7:0] _7089;
    wire [7:0] _7090;
    wire [7:0] _187;
    wire [7:0] _188;
    wire [7:0] _7092;
    wire _7091;
    wire [15:0] _7098;
    wire [15:0] _189;
    wire [2:0] _2677;
    wire _2679;
    wire _2693;
    wire _2706;
    wire _2714;
    wire _2720;
    wire _2731;
    wire _2753;
    wire _2754;
    wire _2755;
    wire [3:0] _7109;
    wire _2663;
    wire _2664;
    wire [3:0] _7112;
    wire _2658;
    wire [3:0] _7113;
    wire _2652;
    wire [3:0] _7115;
    wire [3:0] _190;
    wire [3:0] _191;
    reg [3:0] t1_delay_left;
    wire _2675;
    wire [15:0] _7128;
    wire _1876;
    wire [6:0] _7117;
    wire _7118;
    wire _7116;
    wire _7119;
    wire _7120;
    wire [15:0] _7121;
    wire [15:0] _192;
    reg [15:0] cfg_t1_clkdiv;
    wire _7126;
    wire [15:0] _7130;
    wire [15:0] _7124;
    wire [15:0] _7131;
    wire _7122;
    wire [15:0] _7133;
    wire [15:0] _193;
    reg [15:0] t1_div_count;
    wire _2657;
    wire _2645;
    wire _2644;
    wire _2646;
    reg t1_loaded;
    wire _2650;
    wire _2643;
    wire _2651;
    wire _2673;
    wire _2676;
    wire _7136;
    wire _7138;
    wire _7140;
    wire _7142;
    wire _194;
    wire _742;
    wire [2:0] _7144;
    wire [2:0] _7145;
    wire [2:0] _7148;
    wire [2:0] _195;
    reg [2:0] t1_rx_level;
    wire _6439;
    reg _7165;
    wire _7166;
    wire [1:0] _1887;
    wire _7161;
    wire _7162;
    wire _7163;
    wire [9:0] _7153;
    wire [6:0] _7150;
    wire _7151;
    wire _7149;
    wire _7152;
    wire [9:0] _7154;
    wire [9:0] _196;
    reg [9:0] cfg_buf_end;
    wire _7157;
    wire _7158;
    wire _7156;
    wire _7159;
    wire _7164;
    wire _7167;
    wire _197;
    wire _7172;
    wire _7173;
    wire _7175;
    wire [9:0] _7178;
    wire [6:0] _7169;
    wire _7170;
    wire _7168;
    wire _7171;
    wire [9:0] _7180;
    wire [9:0] _198;
    reg [9:0] buf_ptr;
    wire _7189;
    wire _7190;
    wire [3:0] _7185;
    wire [6:0] _7182;
    wire _7183;
    wire _7181;
    wire _7184;
    wire [3:0] _7186;
    wire [3:0] _199;
    reg [3:0] cfg_buf_ctrl;
    wire [1:0] _1896;
    wire _7188;
    wire _7191;
    wire _7196;
    wire _7201;
    wire _7204;
    wire _200;
    wire _4635;
    wire _4648;
    wire _4652;
    wire [2:0] _7206;
    wire [2:0] _7207;
    wire [2:0] _7210;
    wire [2:0] _201;
    reg [2:0] t3_tx_level;
    wire _4240;
    wire _4688;
    wire [4:0] _4682;
    wire [5:0] _4679;
    wire [5:0] _4678;
    wire [5:0] _4680;
    wire _4681;
    wire [4:0] _4684;
    wire _4685;
    wire _4686;
    wire _4674;
    wire _4675;
    wire _4676;
    wire _4687;
    wire _4689;
    wire [4:0] _7228;
    wire [4:0] _7225;
    wire _7219;
    wire [4:0] _7221;
    wire [4:0] _7222;
    wire _7217;
    wire [4:0] _7223;
    wire _7216;
    wire [4:0] _7226;
    wire _7214;
    wire [4:0] _7229;
    wire [4:0] _7212;
    wire [4:0] _7230;
    wire [4:0] _7231;
    wire [4:0] _7232;
    wire [4:0] _7233;
    wire [4:0] _202;
    wire [4:0] _203;
    reg [4:0] t3_osr_count;
    wire _4256;
    wire _4257;
    wire _4251;
    wire _4250;
    wire _4252;
    wire _4258;
    wire _4691;
    wire _4692;
    wire [15:0] _7260;
    wire [15:0] _7341;
    wire [15:0] _7342;
    wire [15:0] _7343;
    wire [15:0] _7345;
    wire [15:0] _204;
    wire [15:0] _205;
    reg [15:0] t3_osr;
    wire [15:0] _4427;
    wire [31:0] _4429;
    wire [23:0] _4423;
    wire [31:0] _4425;
    wire [27:0] _4419;
    wire [31:0] _4421;
    wire [29:0] _4415;
    wire [31:0] _4417;
    wire _4411;
    wire [31:0] _4414;
    wire _4410;
    wire [31:0] _4418;
    wire _4409;
    wire [31:0] _4422;
    wire _4408;
    wire [31:0] _4426;
    wire _4407;
    wire [31:0] _4430;
    wire [15:0] _4431;
    wire [15:0] _4432;
    wire [15:0] _5188;
    wire [15:0] _5183;
    wire [31:0] _5185;
    wire [23:0] _5179;
    wire [31:0] _5181;
    wire [27:0] _5175;
    wire [31:0] _5177;
    wire [29:0] _5171;
    wire [31:0] _5173;
    wire [30:0] _5167;
    wire [31:0] _5169;
    wire [31:0] _5166;
    wire _5164;
    wire [31:0] _5170;
    wire _5163;
    wire [31:0] _5174;
    wire _5162;
    wire [31:0] _5178;
    wire _5161;
    wire [31:0] _5182;
    wire _5160;
    wire [31:0] _5186;
    wire [15:0] _5187;
    wire [15:0] _5189;
    wire [15:0] _5156;
    wire [31:0] _5157;
    wire [23:0] _5152;
    wire [31:0] _5153;
    wire [27:0] _5148;
    wire [31:0] _5149;
    wire [29:0] _5144;
    wire [31:0] _5145;
    wire [30:0] _5140;
    wire [31:0] _5141;
    wire _4575;
    wire _4572;
    wire _4571;
    wire _4570;
    wire _4569;
    wire _4568;
    wire _4567;
    wire _4566;
    wire _4565;
    reg _4573;
    wire _4576;
    wire _4563;
    wire _4560;
    wire _4559;
    wire _4558;
    wire _4557;
    wire _4556;
    wire _4555;
    wire _4554;
    wire _4553;
    wire [2:0] _4552;
    reg _4561;
    wire _4564;
    wire _4549;
    wire _4546;
    wire _4545;
    wire _4544;
    wire _4543;
    wire _4542;
    wire _4541;
    wire _4540;
    wire _4539;
    wire [2:0] _4538;
    reg _4547;
    wire _4550;
    wire _4535;
    wire _4532;
    wire _4531;
    wire _4530;
    wire _4529;
    wire _4528;
    wire _4527;
    wire _4526;
    wire _4525;
    wire [2:0] _4524;
    reg _4533;
    wire _4536;
    wire _4521;
    wire _4518;
    wire _4517;
    wire _4516;
    wire _4515;
    wire _4514;
    wire _4513;
    wire _4512;
    wire _4511;
    wire [2:0] _4510;
    reg _4519;
    wire _4522;
    wire _4507;
    wire _4504;
    wire _4503;
    wire _4502;
    wire _4501;
    wire _4500;
    wire _4499;
    wire _4498;
    wire _4497;
    wire [2:0] _4496;
    reg _4505;
    wire _4508;
    wire _4493;
    wire _4490;
    wire _4489;
    wire _4488;
    wire _4487;
    wire _4486;
    wire _4485;
    wire _4484;
    wire _4483;
    wire [2:0] _4482;
    reg _4491;
    wire _4494;
    wire _4479;
    wire _4476;
    wire _4475;
    wire _4474;
    wire _4473;
    wire _4472;
    wire _4471;
    wire _4470;
    wire _4469;
    wire [2:0] _7351;
    wire _7348;
    wire _7346;
    wire _7349;
    wire _7350;
    wire [2:0] _7352;
    wire [2:0] _206;
    reg [2:0] cfg_t3_in_base;
    wire [2:0] _4468;
    reg _4477;
    wire _4480;
    wire [7:0] _4577;
    wire [15:0] _4578;
    wire [1:0] _4465;
    reg [15:0] _4586;
    wire [31:0] _5138;
    wire _5137;
    wire [31:0] _5142;
    wire _5136;
    wire [31:0] _5146;
    wire _5135;
    wire [31:0] _5150;
    wire _5134;
    wire [31:0] _5154;
    wire _5133;
    wire [31:0] _5158;
    wire [15:0] _5159;
    wire _4402;
    wire [15:0] _5190;
    wire [4:0] _7358;
    wire _7355;
    wire _7353;
    wire _7356;
    wire _7357;
    wire [4:0] _7359;
    wire [4:0] _207;
    reg [4:0] cfg_t3_threshold;
    wire [5:0] _4276;
    wire [5:0] _4274;
    wire [4:0] _5123;
    wire [4:0] _4271;
    wire [3:0] _4268;
    wire _4270;
    wire [4:0] _4273;
    wire [5:0] _5120;
    wire [5:0] _5119;
    wire [5:0] _5121;
    wire _5122;
    wire [4:0] _5125;
    wire [4:0] _7374;
    wire [4:0] _7371;
    wire _7365;
    wire [4:0] _7367;
    wire [4:0] _7368;
    wire _7363;
    wire [4:0] _7369;
    wire _7362;
    wire [4:0] _7372;
    wire _7361;
    wire [4:0] _7375;
    wire [4:0] _7376;
    wire [4:0] _7377;
    wire [4:0] _7378;
    wire [4:0] _7380;
    wire [4:0] _208;
    wire [4:0] _209;
    reg [4:0] t3_isr_count;
    wire [5:0] _4267;
    wire [5:0] _4275;
    wire _4277;
    wire _4278;
    wire [5:0] _7386;
    wire _7383;
    wire _7381;
    wire _7384;
    wire _7385;
    wire [5:0] _7387;
    wire [5:0] _210;
    reg [5:0] cfg_t3_shift;
    wire _4262;
    wire _4261;
    wire _4263;
    wire _4279;
    wire [15:0] _7399;
    wire _4237;
    wire [15:0] _7396;
    wire _7391;
    wire [15:0] _7392;
    wire [15:0] _7393;
    wire _7390;
    wire [15:0] _7394;
    wire _7389;
    wire [15:0] _7397;
    wire _7388;
    wire [15:0] _7400;
    wire [15:0] _7401;
    wire [15:0] _7402;
    wire [15:0] _7403;
    wire [15:0] _7405;
    wire [15:0] _211;
    wire [15:0] _212;
    reg [15:0] t3_isr;
    wire [15:0] _7266;
    reg [15:0] _7276;
    wire _7446;
    wire [15:0] _7447;
    wire [2:0] _4367;
    wire _4369;
    wire [2:0] _4364;
    wire _4366;
    wire _4370;
    wire [15:0] _7448;
    wire [4:0] _7441;
    wire [15:0] _7442;
    wire [1:0] _4289;
    wire _7439;
    wire [15:0] _7443;
    wire [15:0] _7435;
    wire [15:0] _7436;
    wire _7412;
    wire [15:0] _7437;
    wire _7410;
    wire [15:0] _7444;
    wire _7409;
    wire [15:0] _7449;
    wire _7408;
    wire [15:0] _7454;
    wire _7407;
    wire [15:0] _7461;
    wire [15:0] _7462;
    wire [15:0] _7463;
    wire [15:0] _7464;
    wire [15:0] _7466;
    wire [15:0] _213;
    wire [15:0] _214;
    reg [15:0] t3_y;
    wire [15:0] _7421;
    reg [15:0] _7434;
    wire _7420;
    wire [15:0] _7472;
    wire _7418;
    wire [2:0] _7413;
    wire _7415;
    wire _7416;
    wire _7419;
    wire [15:0] _7473;
    wire _7471;
    wire [15:0] _7474;
    wire _7470;
    wire [15:0] _7478;
    wire _7469;
    wire [15:0] _7483;
    wire _7468;
    wire [15:0] _7487;
    wire _7467;
    wire [15:0] _7493;
    wire [15:0] _7494;
    wire [15:0] _7495;
    wire [15:0] _7496;
    wire [15:0] _7498;
    wire [15:0] _215;
    wire [15:0] _216;
    reg [15:0] t3_x;
    wire _7502;
    wire _7503;
    wire _7504;
    wire [2:0] _7455;
    reg _7513;
    wire _7500;
    wire _7514;
    wire _7520;
    wire [7:0] _7528;
    reg [7:0] t3_pc;
    wire [7:0] _7529;
    wire [7:0] _7530;
    wire [7:0] _7531;
    wire [7:0] _7532;
    wire [7:0] _217;
    wire [7:0] _218;
    wire [7:0] _7534;
    wire _7533;
    wire [15:0] _7540;
    wire [15:0] _219;
    wire [2:0] _4205;
    wire _4207;
    wire _4221;
    wire _4234;
    wire _4242;
    wire _4248;
    wire _4259;
    wire _4281;
    wire _4282;
    wire _4203;
    wire _4201;
    wire _4204;
    wire _4283;
    wire [3:0] _7553;
    wire [3:0] _7556;
    wire [3:0] _7557;
    wire [3:0] _7559;
    wire [3:0] _220;
    wire [3:0] _221;
    reg [3:0] t3_delay_left;
    wire _4199;
    wire _4200;
    wire [7:0] _8132;
    wire [15:0] _7572;
    wire _1844;
    wire _7562;
    wire _7560;
    wire _7563;
    wire _7564;
    wire [15:0] _7565;
    wire [15:0] _222;
    reg [15:0] cfg_t3_clkdiv;
    wire _7570;
    wire [15:0] _7574;
    wire [15:0] _7568;
    wire [15:0] _7575;
    wire _7566;
    wire [15:0] _7577;
    wire [15:0] _223;
    reg [15:0] t3_div_count;
    wire _4193;
    wire _4194;
    wire [7:0] _8133;
    wire _4181;
    wire _4180;
    wire _4182;
    reg t3_loaded;
    wire _4186;
    wire _4179;
    wire _4187;
    wire _4188;
    wire [7:0] _8134;
    wire [7:0] _224;
    wire [7:0] _225;
    reg [7:0] pin_out;
    wire _1049;
    wire [7:0] _1045;
    reg [7:0] pins_sync1;
    reg [7:0] pins_sync2;
    wire [7:0] _1046;
    wire [7:0] _8139;
    wire [6:0] _8136;
    wire _8137;
    wire _8135;
    wire _8138;
    wire [7:0] _8140;
    wire [7:0] _226;
    reg [7:0] cfg_sync_bypass;
    wire [7:0] _228;
    wire [7:0] _1039;
    wire [7:0] _1047;
    wire _1048;
    wire [6:0] _8142;
    wire _8143;
    wire _8141;
    wire _8144;
    wire [15:0] _8145;
    wire [15:0] _229;
    reg [15:0] cfg_pin_modes;
    wire [1:0] _1038;
    reg _1051;
    wire _1036;
    wire _1037;
    wire _1055;
    wire [6:0] _8147;
    wire _8148;
    wire _8146;
    wire _8149;
    wire [15:0] _8150;
    wire [15:0] _230;
    reg [15:0] cfg_smp_pre;
    wire [2:0] _1030;
    wire [2:0] _1029;
    wire [2:0] _1031;
    wire _1033;
    wire [8:0] _915;
    wire [8:0] _8155;
    wire [6:0] _8152;
    wire _8153;
    wire _8151;
    wire _8154;
    wire [8:0] _8156;
    wire [8:0] _231;
    reg [8:0] cfg_smp_ctrl;
    wire _1028;
    wire _1034;
    wire _1059;
    wire [7:0] _1158;
    wire [15:0] _1961;
    reg [15:0] _1974;
    wire _8194;
    wire [15:0] _8195;
    wire [2:0] _1317;
    wire _1319;
    wire [2:0] _1314;
    wire _1316;
    wire _1320;
    wire [15:0] _8196;
    wire [4:0] _2117;
    wire [15:0] _2118;
    wire [1:0] _1239;
    wire _8190;
    wire [15:0] _8191;
    wire [15:0] _8186;
    wire [15:0] _8187;
    wire _8163;
    wire [15:0] _8188;
    wire _8161;
    wire [15:0] _8192;
    wire _8160;
    wire [15:0] _8197;
    wire _8159;
    wire [15:0] _8202;
    wire _8158;
    wire [15:0] _8209;
    wire [15:0] _8210;
    wire [15:0] _8211;
    wire [15:0] _8212;
    wire [15:0] _8214;
    wire [15:0] _232;
    wire [15:0] _233;
    reg [15:0] t0_y;
    wire [15:0] _8172;
    reg [15:0] _8185;
    wire _8171;
    wire [15:0] _8220;
    wire _8169;
    wire [2:0] _8164;
    wire _8166;
    wire _8167;
    wire _8170;
    wire [15:0] _8221;
    wire _8219;
    wire [15:0] _8222;
    wire _8218;
    wire [15:0] _8226;
    wire _8217;
    wire [15:0] _8231;
    wire _8216;
    wire [15:0] _8235;
    wire _8215;
    wire [15:0] _8241;
    wire [15:0] _8242;
    wire [15:0] _8243;
    wire [15:0] _8244;
    wire [15:0] _8246;
    wire [15:0] _234;
    wire [15:0] _235;
    reg [15:0] t0_x;
    wire _8250;
    wire _8251;
    wire _8252;
    wire [2:0] _8203;
    reg _8261;
    wire _8248;
    wire _8262;
    wire _8268;
    wire [7:0] _8276;
    reg [7:0] t0_pc;
    wire [7:0] _8277;
    wire [7:0] _8278;
    wire [7:0] _8279;
    wire [7:0] _8280;
    wire [7:0] _236;
    wire [7:0] _237;
    wire [7:0] _8282;
    wire _8281;
    wire [15:0] _8288;
    wire [15:0] _238;
    wire [2:0] _1024;
    wire _1026;
    wire _1171;
    wire _1184;
    wire _1192;
    wire _1198;
    wire _1209;
    wire _1231;
    wire _1232;
    wire _1233;
    wire [3:0] _8299;
    wire _1018;
    wire _1019;
    wire [3:0] _8302;
    wire _1013;
    wire [3:0] _8303;
    wire _1007;
    wire [3:0] _8305;
    wire [3:0] _239;
    wire [3:0] _240;
    reg [3:0] t0_delay_left;
    wire _1022;
    wire [15:0] _8324;
    wire _8310;
    wire [6:0] _8307;
    wire _8308;
    wire _8306;
    wire _8309;
    wire _8311;
    wire _241;
    reg cfg_pair;
    wire _985;
    wire _8314;
    wire _8312;
    wire _8315;
    wire _8316;
    wire [15:0] _8317;
    wire [15:0] _242;
    reg [15:0] cfg_t0_clkdiv;
    wire _8322;
    wire [15:0] _8326;
    wire [15:0] _8320;
    wire [15:0] _8327;
    wire _8318;
    wire [15:0] _8329;
    wire [15:0] _243;
    reg [15:0] t0_div_count;
    wire _1012;
    wire _1000;
    wire [7:0] _656;
    wire [7:0] _8334;
    wire [6:0] _8331;
    wire _8332;
    wire _8330;
    wire _8333;
    wire [7:0] _8335;
    wire [7:0] _244;
    reg [7:0] cfg_load;
    wire [3:0] _997;
    wire [6:0] _992;
    wire _993;
    wire _991;
    wire _994;
    wire [1:0] _995;
    wire [3:0] _996;
    wire [3:0] _998;
    wire _999;
    wire _1001;
    reg t0_loaded;
    wire _1005;
    wire _990;
    wire _1006;
    wire _1020;
    wire _1023;
    wire _8338;
    wire _8340;
    wire _8342;
    wire _8344;
    wire _245;
    wire _524;
    wire [2:0] _8346;
    wire [2:0] _8347;
    wire [2:0] _8350;
    wire [2:0] _246;
    reg [2:0] t0_rx_level;
    wire _6721;
    wire _8371;
    wire [15:0] _987;
    wire [4:0] _8369;
    wire [6:0] _980;
    wire _8367;
    wire _426;
    reg host_mosi_s1;
    reg host_mosi_s2;
    wire [22:0] _424;
    wire [22:0] _8351;
    wire [22:0] _8352;
    wire [22:0] _8353;
    wire [22:0] _247;
    reg [22:0] host_shift_in;
    wire [23:0] _431;
    wire [7:0] _432;
    wire _422;
    wire [7:0] _8354;
    wire [7:0] _8355;
    wire [7:0] _8356;
    wire [7:0] _248;
    reg [7:0] host_cmd;
    wire _978;
    wire [4:0] _972;
    wire [4:0] _8360;
    wire [4:0] _8357;
    wire _8358;
    wire [4:0] _8361;
    wire [4:0] _8362;
    wire [4:0] _8364;
    wire [4:0] _249;
    reg [4:0] host_bit_count;
    wire _973;
    wire _389;
    reg host_cs_n_s1;
    reg host_cs_n_s2;
    wire _416;
    reg host_sck_prev;
    wire _414;
    wire vdd;
    wire _251;
    wire _253;
    wire [7:0] _255;
    wire _394;
    reg host_sck_s1;
    reg host_sck_s2;
    wire _415;
    wire _417;
    wire _974;
    wire _8365;
    wire _8368;
    wire [4:0] _8370;
    wire [4:0] _256;
    reg [4:0] cfg_ctrl;
    wire _5037;
    wire _8372;
    wire _8374;
    wire _257;
    wire _5024;
    wire _5040;
    wire _5044;
    wire [2:0] _8376;
    wire [2:0] _8377;
    wire [2:0] _8380;
    wire [2:0] _258;
    reg [2:0] t1_tx_level;
    wire _8382;
    wire gnd;
    wire [7:0] _8394;
    assign _343 = pin_out[0:0];
    assign _344 = ~ _343;
    assign _341 = 2'b10;
    assign _340 = cfg_pin_modes[1:0];
    assign _342 = _340 == _341;
    assign _345 = _342 & _344;
    assign _338 = 2'b01;
    assign _337 = cfg_pin_modes[1:0];
    assign _339 = _337 == _338;
    assign _346 = _339 | _345;
    assign _333 = pin_out[1:1];
    assign _334 = ~ _333;
    assign _330 = cfg_pin_modes[3:2];
    assign _332 = _330 == _341;
    assign _335 = _332 & _334;
    assign _327 = cfg_pin_modes[3:2];
    assign _329 = _327 == _338;
    assign _336 = _329 | _335;
    assign _323 = pin_out[2:2];
    assign _324 = ~ _323;
    assign _320 = cfg_pin_modes[5:4];
    assign _322 = _320 == _341;
    assign _325 = _322 & _324;
    assign _317 = cfg_pin_modes[5:4];
    assign _319 = _317 == _338;
    assign _326 = _319 | _325;
    assign _313 = pin_out[3:3];
    assign _314 = ~ _313;
    assign _310 = cfg_pin_modes[7:6];
    assign _312 = _310 == _341;
    assign _315 = _312 & _314;
    assign _307 = cfg_pin_modes[7:6];
    assign _309 = _307 == _338;
    assign _316 = _309 | _315;
    assign _303 = pin_out[4:4];
    assign _304 = ~ _303;
    assign _300 = cfg_pin_modes[9:8];
    assign _302 = _300 == _341;
    assign _305 = _302 & _304;
    assign _297 = cfg_pin_modes[9:8];
    assign _299 = _297 == _338;
    assign _306 = _299 | _305;
    assign _293 = pin_out[5:5];
    assign _294 = ~ _293;
    assign _290 = cfg_pin_modes[11:10];
    assign _292 = _290 == _341;
    assign _295 = _292 & _294;
    assign _287 = cfg_pin_modes[11:10];
    assign _289 = _287 == _338;
    assign _296 = _289 | _295;
    assign _283 = pin_out[6:6];
    assign _284 = ~ _283;
    assign _280 = cfg_pin_modes[13:12];
    assign _282 = _280 == _341;
    assign _285 = _282 & _284;
    assign _277 = cfg_pin_modes[13:12];
    assign _279 = _277 == _338;
    assign _286 = _279 | _285;
    assign _273 = pin_out[7:7];
    assign _274 = ~ _273;
    assign _267 = cfg_pin_modes[15:14];
    assign _269 = _267 == _341;
    assign _275 = _269 & _274;
    assign _264 = cfg_pin_modes[15:14];
    assign _266 = _264 == _338;
    assign _276 = _266 | _275;
    assign _347 = { _276,
                    _286,
                    _296,
                    _306,
                    _316,
                    _326,
                    _336,
                    _346 };
    assign _386 = pin_out[0:0];
    assign _383 = cfg_pin_modes[1:0];
    assign _385 = _383 == _338;
    assign _387 = _385 & _386;
    assign _381 = pin_out[1:1];
    assign _378 = cfg_pin_modes[3:2];
    assign _380 = _378 == _338;
    assign _382 = _380 & _381;
    assign _376 = pin_out[2:2];
    assign _373 = cfg_pin_modes[5:4];
    assign _375 = _373 == _338;
    assign _377 = _375 & _376;
    assign _371 = pin_out[3:3];
    assign _368 = cfg_pin_modes[7:6];
    assign _370 = _368 == _338;
    assign _372 = _370 & _371;
    assign _366 = pin_out[4:4];
    assign _363 = cfg_pin_modes[9:8];
    assign _365 = _363 == _338;
    assign _367 = _365 & _366;
    assign _361 = pin_out[5:5];
    assign _358 = cfg_pin_modes[11:10];
    assign _360 = _358 == _338;
    assign _362 = _360 & _361;
    assign _356 = pin_out[6:6];
    assign _353 = cfg_pin_modes[13:12];
    assign _355 = _353 == _338;
    assign _357 = _355 & _356;
    assign _351 = pin_out[7:7];
    assign _348 = cfg_pin_modes[15:14];
    assign _350 = _348 == _338;
    assign _352 = _350 & _351;
    assign _388 = { _352,
                    _357,
                    _362,
                    _367,
                    _372,
                    _377,
                    _382,
                    _387 };
    assign _419 = 16'b0000000000000000;
    assign _968 = 1'b0;
    assign _967 = host_miso_shift[14:0];
    assign _969 = { _967,
                    _968 };
    assign _963 = cfg_pair ? cfg_t3_crc_init_hi : cfg_t1_crc_init_hi;
    assign _956 = cfg_pair ? cfg_t3_crc_init_lo : cfg_t1_crc_init_lo;
    assign _949 = cfg_pair ? cfg_t3_crc_poly_hi : cfg_t1_crc_poly_hi;
    assign _942 = cfg_pair ? cfg_t3_crc_poly_lo : cfg_t1_crc_poly_lo;
    assign _934 = { smp_synced,
                    smp_carrier };
    assign _927 = 14'b00000000000000;
    assign _935 = { _927,
                    _934 };
    assign _922 = 8'b00000000;
    assign _926 = { _922,
                    cfg_smp_sync };
    assign _921 = { gnd,
                    cfg_smp_time };
    assign _913 = 7'b0000000;
    assign _917 = { _913,
                    cfg_smp_ctrl };
    assign _908 = 6'b000000;
    assign _912 = { _908,
                    cfg_buf_end };
    assign _907 = { _908,
                    buf_ptr };
    assign _898 = 12'b000000000000;
    assign _902 = { _898,
                    cfg_buf_ctrl };
    assign _894 = cfg_pair ? cfg_t2_crc_init_hi : cfg_t0_crc_init_hi;
    assign _887 = cfg_pair ? cfg_t2_crc_init_lo : cfg_t0_crc_init_lo;
    assign _880 = cfg_pair ? cfg_t2_crc_poly_hi : cfg_t0_crc_poly_hi;
    assign _873 = cfg_pair ? cfg_t2_crc_poly_lo : cfg_t0_crc_poly_lo;
    assign _861 = 10'b0000000000;
    assign _865 = { _861,
                    cfg_t3_shift };
    assign _860 = { _861,
                    cfg_t1_shift };
    assign _866 = cfg_pair ? _865 : _860;
    assign _855 = cfg_pair ? cfg_t3_clkdiv : cfg_t1_clkdiv;
    assign _847 = { _861,
                    cfg_t3_sideset };
    assign _842 = { _861,
                    cfg_t1_sideset };
    assign _848 = cfg_pair ? _847 : _842;
    assign _837 = cfg_pair ? cfg_t3_timeout : cfg_t1_timeout;
    assign _825 = cfg_ctrl[4:4];
    assign _829 = { t3_pc,
                    _825,
                    t3_rx_level,
                    gnd,
                    t3_tx_level };
    assign _817 = cfg_ctrl[1:1];
    assign _821 = { t1_pc,
                    _817,
                    t1_rx_level,
                    gnd,
                    t1_tx_level };
    assign _830 = cfg_pair ? _829 : _821;
    assign _773 = 3'b000;
    assign _774 = t3_rx_level == _773;
    assign _775 = ~ _774;
    assign _812 = _775 ? _811 : _419;
    assign _731 = t1_rx_level == _773;
    assign _732 = ~ _731;
    assign _769 = _732 ? _768 : _419;
    assign _813 = cfg_pair ? _812 : _769;
    assign _725 = 15'b000000000000000;
    assign _726 = { _725,
                    cfg_pair };
    assign _723 = { _922,
                    cfg_t3_timeout_vector };
    assign _718 = { _922,
                    cfg_t1_timeout_vector };
    assign _724 = cfg_pair ? _723 : _718;
    assign _708 = 11'b00000000000;
    assign _712 = { _708,
                    cfg_t3_threshold };
    assign _707 = { _708,
                    cfg_t1_threshold };
    assign _713 = cfg_pair ? _712 : _707;
    assign _697 = 13'b0000000000000;
    assign _701 = { _697,
                    cfg_t3_in_base };
    assign _696 = { _697,
                    cfg_t1_in_base };
    assign _702 = cfg_pair ? _701 : _696;
    assign _690 = { _922,
                    cfg_t3_set_cfg };
    assign _685 = { _922,
                    cfg_t1_set_cfg };
    assign _691 = cfg_pair ? _690 : _685;
    assign _679 = { _922,
                    cfg_t3_out_cfg };
    assign _674 = { _922,
                    cfg_t1_out_cfg };
    assign _680 = cfg_pair ? _679 : _674;
    assign _668 = { _922,
                    cfg_t3_start };
    assign _663 = { _922,
                    cfg_t1_start };
    assign _669 = cfg_pair ? _668 : _663;
    assign _658 = { _922,
                    cfg_load };
    assign _652 = { _861,
                    cfg_t2_shift };
    assign _647 = { _861,
                    cfg_t0_shift };
    assign _653 = cfg_pair ? _652 : _647;
    assign _642 = { _922,
                    cfg_sync_bypass };
    assign _637 = cfg_pair ? cfg_t2_clkdiv : cfg_t0_clkdiv;
    assign _629 = { _861,
                    cfg_t2_sideset };
    assign _624 = { _861,
                    cfg_t0_sideset };
    assign _630 = cfg_pair ? _629 : _624;
    assign _619 = cfg_pair ? cfg_t2_timeout : cfg_t0_timeout;
    assign _607 = cfg_ctrl[3:3];
    assign _611 = { t2_pc,
                    _607,
                    t2_rx_level,
                    gnd,
                    t2_tx_level };
    assign _599 = cfg_ctrl[0:0];
    assign _603 = { t0_pc,
                    _599,
                    t0_rx_level,
                    gnd,
                    t0_tx_level };
    assign _612 = cfg_pair ? _611 : _603;
    assign _556 = t2_rx_level == _773;
    assign _557 = ~ _556;
    assign _594 = _557 ? _593 : _419;
    assign _513 = t0_rx_level == _773;
    assign _514 = ~ _513;
    assign _551 = _514 ? _550 : _419;
    assign _595 = cfg_pair ? _594 : _551;
    assign _507 = { _922,
                    cfg_t2_timeout_vector };
    assign _502 = { _922,
                    cfg_t0_timeout_vector };
    assign _508 = cfg_pair ? _507 : _502;
    assign _496 = { _708,
                    cfg_t2_threshold };
    assign _491 = { _708,
                    cfg_t0_threshold };
    assign _497 = cfg_pair ? _496 : _491;
    assign _485 = { _697,
                    cfg_t2_in_base };
    assign _480 = { _697,
                    cfg_t0_in_base };
    assign _486 = cfg_pair ? _485 : _480;
    assign _474 = { _922,
                    cfg_t2_set_cfg };
    assign _469 = { _922,
                    cfg_t0_set_cfg };
    assign _475 = cfg_pair ? _474 : _469;
    assign _463 = { _922,
                    cfg_t2_out_cfg };
    assign _458 = { _922,
                    cfg_t0_out_cfg };
    assign _464 = cfg_pair ? _463 : _458;
    assign _452 = { _922,
                    cfg_t2_start };
    assign _447 = { _922,
                    cfg_t0_start };
    assign _453 = cfg_pair ? _452 : _447;
    assign _439 = { _708,
                    cfg_ctrl };
    always @* begin
        case (_433)
        0:
            _964 <= _419;
        1:
            _964 <= _419;
        2:
            _964 <= _419;
        3:
            _964 <= _419;
        4:
            _964 <= _419;
        5:
            _964 <= _419;
        6:
            _964 <= _419;
        7:
            _964 <= _419;
        8:
            _964 <= _419;
        9:
            _964 <= _419;
        10:
            _964 <= _419;
        11:
            _964 <= _419;
        12:
            _964 <= _419;
        13:
            _964 <= _419;
        14:
            _964 <= _419;
        15:
            _964 <= _419;
        16:
            _964 <= _419;
        17:
            _964 <= _419;
        18:
            _964 <= _419;
        19:
            _964 <= _419;
        20:
            _964 <= _419;
        21:
            _964 <= _419;
        22:
            _964 <= _419;
        23:
            _964 <= _419;
        24:
            _964 <= _419;
        25:
            _964 <= _419;
        26:
            _964 <= _419;
        27:
            _964 <= _419;
        28:
            _964 <= _419;
        29:
            _964 <= _419;
        30:
            _964 <= _419;
        31:
            _964 <= _419;
        32:
            _964 <= _419;
        33:
            _964 <= _419;
        34:
            _964 <= _419;
        35:
            _964 <= _419;
        36:
            _964 <= _419;
        37:
            _964 <= _419;
        38:
            _964 <= _419;
        39:
            _964 <= _419;
        40:
            _964 <= _419;
        41:
            _964 <= _419;
        42:
            _964 <= _419;
        43:
            _964 <= _419;
        44:
            _964 <= _419;
        45:
            _964 <= _419;
        46:
            _964 <= _419;
        47:
            _964 <= _419;
        48:
            _964 <= _419;
        49:
            _964 <= _419;
        50:
            _964 <= _419;
        51:
            _964 <= _419;
        52:
            _964 <= _419;
        53:
            _964 <= _419;
        54:
            _964 <= _419;
        55:
            _964 <= _419;
        56:
            _964 <= _419;
        57:
            _964 <= _419;
        58:
            _964 <= _419;
        59:
            _964 <= _419;
        60:
            _964 <= _419;
        61:
            _964 <= _419;
        62:
            _964 <= _419;
        63:
            _964 <= _419;
        64:
            _964 <= _439;
        65:
            _964 <= _453;
        66:
            _964 <= _464;
        67:
            _964 <= _475;
        68:
            _964 <= _486;
        69:
            _964 <= _497;
        70:
            _964 <= _508;
        71:
            _964 <= cfg_pin_modes;
        72:
            _964 <= _419;
        73:
            _964 <= _595;
        74:
            _964 <= _612;
        75:
            _964 <= _619;
        76:
            _964 <= _630;
        77:
            _964 <= _637;
        78:
            _964 <= _642;
        79:
            _964 <= _653;
        80:
            _964 <= _658;
        81:
            _964 <= _669;
        82:
            _964 <= _680;
        83:
            _964 <= _691;
        84:
            _964 <= _702;
        85:
            _964 <= _713;
        86:
            _964 <= _724;
        87:
            _964 <= _726;
        88:
            _964 <= _419;
        89:
            _964 <= _813;
        90:
            _964 <= _830;
        91:
            _964 <= _837;
        92:
            _964 <= _848;
        93:
            _964 <= _855;
        94:
            _964 <= _419;
        95:
            _964 <= _866;
        96:
            _964 <= _419;
        97:
            _964 <= _873;
        98:
            _964 <= _880;
        99:
            _964 <= _887;
        100:
            _964 <= _894;
        101:
            _964 <= _419;
        102:
            _964 <= _419;
        103:
            _964 <= cfg_smp_pre;
        104:
            _964 <= _902;
        105:
            _964 <= _907;
        106:
            _964 <= _912;
        107:
            _964 <= _169;
        108:
            _964 <= _917;
        109:
            _964 <= _921;
        110:
            _964 <= _926;
        111:
            _964 <= _935;
        112:
            _964 <= _419;
        113:
            _964 <= _942;
        114:
            _964 <= _949;
        115:
            _964 <= _956;
        116:
            _964 <= _963;
        default:
            _964 <= _419;
        endcase
    end
    assign _965 = _422 ? _964 : host_miso_shift;
    assign _966 = _417 ? _965 : host_miso_shift;
    assign _410 = 5'b01001;
    assign _411 = host_bit_count < _410;
    assign _412 = ~ _411;
    assign _405 = ~ host_cs_n_s2;
    assign _400 = ~ host_sck_s2;
    assign _404 = _400 & host_sck_prev;
    assign _406 = _404 & _405;
    assign _413 = _406 & _412;
    assign _970 = _413 ? _969 : _966;
    assign _971 = host_cs_n_s2 ? host_miso_shift : _970;
    assign _3 = _971;
    always @(posedge _253) begin
        if (_251)
            host_miso_shift <= _419;
        else
            host_miso_shift <= _3;
    end
    assign _8393 = host_miso_shift[15:15];
    assign _8392 = cfg_ctrl[0:0];
    assign _8390 = t0_rx_level == _773;
    assign _8391 = ~ _8390;
    assign _8387 = 3'b100;
    assign _8388 = t0_tx_level == _8387;
    assign _8386 = cfg_ctrl[1:1];
    assign _8384 = t1_rx_level == _773;
    assign _8385 = ~ _8384;
    assign _8378 = 2'b00;
    assign _8379 = { _8378,
                     _6776 };
    assign _5043 = ~ _5042;
    assign _5038 = ~ _5037;
    assign _5033 = _1887 == _338;
    assign _5031 = _1896 == _338;
    assign _5034 = _5031 & _5033;
    assign _5035 = ~ _5034;
    assign _5026 = 7'b1011000;
    assign _5027 = _980 == _5026;
    assign _5025 = _974 & _978;
    assign _5028 = _5025 & _5027;
    assign _5029 = _5028 & _1876;
    assign _5036 = _5029 & _5035;
    assign _5039 = _5036 & _5038;
    assign _8373 = ~ _5042;
    assign _8349 = { _8378,
                     _6723 };
    assign _523 = ~ _522;
    assign _8343 = _1233 & _1229;
    assign _8341 = ~ _522;
    assign _8339 = ~ _1187;
    assign _8337 = _1024 == _8387;
    assign _1021 = 4'b0000;
    assign _8300 = 4'b0001;
    assign _8301 = t0_delay_left - _8300;
    assign _8295 = _8293[3:2];
    assign _8296 = { _8378,
                     _8295 };
    assign _8292 = 4'b0111;
    assign _8291 = 4'b1111;
    assign _8290 = _2086[0:0];
    assign _8293 = _8290 ? _8292 : _8291;
    assign _8289 = _2086[1:1];
    assign _8297 = _8289 ? _8296 : _8293;
    assign _8298 = _2498 & _8297;
    assign _1230 = _1229 & _522;
    assign _522 = t0_rx_level == _8387;
    assign _1195 = ~ _1187;
    assign _1194 = _1024 == _8387;
    assign _1196 = _1194 & _1195;
    assign _1197 = _1196 & _522;
    assign _1186 = _1024 == _8387;
    assign _1188 = _1186 & _1187;
    assign _1191 = _1188 & _1190;
    assign _1183 = ~ _1182;
    assign _1170 = ~ _1169;
    assign _1025 = 3'b001;
    assign _8283 = 16'b1111111111111111;
    assign _8273 = _238[5:0];
    assign _988 = _987[7:0];
    assign _981 = 7'b1000001;
    assign _982 = _980 == _981;
    assign _979 = _974 & _978;
    assign _983 = _979 & _982;
    assign _986 = _983 & _985;
    assign _989 = _986 ? _988 : cfg_t0_start;
    assign _4 = _989;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_start <= _922;
        else
            cfg_t0_start <= _4;
    end
    assign _1248 = cfg_t0_start[7:6];
    assign _1242 = _238[1:0];
    assign _1240 = 2'b11;
    assign _1241 = _1239 == _1240;
    assign _1243 = _1241 ? _1242 : t0_page;
    assign _1238 = _1024 == _1323;
    assign _1244 = _1238 ? _1243 : t0_page;
    assign _1245 = _1233 ? _1244 : t0_page;
    assign _1246 = _1019 ? t0_page : _1245;
    assign _1247 = _1013 ? t0_page : _1246;
    assign _1249 = _1007 ? _1248 : _1247;
    assign _5 = _1249;
    assign _6 = _5;
    always @(posedge _253) begin
        if (_251)
            t0_page <= _8378;
        else
            t0_page <= _6;
    end
    assign _8274 = { t0_page,
                     _8273 };
    assign _1255 = _987[7:0];
    assign _1251 = 7'b1000110;
    assign _1252 = _980 == _1251;
    assign _1250 = _974 & _978;
    assign _1253 = _1250 & _1252;
    assign _1254 = _1253 & _985;
    assign _1256 = _1254 ? _1255 : cfg_t0_timeout_vector;
    assign _7 = _1256;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_timeout_vector <= _922;
        else
            cfg_t0_timeout_vector <= _7;
    end
    assign _8272 = _1024 == _773;
    assign _8275 = _8272 ? _8274 : cfg_t0_timeout_vector;
    assign _8269 = 8'b00000001;
    assign _8270 = t0_pc + _8269;
    assign _1264 = 16'b0000000000000001;
    assign _1265 = _1179 - _1264;
    assign _1266 = _1263 ? _1265 : t0_wait_count;
    assign _1267 = _1019 ? t0_wait_count : _1266;
    assign _1268 = _1013 ? t0_wait_count : _1267;
    assign _1270 = _1007 ? _419 : _1268;
    assign _8 = _1270;
    assign _9 = _8;
    always @(posedge _253) begin
        if (_251)
            t0_wait_count <= _419;
        else
            t0_wait_count <= _9;
    end
    assign _1272 = 7'b1001011;
    assign _1273 = _980 == _1272;
    assign _1271 = _974 & _978;
    assign _1274 = _1271 & _1273;
    assign _1275 = _1274 & _985;
    assign _1276 = _1275 ? _987 : cfg_t0_timeout;
    assign _10 = _1276;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_timeout <= _419;
        else
            cfg_t0_timeout <= _10;
    end
    assign _1277 = 1'b1;
    assign _1262 = ~ _1181;
    assign _1259 = ~ _1169;
    assign _1258 = _1024 == _1025;
    assign _1260 = _1258 & _1259;
    assign _1261 = _1260 & _1172;
    assign _1263 = _1261 & _1262;
    assign _1278 = _1263 ? _1277 : t0_waiting;
    assign _1280 = _1233 ? _968 : _1278;
    assign _1281 = _1019 ? t0_waiting : _1280;
    assign _1282 = _1013 ? t0_waiting : _1281;
    assign _1284 = _1007 ? _968 : _1282;
    assign _11 = _1284;
    assign _12 = _11;
    always @(posedge _253) begin
        if (_251)
            t0_waiting <= _968;
        else
            t0_waiting <= _12;
    end
    assign _1179 = t0_waiting ? t0_wait_count : cfg_t0_timeout;
    assign _1181 = _1179 == _419;
    assign _1172 = _238[4:4];
    assign _1182 = _1172 & _1181;
    assign _1168 = _238[8:8];
    assign _1166 = _1158[7:7];
    assign _1165 = _1158[6:6];
    assign _1164 = _1158[5:5];
    assign _1163 = _1158[4:4];
    assign _1162 = _1158[3:3];
    assign _1161 = _1158[2:2];
    assign _1160 = _1158[1:1];
    assign _1159 = _1158[0:0];
    assign _1027 = _238[7:5];
    always @* begin
        case (_1027)
        0:
            _1167 <= _1159;
        1:
            _1167 <= _1160;
        2:
            _1167 <= _1161;
        3:
            _1167 <= _1162;
        4:
            _1167 <= _1163;
        5:
            _1167 <= _1164;
        6:
            _1167 <= _1165;
        default:
            _1167 <= _1166;
        endcase
    end
    assign _1169 = _1167 == _1168;
    assign _8265 = ~ _1169;
    assign _8264 = _1024 == _1025;
    assign _8266 = _8264 & _8265;
    assign _8267 = _8266 & _1182;
    assign _8260 = t0_isr_count < cfg_t0_threshold;
    assign _8259 = t0_osr_count < cfg_t0_threshold;
    assign _8257 = t0_x == t0_y;
    assign _8258 = ~ _8257;
    assign _8254 = t0_y == _419;
    assign _8255 = ~ _8254;
    assign _8256 = ~ _8255;
    assign _8239 = t0_x - _1264;
    assign _8236 = 3'b010;
    assign _8237 = _8203 == _8236;
    assign _8240 = _8237 ? _8239 : t0_x;
    assign _8233 = _8198 == _338;
    assign _8234 = _8233 ? _1414 : t0_x;
    assign _8228 = _1314 == _773;
    assign _8229 = _8228 ? _1974 : t0_x;
    assign _8230 = _1320 ? _8229 : t0_x;
    assign _8224 = _1239 == _338;
    assign _8225 = _8224 ? _2118 : t0_x;
    assign _8184 = _8172 | _8179;
    assign _8183 = _8172 & _8179;
    assign _8182 = _8172 ^ _8179;
    assign _8181 = _8172 - _8179;
    assign _8177 = _238[3:0];
    assign _8178 = { _898,
                     _8177 };
    assign _8174 = _238[3:2];
    always @* begin
        case (_8174)
        0:
            _8175 <= t0_x;
        1:
            _8175 <= t0_y;
        2:
            _8175 <= t0_isr;
        default:
            _8175 <= t0_osr;
        endcase
    end
    assign _8173 = _238[4:4];
    assign _8179 = _8173 ? _8178 : _8175;
    assign _8180 = _8172 + _8179;
    assign _8207 = t0_y - _1264;
    assign _8205 = _8203 == _8387;
    assign _8208 = _8205 ? _8207 : t0_y;
    assign _8198 = _238[8:7];
    assign _8200 = _8198 == _341;
    assign _8201 = _8200 ? _1414 : t0_y;
    assign _1966 = cfg_t0_shift[4:4];
    assign _1967 = { _1966,
                     _1966 };
    assign _1968 = { _1967,
                     _1967 };
    assign _1969 = { _1968,
                     _1968 };
    assign _1970 = { _1969,
                     _1969 };
    assign _1971 = { _1970,
                     _1970 };
    assign _1344 = 32'b00000000000000000000000000000000;
    assign _1286 = 7'b1100011;
    assign _1287 = _980 == _1286;
    assign _1285 = _974 & _978;
    assign _1288 = _1285 & _1287;
    assign _1289 = _1288 & _985;
    assign _1290 = _1289 ? _987 : cfg_t0_crc_init_lo;
    assign _13 = _1290;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_crc_init_lo <= _419;
        else
            cfg_t0_crc_init_lo <= _13;
    end
    assign _1292 = 7'b1100100;
    assign _1293 = _980 == _1292;
    assign _1291 = _974 & _978;
    assign _1294 = _1291 & _1293;
    assign _1295 = _1294 & _985;
    assign _1296 = _1295 ? _987 : cfg_t0_crc_init_hi;
    assign _14 = _1296;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_crc_init_hi <= _419;
        else
            cfg_t0_crc_init_hi <= _14;
    end
    assign _1575 = { cfg_t0_crc_init_hi,
                     cfg_t0_crc_init_lo };
    assign _1572 = t0_crc[31:16];
    assign _1573 = { _419,
                     _1572 };
    assign _1574 = _1324 ? _1573 : _1569;
    assign _1576 = _1322 ? _1575 : _1574;
    assign _1577 = _1320 ? _1576 : _1569;
    assign _1570 = _1024 == _1075;
    assign _1578 = _1570 ? _1577 : _1569;
    assign _1558 = _1538[15:15];
    assign _1557 = _1538[14:14];
    assign _1556 = _1538[13:13];
    assign _1555 = _1538[12:12];
    assign _1554 = _1538[11:11];
    assign _1553 = _1538[10:10];
    assign _1552 = _1538[9:9];
    assign _1551 = _1538[8:8];
    assign _1550 = _1538[7:7];
    assign _1549 = _1538[6:6];
    assign _1548 = _1538[5:5];
    assign _1547 = _1538[4:4];
    assign _1546 = _1538[3:3];
    assign _1545 = _1538[2:2];
    assign _1544 = _1538[1:1];
    assign _1543 = _1538[0:0];
    assign _1540 = 5'b00001;
    assign _1541 = _1223 - _1540;
    assign _1542 = _1541[3:0];
    always @* begin
        case (_1542)
        0:
            _1559 <= _1543;
        1:
            _1559 <= _1544;
        2:
            _1559 <= _1545;
        3:
            _1559 <= _1546;
        4:
            _1559 <= _1547;
        5:
            _1559 <= _1548;
        6:
            _1559 <= _1549;
        7:
            _1559 <= _1550;
        8:
            _1559 <= _1551;
        9:
            _1559 <= _1552;
        10:
            _1559 <= _1553;
        11:
            _1559 <= _1554;
        12:
            _1559 <= _1555;
        13:
            _1559 <= _1556;
        14:
            _1559 <= _1557;
        default:
            _1559 <= _1558;
        endcase
    end
    assign _1537 = _1536 & _1382;
    assign _1538 = _1336 ? _1537 : _1414;
    assign _1539 = _1538[0:0];
    assign _1353 = _1336 ? _1352 : _1351;
    assign _1560 = _1353 ? _1559 : _1539;
    assign _1350 = t0_crc[0:0];
    assign _1561 = _1350 ^ _1560;
    assign _1562 = { _1561,
                     _1561 };
    assign _1563 = { _1562,
                     _1562 };
    assign _1564 = { _1563,
                     _1563 };
    assign _1565 = { _1564,
                     _1564 };
    assign _1566 = { _1565,
                     _1565 };
    assign _1298 = 7'b1100001;
    assign _1299 = _980 == _1298;
    assign _1297 = _974 & _978;
    assign _1300 = _1297 & _1299;
    assign _1301 = _1300 & _985;
    assign _1302 = _1301 ? _987 : cfg_t0_crc_poly_lo;
    assign _15 = _1302;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_crc_poly_lo <= _419;
        else
            cfg_t0_crc_poly_lo <= _15;
    end
    assign _1304 = 7'b1100010;
    assign _1305 = _980 == _1304;
    assign _1303 = _974 & _978;
    assign _1306 = _1303 & _1305;
    assign _1307 = _1306 & _985;
    assign _1308 = _1307 ? _987 : cfg_t0_crc_poly_hi;
    assign _16 = _1308;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_crc_poly_hi <= _419;
        else
            cfg_t0_crc_poly_hi <= _16;
    end
    assign _1349 = { cfg_t0_crc_poly_hi,
                     cfg_t0_crc_poly_lo };
    assign _1567 = _1349 & _1566;
    assign _1347 = t0_crc[31:1];
    assign _1348 = { _968,
                     _1347 };
    assign _1568 = _1348 ^ _1567;
    assign _1340 = _1024 == _8236;
    assign _1337 = 3'b011;
    assign _1338 = _1024 == _1337;
    assign _1336 = cfg_t0_shift[5:5];
    assign _1341 = _1336 ? _1340 : _1338;
    assign _1323 = 3'b110;
    assign _1324 = _1317 == _1323;
    assign _1325 = _1324 ? gnd : t0_crc_run;
    assign _1322 = _1314 == _1323;
    assign _1327 = _1322 ? _1277 : _1325;
    assign _1328 = _1320 ? _1327 : t0_crc_run;
    assign _1313 = _1024 == _1075;
    assign _1329 = _1313 ? _1328 : t0_crc_run;
    assign _1330 = _1233 ? _1329 : t0_crc_run;
    assign _1331 = _1019 ? t0_crc_run : _1330;
    assign _1332 = _1013 ? t0_crc_run : _1331;
    assign _1334 = _1007 ? _1277 : _1332;
    assign _17 = _1334;
    assign _18 = _17;
    always @(posedge _253) begin
        if (_251)
            t0_crc_run <= _968;
        else
            t0_crc_run <= _18;
    end
    assign _1335 = _1233 & t0_crc_run;
    assign _1342 = _1335 & _1341;
    assign _1569 = _1342 ? _1568 : t0_crc;
    assign _1579 = _1233 ? _1578 : _1569;
    assign _1580 = _1019 ? t0_crc : _1579;
    assign _1581 = _1013 ? t0_crc : _1580;
    assign _1582 = _1007 ? _1575 : _1581;
    assign _19 = _1582;
    assign _20 = _19;
    always @(posedge _253) begin
        if (_251)
            t0_crc <= _1344;
        else
            t0_crc <= _20;
    end
    assign _1972 = t0_crc ^ _1971;
    assign _1973 = _1972[15:0];
    assign _1154 = _1153 & _1152;
    assign _1153 = pin_out[0:0];
    assign _1152 = _1047[0:0];
    assign _1151 = cfg_pin_modes[1:0];
    always @* begin
        case (_1151)
        0:
            _1155 <= _1152;
        1:
            _1155 <= _1153;
        2:
            _1155 <= _1154;
        default:
            _1155 <= _1152;
        endcase
    end
    assign _1148 = 3'b111;
    assign _1149 = _1144 == _1148;
    assign _1150 = _1028 & _1149;
    assign _1156 = _1150 ? smp_strobe : _1155;
    assign _1144 = _1029 + _1030;
    assign _1146 = _1144 == _773;
    assign _1147 = _1028 & _1146;
    assign _1157 = _1147 ? smp_data : _1156;
    assign _1140 = _1139 & _1138;
    assign _1139 = pin_out[1:1];
    assign _1138 = _1047[1:1];
    assign _1137 = cfg_pin_modes[3:2];
    always @* begin
        case (_1137)
        0:
            _1141 <= _1138;
        1:
            _1141 <= _1139;
        2:
            _1141 <= _1140;
        default:
            _1141 <= _1138;
        endcase
    end
    assign _1135 = _1130 == _773;
    assign _1136 = _1028 & _1135;
    assign _1142 = _1136 ? smp_strobe : _1141;
    assign _1130 = _1029 + _1030;
    assign _1132 = _1130 == _1025;
    assign _1133 = _1028 & _1132;
    assign _1143 = _1133 ? smp_data : _1142;
    assign _1126 = _1125 & _1124;
    assign _1125 = pin_out[2:2];
    assign _1124 = _1047[2:2];
    assign _1123 = cfg_pin_modes[5:4];
    always @* begin
        case (_1123)
        0:
            _1127 <= _1124;
        1:
            _1127 <= _1125;
        2:
            _1127 <= _1126;
        default:
            _1127 <= _1124;
        endcase
    end
    assign _1121 = _1116 == _1025;
    assign _1122 = _1028 & _1121;
    assign _1128 = _1122 ? smp_strobe : _1127;
    assign _1116 = _1029 + _1030;
    assign _1118 = _1116 == _8236;
    assign _1119 = _1028 & _1118;
    assign _1129 = _1119 ? smp_data : _1128;
    assign _1112 = _1111 & _1110;
    assign _1111 = pin_out[3:3];
    assign _1110 = _1047[3:3];
    assign _1109 = cfg_pin_modes[7:6];
    always @* begin
        case (_1109)
        0:
            _1113 <= _1110;
        1:
            _1113 <= _1111;
        2:
            _1113 <= _1112;
        default:
            _1113 <= _1110;
        endcase
    end
    assign _1107 = _1102 == _8236;
    assign _1108 = _1028 & _1107;
    assign _1114 = _1108 ? smp_strobe : _1113;
    assign _1102 = _1029 + _1030;
    assign _1104 = _1102 == _1337;
    assign _1105 = _1028 & _1104;
    assign _1115 = _1105 ? smp_data : _1114;
    assign _1098 = _1097 & _1096;
    assign _1097 = pin_out[4:4];
    assign _1096 = _1047[4:4];
    assign _1095 = cfg_pin_modes[9:8];
    always @* begin
        case (_1095)
        0:
            _1099 <= _1096;
        1:
            _1099 <= _1097;
        2:
            _1099 <= _1098;
        default:
            _1099 <= _1096;
        endcase
    end
    assign _1093 = _1088 == _1337;
    assign _1094 = _1028 & _1093;
    assign _1100 = _1094 ? smp_strobe : _1099;
    assign _1088 = _1029 + _1030;
    assign _1090 = _1088 == _8387;
    assign _1091 = _1028 & _1090;
    assign _1101 = _1091 ? smp_data : _1100;
    assign _1084 = _1083 & _1082;
    assign _1083 = pin_out[5:5];
    assign _1082 = _1047[5:5];
    assign _1081 = cfg_pin_modes[11:10];
    always @* begin
        case (_1081)
        0:
            _1085 <= _1082;
        1:
            _1085 <= _1083;
        2:
            _1085 <= _1084;
        default:
            _1085 <= _1082;
        endcase
    end
    assign _1079 = _1074 == _8387;
    assign _1080 = _1028 & _1079;
    assign _1086 = _1080 ? smp_strobe : _1085;
    assign _1075 = 3'b101;
    assign _1074 = _1029 + _1030;
    assign _1076 = _1074 == _1075;
    assign _1077 = _1028 & _1076;
    assign _1087 = _1077 ? smp_data : _1086;
    assign _1070 = _1069 & _1068;
    assign _1069 = pin_out[6:6];
    assign _1068 = _1047[6:6];
    assign _1067 = cfg_pin_modes[13:12];
    always @* begin
        case (_1067)
        0:
            _1071 <= _1068;
        1:
            _1071 <= _1069;
        2:
            _1071 <= _1070;
        default:
            _1071 <= _1068;
        endcase
    end
    assign _1065 = _1060 == _1075;
    assign _1066 = _1028 & _1065;
    assign _1072 = _1066 ? smp_strobe : _1071;
    assign _1060 = _1029 + _1030;
    assign _1062 = _1060 == _1323;
    assign _1063 = _1028 & _1062;
    assign _1073 = _1063 ? smp_data : _1072;
    assign _1747 = _1746 ? _1740 : smp_data;
    assign _1740 = _1739 ? _1686 : smp_data;
    assign _1741 = _1736 ? _1705 : _1740;
    assign _1748 = _1587 ? _1747 : _1741;
    assign _1749 = _1028 ? _1748 : _968;
    assign _21 = _1749;
    always @(posedge _253) begin
        if (_251)
            smp_data <= _968;
        else
            smp_data <= _21;
    end
    assign _1836 = _1746 ? _1739 : smp_strobe;
    assign _1734 = ~ _1733;
    assign _1735 = _1732 | _1734;
    assign _1736 = _1713 & _1735;
    assign _1733 = cfg_smp_ctrl[5:5];
    assign _1737 = ~ _1733;
    assign _1773 = _1746 ? _1732 : smp_synced;
    assign _1769 = _1762 == cfg_smp_sync;
    assign _1770 = _1713 & _1769;
    assign _1754 = _987[7:0];
    assign _1751 = 7'b1101110;
    assign _1752 = _980 == _1751;
    assign _1750 = _974 & _978;
    assign _1753 = _1750 & _1752;
    assign _1755 = _1753 ? _1754 : cfg_smp_sync;
    assign _22 = _1755;
    always @(posedge _253) begin
        if (_251)
            cfg_smp_sync <= _922;
        else
            cfg_smp_sync <= _22;
    end
    assign _1765 = _1746 ? _1760 : smp_history;
    assign _1761 = _1760[7:1];
    assign _1762 = { _1705,
                     _1761 };
    assign _1759 = _1723 ? _1728 : smp_history;
    assign _1760 = _1649 ? _1759 : _922;
    assign _1710 = ~ _1709;
    assign _1703 = _1701 == _1702;
    assign _1676 = _1674 == _773;
    assign _1677 = ~ _1676;
    assign _1678 = _1673 & _1677;
    assign _1704 = _1678 & _1703;
    assign _1711 = _1704 & _1710;
    assign _1712 = ~ _1711;
    assign _1713 = _1673 & _1712;
    assign _1763 = _1713 ? _1762 : _1760;
    assign _1764 = _1664 ? _1763 : _922;
    assign _1766 = _1587 ? _1765 : _1764;
    assign _1767 = _1028 ? _1766 : _922;
    assign _23 = _1767;
    always @(posedge _253) begin
        if (_251)
            smp_history <= _922;
        else
            smp_history <= _23;
    end
    assign _1727 = smp_history[7:1];
    assign _1728 = { _1686,
                     _1727 };
    assign _1729 = _1728 == cfg_smp_sync;
    assign _1730 = _1723 & _1729;
    assign _1731 = smp_synced | _1730;
    assign _1732 = _1649 & _1731;
    assign _1771 = _1732 | _1770;
    assign _1772 = _1664 & _1771;
    assign _1774 = _1587 ? _1773 : _1772;
    assign _1775 = _1028 ? _1774 : _968;
    assign _24 = _1775;
    always @(posedge _253) begin
        if (_251)
            smp_synced <= _968;
        else
            smp_synced <= _24;
    end
    assign _1738 = smp_synced | _1737;
    assign _1720 = ~ _1691;
    assign _1793 = _1746 ? _1701 : smp_run;
    assign _1788 = _1701 + _8300;
    assign _1702 = { gnd,
                     _1674 };
    assign _1785 = _1702 < _1701;
    assign _1786 = ~ _1785;
    assign _1789 = _1786 ? _1788 : _1701;
    assign _1708 = _1705 ^ _1707;
    assign _1709 = ~ _1708;
    assign _1790 = _1709 ? _1789 : _8300;
    assign _1697 = smp_run + _8300;
    assign _1693 = { gnd,
                     _1674 };
    assign _1694 = _1693 < smp_run;
    assign _1695 = ~ _1694;
    assign _1698 = _1695 ? _1697 : smp_run;
    assign _1779 = _1746 ? _1707 : smp_slevel;
    assign _1705 = smp_mid ^ _1685;
    assign _1706 = _1681 ? _1686 : smp_slevel;
    assign _1707 = _1649 & _1706;
    assign _1777 = _1673 ? _1705 : _1707;
    assign _1778 = _1664 & _1777;
    assign _1780 = _1587 ? _1779 : _1778;
    assign _1781 = _1028 ? _1780 : _968;
    assign _25 = _1781;
    always @(posedge _253) begin
        if (_251)
            smp_slevel <= _968;
        else
            smp_slevel <= _25;
    end
    assign _1685 = cfg_smp_ctrl[4:4];
    assign _1686 = _1611 ^ _1685;
    assign _1690 = _1686 ^ smp_slevel;
    assign _1691 = ~ _1690;
    assign _1699 = _1691 ? _1698 : _8300;
    assign _1700 = _1681 ? _1699 : smp_run;
    assign _1701 = _1649 ? _1700 : _1021;
    assign _1672 = _1670 == _1671;
    assign _1673 = _1664 & _1672;
    assign _1791 = _1673 ? _1790 : _1701;
    assign _1792 = _1664 ? _1791 : _1021;
    assign _1794 = _1587 ? _1793 : _1792;
    assign _1795 = _1028 ? _1794 : _1021;
    assign _26 = _1795;
    always @(posedge _253) begin
        if (_251)
            smp_run <= _1021;
        else
            smp_run <= _26;
    end
    assign _1718 = smp_run == _1693;
    assign _1674 = cfg_smp_pre[15:13];
    assign _1715 = _1674 == _773;
    assign _1716 = ~ _1715;
    assign _1717 = _1681 & _1716;
    assign _1719 = _1717 & _1718;
    assign _1721 = _1719 & _1720;
    assign _1722 = ~ _1721;
    assign _1671 = cfg_smp_time[9:5];
    assign _1680 = _1642 == _1671;
    assign _1648 = _1626 ? _1636 : smp_carrier;
    assign _1618 = 5'b00000;
    assign _1818 = _1746 ? _1642 : smp_phase;
    assign _1667 = _1642 + _1540;
    assign _1668 = _1647 ? _1642 : _1667;
    assign _1620 = cfg_smp_time[4:0];
    assign _1639 = smp_phase + _1540;
    assign _1640 = _1626 ? smp_phase : _1639;
    assign _1634 = smp_missed < _1628;
    assign _1635 = _1630 | _1634;
    assign _1808 = _1746 ? _1649 : smp_carrier;
    assign _1656 = smp_missed + _1025;
    assign _1804 = _1746 ? _1659 : smp_missed;
    assign _1800 = _1659 + _1025;
    assign _1797 = ~ _1652;
    assign _1798 = _1662 & _1797;
    assign _1801 = _1798 ? _1800 : _1659;
    assign _1803 = _1645 ? _773 : _1801;
    assign _1805 = _1587 ? _1804 : _1803;
    assign _1806 = _1028 ? _1805 : _773;
    assign _27 = _1806;
    always @(posedge _253) begin
        if (_251)
            smp_missed <= _773;
        else
            smp_missed <= _27;
    end
    assign _1630 = _1628 == _1148;
    assign _1653 = ~ _1630;
    assign _1654 = _1636 & _1653;
    assign _1657 = _1654 ? _1656 : smp_missed;
    assign _1659 = _1623 ? _773 : _1657;
    assign _1660 = _1659 < _1628;
    assign _1628 = cfg_smp_ctrl[8:6];
    assign _1652 = _1628 == _1148;
    assign _1661 = _1652 | _1660;
    assign _1650 = _1647 & _1649;
    assign _1662 = _1650 & _1661;
    assign _1646 = _1642 < _1624;
    assign _1647 = ~ _1646;
    assign _1663 = _1647 ? _1662 : _1649;
    assign _1664 = _1645 | _1663;
    assign _1809 = _1587 ? _1808 : _1664;
    assign _1810 = _1028 ? _1809 : _968;
    assign _28 = _1810;
    always @(posedge _253) begin
        if (_251)
            smp_carrier <= _968;
        else
            smp_carrier <= _28;
    end
    assign _1815 = _987[14:0];
    assign _1812 = 7'b1101101;
    assign _1813 = _980 == _1812;
    assign _1811 = _974 & _978;
    assign _1814 = _1811 & _1813;
    assign _1816 = _1814 ? _1815 : cfg_smp_time;
    assign _29 = _1816;
    always @(posedge _253) begin
        if (_251)
            cfg_smp_time <= _725;
        else
            cfg_smp_time <= _29;
    end
    assign _1624 = cfg_smp_time[14:10];
    assign _1625 = smp_phase < _1624;
    assign _1626 = ~ _1625;
    assign _1627 = _1626 & smp_carrier;
    assign _1636 = _1627 & _1635;
    assign _1637 = _1623 | _1636;
    assign _1642 = _1637 ? _1618 : _1640;
    assign _1643 = _1642 < _1620;
    assign _1644 = ~ _1643;
    assign _1612 = smp_mid ^ _1611;
    assign _1645 = _1612 & _1644;
    assign _1665 = _1645 | _1662;
    assign _1670 = _1665 ? _1618 : _1668;
    assign _1819 = _1587 ? _1818 : _1670;
    assign _1820 = _1028 ? _1819 : _1618;
    assign _30 = _1820;
    always @(posedge _253) begin
        if (_251)
            smp_phase <= _1618;
        else
            smp_phase <= _30;
    end
    assign _1621 = smp_phase < _1620;
    assign _1622 = ~ _1621;
    assign _1823 = 10'b0000000001;
    assign _1824 = smp_pre + _1823;
    assign _1825 = _1824 < _1584;
    assign _1826 = ~ _1825;
    assign _1828 = _1826 ? _861 : _1824;
    assign _1829 = _1587 ? _1828 : _861;
    assign _1830 = _1028 ? _1829 : _861;
    assign _31 = _1830;
    always @(posedge _253) begin
        if (_251)
            smp_pre <= _861;
        else
            smp_pre <= _31;
    end
    assign _1746 = smp_pre == _861;
    assign _1832 = _1746 ? _1611 : smp_last;
    assign _1595 = _228[7:7];
    assign _1594 = _228[6:6];
    assign _1593 = _228[5:5];
    assign _1592 = _228[4:4];
    assign _1591 = _228[3:3];
    assign _1590 = _228[2:2];
    assign _1589 = _228[1:1];
    assign _1588 = _228[0:0];
    always @* begin
        case (_1029)
        0:
            _1596 <= _1588;
        1:
            _1596 <= _1589;
        2:
            _1596 <= _1590;
        3:
            _1596 <= _1591;
        4:
            _1596 <= _1592;
        5:
            _1596 <= _1593;
        6:
            _1596 <= _1594;
        default:
            _1596 <= _1595;
        endcase
    end
    always @(negedge _253) begin
        if (_251)
            smp_fall <= _968;
        else
            smp_fall <= _1596;
    end
    always @(posedge _253) begin
        if (_251)
            smp_mid <= _968;
        else
            smp_mid <= smp_fall;
    end
    assign _1833 = _1587 ? _1832 : smp_mid;
    assign _1834 = _1028 ? _1833 : _968;
    assign _32 = _1834;
    always @(posedge _253) begin
        if (_251)
            smp_last <= _968;
        else
            smp_last <= _32;
    end
    assign _1610 = pins_sync2[7:7];
    assign _1609 = pins_sync2[6:6];
    assign _1608 = pins_sync2[5:5];
    assign _1607 = pins_sync2[4:4];
    assign _1606 = pins_sync2[3:3];
    assign _1605 = pins_sync2[2:2];
    assign _1604 = pins_sync2[1:1];
    assign _1603 = pins_sync2[0:0];
    always @* begin
        case (_1029)
        0:
            _1611 <= _1603;
        1:
            _1611 <= _1604;
        2:
            _1611 <= _1605;
        3:
            _1611 <= _1606;
        4:
            _1611 <= _1607;
        5:
            _1611 <= _1608;
        6:
            _1611 <= _1609;
        default:
            _1611 <= _1610;
        endcase
    end
    assign _1616 = _1611 ^ smp_last;
    assign _1623 = _1616 & _1622;
    assign _1649 = _1623 | _1648;
    assign _1681 = _1649 & _1680;
    assign _1723 = _1681 & _1722;
    assign _1739 = _1723 & _1738;
    assign _1835 = _1739 | _1736;
    assign _1584 = cfg_smp_pre[9:0];
    assign _1586 = _1584 == _861;
    assign _1587 = ~ _1586;
    assign _1837 = _1587 ? _1836 : _1835;
    assign _1838 = _1028 & _1837;
    assign _33 = _1838;
    always @(posedge _253) begin
        if (_251)
            smp_strobe <= _968;
        else
            smp_strobe <= _33;
    end
    assign _1050 = _1049 & _1048;
    assign _271 = 8'b11111111;
    assign _8128 = _8001[7:7];
    assign _8127 = _8001[6:6];
    assign _8126 = _8001[5:5];
    assign _8125 = _8001[4:4];
    assign _8124 = _8001[3:3];
    assign _8123 = _8001[2:2];
    assign _8122 = _8001[1:1];
    assign _8121 = _8001[0:0];
    always @* begin
        case (_8115)
        0:
            _8129 <= _8121;
        1:
            _8129 <= _8122;
        2:
            _8129 <= _8123;
        3:
            _8129 <= _8124;
        4:
            _8129 <= _8125;
        5:
            _8129 <= _8126;
        6:
            _8129 <= _8127;
        default:
            _8129 <= _8128;
        endcase
    end
    assign _8120 = _7982[0:0];
    assign _8118 = { _8378,
                     _7542 };
    assign _8115 = _773 - _7579;
    assign _8116 = { gnd,
                     _8115 };
    assign _8119 = _8116 < _8118;
    assign _8130 = _8119 ? _8129 : _8120;
    assign _8111 = _8001[7:7];
    assign _8110 = _8001[6:6];
    assign _8109 = _8001[5:5];
    assign _8108 = _8001[4:4];
    assign _8107 = _8001[3:3];
    assign _8106 = _8001[2:2];
    assign _8105 = _8001[1:1];
    assign _8104 = _8001[0:0];
    always @* begin
        case (_8098)
        0:
            _8112 <= _8104;
        1:
            _8112 <= _8105;
        2:
            _8112 <= _8106;
        3:
            _8112 <= _8107;
        4:
            _8112 <= _8108;
        5:
            _8112 <= _8109;
        6:
            _8112 <= _8110;
        default:
            _8112 <= _8111;
        endcase
    end
    assign _8103 = _7982[1:1];
    assign _8101 = { _8378,
                     _7542 };
    assign _8098 = _1025 - _7579;
    assign _8099 = { gnd,
                     _8098 };
    assign _8102 = _8099 < _8101;
    assign _8113 = _8102 ? _8112 : _8103;
    assign _8094 = _8001[7:7];
    assign _8093 = _8001[6:6];
    assign _8092 = _8001[5:5];
    assign _8091 = _8001[4:4];
    assign _8090 = _8001[3:3];
    assign _8089 = _8001[2:2];
    assign _8088 = _8001[1:1];
    assign _8087 = _8001[0:0];
    always @* begin
        case (_8081)
        0:
            _8095 <= _8087;
        1:
            _8095 <= _8088;
        2:
            _8095 <= _8089;
        3:
            _8095 <= _8090;
        4:
            _8095 <= _8091;
        5:
            _8095 <= _8092;
        6:
            _8095 <= _8093;
        default:
            _8095 <= _8094;
        endcase
    end
    assign _8086 = _7982[2:2];
    assign _8084 = { _8378,
                     _7542 };
    assign _8081 = _8236 - _7579;
    assign _8082 = { gnd,
                     _8081 };
    assign _8085 = _8082 < _8084;
    assign _8096 = _8085 ? _8095 : _8086;
    assign _8077 = _8001[7:7];
    assign _8076 = _8001[6:6];
    assign _8075 = _8001[5:5];
    assign _8074 = _8001[4:4];
    assign _8073 = _8001[3:3];
    assign _8072 = _8001[2:2];
    assign _8071 = _8001[1:1];
    assign _8070 = _8001[0:0];
    always @* begin
        case (_8064)
        0:
            _8078 <= _8070;
        1:
            _8078 <= _8071;
        2:
            _8078 <= _8072;
        3:
            _8078 <= _8073;
        4:
            _8078 <= _8074;
        5:
            _8078 <= _8075;
        6:
            _8078 <= _8076;
        default:
            _8078 <= _8077;
        endcase
    end
    assign _8069 = _7982[3:3];
    assign _8067 = { _8378,
                     _7542 };
    assign _8064 = _1337 - _7579;
    assign _8065 = { gnd,
                     _8064 };
    assign _8068 = _8065 < _8067;
    assign _8079 = _8068 ? _8078 : _8069;
    assign _8060 = _8001[7:7];
    assign _8059 = _8001[6:6];
    assign _8058 = _8001[5:5];
    assign _8057 = _8001[4:4];
    assign _8056 = _8001[3:3];
    assign _8055 = _8001[2:2];
    assign _8054 = _8001[1:1];
    assign _8053 = _8001[0:0];
    always @* begin
        case (_8047)
        0:
            _8061 <= _8053;
        1:
            _8061 <= _8054;
        2:
            _8061 <= _8055;
        3:
            _8061 <= _8056;
        4:
            _8061 <= _8057;
        5:
            _8061 <= _8058;
        6:
            _8061 <= _8059;
        default:
            _8061 <= _8060;
        endcase
    end
    assign _8052 = _7982[4:4];
    assign _8050 = { _8378,
                     _7542 };
    assign _8047 = _8387 - _7579;
    assign _8048 = { gnd,
                     _8047 };
    assign _8051 = _8048 < _8050;
    assign _8062 = _8051 ? _8061 : _8052;
    assign _8043 = _8001[7:7];
    assign _8042 = _8001[6:6];
    assign _8041 = _8001[5:5];
    assign _8040 = _8001[4:4];
    assign _8039 = _8001[3:3];
    assign _8038 = _8001[2:2];
    assign _8037 = _8001[1:1];
    assign _8036 = _8001[0:0];
    always @* begin
        case (_8030)
        0:
            _8044 <= _8036;
        1:
            _8044 <= _8037;
        2:
            _8044 <= _8038;
        3:
            _8044 <= _8039;
        4:
            _8044 <= _8040;
        5:
            _8044 <= _8041;
        6:
            _8044 <= _8042;
        default:
            _8044 <= _8043;
        endcase
    end
    assign _8035 = _7982[5:5];
    assign _8033 = { _8378,
                     _7542 };
    assign _8030 = _1075 - _7579;
    assign _8031 = { gnd,
                     _8030 };
    assign _8034 = _8031 < _8033;
    assign _8045 = _8034 ? _8044 : _8035;
    assign _8026 = _8001[7:7];
    assign _8025 = _8001[6:6];
    assign _8024 = _8001[5:5];
    assign _8023 = _8001[4:4];
    assign _8022 = _8001[3:3];
    assign _8021 = _8001[2:2];
    assign _8020 = _8001[1:1];
    assign _8019 = _8001[0:0];
    always @* begin
        case (_8013)
        0:
            _8027 <= _8019;
        1:
            _8027 <= _8020;
        2:
            _8027 <= _8021;
        3:
            _8027 <= _8022;
        4:
            _8027 <= _8023;
        5:
            _8027 <= _8024;
        6:
            _8027 <= _8025;
        default:
            _8027 <= _8026;
        endcase
    end
    assign _8018 = _7982[6:6];
    assign _8016 = { _8378,
                     _7542 };
    assign _8013 = _1323 - _7579;
    assign _8014 = { gnd,
                     _8013 };
    assign _8017 = _8014 < _8016;
    assign _8028 = _8017 ? _8027 : _8018;
    assign _8009 = _8001[7:7];
    assign _8008 = _8001[6:6];
    assign _8007 = _8001[5:5];
    assign _8006 = _8001[4:4];
    assign _8005 = _8001[3:3];
    assign _8004 = _8001[2:2];
    assign _8003 = _8001[1:1];
    assign _7996 = _7994[3:2];
    assign _7997 = { _8378,
                     _7996 };
    assign _7992 = _7541[3:1];
    assign _7993 = { _968,
                     _7992 };
    assign _7990 = _7987[0:0];
    assign _7994 = _7990 ? _7993 : _7541;
    assign _7989 = _7987[1:1];
    assign _7998 = _7989 ? _7997 : _7994;
    assign _7986 = { gnd,
                     _7542 };
    assign _7987 = _8387 - _7986;
    assign _7988 = _7987[2:2];
    assign _8000 = _7988 ? _1021 : _7998;
    assign _8001 = { _1021,
                     _8000 };
    assign _8002 = _8001[0:0];
    always @* begin
        case (_7580)
        0:
            _8010 <= _8002;
        1:
            _8010 <= _8003;
        2:
            _8010 <= _8004;
        3:
            _8010 <= _8005;
        4:
            _8010 <= _8006;
        5:
            _8010 <= _8007;
        6:
            _8010 <= _8008;
        default:
            _8010 <= _8009;
        endcase
    end
    assign _7978 = _4464[7:7];
    assign _7977 = _4464[6:6];
    assign _7976 = _4464[5:5];
    assign _7975 = _4464[4:4];
    assign _7974 = _4464[3:3];
    assign _7973 = _4464[2:2];
    assign _7972 = _4464[1:1];
    assign _7971 = _4464[0:0];
    always @* begin
        case (_7967)
        0:
            _7979 <= _7971;
        1:
            _7979 <= _7972;
        2:
            _7979 <= _7973;
        3:
            _7979 <= _7974;
        4:
            _7979 <= _7975;
        5:
            _7979 <= _7976;
        6:
            _7979 <= _7977;
        default:
            _7979 <= _7978;
        endcase
    end
    assign _7970 = _49[0:0];
    assign _7967 = _773 - _7730;
    assign _7968 = { _8378,
                     _7967 };
    assign _7969 = _7968 < _4273;
    assign _7980 = _7969 ? _7979 : _7970;
    assign _7962 = _4464[7:7];
    assign _7961 = _4464[6:6];
    assign _7960 = _4464[5:5];
    assign _7959 = _4464[4:4];
    assign _7958 = _4464[3:3];
    assign _7957 = _4464[2:2];
    assign _7956 = _4464[1:1];
    assign _7955 = _4464[0:0];
    always @* begin
        case (_7951)
        0:
            _7963 <= _7955;
        1:
            _7963 <= _7956;
        2:
            _7963 <= _7957;
        3:
            _7963 <= _7958;
        4:
            _7963 <= _7959;
        5:
            _7963 <= _7960;
        6:
            _7963 <= _7961;
        default:
            _7963 <= _7962;
        endcase
    end
    assign _7954 = _49[1:1];
    assign _7951 = _1025 - _7730;
    assign _7952 = { _8378,
                     _7951 };
    assign _7953 = _7952 < _4273;
    assign _7964 = _7953 ? _7963 : _7954;
    assign _7946 = _4464[7:7];
    assign _7945 = _4464[6:6];
    assign _7944 = _4464[5:5];
    assign _7943 = _4464[4:4];
    assign _7942 = _4464[3:3];
    assign _7941 = _4464[2:2];
    assign _7940 = _4464[1:1];
    assign _7939 = _4464[0:0];
    always @* begin
        case (_7935)
        0:
            _7947 <= _7939;
        1:
            _7947 <= _7940;
        2:
            _7947 <= _7941;
        3:
            _7947 <= _7942;
        4:
            _7947 <= _7943;
        5:
            _7947 <= _7944;
        6:
            _7947 <= _7945;
        default:
            _7947 <= _7946;
        endcase
    end
    assign _7938 = _49[2:2];
    assign _7935 = _8236 - _7730;
    assign _7936 = { _8378,
                     _7935 };
    assign _7937 = _7936 < _4273;
    assign _7948 = _7937 ? _7947 : _7938;
    assign _7930 = _4464[7:7];
    assign _7929 = _4464[6:6];
    assign _7928 = _4464[5:5];
    assign _7927 = _4464[4:4];
    assign _7926 = _4464[3:3];
    assign _7925 = _4464[2:2];
    assign _7924 = _4464[1:1];
    assign _7923 = _4464[0:0];
    always @* begin
        case (_7919)
        0:
            _7931 <= _7923;
        1:
            _7931 <= _7924;
        2:
            _7931 <= _7925;
        3:
            _7931 <= _7926;
        4:
            _7931 <= _7927;
        5:
            _7931 <= _7928;
        6:
            _7931 <= _7929;
        default:
            _7931 <= _7930;
        endcase
    end
    assign _7922 = _49[3:3];
    assign _7919 = _1337 - _7730;
    assign _7920 = { _8378,
                     _7919 };
    assign _7921 = _7920 < _4273;
    assign _7932 = _7921 ? _7931 : _7922;
    assign _7914 = _4464[7:7];
    assign _7913 = _4464[6:6];
    assign _7912 = _4464[5:5];
    assign _7911 = _4464[4:4];
    assign _7910 = _4464[3:3];
    assign _7909 = _4464[2:2];
    assign _7908 = _4464[1:1];
    assign _7907 = _4464[0:0];
    always @* begin
        case (_7903)
        0:
            _7915 <= _7907;
        1:
            _7915 <= _7908;
        2:
            _7915 <= _7909;
        3:
            _7915 <= _7910;
        4:
            _7915 <= _7911;
        5:
            _7915 <= _7912;
        6:
            _7915 <= _7913;
        default:
            _7915 <= _7914;
        endcase
    end
    assign _7906 = _49[4:4];
    assign _7903 = _8387 - _7730;
    assign _7904 = { _8378,
                     _7903 };
    assign _7905 = _7904 < _4273;
    assign _7916 = _7905 ? _7915 : _7906;
    assign _7898 = _4464[7:7];
    assign _7897 = _4464[6:6];
    assign _7896 = _4464[5:5];
    assign _7895 = _4464[4:4];
    assign _7894 = _4464[3:3];
    assign _7893 = _4464[2:2];
    assign _7892 = _4464[1:1];
    assign _7891 = _4464[0:0];
    always @* begin
        case (_7887)
        0:
            _7899 <= _7891;
        1:
            _7899 <= _7892;
        2:
            _7899 <= _7893;
        3:
            _7899 <= _7894;
        4:
            _7899 <= _7895;
        5:
            _7899 <= _7896;
        6:
            _7899 <= _7897;
        default:
            _7899 <= _7898;
        endcase
    end
    assign _7890 = _49[5:5];
    assign _7887 = _1075 - _7730;
    assign _7888 = { _8378,
                     _7887 };
    assign _7889 = _7888 < _4273;
    assign _7900 = _7889 ? _7899 : _7890;
    assign _7882 = _4464[7:7];
    assign _7881 = _4464[6:6];
    assign _7880 = _4464[5:5];
    assign _7879 = _4464[4:4];
    assign _7878 = _4464[3:3];
    assign _7877 = _4464[2:2];
    assign _7876 = _4464[1:1];
    assign _7875 = _4464[0:0];
    always @* begin
        case (_7871)
        0:
            _7883 <= _7875;
        1:
            _7883 <= _7876;
        2:
            _7883 <= _7877;
        3:
            _7883 <= _7878;
        4:
            _7883 <= _7879;
        5:
            _7883 <= _7880;
        6:
            _7883 <= _7881;
        default:
            _7883 <= _7882;
        endcase
    end
    assign _7874 = _49[6:6];
    assign _7871 = _1323 - _7730;
    assign _7872 = { _8378,
                     _7871 };
    assign _7873 = _7872 < _4273;
    assign _7884 = _7873 ? _7883 : _7874;
    assign _7866 = _4464[7:7];
    assign _7865 = _4464[6:6];
    assign _7864 = _4464[5:5];
    assign _7863 = _4464[4:4];
    assign _7862 = _4464[3:3];
    assign _7861 = _4464[2:2];
    assign _7860 = _4464[1:1];
    assign _7859 = _4464[0:0];
    always @* begin
        case (_7855)
        0:
            _7867 <= _7859;
        1:
            _7867 <= _7860;
        2:
            _7867 <= _7861;
        3:
            _7867 <= _7862;
        4:
            _7867 <= _7863;
        5:
            _7867 <= _7864;
        6:
            _7867 <= _7865;
        default:
            _7867 <= _7866;
        endcase
    end
    assign _7858 = _49[7:7];
    assign _7855 = _1148 - _7730;
    assign _7856 = { _8378,
                     _7855 };
    assign _7857 = _7856 < _4273;
    assign _7868 = _7857 ? _7867 : _7858;
    assign _7981 = { _7868,
                     _7884,
                     _7900,
                     _7916,
                     _7932,
                     _7948,
                     _7964,
                     _7980 };
    assign _7848 = _7276[7:7];
    assign _7847 = _7276[6:6];
    assign _7846 = _7276[5:5];
    assign _7845 = _7276[4:4];
    assign _7844 = _7276[3:3];
    assign _7843 = _7276[2:2];
    assign _7842 = _7276[1:1];
    assign _7841 = _7276[0:0];
    always @* begin
        case (_7837)
        0:
            _7849 <= _7841;
        1:
            _7849 <= _7842;
        2:
            _7849 <= _7843;
        3:
            _7849 <= _7844;
        4:
            _7849 <= _7845;
        5:
            _7849 <= _7846;
        6:
            _7849 <= _7847;
        default:
            _7849 <= _7848;
        endcase
    end
    assign _7840 = _49[0:0];
    assign _7837 = _773 - _7730;
    assign _7838 = { gnd,
                     _7837 };
    assign _7839 = _7838 < _7733;
    assign _7850 = _7839 ? _7849 : _7840;
    assign _7833 = _7276[7:7];
    assign _7832 = _7276[6:6];
    assign _7831 = _7276[5:5];
    assign _7830 = _7276[4:4];
    assign _7829 = _7276[3:3];
    assign _7828 = _7276[2:2];
    assign _7827 = _7276[1:1];
    assign _7826 = _7276[0:0];
    always @* begin
        case (_7822)
        0:
            _7834 <= _7826;
        1:
            _7834 <= _7827;
        2:
            _7834 <= _7828;
        3:
            _7834 <= _7829;
        4:
            _7834 <= _7830;
        5:
            _7834 <= _7831;
        6:
            _7834 <= _7832;
        default:
            _7834 <= _7833;
        endcase
    end
    assign _7825 = _49[1:1];
    assign _7822 = _1025 - _7730;
    assign _7823 = { gnd,
                     _7822 };
    assign _7824 = _7823 < _7733;
    assign _7835 = _7824 ? _7834 : _7825;
    assign _7818 = _7276[7:7];
    assign _7817 = _7276[6:6];
    assign _7816 = _7276[5:5];
    assign _7815 = _7276[4:4];
    assign _7814 = _7276[3:3];
    assign _7813 = _7276[2:2];
    assign _7812 = _7276[1:1];
    assign _7811 = _7276[0:0];
    always @* begin
        case (_7807)
        0:
            _7819 <= _7811;
        1:
            _7819 <= _7812;
        2:
            _7819 <= _7813;
        3:
            _7819 <= _7814;
        4:
            _7819 <= _7815;
        5:
            _7819 <= _7816;
        6:
            _7819 <= _7817;
        default:
            _7819 <= _7818;
        endcase
    end
    assign _7810 = _49[2:2];
    assign _7807 = _8236 - _7730;
    assign _7808 = { gnd,
                     _7807 };
    assign _7809 = _7808 < _7733;
    assign _7820 = _7809 ? _7819 : _7810;
    assign _7803 = _7276[7:7];
    assign _7802 = _7276[6:6];
    assign _7801 = _7276[5:5];
    assign _7800 = _7276[4:4];
    assign _7799 = _7276[3:3];
    assign _7798 = _7276[2:2];
    assign _7797 = _7276[1:1];
    assign _7796 = _7276[0:0];
    always @* begin
        case (_7792)
        0:
            _7804 <= _7796;
        1:
            _7804 <= _7797;
        2:
            _7804 <= _7798;
        3:
            _7804 <= _7799;
        4:
            _7804 <= _7800;
        5:
            _7804 <= _7801;
        6:
            _7804 <= _7802;
        default:
            _7804 <= _7803;
        endcase
    end
    assign _7795 = _49[3:3];
    assign _7792 = _1337 - _7730;
    assign _7793 = { gnd,
                     _7792 };
    assign _7794 = _7793 < _7733;
    assign _7805 = _7794 ? _7804 : _7795;
    assign _7788 = _7276[7:7];
    assign _7787 = _7276[6:6];
    assign _7786 = _7276[5:5];
    assign _7785 = _7276[4:4];
    assign _7784 = _7276[3:3];
    assign _7783 = _7276[2:2];
    assign _7782 = _7276[1:1];
    assign _7781 = _7276[0:0];
    always @* begin
        case (_7777)
        0:
            _7789 <= _7781;
        1:
            _7789 <= _7782;
        2:
            _7789 <= _7783;
        3:
            _7789 <= _7784;
        4:
            _7789 <= _7785;
        5:
            _7789 <= _7786;
        6:
            _7789 <= _7787;
        default:
            _7789 <= _7788;
        endcase
    end
    assign _7780 = _49[4:4];
    assign _7777 = _8387 - _7730;
    assign _7778 = { gnd,
                     _7777 };
    assign _7779 = _7778 < _7733;
    assign _7790 = _7779 ? _7789 : _7780;
    assign _7773 = _7276[7:7];
    assign _7772 = _7276[6:6];
    assign _7771 = _7276[5:5];
    assign _7770 = _7276[4:4];
    assign _7769 = _7276[3:3];
    assign _7768 = _7276[2:2];
    assign _7767 = _7276[1:1];
    assign _7766 = _7276[0:0];
    always @* begin
        case (_7762)
        0:
            _7774 <= _7766;
        1:
            _7774 <= _7767;
        2:
            _7774 <= _7768;
        3:
            _7774 <= _7769;
        4:
            _7774 <= _7770;
        5:
            _7774 <= _7771;
        6:
            _7774 <= _7772;
        default:
            _7774 <= _7773;
        endcase
    end
    assign _7765 = _49[5:5];
    assign _7762 = _1075 - _7730;
    assign _7763 = { gnd,
                     _7762 };
    assign _7764 = _7763 < _7733;
    assign _7775 = _7764 ? _7774 : _7765;
    assign _7758 = _7276[7:7];
    assign _7757 = _7276[6:6];
    assign _7756 = _7276[5:5];
    assign _7755 = _7276[4:4];
    assign _7754 = _7276[3:3];
    assign _7753 = _7276[2:2];
    assign _7752 = _7276[1:1];
    assign _7751 = _7276[0:0];
    always @* begin
        case (_7747)
        0:
            _7759 <= _7751;
        1:
            _7759 <= _7752;
        2:
            _7759 <= _7753;
        3:
            _7759 <= _7754;
        4:
            _7759 <= _7755;
        5:
            _7759 <= _7756;
        6:
            _7759 <= _7757;
        default:
            _7759 <= _7758;
        endcase
    end
    assign _7750 = _49[6:6];
    assign _7747 = _1323 - _7730;
    assign _7748 = { gnd,
                     _7747 };
    assign _7749 = _7748 < _7733;
    assign _7760 = _7749 ? _7759 : _7750;
    assign _7743 = _7276[7:7];
    assign _7742 = _7276[6:6];
    assign _7741 = _7276[5:5];
    assign _7740 = _7276[4:4];
    assign _7739 = _7276[3:3];
    assign _7738 = _7276[2:2];
    assign _7737 = _7276[1:1];
    assign _7736 = _7276[0:0];
    always @* begin
        case (_7731)
        0:
            _7744 <= _7736;
        1:
            _7744 <= _7737;
        2:
            _7744 <= _7738;
        3:
            _7744 <= _7739;
        4:
            _7744 <= _7740;
        5:
            _7744 <= _7741;
        6:
            _7744 <= _7742;
        default:
            _7744 <= _7743;
        endcase
    end
    assign _7735 = _49[7:7];
    assign _7733 = cfg_t3_out_cfg[7:4];
    assign _677 = 8'b00010000;
    assign _1846 = _987[7:0];
    assign _1840 = 7'b1010010;
    assign _1841 = _980 == _1840;
    assign _1839 = _974 & _978;
    assign _1842 = _1839 & _1841;
    assign _1845 = _1842 & _1844;
    assign _1847 = _1845 ? _1846 : cfg_t3_out_cfg;
    assign _34 = _1847;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_out_cfg <= _677;
        else
            cfg_t3_out_cfg <= _34;
    end
    assign _7730 = cfg_t3_out_cfg[2:0];
    assign _7731 = _1148 - _7730;
    assign _7732 = { gnd,
                     _7731 };
    assign _7734 = _7732 < _7733;
    assign _7745 = _7734 ? _7744 : _7735;
    assign _7851 = { _7745,
                     _7760,
                     _7775,
                     _7790,
                     _7805,
                     _7820,
                     _7835,
                     _7850 };
    assign _7724 = _7442[7:7];
    assign _7723 = _7442[6:6];
    assign _7722 = _7442[5:5];
    assign _7721 = _7442[4:4];
    assign _7720 = _7442[3:3];
    assign _7719 = _7442[2:2];
    assign _7718 = _7442[1:1];
    assign _7717 = _7442[0:0];
    always @* begin
        case (_7713)
        0:
            _7725 <= _7717;
        1:
            _7725 <= _7718;
        2:
            _7725 <= _7719;
        3:
            _7725 <= _7720;
        4:
            _7725 <= _7721;
        5:
            _7725 <= _7722;
        6:
            _7725 <= _7723;
        default:
            _7725 <= _7724;
        endcase
    end
    assign _7716 = _49[0:0];
    assign _7713 = _773 - _7606;
    assign _7714 = { gnd,
                     _7713 };
    assign _7715 = _7714 < _7609;
    assign _7726 = _7715 ? _7725 : _7716;
    assign _7709 = _7442[7:7];
    assign _7708 = _7442[6:6];
    assign _7707 = _7442[5:5];
    assign _7706 = _7442[4:4];
    assign _7705 = _7442[3:3];
    assign _7704 = _7442[2:2];
    assign _7703 = _7442[1:1];
    assign _7702 = _7442[0:0];
    always @* begin
        case (_7698)
        0:
            _7710 <= _7702;
        1:
            _7710 <= _7703;
        2:
            _7710 <= _7704;
        3:
            _7710 <= _7705;
        4:
            _7710 <= _7706;
        5:
            _7710 <= _7707;
        6:
            _7710 <= _7708;
        default:
            _7710 <= _7709;
        endcase
    end
    assign _7701 = _49[1:1];
    assign _7698 = _1025 - _7606;
    assign _7699 = { gnd,
                     _7698 };
    assign _7700 = _7699 < _7609;
    assign _7711 = _7700 ? _7710 : _7701;
    assign _7694 = _7442[7:7];
    assign _7693 = _7442[6:6];
    assign _7692 = _7442[5:5];
    assign _7691 = _7442[4:4];
    assign _7690 = _7442[3:3];
    assign _7689 = _7442[2:2];
    assign _7688 = _7442[1:1];
    assign _7687 = _7442[0:0];
    always @* begin
        case (_7683)
        0:
            _7695 <= _7687;
        1:
            _7695 <= _7688;
        2:
            _7695 <= _7689;
        3:
            _7695 <= _7690;
        4:
            _7695 <= _7691;
        5:
            _7695 <= _7692;
        6:
            _7695 <= _7693;
        default:
            _7695 <= _7694;
        endcase
    end
    assign _7686 = _49[2:2];
    assign _7683 = _8236 - _7606;
    assign _7684 = { gnd,
                     _7683 };
    assign _7685 = _7684 < _7609;
    assign _7696 = _7685 ? _7695 : _7686;
    assign _7679 = _7442[7:7];
    assign _7678 = _7442[6:6];
    assign _7677 = _7442[5:5];
    assign _7676 = _7442[4:4];
    assign _7675 = _7442[3:3];
    assign _7674 = _7442[2:2];
    assign _7673 = _7442[1:1];
    assign _7672 = _7442[0:0];
    always @* begin
        case (_7668)
        0:
            _7680 <= _7672;
        1:
            _7680 <= _7673;
        2:
            _7680 <= _7674;
        3:
            _7680 <= _7675;
        4:
            _7680 <= _7676;
        5:
            _7680 <= _7677;
        6:
            _7680 <= _7678;
        default:
            _7680 <= _7679;
        endcase
    end
    assign _7671 = _49[3:3];
    assign _7668 = _1337 - _7606;
    assign _7669 = { gnd,
                     _7668 };
    assign _7670 = _7669 < _7609;
    assign _7681 = _7670 ? _7680 : _7671;
    assign _7664 = _7442[7:7];
    assign _7663 = _7442[6:6];
    assign _7662 = _7442[5:5];
    assign _7661 = _7442[4:4];
    assign _7660 = _7442[3:3];
    assign _7659 = _7442[2:2];
    assign _7658 = _7442[1:1];
    assign _7657 = _7442[0:0];
    always @* begin
        case (_7653)
        0:
            _7665 <= _7657;
        1:
            _7665 <= _7658;
        2:
            _7665 <= _7659;
        3:
            _7665 <= _7660;
        4:
            _7665 <= _7661;
        5:
            _7665 <= _7662;
        6:
            _7665 <= _7663;
        default:
            _7665 <= _7664;
        endcase
    end
    assign _7656 = _49[4:4];
    assign _7653 = _8387 - _7606;
    assign _7654 = { gnd,
                     _7653 };
    assign _7655 = _7654 < _7609;
    assign _7666 = _7655 ? _7665 : _7656;
    assign _7649 = _7442[7:7];
    assign _7648 = _7442[6:6];
    assign _7647 = _7442[5:5];
    assign _7646 = _7442[4:4];
    assign _7645 = _7442[3:3];
    assign _7644 = _7442[2:2];
    assign _7643 = _7442[1:1];
    assign _7642 = _7442[0:0];
    always @* begin
        case (_7638)
        0:
            _7650 <= _7642;
        1:
            _7650 <= _7643;
        2:
            _7650 <= _7644;
        3:
            _7650 <= _7645;
        4:
            _7650 <= _7646;
        5:
            _7650 <= _7647;
        6:
            _7650 <= _7648;
        default:
            _7650 <= _7649;
        endcase
    end
    assign _7641 = _49[5:5];
    assign _7638 = _1075 - _7606;
    assign _7639 = { gnd,
                     _7638 };
    assign _7640 = _7639 < _7609;
    assign _7651 = _7640 ? _7650 : _7641;
    assign _7634 = _7442[7:7];
    assign _7633 = _7442[6:6];
    assign _7632 = _7442[5:5];
    assign _7631 = _7442[4:4];
    assign _7630 = _7442[3:3];
    assign _7629 = _7442[2:2];
    assign _7628 = _7442[1:1];
    assign _7627 = _7442[0:0];
    always @* begin
        case (_7623)
        0:
            _7635 <= _7627;
        1:
            _7635 <= _7628;
        2:
            _7635 <= _7629;
        3:
            _7635 <= _7630;
        4:
            _7635 <= _7631;
        5:
            _7635 <= _7632;
        6:
            _7635 <= _7633;
        default:
            _7635 <= _7634;
        endcase
    end
    assign _7626 = _49[6:6];
    assign _7623 = _1323 - _7606;
    assign _7624 = { gnd,
                     _7623 };
    assign _7625 = _7624 < _7609;
    assign _7636 = _7625 ? _7635 : _7626;
    assign _7619 = _7442[7:7];
    assign _7618 = _7442[6:6];
    assign _7617 = _7442[5:5];
    assign _7616 = _7442[4:4];
    assign _7615 = _7442[3:3];
    assign _7614 = _7442[2:2];
    assign _7613 = _7442[1:1];
    assign _7612 = _7442[0:0];
    always @* begin
        case (_7607)
        0:
            _7620 <= _7612;
        1:
            _7620 <= _7613;
        2:
            _7620 <= _7614;
        3:
            _7620 <= _7615;
        4:
            _7620 <= _7616;
        5:
            _7620 <= _7617;
        6:
            _7620 <= _7618;
        default:
            _7620 <= _7619;
        endcase
    end
    assign _7611 = _49[7:7];
    assign _7609 = cfg_t3_set_cfg[7:4];
    assign _1853 = _987[7:0];
    assign _1849 = 7'b1010011;
    assign _1850 = _980 == _1849;
    assign _1848 = _974 & _978;
    assign _1851 = _1848 & _1850;
    assign _1852 = _1851 & _1844;
    assign _1854 = _1852 ? _1853 : cfg_t3_set_cfg;
    assign _35 = _1854;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_set_cfg <= _677;
        else
            cfg_t3_set_cfg <= _35;
    end
    assign _7606 = cfg_t3_set_cfg[2:0];
    assign _7607 = _1148 - _7606;
    assign _7608 = { gnd,
                     _7607 };
    assign _7610 = _7608 < _7609;
    assign _7621 = _7610 ? _7620 : _7611;
    assign _7727 = { _7621,
                     _7636,
                     _7651,
                     _7666,
                     _7681,
                     _7696,
                     _7711,
                     _7726 };
    assign _4158 = _4031[7:7];
    assign _4157 = _4031[6:6];
    assign _4156 = _4031[5:5];
    assign _4155 = _4031[4:4];
    assign _4154 = _4031[3:3];
    assign _4153 = _4031[2:2];
    assign _4152 = _4031[1:1];
    assign _4151 = _4031[0:0];
    always @* begin
        case (_4145)
        0:
            _4159 <= _4151;
        1:
            _4159 <= _4152;
        2:
            _4159 <= _4153;
        3:
            _4159 <= _4154;
        4:
            _4159 <= _4155;
        5:
            _4159 <= _4156;
        6:
            _4159 <= _4157;
        default:
            _4159 <= _4158;
        endcase
    end
    assign _4150 = _4011[0:0];
    assign _4148 = { _8378,
                     _3431 };
    assign _4145 = _773 - _3427;
    assign _4146 = { gnd,
                     _4145 };
    assign _4149 = _4146 < _4148;
    assign _4160 = _4149 ? _4159 : _4150;
    assign _4141 = _4031[7:7];
    assign _4140 = _4031[6:6];
    assign _4139 = _4031[5:5];
    assign _4138 = _4031[4:4];
    assign _4137 = _4031[3:3];
    assign _4136 = _4031[2:2];
    assign _4135 = _4031[1:1];
    assign _4134 = _4031[0:0];
    always @* begin
        case (_4128)
        0:
            _4142 <= _4134;
        1:
            _4142 <= _4135;
        2:
            _4142 <= _4136;
        3:
            _4142 <= _4137;
        4:
            _4142 <= _4138;
        5:
            _4142 <= _4139;
        6:
            _4142 <= _4140;
        default:
            _4142 <= _4141;
        endcase
    end
    assign _4133 = _4011[1:1];
    assign _4131 = { _8378,
                     _3431 };
    assign _4128 = _1025 - _3427;
    assign _4129 = { gnd,
                     _4128 };
    assign _4132 = _4129 < _4131;
    assign _4143 = _4132 ? _4142 : _4133;
    assign _4124 = _4031[7:7];
    assign _4123 = _4031[6:6];
    assign _4122 = _4031[5:5];
    assign _4121 = _4031[4:4];
    assign _4120 = _4031[3:3];
    assign _4119 = _4031[2:2];
    assign _4118 = _4031[1:1];
    assign _4117 = _4031[0:0];
    always @* begin
        case (_4111)
        0:
            _4125 <= _4117;
        1:
            _4125 <= _4118;
        2:
            _4125 <= _4119;
        3:
            _4125 <= _4120;
        4:
            _4125 <= _4121;
        5:
            _4125 <= _4122;
        6:
            _4125 <= _4123;
        default:
            _4125 <= _4124;
        endcase
    end
    assign _4116 = _4011[2:2];
    assign _4114 = { _8378,
                     _3431 };
    assign _4111 = _8236 - _3427;
    assign _4112 = { gnd,
                     _4111 };
    assign _4115 = _4112 < _4114;
    assign _4126 = _4115 ? _4125 : _4116;
    assign _4107 = _4031[7:7];
    assign _4106 = _4031[6:6];
    assign _4105 = _4031[5:5];
    assign _4104 = _4031[4:4];
    assign _4103 = _4031[3:3];
    assign _4102 = _4031[2:2];
    assign _4101 = _4031[1:1];
    assign _4100 = _4031[0:0];
    always @* begin
        case (_4094)
        0:
            _4108 <= _4100;
        1:
            _4108 <= _4101;
        2:
            _4108 <= _4102;
        3:
            _4108 <= _4103;
        4:
            _4108 <= _4104;
        5:
            _4108 <= _4105;
        6:
            _4108 <= _4106;
        default:
            _4108 <= _4107;
        endcase
    end
    assign _4099 = _4011[3:3];
    assign _4097 = { _8378,
                     _3431 };
    assign _4094 = _1337 - _3427;
    assign _4095 = { gnd,
                     _4094 };
    assign _4098 = _4095 < _4097;
    assign _4109 = _4098 ? _4108 : _4099;
    assign _4090 = _4031[7:7];
    assign _4089 = _4031[6:6];
    assign _4088 = _4031[5:5];
    assign _4087 = _4031[4:4];
    assign _4086 = _4031[3:3];
    assign _4085 = _4031[2:2];
    assign _4084 = _4031[1:1];
    assign _4083 = _4031[0:0];
    always @* begin
        case (_4077)
        0:
            _4091 <= _4083;
        1:
            _4091 <= _4084;
        2:
            _4091 <= _4085;
        3:
            _4091 <= _4086;
        4:
            _4091 <= _4087;
        5:
            _4091 <= _4088;
        6:
            _4091 <= _4089;
        default:
            _4091 <= _4090;
        endcase
    end
    assign _4082 = _4011[4:4];
    assign _4080 = { _8378,
                     _3431 };
    assign _4077 = _8387 - _3427;
    assign _4078 = { gnd,
                     _4077 };
    assign _4081 = _4078 < _4080;
    assign _4092 = _4081 ? _4091 : _4082;
    assign _4073 = _4031[7:7];
    assign _4072 = _4031[6:6];
    assign _4071 = _4031[5:5];
    assign _4070 = _4031[4:4];
    assign _4069 = _4031[3:3];
    assign _4068 = _4031[2:2];
    assign _4067 = _4031[1:1];
    assign _4066 = _4031[0:0];
    always @* begin
        case (_4060)
        0:
            _4074 <= _4066;
        1:
            _4074 <= _4067;
        2:
            _4074 <= _4068;
        3:
            _4074 <= _4069;
        4:
            _4074 <= _4070;
        5:
            _4074 <= _4071;
        6:
            _4074 <= _4072;
        default:
            _4074 <= _4073;
        endcase
    end
    assign _4065 = _4011[5:5];
    assign _4063 = { _8378,
                     _3431 };
    assign _4060 = _1075 - _3427;
    assign _4061 = { gnd,
                     _4060 };
    assign _4064 = _4061 < _4063;
    assign _4075 = _4064 ? _4074 : _4065;
    assign _4056 = _4031[7:7];
    assign _4055 = _4031[6:6];
    assign _4054 = _4031[5:5];
    assign _4053 = _4031[4:4];
    assign _4052 = _4031[3:3];
    assign _4051 = _4031[2:2];
    assign _4050 = _4031[1:1];
    assign _4049 = _4031[0:0];
    always @* begin
        case (_4043)
        0:
            _4057 <= _4049;
        1:
            _4057 <= _4050;
        2:
            _4057 <= _4051;
        3:
            _4057 <= _4052;
        4:
            _4057 <= _4053;
        5:
            _4057 <= _4054;
        6:
            _4057 <= _4055;
        default:
            _4057 <= _4056;
        endcase
    end
    assign _4048 = _4011[6:6];
    assign _4046 = { _8378,
                     _3431 };
    assign _4043 = _1323 - _3427;
    assign _4044 = { gnd,
                     _4043 };
    assign _4047 = _4044 < _4046;
    assign _4058 = _4047 ? _4057 : _4048;
    assign _4039 = _4031[7:7];
    assign _4038 = _4031[6:6];
    assign _4037 = _4031[5:5];
    assign _4036 = _4031[4:4];
    assign _4035 = _4031[3:3];
    assign _4034 = _4031[2:2];
    assign _4033 = _4031[1:1];
    assign _4026 = _4024[3:2];
    assign _4027 = { _8378,
                     _4026 };
    assign _4022 = _4020[3:1];
    assign _4023 = { _968,
                     _4022 };
    assign _4019 = _4016[0:0];
    assign _4024 = _4019 ? _4023 : _4020;
    assign _4018 = _4016[1:1];
    assign _4028 = _4018 ? _4027 : _4024;
    assign _4015 = { gnd,
                     _3431 };
    assign _4016 = _8387 - _4015;
    assign _4017 = _4016[2:2];
    assign _4030 = _4017 ? _1021 : _4028;
    assign _4031 = { _1021,
                     _4030 };
    assign _4032 = _4031[0:0];
    always @* begin
        case (_3428)
        0:
            _4040 <= _4032;
        1:
            _4040 <= _4033;
        2:
            _4040 <= _4034;
        3:
            _4040 <= _4035;
        4:
            _4040 <= _4036;
        5:
            _4040 <= _4037;
        6:
            _4040 <= _4038;
        default:
            _4040 <= _4039;
        endcase
    end
    assign _4007 = _3887[7:7];
    assign _4006 = _3887[6:6];
    assign _4005 = _3887[5:5];
    assign _4004 = _3887[4:4];
    assign _4003 = _3887[3:3];
    assign _4002 = _3887[2:2];
    assign _4001 = _3887[1:1];
    assign _4000 = _3887[0:0];
    always @* begin
        case (_3996)
        0:
            _4008 <= _4000;
        1:
            _4008 <= _4001;
        2:
            _4008 <= _4002;
        3:
            _4008 <= _4003;
        4:
            _4008 <= _4004;
        5:
            _4008 <= _4005;
        6:
            _4008 <= _4006;
        default:
            _4008 <= _4007;
        endcase
    end
    assign _3999 = _48[0:0];
    assign _3996 = _773 - _3673;
    assign _3997 = { _8378,
                     _3996 };
    assign _3998 = _3997 < _3506;
    assign _4009 = _3998 ? _4008 : _3999;
    assign _3991 = _3887[7:7];
    assign _3990 = _3887[6:6];
    assign _3989 = _3887[5:5];
    assign _3988 = _3887[4:4];
    assign _3987 = _3887[3:3];
    assign _3986 = _3887[2:2];
    assign _3985 = _3887[1:1];
    assign _3984 = _3887[0:0];
    always @* begin
        case (_3980)
        0:
            _3992 <= _3984;
        1:
            _3992 <= _3985;
        2:
            _3992 <= _3986;
        3:
            _3992 <= _3987;
        4:
            _3992 <= _3988;
        5:
            _3992 <= _3989;
        6:
            _3992 <= _3990;
        default:
            _3992 <= _3991;
        endcase
    end
    assign _3983 = _48[1:1];
    assign _3980 = _1025 - _3673;
    assign _3981 = { _8378,
                     _3980 };
    assign _3982 = _3981 < _3506;
    assign _3993 = _3982 ? _3992 : _3983;
    assign _3975 = _3887[7:7];
    assign _3974 = _3887[6:6];
    assign _3973 = _3887[5:5];
    assign _3972 = _3887[4:4];
    assign _3971 = _3887[3:3];
    assign _3970 = _3887[2:2];
    assign _3969 = _3887[1:1];
    assign _3968 = _3887[0:0];
    always @* begin
        case (_3964)
        0:
            _3976 <= _3968;
        1:
            _3976 <= _3969;
        2:
            _3976 <= _3970;
        3:
            _3976 <= _3971;
        4:
            _3976 <= _3972;
        5:
            _3976 <= _3973;
        6:
            _3976 <= _3974;
        default:
            _3976 <= _3975;
        endcase
    end
    assign _3967 = _48[2:2];
    assign _3964 = _8236 - _3673;
    assign _3965 = { _8378,
                     _3964 };
    assign _3966 = _3965 < _3506;
    assign _3977 = _3966 ? _3976 : _3967;
    assign _3959 = _3887[7:7];
    assign _3958 = _3887[6:6];
    assign _3957 = _3887[5:5];
    assign _3956 = _3887[4:4];
    assign _3955 = _3887[3:3];
    assign _3954 = _3887[2:2];
    assign _3953 = _3887[1:1];
    assign _3952 = _3887[0:0];
    always @* begin
        case (_3948)
        0:
            _3960 <= _3952;
        1:
            _3960 <= _3953;
        2:
            _3960 <= _3954;
        3:
            _3960 <= _3955;
        4:
            _3960 <= _3956;
        5:
            _3960 <= _3957;
        6:
            _3960 <= _3958;
        default:
            _3960 <= _3959;
        endcase
    end
    assign _3951 = _48[3:3];
    assign _3948 = _1337 - _3673;
    assign _3949 = { _8378,
                     _3948 };
    assign _3950 = _3949 < _3506;
    assign _3961 = _3950 ? _3960 : _3951;
    assign _3943 = _3887[7:7];
    assign _3942 = _3887[6:6];
    assign _3941 = _3887[5:5];
    assign _3940 = _3887[4:4];
    assign _3939 = _3887[3:3];
    assign _3938 = _3887[2:2];
    assign _3937 = _3887[1:1];
    assign _3936 = _3887[0:0];
    always @* begin
        case (_3932)
        0:
            _3944 <= _3936;
        1:
            _3944 <= _3937;
        2:
            _3944 <= _3938;
        3:
            _3944 <= _3939;
        4:
            _3944 <= _3940;
        5:
            _3944 <= _3941;
        6:
            _3944 <= _3942;
        default:
            _3944 <= _3943;
        endcase
    end
    assign _3935 = _48[4:4];
    assign _3932 = _8387 - _3673;
    assign _3933 = { _8378,
                     _3932 };
    assign _3934 = _3933 < _3506;
    assign _3945 = _3934 ? _3944 : _3935;
    assign _3927 = _3887[7:7];
    assign _3926 = _3887[6:6];
    assign _3925 = _3887[5:5];
    assign _3924 = _3887[4:4];
    assign _3923 = _3887[3:3];
    assign _3922 = _3887[2:2];
    assign _3921 = _3887[1:1];
    assign _3920 = _3887[0:0];
    always @* begin
        case (_3916)
        0:
            _3928 <= _3920;
        1:
            _3928 <= _3921;
        2:
            _3928 <= _3922;
        3:
            _3928 <= _3923;
        4:
            _3928 <= _3924;
        5:
            _3928 <= _3925;
        6:
            _3928 <= _3926;
        default:
            _3928 <= _3927;
        endcase
    end
    assign _3919 = _48[5:5];
    assign _3916 = _1075 - _3673;
    assign _3917 = { _8378,
                     _3916 };
    assign _3918 = _3917 < _3506;
    assign _3929 = _3918 ? _3928 : _3919;
    assign _3911 = _3887[7:7];
    assign _3910 = _3887[6:6];
    assign _3909 = _3887[5:5];
    assign _3908 = _3887[4:4];
    assign _3907 = _3887[3:3];
    assign _3906 = _3887[2:2];
    assign _3905 = _3887[1:1];
    assign _3904 = _3887[0:0];
    always @* begin
        case (_3900)
        0:
            _3912 <= _3904;
        1:
            _3912 <= _3905;
        2:
            _3912 <= _3906;
        3:
            _3912 <= _3907;
        4:
            _3912 <= _3908;
        5:
            _3912 <= _3909;
        6:
            _3912 <= _3910;
        default:
            _3912 <= _3911;
        endcase
    end
    assign _3903 = _48[6:6];
    assign _3900 = _1323 - _3673;
    assign _3901 = { _8378,
                     _3900 };
    assign _3902 = _3901 < _3506;
    assign _3913 = _3902 ? _3912 : _3903;
    assign _3895 = _3887[7:7];
    assign _3894 = _3887[6:6];
    assign _3893 = _3887[5:5];
    assign _3892 = _3887[4:4];
    assign _3891 = _3887[3:3];
    assign _3890 = _3887[2:2];
    assign _3889 = _3887[1:1];
    assign _3888 = _3887[0:0];
    always @* begin
        case (_3825)
        0:
            _3896 <= _3888;
        1:
            _3896 <= _3889;
        2:
            _3896 <= _3890;
        3:
            _3896 <= _3891;
        4:
            _3896 <= _3892;
        5:
            _3896 <= _3893;
        6:
            _3896 <= _3894;
        default:
            _3896 <= _3895;
        endcase
    end
    assign _3828 = _48[7:7];
    assign _3825 = _1148 - _3673;
    assign _3826 = { _8378,
                     _3825 };
    assign _3827 = _3826 < _3506;
    assign _3897 = _3827 ? _3896 : _3828;
    assign _4010 = { _3897,
                     _3913,
                     _3929,
                     _3945,
                     _3961,
                     _3977,
                     _3993,
                     _4009 };
    assign _3818 = _3705[7:7];
    assign _3817 = _3705[6:6];
    assign _3816 = _3705[5:5];
    assign _3815 = _3705[4:4];
    assign _3814 = _3705[3:3];
    assign _3813 = _3705[2:2];
    assign _3812 = _3705[1:1];
    assign _3811 = _3705[0:0];
    always @* begin
        case (_3807)
        0:
            _3819 <= _3811;
        1:
            _3819 <= _3812;
        2:
            _3819 <= _3813;
        3:
            _3819 <= _3814;
        4:
            _3819 <= _3815;
        5:
            _3819 <= _3816;
        6:
            _3819 <= _3817;
        default:
            _3819 <= _3818;
        endcase
    end
    assign _3810 = _48[0:0];
    assign _3807 = _773 - _3673;
    assign _3808 = { gnd,
                     _3807 };
    assign _3809 = _3808 < _3676;
    assign _3820 = _3809 ? _3819 : _3810;
    assign _3803 = _3705[7:7];
    assign _3802 = _3705[6:6];
    assign _3801 = _3705[5:5];
    assign _3800 = _3705[4:4];
    assign _3799 = _3705[3:3];
    assign _3798 = _3705[2:2];
    assign _3797 = _3705[1:1];
    assign _3796 = _3705[0:0];
    always @* begin
        case (_3792)
        0:
            _3804 <= _3796;
        1:
            _3804 <= _3797;
        2:
            _3804 <= _3798;
        3:
            _3804 <= _3799;
        4:
            _3804 <= _3800;
        5:
            _3804 <= _3801;
        6:
            _3804 <= _3802;
        default:
            _3804 <= _3803;
        endcase
    end
    assign _3795 = _48[1:1];
    assign _3792 = _1025 - _3673;
    assign _3793 = { gnd,
                     _3792 };
    assign _3794 = _3793 < _3676;
    assign _3805 = _3794 ? _3804 : _3795;
    assign _3788 = _3705[7:7];
    assign _3787 = _3705[6:6];
    assign _3786 = _3705[5:5];
    assign _3785 = _3705[4:4];
    assign _3784 = _3705[3:3];
    assign _3783 = _3705[2:2];
    assign _3782 = _3705[1:1];
    assign _3781 = _3705[0:0];
    always @* begin
        case (_3777)
        0:
            _3789 <= _3781;
        1:
            _3789 <= _3782;
        2:
            _3789 <= _3783;
        3:
            _3789 <= _3784;
        4:
            _3789 <= _3785;
        5:
            _3789 <= _3786;
        6:
            _3789 <= _3787;
        default:
            _3789 <= _3788;
        endcase
    end
    assign _3780 = _48[2:2];
    assign _3777 = _8236 - _3673;
    assign _3778 = { gnd,
                     _3777 };
    assign _3779 = _3778 < _3676;
    assign _3790 = _3779 ? _3789 : _3780;
    assign _3773 = _3705[7:7];
    assign _3772 = _3705[6:6];
    assign _3771 = _3705[5:5];
    assign _3770 = _3705[4:4];
    assign _3769 = _3705[3:3];
    assign _3768 = _3705[2:2];
    assign _3767 = _3705[1:1];
    assign _3766 = _3705[0:0];
    always @* begin
        case (_3762)
        0:
            _3774 <= _3766;
        1:
            _3774 <= _3767;
        2:
            _3774 <= _3768;
        3:
            _3774 <= _3769;
        4:
            _3774 <= _3770;
        5:
            _3774 <= _3771;
        6:
            _3774 <= _3772;
        default:
            _3774 <= _3773;
        endcase
    end
    assign _3765 = _48[3:3];
    assign _3762 = _1337 - _3673;
    assign _3763 = { gnd,
                     _3762 };
    assign _3764 = _3763 < _3676;
    assign _3775 = _3764 ? _3774 : _3765;
    assign _3758 = _3705[7:7];
    assign _3757 = _3705[6:6];
    assign _3756 = _3705[5:5];
    assign _3755 = _3705[4:4];
    assign _3754 = _3705[3:3];
    assign _3753 = _3705[2:2];
    assign _3752 = _3705[1:1];
    assign _3751 = _3705[0:0];
    always @* begin
        case (_3747)
        0:
            _3759 <= _3751;
        1:
            _3759 <= _3752;
        2:
            _3759 <= _3753;
        3:
            _3759 <= _3754;
        4:
            _3759 <= _3755;
        5:
            _3759 <= _3756;
        6:
            _3759 <= _3757;
        default:
            _3759 <= _3758;
        endcase
    end
    assign _3750 = _48[4:4];
    assign _3747 = _8387 - _3673;
    assign _3748 = { gnd,
                     _3747 };
    assign _3749 = _3748 < _3676;
    assign _3760 = _3749 ? _3759 : _3750;
    assign _3743 = _3705[7:7];
    assign _3742 = _3705[6:6];
    assign _3741 = _3705[5:5];
    assign _3740 = _3705[4:4];
    assign _3739 = _3705[3:3];
    assign _3738 = _3705[2:2];
    assign _3737 = _3705[1:1];
    assign _3736 = _3705[0:0];
    always @* begin
        case (_3732)
        0:
            _3744 <= _3736;
        1:
            _3744 <= _3737;
        2:
            _3744 <= _3738;
        3:
            _3744 <= _3739;
        4:
            _3744 <= _3740;
        5:
            _3744 <= _3741;
        6:
            _3744 <= _3742;
        default:
            _3744 <= _3743;
        endcase
    end
    assign _3735 = _48[5:5];
    assign _3732 = _1075 - _3673;
    assign _3733 = { gnd,
                     _3732 };
    assign _3734 = _3733 < _3676;
    assign _3745 = _3734 ? _3744 : _3735;
    assign _3728 = _3705[7:7];
    assign _3727 = _3705[6:6];
    assign _3726 = _3705[5:5];
    assign _3725 = _3705[4:4];
    assign _3724 = _3705[3:3];
    assign _3723 = _3705[2:2];
    assign _3722 = _3705[1:1];
    assign _3721 = _3705[0:0];
    always @* begin
        case (_3717)
        0:
            _3729 <= _3721;
        1:
            _3729 <= _3722;
        2:
            _3729 <= _3723;
        3:
            _3729 <= _3724;
        4:
            _3729 <= _3725;
        5:
            _3729 <= _3726;
        6:
            _3729 <= _3727;
        default:
            _3729 <= _3728;
        endcase
    end
    assign _3720 = _48[6:6];
    assign _3717 = _1323 - _3673;
    assign _3718 = { gnd,
                     _3717 };
    assign _3719 = _3718 < _3676;
    assign _3730 = _3719 ? _3729 : _3720;
    assign _3713 = _3705[7:7];
    assign _3712 = _3705[6:6];
    assign _3711 = _3705[5:5];
    assign _3710 = _3705[4:4];
    assign _3709 = _3705[3:3];
    assign _3708 = _3705[2:2];
    assign _3707 = _3705[1:1];
    assign _3706 = _3705[0:0];
    always @* begin
        case (_3674)
        0:
            _3714 <= _3706;
        1:
            _3714 <= _3707;
        2:
            _3714 <= _3708;
        3:
            _3714 <= _3709;
        4:
            _3714 <= _3710;
        5:
            _3714 <= _3711;
        6:
            _3714 <= _3712;
        default:
            _3714 <= _3713;
        endcase
    end
    assign _3678 = _48[7:7];
    assign _3676 = cfg_t2_out_cfg[7:4];
    assign _1862 = _987[7:0];
    assign _1856 = 7'b1000010;
    assign _1857 = _980 == _1856;
    assign _1855 = _974 & _978;
    assign _1858 = _1855 & _1857;
    assign _1861 = _1858 & _1860;
    assign _1863 = _1861 ? _1862 : cfg_t2_out_cfg;
    assign _36 = _1863;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_out_cfg <= _677;
        else
            cfg_t2_out_cfg <= _36;
    end
    assign _3673 = cfg_t2_out_cfg[2:0];
    assign _3674 = _1148 - _3673;
    assign _3675 = { gnd,
                     _3674 };
    assign _3677 = _3675 < _3676;
    assign _3715 = _3677 ? _3714 : _3678;
    assign _3821 = { _3715,
                     _3730,
                     _3745,
                     _3760,
                     _3775,
                     _3790,
                     _3805,
                     _3820 };
    assign _3667 = _3554[7:7];
    assign _3666 = _3554[6:6];
    assign _3665 = _3554[5:5];
    assign _3664 = _3554[4:4];
    assign _3663 = _3554[3:3];
    assign _3662 = _3554[2:2];
    assign _3661 = _3554[1:1];
    assign _3660 = _3554[0:0];
    always @* begin
        case (_3656)
        0:
            _3668 <= _3660;
        1:
            _3668 <= _3661;
        2:
            _3668 <= _3662;
        3:
            _3668 <= _3663;
        4:
            _3668 <= _3664;
        5:
            _3668 <= _3665;
        6:
            _3668 <= _3666;
        default:
            _3668 <= _3667;
        endcase
    end
    assign _3659 = _48[0:0];
    assign _3656 = _773 - _3546;
    assign _3657 = { gnd,
                     _3656 };
    assign _3658 = _3657 < _3549;
    assign _3669 = _3658 ? _3668 : _3659;
    assign _3652 = _3554[7:7];
    assign _3651 = _3554[6:6];
    assign _3650 = _3554[5:5];
    assign _3649 = _3554[4:4];
    assign _3648 = _3554[3:3];
    assign _3647 = _3554[2:2];
    assign _3646 = _3554[1:1];
    assign _3645 = _3554[0:0];
    always @* begin
        case (_3641)
        0:
            _3653 <= _3645;
        1:
            _3653 <= _3646;
        2:
            _3653 <= _3647;
        3:
            _3653 <= _3648;
        4:
            _3653 <= _3649;
        5:
            _3653 <= _3650;
        6:
            _3653 <= _3651;
        default:
            _3653 <= _3652;
        endcase
    end
    assign _3644 = _48[1:1];
    assign _3641 = _1025 - _3546;
    assign _3642 = { gnd,
                     _3641 };
    assign _3643 = _3642 < _3549;
    assign _3654 = _3643 ? _3653 : _3644;
    assign _3637 = _3554[7:7];
    assign _3636 = _3554[6:6];
    assign _3635 = _3554[5:5];
    assign _3634 = _3554[4:4];
    assign _3633 = _3554[3:3];
    assign _3632 = _3554[2:2];
    assign _3631 = _3554[1:1];
    assign _3630 = _3554[0:0];
    always @* begin
        case (_3626)
        0:
            _3638 <= _3630;
        1:
            _3638 <= _3631;
        2:
            _3638 <= _3632;
        3:
            _3638 <= _3633;
        4:
            _3638 <= _3634;
        5:
            _3638 <= _3635;
        6:
            _3638 <= _3636;
        default:
            _3638 <= _3637;
        endcase
    end
    assign _3629 = _48[2:2];
    assign _3626 = _8236 - _3546;
    assign _3627 = { gnd,
                     _3626 };
    assign _3628 = _3627 < _3549;
    assign _3639 = _3628 ? _3638 : _3629;
    assign _3622 = _3554[7:7];
    assign _3621 = _3554[6:6];
    assign _3620 = _3554[5:5];
    assign _3619 = _3554[4:4];
    assign _3618 = _3554[3:3];
    assign _3617 = _3554[2:2];
    assign _3616 = _3554[1:1];
    assign _3615 = _3554[0:0];
    always @* begin
        case (_3611)
        0:
            _3623 <= _3615;
        1:
            _3623 <= _3616;
        2:
            _3623 <= _3617;
        3:
            _3623 <= _3618;
        4:
            _3623 <= _3619;
        5:
            _3623 <= _3620;
        6:
            _3623 <= _3621;
        default:
            _3623 <= _3622;
        endcase
    end
    assign _3614 = _48[3:3];
    assign _3611 = _1337 - _3546;
    assign _3612 = { gnd,
                     _3611 };
    assign _3613 = _3612 < _3549;
    assign _3624 = _3613 ? _3623 : _3614;
    assign _3607 = _3554[7:7];
    assign _3606 = _3554[6:6];
    assign _3605 = _3554[5:5];
    assign _3604 = _3554[4:4];
    assign _3603 = _3554[3:3];
    assign _3602 = _3554[2:2];
    assign _3601 = _3554[1:1];
    assign _3600 = _3554[0:0];
    always @* begin
        case (_3596)
        0:
            _3608 <= _3600;
        1:
            _3608 <= _3601;
        2:
            _3608 <= _3602;
        3:
            _3608 <= _3603;
        4:
            _3608 <= _3604;
        5:
            _3608 <= _3605;
        6:
            _3608 <= _3606;
        default:
            _3608 <= _3607;
        endcase
    end
    assign _3599 = _48[4:4];
    assign _3596 = _8387 - _3546;
    assign _3597 = { gnd,
                     _3596 };
    assign _3598 = _3597 < _3549;
    assign _3609 = _3598 ? _3608 : _3599;
    assign _3592 = _3554[7:7];
    assign _3591 = _3554[6:6];
    assign _3590 = _3554[5:5];
    assign _3589 = _3554[4:4];
    assign _3588 = _3554[3:3];
    assign _3587 = _3554[2:2];
    assign _3586 = _3554[1:1];
    assign _3585 = _3554[0:0];
    always @* begin
        case (_3581)
        0:
            _3593 <= _3585;
        1:
            _3593 <= _3586;
        2:
            _3593 <= _3587;
        3:
            _3593 <= _3588;
        4:
            _3593 <= _3589;
        5:
            _3593 <= _3590;
        6:
            _3593 <= _3591;
        default:
            _3593 <= _3592;
        endcase
    end
    assign _3584 = _48[5:5];
    assign _3581 = _1075 - _3546;
    assign _3582 = { gnd,
                     _3581 };
    assign _3583 = _3582 < _3549;
    assign _3594 = _3583 ? _3593 : _3584;
    assign _3577 = _3554[7:7];
    assign _3576 = _3554[6:6];
    assign _3575 = _3554[5:5];
    assign _3574 = _3554[4:4];
    assign _3573 = _3554[3:3];
    assign _3572 = _3554[2:2];
    assign _3571 = _3554[1:1];
    assign _3570 = _3554[0:0];
    always @* begin
        case (_3566)
        0:
            _3578 <= _3570;
        1:
            _3578 <= _3571;
        2:
            _3578 <= _3572;
        3:
            _3578 <= _3573;
        4:
            _3578 <= _3574;
        5:
            _3578 <= _3575;
        6:
            _3578 <= _3576;
        default:
            _3578 <= _3577;
        endcase
    end
    assign _3569 = _48[6:6];
    assign _3566 = _1323 - _3546;
    assign _3567 = { gnd,
                     _3566 };
    assign _3568 = _3567 < _3549;
    assign _3579 = _3568 ? _3578 : _3569;
    assign _3562 = _3554[7:7];
    assign _3561 = _3554[6:6];
    assign _3560 = _3554[5:5];
    assign _3559 = _3554[4:4];
    assign _3558 = _3554[3:3];
    assign _3557 = _3554[2:2];
    assign _3556 = _3554[1:1];
    assign _3555 = _3554[0:0];
    always @* begin
        case (_3547)
        0:
            _3563 <= _3555;
        1:
            _3563 <= _3556;
        2:
            _3563 <= _3557;
        3:
            _3563 <= _3558;
        4:
            _3563 <= _3559;
        5:
            _3563 <= _3560;
        6:
            _3563 <= _3561;
        default:
            _3563 <= _3562;
        endcase
    end
    assign _3551 = _48[7:7];
    assign _3549 = cfg_t2_set_cfg[7:4];
    assign _1869 = _987[7:0];
    assign _1865 = 7'b1000011;
    assign _1866 = _980 == _1865;
    assign _1864 = _974 & _978;
    assign _1867 = _1864 & _1866;
    assign _1868 = _1867 & _1860;
    assign _1870 = _1868 ? _1869 : cfg_t2_set_cfg;
    assign _37 = _1870;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_set_cfg <= _677;
        else
            cfg_t2_set_cfg <= _37;
    end
    assign _3546 = cfg_t2_set_cfg[2:0];
    assign _3547 = _1148 - _3546;
    assign _3548 = { gnd,
                     _3547 };
    assign _3550 = _3548 < _3549;
    assign _3564 = _3550 ? _3563 : _3551;
    assign _3670 = { _3564,
                     _3579,
                     _3594,
                     _3609,
                     _3624,
                     _3639,
                     _3654,
                     _3669 };
    assign _3397 = _3270[7:7];
    assign _3396 = _3270[6:6];
    assign _3395 = _3270[5:5];
    assign _3394 = _3270[4:4];
    assign _3393 = _3270[3:3];
    assign _3392 = _3270[2:2];
    assign _3391 = _3270[1:1];
    assign _3390 = _3270[0:0];
    always @* begin
        case (_3384)
        0:
            _3398 <= _3390;
        1:
            _3398 <= _3391;
        2:
            _3398 <= _3392;
        3:
            _3398 <= _3393;
        4:
            _3398 <= _3394;
        5:
            _3398 <= _3395;
        6:
            _3398 <= _3396;
        default:
            _3398 <= _3397;
        endcase
    end
    assign _3389 = _3250[0:0];
    assign _3387 = { _8378,
                     _2670 };
    assign _3384 = _773 - _2666;
    assign _3385 = { gnd,
                     _3384 };
    assign _3388 = _3385 < _3387;
    assign _3399 = _3388 ? _3398 : _3389;
    assign _3380 = _3270[7:7];
    assign _3379 = _3270[6:6];
    assign _3378 = _3270[5:5];
    assign _3377 = _3270[4:4];
    assign _3376 = _3270[3:3];
    assign _3375 = _3270[2:2];
    assign _3374 = _3270[1:1];
    assign _3373 = _3270[0:0];
    always @* begin
        case (_3367)
        0:
            _3381 <= _3373;
        1:
            _3381 <= _3374;
        2:
            _3381 <= _3375;
        3:
            _3381 <= _3376;
        4:
            _3381 <= _3377;
        5:
            _3381 <= _3378;
        6:
            _3381 <= _3379;
        default:
            _3381 <= _3380;
        endcase
    end
    assign _3372 = _3250[1:1];
    assign _3370 = { _8378,
                     _2670 };
    assign _3367 = _1025 - _2666;
    assign _3368 = { gnd,
                     _3367 };
    assign _3371 = _3368 < _3370;
    assign _3382 = _3371 ? _3381 : _3372;
    assign _3363 = _3270[7:7];
    assign _3362 = _3270[6:6];
    assign _3361 = _3270[5:5];
    assign _3360 = _3270[4:4];
    assign _3359 = _3270[3:3];
    assign _3358 = _3270[2:2];
    assign _3357 = _3270[1:1];
    assign _3356 = _3270[0:0];
    always @* begin
        case (_3350)
        0:
            _3364 <= _3356;
        1:
            _3364 <= _3357;
        2:
            _3364 <= _3358;
        3:
            _3364 <= _3359;
        4:
            _3364 <= _3360;
        5:
            _3364 <= _3361;
        6:
            _3364 <= _3362;
        default:
            _3364 <= _3363;
        endcase
    end
    assign _3355 = _3250[2:2];
    assign _3353 = { _8378,
                     _2670 };
    assign _3350 = _8236 - _2666;
    assign _3351 = { gnd,
                     _3350 };
    assign _3354 = _3351 < _3353;
    assign _3365 = _3354 ? _3364 : _3355;
    assign _3346 = _3270[7:7];
    assign _3345 = _3270[6:6];
    assign _3344 = _3270[5:5];
    assign _3343 = _3270[4:4];
    assign _3342 = _3270[3:3];
    assign _3341 = _3270[2:2];
    assign _3340 = _3270[1:1];
    assign _3339 = _3270[0:0];
    always @* begin
        case (_3333)
        0:
            _3347 <= _3339;
        1:
            _3347 <= _3340;
        2:
            _3347 <= _3341;
        3:
            _3347 <= _3342;
        4:
            _3347 <= _3343;
        5:
            _3347 <= _3344;
        6:
            _3347 <= _3345;
        default:
            _3347 <= _3346;
        endcase
    end
    assign _3338 = _3250[3:3];
    assign _3336 = { _8378,
                     _2670 };
    assign _3333 = _1337 - _2666;
    assign _3334 = { gnd,
                     _3333 };
    assign _3337 = _3334 < _3336;
    assign _3348 = _3337 ? _3347 : _3338;
    assign _3329 = _3270[7:7];
    assign _3328 = _3270[6:6];
    assign _3327 = _3270[5:5];
    assign _3326 = _3270[4:4];
    assign _3325 = _3270[3:3];
    assign _3324 = _3270[2:2];
    assign _3323 = _3270[1:1];
    assign _3322 = _3270[0:0];
    always @* begin
        case (_3316)
        0:
            _3330 <= _3322;
        1:
            _3330 <= _3323;
        2:
            _3330 <= _3324;
        3:
            _3330 <= _3325;
        4:
            _3330 <= _3326;
        5:
            _3330 <= _3327;
        6:
            _3330 <= _3328;
        default:
            _3330 <= _3329;
        endcase
    end
    assign _3321 = _3250[4:4];
    assign _3319 = { _8378,
                     _2670 };
    assign _3316 = _8387 - _2666;
    assign _3317 = { gnd,
                     _3316 };
    assign _3320 = _3317 < _3319;
    assign _3331 = _3320 ? _3330 : _3321;
    assign _3312 = _3270[7:7];
    assign _3311 = _3270[6:6];
    assign _3310 = _3270[5:5];
    assign _3309 = _3270[4:4];
    assign _3308 = _3270[3:3];
    assign _3307 = _3270[2:2];
    assign _3306 = _3270[1:1];
    assign _3305 = _3270[0:0];
    always @* begin
        case (_3299)
        0:
            _3313 <= _3305;
        1:
            _3313 <= _3306;
        2:
            _3313 <= _3307;
        3:
            _3313 <= _3308;
        4:
            _3313 <= _3309;
        5:
            _3313 <= _3310;
        6:
            _3313 <= _3311;
        default:
            _3313 <= _3312;
        endcase
    end
    assign _3304 = _3250[5:5];
    assign _3302 = { _8378,
                     _2670 };
    assign _3299 = _1075 - _2666;
    assign _3300 = { gnd,
                     _3299 };
    assign _3303 = _3300 < _3302;
    assign _3314 = _3303 ? _3313 : _3304;
    assign _3295 = _3270[7:7];
    assign _3294 = _3270[6:6];
    assign _3293 = _3270[5:5];
    assign _3292 = _3270[4:4];
    assign _3291 = _3270[3:3];
    assign _3290 = _3270[2:2];
    assign _3289 = _3270[1:1];
    assign _3288 = _3270[0:0];
    always @* begin
        case (_3282)
        0:
            _3296 <= _3288;
        1:
            _3296 <= _3289;
        2:
            _3296 <= _3290;
        3:
            _3296 <= _3291;
        4:
            _3296 <= _3292;
        5:
            _3296 <= _3293;
        6:
            _3296 <= _3294;
        default:
            _3296 <= _3295;
        endcase
    end
    assign _3287 = _3250[6:6];
    assign _3285 = { _8378,
                     _2670 };
    assign _3282 = _1323 - _2666;
    assign _3283 = { gnd,
                     _3282 };
    assign _3286 = _3283 < _3285;
    assign _3297 = _3286 ? _3296 : _3287;
    assign _3278 = _3270[7:7];
    assign _3277 = _3270[6:6];
    assign _3276 = _3270[5:5];
    assign _3275 = _3270[4:4];
    assign _3274 = _3270[3:3];
    assign _3273 = _3270[2:2];
    assign _3272 = _3270[1:1];
    assign _3265 = _3263[3:2];
    assign _3266 = { _8378,
                     _3265 };
    assign _3261 = _3259[3:1];
    assign _3262 = { _968,
                     _3261 };
    assign _3258 = _3255[0:0];
    assign _3263 = _3258 ? _3262 : _3259;
    assign _3257 = _3255[1:1];
    assign _3267 = _3257 ? _3266 : _3263;
    assign _3254 = { gnd,
                     _2670 };
    assign _3255 = _8387 - _3254;
    assign _3256 = _3255[2:2];
    assign _3269 = _3256 ? _1021 : _3267;
    assign _3270 = { _1021,
                     _3269 };
    assign _3271 = _3270[0:0];
    always @* begin
        case (_2667)
        0:
            _3279 <= _3271;
        1:
            _3279 <= _3272;
        2:
            _3279 <= _3273;
        3:
            _3279 <= _3274;
        4:
            _3279 <= _3275;
        5:
            _3279 <= _3276;
        6:
            _3279 <= _3277;
        default:
            _3279 <= _3278;
        endcase
    end
    assign _3246 = _3126[7:7];
    assign _3245 = _3126[6:6];
    assign _3244 = _3126[5:5];
    assign _3243 = _3126[4:4];
    assign _3242 = _3126[3:3];
    assign _3241 = _3126[2:2];
    assign _3240 = _3126[1:1];
    assign _3239 = _3126[0:0];
    always @* begin
        case (_3235)
        0:
            _3247 <= _3239;
        1:
            _3247 <= _3240;
        2:
            _3247 <= _3241;
        3:
            _3247 <= _3242;
        4:
            _3247 <= _3243;
        5:
            _3247 <= _3244;
        6:
            _3247 <= _3245;
        default:
            _3247 <= _3246;
        endcase
    end
    assign _3238 = _47[0:0];
    assign _3235 = _773 - _2912;
    assign _3236 = { _8378,
                     _3235 };
    assign _3237 = _3236 < _2745;
    assign _3248 = _3237 ? _3247 : _3238;
    assign _3230 = _3126[7:7];
    assign _3229 = _3126[6:6];
    assign _3228 = _3126[5:5];
    assign _3227 = _3126[4:4];
    assign _3226 = _3126[3:3];
    assign _3225 = _3126[2:2];
    assign _3224 = _3126[1:1];
    assign _3223 = _3126[0:0];
    always @* begin
        case (_3219)
        0:
            _3231 <= _3223;
        1:
            _3231 <= _3224;
        2:
            _3231 <= _3225;
        3:
            _3231 <= _3226;
        4:
            _3231 <= _3227;
        5:
            _3231 <= _3228;
        6:
            _3231 <= _3229;
        default:
            _3231 <= _3230;
        endcase
    end
    assign _3222 = _47[1:1];
    assign _3219 = _1025 - _2912;
    assign _3220 = { _8378,
                     _3219 };
    assign _3221 = _3220 < _2745;
    assign _3232 = _3221 ? _3231 : _3222;
    assign _3214 = _3126[7:7];
    assign _3213 = _3126[6:6];
    assign _3212 = _3126[5:5];
    assign _3211 = _3126[4:4];
    assign _3210 = _3126[3:3];
    assign _3209 = _3126[2:2];
    assign _3208 = _3126[1:1];
    assign _3207 = _3126[0:0];
    always @* begin
        case (_3203)
        0:
            _3215 <= _3207;
        1:
            _3215 <= _3208;
        2:
            _3215 <= _3209;
        3:
            _3215 <= _3210;
        4:
            _3215 <= _3211;
        5:
            _3215 <= _3212;
        6:
            _3215 <= _3213;
        default:
            _3215 <= _3214;
        endcase
    end
    assign _3206 = _47[2:2];
    assign _3203 = _8236 - _2912;
    assign _3204 = { _8378,
                     _3203 };
    assign _3205 = _3204 < _2745;
    assign _3216 = _3205 ? _3215 : _3206;
    assign _3198 = _3126[7:7];
    assign _3197 = _3126[6:6];
    assign _3196 = _3126[5:5];
    assign _3195 = _3126[4:4];
    assign _3194 = _3126[3:3];
    assign _3193 = _3126[2:2];
    assign _3192 = _3126[1:1];
    assign _3191 = _3126[0:0];
    always @* begin
        case (_3187)
        0:
            _3199 <= _3191;
        1:
            _3199 <= _3192;
        2:
            _3199 <= _3193;
        3:
            _3199 <= _3194;
        4:
            _3199 <= _3195;
        5:
            _3199 <= _3196;
        6:
            _3199 <= _3197;
        default:
            _3199 <= _3198;
        endcase
    end
    assign _3190 = _47[3:3];
    assign _3187 = _1337 - _2912;
    assign _3188 = { _8378,
                     _3187 };
    assign _3189 = _3188 < _2745;
    assign _3200 = _3189 ? _3199 : _3190;
    assign _3182 = _3126[7:7];
    assign _3181 = _3126[6:6];
    assign _3180 = _3126[5:5];
    assign _3179 = _3126[4:4];
    assign _3178 = _3126[3:3];
    assign _3177 = _3126[2:2];
    assign _3176 = _3126[1:1];
    assign _3175 = _3126[0:0];
    always @* begin
        case (_3171)
        0:
            _3183 <= _3175;
        1:
            _3183 <= _3176;
        2:
            _3183 <= _3177;
        3:
            _3183 <= _3178;
        4:
            _3183 <= _3179;
        5:
            _3183 <= _3180;
        6:
            _3183 <= _3181;
        default:
            _3183 <= _3182;
        endcase
    end
    assign _3174 = _47[4:4];
    assign _3171 = _8387 - _2912;
    assign _3172 = { _8378,
                     _3171 };
    assign _3173 = _3172 < _2745;
    assign _3184 = _3173 ? _3183 : _3174;
    assign _3166 = _3126[7:7];
    assign _3165 = _3126[6:6];
    assign _3164 = _3126[5:5];
    assign _3163 = _3126[4:4];
    assign _3162 = _3126[3:3];
    assign _3161 = _3126[2:2];
    assign _3160 = _3126[1:1];
    assign _3159 = _3126[0:0];
    always @* begin
        case (_3155)
        0:
            _3167 <= _3159;
        1:
            _3167 <= _3160;
        2:
            _3167 <= _3161;
        3:
            _3167 <= _3162;
        4:
            _3167 <= _3163;
        5:
            _3167 <= _3164;
        6:
            _3167 <= _3165;
        default:
            _3167 <= _3166;
        endcase
    end
    assign _3158 = _47[5:5];
    assign _3155 = _1075 - _2912;
    assign _3156 = { _8378,
                     _3155 };
    assign _3157 = _3156 < _2745;
    assign _3168 = _3157 ? _3167 : _3158;
    assign _3150 = _3126[7:7];
    assign _3149 = _3126[6:6];
    assign _3148 = _3126[5:5];
    assign _3147 = _3126[4:4];
    assign _3146 = _3126[3:3];
    assign _3145 = _3126[2:2];
    assign _3144 = _3126[1:1];
    assign _3143 = _3126[0:0];
    always @* begin
        case (_3139)
        0:
            _3151 <= _3143;
        1:
            _3151 <= _3144;
        2:
            _3151 <= _3145;
        3:
            _3151 <= _3146;
        4:
            _3151 <= _3147;
        5:
            _3151 <= _3148;
        6:
            _3151 <= _3149;
        default:
            _3151 <= _3150;
        endcase
    end
    assign _3142 = _47[6:6];
    assign _3139 = _1323 - _2912;
    assign _3140 = { _8378,
                     _3139 };
    assign _3141 = _3140 < _2745;
    assign _3152 = _3141 ? _3151 : _3142;
    assign _3134 = _3126[7:7];
    assign _3133 = _3126[6:6];
    assign _3132 = _3126[5:5];
    assign _3131 = _3126[4:4];
    assign _3130 = _3126[3:3];
    assign _3129 = _3126[2:2];
    assign _3128 = _3126[1:1];
    assign _3127 = _3126[0:0];
    always @* begin
        case (_3064)
        0:
            _3135 <= _3127;
        1:
            _3135 <= _3128;
        2:
            _3135 <= _3129;
        3:
            _3135 <= _3130;
        4:
            _3135 <= _3131;
        5:
            _3135 <= _3132;
        6:
            _3135 <= _3133;
        default:
            _3135 <= _3134;
        endcase
    end
    assign _3067 = _47[7:7];
    assign _3064 = _1148 - _2912;
    assign _3065 = { _8378,
                     _3064 };
    assign _3066 = _3065 < _2745;
    assign _3136 = _3066 ? _3135 : _3067;
    assign _3249 = { _3136,
                     _3152,
                     _3168,
                     _3184,
                     _3200,
                     _3216,
                     _3232,
                     _3248 };
    assign _3057 = _2944[7:7];
    assign _3056 = _2944[6:6];
    assign _3055 = _2944[5:5];
    assign _3054 = _2944[4:4];
    assign _3053 = _2944[3:3];
    assign _3052 = _2944[2:2];
    assign _3051 = _2944[1:1];
    assign _3050 = _2944[0:0];
    always @* begin
        case (_3046)
        0:
            _3058 <= _3050;
        1:
            _3058 <= _3051;
        2:
            _3058 <= _3052;
        3:
            _3058 <= _3053;
        4:
            _3058 <= _3054;
        5:
            _3058 <= _3055;
        6:
            _3058 <= _3056;
        default:
            _3058 <= _3057;
        endcase
    end
    assign _3049 = _47[0:0];
    assign _3046 = _773 - _2912;
    assign _3047 = { gnd,
                     _3046 };
    assign _3048 = _3047 < _2915;
    assign _3059 = _3048 ? _3058 : _3049;
    assign _3042 = _2944[7:7];
    assign _3041 = _2944[6:6];
    assign _3040 = _2944[5:5];
    assign _3039 = _2944[4:4];
    assign _3038 = _2944[3:3];
    assign _3037 = _2944[2:2];
    assign _3036 = _2944[1:1];
    assign _3035 = _2944[0:0];
    always @* begin
        case (_3031)
        0:
            _3043 <= _3035;
        1:
            _3043 <= _3036;
        2:
            _3043 <= _3037;
        3:
            _3043 <= _3038;
        4:
            _3043 <= _3039;
        5:
            _3043 <= _3040;
        6:
            _3043 <= _3041;
        default:
            _3043 <= _3042;
        endcase
    end
    assign _3034 = _47[1:1];
    assign _3031 = _1025 - _2912;
    assign _3032 = { gnd,
                     _3031 };
    assign _3033 = _3032 < _2915;
    assign _3044 = _3033 ? _3043 : _3034;
    assign _3027 = _2944[7:7];
    assign _3026 = _2944[6:6];
    assign _3025 = _2944[5:5];
    assign _3024 = _2944[4:4];
    assign _3023 = _2944[3:3];
    assign _3022 = _2944[2:2];
    assign _3021 = _2944[1:1];
    assign _3020 = _2944[0:0];
    always @* begin
        case (_3016)
        0:
            _3028 <= _3020;
        1:
            _3028 <= _3021;
        2:
            _3028 <= _3022;
        3:
            _3028 <= _3023;
        4:
            _3028 <= _3024;
        5:
            _3028 <= _3025;
        6:
            _3028 <= _3026;
        default:
            _3028 <= _3027;
        endcase
    end
    assign _3019 = _47[2:2];
    assign _3016 = _8236 - _2912;
    assign _3017 = { gnd,
                     _3016 };
    assign _3018 = _3017 < _2915;
    assign _3029 = _3018 ? _3028 : _3019;
    assign _3012 = _2944[7:7];
    assign _3011 = _2944[6:6];
    assign _3010 = _2944[5:5];
    assign _3009 = _2944[4:4];
    assign _3008 = _2944[3:3];
    assign _3007 = _2944[2:2];
    assign _3006 = _2944[1:1];
    assign _3005 = _2944[0:0];
    always @* begin
        case (_3001)
        0:
            _3013 <= _3005;
        1:
            _3013 <= _3006;
        2:
            _3013 <= _3007;
        3:
            _3013 <= _3008;
        4:
            _3013 <= _3009;
        5:
            _3013 <= _3010;
        6:
            _3013 <= _3011;
        default:
            _3013 <= _3012;
        endcase
    end
    assign _3004 = _47[3:3];
    assign _3001 = _1337 - _2912;
    assign _3002 = { gnd,
                     _3001 };
    assign _3003 = _3002 < _2915;
    assign _3014 = _3003 ? _3013 : _3004;
    assign _2997 = _2944[7:7];
    assign _2996 = _2944[6:6];
    assign _2995 = _2944[5:5];
    assign _2994 = _2944[4:4];
    assign _2993 = _2944[3:3];
    assign _2992 = _2944[2:2];
    assign _2991 = _2944[1:1];
    assign _2990 = _2944[0:0];
    always @* begin
        case (_2986)
        0:
            _2998 <= _2990;
        1:
            _2998 <= _2991;
        2:
            _2998 <= _2992;
        3:
            _2998 <= _2993;
        4:
            _2998 <= _2994;
        5:
            _2998 <= _2995;
        6:
            _2998 <= _2996;
        default:
            _2998 <= _2997;
        endcase
    end
    assign _2989 = _47[4:4];
    assign _2986 = _8387 - _2912;
    assign _2987 = { gnd,
                     _2986 };
    assign _2988 = _2987 < _2915;
    assign _2999 = _2988 ? _2998 : _2989;
    assign _2982 = _2944[7:7];
    assign _2981 = _2944[6:6];
    assign _2980 = _2944[5:5];
    assign _2979 = _2944[4:4];
    assign _2978 = _2944[3:3];
    assign _2977 = _2944[2:2];
    assign _2976 = _2944[1:1];
    assign _2975 = _2944[0:0];
    always @* begin
        case (_2971)
        0:
            _2983 <= _2975;
        1:
            _2983 <= _2976;
        2:
            _2983 <= _2977;
        3:
            _2983 <= _2978;
        4:
            _2983 <= _2979;
        5:
            _2983 <= _2980;
        6:
            _2983 <= _2981;
        default:
            _2983 <= _2982;
        endcase
    end
    assign _2974 = _47[5:5];
    assign _2971 = _1075 - _2912;
    assign _2972 = { gnd,
                     _2971 };
    assign _2973 = _2972 < _2915;
    assign _2984 = _2973 ? _2983 : _2974;
    assign _2967 = _2944[7:7];
    assign _2966 = _2944[6:6];
    assign _2965 = _2944[5:5];
    assign _2964 = _2944[4:4];
    assign _2963 = _2944[3:3];
    assign _2962 = _2944[2:2];
    assign _2961 = _2944[1:1];
    assign _2960 = _2944[0:0];
    always @* begin
        case (_2956)
        0:
            _2968 <= _2960;
        1:
            _2968 <= _2961;
        2:
            _2968 <= _2962;
        3:
            _2968 <= _2963;
        4:
            _2968 <= _2964;
        5:
            _2968 <= _2965;
        6:
            _2968 <= _2966;
        default:
            _2968 <= _2967;
        endcase
    end
    assign _2959 = _47[6:6];
    assign _2956 = _1323 - _2912;
    assign _2957 = { gnd,
                     _2956 };
    assign _2958 = _2957 < _2915;
    assign _2969 = _2958 ? _2968 : _2959;
    assign _2952 = _2944[7:7];
    assign _2951 = _2944[6:6];
    assign _2950 = _2944[5:5];
    assign _2949 = _2944[4:4];
    assign _2948 = _2944[3:3];
    assign _2947 = _2944[2:2];
    assign _2946 = _2944[1:1];
    assign _2945 = _2944[0:0];
    always @* begin
        case (_2913)
        0:
            _2953 <= _2945;
        1:
            _2953 <= _2946;
        2:
            _2953 <= _2947;
        3:
            _2953 <= _2948;
        4:
            _2953 <= _2949;
        5:
            _2953 <= _2950;
        6:
            _2953 <= _2951;
        default:
            _2953 <= _2952;
        endcase
    end
    assign _2917 = _47[7:7];
    assign _2915 = cfg_t1_out_cfg[7:4];
    assign _1878 = _987[7:0];
    assign _1873 = _980 == _1840;
    assign _1871 = _974 & _978;
    assign _1874 = _1871 & _1873;
    assign _1877 = _1874 & _1876;
    assign _1879 = _1877 ? _1878 : cfg_t1_out_cfg;
    assign _38 = _1879;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_out_cfg <= _677;
        else
            cfg_t1_out_cfg <= _38;
    end
    assign _2912 = cfg_t1_out_cfg[2:0];
    assign _2913 = _1148 - _2912;
    assign _2914 = { gnd,
                     _2913 };
    assign _2916 = _2914 < _2915;
    assign _2954 = _2916 ? _2953 : _2917;
    assign _3060 = { _2954,
                     _2969,
                     _2984,
                     _2999,
                     _3014,
                     _3029,
                     _3044,
                     _3059 };
    assign _2906 = _2793[7:7];
    assign _2905 = _2793[6:6];
    assign _2904 = _2793[5:5];
    assign _2903 = _2793[4:4];
    assign _2902 = _2793[3:3];
    assign _2901 = _2793[2:2];
    assign _2900 = _2793[1:1];
    assign _2899 = _2793[0:0];
    always @* begin
        case (_2895)
        0:
            _2907 <= _2899;
        1:
            _2907 <= _2900;
        2:
            _2907 <= _2901;
        3:
            _2907 <= _2902;
        4:
            _2907 <= _2903;
        5:
            _2907 <= _2904;
        6:
            _2907 <= _2905;
        default:
            _2907 <= _2906;
        endcase
    end
    assign _2898 = _47[0:0];
    assign _2895 = _773 - _2785;
    assign _2896 = { gnd,
                     _2895 };
    assign _2897 = _2896 < _2788;
    assign _2908 = _2897 ? _2907 : _2898;
    assign _2891 = _2793[7:7];
    assign _2890 = _2793[6:6];
    assign _2889 = _2793[5:5];
    assign _2888 = _2793[4:4];
    assign _2887 = _2793[3:3];
    assign _2886 = _2793[2:2];
    assign _2885 = _2793[1:1];
    assign _2884 = _2793[0:0];
    always @* begin
        case (_2880)
        0:
            _2892 <= _2884;
        1:
            _2892 <= _2885;
        2:
            _2892 <= _2886;
        3:
            _2892 <= _2887;
        4:
            _2892 <= _2888;
        5:
            _2892 <= _2889;
        6:
            _2892 <= _2890;
        default:
            _2892 <= _2891;
        endcase
    end
    assign _2883 = _47[1:1];
    assign _2880 = _1025 - _2785;
    assign _2881 = { gnd,
                     _2880 };
    assign _2882 = _2881 < _2788;
    assign _2893 = _2882 ? _2892 : _2883;
    assign _2876 = _2793[7:7];
    assign _2875 = _2793[6:6];
    assign _2874 = _2793[5:5];
    assign _2873 = _2793[4:4];
    assign _2872 = _2793[3:3];
    assign _2871 = _2793[2:2];
    assign _2870 = _2793[1:1];
    assign _2869 = _2793[0:0];
    always @* begin
        case (_2865)
        0:
            _2877 <= _2869;
        1:
            _2877 <= _2870;
        2:
            _2877 <= _2871;
        3:
            _2877 <= _2872;
        4:
            _2877 <= _2873;
        5:
            _2877 <= _2874;
        6:
            _2877 <= _2875;
        default:
            _2877 <= _2876;
        endcase
    end
    assign _2868 = _47[2:2];
    assign _2865 = _8236 - _2785;
    assign _2866 = { gnd,
                     _2865 };
    assign _2867 = _2866 < _2788;
    assign _2878 = _2867 ? _2877 : _2868;
    assign _2861 = _2793[7:7];
    assign _2860 = _2793[6:6];
    assign _2859 = _2793[5:5];
    assign _2858 = _2793[4:4];
    assign _2857 = _2793[3:3];
    assign _2856 = _2793[2:2];
    assign _2855 = _2793[1:1];
    assign _2854 = _2793[0:0];
    always @* begin
        case (_2850)
        0:
            _2862 <= _2854;
        1:
            _2862 <= _2855;
        2:
            _2862 <= _2856;
        3:
            _2862 <= _2857;
        4:
            _2862 <= _2858;
        5:
            _2862 <= _2859;
        6:
            _2862 <= _2860;
        default:
            _2862 <= _2861;
        endcase
    end
    assign _2853 = _47[3:3];
    assign _2850 = _1337 - _2785;
    assign _2851 = { gnd,
                     _2850 };
    assign _2852 = _2851 < _2788;
    assign _2863 = _2852 ? _2862 : _2853;
    assign _2846 = _2793[7:7];
    assign _2845 = _2793[6:6];
    assign _2844 = _2793[5:5];
    assign _2843 = _2793[4:4];
    assign _2842 = _2793[3:3];
    assign _2841 = _2793[2:2];
    assign _2840 = _2793[1:1];
    assign _2839 = _2793[0:0];
    always @* begin
        case (_2835)
        0:
            _2847 <= _2839;
        1:
            _2847 <= _2840;
        2:
            _2847 <= _2841;
        3:
            _2847 <= _2842;
        4:
            _2847 <= _2843;
        5:
            _2847 <= _2844;
        6:
            _2847 <= _2845;
        default:
            _2847 <= _2846;
        endcase
    end
    assign _2838 = _47[4:4];
    assign _2835 = _8387 - _2785;
    assign _2836 = { gnd,
                     _2835 };
    assign _2837 = _2836 < _2788;
    assign _2848 = _2837 ? _2847 : _2838;
    assign _2831 = _2793[7:7];
    assign _2830 = _2793[6:6];
    assign _2829 = _2793[5:5];
    assign _2828 = _2793[4:4];
    assign _2827 = _2793[3:3];
    assign _2826 = _2793[2:2];
    assign _2825 = _2793[1:1];
    assign _2824 = _2793[0:0];
    always @* begin
        case (_2820)
        0:
            _2832 <= _2824;
        1:
            _2832 <= _2825;
        2:
            _2832 <= _2826;
        3:
            _2832 <= _2827;
        4:
            _2832 <= _2828;
        5:
            _2832 <= _2829;
        6:
            _2832 <= _2830;
        default:
            _2832 <= _2831;
        endcase
    end
    assign _2823 = _47[5:5];
    assign _2820 = _1075 - _2785;
    assign _2821 = { gnd,
                     _2820 };
    assign _2822 = _2821 < _2788;
    assign _2833 = _2822 ? _2832 : _2823;
    assign _2816 = _2793[7:7];
    assign _2815 = _2793[6:6];
    assign _2814 = _2793[5:5];
    assign _2813 = _2793[4:4];
    assign _2812 = _2793[3:3];
    assign _2811 = _2793[2:2];
    assign _2810 = _2793[1:1];
    assign _2809 = _2793[0:0];
    always @* begin
        case (_2805)
        0:
            _2817 <= _2809;
        1:
            _2817 <= _2810;
        2:
            _2817 <= _2811;
        3:
            _2817 <= _2812;
        4:
            _2817 <= _2813;
        5:
            _2817 <= _2814;
        6:
            _2817 <= _2815;
        default:
            _2817 <= _2816;
        endcase
    end
    assign _2808 = _47[6:6];
    assign _2805 = _1323 - _2785;
    assign _2806 = { gnd,
                     _2805 };
    assign _2807 = _2806 < _2788;
    assign _2818 = _2807 ? _2817 : _2808;
    assign _2801 = _2793[7:7];
    assign _2800 = _2793[6:6];
    assign _2799 = _2793[5:5];
    assign _2798 = _2793[4:4];
    assign _2797 = _2793[3:3];
    assign _2796 = _2793[2:2];
    assign _2795 = _2793[1:1];
    assign _2794 = _2793[0:0];
    always @* begin
        case (_2786)
        0:
            _2802 <= _2794;
        1:
            _2802 <= _2795;
        2:
            _2802 <= _2796;
        3:
            _2802 <= _2797;
        4:
            _2802 <= _2798;
        5:
            _2802 <= _2799;
        6:
            _2802 <= _2800;
        default:
            _2802 <= _2801;
        endcase
    end
    assign _2790 = _47[7:7];
    assign _2788 = cfg_t1_set_cfg[7:4];
    assign _1885 = _987[7:0];
    assign _1882 = _980 == _1849;
    assign _1880 = _974 & _978;
    assign _1883 = _1880 & _1882;
    assign _1884 = _1883 & _1876;
    assign _1886 = _1884 ? _1885 : cfg_t1_set_cfg;
    assign _39 = _1886;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_set_cfg <= _677;
        else
            cfg_t1_set_cfg <= _39;
    end
    assign _2785 = cfg_t1_set_cfg[2:0];
    assign _2786 = _1148 - _2785;
    assign _2787 = { gnd,
                     _2786 };
    assign _2789 = _2787 < _2788;
    assign _2803 = _2789 ? _2802 : _2790;
    assign _2909 = { _2803,
                     _2818,
                     _2833,
                     _2848,
                     _2863,
                     _2878,
                     _2893,
                     _2908 };
    assign _2636 = _2509[7:7];
    assign _2635 = _2509[6:6];
    assign _2634 = _2509[5:5];
    assign _2633 = _2509[4:4];
    assign _2632 = _2509[3:3];
    assign _2631 = _2509[2:2];
    assign _2630 = _2509[1:1];
    assign _2629 = _2509[0:0];
    always @* begin
        case (_2623)
        0:
            _2637 <= _2629;
        1:
            _2637 <= _2630;
        2:
            _2637 <= _2631;
        3:
            _2637 <= _2632;
        4:
            _2637 <= _2633;
        5:
            _2637 <= _2634;
        6:
            _2637 <= _2635;
        default:
            _2637 <= _2636;
        endcase
    end
    assign _2628 = _2489[0:0];
    assign _2626 = { _8378,
                     _2086 };
    assign _2623 = _773 - _2082;
    assign _2624 = { gnd,
                     _2623 };
    assign _2627 = _2624 < _2626;
    assign _2638 = _2627 ? _2637 : _2628;
    assign _2619 = _2509[7:7];
    assign _2618 = _2509[6:6];
    assign _2617 = _2509[5:5];
    assign _2616 = _2509[4:4];
    assign _2615 = _2509[3:3];
    assign _2614 = _2509[2:2];
    assign _2613 = _2509[1:1];
    assign _2612 = _2509[0:0];
    always @* begin
        case (_2606)
        0:
            _2620 <= _2612;
        1:
            _2620 <= _2613;
        2:
            _2620 <= _2614;
        3:
            _2620 <= _2615;
        4:
            _2620 <= _2616;
        5:
            _2620 <= _2617;
        6:
            _2620 <= _2618;
        default:
            _2620 <= _2619;
        endcase
    end
    assign _2611 = _2489[1:1];
    assign _2609 = { _8378,
                     _2086 };
    assign _2606 = _1025 - _2082;
    assign _2607 = { gnd,
                     _2606 };
    assign _2610 = _2607 < _2609;
    assign _2621 = _2610 ? _2620 : _2611;
    assign _2602 = _2509[7:7];
    assign _2601 = _2509[6:6];
    assign _2600 = _2509[5:5];
    assign _2599 = _2509[4:4];
    assign _2598 = _2509[3:3];
    assign _2597 = _2509[2:2];
    assign _2596 = _2509[1:1];
    assign _2595 = _2509[0:0];
    always @* begin
        case (_2589)
        0:
            _2603 <= _2595;
        1:
            _2603 <= _2596;
        2:
            _2603 <= _2597;
        3:
            _2603 <= _2598;
        4:
            _2603 <= _2599;
        5:
            _2603 <= _2600;
        6:
            _2603 <= _2601;
        default:
            _2603 <= _2602;
        endcase
    end
    assign _2594 = _2489[2:2];
    assign _2592 = { _8378,
                     _2086 };
    assign _2589 = _8236 - _2082;
    assign _2590 = { gnd,
                     _2589 };
    assign _2593 = _2590 < _2592;
    assign _2604 = _2593 ? _2603 : _2594;
    assign _2585 = _2509[7:7];
    assign _2584 = _2509[6:6];
    assign _2583 = _2509[5:5];
    assign _2582 = _2509[4:4];
    assign _2581 = _2509[3:3];
    assign _2580 = _2509[2:2];
    assign _2579 = _2509[1:1];
    assign _2578 = _2509[0:0];
    always @* begin
        case (_2572)
        0:
            _2586 <= _2578;
        1:
            _2586 <= _2579;
        2:
            _2586 <= _2580;
        3:
            _2586 <= _2581;
        4:
            _2586 <= _2582;
        5:
            _2586 <= _2583;
        6:
            _2586 <= _2584;
        default:
            _2586 <= _2585;
        endcase
    end
    assign _2577 = _2489[3:3];
    assign _2575 = { _8378,
                     _2086 };
    assign _2572 = _1337 - _2082;
    assign _2573 = { gnd,
                     _2572 };
    assign _2576 = _2573 < _2575;
    assign _2587 = _2576 ? _2586 : _2577;
    assign _2568 = _2509[7:7];
    assign _2567 = _2509[6:6];
    assign _2566 = _2509[5:5];
    assign _2565 = _2509[4:4];
    assign _2564 = _2509[3:3];
    assign _2563 = _2509[2:2];
    assign _2562 = _2509[1:1];
    assign _2561 = _2509[0:0];
    always @* begin
        case (_2555)
        0:
            _2569 <= _2561;
        1:
            _2569 <= _2562;
        2:
            _2569 <= _2563;
        3:
            _2569 <= _2564;
        4:
            _2569 <= _2565;
        5:
            _2569 <= _2566;
        6:
            _2569 <= _2567;
        default:
            _2569 <= _2568;
        endcase
    end
    assign _2560 = _2489[4:4];
    assign _2558 = { _8378,
                     _2086 };
    assign _2555 = _8387 - _2082;
    assign _2556 = { gnd,
                     _2555 };
    assign _2559 = _2556 < _2558;
    assign _2570 = _2559 ? _2569 : _2560;
    assign _2551 = _2509[7:7];
    assign _2550 = _2509[6:6];
    assign _2549 = _2509[5:5];
    assign _2548 = _2509[4:4];
    assign _2547 = _2509[3:3];
    assign _2546 = _2509[2:2];
    assign _2545 = _2509[1:1];
    assign _2544 = _2509[0:0];
    always @* begin
        case (_2538)
        0:
            _2552 <= _2544;
        1:
            _2552 <= _2545;
        2:
            _2552 <= _2546;
        3:
            _2552 <= _2547;
        4:
            _2552 <= _2548;
        5:
            _2552 <= _2549;
        6:
            _2552 <= _2550;
        default:
            _2552 <= _2551;
        endcase
    end
    assign _2543 = _2489[5:5];
    assign _2541 = { _8378,
                     _2086 };
    assign _2538 = _1075 - _2082;
    assign _2539 = { gnd,
                     _2538 };
    assign _2542 = _2539 < _2541;
    assign _2553 = _2542 ? _2552 : _2543;
    assign _2534 = _2509[7:7];
    assign _2533 = _2509[6:6];
    assign _2532 = _2509[5:5];
    assign _2531 = _2509[4:4];
    assign _2530 = _2509[3:3];
    assign _2529 = _2509[2:2];
    assign _2528 = _2509[1:1];
    assign _2527 = _2509[0:0];
    always @* begin
        case (_2521)
        0:
            _2535 <= _2527;
        1:
            _2535 <= _2528;
        2:
            _2535 <= _2529;
        3:
            _2535 <= _2530;
        4:
            _2535 <= _2531;
        5:
            _2535 <= _2532;
        6:
            _2535 <= _2533;
        default:
            _2535 <= _2534;
        endcase
    end
    assign _2526 = _2489[6:6];
    assign _2524 = { _8378,
                     _2086 };
    assign _2521 = _1323 - _2082;
    assign _2522 = { gnd,
                     _2521 };
    assign _2525 = _2522 < _2524;
    assign _2536 = _2525 ? _2535 : _2526;
    assign _2517 = _2509[7:7];
    assign _2516 = _2509[6:6];
    assign _2515 = _2509[5:5];
    assign _2514 = _2509[4:4];
    assign _2513 = _2509[3:3];
    assign _2512 = _2509[2:2];
    assign _2511 = _2509[1:1];
    assign _2504 = _2502[3:2];
    assign _2505 = { _8378,
                     _2504 };
    assign _2500 = _2498[3:1];
    assign _2501 = { _968,
                     _2500 };
    assign _2498 = _238[12:9];
    assign _2497 = _2494[0:0];
    assign _2502 = _2497 ? _2501 : _2498;
    assign _2496 = _2494[1:1];
    assign _2506 = _2496 ? _2505 : _2502;
    assign _2493 = { gnd,
                     _2086 };
    assign _2494 = _8387 - _2493;
    assign _2495 = _2494[2:2];
    assign _2508 = _2495 ? _1021 : _2506;
    assign _2509 = { _1021,
                     _2508 };
    assign _2510 = _2509[0:0];
    always @* begin
        case (_2083)
        0:
            _2518 <= _2510;
        1:
            _2518 <= _2511;
        2:
            _2518 <= _2512;
        3:
            _2518 <= _2513;
        4:
            _2518 <= _2514;
        5:
            _2518 <= _2515;
        6:
            _2518 <= _2516;
        default:
            _2518 <= _2517;
        endcase
    end
    assign _2485 = _1414[7:7];
    assign _2484 = _1414[6:6];
    assign _2483 = _1414[5:5];
    assign _2482 = _1414[4:4];
    assign _2481 = _1414[3:3];
    assign _2480 = _1414[2:2];
    assign _2479 = _1414[1:1];
    assign _2478 = _1414[0:0];
    always @* begin
        case (_2474)
        0:
            _2486 <= _2478;
        1:
            _2486 <= _2479;
        2:
            _2486 <= _2480;
        3:
            _2486 <= _2481;
        4:
            _2486 <= _2482;
        5:
            _2486 <= _2483;
        6:
            _2486 <= _2484;
        default:
            _2486 <= _2485;
        endcase
    end
    assign _2477 = pin_out[0:0];
    assign _2474 = _773 - _2237;
    assign _2475 = { _8378,
                     _2474 };
    assign _2476 = _2475 < _1223;
    assign _2487 = _2476 ? _2486 : _2477;
    assign _2469 = _1414[7:7];
    assign _2468 = _1414[6:6];
    assign _2467 = _1414[5:5];
    assign _2466 = _1414[4:4];
    assign _2465 = _1414[3:3];
    assign _2464 = _1414[2:2];
    assign _2463 = _1414[1:1];
    assign _2462 = _1414[0:0];
    always @* begin
        case (_2458)
        0:
            _2470 <= _2462;
        1:
            _2470 <= _2463;
        2:
            _2470 <= _2464;
        3:
            _2470 <= _2465;
        4:
            _2470 <= _2466;
        5:
            _2470 <= _2467;
        6:
            _2470 <= _2468;
        default:
            _2470 <= _2469;
        endcase
    end
    assign _2461 = pin_out[1:1];
    assign _2458 = _1025 - _2237;
    assign _2459 = { _8378,
                     _2458 };
    assign _2460 = _2459 < _1223;
    assign _2471 = _2460 ? _2470 : _2461;
    assign _2453 = _1414[7:7];
    assign _2452 = _1414[6:6];
    assign _2451 = _1414[5:5];
    assign _2450 = _1414[4:4];
    assign _2449 = _1414[3:3];
    assign _2448 = _1414[2:2];
    assign _2447 = _1414[1:1];
    assign _2446 = _1414[0:0];
    always @* begin
        case (_2442)
        0:
            _2454 <= _2446;
        1:
            _2454 <= _2447;
        2:
            _2454 <= _2448;
        3:
            _2454 <= _2449;
        4:
            _2454 <= _2450;
        5:
            _2454 <= _2451;
        6:
            _2454 <= _2452;
        default:
            _2454 <= _2453;
        endcase
    end
    assign _2445 = pin_out[2:2];
    assign _2442 = _8236 - _2237;
    assign _2443 = { _8378,
                     _2442 };
    assign _2444 = _2443 < _1223;
    assign _2455 = _2444 ? _2454 : _2445;
    assign _2437 = _1414[7:7];
    assign _2436 = _1414[6:6];
    assign _2435 = _1414[5:5];
    assign _2434 = _1414[4:4];
    assign _2433 = _1414[3:3];
    assign _2432 = _1414[2:2];
    assign _2431 = _1414[1:1];
    assign _2430 = _1414[0:0];
    always @* begin
        case (_2426)
        0:
            _2438 <= _2430;
        1:
            _2438 <= _2431;
        2:
            _2438 <= _2432;
        3:
            _2438 <= _2433;
        4:
            _2438 <= _2434;
        5:
            _2438 <= _2435;
        6:
            _2438 <= _2436;
        default:
            _2438 <= _2437;
        endcase
    end
    assign _2429 = pin_out[3:3];
    assign _2426 = _1337 - _2237;
    assign _2427 = { _8378,
                     _2426 };
    assign _2428 = _2427 < _1223;
    assign _2439 = _2428 ? _2438 : _2429;
    assign _2421 = _1414[7:7];
    assign _2420 = _1414[6:6];
    assign _2419 = _1414[5:5];
    assign _2418 = _1414[4:4];
    assign _2417 = _1414[3:3];
    assign _2416 = _1414[2:2];
    assign _2415 = _1414[1:1];
    assign _2414 = _1414[0:0];
    always @* begin
        case (_2410)
        0:
            _2422 <= _2414;
        1:
            _2422 <= _2415;
        2:
            _2422 <= _2416;
        3:
            _2422 <= _2417;
        4:
            _2422 <= _2418;
        5:
            _2422 <= _2419;
        6:
            _2422 <= _2420;
        default:
            _2422 <= _2421;
        endcase
    end
    assign _2413 = pin_out[4:4];
    assign _2410 = _8387 - _2237;
    assign _2411 = { _8378,
                     _2410 };
    assign _2412 = _2411 < _1223;
    assign _2423 = _2412 ? _2422 : _2413;
    assign _2405 = _1414[7:7];
    assign _2404 = _1414[6:6];
    assign _2403 = _1414[5:5];
    assign _2402 = _1414[4:4];
    assign _2401 = _1414[3:3];
    assign _2400 = _1414[2:2];
    assign _2399 = _1414[1:1];
    assign _2398 = _1414[0:0];
    always @* begin
        case (_2394)
        0:
            _2406 <= _2398;
        1:
            _2406 <= _2399;
        2:
            _2406 <= _2400;
        3:
            _2406 <= _2401;
        4:
            _2406 <= _2402;
        5:
            _2406 <= _2403;
        6:
            _2406 <= _2404;
        default:
            _2406 <= _2405;
        endcase
    end
    assign _2397 = pin_out[5:5];
    assign _2394 = _1075 - _2237;
    assign _2395 = { _8378,
                     _2394 };
    assign _2396 = _2395 < _1223;
    assign _2407 = _2396 ? _2406 : _2397;
    assign _2389 = _1414[7:7];
    assign _2388 = _1414[6:6];
    assign _2387 = _1414[5:5];
    assign _2386 = _1414[4:4];
    assign _2385 = _1414[3:3];
    assign _2384 = _1414[2:2];
    assign _2383 = _1414[1:1];
    assign _2382 = _1414[0:0];
    always @* begin
        case (_2378)
        0:
            _2390 <= _2382;
        1:
            _2390 <= _2383;
        2:
            _2390 <= _2384;
        3:
            _2390 <= _2385;
        4:
            _2390 <= _2386;
        5:
            _2390 <= _2387;
        6:
            _2390 <= _2388;
        default:
            _2390 <= _2389;
        endcase
    end
    assign _2381 = pin_out[6:6];
    assign _2378 = _1323 - _2237;
    assign _2379 = { _8378,
                     _2378 };
    assign _2380 = _2379 < _1223;
    assign _2391 = _2380 ? _2390 : _2381;
    assign _2373 = _1414[7:7];
    assign _2372 = _1414[6:6];
    assign _2371 = _1414[5:5];
    assign _2370 = _1414[4:4];
    assign _2369 = _1414[3:3];
    assign _2368 = _1414[2:2];
    assign _2367 = _1414[1:1];
    assign _1410 = _1408[31:16];
    assign _1411 = { _419,
                     _1410 };
    assign _1406 = _1404[31:8];
    assign _1407 = { _922,
                     _1406 };
    assign _1402 = _1400[31:4];
    assign _1403 = { _1021,
                     _1402 };
    assign _1398 = _1396[31:2];
    assign _1399 = { _8378,
                     _1398 };
    assign _1394 = _1392[31:1];
    assign _1395 = { _968,
                     _1394 };
    assign _1392 = { _419,
                     t0_osr };
    assign _1390 = _1385[0:0];
    assign _1396 = _1390 ? _1395 : _1392;
    assign _1389 = _1385[1:1];
    assign _1400 = _1389 ? _1399 : _1396;
    assign _1388 = _1385[2:2];
    assign _1404 = _1388 ? _1403 : _1400;
    assign _1387 = _1385[3:3];
    assign _1408 = _1387 ? _1407 : _1404;
    assign _1384 = 5'b10000;
    assign _1385 = _1384 - _1223;
    assign _1386 = _1385[4:4];
    assign _1412 = _1386 ? _1411 : _1408;
    assign _1413 = _1412[15:0];
    assign _2047 = _2046[15:0];
    assign _2049 = { _2047,
                     _419 };
    assign _2043 = _2042[23:0];
    assign _2045 = { _2043,
                     _922 };
    assign _2039 = _2038[27:0];
    assign _2041 = { _2039,
                     _1021 };
    assign _2035 = _2034[29:0];
    assign _2037 = { _2035,
                     _8378 };
    assign _2031 = _2030[30:0];
    assign _2033 = { _2031,
                     _968 };
    assign _2030 = { _419,
                     t0_osr };
    assign _2028 = _1223[0:0];
    assign _2034 = _2028 ? _2033 : _2030;
    assign _2027 = _1223[1:1];
    assign _2038 = _2027 ? _2037 : _2034;
    assign _2026 = _1223[2:2];
    assign _2042 = _2026 ? _2041 : _2038;
    assign _2025 = _1223[3:3];
    assign _2046 = _2025 ? _2045 : _2042;
    assign _2024 = _1223[4:4];
    assign _2050 = _2024 ? _2049 : _2046;
    assign _2051 = _2050[15:0];
    assign _2020 = _2018[31:16];
    assign _2021 = { _419,
                     _2020 };
    assign _2016 = _2014[31:8];
    assign _2017 = { _922,
                     _2016 };
    assign _2012 = _2010[31:4];
    assign _2013 = { _1021,
                     _2012 };
    assign _2008 = _2006[31:2];
    assign _2009 = { _8378,
                     _2008 };
    assign _2004 = _2002[31:1];
    assign _2005 = { _968,
                     _2004 };
    assign _2002 = { _419,
                     t0_osr };
    assign _2000 = _1223[0:0];
    assign _2006 = _2000 ? _2005 : _2002;
    assign _1999 = _1223[1:1];
    assign _2010 = _1999 ? _2009 : _2006;
    assign _1998 = _1223[2:2];
    assign _2014 = _1998 ? _2013 : _2010;
    assign _1997 = _1223[3:3];
    assign _2018 = _1997 ? _2017 : _2014;
    assign _1996 = _1223[4:4];
    assign _2022 = _1996 ? _2021 : _2018;
    assign _2023 = _2022[15:0];
    assign _2052 = _1351 ? _2051 : _2023;
    assign _2053 = _1995 ? _1951 : _2052;
    assign _1978 = _1187 ? _1951 : _1952;
    assign _1959 = _1314 == _8387;
    assign _1975 = _1959 ? _1974 : _1952;
    assign _1976 = _1320 ? _1975 : _1952;
    assign _1957 = _1024 == _1075;
    assign _1977 = _1957 ? _1976 : _1952;
    assign _1956 = _1024 == _8387;
    assign _1979 = _1956 ? _1978 : _1977;
    assign _1954 = _1024 == _1337;
    assign _2054 = _1954 ? _2053 : _1979;
    assign _1948 = t0_tx_wr == _1240;
    assign _1949 = _1908 & _1948;
    always @(posedge _253) begin
        if (_251)
            t0_tx_mem_3 <= _419;
        else
            if (_1949)
                t0_tx_mem_3 <= _1926;
    end
    assign _1942 = t0_tx_wr == _341;
    assign _1943 = _1908 & _1942;
    always @(posedge _253) begin
        if (_251)
            t0_tx_mem_2 <= _419;
        else
            if (_1943)
                t0_tx_mem_2 <= _1926;
    end
    assign _1936 = t0_tx_wr == _338;
    assign _1937 = _1908 & _1936;
    always @(posedge _253) begin
        if (_251)
            t0_tx_mem_1 <= _419;
        else
            if (_1937)
                t0_tx_mem_1 <= _1926;
    end
    assign _1913 = t0_tx_wr + _338;
    assign _1914 = _1908 ? _1913 : t0_tx_wr;
    assign _40 = _1914;
    always @(posedge _253) begin
        if (_251)
            t0_tx_wr <= _8378;
        else
            t0_tx_wr <= _40;
    end
    assign _1930 = t0_tx_wr == _8378;
    assign _1931 = _1908 & _1930;
    assign _1926 = _1890 ? _169 : _987;
    always @(posedge _253) begin
        if (_251)
            t0_tx_mem_0 <= _419;
        else
            if (_1931)
                t0_tx_mem_0 <= _1926;
    end
    assign _1921 = t0_tx_rd + _338;
    assign _1922 = _1916 ? _1921 : t0_tx_rd;
    assign _41 = _1922;
    always @(posedge _253) begin
        if (_251)
            t0_tx_rd <= _8378;
        else
            t0_tx_rd <= _41;
    end
    always @* begin
        case (t0_tx_rd)
        0:
            _1951 <= t0_tx_mem_0;
        1:
            _1951 <= t0_tx_mem_1;
        2:
            _1951 <= t0_tx_mem_2;
        default:
            _1951 <= t0_tx_mem_3;
        endcase
    end
    assign _1952 = _1925 ? _1951 : t0_osr;
    assign _2055 = _1233 ? _2054 : _1952;
    assign _2056 = _1019 ? t0_osr : _2055;
    assign _2057 = _1013 ? t0_osr : _2056;
    assign _2059 = _1007 ? _419 : _2057;
    assign _42 = _2059;
    assign _43 = _42;
    always @(posedge _253) begin
        if (_251)
            t0_osr <= _419;
        else
            t0_osr <= _43;
    end
    assign _1383 = t0_osr & _1382;
    assign _1351 = cfg_t0_shift[0:0];
    assign _1414 = _1351 ? _1413 : _1383;
    assign _2366 = _1414[0:0];
    always @* begin
        case (_2362)
        0:
            _2374 <= _2366;
        1:
            _2374 <= _2367;
        2:
            _2374 <= _2368;
        3:
            _2374 <= _2369;
        4:
            _2374 <= _2370;
        5:
            _2374 <= _2371;
        6:
            _2374 <= _2372;
        default:
            _2374 <= _2373;
        endcase
    end
    assign _2365 = pin_out[7:7];
    assign _2362 = _1148 - _2237;
    assign _2363 = { _8378,
                     _2362 };
    assign _2364 = _2363 < _1223;
    assign _2375 = _2364 ? _2374 : _2365;
    assign _2488 = { _2375,
                     _2391,
                     _2407,
                     _2423,
                     _2439,
                     _2455,
                     _2471,
                     _2487 };
    assign _2355 = _1974[7:7];
    assign _2354 = _1974[6:6];
    assign _2353 = _1974[5:5];
    assign _2352 = _1974[4:4];
    assign _2351 = _1974[3:3];
    assign _2350 = _1974[2:2];
    assign _2349 = _1974[1:1];
    assign _2348 = _1974[0:0];
    always @* begin
        case (_2344)
        0:
            _2356 <= _2348;
        1:
            _2356 <= _2349;
        2:
            _2356 <= _2350;
        3:
            _2356 <= _2351;
        4:
            _2356 <= _2352;
        5:
            _2356 <= _2353;
        6:
            _2356 <= _2354;
        default:
            _2356 <= _2355;
        endcase
    end
    assign _2347 = pin_out[0:0];
    assign _2344 = _773 - _2237;
    assign _2345 = { gnd,
                     _2344 };
    assign _2346 = _2345 < _2240;
    assign _2357 = _2346 ? _2356 : _2347;
    assign _2340 = _1974[7:7];
    assign _2339 = _1974[6:6];
    assign _2338 = _1974[5:5];
    assign _2337 = _1974[4:4];
    assign _2336 = _1974[3:3];
    assign _2335 = _1974[2:2];
    assign _2334 = _1974[1:1];
    assign _2333 = _1974[0:0];
    always @* begin
        case (_2329)
        0:
            _2341 <= _2333;
        1:
            _2341 <= _2334;
        2:
            _2341 <= _2335;
        3:
            _2341 <= _2336;
        4:
            _2341 <= _2337;
        5:
            _2341 <= _2338;
        6:
            _2341 <= _2339;
        default:
            _2341 <= _2340;
        endcase
    end
    assign _2332 = pin_out[1:1];
    assign _2329 = _1025 - _2237;
    assign _2330 = { gnd,
                     _2329 };
    assign _2331 = _2330 < _2240;
    assign _2342 = _2331 ? _2341 : _2332;
    assign _2325 = _1974[7:7];
    assign _2324 = _1974[6:6];
    assign _2323 = _1974[5:5];
    assign _2322 = _1974[4:4];
    assign _2321 = _1974[3:3];
    assign _2320 = _1974[2:2];
    assign _2319 = _1974[1:1];
    assign _2318 = _1974[0:0];
    always @* begin
        case (_2314)
        0:
            _2326 <= _2318;
        1:
            _2326 <= _2319;
        2:
            _2326 <= _2320;
        3:
            _2326 <= _2321;
        4:
            _2326 <= _2322;
        5:
            _2326 <= _2323;
        6:
            _2326 <= _2324;
        default:
            _2326 <= _2325;
        endcase
    end
    assign _2317 = pin_out[2:2];
    assign _2314 = _8236 - _2237;
    assign _2315 = { gnd,
                     _2314 };
    assign _2316 = _2315 < _2240;
    assign _2327 = _2316 ? _2326 : _2317;
    assign _2310 = _1974[7:7];
    assign _2309 = _1974[6:6];
    assign _2308 = _1974[5:5];
    assign _2307 = _1974[4:4];
    assign _2306 = _1974[3:3];
    assign _2305 = _1974[2:2];
    assign _2304 = _1974[1:1];
    assign _2303 = _1974[0:0];
    always @* begin
        case (_2299)
        0:
            _2311 <= _2303;
        1:
            _2311 <= _2304;
        2:
            _2311 <= _2305;
        3:
            _2311 <= _2306;
        4:
            _2311 <= _2307;
        5:
            _2311 <= _2308;
        6:
            _2311 <= _2309;
        default:
            _2311 <= _2310;
        endcase
    end
    assign _2302 = pin_out[3:3];
    assign _2299 = _1337 - _2237;
    assign _2300 = { gnd,
                     _2299 };
    assign _2301 = _2300 < _2240;
    assign _2312 = _2301 ? _2311 : _2302;
    assign _2295 = _1974[7:7];
    assign _2294 = _1974[6:6];
    assign _2293 = _1974[5:5];
    assign _2292 = _1974[4:4];
    assign _2291 = _1974[3:3];
    assign _2290 = _1974[2:2];
    assign _2289 = _1974[1:1];
    assign _2288 = _1974[0:0];
    always @* begin
        case (_2284)
        0:
            _2296 <= _2288;
        1:
            _2296 <= _2289;
        2:
            _2296 <= _2290;
        3:
            _2296 <= _2291;
        4:
            _2296 <= _2292;
        5:
            _2296 <= _2293;
        6:
            _2296 <= _2294;
        default:
            _2296 <= _2295;
        endcase
    end
    assign _2287 = pin_out[4:4];
    assign _2284 = _8387 - _2237;
    assign _2285 = { gnd,
                     _2284 };
    assign _2286 = _2285 < _2240;
    assign _2297 = _2286 ? _2296 : _2287;
    assign _2280 = _1974[7:7];
    assign _2279 = _1974[6:6];
    assign _2278 = _1974[5:5];
    assign _2277 = _1974[4:4];
    assign _2276 = _1974[3:3];
    assign _2275 = _1974[2:2];
    assign _2274 = _1974[1:1];
    assign _2273 = _1974[0:0];
    always @* begin
        case (_2269)
        0:
            _2281 <= _2273;
        1:
            _2281 <= _2274;
        2:
            _2281 <= _2275;
        3:
            _2281 <= _2276;
        4:
            _2281 <= _2277;
        5:
            _2281 <= _2278;
        6:
            _2281 <= _2279;
        default:
            _2281 <= _2280;
        endcase
    end
    assign _2272 = pin_out[5:5];
    assign _2269 = _1075 - _2237;
    assign _2270 = { gnd,
                     _2269 };
    assign _2271 = _2270 < _2240;
    assign _2282 = _2271 ? _2281 : _2272;
    assign _2265 = _1974[7:7];
    assign _2264 = _1974[6:6];
    assign _2263 = _1974[5:5];
    assign _2262 = _1974[4:4];
    assign _2261 = _1974[3:3];
    assign _2260 = _1974[2:2];
    assign _2259 = _1974[1:1];
    assign _2258 = _1974[0:0];
    always @* begin
        case (_2254)
        0:
            _2266 <= _2258;
        1:
            _2266 <= _2259;
        2:
            _2266 <= _2260;
        3:
            _2266 <= _2261;
        4:
            _2266 <= _2262;
        5:
            _2266 <= _2263;
        6:
            _2266 <= _2264;
        default:
            _2266 <= _2265;
        endcase
    end
    assign _2257 = pin_out[6:6];
    assign _2254 = _1323 - _2237;
    assign _2255 = { gnd,
                     _2254 };
    assign _2256 = _2255 < _2240;
    assign _2267 = _2256 ? _2266 : _2257;
    assign _2250 = _1974[7:7];
    assign _2249 = _1974[6:6];
    assign _2248 = _1974[5:5];
    assign _2247 = _1974[4:4];
    assign _2246 = _1974[3:3];
    assign _2245 = _1974[2:2];
    assign _2244 = _1974[1:1];
    assign _2243 = _1974[0:0];
    always @* begin
        case (_2238)
        0:
            _2251 <= _2243;
        1:
            _2251 <= _2244;
        2:
            _2251 <= _2245;
        3:
            _2251 <= _2246;
        4:
            _2251 <= _2247;
        5:
            _2251 <= _2248;
        6:
            _2251 <= _2249;
        default:
            _2251 <= _2250;
        endcase
    end
    assign _2242 = pin_out[7:7];
    assign _2240 = cfg_t0_out_cfg[7:4];
    assign _2065 = _987[7:0];
    assign _2062 = _980 == _1856;
    assign _2060 = _974 & _978;
    assign _2063 = _2060 & _2062;
    assign _2064 = _2063 & _985;
    assign _2066 = _2064 ? _2065 : cfg_t0_out_cfg;
    assign _44 = _2066;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_out_cfg <= _677;
        else
            cfg_t0_out_cfg <= _44;
    end
    assign _2237 = cfg_t0_out_cfg[2:0];
    assign _2238 = _1148 - _2237;
    assign _2239 = { gnd,
                     _2238 };
    assign _2241 = _2239 < _2240;
    assign _2252 = _2241 ? _2251 : _2242;
    assign _2358 = { _2252,
                     _2267,
                     _2282,
                     _2297,
                     _2312,
                     _2327,
                     _2342,
                     _2357 };
    assign _2231 = _2118[7:7];
    assign _2230 = _2118[6:6];
    assign _2229 = _2118[5:5];
    assign _2228 = _2118[4:4];
    assign _2227 = _2118[3:3];
    assign _2226 = _2118[2:2];
    assign _2225 = _2118[1:1];
    assign _2224 = _2118[0:0];
    always @* begin
        case (_2220)
        0:
            _2232 <= _2224;
        1:
            _2232 <= _2225;
        2:
            _2232 <= _2226;
        3:
            _2232 <= _2227;
        4:
            _2232 <= _2228;
        5:
            _2232 <= _2229;
        6:
            _2232 <= _2230;
        default:
            _2232 <= _2231;
        endcase
    end
    assign _2223 = pin_out[0:0];
    assign _2220 = _773 - _2110;
    assign _2221 = { gnd,
                     _2220 };
    assign _2222 = _2221 < _2113;
    assign _2233 = _2222 ? _2232 : _2223;
    assign _2216 = _2118[7:7];
    assign _2215 = _2118[6:6];
    assign _2214 = _2118[5:5];
    assign _2213 = _2118[4:4];
    assign _2212 = _2118[3:3];
    assign _2211 = _2118[2:2];
    assign _2210 = _2118[1:1];
    assign _2209 = _2118[0:0];
    always @* begin
        case (_2205)
        0:
            _2217 <= _2209;
        1:
            _2217 <= _2210;
        2:
            _2217 <= _2211;
        3:
            _2217 <= _2212;
        4:
            _2217 <= _2213;
        5:
            _2217 <= _2214;
        6:
            _2217 <= _2215;
        default:
            _2217 <= _2216;
        endcase
    end
    assign _2208 = pin_out[1:1];
    assign _2205 = _1025 - _2110;
    assign _2206 = { gnd,
                     _2205 };
    assign _2207 = _2206 < _2113;
    assign _2218 = _2207 ? _2217 : _2208;
    assign _2201 = _2118[7:7];
    assign _2200 = _2118[6:6];
    assign _2199 = _2118[5:5];
    assign _2198 = _2118[4:4];
    assign _2197 = _2118[3:3];
    assign _2196 = _2118[2:2];
    assign _2195 = _2118[1:1];
    assign _2194 = _2118[0:0];
    always @* begin
        case (_2190)
        0:
            _2202 <= _2194;
        1:
            _2202 <= _2195;
        2:
            _2202 <= _2196;
        3:
            _2202 <= _2197;
        4:
            _2202 <= _2198;
        5:
            _2202 <= _2199;
        6:
            _2202 <= _2200;
        default:
            _2202 <= _2201;
        endcase
    end
    assign _2193 = pin_out[2:2];
    assign _2190 = _8236 - _2110;
    assign _2191 = { gnd,
                     _2190 };
    assign _2192 = _2191 < _2113;
    assign _2203 = _2192 ? _2202 : _2193;
    assign _2186 = _2118[7:7];
    assign _2185 = _2118[6:6];
    assign _2184 = _2118[5:5];
    assign _2183 = _2118[4:4];
    assign _2182 = _2118[3:3];
    assign _2181 = _2118[2:2];
    assign _2180 = _2118[1:1];
    assign _2179 = _2118[0:0];
    always @* begin
        case (_2175)
        0:
            _2187 <= _2179;
        1:
            _2187 <= _2180;
        2:
            _2187 <= _2181;
        3:
            _2187 <= _2182;
        4:
            _2187 <= _2183;
        5:
            _2187 <= _2184;
        6:
            _2187 <= _2185;
        default:
            _2187 <= _2186;
        endcase
    end
    assign _2178 = pin_out[3:3];
    assign _2175 = _1337 - _2110;
    assign _2176 = { gnd,
                     _2175 };
    assign _2177 = _2176 < _2113;
    assign _2188 = _2177 ? _2187 : _2178;
    assign _2171 = _2118[7:7];
    assign _2170 = _2118[6:6];
    assign _2169 = _2118[5:5];
    assign _2168 = _2118[4:4];
    assign _2167 = _2118[3:3];
    assign _2166 = _2118[2:2];
    assign _2165 = _2118[1:1];
    assign _2164 = _2118[0:0];
    always @* begin
        case (_2160)
        0:
            _2172 <= _2164;
        1:
            _2172 <= _2165;
        2:
            _2172 <= _2166;
        3:
            _2172 <= _2167;
        4:
            _2172 <= _2168;
        5:
            _2172 <= _2169;
        6:
            _2172 <= _2170;
        default:
            _2172 <= _2171;
        endcase
    end
    assign _2163 = pin_out[4:4];
    assign _2160 = _8387 - _2110;
    assign _2161 = { gnd,
                     _2160 };
    assign _2162 = _2161 < _2113;
    assign _2173 = _2162 ? _2172 : _2163;
    assign _2156 = _2118[7:7];
    assign _2155 = _2118[6:6];
    assign _2154 = _2118[5:5];
    assign _2153 = _2118[4:4];
    assign _2152 = _2118[3:3];
    assign _2151 = _2118[2:2];
    assign _2150 = _2118[1:1];
    assign _2149 = _2118[0:0];
    always @* begin
        case (_2145)
        0:
            _2157 <= _2149;
        1:
            _2157 <= _2150;
        2:
            _2157 <= _2151;
        3:
            _2157 <= _2152;
        4:
            _2157 <= _2153;
        5:
            _2157 <= _2154;
        6:
            _2157 <= _2155;
        default:
            _2157 <= _2156;
        endcase
    end
    assign _2148 = pin_out[5:5];
    assign _2145 = _1075 - _2110;
    assign _2146 = { gnd,
                     _2145 };
    assign _2147 = _2146 < _2113;
    assign _2158 = _2147 ? _2157 : _2148;
    assign _2141 = _2118[7:7];
    assign _2140 = _2118[6:6];
    assign _2139 = _2118[5:5];
    assign _2138 = _2118[4:4];
    assign _2137 = _2118[3:3];
    assign _2136 = _2118[2:2];
    assign _2135 = _2118[1:1];
    assign _2134 = _2118[0:0];
    always @* begin
        case (_2130)
        0:
            _2142 <= _2134;
        1:
            _2142 <= _2135;
        2:
            _2142 <= _2136;
        3:
            _2142 <= _2137;
        4:
            _2142 <= _2138;
        5:
            _2142 <= _2139;
        6:
            _2142 <= _2140;
        default:
            _2142 <= _2141;
        endcase
    end
    assign _2133 = pin_out[6:6];
    assign _2130 = _1323 - _2110;
    assign _2131 = { gnd,
                     _2130 };
    assign _2132 = _2131 < _2113;
    assign _2143 = _2132 ? _2142 : _2133;
    assign _2126 = _2118[7:7];
    assign _2125 = _2118[6:6];
    assign _2124 = _2118[5:5];
    assign _2123 = _2118[4:4];
    assign _2122 = _2118[3:3];
    assign _2121 = _2118[2:2];
    assign _2120 = _2118[1:1];
    assign _2119 = _2118[0:0];
    always @* begin
        case (_2111)
        0:
            _2127 <= _2119;
        1:
            _2127 <= _2120;
        2:
            _2127 <= _2121;
        3:
            _2127 <= _2122;
        4:
            _2127 <= _2123;
        5:
            _2127 <= _2124;
        6:
            _2127 <= _2125;
        default:
            _2127 <= _2126;
        endcase
    end
    assign _2115 = pin_out[7:7];
    assign _2113 = cfg_t0_set_cfg[7:4];
    assign _2072 = _987[7:0];
    assign _2069 = _980 == _1865;
    assign _2067 = _974 & _978;
    assign _2070 = _2067 & _2069;
    assign _2071 = _2070 & _985;
    assign _2073 = _2071 ? _2072 : cfg_t0_set_cfg;
    assign _45 = _2073;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_set_cfg <= _677;
        else
            cfg_t0_set_cfg <= _45;
    end
    assign _2110 = cfg_t0_set_cfg[2:0];
    assign _2111 = _1148 - _2110;
    assign _2112 = { gnd,
                     _2111 };
    assign _2114 = _2112 < _2113;
    assign _2128 = _2114 ? _2127 : _2115;
    assign _2234 = { _2128,
                     _2143,
                     _2158,
                     _2173,
                     _2188,
                     _2203,
                     _2218,
                     _2233 };
    assign _2107 = _1239 == _8378;
    assign _2104 = _1024 == _1323;
    assign _2105 = _1233 & _2104;
    assign _2108 = _2105 & _2107;
    assign _2235 = _2108 ? _2234 : pin_out;
    assign _2100 = _1314 == _8236;
    assign _2101 = _1320 & _2100;
    assign _2097 = _1024 == _1075;
    assign _2098 = _1233 & _2097;
    assign _2102 = _2098 & _2101;
    assign _2359 = _2102 ? _2358 : _2235;
    assign _2092 = _238[8:7];
    assign _2094 = _2092 == _8378;
    assign _2090 = _1024 == _1337;
    assign _2091 = _1233 & _2090;
    assign _2095 = _2091 & _2094;
    assign _2489 = _2095 ? _2488 : _2359;
    assign _2490 = _2489[7:7];
    assign _2086 = cfg_t0_sideset[5:4];
    assign _2087 = { _8378,
                     _2086 };
    assign _2079 = _987[5:0];
    assign _2075 = 7'b1001100;
    assign _2076 = _980 == _2075;
    assign _2074 = _974 & _978;
    assign _2077 = _2074 & _2076;
    assign _2078 = _2077 & _985;
    assign _2080 = _2078 ? _2079 : cfg_t0_sideset;
    assign _46 = _2080;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_sideset <= _908;
        else
            cfg_t0_sideset <= _46;
    end
    assign _2082 = cfg_t0_sideset[2:0];
    assign _2083 = _1148 - _2082;
    assign _2084 = { gnd,
                     _2083 };
    assign _2088 = _2084 < _2087;
    assign _2519 = _2088 ? _2518 : _2490;
    assign _2639 = { _2519,
                     _2536,
                     _2553,
                     _2570,
                     _2587,
                     _2604,
                     _2621,
                     _2638 };
    assign _2640 = _1019 ? pin_out : _2639;
    assign _2641 = _1013 ? pin_out : _2640;
    assign _2642 = _1007 ? pin_out : _2641;
    assign _47 = _2642;
    assign _2782 = _2780 == _8378;
    assign _2778 = _2677 == _1323;
    assign _2779 = _2755 & _2778;
    assign _2783 = _2779 & _2782;
    assign _2910 = _2783 ? _2909 : _47;
    assign _2774 = _2766 == _8236;
    assign _2775 = _2772 & _2774;
    assign _2764 = _2677 == _1075;
    assign _2765 = _2755 & _2764;
    assign _2776 = _2765 & _2775;
    assign _3061 = _2776 ? _3060 : _2910;
    assign _2759 = _189[8:7];
    assign _2761 = _2759 == _8378;
    assign _2757 = _2677 == _1337;
    assign _2758 = _2755 & _2757;
    assign _2762 = _2758 & _2761;
    assign _3250 = _2762 ? _3249 : _3061;
    assign _3251 = _3250[7:7];
    assign _2671 = { _8378,
                     _2670 };
    assign _2666 = cfg_t1_sideset[2:0];
    assign _2667 = _1148 - _2666;
    assign _2668 = { gnd,
                     _2667 };
    assign _2672 = _2668 < _2671;
    assign _3280 = _2672 ? _3279 : _3251;
    assign _3400 = { _3280,
                     _3297,
                     _3314,
                     _3331,
                     _3348,
                     _3365,
                     _3382,
                     _3399 };
    assign _3401 = _2664 ? _47 : _3400;
    assign _3402 = _2658 ? _47 : _3401;
    assign _3403 = _2652 ? _47 : _3402;
    assign _48 = _3403;
    assign _3543 = _3541 == _8378;
    assign _3539 = _3438 == _1323;
    assign _3540 = _3516 & _3539;
    assign _3544 = _3540 & _3543;
    assign _3671 = _3544 ? _3670 : _48;
    assign _3535 = _3527 == _8236;
    assign _3536 = _3533 & _3535;
    assign _3525 = _3438 == _1075;
    assign _3526 = _3516 & _3525;
    assign _3537 = _3526 & _3536;
    assign _3822 = _3537 ? _3821 : _3671;
    assign _3520 = _143[8:7];
    assign _3522 = _3520 == _8378;
    assign _3518 = _3438 == _1337;
    assign _3519 = _3516 & _3518;
    assign _3523 = _3519 & _3522;
    assign _4011 = _3523 ? _4010 : _3822;
    assign _4012 = _4011[7:7];
    assign _3432 = { _8378,
                     _3431 };
    assign _3427 = cfg_t2_sideset[2:0];
    assign _3428 = _1148 - _3427;
    assign _3429 = { gnd,
                     _3428 };
    assign _3433 = _3429 < _3432;
    assign _4041 = _3433 ? _4040 : _4012;
    assign _4161 = { _4041,
                     _4058,
                     _4075,
                     _4092,
                     _4109,
                     _4126,
                     _4143,
                     _4160 };
    assign _4162 = _3425 ? _48 : _4161;
    assign _4163 = _3419 ? _48 : _4162;
    assign _4164 = _3413 ? _48 : _4163;
    assign _49 = _4164;
    assign _7603 = _4289 == _8378;
    assign _7600 = _4205 == _1323;
    assign _7601 = _4283 & _7600;
    assign _7604 = _7601 & _7603;
    assign _7728 = _7604 ? _7727 : _49;
    assign _7596 = _4364 == _8236;
    assign _7597 = _4370 & _7596;
    assign _7593 = _4205 == _1075;
    assign _7594 = _4283 & _7593;
    assign _7598 = _7594 & _7597;
    assign _7852 = _7598 ? _7851 : _7728;
    assign _7588 = _219[8:7];
    assign _7590 = _7588 == _8378;
    assign _7586 = _4205 == _1337;
    assign _7587 = _4283 & _7586;
    assign _7591 = _7587 & _7590;
    assign _7982 = _7591 ? _7981 : _7852;
    assign _7983 = _7982[7:7];
    assign _7583 = { _8378,
                     _7542 };
    assign _7579 = cfg_t3_sideset[2:0];
    assign _7580 = _1148 - _7579;
    assign _7581 = { gnd,
                     _7580 };
    assign _7584 = _7581 < _7583;
    assign _8011 = _7584 ? _8010 : _7983;
    assign _8131 = { _8011,
                     _8028,
                     _8045,
                     _8062,
                     _8079,
                     _8096,
                     _8113,
                     _8130 };
    assign _7555 = t3_delay_left - _8300;
    assign _7549 = _7547[3:2];
    assign _7550 = { _8378,
                     _7549 };
    assign _7544 = _7542[0:0];
    assign _7547 = _7544 ? _8292 : _8291;
    assign _4170 = _987[5:0];
    assign _4166 = 7'b1011100;
    assign _4167 = _980 == _4166;
    assign _4165 = _974 & _978;
    assign _4168 = _4165 & _4167;
    assign _4169 = _4168 & _1844;
    assign _4171 = _4169 ? _4170 : cfg_t3_sideset;
    assign _50 = _4171;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_sideset <= _908;
        else
            cfg_t3_sideset <= _50;
    end
    assign _7542 = cfg_t3_sideset[5:4];
    assign _7543 = _7542[1:1];
    assign _7551 = _7543 ? _7550 : _7547;
    assign _7541 = _219[12:9];
    assign _7552 = _7541 & _7551;
    assign _4280 = _4279 & _783;
    assign _4245 = ~ _4237;
    assign _4244 = _4205 == _8387;
    assign _4246 = _4244 & _4245;
    assign _4247 = _4246 & _783;
    assign _4236 = _4205 == _8387;
    assign _4238 = _4236 & _4237;
    assign _4241 = _4238 & _4240;
    assign _4233 = ~ _4232;
    assign _4220 = ~ _4219;
    assign _7525 = _219[5:0];
    assign _4177 = _987[7:0];
    assign _4173 = 7'b1010001;
    assign _4174 = _980 == _4173;
    assign _4172 = _974 & _978;
    assign _4175 = _4172 & _4174;
    assign _4176 = _4175 & _1844;
    assign _4178 = _4176 ? _4177 : cfg_t3_start;
    assign _51 = _4178;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_start <= _922;
        else
            cfg_t3_start <= _51;
    end
    assign _4298 = cfg_t3_start[7:6];
    assign _4292 = _219[1:0];
    assign _4291 = _4289 == _1240;
    assign _4293 = _4291 ? _4292 : t3_page;
    assign _4288 = _4205 == _1323;
    assign _4294 = _4288 ? _4293 : t3_page;
    assign _4295 = _4283 ? _4294 : t3_page;
    assign _4296 = _4200 ? t3_page : _4295;
    assign _4297 = _4194 ? t3_page : _4296;
    assign _4299 = _4188 ? _4298 : _4297;
    assign _52 = _4299;
    assign _53 = _52;
    always @(posedge _253) begin
        if (_251)
            t3_page <= _8378;
        else
            t3_page <= _53;
    end
    assign _7526 = { t3_page,
                     _7525 };
    assign _4305 = _987[7:0];
    assign _4301 = 7'b1010110;
    assign _4302 = _980 == _4301;
    assign _4300 = _974 & _978;
    assign _4303 = _4300 & _4302;
    assign _4304 = _4303 & _1844;
    assign _4306 = _4304 ? _4305 : cfg_t3_timeout_vector;
    assign _54 = _4306;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_timeout_vector <= _922;
        else
            cfg_t3_timeout_vector <= _54;
    end
    assign _7524 = _4205 == _773;
    assign _7527 = _7524 ? _7526 : cfg_t3_timeout_vector;
    assign _7522 = t3_pc + _8269;
    assign _4315 = _4229 - _1264;
    assign _4316 = _4313 ? _4315 : t3_wait_count;
    assign _4317 = _4200 ? t3_wait_count : _4316;
    assign _4318 = _4194 ? t3_wait_count : _4317;
    assign _4320 = _4188 ? _419 : _4318;
    assign _55 = _4320;
    assign _56 = _55;
    always @(posedge _253) begin
        if (_251)
            t3_wait_count <= _419;
        else
            t3_wait_count <= _56;
    end
    assign _4322 = 7'b1011011;
    assign _4323 = _980 == _4322;
    assign _4321 = _974 & _978;
    assign _4324 = _4321 & _4323;
    assign _4325 = _4324 & _1844;
    assign _4326 = _4325 ? _987 : cfg_t3_timeout;
    assign _57 = _4326;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_timeout <= _419;
        else
            cfg_t3_timeout <= _57;
    end
    assign _4312 = ~ _4231;
    assign _4309 = ~ _4219;
    assign _4308 = _4205 == _1025;
    assign _4310 = _4308 & _4309;
    assign _4311 = _4310 & _4222;
    assign _4313 = _4311 & _4312;
    assign _4328 = _4313 ? _1277 : t3_waiting;
    assign _4330 = _4283 ? _968 : _4328;
    assign _4331 = _4200 ? t3_waiting : _4330;
    assign _4332 = _4194 ? t3_waiting : _4331;
    assign _4334 = _4188 ? _968 : _4332;
    assign _58 = _4334;
    assign _59 = _58;
    always @(posedge _253) begin
        if (_251)
            t3_waiting <= _968;
        else
            t3_waiting <= _59;
    end
    assign _4229 = t3_waiting ? t3_wait_count : cfg_t3_timeout;
    assign _4231 = _4229 == _419;
    assign _4222 = _219[4:4];
    assign _4232 = _4222 & _4231;
    assign _4218 = _219[8:8];
    assign _4216 = _1158[7:7];
    assign _4215 = _1158[6:6];
    assign _4214 = _1158[5:5];
    assign _4213 = _1158[4:4];
    assign _4212 = _1158[3:3];
    assign _4211 = _1158[2:2];
    assign _4210 = _1158[1:1];
    assign _4209 = _1158[0:0];
    assign _4208 = _219[7:5];
    always @* begin
        case (_4208)
        0:
            _4217 <= _4209;
        1:
            _4217 <= _4210;
        2:
            _4217 <= _4211;
        3:
            _4217 <= _4212;
        4:
            _4217 <= _4213;
        5:
            _4217 <= _4214;
        6:
            _4217 <= _4215;
        default:
            _4217 <= _4216;
        endcase
    end
    assign _4219 = _4217 == _4218;
    assign _7517 = ~ _4219;
    assign _7516 = _4205 == _1025;
    assign _7518 = _7516 & _7517;
    assign _7519 = _7518 & _4232;
    assign _7512 = t3_isr_count < cfg_t3_threshold;
    assign _7511 = t3_osr_count < cfg_t3_threshold;
    assign _7509 = t3_x == t3_y;
    assign _7510 = ~ _7509;
    assign _7506 = t3_y == _419;
    assign _7507 = ~ _7506;
    assign _7508 = ~ _7507;
    assign _7491 = t3_x - _1264;
    assign _7489 = _7455 == _8236;
    assign _7492 = _7489 ? _7491 : t3_x;
    assign _7485 = _7450 == _338;
    assign _7486 = _7485 ? _4464 : t3_x;
    assign _7480 = _4364 == _773;
    assign _7481 = _7480 ? _7276 : t3_x;
    assign _7482 = _4370 ? _7481 : t3_x;
    assign _7476 = _4289 == _338;
    assign _7477 = _7476 ? _7442 : t3_x;
    assign _7433 = _7421 | _7428;
    assign _7432 = _7421 & _7428;
    assign _7431 = _7421 ^ _7428;
    assign _7430 = _7421 - _7428;
    assign _7426 = _219[3:0];
    assign _7427 = { _898,
                     _7426 };
    assign _7423 = _219[3:2];
    always @* begin
        case (_7423)
        0:
            _7424 <= t3_x;
        1:
            _7424 <= t3_y;
        2:
            _7424 <= t3_isr;
        default:
            _7424 <= t3_osr;
        endcase
    end
    assign _7422 = _219[4:4];
    assign _7428 = _7422 ? _7427 : _7424;
    assign _7429 = _7421 + _7428;
    assign _7459 = t3_y - _1264;
    assign _7457 = _7455 == _8387;
    assign _7460 = _7457 ? _7459 : t3_y;
    assign _7450 = _219[8:7];
    assign _7452 = _7450 == _341;
    assign _7453 = _7452 ? _4464 : t3_y;
    assign _7268 = cfg_t3_shift[4:4];
    assign _7269 = { _7268,
                     _7268 };
    assign _7270 = { _7269,
                     _7269 };
    assign _7271 = { _7270,
                     _7270 };
    assign _7272 = { _7271,
                     _7271 };
    assign _7273 = { _7272,
                     _7272 };
    assign _4336 = 7'b1110011;
    assign _4337 = _980 == _4336;
    assign _4335 = _974 & _978;
    assign _4338 = _4335 & _4337;
    assign _4339 = _4338 & _1844;
    assign _4340 = _4339 ? _987 : cfg_t3_crc_init_lo;
    assign _60 = _4340;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_crc_init_lo <= _419;
        else
            cfg_t3_crc_init_lo <= _60;
    end
    assign _4342 = 7'b1110100;
    assign _4343 = _980 == _4342;
    assign _4341 = _974 & _978;
    assign _4344 = _4341 & _4343;
    assign _4345 = _4344 & _1844;
    assign _4346 = _4345 ? _987 : cfg_t3_crc_init_hi;
    assign _61 = _4346;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_crc_init_hi <= _419;
        else
            cfg_t3_crc_init_hi <= _61;
    end
    assign _4625 = { cfg_t3_crc_init_hi,
                     cfg_t3_crc_init_lo };
    assign _4622 = t3_crc[31:16];
    assign _4623 = { _419,
                     _4622 };
    assign _4624 = _4374 ? _4623 : _4619;
    assign _4626 = _4372 ? _4625 : _4624;
    assign _4627 = _4370 ? _4626 : _4619;
    assign _4620 = _4205 == _1075;
    assign _4628 = _4620 ? _4627 : _4619;
    assign _4608 = _4588[15:15];
    assign _4607 = _4588[14:14];
    assign _4606 = _4588[13:13];
    assign _4605 = _4588[12:12];
    assign _4604 = _4588[11:11];
    assign _4603 = _4588[10:10];
    assign _4602 = _4588[9:9];
    assign _4601 = _4588[8:8];
    assign _4600 = _4588[7:7];
    assign _4599 = _4588[6:6];
    assign _4598 = _4588[5:5];
    assign _4597 = _4588[4:4];
    assign _4596 = _4588[3:3];
    assign _4595 = _4588[2:2];
    assign _4594 = _4588[1:1];
    assign _4593 = _4588[0:0];
    assign _4591 = _4273 - _1540;
    assign _4592 = _4591[3:0];
    always @* begin
        case (_4592)
        0:
            _4609 <= _4593;
        1:
            _4609 <= _4594;
        2:
            _4609 <= _4595;
        3:
            _4609 <= _4596;
        4:
            _4609 <= _4597;
        5:
            _4609 <= _4598;
        6:
            _4609 <= _4599;
        7:
            _4609 <= _4600;
        8:
            _4609 <= _4601;
        9:
            _4609 <= _4602;
        10:
            _4609 <= _4603;
        11:
            _4609 <= _4604;
        12:
            _4609 <= _4605;
        13:
            _4609 <= _4606;
        14:
            _4609 <= _4607;
        default:
            _4609 <= _4608;
        endcase
    end
    assign _4587 = _4586 & _4432;
    assign _4460 = _4458[31:16];
    assign _4461 = { _419,
                     _4460 };
    assign _4456 = _4454[31:8];
    assign _4457 = { _922,
                     _4456 };
    assign _4452 = _4450[31:4];
    assign _4453 = { _1021,
                     _4452 };
    assign _4448 = _4446[31:2];
    assign _4449 = { _8378,
                     _4448 };
    assign _4444 = _4442[31:1];
    assign _4445 = { _968,
                     _4444 };
    assign _4442 = { _419,
                     t3_osr };
    assign _4440 = _4435[0:0];
    assign _4446 = _4440 ? _4445 : _4442;
    assign _4439 = _4435[1:1];
    assign _4450 = _4439 ? _4449 : _4446;
    assign _4438 = _4435[2:2];
    assign _4454 = _4438 ? _4453 : _4450;
    assign _4437 = _4435[3:3];
    assign _4458 = _4437 ? _4457 : _4454;
    assign _4435 = _1384 - _4273;
    assign _4436 = _4435[4:4];
    assign _4462 = _4436 ? _4461 : _4458;
    assign _4463 = _4462[15:0];
    assign _4433 = t3_osr & _4432;
    assign _4464 = _4401 ? _4463 : _4433;
    assign _4588 = _4386 ? _4587 : _4464;
    assign _4589 = _4588[0:0];
    assign _4403 = _4386 ? _4402 : _4401;
    assign _4610 = _4403 ? _4609 : _4589;
    assign _4400 = t3_crc[0:0];
    assign _4611 = _4400 ^ _4610;
    assign _4612 = { _4611,
                     _4611 };
    assign _4613 = { _4612,
                     _4612 };
    assign _4614 = { _4613,
                     _4613 };
    assign _4615 = { _4614,
                     _4614 };
    assign _4616 = { _4615,
                     _4615 };
    assign _4348 = 7'b1110001;
    assign _4349 = _980 == _4348;
    assign _4347 = _974 & _978;
    assign _4350 = _4347 & _4349;
    assign _4351 = _4350 & _1844;
    assign _4352 = _4351 ? _987 : cfg_t3_crc_poly_lo;
    assign _62 = _4352;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_crc_poly_lo <= _419;
        else
            cfg_t3_crc_poly_lo <= _62;
    end
    assign _4354 = 7'b1110010;
    assign _4355 = _980 == _4354;
    assign _4353 = _974 & _978;
    assign _4356 = _4353 & _4355;
    assign _4357 = _4356 & _1844;
    assign _4358 = _4357 ? _987 : cfg_t3_crc_poly_hi;
    assign _63 = _4358;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_crc_poly_hi <= _419;
        else
            cfg_t3_crc_poly_hi <= _63;
    end
    assign _4399 = { cfg_t3_crc_poly_hi,
                     cfg_t3_crc_poly_lo };
    assign _4617 = _4399 & _4616;
    assign _4397 = t3_crc[31:1];
    assign _4398 = { _968,
                     _4397 };
    assign _4618 = _4398 ^ _4617;
    assign _4390 = _4205 == _8236;
    assign _4388 = _4205 == _1337;
    assign _4386 = cfg_t3_shift[5:5];
    assign _4391 = _4386 ? _4390 : _4388;
    assign _4374 = _4367 == _1323;
    assign _4375 = _4374 ? gnd : t3_crc_run;
    assign _4372 = _4364 == _1323;
    assign _4377 = _4372 ? _1277 : _4375;
    assign _4378 = _4370 ? _4377 : t3_crc_run;
    assign _4363 = _4205 == _1075;
    assign _4379 = _4363 ? _4378 : t3_crc_run;
    assign _4380 = _4283 ? _4379 : t3_crc_run;
    assign _4381 = _4200 ? t3_crc_run : _4380;
    assign _4382 = _4194 ? t3_crc_run : _4381;
    assign _4384 = _4188 ? _1277 : _4382;
    assign _64 = _4384;
    assign _65 = _64;
    always @(posedge _253) begin
        if (_251)
            t3_crc_run <= _968;
        else
            t3_crc_run <= _65;
    end
    assign _4385 = _4283 & t3_crc_run;
    assign _4392 = _4385 & _4391;
    assign _4619 = _4392 ? _4618 : t3_crc;
    assign _4629 = _4283 ? _4628 : _4619;
    assign _4630 = _4200 ? t3_crc : _4629;
    assign _4631 = _4194 ? t3_crc : _4630;
    assign _4632 = _4188 ? _4625 : _4631;
    assign _66 = _4632;
    assign _67 = _66;
    always @(posedge _253) begin
        if (_251)
            t3_crc <= _1344;
        else
            t3_crc <= _67;
    end
    assign _7274 = t3_crc ^ _7273;
    assign _7275 = _7274[15:0];
    assign _7333 = _7332[15:0];
    assign _7335 = { _7333,
                     _419 };
    assign _7329 = _7328[23:0];
    assign _7331 = { _7329,
                     _922 };
    assign _7325 = _7324[27:0];
    assign _7327 = { _7325,
                     _1021 };
    assign _7321 = _7320[29:0];
    assign _7323 = { _7321,
                     _8378 };
    assign _7317 = _7316[30:0];
    assign _7319 = { _7317,
                     _968 };
    assign _7316 = { _419,
                     t3_osr };
    assign _7314 = _4273[0:0];
    assign _7320 = _7314 ? _7319 : _7316;
    assign _7313 = _4273[1:1];
    assign _7324 = _7313 ? _7323 : _7320;
    assign _7312 = _4273[2:2];
    assign _7328 = _7312 ? _7327 : _7324;
    assign _7311 = _4273[3:3];
    assign _7332 = _7311 ? _7331 : _7328;
    assign _7310 = _4273[4:4];
    assign _7336 = _7310 ? _7335 : _7332;
    assign _7337 = _7336[15:0];
    assign _7306 = _7304[31:16];
    assign _7307 = { _419,
                     _7306 };
    assign _7302 = _7300[31:8];
    assign _7303 = { _922,
                     _7302 };
    assign _7298 = _7296[31:4];
    assign _7299 = { _1021,
                     _7298 };
    assign _7294 = _7292[31:2];
    assign _7295 = { _8378,
                     _7294 };
    assign _7290 = _7288[31:1];
    assign _7291 = { _968,
                     _7290 };
    assign _7288 = { _419,
                     t3_osr };
    assign _7286 = _4273[0:0];
    assign _7292 = _7286 ? _7291 : _7288;
    assign _7285 = _4273[1:1];
    assign _7296 = _7285 ? _7295 : _7292;
    assign _7284 = _4273[2:2];
    assign _7300 = _7284 ? _7299 : _7296;
    assign _7283 = _4273[3:3];
    assign _7304 = _7283 ? _7303 : _7300;
    assign _7282 = _4273[4:4];
    assign _7308 = _7282 ? _7307 : _7304;
    assign _7309 = _7308[15:0];
    assign _4401 = cfg_t3_shift[0:0];
    assign _7338 = _4401 ? _7337 : _7309;
    assign _7339 = _4689 ? _7259 : _7338;
    assign _7280 = _4237 ? _7259 : _7260;
    assign _7264 = _4364 == _8387;
    assign _7277 = _7264 ? _7276 : _7260;
    assign _7278 = _4370 ? _7277 : _7260;
    assign _7263 = _4205 == _1075;
    assign _7279 = _7263 ? _7278 : _7260;
    assign _7262 = _4205 == _8387;
    assign _7281 = _7262 ? _7280 : _7279;
    assign _7261 = _4205 == _1337;
    assign _7340 = _7261 ? _7339 : _7281;
    assign _7256 = t3_tx_wr == _1240;
    assign _7257 = _4652 & _7256;
    always @(posedge _253) begin
        if (_251)
            t3_tx_mem_3 <= _419;
        else
            if (_7257)
                t3_tx_mem_3 <= _7234;
    end
    assign _7250 = t3_tx_wr == _341;
    assign _7251 = _4652 & _7250;
    always @(posedge _253) begin
        if (_251)
            t3_tx_mem_2 <= _419;
        else
            if (_7251)
                t3_tx_mem_2 <= _7234;
    end
    assign _7244 = t3_tx_wr == _338;
    assign _7245 = _4652 & _7244;
    always @(posedge _253) begin
        if (_251)
            t3_tx_mem_1 <= _419;
        else
            if (_7245)
                t3_tx_mem_1 <= _7234;
    end
    assign _4657 = t3_tx_wr + _338;
    assign _4658 = _4652 ? _4657 : t3_tx_wr;
    assign _68 = _4658;
    always @(posedge _253) begin
        if (_251)
            t3_tx_wr <= _8378;
        else
            t3_tx_wr <= _68;
    end
    assign _7238 = t3_tx_wr == _8378;
    assign _7239 = _4652 & _7238;
    assign _7234 = _4635 ? _169 : _987;
    always @(posedge _253) begin
        if (_251)
            t3_tx_mem_0 <= _419;
        else
            if (_7239)
                t3_tx_mem_0 <= _7234;
    end
    assign _4665 = t3_tx_rd + _338;
    assign _4666 = _4660 ? _4665 : t3_tx_rd;
    assign _69 = _4666;
    always @(posedge _253) begin
        if (_251)
            t3_tx_rd <= _8378;
        else
            t3_tx_rd <= _69;
    end
    always @* begin
        case (t3_tx_rd)
        0:
            _7259 <= t3_tx_mem_0;
        1:
            _7259 <= t3_tx_mem_1;
        2:
            _7259 <= t3_tx_mem_2;
        default:
            _7259 <= t3_tx_mem_3;
        endcase
    end
    assign _4659 = ~ _4240;
    assign _4671 = ~ _4240;
    assign _4668 = _4205 == _8387;
    assign _4669 = _4204 & _4668;
    assign _4670 = _4669 & _4237;
    assign _4672 = _4670 & _4671;
    assign _4690 = _4672 | _4689;
    assign _4693 = _4690 | _4692;
    assign _70 = _4693;
    assign _4660 = _70 & _4659;
    assign _7209 = { _8378,
                     _4660 };
    assign _4651 = ~ _4650;
    assign _4644 = _1887 == _1240;
    assign _4642 = _1896 == _338;
    assign _4645 = _4642 & _4644;
    assign _4646 = ~ _4645;
    assign _4638 = _980 == _5026;
    assign _4636 = _974 & _978;
    assign _4639 = _4636 & _4638;
    assign _4640 = _4639 & _1844;
    assign _4647 = _4640 & _4646;
    assign _4634 = _1887 == _1240;
    assign _4650 = t3_tx_level == _8387;
    assign _5042 = t1_tx_level == _8387;
    assign _1915 = ~ _1190;
    assign _1989 = _1987[4:0];
    assign _1986 = { gnd,
                     _1223 };
    assign _4708 = _1995 ? _1618 : _1991;
    assign _4705 = _1187 ? _1618 : _4695;
    assign _4699 = _1314 == _8387;
    assign _4701 = _4699 ? _1618 : _4695;
    assign _4702 = _1320 ? _4701 : _4695;
    assign _4698 = _1024 == _1075;
    assign _4703 = _4698 ? _4702 : _4695;
    assign _4697 = _1024 == _8387;
    assign _4706 = _4697 ? _4705 : _4703;
    assign _4696 = _1024 == _1337;
    assign _4709 = _4696 ? _4708 : _4706;
    assign _1924 = ~ _1190;
    assign _1206 = t0_osr_count < cfg_t0_threshold;
    assign _1207 = ~ _1206;
    assign _1200 = _1024 == _1337;
    assign _1202 = _1200 & _1201;
    assign _1208 = _1202 & _1207;
    assign _1923 = _1023 & _1208;
    assign _1925 = _1923 & _1924;
    assign _4695 = _1925 ? _1618 : t0_osr_count;
    assign _4710 = _1233 ? _4709 : _4695;
    assign _4711 = _1019 ? t0_osr_count : _4710;
    assign _4712 = _1013 ? t0_osr_count : _4711;
    assign _4713 = _1007 ? cfg_t0_threshold : _4712;
    assign _71 = _4713;
    assign _72 = _71;
    always @(posedge _253) begin
        if (_251)
            t0_osr_count <= _1618;
        else
            t0_osr_count <= _72;
    end
    assign _1985 = { gnd,
                     t0_osr_count };
    assign _1987 = _1985 + _1986;
    assign _1984 = 6'b010000;
    assign _1988 = _1984 < _1987;
    assign _1991 = _1988 ? _1384 : _1989;
    assign _1992 = _1991 < cfg_t0_threshold;
    assign _1993 = ~ _1992;
    assign _1201 = cfg_t0_shift[2:2];
    assign _1981 = _1024 == _1337;
    assign _1982 = _1233 & _1981;
    assign _1983 = _1982 & _1201;
    assign _1994 = _1983 & _1993;
    assign _1995 = _1994 & _1924;
    assign _1190 = t0_tx_level == _773;
    assign _4718 = ~ _1190;
    assign _4715 = _1024 == _8387;
    assign _4716 = _1023 & _4715;
    assign _4717 = _4716 & _1187;
    assign _4719 = _4717 & _4718;
    assign _4720 = _4719 | _1995;
    assign _4721 = _4720 | _1925;
    assign _73 = _4721;
    assign _1916 = _73 & _1915;
    assign _4726 = { _8378,
                     _1916 };
    assign _1907 = ~ _1906;
    assign _1900 = _1887 == _8378;
    assign _1898 = _1896 == _338;
    assign _1901 = _1898 & _1900;
    assign _1902 = ~ _1901;
    assign _1892 = 7'b1001000;
    assign _1893 = _980 == _1892;
    assign _1891 = _974 & _978;
    assign _1894 = _1891 & _1893;
    assign _1895 = _1894 & _985;
    assign _1903 = _1895 & _1902;
    assign _1889 = _1887 == _8378;
    assign _1890 = _200 & _1889;
    assign _1904 = _1890 | _1903;
    assign _1908 = _1904 & _1907;
    assign _4723 = { _8378,
                     _1908 };
    assign _4724 = t0_tx_level + _4723;
    assign _4727 = _4724 - _4726;
    assign _74 = _4727;
    always @(posedge _253) begin
        if (_251)
            t0_tx_level <= _773;
        else
            t0_tx_level <= _74;
    end
    assign _1906 = t0_tx_level == _8387;
    always @* begin
        case (_1887)
        0:
            _7202 <= _1906;
        1:
            _7202 <= _5042;
        2:
            _7202 <= _5777;
        default:
            _7202 <= _4650;
        endcase
    end
    assign _7203 = ~ _7202;
    assign _7198 = _1887 == _338;
    assign _7199 = _5037 & _7198;
    assign _7200 = ~ _7199;
    always @(posedge _253) begin
        if (_251)
            buf_wrote <= _968;
        else
            buf_wrote <= _167;
    end
    assign _7195 = ~ buf_wrote;
    assign _7179 = _987[9:0];
    assign _7177 = buf_ptr + _1823;
    assign _4734 = 7'b1101011;
    assign _4735 = _433 == _4734;
    assign _4731 = _432[7:7];
    assign _4732 = ~ _4731;
    assign _4733 = _4730 & _4732;
    assign _4736 = _4733 & _4735;
    assign _75 = _4736;
    assign _7174 = _75 & _6735;
    assign _7147 = { _8378,
                     _6441 };
    assign _741 = ~ _740;
    assign _7141 = _2755 & _2751;
    assign _7139 = ~ _740;
    assign _7137 = ~ _2709;
    assign _7135 = _2677 == _8387;
    assign _7111 = t1_delay_left - _8300;
    assign _7105 = _7103[3:2];
    assign _7106 = { _8378,
                     _7105 };
    assign _7100 = _2670[0:0];
    assign _7103 = _7100 ? _8292 : _8291;
    assign _4742 = _987[5:0];
    assign _4739 = _980 == _4166;
    assign _4737 = _974 & _978;
    assign _4740 = _4737 & _4739;
    assign _4741 = _4740 & _1876;
    assign _4743 = _4741 ? _4742 : cfg_t1_sideset;
    assign _76 = _4743;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_sideset <= _908;
        else
            cfg_t1_sideset <= _76;
    end
    assign _2670 = cfg_t1_sideset[5:4];
    assign _7099 = _2670[1:1];
    assign _7107 = _7099 ? _7106 : _7103;
    assign _3259 = _189[12:9];
    assign _7108 = _3259 & _7107;
    assign _2752 = _2751 & _740;
    assign _740 = t1_rx_level == _8387;
    assign _2717 = ~ _2709;
    assign _2716 = _2677 == _8387;
    assign _2718 = _2716 & _2717;
    assign _2719 = _2718 & _740;
    assign _2708 = _2677 == _8387;
    assign _2710 = _2708 & _2709;
    assign _2713 = _2710 & _2712;
    assign _2705 = ~ _2704;
    assign _2692 = ~ _2691;
    assign _7083 = _189[5:0];
    assign _4749 = _987[7:0];
    assign _4746 = _980 == _4173;
    assign _4744 = _974 & _978;
    assign _4747 = _4744 & _4746;
    assign _4748 = _4747 & _1876;
    assign _4750 = _4748 ? _4749 : cfg_t1_start;
    assign _77 = _4750;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_start <= _922;
        else
            cfg_t1_start <= _77;
    end
    assign _4764 = cfg_t1_start[7:6];
    assign _4758 = _189[1:0];
    assign _4757 = _2780 == _1240;
    assign _4759 = _4757 ? _4758 : t1_page;
    assign _4755 = _2677 == _1323;
    assign _4760 = _4755 ? _4759 : t1_page;
    assign _4761 = _2755 ? _4760 : t1_page;
    assign _4762 = _2664 ? t1_page : _4761;
    assign _4763 = _2658 ? t1_page : _4762;
    assign _4765 = _2652 ? _4764 : _4763;
    assign _78 = _4765;
    assign _79 = _78;
    always @(posedge _253) begin
        if (_251)
            t1_page <= _8378;
        else
            t1_page <= _79;
    end
    assign _7084 = { t1_page,
                     _7083 };
    assign _4771 = _987[7:0];
    assign _4768 = _980 == _4301;
    assign _4766 = _974 & _978;
    assign _4769 = _4766 & _4768;
    assign _4770 = _4769 & _1876;
    assign _4772 = _4770 ? _4771 : cfg_t1_timeout_vector;
    assign _80 = _4772;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_timeout_vector <= _922;
        else
            cfg_t1_timeout_vector <= _80;
    end
    assign _7082 = _2677 == _773;
    assign _7085 = _7082 ? _7084 : cfg_t1_timeout_vector;
    assign _7080 = t1_pc + _8269;
    assign _4781 = _2701 - _1264;
    assign _4782 = _4779 ? _4781 : t1_wait_count;
    assign _4783 = _2664 ? t1_wait_count : _4782;
    assign _4784 = _2658 ? t1_wait_count : _4783;
    assign _4786 = _2652 ? _419 : _4784;
    assign _81 = _4786;
    assign _82 = _81;
    always @(posedge _253) begin
        if (_251)
            t1_wait_count <= _419;
        else
            t1_wait_count <= _82;
    end
    assign _4789 = _980 == _4322;
    assign _4787 = _974 & _978;
    assign _4790 = _4787 & _4789;
    assign _4791 = _4790 & _1876;
    assign _4792 = _4791 ? _987 : cfg_t1_timeout;
    assign _83 = _4792;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_timeout <= _419;
        else
            cfg_t1_timeout <= _83;
    end
    assign _4778 = ~ _2703;
    assign _4775 = ~ _2691;
    assign _4774 = _2677 == _1025;
    assign _4776 = _4774 & _4775;
    assign _4777 = _4776 & _2694;
    assign _4779 = _4777 & _4778;
    assign _4794 = _4779 ? _1277 : t1_waiting;
    assign _4796 = _2755 ? _968 : _4794;
    assign _4797 = _2664 ? t1_waiting : _4796;
    assign _4798 = _2658 ? t1_waiting : _4797;
    assign _4800 = _2652 ? _968 : _4798;
    assign _84 = _4800;
    assign _85 = _84;
    always @(posedge _253) begin
        if (_251)
            t1_waiting <= _968;
        else
            t1_waiting <= _85;
    end
    assign _2701 = t1_waiting ? t1_wait_count : cfg_t1_timeout;
    assign _2703 = _2701 == _419;
    assign _2694 = _189[4:4];
    assign _2704 = _2694 & _2703;
    assign _2690 = _189[8:8];
    assign _2688 = _1158[7:7];
    assign _2687 = _1158[6:6];
    assign _2686 = _1158[5:5];
    assign _2685 = _1158[4:4];
    assign _2684 = _1158[3:3];
    assign _2683 = _1158[2:2];
    assign _2682 = _1158[1:1];
    assign _2681 = _1158[0:0];
    assign _2680 = _189[7:5];
    always @* begin
        case (_2680)
        0:
            _2689 <= _2681;
        1:
            _2689 <= _2682;
        2:
            _2689 <= _2683;
        3:
            _2689 <= _2684;
        4:
            _2689 <= _2685;
        5:
            _2689 <= _2686;
        6:
            _2689 <= _2687;
        default:
            _2689 <= _2688;
        endcase
    end
    assign _2691 = _2689 == _2690;
    assign _7075 = ~ _2691;
    assign _7074 = _2677 == _1025;
    assign _7076 = _7074 & _7075;
    assign _7077 = _7076 & _2704;
    assign _7070 = t1_isr_count < cfg_t1_threshold;
    assign _7069 = t1_osr_count < cfg_t1_threshold;
    assign _7067 = t1_x == t1_y;
    assign _7068 = ~ _7067;
    assign _7064 = t1_y == _419;
    assign _7065 = ~ _7064;
    assign _7066 = ~ _7065;
    assign _7049 = t1_x - _1264;
    assign _7047 = _7013 == _8236;
    assign _7050 = _7047 ? _7049 : t1_x;
    assign _7043 = _7008 == _338;
    assign _7044 = _7043 ? _3126 : t1_x;
    assign _7038 = _2766 == _773;
    assign _7039 = _7038 ? _2944 : t1_x;
    assign _7040 = _2772 ? _7039 : t1_x;
    assign _7034 = _2780 == _338;
    assign _7035 = _7034 ? _2793 : t1_x;
    assign _6994 = _6982 | _6989;
    assign _6993 = _6982 & _6989;
    assign _6992 = _6982 ^ _6989;
    assign _6991 = _6982 - _6989;
    assign _6987 = _189[3:0];
    assign _6988 = { _898,
                     _6987 };
    assign _6984 = _189[3:2];
    always @* begin
        case (_6984)
        0:
            _6985 <= t1_x;
        1:
            _6985 <= t1_y;
        2:
            _6985 <= t1_isr;
        default:
            _6985 <= t1_osr;
        endcase
    end
    assign _6983 = _189[4:4];
    assign _6989 = _6983 ? _6988 : _6985;
    assign _6990 = _6982 + _6989;
    assign _7017 = t1_y - _1264;
    assign _7015 = _7013 == _8387;
    assign _7018 = _7015 ? _7017 : t1_y;
    assign _7008 = _189[8:7];
    assign _7010 = _7008 == _341;
    assign _7011 = _7010 ? _3126 : t1_y;
    assign _2936 = cfg_t1_shift[4:4];
    assign _2937 = { _2936,
                     _2936 };
    assign _2938 = { _2937,
                     _2937 };
    assign _2939 = { _2938,
                     _2938 };
    assign _2940 = { _2939,
                     _2939 };
    assign _2941 = { _2940,
                     _2940 };
    assign _4803 = _980 == _4336;
    assign _4801 = _974 & _978;
    assign _4804 = _4801 & _4803;
    assign _4805 = _4804 & _1876;
    assign _4806 = _4805 ? _987 : cfg_t1_crc_init_lo;
    assign _86 = _4806;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_crc_init_lo <= _419;
        else
            cfg_t1_crc_init_lo <= _86;
    end
    assign _4809 = _980 == _4342;
    assign _4807 = _974 & _978;
    assign _4810 = _4807 & _4809;
    assign _4811 = _4810 & _1876;
    assign _4812 = _4811 ? _987 : cfg_t1_crc_init_hi;
    assign _87 = _4812;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_crc_init_hi <= _419;
        else
            cfg_t1_crc_init_hi <= _87;
    end
    assign _5013 = { cfg_t1_crc_init_hi,
                     cfg_t1_crc_init_lo };
    assign _5010 = t1_crc[31:16];
    assign _5011 = { _419,
                     _5010 };
    assign _5012 = _4833 ? _5011 : _5007;
    assign _5014 = _4831 ? _5013 : _5012;
    assign _5015 = _2772 ? _5014 : _5007;
    assign _5008 = _2677 == _1075;
    assign _5016 = _5008 ? _5015 : _5007;
    assign _4996 = _4976[15:15];
    assign _4995 = _4976[14:14];
    assign _4994 = _4976[13:13];
    assign _4993 = _4976[12:12];
    assign _4992 = _4976[11:11];
    assign _4991 = _4976[10:10];
    assign _4990 = _4976[9:9];
    assign _4989 = _4976[8:8];
    assign _4988 = _4976[7:7];
    assign _4987 = _4976[6:6];
    assign _4986 = _4976[5:5];
    assign _4985 = _4976[4:4];
    assign _4984 = _4976[3:3];
    assign _4983 = _4976[2:2];
    assign _4982 = _4976[1:1];
    assign _4981 = _4976[0:0];
    assign _4979 = _2745 - _1540;
    assign _4980 = _4979[3:0];
    always @* begin
        case (_4980)
        0:
            _4997 <= _4981;
        1:
            _4997 <= _4982;
        2:
            _4997 <= _4983;
        3:
            _4997 <= _4984;
        4:
            _4997 <= _4985;
        5:
            _4997 <= _4986;
        6:
            _4997 <= _4987;
        7:
            _4997 <= _4988;
        8:
            _4997 <= _4989;
        9:
            _4997 <= _4990;
        10:
            _4997 <= _4991;
        11:
            _4997 <= _4992;
        12:
            _4997 <= _4993;
        13:
            _4997 <= _4994;
        14:
            _4997 <= _4995;
        default:
            _4997 <= _4996;
        endcase
    end
    assign _4975 = _4974 & _3094;
    assign _3122 = _3120[31:16];
    assign _3123 = { _419,
                     _3122 };
    assign _3118 = _3116[31:8];
    assign _3119 = { _922,
                     _3118 };
    assign _3114 = _3112[31:4];
    assign _3115 = { _1021,
                     _3114 };
    assign _3110 = _3108[31:2];
    assign _3111 = { _8378,
                     _3110 };
    assign _3106 = _3104[31:1];
    assign _3107 = { _968,
                     _3106 };
    assign _3104 = { _419,
                     t1_osr };
    assign _3102 = _3097[0:0];
    assign _3108 = _3102 ? _3107 : _3104;
    assign _3101 = _3097[1:1];
    assign _3112 = _3101 ? _3111 : _3108;
    assign _3100 = _3097[2:2];
    assign _3116 = _3100 ? _3115 : _3112;
    assign _3099 = _3097[3:3];
    assign _3120 = _3099 ? _3119 : _3116;
    assign _3097 = _1384 - _2745;
    assign _3098 = _3097[4:4];
    assign _3124 = _3098 ? _3123 : _3120;
    assign _3125 = _3124[15:0];
    assign _3095 = t1_osr & _3094;
    assign _3126 = _3068 ? _3125 : _3095;
    assign _4976 = _4845 ? _4975 : _3126;
    assign _4977 = _4976[0:0];
    assign _4858 = _4845 ? _4857 : _3068;
    assign _4998 = _4858 ? _4997 : _4977;
    assign _4856 = t1_crc[0:0];
    assign _4999 = _4856 ^ _4998;
    assign _5000 = { _4999,
                     _4999 };
    assign _5001 = { _5000,
                     _5000 };
    assign _5002 = { _5001,
                     _5001 };
    assign _5003 = { _5002,
                     _5002 };
    assign _5004 = { _5003,
                     _5003 };
    assign _4815 = _980 == _4348;
    assign _4813 = _974 & _978;
    assign _4816 = _4813 & _4815;
    assign _4817 = _4816 & _1876;
    assign _4818 = _4817 ? _987 : cfg_t1_crc_poly_lo;
    assign _88 = _4818;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_crc_poly_lo <= _419;
        else
            cfg_t1_crc_poly_lo <= _88;
    end
    assign _4821 = _980 == _4354;
    assign _4819 = _974 & _978;
    assign _4822 = _4819 & _4821;
    assign _4823 = _4822 & _1876;
    assign _4824 = _4823 ? _987 : cfg_t1_crc_poly_hi;
    assign _89 = _4824;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_crc_poly_hi <= _419;
        else
            cfg_t1_crc_poly_hi <= _89;
    end
    assign _4855 = { cfg_t1_crc_poly_hi,
                     cfg_t1_crc_poly_lo };
    assign _5005 = _4855 & _5004;
    assign _4853 = t1_crc[31:1];
    assign _4854 = { _968,
                     _4853 };
    assign _5006 = _4854 ^ _5005;
    assign _4849 = _2677 == _8236;
    assign _4847 = _2677 == _1337;
    assign _4845 = cfg_t1_shift[5:5];
    assign _4850 = _4845 ? _4849 : _4847;
    assign _4833 = _2769 == _1323;
    assign _4834 = _4833 ? gnd : t1_crc_run;
    assign _4831 = _2766 == _1323;
    assign _4836 = _4831 ? _1277 : _4834;
    assign _4837 = _2772 ? _4836 : t1_crc_run;
    assign _4829 = _2677 == _1075;
    assign _4838 = _4829 ? _4837 : t1_crc_run;
    assign _4839 = _2755 ? _4838 : t1_crc_run;
    assign _4840 = _2664 ? t1_crc_run : _4839;
    assign _4841 = _2658 ? t1_crc_run : _4840;
    assign _4843 = _2652 ? _1277 : _4841;
    assign _90 = _4843;
    assign _91 = _90;
    always @(posedge _253) begin
        if (_251)
            t1_crc_run <= _968;
        else
            t1_crc_run <= _91;
    end
    assign _4844 = _2755 & t1_crc_run;
    assign _4851 = _4844 & _4850;
    assign _5007 = _4851 ? _5006 : t1_crc;
    assign _5017 = _2755 ? _5016 : _5007;
    assign _5018 = _2664 ? t1_crc : _5017;
    assign _5019 = _2658 ? t1_crc : _5018;
    assign _5020 = _2652 ? _5013 : _5019;
    assign _92 = _5020;
    assign _93 = _92;
    always @(posedge _253) begin
        if (_251)
            t1_crc <= _1344;
        else
            t1_crc <= _93;
    end
    assign _2942 = t1_crc ^ _2941;
    assign _2943 = _2942[15:0];
    assign _6894 = _6893[15:0];
    assign _6896 = { _6894,
                     _419 };
    assign _6890 = _6889[23:0];
    assign _6892 = { _6890,
                     _922 };
    assign _6886 = _6885[27:0];
    assign _6888 = { _6886,
                     _1021 };
    assign _6882 = _6881[29:0];
    assign _6884 = { _6882,
                     _8378 };
    assign _6878 = _6877[30:0];
    assign _6880 = { _6878,
                     _968 };
    assign _6877 = { _419,
                     t1_osr };
    assign _6875 = _2745[0:0];
    assign _6881 = _6875 ? _6880 : _6877;
    assign _6874 = _2745[1:1];
    assign _6885 = _6874 ? _6884 : _6881;
    assign _6873 = _2745[2:2];
    assign _6889 = _6873 ? _6888 : _6885;
    assign _6872 = _2745[3:3];
    assign _6893 = _6872 ? _6892 : _6889;
    assign _6871 = _2745[4:4];
    assign _6897 = _6871 ? _6896 : _6893;
    assign _6898 = _6897[15:0];
    assign _6867 = _6865[31:16];
    assign _6868 = { _419,
                     _6867 };
    assign _6863 = _6861[31:8];
    assign _6864 = { _922,
                     _6863 };
    assign _6859 = _6857[31:4];
    assign _6860 = { _1021,
                     _6859 };
    assign _6855 = _6853[31:2];
    assign _6856 = { _8378,
                     _6855 };
    assign _6851 = _6849[31:1];
    assign _6852 = { _968,
                     _6851 };
    assign _6849 = { _419,
                     t1_osr };
    assign _6847 = _2745[0:0];
    assign _6853 = _6847 ? _6852 : _6849;
    assign _6846 = _2745[1:1];
    assign _6857 = _6846 ? _6856 : _6853;
    assign _6845 = _2745[2:2];
    assign _6861 = _6845 ? _6860 : _6857;
    assign _6844 = _2745[3:3];
    assign _6865 = _6844 ? _6864 : _6861;
    assign _6843 = _2745[4:4];
    assign _6869 = _6843 ? _6868 : _6865;
    assign _6870 = _6869[15:0];
    assign _3068 = cfg_t1_shift[0:0];
    assign _6899 = _3068 ? _6898 : _6870;
    assign _6900 = _6770 ? _6832 : _6899;
    assign _6841 = _2709 ? _6832 : _6833;
    assign _6837 = _2766 == _8387;
    assign _6838 = _6837 ? _2944 : _6833;
    assign _6839 = _2772 ? _6838 : _6833;
    assign _6836 = _2677 == _1075;
    assign _6840 = _6836 ? _6839 : _6833;
    assign _6835 = _2677 == _8387;
    assign _6842 = _6835 ? _6841 : _6840;
    assign _6834 = _2677 == _1337;
    assign _6901 = _6834 ? _6900 : _6842;
    assign _6829 = t1_tx_wr == _1240;
    assign _6830 = _5044 & _6829;
    always @(posedge _253) begin
        if (_251)
            t1_tx_mem_3 <= _419;
        else
            if (_6830)
                t1_tx_mem_3 <= _6807;
    end
    assign _6823 = t1_tx_wr == _341;
    assign _6824 = _5044 & _6823;
    always @(posedge _253) begin
        if (_251)
            t1_tx_mem_2 <= _419;
        else
            if (_6824)
                t1_tx_mem_2 <= _6807;
    end
    assign _6817 = t1_tx_wr == _338;
    assign _6818 = _5044 & _6817;
    always @(posedge _253) begin
        if (_251)
            t1_tx_mem_1 <= _419;
        else
            if (_6818)
                t1_tx_mem_1 <= _6807;
    end
    assign _5049 = t1_tx_wr + _338;
    assign _5050 = _5044 ? _5049 : t1_tx_wr;
    assign _94 = _5050;
    always @(posedge _253) begin
        if (_251)
            t1_tx_wr <= _8378;
        else
            t1_tx_wr <= _94;
    end
    assign _6811 = t1_tx_wr == _8378;
    assign _6812 = _5044 & _6811;
    assign _95 = _550;
    assign _808 = t3_rx_wr == _1240;
    assign _809 = _785 & _808;
    always @(posedge _253) begin
        if (_251)
            t3_rx_mem_3 <= _419;
        else
            if (_809)
                t3_rx_mem_3 <= _97;
    end
    assign _802 = t3_rx_wr == _341;
    assign _803 = _785 & _802;
    always @(posedge _253) begin
        if (_251)
            t3_rx_mem_2 <= _419;
        else
            if (_803)
                t3_rx_mem_2 <= _97;
    end
    assign _796 = t3_rx_wr == _338;
    assign _797 = _785 & _796;
    always @(posedge _253) begin
        if (_251)
            t3_rx_mem_1 <= _419;
        else
            if (_797)
                t3_rx_mem_1 <= _97;
    end
    assign _5052 = t3_rx_wr + _338;
    assign _5053 = _785 ? _5052 : t3_rx_wr;
    assign _96 = _5053;
    always @(posedge _253) begin
        if (_251)
            t3_rx_wr <= _8378;
        else
            t3_rx_wr <= _96;
    end
    assign _790 = t3_rx_wr == _8378;
    assign _791 = _785 & _790;
    assign _5233 = _5232[15:0];
    assign _5235 = { _5233,
                     _419 };
    assign _5229 = _5228[23:0];
    assign _5231 = { _5229,
                     _922 };
    assign _5225 = _5224[27:0];
    assign _5227 = { _5225,
                     _1021 };
    assign _5221 = _5220[29:0];
    assign _5223 = { _5221,
                     _8378 };
    assign _5219 = 32'b11111111111111111111111111111110;
    assign _5218 = 32'b11111111111111111111111111111111;
    assign _5217 = _5125[0:0];
    assign _5220 = _5217 ? _5219 : _5218;
    assign _5216 = _5125[1:1];
    assign _5224 = _5216 ? _5223 : _5220;
    assign _5215 = _5125[2:2];
    assign _5228 = _5215 ? _5227 : _5224;
    assign _5214 = _5125[3:3];
    assign _5232 = _5214 ? _5231 : _5228;
    assign _5213 = _5125[4:4];
    assign _5236 = _5213 ? _5235 : _5232;
    assign _5237 = _5236[15:0];
    assign _5238 = ~ _5237;
    assign _5239 = _5190 & _5238;
    assign _5209 = _5207[31:16];
    assign _5210 = { _419,
                     _5209 };
    assign _5205 = _5203[31:8];
    assign _5206 = { _922,
                     _5205 };
    assign _5201 = _5199[31:4];
    assign _5202 = { _1021,
                     _5201 };
    assign _5197 = _5195[31:2];
    assign _5198 = { _8378,
                     _5197 };
    assign _5193 = _5191[31:1];
    assign _5194 = { _968,
                     _5193 };
    assign _5191 = { _419,
                     _5190 };
    assign _5131 = _5126[0:0];
    assign _5195 = _5131 ? _5194 : _5191;
    assign _5130 = _5126[1:1];
    assign _5199 = _5130 ? _5198 : _5195;
    assign _5129 = _5126[2:2];
    assign _5203 = _5129 ? _5202 : _5199;
    assign _5128 = _5126[3:3];
    assign _5207 = _5128 ? _5206 : _5203;
    assign _5126 = _1384 - _5125;
    assign _5127 = _5126[4:4];
    assign _5211 = _5127 ? _5210 : _5207;
    assign _5212 = _5211[15:0];
    assign _5240 = _4402 ? _5239 : _5212;
    assign _5109 = _5108[15:0];
    assign _5111 = { _5109,
                     _419 };
    assign _5105 = _5104[23:0];
    assign _5107 = { _5105,
                     _922 };
    assign _5101 = _5100[27:0];
    assign _5103 = { _5101,
                     _1021 };
    assign _5097 = _5096[29:0];
    assign _5099 = { _5097,
                     _8378 };
    assign _5093 = t3_isr_count[0:0];
    assign _5096 = _5093 ? _5219 : _5218;
    assign _5092 = t3_isr_count[1:1];
    assign _5100 = _5092 ? _5099 : _5096;
    assign _5091 = t3_isr_count[2:2];
    assign _5104 = _5091 ? _5103 : _5100;
    assign _5090 = t3_isr_count[3:3];
    assign _5108 = _5090 ? _5107 : _5104;
    assign _5089 = t3_isr_count[4:4];
    assign _5112 = _5089 ? _5111 : _5108;
    assign _5113 = _5112[15:0];
    assign _5114 = ~ _5113;
    assign _5115 = t3_isr & _5114;
    assign _5085 = _5083[31:16];
    assign _5086 = { _419,
                     _5085 };
    assign _5081 = _5079[31:8];
    assign _5082 = { _922,
                     _5081 };
    assign _5077 = _5075[31:4];
    assign _5078 = { _1021,
                     _5077 };
    assign _5073 = _5071[31:2];
    assign _5074 = { _8378,
                     _5073 };
    assign _5069 = _5067[31:1];
    assign _5070 = { _968,
                     _5069 };
    assign _5067 = { _419,
                     t3_isr };
    assign _5062 = _5057[0:0];
    assign _5071 = _5062 ? _5070 : _5067;
    assign _5061 = _5057[1:1];
    assign _5075 = _5061 ? _5074 : _5071;
    assign _5060 = _5057[2:2];
    assign _5079 = _5060 ? _5078 : _5075;
    assign _5059 = _5057[3:3];
    assign _5083 = _5059 ? _5082 : _5079;
    assign _5057 = _1384 - t3_isr_count;
    assign _5058 = _5057[4:4];
    assign _5087 = _5058 ? _5086 : _5083;
    assign _5088 = _5087[15:0];
    assign _5116 = _4402 ? _5115 : _5088;
    assign _5055 = _4205 == _8236;
    assign _5241 = _5055 ? _5240 : _5116;
    assign _97 = _5241;
    always @(posedge _253) begin
        if (_251)
            t3_rx_mem_0 <= _419;
        else
            if (_791)
                t3_rx_mem_0 <= _97;
    end
    assign _5286 = t3_rx_rd + _338;
    assign _5267 = t3_rx_level == _773;
    assign _5268 = ~ _5267;
    assign _5263 = _1887 == _1240;
    assign _5264 = _197 & _5263;
    assign _5258 = _1887 == _1240;
    assign _5256 = _1896 == _341;
    assign _5259 = _5256 & _5258;
    assign _5260 = ~ _5259;
    assign _5270 = { _8378,
                     _5269 };
    assign _784 = ~ _783;
    assign _5249 = _4283 & _4279;
    assign _783 = t3_rx_level == _8387;
    assign _5247 = ~ _783;
    assign _5245 = ~ _4237;
    assign _5243 = _4205 == _8387;
    assign _5244 = _4204 & _5243;
    assign _5246 = _5244 & _5245;
    assign _5248 = _5246 & _5247;
    assign _5250 = _5248 | _5249;
    assign _98 = _5250;
    assign _785 = _98 & _784;
    assign _5252 = { _8378,
                     _785 };
    assign _5253 = t3_rx_level + _5252;
    assign _5271 = _5253 - _5270;
    assign _99 = _5271;
    always @(posedge _253) begin
        if (_251)
            t3_rx_level <= _773;
        else
            t3_rx_level <= _99;
    end
    assign _5282 = t3_rx_level == _773;
    assign _5283 = ~ _5282;
    assign _5279 = cfg_pair == _1277;
    assign _5275 = 7'b1011001;
    assign _5276 = _433 == _5275;
    assign _5272 = _432[7:7];
    assign _5273 = ~ _5272;
    assign _5274 = _4730 & _5273;
    assign _5277 = _5274 & _5276;
    assign _5280 = _5277 & _5279;
    assign _5284 = _5280 & _5283;
    assign _100 = _5284;
    assign _5261 = _100 & _5260;
    assign _5265 = _5261 | _5264;
    assign _5269 = _5265 & _5268;
    assign _5287 = _5269 ? _5286 : t3_rx_rd;
    assign _101 = _5287;
    always @(posedge _253) begin
        if (_251)
            t3_rx_rd <= _8378;
        else
            t3_rx_rd <= _101;
    end
    always @* begin
        case (t3_rx_rd)
        0:
            _811 <= t3_rx_mem_0;
        1:
            _811 <= t3_rx_mem_1;
        2:
            _811 <= t3_rx_mem_2;
        default:
            _811 <= t3_rx_mem_3;
        endcase
    end
    assign _590 = t2_rx_wr == _1240;
    assign _591 = _567 & _590;
    always @(posedge _253) begin
        if (_251)
            t2_rx_mem_3 <= _419;
        else
            if (_591)
                t2_rx_mem_3 <= _103;
    end
    assign _584 = t2_rx_wr == _341;
    assign _585 = _567 & _584;
    always @(posedge _253) begin
        if (_251)
            t2_rx_mem_2 <= _419;
        else
            if (_585)
                t2_rx_mem_2 <= _103;
    end
    assign _578 = t2_rx_wr == _338;
    assign _579 = _567 & _578;
    always @(posedge _253) begin
        if (_251)
            t2_rx_mem_1 <= _419;
        else
            if (_579)
                t2_rx_mem_1 <= _103;
    end
    assign _5289 = t2_rx_wr + _338;
    assign _5290 = _567 ? _5289 : t2_rx_wr;
    assign _102 = _5290;
    always @(posedge _253) begin
        if (_251)
            t2_rx_wr <= _8378;
        else
            t2_rx_wr <= _102;
    end
    assign _572 = t2_rx_wr == _8378;
    assign _573 = _567 & _572;
    assign _5584 = _5583[15:0];
    assign _5586 = { _5584,
                     _419 };
    assign _5580 = _5579[23:0];
    assign _5582 = { _5580,
                     _922 };
    assign _5576 = _5575[27:0];
    assign _5578 = { _5576,
                     _1021 };
    assign _5572 = _5571[29:0];
    assign _5574 = { _5572,
                     _8378 };
    assign _5568 = _5360[0:0];
    assign _5571 = _5568 ? _5219 : _5218;
    assign _5567 = _5360[1:1];
    assign _5575 = _5567 ? _5574 : _5571;
    assign _5566 = _5360[2:2];
    assign _5579 = _5566 ? _5578 : _5575;
    assign _5565 = _5360[3:3];
    assign _5583 = _5565 ? _5582 : _5579;
    assign _5564 = _5360[4:4];
    assign _5587 = _5564 ? _5586 : _5583;
    assign _5588 = _5587[15:0];
    assign _5589 = ~ _5588;
    assign _5590 = _5541 & _5589;
    assign _5560 = _5558[31:16];
    assign _5561 = { _419,
                     _5560 };
    assign _5556 = _5554[31:8];
    assign _5557 = { _922,
                     _5556 };
    assign _5552 = _5550[31:4];
    assign _5553 = { _1021,
                     _5552 };
    assign _5548 = _5546[31:2];
    assign _5549 = { _8378,
                     _5548 };
    assign _5544 = _5542[31:1];
    assign _5545 = { _968,
                     _5544 };
    assign _5542 = { _419,
                     _5541 };
    assign _5366 = _5361[0:0];
    assign _5546 = _5366 ? _5545 : _5542;
    assign _5365 = _5361[1:1];
    assign _5550 = _5365 ? _5549 : _5546;
    assign _5364 = _5361[2:2];
    assign _5554 = _5364 ? _5553 : _5550;
    assign _5363 = _5361[3:3];
    assign _5558 = _5363 ? _5557 : _5554;
    assign _5361 = _1384 - _5360;
    assign _5362 = _5361[4:4];
    assign _5562 = _5362 ? _5561 : _5558;
    assign _5563 = _5562[15:0];
    assign _5591 = _5293 ? _5590 : _5563;
    assign _5344 = _5343[15:0];
    assign _5346 = { _5344,
                     _419 };
    assign _5340 = _5339[23:0];
    assign _5342 = { _5340,
                     _922 };
    assign _5336 = _5335[27:0];
    assign _5338 = { _5336,
                     _1021 };
    assign _5332 = _5331[29:0];
    assign _5334 = { _5332,
                     _8378 };
    assign _5328 = t2_isr_count[0:0];
    assign _5331 = _5328 ? _5219 : _5218;
    assign _5327 = t2_isr_count[1:1];
    assign _5335 = _5327 ? _5334 : _5331;
    assign _5326 = t2_isr_count[2:2];
    assign _5339 = _5326 ? _5338 : _5335;
    assign _5325 = t2_isr_count[3:3];
    assign _5343 = _5325 ? _5342 : _5339;
    assign _5324 = t2_isr_count[4:4];
    assign _5347 = _5324 ? _5346 : _5343;
    assign _5348 = _5347[15:0];
    assign _5349 = ~ _5348;
    assign _5350 = t2_isr & _5349;
    assign _5320 = _5318[31:16];
    assign _5321 = { _419,
                     _5320 };
    assign _5316 = _5314[31:8];
    assign _5317 = { _922,
                     _5316 };
    assign _5312 = _5310[31:4];
    assign _5313 = { _1021,
                     _5312 };
    assign _5308 = _5306[31:2];
    assign _5309 = { _8378,
                     _5308 };
    assign _5304 = _5302[31:1];
    assign _5305 = { _968,
                     _5304 };
    assign _5302 = { _419,
                     t2_isr };
    assign _5300 = _5295[0:0];
    assign _5306 = _5300 ? _5305 : _5302;
    assign _5299 = _5295[1:1];
    assign _5310 = _5299 ? _5309 : _5306;
    assign _5298 = _5295[2:2];
    assign _5314 = _5298 ? _5313 : _5310;
    assign _5297 = _5295[3:3];
    assign _5318 = _5297 ? _5317 : _5314;
    assign _5295 = _1384 - t2_isr_count;
    assign _5296 = _5295[4:4];
    assign _5322 = _5296 ? _5321 : _5318;
    assign _5323 = _5322[15:0];
    assign _5351 = _5293 ? _5350 : _5323;
    assign _5292 = _3438 == _8236;
    assign _5592 = _5292 ? _5591 : _5351;
    assign _103 = _5592;
    always @(posedge _253) begin
        if (_251)
            t2_rx_mem_0 <= _419;
        else
            if (_573)
                t2_rx_mem_0 <= _103;
    end
    assign _6224 = t2_rx_rd + _338;
    assign _6205 = t2_rx_level == _773;
    assign _6206 = ~ _6205;
    assign _6201 = _1887 == _341;
    assign _6202 = _197 & _6201;
    assign _6196 = _1887 == _341;
    assign _6194 = _1896 == _341;
    assign _6197 = _6194 & _6196;
    assign _6198 = ~ _6197;
    assign _6208 = { _8378,
                     _6207 };
    assign _566 = ~ _565;
    assign _6187 = _3516 & _3512;
    assign _6185 = ~ _565;
    assign _6183 = ~ _3470;
    assign _6181 = _3438 == _8387;
    assign _6157 = t2_delay_left - _8300;
    assign _6151 = _6149[3:2];
    assign _6152 = { _8378,
                     _6151 };
    assign _6146 = _3431[0:0];
    assign _6149 = _6146 ? _8292 : _8291;
    assign _5598 = _987[5:0];
    assign _5595 = _980 == _2075;
    assign _5593 = _974 & _978;
    assign _5596 = _5593 & _5595;
    assign _5597 = _5596 & _1860;
    assign _5599 = _5597 ? _5598 : cfg_t2_sideset;
    assign _104 = _5599;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_sideset <= _908;
        else
            cfg_t2_sideset <= _104;
    end
    assign _3431 = cfg_t2_sideset[5:4];
    assign _6145 = _3431[1:1];
    assign _6153 = _6145 ? _6152 : _6149;
    assign _4020 = _143[12:9];
    assign _6154 = _4020 & _6153;
    assign _3513 = _3512 & _565;
    assign _565 = t2_rx_level == _8387;
    assign _3478 = ~ _3470;
    assign _3477 = _3438 == _8387;
    assign _3479 = _3477 & _3478;
    assign _3480 = _3479 & _565;
    assign _3469 = _3438 == _8387;
    assign _3471 = _3469 & _3470;
    assign _3474 = _3471 & _3473;
    assign _3466 = ~ _3465;
    assign _3453 = ~ _3452;
    assign _6136 = _980[5:0];
    assign _6135 = cfg_load[1:0];
    assign _6137 = { _6135,
                     _6136 };
    assign _6126 = _143[5:0];
    assign _5605 = _987[7:0];
    assign _5602 = _980 == _981;
    assign _5600 = _974 & _978;
    assign _5603 = _5600 & _5602;
    assign _5604 = _5603 & _1860;
    assign _5606 = _5604 ? _5605 : cfg_t2_start;
    assign _105 = _5606;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_start <= _922;
        else
            cfg_t2_start <= _105;
    end
    assign _5620 = cfg_t2_start[7:6];
    assign _5614 = _143[1:0];
    assign _5613 = _3541 == _1240;
    assign _5615 = _5613 ? _5614 : t2_page;
    assign _5611 = _3438 == _1323;
    assign _5616 = _5611 ? _5615 : t2_page;
    assign _5617 = _3516 ? _5616 : t2_page;
    assign _5618 = _3425 ? t2_page : _5617;
    assign _5619 = _3419 ? t2_page : _5618;
    assign _5621 = _3413 ? _5620 : _5619;
    assign _106 = _5621;
    assign _107 = _106;
    always @(posedge _253) begin
        if (_251)
            t2_page <= _8378;
        else
            t2_page <= _107;
    end
    assign _6127 = { t2_page,
                     _6126 };
    assign _5627 = _987[7:0];
    assign _5624 = _980 == _1251;
    assign _5622 = _974 & _978;
    assign _5625 = _5622 & _5624;
    assign _5626 = _5625 & _1860;
    assign _5628 = _5626 ? _5627 : cfg_t2_timeout_vector;
    assign _108 = _5628;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_timeout_vector <= _922;
        else
            cfg_t2_timeout_vector <= _108;
    end
    assign _6125 = _3438 == _773;
    assign _6128 = _6125 ? _6127 : cfg_t2_timeout_vector;
    assign _6123 = t2_pc + _8269;
    assign _5637 = _3462 - _1264;
    assign _5638 = _5635 ? _5637 : t2_wait_count;
    assign _5639 = _3425 ? t2_wait_count : _5638;
    assign _5640 = _3419 ? t2_wait_count : _5639;
    assign _5642 = _3413 ? _419 : _5640;
    assign _109 = _5642;
    assign _110 = _109;
    always @(posedge _253) begin
        if (_251)
            t2_wait_count <= _419;
        else
            t2_wait_count <= _110;
    end
    assign _5645 = _980 == _1272;
    assign _5643 = _974 & _978;
    assign _5646 = _5643 & _5645;
    assign _5647 = _5646 & _1860;
    assign _5648 = _5647 ? _987 : cfg_t2_timeout;
    assign _111 = _5648;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_timeout <= _419;
        else
            cfg_t2_timeout <= _111;
    end
    assign _5634 = ~ _3464;
    assign _5631 = ~ _3452;
    assign _5630 = _3438 == _1025;
    assign _5632 = _5630 & _5631;
    assign _5633 = _5632 & _3455;
    assign _5635 = _5633 & _5634;
    assign _5650 = _5635 ? _1277 : t2_waiting;
    assign _5652 = _3516 ? _968 : _5650;
    assign _5653 = _3425 ? t2_waiting : _5652;
    assign _5654 = _3419 ? t2_waiting : _5653;
    assign _5656 = _3413 ? _968 : _5654;
    assign _112 = _5656;
    assign _113 = _112;
    always @(posedge _253) begin
        if (_251)
            t2_waiting <= _968;
        else
            t2_waiting <= _113;
    end
    assign _3462 = t2_waiting ? t2_wait_count : cfg_t2_timeout;
    assign _3464 = _3462 == _419;
    assign _3455 = _143[4:4];
    assign _3465 = _3455 & _3464;
    assign _3451 = _143[8:8];
    assign _3449 = _1158[7:7];
    assign _3448 = _1158[6:6];
    assign _3447 = _1158[5:5];
    assign _3446 = _1158[4:4];
    assign _3445 = _1158[3:3];
    assign _3444 = _1158[2:2];
    assign _3443 = _1158[1:1];
    assign _3442 = _1158[0:0];
    assign _3441 = _143[7:5];
    always @* begin
        case (_3441)
        0:
            _3450 <= _3442;
        1:
            _3450 <= _3443;
        2:
            _3450 <= _3444;
        3:
            _3450 <= _3445;
        4:
            _3450 <= _3446;
        5:
            _3450 <= _3447;
        6:
            _3450 <= _3448;
        default:
            _3450 <= _3449;
        endcase
    end
    assign _3452 = _3450 == _3451;
    assign _6118 = ~ _3452;
    assign _6117 = _3438 == _1025;
    assign _6119 = _6117 & _6118;
    assign _6120 = _6119 & _3465;
    assign _6113 = t2_isr_count < cfg_t2_threshold;
    assign _6112 = t2_osr_count < cfg_t2_threshold;
    assign _6110 = t2_x == t2_y;
    assign _6111 = ~ _6110;
    assign _6107 = t2_y == _419;
    assign _6108 = ~ _6107;
    assign _6109 = ~ _6108;
    assign _6092 = t2_x - _1264;
    assign _6090 = _6056 == _8236;
    assign _6093 = _6090 ? _6092 : t2_x;
    assign _6086 = _6051 == _338;
    assign _6087 = _6086 ? _3887 : t2_x;
    assign _6081 = _3527 == _773;
    assign _6082 = _6081 ? _3705 : t2_x;
    assign _6083 = _3533 ? _6082 : t2_x;
    assign _6077 = _3541 == _338;
    assign _6078 = _6077 ? _3554 : t2_x;
    assign _6037 = _6025 | _6032;
    assign _6036 = _6025 & _6032;
    assign _6035 = _6025 ^ _6032;
    assign _6034 = _6025 - _6032;
    assign _6030 = _143[3:0];
    assign _6031 = { _898,
                     _6030 };
    assign _6027 = _143[3:2];
    always @* begin
        case (_6027)
        0:
            _6028 <= t2_x;
        1:
            _6028 <= t2_y;
        2:
            _6028 <= t2_isr;
        default:
            _6028 <= t2_osr;
        endcase
    end
    assign _6026 = _143[4:4];
    assign _6032 = _6026 ? _6031 : _6028;
    assign _6033 = _6025 + _6032;
    assign _6060 = t2_y - _1264;
    assign _6058 = _6056 == _8387;
    assign _6061 = _6058 ? _6060 : t2_y;
    assign _6051 = _143[8:7];
    assign _6053 = _6051 == _341;
    assign _6054 = _6053 ? _3887 : t2_y;
    assign _3697 = cfg_t2_shift[4:4];
    assign _3698 = { _3697,
                     _3697 };
    assign _3699 = { _3698,
                     _3698 };
    assign _3700 = { _3699,
                     _3699 };
    assign _3701 = { _3700,
                     _3700 };
    assign _3702 = { _3701,
                     _3701 };
    assign _5659 = _980 == _1286;
    assign _5657 = _974 & _978;
    assign _5660 = _5657 & _5659;
    assign _5661 = _5660 & _1860;
    assign _5662 = _5661 ? _987 : cfg_t2_crc_init_lo;
    assign _114 = _5662;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_crc_init_lo <= _419;
        else
            cfg_t2_crc_init_lo <= _114;
    end
    assign _5665 = _980 == _1292;
    assign _5663 = _974 & _978;
    assign _5666 = _5663 & _5665;
    assign _5667 = _5666 & _1860;
    assign _5668 = _5667 ? _987 : cfg_t2_crc_init_hi;
    assign _115 = _5668;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_crc_init_hi <= _419;
        else
            cfg_t2_crc_init_hi <= _115;
    end
    assign _5752 = { cfg_t2_crc_init_hi,
                     cfg_t2_crc_init_lo };
    assign _5749 = t2_crc[31:16];
    assign _5750 = { _419,
                     _5749 };
    assign _5751 = _5689 ? _5750 : _5746;
    assign _5753 = _5687 ? _5752 : _5751;
    assign _5754 = _3533 ? _5753 : _5746;
    assign _5747 = _3438 == _1075;
    assign _5755 = _5747 ? _5754 : _5746;
    assign _5735 = _5715[15:15];
    assign _5734 = _5715[14:14];
    assign _5733 = _5715[13:13];
    assign _5732 = _5715[12:12];
    assign _5731 = _5715[11:11];
    assign _5730 = _5715[10:10];
    assign _5729 = _5715[9:9];
    assign _5728 = _5715[8:8];
    assign _5727 = _5715[7:7];
    assign _5726 = _5715[6:6];
    assign _5725 = _5715[5:5];
    assign _5724 = _5715[4:4];
    assign _5723 = _5715[3:3];
    assign _5722 = _5715[2:2];
    assign _5721 = _5715[1:1];
    assign _5720 = _5715[0:0];
    assign _5718 = _3506 - _1540;
    assign _5719 = _5718[3:0];
    always @* begin
        case (_5719)
        0:
            _5736 <= _5720;
        1:
            _5736 <= _5721;
        2:
            _5736 <= _5722;
        3:
            _5736 <= _5723;
        4:
            _5736 <= _5724;
        5:
            _5736 <= _5725;
        6:
            _5736 <= _5726;
        7:
            _5736 <= _5727;
        8:
            _5736 <= _5728;
        9:
            _5736 <= _5729;
        10:
            _5736 <= _5730;
        11:
            _5736 <= _5731;
        12:
            _5736 <= _5732;
        13:
            _5736 <= _5733;
        14:
            _5736 <= _5734;
        default:
            _5736 <= _5735;
        endcase
    end
    assign _5714 = _5488 & _3855;
    assign _3883 = _3881[31:16];
    assign _3884 = { _419,
                     _3883 };
    assign _3879 = _3877[31:8];
    assign _3880 = { _922,
                     _3879 };
    assign _3875 = _3873[31:4];
    assign _3876 = { _1021,
                     _3875 };
    assign _3871 = _3869[31:2];
    assign _3872 = { _8378,
                     _3871 };
    assign _3867 = _3865[31:1];
    assign _3868 = { _968,
                     _3867 };
    assign _3865 = { _419,
                     t2_osr };
    assign _3863 = _3858[0:0];
    assign _3869 = _3863 ? _3868 : _3865;
    assign _3862 = _3858[1:1];
    assign _3873 = _3862 ? _3872 : _3869;
    assign _3861 = _3858[2:2];
    assign _3877 = _3861 ? _3876 : _3873;
    assign _3860 = _3858[3:3];
    assign _3881 = _3860 ? _3880 : _3877;
    assign _3858 = _1384 - _3506;
    assign _3859 = _3858[4:4];
    assign _3885 = _3859 ? _3884 : _3881;
    assign _3886 = _3885[15:0];
    assign _3856 = t2_osr & _3855;
    assign _3887 = _3829 ? _3886 : _3856;
    assign _5715 = _5701 ? _5714 : _3887;
    assign _5716 = _5715[0:0];
    assign _5713 = _5701 ? _5293 : _3829;
    assign _5737 = _5713 ? _5736 : _5716;
    assign _5712 = t2_crc[0:0];
    assign _5738 = _5712 ^ _5737;
    assign _5739 = { _5738,
                     _5738 };
    assign _5740 = { _5739,
                     _5739 };
    assign _5741 = { _5740,
                     _5740 };
    assign _5742 = { _5741,
                     _5741 };
    assign _5743 = { _5742,
                     _5742 };
    assign _5671 = _980 == _1298;
    assign _5669 = _974 & _978;
    assign _5672 = _5669 & _5671;
    assign _5673 = _5672 & _1860;
    assign _5674 = _5673 ? _987 : cfg_t2_crc_poly_lo;
    assign _116 = _5674;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_crc_poly_lo <= _419;
        else
            cfg_t2_crc_poly_lo <= _116;
    end
    assign _5677 = _980 == _1304;
    assign _5675 = _974 & _978;
    assign _5678 = _5675 & _5677;
    assign _5679 = _5678 & _1860;
    assign _5680 = _5679 ? _987 : cfg_t2_crc_poly_hi;
    assign _117 = _5680;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_crc_poly_hi <= _419;
        else
            cfg_t2_crc_poly_hi <= _117;
    end
    assign _5711 = { cfg_t2_crc_poly_hi,
                     cfg_t2_crc_poly_lo };
    assign _5744 = _5711 & _5743;
    assign _5709 = t2_crc[31:1];
    assign _5710 = { _968,
                     _5709 };
    assign _5745 = _5710 ^ _5744;
    assign _5705 = _3438 == _8236;
    assign _5703 = _3438 == _1337;
    assign _5701 = cfg_t2_shift[5:5];
    assign _5706 = _5701 ? _5705 : _5703;
    assign _5689 = _3530 == _1323;
    assign _5690 = _5689 ? gnd : t2_crc_run;
    assign _5687 = _3527 == _1323;
    assign _5692 = _5687 ? _1277 : _5690;
    assign _5693 = _3533 ? _5692 : t2_crc_run;
    assign _5685 = _3438 == _1075;
    assign _5694 = _5685 ? _5693 : t2_crc_run;
    assign _5695 = _3516 ? _5694 : t2_crc_run;
    assign _5696 = _3425 ? t2_crc_run : _5695;
    assign _5697 = _3419 ? t2_crc_run : _5696;
    assign _5699 = _3413 ? _1277 : _5697;
    assign _118 = _5699;
    assign _119 = _118;
    always @(posedge _253) begin
        if (_251)
            t2_crc_run <= _968;
        else
            t2_crc_run <= _119;
    end
    assign _5700 = _3516 & t2_crc_run;
    assign _5707 = _5700 & _5706;
    assign _5746 = _5707 ? _5745 : t2_crc;
    assign _5756 = _3516 ? _5755 : _5746;
    assign _5757 = _3425 ? t2_crc : _5756;
    assign _5758 = _3419 ? t2_crc : _5757;
    assign _5759 = _3413 ? _5752 : _5758;
    assign _120 = _5759;
    assign _121 = _120;
    always @(posedge _253) begin
        if (_251)
            t2_crc <= _1344;
        else
            t2_crc <= _121;
    end
    assign _3703 = t2_crc ^ _3702;
    assign _3704 = _3703[15:0];
    assign _5937 = _5936[15:0];
    assign _5939 = { _5937,
                     _419 };
    assign _5933 = _5932[23:0];
    assign _5935 = { _5933,
                     _922 };
    assign _5929 = _5928[27:0];
    assign _5931 = { _5929,
                     _1021 };
    assign _5925 = _5924[29:0];
    assign _5927 = { _5925,
                     _8378 };
    assign _5921 = _5920[30:0];
    assign _5923 = { _5921,
                     _968 };
    assign _5920 = { _419,
                     t2_osr };
    assign _5918 = _3506[0:0];
    assign _5924 = _5918 ? _5923 : _5920;
    assign _5917 = _3506[1:1];
    assign _5928 = _5917 ? _5927 : _5924;
    assign _5916 = _3506[2:2];
    assign _5932 = _5916 ? _5931 : _5928;
    assign _5915 = _3506[3:3];
    assign _5936 = _5915 ? _5935 : _5932;
    assign _5914 = _3506[4:4];
    assign _5940 = _5914 ? _5939 : _5936;
    assign _5941 = _5940[15:0];
    assign _5910 = _5908[31:16];
    assign _5911 = { _419,
                     _5910 };
    assign _5906 = _5904[31:8];
    assign _5907 = { _922,
                     _5906 };
    assign _5902 = _5900[31:4];
    assign _5903 = { _1021,
                     _5902 };
    assign _5898 = _5896[31:2];
    assign _5899 = { _8378,
                     _5898 };
    assign _5894 = _5892[31:1];
    assign _5895 = { _968,
                     _5894 };
    assign _5892 = { _419,
                     t2_osr };
    assign _5890 = _3506[0:0];
    assign _5896 = _5890 ? _5895 : _5892;
    assign _5889 = _3506[1:1];
    assign _5900 = _5889 ? _5899 : _5896;
    assign _5888 = _3506[2:2];
    assign _5904 = _5888 ? _5903 : _5900;
    assign _5887 = _3506[3:3];
    assign _5908 = _5887 ? _5907 : _5904;
    assign _5886 = _3506[4:4];
    assign _5912 = _5886 ? _5911 : _5908;
    assign _5913 = _5912[15:0];
    assign _3829 = cfg_t2_shift[0:0];
    assign _5942 = _3829 ? _5941 : _5913;
    assign _5943 = _5816 ? _5875 : _5942;
    assign _5884 = _3470 ? _5875 : _5876;
    assign _5880 = _3527 == _8387;
    assign _5881 = _5880 ? _3705 : _5876;
    assign _5882 = _3533 ? _5881 : _5876;
    assign _5879 = _3438 == _1075;
    assign _5883 = _5879 ? _5882 : _5876;
    assign _5878 = _3438 == _8387;
    assign _5885 = _5878 ? _5884 : _5883;
    assign _5877 = _3438 == _1337;
    assign _5944 = _5877 ? _5943 : _5885;
    assign _5872 = t2_tx_wr == _1240;
    assign _5873 = _5779 & _5872;
    always @(posedge _253) begin
        if (_251)
            t2_tx_mem_3 <= _419;
        else
            if (_5873)
                t2_tx_mem_3 <= _5850;
    end
    assign _5866 = t2_tx_wr == _341;
    assign _5867 = _5779 & _5866;
    always @(posedge _253) begin
        if (_251)
            t2_tx_mem_2 <= _419;
        else
            if (_5867)
                t2_tx_mem_2 <= _5850;
    end
    assign _5860 = t2_tx_wr == _338;
    assign _5861 = _5779 & _5860;
    always @(posedge _253) begin
        if (_251)
            t2_tx_mem_1 <= _419;
        else
            if (_5861)
                t2_tx_mem_1 <= _5850;
    end
    assign _5784 = t2_tx_wr + _338;
    assign _5785 = _5779 ? _5784 : t2_tx_wr;
    assign _122 = _5785;
    always @(posedge _253) begin
        if (_251)
            t2_tx_wr <= _8378;
        else
            t2_tx_wr <= _122;
    end
    assign _5854 = t2_tx_wr == _8378;
    assign _5855 = _5779 & _5854;
    assign _5850 = _5762 ? _169 : _987;
    always @(posedge _253) begin
        if (_251)
            t2_tx_mem_0 <= _419;
        else
            if (_5855)
                t2_tx_mem_0 <= _5850;
    end
    assign _5792 = t2_tx_rd + _338;
    assign _5793 = _5787 ? _5792 : t2_tx_rd;
    assign _123 = _5793;
    always @(posedge _253) begin
        if (_251)
            t2_tx_rd <= _8378;
        else
            t2_tx_rd <= _123;
    end
    always @* begin
        case (t2_tx_rd)
        0:
            _5875 <= t2_tx_mem_0;
        1:
            _5875 <= t2_tx_mem_1;
        2:
            _5875 <= t2_tx_mem_2;
        default:
            _5875 <= t2_tx_mem_3;
        endcase
    end
    assign _5786 = ~ _3473;
    assign _5798 = ~ _3473;
    assign _5795 = _3438 == _8387;
    assign _5796 = _3437 & _5795;
    assign _5797 = _5796 & _3470;
    assign _5799 = _5797 & _5798;
    assign _5817 = _5799 | _5816;
    assign _5820 = _5817 | _5819;
    assign _124 = _5820;
    assign _5787 = _124 & _5786;
    assign _5825 = { _8378,
                     _5787 };
    assign _5777 = t2_tx_level == _8387;
    assign _5778 = ~ _5777;
    assign _5771 = _1887 == _341;
    assign _5769 = _1896 == _338;
    assign _5772 = _5769 & _5771;
    assign _5773 = ~ _5772;
    assign _5765 = _980 == _1892;
    assign _5763 = _974 & _978;
    assign _5766 = _5763 & _5765;
    assign _5767 = _5766 & _1860;
    assign _5774 = _5767 & _5773;
    assign _5761 = _1887 == _341;
    assign _5762 = _200 & _5761;
    assign _5775 = _5762 | _5774;
    assign _5779 = _5775 & _5778;
    assign _5822 = { _8378,
                     _5779 };
    assign _5823 = t2_tx_level + _5822;
    assign _5826 = _5823 - _5825;
    assign _125 = _5826;
    always @(posedge _253) begin
        if (_251)
            t2_tx_level <= _773;
        else
            t2_tx_level <= _125;
    end
    assign _3473 = t2_tx_level == _773;
    assign _5815 = ~ _3473;
    assign _5809 = _5807[4:0];
    assign _5806 = { gnd,
                     _3506 };
    assign _5805 = { gnd,
                     t2_osr_count };
    assign _5807 = _5805 + _5806;
    assign _5808 = _1984 < _5807;
    assign _5811 = _5808 ? _1384 : _5809;
    assign _5812 = _5811 < cfg_t2_threshold;
    assign _5813 = ~ _5812;
    assign _5801 = _3438 == _1337;
    assign _5802 = _3516 & _5801;
    assign _5803 = _5802 & _3484;
    assign _5814 = _5803 & _5813;
    assign _5816 = _5814 & _5815;
    assign _5844 = _5816 ? _1618 : _5811;
    assign _5841 = _3470 ? _1618 : _5828;
    assign _5835 = _3527 == _8387;
    assign _5837 = _5835 ? _1618 : _5828;
    assign _5838 = _3533 ? _5837 : _5828;
    assign _5833 = _3438 == _1075;
    assign _5839 = _5833 ? _5838 : _5828;
    assign _5832 = _3438 == _8387;
    assign _5842 = _5832 ? _5841 : _5839;
    assign _5830 = _3438 == _1337;
    assign _5845 = _5830 ? _5844 : _5842;
    assign _5828 = _5819 ? _1618 : t2_osr_count;
    assign _5846 = _3516 ? _5845 : _5828;
    assign _5847 = _3425 ? t2_osr_count : _5846;
    assign _5848 = _3419 ? t2_osr_count : _5847;
    assign _5849 = _3413 ? cfg_t2_threshold : _5848;
    assign _126 = _5849;
    assign _127 = _126;
    always @(posedge _253) begin
        if (_251)
            t2_osr_count <= _1618;
        else
            t2_osr_count <= _127;
    end
    assign _3489 = t2_osr_count < cfg_t2_threshold;
    assign _3490 = ~ _3489;
    assign _3484 = cfg_t2_shift[2:2];
    assign _3483 = _3438 == _1337;
    assign _3485 = _3483 & _3484;
    assign _3491 = _3485 & _3490;
    assign _5818 = _3437 & _3491;
    assign _5819 = _5818 & _5815;
    assign _5876 = _5819 ? _5875 : t2_osr;
    assign _5945 = _3516 ? _5944 : _5876;
    assign _5946 = _3425 ? t2_osr : _5945;
    assign _5947 = _3419 ? t2_osr : _5946;
    assign _5949 = _3413 ? _419 : _5947;
    assign _128 = _5949;
    assign _129 = _128;
    always @(posedge _253) begin
        if (_251)
            t2_osr <= _419;
        else
            t2_osr <= _129;
    end
    assign _3850 = _3849[15:0];
    assign _3852 = { _3850,
                     _419 };
    assign _3846 = _3845[23:0];
    assign _3848 = { _3846,
                     _922 };
    assign _3842 = _3841[27:0];
    assign _3844 = { _3842,
                     _1021 };
    assign _3838 = _3837[29:0];
    assign _3840 = { _3838,
                     _8378 };
    assign _3834 = _3506[0:0];
    assign _3837 = _3834 ? _5219 : _5218;
    assign _3833 = _3506[1:1];
    assign _3841 = _3833 ? _3840 : _3837;
    assign _3832 = _3506[2:2];
    assign _3845 = _3832 ? _3844 : _3841;
    assign _3831 = _3506[3:3];
    assign _3849 = _3831 ? _3848 : _3845;
    assign _3830 = _3506[4:4];
    assign _3853 = _3830 ? _3852 : _3849;
    assign _3854 = _3853[15:0];
    assign _3855 = ~ _3854;
    assign _5539 = _5488 & _3855;
    assign _5534 = _5533[15:0];
    assign _5536 = { _5534,
                     _419 };
    assign _5530 = _5529[23:0];
    assign _5532 = { _5530,
                     _922 };
    assign _5526 = _5525[27:0];
    assign _5528 = { _5526,
                     _1021 };
    assign _5522 = _5521[29:0];
    assign _5524 = { _5522,
                     _8378 };
    assign _5518 = _5517[30:0];
    assign _5520 = { _5518,
                     _968 };
    assign _5517 = { _419,
                     t2_isr };
    assign _5515 = _3506[0:0];
    assign _5521 = _5515 ? _5520 : _5517;
    assign _5514 = _3506[1:1];
    assign _5525 = _5514 ? _5524 : _5521;
    assign _5513 = _3506[2:2];
    assign _5529 = _5513 ? _5528 : _5525;
    assign _5512 = _3506[3:3];
    assign _5533 = _5512 ? _5532 : _5529;
    assign _5511 = _3506[4:4];
    assign _5537 = _5511 ? _5536 : _5533;
    assign _5538 = _5537[15:0];
    assign _5540 = _5538 | _5539;
    assign _5507 = _5505[31:16];
    assign _5508 = { _419,
                     _5507 };
    assign _5503 = _5501[31:8];
    assign _5504 = { _922,
                     _5503 };
    assign _5499 = _5497[31:4];
    assign _5500 = { _1021,
                     _5499 };
    assign _5495 = _5493[31:2];
    assign _5496 = { _8378,
                     _5495 };
    assign _5491 = _5489[31:1];
    assign _5492 = { _968,
                     _5491 };
    assign _5483 = _1618 < _3506;
    assign _5480 = _1158[7:7];
    assign _5479 = _1158[6:6];
    assign _5478 = _1158[5:5];
    assign _5477 = _1158[4:4];
    assign _5476 = _1158[3:3];
    assign _5475 = _1158[2:2];
    assign _5474 = _1158[1:1];
    assign _5473 = _1158[0:0];
    always @* begin
        case (cfg_t2_in_base)
        0:
            _5481 <= _5473;
        1:
            _5481 <= _5474;
        2:
            _5481 <= _5475;
        3:
            _5481 <= _5476;
        4:
            _5481 <= _5477;
        5:
            _5481 <= _5478;
        6:
            _5481 <= _5479;
        default:
            _5481 <= _5480;
        endcase
    end
    assign _5484 = _5481 & _5483;
    assign _5471 = _1540 < _3506;
    assign _5468 = _1158[7:7];
    assign _5467 = _1158[6:6];
    assign _5466 = _1158[5:5];
    assign _5465 = _1158[4:4];
    assign _5464 = _1158[3:3];
    assign _5463 = _1158[2:2];
    assign _5462 = _1158[1:1];
    assign _5461 = _1158[0:0];
    assign _5460 = cfg_t2_in_base + _1025;
    always @* begin
        case (_5460)
        0:
            _5469 <= _5461;
        1:
            _5469 <= _5462;
        2:
            _5469 <= _5463;
        3:
            _5469 <= _5464;
        4:
            _5469 <= _5465;
        5:
            _5469 <= _5466;
        6:
            _5469 <= _5467;
        default:
            _5469 <= _5468;
        endcase
    end
    assign _5472 = _5469 & _5471;
    assign _5456 = 5'b00010;
    assign _5457 = _5456 < _3506;
    assign _5454 = _1158[7:7];
    assign _5453 = _1158[6:6];
    assign _5452 = _1158[5:5];
    assign _5451 = _1158[4:4];
    assign _5450 = _1158[3:3];
    assign _5449 = _1158[2:2];
    assign _5448 = _1158[1:1];
    assign _5447 = _1158[0:0];
    assign _5446 = cfg_t2_in_base + _8236;
    always @* begin
        case (_5446)
        0:
            _5455 <= _5447;
        1:
            _5455 <= _5448;
        2:
            _5455 <= _5449;
        3:
            _5455 <= _5450;
        4:
            _5455 <= _5451;
        5:
            _5455 <= _5452;
        6:
            _5455 <= _5453;
        default:
            _5455 <= _5454;
        endcase
    end
    assign _5458 = _5455 & _5457;
    assign _5442 = 5'b00011;
    assign _5443 = _5442 < _3506;
    assign _5440 = _1158[7:7];
    assign _5439 = _1158[6:6];
    assign _5438 = _1158[5:5];
    assign _5437 = _1158[4:4];
    assign _5436 = _1158[3:3];
    assign _5435 = _1158[2:2];
    assign _5434 = _1158[1:1];
    assign _5433 = _1158[0:0];
    assign _5432 = cfg_t2_in_base + _1337;
    always @* begin
        case (_5432)
        0:
            _5441 <= _5433;
        1:
            _5441 <= _5434;
        2:
            _5441 <= _5435;
        3:
            _5441 <= _5436;
        4:
            _5441 <= _5437;
        5:
            _5441 <= _5438;
        6:
            _5441 <= _5439;
        default:
            _5441 <= _5440;
        endcase
    end
    assign _5444 = _5441 & _5443;
    assign _5428 = 5'b00100;
    assign _5429 = _5428 < _3506;
    assign _5426 = _1158[7:7];
    assign _5425 = _1158[6:6];
    assign _5424 = _1158[5:5];
    assign _5423 = _1158[4:4];
    assign _5422 = _1158[3:3];
    assign _5421 = _1158[2:2];
    assign _5420 = _1158[1:1];
    assign _5419 = _1158[0:0];
    assign _5418 = cfg_t2_in_base + _8387;
    always @* begin
        case (_5418)
        0:
            _5427 <= _5419;
        1:
            _5427 <= _5420;
        2:
            _5427 <= _5421;
        3:
            _5427 <= _5422;
        4:
            _5427 <= _5423;
        5:
            _5427 <= _5424;
        6:
            _5427 <= _5425;
        default:
            _5427 <= _5426;
        endcase
    end
    assign _5430 = _5427 & _5429;
    assign _5414 = 5'b00101;
    assign _5415 = _5414 < _3506;
    assign _5412 = _1158[7:7];
    assign _5411 = _1158[6:6];
    assign _5410 = _1158[5:5];
    assign _5409 = _1158[4:4];
    assign _5408 = _1158[3:3];
    assign _5407 = _1158[2:2];
    assign _5406 = _1158[1:1];
    assign _5405 = _1158[0:0];
    assign _5404 = cfg_t2_in_base + _1075;
    always @* begin
        case (_5404)
        0:
            _5413 <= _5405;
        1:
            _5413 <= _5406;
        2:
            _5413 <= _5407;
        3:
            _5413 <= _5408;
        4:
            _5413 <= _5409;
        5:
            _5413 <= _5410;
        6:
            _5413 <= _5411;
        default:
            _5413 <= _5412;
        endcase
    end
    assign _5416 = _5413 & _5415;
    assign _5400 = 5'b00110;
    assign _5401 = _5400 < _3506;
    assign _5398 = _1158[7:7];
    assign _5397 = _1158[6:6];
    assign _5396 = _1158[5:5];
    assign _5395 = _1158[4:4];
    assign _5394 = _1158[3:3];
    assign _5393 = _1158[2:2];
    assign _5392 = _1158[1:1];
    assign _5391 = _1158[0:0];
    assign _5390 = cfg_t2_in_base + _1323;
    always @* begin
        case (_5390)
        0:
            _5399 <= _5391;
        1:
            _5399 <= _5392;
        2:
            _5399 <= _5393;
        3:
            _5399 <= _5394;
        4:
            _5399 <= _5395;
        5:
            _5399 <= _5396;
        6:
            _5399 <= _5397;
        default:
            _5399 <= _5398;
        endcase
    end
    assign _5402 = _5399 & _5401;
    assign _5386 = 5'b00111;
    assign _5387 = _5386 < _3506;
    assign _5384 = _1158[7:7];
    assign _5383 = _1158[6:6];
    assign _5382 = _1158[5:5];
    assign _5381 = _1158[4:4];
    assign _5380 = _1158[3:3];
    assign _5379 = _1158[2:2];
    assign _5378 = _1158[1:1];
    assign _5377 = _1158[0:0];
    assign _5955 = _987[2:0];
    assign _5951 = 7'b1000100;
    assign _5952 = _980 == _5951;
    assign _5950 = _974 & _978;
    assign _5953 = _5950 & _5952;
    assign _5954 = _5953 & _1860;
    assign _5956 = _5954 ? _5955 : cfg_t2_in_base;
    assign _130 = _5956;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_in_base <= _773;
        else
            cfg_t2_in_base <= _130;
    end
    assign _5376 = cfg_t2_in_base + _1148;
    always @* begin
        case (_5376)
        0:
            _5385 <= _5377;
        1:
            _5385 <= _5378;
        2:
            _5385 <= _5379;
        3:
            _5385 <= _5380;
        4:
            _5385 <= _5381;
        5:
            _5385 <= _5382;
        6:
            _5385 <= _5383;
        default:
            _5385 <= _5384;
        endcase
    end
    assign _5388 = _5385 & _5387;
    assign _5485 = { _5388,
                     _5402,
                     _5416,
                     _5430,
                     _5444,
                     _5458,
                     _5472,
                     _5484 };
    assign _5486 = { _922,
                     _5485 };
    assign _5373 = _143[8:7];
    always @* begin
        case (_5373)
        0:
            _5488 <= _5486;
        1:
            _5488 <= t2_x;
        2:
            _5488 <= t2_y;
        default:
            _5488 <= _419;
        endcase
    end
    assign _5489 = { _5488,
                     t2_isr };
    assign _5372 = _3506[0:0];
    assign _5493 = _5372 ? _5492 : _5489;
    assign _5371 = _3506[1:1];
    assign _5497 = _5371 ? _5496 : _5493;
    assign _5370 = _3506[2:2];
    assign _5501 = _5370 ? _5500 : _5497;
    assign _5369 = _3506[3:3];
    assign _5505 = _5369 ? _5504 : _5501;
    assign _5368 = _3506[4:4];
    assign _5509 = _5368 ? _5508 : _5505;
    assign _5510 = _5509[15:0];
    assign _5293 = cfg_t2_shift[1:1];
    assign _5541 = _5293 ? _5540 : _5510;
    assign _494 = 5'b01000;
    assign _5962 = _987[4:0];
    assign _5958 = 7'b1000101;
    assign _5959 = _980 == _5958;
    assign _5957 = _974 & _978;
    assign _5960 = _5957 & _5959;
    assign _5961 = _5960 & _1860;
    assign _5963 = _5961 ? _5962 : cfg_t2_threshold;
    assign _131 = _5963;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_threshold <= _494;
        else
            cfg_t2_threshold <= _131;
    end
    assign _3509 = { gnd,
                     cfg_t2_threshold };
    assign _3507 = { gnd,
                     _3506 };
    assign _5358 = _5356[4:0];
    assign _3504 = { gnd,
                     _3501 };
    assign _3501 = _143[3:0];
    assign _3503 = _3501 == _1021;
    assign _3506 = _3503 ? _1384 : _3504;
    assign _5355 = { gnd,
                     _3506 };
    assign _5354 = { gnd,
                     t2_isr_count };
    assign _5356 = _5354 + _5355;
    assign _5357 = _1984 < _5356;
    assign _5360 = _5357 ? _1384 : _5358;
    assign _5978 = _3512 ? _1618 : _5360;
    assign _5975 = _3470 ? t2_isr_count : _1618;
    assign _5969 = _3527 == _1337;
    assign _5971 = _5969 ? _1618 : t2_isr_count;
    assign _5972 = _3533 ? _5971 : t2_isr_count;
    assign _5967 = _3438 == _1075;
    assign _5973 = _5967 ? _5972 : t2_isr_count;
    assign _5966 = _3438 == _8387;
    assign _5976 = _5966 ? _5975 : _5973;
    assign _5965 = _3438 == _8236;
    assign _5979 = _5965 ? _5978 : _5976;
    assign _5980 = _3516 ? _5979 : t2_isr_count;
    assign _5981 = _3425 ? t2_isr_count : _5980;
    assign _5982 = _3419 ? t2_isr_count : _5981;
    assign _5984 = _3413 ? _1618 : _5982;
    assign _132 = _5984;
    assign _133 = _132;
    always @(posedge _253) begin
        if (_251)
            t2_isr_count <= _1618;
        else
            t2_isr_count <= _133;
    end
    assign _3500 = { gnd,
                     t2_isr_count };
    assign _3508 = _3500 + _3507;
    assign _3510 = _3508 < _3509;
    assign _3511 = ~ _3510;
    assign _5990 = _987[5:0];
    assign _5986 = 7'b1001111;
    assign _5987 = _980 == _5986;
    assign _5985 = _974 & _978;
    assign _5988 = _5985 & _5987;
    assign _5989 = _5988 & _1860;
    assign _5991 = _5989 ? _5990 : cfg_t2_shift;
    assign _134 = _5991;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_shift <= _908;
        else
            cfg_t2_shift <= _134;
    end
    assign _3495 = cfg_t2_shift[3:3];
    assign _3494 = _3438 == _8236;
    assign _3496 = _3494 & _3495;
    assign _3512 = _3496 & _3511;
    assign _6003 = _3512 ? _419 : _5541;
    assign _3470 = _143[8:8];
    assign _6000 = _3470 ? t2_isr : _419;
    assign _5995 = _3527 == _1337;
    assign _5996 = _5995 ? _3705 : t2_isr;
    assign _5997 = _3533 ? _5996 : t2_isr;
    assign _5994 = _3438 == _1075;
    assign _5998 = _5994 ? _5997 : t2_isr;
    assign _5993 = _3438 == _8387;
    assign _6001 = _5993 ? _6000 : _5998;
    assign _5992 = _3438 == _8236;
    assign _6004 = _5992 ? _6003 : _6001;
    assign _6005 = _3516 ? _6004 : t2_isr;
    assign _6006 = _3425 ? t2_isr : _6005;
    assign _6007 = _3419 ? t2_isr : _6006;
    assign _6009 = _3413 ? _419 : _6007;
    assign _135 = _6009;
    assign _136 = _135;
    always @(posedge _253) begin
        if (_251)
            t2_isr <= _419;
        else
            t2_isr <= _136;
    end
    assign _3686 = { _922,
                     _1158 };
    always @* begin
        case (_3530)
        0:
            _3705 <= t2_x;
        1:
            _3705 <= t2_y;
        2:
            _3705 <= _3686;
        3:
            _3705 <= t2_isr;
        4:
            _3705 <= t2_osr;
        5:
            _3705 <= _419;
        default:
            _3705 <= _3704;
        endcase
    end
    assign _6047 = _3527 == _1025;
    assign _6048 = _6047 ? _3705 : t2_y;
    assign _3530 = _143[5:3];
    assign _3532 = _3530 < _1148;
    assign _3527 = _143[8:6];
    assign _3529 = _3527 < _1148;
    assign _3533 = _3529 & _3532;
    assign _6049 = _3533 ? _6048 : t2_y;
    assign _3553 = _143[4:0];
    assign _3554 = { _708,
                     _3553 };
    assign _3541 = _143[8:7];
    assign _6043 = _3541 == _341;
    assign _6044 = _6043 ? _3554 : t2_y;
    assign _6039 = _6024 ? _6038 : t2_y;
    assign _6040 = _6023 ? _6039 : t2_y;
    assign _6016 = _3438 == _1148;
    assign _6041 = _6016 ? _6040 : t2_y;
    assign _6014 = _3438 == _1323;
    assign _6045 = _6014 ? _6044 : _6041;
    assign _6013 = _3438 == _1075;
    assign _6050 = _6013 ? _6049 : _6045;
    assign _6012 = _3438 == _1337;
    assign _6055 = _6012 ? _6054 : _6050;
    assign _6011 = _3438 == _773;
    assign _6062 = _6011 ? _6061 : _6055;
    assign _6063 = _3516 ? _6062 : t2_y;
    assign _6064 = _3425 ? t2_y : _6063;
    assign _6065 = _3419 ? t2_y : _6064;
    assign _6067 = _3413 ? _419 : _6065;
    assign _137 = _6067;
    assign _138 = _137;
    always @(posedge _253) begin
        if (_251)
            t2_y <= _419;
        else
            t2_y <= _138;
    end
    assign _6025 = _6024 ? t2_y : t2_x;
    always @* begin
        case (_6017)
        0:
            _6038 <= _6025;
        1:
            _6038 <= _6033;
        2:
            _6038 <= _6034;
        3:
            _6038 <= _6035;
        4:
            _6038 <= _6036;
        default:
            _6038 <= _6037;
        endcase
    end
    assign _6024 = _143[5:5];
    assign _6073 = _6024 ? t2_x : _6038;
    assign _6022 = _6017 < _1323;
    assign _6017 = _143[8:6];
    assign _6019 = _6017 == _773;
    assign _6020 = ~ _6019;
    assign _6023 = _6020 & _6022;
    assign _6074 = _6023 ? _6073 : t2_x;
    assign _6072 = _3438 == _1148;
    assign _6075 = _6072 ? _6074 : t2_x;
    assign _6071 = _3438 == _1323;
    assign _6079 = _6071 ? _6078 : _6075;
    assign _6070 = _3438 == _1075;
    assign _6084 = _6070 ? _6083 : _6079;
    assign _6069 = _3438 == _1337;
    assign _6088 = _6069 ? _6087 : _6084;
    assign _6068 = _3438 == _773;
    assign _6094 = _6068 ? _6093 : _6088;
    assign _6095 = _3516 ? _6094 : t2_x;
    assign _6096 = _3425 ? t2_x : _6095;
    assign _6097 = _3419 ? t2_x : _6096;
    assign _6099 = _3413 ? _419 : _6097;
    assign _139 = _6099;
    assign _140 = _139;
    always @(posedge _253) begin
        if (_251)
            t2_x <= _419;
        else
            t2_x <= _140;
    end
    assign _6103 = t2_x == _419;
    assign _6104 = ~ _6103;
    assign _6105 = ~ _6104;
    assign _6056 = _143[8:6];
    always @* begin
        case (_6056)
        0:
            _6114 <= vdd;
        1:
            _6114 <= _6105;
        2:
            _6114 <= _6104;
        3:
            _6114 <= _6109;
        4:
            _6114 <= _6108;
        5:
            _6114 <= _6111;
        6:
            _6114 <= _6112;
        default:
            _6114 <= _6113;
        endcase
    end
    assign _6101 = _3438 == _773;
    assign _6115 = _6101 & _6114;
    assign _6121 = _6115 | _6120;
    assign _6129 = _6121 ? _6128 : _6123;
    always @(posedge _253) begin
        if (_251)
            t2_pc <= _922;
        else
            t2_pc <= _142;
    end
    assign _6130 = _3516 ? _6129 : t2_pc;
    assign _6131 = _3425 ? t2_pc : _6130;
    assign _6132 = _3419 ? t2_pc : _6131;
    assign _6133 = _3413 ? cfg_t2_start : _6132;
    assign _141 = _6133;
    assign _142 = _141;
    assign _6138 = _3407 ? _6137 : _142;
    assign _6134 = ~ _3407;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram2
        ( .A_CLK(_253),
          .A_MEN(vdd),
          .A_WEN(_3407),
          .A_REN(_6134),
          .A_ADDR(_6138),
          .A_DIN(_987),
          .A_DLY(vdd),
          .A_BM(_8283),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_922),
          .A_BIST_DIN(_419),
          .A_BIST_BM(_419),
          .A_DOUT(_6144[15:0]) );
    assign _143 = _6144;
    assign _3438 = _143[15:13];
    assign _3440 = _3438 == _1025;
    assign _3454 = _3440 & _3453;
    assign _3467 = _3454 & _3466;
    assign _3475 = _3467 | _3474;
    assign _3481 = _3475 | _3480;
    assign _3492 = _3481 | _3491;
    assign _3514 = _3492 | _3513;
    assign _3515 = ~ _3514;
    assign _3516 = _3437 & _3515;
    assign _6155 = _3516 ? _6154 : t2_delay_left;
    assign _3424 = t2_delay_left == _1021;
    assign _3425 = ~ _3424;
    assign _6158 = _3425 ? _6157 : _6155;
    assign _3419 = ~ _3418;
    assign _6159 = _3419 ? t2_delay_left : _6158;
    assign _3413 = ~ _3412;
    assign _6161 = _3413 ? _1021 : _6159;
    assign _144 = _6161;
    assign _145 = _144;
    always @(posedge _253) begin
        if (_251)
            t2_delay_left <= _1021;
        else
            t2_delay_left <= _145;
    end
    assign _3436 = t2_delay_left == _1021;
    assign _6174 = cfg_t2_clkdiv - _1264;
    assign _1860 = cfg_pair == _1277;
    assign _6163 = 7'b1001101;
    assign _6164 = _980 == _6163;
    assign _6162 = _974 & _978;
    assign _6165 = _6162 & _6164;
    assign _6166 = _6165 & _1860;
    assign _6167 = _6166 ? _987 : cfg_t2_clkdiv;
    assign _146 = _6167;
    always @(posedge _253) begin
        if (_251)
            cfg_t2_clkdiv <= _419;
        else
            cfg_t2_clkdiv <= _146;
    end
    assign _6172 = cfg_t2_clkdiv == _419;
    assign _6176 = _6172 ? _419 : _6174;
    assign _6170 = t2_div_count - _1264;
    assign _6177 = _3418 ? _6176 : _6170;
    assign _6168 = ~ _3412;
    assign _6179 = _6168 ? _419 : _6177;
    assign _147 = _6179;
    always @(posedge _253) begin
        if (_251)
            t2_div_count <= _419;
        else
            t2_div_count <= _147;
    end
    assign _3418 = t2_div_count == _419;
    assign _3406 = ~ _3404;
    assign _3405 = _998[2:2];
    assign _3407 = _3405 & _3406;
    always @(posedge _253) begin
        if (_251)
            t2_loaded <= _968;
        else
            t2_loaded <= _3407;
    end
    assign _3411 = ~ t2_loaded;
    assign _3404 = cfg_ctrl[3:3];
    assign _3412 = _3404 & _3411;
    assign _3434 = _3412 & _3418;
    assign _3437 = _3434 & _3436;
    assign _6182 = _3437 & _6181;
    assign _6184 = _6182 & _6183;
    assign _6186 = _6184 & _6185;
    assign _6188 = _6186 | _6187;
    assign _148 = _6188;
    assign _567 = _148 & _566;
    assign _6190 = { _8378,
                     _567 };
    assign _6191 = t2_rx_level + _6190;
    assign _6209 = _6191 - _6208;
    assign _149 = _6209;
    always @(posedge _253) begin
        if (_251)
            t2_rx_level <= _773;
        else
            t2_rx_level <= _149;
    end
    assign _6220 = t2_rx_level == _773;
    assign _6221 = ~ _6220;
    assign _6217 = cfg_pair == _1277;
    assign _6213 = 7'b1001001;
    assign _6214 = _433 == _6213;
    assign _6210 = _432[7:7];
    assign _6211 = ~ _6210;
    assign _6212 = _4730 & _6211;
    assign _6215 = _6212 & _6214;
    assign _6218 = _6215 & _6217;
    assign _6222 = _6218 & _6221;
    assign _150 = _6222;
    assign _6199 = _150 & _6198;
    assign _6203 = _6199 | _6202;
    assign _6207 = _6203 & _6206;
    assign _6225 = _6207 ? _6224 : t2_rx_rd;
    assign _151 = _6225;
    always @(posedge _253) begin
        if (_251)
            t2_rx_rd <= _8378;
        else
            t2_rx_rd <= _151;
    end
    always @* begin
        case (t2_rx_rd)
        0:
            _593 <= t2_rx_mem_0;
        1:
            _593 <= t2_rx_mem_1;
        2:
            _593 <= t2_rx_mem_2;
        default:
            _593 <= t2_rx_mem_3;
        endcase
    end
    assign _765 = t1_rx_wr == _1240;
    assign _766 = _742 & _765;
    always @(posedge _253) begin
        if (_251)
            t1_rx_mem_3 <= _419;
        else
            if (_766)
                t1_rx_mem_3 <= _153;
    end
    assign _759 = t1_rx_wr == _341;
    assign _760 = _742 & _759;
    always @(posedge _253) begin
        if (_251)
            t1_rx_mem_2 <= _419;
        else
            if (_760)
                t1_rx_mem_2 <= _153;
    end
    assign _753 = t1_rx_wr == _338;
    assign _754 = _742 & _753;
    always @(posedge _253) begin
        if (_251)
            t1_rx_mem_1 <= _419;
        else
            if (_754)
                t1_rx_mem_1 <= _153;
    end
    assign _6227 = t1_rx_wr + _338;
    assign _6228 = _742 ? _6227 : t1_rx_wr;
    assign _152 = _6228;
    always @(posedge _253) begin
        if (_251)
            t1_rx_wr <= _8378;
        else
            t1_rx_wr <= _152;
    end
    assign _747 = t1_rx_wr == _8378;
    assign _748 = _742 & _747;
    assign _6405 = _6404[15:0];
    assign _6407 = { _6405,
                     _419 };
    assign _6401 = _6400[23:0];
    assign _6403 = { _6401,
                     _922 };
    assign _6397 = _6396[27:0];
    assign _6399 = { _6397,
                     _1021 };
    assign _6393 = _6392[29:0];
    assign _6395 = { _6393,
                     _8378 };
    assign _6389 = _6297[0:0];
    assign _6392 = _6389 ? _5219 : _5218;
    assign _6388 = _6297[1:1];
    assign _6396 = _6388 ? _6395 : _6392;
    assign _6387 = _6297[2:2];
    assign _6400 = _6387 ? _6399 : _6396;
    assign _6386 = _6297[3:3];
    assign _6404 = _6386 ? _6403 : _6400;
    assign _6385 = _6297[4:4];
    assign _6408 = _6385 ? _6407 : _6404;
    assign _6409 = _6408[15:0];
    assign _6410 = ~ _6409;
    assign _6411 = _6362 & _6410;
    assign _6381 = _6379[31:16];
    assign _6382 = { _419,
                     _6381 };
    assign _6377 = _6375[31:8];
    assign _6378 = { _922,
                     _6377 };
    assign _6373 = _6371[31:4];
    assign _6374 = { _1021,
                     _6373 };
    assign _6369 = _6367[31:2];
    assign _6370 = { _8378,
                     _6369 };
    assign _6365 = _6363[31:1];
    assign _6366 = { _968,
                     _6365 };
    assign _6363 = { _419,
                     _6362 };
    assign _6303 = _6298[0:0];
    assign _6367 = _6303 ? _6366 : _6363;
    assign _6302 = _6298[1:1];
    assign _6371 = _6302 ? _6370 : _6367;
    assign _6301 = _6298[2:2];
    assign _6375 = _6301 ? _6374 : _6371;
    assign _6300 = _6298[3:3];
    assign _6379 = _6300 ? _6378 : _6375;
    assign _6298 = _1384 - _6297;
    assign _6299 = _6298[4:4];
    assign _6383 = _6299 ? _6382 : _6379;
    assign _6384 = _6383[15:0];
    assign _6412 = _4857 ? _6411 : _6384;
    assign _6281 = _6280[15:0];
    assign _6283 = { _6281,
                     _419 };
    assign _6277 = _6276[23:0];
    assign _6279 = { _6277,
                     _922 };
    assign _6273 = _6272[27:0];
    assign _6275 = { _6273,
                     _1021 };
    assign _6269 = _6268[29:0];
    assign _6271 = { _6269,
                     _8378 };
    assign _6265 = t1_isr_count[0:0];
    assign _6268 = _6265 ? _5219 : _5218;
    assign _6264 = t1_isr_count[1:1];
    assign _6272 = _6264 ? _6271 : _6268;
    assign _6263 = t1_isr_count[2:2];
    assign _6276 = _6263 ? _6275 : _6272;
    assign _6262 = t1_isr_count[3:3];
    assign _6280 = _6262 ? _6279 : _6276;
    assign _6261 = t1_isr_count[4:4];
    assign _6284 = _6261 ? _6283 : _6280;
    assign _6285 = _6284[15:0];
    assign _6286 = ~ _6285;
    assign _6287 = t1_isr & _6286;
    assign _6257 = _6255[31:16];
    assign _6258 = { _419,
                     _6257 };
    assign _6253 = _6251[31:8];
    assign _6254 = { _922,
                     _6253 };
    assign _6249 = _6247[31:4];
    assign _6250 = { _1021,
                     _6249 };
    assign _6245 = _6243[31:2];
    assign _6246 = { _8378,
                     _6245 };
    assign _6241 = _6239[31:1];
    assign _6242 = { _968,
                     _6241 };
    assign _6239 = { _419,
                     t1_isr };
    assign _6237 = _6232[0:0];
    assign _6243 = _6237 ? _6242 : _6239;
    assign _6236 = _6232[1:1];
    assign _6247 = _6236 ? _6246 : _6243;
    assign _6235 = _6232[2:2];
    assign _6251 = _6235 ? _6250 : _6247;
    assign _6234 = _6232[3:3];
    assign _6255 = _6234 ? _6254 : _6251;
    assign _6232 = _1384 - t1_isr_count;
    assign _6233 = _6232[4:4];
    assign _6259 = _6233 ? _6258 : _6255;
    assign _6260 = _6259[15:0];
    assign _6288 = _4857 ? _6287 : _6260;
    assign _6230 = _2677 == _8236;
    assign _6413 = _6230 ? _6412 : _6288;
    assign _153 = _6413;
    always @(posedge _253) begin
        if (_251)
            t1_rx_mem_0 <= _419;
        else
            if (_748)
                t1_rx_mem_0 <= _153;
    end
    assign _6443 = t1_rx_rd + _338;
    assign _6440 = ~ _6439;
    assign _6435 = _1887 == _338;
    assign _6436 = _197 & _6435;
    assign _6430 = _1887 == _338;
    assign _6428 = _1896 == _341;
    assign _6431 = _6428 & _6430;
    assign _6432 = ~ _6431;
    assign _6424 = t1_rx_level == _773;
    assign _6425 = ~ _6424;
    assign _6421 = cfg_pair == _968;
    assign _6418 = _433 == _5275;
    assign _6414 = _432[7:7];
    assign _6415 = ~ _6414;
    assign _6416 = _4730 & _6415;
    assign _6419 = _6416 & _6418;
    assign _6422 = _6419 & _6421;
    assign _6426 = _6422 & _6425;
    assign _154 = _6426;
    assign _6433 = _154 & _6432;
    assign _6437 = _6433 | _6436;
    assign _6441 = _6437 & _6440;
    assign _6444 = _6441 ? _6443 : t1_rx_rd;
    assign _155 = _6444;
    always @(posedge _253) begin
        if (_251)
            t1_rx_rd <= _8378;
        else
            t1_rx_rd <= _155;
    end
    always @* begin
        case (t1_rx_rd)
        0:
            _768 <= t1_rx_mem_0;
        1:
            _768 <= t1_rx_mem_1;
        2:
            _768 <= t1_rx_mem_2;
        default:
            _768 <= t1_rx_mem_3;
        endcase
    end
    assign _547 = t0_rx_wr == _1240;
    assign _548 = _524 & _547;
    always @(posedge _253) begin
        if (_251)
            t0_rx_mem_3 <= _419;
        else
            if (_548)
                t0_rx_mem_3 <= _164;
    end
    assign _541 = t0_rx_wr == _341;
    assign _542 = _524 & _541;
    always @(posedge _253) begin
        if (_251)
            t0_rx_mem_2 <= _419;
        else
            if (_542)
                t0_rx_mem_2 <= _164;
    end
    assign _535 = t0_rx_wr == _338;
    assign _536 = _524 & _535;
    always @(posedge _253) begin
        if (_251)
            t0_rx_mem_1 <= _419;
        else
            if (_536)
                t0_rx_mem_1 <= _164;
    end
    assign _6446 = t0_rx_wr + _338;
    assign _6447 = _524 ? _6446 : t0_rx_wr;
    assign _156 = _6447;
    always @(posedge _253) begin
        if (_251)
            t0_rx_wr <= _8378;
        else
            t0_rx_wr <= _156;
    end
    assign _529 = t0_rx_wr == _8378;
    assign _530 = _524 & _529;
    assign _6684 = _6683[15:0];
    assign _6686 = { _6684,
                     _419 };
    assign _6680 = _6679[23:0];
    assign _6682 = { _6680,
                     _922 };
    assign _6676 = _6675[27:0];
    assign _6678 = { _6676,
                     _1021 };
    assign _6672 = _6671[29:0];
    assign _6674 = { _6672,
                     _8378 };
    assign _6668 = _6558[0:0];
    assign _6671 = _6668 ? _5219 : _5218;
    assign _6667 = _6558[1:1];
    assign _6675 = _6667 ? _6674 : _6671;
    assign _6666 = _6558[2:2];
    assign _6679 = _6666 ? _6678 : _6675;
    assign _6665 = _6558[3:3];
    assign _6683 = _6665 ? _6682 : _6679;
    assign _6664 = _6558[4:4];
    assign _6687 = _6664 ? _6686 : _6683;
    assign _6688 = _6687[15:0];
    assign _6689 = ~ _6688;
    assign _6690 = _6524 & _6689;
    assign _6660 = _6658[31:16];
    assign _6661 = { _419,
                     _6660 };
    assign _6656 = _6654[31:8];
    assign _6657 = { _922,
                     _6656 };
    assign _6652 = _6650[31:4];
    assign _6653 = { _1021,
                     _6652 };
    assign _6648 = _6646[31:2];
    assign _6649 = { _8378,
                     _6648 };
    assign _6644 = _6642[31:1];
    assign _6645 = { _968,
                     _6644 };
    assign _6642 = { _419,
                     _6524 };
    assign _6640 = _6635[0:0];
    assign _6646 = _6640 ? _6645 : _6642;
    assign _6639 = _6635[1:1];
    assign _6650 = _6639 ? _6649 : _6646;
    assign _6638 = _6635[2:2];
    assign _6654 = _6638 ? _6653 : _6650;
    assign _6637 = _6635[3:3];
    assign _6658 = _6637 ? _6657 : _6654;
    assign _6635 = _1384 - _6558;
    assign _6636 = _6635[4:4];
    assign _6662 = _6636 ? _6661 : _6658;
    assign _6663 = _6662[15:0];
    assign _6691 = _1352 ? _6690 : _6663;
    assign _6626 = _6625[15:0];
    assign _6628 = { _6626,
                     _419 };
    assign _6622 = _6621[23:0];
    assign _6624 = { _6622,
                     _922 };
    assign _6618 = _6617[27:0];
    assign _6620 = { _6618,
                     _1021 };
    assign _6614 = _6613[29:0];
    assign _6616 = { _6614,
                     _8378 };
    assign _6610 = t0_isr_count[0:0];
    assign _6613 = _6610 ? _5219 : _5218;
    assign _6609 = t0_isr_count[1:1];
    assign _6617 = _6609 ? _6616 : _6613;
    assign _6608 = t0_isr_count[2:2];
    assign _6621 = _6608 ? _6620 : _6617;
    assign _6607 = t0_isr_count[3:3];
    assign _6625 = _6607 ? _6624 : _6621;
    assign _6606 = t0_isr_count[4:4];
    assign _6629 = _6606 ? _6628 : _6625;
    assign _6630 = _6629[15:0];
    assign _6631 = ~ _6630;
    assign _6632 = t0_isr & _6631;
    assign _6602 = _6600[31:16];
    assign _6603 = { _419,
                     _6602 };
    assign _6598 = _6596[31:8];
    assign _6599 = { _922,
                     _6598 };
    assign _6594 = _6592[31:4];
    assign _6595 = { _1021,
                     _6594 };
    assign _6590 = _6588[31:2];
    assign _6591 = { _8378,
                     _6590 };
    assign _6586 = _6584[31:1];
    assign _6587 = { _968,
                     _6586 };
    assign _1377 = _1376[15:0];
    assign _1379 = { _1377,
                     _419 };
    assign _1373 = _1372[23:0];
    assign _1375 = { _1373,
                     _922 };
    assign _1369 = _1368[27:0];
    assign _1371 = { _1369,
                     _1021 };
    assign _1365 = _1364[29:0];
    assign _1367 = { _1365,
                     _8378 };
    assign _1361 = _1223[0:0];
    assign _1364 = _1361 ? _5219 : _5218;
    assign _1360 = _1223[1:1];
    assign _1368 = _1360 ? _1367 : _1364;
    assign _1359 = _1223[2:2];
    assign _1372 = _1359 ? _1371 : _1368;
    assign _1358 = _1223[3:3];
    assign _1376 = _1358 ? _1375 : _1372;
    assign _1357 = _1223[4:4];
    assign _1380 = _1357 ? _1379 : _1376;
    assign _1381 = _1380[15:0];
    assign _1382 = ~ _1381;
    assign _6522 = _1536 & _1382;
    assign _6517 = _6516[15:0];
    assign _6519 = { _6517,
                     _419 };
    assign _6513 = _6512[23:0];
    assign _6515 = { _6513,
                     _922 };
    assign _6509 = _6508[27:0];
    assign _6511 = { _6509,
                     _1021 };
    assign _6505 = _6504[29:0];
    assign _6507 = { _6505,
                     _8378 };
    assign _6501 = _6500[30:0];
    assign _6503 = { _6501,
                     _968 };
    assign _6500 = { _419,
                     t0_isr };
    assign _6498 = _1223[0:0];
    assign _6504 = _6498 ? _6503 : _6500;
    assign _6497 = _1223[1:1];
    assign _6508 = _6497 ? _6507 : _6504;
    assign _6496 = _1223[2:2];
    assign _6512 = _6496 ? _6511 : _6508;
    assign _6495 = _1223[3:3];
    assign _6516 = _6495 ? _6515 : _6512;
    assign _6494 = _1223[4:4];
    assign _6520 = _6494 ? _6519 : _6516;
    assign _6521 = _6520[15:0];
    assign _6523 = _6521 | _6522;
    assign _6490 = _6488[31:16];
    assign _6491 = { _419,
                     _6490 };
    assign _6486 = _6484[31:8];
    assign _6487 = { _922,
                     _6486 };
    assign _6482 = _6480[31:4];
    assign _6483 = { _1021,
                     _6482 };
    assign _6478 = _6476[31:2];
    assign _6479 = { _8378,
                     _6478 };
    assign _6474 = _6472[31:1];
    assign _6475 = { _968,
                     _6474 };
    assign _1525 = _1618 < _1223;
    assign _1522 = _1158[7:7];
    assign _1521 = _1158[6:6];
    assign _1520 = _1158[5:5];
    assign _1519 = _1158[4:4];
    assign _1518 = _1158[3:3];
    assign _1517 = _1158[2:2];
    assign _1516 = _1158[1:1];
    assign _1515 = _1158[0:0];
    always @* begin
        case (cfg_t0_in_base)
        0:
            _1523 <= _1515;
        1:
            _1523 <= _1516;
        2:
            _1523 <= _1517;
        3:
            _1523 <= _1518;
        4:
            _1523 <= _1519;
        5:
            _1523 <= _1520;
        6:
            _1523 <= _1521;
        default:
            _1523 <= _1522;
        endcase
    end
    assign _1526 = _1523 & _1525;
    assign _1513 = _1540 < _1223;
    assign _1510 = _1158[7:7];
    assign _1509 = _1158[6:6];
    assign _1508 = _1158[5:5];
    assign _1507 = _1158[4:4];
    assign _1506 = _1158[3:3];
    assign _1505 = _1158[2:2];
    assign _1504 = _1158[1:1];
    assign _1503 = _1158[0:0];
    assign _1502 = cfg_t0_in_base + _1025;
    always @* begin
        case (_1502)
        0:
            _1511 <= _1503;
        1:
            _1511 <= _1504;
        2:
            _1511 <= _1505;
        3:
            _1511 <= _1506;
        4:
            _1511 <= _1507;
        5:
            _1511 <= _1508;
        6:
            _1511 <= _1509;
        default:
            _1511 <= _1510;
        endcase
    end
    assign _1514 = _1511 & _1513;
    assign _1499 = _5456 < _1223;
    assign _1496 = _1158[7:7];
    assign _1495 = _1158[6:6];
    assign _1494 = _1158[5:5];
    assign _1493 = _1158[4:4];
    assign _1492 = _1158[3:3];
    assign _1491 = _1158[2:2];
    assign _1490 = _1158[1:1];
    assign _1489 = _1158[0:0];
    assign _1488 = cfg_t0_in_base + _8236;
    always @* begin
        case (_1488)
        0:
            _1497 <= _1489;
        1:
            _1497 <= _1490;
        2:
            _1497 <= _1491;
        3:
            _1497 <= _1492;
        4:
            _1497 <= _1493;
        5:
            _1497 <= _1494;
        6:
            _1497 <= _1495;
        default:
            _1497 <= _1496;
        endcase
    end
    assign _1500 = _1497 & _1499;
    assign _1485 = _5442 < _1223;
    assign _1482 = _1158[7:7];
    assign _1481 = _1158[6:6];
    assign _1480 = _1158[5:5];
    assign _1479 = _1158[4:4];
    assign _1478 = _1158[3:3];
    assign _1477 = _1158[2:2];
    assign _1476 = _1158[1:1];
    assign _1475 = _1158[0:0];
    assign _1474 = cfg_t0_in_base + _1337;
    always @* begin
        case (_1474)
        0:
            _1483 <= _1475;
        1:
            _1483 <= _1476;
        2:
            _1483 <= _1477;
        3:
            _1483 <= _1478;
        4:
            _1483 <= _1479;
        5:
            _1483 <= _1480;
        6:
            _1483 <= _1481;
        default:
            _1483 <= _1482;
        endcase
    end
    assign _1486 = _1483 & _1485;
    assign _1471 = _5428 < _1223;
    assign _1468 = _1158[7:7];
    assign _1467 = _1158[6:6];
    assign _1466 = _1158[5:5];
    assign _1465 = _1158[4:4];
    assign _1464 = _1158[3:3];
    assign _1463 = _1158[2:2];
    assign _1462 = _1158[1:1];
    assign _1461 = _1158[0:0];
    assign _1460 = cfg_t0_in_base + _8387;
    always @* begin
        case (_1460)
        0:
            _1469 <= _1461;
        1:
            _1469 <= _1462;
        2:
            _1469 <= _1463;
        3:
            _1469 <= _1464;
        4:
            _1469 <= _1465;
        5:
            _1469 <= _1466;
        6:
            _1469 <= _1467;
        default:
            _1469 <= _1468;
        endcase
    end
    assign _1472 = _1469 & _1471;
    assign _1457 = _5414 < _1223;
    assign _1454 = _1158[7:7];
    assign _1453 = _1158[6:6];
    assign _1452 = _1158[5:5];
    assign _1451 = _1158[4:4];
    assign _1450 = _1158[3:3];
    assign _1449 = _1158[2:2];
    assign _1448 = _1158[1:1];
    assign _1447 = _1158[0:0];
    assign _1446 = cfg_t0_in_base + _1075;
    always @* begin
        case (_1446)
        0:
            _1455 <= _1447;
        1:
            _1455 <= _1448;
        2:
            _1455 <= _1449;
        3:
            _1455 <= _1450;
        4:
            _1455 <= _1451;
        5:
            _1455 <= _1452;
        6:
            _1455 <= _1453;
        default:
            _1455 <= _1454;
        endcase
    end
    assign _1458 = _1455 & _1457;
    assign _1443 = _5400 < _1223;
    assign _1440 = _1158[7:7];
    assign _1439 = _1158[6:6];
    assign _1438 = _1158[5:5];
    assign _1437 = _1158[4:4];
    assign _1436 = _1158[3:3];
    assign _1435 = _1158[2:2];
    assign _1434 = _1158[1:1];
    assign _1433 = _1158[0:0];
    assign _1432 = cfg_t0_in_base + _1323;
    always @* begin
        case (_1432)
        0:
            _1441 <= _1433;
        1:
            _1441 <= _1434;
        2:
            _1441 <= _1435;
        3:
            _1441 <= _1436;
        4:
            _1441 <= _1437;
        5:
            _1441 <= _1438;
        6:
            _1441 <= _1439;
        default:
            _1441 <= _1440;
        endcase
    end
    assign _1444 = _1441 & _1443;
    assign _1429 = _5386 < _1223;
    assign _1426 = _1158[7:7];
    assign _1425 = _1158[6:6];
    assign _1424 = _1158[5:5];
    assign _1423 = _1158[4:4];
    assign _1422 = _1158[3:3];
    assign _1421 = _1158[2:2];
    assign _1420 = _1158[1:1];
    assign _1419 = _1158[0:0];
    assign _6453 = _987[2:0];
    assign _6450 = _980 == _5951;
    assign _6448 = _974 & _978;
    assign _6451 = _6448 & _6450;
    assign _6452 = _6451 & _985;
    assign _6454 = _6452 ? _6453 : cfg_t0_in_base;
    assign _157 = _6454;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_in_base <= _773;
        else
            cfg_t0_in_base <= _157;
    end
    assign _1418 = cfg_t0_in_base + _1148;
    always @* begin
        case (_1418)
        0:
            _1427 <= _1419;
        1:
            _1427 <= _1420;
        2:
            _1427 <= _1421;
        3:
            _1427 <= _1422;
        4:
            _1427 <= _1423;
        5:
            _1427 <= _1424;
        6:
            _1427 <= _1425;
        default:
            _1427 <= _1426;
        endcase
    end
    assign _1430 = _1427 & _1429;
    assign _1527 = { _1430,
                     _1444,
                     _1458,
                     _1472,
                     _1486,
                     _1500,
                     _1514,
                     _1526 };
    assign _1528 = { _922,
                     _1527 };
    assign _1415 = _238[8:7];
    always @* begin
        case (_1415)
        0:
            _1536 <= _1528;
        1:
            _1536 <= t0_x;
        2:
            _1536 <= t0_y;
        default:
            _1536 <= _419;
        endcase
    end
    assign _6472 = { _1536,
                     t0_isr };
    assign _6471 = _1223[0:0];
    assign _6476 = _6471 ? _6475 : _6472;
    assign _6470 = _1223[1:1];
    assign _6480 = _6470 ? _6479 : _6476;
    assign _6469 = _1223[2:2];
    assign _6484 = _6469 ? _6483 : _6480;
    assign _6468 = _1223[3:3];
    assign _6488 = _6468 ? _6487 : _6484;
    assign _6467 = _1223[4:4];
    assign _6492 = _6467 ? _6491 : _6488;
    assign _6493 = _6492[15:0];
    assign _6524 = _1352 ? _6523 : _6493;
    assign _6526 = _1229 ? _419 : _6524;
    assign _6465 = _1187 ? t0_isr : _419;
    assign _6460 = _1314 == _1337;
    assign _6461 = _6460 ? _1974 : t0_isr;
    assign _6462 = _1320 ? _6461 : t0_isr;
    assign _6458 = _1024 == _1075;
    assign _6463 = _6458 ? _6462 : t0_isr;
    assign _6457 = _1024 == _8387;
    assign _6466 = _6457 ? _6465 : _6463;
    assign _6456 = _1024 == _8236;
    assign _6527 = _6456 ? _6526 : _6466;
    assign _6528 = _1233 ? _6527 : t0_isr;
    assign _6529 = _1019 ? t0_isr : _6528;
    assign _6530 = _1013 ? t0_isr : _6529;
    assign _6532 = _1007 ? _419 : _6530;
    assign _158 = _6532;
    assign _159 = _158;
    always @(posedge _253) begin
        if (_251)
            t0_isr <= _419;
        else
            t0_isr <= _159;
    end
    assign _6584 = { _419,
                     t0_isr };
    assign _6582 = _6577[0:0];
    assign _6588 = _6582 ? _6587 : _6584;
    assign _6581 = _6577[1:1];
    assign _6592 = _6581 ? _6591 : _6588;
    assign _6580 = _6577[2:2];
    assign _6596 = _6580 ? _6595 : _6592;
    assign _6579 = _6577[3:3];
    assign _6600 = _6579 ? _6599 : _6596;
    assign _6556 = _6554[4:0];
    assign _6553 = { gnd,
                     _1223 };
    assign _6552 = { gnd,
                     t0_isr_count };
    assign _6554 = _6552 + _6553;
    assign _6555 = _1984 < _6554;
    assign _6558 = _6555 ? _1384 : _6556;
    assign _6538 = _987[4:0];
    assign _6535 = _980 == _5958;
    assign _6533 = _974 & _978;
    assign _6536 = _6533 & _6535;
    assign _6537 = _6536 & _985;
    assign _6539 = _6537 ? _6538 : cfg_t0_threshold;
    assign _160 = _6539;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_threshold <= _494;
        else
            cfg_t0_threshold <= _160;
    end
    assign _1226 = { gnd,
                     cfg_t0_threshold };
    assign _1221 = { gnd,
                     _1218 };
    assign _1218 = _238[3:0];
    assign _1220 = _1218 == _1021;
    assign _1223 = _1220 ? _1384 : _1221;
    assign _1224 = { gnd,
                     _1223 };
    assign _1217 = { gnd,
                     t0_isr_count };
    assign _1225 = _1217 + _1224;
    assign _1227 = _1225 < _1226;
    assign _1228 = ~ _1227;
    assign _1212 = cfg_t0_shift[3:3];
    assign _1211 = _1024 == _8236;
    assign _1213 = _1211 & _1212;
    assign _1229 = _1213 & _1228;
    assign _6560 = _1229 ? _1618 : _6558;
    assign _1187 = _238[8:8];
    assign _6549 = _1187 ? t0_isr_count : _1618;
    assign _6543 = _1314 == _1337;
    assign _6545 = _6543 ? _1618 : t0_isr_count;
    assign _6546 = _1320 ? _6545 : t0_isr_count;
    assign _6542 = _1024 == _1075;
    assign _6547 = _6542 ? _6546 : t0_isr_count;
    assign _6541 = _1024 == _8387;
    assign _6550 = _6541 ? _6549 : _6547;
    assign _6540 = _1024 == _8236;
    assign _6561 = _6540 ? _6560 : _6550;
    assign _6562 = _1233 ? _6561 : t0_isr_count;
    assign _6563 = _1019 ? t0_isr_count : _6562;
    assign _6564 = _1013 ? t0_isr_count : _6563;
    assign _6566 = _1007 ? _1618 : _6564;
    assign _161 = _6566;
    assign _162 = _161;
    always @(posedge _253) begin
        if (_251)
            t0_isr_count <= _1618;
        else
            t0_isr_count <= _162;
    end
    assign _6577 = _1384 - t0_isr_count;
    assign _6578 = _6577[4:4];
    assign _6604 = _6578 ? _6603 : _6600;
    assign _6605 = _6604[15:0];
    assign _6572 = _987[5:0];
    assign _6569 = _980 == _5986;
    assign _6567 = _974 & _978;
    assign _6570 = _6567 & _6569;
    assign _6571 = _6570 & _985;
    assign _6573 = _6571 ? _6572 : cfg_t0_shift;
    assign _163 = _6573;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_shift <= _908;
        else
            cfg_t0_shift <= _163;
    end
    assign _1352 = cfg_t0_shift[1:1];
    assign _6633 = _1352 ? _6632 : _6605;
    assign _6575 = _1024 == _8236;
    assign _6692 = _6575 ? _6691 : _6633;
    assign _164 = _6692;
    always @(posedge _253) begin
        if (_251)
            t0_rx_mem_0 <= _419;
        else
            if (_530)
                t0_rx_mem_0 <= _164;
    end
    assign _6725 = t0_rx_rd + _338;
    assign _6722 = ~ _6721;
    assign _6717 = _1887 == _8378;
    assign _6718 = _197 & _6717;
    assign _6713 = ~ _5037;
    assign _6709 = _1887 == _8378;
    assign _6707 = _1896 == _341;
    assign _6710 = _6707 & _6709;
    assign _6711 = ~ _6710;
    assign _6703 = t0_rx_level == _773;
    assign _6704 = ~ _6703;
    assign _6700 = cfg_pair == _968;
    assign _433 = _432[6:0];
    assign _6697 = _433 == _6213;
    assign _6693 = _432[7:7];
    assign _6694 = ~ _6693;
    assign _4729 = host_bit_count == _5386;
    assign _4730 = _417 & _4729;
    assign _6695 = _4730 & _6694;
    assign _6698 = _6695 & _6697;
    assign _6701 = _6698 & _6700;
    assign _6705 = _6701 & _6704;
    assign _165 = _6705;
    assign _6712 = _165 & _6711;
    assign _6714 = _6712 & _6713;
    assign _6715 = _257 | _6714;
    assign _6719 = _6715 | _6718;
    assign _6723 = _6719 & _6722;
    assign _6726 = _6723 ? _6725 : t0_rx_rd;
    assign _166 = _6726;
    always @(posedge _253) begin
        if (_251)
            t0_rx_rd <= _8378;
        else
            t0_rx_rd <= _166;
    end
    always @* begin
        case (t0_rx_rd)
        0:
            _550 <= t0_rx_mem_0;
        1:
            _550 <= t0_rx_mem_1;
        2:
            _550 <= t0_rx_mem_2;
        default:
            _550 <= t0_rx_mem_3;
        endcase
    end
    always @* begin
        case (_1887)
        0:
            _6740 <= _550;
        1:
            _6740 <= _768;
        2:
            _6740 <= _593;
        default:
            _6740 <= _811;
        endcase
    end
    assign _6741 = _197 ? _6740 : _987;
    assign _6739 = _167 ? buf_ptr : _198;
    assign _6738 = ~ _167;
    assign _6734 = _1896 == _1240;
    assign _6732 = _1896 == _8378;
    assign _6735 = _6732 | _6734;
    assign _6729 = _980 == _4734;
    assign _6727 = _974 & _978;
    assign _6730 = _6727 & _6729;
    assign _6736 = _6730 & _6735;
    assign _6737 = _197 | _6736;
    assign _167 = _6737;
    RM_IHPSG13_1P_1024x16_c2_bm_bist
        sram_buf
        ( .A_CLK(_253),
          .A_MEN(vdd),
          .A_WEN(_167),
          .A_REN(_6738),
          .A_ADDR(_6739),
          .A_DIN(_6741),
          .A_DLY(vdd),
          .A_BM(_8283),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_861),
          .A_BIST_DIN(_419),
          .A_BIST_BM(_419),
          .A_DOUT(_6747[15:0]) );
    assign _168 = _6747;
    assign _169 = _168;
    assign _5022 = _1887 == _338;
    assign _5023 = _200 & _5022;
    assign _6806 = _5023 ? _169 : _987;
    assign _6807 = _257 ? _95 : _6806;
    always @(posedge _253) begin
        if (_251)
            t1_tx_mem_0 <= _419;
        else
            if (_6812)
                t1_tx_mem_0 <= _6807;
    end
    assign _6781 = t1_tx_rd + _338;
    assign _6775 = ~ _2712;
    assign _6752 = ~ _2712;
    assign _6749 = _2677 == _8387;
    assign _6750 = _2676 & _6749;
    assign _6751 = _6750 & _2709;
    assign _6753 = _6751 & _6752;
    assign _6771 = _6753 | _6770;
    assign _6774 = _6771 | _6773;
    assign _170 = _6774;
    assign _6776 = _170 & _6775;
    assign _6782 = _6776 ? _6781 : t1_tx_rd;
    assign _171 = _6782;
    always @(posedge _253) begin
        if (_251)
            t1_tx_rd <= _8378;
        else
            t1_tx_rd <= _171;
    end
    always @* begin
        case (t1_tx_rd)
        0:
            _6832 <= t1_tx_mem_0;
        1:
            _6832 <= t1_tx_mem_1;
        2:
            _6832 <= t1_tx_mem_2;
        default:
            _6832 <= t1_tx_mem_3;
        endcase
    end
    assign _2712 = t1_tx_level == _773;
    assign _6769 = ~ _2712;
    assign _6763 = _6761[4:0];
    assign _6760 = { gnd,
                     _2745 };
    assign _6759 = { gnd,
                     t1_osr_count };
    assign _6761 = _6759 + _6760;
    assign _6762 = _1984 < _6761;
    assign _6765 = _6762 ? _1384 : _6763;
    assign _6766 = _6765 < cfg_t1_threshold;
    assign _6767 = ~ _6766;
    assign _6755 = _2677 == _1337;
    assign _6756 = _2755 & _6755;
    assign _6757 = _6756 & _2723;
    assign _6768 = _6757 & _6767;
    assign _6770 = _6768 & _6769;
    assign _6800 = _6770 ? _1618 : _6765;
    assign _6797 = _2709 ? _1618 : _6784;
    assign _6791 = _2766 == _8387;
    assign _6793 = _6791 ? _1618 : _6784;
    assign _6794 = _2772 ? _6793 : _6784;
    assign _6789 = _2677 == _1075;
    assign _6795 = _6789 ? _6794 : _6784;
    assign _6788 = _2677 == _8387;
    assign _6798 = _6788 ? _6797 : _6795;
    assign _6786 = _2677 == _1337;
    assign _6801 = _6786 ? _6800 : _6798;
    assign _6784 = _6773 ? _1618 : t1_osr_count;
    assign _6802 = _2755 ? _6801 : _6784;
    assign _6803 = _2664 ? t1_osr_count : _6802;
    assign _6804 = _2658 ? t1_osr_count : _6803;
    assign _6805 = _2652 ? cfg_t1_threshold : _6804;
    assign _172 = _6805;
    assign _173 = _172;
    always @(posedge _253) begin
        if (_251)
            t1_osr_count <= _1618;
        else
            t1_osr_count <= _173;
    end
    assign _2728 = t1_osr_count < cfg_t1_threshold;
    assign _2729 = ~ _2728;
    assign _2723 = cfg_t1_shift[2:2];
    assign _2722 = _2677 == _1337;
    assign _2724 = _2722 & _2723;
    assign _2730 = _2724 & _2729;
    assign _6772 = _2676 & _2730;
    assign _6773 = _6772 & _6769;
    assign _6833 = _6773 ? _6832 : t1_osr;
    assign _6902 = _2755 ? _6901 : _6833;
    assign _6903 = _2664 ? t1_osr : _6902;
    assign _6904 = _2658 ? t1_osr : _6903;
    assign _6906 = _2652 ? _419 : _6904;
    assign _174 = _6906;
    assign _175 = _174;
    always @(posedge _253) begin
        if (_251)
            t1_osr <= _419;
        else
            t1_osr <= _175;
    end
    assign _3089 = _3088[15:0];
    assign _3091 = { _3089,
                     _419 };
    assign _3085 = _3084[23:0];
    assign _3087 = { _3085,
                     _922 };
    assign _3081 = _3080[27:0];
    assign _3083 = { _3081,
                     _1021 };
    assign _3077 = _3076[29:0];
    assign _3079 = { _3077,
                     _8378 };
    assign _3073 = _2745[0:0];
    assign _3076 = _3073 ? _5219 : _5218;
    assign _3072 = _2745[1:1];
    assign _3080 = _3072 ? _3079 : _3076;
    assign _3071 = _2745[2:2];
    assign _3084 = _3071 ? _3083 : _3080;
    assign _3070 = _2745[3:3];
    assign _3088 = _3070 ? _3087 : _3084;
    assign _3069 = _2745[4:4];
    assign _3092 = _3069 ? _3091 : _3088;
    assign _3093 = _3092[15:0];
    assign _3094 = ~ _3093;
    assign _6360 = _4974 & _3094;
    assign _6355 = _6354[15:0];
    assign _6357 = { _6355,
                     _419 };
    assign _6351 = _6350[23:0];
    assign _6353 = { _6351,
                     _922 };
    assign _6347 = _6346[27:0];
    assign _6349 = { _6347,
                     _1021 };
    assign _6343 = _6342[29:0];
    assign _6345 = { _6343,
                     _8378 };
    assign _6339 = _6338[30:0];
    assign _6341 = { _6339,
                     _968 };
    assign _6338 = { _419,
                     t1_isr };
    assign _6336 = _2745[0:0];
    assign _6342 = _6336 ? _6341 : _6338;
    assign _6335 = _2745[1:1];
    assign _6346 = _6335 ? _6345 : _6342;
    assign _6334 = _2745[2:2];
    assign _6350 = _6334 ? _6349 : _6346;
    assign _6333 = _2745[3:3];
    assign _6354 = _6333 ? _6353 : _6350;
    assign _6332 = _2745[4:4];
    assign _6358 = _6332 ? _6357 : _6354;
    assign _6359 = _6358[15:0];
    assign _6361 = _6359 | _6360;
    assign _6328 = _6326[31:16];
    assign _6329 = { _419,
                     _6328 };
    assign _6324 = _6322[31:8];
    assign _6325 = { _922,
                     _6324 };
    assign _6320 = _6318[31:4];
    assign _6321 = { _1021,
                     _6320 };
    assign _6316 = _6314[31:2];
    assign _6317 = { _8378,
                     _6316 };
    assign _6312 = _6310[31:1];
    assign _6313 = { _968,
                     _6312 };
    assign _4969 = _1618 < _2745;
    assign _4966 = _1158[7:7];
    assign _4965 = _1158[6:6];
    assign _4964 = _1158[5:5];
    assign _4963 = _1158[4:4];
    assign _4962 = _1158[3:3];
    assign _4961 = _1158[2:2];
    assign _4960 = _1158[1:1];
    assign _4959 = _1158[0:0];
    always @* begin
        case (cfg_t1_in_base)
        0:
            _4967 <= _4959;
        1:
            _4967 <= _4960;
        2:
            _4967 <= _4961;
        3:
            _4967 <= _4962;
        4:
            _4967 <= _4963;
        5:
            _4967 <= _4964;
        6:
            _4967 <= _4965;
        default:
            _4967 <= _4966;
        endcase
    end
    assign _4970 = _4967 & _4969;
    assign _4957 = _1540 < _2745;
    assign _4954 = _1158[7:7];
    assign _4953 = _1158[6:6];
    assign _4952 = _1158[5:5];
    assign _4951 = _1158[4:4];
    assign _4950 = _1158[3:3];
    assign _4949 = _1158[2:2];
    assign _4948 = _1158[1:1];
    assign _4947 = _1158[0:0];
    assign _4946 = cfg_t1_in_base + _1025;
    always @* begin
        case (_4946)
        0:
            _4955 <= _4947;
        1:
            _4955 <= _4948;
        2:
            _4955 <= _4949;
        3:
            _4955 <= _4950;
        4:
            _4955 <= _4951;
        5:
            _4955 <= _4952;
        6:
            _4955 <= _4953;
        default:
            _4955 <= _4954;
        endcase
    end
    assign _4958 = _4955 & _4957;
    assign _4943 = _5456 < _2745;
    assign _4940 = _1158[7:7];
    assign _4939 = _1158[6:6];
    assign _4938 = _1158[5:5];
    assign _4937 = _1158[4:4];
    assign _4936 = _1158[3:3];
    assign _4935 = _1158[2:2];
    assign _4934 = _1158[1:1];
    assign _4933 = _1158[0:0];
    assign _4932 = cfg_t1_in_base + _8236;
    always @* begin
        case (_4932)
        0:
            _4941 <= _4933;
        1:
            _4941 <= _4934;
        2:
            _4941 <= _4935;
        3:
            _4941 <= _4936;
        4:
            _4941 <= _4937;
        5:
            _4941 <= _4938;
        6:
            _4941 <= _4939;
        default:
            _4941 <= _4940;
        endcase
    end
    assign _4944 = _4941 & _4943;
    assign _4929 = _5442 < _2745;
    assign _4926 = _1158[7:7];
    assign _4925 = _1158[6:6];
    assign _4924 = _1158[5:5];
    assign _4923 = _1158[4:4];
    assign _4922 = _1158[3:3];
    assign _4921 = _1158[2:2];
    assign _4920 = _1158[1:1];
    assign _4919 = _1158[0:0];
    assign _4918 = cfg_t1_in_base + _1337;
    always @* begin
        case (_4918)
        0:
            _4927 <= _4919;
        1:
            _4927 <= _4920;
        2:
            _4927 <= _4921;
        3:
            _4927 <= _4922;
        4:
            _4927 <= _4923;
        5:
            _4927 <= _4924;
        6:
            _4927 <= _4925;
        default:
            _4927 <= _4926;
        endcase
    end
    assign _4930 = _4927 & _4929;
    assign _4915 = _5428 < _2745;
    assign _4912 = _1158[7:7];
    assign _4911 = _1158[6:6];
    assign _4910 = _1158[5:5];
    assign _4909 = _1158[4:4];
    assign _4908 = _1158[3:3];
    assign _4907 = _1158[2:2];
    assign _4906 = _1158[1:1];
    assign _4905 = _1158[0:0];
    assign _4904 = cfg_t1_in_base + _8387;
    always @* begin
        case (_4904)
        0:
            _4913 <= _4905;
        1:
            _4913 <= _4906;
        2:
            _4913 <= _4907;
        3:
            _4913 <= _4908;
        4:
            _4913 <= _4909;
        5:
            _4913 <= _4910;
        6:
            _4913 <= _4911;
        default:
            _4913 <= _4912;
        endcase
    end
    assign _4916 = _4913 & _4915;
    assign _4901 = _5414 < _2745;
    assign _4898 = _1158[7:7];
    assign _4897 = _1158[6:6];
    assign _4896 = _1158[5:5];
    assign _4895 = _1158[4:4];
    assign _4894 = _1158[3:3];
    assign _4893 = _1158[2:2];
    assign _4892 = _1158[1:1];
    assign _4891 = _1158[0:0];
    assign _4890 = cfg_t1_in_base + _1075;
    always @* begin
        case (_4890)
        0:
            _4899 <= _4891;
        1:
            _4899 <= _4892;
        2:
            _4899 <= _4893;
        3:
            _4899 <= _4894;
        4:
            _4899 <= _4895;
        5:
            _4899 <= _4896;
        6:
            _4899 <= _4897;
        default:
            _4899 <= _4898;
        endcase
    end
    assign _4902 = _4899 & _4901;
    assign _4887 = _5400 < _2745;
    assign _4884 = _1158[7:7];
    assign _4883 = _1158[6:6];
    assign _4882 = _1158[5:5];
    assign _4881 = _1158[4:4];
    assign _4880 = _1158[3:3];
    assign _4879 = _1158[2:2];
    assign _4878 = _1158[1:1];
    assign _4877 = _1158[0:0];
    assign _4876 = cfg_t1_in_base + _1323;
    always @* begin
        case (_4876)
        0:
            _4885 <= _4877;
        1:
            _4885 <= _4878;
        2:
            _4885 <= _4879;
        3:
            _4885 <= _4880;
        4:
            _4885 <= _4881;
        5:
            _4885 <= _4882;
        6:
            _4885 <= _4883;
        default:
            _4885 <= _4884;
        endcase
    end
    assign _4888 = _4885 & _4887;
    assign _4873 = _5386 < _2745;
    assign _4870 = _1158[7:7];
    assign _4869 = _1158[6:6];
    assign _4868 = _1158[5:5];
    assign _4867 = _1158[4:4];
    assign _4866 = _1158[3:3];
    assign _4865 = _1158[2:2];
    assign _4864 = _1158[1:1];
    assign _4863 = _1158[0:0];
    assign _6912 = _987[2:0];
    assign _6908 = 7'b1010100;
    assign _6909 = _980 == _6908;
    assign _6907 = _974 & _978;
    assign _6910 = _6907 & _6909;
    assign _6911 = _6910 & _1876;
    assign _6913 = _6911 ? _6912 : cfg_t1_in_base;
    assign _176 = _6913;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_in_base <= _773;
        else
            cfg_t1_in_base <= _176;
    end
    assign _4862 = cfg_t1_in_base + _1148;
    always @* begin
        case (_4862)
        0:
            _4871 <= _4863;
        1:
            _4871 <= _4864;
        2:
            _4871 <= _4865;
        3:
            _4871 <= _4866;
        4:
            _4871 <= _4867;
        5:
            _4871 <= _4868;
        6:
            _4871 <= _4869;
        default:
            _4871 <= _4870;
        endcase
    end
    assign _4874 = _4871 & _4873;
    assign _4971 = { _4874,
                     _4888,
                     _4902,
                     _4916,
                     _4930,
                     _4944,
                     _4958,
                     _4970 };
    assign _4972 = { _922,
                     _4971 };
    assign _4859 = _189[8:7];
    always @* begin
        case (_4859)
        0:
            _4974 <= _4972;
        1:
            _4974 <= t1_x;
        2:
            _4974 <= t1_y;
        default:
            _4974 <= _419;
        endcase
    end
    assign _6310 = { _4974,
                     t1_isr };
    assign _6309 = _2745[0:0];
    assign _6314 = _6309 ? _6313 : _6310;
    assign _6308 = _2745[1:1];
    assign _6318 = _6308 ? _6317 : _6314;
    assign _6307 = _2745[2:2];
    assign _6322 = _6307 ? _6321 : _6318;
    assign _6306 = _2745[3:3];
    assign _6326 = _6306 ? _6325 : _6322;
    assign _6305 = _2745[4:4];
    assign _6330 = _6305 ? _6329 : _6326;
    assign _6331 = _6330[15:0];
    assign _4857 = cfg_t1_shift[1:1];
    assign _6362 = _4857 ? _6361 : _6331;
    assign _6919 = _987[4:0];
    assign _6915 = 7'b1010101;
    assign _6916 = _980 == _6915;
    assign _6914 = _974 & _978;
    assign _6917 = _6914 & _6916;
    assign _6918 = _6917 & _1876;
    assign _6920 = _6918 ? _6919 : cfg_t1_threshold;
    assign _177 = _6920;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_threshold <= _494;
        else
            cfg_t1_threshold <= _177;
    end
    assign _2748 = { gnd,
                     cfg_t1_threshold };
    assign _2746 = { gnd,
                     _2745 };
    assign _6295 = _6293[4:0];
    assign _2743 = { gnd,
                     _2740 };
    assign _2740 = _189[3:0];
    assign _2742 = _2740 == _1021;
    assign _2745 = _2742 ? _1384 : _2743;
    assign _6292 = { gnd,
                     _2745 };
    assign _6291 = { gnd,
                     t1_isr_count };
    assign _6293 = _6291 + _6292;
    assign _6294 = _1984 < _6293;
    assign _6297 = _6294 ? _1384 : _6295;
    assign _6935 = _2751 ? _1618 : _6297;
    assign _6932 = _2709 ? t1_isr_count : _1618;
    assign _6926 = _2766 == _1337;
    assign _6928 = _6926 ? _1618 : t1_isr_count;
    assign _6929 = _2772 ? _6928 : t1_isr_count;
    assign _6924 = _2677 == _1075;
    assign _6930 = _6924 ? _6929 : t1_isr_count;
    assign _6923 = _2677 == _8387;
    assign _6933 = _6923 ? _6932 : _6930;
    assign _6922 = _2677 == _8236;
    assign _6936 = _6922 ? _6935 : _6933;
    assign _6937 = _2755 ? _6936 : t1_isr_count;
    assign _6938 = _2664 ? t1_isr_count : _6937;
    assign _6939 = _2658 ? t1_isr_count : _6938;
    assign _6941 = _2652 ? _1618 : _6939;
    assign _178 = _6941;
    assign _179 = _178;
    always @(posedge _253) begin
        if (_251)
            t1_isr_count <= _1618;
        else
            t1_isr_count <= _179;
    end
    assign _2739 = { gnd,
                     t1_isr_count };
    assign _2747 = _2739 + _2746;
    assign _2749 = _2747 < _2748;
    assign _2750 = ~ _2749;
    assign _6947 = _987[5:0];
    assign _6943 = 7'b1011111;
    assign _6944 = _980 == _6943;
    assign _6942 = _974 & _978;
    assign _6945 = _6942 & _6944;
    assign _6946 = _6945 & _1876;
    assign _6948 = _6946 ? _6947 : cfg_t1_shift;
    assign _180 = _6948;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_shift <= _908;
        else
            cfg_t1_shift <= _180;
    end
    assign _2734 = cfg_t1_shift[3:3];
    assign _2733 = _2677 == _8236;
    assign _2735 = _2733 & _2734;
    assign _2751 = _2735 & _2750;
    assign _6960 = _2751 ? _419 : _6362;
    assign _2709 = _189[8:8];
    assign _6957 = _2709 ? t1_isr : _419;
    assign _6952 = _2766 == _1337;
    assign _6953 = _6952 ? _2944 : t1_isr;
    assign _6954 = _2772 ? _6953 : t1_isr;
    assign _6951 = _2677 == _1075;
    assign _6955 = _6951 ? _6954 : t1_isr;
    assign _6950 = _2677 == _8387;
    assign _6958 = _6950 ? _6957 : _6955;
    assign _6949 = _2677 == _8236;
    assign _6961 = _6949 ? _6960 : _6958;
    assign _6962 = _2755 ? _6961 : t1_isr;
    assign _6963 = _2664 ? t1_isr : _6962;
    assign _6964 = _2658 ? t1_isr : _6963;
    assign _6966 = _2652 ? _419 : _6964;
    assign _181 = _6966;
    assign _182 = _181;
    always @(posedge _253) begin
        if (_251)
            t1_isr <= _419;
        else
            t1_isr <= _182;
    end
    assign _2925 = { _922,
                     _1158 };
    always @* begin
        case (_2769)
        0:
            _2944 <= t1_x;
        1:
            _2944 <= t1_y;
        2:
            _2944 <= _2925;
        3:
            _2944 <= t1_isr;
        4:
            _2944 <= t1_osr;
        5:
            _2944 <= _419;
        default:
            _2944 <= _2943;
        endcase
    end
    assign _7004 = _2766 == _1025;
    assign _7005 = _7004 ? _2944 : t1_y;
    assign _2769 = _189[5:3];
    assign _2771 = _2769 < _1148;
    assign _2766 = _189[8:6];
    assign _2768 = _2766 < _1148;
    assign _2772 = _2768 & _2771;
    assign _7006 = _2772 ? _7005 : t1_y;
    assign _2792 = _189[4:0];
    assign _2793 = { _708,
                     _2792 };
    assign _2780 = _189[8:7];
    assign _7000 = _2780 == _341;
    assign _7001 = _7000 ? _2793 : t1_y;
    assign _6996 = _6981 ? _6995 : t1_y;
    assign _6997 = _6980 ? _6996 : t1_y;
    assign _6973 = _2677 == _1148;
    assign _6998 = _6973 ? _6997 : t1_y;
    assign _6971 = _2677 == _1323;
    assign _7002 = _6971 ? _7001 : _6998;
    assign _6970 = _2677 == _1075;
    assign _7007 = _6970 ? _7006 : _7002;
    assign _6969 = _2677 == _1337;
    assign _7012 = _6969 ? _7011 : _7007;
    assign _6968 = _2677 == _773;
    assign _7019 = _6968 ? _7018 : _7012;
    assign _7020 = _2755 ? _7019 : t1_y;
    assign _7021 = _2664 ? t1_y : _7020;
    assign _7022 = _2658 ? t1_y : _7021;
    assign _7024 = _2652 ? _419 : _7022;
    assign _183 = _7024;
    assign _184 = _183;
    always @(posedge _253) begin
        if (_251)
            t1_y <= _419;
        else
            t1_y <= _184;
    end
    assign _6982 = _6981 ? t1_y : t1_x;
    always @* begin
        case (_6974)
        0:
            _6995 <= _6982;
        1:
            _6995 <= _6990;
        2:
            _6995 <= _6991;
        3:
            _6995 <= _6992;
        4:
            _6995 <= _6993;
        default:
            _6995 <= _6994;
        endcase
    end
    assign _6981 = _189[5:5];
    assign _7030 = _6981 ? t1_x : _6995;
    assign _6979 = _6974 < _1323;
    assign _6974 = _189[8:6];
    assign _6976 = _6974 == _773;
    assign _6977 = ~ _6976;
    assign _6980 = _6977 & _6979;
    assign _7031 = _6980 ? _7030 : t1_x;
    assign _7029 = _2677 == _1148;
    assign _7032 = _7029 ? _7031 : t1_x;
    assign _7028 = _2677 == _1323;
    assign _7036 = _7028 ? _7035 : _7032;
    assign _7027 = _2677 == _1075;
    assign _7041 = _7027 ? _7040 : _7036;
    assign _7026 = _2677 == _1337;
    assign _7045 = _7026 ? _7044 : _7041;
    assign _7025 = _2677 == _773;
    assign _7051 = _7025 ? _7050 : _7045;
    assign _7052 = _2755 ? _7051 : t1_x;
    assign _7053 = _2664 ? t1_x : _7052;
    assign _7054 = _2658 ? t1_x : _7053;
    assign _7056 = _2652 ? _419 : _7054;
    assign _185 = _7056;
    assign _186 = _185;
    always @(posedge _253) begin
        if (_251)
            t1_x <= _419;
        else
            t1_x <= _186;
    end
    assign _7060 = t1_x == _419;
    assign _7061 = ~ _7060;
    assign _7062 = ~ _7061;
    assign _7013 = _189[8:6];
    always @* begin
        case (_7013)
        0:
            _7071 <= vdd;
        1:
            _7071 <= _7062;
        2:
            _7071 <= _7061;
        3:
            _7071 <= _7066;
        4:
            _7071 <= _7065;
        5:
            _7071 <= _7068;
        6:
            _7071 <= _7069;
        default:
            _7071 <= _7070;
        endcase
    end
    assign _7058 = _2677 == _773;
    assign _7072 = _7058 & _7071;
    assign _7078 = _7072 | _7077;
    assign _7086 = _7078 ? _7085 : _7080;
    always @(posedge _253) begin
        if (_251)
            t1_pc <= _922;
        else
            t1_pc <= _188;
    end
    assign _7087 = _2755 ? _7086 : t1_pc;
    assign _7088 = _2664 ? t1_pc : _7087;
    assign _7089 = _2658 ? t1_pc : _7088;
    assign _7090 = _2652 ? cfg_t1_start : _7089;
    assign _187 = _7090;
    assign _188 = _187;
    assign _7092 = _2646 ? _6137 : _188;
    assign _7091 = ~ _2646;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram1
        ( .A_CLK(_253),
          .A_MEN(vdd),
          .A_WEN(_2646),
          .A_REN(_7091),
          .A_ADDR(_7092),
          .A_DIN(_987),
          .A_DLY(vdd),
          .A_BM(_8283),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_922),
          .A_BIST_DIN(_419),
          .A_BIST_BM(_419),
          .A_DOUT(_7098[15:0]) );
    assign _189 = _7098;
    assign _2677 = _189[15:13];
    assign _2679 = _2677 == _1025;
    assign _2693 = _2679 & _2692;
    assign _2706 = _2693 & _2705;
    assign _2714 = _2706 | _2713;
    assign _2720 = _2714 | _2719;
    assign _2731 = _2720 | _2730;
    assign _2753 = _2731 | _2752;
    assign _2754 = ~ _2753;
    assign _2755 = _2676 & _2754;
    assign _7109 = _2755 ? _7108 : t1_delay_left;
    assign _2663 = t1_delay_left == _1021;
    assign _2664 = ~ _2663;
    assign _7112 = _2664 ? _7111 : _7109;
    assign _2658 = ~ _2657;
    assign _7113 = _2658 ? t1_delay_left : _7112;
    assign _2652 = ~ _2651;
    assign _7115 = _2652 ? _1021 : _7113;
    assign _190 = _7115;
    assign _191 = _190;
    always @(posedge _253) begin
        if (_251)
            t1_delay_left <= _1021;
        else
            t1_delay_left <= _191;
    end
    assign _2675 = t1_delay_left == _1021;
    assign _7128 = cfg_t1_clkdiv - _1264;
    assign _1876 = cfg_pair == _968;
    assign _7117 = 7'b1011101;
    assign _7118 = _980 == _7117;
    assign _7116 = _974 & _978;
    assign _7119 = _7116 & _7118;
    assign _7120 = _7119 & _1876;
    assign _7121 = _7120 ? _987 : cfg_t1_clkdiv;
    assign _192 = _7121;
    always @(posedge _253) begin
        if (_251)
            cfg_t1_clkdiv <= _419;
        else
            cfg_t1_clkdiv <= _192;
    end
    assign _7126 = cfg_t1_clkdiv == _419;
    assign _7130 = _7126 ? _419 : _7128;
    assign _7124 = t1_div_count - _1264;
    assign _7131 = _2657 ? _7130 : _7124;
    assign _7122 = ~ _2651;
    assign _7133 = _7122 ? _419 : _7131;
    assign _193 = _7133;
    always @(posedge _253) begin
        if (_251)
            t1_div_count <= _419;
        else
            t1_div_count <= _193;
    end
    assign _2657 = t1_div_count == _419;
    assign _2645 = ~ _2643;
    assign _2644 = _998[1:1];
    assign _2646 = _2644 & _2645;
    always @(posedge _253) begin
        if (_251)
            t1_loaded <= _968;
        else
            t1_loaded <= _2646;
    end
    assign _2650 = ~ t1_loaded;
    assign _2643 = cfg_ctrl[1:1];
    assign _2651 = _2643 & _2650;
    assign _2673 = _2651 & _2657;
    assign _2676 = _2673 & _2675;
    assign _7136 = _2676 & _7135;
    assign _7138 = _7136 & _7137;
    assign _7140 = _7138 & _7139;
    assign _7142 = _7140 | _7141;
    assign _194 = _7142;
    assign _742 = _194 & _741;
    assign _7144 = { _8378,
                     _742 };
    assign _7145 = t1_rx_level + _7144;
    assign _7148 = _7145 - _7147;
    assign _195 = _7148;
    always @(posedge _253) begin
        if (_251)
            t1_rx_level <= _773;
        else
            t1_rx_level <= _195;
    end
    assign _6439 = t1_rx_level == _773;
    always @* begin
        case (_1887)
        0:
            _7165 <= _6721;
        1:
            _7165 <= _6439;
        2:
            _7165 <= _6205;
        default:
            _7165 <= _5267;
        endcase
    end
    assign _7166 = ~ _7165;
    assign _1887 = cfg_buf_ctrl[3:2];
    assign _7161 = _1887 == _8378;
    assign _7162 = _5037 & _7161;
    assign _7163 = ~ _7162;
    assign _7153 = _987[9:0];
    assign _7150 = 7'b1101010;
    assign _7151 = _980 == _7150;
    assign _7149 = _974 & _978;
    assign _7152 = _7149 & _7151;
    assign _7154 = _7152 ? _7153 : cfg_buf_end;
    assign _196 = _7154;
    always @(posedge _253) begin
        if (_251)
            cfg_buf_end <= _861;
        else
            cfg_buf_end <= _196;
    end
    assign _7157 = buf_ptr == cfg_buf_end;
    assign _7158 = ~ _7157;
    assign _7156 = _1896 == _341;
    assign _7159 = _7156 & _7158;
    assign _7164 = _7159 & _7163;
    assign _7167 = _7164 & _7166;
    assign _197 = _7167;
    assign _7172 = _200 | _197;
    assign _7173 = _7172 | _6736;
    assign _7175 = _7173 | _7174;
    assign _7178 = _7175 ? _7177 : buf_ptr;
    assign _7169 = 7'b1101001;
    assign _7170 = _980 == _7169;
    assign _7168 = _974 & _978;
    assign _7171 = _7168 & _7170;
    assign _7180 = _7171 ? _7179 : _7178;
    assign _198 = _7180;
    always @(posedge _253) begin
        if (_251)
            buf_ptr <= _861;
        else
            buf_ptr <= _198;
    end
    assign _7189 = buf_ptr == cfg_buf_end;
    assign _7190 = ~ _7189;
    assign _7185 = _987[3:0];
    assign _7182 = 7'b1101000;
    assign _7183 = _980 == _7182;
    assign _7181 = _974 & _978;
    assign _7184 = _7181 & _7183;
    assign _7186 = _7184 ? _7185 : cfg_buf_ctrl;
    assign _199 = _7186;
    always @(posedge _253) begin
        if (_251)
            cfg_buf_ctrl <= _1021;
        else
            cfg_buf_ctrl <= _199;
    end
    assign _1896 = cfg_buf_ctrl[1:0];
    assign _7188 = _1896 == _338;
    assign _7191 = _7188 & _7190;
    assign _7196 = _7191 & _7195;
    assign _7201 = _7196 & _7200;
    assign _7204 = _7201 & _7203;
    assign _200 = _7204;
    assign _4635 = _200 & _4634;
    assign _4648 = _4635 | _4647;
    assign _4652 = _4648 & _4651;
    assign _7206 = { _8378,
                     _4652 };
    assign _7207 = t3_tx_level + _7206;
    assign _7210 = _7207 - _7209;
    assign _201 = _7210;
    always @(posedge _253) begin
        if (_251)
            t3_tx_level <= _773;
        else
            t3_tx_level <= _201;
    end
    assign _4240 = t3_tx_level == _773;
    assign _4688 = ~ _4240;
    assign _4682 = _4680[4:0];
    assign _4679 = { gnd,
                     _4273 };
    assign _4678 = { gnd,
                     t3_osr_count };
    assign _4680 = _4678 + _4679;
    assign _4681 = _1984 < _4680;
    assign _4684 = _4681 ? _1384 : _4682;
    assign _4685 = _4684 < cfg_t3_threshold;
    assign _4686 = ~ _4685;
    assign _4674 = _4205 == _1337;
    assign _4675 = _4283 & _4674;
    assign _4676 = _4675 & _4251;
    assign _4687 = _4676 & _4686;
    assign _4689 = _4687 & _4688;
    assign _7228 = _4689 ? _1618 : _4684;
    assign _7225 = _4237 ? _1618 : _7212;
    assign _7219 = _4364 == _8387;
    assign _7221 = _7219 ? _1618 : _7212;
    assign _7222 = _4370 ? _7221 : _7212;
    assign _7217 = _4205 == _1075;
    assign _7223 = _7217 ? _7222 : _7212;
    assign _7216 = _4205 == _8387;
    assign _7226 = _7216 ? _7225 : _7223;
    assign _7214 = _4205 == _1337;
    assign _7229 = _7214 ? _7228 : _7226;
    assign _7212 = _4692 ? _1618 : t3_osr_count;
    assign _7230 = _4283 ? _7229 : _7212;
    assign _7231 = _4200 ? t3_osr_count : _7230;
    assign _7232 = _4194 ? t3_osr_count : _7231;
    assign _7233 = _4188 ? cfg_t3_threshold : _7232;
    assign _202 = _7233;
    assign _203 = _202;
    always @(posedge _253) begin
        if (_251)
            t3_osr_count <= _1618;
        else
            t3_osr_count <= _203;
    end
    assign _4256 = t3_osr_count < cfg_t3_threshold;
    assign _4257 = ~ _4256;
    assign _4251 = cfg_t3_shift[2:2];
    assign _4250 = _4205 == _1337;
    assign _4252 = _4250 & _4251;
    assign _4258 = _4252 & _4257;
    assign _4691 = _4204 & _4258;
    assign _4692 = _4691 & _4688;
    assign _7260 = _4692 ? _7259 : t3_osr;
    assign _7341 = _4283 ? _7340 : _7260;
    assign _7342 = _4200 ? t3_osr : _7341;
    assign _7343 = _4194 ? t3_osr : _7342;
    assign _7345 = _4188 ? _419 : _7343;
    assign _204 = _7345;
    assign _205 = _204;
    always @(posedge _253) begin
        if (_251)
            t3_osr <= _419;
        else
            t3_osr <= _205;
    end
    assign _4427 = _4426[15:0];
    assign _4429 = { _4427,
                     _419 };
    assign _4423 = _4422[23:0];
    assign _4425 = { _4423,
                     _922 };
    assign _4419 = _4418[27:0];
    assign _4421 = { _4419,
                     _1021 };
    assign _4415 = _4414[29:0];
    assign _4417 = { _4415,
                     _8378 };
    assign _4411 = _4273[0:0];
    assign _4414 = _4411 ? _5219 : _5218;
    assign _4410 = _4273[1:1];
    assign _4418 = _4410 ? _4417 : _4414;
    assign _4409 = _4273[2:2];
    assign _4422 = _4409 ? _4421 : _4418;
    assign _4408 = _4273[3:3];
    assign _4426 = _4408 ? _4425 : _4422;
    assign _4407 = _4273[4:4];
    assign _4430 = _4407 ? _4429 : _4426;
    assign _4431 = _4430[15:0];
    assign _4432 = ~ _4431;
    assign _5188 = _4586 & _4432;
    assign _5183 = _5182[15:0];
    assign _5185 = { _5183,
                     _419 };
    assign _5179 = _5178[23:0];
    assign _5181 = { _5179,
                     _922 };
    assign _5175 = _5174[27:0];
    assign _5177 = { _5175,
                     _1021 };
    assign _5171 = _5170[29:0];
    assign _5173 = { _5171,
                     _8378 };
    assign _5167 = _5166[30:0];
    assign _5169 = { _5167,
                     _968 };
    assign _5166 = { _419,
                     t3_isr };
    assign _5164 = _4273[0:0];
    assign _5170 = _5164 ? _5169 : _5166;
    assign _5163 = _4273[1:1];
    assign _5174 = _5163 ? _5173 : _5170;
    assign _5162 = _4273[2:2];
    assign _5178 = _5162 ? _5177 : _5174;
    assign _5161 = _4273[3:3];
    assign _5182 = _5161 ? _5181 : _5178;
    assign _5160 = _4273[4:4];
    assign _5186 = _5160 ? _5185 : _5182;
    assign _5187 = _5186[15:0];
    assign _5189 = _5187 | _5188;
    assign _5156 = _5154[31:16];
    assign _5157 = { _419,
                     _5156 };
    assign _5152 = _5150[31:8];
    assign _5153 = { _922,
                     _5152 };
    assign _5148 = _5146[31:4];
    assign _5149 = { _1021,
                     _5148 };
    assign _5144 = _5142[31:2];
    assign _5145 = { _8378,
                     _5144 };
    assign _5140 = _5138[31:1];
    assign _5141 = { _968,
                     _5140 };
    assign _4575 = _1618 < _4273;
    assign _4572 = _1158[7:7];
    assign _4571 = _1158[6:6];
    assign _4570 = _1158[5:5];
    assign _4569 = _1158[4:4];
    assign _4568 = _1158[3:3];
    assign _4567 = _1158[2:2];
    assign _4566 = _1158[1:1];
    assign _4565 = _1158[0:0];
    always @* begin
        case (cfg_t3_in_base)
        0:
            _4573 <= _4565;
        1:
            _4573 <= _4566;
        2:
            _4573 <= _4567;
        3:
            _4573 <= _4568;
        4:
            _4573 <= _4569;
        5:
            _4573 <= _4570;
        6:
            _4573 <= _4571;
        default:
            _4573 <= _4572;
        endcase
    end
    assign _4576 = _4573 & _4575;
    assign _4563 = _1540 < _4273;
    assign _4560 = _1158[7:7];
    assign _4559 = _1158[6:6];
    assign _4558 = _1158[5:5];
    assign _4557 = _1158[4:4];
    assign _4556 = _1158[3:3];
    assign _4555 = _1158[2:2];
    assign _4554 = _1158[1:1];
    assign _4553 = _1158[0:0];
    assign _4552 = cfg_t3_in_base + _1025;
    always @* begin
        case (_4552)
        0:
            _4561 <= _4553;
        1:
            _4561 <= _4554;
        2:
            _4561 <= _4555;
        3:
            _4561 <= _4556;
        4:
            _4561 <= _4557;
        5:
            _4561 <= _4558;
        6:
            _4561 <= _4559;
        default:
            _4561 <= _4560;
        endcase
    end
    assign _4564 = _4561 & _4563;
    assign _4549 = _5456 < _4273;
    assign _4546 = _1158[7:7];
    assign _4545 = _1158[6:6];
    assign _4544 = _1158[5:5];
    assign _4543 = _1158[4:4];
    assign _4542 = _1158[3:3];
    assign _4541 = _1158[2:2];
    assign _4540 = _1158[1:1];
    assign _4539 = _1158[0:0];
    assign _4538 = cfg_t3_in_base + _8236;
    always @* begin
        case (_4538)
        0:
            _4547 <= _4539;
        1:
            _4547 <= _4540;
        2:
            _4547 <= _4541;
        3:
            _4547 <= _4542;
        4:
            _4547 <= _4543;
        5:
            _4547 <= _4544;
        6:
            _4547 <= _4545;
        default:
            _4547 <= _4546;
        endcase
    end
    assign _4550 = _4547 & _4549;
    assign _4535 = _5442 < _4273;
    assign _4532 = _1158[7:7];
    assign _4531 = _1158[6:6];
    assign _4530 = _1158[5:5];
    assign _4529 = _1158[4:4];
    assign _4528 = _1158[3:3];
    assign _4527 = _1158[2:2];
    assign _4526 = _1158[1:1];
    assign _4525 = _1158[0:0];
    assign _4524 = cfg_t3_in_base + _1337;
    always @* begin
        case (_4524)
        0:
            _4533 <= _4525;
        1:
            _4533 <= _4526;
        2:
            _4533 <= _4527;
        3:
            _4533 <= _4528;
        4:
            _4533 <= _4529;
        5:
            _4533 <= _4530;
        6:
            _4533 <= _4531;
        default:
            _4533 <= _4532;
        endcase
    end
    assign _4536 = _4533 & _4535;
    assign _4521 = _5428 < _4273;
    assign _4518 = _1158[7:7];
    assign _4517 = _1158[6:6];
    assign _4516 = _1158[5:5];
    assign _4515 = _1158[4:4];
    assign _4514 = _1158[3:3];
    assign _4513 = _1158[2:2];
    assign _4512 = _1158[1:1];
    assign _4511 = _1158[0:0];
    assign _4510 = cfg_t3_in_base + _8387;
    always @* begin
        case (_4510)
        0:
            _4519 <= _4511;
        1:
            _4519 <= _4512;
        2:
            _4519 <= _4513;
        3:
            _4519 <= _4514;
        4:
            _4519 <= _4515;
        5:
            _4519 <= _4516;
        6:
            _4519 <= _4517;
        default:
            _4519 <= _4518;
        endcase
    end
    assign _4522 = _4519 & _4521;
    assign _4507 = _5414 < _4273;
    assign _4504 = _1158[7:7];
    assign _4503 = _1158[6:6];
    assign _4502 = _1158[5:5];
    assign _4501 = _1158[4:4];
    assign _4500 = _1158[3:3];
    assign _4499 = _1158[2:2];
    assign _4498 = _1158[1:1];
    assign _4497 = _1158[0:0];
    assign _4496 = cfg_t3_in_base + _1075;
    always @* begin
        case (_4496)
        0:
            _4505 <= _4497;
        1:
            _4505 <= _4498;
        2:
            _4505 <= _4499;
        3:
            _4505 <= _4500;
        4:
            _4505 <= _4501;
        5:
            _4505 <= _4502;
        6:
            _4505 <= _4503;
        default:
            _4505 <= _4504;
        endcase
    end
    assign _4508 = _4505 & _4507;
    assign _4493 = _5400 < _4273;
    assign _4490 = _1158[7:7];
    assign _4489 = _1158[6:6];
    assign _4488 = _1158[5:5];
    assign _4487 = _1158[4:4];
    assign _4486 = _1158[3:3];
    assign _4485 = _1158[2:2];
    assign _4484 = _1158[1:1];
    assign _4483 = _1158[0:0];
    assign _4482 = cfg_t3_in_base + _1323;
    always @* begin
        case (_4482)
        0:
            _4491 <= _4483;
        1:
            _4491 <= _4484;
        2:
            _4491 <= _4485;
        3:
            _4491 <= _4486;
        4:
            _4491 <= _4487;
        5:
            _4491 <= _4488;
        6:
            _4491 <= _4489;
        default:
            _4491 <= _4490;
        endcase
    end
    assign _4494 = _4491 & _4493;
    assign _4479 = _5386 < _4273;
    assign _4476 = _1158[7:7];
    assign _4475 = _1158[6:6];
    assign _4474 = _1158[5:5];
    assign _4473 = _1158[4:4];
    assign _4472 = _1158[3:3];
    assign _4471 = _1158[2:2];
    assign _4470 = _1158[1:1];
    assign _4469 = _1158[0:0];
    assign _7351 = _987[2:0];
    assign _7348 = _980 == _6908;
    assign _7346 = _974 & _978;
    assign _7349 = _7346 & _7348;
    assign _7350 = _7349 & _1844;
    assign _7352 = _7350 ? _7351 : cfg_t3_in_base;
    assign _206 = _7352;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_in_base <= _773;
        else
            cfg_t3_in_base <= _206;
    end
    assign _4468 = cfg_t3_in_base + _1148;
    always @* begin
        case (_4468)
        0:
            _4477 <= _4469;
        1:
            _4477 <= _4470;
        2:
            _4477 <= _4471;
        3:
            _4477 <= _4472;
        4:
            _4477 <= _4473;
        5:
            _4477 <= _4474;
        6:
            _4477 <= _4475;
        default:
            _4477 <= _4476;
        endcase
    end
    assign _4480 = _4477 & _4479;
    assign _4577 = { _4480,
                     _4494,
                     _4508,
                     _4522,
                     _4536,
                     _4550,
                     _4564,
                     _4576 };
    assign _4578 = { _922,
                     _4577 };
    assign _4465 = _219[8:7];
    always @* begin
        case (_4465)
        0:
            _4586 <= _4578;
        1:
            _4586 <= t3_x;
        2:
            _4586 <= t3_y;
        default:
            _4586 <= _419;
        endcase
    end
    assign _5138 = { _4586,
                     t3_isr };
    assign _5137 = _4273[0:0];
    assign _5142 = _5137 ? _5141 : _5138;
    assign _5136 = _4273[1:1];
    assign _5146 = _5136 ? _5145 : _5142;
    assign _5135 = _4273[2:2];
    assign _5150 = _5135 ? _5149 : _5146;
    assign _5134 = _4273[3:3];
    assign _5154 = _5134 ? _5153 : _5150;
    assign _5133 = _4273[4:4];
    assign _5158 = _5133 ? _5157 : _5154;
    assign _5159 = _5158[15:0];
    assign _4402 = cfg_t3_shift[1:1];
    assign _5190 = _4402 ? _5189 : _5159;
    assign _7358 = _987[4:0];
    assign _7355 = _980 == _6915;
    assign _7353 = _974 & _978;
    assign _7356 = _7353 & _7355;
    assign _7357 = _7356 & _1844;
    assign _7359 = _7357 ? _7358 : cfg_t3_threshold;
    assign _207 = _7359;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_threshold <= _494;
        else
            cfg_t3_threshold <= _207;
    end
    assign _4276 = { gnd,
                     cfg_t3_threshold };
    assign _4274 = { gnd,
                     _4273 };
    assign _5123 = _5121[4:0];
    assign _4271 = { gnd,
                     _4268 };
    assign _4268 = _219[3:0];
    assign _4270 = _4268 == _1021;
    assign _4273 = _4270 ? _1384 : _4271;
    assign _5120 = { gnd,
                     _4273 };
    assign _5119 = { gnd,
                     t3_isr_count };
    assign _5121 = _5119 + _5120;
    assign _5122 = _1984 < _5121;
    assign _5125 = _5122 ? _1384 : _5123;
    assign _7374 = _4279 ? _1618 : _5125;
    assign _7371 = _4237 ? t3_isr_count : _1618;
    assign _7365 = _4364 == _1337;
    assign _7367 = _7365 ? _1618 : t3_isr_count;
    assign _7368 = _4370 ? _7367 : t3_isr_count;
    assign _7363 = _4205 == _1075;
    assign _7369 = _7363 ? _7368 : t3_isr_count;
    assign _7362 = _4205 == _8387;
    assign _7372 = _7362 ? _7371 : _7369;
    assign _7361 = _4205 == _8236;
    assign _7375 = _7361 ? _7374 : _7372;
    assign _7376 = _4283 ? _7375 : t3_isr_count;
    assign _7377 = _4200 ? t3_isr_count : _7376;
    assign _7378 = _4194 ? t3_isr_count : _7377;
    assign _7380 = _4188 ? _1618 : _7378;
    assign _208 = _7380;
    assign _209 = _208;
    always @(posedge _253) begin
        if (_251)
            t3_isr_count <= _1618;
        else
            t3_isr_count <= _209;
    end
    assign _4267 = { gnd,
                     t3_isr_count };
    assign _4275 = _4267 + _4274;
    assign _4277 = _4275 < _4276;
    assign _4278 = ~ _4277;
    assign _7386 = _987[5:0];
    assign _7383 = _980 == _6943;
    assign _7381 = _974 & _978;
    assign _7384 = _7381 & _7383;
    assign _7385 = _7384 & _1844;
    assign _7387 = _7385 ? _7386 : cfg_t3_shift;
    assign _210 = _7387;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_shift <= _908;
        else
            cfg_t3_shift <= _210;
    end
    assign _4262 = cfg_t3_shift[3:3];
    assign _4261 = _4205 == _8236;
    assign _4263 = _4261 & _4262;
    assign _4279 = _4263 & _4278;
    assign _7399 = _4279 ? _419 : _5190;
    assign _4237 = _219[8:8];
    assign _7396 = _4237 ? t3_isr : _419;
    assign _7391 = _4364 == _1337;
    assign _7392 = _7391 ? _7276 : t3_isr;
    assign _7393 = _4370 ? _7392 : t3_isr;
    assign _7390 = _4205 == _1075;
    assign _7394 = _7390 ? _7393 : t3_isr;
    assign _7389 = _4205 == _8387;
    assign _7397 = _7389 ? _7396 : _7394;
    assign _7388 = _4205 == _8236;
    assign _7400 = _7388 ? _7399 : _7397;
    assign _7401 = _4283 ? _7400 : t3_isr;
    assign _7402 = _4200 ? t3_isr : _7401;
    assign _7403 = _4194 ? t3_isr : _7402;
    assign _7405 = _4188 ? _419 : _7403;
    assign _211 = _7405;
    assign _212 = _211;
    always @(posedge _253) begin
        if (_251)
            t3_isr <= _419;
        else
            t3_isr <= _212;
    end
    assign _7266 = { _922,
                     _1158 };
    always @* begin
        case (_4367)
        0:
            _7276 <= t3_x;
        1:
            _7276 <= t3_y;
        2:
            _7276 <= _7266;
        3:
            _7276 <= t3_isr;
        4:
            _7276 <= t3_osr;
        5:
            _7276 <= _419;
        default:
            _7276 <= _7275;
        endcase
    end
    assign _7446 = _4364 == _1025;
    assign _7447 = _7446 ? _7276 : t3_y;
    assign _4367 = _219[5:3];
    assign _4369 = _4367 < _1148;
    assign _4364 = _219[8:6];
    assign _4366 = _4364 < _1148;
    assign _4370 = _4366 & _4369;
    assign _7448 = _4370 ? _7447 : t3_y;
    assign _7441 = _219[4:0];
    assign _7442 = { _708,
                     _7441 };
    assign _4289 = _219[8:7];
    assign _7439 = _4289 == _341;
    assign _7443 = _7439 ? _7442 : t3_y;
    assign _7435 = _7420 ? _7434 : t3_y;
    assign _7436 = _7419 ? _7435 : t3_y;
    assign _7412 = _4205 == _1148;
    assign _7437 = _7412 ? _7436 : t3_y;
    assign _7410 = _4205 == _1323;
    assign _7444 = _7410 ? _7443 : _7437;
    assign _7409 = _4205 == _1075;
    assign _7449 = _7409 ? _7448 : _7444;
    assign _7408 = _4205 == _1337;
    assign _7454 = _7408 ? _7453 : _7449;
    assign _7407 = _4205 == _773;
    assign _7461 = _7407 ? _7460 : _7454;
    assign _7462 = _4283 ? _7461 : t3_y;
    assign _7463 = _4200 ? t3_y : _7462;
    assign _7464 = _4194 ? t3_y : _7463;
    assign _7466 = _4188 ? _419 : _7464;
    assign _213 = _7466;
    assign _214 = _213;
    always @(posedge _253) begin
        if (_251)
            t3_y <= _419;
        else
            t3_y <= _214;
    end
    assign _7421 = _7420 ? t3_y : t3_x;
    always @* begin
        case (_7413)
        0:
            _7434 <= _7421;
        1:
            _7434 <= _7429;
        2:
            _7434 <= _7430;
        3:
            _7434 <= _7431;
        4:
            _7434 <= _7432;
        default:
            _7434 <= _7433;
        endcase
    end
    assign _7420 = _219[5:5];
    assign _7472 = _7420 ? t3_x : _7434;
    assign _7418 = _7413 < _1323;
    assign _7413 = _219[8:6];
    assign _7415 = _7413 == _773;
    assign _7416 = ~ _7415;
    assign _7419 = _7416 & _7418;
    assign _7473 = _7419 ? _7472 : t3_x;
    assign _7471 = _4205 == _1148;
    assign _7474 = _7471 ? _7473 : t3_x;
    assign _7470 = _4205 == _1323;
    assign _7478 = _7470 ? _7477 : _7474;
    assign _7469 = _4205 == _1075;
    assign _7483 = _7469 ? _7482 : _7478;
    assign _7468 = _4205 == _1337;
    assign _7487 = _7468 ? _7486 : _7483;
    assign _7467 = _4205 == _773;
    assign _7493 = _7467 ? _7492 : _7487;
    assign _7494 = _4283 ? _7493 : t3_x;
    assign _7495 = _4200 ? t3_x : _7494;
    assign _7496 = _4194 ? t3_x : _7495;
    assign _7498 = _4188 ? _419 : _7496;
    assign _215 = _7498;
    assign _216 = _215;
    always @(posedge _253) begin
        if (_251)
            t3_x <= _419;
        else
            t3_x <= _216;
    end
    assign _7502 = t3_x == _419;
    assign _7503 = ~ _7502;
    assign _7504 = ~ _7503;
    assign _7455 = _219[8:6];
    always @* begin
        case (_7455)
        0:
            _7513 <= vdd;
        1:
            _7513 <= _7504;
        2:
            _7513 <= _7503;
        3:
            _7513 <= _7508;
        4:
            _7513 <= _7507;
        5:
            _7513 <= _7510;
        6:
            _7513 <= _7511;
        default:
            _7513 <= _7512;
        endcase
    end
    assign _7500 = _4205 == _773;
    assign _7514 = _7500 & _7513;
    assign _7520 = _7514 | _7519;
    assign _7528 = _7520 ? _7527 : _7522;
    always @(posedge _253) begin
        if (_251)
            t3_pc <= _922;
        else
            t3_pc <= _218;
    end
    assign _7529 = _4283 ? _7528 : t3_pc;
    assign _7530 = _4200 ? t3_pc : _7529;
    assign _7531 = _4194 ? t3_pc : _7530;
    assign _7532 = _4188 ? cfg_t3_start : _7531;
    assign _217 = _7532;
    assign _218 = _217;
    assign _7534 = _4182 ? _6137 : _218;
    assign _7533 = ~ _4182;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram3
        ( .A_CLK(_253),
          .A_MEN(vdd),
          .A_WEN(_4182),
          .A_REN(_7533),
          .A_ADDR(_7534),
          .A_DIN(_987),
          .A_DLY(vdd),
          .A_BM(_8283),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_922),
          .A_BIST_DIN(_419),
          .A_BIST_BM(_419),
          .A_DOUT(_7540[15:0]) );
    assign _219 = _7540;
    assign _4205 = _219[15:13];
    assign _4207 = _4205 == _1025;
    assign _4221 = _4207 & _4220;
    assign _4234 = _4221 & _4233;
    assign _4242 = _4234 | _4241;
    assign _4248 = _4242 | _4247;
    assign _4259 = _4248 | _4258;
    assign _4281 = _4259 | _4280;
    assign _4282 = ~ _4281;
    assign _4203 = t3_delay_left == _1021;
    assign _4201 = _4187 & _4193;
    assign _4204 = _4201 & _4203;
    assign _4283 = _4204 & _4282;
    assign _7553 = _4283 ? _7552 : t3_delay_left;
    assign _7556 = _4200 ? _7555 : _7553;
    assign _7557 = _4194 ? t3_delay_left : _7556;
    assign _7559 = _4188 ? _1021 : _7557;
    assign _220 = _7559;
    assign _221 = _220;
    always @(posedge _253) begin
        if (_251)
            t3_delay_left <= _1021;
        else
            t3_delay_left <= _221;
    end
    assign _4199 = t3_delay_left == _1021;
    assign _4200 = ~ _4199;
    assign _8132 = _4200 ? _49 : _8131;
    assign _7572 = cfg_t3_clkdiv - _1264;
    assign _1844 = cfg_pair == _1277;
    assign _7562 = _980 == _7117;
    assign _7560 = _974 & _978;
    assign _7563 = _7560 & _7562;
    assign _7564 = _7563 & _1844;
    assign _7565 = _7564 ? _987 : cfg_t3_clkdiv;
    assign _222 = _7565;
    always @(posedge _253) begin
        if (_251)
            cfg_t3_clkdiv <= _419;
        else
            cfg_t3_clkdiv <= _222;
    end
    assign _7570 = cfg_t3_clkdiv == _419;
    assign _7574 = _7570 ? _419 : _7572;
    assign _7568 = t3_div_count - _1264;
    assign _7575 = _4193 ? _7574 : _7568;
    assign _7566 = ~ _4187;
    assign _7577 = _7566 ? _419 : _7575;
    assign _223 = _7577;
    always @(posedge _253) begin
        if (_251)
            t3_div_count <= _419;
        else
            t3_div_count <= _223;
    end
    assign _4193 = t3_div_count == _419;
    assign _4194 = ~ _4193;
    assign _8133 = _4194 ? _49 : _8132;
    assign _4181 = ~ _4179;
    assign _4180 = _998[3:3];
    assign _4182 = _4180 & _4181;
    always @(posedge _253) begin
        if (_251)
            t3_loaded <= _968;
        else
            t3_loaded <= _4182;
    end
    assign _4186 = ~ t3_loaded;
    assign _4179 = cfg_ctrl[4:4];
    assign _4187 = _4179 & _4186;
    assign _4188 = ~ _4187;
    assign _8134 = _4188 ? _49 : _8133;
    assign _224 = _8134;
    assign _225 = _224;
    always @(posedge _253) begin
        if (_251)
            pin_out <= _271;
        else
            pin_out <= _225;
    end
    assign _1049 = pin_out[7:7];
    assign _1045 = ~ cfg_sync_bypass;
    always @(posedge _253) begin
        if (_251)
            pins_sync1 <= _271;
        else
            pins_sync1 <= _228;
    end
    always @(posedge _253) begin
        if (_251)
            pins_sync2 <= _271;
        else
            pins_sync2 <= pins_sync1;
    end
    assign _1046 = pins_sync2 & _1045;
    assign _8139 = _987[7:0];
    assign _8136 = 7'b1001110;
    assign _8137 = _980 == _8136;
    assign _8135 = _974 & _978;
    assign _8138 = _8135 & _8137;
    assign _8140 = _8138 ? _8139 : cfg_sync_bypass;
    assign _226 = _8140;
    always @(posedge _253) begin
        if (_251)
            cfg_sync_bypass <= _922;
        else
            cfg_sync_bypass <= _226;
    end
    assign _228 = uio_in;
    assign _1039 = _228 & cfg_sync_bypass;
    assign _1047 = _1039 | _1046;
    assign _1048 = _1047[7:7];
    assign _8142 = 7'b1000111;
    assign _8143 = _980 == _8142;
    assign _8141 = _974 & _978;
    assign _8144 = _8141 & _8143;
    assign _8145 = _8144 ? _987 : cfg_pin_modes;
    assign _229 = _8145;
    always @(posedge _253) begin
        if (_251)
            cfg_pin_modes <= _419;
        else
            cfg_pin_modes <= _229;
    end
    assign _1038 = cfg_pin_modes[15:14];
    always @* begin
        case (_1038)
        0:
            _1051 <= _1048;
        1:
            _1051 <= _1049;
        2:
            _1051 <= _1050;
        default:
            _1051 <= _1048;
        endcase
    end
    assign _1036 = _1031 == _1323;
    assign _1037 = _1028 & _1036;
    assign _1055 = _1037 ? smp_strobe : _1051;
    assign _8147 = 7'b1100111;
    assign _8148 = _980 == _8147;
    assign _8146 = _974 & _978;
    assign _8149 = _8146 & _8148;
    assign _8150 = _8149 ? _987 : cfg_smp_pre;
    assign _230 = _8150;
    always @(posedge _253) begin
        if (_251)
            cfg_smp_pre <= _419;
        else
            cfg_smp_pre <= _230;
    end
    assign _1030 = cfg_smp_pre[12:10];
    assign _1029 = cfg_smp_ctrl[3:1];
    assign _1031 = _1029 + _1030;
    assign _1033 = _1031 == _1148;
    assign _915 = 9'b000000000;
    assign _8155 = _987[8:0];
    assign _8152 = 7'b1101100;
    assign _8153 = _980 == _8152;
    assign _8151 = _974 & _978;
    assign _8154 = _8151 & _8153;
    assign _8156 = _8154 ? _8155 : cfg_smp_ctrl;
    assign _231 = _8156;
    always @(posedge _253) begin
        if (_251)
            cfg_smp_ctrl <= _915;
        else
            cfg_smp_ctrl <= _231;
    end
    assign _1028 = cfg_smp_ctrl[0:0];
    assign _1034 = _1028 & _1033;
    assign _1059 = _1034 ? smp_data : _1055;
    assign _1158 = { _1059,
                     _1073,
                     _1087,
                     _1101,
                     _1115,
                     _1129,
                     _1143,
                     _1157 };
    assign _1961 = { _922,
                     _1158 };
    always @* begin
        case (_1317)
        0:
            _1974 <= t0_x;
        1:
            _1974 <= t0_y;
        2:
            _1974 <= _1961;
        3:
            _1974 <= t0_isr;
        4:
            _1974 <= t0_osr;
        5:
            _1974 <= _419;
        default:
            _1974 <= _1973;
        endcase
    end
    assign _8194 = _1314 == _1025;
    assign _8195 = _8194 ? _1974 : t0_y;
    assign _1317 = _238[5:3];
    assign _1319 = _1317 < _1148;
    assign _1314 = _238[8:6];
    assign _1316 = _1314 < _1148;
    assign _1320 = _1316 & _1319;
    assign _8196 = _1320 ? _8195 : t0_y;
    assign _2117 = _238[4:0];
    assign _2118 = { _708,
                     _2117 };
    assign _1239 = _238[8:7];
    assign _8190 = _1239 == _341;
    assign _8191 = _8190 ? _2118 : t0_y;
    assign _8186 = _8171 ? _8185 : t0_y;
    assign _8187 = _8170 ? _8186 : t0_y;
    assign _8163 = _1024 == _1148;
    assign _8188 = _8163 ? _8187 : t0_y;
    assign _8161 = _1024 == _1323;
    assign _8192 = _8161 ? _8191 : _8188;
    assign _8160 = _1024 == _1075;
    assign _8197 = _8160 ? _8196 : _8192;
    assign _8159 = _1024 == _1337;
    assign _8202 = _8159 ? _8201 : _8197;
    assign _8158 = _1024 == _773;
    assign _8209 = _8158 ? _8208 : _8202;
    assign _8210 = _1233 ? _8209 : t0_y;
    assign _8211 = _1019 ? t0_y : _8210;
    assign _8212 = _1013 ? t0_y : _8211;
    assign _8214 = _1007 ? _419 : _8212;
    assign _232 = _8214;
    assign _233 = _232;
    always @(posedge _253) begin
        if (_251)
            t0_y <= _419;
        else
            t0_y <= _233;
    end
    assign _8172 = _8171 ? t0_y : t0_x;
    always @* begin
        case (_8164)
        0:
            _8185 <= _8172;
        1:
            _8185 <= _8180;
        2:
            _8185 <= _8181;
        3:
            _8185 <= _8182;
        4:
            _8185 <= _8183;
        default:
            _8185 <= _8184;
        endcase
    end
    assign _8171 = _238[5:5];
    assign _8220 = _8171 ? t0_x : _8185;
    assign _8169 = _8164 < _1323;
    assign _8164 = _238[8:6];
    assign _8166 = _8164 == _773;
    assign _8167 = ~ _8166;
    assign _8170 = _8167 & _8169;
    assign _8221 = _8170 ? _8220 : t0_x;
    assign _8219 = _1024 == _1148;
    assign _8222 = _8219 ? _8221 : t0_x;
    assign _8218 = _1024 == _1323;
    assign _8226 = _8218 ? _8225 : _8222;
    assign _8217 = _1024 == _1075;
    assign _8231 = _8217 ? _8230 : _8226;
    assign _8216 = _1024 == _1337;
    assign _8235 = _8216 ? _8234 : _8231;
    assign _8215 = _1024 == _773;
    assign _8241 = _8215 ? _8240 : _8235;
    assign _8242 = _1233 ? _8241 : t0_x;
    assign _8243 = _1019 ? t0_x : _8242;
    assign _8244 = _1013 ? t0_x : _8243;
    assign _8246 = _1007 ? _419 : _8244;
    assign _234 = _8246;
    assign _235 = _234;
    always @(posedge _253) begin
        if (_251)
            t0_x <= _419;
        else
            t0_x <= _235;
    end
    assign _8250 = t0_x == _419;
    assign _8251 = ~ _8250;
    assign _8252 = ~ _8251;
    assign _8203 = _238[8:6];
    always @* begin
        case (_8203)
        0:
            _8261 <= vdd;
        1:
            _8261 <= _8252;
        2:
            _8261 <= _8251;
        3:
            _8261 <= _8256;
        4:
            _8261 <= _8255;
        5:
            _8261 <= _8258;
        6:
            _8261 <= _8259;
        default:
            _8261 <= _8260;
        endcase
    end
    assign _8248 = _1024 == _773;
    assign _8262 = _8248 & _8261;
    assign _8268 = _8262 | _8267;
    assign _8276 = _8268 ? _8275 : _8270;
    always @(posedge _253) begin
        if (_251)
            t0_pc <= _922;
        else
            t0_pc <= _237;
    end
    assign _8277 = _1233 ? _8276 : t0_pc;
    assign _8278 = _1019 ? t0_pc : _8277;
    assign _8279 = _1013 ? t0_pc : _8278;
    assign _8280 = _1007 ? cfg_t0_start : _8279;
    assign _236 = _8280;
    assign _237 = _236;
    assign _8282 = _1001 ? _6137 : _237;
    assign _8281 = ~ _1001;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram0
        ( .A_CLK(_253),
          .A_MEN(vdd),
          .A_WEN(_1001),
          .A_REN(_8281),
          .A_ADDR(_8282),
          .A_DIN(_987),
          .A_DLY(vdd),
          .A_BM(_8283),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_922),
          .A_BIST_DIN(_419),
          .A_BIST_BM(_419),
          .A_DOUT(_8288[15:0]) );
    assign _238 = _8288;
    assign _1024 = _238[15:13];
    assign _1026 = _1024 == _1025;
    assign _1171 = _1026 & _1170;
    assign _1184 = _1171 & _1183;
    assign _1192 = _1184 | _1191;
    assign _1198 = _1192 | _1197;
    assign _1209 = _1198 | _1208;
    assign _1231 = _1209 | _1230;
    assign _1232 = ~ _1231;
    assign _1233 = _1023 & _1232;
    assign _8299 = _1233 ? _8298 : t0_delay_left;
    assign _1018 = t0_delay_left == _1021;
    assign _1019 = ~ _1018;
    assign _8302 = _1019 ? _8301 : _8299;
    assign _1013 = ~ _1012;
    assign _8303 = _1013 ? t0_delay_left : _8302;
    assign _1007 = ~ _1006;
    assign _8305 = _1007 ? _1021 : _8303;
    assign _239 = _8305;
    assign _240 = _239;
    always @(posedge _253) begin
        if (_251)
            t0_delay_left <= _1021;
        else
            t0_delay_left <= _240;
    end
    assign _1022 = t0_delay_left == _1021;
    assign _8324 = cfg_t0_clkdiv - _1264;
    assign _8310 = _987[0:0];
    assign _8307 = 7'b1010111;
    assign _8308 = _980 == _8307;
    assign _8306 = _974 & _978;
    assign _8309 = _8306 & _8308;
    assign _8311 = _8309 ? _8310 : cfg_pair;
    assign _241 = _8311;
    always @(posedge _253) begin
        if (_251)
            cfg_pair <= _968;
        else
            cfg_pair <= _241;
    end
    assign _985 = cfg_pair == _968;
    assign _8314 = _980 == _6163;
    assign _8312 = _974 & _978;
    assign _8315 = _8312 & _8314;
    assign _8316 = _8315 & _985;
    assign _8317 = _8316 ? _987 : cfg_t0_clkdiv;
    assign _242 = _8317;
    always @(posedge _253) begin
        if (_251)
            cfg_t0_clkdiv <= _419;
        else
            cfg_t0_clkdiv <= _242;
    end
    assign _8322 = cfg_t0_clkdiv == _419;
    assign _8326 = _8322 ? _419 : _8324;
    assign _8320 = t0_div_count - _1264;
    assign _8327 = _1012 ? _8326 : _8320;
    assign _8318 = ~ _1006;
    assign _8329 = _8318 ? _419 : _8327;
    assign _243 = _8329;
    always @(posedge _253) begin
        if (_251)
            t0_div_count <= _419;
        else
            t0_div_count <= _243;
    end
    assign _1012 = t0_div_count == _419;
    assign _1000 = ~ _990;
    assign _656 = 8'b00110000;
    assign _8334 = _987[7:0];
    assign _8331 = 7'b1010000;
    assign _8332 = _980 == _8331;
    assign _8330 = _974 & _978;
    assign _8333 = _8330 & _8332;
    assign _8335 = _8333 ? _8334 : cfg_load;
    assign _244 = _8335;
    always @(posedge _253) begin
        if (_251)
            cfg_load <= _656;
        else
            cfg_load <= _244;
    end
    assign _997 = cfg_load[7:4];
    assign _992 = 7'b1000000;
    assign _993 = _980 < _992;
    assign _991 = _974 & _978;
    assign _994 = _991 & _993;
    assign _995 = { _994,
                    _994 };
    assign _996 = { _995,
                    _995 };
    assign _998 = _996 & _997;
    assign _999 = _998[0:0];
    assign _1001 = _999 & _1000;
    always @(posedge _253) begin
        if (_251)
            t0_loaded <= _968;
        else
            t0_loaded <= _1001;
    end
    assign _1005 = ~ t0_loaded;
    assign _990 = cfg_ctrl[0:0];
    assign _1006 = _990 & _1005;
    assign _1020 = _1006 & _1012;
    assign _1023 = _1020 & _1022;
    assign _8338 = _1023 & _8337;
    assign _8340 = _8338 & _8339;
    assign _8342 = _8340 & _8341;
    assign _8344 = _8342 | _8343;
    assign _245 = _8344;
    assign _524 = _245 & _523;
    assign _8346 = { _8378,
                     _524 };
    assign _8347 = t0_rx_level + _8346;
    assign _8350 = _8347 - _8349;
    assign _246 = _8350;
    always @(posedge _253) begin
        if (_251)
            t0_rx_level <= _773;
        else
            t0_rx_level <= _246;
    end
    assign _6721 = t0_rx_level == _773;
    assign _8371 = ~ _6721;
    assign _987 = _431[15:0];
    assign _8369 = _987[4:0];
    assign _980 = host_cmd[6:0];
    assign _8367 = _980 == _992;
    assign _426 = _255[2:2];
    always @(posedge _253) begin
        if (_251)
            host_mosi_s1 <= gnd;
        else
            host_mosi_s1 <= _426;
    end
    always @(posedge _253) begin
        if (_251)
            host_mosi_s2 <= gnd;
        else
            host_mosi_s2 <= host_mosi_s1;
    end
    assign _424 = 23'b00000000000000000000000;
    assign _8351 = _431[22:0];
    assign _8352 = _417 ? _8351 : host_shift_in;
    assign _8353 = host_cs_n_s2 ? host_shift_in : _8352;
    assign _247 = _8353;
    always @(posedge _253) begin
        if (_251)
            host_shift_in <= _424;
        else
            host_shift_in <= _247;
    end
    assign _431 = { host_shift_in,
                    host_mosi_s2 };
    assign _432 = _431[7:0];
    assign _422 = host_bit_count == _5386;
    assign _8354 = _422 ? _432 : host_cmd;
    assign _8355 = _417 ? _8354 : host_cmd;
    assign _8356 = host_cs_n_s2 ? host_cmd : _8355;
    assign _248 = _8356;
    always @(posedge _253) begin
        if (_251)
            host_cmd <= _922;
        else
            host_cmd <= _248;
    end
    assign _978 = host_cmd[7:7];
    assign _972 = 5'b10111;
    assign _8360 = host_bit_count + _1540;
    assign _8357 = 5'b11000;
    assign _8358 = host_bit_count < _8357;
    assign _8361 = _8358 ? _8360 : host_bit_count;
    assign _8362 = _417 ? _8361 : host_bit_count;
    assign _8364 = host_cs_n_s2 ? _1618 : _8362;
    assign _249 = _8364;
    always @(posedge _253) begin
        if (_251)
            host_bit_count <= _1618;
        else
            host_bit_count <= _249;
    end
    assign _973 = host_bit_count == _972;
    assign _389 = _255[1:1];
    always @(posedge _253) begin
        if (_251)
            host_cs_n_s1 <= vdd;
        else
            host_cs_n_s1 <= _389;
    end
    always @(posedge _253) begin
        if (_251)
            host_cs_n_s2 <= vdd;
        else
            host_cs_n_s2 <= host_cs_n_s1;
    end
    assign _416 = ~ host_cs_n_s2;
    always @(posedge _253) begin
        if (_251)
            host_sck_prev <= _968;
        else
            host_sck_prev <= host_sck_s2;
    end
    assign _414 = ~ host_sck_prev;
    assign vdd = 1'b1;
    assign _251 = clear;
    assign _253 = clock;
    assign _255 = ui_in;
    assign _394 = _255[0:0];
    always @(posedge _253) begin
        if (_251)
            host_sck_s1 <= gnd;
        else
            host_sck_s1 <= _394;
    end
    always @(posedge _253) begin
        if (_251)
            host_sck_s2 <= gnd;
        else
            host_sck_s2 <= host_sck_s1;
    end
    assign _415 = host_sck_s2 & _414;
    assign _417 = _415 & _416;
    assign _974 = _417 & _973;
    assign _8365 = _974 & _978;
    assign _8368 = _8365 & _8367;
    assign _8370 = _8368 ? _8369 : cfg_ctrl;
    assign _256 = _8370;
    always @(posedge _253) begin
        if (_251)
            cfg_ctrl <= _1618;
        else
            cfg_ctrl <= _256;
    end
    assign _5037 = cfg_ctrl[2:2];
    assign _8372 = _5037 & _8371;
    assign _8374 = _8372 & _8373;
    assign _257 = _8374;
    assign _5024 = _257 | _5023;
    assign _5040 = _5024 | _5039;
    assign _5044 = _5040 & _5043;
    assign _8376 = { _8378,
                     _5044 };
    assign _8377 = t1_tx_level + _8376;
    assign _8380 = _8377 - _8379;
    assign _258 = _8380;
    always @(posedge _253) begin
        if (_251)
            t1_tx_level <= _773;
        else
            t1_tx_level <= _258;
    end
    assign _8382 = t1_tx_level == _8387;
    assign gnd = 1'b0;
    assign _8394 = { gnd,
                     _8382,
                     _8385,
                     _8386,
                     _8388,
                     _8391,
                     _8392,
                     _8393 };
    assign uo_out = _8394;
    assign uio_out = _388;
    assign uio_oe = _347;

endmodule
