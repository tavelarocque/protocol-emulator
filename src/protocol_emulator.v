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

    wire _347;
    wire _348;
    wire [1:0] _345;
    wire [1:0] _344;
    wire _346;
    wire _349;
    wire [1:0] _342;
    wire [1:0] _341;
    wire _343;
    wire _350;
    wire _337;
    wire _338;
    wire [1:0] _334;
    wire _336;
    wire _339;
    wire [1:0] _331;
    wire _333;
    wire _340;
    wire _327;
    wire _328;
    wire [1:0] _324;
    wire _326;
    wire _329;
    wire [1:0] _321;
    wire _323;
    wire _330;
    wire _317;
    wire _318;
    wire [1:0] _314;
    wire _316;
    wire _319;
    wire [1:0] _311;
    wire _313;
    wire _320;
    wire _307;
    wire _308;
    wire [1:0] _304;
    wire _306;
    wire _309;
    wire [1:0] _301;
    wire _303;
    wire _310;
    wire _297;
    wire _298;
    wire [1:0] _294;
    wire _296;
    wire _299;
    wire [1:0] _291;
    wire _293;
    wire _300;
    wire _287;
    wire _288;
    wire [1:0] _284;
    wire _286;
    wire _289;
    wire [1:0] _281;
    wire _283;
    wire _290;
    wire _277;
    wire _278;
    wire [1:0] _271;
    wire _273;
    wire _279;
    wire [1:0] _268;
    wire _270;
    wire _280;
    wire [7:0] _351;
    wire _390;
    wire [1:0] _387;
    wire _389;
    wire _391;
    wire _385;
    wire [1:0] _382;
    wire _384;
    wire _386;
    wire _380;
    wire [1:0] _377;
    wire _379;
    wire _381;
    wire _375;
    wire [1:0] _372;
    wire _374;
    wire _376;
    wire _370;
    wire [1:0] _367;
    wire _369;
    wire _371;
    wire _365;
    wire [1:0] _362;
    wire _364;
    wire _366;
    wire _360;
    wire [1:0] _357;
    wire _359;
    wire _361;
    wire _355;
    wire [1:0] _352;
    wire _354;
    wire _356;
    wire [7:0] _392;
    wire [15:0] _423;
    wire _988;
    wire [14:0] _987;
    wire [15:0] _989;
    wire [15:0] _983;
    wire [15:0] _976;
    wire [15:0] _969;
    wire [15:0] _962;
    wire [1:0] _954;
    wire [13:0] _947;
    wire [15:0] _955;
    wire [7:0] _942;
    wire [15:0] _946;
    wire [15:0] _941;
    wire [6:0] _933;
    wire [15:0] _937;
    wire [5:0] _931;
    wire [15:0] _932;
    wire [15:0] _930;
    wire [11:0] _927;
    wire [15:0] _928;
    wire [15:0] _923;
    wire [15:0] _916;
    wire [15:0] _909;
    wire [15:0] _902;
    wire [14:0] _894;
    wire [15:0] _895;
    wire [9:0] _888;
    wire [15:0] _892;
    wire [15:0] _887;
    wire [15:0] _893;
    wire [1:0] _881;
    wire [15:0] _882;
    wire [15:0] _862;
    wire [15:0] _854;
    wire [15:0] _849;
    wire [15:0] _855;
    wire [15:0] _844;
    wire _832;
    wire [15:0] _836;
    wire _824;
    wire [15:0] _828;
    wire [15:0] _837;
    wire [2:0] _780;
    wire _781;
    wire _782;
    wire [15:0] _819;
    wire _738;
    wire _739;
    wire [15:0] _776;
    wire [15:0] _820;
    wire [15:0] _733;
    wire [15:0] _727;
    wire [15:0] _722;
    wire [15:0] _728;
    wire [10:0] _712;
    wire [15:0] _716;
    wire [15:0] _711;
    wire [15:0] _717;
    wire [12:0] _701;
    wire [15:0] _705;
    wire [15:0] _700;
    wire [15:0] _706;
    wire [15:0] _694;
    wire [15:0] _689;
    wire [15:0] _695;
    wire [15:0] _683;
    wire [15:0] _678;
    wire [15:0] _684;
    wire [15:0] _672;
    wire [15:0] _667;
    wire [15:0] _673;
    wire [15:0] _662;
    wire [15:0] _656;
    wire [15:0] _651;
    wire [15:0] _657;
    wire [15:0] _646;
    wire [15:0] _641;
    wire [15:0] _633;
    wire [15:0] _628;
    wire [15:0] _634;
    wire [15:0] _623;
    wire _611;
    wire [15:0] _615;
    wire _603;
    wire [15:0] _607;
    wire [15:0] _616;
    wire _560;
    wire _561;
    wire [15:0] _598;
    wire _517;
    wire _518;
    wire [15:0] _555;
    wire [15:0] _599;
    wire [15:0] _511;
    wire [15:0] _506;
    wire [15:0] _512;
    wire [15:0] _500;
    wire [15:0] _495;
    wire [15:0] _501;
    wire [15:0] _489;
    wire [15:0] _484;
    wire [15:0] _490;
    wire [15:0] _478;
    wire [15:0] _473;
    wire [15:0] _479;
    wire [15:0] _467;
    wire [15:0] _462;
    wire [15:0] _468;
    wire [15:0] _456;
    wire [15:0] _451;
    wire [15:0] _457;
    wire [15:0] _443;
    reg [15:0] _984;
    wire [15:0] _985;
    wire [15:0] _986;
    wire [4:0] _414;
    wire _415;
    wire _416;
    wire _409;
    wire _404;
    wire _408;
    wire _410;
    wire _417;
    wire [15:0] _990;
    wire [15:0] _991;
    wire [15:0] _3;
    reg [15:0] host_miso_shift;
    wire _8468;
    wire _8467;
    wire _8465;
    wire _8466;
    wire [2:0] _8462;
    wire _8463;
    wire _8461;
    wire _8459;
    wire _8460;
    wire _8457;
    wire [9:0] _8434;
    wire [9:0] _8431;
    wire [9:0] _8432;
    wire [6:0] _998;
    wire _999;
    wire _995;
    wire _996;
    wire _997;
    wire _1000;
    wire _4;
    wire _8429;
    reg _8419;
    wire _8420;
    wire _8415;
    wire _8416;
    wire _8417;
    wire [1:0] _8394;
    wire _8395;
    wire _8392;
    wire _8390;
    wire _8393;
    wire _8396;
    wire [2:0] _8368;
    wire _527;
    wire _8362;
    wire _8360;
    wire _8358;
    wire _8356;
    wire [3:0] _1050;
    wire [3:0] _8319;
    wire [3:0] _8320;
    wire [1:0] _8314;
    wire [3:0] _8315;
    wire [3:0] _8311;
    wire [3:0] _8310;
    wire _8309;
    wire [3:0] _8312;
    wire _8308;
    wire [3:0] _8316;
    wire [3:0] _8317;
    wire _1268;
    wire _526;
    wire _1233;
    wire _1232;
    wire _1234;
    wire _1235;
    wire _1224;
    wire _1226;
    wire _1229;
    wire _1221;
    wire _1208;
    wire [2:0] _1054;
    wire [15:0] _8302;
    wire [5:0] _8292;
    wire [7:0] _1017;
    wire [6:0] _1010;
    wire _1011;
    wire _1008;
    wire _1012;
    wire _1015;
    wire [7:0] _1018;
    wire [7:0] _5;
    reg [7:0] cfg_t0_start;
    wire [1:0] _1286;
    wire [1:0] _1280;
    wire [1:0] _1278;
    wire _1279;
    wire [1:0] _1281;
    wire _1276;
    wire [1:0] _1282;
    wire [1:0] _1283;
    wire [1:0] _1284;
    wire [1:0] _1285;
    wire [1:0] _1287;
    wire [1:0] _6;
    wire [1:0] _7;
    reg [1:0] t0_page;
    wire [7:0] _8293;
    wire [7:0] _1293;
    wire [6:0] _1289;
    wire _1290;
    wire _1288;
    wire _1291;
    wire _1292;
    wire [7:0] _1294;
    wire [7:0] _8;
    reg [7:0] cfg_t0_timeout_vector;
    wire _8291;
    wire [7:0] _8294;
    wire [7:0] _8288;
    wire [7:0] _8289;
    wire [15:0] _1302;
    wire [15:0] _1303;
    wire [15:0] _1304;
    wire [15:0] _1305;
    wire [15:0] _1306;
    wire [15:0] _1308;
    wire [15:0] _9;
    wire [15:0] _10;
    reg [15:0] t0_wait_count;
    wire [6:0] _1310;
    wire _1311;
    wire _1309;
    wire _1312;
    wire _1313;
    wire [15:0] _1314;
    wire [15:0] _11;
    reg [15:0] cfg_t0_timeout;
    wire _1315;
    wire _1300;
    wire _1297;
    wire _1296;
    wire _1298;
    wire _1299;
    wire _1301;
    wire _1316;
    wire _1318;
    wire _1319;
    wire _1320;
    wire _1322;
    wire _12;
    wire _13;
    reg t0_waiting;
    wire [15:0] _1217;
    wire _1219;
    wire _1210;
    wire _1220;
    wire _1206;
    wire _1204;
    wire _1203;
    wire _1202;
    wire _1201;
    wire _1200;
    wire _1199;
    wire _1198;
    wire _1197;
    wire [2:0] _1056;
    reg _1205;
    wire _1207;
    wire _8284;
    wire _8283;
    wire _8285;
    wire _8286;
    wire _8279;
    wire _8278;
    wire _8276;
    wire _8277;
    wire _8273;
    wire _8274;
    wire _8275;
    wire [15:0] _8258;
    wire [2:0] _8255;
    wire _8256;
    wire [15:0] _8259;
    wire _8252;
    wire [15:0] _8253;
    wire _8247;
    wire [15:0] _8248;
    wire [15:0] _8249;
    wire _8243;
    wire [15:0] _8244;
    wire [15:0] _8203;
    wire [15:0] _8202;
    wire [15:0] _8201;
    wire _8198;
    wire [15:0] _8199;
    wire [15:0] _8226;
    wire _8224;
    wire [15:0] _8227;
    wire [1:0] _8217;
    wire _8219;
    wire [15:0] _8220;
    wire _2053;
    wire [1:0] _2054;
    wire [3:0] _2055;
    wire [7:0] _2056;
    wire [15:0] _2057;
    wire [31:0] _2058;
    wire [31:0] _1382;
    wire [6:0] _1324;
    wire _1325;
    wire _1323;
    wire _1326;
    wire _1327;
    wire [15:0] _1328;
    wire [15:0] _14;
    reg [15:0] cfg_t0_crc_init_lo;
    wire [6:0] _1330;
    wire _1331;
    wire _1329;
    wire _1332;
    wire _1333;
    wire [15:0] _1334;
    wire [15:0] _15;
    reg [15:0] cfg_t0_crc_init_hi;
    wire [31:0] _1613;
    wire [15:0] _1610;
    wire [31:0] _1611;
    wire [31:0] _1612;
    wire [31:0] _1614;
    wire [31:0] _1615;
    wire _1608;
    wire [31:0] _1616;
    wire _1596;
    wire _1595;
    wire _1594;
    wire _1593;
    wire _1592;
    wire _1591;
    wire _1590;
    wire _1589;
    wire _1588;
    wire _1587;
    wire _1586;
    wire _1585;
    wire _1584;
    wire _1583;
    wire _1582;
    wire _1581;
    wire [4:0] _1578;
    wire [4:0] _1579;
    wire [3:0] _1580;
    reg _1597;
    wire [15:0] _1575;
    wire [15:0] _1576;
    wire _1577;
    wire _1391;
    wire _1598;
    wire _1388;
    wire _1599;
    wire [1:0] _1600;
    wire [3:0] _1601;
    wire [7:0] _1602;
    wire [15:0] _1603;
    wire [31:0] _1604;
    wire [6:0] _1336;
    wire _1337;
    wire _1335;
    wire _1338;
    wire _1339;
    wire [15:0] _1340;
    wire [15:0] _16;
    reg [15:0] cfg_t0_crc_poly_lo;
    wire [6:0] _1342;
    wire _1343;
    wire _1341;
    wire _1344;
    wire _1345;
    wire [15:0] _1346;
    wire [15:0] _17;
    reg [15:0] cfg_t0_crc_poly_hi;
    wire [31:0] _1387;
    wire [31:0] _1605;
    wire [30:0] _1385;
    wire [31:0] _1386;
    wire [31:0] _1606;
    wire _1378;
    wire [2:0] _1375;
    wire _1376;
    wire _1374;
    wire _1379;
    wire [2:0] _1361;
    wire _1362;
    wire _1363;
    wire _1360;
    wire _1365;
    wire _1366;
    wire _1351;
    wire _1367;
    wire _1368;
    wire _1369;
    wire _1370;
    wire _1372;
    wire _18;
    wire _19;
    reg t0_crc_run;
    wire _1373;
    wire _1380;
    wire [31:0] _1607;
    wire [31:0] _1617;
    wire [31:0] _1618;
    wire [31:0] _1619;
    wire [31:0] _1620;
    wire [31:0] _20;
    wire [31:0] _21;
    reg [31:0] t0_crc;
    wire [31:0] _2059;
    wire [15:0] _2060;
    wire _1193;
    wire [2:0] _1190;
    wire _1191;
    wire _1192;
    wire _1194;
    wire [2:0] _1186;
    wire _1188;
    wire _1189;
    wire _1195;
    wire _1183;
    wire _1181;
    wire _1182;
    wire _1184;
    wire [2:0] _1176;
    wire _1178;
    wire _1179;
    wire _1185;
    wire _1173;
    wire _1171;
    wire _1172;
    wire _1174;
    wire [2:0] _1166;
    wire _1168;
    wire _1169;
    wire _1175;
    wire _1163;
    wire _1161;
    wire _1162;
    wire _1164;
    wire [2:0] _1156;
    wire _1158;
    wire _1159;
    wire _1165;
    wire _1153;
    wire _1151;
    wire _1152;
    wire _1154;
    wire [2:0] _1146;
    wire _1148;
    wire _1149;
    wire _1155;
    wire _1143;
    wire _1141;
    wire _1142;
    wire _1144;
    wire [2:0] _1137;
    wire [2:0] _1136;
    wire _1138;
    wire _1139;
    wire _1145;
    wire _1133;
    wire _1131;
    wire _1132;
    wire _1134;
    wire [2:0] _1126;
    wire _1128;
    wire _1129;
    wire _1135;
    wire _1785;
    wire _1778;
    wire _1779;
    wire _1786;
    wire _1787;
    wire _22;
    reg smp_data;
    wire _1874;
    wire _1772;
    wire _1773;
    wire _1774;
    wire _1771;
    wire _1775;
    wire _1811;
    wire _1807;
    wire _1808;
    wire [7:0] _1792;
    wire [6:0] _1789;
    wire _1790;
    wire _1788;
    wire _1791;
    wire [7:0] _1793;
    wire [7:0] _23;
    reg [7:0] cfg_smp_sync;
    wire [7:0] _1803;
    wire [6:0] _1799;
    wire [7:0] _1800;
    wire [7:0] _1797;
    wire [7:0] _1798;
    wire _1748;
    wire _1741;
    wire _1714;
    wire _1715;
    wire _1716;
    wire _1742;
    wire _1749;
    wire _1750;
    wire _1751;
    wire [7:0] _1801;
    wire [7:0] _1802;
    wire [7:0] _1804;
    wire [7:0] _1805;
    wire [7:0] _24;
    reg [7:0] smp_history;
    wire [6:0] _1765;
    wire [7:0] _1766;
    wire _1767;
    wire _1768;
    wire _1769;
    wire _1770;
    wire _1809;
    wire _1810;
    wire _1812;
    wire _1813;
    wire _25;
    reg smp_synced;
    wire _1776;
    wire _1758;
    wire [3:0] _1831;
    wire [3:0] _1826;
    wire [3:0] _1740;
    wire _1823;
    wire _1824;
    wire [3:0] _1827;
    wire _1746;
    wire _1747;
    wire [3:0] _1828;
    wire [3:0] _1735;
    wire [3:0] _1731;
    wire _1732;
    wire _1733;
    wire [3:0] _1736;
    wire _1817;
    wire _1743;
    wire _1744;
    wire _1745;
    wire _1815;
    wire _1816;
    wire _1818;
    wire _1819;
    wire _26;
    reg smp_slevel;
    wire _1723;
    wire _1724;
    wire _1728;
    wire _1729;
    wire [3:0] _1737;
    wire [3:0] _1738;
    wire [3:0] _1739;
    wire _1710;
    wire _1711;
    wire [3:0] _1829;
    wire [3:0] _1830;
    wire [3:0] _1832;
    wire [3:0] _1833;
    wire [3:0] _27;
    reg [3:0] smp_run;
    wire _1756;
    wire [2:0] _1712;
    wire _1753;
    wire _1754;
    wire _1755;
    wire _1757;
    wire _1759;
    wire _1760;
    wire [4:0] _1709;
    wire _1718;
    wire _1686;
    wire [4:0] _1656;
    wire [4:0] _1856;
    wire [4:0] _1705;
    wire [4:0] _1706;
    wire [4:0] _1658;
    wire [4:0] _1677;
    wire [4:0] _1678;
    wire _1672;
    wire _1673;
    wire _1846;
    wire [2:0] _1694;
    wire [2:0] _1842;
    wire [2:0] _1838;
    wire _1835;
    wire _1836;
    wire [2:0] _1839;
    wire [2:0] _1841;
    wire [2:0] _1843;
    wire [2:0] _1844;
    wire [2:0] _28;
    reg [2:0] smp_missed;
    wire _1668;
    wire _1691;
    wire _1692;
    wire [2:0] _1695;
    wire [2:0] _1697;
    wire _1698;
    wire [2:0] _1666;
    wire _1690;
    wire _1699;
    wire _1688;
    wire _1700;
    wire _1684;
    wire _1685;
    wire _1701;
    wire _1702;
    wire _1847;
    wire _1848;
    wire _29;
    reg smp_carrier;
    wire [14:0] _1853;
    wire [6:0] _1850;
    wire _1851;
    wire _1849;
    wire _1852;
    wire [14:0] _1854;
    wire [14:0] _30;
    reg [14:0] cfg_smp_time;
    wire [4:0] _1662;
    wire _1663;
    wire _1664;
    wire _1665;
    wire _1674;
    wire _1675;
    wire [4:0] _1680;
    wire _1681;
    wire _1682;
    wire _1650;
    wire _1683;
    wire _1703;
    wire [4:0] _1708;
    wire [4:0] _1857;
    wire [4:0] _1858;
    wire [4:0] _31;
    reg [4:0] smp_phase;
    wire _1659;
    wire _1660;
    wire [9:0] _1862;
    wire _1863;
    wire _1864;
    wire [9:0] _1866;
    wire [9:0] _1867;
    wire [9:0] _1868;
    wire [9:0] _32;
    reg [9:0] smp_pre;
    wire _1784;
    wire _1870;
    wire _1633;
    wire _1632;
    wire _1631;
    wire _1630;
    wire _1629;
    wire _1628;
    wire _1627;
    wire _1626;
    reg _1634;
    reg smp_fall;
    reg smp_mid;
    wire _1871;
    wire _1872;
    wire _33;
    reg smp_last;
    wire _1648;
    wire _1647;
    wire _1646;
    wire _1645;
    wire _1644;
    wire _1643;
    wire _1642;
    wire _1641;
    reg _1649;
    wire _1654;
    wire _1661;
    wire _1687;
    wire _1719;
    wire _1761;
    wire _1777;
    wire _1873;
    wire [9:0] _1622;
    wire _1624;
    wire _1625;
    wire _1875;
    wire _1876;
    wire _34;
    reg smp_strobe;
    wire _1114;
    wire _1113;
    wire _1112;
    wire [1:0] _1111;
    reg _1115;
    wire _1109;
    wire _1108;
    wire _1107;
    wire [1:0] _1106;
    reg _1110;
    wire _1104;
    wire _1103;
    wire _1102;
    wire [1:0] _1101;
    reg _1105;
    wire _1099;
    wire _1098;
    wire _1097;
    wire [1:0] _1096;
    reg _1100;
    wire _1094;
    wire _1093;
    wire _1092;
    wire [1:0] _1091;
    reg _1095;
    wire _1089;
    wire _1088;
    wire _1087;
    wire [1:0] _1086;
    reg _1090;
    wire _1084;
    wire _1083;
    wire _1082;
    wire [1:0] _1081;
    reg _1085;
    wire _1079;
    wire [7:0] _275;
    wire _8149;
    wire _8148;
    wire _8147;
    wire _8146;
    wire _8145;
    wire _8144;
    wire _8143;
    wire _8142;
    reg _8150;
    wire _8141;
    wire [3:0] _8139;
    wire [2:0] _8136;
    wire [3:0] _8137;
    wire _8140;
    wire _8151;
    wire _8132;
    wire _8131;
    wire _8130;
    wire _8129;
    wire _8128;
    wire _8127;
    wire _8126;
    wire _8125;
    reg _8133;
    wire _8124;
    wire [3:0] _8122;
    wire [2:0] _8119;
    wire [3:0] _8120;
    wire _8123;
    wire _8134;
    wire _8115;
    wire _8114;
    wire _8113;
    wire _8112;
    wire _8111;
    wire _8110;
    wire _8109;
    wire _8108;
    reg _8116;
    wire _8107;
    wire [3:0] _8105;
    wire [2:0] _8102;
    wire [3:0] _8103;
    wire _8106;
    wire _8117;
    wire _8098;
    wire _8097;
    wire _8096;
    wire _8095;
    wire _8094;
    wire _8093;
    wire _8092;
    wire _8091;
    reg _8099;
    wire _8090;
    wire [3:0] _8088;
    wire [2:0] _8085;
    wire [3:0] _8086;
    wire _8089;
    wire _8100;
    wire _8081;
    wire _8080;
    wire _8079;
    wire _8078;
    wire _8077;
    wire _8076;
    wire _8075;
    wire _8074;
    reg _8082;
    wire _8073;
    wire [3:0] _8071;
    wire [2:0] _8068;
    wire [3:0] _8069;
    wire _8072;
    wire _8083;
    wire _8064;
    wire _8063;
    wire _8062;
    wire _8061;
    wire _8060;
    wire _8059;
    wire _8058;
    wire _8057;
    reg _8065;
    wire _8056;
    wire [3:0] _8054;
    wire [2:0] _8051;
    wire [3:0] _8052;
    wire _8055;
    wire _8066;
    wire _8047;
    wire _8046;
    wire _8045;
    wire _8044;
    wire _8043;
    wire _8042;
    wire _8041;
    wire _8040;
    reg _8048;
    wire _8039;
    wire [3:0] _8037;
    wire [2:0] _8034;
    wire [3:0] _8035;
    wire _8038;
    wire _8049;
    wire _8030;
    wire _8029;
    wire _8028;
    wire _8027;
    wire _8026;
    wire _8025;
    wire _8024;
    wire [1:0] _8017;
    wire [3:0] _8018;
    wire [2:0] _8013;
    wire [3:0] _8014;
    wire _8011;
    wire [3:0] _8015;
    wire _8010;
    wire [3:0] _8019;
    wire [2:0] _8007;
    wire [2:0] _8008;
    wire _8009;
    wire [3:0] _8021;
    wire [7:0] _8022;
    wire _8023;
    reg _8031;
    wire _7999;
    wire _7998;
    wire _7997;
    wire _7996;
    wire _7995;
    wire _7994;
    wire _7993;
    wire _7992;
    reg _8000;
    wire _7991;
    wire [2:0] _7988;
    wire [4:0] _7989;
    wire _7990;
    wire _8001;
    wire _7983;
    wire _7982;
    wire _7981;
    wire _7980;
    wire _7979;
    wire _7978;
    wire _7977;
    wire _7976;
    reg _7984;
    wire _7975;
    wire [2:0] _7972;
    wire [4:0] _7973;
    wire _7974;
    wire _7985;
    wire _7967;
    wire _7966;
    wire _7965;
    wire _7964;
    wire _7963;
    wire _7962;
    wire _7961;
    wire _7960;
    reg _7968;
    wire _7959;
    wire [2:0] _7956;
    wire [4:0] _7957;
    wire _7958;
    wire _7969;
    wire _7951;
    wire _7950;
    wire _7949;
    wire _7948;
    wire _7947;
    wire _7946;
    wire _7945;
    wire _7944;
    reg _7952;
    wire _7943;
    wire [2:0] _7940;
    wire [4:0] _7941;
    wire _7942;
    wire _7953;
    wire _7935;
    wire _7934;
    wire _7933;
    wire _7932;
    wire _7931;
    wire _7930;
    wire _7929;
    wire _7928;
    reg _7936;
    wire _7927;
    wire [2:0] _7924;
    wire [4:0] _7925;
    wire _7926;
    wire _7937;
    wire _7919;
    wire _7918;
    wire _7917;
    wire _7916;
    wire _7915;
    wire _7914;
    wire _7913;
    wire _7912;
    reg _7920;
    wire _7911;
    wire [2:0] _7908;
    wire [4:0] _7909;
    wire _7910;
    wire _7921;
    wire _7903;
    wire _7902;
    wire _7901;
    wire _7900;
    wire _7899;
    wire _7898;
    wire _7897;
    wire _7896;
    reg _7904;
    wire _7895;
    wire [2:0] _7892;
    wire [4:0] _7893;
    wire _7894;
    wire _7905;
    wire _7887;
    wire _7886;
    wire _7885;
    wire _7884;
    wire _7883;
    wire _7882;
    wire _7881;
    wire _7880;
    reg _7888;
    wire _7879;
    wire [2:0] _7876;
    wire [4:0] _7877;
    wire _7878;
    wire _7889;
    wire [7:0] _8002;
    wire _7869;
    wire _7868;
    wire _7867;
    wire _7866;
    wire _7865;
    wire _7864;
    wire _7863;
    wire _7862;
    reg _7870;
    wire _7861;
    wire [2:0] _7858;
    wire [3:0] _7859;
    wire _7860;
    wire _7871;
    wire _7854;
    wire _7853;
    wire _7852;
    wire _7851;
    wire _7850;
    wire _7849;
    wire _7848;
    wire _7847;
    reg _7855;
    wire _7846;
    wire [2:0] _7843;
    wire [3:0] _7844;
    wire _7845;
    wire _7856;
    wire _7839;
    wire _7838;
    wire _7837;
    wire _7836;
    wire _7835;
    wire _7834;
    wire _7833;
    wire _7832;
    reg _7840;
    wire _7831;
    wire [2:0] _7828;
    wire [3:0] _7829;
    wire _7830;
    wire _7841;
    wire _7824;
    wire _7823;
    wire _7822;
    wire _7821;
    wire _7820;
    wire _7819;
    wire _7818;
    wire _7817;
    reg _7825;
    wire _7816;
    wire [2:0] _7813;
    wire [3:0] _7814;
    wire _7815;
    wire _7826;
    wire _7809;
    wire _7808;
    wire _7807;
    wire _7806;
    wire _7805;
    wire _7804;
    wire _7803;
    wire _7802;
    reg _7810;
    wire _7801;
    wire [2:0] _7798;
    wire [3:0] _7799;
    wire _7800;
    wire _7811;
    wire _7794;
    wire _7793;
    wire _7792;
    wire _7791;
    wire _7790;
    wire _7789;
    wire _7788;
    wire _7787;
    reg _7795;
    wire _7786;
    wire [2:0] _7783;
    wire [3:0] _7784;
    wire _7785;
    wire _7796;
    wire _7779;
    wire _7778;
    wire _7777;
    wire _7776;
    wire _7775;
    wire _7774;
    wire _7773;
    wire _7772;
    reg _7780;
    wire _7771;
    wire [2:0] _7768;
    wire [3:0] _7769;
    wire _7770;
    wire _7781;
    wire _7764;
    wire _7763;
    wire _7762;
    wire _7761;
    wire _7760;
    wire _7759;
    wire _7758;
    wire _7757;
    reg _7765;
    wire _7756;
    wire [3:0] _7754;
    wire [7:0] _681;
    wire [7:0] _1884;
    wire [6:0] _1878;
    wire _1879;
    wire _1877;
    wire _1880;
    wire _1883;
    wire [7:0] _1885;
    wire [7:0] _35;
    reg [7:0] cfg_t3_out_cfg;
    wire [2:0] _7751;
    wire [2:0] _7752;
    wire [3:0] _7753;
    wire _7755;
    wire _7766;
    wire [7:0] _7872;
    wire _7745;
    wire _7744;
    wire _7743;
    wire _7742;
    wire _7741;
    wire _7740;
    wire _7739;
    wire _7738;
    reg _7746;
    wire _7737;
    wire [2:0] _7734;
    wire [3:0] _7735;
    wire _7736;
    wire _7747;
    wire _7730;
    wire _7729;
    wire _7728;
    wire _7727;
    wire _7726;
    wire _7725;
    wire _7724;
    wire _7723;
    reg _7731;
    wire _7722;
    wire [2:0] _7719;
    wire [3:0] _7720;
    wire _7721;
    wire _7732;
    wire _7715;
    wire _7714;
    wire _7713;
    wire _7712;
    wire _7711;
    wire _7710;
    wire _7709;
    wire _7708;
    reg _7716;
    wire _7707;
    wire [2:0] _7704;
    wire [3:0] _7705;
    wire _7706;
    wire _7717;
    wire _7700;
    wire _7699;
    wire _7698;
    wire _7697;
    wire _7696;
    wire _7695;
    wire _7694;
    wire _7693;
    reg _7701;
    wire _7692;
    wire [2:0] _7689;
    wire [3:0] _7690;
    wire _7691;
    wire _7702;
    wire _7685;
    wire _7684;
    wire _7683;
    wire _7682;
    wire _7681;
    wire _7680;
    wire _7679;
    wire _7678;
    reg _7686;
    wire _7677;
    wire [2:0] _7674;
    wire [3:0] _7675;
    wire _7676;
    wire _7687;
    wire _7670;
    wire _7669;
    wire _7668;
    wire _7667;
    wire _7666;
    wire _7665;
    wire _7664;
    wire _7663;
    reg _7671;
    wire _7662;
    wire [2:0] _7659;
    wire [3:0] _7660;
    wire _7661;
    wire _7672;
    wire _7655;
    wire _7654;
    wire _7653;
    wire _7652;
    wire _7651;
    wire _7650;
    wire _7649;
    wire _7648;
    reg _7656;
    wire _7647;
    wire [2:0] _7644;
    wire [3:0] _7645;
    wire _7646;
    wire _7657;
    wire _7640;
    wire _7639;
    wire _7638;
    wire _7637;
    wire _7636;
    wire _7635;
    wire _7634;
    wire _7633;
    reg _7641;
    wire _7632;
    wire [3:0] _7630;
    wire [7:0] _1891;
    wire [6:0] _1887;
    wire _1888;
    wire _1886;
    wire _1889;
    wire _1890;
    wire [7:0] _1892;
    wire [7:0] _36;
    reg [7:0] cfg_t3_set_cfg;
    wire [2:0] _7627;
    wire [2:0] _7628;
    wire [3:0] _7629;
    wire _7631;
    wire _7642;
    wire [7:0] _7748;
    wire _4229;
    wire _4228;
    wire _4227;
    wire _4226;
    wire _4225;
    wire _4224;
    wire _4223;
    wire _4222;
    reg _4230;
    wire _4221;
    wire [3:0] _4219;
    wire [2:0] _4216;
    wire [3:0] _4217;
    wire _4220;
    wire _4231;
    wire _4212;
    wire _4211;
    wire _4210;
    wire _4209;
    wire _4208;
    wire _4207;
    wire _4206;
    wire _4205;
    reg _4213;
    wire _4204;
    wire [3:0] _4202;
    wire [2:0] _4199;
    wire [3:0] _4200;
    wire _4203;
    wire _4214;
    wire _4195;
    wire _4194;
    wire _4193;
    wire _4192;
    wire _4191;
    wire _4190;
    wire _4189;
    wire _4188;
    reg _4196;
    wire _4187;
    wire [3:0] _4185;
    wire [2:0] _4182;
    wire [3:0] _4183;
    wire _4186;
    wire _4197;
    wire _4178;
    wire _4177;
    wire _4176;
    wire _4175;
    wire _4174;
    wire _4173;
    wire _4172;
    wire _4171;
    reg _4179;
    wire _4170;
    wire [3:0] _4168;
    wire [2:0] _4165;
    wire [3:0] _4166;
    wire _4169;
    wire _4180;
    wire _4161;
    wire _4160;
    wire _4159;
    wire _4158;
    wire _4157;
    wire _4156;
    wire _4155;
    wire _4154;
    reg _4162;
    wire _4153;
    wire [3:0] _4151;
    wire [2:0] _4148;
    wire [3:0] _4149;
    wire _4152;
    wire _4163;
    wire _4144;
    wire _4143;
    wire _4142;
    wire _4141;
    wire _4140;
    wire _4139;
    wire _4138;
    wire _4137;
    reg _4145;
    wire _4136;
    wire [3:0] _4134;
    wire [2:0] _4131;
    wire [3:0] _4132;
    wire _4135;
    wire _4146;
    wire _4127;
    wire _4126;
    wire _4125;
    wire _4124;
    wire _4123;
    wire _4122;
    wire _4121;
    wire _4120;
    reg _4128;
    wire _4119;
    wire [3:0] _4117;
    wire [2:0] _4114;
    wire [3:0] _4115;
    wire _4118;
    wire _4129;
    wire _4110;
    wire _4109;
    wire _4108;
    wire _4107;
    wire _4106;
    wire _4105;
    wire _4104;
    wire [1:0] _4097;
    wire [3:0] _4098;
    wire [2:0] _4093;
    wire [3:0] _4094;
    wire _4090;
    wire [3:0] _4095;
    wire _4089;
    wire [3:0] _4099;
    wire [2:0] _4086;
    wire [2:0] _4087;
    wire _4088;
    wire [3:0] _4101;
    wire [7:0] _4102;
    wire _4103;
    reg _4111;
    wire _4078;
    wire _4077;
    wire _4076;
    wire _4075;
    wire _4074;
    wire _4073;
    wire _4072;
    wire _4071;
    reg _4079;
    wire _4070;
    wire [2:0] _4067;
    wire [4:0] _4068;
    wire _4069;
    wire _4080;
    wire _4062;
    wire _4061;
    wire _4060;
    wire _4059;
    wire _4058;
    wire _4057;
    wire _4056;
    wire _4055;
    reg _4063;
    wire _4054;
    wire [2:0] _4051;
    wire [4:0] _4052;
    wire _4053;
    wire _4064;
    wire _4046;
    wire _4045;
    wire _4044;
    wire _4043;
    wire _4042;
    wire _4041;
    wire _4040;
    wire _4039;
    reg _4047;
    wire _4038;
    wire [2:0] _4035;
    wire [4:0] _4036;
    wire _4037;
    wire _4048;
    wire _4030;
    wire _4029;
    wire _4028;
    wire _4027;
    wire _4026;
    wire _4025;
    wire _4024;
    wire _4023;
    reg _4031;
    wire _4022;
    wire [2:0] _4019;
    wire [4:0] _4020;
    wire _4021;
    wire _4032;
    wire _4014;
    wire _4013;
    wire _4012;
    wire _4011;
    wire _4010;
    wire _4009;
    wire _4008;
    wire _4007;
    reg _4015;
    wire _4006;
    wire [2:0] _4003;
    wire [4:0] _4004;
    wire _4005;
    wire _4016;
    wire _3998;
    wire _3997;
    wire _3996;
    wire _3995;
    wire _3994;
    wire _3993;
    wire _3992;
    wire _3991;
    reg _3999;
    wire _3990;
    wire [2:0] _3987;
    wire [4:0] _3988;
    wire _3989;
    wire _4000;
    wire _3982;
    wire _3981;
    wire _3980;
    wire _3979;
    wire _3978;
    wire _3977;
    wire _3976;
    wire _3975;
    reg _3983;
    wire _3974;
    wire [2:0] _3971;
    wire [4:0] _3972;
    wire _3973;
    wire _3984;
    wire _3966;
    wire _3965;
    wire _3964;
    wire _3963;
    wire _3962;
    wire _3961;
    wire _3960;
    wire _3959;
    reg _3967;
    wire _3899;
    wire [2:0] _3896;
    wire [4:0] _3897;
    wire _3898;
    wire _3968;
    wire [7:0] _4081;
    wire _3889;
    wire _3888;
    wire _3887;
    wire _3886;
    wire _3885;
    wire _3884;
    wire _3883;
    wire _3882;
    reg _3890;
    wire _3881;
    wire [2:0] _3878;
    wire [3:0] _3879;
    wire _3880;
    wire _3891;
    wire _3874;
    wire _3873;
    wire _3872;
    wire _3871;
    wire _3870;
    wire _3869;
    wire _3868;
    wire _3867;
    reg _3875;
    wire _3866;
    wire [2:0] _3863;
    wire [3:0] _3864;
    wire _3865;
    wire _3876;
    wire _3859;
    wire _3858;
    wire _3857;
    wire _3856;
    wire _3855;
    wire _3854;
    wire _3853;
    wire _3852;
    reg _3860;
    wire _3851;
    wire [2:0] _3848;
    wire [3:0] _3849;
    wire _3850;
    wire _3861;
    wire _3844;
    wire _3843;
    wire _3842;
    wire _3841;
    wire _3840;
    wire _3839;
    wire _3838;
    wire _3837;
    reg _3845;
    wire _3836;
    wire [2:0] _3833;
    wire [3:0] _3834;
    wire _3835;
    wire _3846;
    wire _3829;
    wire _3828;
    wire _3827;
    wire _3826;
    wire _3825;
    wire _3824;
    wire _3823;
    wire _3822;
    reg _3830;
    wire _3821;
    wire [2:0] _3818;
    wire [3:0] _3819;
    wire _3820;
    wire _3831;
    wire _3814;
    wire _3813;
    wire _3812;
    wire _3811;
    wire _3810;
    wire _3809;
    wire _3808;
    wire _3807;
    reg _3815;
    wire _3806;
    wire [2:0] _3803;
    wire [3:0] _3804;
    wire _3805;
    wire _3816;
    wire _3799;
    wire _3798;
    wire _3797;
    wire _3796;
    wire _3795;
    wire _3794;
    wire _3793;
    wire _3792;
    reg _3800;
    wire _3791;
    wire [2:0] _3788;
    wire [3:0] _3789;
    wire _3790;
    wire _3801;
    wire _3784;
    wire _3783;
    wire _3782;
    wire _3781;
    wire _3780;
    wire _3779;
    wire _3778;
    wire _3777;
    reg _3785;
    wire _3749;
    wire [3:0] _3747;
    wire [7:0] _1900;
    wire [6:0] _1894;
    wire _1895;
    wire _1893;
    wire _1896;
    wire _1899;
    wire [7:0] _1901;
    wire [7:0] _37;
    reg [7:0] cfg_t2_out_cfg;
    wire [2:0] _3744;
    wire [2:0] _3745;
    wire [3:0] _3746;
    wire _3748;
    wire _3786;
    wire [7:0] _3892;
    wire _3738;
    wire _3737;
    wire _3736;
    wire _3735;
    wire _3734;
    wire _3733;
    wire _3732;
    wire _3731;
    reg _3739;
    wire _3730;
    wire [2:0] _3727;
    wire [3:0] _3728;
    wire _3729;
    wire _3740;
    wire _3723;
    wire _3722;
    wire _3721;
    wire _3720;
    wire _3719;
    wire _3718;
    wire _3717;
    wire _3716;
    reg _3724;
    wire _3715;
    wire [2:0] _3712;
    wire [3:0] _3713;
    wire _3714;
    wire _3725;
    wire _3708;
    wire _3707;
    wire _3706;
    wire _3705;
    wire _3704;
    wire _3703;
    wire _3702;
    wire _3701;
    reg _3709;
    wire _3700;
    wire [2:0] _3697;
    wire [3:0] _3698;
    wire _3699;
    wire _3710;
    wire _3693;
    wire _3692;
    wire _3691;
    wire _3690;
    wire _3689;
    wire _3688;
    wire _3687;
    wire _3686;
    reg _3694;
    wire _3685;
    wire [2:0] _3682;
    wire [3:0] _3683;
    wire _3684;
    wire _3695;
    wire _3678;
    wire _3677;
    wire _3676;
    wire _3675;
    wire _3674;
    wire _3673;
    wire _3672;
    wire _3671;
    reg _3679;
    wire _3670;
    wire [2:0] _3667;
    wire [3:0] _3668;
    wire _3669;
    wire _3680;
    wire _3663;
    wire _3662;
    wire _3661;
    wire _3660;
    wire _3659;
    wire _3658;
    wire _3657;
    wire _3656;
    reg _3664;
    wire _3655;
    wire [2:0] _3652;
    wire [3:0] _3653;
    wire _3654;
    wire _3665;
    wire _3648;
    wire _3647;
    wire _3646;
    wire _3645;
    wire _3644;
    wire _3643;
    wire _3642;
    wire _3641;
    reg _3649;
    wire _3640;
    wire [2:0] _3637;
    wire [3:0] _3638;
    wire _3639;
    wire _3650;
    wire _3633;
    wire _3632;
    wire _3631;
    wire _3630;
    wire _3629;
    wire _3628;
    wire _3627;
    wire _3626;
    reg _3634;
    wire _3622;
    wire [3:0] _3620;
    wire [7:0] _1907;
    wire [6:0] _1903;
    wire _1904;
    wire _1902;
    wire _1905;
    wire _1906;
    wire [7:0] _1908;
    wire [7:0] _38;
    reg [7:0] cfg_t2_set_cfg;
    wire [2:0] _3617;
    wire [2:0] _3618;
    wire [3:0] _3619;
    wire _3621;
    wire _3635;
    wire [7:0] _3741;
    wire _3468;
    wire _3467;
    wire _3466;
    wire _3465;
    wire _3464;
    wire _3463;
    wire _3462;
    wire _3461;
    reg _3469;
    wire _3460;
    wire [3:0] _3458;
    wire [2:0] _3455;
    wire [3:0] _3456;
    wire _3459;
    wire _3470;
    wire _3451;
    wire _3450;
    wire _3449;
    wire _3448;
    wire _3447;
    wire _3446;
    wire _3445;
    wire _3444;
    reg _3452;
    wire _3443;
    wire [3:0] _3441;
    wire [2:0] _3438;
    wire [3:0] _3439;
    wire _3442;
    wire _3453;
    wire _3434;
    wire _3433;
    wire _3432;
    wire _3431;
    wire _3430;
    wire _3429;
    wire _3428;
    wire _3427;
    reg _3435;
    wire _3426;
    wire [3:0] _3424;
    wire [2:0] _3421;
    wire [3:0] _3422;
    wire _3425;
    wire _3436;
    wire _3417;
    wire _3416;
    wire _3415;
    wire _3414;
    wire _3413;
    wire _3412;
    wire _3411;
    wire _3410;
    reg _3418;
    wire _3409;
    wire [3:0] _3407;
    wire [2:0] _3404;
    wire [3:0] _3405;
    wire _3408;
    wire _3419;
    wire _3400;
    wire _3399;
    wire _3398;
    wire _3397;
    wire _3396;
    wire _3395;
    wire _3394;
    wire _3393;
    reg _3401;
    wire _3392;
    wire [3:0] _3390;
    wire [2:0] _3387;
    wire [3:0] _3388;
    wire _3391;
    wire _3402;
    wire _3383;
    wire _3382;
    wire _3381;
    wire _3380;
    wire _3379;
    wire _3378;
    wire _3377;
    wire _3376;
    reg _3384;
    wire _3375;
    wire [3:0] _3373;
    wire [2:0] _3370;
    wire [3:0] _3371;
    wire _3374;
    wire _3385;
    wire _3366;
    wire _3365;
    wire _3364;
    wire _3363;
    wire _3362;
    wire _3361;
    wire _3360;
    wire _3359;
    reg _3367;
    wire _3358;
    wire [3:0] _3356;
    wire [2:0] _3353;
    wire [3:0] _3354;
    wire _3357;
    wire _3368;
    wire _3349;
    wire _3348;
    wire _3347;
    wire _3346;
    wire _3345;
    wire _3344;
    wire _3343;
    wire [1:0] _3336;
    wire [3:0] _3337;
    wire [2:0] _3332;
    wire [3:0] _3333;
    wire _3329;
    wire [3:0] _3334;
    wire _3328;
    wire [3:0] _3338;
    wire [2:0] _3325;
    wire [2:0] _3326;
    wire _3327;
    wire [3:0] _3340;
    wire [7:0] _3341;
    wire _3342;
    reg _3350;
    wire _3317;
    wire _3316;
    wire _3315;
    wire _3314;
    wire _3313;
    wire _3312;
    wire _3311;
    wire _3310;
    reg _3318;
    wire _3309;
    wire [2:0] _3306;
    wire [4:0] _3307;
    wire _3308;
    wire _3319;
    wire _3301;
    wire _3300;
    wire _3299;
    wire _3298;
    wire _3297;
    wire _3296;
    wire _3295;
    wire _3294;
    reg _3302;
    wire _3293;
    wire [2:0] _3290;
    wire [4:0] _3291;
    wire _3292;
    wire _3303;
    wire _3285;
    wire _3284;
    wire _3283;
    wire _3282;
    wire _3281;
    wire _3280;
    wire _3279;
    wire _3278;
    reg _3286;
    wire _3277;
    wire [2:0] _3274;
    wire [4:0] _3275;
    wire _3276;
    wire _3287;
    wire _3269;
    wire _3268;
    wire _3267;
    wire _3266;
    wire _3265;
    wire _3264;
    wire _3263;
    wire _3262;
    reg _3270;
    wire _3261;
    wire [2:0] _3258;
    wire [4:0] _3259;
    wire _3260;
    wire _3271;
    wire _3253;
    wire _3252;
    wire _3251;
    wire _3250;
    wire _3249;
    wire _3248;
    wire _3247;
    wire _3246;
    reg _3254;
    wire _3245;
    wire [2:0] _3242;
    wire [4:0] _3243;
    wire _3244;
    wire _3255;
    wire _3237;
    wire _3236;
    wire _3235;
    wire _3234;
    wire _3233;
    wire _3232;
    wire _3231;
    wire _3230;
    reg _3238;
    wire _3229;
    wire [2:0] _3226;
    wire [4:0] _3227;
    wire _3228;
    wire _3239;
    wire _3221;
    wire _3220;
    wire _3219;
    wire _3218;
    wire _3217;
    wire _3216;
    wire _3215;
    wire _3214;
    reg _3222;
    wire _3213;
    wire [2:0] _3210;
    wire [4:0] _3211;
    wire _3212;
    wire _3223;
    wire _3205;
    wire _3204;
    wire _3203;
    wire _3202;
    wire _3201;
    wire _3200;
    wire _3199;
    wire _3198;
    reg _3206;
    wire _3138;
    wire [2:0] _3135;
    wire [4:0] _3136;
    wire _3137;
    wire _3207;
    wire [7:0] _3320;
    wire _3128;
    wire _3127;
    wire _3126;
    wire _3125;
    wire _3124;
    wire _3123;
    wire _3122;
    wire _3121;
    reg _3129;
    wire _3120;
    wire [2:0] _3117;
    wire [3:0] _3118;
    wire _3119;
    wire _3130;
    wire _3113;
    wire _3112;
    wire _3111;
    wire _3110;
    wire _3109;
    wire _3108;
    wire _3107;
    wire _3106;
    reg _3114;
    wire _3105;
    wire [2:0] _3102;
    wire [3:0] _3103;
    wire _3104;
    wire _3115;
    wire _3098;
    wire _3097;
    wire _3096;
    wire _3095;
    wire _3094;
    wire _3093;
    wire _3092;
    wire _3091;
    reg _3099;
    wire _3090;
    wire [2:0] _3087;
    wire [3:0] _3088;
    wire _3089;
    wire _3100;
    wire _3083;
    wire _3082;
    wire _3081;
    wire _3080;
    wire _3079;
    wire _3078;
    wire _3077;
    wire _3076;
    reg _3084;
    wire _3075;
    wire [2:0] _3072;
    wire [3:0] _3073;
    wire _3074;
    wire _3085;
    wire _3068;
    wire _3067;
    wire _3066;
    wire _3065;
    wire _3064;
    wire _3063;
    wire _3062;
    wire _3061;
    reg _3069;
    wire _3060;
    wire [2:0] _3057;
    wire [3:0] _3058;
    wire _3059;
    wire _3070;
    wire _3053;
    wire _3052;
    wire _3051;
    wire _3050;
    wire _3049;
    wire _3048;
    wire _3047;
    wire _3046;
    reg _3054;
    wire _3045;
    wire [2:0] _3042;
    wire [3:0] _3043;
    wire _3044;
    wire _3055;
    wire _3038;
    wire _3037;
    wire _3036;
    wire _3035;
    wire _3034;
    wire _3033;
    wire _3032;
    wire _3031;
    reg _3039;
    wire _3030;
    wire [2:0] _3027;
    wire [3:0] _3028;
    wire _3029;
    wire _3040;
    wire _3023;
    wire _3022;
    wire _3021;
    wire _3020;
    wire _3019;
    wire _3018;
    wire _3017;
    wire _3016;
    reg _3024;
    wire _2988;
    wire [3:0] _2986;
    wire [7:0] _1916;
    wire _1911;
    wire _1909;
    wire _1912;
    wire _1915;
    wire [7:0] _1917;
    wire [7:0] _39;
    reg [7:0] cfg_t1_out_cfg;
    wire [2:0] _2983;
    wire [2:0] _2984;
    wire [3:0] _2985;
    wire _2987;
    wire _3025;
    wire [7:0] _3131;
    wire _2977;
    wire _2976;
    wire _2975;
    wire _2974;
    wire _2973;
    wire _2972;
    wire _2971;
    wire _2970;
    reg _2978;
    wire _2969;
    wire [2:0] _2966;
    wire [3:0] _2967;
    wire _2968;
    wire _2979;
    wire _2962;
    wire _2961;
    wire _2960;
    wire _2959;
    wire _2958;
    wire _2957;
    wire _2956;
    wire _2955;
    reg _2963;
    wire _2954;
    wire [2:0] _2951;
    wire [3:0] _2952;
    wire _2953;
    wire _2964;
    wire _2947;
    wire _2946;
    wire _2945;
    wire _2944;
    wire _2943;
    wire _2942;
    wire _2941;
    wire _2940;
    reg _2948;
    wire _2939;
    wire [2:0] _2936;
    wire [3:0] _2937;
    wire _2938;
    wire _2949;
    wire _2932;
    wire _2931;
    wire _2930;
    wire _2929;
    wire _2928;
    wire _2927;
    wire _2926;
    wire _2925;
    reg _2933;
    wire _2924;
    wire [2:0] _2921;
    wire [3:0] _2922;
    wire _2923;
    wire _2934;
    wire _2917;
    wire _2916;
    wire _2915;
    wire _2914;
    wire _2913;
    wire _2912;
    wire _2911;
    wire _2910;
    reg _2918;
    wire _2909;
    wire [2:0] _2906;
    wire [3:0] _2907;
    wire _2908;
    wire _2919;
    wire _2902;
    wire _2901;
    wire _2900;
    wire _2899;
    wire _2898;
    wire _2897;
    wire _2896;
    wire _2895;
    reg _2903;
    wire _2894;
    wire [2:0] _2891;
    wire [3:0] _2892;
    wire _2893;
    wire _2904;
    wire _2887;
    wire _2886;
    wire _2885;
    wire _2884;
    wire _2883;
    wire _2882;
    wire _2881;
    wire _2880;
    reg _2888;
    wire _2879;
    wire [2:0] _2876;
    wire [3:0] _2877;
    wire _2878;
    wire _2889;
    wire _2872;
    wire _2871;
    wire _2870;
    wire _2869;
    wire _2868;
    wire _2867;
    wire _2866;
    wire _2865;
    reg _2873;
    wire _2861;
    wire [3:0] _2859;
    wire [7:0] _1923;
    wire _1920;
    wire _1918;
    wire _1921;
    wire _1922;
    wire [7:0] _1924;
    wire [7:0] _40;
    reg [7:0] cfg_t1_set_cfg;
    wire [2:0] _2856;
    wire [2:0] _2857;
    wire [3:0] _2858;
    wire _2860;
    wire _2874;
    wire [7:0] _2980;
    wire _2707;
    wire _2706;
    wire _2705;
    wire _2704;
    wire _2703;
    wire _2702;
    wire _2701;
    wire _2700;
    reg _2708;
    wire _2699;
    wire [3:0] _2697;
    wire [2:0] _2694;
    wire [3:0] _2695;
    wire _2698;
    wire _2709;
    wire _2690;
    wire _2689;
    wire _2688;
    wire _2687;
    wire _2686;
    wire _2685;
    wire _2684;
    wire _2683;
    reg _2691;
    wire _2682;
    wire [3:0] _2680;
    wire [2:0] _2677;
    wire [3:0] _2678;
    wire _2681;
    wire _2692;
    wire _2673;
    wire _2672;
    wire _2671;
    wire _2670;
    wire _2669;
    wire _2668;
    wire _2667;
    wire _2666;
    reg _2674;
    wire _2665;
    wire [3:0] _2663;
    wire [2:0] _2660;
    wire [3:0] _2661;
    wire _2664;
    wire _2675;
    wire _2656;
    wire _2655;
    wire _2654;
    wire _2653;
    wire _2652;
    wire _2651;
    wire _2650;
    wire _2649;
    reg _2657;
    wire _2648;
    wire [3:0] _2646;
    wire [2:0] _2643;
    wire [3:0] _2644;
    wire _2647;
    wire _2658;
    wire _2639;
    wire _2638;
    wire _2637;
    wire _2636;
    wire _2635;
    wire _2634;
    wire _2633;
    wire _2632;
    reg _2640;
    wire _2631;
    wire [3:0] _2629;
    wire [2:0] _2626;
    wire [3:0] _2627;
    wire _2630;
    wire _2641;
    wire _2622;
    wire _2621;
    wire _2620;
    wire _2619;
    wire _2618;
    wire _2617;
    wire _2616;
    wire _2615;
    reg _2623;
    wire _2614;
    wire [3:0] _2612;
    wire [2:0] _2609;
    wire [3:0] _2610;
    wire _2613;
    wire _2624;
    wire _2605;
    wire _2604;
    wire _2603;
    wire _2602;
    wire _2601;
    wire _2600;
    wire _2599;
    wire _2598;
    reg _2606;
    wire _2597;
    wire [3:0] _2595;
    wire [2:0] _2592;
    wire [3:0] _2593;
    wire _2596;
    wire _2607;
    wire _2588;
    wire _2587;
    wire _2586;
    wire _2585;
    wire _2584;
    wire _2583;
    wire _2582;
    wire [1:0] _2575;
    wire [3:0] _2576;
    wire [2:0] _2571;
    wire [3:0] _2572;
    wire [3:0] _2569;
    wire _2568;
    wire [3:0] _2573;
    wire _2567;
    wire [3:0] _2577;
    wire [2:0] _2564;
    wire [2:0] _2565;
    wire _2566;
    wire [3:0] _2579;
    wire [7:0] _2580;
    wire _2581;
    reg _2589;
    wire _2556;
    wire _2555;
    wire _2554;
    wire _2553;
    wire _2552;
    wire _2551;
    wire _2550;
    wire _2549;
    reg _2557;
    wire _2548;
    wire [2:0] _2545;
    wire [4:0] _2546;
    wire _2547;
    wire _2558;
    wire _2540;
    wire _2539;
    wire _2538;
    wire _2537;
    wire _2536;
    wire _2535;
    wire _2534;
    wire _2533;
    reg _2541;
    wire _2532;
    wire [2:0] _2529;
    wire [4:0] _2530;
    wire _2531;
    wire _2542;
    wire _2524;
    wire _2523;
    wire _2522;
    wire _2521;
    wire _2520;
    wire _2519;
    wire _2518;
    wire _2517;
    reg _2525;
    wire _2516;
    wire [2:0] _2513;
    wire [4:0] _2514;
    wire _2515;
    wire _2526;
    wire _2508;
    wire _2507;
    wire _2506;
    wire _2505;
    wire _2504;
    wire _2503;
    wire _2502;
    wire _2501;
    reg _2509;
    wire _2500;
    wire [2:0] _2497;
    wire [4:0] _2498;
    wire _2499;
    wire _2510;
    wire _2492;
    wire _2491;
    wire _2490;
    wire _2489;
    wire _2488;
    wire _2487;
    wire _2486;
    wire _2485;
    reg _2493;
    wire _2484;
    wire [2:0] _2481;
    wire [4:0] _2482;
    wire _2483;
    wire _2494;
    wire _2476;
    wire _2475;
    wire _2474;
    wire _2473;
    wire _2472;
    wire _2471;
    wire _2470;
    wire _2469;
    reg _2477;
    wire _2468;
    wire [2:0] _2465;
    wire [4:0] _2466;
    wire _2467;
    wire _2478;
    wire _2460;
    wire _2459;
    wire _2458;
    wire _2457;
    wire _2456;
    wire _2455;
    wire _2454;
    wire _2453;
    reg _2461;
    wire _2452;
    wire [2:0] _2449;
    wire [4:0] _2450;
    wire _2451;
    wire _2462;
    wire _2444;
    wire _2443;
    wire _2442;
    wire _2441;
    wire _2440;
    wire _2439;
    wire _2438;
    wire [15:0] _1448;
    wire [31:0] _1449;
    wire [23:0] _1444;
    wire [31:0] _1445;
    wire [27:0] _1440;
    wire [31:0] _1441;
    wire [29:0] _1436;
    wire [31:0] _1437;
    wire [30:0] _1432;
    wire [31:0] _1433;
    wire [31:0] _1430;
    wire _1428;
    wire [31:0] _1434;
    wire _1427;
    wire [31:0] _1438;
    wire _1426;
    wire [31:0] _1442;
    wire _1425;
    wire [31:0] _1446;
    wire [4:0] _1422;
    wire [4:0] _1423;
    wire _1424;
    wire [31:0] _1450;
    wire [15:0] _1451;
    wire [15:0] _2118;
    wire [31:0] _2120;
    wire [23:0] _2114;
    wire [31:0] _2116;
    wire [27:0] _2110;
    wire [31:0] _2112;
    wire [29:0] _2106;
    wire [31:0] _2108;
    wire [30:0] _2102;
    wire [31:0] _2104;
    wire [31:0] _2101;
    wire _2099;
    wire [31:0] _2105;
    wire _2098;
    wire [31:0] _2109;
    wire _2097;
    wire [31:0] _2113;
    wire _2096;
    wire [31:0] _2117;
    wire _2095;
    wire [31:0] _2121;
    wire [15:0] _2122;
    wire [15:0] _2091;
    wire [31:0] _2092;
    wire [23:0] _2087;
    wire [31:0] _2088;
    wire [27:0] _2083;
    wire [31:0] _2084;
    wire [29:0] _2079;
    wire [31:0] _2080;
    wire [30:0] _2075;
    wire [31:0] _2076;
    wire [31:0] _2073;
    wire _2071;
    wire [31:0] _2077;
    wire _2070;
    wire [31:0] _2081;
    wire _2069;
    wire [31:0] _2085;
    wire _2068;
    wire [31:0] _2089;
    wire _2067;
    wire [31:0] _2093;
    wire [15:0] _2094;
    wire [15:0] _2123;
    wire [15:0] _2124;
    wire [15:0] _2065;
    wire _2046;
    wire [15:0] _2062;
    wire [15:0] _2063;
    wire _2045;
    wire [15:0] _2064;
    wire _2044;
    wire [15:0] _2066;
    wire _2043;
    wire [15:0] _2125;
    wire _2038;
    wire _2039;
    reg [15:0] t0_tx_mem_3;
    wire _2032;
    wire _2033;
    reg [15:0] t0_tx_mem_2;
    wire _2026;
    wire _2027;
    reg [15:0] t0_tx_mem_1;
    wire [1:0] _1950;
    wire [1:0] _1951;
    wire [1:0] _41;
    reg [1:0] t0_tx_wr;
    wire _2020;
    wire _2021;
    wire [15:0] _2016;
    reg [15:0] t0_tx_mem_0;
    wire [1:0] _1958;
    wire [1:0] _1959;
    wire [1:0] _42;
    reg [1:0] t0_tx_rd;
    reg [15:0] _2041;
    wire _1952;
    wire _1964;
    wire _1961;
    wire _1962;
    wire _1963;
    wire _1965;
    wire _1983;
    wire _1986;
    wire _43;
    wire _1953;
    wire [2:0] _1991;
    wire _1943;
    wire _1944;
    wire _1937;
    wire _1935;
    wire _1938;
    wire _1939;
    wire [6:0] _1930;
    wire _1931;
    wire _1929;
    wire _1932;
    wire _1933;
    wire _1940;
    wire _1927;
    wire _1928;
    wire _1941;
    wire _1945;
    wire [2:0] _1988;
    wire [2:0] _1989;
    wire [2:0] _1992;
    wire [2:0] _44;
    reg [2:0] t0_tx_level;
    wire _1228;
    wire _1981;
    wire [4:0] _1975;
    wire [5:0] _1972;
    wire [5:0] _1971;
    wire [5:0] _1973;
    wire [5:0] _1970;
    wire _1974;
    wire [4:0] _1977;
    wire _1978;
    wire _1979;
    wire _1967;
    wire _1968;
    wire _1969;
    wire _1980;
    wire _1982;
    wire [4:0] _2010;
    wire [4:0] _2007;
    wire _2001;
    wire [4:0] _2003;
    wire [4:0] _2004;
    wire _1999;
    wire [4:0] _2005;
    wire _1998;
    wire [4:0] _2008;
    wire _1996;
    wire [4:0] _2011;
    wire [4:0] _1994;
    wire [4:0] _2012;
    wire [4:0] _2013;
    wire [4:0] _2014;
    wire [4:0] _2015;
    wire [4:0] _45;
    wire [4:0] _46;
    reg [4:0] t0_osr_count;
    wire _1244;
    wire _1245;
    wire _1239;
    wire _1238;
    wire _1240;
    wire _1246;
    wire _1984;
    wire _1985;
    wire [15:0] _2042;
    wire [15:0] _2126;
    wire [15:0] _2127;
    wire [15:0] _2128;
    wire [15:0] _2130;
    wire [15:0] _47;
    wire [15:0] _48;
    reg [15:0] t0_osr;
    wire [15:0] _1421;
    wire _1389;
    wire [15:0] _1452;
    wire _2437;
    reg _2445;
    wire _2436;
    wire [2:0] _2433;
    wire [4:0] _2434;
    wire _2435;
    wire _2446;
    wire [7:0] _2559;
    wire _2426;
    wire _2425;
    wire _2424;
    wire _2423;
    wire _2422;
    wire _2421;
    wire _2420;
    wire _2419;
    reg _2427;
    wire _2418;
    wire [2:0] _2415;
    wire [3:0] _2416;
    wire _2417;
    wire _2428;
    wire _2411;
    wire _2410;
    wire _2409;
    wire _2408;
    wire _2407;
    wire _2406;
    wire _2405;
    wire _2404;
    reg _2412;
    wire _2403;
    wire [2:0] _2400;
    wire [3:0] _2401;
    wire _2402;
    wire _2413;
    wire _2396;
    wire _2395;
    wire _2394;
    wire _2393;
    wire _2392;
    wire _2391;
    wire _2390;
    wire _2389;
    reg _2397;
    wire _2388;
    wire [2:0] _2385;
    wire [3:0] _2386;
    wire _2387;
    wire _2398;
    wire _2381;
    wire _2380;
    wire _2379;
    wire _2378;
    wire _2377;
    wire _2376;
    wire _2375;
    wire _2374;
    reg _2382;
    wire _2373;
    wire [2:0] _2370;
    wire [3:0] _2371;
    wire _2372;
    wire _2383;
    wire _2366;
    wire _2365;
    wire _2364;
    wire _2363;
    wire _2362;
    wire _2361;
    wire _2360;
    wire _2359;
    reg _2367;
    wire _2358;
    wire [2:0] _2355;
    wire [3:0] _2356;
    wire _2357;
    wire _2368;
    wire _2351;
    wire _2350;
    wire _2349;
    wire _2348;
    wire _2347;
    wire _2346;
    wire _2345;
    wire _2344;
    reg _2352;
    wire _2343;
    wire [2:0] _2340;
    wire [3:0] _2341;
    wire _2342;
    wire _2353;
    wire _2336;
    wire _2335;
    wire _2334;
    wire _2333;
    wire _2332;
    wire _2331;
    wire _2330;
    wire _2329;
    reg _2337;
    wire _2328;
    wire [2:0] _2325;
    wire [3:0] _2326;
    wire _2327;
    wire _2338;
    wire _2321;
    wire _2320;
    wire _2319;
    wire _2318;
    wire _2317;
    wire _2316;
    wire _2315;
    wire _2314;
    reg _2322;
    wire _2313;
    wire [3:0] _2311;
    wire [7:0] _2136;
    wire _2133;
    wire _2131;
    wire _2134;
    wire _2135;
    wire [7:0] _2137;
    wire [7:0] _49;
    reg [7:0] cfg_t0_out_cfg;
    wire [2:0] _2308;
    wire [2:0] _2309;
    wire [3:0] _2310;
    wire _2312;
    wire _2323;
    wire [7:0] _2429;
    wire _2302;
    wire _2301;
    wire _2300;
    wire _2299;
    wire _2298;
    wire _2297;
    wire _2296;
    wire _2295;
    reg _2303;
    wire _2294;
    wire [2:0] _2291;
    wire [3:0] _2292;
    wire _2293;
    wire _2304;
    wire _2287;
    wire _2286;
    wire _2285;
    wire _2284;
    wire _2283;
    wire _2282;
    wire _2281;
    wire _2280;
    reg _2288;
    wire _2279;
    wire [2:0] _2276;
    wire [3:0] _2277;
    wire _2278;
    wire _2289;
    wire _2272;
    wire _2271;
    wire _2270;
    wire _2269;
    wire _2268;
    wire _2267;
    wire _2266;
    wire _2265;
    reg _2273;
    wire _2264;
    wire [2:0] _2261;
    wire [3:0] _2262;
    wire _2263;
    wire _2274;
    wire _2257;
    wire _2256;
    wire _2255;
    wire _2254;
    wire _2253;
    wire _2252;
    wire _2251;
    wire _2250;
    reg _2258;
    wire _2249;
    wire [2:0] _2246;
    wire [3:0] _2247;
    wire _2248;
    wire _2259;
    wire _2242;
    wire _2241;
    wire _2240;
    wire _2239;
    wire _2238;
    wire _2237;
    wire _2236;
    wire _2235;
    reg _2243;
    wire _2234;
    wire [2:0] _2231;
    wire [3:0] _2232;
    wire _2233;
    wire _2244;
    wire _2227;
    wire _2226;
    wire _2225;
    wire _2224;
    wire _2223;
    wire _2222;
    wire _2221;
    wire _2220;
    reg _2228;
    wire _2219;
    wire [2:0] _2216;
    wire [3:0] _2217;
    wire _2218;
    wire _2229;
    wire _2212;
    wire _2211;
    wire _2210;
    wire _2209;
    wire _2208;
    wire _2207;
    wire _2206;
    wire _2205;
    reg _2213;
    wire _2204;
    wire [2:0] _2201;
    wire [3:0] _2202;
    wire _2203;
    wire _2214;
    wire _2197;
    wire _2196;
    wire _2195;
    wire _2194;
    wire _2193;
    wire _2192;
    wire _2191;
    wire _2190;
    reg _2198;
    wire _2186;
    wire [3:0] _2184;
    wire [7:0] _2143;
    wire _2140;
    wire _2138;
    wire _2141;
    wire _2142;
    wire [7:0] _2144;
    wire [7:0] _50;
    reg [7:0] cfg_t0_set_cfg;
    wire [2:0] _2181;
    wire [2:0] _2182;
    wire [3:0] _2183;
    wire _2185;
    wire _2199;
    wire [7:0] _2305;
    wire _2178;
    wire _2175;
    wire _2176;
    wire _2179;
    wire [7:0] _2306;
    wire _2171;
    wire _2172;
    wire _2168;
    wire _2169;
    wire _2173;
    wire [7:0] _2430;
    wire [1:0] _2163;
    wire _2165;
    wire _2161;
    wire _2162;
    wire _2166;
    wire [7:0] _2560;
    wire _2561;
    wire [1:0] _2157;
    wire [3:0] _2158;
    wire [5:0] _2150;
    wire [6:0] _2146;
    wire _2147;
    wire _2145;
    wire _2148;
    wire _2149;
    wire [5:0] _2151;
    wire [5:0] _51;
    reg [5:0] cfg_t0_sideset;
    wire [2:0] _2153;
    wire [2:0] _2154;
    wire [3:0] _2155;
    wire _2159;
    wire _2590;
    wire [7:0] _2710;
    wire [7:0] _2711;
    wire [7:0] _2712;
    wire [7:0] _2713;
    wire [7:0] _52;
    wire _2853;
    wire _2849;
    wire _2850;
    wire _2854;
    wire [7:0] _2981;
    wire _2845;
    wire _2846;
    wire _2835;
    wire _2836;
    wire _2847;
    wire [7:0] _3132;
    wire [1:0] _2830;
    wire _2832;
    wire _2828;
    wire _2829;
    wire _2833;
    wire [7:0] _3321;
    wire _3322;
    wire [3:0] _2742;
    wire [2:0] _2737;
    wire [2:0] _2738;
    wire [3:0] _2739;
    wire _2743;
    wire _3351;
    wire [7:0] _3471;
    wire [7:0] _3472;
    wire [7:0] _3473;
    wire [7:0] _3474;
    wire [7:0] _53;
    wire _3614;
    wire _3610;
    wire _3611;
    wire _3615;
    wire [7:0] _3742;
    wire _3606;
    wire _3607;
    wire _3596;
    wire _3597;
    wire _3608;
    wire [7:0] _3893;
    wire [1:0] _3591;
    wire _3593;
    wire _3589;
    wire _3590;
    wire _3594;
    wire [7:0] _4082;
    wire _4083;
    wire [3:0] _3503;
    wire [2:0] _3498;
    wire [2:0] _3499;
    wire [3:0] _3500;
    wire _3504;
    wire _4112;
    wire [7:0] _4232;
    wire [7:0] _4233;
    wire [7:0] _4234;
    wire [7:0] _4235;
    wire [7:0] _54;
    wire _7624;
    wire _7621;
    wire _7622;
    wire _7625;
    wire [7:0] _7749;
    wire _7617;
    wire _7618;
    wire _7614;
    wire _7615;
    wire _7619;
    wire [7:0] _7873;
    wire [1:0] _7609;
    wire _7611;
    wire _7607;
    wire _7608;
    wire _7612;
    wire [7:0] _8003;
    wire _8004;
    wire [3:0] _7604;
    wire [2:0] _7600;
    wire [2:0] _7601;
    wire [3:0] _7602;
    wire _7605;
    wire _8032;
    wire [7:0] _8152;
    wire [3:0] _7576;
    wire [1:0] _7570;
    wire [3:0] _7571;
    wire _7565;
    wire [3:0] _7568;
    wire [5:0] _4241;
    wire [6:0] _4237;
    wire _4238;
    wire _4236;
    wire _4239;
    wire _4240;
    wire [5:0] _4242;
    wire [5:0] _55;
    reg [5:0] cfg_t3_sideset;
    wire [1:0] _7563;
    wire _7564;
    wire [3:0] _7572;
    wire [3:0] _7562;
    wire [3:0] _7573;
    wire _4351;
    wire _4316;
    wire _4315;
    wire _4317;
    wire _4318;
    wire _4307;
    wire _4309;
    wire _4312;
    wire _4304;
    wire _4291;
    wire [5:0] _7546;
    wire [7:0] _4248;
    wire [6:0] _4244;
    wire _4245;
    wire _4243;
    wire _4246;
    wire _4247;
    wire [7:0] _4249;
    wire [7:0] _56;
    reg [7:0] cfg_t3_start;
    wire [1:0] _4369;
    wire [1:0] _4363;
    wire _4362;
    wire [1:0] _4364;
    wire _4359;
    wire [1:0] _4365;
    wire [1:0] _4366;
    wire [1:0] _4367;
    wire [1:0] _4368;
    wire [1:0] _4370;
    wire [1:0] _57;
    wire [1:0] _58;
    reg [1:0] t3_page;
    wire [7:0] _7547;
    wire [7:0] _4376;
    wire [6:0] _4372;
    wire _4373;
    wire _4371;
    wire _4374;
    wire _4375;
    wire [7:0] _4377;
    wire [7:0] _59;
    reg [7:0] cfg_t3_timeout_vector;
    wire _7545;
    wire [7:0] _7548;
    wire [7:0] _7543;
    wire [15:0] _4386;
    wire [15:0] _4387;
    wire [15:0] _4388;
    wire [15:0] _4389;
    wire [15:0] _4391;
    wire [15:0] _60;
    wire [15:0] _61;
    reg [15:0] t3_wait_count;
    wire [6:0] _4393;
    wire _4394;
    wire _4392;
    wire _4395;
    wire _4396;
    wire [15:0] _4397;
    wire [15:0] _62;
    reg [15:0] cfg_t3_timeout;
    wire _4383;
    wire _4380;
    wire _4379;
    wire _4381;
    wire _4382;
    wire _4384;
    wire _4399;
    wire _4401;
    wire _4402;
    wire _4403;
    wire _4405;
    wire _63;
    wire _64;
    reg t3_waiting;
    wire [15:0] _4300;
    wire _4302;
    wire _4293;
    wire _4303;
    wire _4289;
    wire _4287;
    wire _4286;
    wire _4285;
    wire _4284;
    wire _4283;
    wire _4282;
    wire _4281;
    wire _4280;
    wire [2:0] _4279;
    reg _4288;
    wire _4290;
    wire _7538;
    wire _7537;
    wire _7539;
    wire _7540;
    wire _7533;
    wire _7532;
    wire _7530;
    wire _7531;
    wire _7527;
    wire _7528;
    wire _7529;
    wire [15:0] _7512;
    wire _7510;
    wire [15:0] _7513;
    wire _7506;
    wire [15:0] _7507;
    wire _7501;
    wire [15:0] _7502;
    wire [15:0] _7503;
    wire _7497;
    wire [15:0] _7498;
    wire [15:0] _7454;
    wire [15:0] _7453;
    wire [15:0] _7452;
    wire _7449;
    wire [15:0] _7450;
    wire [15:0] _7480;
    wire _7478;
    wire [15:0] _7481;
    wire [1:0] _7471;
    wire _7473;
    wire [15:0] _7474;
    wire _7291;
    wire [1:0] _7292;
    wire [3:0] _7293;
    wire [7:0] _7294;
    wire [15:0] _7295;
    wire [31:0] _7296;
    wire [6:0] _4407;
    wire _4408;
    wire _4406;
    wire _4409;
    wire _4410;
    wire [15:0] _4411;
    wire [15:0] _65;
    reg [15:0] cfg_t3_crc_init_lo;
    wire [6:0] _4413;
    wire _4414;
    wire _4412;
    wire _4415;
    wire _4416;
    wire [15:0] _4417;
    wire [15:0] _66;
    reg [15:0] cfg_t3_crc_init_hi;
    wire [31:0] _4696;
    wire [15:0] _4693;
    wire [31:0] _4694;
    wire [31:0] _4695;
    wire [31:0] _4697;
    wire [31:0] _4698;
    wire _4691;
    wire [31:0] _4699;
    wire _4679;
    wire _4678;
    wire _4677;
    wire _4676;
    wire _4675;
    wire _4674;
    wire _4673;
    wire _4672;
    wire _4671;
    wire _4670;
    wire _4669;
    wire _4668;
    wire _4667;
    wire _4666;
    wire _4665;
    wire _4664;
    wire [4:0] _4662;
    wire [3:0] _4663;
    reg _4680;
    wire [15:0] _4658;
    wire [15:0] _4531;
    wire [31:0] _4532;
    wire [23:0] _4527;
    wire [31:0] _4528;
    wire [27:0] _4523;
    wire [31:0] _4524;
    wire [29:0] _4519;
    wire [31:0] _4520;
    wire [30:0] _4515;
    wire [31:0] _4516;
    wire [31:0] _4513;
    wire _4511;
    wire [31:0] _4517;
    wire _4510;
    wire [31:0] _4521;
    wire _4509;
    wire [31:0] _4525;
    wire _4508;
    wire [31:0] _4529;
    wire [4:0] _4506;
    wire _4507;
    wire [31:0] _4533;
    wire [15:0] _4534;
    wire [15:0] _4504;
    wire [15:0] _4535;
    wire [15:0] _4659;
    wire _4660;
    wire _4474;
    wire _4681;
    wire _4471;
    wire _4682;
    wire [1:0] _4683;
    wire [3:0] _4684;
    wire [7:0] _4685;
    wire [15:0] _4686;
    wire [31:0] _4687;
    wire [6:0] _4419;
    wire _4420;
    wire _4418;
    wire _4421;
    wire _4422;
    wire [15:0] _4423;
    wire [15:0] _67;
    reg [15:0] cfg_t3_crc_poly_lo;
    wire [6:0] _4425;
    wire _4426;
    wire _4424;
    wire _4427;
    wire _4428;
    wire [15:0] _4429;
    wire [15:0] _68;
    reg [15:0] cfg_t3_crc_poly_hi;
    wire [31:0] _4470;
    wire [31:0] _4688;
    wire [30:0] _4468;
    wire [31:0] _4469;
    wire [31:0] _4689;
    wire _4461;
    wire _4459;
    wire _4457;
    wire _4462;
    wire _4445;
    wire _4446;
    wire _4443;
    wire _4448;
    wire _4449;
    wire _4434;
    wire _4450;
    wire _4451;
    wire _4452;
    wire _4453;
    wire _4455;
    wire _69;
    wire _70;
    reg t3_crc_run;
    wire _4456;
    wire _4463;
    wire [31:0] _4690;
    wire [31:0] _4700;
    wire [31:0] _4701;
    wire [31:0] _4702;
    wire [31:0] _4703;
    wire [31:0] _71;
    wire [31:0] _72;
    reg [31:0] t3_crc;
    wire [31:0] _7297;
    wire [15:0] _7298;
    wire [15:0] _7356;
    wire [31:0] _7358;
    wire [23:0] _7352;
    wire [31:0] _7354;
    wire [27:0] _7348;
    wire [31:0] _7350;
    wire [29:0] _7344;
    wire [31:0] _7346;
    wire [30:0] _7340;
    wire [31:0] _7342;
    wire [31:0] _7339;
    wire _7337;
    wire [31:0] _7343;
    wire _7336;
    wire [31:0] _7347;
    wire _7335;
    wire [31:0] _7351;
    wire _7334;
    wire [31:0] _7355;
    wire _7333;
    wire [31:0] _7359;
    wire [15:0] _7360;
    wire [15:0] _7329;
    wire [31:0] _7330;
    wire [23:0] _7325;
    wire [31:0] _7326;
    wire [27:0] _7321;
    wire [31:0] _7322;
    wire [29:0] _7317;
    wire [31:0] _7318;
    wire [30:0] _7313;
    wire [31:0] _7314;
    wire [31:0] _7311;
    wire _7309;
    wire [31:0] _7315;
    wire _7308;
    wire [31:0] _7319;
    wire _7307;
    wire [31:0] _7323;
    wire _7306;
    wire [31:0] _7327;
    wire _7305;
    wire [31:0] _7331;
    wire [15:0] _7332;
    wire _4472;
    wire [15:0] _7361;
    wire [15:0] _7362;
    wire [15:0] _7303;
    wire _7287;
    wire [15:0] _7300;
    wire [15:0] _7301;
    wire _7286;
    wire [15:0] _7302;
    wire _7285;
    wire [15:0] _7304;
    wire _7284;
    wire [15:0] _7363;
    wire _7279;
    wire _7280;
    reg [15:0] t3_tx_mem_3;
    wire _7273;
    wire _7274;
    reg [15:0] t3_tx_mem_2;
    wire _7267;
    wire _7268;
    reg [15:0] t3_tx_mem_1;
    wire [1:0] _4728;
    wire [1:0] _4729;
    wire [1:0] _73;
    reg [1:0] t3_tx_wr;
    wire _7261;
    wire _7262;
    wire _815;
    wire _816;
    reg [15:0] t3_rx_mem_3;
    wire _809;
    wire _810;
    reg [15:0] t3_rx_mem_2;
    wire _803;
    wire _804;
    reg [15:0] t3_rx_mem_1;
    wire [1:0] _4731;
    wire [1:0] _4732;
    wire [1:0] _74;
    reg [1:0] t3_rx_wr;
    wire _797;
    wire _798;
    wire [15:0] _4912;
    wire [31:0] _4914;
    wire [23:0] _4908;
    wire [31:0] _4910;
    wire [27:0] _4904;
    wire [31:0] _4906;
    wire [29:0] _4900;
    wire [31:0] _4902;
    wire [31:0] _4898;
    wire [31:0] _4897;
    wire _4896;
    wire [31:0] _4899;
    wire _4895;
    wire [31:0] _4903;
    wire _4894;
    wire [31:0] _4907;
    wire _4893;
    wire [31:0] _4911;
    wire _4892;
    wire [31:0] _4915;
    wire [15:0] _4916;
    wire [15:0] _4917;
    wire [15:0] _4918;
    wire [15:0] _4888;
    wire [31:0] _4889;
    wire [23:0] _4884;
    wire [31:0] _4885;
    wire [27:0] _4880;
    wire [31:0] _4881;
    wire [29:0] _4876;
    wire [31:0] _4877;
    wire [30:0] _4872;
    wire [31:0] _4873;
    wire [31:0] _4870;
    wire _4810;
    wire [31:0] _4874;
    wire _4809;
    wire [31:0] _4878;
    wire _4808;
    wire [31:0] _4882;
    wire _4807;
    wire [31:0] _4886;
    wire [4:0] _4805;
    wire _4806;
    wire [31:0] _4890;
    wire [15:0] _4891;
    wire [15:0] _4919;
    wire [15:0] _4788;
    wire [31:0] _4790;
    wire [23:0] _4784;
    wire [31:0] _4786;
    wire [27:0] _4780;
    wire [31:0] _4782;
    wire [29:0] _4776;
    wire [31:0] _4778;
    wire _4772;
    wire [31:0] _4775;
    wire _4771;
    wire [31:0] _4779;
    wire _4770;
    wire [31:0] _4783;
    wire _4769;
    wire [31:0] _4787;
    wire _4768;
    wire [31:0] _4791;
    wire [15:0] _4792;
    wire [15:0] _4793;
    wire [15:0] _4794;
    wire [15:0] _4764;
    wire [31:0] _4765;
    wire [23:0] _4760;
    wire [31:0] _4761;
    wire [27:0] _4756;
    wire [31:0] _4757;
    wire [29:0] _4752;
    wire [31:0] _4753;
    wire [30:0] _4748;
    wire [31:0] _4749;
    wire [31:0] _4746;
    wire _4741;
    wire [31:0] _4750;
    wire _4740;
    wire [31:0] _4754;
    wire _4739;
    wire [31:0] _4758;
    wire _4738;
    wire [31:0] _4762;
    wire [4:0] _4736;
    wire _4737;
    wire [31:0] _4766;
    wire [15:0] _4767;
    wire [15:0] _4795;
    wire _4734;
    wire [15:0] _4920;
    wire [15:0] _75;
    reg [15:0] t3_rx_mem_0;
    wire [1:0] _4965;
    wire _4946;
    wire _4947;
    wire _4942;
    wire _4943;
    wire _4937;
    wire _4935;
    wire _4938;
    wire _4939;
    wire [2:0] _4949;
    wire _791;
    wire _4928;
    wire _790;
    wire _4926;
    wire _4924;
    wire _4922;
    wire _4923;
    wire _4925;
    wire _4927;
    wire _4929;
    wire _76;
    wire _792;
    wire [2:0] _4931;
    wire [2:0] _4932;
    wire [2:0] _4950;
    wire [2:0] _77;
    reg [2:0] t3_rx_level;
    wire _4961;
    wire _4962;
    wire _4958;
    wire [6:0] _4954;
    wire _4955;
    wire _4951;
    wire _4952;
    wire _4953;
    wire _4956;
    wire _4959;
    wire _4963;
    wire _78;
    wire _4940;
    wire _4944;
    wire _4948;
    wire [1:0] _4966;
    wire [1:0] _79;
    reg [1:0] t3_rx_rd;
    reg [15:0] _818;
    wire _594;
    wire _595;
    reg [15:0] t2_rx_mem_3;
    wire _588;
    wire _589;
    reg [15:0] t2_rx_mem_2;
    wire _582;
    wire _583;
    reg [15:0] t2_rx_mem_1;
    wire [1:0] _4968;
    wire [1:0] _4969;
    wire [1:0] _80;
    reg [1:0] t2_rx_wr;
    wire _576;
    wire _577;
    wire [15:0] _5263;
    wire [31:0] _5265;
    wire [23:0] _5259;
    wire [31:0] _5261;
    wire [27:0] _5255;
    wire [31:0] _5257;
    wire [29:0] _5251;
    wire [31:0] _5253;
    wire _5247;
    wire [31:0] _5250;
    wire _5246;
    wire [31:0] _5254;
    wire _5245;
    wire [31:0] _5258;
    wire _5244;
    wire [31:0] _5262;
    wire _5243;
    wire [31:0] _5266;
    wire [15:0] _5267;
    wire [15:0] _5268;
    wire [15:0] _5269;
    wire [15:0] _5239;
    wire [31:0] _5240;
    wire [23:0] _5235;
    wire [31:0] _5236;
    wire [27:0] _5231;
    wire [31:0] _5232;
    wire [29:0] _5227;
    wire [31:0] _5228;
    wire [30:0] _5223;
    wire [31:0] _5224;
    wire [31:0] _5221;
    wire _5045;
    wire [31:0] _5225;
    wire _5044;
    wire [31:0] _5229;
    wire _5043;
    wire [31:0] _5233;
    wire _5042;
    wire [31:0] _5237;
    wire [4:0] _5040;
    wire _5041;
    wire [31:0] _5241;
    wire [15:0] _5242;
    wire [15:0] _5270;
    wire [15:0] _5023;
    wire [31:0] _5025;
    wire [23:0] _5019;
    wire [31:0] _5021;
    wire [27:0] _5015;
    wire [31:0] _5017;
    wire [29:0] _5011;
    wire [31:0] _5013;
    wire _5007;
    wire [31:0] _5010;
    wire _5006;
    wire [31:0] _5014;
    wire _5005;
    wire [31:0] _5018;
    wire _5004;
    wire [31:0] _5022;
    wire _5003;
    wire [31:0] _5026;
    wire [15:0] _5027;
    wire [15:0] _5028;
    wire [15:0] _5029;
    wire [15:0] _4999;
    wire [31:0] _5000;
    wire [23:0] _4995;
    wire [31:0] _4996;
    wire [27:0] _4991;
    wire [31:0] _4992;
    wire [29:0] _4987;
    wire [31:0] _4988;
    wire [30:0] _4983;
    wire [31:0] _4984;
    wire [31:0] _4981;
    wire _4979;
    wire [31:0] _4985;
    wire _4978;
    wire [31:0] _4989;
    wire _4977;
    wire [31:0] _4993;
    wire _4976;
    wire [31:0] _4997;
    wire [4:0] _4974;
    wire _4975;
    wire [31:0] _5001;
    wire [15:0] _5002;
    wire [15:0] _5030;
    wire _4971;
    wire [15:0] _5271;
    wire [15:0] _81;
    reg [15:0] t2_rx_mem_0;
    wire [1:0] _5901;
    wire _5882;
    wire _5883;
    wire _5878;
    wire _5879;
    wire _5873;
    wire _5871;
    wire _5874;
    wire _5875;
    wire [2:0] _5885;
    wire _570;
    wire _5864;
    wire _5862;
    wire _5860;
    wire _5858;
    wire [3:0] _5834;
    wire [1:0] _5828;
    wire [3:0] _5829;
    wire _5823;
    wire [3:0] _5826;
    wire [5:0] _5277;
    wire _5274;
    wire _5272;
    wire _5275;
    wire _5276;
    wire [5:0] _5278;
    wire [5:0] _82;
    reg [5:0] cfg_t2_sideset;
    wire [1:0] _3502;
    wire _5822;
    wire [3:0] _5830;
    wire [3:0] _4091;
    wire [3:0] _5831;
    wire _3584;
    wire _569;
    wire _3549;
    wire _3548;
    wire _3550;
    wire _3551;
    wire _3540;
    wire _3542;
    wire _3545;
    wire _3537;
    wire _3524;
    wire [5:0] _5803;
    wire [7:0] _5284;
    wire _5281;
    wire _5279;
    wire _5282;
    wire _5283;
    wire [7:0] _5285;
    wire [7:0] _83;
    reg [7:0] cfg_t2_start;
    wire [1:0] _5299;
    wire [1:0] _5293;
    wire _5292;
    wire [1:0] _5294;
    wire _5290;
    wire [1:0] _5295;
    wire [1:0] _5296;
    wire [1:0] _5297;
    wire [1:0] _5298;
    wire [1:0] _5300;
    wire [1:0] _84;
    wire [1:0] _85;
    reg [1:0] t2_page;
    wire [7:0] _5804;
    wire [7:0] _5306;
    wire _5303;
    wire _5301;
    wire _5304;
    wire _5305;
    wire [7:0] _5307;
    wire [7:0] _86;
    reg [7:0] cfg_t2_timeout_vector;
    wire _5802;
    wire [7:0] _5805;
    wire [7:0] _5800;
    wire [15:0] _5316;
    wire [15:0] _5317;
    wire [15:0] _5318;
    wire [15:0] _5319;
    wire [15:0] _5321;
    wire [15:0] _87;
    wire [15:0] _88;
    reg [15:0] t2_wait_count;
    wire _5324;
    wire _5322;
    wire _5325;
    wire _5326;
    wire [15:0] _5327;
    wire [15:0] _89;
    reg [15:0] cfg_t2_timeout;
    wire _5313;
    wire _5310;
    wire _5309;
    wire _5311;
    wire _5312;
    wire _5314;
    wire _5329;
    wire _5331;
    wire _5332;
    wire _5333;
    wire _5335;
    wire _90;
    wire _91;
    reg t2_waiting;
    wire [15:0] _3533;
    wire _3535;
    wire _3526;
    wire _3536;
    wire _3522;
    wire _3520;
    wire _3519;
    wire _3518;
    wire _3517;
    wire _3516;
    wire _3515;
    wire _3514;
    wire _3513;
    wire [2:0] _3512;
    reg _3521;
    wire _3523;
    wire _5795;
    wire _5794;
    wire _5796;
    wire _5797;
    wire _5790;
    wire _5789;
    wire _5787;
    wire _5788;
    wire _5784;
    wire _5785;
    wire _5786;
    wire [15:0] _5769;
    wire _5767;
    wire [15:0] _5770;
    wire _5763;
    wire [15:0] _5764;
    wire _5758;
    wire [15:0] _5759;
    wire [15:0] _5760;
    wire _5754;
    wire [15:0] _5755;
    wire [15:0] _5714;
    wire [15:0] _5713;
    wire [15:0] _5712;
    wire _5709;
    wire [15:0] _5710;
    wire [15:0] _5737;
    wire _5735;
    wire [15:0] _5738;
    wire [1:0] _5728;
    wire _5730;
    wire [15:0] _5731;
    wire _3768;
    wire [1:0] _3769;
    wire [3:0] _3770;
    wire [7:0] _3771;
    wire [15:0] _3772;
    wire [31:0] _3773;
    wire _5338;
    wire _5336;
    wire _5339;
    wire _5340;
    wire [15:0] _5341;
    wire [15:0] _92;
    reg [15:0] cfg_t2_crc_init_lo;
    wire _5344;
    wire _5342;
    wire _5345;
    wire _5346;
    wire [15:0] _5347;
    wire [15:0] _93;
    reg [15:0] cfg_t2_crc_init_hi;
    wire [31:0] _5431;
    wire [15:0] _5428;
    wire [31:0] _5429;
    wire [31:0] _5430;
    wire [31:0] _5432;
    wire [31:0] _5433;
    wire _5426;
    wire [31:0] _5434;
    wire _5414;
    wire _5413;
    wire _5412;
    wire _5411;
    wire _5410;
    wire _5409;
    wire _5408;
    wire _5407;
    wire _5406;
    wire _5405;
    wire _5404;
    wire _5403;
    wire _5402;
    wire _5401;
    wire _5400;
    wire _5399;
    wire [4:0] _5397;
    wire [3:0] _5398;
    reg _5415;
    wire [15:0] _5393;
    wire [15:0] _3954;
    wire [31:0] _3955;
    wire [23:0] _3950;
    wire [31:0] _3951;
    wire [27:0] _3946;
    wire [31:0] _3947;
    wire [29:0] _3942;
    wire [31:0] _3943;
    wire [30:0] _3938;
    wire [31:0] _3939;
    wire [31:0] _3936;
    wire _3934;
    wire [31:0] _3940;
    wire _3933;
    wire [31:0] _3944;
    wire _3932;
    wire [31:0] _3948;
    wire _3931;
    wire [31:0] _3952;
    wire [4:0] _3929;
    wire _3930;
    wire [31:0] _3956;
    wire [15:0] _3957;
    wire [15:0] _3927;
    wire [15:0] _3958;
    wire [15:0] _5394;
    wire _5395;
    wire _5392;
    wire _5416;
    wire _5391;
    wire _5417;
    wire [1:0] _5418;
    wire [3:0] _5419;
    wire [7:0] _5420;
    wire [15:0] _5421;
    wire [31:0] _5422;
    wire _5350;
    wire _5348;
    wire _5351;
    wire _5352;
    wire [15:0] _5353;
    wire [15:0] _94;
    reg [15:0] cfg_t2_crc_poly_lo;
    wire _5356;
    wire _5354;
    wire _5357;
    wire _5358;
    wire [15:0] _5359;
    wire [15:0] _95;
    reg [15:0] cfg_t2_crc_poly_hi;
    wire [31:0] _5390;
    wire [31:0] _5423;
    wire [30:0] _5388;
    wire [31:0] _5389;
    wire [31:0] _5424;
    wire _5384;
    wire _5382;
    wire _5380;
    wire _5385;
    wire _5368;
    wire _5369;
    wire _5366;
    wire _5371;
    wire _5372;
    wire _5364;
    wire _5373;
    wire _5374;
    wire _5375;
    wire _5376;
    wire _5378;
    wire _96;
    wire _97;
    reg t2_crc_run;
    wire _5379;
    wire _5386;
    wire [31:0] _5425;
    wire [31:0] _5435;
    wire [31:0] _5436;
    wire [31:0] _5437;
    wire [31:0] _5438;
    wire [31:0] _98;
    wire [31:0] _99;
    reg [31:0] t2_crc;
    wire [31:0] _3774;
    wire [15:0] _3775;
    wire [15:0] _5616;
    wire [31:0] _5618;
    wire [23:0] _5612;
    wire [31:0] _5614;
    wire [27:0] _5608;
    wire [31:0] _5610;
    wire [29:0] _5604;
    wire [31:0] _5606;
    wire [30:0] _5600;
    wire [31:0] _5602;
    wire [31:0] _5599;
    wire _5597;
    wire [31:0] _5603;
    wire _5596;
    wire [31:0] _5607;
    wire _5595;
    wire [31:0] _5611;
    wire _5594;
    wire [31:0] _5615;
    wire _5593;
    wire [31:0] _5619;
    wire [15:0] _5620;
    wire [15:0] _5589;
    wire [31:0] _5590;
    wire [23:0] _5585;
    wire [31:0] _5586;
    wire [27:0] _5581;
    wire [31:0] _5582;
    wire [29:0] _5577;
    wire [31:0] _5578;
    wire [30:0] _5573;
    wire [31:0] _5574;
    wire [31:0] _5571;
    wire _5569;
    wire [31:0] _5575;
    wire _5568;
    wire [31:0] _5579;
    wire _5567;
    wire [31:0] _5583;
    wire _5566;
    wire [31:0] _5587;
    wire _5565;
    wire [31:0] _5591;
    wire [15:0] _5592;
    wire _3900;
    wire [15:0] _5621;
    wire [15:0] _5622;
    wire [15:0] _5563;
    wire _5559;
    wire [15:0] _5560;
    wire [15:0] _5561;
    wire _5558;
    wire [15:0] _5562;
    wire _5557;
    wire [15:0] _5564;
    wire _5556;
    wire [15:0] _5623;
    wire _5551;
    wire _5552;
    reg [15:0] t2_tx_mem_3;
    wire _5545;
    wire _5546;
    reg [15:0] t2_tx_mem_2;
    wire _5539;
    wire _5540;
    reg [15:0] t2_tx_mem_1;
    wire [1:0] _5463;
    wire [1:0] _5464;
    wire [1:0] _100;
    reg [1:0] t2_tx_wr;
    wire _5533;
    wire _5534;
    wire [15:0] _5529;
    reg [15:0] t2_tx_mem_0;
    wire [1:0] _5471;
    wire [1:0] _5472;
    wire [1:0] _101;
    reg [1:0] t2_tx_rd;
    reg [15:0] _5554;
    wire _5465;
    wire _5477;
    wire _5474;
    wire _5475;
    wire _5476;
    wire _5478;
    wire _5496;
    wire _5499;
    wire _102;
    wire _5466;
    wire [2:0] _5504;
    wire _5456;
    wire _5457;
    wire _5450;
    wire _5448;
    wire _5451;
    wire _5452;
    wire _5444;
    wire _5442;
    wire _5445;
    wire _5446;
    wire _5453;
    wire _5440;
    wire _5441;
    wire _5454;
    wire _5458;
    wire [2:0] _5501;
    wire [2:0] _5502;
    wire [2:0] _5505;
    wire [2:0] _103;
    reg [2:0] t2_tx_level;
    wire _3544;
    wire _5494;
    wire [4:0] _5488;
    wire [5:0] _5485;
    wire [5:0] _5484;
    wire [5:0] _5486;
    wire _5487;
    wire [4:0] _5490;
    wire _5491;
    wire _5492;
    wire _5480;
    wire _5481;
    wire _5482;
    wire _5493;
    wire _5495;
    wire [4:0] _5523;
    wire [4:0] _5520;
    wire _5514;
    wire [4:0] _5516;
    wire [4:0] _5517;
    wire _5512;
    wire [4:0] _5518;
    wire _5511;
    wire [4:0] _5521;
    wire _5509;
    wire [4:0] _5524;
    wire [4:0] _5507;
    wire [4:0] _5525;
    wire [4:0] _5526;
    wire [4:0] _5527;
    wire [4:0] _5528;
    wire [4:0] _104;
    wire [4:0] _105;
    reg [4:0] t2_osr_count;
    wire _3560;
    wire _3561;
    wire _3555;
    wire _3554;
    wire _3556;
    wire _3562;
    wire _5497;
    wire _5498;
    wire [15:0] _5555;
    wire [15:0] _5624;
    wire [15:0] _5625;
    wire [15:0] _5626;
    wire [15:0] _5628;
    wire [15:0] _106;
    wire [15:0] _107;
    reg [15:0] t2_osr;
    wire [15:0] _3921;
    wire [31:0] _3923;
    wire [23:0] _3917;
    wire [31:0] _3919;
    wire [27:0] _3913;
    wire [31:0] _3915;
    wire [29:0] _3909;
    wire [31:0] _3911;
    wire _3905;
    wire [31:0] _3908;
    wire _3904;
    wire [31:0] _3912;
    wire _3903;
    wire [31:0] _3916;
    wire _3902;
    wire [31:0] _3920;
    wire _3901;
    wire [31:0] _3924;
    wire [15:0] _3925;
    wire [15:0] _3926;
    wire [15:0] _5218;
    wire [15:0] _5213;
    wire [31:0] _5215;
    wire [23:0] _5209;
    wire [31:0] _5211;
    wire [27:0] _5205;
    wire [31:0] _5207;
    wire [29:0] _5201;
    wire [31:0] _5203;
    wire [30:0] _5197;
    wire [31:0] _5199;
    wire [31:0] _5196;
    wire _5194;
    wire [31:0] _5200;
    wire _5193;
    wire [31:0] _5204;
    wire _5192;
    wire [31:0] _5208;
    wire _5191;
    wire [31:0] _5212;
    wire _5190;
    wire [31:0] _5216;
    wire [15:0] _5217;
    wire [15:0] _5219;
    wire [15:0] _5186;
    wire [31:0] _5187;
    wire [23:0] _5182;
    wire [31:0] _5183;
    wire [27:0] _5178;
    wire [31:0] _5179;
    wire [29:0] _5174;
    wire [31:0] _5175;
    wire [30:0] _5170;
    wire [31:0] _5171;
    wire _5162;
    wire _5159;
    wire _5158;
    wire _5157;
    wire _5156;
    wire _5155;
    wire _5154;
    wire _5153;
    wire _5152;
    reg _5160;
    wire _5163;
    wire _5150;
    wire _5147;
    wire _5146;
    wire _5145;
    wire _5144;
    wire _5143;
    wire _5142;
    wire _5141;
    wire _5140;
    wire [2:0] _5139;
    reg _5148;
    wire _5151;
    wire [4:0] _5135;
    wire _5136;
    wire _5133;
    wire _5132;
    wire _5131;
    wire _5130;
    wire _5129;
    wire _5128;
    wire _5127;
    wire _5126;
    wire [2:0] _5125;
    reg _5134;
    wire _5137;
    wire [4:0] _5121;
    wire _5122;
    wire _5119;
    wire _5118;
    wire _5117;
    wire _5116;
    wire _5115;
    wire _5114;
    wire _5113;
    wire _5112;
    wire [2:0] _5111;
    reg _5120;
    wire _5123;
    wire [4:0] _5107;
    wire _5108;
    wire _5105;
    wire _5104;
    wire _5103;
    wire _5102;
    wire _5101;
    wire _5100;
    wire _5099;
    wire _5098;
    wire [2:0] _5097;
    reg _5106;
    wire _5109;
    wire [4:0] _5093;
    wire _5094;
    wire _5091;
    wire _5090;
    wire _5089;
    wire _5088;
    wire _5087;
    wire _5086;
    wire _5085;
    wire _5084;
    wire [2:0] _5083;
    reg _5092;
    wire _5095;
    wire [4:0] _5079;
    wire _5080;
    wire _5077;
    wire _5076;
    wire _5075;
    wire _5074;
    wire _5073;
    wire _5072;
    wire _5071;
    wire _5070;
    wire [2:0] _5069;
    reg _5078;
    wire _5081;
    wire [4:0] _5065;
    wire _5066;
    wire _5063;
    wire _5062;
    wire _5061;
    wire _5060;
    wire _5059;
    wire _5058;
    wire _5057;
    wire _5056;
    wire [2:0] _5634;
    wire [6:0] _5630;
    wire _5631;
    wire _5629;
    wire _5632;
    wire _5633;
    wire [2:0] _5635;
    wire [2:0] _108;
    reg [2:0] cfg_t2_in_base;
    wire [2:0] _5055;
    reg _5064;
    wire _5067;
    wire [7:0] _5164;
    wire [15:0] _5165;
    wire [1:0] _5052;
    reg [15:0] _5167;
    wire [31:0] _5168;
    wire _5051;
    wire [31:0] _5172;
    wire _5050;
    wire [31:0] _5176;
    wire _5049;
    wire [31:0] _5180;
    wire _5048;
    wire [31:0] _5184;
    wire _5047;
    wire [31:0] _5188;
    wire [15:0] _5189;
    wire _4972;
    wire [15:0] _5220;
    wire [4:0] _498;
    wire [4:0] _5641;
    wire [6:0] _5637;
    wire _5638;
    wire _5636;
    wire _5639;
    wire _5640;
    wire [4:0] _5642;
    wire [4:0] _109;
    reg [4:0] cfg_t2_threshold;
    wire [5:0] _3580;
    wire [5:0] _3578;
    wire [4:0] _5037;
    wire [4:0] _3575;
    wire [3:0] _3572;
    wire _3574;
    wire [4:0] _3577;
    wire [5:0] _5034;
    wire [5:0] _5033;
    wire [5:0] _5035;
    wire _5036;
    wire [4:0] _5039;
    wire [4:0] _5657;
    wire [4:0] _5654;
    wire _5648;
    wire [4:0] _5650;
    wire [4:0] _5651;
    wire _5646;
    wire [4:0] _5652;
    wire _5645;
    wire [4:0] _5655;
    wire _5644;
    wire [4:0] _5658;
    wire [4:0] _5659;
    wire [4:0] _5660;
    wire [4:0] _5661;
    wire [4:0] _5663;
    wire [4:0] _110;
    wire [4:0] _111;
    reg [4:0] t2_isr_count;
    wire [5:0] _3571;
    wire [5:0] _3579;
    wire _3581;
    wire _3582;
    wire [5:0] _5669;
    wire [6:0] _5665;
    wire _5666;
    wire _5664;
    wire _5667;
    wire _5668;
    wire [5:0] _5670;
    wire [5:0] _112;
    reg [5:0] cfg_t2_shift;
    wire _3566;
    wire _3565;
    wire _3567;
    wire _3583;
    wire [15:0] _5682;
    wire _3541;
    wire [15:0] _5679;
    wire _5674;
    wire [15:0] _5675;
    wire [15:0] _5676;
    wire _5673;
    wire [15:0] _5677;
    wire _5672;
    wire [15:0] _5680;
    wire _5671;
    wire [15:0] _5683;
    wire [15:0] _5684;
    wire [15:0] _5685;
    wire [15:0] _5686;
    wire [15:0] _5688;
    wire [15:0] _113;
    wire [15:0] _114;
    reg [15:0] t2_isr;
    wire [15:0] _3757;
    reg [15:0] _3776;
    wire _5724;
    wire [15:0] _5725;
    wire [2:0] _3601;
    wire _3603;
    wire [2:0] _3598;
    wire _3600;
    wire _3604;
    wire [15:0] _5726;
    wire [4:0] _3624;
    wire [15:0] _3625;
    wire [1:0] _3612;
    wire _5720;
    wire [15:0] _5721;
    wire [15:0] _5716;
    wire [15:0] _5717;
    wire _5695;
    wire [15:0] _5718;
    wire _5693;
    wire [15:0] _5722;
    wire _5692;
    wire [15:0] _5727;
    wire _5691;
    wire [15:0] _5732;
    wire _5690;
    wire [15:0] _5739;
    wire [15:0] _5740;
    wire [15:0] _5741;
    wire [15:0] _5742;
    wire [15:0] _5744;
    wire [15:0] _115;
    wire [15:0] _116;
    reg [15:0] t2_y;
    wire [15:0] _5708;
    wire [15:0] _5711;
    wire [2:0] _5706;
    wire [1:0] _5707;
    reg [15:0] _5715;
    wire _5704;
    wire [15:0] _5750;
    wire _5701;
    wire _5702;
    wire [2:0] _5696;
    wire _5698;
    wire _5699;
    wire _5703;
    wire [15:0] _5751;
    wire _5749;
    wire [15:0] _5752;
    wire _5748;
    wire [15:0] _5756;
    wire _5747;
    wire [15:0] _5761;
    wire _5746;
    wire [15:0] _5765;
    wire _5745;
    wire [15:0] _5771;
    wire [15:0] _5772;
    wire [15:0] _5773;
    wire [15:0] _5774;
    wire [15:0] _5776;
    wire [15:0] _117;
    wire [15:0] _118;
    reg [15:0] t2_x;
    wire _5780;
    wire _5781;
    wire _5782;
    wire [2:0] _5733;
    reg _5791;
    wire _5778;
    wire _5792;
    wire _5798;
    wire [7:0] _5806;
    reg [7:0] t2_pc;
    wire [7:0] _5807;
    wire [7:0] _5808;
    wire [7:0] _5809;
    wire [7:0] _5810;
    wire [7:0] _119;
    wire [7:0] _120;
    wire [7:0] _5815;
    wire _5811;
    wire [15:0] _5821;
    wire [15:0] _121;
    wire [2:0] _3509;
    wire _3511;
    wire _3525;
    wire _3538;
    wire _3546;
    wire _3552;
    wire _3563;
    wire _3585;
    wire _3586;
    wire _3587;
    wire [3:0] _5832;
    wire _3495;
    wire _3496;
    wire [3:0] _5835;
    wire _3490;
    wire [3:0] _5836;
    wire _3484;
    wire [3:0] _5838;
    wire [3:0] _122;
    wire [3:0] _123;
    reg [3:0] t2_delay_left;
    wire _3507;
    wire [15:0] _5851;
    wire _1898;
    wire [6:0] _5840;
    wire _5841;
    wire _5839;
    wire _5842;
    wire _5843;
    wire [15:0] _5844;
    wire [15:0] _124;
    reg [15:0] cfg_t2_clkdiv;
    wire _5849;
    wire [15:0] _5853;
    wire [15:0] _5847;
    wire [15:0] _5854;
    wire _5845;
    wire [15:0] _5856;
    wire [15:0] _125;
    reg [15:0] t2_div_count;
    wire _3489;
    wire _3477;
    wire _3476;
    wire _3478;
    reg t2_loaded;
    wire _3482;
    wire _3475;
    wire _3483;
    wire _3505;
    wire _3508;
    wire _5859;
    wire _5861;
    wire _5863;
    wire _5865;
    wire _126;
    wire _571;
    wire [2:0] _5867;
    wire [2:0] _5868;
    wire [2:0] _5886;
    wire [2:0] _127;
    reg [2:0] t2_rx_level;
    wire _5897;
    wire _5898;
    wire _5894;
    wire [6:0] _5890;
    wire _5891;
    wire _5887;
    wire _5888;
    wire _5889;
    wire _5892;
    wire _5895;
    wire _5899;
    wire _128;
    wire _5876;
    wire _5880;
    wire _5884;
    wire [1:0] _5902;
    wire [1:0] _129;
    reg [1:0] t2_rx_rd;
    reg [15:0] _597;
    wire _772;
    wire _773;
    reg [15:0] t1_rx_mem_3;
    wire _766;
    wire _767;
    reg [15:0] t1_rx_mem_2;
    wire _760;
    wire _761;
    reg [15:0] t1_rx_mem_1;
    wire [1:0] _5904;
    wire [1:0] _5905;
    wire [1:0] _130;
    reg [1:0] t1_rx_wr;
    wire _754;
    wire _755;
    wire [15:0] _6199;
    wire [31:0] _6201;
    wire [23:0] _6195;
    wire [31:0] _6197;
    wire [27:0] _6191;
    wire [31:0] _6193;
    wire [29:0] _6187;
    wire [31:0] _6189;
    wire _6183;
    wire [31:0] _6186;
    wire _6182;
    wire [31:0] _6190;
    wire _6181;
    wire [31:0] _6194;
    wire _6180;
    wire [31:0] _6198;
    wire _6179;
    wire [31:0] _6202;
    wire [15:0] _6203;
    wire [15:0] _6204;
    wire [15:0] _6205;
    wire [15:0] _6175;
    wire [31:0] _6176;
    wire [23:0] _6171;
    wire [31:0] _6172;
    wire [27:0] _6167;
    wire [31:0] _6168;
    wire [29:0] _6163;
    wire [31:0] _6164;
    wire [30:0] _6159;
    wire [31:0] _6160;
    wire [31:0] _6157;
    wire _5981;
    wire [31:0] _6161;
    wire _5980;
    wire [31:0] _6165;
    wire _5979;
    wire [31:0] _6169;
    wire _5978;
    wire [31:0] _6173;
    wire [4:0] _5976;
    wire _5977;
    wire [31:0] _6177;
    wire [15:0] _6178;
    wire [15:0] _6206;
    wire [15:0] _5959;
    wire [31:0] _5961;
    wire [23:0] _5955;
    wire [31:0] _5957;
    wire [27:0] _5951;
    wire [31:0] _5953;
    wire [29:0] _5947;
    wire [31:0] _5949;
    wire _5943;
    wire [31:0] _5946;
    wire _5942;
    wire [31:0] _5950;
    wire _5941;
    wire [31:0] _5954;
    wire _5940;
    wire [31:0] _5958;
    wire _5939;
    wire [31:0] _5962;
    wire [15:0] _5963;
    wire [15:0] _5964;
    wire [15:0] _5965;
    wire [15:0] _5935;
    wire [31:0] _5936;
    wire [23:0] _5931;
    wire [31:0] _5932;
    wire [27:0] _5927;
    wire [31:0] _5928;
    wire [29:0] _5923;
    wire [31:0] _5924;
    wire [30:0] _5919;
    wire [31:0] _5920;
    wire [31:0] _5917;
    wire _5915;
    wire [31:0] _5921;
    wire _5914;
    wire [31:0] _5925;
    wire _5913;
    wire [31:0] _5929;
    wire _5912;
    wire [31:0] _5933;
    wire [4:0] _5910;
    wire _5911;
    wire [31:0] _5937;
    wire [15:0] _5938;
    wire [15:0] _5966;
    wire _5907;
    wire [15:0] _6207;
    wire [15:0] _131;
    reg [15:0] t1_rx_mem_0;
    wire [1:0] _6224;
    wire [1:0] _6225;
    wire [1:0] _132;
    reg [1:0] t1_rx_rd;
    reg [15:0] _775;
    wire _551;
    wire _552;
    reg [15:0] t0_rx_mem_3;
    wire _545;
    wire _546;
    reg [15:0] t0_rx_mem_2;
    wire _539;
    wire _540;
    reg [15:0] t0_rx_mem_1;
    wire [1:0] _6227;
    wire [1:0] _6228;
    wire [1:0] _133;
    reg [1:0] t0_rx_wr;
    wire _533;
    wire _534;
    wire [15:0] _6465;
    wire [31:0] _6467;
    wire [23:0] _6461;
    wire [31:0] _6463;
    wire [27:0] _6457;
    wire [31:0] _6459;
    wire [29:0] _6453;
    wire [31:0] _6455;
    wire _6449;
    wire [31:0] _6452;
    wire _6448;
    wire [31:0] _6456;
    wire _6447;
    wire [31:0] _6460;
    wire _6446;
    wire [31:0] _6464;
    wire _6445;
    wire [31:0] _6468;
    wire [15:0] _6469;
    wire [15:0] _6470;
    wire [15:0] _6471;
    wire [15:0] _6441;
    wire [31:0] _6442;
    wire [23:0] _6437;
    wire [31:0] _6438;
    wire [27:0] _6433;
    wire [31:0] _6434;
    wire [29:0] _6429;
    wire [31:0] _6430;
    wire [30:0] _6425;
    wire [31:0] _6426;
    wire [31:0] _6423;
    wire _6421;
    wire [31:0] _6427;
    wire _6420;
    wire [31:0] _6431;
    wire _6419;
    wire [31:0] _6435;
    wire _6418;
    wire [31:0] _6439;
    wire [4:0] _6416;
    wire _6417;
    wire [31:0] _6443;
    wire [15:0] _6444;
    wire [15:0] _6472;
    wire [15:0] _6407;
    wire [31:0] _6409;
    wire [23:0] _6403;
    wire [31:0] _6405;
    wire [27:0] _6399;
    wire [31:0] _6401;
    wire [29:0] _6395;
    wire [31:0] _6397;
    wire _6391;
    wire [31:0] _6394;
    wire _6390;
    wire [31:0] _6398;
    wire _6389;
    wire [31:0] _6402;
    wire _6388;
    wire [31:0] _6406;
    wire _6387;
    wire [31:0] _6410;
    wire [15:0] _6411;
    wire [15:0] _6412;
    wire [15:0] _6413;
    wire [15:0] _6383;
    wire [31:0] _6384;
    wire [23:0] _6379;
    wire [31:0] _6380;
    wire [27:0] _6375;
    wire [31:0] _6376;
    wire [29:0] _6371;
    wire [31:0] _6372;
    wire [30:0] _6367;
    wire [31:0] _6368;
    wire [15:0] _1415;
    wire [31:0] _1417;
    wire [23:0] _1411;
    wire [31:0] _1413;
    wire [27:0] _1407;
    wire [31:0] _1409;
    wire [29:0] _1403;
    wire [31:0] _1405;
    wire _1399;
    wire [31:0] _1402;
    wire _1398;
    wire [31:0] _1406;
    wire _1397;
    wire [31:0] _1410;
    wire _1396;
    wire [31:0] _1414;
    wire _1395;
    wire [31:0] _1418;
    wire [15:0] _1419;
    wire [15:0] _1420;
    wire [15:0] _6303;
    wire [15:0] _6298;
    wire [31:0] _6300;
    wire [23:0] _6294;
    wire [31:0] _6296;
    wire [27:0] _6290;
    wire [31:0] _6292;
    wire [29:0] _6286;
    wire [31:0] _6288;
    wire [30:0] _6282;
    wire [31:0] _6284;
    wire [31:0] _6281;
    wire _6279;
    wire [31:0] _6285;
    wire _6278;
    wire [31:0] _6289;
    wire _6277;
    wire [31:0] _6293;
    wire _6276;
    wire [31:0] _6297;
    wire _6275;
    wire [31:0] _6301;
    wire [15:0] _6302;
    wire [15:0] _6304;
    wire [15:0] _6271;
    wire [31:0] _6272;
    wire [23:0] _6267;
    wire [31:0] _6268;
    wire [27:0] _6263;
    wire [31:0] _6264;
    wire [29:0] _6259;
    wire [31:0] _6260;
    wire [30:0] _6255;
    wire [31:0] _6256;
    wire _1563;
    wire _1560;
    wire _1559;
    wire _1558;
    wire _1557;
    wire _1556;
    wire _1555;
    wire _1554;
    wire _1553;
    reg _1561;
    wire _1564;
    wire _1551;
    wire _1548;
    wire _1547;
    wire _1546;
    wire _1545;
    wire _1544;
    wire _1543;
    wire _1542;
    wire _1541;
    wire [2:0] _1540;
    reg _1549;
    wire _1552;
    wire _1537;
    wire _1534;
    wire _1533;
    wire _1532;
    wire _1531;
    wire _1530;
    wire _1529;
    wire _1528;
    wire _1527;
    wire [2:0] _1526;
    reg _1535;
    wire _1538;
    wire _1523;
    wire _1520;
    wire _1519;
    wire _1518;
    wire _1517;
    wire _1516;
    wire _1515;
    wire _1514;
    wire _1513;
    wire [2:0] _1512;
    reg _1521;
    wire _1524;
    wire _1509;
    wire _1506;
    wire _1505;
    wire _1504;
    wire _1503;
    wire _1502;
    wire _1501;
    wire _1500;
    wire _1499;
    wire [2:0] _1498;
    reg _1507;
    wire _1510;
    wire _1495;
    wire _1492;
    wire _1491;
    wire _1490;
    wire _1489;
    wire _1488;
    wire _1487;
    wire _1486;
    wire _1485;
    wire [2:0] _1484;
    reg _1493;
    wire _1496;
    wire _1481;
    wire _1478;
    wire _1477;
    wire _1476;
    wire _1475;
    wire _1474;
    wire _1473;
    wire _1472;
    wire _1471;
    wire [2:0] _1470;
    reg _1479;
    wire _1482;
    wire _1467;
    wire _1464;
    wire _1463;
    wire _1462;
    wire _1461;
    wire _1460;
    wire _1459;
    wire _1458;
    wire _1457;
    wire [2:0] _6234;
    wire _6231;
    wire _6229;
    wire _6232;
    wire _6233;
    wire [2:0] _6235;
    wire [2:0] _134;
    reg [2:0] cfg_t0_in_base;
    wire [2:0] _1456;
    reg _1465;
    wire _1468;
    wire [7:0] _1565;
    wire [15:0] _1566;
    wire [1:0] _1453;
    reg [15:0] _1574;
    wire [31:0] _6253;
    wire _6252;
    wire [31:0] _6257;
    wire _6251;
    wire [31:0] _6261;
    wire _6250;
    wire [31:0] _6265;
    wire _6249;
    wire [31:0] _6269;
    wire _6248;
    wire [31:0] _6273;
    wire [15:0] _6274;
    wire [15:0] _6305;
    wire [15:0] _6307;
    wire [15:0] _6246;
    wire _6241;
    wire [15:0] _6242;
    wire [15:0] _6243;
    wire _6239;
    wire [15:0] _6244;
    wire _6238;
    wire [15:0] _6247;
    wire _6237;
    wire [15:0] _6308;
    wire [15:0] _6309;
    wire [15:0] _6310;
    wire [15:0] _6311;
    wire [15:0] _6313;
    wire [15:0] _135;
    wire [15:0] _136;
    reg [15:0] t0_isr;
    wire [31:0] _6365;
    wire _6363;
    wire [31:0] _6369;
    wire _6362;
    wire [31:0] _6373;
    wire _6361;
    wire [31:0] _6377;
    wire _6360;
    wire [31:0] _6381;
    wire [4:0] _6337;
    wire [5:0] _6334;
    wire [5:0] _6333;
    wire [5:0] _6335;
    wire _6336;
    wire [4:0] _6339;
    wire [4:0] _6319;
    wire _6316;
    wire _6314;
    wire _6317;
    wire _6318;
    wire [4:0] _6320;
    wire [4:0] _137;
    reg [4:0] cfg_t0_threshold;
    wire [5:0] _1264;
    wire [4:0] _1259;
    wire [3:0] _1256;
    wire _1258;
    wire [4:0] _1261;
    wire [5:0] _1262;
    wire [5:0] _1255;
    wire [5:0] _1263;
    wire _1265;
    wire _1266;
    wire _1250;
    wire _1249;
    wire _1251;
    wire _1267;
    wire [4:0] _6341;
    wire _1225;
    wire [4:0] _6330;
    wire _6324;
    wire [4:0] _6326;
    wire [4:0] _6327;
    wire _6323;
    wire [4:0] _6328;
    wire _6322;
    wire [4:0] _6331;
    wire _6321;
    wire [4:0] _6342;
    wire [4:0] _6343;
    wire [4:0] _6344;
    wire [4:0] _6345;
    wire [4:0] _6347;
    wire [4:0] _138;
    wire [4:0] _139;
    reg [4:0] t0_isr_count;
    wire [4:0] _6358;
    wire _6359;
    wire [31:0] _6385;
    wire [15:0] _6386;
    wire [5:0] _6353;
    wire _6350;
    wire _6348;
    wire _6351;
    wire _6352;
    wire [5:0] _6354;
    wire [5:0] _140;
    reg [5:0] cfg_t0_shift;
    wire _1390;
    wire [15:0] _6414;
    wire _6356;
    wire [15:0] _6473;
    wire [15:0] _141;
    reg [15:0] t0_rx_mem_0;
    wire [1:0] _7125;
    wire _7122;
    wire _7119;
    wire _7120;
    wire _7115;
    wire _7111;
    wire _7109;
    wire _7112;
    wire _7113;
    wire _6484;
    wire _6485;
    wire _6481;
    wire _6478;
    wire _6474;
    wire _6475;
    wire _6476;
    wire _6479;
    wire _6482;
    wire _6486;
    wire _142;
    wire _7114;
    wire _7116;
    wire _6712;
    wire _7092;
    wire _7089;
    wire [3:0] _7065;
    wire [1:0] _7059;
    wire [3:0] _7060;
    wire _7054;
    wire [3:0] _7057;
    wire [5:0] _6492;
    wire _6489;
    wire _6487;
    wire _6490;
    wire _6491;
    wire [5:0] _6493;
    wire [5:0] _143;
    reg [5:0] cfg_t1_sideset;
    wire [1:0] _2741;
    wire _7053;
    wire [3:0] _7061;
    wire [3:0] _3330;
    wire [3:0] _7062;
    wire _2823;
    wire _6220;
    wire _6221;
    wire _6216;
    wire _6217;
    wire _6211;
    wire _6209;
    wire _6212;
    wire _6213;
    wire _6504;
    wire _6505;
    wire _6501;
    wire [6:0] _437;
    wire _6498;
    wire _6494;
    wire _6495;
    wire _993;
    wire _994;
    wire _6496;
    wire _6499;
    wire _6502;
    wire _6506;
    wire _144;
    wire _6214;
    wire _6218;
    wire _6222;
    wire [2:0] _6520;
    wire _748;
    wire _6514;
    wire _6512;
    wire _6510;
    wire _6508;
    wire _6509;
    wire _6511;
    wire _6513;
    wire _6515;
    wire _145;
    wire _749;
    wire [2:0] _6517;
    wire [2:0] _6518;
    wire [2:0] _6521;
    wire [2:0] _146;
    reg [2:0] t1_rx_level;
    wire _747;
    wire _2788;
    wire _2787;
    wire _2789;
    wire _2790;
    wire _2779;
    wire _2781;
    wire _2784;
    wire _2776;
    wire _2763;
    wire [5:0] _5813;
    wire [1:0] _5812;
    wire [7:0] _5814;
    wire [5:0] _7037;
    wire [7:0] _6527;
    wire _6524;
    wire _6522;
    wire _6525;
    wire _6526;
    wire [7:0] _6528;
    wire [7:0] _147;
    reg [7:0] cfg_t1_start;
    wire [1:0] _6542;
    wire [1:0] _6536;
    wire _6535;
    wire [1:0] _6537;
    wire _6533;
    wire [1:0] _6538;
    wire [1:0] _6539;
    wire [1:0] _6540;
    wire [1:0] _6541;
    wire [1:0] _6543;
    wire [1:0] _148;
    wire [1:0] _149;
    reg [1:0] t1_page;
    wire [7:0] _7038;
    wire [7:0] _6549;
    wire _6546;
    wire _6544;
    wire _6547;
    wire _6548;
    wire [7:0] _6550;
    wire [7:0] _150;
    reg [7:0] cfg_t1_timeout_vector;
    wire _7036;
    wire [7:0] _7039;
    wire [7:0] _7034;
    wire [15:0] _6559;
    wire [15:0] _6560;
    wire [15:0] _6561;
    wire [15:0] _6562;
    wire [15:0] _6564;
    wire [15:0] _151;
    wire [15:0] _152;
    reg [15:0] t1_wait_count;
    wire _6567;
    wire _6565;
    wire _6568;
    wire _6569;
    wire [15:0] _6570;
    wire [15:0] _153;
    reg [15:0] cfg_t1_timeout;
    wire _6556;
    wire _6553;
    wire _6552;
    wire _6554;
    wire _6555;
    wire _6557;
    wire _6572;
    wire _6574;
    wire _6575;
    wire _6576;
    wire _6578;
    wire _154;
    wire _155;
    reg t1_waiting;
    wire [15:0] _2772;
    wire _2774;
    wire _2765;
    wire _2775;
    wire _2761;
    wire _2759;
    wire _2758;
    wire _2757;
    wire _2756;
    wire _2755;
    wire _2754;
    wire _2753;
    wire _2752;
    wire [2:0] _2751;
    reg _2760;
    wire _2762;
    wire _7029;
    wire _7028;
    wire _7030;
    wire _7031;
    wire _7024;
    wire _7023;
    wire _7021;
    wire _7022;
    wire _7018;
    wire _7019;
    wire _7020;
    wire [15:0] _7003;
    wire _7001;
    wire [15:0] _7004;
    wire _6997;
    wire [15:0] _6998;
    wire _6992;
    wire [15:0] _6993;
    wire [15:0] _6994;
    wire _6988;
    wire [15:0] _6989;
    wire [15:0] _6948;
    wire [15:0] _6947;
    wire [15:0] _6946;
    wire _6943;
    wire [15:0] _6944;
    wire [15:0] _6971;
    wire _6969;
    wire [15:0] _6972;
    wire [1:0] _6962;
    wire _6964;
    wire [15:0] _6965;
    wire _3007;
    wire [1:0] _3008;
    wire [3:0] _3009;
    wire [7:0] _3010;
    wire [15:0] _3011;
    wire [31:0] _3012;
    wire _6581;
    wire _6579;
    wire _6582;
    wire _6583;
    wire [15:0] _6584;
    wire [15:0] _156;
    reg [15:0] cfg_t1_crc_init_lo;
    wire _6587;
    wire _6585;
    wire _6588;
    wire _6589;
    wire [15:0] _6590;
    wire [15:0] _157;
    reg [15:0] cfg_t1_crc_init_hi;
    wire [31:0] _6674;
    wire [15:0] _6671;
    wire [31:0] _6672;
    wire [31:0] _6673;
    wire [31:0] _6675;
    wire [31:0] _6676;
    wire _6669;
    wire [31:0] _6677;
    wire _6657;
    wire _6656;
    wire _6655;
    wire _6654;
    wire _6653;
    wire _6652;
    wire _6651;
    wire _6650;
    wire _6649;
    wire _6648;
    wire _6647;
    wire _6646;
    wire _6645;
    wire _6644;
    wire _6643;
    wire _6642;
    wire [4:0] _6640;
    wire [3:0] _6641;
    reg _6658;
    wire [15:0] _6636;
    wire [15:0] _3193;
    wire [31:0] _3194;
    wire [23:0] _3189;
    wire [31:0] _3190;
    wire [27:0] _3185;
    wire [31:0] _3186;
    wire [29:0] _3181;
    wire [31:0] _3182;
    wire [30:0] _3177;
    wire [31:0] _3178;
    wire [31:0] _3175;
    wire _3173;
    wire [31:0] _3179;
    wire _3172;
    wire [31:0] _3183;
    wire _3171;
    wire [31:0] _3187;
    wire _3170;
    wire [31:0] _3191;
    wire [4:0] _3168;
    wire _3169;
    wire [31:0] _3195;
    wire [15:0] _3196;
    wire [15:0] _3166;
    wire [15:0] _3197;
    wire [15:0] _6637;
    wire _6638;
    wire _6635;
    wire _6659;
    wire _6634;
    wire _6660;
    wire [1:0] _6661;
    wire [3:0] _6662;
    wire [7:0] _6663;
    wire [15:0] _6664;
    wire [31:0] _6665;
    wire _6593;
    wire _6591;
    wire _6594;
    wire _6595;
    wire [15:0] _6596;
    wire [15:0] _158;
    reg [15:0] cfg_t1_crc_poly_lo;
    wire _6599;
    wire _6597;
    wire _6600;
    wire _6601;
    wire [15:0] _6602;
    wire [15:0] _159;
    reg [15:0] cfg_t1_crc_poly_hi;
    wire [31:0] _6633;
    wire [31:0] _6666;
    wire [30:0] _6631;
    wire [31:0] _6632;
    wire [31:0] _6667;
    wire _6627;
    wire _6625;
    wire _6623;
    wire _6628;
    wire _6611;
    wire _6612;
    wire _6609;
    wire _6614;
    wire _6615;
    wire _6607;
    wire _6616;
    wire _6617;
    wire _6618;
    wire _6619;
    wire _6621;
    wire _160;
    wire _161;
    reg t1_crc_run;
    wire _6622;
    wire _6629;
    wire [31:0] _6668;
    wire [31:0] _6678;
    wire [31:0] _6679;
    wire [31:0] _6680;
    wire [31:0] _6681;
    wire [31:0] _162;
    wire [31:0] _163;
    reg [31:0] t1_crc;
    wire [31:0] _3013;
    wire [15:0] _3014;
    wire [15:0] _6850;
    wire [31:0] _6852;
    wire [23:0] _6846;
    wire [31:0] _6848;
    wire [27:0] _6842;
    wire [31:0] _6844;
    wire [29:0] _6838;
    wire [31:0] _6840;
    wire [30:0] _6834;
    wire [31:0] _6836;
    wire [31:0] _6833;
    wire _6831;
    wire [31:0] _6837;
    wire _6830;
    wire [31:0] _6841;
    wire _6829;
    wire [31:0] _6845;
    wire _6828;
    wire [31:0] _6849;
    wire _6827;
    wire [31:0] _6853;
    wire [15:0] _6854;
    wire [15:0] _6823;
    wire [31:0] _6824;
    wire [23:0] _6819;
    wire [31:0] _6820;
    wire [27:0] _6815;
    wire [31:0] _6816;
    wire [29:0] _6811;
    wire [31:0] _6812;
    wire [30:0] _6807;
    wire [31:0] _6808;
    wire [31:0] _6805;
    wire _6803;
    wire [31:0] _6809;
    wire _6802;
    wire [31:0] _6813;
    wire _6801;
    wire [31:0] _6817;
    wire _6800;
    wire [31:0] _6821;
    wire _6799;
    wire [31:0] _6825;
    wire [15:0] _6826;
    wire _3139;
    wire [15:0] _6855;
    wire [15:0] _6856;
    wire [15:0] _6797;
    wire _6793;
    wire [15:0] _6794;
    wire [15:0] _6795;
    wire _6792;
    wire [15:0] _6796;
    wire _6791;
    wire [15:0] _6798;
    wire _6790;
    wire [15:0] _6857;
    wire _6785;
    wire _6786;
    reg [15:0] t1_tx_mem_3;
    wire _6779;
    wire _6780;
    reg [15:0] t1_tx_mem_2;
    wire _6773;
    wire _6774;
    reg [15:0] t1_tx_mem_1;
    wire [1:0] _6710;
    wire [1:0] _6711;
    wire [1:0] _164;
    reg [1:0] t1_tx_wr;
    wire _6767;
    wire _6768;
    wire [15:0] _165;
    wire [15:0] _6762;
    wire [15:0] _6763;
    reg [15:0] t1_tx_mem_0;
    wire [1:0] _6718;
    wire [1:0] _6719;
    wire [1:0] _166;
    reg [1:0] t1_tx_rd;
    reg [15:0] _6788;
    wire _2783;
    wire _6721;
    wire [4:0] _6748;
    wire [5:0] _6745;
    wire [5:0] _6744;
    wire [5:0] _6746;
    wire _6747;
    wire [4:0] _6750;
    wire _6751;
    wire _6752;
    wire _6740;
    wire _6741;
    wire _6742;
    wire _6753;
    wire _6754;
    wire [4:0] _6756;
    wire [4:0] _6737;
    wire _6731;
    wire [4:0] _6733;
    wire [4:0] _6734;
    wire _6729;
    wire [4:0] _6735;
    wire _6728;
    wire [4:0] _6738;
    wire _6726;
    wire [4:0] _6757;
    wire [4:0] _6724;
    wire [4:0] _6758;
    wire [4:0] _6759;
    wire [4:0] _6760;
    wire [4:0] _6761;
    wire [4:0] _167;
    wire [4:0] _168;
    reg [4:0] t1_osr_count;
    wire _2799;
    wire _2800;
    wire _2794;
    wire _2793;
    wire _2795;
    wire _2801;
    wire _6720;
    wire _6722;
    wire [15:0] _6789;
    wire [15:0] _6858;
    wire [15:0] _6859;
    wire [15:0] _6860;
    wire [15:0] _6862;
    wire [15:0] _169;
    wire [15:0] _170;
    reg [15:0] t1_osr;
    wire [15:0] _3160;
    wire [31:0] _3162;
    wire [23:0] _3156;
    wire [31:0] _3158;
    wire [27:0] _3152;
    wire [31:0] _3154;
    wire [29:0] _3148;
    wire [31:0] _3150;
    wire _3144;
    wire [31:0] _3147;
    wire _3143;
    wire [31:0] _3151;
    wire _3142;
    wire [31:0] _3155;
    wire _3141;
    wire [31:0] _3159;
    wire _3140;
    wire [31:0] _3163;
    wire [15:0] _3164;
    wire [15:0] _3165;
    wire [15:0] _6154;
    wire [15:0] _6149;
    wire [31:0] _6151;
    wire [23:0] _6145;
    wire [31:0] _6147;
    wire [27:0] _6141;
    wire [31:0] _6143;
    wire [29:0] _6137;
    wire [31:0] _6139;
    wire [30:0] _6133;
    wire [31:0] _6135;
    wire [31:0] _6132;
    wire _6130;
    wire [31:0] _6136;
    wire _6129;
    wire [31:0] _6140;
    wire _6128;
    wire [31:0] _6144;
    wire _6127;
    wire [31:0] _6148;
    wire _6126;
    wire [31:0] _6152;
    wire [15:0] _6153;
    wire [15:0] _6155;
    wire [15:0] _6122;
    wire [31:0] _6123;
    wire [23:0] _6118;
    wire [31:0] _6119;
    wire [27:0] _6114;
    wire [31:0] _6115;
    wire [29:0] _6110;
    wire [31:0] _6111;
    wire [30:0] _6106;
    wire [31:0] _6107;
    wire _6098;
    wire _6095;
    wire _6094;
    wire _6093;
    wire _6092;
    wire _6091;
    wire _6090;
    wire _6089;
    wire _6088;
    reg _6096;
    wire _6099;
    wire _6086;
    wire _6083;
    wire _6082;
    wire _6081;
    wire _6080;
    wire _6079;
    wire _6078;
    wire _6077;
    wire _6076;
    wire [2:0] _6075;
    reg _6084;
    wire _6087;
    wire _6072;
    wire _6069;
    wire _6068;
    wire _6067;
    wire _6066;
    wire _6065;
    wire _6064;
    wire _6063;
    wire _6062;
    wire [2:0] _6061;
    reg _6070;
    wire _6073;
    wire _6058;
    wire _6055;
    wire _6054;
    wire _6053;
    wire _6052;
    wire _6051;
    wire _6050;
    wire _6049;
    wire _6048;
    wire [2:0] _6047;
    reg _6056;
    wire _6059;
    wire _6044;
    wire _6041;
    wire _6040;
    wire _6039;
    wire _6038;
    wire _6037;
    wire _6036;
    wire _6035;
    wire _6034;
    wire [2:0] _6033;
    reg _6042;
    wire _6045;
    wire _6030;
    wire _6027;
    wire _6026;
    wire _6025;
    wire _6024;
    wire _6023;
    wire _6022;
    wire _6021;
    wire _6020;
    wire [2:0] _6019;
    reg _6028;
    wire _6031;
    wire _6016;
    wire _6013;
    wire _6012;
    wire _6011;
    wire _6010;
    wire _6009;
    wire _6008;
    wire _6007;
    wire _6006;
    wire [2:0] _6005;
    reg _6014;
    wire _6017;
    wire _6002;
    wire _5999;
    wire _5998;
    wire _5997;
    wire _5996;
    wire _5995;
    wire _5994;
    wire _5993;
    wire _5992;
    wire [2:0] _6868;
    wire [6:0] _6864;
    wire _6865;
    wire _6863;
    wire _6866;
    wire _6867;
    wire [2:0] _6869;
    wire [2:0] _171;
    reg [2:0] cfg_t1_in_base;
    wire [2:0] _5991;
    reg _6000;
    wire _6003;
    wire [7:0] _6100;
    wire [15:0] _6101;
    wire [1:0] _5988;
    reg [15:0] _6103;
    wire [31:0] _6104;
    wire _5987;
    wire [31:0] _6108;
    wire _5986;
    wire [31:0] _6112;
    wire _5985;
    wire [31:0] _6116;
    wire _5984;
    wire [31:0] _6120;
    wire _5983;
    wire [31:0] _6124;
    wire [15:0] _6125;
    wire _5908;
    wire [15:0] _6156;
    wire [4:0] _6875;
    wire [6:0] _6871;
    wire _6872;
    wire _6870;
    wire _6873;
    wire _6874;
    wire [4:0] _6876;
    wire [4:0] _172;
    reg [4:0] cfg_t1_threshold;
    wire [5:0] _2819;
    wire [5:0] _2817;
    wire [4:0] _5973;
    wire [4:0] _2814;
    wire [3:0] _2811;
    wire _2813;
    wire [4:0] _2816;
    wire [5:0] _5970;
    wire [5:0] _5969;
    wire [5:0] _5971;
    wire _5972;
    wire [4:0] _5975;
    wire [4:0] _6891;
    wire [4:0] _6888;
    wire _6882;
    wire [4:0] _6884;
    wire [4:0] _6885;
    wire _6880;
    wire [4:0] _6886;
    wire _6879;
    wire [4:0] _6889;
    wire _6878;
    wire [4:0] _6892;
    wire [4:0] _6893;
    wire [4:0] _6894;
    wire [4:0] _6895;
    wire [4:0] _6897;
    wire [4:0] _173;
    wire [4:0] _174;
    reg [4:0] t1_isr_count;
    wire [5:0] _2810;
    wire [5:0] _2818;
    wire _2820;
    wire _2821;
    wire [5:0] _6903;
    wire [6:0] _6899;
    wire _6900;
    wire _6898;
    wire _6901;
    wire _6902;
    wire [5:0] _6904;
    wire [5:0] _175;
    reg [5:0] cfg_t1_shift;
    wire _2805;
    wire _2804;
    wire _2806;
    wire _2822;
    wire [15:0] _6916;
    wire _2780;
    wire [15:0] _6913;
    wire _6908;
    wire [15:0] _6909;
    wire [15:0] _6910;
    wire _6907;
    wire [15:0] _6911;
    wire _6906;
    wire [15:0] _6914;
    wire _6905;
    wire [15:0] _6917;
    wire [15:0] _6918;
    wire [15:0] _6919;
    wire [15:0] _6920;
    wire [15:0] _6922;
    wire [15:0] _176;
    wire [15:0] _177;
    reg [15:0] t1_isr;
    wire [15:0] _2996;
    reg [15:0] _3015;
    wire _6958;
    wire [15:0] _6959;
    wire [2:0] _2840;
    wire _2842;
    wire [2:0] _2837;
    wire _2839;
    wire _2843;
    wire [15:0] _6960;
    wire [4:0] _2863;
    wire [15:0] _2864;
    wire [1:0] _2851;
    wire _6954;
    wire [15:0] _6955;
    wire [15:0] _6950;
    wire [15:0] _6951;
    wire _6929;
    wire [15:0] _6952;
    wire _6927;
    wire [15:0] _6956;
    wire _6926;
    wire [15:0] _6961;
    wire _6925;
    wire [15:0] _6966;
    wire _6924;
    wire [15:0] _6973;
    wire [15:0] _6974;
    wire [15:0] _6975;
    wire [15:0] _6976;
    wire [15:0] _6978;
    wire [15:0] _178;
    wire [15:0] _179;
    reg [15:0] t1_y;
    wire [15:0] _6942;
    wire [15:0] _6945;
    wire [2:0] _6940;
    wire [1:0] _6941;
    reg [15:0] _6949;
    wire _6938;
    wire [15:0] _6984;
    wire _6935;
    wire _6936;
    wire [2:0] _6930;
    wire _6932;
    wire _6933;
    wire _6937;
    wire [15:0] _6985;
    wire _6983;
    wire [15:0] _6986;
    wire _6982;
    wire [15:0] _6990;
    wire _6981;
    wire [15:0] _6995;
    wire _6980;
    wire [15:0] _6999;
    wire _6979;
    wire [15:0] _7005;
    wire [15:0] _7006;
    wire [15:0] _7007;
    wire [15:0] _7008;
    wire [15:0] _7010;
    wire [15:0] _180;
    wire [15:0] _181;
    reg [15:0] t1_x;
    wire _7014;
    wire _7015;
    wire _7016;
    wire [2:0] _6967;
    reg _7025;
    wire _7012;
    wire _7026;
    wire _7032;
    wire [7:0] _7040;
    reg [7:0] t1_pc;
    wire [7:0] _7041;
    wire [7:0] _7042;
    wire [7:0] _7043;
    wire [7:0] _7044;
    wire [7:0] _182;
    wire [7:0] _183;
    wire [7:0] _7046;
    wire _7045;
    wire [15:0] _7052;
    wire [15:0] _184;
    wire [2:0] _2748;
    wire _2750;
    wire _2764;
    wire _2777;
    wire _2785;
    wire _2791;
    wire _2802;
    wire _2824;
    wire _2825;
    wire _2826;
    wire [3:0] _7063;
    wire _2734;
    wire _2735;
    wire [3:0] _7066;
    wire _2729;
    wire [3:0] _7067;
    wire _2723;
    wire [3:0] _7069;
    wire [3:0] _185;
    wire [3:0] _186;
    reg [3:0] t1_delay_left;
    wire _2746;
    wire [15:0] _7082;
    wire [6:0] _7071;
    wire _7072;
    wire _7070;
    wire _7073;
    wire _7074;
    wire [15:0] _7075;
    wire [15:0] _187;
    reg [15:0] cfg_t1_clkdiv;
    wire _7080;
    wire [15:0] _7084;
    wire [15:0] _7078;
    wire [15:0] _7085;
    wire _7076;
    wire [15:0] _7087;
    wire [15:0] _188;
    reg [15:0] t1_div_count;
    wire _2728;
    wire _2716;
    wire _2715;
    wire _2717;
    reg t1_loaded;
    wire _2721;
    wire _2714;
    wire _2722;
    wire _2744;
    wire _2747;
    wire _7090;
    wire _7091;
    wire _7093;
    wire _7094;
    wire _7095;
    wire _189;
    wire _6713;
    wire [2:0] _7100;
    wire _6704;
    wire _6699;
    wire _6694;
    wire _6692;
    wire _6695;
    wire _6696;
    wire _1914;
    wire [6:0] _6687;
    wire _6688;
    wire _6686;
    wire _6689;
    wire _6690;
    wire _6697;
    wire _6700;
    wire _6683;
    wire _6684;
    wire _6685;
    wire _6701;
    wire _6705;
    wire [2:0] _7097;
    wire [2:0] _7098;
    wire [2:0] _7101;
    wire [2:0] _190;
    reg [2:0] t1_tx_level;
    wire _6703;
    wire _7106;
    wire _7104;
    wire _7105;
    wire _7107;
    wire _191;
    wire _7117;
    wire _7121;
    wire _7123;
    wire [1:0] _7126;
    wire [1:0] _192;
    reg [1:0] t0_rx_rd;
    reg [15:0] _554;
    reg [15:0] _7185;
    wire [15:0] _7183;
    wire [7:0] _7165;
    wire _7163;
    wire [7:0] _7166;
    wire [7:0] _7168;
    wire [7:0] _7169;
    wire [7:0] _193;
    reg [7:0] cap_delta;
    wire _7159;
    wire [7:0] _7150;
    wire [7:0] _7171;
    wire [7:0] _7172;
    wire [7:0] _194;
    reg [7:0] cap_prev;
    wire [7:0] _7149;
    wire [7:0] _7151;
    wire _7153;
    wire _7154;
    wire _7160;
    wire _7143;
    wire _7141;
    wire _7140;
    wire _7139;
    wire _7138;
    wire _7137;
    wire _7136;
    wire _7135;
    wire _7134;
    wire [2:0] _7133;
    reg _7142;
    wire _7144;
    wire [12:0] _7177;
    wire [6:0] _7174;
    wire _7175;
    wire _7173;
    wire _7176;
    wire [12:0] _7178;
    wire [12:0] _195;
    reg [12:0] cfg_cap_ctrl;
    wire _7131;
    wire _7132;
    wire _7145;
    wire _7179;
    wire _7180;
    wire _196;
    reg cap_triggered;
    wire _7161;
    wire _7128;
    wire _7129;
    wire _7130;
    wire _7162;
    wire [15:0] _7184;
    wire [15:0] _7186;
    wire [9:0] _7182;
    wire _7181;
    wire [15:0] _7192;
    wire [15:0] _197;
    wire [15:0] _198;
    wire [15:0] _7257;
    reg [15:0] t3_tx_mem_0;
    wire [1:0] _7199;
    wire [1:0] _7200;
    wire [1:0] _199;
    reg [1:0] t3_tx_rd;
    reg [15:0] _7282;
    wire _7193;
    wire _7205;
    wire _7202;
    wire _7203;
    wire _7204;
    wire _7206;
    wire _7224;
    wire _7227;
    wire _200;
    wire _7194;
    wire [2:0] _7232;
    wire _4721;
    wire _4722;
    wire _4715;
    wire _4713;
    wire _4716;
    wire _4717;
    wire _4709;
    wire _4707;
    wire _4710;
    wire _4711;
    wire _4718;
    wire _4705;
    wire _4706;
    wire _4719;
    wire _4723;
    wire [2:0] _7229;
    wire [2:0] _7230;
    wire [2:0] _7233;
    wire [2:0] _201;
    reg [2:0] t3_tx_level;
    wire _4311;
    wire _7222;
    wire [4:0] _7216;
    wire [5:0] _7213;
    wire [5:0] _7212;
    wire [5:0] _7214;
    wire _7215;
    wire [4:0] _7218;
    wire _7219;
    wire _7220;
    wire _7208;
    wire _7209;
    wire _7210;
    wire _7221;
    wire _7223;
    wire [4:0] _7251;
    wire [4:0] _7248;
    wire _7242;
    wire [4:0] _7244;
    wire [4:0] _7245;
    wire _7240;
    wire [4:0] _7246;
    wire _7239;
    wire [4:0] _7249;
    wire _7237;
    wire [4:0] _7252;
    wire [4:0] _7235;
    wire [4:0] _7253;
    wire [4:0] _7254;
    wire [4:0] _7255;
    wire [4:0] _7256;
    wire [4:0] _202;
    wire [4:0] _203;
    reg [4:0] t3_osr_count;
    wire _4327;
    wire _4328;
    wire _4322;
    wire _4321;
    wire _4323;
    wire _4329;
    wire _7225;
    wire _7226;
    wire [15:0] _7283;
    wire [15:0] _7364;
    wire [15:0] _7365;
    wire [15:0] _7366;
    wire [15:0] _7368;
    wire [15:0] _204;
    wire [15:0] _205;
    reg [15:0] t3_osr;
    wire [15:0] _4498;
    wire [31:0] _4500;
    wire [23:0] _4494;
    wire [31:0] _4496;
    wire [27:0] _4490;
    wire [31:0] _4492;
    wire [29:0] _4486;
    wire [31:0] _4488;
    wire _4482;
    wire [31:0] _4485;
    wire _4481;
    wire [31:0] _4489;
    wire _4480;
    wire [31:0] _4493;
    wire _4479;
    wire [31:0] _4497;
    wire _4478;
    wire [31:0] _4501;
    wire [15:0] _4502;
    wire [15:0] _4503;
    wire [15:0] _4867;
    wire [15:0] _4862;
    wire [31:0] _4864;
    wire [23:0] _4858;
    wire [31:0] _4860;
    wire [27:0] _4854;
    wire [31:0] _4856;
    wire [29:0] _4850;
    wire [31:0] _4852;
    wire [30:0] _4846;
    wire [31:0] _4848;
    wire [31:0] _4845;
    wire _4843;
    wire [31:0] _4849;
    wire _4842;
    wire [31:0] _4853;
    wire _4841;
    wire [31:0] _4857;
    wire _4840;
    wire [31:0] _4861;
    wire _4839;
    wire [31:0] _4865;
    wire [15:0] _4866;
    wire [15:0] _4868;
    wire [15:0] _4835;
    wire [31:0] _4836;
    wire [23:0] _4831;
    wire [31:0] _4832;
    wire [27:0] _4827;
    wire [31:0] _4828;
    wire [29:0] _4823;
    wire [31:0] _4824;
    wire [30:0] _4819;
    wire [31:0] _4820;
    wire _4646;
    wire _4643;
    wire _4642;
    wire _4641;
    wire _4640;
    wire _4639;
    wire _4638;
    wire _4637;
    wire _4636;
    reg _4644;
    wire _4647;
    wire _4634;
    wire _4631;
    wire _4630;
    wire _4629;
    wire _4628;
    wire _4627;
    wire _4626;
    wire _4625;
    wire _4624;
    wire [2:0] _4623;
    reg _4632;
    wire _4635;
    wire _4620;
    wire _4617;
    wire _4616;
    wire _4615;
    wire _4614;
    wire _4613;
    wire _4612;
    wire _4611;
    wire _4610;
    wire [2:0] _4609;
    reg _4618;
    wire _4621;
    wire _4606;
    wire _4603;
    wire _4602;
    wire _4601;
    wire _4600;
    wire _4599;
    wire _4598;
    wire _4597;
    wire _4596;
    wire [2:0] _4595;
    reg _4604;
    wire _4607;
    wire _4592;
    wire _4589;
    wire _4588;
    wire _4587;
    wire _4586;
    wire _4585;
    wire _4584;
    wire _4583;
    wire _4582;
    wire [2:0] _4581;
    reg _4590;
    wire _4593;
    wire _4578;
    wire _4575;
    wire _4574;
    wire _4573;
    wire _4572;
    wire _4571;
    wire _4570;
    wire _4569;
    wire _4568;
    wire [2:0] _4567;
    reg _4576;
    wire _4579;
    wire _4564;
    wire _4561;
    wire _4560;
    wire _4559;
    wire _4558;
    wire _4557;
    wire _4556;
    wire _4555;
    wire _4554;
    wire [2:0] _4553;
    reg _4562;
    wire _4565;
    wire _4550;
    wire _4547;
    wire _4546;
    wire _4545;
    wire _4544;
    wire _4543;
    wire _4542;
    wire _4541;
    wire _4540;
    wire [2:0] _7374;
    wire _7371;
    wire _7369;
    wire _7372;
    wire _7373;
    wire [2:0] _7375;
    wire [2:0] _206;
    reg [2:0] cfg_t3_in_base;
    wire [2:0] _4539;
    reg _4548;
    wire _4551;
    wire [7:0] _4648;
    wire [15:0] _4649;
    wire [1:0] _4536;
    reg [15:0] _4657;
    wire [31:0] _4817;
    wire _4816;
    wire [31:0] _4821;
    wire _4815;
    wire [31:0] _4825;
    wire _4814;
    wire [31:0] _4829;
    wire _4813;
    wire [31:0] _4833;
    wire _4812;
    wire [31:0] _4837;
    wire [15:0] _4838;
    wire _4473;
    wire [15:0] _4869;
    wire [4:0] _7381;
    wire _7378;
    wire _7376;
    wire _7379;
    wire _7380;
    wire [4:0] _7382;
    wire [4:0] _207;
    reg [4:0] cfg_t3_threshold;
    wire [5:0] _4347;
    wire [5:0] _4345;
    wire [4:0] _4802;
    wire [4:0] _4342;
    wire [3:0] _4339;
    wire _4341;
    wire [4:0] _4344;
    wire [5:0] _4799;
    wire [5:0] _4798;
    wire [5:0] _4800;
    wire _4801;
    wire [4:0] _4804;
    wire [4:0] _7397;
    wire [4:0] _7394;
    wire _7388;
    wire [4:0] _7390;
    wire [4:0] _7391;
    wire _7386;
    wire [4:0] _7392;
    wire _7385;
    wire [4:0] _7395;
    wire _7384;
    wire [4:0] _7398;
    wire [4:0] _7399;
    wire [4:0] _7400;
    wire [4:0] _7401;
    wire [4:0] _7403;
    wire [4:0] _208;
    wire [4:0] _209;
    reg [4:0] t3_isr_count;
    wire [5:0] _4338;
    wire [5:0] _4346;
    wire _4348;
    wire _4349;
    wire [5:0] _7409;
    wire _7406;
    wire _7404;
    wire _7407;
    wire _7408;
    wire [5:0] _7410;
    wire [5:0] _210;
    reg [5:0] cfg_t3_shift;
    wire _4333;
    wire _4332;
    wire _4334;
    wire _4350;
    wire [15:0] _7422;
    wire _4308;
    wire [15:0] _7419;
    wire _7414;
    wire [15:0] _7415;
    wire [15:0] _7416;
    wire _7413;
    wire [15:0] _7417;
    wire _7412;
    wire [15:0] _7420;
    wire _7411;
    wire [15:0] _7423;
    wire [15:0] _7424;
    wire [15:0] _7425;
    wire [15:0] _7426;
    wire [15:0] _7428;
    wire [15:0] _211;
    wire [15:0] _212;
    reg [15:0] t3_isr;
    wire [15:0] _7289;
    reg [15:0] _7299;
    wire _7467;
    wire [15:0] _7468;
    wire [2:0] _4438;
    wire _4440;
    wire [2:0] _4435;
    wire _4437;
    wire _4441;
    wire [15:0] _7469;
    wire [4:0] _7462;
    wire [15:0] _7463;
    wire [1:0] _4360;
    wire _7460;
    wire [15:0] _7464;
    wire [15:0] _7456;
    wire [15:0] _7457;
    wire _7435;
    wire [15:0] _7458;
    wire _7433;
    wire [15:0] _7465;
    wire _7432;
    wire [15:0] _7470;
    wire _7431;
    wire [15:0] _7475;
    wire _7430;
    wire [15:0] _7482;
    wire [15:0] _7483;
    wire [15:0] _7484;
    wire [15:0] _7485;
    wire [15:0] _7487;
    wire [15:0] _213;
    wire [15:0] _214;
    reg [15:0] t3_y;
    wire [15:0] _7448;
    wire [15:0] _7451;
    wire [2:0] _7446;
    wire [1:0] _7447;
    reg [15:0] _7455;
    wire _7444;
    wire [15:0] _7493;
    wire _7441;
    wire _7442;
    wire [2:0] _7436;
    wire _7438;
    wire _7439;
    wire _7443;
    wire [15:0] _7494;
    wire _7492;
    wire [15:0] _7495;
    wire _7491;
    wire [15:0] _7499;
    wire _7490;
    wire [15:0] _7504;
    wire _7489;
    wire [15:0] _7508;
    wire _7488;
    wire [15:0] _7514;
    wire [15:0] _7515;
    wire [15:0] _7516;
    wire [15:0] _7517;
    wire [15:0] _7519;
    wire [15:0] _215;
    wire [15:0] _216;
    reg [15:0] t3_x;
    wire _7523;
    wire _7524;
    wire _7525;
    wire [2:0] _7476;
    reg _7534;
    wire _7521;
    wire _7535;
    wire _7541;
    wire [7:0] _7549;
    reg [7:0] t3_pc;
    wire [7:0] _7550;
    wire [7:0] _7551;
    wire [7:0] _7552;
    wire [7:0] _7553;
    wire [7:0] _217;
    wire [7:0] _218;
    wire [7:0] _7555;
    wire _7554;
    wire [15:0] _7561;
    wire [15:0] _219;
    wire [2:0] _4276;
    wire _4278;
    wire _4292;
    wire _4305;
    wire _4313;
    wire _4319;
    wire _4330;
    wire _4352;
    wire _4353;
    wire _4274;
    wire _4272;
    wire _4275;
    wire _4354;
    wire [3:0] _7574;
    wire [3:0] _7577;
    wire [3:0] _7578;
    wire [3:0] _7580;
    wire [3:0] _220;
    wire [3:0] _221;
    reg [3:0] t3_delay_left;
    wire _4270;
    wire _4271;
    wire [7:0] _8153;
    wire [15:0] _7593;
    wire _1882;
    wire _7583;
    wire _7581;
    wire _7584;
    wire _7585;
    wire [15:0] _7586;
    wire [15:0] _222;
    reg [15:0] cfg_t3_clkdiv;
    wire _7591;
    wire [15:0] _7595;
    wire [15:0] _7589;
    wire [15:0] _7596;
    wire _7587;
    wire [15:0] _7598;
    wire [15:0] _223;
    reg [15:0] t3_div_count;
    wire _4264;
    wire _4265;
    wire [7:0] _8154;
    wire _4252;
    wire _4251;
    wire _4253;
    reg t3_loaded;
    wire _4257;
    wire _4250;
    wire _4258;
    wire _4259;
    wire [7:0] _8155;
    wire [7:0] _224;
    wire [7:0] _225;
    reg [7:0] pin_out;
    wire _1078;
    wire [7:0] _1074;
    reg [7:0] pins_sync1;
    reg [7:0] pins_sync2;
    wire [7:0] _1075;
    wire [7:0] _8160;
    wire [6:0] _8157;
    wire _8158;
    wire _8156;
    wire _8159;
    wire [7:0] _8161;
    wire [7:0] _226;
    reg [7:0] cfg_sync_bypass;
    wire [7:0] _228;
    wire [7:0] _1068;
    wire [7:0] _1076;
    wire _1077;
    wire [6:0] _8163;
    wire _8164;
    wire _8162;
    wire _8165;
    wire [15:0] _8166;
    wire [15:0] _229;
    reg [15:0] cfg_pin_modes;
    wire [1:0] _1067;
    reg _1080;
    wire [7:0] _1116;
    wire _1117;
    wire _1065;
    wire _1066;
    wire _1121;
    wire [6:0] _8168;
    wire _8169;
    wire _8167;
    wire _8170;
    wire [15:0] _8171;
    wire [15:0] _230;
    reg [15:0] cfg_smp_pre;
    wire [2:0] _1059;
    wire [2:0] _1058;
    wire [2:0] _1060;
    wire _1062;
    wire [8:0] _935;
    wire [8:0] _8176;
    wire [6:0] _8173;
    wire _8174;
    wire _8172;
    wire _8175;
    wire [8:0] _8177;
    wire [8:0] _231;
    reg [8:0] cfg_smp_ctrl;
    wire _1057;
    wire _1063;
    wire _1125;
    wire [7:0] _1196;
    wire [15:0] _2048;
    reg [15:0] _2061;
    wire _8213;
    wire [15:0] _8214;
    wire [2:0] _1355;
    wire _1357;
    wire [2:0] _1352;
    wire _1354;
    wire _1358;
    wire [15:0] _8215;
    wire [4:0] _2188;
    wire [15:0] _2189;
    wire [1:0] _1277;
    wire _8209;
    wire [15:0] _8210;
    wire [15:0] _8205;
    wire [15:0] _8206;
    wire _8184;
    wire [15:0] _8207;
    wire _8182;
    wire [15:0] _8211;
    wire _8181;
    wire [15:0] _8216;
    wire _8180;
    wire [15:0] _8221;
    wire _8179;
    wire [15:0] _8228;
    wire [15:0] _8229;
    wire [15:0] _8230;
    wire [15:0] _8231;
    wire [15:0] _8233;
    wire [15:0] _232;
    wire [15:0] _233;
    reg [15:0] t0_y;
    wire [15:0] _8197;
    wire [15:0] _8200;
    wire [2:0] _8195;
    wire [1:0] _8196;
    reg [15:0] _8204;
    wire _8193;
    wire [15:0] _8239;
    wire _8190;
    wire _8191;
    wire [2:0] _8185;
    wire _8187;
    wire _8188;
    wire _8192;
    wire [15:0] _8240;
    wire _8238;
    wire [15:0] _8241;
    wire _8237;
    wire [15:0] _8245;
    wire _8236;
    wire [15:0] _8250;
    wire _8235;
    wire [15:0] _8254;
    wire _8234;
    wire [15:0] _8260;
    wire [15:0] _8261;
    wire [15:0] _8262;
    wire [15:0] _8263;
    wire [15:0] _8265;
    wire [15:0] _234;
    wire [15:0] _235;
    reg [15:0] t0_x;
    wire _8269;
    wire _8270;
    wire _8271;
    wire [2:0] _8222;
    reg _8280;
    wire _8267;
    wire _8281;
    wire _8287;
    wire [7:0] _8295;
    reg [7:0] t0_pc;
    wire [7:0] _8296;
    wire [7:0] _8297;
    wire [7:0] _8298;
    wire [7:0] _8299;
    wire [7:0] _236;
    wire [7:0] _237;
    wire [7:0] _8301;
    wire _8300;
    wire [15:0] _8307;
    wire [15:0] _238;
    wire [2:0] _1053;
    wire _1055;
    wire _1209;
    wire _1222;
    wire _1230;
    wire _1236;
    wire _1247;
    wire _1269;
    wire _1270;
    wire _1271;
    wire [3:0] _8318;
    wire _1047;
    wire _1048;
    wire [3:0] _8321;
    wire _1042;
    wire [3:0] _8322;
    wire _1036;
    wire [3:0] _8324;
    wire [3:0] _239;
    wire [3:0] _240;
    reg [3:0] t0_delay_left;
    wire _1051;
    wire [15:0] _8343;
    wire _8329;
    wire [6:0] _8326;
    wire _8327;
    wire _8325;
    wire _8328;
    wire _8330;
    wire _241;
    reg cfg_pair;
    wire _1014;
    wire _8333;
    wire _8331;
    wire _8334;
    wire _8335;
    wire [15:0] _8336;
    wire [15:0] _242;
    reg [15:0] cfg_t0_clkdiv;
    wire _8341;
    wire [15:0] _8345;
    wire [15:0] _8339;
    wire [15:0] _8346;
    wire _8337;
    wire [15:0] _8348;
    wire [15:0] _243;
    reg [15:0] t0_div_count;
    wire _1041;
    wire _1029;
    wire [7:0] _660;
    wire [7:0] _8353;
    wire [6:0] _8350;
    wire _8351;
    wire _8349;
    wire _8352;
    wire [7:0] _8354;
    wire [7:0] _244;
    reg [7:0] cfg_load;
    wire [3:0] _1026;
    wire [6:0] _1021;
    wire _1022;
    wire _1020;
    wire _1023;
    wire [1:0] _1024;
    wire [3:0] _1025;
    wire [3:0] _1027;
    wire _1028;
    wire _1030;
    reg t0_loaded;
    wire _1034;
    wire _1019;
    wire _1035;
    wire _1049;
    wire _1052;
    wire _8357;
    wire _8359;
    wire _8361;
    wire _8363;
    wire _245;
    wire _528;
    wire [2:0] _8365;
    wire [2:0] _8366;
    wire [2:0] _8369;
    wire [2:0] _246;
    reg [2:0] t0_rx_level;
    wire _7103;
    reg _8386;
    wire _8387;
    wire [1:0] _1925;
    wire _8382;
    wire [4:0] _8374;
    wire _8372;
    wire _8370;
    wire _8373;
    wire [4:0] _8375;
    wire [4:0] _247;
    reg [4:0] cfg_ctrl;
    wire _6698;
    wire _8383;
    wire _8384;
    wire _8378;
    wire _8379;
    wire _8377;
    wire _8380;
    wire _8385;
    wire _8388;
    wire _248;
    wire _8389;
    wire _8397;
    wire _249;
    reg buf_wrote;
    wire _8412;
    wire [9:0] _8402;
    wire [6:0] _8399;
    wire _8400;
    wire _8398;
    wire _8401;
    wire [9:0] _8403;
    wire [9:0] _250;
    reg [9:0] cfg_buf_end;
    wire _8406;
    wire _8407;
    wire _8405;
    wire _8408;
    wire _8413;
    wire _8418;
    wire _8421;
    wire _251;
    wire _8426;
    wire _8427;
    wire _8428;
    wire _8430;
    wire [9:0] _8433;
    wire [6:0] _8423;
    wire _8424;
    wire _8422;
    wire _8425;
    wire [9:0] _8435;
    wire [9:0] _252;
    reg [9:0] buf_ptr;
    wire _876;
    wire [15:0] _1016;
    wire [3:0] _8454;
    wire [6:0] _8451;
    wire [6:0] _1009;
    wire _8452;
    wire _430;
    reg host_mosi_s1;
    reg host_mosi_s2;
    wire [22:0] _428;
    wire [22:0] _8436;
    wire [22:0] _8437;
    wire [22:0] _8438;
    wire [22:0] _253;
    reg [22:0] host_shift_in;
    wire [23:0] _435;
    wire [7:0] _436;
    wire _426;
    wire [7:0] _8439;
    wire [7:0] _8440;
    wire [7:0] _8441;
    wire [7:0] _254;
    reg [7:0] host_cmd;
    wire _1007;
    wire [4:0] _1001;
    wire [4:0] _8445;
    wire [4:0] _8442;
    wire _8443;
    wire [4:0] _8446;
    wire [4:0] _8447;
    wire [4:0] _8449;
    wire [4:0] _255;
    reg [4:0] host_bit_count;
    wire _1002;
    wire _393;
    reg host_cs_n_s1;
    reg host_cs_n_s2;
    wire _420;
    reg host_sck_prev;
    wire _418;
    wire vdd;
    wire gnd;
    wire _257;
    wire _259;
    wire [7:0] _261;
    wire _398;
    reg host_sck_s1;
    reg host_sck_s2;
    wire _419;
    wire _421;
    wire _1003;
    wire _8450;
    wire _8453;
    wire [3:0] _8455;
    wire [3:0] _262;
    reg [3:0] cfg_buf_ctrl;
    wire [1:0] _867;
    wire _869;
    wire _877;
    wire [7:0] _8469;
    assign _347 = pin_out[0:0];
    assign _348 = ~ _347;
    assign _345 = 2'b10;
    assign _344 = cfg_pin_modes[1:0];
    assign _346 = _344 == _345;
    assign _349 = _346 & _348;
    assign _342 = 2'b01;
    assign _341 = cfg_pin_modes[1:0];
    assign _343 = _341 == _342;
    assign _350 = _343 | _349;
    assign _337 = pin_out[1:1];
    assign _338 = ~ _337;
    assign _334 = cfg_pin_modes[3:2];
    assign _336 = _334 == _345;
    assign _339 = _336 & _338;
    assign _331 = cfg_pin_modes[3:2];
    assign _333 = _331 == _342;
    assign _340 = _333 | _339;
    assign _327 = pin_out[2:2];
    assign _328 = ~ _327;
    assign _324 = cfg_pin_modes[5:4];
    assign _326 = _324 == _345;
    assign _329 = _326 & _328;
    assign _321 = cfg_pin_modes[5:4];
    assign _323 = _321 == _342;
    assign _330 = _323 | _329;
    assign _317 = pin_out[3:3];
    assign _318 = ~ _317;
    assign _314 = cfg_pin_modes[7:6];
    assign _316 = _314 == _345;
    assign _319 = _316 & _318;
    assign _311 = cfg_pin_modes[7:6];
    assign _313 = _311 == _342;
    assign _320 = _313 | _319;
    assign _307 = pin_out[4:4];
    assign _308 = ~ _307;
    assign _304 = cfg_pin_modes[9:8];
    assign _306 = _304 == _345;
    assign _309 = _306 & _308;
    assign _301 = cfg_pin_modes[9:8];
    assign _303 = _301 == _342;
    assign _310 = _303 | _309;
    assign _297 = pin_out[5:5];
    assign _298 = ~ _297;
    assign _294 = cfg_pin_modes[11:10];
    assign _296 = _294 == _345;
    assign _299 = _296 & _298;
    assign _291 = cfg_pin_modes[11:10];
    assign _293 = _291 == _342;
    assign _300 = _293 | _299;
    assign _287 = pin_out[6:6];
    assign _288 = ~ _287;
    assign _284 = cfg_pin_modes[13:12];
    assign _286 = _284 == _345;
    assign _289 = _286 & _288;
    assign _281 = cfg_pin_modes[13:12];
    assign _283 = _281 == _342;
    assign _290 = _283 | _289;
    assign _277 = pin_out[7:7];
    assign _278 = ~ _277;
    assign _271 = cfg_pin_modes[15:14];
    assign _273 = _271 == _345;
    assign _279 = _273 & _278;
    assign _268 = cfg_pin_modes[15:14];
    assign _270 = _268 == _342;
    assign _280 = _270 | _279;
    assign _351 = { _280,
                    _290,
                    _300,
                    _310,
                    _320,
                    _330,
                    _340,
                    _350 };
    assign _390 = pin_out[0:0];
    assign _387 = cfg_pin_modes[1:0];
    assign _389 = _387 == _342;
    assign _391 = _389 & _390;
    assign _385 = pin_out[1:1];
    assign _382 = cfg_pin_modes[3:2];
    assign _384 = _382 == _342;
    assign _386 = _384 & _385;
    assign _380 = pin_out[2:2];
    assign _377 = cfg_pin_modes[5:4];
    assign _379 = _377 == _342;
    assign _381 = _379 & _380;
    assign _375 = pin_out[3:3];
    assign _372 = cfg_pin_modes[7:6];
    assign _374 = _372 == _342;
    assign _376 = _374 & _375;
    assign _370 = pin_out[4:4];
    assign _367 = cfg_pin_modes[9:8];
    assign _369 = _367 == _342;
    assign _371 = _369 & _370;
    assign _365 = pin_out[5:5];
    assign _362 = cfg_pin_modes[11:10];
    assign _364 = _362 == _342;
    assign _366 = _364 & _365;
    assign _360 = pin_out[6:6];
    assign _357 = cfg_pin_modes[13:12];
    assign _359 = _357 == _342;
    assign _361 = _359 & _360;
    assign _355 = pin_out[7:7];
    assign _352 = cfg_pin_modes[15:14];
    assign _354 = _352 == _342;
    assign _356 = _354 & _355;
    assign _392 = { _356,
                    _361,
                    _366,
                    _371,
                    _376,
                    _381,
                    _386,
                    _391 };
    assign _423 = 16'b0000000000000000;
    assign _988 = 1'b0;
    assign _987 = host_miso_shift[14:0];
    assign _989 = { _987,
                    _988 };
    assign _983 = cfg_pair ? cfg_t3_crc_init_hi : cfg_t1_crc_init_hi;
    assign _976 = cfg_pair ? cfg_t3_crc_init_lo : cfg_t1_crc_init_lo;
    assign _969 = cfg_pair ? cfg_t3_crc_poly_hi : cfg_t1_crc_poly_hi;
    assign _962 = cfg_pair ? cfg_t3_crc_poly_lo : cfg_t1_crc_poly_lo;
    assign _954 = { smp_synced,
                    smp_carrier };
    assign _947 = 14'b00000000000000;
    assign _955 = { _947,
                    _954 };
    assign _942 = 8'b00000000;
    assign _946 = { _942,
                    cfg_smp_sync };
    assign _941 = { gnd,
                    cfg_smp_time };
    assign _933 = 7'b0000000;
    assign _937 = { _933,
                    cfg_smp_ctrl };
    assign _931 = 6'b000000;
    assign _932 = { _931,
                    cfg_buf_end };
    assign _930 = { _931,
                    buf_ptr };
    assign _927 = 12'b000000000000;
    assign _928 = { _927,
                    cfg_buf_ctrl };
    assign _923 = cfg_pair ? cfg_t2_crc_init_hi : cfg_t0_crc_init_hi;
    assign _916 = cfg_pair ? cfg_t2_crc_init_lo : cfg_t0_crc_init_lo;
    assign _909 = cfg_pair ? cfg_t2_crc_poly_hi : cfg_t0_crc_poly_hi;
    assign _902 = cfg_pair ? cfg_t2_crc_poly_lo : cfg_t0_crc_poly_lo;
    assign _894 = 15'b000000000000000;
    assign _895 = { _894,
                    cfg_pair };
    assign _888 = 10'b0000000000;
    assign _892 = { _888,
                    cfg_t3_shift };
    assign _887 = { _888,
                    cfg_t1_shift };
    assign _893 = cfg_pair ? _892 : _887;
    assign _881 = { _877,
                    cap_triggered };
    assign _882 = { _947,
                    _881 };
    assign _862 = cfg_pair ? cfg_t3_clkdiv : cfg_t1_clkdiv;
    assign _854 = { _888,
                    cfg_t3_sideset };
    assign _849 = { _888,
                    cfg_t1_sideset };
    assign _855 = cfg_pair ? _854 : _849;
    assign _844 = cfg_pair ? cfg_t3_timeout : cfg_t1_timeout;
    assign _832 = cfg_ctrl[4:4];
    assign _836 = { t3_pc,
                    _832,
                    t3_rx_level,
                    gnd,
                    t3_tx_level };
    assign _824 = cfg_ctrl[1:1];
    assign _828 = { t1_pc,
                    _824,
                    t1_rx_level,
                    gnd,
                    t1_tx_level };
    assign _837 = cfg_pair ? _836 : _828;
    assign _780 = 3'b000;
    assign _781 = t3_rx_level == _780;
    assign _782 = ~ _781;
    assign _819 = _782 ? _818 : _423;
    assign _738 = t1_rx_level == _780;
    assign _739 = ~ _738;
    assign _776 = _739 ? _775 : _423;
    assign _820 = cfg_pair ? _819 : _776;
    assign _733 = { _780,
                    cfg_cap_ctrl };
    assign _727 = { _942,
                    cfg_t3_timeout_vector };
    assign _722 = { _942,
                    cfg_t1_timeout_vector };
    assign _728 = cfg_pair ? _727 : _722;
    assign _712 = 11'b00000000000;
    assign _716 = { _712,
                    cfg_t3_threshold };
    assign _711 = { _712,
                    cfg_t1_threshold };
    assign _717 = cfg_pair ? _716 : _711;
    assign _701 = 13'b0000000000000;
    assign _705 = { _701,
                    cfg_t3_in_base };
    assign _700 = { _701,
                    cfg_t1_in_base };
    assign _706 = cfg_pair ? _705 : _700;
    assign _694 = { _942,
                    cfg_t3_set_cfg };
    assign _689 = { _942,
                    cfg_t1_set_cfg };
    assign _695 = cfg_pair ? _694 : _689;
    assign _683 = { _942,
                    cfg_t3_out_cfg };
    assign _678 = { _942,
                    cfg_t1_out_cfg };
    assign _684 = cfg_pair ? _683 : _678;
    assign _672 = { _942,
                    cfg_t3_start };
    assign _667 = { _942,
                    cfg_t1_start };
    assign _673 = cfg_pair ? _672 : _667;
    assign _662 = { _942,
                    cfg_load };
    assign _656 = { _888,
                    cfg_t2_shift };
    assign _651 = { _888,
                    cfg_t0_shift };
    assign _657 = cfg_pair ? _656 : _651;
    assign _646 = { _942,
                    cfg_sync_bypass };
    assign _641 = cfg_pair ? cfg_t2_clkdiv : cfg_t0_clkdiv;
    assign _633 = { _888,
                    cfg_t2_sideset };
    assign _628 = { _888,
                    cfg_t0_sideset };
    assign _634 = cfg_pair ? _633 : _628;
    assign _623 = cfg_pair ? cfg_t2_timeout : cfg_t0_timeout;
    assign _611 = cfg_ctrl[3:3];
    assign _615 = { t2_pc,
                    _611,
                    t2_rx_level,
                    gnd,
                    t2_tx_level };
    assign _603 = cfg_ctrl[0:0];
    assign _607 = { t0_pc,
                    _603,
                    t0_rx_level,
                    gnd,
                    t0_tx_level };
    assign _616 = cfg_pair ? _615 : _607;
    assign _560 = t2_rx_level == _780;
    assign _561 = ~ _560;
    assign _598 = _561 ? _597 : _423;
    assign _517 = t0_rx_level == _780;
    assign _518 = ~ _517;
    assign _555 = _518 ? _554 : _423;
    assign _599 = cfg_pair ? _598 : _555;
    assign _511 = { _942,
                    cfg_t2_timeout_vector };
    assign _506 = { _942,
                    cfg_t0_timeout_vector };
    assign _512 = cfg_pair ? _511 : _506;
    assign _500 = { _712,
                    cfg_t2_threshold };
    assign _495 = { _712,
                    cfg_t0_threshold };
    assign _501 = cfg_pair ? _500 : _495;
    assign _489 = { _701,
                    cfg_t2_in_base };
    assign _484 = { _701,
                    cfg_t0_in_base };
    assign _490 = cfg_pair ? _489 : _484;
    assign _478 = { _942,
                    cfg_t2_set_cfg };
    assign _473 = { _942,
                    cfg_t0_set_cfg };
    assign _479 = cfg_pair ? _478 : _473;
    assign _467 = { _942,
                    cfg_t2_out_cfg };
    assign _462 = { _942,
                    cfg_t0_out_cfg };
    assign _468 = cfg_pair ? _467 : _462;
    assign _456 = { _942,
                    cfg_t2_start };
    assign _451 = { _942,
                    cfg_t0_start };
    assign _457 = cfg_pair ? _456 : _451;
    assign _443 = { _712,
                    cfg_ctrl };
    always @* begin
        case (_437)
        0:
            _984 <= _423;
        1:
            _984 <= _423;
        2:
            _984 <= _423;
        3:
            _984 <= _423;
        4:
            _984 <= _423;
        5:
            _984 <= _423;
        6:
            _984 <= _423;
        7:
            _984 <= _423;
        8:
            _984 <= _423;
        9:
            _984 <= _423;
        10:
            _984 <= _423;
        11:
            _984 <= _423;
        12:
            _984 <= _423;
        13:
            _984 <= _423;
        14:
            _984 <= _423;
        15:
            _984 <= _423;
        16:
            _984 <= _423;
        17:
            _984 <= _423;
        18:
            _984 <= _423;
        19:
            _984 <= _423;
        20:
            _984 <= _423;
        21:
            _984 <= _423;
        22:
            _984 <= _423;
        23:
            _984 <= _423;
        24:
            _984 <= _423;
        25:
            _984 <= _423;
        26:
            _984 <= _423;
        27:
            _984 <= _423;
        28:
            _984 <= _423;
        29:
            _984 <= _423;
        30:
            _984 <= _423;
        31:
            _984 <= _423;
        32:
            _984 <= _423;
        33:
            _984 <= _423;
        34:
            _984 <= _423;
        35:
            _984 <= _423;
        36:
            _984 <= _423;
        37:
            _984 <= _423;
        38:
            _984 <= _423;
        39:
            _984 <= _423;
        40:
            _984 <= _423;
        41:
            _984 <= _423;
        42:
            _984 <= _423;
        43:
            _984 <= _423;
        44:
            _984 <= _423;
        45:
            _984 <= _423;
        46:
            _984 <= _423;
        47:
            _984 <= _423;
        48:
            _984 <= _423;
        49:
            _984 <= _423;
        50:
            _984 <= _423;
        51:
            _984 <= _423;
        52:
            _984 <= _423;
        53:
            _984 <= _423;
        54:
            _984 <= _423;
        55:
            _984 <= _423;
        56:
            _984 <= _423;
        57:
            _984 <= _423;
        58:
            _984 <= _423;
        59:
            _984 <= _423;
        60:
            _984 <= _423;
        61:
            _984 <= _423;
        62:
            _984 <= _423;
        63:
            _984 <= _423;
        64:
            _984 <= _443;
        65:
            _984 <= _457;
        66:
            _984 <= _468;
        67:
            _984 <= _479;
        68:
            _984 <= _490;
        69:
            _984 <= _501;
        70:
            _984 <= _512;
        71:
            _984 <= cfg_pin_modes;
        72:
            _984 <= _423;
        73:
            _984 <= _599;
        74:
            _984 <= _616;
        75:
            _984 <= _623;
        76:
            _984 <= _634;
        77:
            _984 <= _641;
        78:
            _984 <= _646;
        79:
            _984 <= _657;
        80:
            _984 <= _662;
        81:
            _984 <= _673;
        82:
            _984 <= _684;
        83:
            _984 <= _695;
        84:
            _984 <= _706;
        85:
            _984 <= _717;
        86:
            _984 <= _728;
        87:
            _984 <= _733;
        88:
            _984 <= _423;
        89:
            _984 <= _820;
        90:
            _984 <= _837;
        91:
            _984 <= _844;
        92:
            _984 <= _855;
        93:
            _984 <= _862;
        94:
            _984 <= _882;
        95:
            _984 <= _893;
        96:
            _984 <= _895;
        97:
            _984 <= _902;
        98:
            _984 <= _909;
        99:
            _984 <= _916;
        100:
            _984 <= _923;
        101:
            _984 <= _423;
        102:
            _984 <= _423;
        103:
            _984 <= cfg_smp_pre;
        104:
            _984 <= _928;
        105:
            _984 <= _930;
        106:
            _984 <= _932;
        107:
            _984 <= _198;
        108:
            _984 <= _937;
        109:
            _984 <= _941;
        110:
            _984 <= _946;
        111:
            _984 <= _955;
        112:
            _984 <= _423;
        113:
            _984 <= _962;
        114:
            _984 <= _969;
        115:
            _984 <= _976;
        116:
            _984 <= _983;
        default:
            _984 <= _423;
        endcase
    end
    assign _985 = _426 ? _984 : host_miso_shift;
    assign _986 = _421 ? _985 : host_miso_shift;
    assign _414 = 5'b01001;
    assign _415 = host_bit_count < _414;
    assign _416 = ~ _415;
    assign _409 = ~ host_cs_n_s2;
    assign _404 = ~ host_sck_s2;
    assign _408 = _404 & host_sck_prev;
    assign _410 = _408 & _409;
    assign _417 = _410 & _416;
    assign _990 = _417 ? _989 : _986;
    assign _991 = host_cs_n_s2 ? host_miso_shift : _990;
    assign _3 = _991;
    always @(posedge _259) begin
        if (_257)
            host_miso_shift <= _423;
        else
            host_miso_shift <= _3;
    end
    assign _8468 = host_miso_shift[15:15];
    assign _8467 = cfg_ctrl[0:0];
    assign _8465 = t0_rx_level == _780;
    assign _8466 = ~ _8465;
    assign _8462 = 3'b100;
    assign _8463 = t0_tx_level == _8462;
    assign _8461 = cfg_ctrl[1:1];
    assign _8459 = t1_rx_level == _780;
    assign _8460 = ~ _8459;
    assign _8457 = t1_tx_level == _8462;
    assign _8434 = _1016[9:0];
    assign _8431 = 10'b0000000001;
    assign _8432 = buf_ptr + _8431;
    assign _998 = 7'b1101011;
    assign _999 = _437 == _998;
    assign _995 = _436[7:7];
    assign _996 = ~ _995;
    assign _997 = _994 & _996;
    assign _1000 = _997 & _999;
    assign _4 = _1000;
    assign _8429 = _4 & _8395;
    always @* begin
        case (_1925)
        0:
            _8419 <= _1943;
        1:
            _8419 <= _6703;
        2:
            _8419 <= _5456;
        default:
            _8419 <= _4721;
        endcase
    end
    assign _8420 = ~ _8419;
    assign _8415 = _1925 == _342;
    assign _8416 = _6698 & _8415;
    assign _8417 = ~ _8416;
    assign _8394 = 2'b00;
    assign _8395 = _867 == _8394;
    assign _8392 = _1009 == _998;
    assign _8390 = _1003 & _1007;
    assign _8393 = _8390 & _8392;
    assign _8396 = _8393 & _8395;
    assign _8368 = { _8394,
                     _7123 };
    assign _527 = ~ _526;
    assign _8362 = _1271 & _1267;
    assign _8360 = ~ _526;
    assign _8358 = ~ _1225;
    assign _8356 = _1053 == _8462;
    assign _1050 = 4'b0000;
    assign _8319 = 4'b0001;
    assign _8320 = t0_delay_left - _8319;
    assign _8314 = _8312[3:2];
    assign _8315 = { _8394,
                     _8314 };
    assign _8311 = 4'b0111;
    assign _8310 = 4'b1111;
    assign _8309 = _2157[0:0];
    assign _8312 = _8309 ? _8311 : _8310;
    assign _8308 = _2157[1:1];
    assign _8316 = _8308 ? _8315 : _8312;
    assign _8317 = _2569 & _8316;
    assign _1268 = _1267 & _526;
    assign _526 = t0_rx_level == _8462;
    assign _1233 = ~ _1225;
    assign _1232 = _1053 == _8462;
    assign _1234 = _1232 & _1233;
    assign _1235 = _1234 & _526;
    assign _1224 = _1053 == _8462;
    assign _1226 = _1224 & _1225;
    assign _1229 = _1226 & _1228;
    assign _1221 = ~ _1220;
    assign _1208 = ~ _1207;
    assign _1054 = 3'b001;
    assign _8302 = 16'b1111111111111111;
    assign _8292 = _238[5:0];
    assign _1017 = _1016[7:0];
    assign _1010 = 7'b1000001;
    assign _1011 = _1009 == _1010;
    assign _1008 = _1003 & _1007;
    assign _1012 = _1008 & _1011;
    assign _1015 = _1012 & _1014;
    assign _1018 = _1015 ? _1017 : cfg_t0_start;
    assign _5 = _1018;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_start <= _942;
        else
            cfg_t0_start <= _5;
    end
    assign _1286 = cfg_t0_start[7:6];
    assign _1280 = _238[1:0];
    assign _1278 = 2'b11;
    assign _1279 = _1277 == _1278;
    assign _1281 = _1279 ? _1280 : t0_page;
    assign _1276 = _1053 == _1361;
    assign _1282 = _1276 ? _1281 : t0_page;
    assign _1283 = _1271 ? _1282 : t0_page;
    assign _1284 = _1048 ? t0_page : _1283;
    assign _1285 = _1042 ? t0_page : _1284;
    assign _1287 = _1036 ? _1286 : _1285;
    assign _6 = _1287;
    assign _7 = _6;
    always @(posedge _259) begin
        if (_257)
            t0_page <= _8394;
        else
            t0_page <= _7;
    end
    assign _8293 = { t0_page,
                     _8292 };
    assign _1293 = _1016[7:0];
    assign _1289 = 7'b1000110;
    assign _1290 = _1009 == _1289;
    assign _1288 = _1003 & _1007;
    assign _1291 = _1288 & _1290;
    assign _1292 = _1291 & _1014;
    assign _1294 = _1292 ? _1293 : cfg_t0_timeout_vector;
    assign _8 = _1294;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_timeout_vector <= _942;
        else
            cfg_t0_timeout_vector <= _8;
    end
    assign _8291 = _1053 == _780;
    assign _8294 = _8291 ? _8293 : cfg_t0_timeout_vector;
    assign _8288 = 8'b00000001;
    assign _8289 = t0_pc + _8288;
    assign _1302 = 16'b0000000000000001;
    assign _1303 = _1217 - _1302;
    assign _1304 = _1301 ? _1303 : t0_wait_count;
    assign _1305 = _1048 ? t0_wait_count : _1304;
    assign _1306 = _1042 ? t0_wait_count : _1305;
    assign _1308 = _1036 ? _423 : _1306;
    assign _9 = _1308;
    assign _10 = _9;
    always @(posedge _259) begin
        if (_257)
            t0_wait_count <= _423;
        else
            t0_wait_count <= _10;
    end
    assign _1310 = 7'b1001011;
    assign _1311 = _1009 == _1310;
    assign _1309 = _1003 & _1007;
    assign _1312 = _1309 & _1311;
    assign _1313 = _1312 & _1014;
    assign _1314 = _1313 ? _1016 : cfg_t0_timeout;
    assign _11 = _1314;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_timeout <= _423;
        else
            cfg_t0_timeout <= _11;
    end
    assign _1315 = 1'b1;
    assign _1300 = ~ _1219;
    assign _1297 = ~ _1207;
    assign _1296 = _1053 == _1054;
    assign _1298 = _1296 & _1297;
    assign _1299 = _1298 & _1210;
    assign _1301 = _1299 & _1300;
    assign _1316 = _1301 ? _1315 : t0_waiting;
    assign _1318 = _1271 ? _988 : _1316;
    assign _1319 = _1048 ? t0_waiting : _1318;
    assign _1320 = _1042 ? t0_waiting : _1319;
    assign _1322 = _1036 ? _988 : _1320;
    assign _12 = _1322;
    assign _13 = _12;
    always @(posedge _259) begin
        if (_257)
            t0_waiting <= _988;
        else
            t0_waiting <= _13;
    end
    assign _1217 = t0_waiting ? t0_wait_count : cfg_t0_timeout;
    assign _1219 = _1217 == _423;
    assign _1210 = _238[4:4];
    assign _1220 = _1210 & _1219;
    assign _1206 = _238[8:8];
    assign _1204 = _1196[7:7];
    assign _1203 = _1196[6:6];
    assign _1202 = _1196[5:5];
    assign _1201 = _1196[4:4];
    assign _1200 = _1196[3:3];
    assign _1199 = _1196[2:2];
    assign _1198 = _1196[1:1];
    assign _1197 = _1196[0:0];
    assign _1056 = _238[7:5];
    always @* begin
        case (_1056)
        0:
            _1205 <= _1197;
        1:
            _1205 <= _1198;
        2:
            _1205 <= _1199;
        3:
            _1205 <= _1200;
        4:
            _1205 <= _1201;
        5:
            _1205 <= _1202;
        6:
            _1205 <= _1203;
        default:
            _1205 <= _1204;
        endcase
    end
    assign _1207 = _1205 == _1206;
    assign _8284 = ~ _1207;
    assign _8283 = _1053 == _1054;
    assign _8285 = _8283 & _8284;
    assign _8286 = _8285 & _1220;
    assign _8279 = t0_isr_count < cfg_t0_threshold;
    assign _8278 = t0_osr_count < cfg_t0_threshold;
    assign _8276 = t0_x == t0_y;
    assign _8277 = ~ _8276;
    assign _8273 = t0_y == _423;
    assign _8274 = ~ _8273;
    assign _8275 = ~ _8274;
    assign _8258 = t0_x - _1302;
    assign _8255 = 3'b010;
    assign _8256 = _8222 == _8255;
    assign _8259 = _8256 ? _8258 : t0_x;
    assign _8252 = _8217 == _342;
    assign _8253 = _8252 ? _1452 : t0_x;
    assign _8247 = _1352 == _780;
    assign _8248 = _8247 ? _2061 : t0_x;
    assign _8249 = _1358 ? _8248 : t0_x;
    assign _8243 = _1277 == _342;
    assign _8244 = _8243 ? _2189 : t0_x;
    assign _8203 = ~ _8199;
    assign _8202 = _8197 | _8199;
    assign _8201 = _8197 & _8199;
    assign _8198 = _238[4:4];
    assign _8199 = _8198 ? t0_y : t0_x;
    assign _8226 = t0_y - _1302;
    assign _8224 = _8222 == _8462;
    assign _8227 = _8224 ? _8226 : t0_y;
    assign _8217 = _238[8:7];
    assign _8219 = _8217 == _345;
    assign _8220 = _8219 ? _1452 : t0_y;
    assign _2053 = cfg_t0_shift[4:4];
    assign _2054 = { _2053,
                     _2053 };
    assign _2055 = { _2054,
                     _2054 };
    assign _2056 = { _2055,
                     _2055 };
    assign _2057 = { _2056,
                     _2056 };
    assign _2058 = { _2057,
                     _2057 };
    assign _1382 = 32'b00000000000000000000000000000000;
    assign _1324 = 7'b1100011;
    assign _1325 = _1009 == _1324;
    assign _1323 = _1003 & _1007;
    assign _1326 = _1323 & _1325;
    assign _1327 = _1326 & _1014;
    assign _1328 = _1327 ? _1016 : cfg_t0_crc_init_lo;
    assign _14 = _1328;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_crc_init_lo <= _423;
        else
            cfg_t0_crc_init_lo <= _14;
    end
    assign _1330 = 7'b1100100;
    assign _1331 = _1009 == _1330;
    assign _1329 = _1003 & _1007;
    assign _1332 = _1329 & _1331;
    assign _1333 = _1332 & _1014;
    assign _1334 = _1333 ? _1016 : cfg_t0_crc_init_hi;
    assign _15 = _1334;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_crc_init_hi <= _423;
        else
            cfg_t0_crc_init_hi <= _15;
    end
    assign _1613 = { cfg_t0_crc_init_hi,
                     cfg_t0_crc_init_lo };
    assign _1610 = t0_crc[31:16];
    assign _1611 = { _423,
                     _1610 };
    assign _1612 = _1362 ? _1611 : _1607;
    assign _1614 = _1360 ? _1613 : _1612;
    assign _1615 = _1358 ? _1614 : _1607;
    assign _1608 = _1053 == _1137;
    assign _1616 = _1608 ? _1615 : _1607;
    assign _1596 = _1576[15:15];
    assign _1595 = _1576[14:14];
    assign _1594 = _1576[13:13];
    assign _1593 = _1576[12:12];
    assign _1592 = _1576[11:11];
    assign _1591 = _1576[10:10];
    assign _1590 = _1576[9:9];
    assign _1589 = _1576[8:8];
    assign _1588 = _1576[7:7];
    assign _1587 = _1576[6:6];
    assign _1586 = _1576[5:5];
    assign _1585 = _1576[4:4];
    assign _1584 = _1576[3:3];
    assign _1583 = _1576[2:2];
    assign _1582 = _1576[1:1];
    assign _1581 = _1576[0:0];
    assign _1578 = 5'b00001;
    assign _1579 = _1261 - _1578;
    assign _1580 = _1579[3:0];
    always @* begin
        case (_1580)
        0:
            _1597 <= _1581;
        1:
            _1597 <= _1582;
        2:
            _1597 <= _1583;
        3:
            _1597 <= _1584;
        4:
            _1597 <= _1585;
        5:
            _1597 <= _1586;
        6:
            _1597 <= _1587;
        7:
            _1597 <= _1588;
        8:
            _1597 <= _1589;
        9:
            _1597 <= _1590;
        10:
            _1597 <= _1591;
        11:
            _1597 <= _1592;
        12:
            _1597 <= _1593;
        13:
            _1597 <= _1594;
        14:
            _1597 <= _1595;
        default:
            _1597 <= _1596;
        endcase
    end
    assign _1575 = _1574 & _1420;
    assign _1576 = _1374 ? _1575 : _1452;
    assign _1577 = _1576[0:0];
    assign _1391 = _1374 ? _1390 : _1389;
    assign _1598 = _1391 ? _1597 : _1577;
    assign _1388 = t0_crc[0:0];
    assign _1599 = _1388 ^ _1598;
    assign _1600 = { _1599,
                     _1599 };
    assign _1601 = { _1600,
                     _1600 };
    assign _1602 = { _1601,
                     _1601 };
    assign _1603 = { _1602,
                     _1602 };
    assign _1604 = { _1603,
                     _1603 };
    assign _1336 = 7'b1100001;
    assign _1337 = _1009 == _1336;
    assign _1335 = _1003 & _1007;
    assign _1338 = _1335 & _1337;
    assign _1339 = _1338 & _1014;
    assign _1340 = _1339 ? _1016 : cfg_t0_crc_poly_lo;
    assign _16 = _1340;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_crc_poly_lo <= _423;
        else
            cfg_t0_crc_poly_lo <= _16;
    end
    assign _1342 = 7'b1100010;
    assign _1343 = _1009 == _1342;
    assign _1341 = _1003 & _1007;
    assign _1344 = _1341 & _1343;
    assign _1345 = _1344 & _1014;
    assign _1346 = _1345 ? _1016 : cfg_t0_crc_poly_hi;
    assign _17 = _1346;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_crc_poly_hi <= _423;
        else
            cfg_t0_crc_poly_hi <= _17;
    end
    assign _1387 = { cfg_t0_crc_poly_hi,
                     cfg_t0_crc_poly_lo };
    assign _1605 = _1387 & _1604;
    assign _1385 = t0_crc[31:1];
    assign _1386 = { _988,
                     _1385 };
    assign _1606 = _1386 ^ _1605;
    assign _1378 = _1053 == _8255;
    assign _1375 = 3'b011;
    assign _1376 = _1053 == _1375;
    assign _1374 = cfg_t0_shift[5:5];
    assign _1379 = _1374 ? _1378 : _1376;
    assign _1361 = 3'b110;
    assign _1362 = _1355 == _1361;
    assign _1363 = _1362 ? gnd : t0_crc_run;
    assign _1360 = _1352 == _1361;
    assign _1365 = _1360 ? _1315 : _1363;
    assign _1366 = _1358 ? _1365 : t0_crc_run;
    assign _1351 = _1053 == _1137;
    assign _1367 = _1351 ? _1366 : t0_crc_run;
    assign _1368 = _1271 ? _1367 : t0_crc_run;
    assign _1369 = _1048 ? t0_crc_run : _1368;
    assign _1370 = _1042 ? t0_crc_run : _1369;
    assign _1372 = _1036 ? _1315 : _1370;
    assign _18 = _1372;
    assign _19 = _18;
    always @(posedge _259) begin
        if (_257)
            t0_crc_run <= _988;
        else
            t0_crc_run <= _19;
    end
    assign _1373 = _1271 & t0_crc_run;
    assign _1380 = _1373 & _1379;
    assign _1607 = _1380 ? _1606 : t0_crc;
    assign _1617 = _1271 ? _1616 : _1607;
    assign _1618 = _1048 ? t0_crc : _1617;
    assign _1619 = _1042 ? t0_crc : _1618;
    assign _1620 = _1036 ? _1613 : _1619;
    assign _20 = _1620;
    assign _21 = _20;
    always @(posedge _259) begin
        if (_257)
            t0_crc <= _1382;
        else
            t0_crc <= _21;
    end
    assign _2059 = t0_crc ^ _2058;
    assign _2060 = _2059[15:0];
    assign _1193 = _1116[0:0];
    assign _1190 = 3'b111;
    assign _1191 = _1186 == _1190;
    assign _1192 = _1057 & _1191;
    assign _1194 = _1192 ? smp_strobe : _1193;
    assign _1186 = _1058 + _1059;
    assign _1188 = _1186 == _780;
    assign _1189 = _1057 & _1188;
    assign _1195 = _1189 ? smp_data : _1194;
    assign _1183 = _1116[1:1];
    assign _1181 = _1176 == _780;
    assign _1182 = _1057 & _1181;
    assign _1184 = _1182 ? smp_strobe : _1183;
    assign _1176 = _1058 + _1059;
    assign _1178 = _1176 == _1054;
    assign _1179 = _1057 & _1178;
    assign _1185 = _1179 ? smp_data : _1184;
    assign _1173 = _1116[2:2];
    assign _1171 = _1166 == _1054;
    assign _1172 = _1057 & _1171;
    assign _1174 = _1172 ? smp_strobe : _1173;
    assign _1166 = _1058 + _1059;
    assign _1168 = _1166 == _8255;
    assign _1169 = _1057 & _1168;
    assign _1175 = _1169 ? smp_data : _1174;
    assign _1163 = _1116[3:3];
    assign _1161 = _1156 == _8255;
    assign _1162 = _1057 & _1161;
    assign _1164 = _1162 ? smp_strobe : _1163;
    assign _1156 = _1058 + _1059;
    assign _1158 = _1156 == _1375;
    assign _1159 = _1057 & _1158;
    assign _1165 = _1159 ? smp_data : _1164;
    assign _1153 = _1116[4:4];
    assign _1151 = _1146 == _1375;
    assign _1152 = _1057 & _1151;
    assign _1154 = _1152 ? smp_strobe : _1153;
    assign _1146 = _1058 + _1059;
    assign _1148 = _1146 == _8462;
    assign _1149 = _1057 & _1148;
    assign _1155 = _1149 ? smp_data : _1154;
    assign _1143 = _1116[5:5];
    assign _1141 = _1136 == _8462;
    assign _1142 = _1057 & _1141;
    assign _1144 = _1142 ? smp_strobe : _1143;
    assign _1137 = 3'b101;
    assign _1136 = _1058 + _1059;
    assign _1138 = _1136 == _1137;
    assign _1139 = _1057 & _1138;
    assign _1145 = _1139 ? smp_data : _1144;
    assign _1133 = _1116[6:6];
    assign _1131 = _1126 == _1137;
    assign _1132 = _1057 & _1131;
    assign _1134 = _1132 ? smp_strobe : _1133;
    assign _1126 = _1058 + _1059;
    assign _1128 = _1126 == _1361;
    assign _1129 = _1057 & _1128;
    assign _1135 = _1129 ? smp_data : _1134;
    assign _1785 = _1784 ? _1778 : smp_data;
    assign _1778 = _1777 ? _1724 : smp_data;
    assign _1779 = _1774 ? _1743 : _1778;
    assign _1786 = _1625 ? _1785 : _1779;
    assign _1787 = _1057 ? _1786 : _988;
    assign _22 = _1787;
    always @(posedge _259) begin
        if (_257)
            smp_data <= _988;
        else
            smp_data <= _22;
    end
    assign _1874 = _1784 ? _1777 : smp_strobe;
    assign _1772 = ~ _1771;
    assign _1773 = _1770 | _1772;
    assign _1774 = _1751 & _1773;
    assign _1771 = cfg_smp_ctrl[5:5];
    assign _1775 = ~ _1771;
    assign _1811 = _1784 ? _1770 : smp_synced;
    assign _1807 = _1800 == cfg_smp_sync;
    assign _1808 = _1751 & _1807;
    assign _1792 = _1016[7:0];
    assign _1789 = 7'b1101110;
    assign _1790 = _1009 == _1789;
    assign _1788 = _1003 & _1007;
    assign _1791 = _1788 & _1790;
    assign _1793 = _1791 ? _1792 : cfg_smp_sync;
    assign _23 = _1793;
    always @(posedge _259) begin
        if (_257)
            cfg_smp_sync <= _942;
        else
            cfg_smp_sync <= _23;
    end
    assign _1803 = _1784 ? _1798 : smp_history;
    assign _1799 = _1798[7:1];
    assign _1800 = { _1743,
                     _1799 };
    assign _1797 = _1761 ? _1766 : smp_history;
    assign _1798 = _1687 ? _1797 : _942;
    assign _1748 = ~ _1747;
    assign _1741 = _1739 == _1740;
    assign _1714 = _1712 == _780;
    assign _1715 = ~ _1714;
    assign _1716 = _1711 & _1715;
    assign _1742 = _1716 & _1741;
    assign _1749 = _1742 & _1748;
    assign _1750 = ~ _1749;
    assign _1751 = _1711 & _1750;
    assign _1801 = _1751 ? _1800 : _1798;
    assign _1802 = _1702 ? _1801 : _942;
    assign _1804 = _1625 ? _1803 : _1802;
    assign _1805 = _1057 ? _1804 : _942;
    assign _24 = _1805;
    always @(posedge _259) begin
        if (_257)
            smp_history <= _942;
        else
            smp_history <= _24;
    end
    assign _1765 = smp_history[7:1];
    assign _1766 = { _1724,
                     _1765 };
    assign _1767 = _1766 == cfg_smp_sync;
    assign _1768 = _1761 & _1767;
    assign _1769 = smp_synced | _1768;
    assign _1770 = _1687 & _1769;
    assign _1809 = _1770 | _1808;
    assign _1810 = _1702 & _1809;
    assign _1812 = _1625 ? _1811 : _1810;
    assign _1813 = _1057 ? _1812 : _988;
    assign _25 = _1813;
    always @(posedge _259) begin
        if (_257)
            smp_synced <= _988;
        else
            smp_synced <= _25;
    end
    assign _1776 = smp_synced | _1775;
    assign _1758 = ~ _1729;
    assign _1831 = _1784 ? _1739 : smp_run;
    assign _1826 = _1739 + _8319;
    assign _1740 = { gnd,
                     _1712 };
    assign _1823 = _1740 < _1739;
    assign _1824 = ~ _1823;
    assign _1827 = _1824 ? _1826 : _1739;
    assign _1746 = _1743 ^ _1745;
    assign _1747 = ~ _1746;
    assign _1828 = _1747 ? _1827 : _8319;
    assign _1735 = smp_run + _8319;
    assign _1731 = { gnd,
                     _1712 };
    assign _1732 = _1731 < smp_run;
    assign _1733 = ~ _1732;
    assign _1736 = _1733 ? _1735 : smp_run;
    assign _1817 = _1784 ? _1745 : smp_slevel;
    assign _1743 = smp_mid ^ _1723;
    assign _1744 = _1719 ? _1724 : smp_slevel;
    assign _1745 = _1687 & _1744;
    assign _1815 = _1711 ? _1743 : _1745;
    assign _1816 = _1702 & _1815;
    assign _1818 = _1625 ? _1817 : _1816;
    assign _1819 = _1057 ? _1818 : _988;
    assign _26 = _1819;
    always @(posedge _259) begin
        if (_257)
            smp_slevel <= _988;
        else
            smp_slevel <= _26;
    end
    assign _1723 = cfg_smp_ctrl[4:4];
    assign _1724 = _1649 ^ _1723;
    assign _1728 = _1724 ^ smp_slevel;
    assign _1729 = ~ _1728;
    assign _1737 = _1729 ? _1736 : _8319;
    assign _1738 = _1719 ? _1737 : smp_run;
    assign _1739 = _1687 ? _1738 : _1050;
    assign _1710 = _1708 == _1709;
    assign _1711 = _1702 & _1710;
    assign _1829 = _1711 ? _1828 : _1739;
    assign _1830 = _1702 ? _1829 : _1050;
    assign _1832 = _1625 ? _1831 : _1830;
    assign _1833 = _1057 ? _1832 : _1050;
    assign _27 = _1833;
    always @(posedge _259) begin
        if (_257)
            smp_run <= _1050;
        else
            smp_run <= _27;
    end
    assign _1756 = smp_run == _1731;
    assign _1712 = cfg_smp_pre[15:13];
    assign _1753 = _1712 == _780;
    assign _1754 = ~ _1753;
    assign _1755 = _1719 & _1754;
    assign _1757 = _1755 & _1756;
    assign _1759 = _1757 & _1758;
    assign _1760 = ~ _1759;
    assign _1709 = cfg_smp_time[9:5];
    assign _1718 = _1680 == _1709;
    assign _1686 = _1664 ? _1674 : smp_carrier;
    assign _1656 = 5'b00000;
    assign _1856 = _1784 ? _1680 : smp_phase;
    assign _1705 = _1680 + _1578;
    assign _1706 = _1685 ? _1680 : _1705;
    assign _1658 = cfg_smp_time[4:0];
    assign _1677 = smp_phase + _1578;
    assign _1678 = _1664 ? smp_phase : _1677;
    assign _1672 = smp_missed < _1666;
    assign _1673 = _1668 | _1672;
    assign _1846 = _1784 ? _1687 : smp_carrier;
    assign _1694 = smp_missed + _1054;
    assign _1842 = _1784 ? _1697 : smp_missed;
    assign _1838 = _1697 + _1054;
    assign _1835 = ~ _1690;
    assign _1836 = _1700 & _1835;
    assign _1839 = _1836 ? _1838 : _1697;
    assign _1841 = _1683 ? _780 : _1839;
    assign _1843 = _1625 ? _1842 : _1841;
    assign _1844 = _1057 ? _1843 : _780;
    assign _28 = _1844;
    always @(posedge _259) begin
        if (_257)
            smp_missed <= _780;
        else
            smp_missed <= _28;
    end
    assign _1668 = _1666 == _1190;
    assign _1691 = ~ _1668;
    assign _1692 = _1674 & _1691;
    assign _1695 = _1692 ? _1694 : smp_missed;
    assign _1697 = _1661 ? _780 : _1695;
    assign _1698 = _1697 < _1666;
    assign _1666 = cfg_smp_ctrl[8:6];
    assign _1690 = _1666 == _1190;
    assign _1699 = _1690 | _1698;
    assign _1688 = _1685 & _1687;
    assign _1700 = _1688 & _1699;
    assign _1684 = _1680 < _1662;
    assign _1685 = ~ _1684;
    assign _1701 = _1685 ? _1700 : _1687;
    assign _1702 = _1683 | _1701;
    assign _1847 = _1625 ? _1846 : _1702;
    assign _1848 = _1057 ? _1847 : _988;
    assign _29 = _1848;
    always @(posedge _259) begin
        if (_257)
            smp_carrier <= _988;
        else
            smp_carrier <= _29;
    end
    assign _1853 = _1016[14:0];
    assign _1850 = 7'b1101101;
    assign _1851 = _1009 == _1850;
    assign _1849 = _1003 & _1007;
    assign _1852 = _1849 & _1851;
    assign _1854 = _1852 ? _1853 : cfg_smp_time;
    assign _30 = _1854;
    always @(posedge _259) begin
        if (_257)
            cfg_smp_time <= _894;
        else
            cfg_smp_time <= _30;
    end
    assign _1662 = cfg_smp_time[14:10];
    assign _1663 = smp_phase < _1662;
    assign _1664 = ~ _1663;
    assign _1665 = _1664 & smp_carrier;
    assign _1674 = _1665 & _1673;
    assign _1675 = _1661 | _1674;
    assign _1680 = _1675 ? _1656 : _1678;
    assign _1681 = _1680 < _1658;
    assign _1682 = ~ _1681;
    assign _1650 = smp_mid ^ _1649;
    assign _1683 = _1650 & _1682;
    assign _1703 = _1683 | _1700;
    assign _1708 = _1703 ? _1656 : _1706;
    assign _1857 = _1625 ? _1856 : _1708;
    assign _1858 = _1057 ? _1857 : _1656;
    assign _31 = _1858;
    always @(posedge _259) begin
        if (_257)
            smp_phase <= _1656;
        else
            smp_phase <= _31;
    end
    assign _1659 = smp_phase < _1658;
    assign _1660 = ~ _1659;
    assign _1862 = smp_pre + _8431;
    assign _1863 = _1862 < _1622;
    assign _1864 = ~ _1863;
    assign _1866 = _1864 ? _888 : _1862;
    assign _1867 = _1625 ? _1866 : _888;
    assign _1868 = _1057 ? _1867 : _888;
    assign _32 = _1868;
    always @(posedge _259) begin
        if (_257)
            smp_pre <= _888;
        else
            smp_pre <= _32;
    end
    assign _1784 = smp_pre == _888;
    assign _1870 = _1784 ? _1649 : smp_last;
    assign _1633 = _228[7:7];
    assign _1632 = _228[6:6];
    assign _1631 = _228[5:5];
    assign _1630 = _228[4:4];
    assign _1629 = _228[3:3];
    assign _1628 = _228[2:2];
    assign _1627 = _228[1:1];
    assign _1626 = _228[0:0];
    always @* begin
        case (_1058)
        0:
            _1634 <= _1626;
        1:
            _1634 <= _1627;
        2:
            _1634 <= _1628;
        3:
            _1634 <= _1629;
        4:
            _1634 <= _1630;
        5:
            _1634 <= _1631;
        6:
            _1634 <= _1632;
        default:
            _1634 <= _1633;
        endcase
    end
    always @(negedge _259) begin
        if (_257)
            smp_fall <= _988;
        else
            smp_fall <= _1634;
    end
    always @(posedge _259) begin
        if (_257)
            smp_mid <= _988;
        else
            smp_mid <= smp_fall;
    end
    assign _1871 = _1625 ? _1870 : smp_mid;
    assign _1872 = _1057 ? _1871 : _988;
    assign _33 = _1872;
    always @(posedge _259) begin
        if (_257)
            smp_last <= _988;
        else
            smp_last <= _33;
    end
    assign _1648 = pins_sync2[7:7];
    assign _1647 = pins_sync2[6:6];
    assign _1646 = pins_sync2[5:5];
    assign _1645 = pins_sync2[4:4];
    assign _1644 = pins_sync2[3:3];
    assign _1643 = pins_sync2[2:2];
    assign _1642 = pins_sync2[1:1];
    assign _1641 = pins_sync2[0:0];
    always @* begin
        case (_1058)
        0:
            _1649 <= _1641;
        1:
            _1649 <= _1642;
        2:
            _1649 <= _1643;
        3:
            _1649 <= _1644;
        4:
            _1649 <= _1645;
        5:
            _1649 <= _1646;
        6:
            _1649 <= _1647;
        default:
            _1649 <= _1648;
        endcase
    end
    assign _1654 = _1649 ^ smp_last;
    assign _1661 = _1654 & _1660;
    assign _1687 = _1661 | _1686;
    assign _1719 = _1687 & _1718;
    assign _1761 = _1719 & _1760;
    assign _1777 = _1761 & _1776;
    assign _1873 = _1777 | _1774;
    assign _1622 = cfg_smp_pre[9:0];
    assign _1624 = _1622 == _888;
    assign _1625 = ~ _1624;
    assign _1875 = _1625 ? _1874 : _1873;
    assign _1876 = _1057 & _1875;
    assign _34 = _1876;
    always @(posedge _259) begin
        if (_257)
            smp_strobe <= _988;
        else
            smp_strobe <= _34;
    end
    assign _1114 = _1113 & _1112;
    assign _1113 = pin_out[0:0];
    assign _1112 = _1076[0:0];
    assign _1111 = cfg_pin_modes[1:0];
    always @* begin
        case (_1111)
        0:
            _1115 <= _1112;
        1:
            _1115 <= _1113;
        2:
            _1115 <= _1114;
        default:
            _1115 <= _1112;
        endcase
    end
    assign _1109 = _1108 & _1107;
    assign _1108 = pin_out[1:1];
    assign _1107 = _1076[1:1];
    assign _1106 = cfg_pin_modes[3:2];
    always @* begin
        case (_1106)
        0:
            _1110 <= _1107;
        1:
            _1110 <= _1108;
        2:
            _1110 <= _1109;
        default:
            _1110 <= _1107;
        endcase
    end
    assign _1104 = _1103 & _1102;
    assign _1103 = pin_out[2:2];
    assign _1102 = _1076[2:2];
    assign _1101 = cfg_pin_modes[5:4];
    always @* begin
        case (_1101)
        0:
            _1105 <= _1102;
        1:
            _1105 <= _1103;
        2:
            _1105 <= _1104;
        default:
            _1105 <= _1102;
        endcase
    end
    assign _1099 = _1098 & _1097;
    assign _1098 = pin_out[3:3];
    assign _1097 = _1076[3:3];
    assign _1096 = cfg_pin_modes[7:6];
    always @* begin
        case (_1096)
        0:
            _1100 <= _1097;
        1:
            _1100 <= _1098;
        2:
            _1100 <= _1099;
        default:
            _1100 <= _1097;
        endcase
    end
    assign _1094 = _1093 & _1092;
    assign _1093 = pin_out[4:4];
    assign _1092 = _1076[4:4];
    assign _1091 = cfg_pin_modes[9:8];
    always @* begin
        case (_1091)
        0:
            _1095 <= _1092;
        1:
            _1095 <= _1093;
        2:
            _1095 <= _1094;
        default:
            _1095 <= _1092;
        endcase
    end
    assign _1089 = _1088 & _1087;
    assign _1088 = pin_out[5:5];
    assign _1087 = _1076[5:5];
    assign _1086 = cfg_pin_modes[11:10];
    always @* begin
        case (_1086)
        0:
            _1090 <= _1087;
        1:
            _1090 <= _1088;
        2:
            _1090 <= _1089;
        default:
            _1090 <= _1087;
        endcase
    end
    assign _1084 = _1083 & _1082;
    assign _1083 = pin_out[6:6];
    assign _1082 = _1076[6:6];
    assign _1081 = cfg_pin_modes[13:12];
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
    assign _1079 = _1078 & _1077;
    assign _275 = 8'b11111111;
    assign _8149 = _8022[7:7];
    assign _8148 = _8022[6:6];
    assign _8147 = _8022[5:5];
    assign _8146 = _8022[4:4];
    assign _8145 = _8022[3:3];
    assign _8144 = _8022[2:2];
    assign _8143 = _8022[1:1];
    assign _8142 = _8022[0:0];
    always @* begin
        case (_8136)
        0:
            _8150 <= _8142;
        1:
            _8150 <= _8143;
        2:
            _8150 <= _8144;
        3:
            _8150 <= _8145;
        4:
            _8150 <= _8146;
        5:
            _8150 <= _8147;
        6:
            _8150 <= _8148;
        default:
            _8150 <= _8149;
        endcase
    end
    assign _8141 = _8003[0:0];
    assign _8139 = { _8394,
                     _7563 };
    assign _8136 = _780 - _7600;
    assign _8137 = { gnd,
                     _8136 };
    assign _8140 = _8137 < _8139;
    assign _8151 = _8140 ? _8150 : _8141;
    assign _8132 = _8022[7:7];
    assign _8131 = _8022[6:6];
    assign _8130 = _8022[5:5];
    assign _8129 = _8022[4:4];
    assign _8128 = _8022[3:3];
    assign _8127 = _8022[2:2];
    assign _8126 = _8022[1:1];
    assign _8125 = _8022[0:0];
    always @* begin
        case (_8119)
        0:
            _8133 <= _8125;
        1:
            _8133 <= _8126;
        2:
            _8133 <= _8127;
        3:
            _8133 <= _8128;
        4:
            _8133 <= _8129;
        5:
            _8133 <= _8130;
        6:
            _8133 <= _8131;
        default:
            _8133 <= _8132;
        endcase
    end
    assign _8124 = _8003[1:1];
    assign _8122 = { _8394,
                     _7563 };
    assign _8119 = _1054 - _7600;
    assign _8120 = { gnd,
                     _8119 };
    assign _8123 = _8120 < _8122;
    assign _8134 = _8123 ? _8133 : _8124;
    assign _8115 = _8022[7:7];
    assign _8114 = _8022[6:6];
    assign _8113 = _8022[5:5];
    assign _8112 = _8022[4:4];
    assign _8111 = _8022[3:3];
    assign _8110 = _8022[2:2];
    assign _8109 = _8022[1:1];
    assign _8108 = _8022[0:0];
    always @* begin
        case (_8102)
        0:
            _8116 <= _8108;
        1:
            _8116 <= _8109;
        2:
            _8116 <= _8110;
        3:
            _8116 <= _8111;
        4:
            _8116 <= _8112;
        5:
            _8116 <= _8113;
        6:
            _8116 <= _8114;
        default:
            _8116 <= _8115;
        endcase
    end
    assign _8107 = _8003[2:2];
    assign _8105 = { _8394,
                     _7563 };
    assign _8102 = _8255 - _7600;
    assign _8103 = { gnd,
                     _8102 };
    assign _8106 = _8103 < _8105;
    assign _8117 = _8106 ? _8116 : _8107;
    assign _8098 = _8022[7:7];
    assign _8097 = _8022[6:6];
    assign _8096 = _8022[5:5];
    assign _8095 = _8022[4:4];
    assign _8094 = _8022[3:3];
    assign _8093 = _8022[2:2];
    assign _8092 = _8022[1:1];
    assign _8091 = _8022[0:0];
    always @* begin
        case (_8085)
        0:
            _8099 <= _8091;
        1:
            _8099 <= _8092;
        2:
            _8099 <= _8093;
        3:
            _8099 <= _8094;
        4:
            _8099 <= _8095;
        5:
            _8099 <= _8096;
        6:
            _8099 <= _8097;
        default:
            _8099 <= _8098;
        endcase
    end
    assign _8090 = _8003[3:3];
    assign _8088 = { _8394,
                     _7563 };
    assign _8085 = _1375 - _7600;
    assign _8086 = { gnd,
                     _8085 };
    assign _8089 = _8086 < _8088;
    assign _8100 = _8089 ? _8099 : _8090;
    assign _8081 = _8022[7:7];
    assign _8080 = _8022[6:6];
    assign _8079 = _8022[5:5];
    assign _8078 = _8022[4:4];
    assign _8077 = _8022[3:3];
    assign _8076 = _8022[2:2];
    assign _8075 = _8022[1:1];
    assign _8074 = _8022[0:0];
    always @* begin
        case (_8068)
        0:
            _8082 <= _8074;
        1:
            _8082 <= _8075;
        2:
            _8082 <= _8076;
        3:
            _8082 <= _8077;
        4:
            _8082 <= _8078;
        5:
            _8082 <= _8079;
        6:
            _8082 <= _8080;
        default:
            _8082 <= _8081;
        endcase
    end
    assign _8073 = _8003[4:4];
    assign _8071 = { _8394,
                     _7563 };
    assign _8068 = _8462 - _7600;
    assign _8069 = { gnd,
                     _8068 };
    assign _8072 = _8069 < _8071;
    assign _8083 = _8072 ? _8082 : _8073;
    assign _8064 = _8022[7:7];
    assign _8063 = _8022[6:6];
    assign _8062 = _8022[5:5];
    assign _8061 = _8022[4:4];
    assign _8060 = _8022[3:3];
    assign _8059 = _8022[2:2];
    assign _8058 = _8022[1:1];
    assign _8057 = _8022[0:0];
    always @* begin
        case (_8051)
        0:
            _8065 <= _8057;
        1:
            _8065 <= _8058;
        2:
            _8065 <= _8059;
        3:
            _8065 <= _8060;
        4:
            _8065 <= _8061;
        5:
            _8065 <= _8062;
        6:
            _8065 <= _8063;
        default:
            _8065 <= _8064;
        endcase
    end
    assign _8056 = _8003[5:5];
    assign _8054 = { _8394,
                     _7563 };
    assign _8051 = _1137 - _7600;
    assign _8052 = { gnd,
                     _8051 };
    assign _8055 = _8052 < _8054;
    assign _8066 = _8055 ? _8065 : _8056;
    assign _8047 = _8022[7:7];
    assign _8046 = _8022[6:6];
    assign _8045 = _8022[5:5];
    assign _8044 = _8022[4:4];
    assign _8043 = _8022[3:3];
    assign _8042 = _8022[2:2];
    assign _8041 = _8022[1:1];
    assign _8040 = _8022[0:0];
    always @* begin
        case (_8034)
        0:
            _8048 <= _8040;
        1:
            _8048 <= _8041;
        2:
            _8048 <= _8042;
        3:
            _8048 <= _8043;
        4:
            _8048 <= _8044;
        5:
            _8048 <= _8045;
        6:
            _8048 <= _8046;
        default:
            _8048 <= _8047;
        endcase
    end
    assign _8039 = _8003[6:6];
    assign _8037 = { _8394,
                     _7563 };
    assign _8034 = _1361 - _7600;
    assign _8035 = { gnd,
                     _8034 };
    assign _8038 = _8035 < _8037;
    assign _8049 = _8038 ? _8048 : _8039;
    assign _8030 = _8022[7:7];
    assign _8029 = _8022[6:6];
    assign _8028 = _8022[5:5];
    assign _8027 = _8022[4:4];
    assign _8026 = _8022[3:3];
    assign _8025 = _8022[2:2];
    assign _8024 = _8022[1:1];
    assign _8017 = _8015[3:2];
    assign _8018 = { _8394,
                     _8017 };
    assign _8013 = _7562[3:1];
    assign _8014 = { _988,
                     _8013 };
    assign _8011 = _8008[0:0];
    assign _8015 = _8011 ? _8014 : _7562;
    assign _8010 = _8008[1:1];
    assign _8019 = _8010 ? _8018 : _8015;
    assign _8007 = { gnd,
                     _7563 };
    assign _8008 = _8462 - _8007;
    assign _8009 = _8008[2:2];
    assign _8021 = _8009 ? _1050 : _8019;
    assign _8022 = { _1050,
                     _8021 };
    assign _8023 = _8022[0:0];
    always @* begin
        case (_7601)
        0:
            _8031 <= _8023;
        1:
            _8031 <= _8024;
        2:
            _8031 <= _8025;
        3:
            _8031 <= _8026;
        4:
            _8031 <= _8027;
        5:
            _8031 <= _8028;
        6:
            _8031 <= _8029;
        default:
            _8031 <= _8030;
        endcase
    end
    assign _7999 = _4535[7:7];
    assign _7998 = _4535[6:6];
    assign _7997 = _4535[5:5];
    assign _7996 = _4535[4:4];
    assign _7995 = _4535[3:3];
    assign _7994 = _4535[2:2];
    assign _7993 = _4535[1:1];
    assign _7992 = _4535[0:0];
    always @* begin
        case (_7988)
        0:
            _8000 <= _7992;
        1:
            _8000 <= _7993;
        2:
            _8000 <= _7994;
        3:
            _8000 <= _7995;
        4:
            _8000 <= _7996;
        5:
            _8000 <= _7997;
        6:
            _8000 <= _7998;
        default:
            _8000 <= _7999;
        endcase
    end
    assign _7991 = _54[0:0];
    assign _7988 = _780 - _7751;
    assign _7989 = { _8394,
                     _7988 };
    assign _7990 = _7989 < _4344;
    assign _8001 = _7990 ? _8000 : _7991;
    assign _7983 = _4535[7:7];
    assign _7982 = _4535[6:6];
    assign _7981 = _4535[5:5];
    assign _7980 = _4535[4:4];
    assign _7979 = _4535[3:3];
    assign _7978 = _4535[2:2];
    assign _7977 = _4535[1:1];
    assign _7976 = _4535[0:0];
    always @* begin
        case (_7972)
        0:
            _7984 <= _7976;
        1:
            _7984 <= _7977;
        2:
            _7984 <= _7978;
        3:
            _7984 <= _7979;
        4:
            _7984 <= _7980;
        5:
            _7984 <= _7981;
        6:
            _7984 <= _7982;
        default:
            _7984 <= _7983;
        endcase
    end
    assign _7975 = _54[1:1];
    assign _7972 = _1054 - _7751;
    assign _7973 = { _8394,
                     _7972 };
    assign _7974 = _7973 < _4344;
    assign _7985 = _7974 ? _7984 : _7975;
    assign _7967 = _4535[7:7];
    assign _7966 = _4535[6:6];
    assign _7965 = _4535[5:5];
    assign _7964 = _4535[4:4];
    assign _7963 = _4535[3:3];
    assign _7962 = _4535[2:2];
    assign _7961 = _4535[1:1];
    assign _7960 = _4535[0:0];
    always @* begin
        case (_7956)
        0:
            _7968 <= _7960;
        1:
            _7968 <= _7961;
        2:
            _7968 <= _7962;
        3:
            _7968 <= _7963;
        4:
            _7968 <= _7964;
        5:
            _7968 <= _7965;
        6:
            _7968 <= _7966;
        default:
            _7968 <= _7967;
        endcase
    end
    assign _7959 = _54[2:2];
    assign _7956 = _8255 - _7751;
    assign _7957 = { _8394,
                     _7956 };
    assign _7958 = _7957 < _4344;
    assign _7969 = _7958 ? _7968 : _7959;
    assign _7951 = _4535[7:7];
    assign _7950 = _4535[6:6];
    assign _7949 = _4535[5:5];
    assign _7948 = _4535[4:4];
    assign _7947 = _4535[3:3];
    assign _7946 = _4535[2:2];
    assign _7945 = _4535[1:1];
    assign _7944 = _4535[0:0];
    always @* begin
        case (_7940)
        0:
            _7952 <= _7944;
        1:
            _7952 <= _7945;
        2:
            _7952 <= _7946;
        3:
            _7952 <= _7947;
        4:
            _7952 <= _7948;
        5:
            _7952 <= _7949;
        6:
            _7952 <= _7950;
        default:
            _7952 <= _7951;
        endcase
    end
    assign _7943 = _54[3:3];
    assign _7940 = _1375 - _7751;
    assign _7941 = { _8394,
                     _7940 };
    assign _7942 = _7941 < _4344;
    assign _7953 = _7942 ? _7952 : _7943;
    assign _7935 = _4535[7:7];
    assign _7934 = _4535[6:6];
    assign _7933 = _4535[5:5];
    assign _7932 = _4535[4:4];
    assign _7931 = _4535[3:3];
    assign _7930 = _4535[2:2];
    assign _7929 = _4535[1:1];
    assign _7928 = _4535[0:0];
    always @* begin
        case (_7924)
        0:
            _7936 <= _7928;
        1:
            _7936 <= _7929;
        2:
            _7936 <= _7930;
        3:
            _7936 <= _7931;
        4:
            _7936 <= _7932;
        5:
            _7936 <= _7933;
        6:
            _7936 <= _7934;
        default:
            _7936 <= _7935;
        endcase
    end
    assign _7927 = _54[4:4];
    assign _7924 = _8462 - _7751;
    assign _7925 = { _8394,
                     _7924 };
    assign _7926 = _7925 < _4344;
    assign _7937 = _7926 ? _7936 : _7927;
    assign _7919 = _4535[7:7];
    assign _7918 = _4535[6:6];
    assign _7917 = _4535[5:5];
    assign _7916 = _4535[4:4];
    assign _7915 = _4535[3:3];
    assign _7914 = _4535[2:2];
    assign _7913 = _4535[1:1];
    assign _7912 = _4535[0:0];
    always @* begin
        case (_7908)
        0:
            _7920 <= _7912;
        1:
            _7920 <= _7913;
        2:
            _7920 <= _7914;
        3:
            _7920 <= _7915;
        4:
            _7920 <= _7916;
        5:
            _7920 <= _7917;
        6:
            _7920 <= _7918;
        default:
            _7920 <= _7919;
        endcase
    end
    assign _7911 = _54[5:5];
    assign _7908 = _1137 - _7751;
    assign _7909 = { _8394,
                     _7908 };
    assign _7910 = _7909 < _4344;
    assign _7921 = _7910 ? _7920 : _7911;
    assign _7903 = _4535[7:7];
    assign _7902 = _4535[6:6];
    assign _7901 = _4535[5:5];
    assign _7900 = _4535[4:4];
    assign _7899 = _4535[3:3];
    assign _7898 = _4535[2:2];
    assign _7897 = _4535[1:1];
    assign _7896 = _4535[0:0];
    always @* begin
        case (_7892)
        0:
            _7904 <= _7896;
        1:
            _7904 <= _7897;
        2:
            _7904 <= _7898;
        3:
            _7904 <= _7899;
        4:
            _7904 <= _7900;
        5:
            _7904 <= _7901;
        6:
            _7904 <= _7902;
        default:
            _7904 <= _7903;
        endcase
    end
    assign _7895 = _54[6:6];
    assign _7892 = _1361 - _7751;
    assign _7893 = { _8394,
                     _7892 };
    assign _7894 = _7893 < _4344;
    assign _7905 = _7894 ? _7904 : _7895;
    assign _7887 = _4535[7:7];
    assign _7886 = _4535[6:6];
    assign _7885 = _4535[5:5];
    assign _7884 = _4535[4:4];
    assign _7883 = _4535[3:3];
    assign _7882 = _4535[2:2];
    assign _7881 = _4535[1:1];
    assign _7880 = _4535[0:0];
    always @* begin
        case (_7876)
        0:
            _7888 <= _7880;
        1:
            _7888 <= _7881;
        2:
            _7888 <= _7882;
        3:
            _7888 <= _7883;
        4:
            _7888 <= _7884;
        5:
            _7888 <= _7885;
        6:
            _7888 <= _7886;
        default:
            _7888 <= _7887;
        endcase
    end
    assign _7879 = _54[7:7];
    assign _7876 = _1190 - _7751;
    assign _7877 = { _8394,
                     _7876 };
    assign _7878 = _7877 < _4344;
    assign _7889 = _7878 ? _7888 : _7879;
    assign _8002 = { _7889,
                     _7905,
                     _7921,
                     _7937,
                     _7953,
                     _7969,
                     _7985,
                     _8001 };
    assign _7869 = _7299[7:7];
    assign _7868 = _7299[6:6];
    assign _7867 = _7299[5:5];
    assign _7866 = _7299[4:4];
    assign _7865 = _7299[3:3];
    assign _7864 = _7299[2:2];
    assign _7863 = _7299[1:1];
    assign _7862 = _7299[0:0];
    always @* begin
        case (_7858)
        0:
            _7870 <= _7862;
        1:
            _7870 <= _7863;
        2:
            _7870 <= _7864;
        3:
            _7870 <= _7865;
        4:
            _7870 <= _7866;
        5:
            _7870 <= _7867;
        6:
            _7870 <= _7868;
        default:
            _7870 <= _7869;
        endcase
    end
    assign _7861 = _54[0:0];
    assign _7858 = _780 - _7751;
    assign _7859 = { gnd,
                     _7858 };
    assign _7860 = _7859 < _7754;
    assign _7871 = _7860 ? _7870 : _7861;
    assign _7854 = _7299[7:7];
    assign _7853 = _7299[6:6];
    assign _7852 = _7299[5:5];
    assign _7851 = _7299[4:4];
    assign _7850 = _7299[3:3];
    assign _7849 = _7299[2:2];
    assign _7848 = _7299[1:1];
    assign _7847 = _7299[0:0];
    always @* begin
        case (_7843)
        0:
            _7855 <= _7847;
        1:
            _7855 <= _7848;
        2:
            _7855 <= _7849;
        3:
            _7855 <= _7850;
        4:
            _7855 <= _7851;
        5:
            _7855 <= _7852;
        6:
            _7855 <= _7853;
        default:
            _7855 <= _7854;
        endcase
    end
    assign _7846 = _54[1:1];
    assign _7843 = _1054 - _7751;
    assign _7844 = { gnd,
                     _7843 };
    assign _7845 = _7844 < _7754;
    assign _7856 = _7845 ? _7855 : _7846;
    assign _7839 = _7299[7:7];
    assign _7838 = _7299[6:6];
    assign _7837 = _7299[5:5];
    assign _7836 = _7299[4:4];
    assign _7835 = _7299[3:3];
    assign _7834 = _7299[2:2];
    assign _7833 = _7299[1:1];
    assign _7832 = _7299[0:0];
    always @* begin
        case (_7828)
        0:
            _7840 <= _7832;
        1:
            _7840 <= _7833;
        2:
            _7840 <= _7834;
        3:
            _7840 <= _7835;
        4:
            _7840 <= _7836;
        5:
            _7840 <= _7837;
        6:
            _7840 <= _7838;
        default:
            _7840 <= _7839;
        endcase
    end
    assign _7831 = _54[2:2];
    assign _7828 = _8255 - _7751;
    assign _7829 = { gnd,
                     _7828 };
    assign _7830 = _7829 < _7754;
    assign _7841 = _7830 ? _7840 : _7831;
    assign _7824 = _7299[7:7];
    assign _7823 = _7299[6:6];
    assign _7822 = _7299[5:5];
    assign _7821 = _7299[4:4];
    assign _7820 = _7299[3:3];
    assign _7819 = _7299[2:2];
    assign _7818 = _7299[1:1];
    assign _7817 = _7299[0:0];
    always @* begin
        case (_7813)
        0:
            _7825 <= _7817;
        1:
            _7825 <= _7818;
        2:
            _7825 <= _7819;
        3:
            _7825 <= _7820;
        4:
            _7825 <= _7821;
        5:
            _7825 <= _7822;
        6:
            _7825 <= _7823;
        default:
            _7825 <= _7824;
        endcase
    end
    assign _7816 = _54[3:3];
    assign _7813 = _1375 - _7751;
    assign _7814 = { gnd,
                     _7813 };
    assign _7815 = _7814 < _7754;
    assign _7826 = _7815 ? _7825 : _7816;
    assign _7809 = _7299[7:7];
    assign _7808 = _7299[6:6];
    assign _7807 = _7299[5:5];
    assign _7806 = _7299[4:4];
    assign _7805 = _7299[3:3];
    assign _7804 = _7299[2:2];
    assign _7803 = _7299[1:1];
    assign _7802 = _7299[0:0];
    always @* begin
        case (_7798)
        0:
            _7810 <= _7802;
        1:
            _7810 <= _7803;
        2:
            _7810 <= _7804;
        3:
            _7810 <= _7805;
        4:
            _7810 <= _7806;
        5:
            _7810 <= _7807;
        6:
            _7810 <= _7808;
        default:
            _7810 <= _7809;
        endcase
    end
    assign _7801 = _54[4:4];
    assign _7798 = _8462 - _7751;
    assign _7799 = { gnd,
                     _7798 };
    assign _7800 = _7799 < _7754;
    assign _7811 = _7800 ? _7810 : _7801;
    assign _7794 = _7299[7:7];
    assign _7793 = _7299[6:6];
    assign _7792 = _7299[5:5];
    assign _7791 = _7299[4:4];
    assign _7790 = _7299[3:3];
    assign _7789 = _7299[2:2];
    assign _7788 = _7299[1:1];
    assign _7787 = _7299[0:0];
    always @* begin
        case (_7783)
        0:
            _7795 <= _7787;
        1:
            _7795 <= _7788;
        2:
            _7795 <= _7789;
        3:
            _7795 <= _7790;
        4:
            _7795 <= _7791;
        5:
            _7795 <= _7792;
        6:
            _7795 <= _7793;
        default:
            _7795 <= _7794;
        endcase
    end
    assign _7786 = _54[5:5];
    assign _7783 = _1137 - _7751;
    assign _7784 = { gnd,
                     _7783 };
    assign _7785 = _7784 < _7754;
    assign _7796 = _7785 ? _7795 : _7786;
    assign _7779 = _7299[7:7];
    assign _7778 = _7299[6:6];
    assign _7777 = _7299[5:5];
    assign _7776 = _7299[4:4];
    assign _7775 = _7299[3:3];
    assign _7774 = _7299[2:2];
    assign _7773 = _7299[1:1];
    assign _7772 = _7299[0:0];
    always @* begin
        case (_7768)
        0:
            _7780 <= _7772;
        1:
            _7780 <= _7773;
        2:
            _7780 <= _7774;
        3:
            _7780 <= _7775;
        4:
            _7780 <= _7776;
        5:
            _7780 <= _7777;
        6:
            _7780 <= _7778;
        default:
            _7780 <= _7779;
        endcase
    end
    assign _7771 = _54[6:6];
    assign _7768 = _1361 - _7751;
    assign _7769 = { gnd,
                     _7768 };
    assign _7770 = _7769 < _7754;
    assign _7781 = _7770 ? _7780 : _7771;
    assign _7764 = _7299[7:7];
    assign _7763 = _7299[6:6];
    assign _7762 = _7299[5:5];
    assign _7761 = _7299[4:4];
    assign _7760 = _7299[3:3];
    assign _7759 = _7299[2:2];
    assign _7758 = _7299[1:1];
    assign _7757 = _7299[0:0];
    always @* begin
        case (_7752)
        0:
            _7765 <= _7757;
        1:
            _7765 <= _7758;
        2:
            _7765 <= _7759;
        3:
            _7765 <= _7760;
        4:
            _7765 <= _7761;
        5:
            _7765 <= _7762;
        6:
            _7765 <= _7763;
        default:
            _7765 <= _7764;
        endcase
    end
    assign _7756 = _54[7:7];
    assign _7754 = cfg_t3_out_cfg[7:4];
    assign _681 = 8'b00010000;
    assign _1884 = _1016[7:0];
    assign _1878 = 7'b1010010;
    assign _1879 = _1009 == _1878;
    assign _1877 = _1003 & _1007;
    assign _1880 = _1877 & _1879;
    assign _1883 = _1880 & _1882;
    assign _1885 = _1883 ? _1884 : cfg_t3_out_cfg;
    assign _35 = _1885;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_out_cfg <= _681;
        else
            cfg_t3_out_cfg <= _35;
    end
    assign _7751 = cfg_t3_out_cfg[2:0];
    assign _7752 = _1190 - _7751;
    assign _7753 = { gnd,
                     _7752 };
    assign _7755 = _7753 < _7754;
    assign _7766 = _7755 ? _7765 : _7756;
    assign _7872 = { _7766,
                     _7781,
                     _7796,
                     _7811,
                     _7826,
                     _7841,
                     _7856,
                     _7871 };
    assign _7745 = _7463[7:7];
    assign _7744 = _7463[6:6];
    assign _7743 = _7463[5:5];
    assign _7742 = _7463[4:4];
    assign _7741 = _7463[3:3];
    assign _7740 = _7463[2:2];
    assign _7739 = _7463[1:1];
    assign _7738 = _7463[0:0];
    always @* begin
        case (_7734)
        0:
            _7746 <= _7738;
        1:
            _7746 <= _7739;
        2:
            _7746 <= _7740;
        3:
            _7746 <= _7741;
        4:
            _7746 <= _7742;
        5:
            _7746 <= _7743;
        6:
            _7746 <= _7744;
        default:
            _7746 <= _7745;
        endcase
    end
    assign _7737 = _54[0:0];
    assign _7734 = _780 - _7627;
    assign _7735 = { gnd,
                     _7734 };
    assign _7736 = _7735 < _7630;
    assign _7747 = _7736 ? _7746 : _7737;
    assign _7730 = _7463[7:7];
    assign _7729 = _7463[6:6];
    assign _7728 = _7463[5:5];
    assign _7727 = _7463[4:4];
    assign _7726 = _7463[3:3];
    assign _7725 = _7463[2:2];
    assign _7724 = _7463[1:1];
    assign _7723 = _7463[0:0];
    always @* begin
        case (_7719)
        0:
            _7731 <= _7723;
        1:
            _7731 <= _7724;
        2:
            _7731 <= _7725;
        3:
            _7731 <= _7726;
        4:
            _7731 <= _7727;
        5:
            _7731 <= _7728;
        6:
            _7731 <= _7729;
        default:
            _7731 <= _7730;
        endcase
    end
    assign _7722 = _54[1:1];
    assign _7719 = _1054 - _7627;
    assign _7720 = { gnd,
                     _7719 };
    assign _7721 = _7720 < _7630;
    assign _7732 = _7721 ? _7731 : _7722;
    assign _7715 = _7463[7:7];
    assign _7714 = _7463[6:6];
    assign _7713 = _7463[5:5];
    assign _7712 = _7463[4:4];
    assign _7711 = _7463[3:3];
    assign _7710 = _7463[2:2];
    assign _7709 = _7463[1:1];
    assign _7708 = _7463[0:0];
    always @* begin
        case (_7704)
        0:
            _7716 <= _7708;
        1:
            _7716 <= _7709;
        2:
            _7716 <= _7710;
        3:
            _7716 <= _7711;
        4:
            _7716 <= _7712;
        5:
            _7716 <= _7713;
        6:
            _7716 <= _7714;
        default:
            _7716 <= _7715;
        endcase
    end
    assign _7707 = _54[2:2];
    assign _7704 = _8255 - _7627;
    assign _7705 = { gnd,
                     _7704 };
    assign _7706 = _7705 < _7630;
    assign _7717 = _7706 ? _7716 : _7707;
    assign _7700 = _7463[7:7];
    assign _7699 = _7463[6:6];
    assign _7698 = _7463[5:5];
    assign _7697 = _7463[4:4];
    assign _7696 = _7463[3:3];
    assign _7695 = _7463[2:2];
    assign _7694 = _7463[1:1];
    assign _7693 = _7463[0:0];
    always @* begin
        case (_7689)
        0:
            _7701 <= _7693;
        1:
            _7701 <= _7694;
        2:
            _7701 <= _7695;
        3:
            _7701 <= _7696;
        4:
            _7701 <= _7697;
        5:
            _7701 <= _7698;
        6:
            _7701 <= _7699;
        default:
            _7701 <= _7700;
        endcase
    end
    assign _7692 = _54[3:3];
    assign _7689 = _1375 - _7627;
    assign _7690 = { gnd,
                     _7689 };
    assign _7691 = _7690 < _7630;
    assign _7702 = _7691 ? _7701 : _7692;
    assign _7685 = _7463[7:7];
    assign _7684 = _7463[6:6];
    assign _7683 = _7463[5:5];
    assign _7682 = _7463[4:4];
    assign _7681 = _7463[3:3];
    assign _7680 = _7463[2:2];
    assign _7679 = _7463[1:1];
    assign _7678 = _7463[0:0];
    always @* begin
        case (_7674)
        0:
            _7686 <= _7678;
        1:
            _7686 <= _7679;
        2:
            _7686 <= _7680;
        3:
            _7686 <= _7681;
        4:
            _7686 <= _7682;
        5:
            _7686 <= _7683;
        6:
            _7686 <= _7684;
        default:
            _7686 <= _7685;
        endcase
    end
    assign _7677 = _54[4:4];
    assign _7674 = _8462 - _7627;
    assign _7675 = { gnd,
                     _7674 };
    assign _7676 = _7675 < _7630;
    assign _7687 = _7676 ? _7686 : _7677;
    assign _7670 = _7463[7:7];
    assign _7669 = _7463[6:6];
    assign _7668 = _7463[5:5];
    assign _7667 = _7463[4:4];
    assign _7666 = _7463[3:3];
    assign _7665 = _7463[2:2];
    assign _7664 = _7463[1:1];
    assign _7663 = _7463[0:0];
    always @* begin
        case (_7659)
        0:
            _7671 <= _7663;
        1:
            _7671 <= _7664;
        2:
            _7671 <= _7665;
        3:
            _7671 <= _7666;
        4:
            _7671 <= _7667;
        5:
            _7671 <= _7668;
        6:
            _7671 <= _7669;
        default:
            _7671 <= _7670;
        endcase
    end
    assign _7662 = _54[5:5];
    assign _7659 = _1137 - _7627;
    assign _7660 = { gnd,
                     _7659 };
    assign _7661 = _7660 < _7630;
    assign _7672 = _7661 ? _7671 : _7662;
    assign _7655 = _7463[7:7];
    assign _7654 = _7463[6:6];
    assign _7653 = _7463[5:5];
    assign _7652 = _7463[4:4];
    assign _7651 = _7463[3:3];
    assign _7650 = _7463[2:2];
    assign _7649 = _7463[1:1];
    assign _7648 = _7463[0:0];
    always @* begin
        case (_7644)
        0:
            _7656 <= _7648;
        1:
            _7656 <= _7649;
        2:
            _7656 <= _7650;
        3:
            _7656 <= _7651;
        4:
            _7656 <= _7652;
        5:
            _7656 <= _7653;
        6:
            _7656 <= _7654;
        default:
            _7656 <= _7655;
        endcase
    end
    assign _7647 = _54[6:6];
    assign _7644 = _1361 - _7627;
    assign _7645 = { gnd,
                     _7644 };
    assign _7646 = _7645 < _7630;
    assign _7657 = _7646 ? _7656 : _7647;
    assign _7640 = _7463[7:7];
    assign _7639 = _7463[6:6];
    assign _7638 = _7463[5:5];
    assign _7637 = _7463[4:4];
    assign _7636 = _7463[3:3];
    assign _7635 = _7463[2:2];
    assign _7634 = _7463[1:1];
    assign _7633 = _7463[0:0];
    always @* begin
        case (_7628)
        0:
            _7641 <= _7633;
        1:
            _7641 <= _7634;
        2:
            _7641 <= _7635;
        3:
            _7641 <= _7636;
        4:
            _7641 <= _7637;
        5:
            _7641 <= _7638;
        6:
            _7641 <= _7639;
        default:
            _7641 <= _7640;
        endcase
    end
    assign _7632 = _54[7:7];
    assign _7630 = cfg_t3_set_cfg[7:4];
    assign _1891 = _1016[7:0];
    assign _1887 = 7'b1010011;
    assign _1888 = _1009 == _1887;
    assign _1886 = _1003 & _1007;
    assign _1889 = _1886 & _1888;
    assign _1890 = _1889 & _1882;
    assign _1892 = _1890 ? _1891 : cfg_t3_set_cfg;
    assign _36 = _1892;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_set_cfg <= _681;
        else
            cfg_t3_set_cfg <= _36;
    end
    assign _7627 = cfg_t3_set_cfg[2:0];
    assign _7628 = _1190 - _7627;
    assign _7629 = { gnd,
                     _7628 };
    assign _7631 = _7629 < _7630;
    assign _7642 = _7631 ? _7641 : _7632;
    assign _7748 = { _7642,
                     _7657,
                     _7672,
                     _7687,
                     _7702,
                     _7717,
                     _7732,
                     _7747 };
    assign _4229 = _4102[7:7];
    assign _4228 = _4102[6:6];
    assign _4227 = _4102[5:5];
    assign _4226 = _4102[4:4];
    assign _4225 = _4102[3:3];
    assign _4224 = _4102[2:2];
    assign _4223 = _4102[1:1];
    assign _4222 = _4102[0:0];
    always @* begin
        case (_4216)
        0:
            _4230 <= _4222;
        1:
            _4230 <= _4223;
        2:
            _4230 <= _4224;
        3:
            _4230 <= _4225;
        4:
            _4230 <= _4226;
        5:
            _4230 <= _4227;
        6:
            _4230 <= _4228;
        default:
            _4230 <= _4229;
        endcase
    end
    assign _4221 = _4082[0:0];
    assign _4219 = { _8394,
                     _3502 };
    assign _4216 = _780 - _3498;
    assign _4217 = { gnd,
                     _4216 };
    assign _4220 = _4217 < _4219;
    assign _4231 = _4220 ? _4230 : _4221;
    assign _4212 = _4102[7:7];
    assign _4211 = _4102[6:6];
    assign _4210 = _4102[5:5];
    assign _4209 = _4102[4:4];
    assign _4208 = _4102[3:3];
    assign _4207 = _4102[2:2];
    assign _4206 = _4102[1:1];
    assign _4205 = _4102[0:0];
    always @* begin
        case (_4199)
        0:
            _4213 <= _4205;
        1:
            _4213 <= _4206;
        2:
            _4213 <= _4207;
        3:
            _4213 <= _4208;
        4:
            _4213 <= _4209;
        5:
            _4213 <= _4210;
        6:
            _4213 <= _4211;
        default:
            _4213 <= _4212;
        endcase
    end
    assign _4204 = _4082[1:1];
    assign _4202 = { _8394,
                     _3502 };
    assign _4199 = _1054 - _3498;
    assign _4200 = { gnd,
                     _4199 };
    assign _4203 = _4200 < _4202;
    assign _4214 = _4203 ? _4213 : _4204;
    assign _4195 = _4102[7:7];
    assign _4194 = _4102[6:6];
    assign _4193 = _4102[5:5];
    assign _4192 = _4102[4:4];
    assign _4191 = _4102[3:3];
    assign _4190 = _4102[2:2];
    assign _4189 = _4102[1:1];
    assign _4188 = _4102[0:0];
    always @* begin
        case (_4182)
        0:
            _4196 <= _4188;
        1:
            _4196 <= _4189;
        2:
            _4196 <= _4190;
        3:
            _4196 <= _4191;
        4:
            _4196 <= _4192;
        5:
            _4196 <= _4193;
        6:
            _4196 <= _4194;
        default:
            _4196 <= _4195;
        endcase
    end
    assign _4187 = _4082[2:2];
    assign _4185 = { _8394,
                     _3502 };
    assign _4182 = _8255 - _3498;
    assign _4183 = { gnd,
                     _4182 };
    assign _4186 = _4183 < _4185;
    assign _4197 = _4186 ? _4196 : _4187;
    assign _4178 = _4102[7:7];
    assign _4177 = _4102[6:6];
    assign _4176 = _4102[5:5];
    assign _4175 = _4102[4:4];
    assign _4174 = _4102[3:3];
    assign _4173 = _4102[2:2];
    assign _4172 = _4102[1:1];
    assign _4171 = _4102[0:0];
    always @* begin
        case (_4165)
        0:
            _4179 <= _4171;
        1:
            _4179 <= _4172;
        2:
            _4179 <= _4173;
        3:
            _4179 <= _4174;
        4:
            _4179 <= _4175;
        5:
            _4179 <= _4176;
        6:
            _4179 <= _4177;
        default:
            _4179 <= _4178;
        endcase
    end
    assign _4170 = _4082[3:3];
    assign _4168 = { _8394,
                     _3502 };
    assign _4165 = _1375 - _3498;
    assign _4166 = { gnd,
                     _4165 };
    assign _4169 = _4166 < _4168;
    assign _4180 = _4169 ? _4179 : _4170;
    assign _4161 = _4102[7:7];
    assign _4160 = _4102[6:6];
    assign _4159 = _4102[5:5];
    assign _4158 = _4102[4:4];
    assign _4157 = _4102[3:3];
    assign _4156 = _4102[2:2];
    assign _4155 = _4102[1:1];
    assign _4154 = _4102[0:0];
    always @* begin
        case (_4148)
        0:
            _4162 <= _4154;
        1:
            _4162 <= _4155;
        2:
            _4162 <= _4156;
        3:
            _4162 <= _4157;
        4:
            _4162 <= _4158;
        5:
            _4162 <= _4159;
        6:
            _4162 <= _4160;
        default:
            _4162 <= _4161;
        endcase
    end
    assign _4153 = _4082[4:4];
    assign _4151 = { _8394,
                     _3502 };
    assign _4148 = _8462 - _3498;
    assign _4149 = { gnd,
                     _4148 };
    assign _4152 = _4149 < _4151;
    assign _4163 = _4152 ? _4162 : _4153;
    assign _4144 = _4102[7:7];
    assign _4143 = _4102[6:6];
    assign _4142 = _4102[5:5];
    assign _4141 = _4102[4:4];
    assign _4140 = _4102[3:3];
    assign _4139 = _4102[2:2];
    assign _4138 = _4102[1:1];
    assign _4137 = _4102[0:0];
    always @* begin
        case (_4131)
        0:
            _4145 <= _4137;
        1:
            _4145 <= _4138;
        2:
            _4145 <= _4139;
        3:
            _4145 <= _4140;
        4:
            _4145 <= _4141;
        5:
            _4145 <= _4142;
        6:
            _4145 <= _4143;
        default:
            _4145 <= _4144;
        endcase
    end
    assign _4136 = _4082[5:5];
    assign _4134 = { _8394,
                     _3502 };
    assign _4131 = _1137 - _3498;
    assign _4132 = { gnd,
                     _4131 };
    assign _4135 = _4132 < _4134;
    assign _4146 = _4135 ? _4145 : _4136;
    assign _4127 = _4102[7:7];
    assign _4126 = _4102[6:6];
    assign _4125 = _4102[5:5];
    assign _4124 = _4102[4:4];
    assign _4123 = _4102[3:3];
    assign _4122 = _4102[2:2];
    assign _4121 = _4102[1:1];
    assign _4120 = _4102[0:0];
    always @* begin
        case (_4114)
        0:
            _4128 <= _4120;
        1:
            _4128 <= _4121;
        2:
            _4128 <= _4122;
        3:
            _4128 <= _4123;
        4:
            _4128 <= _4124;
        5:
            _4128 <= _4125;
        6:
            _4128 <= _4126;
        default:
            _4128 <= _4127;
        endcase
    end
    assign _4119 = _4082[6:6];
    assign _4117 = { _8394,
                     _3502 };
    assign _4114 = _1361 - _3498;
    assign _4115 = { gnd,
                     _4114 };
    assign _4118 = _4115 < _4117;
    assign _4129 = _4118 ? _4128 : _4119;
    assign _4110 = _4102[7:7];
    assign _4109 = _4102[6:6];
    assign _4108 = _4102[5:5];
    assign _4107 = _4102[4:4];
    assign _4106 = _4102[3:3];
    assign _4105 = _4102[2:2];
    assign _4104 = _4102[1:1];
    assign _4097 = _4095[3:2];
    assign _4098 = { _8394,
                     _4097 };
    assign _4093 = _4091[3:1];
    assign _4094 = { _988,
                     _4093 };
    assign _4090 = _4087[0:0];
    assign _4095 = _4090 ? _4094 : _4091;
    assign _4089 = _4087[1:1];
    assign _4099 = _4089 ? _4098 : _4095;
    assign _4086 = { gnd,
                     _3502 };
    assign _4087 = _8462 - _4086;
    assign _4088 = _4087[2:2];
    assign _4101 = _4088 ? _1050 : _4099;
    assign _4102 = { _1050,
                     _4101 };
    assign _4103 = _4102[0:0];
    always @* begin
        case (_3499)
        0:
            _4111 <= _4103;
        1:
            _4111 <= _4104;
        2:
            _4111 <= _4105;
        3:
            _4111 <= _4106;
        4:
            _4111 <= _4107;
        5:
            _4111 <= _4108;
        6:
            _4111 <= _4109;
        default:
            _4111 <= _4110;
        endcase
    end
    assign _4078 = _3958[7:7];
    assign _4077 = _3958[6:6];
    assign _4076 = _3958[5:5];
    assign _4075 = _3958[4:4];
    assign _4074 = _3958[3:3];
    assign _4073 = _3958[2:2];
    assign _4072 = _3958[1:1];
    assign _4071 = _3958[0:0];
    always @* begin
        case (_4067)
        0:
            _4079 <= _4071;
        1:
            _4079 <= _4072;
        2:
            _4079 <= _4073;
        3:
            _4079 <= _4074;
        4:
            _4079 <= _4075;
        5:
            _4079 <= _4076;
        6:
            _4079 <= _4077;
        default:
            _4079 <= _4078;
        endcase
    end
    assign _4070 = _53[0:0];
    assign _4067 = _780 - _3744;
    assign _4068 = { _8394,
                     _4067 };
    assign _4069 = _4068 < _3577;
    assign _4080 = _4069 ? _4079 : _4070;
    assign _4062 = _3958[7:7];
    assign _4061 = _3958[6:6];
    assign _4060 = _3958[5:5];
    assign _4059 = _3958[4:4];
    assign _4058 = _3958[3:3];
    assign _4057 = _3958[2:2];
    assign _4056 = _3958[1:1];
    assign _4055 = _3958[0:0];
    always @* begin
        case (_4051)
        0:
            _4063 <= _4055;
        1:
            _4063 <= _4056;
        2:
            _4063 <= _4057;
        3:
            _4063 <= _4058;
        4:
            _4063 <= _4059;
        5:
            _4063 <= _4060;
        6:
            _4063 <= _4061;
        default:
            _4063 <= _4062;
        endcase
    end
    assign _4054 = _53[1:1];
    assign _4051 = _1054 - _3744;
    assign _4052 = { _8394,
                     _4051 };
    assign _4053 = _4052 < _3577;
    assign _4064 = _4053 ? _4063 : _4054;
    assign _4046 = _3958[7:7];
    assign _4045 = _3958[6:6];
    assign _4044 = _3958[5:5];
    assign _4043 = _3958[4:4];
    assign _4042 = _3958[3:3];
    assign _4041 = _3958[2:2];
    assign _4040 = _3958[1:1];
    assign _4039 = _3958[0:0];
    always @* begin
        case (_4035)
        0:
            _4047 <= _4039;
        1:
            _4047 <= _4040;
        2:
            _4047 <= _4041;
        3:
            _4047 <= _4042;
        4:
            _4047 <= _4043;
        5:
            _4047 <= _4044;
        6:
            _4047 <= _4045;
        default:
            _4047 <= _4046;
        endcase
    end
    assign _4038 = _53[2:2];
    assign _4035 = _8255 - _3744;
    assign _4036 = { _8394,
                     _4035 };
    assign _4037 = _4036 < _3577;
    assign _4048 = _4037 ? _4047 : _4038;
    assign _4030 = _3958[7:7];
    assign _4029 = _3958[6:6];
    assign _4028 = _3958[5:5];
    assign _4027 = _3958[4:4];
    assign _4026 = _3958[3:3];
    assign _4025 = _3958[2:2];
    assign _4024 = _3958[1:1];
    assign _4023 = _3958[0:0];
    always @* begin
        case (_4019)
        0:
            _4031 <= _4023;
        1:
            _4031 <= _4024;
        2:
            _4031 <= _4025;
        3:
            _4031 <= _4026;
        4:
            _4031 <= _4027;
        5:
            _4031 <= _4028;
        6:
            _4031 <= _4029;
        default:
            _4031 <= _4030;
        endcase
    end
    assign _4022 = _53[3:3];
    assign _4019 = _1375 - _3744;
    assign _4020 = { _8394,
                     _4019 };
    assign _4021 = _4020 < _3577;
    assign _4032 = _4021 ? _4031 : _4022;
    assign _4014 = _3958[7:7];
    assign _4013 = _3958[6:6];
    assign _4012 = _3958[5:5];
    assign _4011 = _3958[4:4];
    assign _4010 = _3958[3:3];
    assign _4009 = _3958[2:2];
    assign _4008 = _3958[1:1];
    assign _4007 = _3958[0:0];
    always @* begin
        case (_4003)
        0:
            _4015 <= _4007;
        1:
            _4015 <= _4008;
        2:
            _4015 <= _4009;
        3:
            _4015 <= _4010;
        4:
            _4015 <= _4011;
        5:
            _4015 <= _4012;
        6:
            _4015 <= _4013;
        default:
            _4015 <= _4014;
        endcase
    end
    assign _4006 = _53[4:4];
    assign _4003 = _8462 - _3744;
    assign _4004 = { _8394,
                     _4003 };
    assign _4005 = _4004 < _3577;
    assign _4016 = _4005 ? _4015 : _4006;
    assign _3998 = _3958[7:7];
    assign _3997 = _3958[6:6];
    assign _3996 = _3958[5:5];
    assign _3995 = _3958[4:4];
    assign _3994 = _3958[3:3];
    assign _3993 = _3958[2:2];
    assign _3992 = _3958[1:1];
    assign _3991 = _3958[0:0];
    always @* begin
        case (_3987)
        0:
            _3999 <= _3991;
        1:
            _3999 <= _3992;
        2:
            _3999 <= _3993;
        3:
            _3999 <= _3994;
        4:
            _3999 <= _3995;
        5:
            _3999 <= _3996;
        6:
            _3999 <= _3997;
        default:
            _3999 <= _3998;
        endcase
    end
    assign _3990 = _53[5:5];
    assign _3987 = _1137 - _3744;
    assign _3988 = { _8394,
                     _3987 };
    assign _3989 = _3988 < _3577;
    assign _4000 = _3989 ? _3999 : _3990;
    assign _3982 = _3958[7:7];
    assign _3981 = _3958[6:6];
    assign _3980 = _3958[5:5];
    assign _3979 = _3958[4:4];
    assign _3978 = _3958[3:3];
    assign _3977 = _3958[2:2];
    assign _3976 = _3958[1:1];
    assign _3975 = _3958[0:0];
    always @* begin
        case (_3971)
        0:
            _3983 <= _3975;
        1:
            _3983 <= _3976;
        2:
            _3983 <= _3977;
        3:
            _3983 <= _3978;
        4:
            _3983 <= _3979;
        5:
            _3983 <= _3980;
        6:
            _3983 <= _3981;
        default:
            _3983 <= _3982;
        endcase
    end
    assign _3974 = _53[6:6];
    assign _3971 = _1361 - _3744;
    assign _3972 = { _8394,
                     _3971 };
    assign _3973 = _3972 < _3577;
    assign _3984 = _3973 ? _3983 : _3974;
    assign _3966 = _3958[7:7];
    assign _3965 = _3958[6:6];
    assign _3964 = _3958[5:5];
    assign _3963 = _3958[4:4];
    assign _3962 = _3958[3:3];
    assign _3961 = _3958[2:2];
    assign _3960 = _3958[1:1];
    assign _3959 = _3958[0:0];
    always @* begin
        case (_3896)
        0:
            _3967 <= _3959;
        1:
            _3967 <= _3960;
        2:
            _3967 <= _3961;
        3:
            _3967 <= _3962;
        4:
            _3967 <= _3963;
        5:
            _3967 <= _3964;
        6:
            _3967 <= _3965;
        default:
            _3967 <= _3966;
        endcase
    end
    assign _3899 = _53[7:7];
    assign _3896 = _1190 - _3744;
    assign _3897 = { _8394,
                     _3896 };
    assign _3898 = _3897 < _3577;
    assign _3968 = _3898 ? _3967 : _3899;
    assign _4081 = { _3968,
                     _3984,
                     _4000,
                     _4016,
                     _4032,
                     _4048,
                     _4064,
                     _4080 };
    assign _3889 = _3776[7:7];
    assign _3888 = _3776[6:6];
    assign _3887 = _3776[5:5];
    assign _3886 = _3776[4:4];
    assign _3885 = _3776[3:3];
    assign _3884 = _3776[2:2];
    assign _3883 = _3776[1:1];
    assign _3882 = _3776[0:0];
    always @* begin
        case (_3878)
        0:
            _3890 <= _3882;
        1:
            _3890 <= _3883;
        2:
            _3890 <= _3884;
        3:
            _3890 <= _3885;
        4:
            _3890 <= _3886;
        5:
            _3890 <= _3887;
        6:
            _3890 <= _3888;
        default:
            _3890 <= _3889;
        endcase
    end
    assign _3881 = _53[0:0];
    assign _3878 = _780 - _3744;
    assign _3879 = { gnd,
                     _3878 };
    assign _3880 = _3879 < _3747;
    assign _3891 = _3880 ? _3890 : _3881;
    assign _3874 = _3776[7:7];
    assign _3873 = _3776[6:6];
    assign _3872 = _3776[5:5];
    assign _3871 = _3776[4:4];
    assign _3870 = _3776[3:3];
    assign _3869 = _3776[2:2];
    assign _3868 = _3776[1:1];
    assign _3867 = _3776[0:0];
    always @* begin
        case (_3863)
        0:
            _3875 <= _3867;
        1:
            _3875 <= _3868;
        2:
            _3875 <= _3869;
        3:
            _3875 <= _3870;
        4:
            _3875 <= _3871;
        5:
            _3875 <= _3872;
        6:
            _3875 <= _3873;
        default:
            _3875 <= _3874;
        endcase
    end
    assign _3866 = _53[1:1];
    assign _3863 = _1054 - _3744;
    assign _3864 = { gnd,
                     _3863 };
    assign _3865 = _3864 < _3747;
    assign _3876 = _3865 ? _3875 : _3866;
    assign _3859 = _3776[7:7];
    assign _3858 = _3776[6:6];
    assign _3857 = _3776[5:5];
    assign _3856 = _3776[4:4];
    assign _3855 = _3776[3:3];
    assign _3854 = _3776[2:2];
    assign _3853 = _3776[1:1];
    assign _3852 = _3776[0:0];
    always @* begin
        case (_3848)
        0:
            _3860 <= _3852;
        1:
            _3860 <= _3853;
        2:
            _3860 <= _3854;
        3:
            _3860 <= _3855;
        4:
            _3860 <= _3856;
        5:
            _3860 <= _3857;
        6:
            _3860 <= _3858;
        default:
            _3860 <= _3859;
        endcase
    end
    assign _3851 = _53[2:2];
    assign _3848 = _8255 - _3744;
    assign _3849 = { gnd,
                     _3848 };
    assign _3850 = _3849 < _3747;
    assign _3861 = _3850 ? _3860 : _3851;
    assign _3844 = _3776[7:7];
    assign _3843 = _3776[6:6];
    assign _3842 = _3776[5:5];
    assign _3841 = _3776[4:4];
    assign _3840 = _3776[3:3];
    assign _3839 = _3776[2:2];
    assign _3838 = _3776[1:1];
    assign _3837 = _3776[0:0];
    always @* begin
        case (_3833)
        0:
            _3845 <= _3837;
        1:
            _3845 <= _3838;
        2:
            _3845 <= _3839;
        3:
            _3845 <= _3840;
        4:
            _3845 <= _3841;
        5:
            _3845 <= _3842;
        6:
            _3845 <= _3843;
        default:
            _3845 <= _3844;
        endcase
    end
    assign _3836 = _53[3:3];
    assign _3833 = _1375 - _3744;
    assign _3834 = { gnd,
                     _3833 };
    assign _3835 = _3834 < _3747;
    assign _3846 = _3835 ? _3845 : _3836;
    assign _3829 = _3776[7:7];
    assign _3828 = _3776[6:6];
    assign _3827 = _3776[5:5];
    assign _3826 = _3776[4:4];
    assign _3825 = _3776[3:3];
    assign _3824 = _3776[2:2];
    assign _3823 = _3776[1:1];
    assign _3822 = _3776[0:0];
    always @* begin
        case (_3818)
        0:
            _3830 <= _3822;
        1:
            _3830 <= _3823;
        2:
            _3830 <= _3824;
        3:
            _3830 <= _3825;
        4:
            _3830 <= _3826;
        5:
            _3830 <= _3827;
        6:
            _3830 <= _3828;
        default:
            _3830 <= _3829;
        endcase
    end
    assign _3821 = _53[4:4];
    assign _3818 = _8462 - _3744;
    assign _3819 = { gnd,
                     _3818 };
    assign _3820 = _3819 < _3747;
    assign _3831 = _3820 ? _3830 : _3821;
    assign _3814 = _3776[7:7];
    assign _3813 = _3776[6:6];
    assign _3812 = _3776[5:5];
    assign _3811 = _3776[4:4];
    assign _3810 = _3776[3:3];
    assign _3809 = _3776[2:2];
    assign _3808 = _3776[1:1];
    assign _3807 = _3776[0:0];
    always @* begin
        case (_3803)
        0:
            _3815 <= _3807;
        1:
            _3815 <= _3808;
        2:
            _3815 <= _3809;
        3:
            _3815 <= _3810;
        4:
            _3815 <= _3811;
        5:
            _3815 <= _3812;
        6:
            _3815 <= _3813;
        default:
            _3815 <= _3814;
        endcase
    end
    assign _3806 = _53[5:5];
    assign _3803 = _1137 - _3744;
    assign _3804 = { gnd,
                     _3803 };
    assign _3805 = _3804 < _3747;
    assign _3816 = _3805 ? _3815 : _3806;
    assign _3799 = _3776[7:7];
    assign _3798 = _3776[6:6];
    assign _3797 = _3776[5:5];
    assign _3796 = _3776[4:4];
    assign _3795 = _3776[3:3];
    assign _3794 = _3776[2:2];
    assign _3793 = _3776[1:1];
    assign _3792 = _3776[0:0];
    always @* begin
        case (_3788)
        0:
            _3800 <= _3792;
        1:
            _3800 <= _3793;
        2:
            _3800 <= _3794;
        3:
            _3800 <= _3795;
        4:
            _3800 <= _3796;
        5:
            _3800 <= _3797;
        6:
            _3800 <= _3798;
        default:
            _3800 <= _3799;
        endcase
    end
    assign _3791 = _53[6:6];
    assign _3788 = _1361 - _3744;
    assign _3789 = { gnd,
                     _3788 };
    assign _3790 = _3789 < _3747;
    assign _3801 = _3790 ? _3800 : _3791;
    assign _3784 = _3776[7:7];
    assign _3783 = _3776[6:6];
    assign _3782 = _3776[5:5];
    assign _3781 = _3776[4:4];
    assign _3780 = _3776[3:3];
    assign _3779 = _3776[2:2];
    assign _3778 = _3776[1:1];
    assign _3777 = _3776[0:0];
    always @* begin
        case (_3745)
        0:
            _3785 <= _3777;
        1:
            _3785 <= _3778;
        2:
            _3785 <= _3779;
        3:
            _3785 <= _3780;
        4:
            _3785 <= _3781;
        5:
            _3785 <= _3782;
        6:
            _3785 <= _3783;
        default:
            _3785 <= _3784;
        endcase
    end
    assign _3749 = _53[7:7];
    assign _3747 = cfg_t2_out_cfg[7:4];
    assign _1900 = _1016[7:0];
    assign _1894 = 7'b1000010;
    assign _1895 = _1009 == _1894;
    assign _1893 = _1003 & _1007;
    assign _1896 = _1893 & _1895;
    assign _1899 = _1896 & _1898;
    assign _1901 = _1899 ? _1900 : cfg_t2_out_cfg;
    assign _37 = _1901;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_out_cfg <= _681;
        else
            cfg_t2_out_cfg <= _37;
    end
    assign _3744 = cfg_t2_out_cfg[2:0];
    assign _3745 = _1190 - _3744;
    assign _3746 = { gnd,
                     _3745 };
    assign _3748 = _3746 < _3747;
    assign _3786 = _3748 ? _3785 : _3749;
    assign _3892 = { _3786,
                     _3801,
                     _3816,
                     _3831,
                     _3846,
                     _3861,
                     _3876,
                     _3891 };
    assign _3738 = _3625[7:7];
    assign _3737 = _3625[6:6];
    assign _3736 = _3625[5:5];
    assign _3735 = _3625[4:4];
    assign _3734 = _3625[3:3];
    assign _3733 = _3625[2:2];
    assign _3732 = _3625[1:1];
    assign _3731 = _3625[0:0];
    always @* begin
        case (_3727)
        0:
            _3739 <= _3731;
        1:
            _3739 <= _3732;
        2:
            _3739 <= _3733;
        3:
            _3739 <= _3734;
        4:
            _3739 <= _3735;
        5:
            _3739 <= _3736;
        6:
            _3739 <= _3737;
        default:
            _3739 <= _3738;
        endcase
    end
    assign _3730 = _53[0:0];
    assign _3727 = _780 - _3617;
    assign _3728 = { gnd,
                     _3727 };
    assign _3729 = _3728 < _3620;
    assign _3740 = _3729 ? _3739 : _3730;
    assign _3723 = _3625[7:7];
    assign _3722 = _3625[6:6];
    assign _3721 = _3625[5:5];
    assign _3720 = _3625[4:4];
    assign _3719 = _3625[3:3];
    assign _3718 = _3625[2:2];
    assign _3717 = _3625[1:1];
    assign _3716 = _3625[0:0];
    always @* begin
        case (_3712)
        0:
            _3724 <= _3716;
        1:
            _3724 <= _3717;
        2:
            _3724 <= _3718;
        3:
            _3724 <= _3719;
        4:
            _3724 <= _3720;
        5:
            _3724 <= _3721;
        6:
            _3724 <= _3722;
        default:
            _3724 <= _3723;
        endcase
    end
    assign _3715 = _53[1:1];
    assign _3712 = _1054 - _3617;
    assign _3713 = { gnd,
                     _3712 };
    assign _3714 = _3713 < _3620;
    assign _3725 = _3714 ? _3724 : _3715;
    assign _3708 = _3625[7:7];
    assign _3707 = _3625[6:6];
    assign _3706 = _3625[5:5];
    assign _3705 = _3625[4:4];
    assign _3704 = _3625[3:3];
    assign _3703 = _3625[2:2];
    assign _3702 = _3625[1:1];
    assign _3701 = _3625[0:0];
    always @* begin
        case (_3697)
        0:
            _3709 <= _3701;
        1:
            _3709 <= _3702;
        2:
            _3709 <= _3703;
        3:
            _3709 <= _3704;
        4:
            _3709 <= _3705;
        5:
            _3709 <= _3706;
        6:
            _3709 <= _3707;
        default:
            _3709 <= _3708;
        endcase
    end
    assign _3700 = _53[2:2];
    assign _3697 = _8255 - _3617;
    assign _3698 = { gnd,
                     _3697 };
    assign _3699 = _3698 < _3620;
    assign _3710 = _3699 ? _3709 : _3700;
    assign _3693 = _3625[7:7];
    assign _3692 = _3625[6:6];
    assign _3691 = _3625[5:5];
    assign _3690 = _3625[4:4];
    assign _3689 = _3625[3:3];
    assign _3688 = _3625[2:2];
    assign _3687 = _3625[1:1];
    assign _3686 = _3625[0:0];
    always @* begin
        case (_3682)
        0:
            _3694 <= _3686;
        1:
            _3694 <= _3687;
        2:
            _3694 <= _3688;
        3:
            _3694 <= _3689;
        4:
            _3694 <= _3690;
        5:
            _3694 <= _3691;
        6:
            _3694 <= _3692;
        default:
            _3694 <= _3693;
        endcase
    end
    assign _3685 = _53[3:3];
    assign _3682 = _1375 - _3617;
    assign _3683 = { gnd,
                     _3682 };
    assign _3684 = _3683 < _3620;
    assign _3695 = _3684 ? _3694 : _3685;
    assign _3678 = _3625[7:7];
    assign _3677 = _3625[6:6];
    assign _3676 = _3625[5:5];
    assign _3675 = _3625[4:4];
    assign _3674 = _3625[3:3];
    assign _3673 = _3625[2:2];
    assign _3672 = _3625[1:1];
    assign _3671 = _3625[0:0];
    always @* begin
        case (_3667)
        0:
            _3679 <= _3671;
        1:
            _3679 <= _3672;
        2:
            _3679 <= _3673;
        3:
            _3679 <= _3674;
        4:
            _3679 <= _3675;
        5:
            _3679 <= _3676;
        6:
            _3679 <= _3677;
        default:
            _3679 <= _3678;
        endcase
    end
    assign _3670 = _53[4:4];
    assign _3667 = _8462 - _3617;
    assign _3668 = { gnd,
                     _3667 };
    assign _3669 = _3668 < _3620;
    assign _3680 = _3669 ? _3679 : _3670;
    assign _3663 = _3625[7:7];
    assign _3662 = _3625[6:6];
    assign _3661 = _3625[5:5];
    assign _3660 = _3625[4:4];
    assign _3659 = _3625[3:3];
    assign _3658 = _3625[2:2];
    assign _3657 = _3625[1:1];
    assign _3656 = _3625[0:0];
    always @* begin
        case (_3652)
        0:
            _3664 <= _3656;
        1:
            _3664 <= _3657;
        2:
            _3664 <= _3658;
        3:
            _3664 <= _3659;
        4:
            _3664 <= _3660;
        5:
            _3664 <= _3661;
        6:
            _3664 <= _3662;
        default:
            _3664 <= _3663;
        endcase
    end
    assign _3655 = _53[5:5];
    assign _3652 = _1137 - _3617;
    assign _3653 = { gnd,
                     _3652 };
    assign _3654 = _3653 < _3620;
    assign _3665 = _3654 ? _3664 : _3655;
    assign _3648 = _3625[7:7];
    assign _3647 = _3625[6:6];
    assign _3646 = _3625[5:5];
    assign _3645 = _3625[4:4];
    assign _3644 = _3625[3:3];
    assign _3643 = _3625[2:2];
    assign _3642 = _3625[1:1];
    assign _3641 = _3625[0:0];
    always @* begin
        case (_3637)
        0:
            _3649 <= _3641;
        1:
            _3649 <= _3642;
        2:
            _3649 <= _3643;
        3:
            _3649 <= _3644;
        4:
            _3649 <= _3645;
        5:
            _3649 <= _3646;
        6:
            _3649 <= _3647;
        default:
            _3649 <= _3648;
        endcase
    end
    assign _3640 = _53[6:6];
    assign _3637 = _1361 - _3617;
    assign _3638 = { gnd,
                     _3637 };
    assign _3639 = _3638 < _3620;
    assign _3650 = _3639 ? _3649 : _3640;
    assign _3633 = _3625[7:7];
    assign _3632 = _3625[6:6];
    assign _3631 = _3625[5:5];
    assign _3630 = _3625[4:4];
    assign _3629 = _3625[3:3];
    assign _3628 = _3625[2:2];
    assign _3627 = _3625[1:1];
    assign _3626 = _3625[0:0];
    always @* begin
        case (_3618)
        0:
            _3634 <= _3626;
        1:
            _3634 <= _3627;
        2:
            _3634 <= _3628;
        3:
            _3634 <= _3629;
        4:
            _3634 <= _3630;
        5:
            _3634 <= _3631;
        6:
            _3634 <= _3632;
        default:
            _3634 <= _3633;
        endcase
    end
    assign _3622 = _53[7:7];
    assign _3620 = cfg_t2_set_cfg[7:4];
    assign _1907 = _1016[7:0];
    assign _1903 = 7'b1000011;
    assign _1904 = _1009 == _1903;
    assign _1902 = _1003 & _1007;
    assign _1905 = _1902 & _1904;
    assign _1906 = _1905 & _1898;
    assign _1908 = _1906 ? _1907 : cfg_t2_set_cfg;
    assign _38 = _1908;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_set_cfg <= _681;
        else
            cfg_t2_set_cfg <= _38;
    end
    assign _3617 = cfg_t2_set_cfg[2:0];
    assign _3618 = _1190 - _3617;
    assign _3619 = { gnd,
                     _3618 };
    assign _3621 = _3619 < _3620;
    assign _3635 = _3621 ? _3634 : _3622;
    assign _3741 = { _3635,
                     _3650,
                     _3665,
                     _3680,
                     _3695,
                     _3710,
                     _3725,
                     _3740 };
    assign _3468 = _3341[7:7];
    assign _3467 = _3341[6:6];
    assign _3466 = _3341[5:5];
    assign _3465 = _3341[4:4];
    assign _3464 = _3341[3:3];
    assign _3463 = _3341[2:2];
    assign _3462 = _3341[1:1];
    assign _3461 = _3341[0:0];
    always @* begin
        case (_3455)
        0:
            _3469 <= _3461;
        1:
            _3469 <= _3462;
        2:
            _3469 <= _3463;
        3:
            _3469 <= _3464;
        4:
            _3469 <= _3465;
        5:
            _3469 <= _3466;
        6:
            _3469 <= _3467;
        default:
            _3469 <= _3468;
        endcase
    end
    assign _3460 = _3321[0:0];
    assign _3458 = { _8394,
                     _2741 };
    assign _3455 = _780 - _2737;
    assign _3456 = { gnd,
                     _3455 };
    assign _3459 = _3456 < _3458;
    assign _3470 = _3459 ? _3469 : _3460;
    assign _3451 = _3341[7:7];
    assign _3450 = _3341[6:6];
    assign _3449 = _3341[5:5];
    assign _3448 = _3341[4:4];
    assign _3447 = _3341[3:3];
    assign _3446 = _3341[2:2];
    assign _3445 = _3341[1:1];
    assign _3444 = _3341[0:0];
    always @* begin
        case (_3438)
        0:
            _3452 <= _3444;
        1:
            _3452 <= _3445;
        2:
            _3452 <= _3446;
        3:
            _3452 <= _3447;
        4:
            _3452 <= _3448;
        5:
            _3452 <= _3449;
        6:
            _3452 <= _3450;
        default:
            _3452 <= _3451;
        endcase
    end
    assign _3443 = _3321[1:1];
    assign _3441 = { _8394,
                     _2741 };
    assign _3438 = _1054 - _2737;
    assign _3439 = { gnd,
                     _3438 };
    assign _3442 = _3439 < _3441;
    assign _3453 = _3442 ? _3452 : _3443;
    assign _3434 = _3341[7:7];
    assign _3433 = _3341[6:6];
    assign _3432 = _3341[5:5];
    assign _3431 = _3341[4:4];
    assign _3430 = _3341[3:3];
    assign _3429 = _3341[2:2];
    assign _3428 = _3341[1:1];
    assign _3427 = _3341[0:0];
    always @* begin
        case (_3421)
        0:
            _3435 <= _3427;
        1:
            _3435 <= _3428;
        2:
            _3435 <= _3429;
        3:
            _3435 <= _3430;
        4:
            _3435 <= _3431;
        5:
            _3435 <= _3432;
        6:
            _3435 <= _3433;
        default:
            _3435 <= _3434;
        endcase
    end
    assign _3426 = _3321[2:2];
    assign _3424 = { _8394,
                     _2741 };
    assign _3421 = _8255 - _2737;
    assign _3422 = { gnd,
                     _3421 };
    assign _3425 = _3422 < _3424;
    assign _3436 = _3425 ? _3435 : _3426;
    assign _3417 = _3341[7:7];
    assign _3416 = _3341[6:6];
    assign _3415 = _3341[5:5];
    assign _3414 = _3341[4:4];
    assign _3413 = _3341[3:3];
    assign _3412 = _3341[2:2];
    assign _3411 = _3341[1:1];
    assign _3410 = _3341[0:0];
    always @* begin
        case (_3404)
        0:
            _3418 <= _3410;
        1:
            _3418 <= _3411;
        2:
            _3418 <= _3412;
        3:
            _3418 <= _3413;
        4:
            _3418 <= _3414;
        5:
            _3418 <= _3415;
        6:
            _3418 <= _3416;
        default:
            _3418 <= _3417;
        endcase
    end
    assign _3409 = _3321[3:3];
    assign _3407 = { _8394,
                     _2741 };
    assign _3404 = _1375 - _2737;
    assign _3405 = { gnd,
                     _3404 };
    assign _3408 = _3405 < _3407;
    assign _3419 = _3408 ? _3418 : _3409;
    assign _3400 = _3341[7:7];
    assign _3399 = _3341[6:6];
    assign _3398 = _3341[5:5];
    assign _3397 = _3341[4:4];
    assign _3396 = _3341[3:3];
    assign _3395 = _3341[2:2];
    assign _3394 = _3341[1:1];
    assign _3393 = _3341[0:0];
    always @* begin
        case (_3387)
        0:
            _3401 <= _3393;
        1:
            _3401 <= _3394;
        2:
            _3401 <= _3395;
        3:
            _3401 <= _3396;
        4:
            _3401 <= _3397;
        5:
            _3401 <= _3398;
        6:
            _3401 <= _3399;
        default:
            _3401 <= _3400;
        endcase
    end
    assign _3392 = _3321[4:4];
    assign _3390 = { _8394,
                     _2741 };
    assign _3387 = _8462 - _2737;
    assign _3388 = { gnd,
                     _3387 };
    assign _3391 = _3388 < _3390;
    assign _3402 = _3391 ? _3401 : _3392;
    assign _3383 = _3341[7:7];
    assign _3382 = _3341[6:6];
    assign _3381 = _3341[5:5];
    assign _3380 = _3341[4:4];
    assign _3379 = _3341[3:3];
    assign _3378 = _3341[2:2];
    assign _3377 = _3341[1:1];
    assign _3376 = _3341[0:0];
    always @* begin
        case (_3370)
        0:
            _3384 <= _3376;
        1:
            _3384 <= _3377;
        2:
            _3384 <= _3378;
        3:
            _3384 <= _3379;
        4:
            _3384 <= _3380;
        5:
            _3384 <= _3381;
        6:
            _3384 <= _3382;
        default:
            _3384 <= _3383;
        endcase
    end
    assign _3375 = _3321[5:5];
    assign _3373 = { _8394,
                     _2741 };
    assign _3370 = _1137 - _2737;
    assign _3371 = { gnd,
                     _3370 };
    assign _3374 = _3371 < _3373;
    assign _3385 = _3374 ? _3384 : _3375;
    assign _3366 = _3341[7:7];
    assign _3365 = _3341[6:6];
    assign _3364 = _3341[5:5];
    assign _3363 = _3341[4:4];
    assign _3362 = _3341[3:3];
    assign _3361 = _3341[2:2];
    assign _3360 = _3341[1:1];
    assign _3359 = _3341[0:0];
    always @* begin
        case (_3353)
        0:
            _3367 <= _3359;
        1:
            _3367 <= _3360;
        2:
            _3367 <= _3361;
        3:
            _3367 <= _3362;
        4:
            _3367 <= _3363;
        5:
            _3367 <= _3364;
        6:
            _3367 <= _3365;
        default:
            _3367 <= _3366;
        endcase
    end
    assign _3358 = _3321[6:6];
    assign _3356 = { _8394,
                     _2741 };
    assign _3353 = _1361 - _2737;
    assign _3354 = { gnd,
                     _3353 };
    assign _3357 = _3354 < _3356;
    assign _3368 = _3357 ? _3367 : _3358;
    assign _3349 = _3341[7:7];
    assign _3348 = _3341[6:6];
    assign _3347 = _3341[5:5];
    assign _3346 = _3341[4:4];
    assign _3345 = _3341[3:3];
    assign _3344 = _3341[2:2];
    assign _3343 = _3341[1:1];
    assign _3336 = _3334[3:2];
    assign _3337 = { _8394,
                     _3336 };
    assign _3332 = _3330[3:1];
    assign _3333 = { _988,
                     _3332 };
    assign _3329 = _3326[0:0];
    assign _3334 = _3329 ? _3333 : _3330;
    assign _3328 = _3326[1:1];
    assign _3338 = _3328 ? _3337 : _3334;
    assign _3325 = { gnd,
                     _2741 };
    assign _3326 = _8462 - _3325;
    assign _3327 = _3326[2:2];
    assign _3340 = _3327 ? _1050 : _3338;
    assign _3341 = { _1050,
                     _3340 };
    assign _3342 = _3341[0:0];
    always @* begin
        case (_2738)
        0:
            _3350 <= _3342;
        1:
            _3350 <= _3343;
        2:
            _3350 <= _3344;
        3:
            _3350 <= _3345;
        4:
            _3350 <= _3346;
        5:
            _3350 <= _3347;
        6:
            _3350 <= _3348;
        default:
            _3350 <= _3349;
        endcase
    end
    assign _3317 = _3197[7:7];
    assign _3316 = _3197[6:6];
    assign _3315 = _3197[5:5];
    assign _3314 = _3197[4:4];
    assign _3313 = _3197[3:3];
    assign _3312 = _3197[2:2];
    assign _3311 = _3197[1:1];
    assign _3310 = _3197[0:0];
    always @* begin
        case (_3306)
        0:
            _3318 <= _3310;
        1:
            _3318 <= _3311;
        2:
            _3318 <= _3312;
        3:
            _3318 <= _3313;
        4:
            _3318 <= _3314;
        5:
            _3318 <= _3315;
        6:
            _3318 <= _3316;
        default:
            _3318 <= _3317;
        endcase
    end
    assign _3309 = _52[0:0];
    assign _3306 = _780 - _2983;
    assign _3307 = { _8394,
                     _3306 };
    assign _3308 = _3307 < _2816;
    assign _3319 = _3308 ? _3318 : _3309;
    assign _3301 = _3197[7:7];
    assign _3300 = _3197[6:6];
    assign _3299 = _3197[5:5];
    assign _3298 = _3197[4:4];
    assign _3297 = _3197[3:3];
    assign _3296 = _3197[2:2];
    assign _3295 = _3197[1:1];
    assign _3294 = _3197[0:0];
    always @* begin
        case (_3290)
        0:
            _3302 <= _3294;
        1:
            _3302 <= _3295;
        2:
            _3302 <= _3296;
        3:
            _3302 <= _3297;
        4:
            _3302 <= _3298;
        5:
            _3302 <= _3299;
        6:
            _3302 <= _3300;
        default:
            _3302 <= _3301;
        endcase
    end
    assign _3293 = _52[1:1];
    assign _3290 = _1054 - _2983;
    assign _3291 = { _8394,
                     _3290 };
    assign _3292 = _3291 < _2816;
    assign _3303 = _3292 ? _3302 : _3293;
    assign _3285 = _3197[7:7];
    assign _3284 = _3197[6:6];
    assign _3283 = _3197[5:5];
    assign _3282 = _3197[4:4];
    assign _3281 = _3197[3:3];
    assign _3280 = _3197[2:2];
    assign _3279 = _3197[1:1];
    assign _3278 = _3197[0:0];
    always @* begin
        case (_3274)
        0:
            _3286 <= _3278;
        1:
            _3286 <= _3279;
        2:
            _3286 <= _3280;
        3:
            _3286 <= _3281;
        4:
            _3286 <= _3282;
        5:
            _3286 <= _3283;
        6:
            _3286 <= _3284;
        default:
            _3286 <= _3285;
        endcase
    end
    assign _3277 = _52[2:2];
    assign _3274 = _8255 - _2983;
    assign _3275 = { _8394,
                     _3274 };
    assign _3276 = _3275 < _2816;
    assign _3287 = _3276 ? _3286 : _3277;
    assign _3269 = _3197[7:7];
    assign _3268 = _3197[6:6];
    assign _3267 = _3197[5:5];
    assign _3266 = _3197[4:4];
    assign _3265 = _3197[3:3];
    assign _3264 = _3197[2:2];
    assign _3263 = _3197[1:1];
    assign _3262 = _3197[0:0];
    always @* begin
        case (_3258)
        0:
            _3270 <= _3262;
        1:
            _3270 <= _3263;
        2:
            _3270 <= _3264;
        3:
            _3270 <= _3265;
        4:
            _3270 <= _3266;
        5:
            _3270 <= _3267;
        6:
            _3270 <= _3268;
        default:
            _3270 <= _3269;
        endcase
    end
    assign _3261 = _52[3:3];
    assign _3258 = _1375 - _2983;
    assign _3259 = { _8394,
                     _3258 };
    assign _3260 = _3259 < _2816;
    assign _3271 = _3260 ? _3270 : _3261;
    assign _3253 = _3197[7:7];
    assign _3252 = _3197[6:6];
    assign _3251 = _3197[5:5];
    assign _3250 = _3197[4:4];
    assign _3249 = _3197[3:3];
    assign _3248 = _3197[2:2];
    assign _3247 = _3197[1:1];
    assign _3246 = _3197[0:0];
    always @* begin
        case (_3242)
        0:
            _3254 <= _3246;
        1:
            _3254 <= _3247;
        2:
            _3254 <= _3248;
        3:
            _3254 <= _3249;
        4:
            _3254 <= _3250;
        5:
            _3254 <= _3251;
        6:
            _3254 <= _3252;
        default:
            _3254 <= _3253;
        endcase
    end
    assign _3245 = _52[4:4];
    assign _3242 = _8462 - _2983;
    assign _3243 = { _8394,
                     _3242 };
    assign _3244 = _3243 < _2816;
    assign _3255 = _3244 ? _3254 : _3245;
    assign _3237 = _3197[7:7];
    assign _3236 = _3197[6:6];
    assign _3235 = _3197[5:5];
    assign _3234 = _3197[4:4];
    assign _3233 = _3197[3:3];
    assign _3232 = _3197[2:2];
    assign _3231 = _3197[1:1];
    assign _3230 = _3197[0:0];
    always @* begin
        case (_3226)
        0:
            _3238 <= _3230;
        1:
            _3238 <= _3231;
        2:
            _3238 <= _3232;
        3:
            _3238 <= _3233;
        4:
            _3238 <= _3234;
        5:
            _3238 <= _3235;
        6:
            _3238 <= _3236;
        default:
            _3238 <= _3237;
        endcase
    end
    assign _3229 = _52[5:5];
    assign _3226 = _1137 - _2983;
    assign _3227 = { _8394,
                     _3226 };
    assign _3228 = _3227 < _2816;
    assign _3239 = _3228 ? _3238 : _3229;
    assign _3221 = _3197[7:7];
    assign _3220 = _3197[6:6];
    assign _3219 = _3197[5:5];
    assign _3218 = _3197[4:4];
    assign _3217 = _3197[3:3];
    assign _3216 = _3197[2:2];
    assign _3215 = _3197[1:1];
    assign _3214 = _3197[0:0];
    always @* begin
        case (_3210)
        0:
            _3222 <= _3214;
        1:
            _3222 <= _3215;
        2:
            _3222 <= _3216;
        3:
            _3222 <= _3217;
        4:
            _3222 <= _3218;
        5:
            _3222 <= _3219;
        6:
            _3222 <= _3220;
        default:
            _3222 <= _3221;
        endcase
    end
    assign _3213 = _52[6:6];
    assign _3210 = _1361 - _2983;
    assign _3211 = { _8394,
                     _3210 };
    assign _3212 = _3211 < _2816;
    assign _3223 = _3212 ? _3222 : _3213;
    assign _3205 = _3197[7:7];
    assign _3204 = _3197[6:6];
    assign _3203 = _3197[5:5];
    assign _3202 = _3197[4:4];
    assign _3201 = _3197[3:3];
    assign _3200 = _3197[2:2];
    assign _3199 = _3197[1:1];
    assign _3198 = _3197[0:0];
    always @* begin
        case (_3135)
        0:
            _3206 <= _3198;
        1:
            _3206 <= _3199;
        2:
            _3206 <= _3200;
        3:
            _3206 <= _3201;
        4:
            _3206 <= _3202;
        5:
            _3206 <= _3203;
        6:
            _3206 <= _3204;
        default:
            _3206 <= _3205;
        endcase
    end
    assign _3138 = _52[7:7];
    assign _3135 = _1190 - _2983;
    assign _3136 = { _8394,
                     _3135 };
    assign _3137 = _3136 < _2816;
    assign _3207 = _3137 ? _3206 : _3138;
    assign _3320 = { _3207,
                     _3223,
                     _3239,
                     _3255,
                     _3271,
                     _3287,
                     _3303,
                     _3319 };
    assign _3128 = _3015[7:7];
    assign _3127 = _3015[6:6];
    assign _3126 = _3015[5:5];
    assign _3125 = _3015[4:4];
    assign _3124 = _3015[3:3];
    assign _3123 = _3015[2:2];
    assign _3122 = _3015[1:1];
    assign _3121 = _3015[0:0];
    always @* begin
        case (_3117)
        0:
            _3129 <= _3121;
        1:
            _3129 <= _3122;
        2:
            _3129 <= _3123;
        3:
            _3129 <= _3124;
        4:
            _3129 <= _3125;
        5:
            _3129 <= _3126;
        6:
            _3129 <= _3127;
        default:
            _3129 <= _3128;
        endcase
    end
    assign _3120 = _52[0:0];
    assign _3117 = _780 - _2983;
    assign _3118 = { gnd,
                     _3117 };
    assign _3119 = _3118 < _2986;
    assign _3130 = _3119 ? _3129 : _3120;
    assign _3113 = _3015[7:7];
    assign _3112 = _3015[6:6];
    assign _3111 = _3015[5:5];
    assign _3110 = _3015[4:4];
    assign _3109 = _3015[3:3];
    assign _3108 = _3015[2:2];
    assign _3107 = _3015[1:1];
    assign _3106 = _3015[0:0];
    always @* begin
        case (_3102)
        0:
            _3114 <= _3106;
        1:
            _3114 <= _3107;
        2:
            _3114 <= _3108;
        3:
            _3114 <= _3109;
        4:
            _3114 <= _3110;
        5:
            _3114 <= _3111;
        6:
            _3114 <= _3112;
        default:
            _3114 <= _3113;
        endcase
    end
    assign _3105 = _52[1:1];
    assign _3102 = _1054 - _2983;
    assign _3103 = { gnd,
                     _3102 };
    assign _3104 = _3103 < _2986;
    assign _3115 = _3104 ? _3114 : _3105;
    assign _3098 = _3015[7:7];
    assign _3097 = _3015[6:6];
    assign _3096 = _3015[5:5];
    assign _3095 = _3015[4:4];
    assign _3094 = _3015[3:3];
    assign _3093 = _3015[2:2];
    assign _3092 = _3015[1:1];
    assign _3091 = _3015[0:0];
    always @* begin
        case (_3087)
        0:
            _3099 <= _3091;
        1:
            _3099 <= _3092;
        2:
            _3099 <= _3093;
        3:
            _3099 <= _3094;
        4:
            _3099 <= _3095;
        5:
            _3099 <= _3096;
        6:
            _3099 <= _3097;
        default:
            _3099 <= _3098;
        endcase
    end
    assign _3090 = _52[2:2];
    assign _3087 = _8255 - _2983;
    assign _3088 = { gnd,
                     _3087 };
    assign _3089 = _3088 < _2986;
    assign _3100 = _3089 ? _3099 : _3090;
    assign _3083 = _3015[7:7];
    assign _3082 = _3015[6:6];
    assign _3081 = _3015[5:5];
    assign _3080 = _3015[4:4];
    assign _3079 = _3015[3:3];
    assign _3078 = _3015[2:2];
    assign _3077 = _3015[1:1];
    assign _3076 = _3015[0:0];
    always @* begin
        case (_3072)
        0:
            _3084 <= _3076;
        1:
            _3084 <= _3077;
        2:
            _3084 <= _3078;
        3:
            _3084 <= _3079;
        4:
            _3084 <= _3080;
        5:
            _3084 <= _3081;
        6:
            _3084 <= _3082;
        default:
            _3084 <= _3083;
        endcase
    end
    assign _3075 = _52[3:3];
    assign _3072 = _1375 - _2983;
    assign _3073 = { gnd,
                     _3072 };
    assign _3074 = _3073 < _2986;
    assign _3085 = _3074 ? _3084 : _3075;
    assign _3068 = _3015[7:7];
    assign _3067 = _3015[6:6];
    assign _3066 = _3015[5:5];
    assign _3065 = _3015[4:4];
    assign _3064 = _3015[3:3];
    assign _3063 = _3015[2:2];
    assign _3062 = _3015[1:1];
    assign _3061 = _3015[0:0];
    always @* begin
        case (_3057)
        0:
            _3069 <= _3061;
        1:
            _3069 <= _3062;
        2:
            _3069 <= _3063;
        3:
            _3069 <= _3064;
        4:
            _3069 <= _3065;
        5:
            _3069 <= _3066;
        6:
            _3069 <= _3067;
        default:
            _3069 <= _3068;
        endcase
    end
    assign _3060 = _52[4:4];
    assign _3057 = _8462 - _2983;
    assign _3058 = { gnd,
                     _3057 };
    assign _3059 = _3058 < _2986;
    assign _3070 = _3059 ? _3069 : _3060;
    assign _3053 = _3015[7:7];
    assign _3052 = _3015[6:6];
    assign _3051 = _3015[5:5];
    assign _3050 = _3015[4:4];
    assign _3049 = _3015[3:3];
    assign _3048 = _3015[2:2];
    assign _3047 = _3015[1:1];
    assign _3046 = _3015[0:0];
    always @* begin
        case (_3042)
        0:
            _3054 <= _3046;
        1:
            _3054 <= _3047;
        2:
            _3054 <= _3048;
        3:
            _3054 <= _3049;
        4:
            _3054 <= _3050;
        5:
            _3054 <= _3051;
        6:
            _3054 <= _3052;
        default:
            _3054 <= _3053;
        endcase
    end
    assign _3045 = _52[5:5];
    assign _3042 = _1137 - _2983;
    assign _3043 = { gnd,
                     _3042 };
    assign _3044 = _3043 < _2986;
    assign _3055 = _3044 ? _3054 : _3045;
    assign _3038 = _3015[7:7];
    assign _3037 = _3015[6:6];
    assign _3036 = _3015[5:5];
    assign _3035 = _3015[4:4];
    assign _3034 = _3015[3:3];
    assign _3033 = _3015[2:2];
    assign _3032 = _3015[1:1];
    assign _3031 = _3015[0:0];
    always @* begin
        case (_3027)
        0:
            _3039 <= _3031;
        1:
            _3039 <= _3032;
        2:
            _3039 <= _3033;
        3:
            _3039 <= _3034;
        4:
            _3039 <= _3035;
        5:
            _3039 <= _3036;
        6:
            _3039 <= _3037;
        default:
            _3039 <= _3038;
        endcase
    end
    assign _3030 = _52[6:6];
    assign _3027 = _1361 - _2983;
    assign _3028 = { gnd,
                     _3027 };
    assign _3029 = _3028 < _2986;
    assign _3040 = _3029 ? _3039 : _3030;
    assign _3023 = _3015[7:7];
    assign _3022 = _3015[6:6];
    assign _3021 = _3015[5:5];
    assign _3020 = _3015[4:4];
    assign _3019 = _3015[3:3];
    assign _3018 = _3015[2:2];
    assign _3017 = _3015[1:1];
    assign _3016 = _3015[0:0];
    always @* begin
        case (_2984)
        0:
            _3024 <= _3016;
        1:
            _3024 <= _3017;
        2:
            _3024 <= _3018;
        3:
            _3024 <= _3019;
        4:
            _3024 <= _3020;
        5:
            _3024 <= _3021;
        6:
            _3024 <= _3022;
        default:
            _3024 <= _3023;
        endcase
    end
    assign _2988 = _52[7:7];
    assign _2986 = cfg_t1_out_cfg[7:4];
    assign _1916 = _1016[7:0];
    assign _1911 = _1009 == _1878;
    assign _1909 = _1003 & _1007;
    assign _1912 = _1909 & _1911;
    assign _1915 = _1912 & _1914;
    assign _1917 = _1915 ? _1916 : cfg_t1_out_cfg;
    assign _39 = _1917;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_out_cfg <= _681;
        else
            cfg_t1_out_cfg <= _39;
    end
    assign _2983 = cfg_t1_out_cfg[2:0];
    assign _2984 = _1190 - _2983;
    assign _2985 = { gnd,
                     _2984 };
    assign _2987 = _2985 < _2986;
    assign _3025 = _2987 ? _3024 : _2988;
    assign _3131 = { _3025,
                     _3040,
                     _3055,
                     _3070,
                     _3085,
                     _3100,
                     _3115,
                     _3130 };
    assign _2977 = _2864[7:7];
    assign _2976 = _2864[6:6];
    assign _2975 = _2864[5:5];
    assign _2974 = _2864[4:4];
    assign _2973 = _2864[3:3];
    assign _2972 = _2864[2:2];
    assign _2971 = _2864[1:1];
    assign _2970 = _2864[0:0];
    always @* begin
        case (_2966)
        0:
            _2978 <= _2970;
        1:
            _2978 <= _2971;
        2:
            _2978 <= _2972;
        3:
            _2978 <= _2973;
        4:
            _2978 <= _2974;
        5:
            _2978 <= _2975;
        6:
            _2978 <= _2976;
        default:
            _2978 <= _2977;
        endcase
    end
    assign _2969 = _52[0:0];
    assign _2966 = _780 - _2856;
    assign _2967 = { gnd,
                     _2966 };
    assign _2968 = _2967 < _2859;
    assign _2979 = _2968 ? _2978 : _2969;
    assign _2962 = _2864[7:7];
    assign _2961 = _2864[6:6];
    assign _2960 = _2864[5:5];
    assign _2959 = _2864[4:4];
    assign _2958 = _2864[3:3];
    assign _2957 = _2864[2:2];
    assign _2956 = _2864[1:1];
    assign _2955 = _2864[0:0];
    always @* begin
        case (_2951)
        0:
            _2963 <= _2955;
        1:
            _2963 <= _2956;
        2:
            _2963 <= _2957;
        3:
            _2963 <= _2958;
        4:
            _2963 <= _2959;
        5:
            _2963 <= _2960;
        6:
            _2963 <= _2961;
        default:
            _2963 <= _2962;
        endcase
    end
    assign _2954 = _52[1:1];
    assign _2951 = _1054 - _2856;
    assign _2952 = { gnd,
                     _2951 };
    assign _2953 = _2952 < _2859;
    assign _2964 = _2953 ? _2963 : _2954;
    assign _2947 = _2864[7:7];
    assign _2946 = _2864[6:6];
    assign _2945 = _2864[5:5];
    assign _2944 = _2864[4:4];
    assign _2943 = _2864[3:3];
    assign _2942 = _2864[2:2];
    assign _2941 = _2864[1:1];
    assign _2940 = _2864[0:0];
    always @* begin
        case (_2936)
        0:
            _2948 <= _2940;
        1:
            _2948 <= _2941;
        2:
            _2948 <= _2942;
        3:
            _2948 <= _2943;
        4:
            _2948 <= _2944;
        5:
            _2948 <= _2945;
        6:
            _2948 <= _2946;
        default:
            _2948 <= _2947;
        endcase
    end
    assign _2939 = _52[2:2];
    assign _2936 = _8255 - _2856;
    assign _2937 = { gnd,
                     _2936 };
    assign _2938 = _2937 < _2859;
    assign _2949 = _2938 ? _2948 : _2939;
    assign _2932 = _2864[7:7];
    assign _2931 = _2864[6:6];
    assign _2930 = _2864[5:5];
    assign _2929 = _2864[4:4];
    assign _2928 = _2864[3:3];
    assign _2927 = _2864[2:2];
    assign _2926 = _2864[1:1];
    assign _2925 = _2864[0:0];
    always @* begin
        case (_2921)
        0:
            _2933 <= _2925;
        1:
            _2933 <= _2926;
        2:
            _2933 <= _2927;
        3:
            _2933 <= _2928;
        4:
            _2933 <= _2929;
        5:
            _2933 <= _2930;
        6:
            _2933 <= _2931;
        default:
            _2933 <= _2932;
        endcase
    end
    assign _2924 = _52[3:3];
    assign _2921 = _1375 - _2856;
    assign _2922 = { gnd,
                     _2921 };
    assign _2923 = _2922 < _2859;
    assign _2934 = _2923 ? _2933 : _2924;
    assign _2917 = _2864[7:7];
    assign _2916 = _2864[6:6];
    assign _2915 = _2864[5:5];
    assign _2914 = _2864[4:4];
    assign _2913 = _2864[3:3];
    assign _2912 = _2864[2:2];
    assign _2911 = _2864[1:1];
    assign _2910 = _2864[0:0];
    always @* begin
        case (_2906)
        0:
            _2918 <= _2910;
        1:
            _2918 <= _2911;
        2:
            _2918 <= _2912;
        3:
            _2918 <= _2913;
        4:
            _2918 <= _2914;
        5:
            _2918 <= _2915;
        6:
            _2918 <= _2916;
        default:
            _2918 <= _2917;
        endcase
    end
    assign _2909 = _52[4:4];
    assign _2906 = _8462 - _2856;
    assign _2907 = { gnd,
                     _2906 };
    assign _2908 = _2907 < _2859;
    assign _2919 = _2908 ? _2918 : _2909;
    assign _2902 = _2864[7:7];
    assign _2901 = _2864[6:6];
    assign _2900 = _2864[5:5];
    assign _2899 = _2864[4:4];
    assign _2898 = _2864[3:3];
    assign _2897 = _2864[2:2];
    assign _2896 = _2864[1:1];
    assign _2895 = _2864[0:0];
    always @* begin
        case (_2891)
        0:
            _2903 <= _2895;
        1:
            _2903 <= _2896;
        2:
            _2903 <= _2897;
        3:
            _2903 <= _2898;
        4:
            _2903 <= _2899;
        5:
            _2903 <= _2900;
        6:
            _2903 <= _2901;
        default:
            _2903 <= _2902;
        endcase
    end
    assign _2894 = _52[5:5];
    assign _2891 = _1137 - _2856;
    assign _2892 = { gnd,
                     _2891 };
    assign _2893 = _2892 < _2859;
    assign _2904 = _2893 ? _2903 : _2894;
    assign _2887 = _2864[7:7];
    assign _2886 = _2864[6:6];
    assign _2885 = _2864[5:5];
    assign _2884 = _2864[4:4];
    assign _2883 = _2864[3:3];
    assign _2882 = _2864[2:2];
    assign _2881 = _2864[1:1];
    assign _2880 = _2864[0:0];
    always @* begin
        case (_2876)
        0:
            _2888 <= _2880;
        1:
            _2888 <= _2881;
        2:
            _2888 <= _2882;
        3:
            _2888 <= _2883;
        4:
            _2888 <= _2884;
        5:
            _2888 <= _2885;
        6:
            _2888 <= _2886;
        default:
            _2888 <= _2887;
        endcase
    end
    assign _2879 = _52[6:6];
    assign _2876 = _1361 - _2856;
    assign _2877 = { gnd,
                     _2876 };
    assign _2878 = _2877 < _2859;
    assign _2889 = _2878 ? _2888 : _2879;
    assign _2872 = _2864[7:7];
    assign _2871 = _2864[6:6];
    assign _2870 = _2864[5:5];
    assign _2869 = _2864[4:4];
    assign _2868 = _2864[3:3];
    assign _2867 = _2864[2:2];
    assign _2866 = _2864[1:1];
    assign _2865 = _2864[0:0];
    always @* begin
        case (_2857)
        0:
            _2873 <= _2865;
        1:
            _2873 <= _2866;
        2:
            _2873 <= _2867;
        3:
            _2873 <= _2868;
        4:
            _2873 <= _2869;
        5:
            _2873 <= _2870;
        6:
            _2873 <= _2871;
        default:
            _2873 <= _2872;
        endcase
    end
    assign _2861 = _52[7:7];
    assign _2859 = cfg_t1_set_cfg[7:4];
    assign _1923 = _1016[7:0];
    assign _1920 = _1009 == _1887;
    assign _1918 = _1003 & _1007;
    assign _1921 = _1918 & _1920;
    assign _1922 = _1921 & _1914;
    assign _1924 = _1922 ? _1923 : cfg_t1_set_cfg;
    assign _40 = _1924;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_set_cfg <= _681;
        else
            cfg_t1_set_cfg <= _40;
    end
    assign _2856 = cfg_t1_set_cfg[2:0];
    assign _2857 = _1190 - _2856;
    assign _2858 = { gnd,
                     _2857 };
    assign _2860 = _2858 < _2859;
    assign _2874 = _2860 ? _2873 : _2861;
    assign _2980 = { _2874,
                     _2889,
                     _2904,
                     _2919,
                     _2934,
                     _2949,
                     _2964,
                     _2979 };
    assign _2707 = _2580[7:7];
    assign _2706 = _2580[6:6];
    assign _2705 = _2580[5:5];
    assign _2704 = _2580[4:4];
    assign _2703 = _2580[3:3];
    assign _2702 = _2580[2:2];
    assign _2701 = _2580[1:1];
    assign _2700 = _2580[0:0];
    always @* begin
        case (_2694)
        0:
            _2708 <= _2700;
        1:
            _2708 <= _2701;
        2:
            _2708 <= _2702;
        3:
            _2708 <= _2703;
        4:
            _2708 <= _2704;
        5:
            _2708 <= _2705;
        6:
            _2708 <= _2706;
        default:
            _2708 <= _2707;
        endcase
    end
    assign _2699 = _2560[0:0];
    assign _2697 = { _8394,
                     _2157 };
    assign _2694 = _780 - _2153;
    assign _2695 = { gnd,
                     _2694 };
    assign _2698 = _2695 < _2697;
    assign _2709 = _2698 ? _2708 : _2699;
    assign _2690 = _2580[7:7];
    assign _2689 = _2580[6:6];
    assign _2688 = _2580[5:5];
    assign _2687 = _2580[4:4];
    assign _2686 = _2580[3:3];
    assign _2685 = _2580[2:2];
    assign _2684 = _2580[1:1];
    assign _2683 = _2580[0:0];
    always @* begin
        case (_2677)
        0:
            _2691 <= _2683;
        1:
            _2691 <= _2684;
        2:
            _2691 <= _2685;
        3:
            _2691 <= _2686;
        4:
            _2691 <= _2687;
        5:
            _2691 <= _2688;
        6:
            _2691 <= _2689;
        default:
            _2691 <= _2690;
        endcase
    end
    assign _2682 = _2560[1:1];
    assign _2680 = { _8394,
                     _2157 };
    assign _2677 = _1054 - _2153;
    assign _2678 = { gnd,
                     _2677 };
    assign _2681 = _2678 < _2680;
    assign _2692 = _2681 ? _2691 : _2682;
    assign _2673 = _2580[7:7];
    assign _2672 = _2580[6:6];
    assign _2671 = _2580[5:5];
    assign _2670 = _2580[4:4];
    assign _2669 = _2580[3:3];
    assign _2668 = _2580[2:2];
    assign _2667 = _2580[1:1];
    assign _2666 = _2580[0:0];
    always @* begin
        case (_2660)
        0:
            _2674 <= _2666;
        1:
            _2674 <= _2667;
        2:
            _2674 <= _2668;
        3:
            _2674 <= _2669;
        4:
            _2674 <= _2670;
        5:
            _2674 <= _2671;
        6:
            _2674 <= _2672;
        default:
            _2674 <= _2673;
        endcase
    end
    assign _2665 = _2560[2:2];
    assign _2663 = { _8394,
                     _2157 };
    assign _2660 = _8255 - _2153;
    assign _2661 = { gnd,
                     _2660 };
    assign _2664 = _2661 < _2663;
    assign _2675 = _2664 ? _2674 : _2665;
    assign _2656 = _2580[7:7];
    assign _2655 = _2580[6:6];
    assign _2654 = _2580[5:5];
    assign _2653 = _2580[4:4];
    assign _2652 = _2580[3:3];
    assign _2651 = _2580[2:2];
    assign _2650 = _2580[1:1];
    assign _2649 = _2580[0:0];
    always @* begin
        case (_2643)
        0:
            _2657 <= _2649;
        1:
            _2657 <= _2650;
        2:
            _2657 <= _2651;
        3:
            _2657 <= _2652;
        4:
            _2657 <= _2653;
        5:
            _2657 <= _2654;
        6:
            _2657 <= _2655;
        default:
            _2657 <= _2656;
        endcase
    end
    assign _2648 = _2560[3:3];
    assign _2646 = { _8394,
                     _2157 };
    assign _2643 = _1375 - _2153;
    assign _2644 = { gnd,
                     _2643 };
    assign _2647 = _2644 < _2646;
    assign _2658 = _2647 ? _2657 : _2648;
    assign _2639 = _2580[7:7];
    assign _2638 = _2580[6:6];
    assign _2637 = _2580[5:5];
    assign _2636 = _2580[4:4];
    assign _2635 = _2580[3:3];
    assign _2634 = _2580[2:2];
    assign _2633 = _2580[1:1];
    assign _2632 = _2580[0:0];
    always @* begin
        case (_2626)
        0:
            _2640 <= _2632;
        1:
            _2640 <= _2633;
        2:
            _2640 <= _2634;
        3:
            _2640 <= _2635;
        4:
            _2640 <= _2636;
        5:
            _2640 <= _2637;
        6:
            _2640 <= _2638;
        default:
            _2640 <= _2639;
        endcase
    end
    assign _2631 = _2560[4:4];
    assign _2629 = { _8394,
                     _2157 };
    assign _2626 = _8462 - _2153;
    assign _2627 = { gnd,
                     _2626 };
    assign _2630 = _2627 < _2629;
    assign _2641 = _2630 ? _2640 : _2631;
    assign _2622 = _2580[7:7];
    assign _2621 = _2580[6:6];
    assign _2620 = _2580[5:5];
    assign _2619 = _2580[4:4];
    assign _2618 = _2580[3:3];
    assign _2617 = _2580[2:2];
    assign _2616 = _2580[1:1];
    assign _2615 = _2580[0:0];
    always @* begin
        case (_2609)
        0:
            _2623 <= _2615;
        1:
            _2623 <= _2616;
        2:
            _2623 <= _2617;
        3:
            _2623 <= _2618;
        4:
            _2623 <= _2619;
        5:
            _2623 <= _2620;
        6:
            _2623 <= _2621;
        default:
            _2623 <= _2622;
        endcase
    end
    assign _2614 = _2560[5:5];
    assign _2612 = { _8394,
                     _2157 };
    assign _2609 = _1137 - _2153;
    assign _2610 = { gnd,
                     _2609 };
    assign _2613 = _2610 < _2612;
    assign _2624 = _2613 ? _2623 : _2614;
    assign _2605 = _2580[7:7];
    assign _2604 = _2580[6:6];
    assign _2603 = _2580[5:5];
    assign _2602 = _2580[4:4];
    assign _2601 = _2580[3:3];
    assign _2600 = _2580[2:2];
    assign _2599 = _2580[1:1];
    assign _2598 = _2580[0:0];
    always @* begin
        case (_2592)
        0:
            _2606 <= _2598;
        1:
            _2606 <= _2599;
        2:
            _2606 <= _2600;
        3:
            _2606 <= _2601;
        4:
            _2606 <= _2602;
        5:
            _2606 <= _2603;
        6:
            _2606 <= _2604;
        default:
            _2606 <= _2605;
        endcase
    end
    assign _2597 = _2560[6:6];
    assign _2595 = { _8394,
                     _2157 };
    assign _2592 = _1361 - _2153;
    assign _2593 = { gnd,
                     _2592 };
    assign _2596 = _2593 < _2595;
    assign _2607 = _2596 ? _2606 : _2597;
    assign _2588 = _2580[7:7];
    assign _2587 = _2580[6:6];
    assign _2586 = _2580[5:5];
    assign _2585 = _2580[4:4];
    assign _2584 = _2580[3:3];
    assign _2583 = _2580[2:2];
    assign _2582 = _2580[1:1];
    assign _2575 = _2573[3:2];
    assign _2576 = { _8394,
                     _2575 };
    assign _2571 = _2569[3:1];
    assign _2572 = { _988,
                     _2571 };
    assign _2569 = _238[12:9];
    assign _2568 = _2565[0:0];
    assign _2573 = _2568 ? _2572 : _2569;
    assign _2567 = _2565[1:1];
    assign _2577 = _2567 ? _2576 : _2573;
    assign _2564 = { gnd,
                     _2157 };
    assign _2565 = _8462 - _2564;
    assign _2566 = _2565[2:2];
    assign _2579 = _2566 ? _1050 : _2577;
    assign _2580 = { _1050,
                     _2579 };
    assign _2581 = _2580[0:0];
    always @* begin
        case (_2154)
        0:
            _2589 <= _2581;
        1:
            _2589 <= _2582;
        2:
            _2589 <= _2583;
        3:
            _2589 <= _2584;
        4:
            _2589 <= _2585;
        5:
            _2589 <= _2586;
        6:
            _2589 <= _2587;
        default:
            _2589 <= _2588;
        endcase
    end
    assign _2556 = _1452[7:7];
    assign _2555 = _1452[6:6];
    assign _2554 = _1452[5:5];
    assign _2553 = _1452[4:4];
    assign _2552 = _1452[3:3];
    assign _2551 = _1452[2:2];
    assign _2550 = _1452[1:1];
    assign _2549 = _1452[0:0];
    always @* begin
        case (_2545)
        0:
            _2557 <= _2549;
        1:
            _2557 <= _2550;
        2:
            _2557 <= _2551;
        3:
            _2557 <= _2552;
        4:
            _2557 <= _2553;
        5:
            _2557 <= _2554;
        6:
            _2557 <= _2555;
        default:
            _2557 <= _2556;
        endcase
    end
    assign _2548 = pin_out[0:0];
    assign _2545 = _780 - _2308;
    assign _2546 = { _8394,
                     _2545 };
    assign _2547 = _2546 < _1261;
    assign _2558 = _2547 ? _2557 : _2548;
    assign _2540 = _1452[7:7];
    assign _2539 = _1452[6:6];
    assign _2538 = _1452[5:5];
    assign _2537 = _1452[4:4];
    assign _2536 = _1452[3:3];
    assign _2535 = _1452[2:2];
    assign _2534 = _1452[1:1];
    assign _2533 = _1452[0:0];
    always @* begin
        case (_2529)
        0:
            _2541 <= _2533;
        1:
            _2541 <= _2534;
        2:
            _2541 <= _2535;
        3:
            _2541 <= _2536;
        4:
            _2541 <= _2537;
        5:
            _2541 <= _2538;
        6:
            _2541 <= _2539;
        default:
            _2541 <= _2540;
        endcase
    end
    assign _2532 = pin_out[1:1];
    assign _2529 = _1054 - _2308;
    assign _2530 = { _8394,
                     _2529 };
    assign _2531 = _2530 < _1261;
    assign _2542 = _2531 ? _2541 : _2532;
    assign _2524 = _1452[7:7];
    assign _2523 = _1452[6:6];
    assign _2522 = _1452[5:5];
    assign _2521 = _1452[4:4];
    assign _2520 = _1452[3:3];
    assign _2519 = _1452[2:2];
    assign _2518 = _1452[1:1];
    assign _2517 = _1452[0:0];
    always @* begin
        case (_2513)
        0:
            _2525 <= _2517;
        1:
            _2525 <= _2518;
        2:
            _2525 <= _2519;
        3:
            _2525 <= _2520;
        4:
            _2525 <= _2521;
        5:
            _2525 <= _2522;
        6:
            _2525 <= _2523;
        default:
            _2525 <= _2524;
        endcase
    end
    assign _2516 = pin_out[2:2];
    assign _2513 = _8255 - _2308;
    assign _2514 = { _8394,
                     _2513 };
    assign _2515 = _2514 < _1261;
    assign _2526 = _2515 ? _2525 : _2516;
    assign _2508 = _1452[7:7];
    assign _2507 = _1452[6:6];
    assign _2506 = _1452[5:5];
    assign _2505 = _1452[4:4];
    assign _2504 = _1452[3:3];
    assign _2503 = _1452[2:2];
    assign _2502 = _1452[1:1];
    assign _2501 = _1452[0:0];
    always @* begin
        case (_2497)
        0:
            _2509 <= _2501;
        1:
            _2509 <= _2502;
        2:
            _2509 <= _2503;
        3:
            _2509 <= _2504;
        4:
            _2509 <= _2505;
        5:
            _2509 <= _2506;
        6:
            _2509 <= _2507;
        default:
            _2509 <= _2508;
        endcase
    end
    assign _2500 = pin_out[3:3];
    assign _2497 = _1375 - _2308;
    assign _2498 = { _8394,
                     _2497 };
    assign _2499 = _2498 < _1261;
    assign _2510 = _2499 ? _2509 : _2500;
    assign _2492 = _1452[7:7];
    assign _2491 = _1452[6:6];
    assign _2490 = _1452[5:5];
    assign _2489 = _1452[4:4];
    assign _2488 = _1452[3:3];
    assign _2487 = _1452[2:2];
    assign _2486 = _1452[1:1];
    assign _2485 = _1452[0:0];
    always @* begin
        case (_2481)
        0:
            _2493 <= _2485;
        1:
            _2493 <= _2486;
        2:
            _2493 <= _2487;
        3:
            _2493 <= _2488;
        4:
            _2493 <= _2489;
        5:
            _2493 <= _2490;
        6:
            _2493 <= _2491;
        default:
            _2493 <= _2492;
        endcase
    end
    assign _2484 = pin_out[4:4];
    assign _2481 = _8462 - _2308;
    assign _2482 = { _8394,
                     _2481 };
    assign _2483 = _2482 < _1261;
    assign _2494 = _2483 ? _2493 : _2484;
    assign _2476 = _1452[7:7];
    assign _2475 = _1452[6:6];
    assign _2474 = _1452[5:5];
    assign _2473 = _1452[4:4];
    assign _2472 = _1452[3:3];
    assign _2471 = _1452[2:2];
    assign _2470 = _1452[1:1];
    assign _2469 = _1452[0:0];
    always @* begin
        case (_2465)
        0:
            _2477 <= _2469;
        1:
            _2477 <= _2470;
        2:
            _2477 <= _2471;
        3:
            _2477 <= _2472;
        4:
            _2477 <= _2473;
        5:
            _2477 <= _2474;
        6:
            _2477 <= _2475;
        default:
            _2477 <= _2476;
        endcase
    end
    assign _2468 = pin_out[5:5];
    assign _2465 = _1137 - _2308;
    assign _2466 = { _8394,
                     _2465 };
    assign _2467 = _2466 < _1261;
    assign _2478 = _2467 ? _2477 : _2468;
    assign _2460 = _1452[7:7];
    assign _2459 = _1452[6:6];
    assign _2458 = _1452[5:5];
    assign _2457 = _1452[4:4];
    assign _2456 = _1452[3:3];
    assign _2455 = _1452[2:2];
    assign _2454 = _1452[1:1];
    assign _2453 = _1452[0:0];
    always @* begin
        case (_2449)
        0:
            _2461 <= _2453;
        1:
            _2461 <= _2454;
        2:
            _2461 <= _2455;
        3:
            _2461 <= _2456;
        4:
            _2461 <= _2457;
        5:
            _2461 <= _2458;
        6:
            _2461 <= _2459;
        default:
            _2461 <= _2460;
        endcase
    end
    assign _2452 = pin_out[6:6];
    assign _2449 = _1361 - _2308;
    assign _2450 = { _8394,
                     _2449 };
    assign _2451 = _2450 < _1261;
    assign _2462 = _2451 ? _2461 : _2452;
    assign _2444 = _1452[7:7];
    assign _2443 = _1452[6:6];
    assign _2442 = _1452[5:5];
    assign _2441 = _1452[4:4];
    assign _2440 = _1452[3:3];
    assign _2439 = _1452[2:2];
    assign _2438 = _1452[1:1];
    assign _1448 = _1446[31:16];
    assign _1449 = { _423,
                     _1448 };
    assign _1444 = _1442[31:8];
    assign _1445 = { _942,
                     _1444 };
    assign _1440 = _1438[31:4];
    assign _1441 = { _1050,
                     _1440 };
    assign _1436 = _1434[31:2];
    assign _1437 = { _8394,
                     _1436 };
    assign _1432 = _1430[31:1];
    assign _1433 = { _988,
                     _1432 };
    assign _1430 = { _423,
                     t0_osr };
    assign _1428 = _1423[0:0];
    assign _1434 = _1428 ? _1433 : _1430;
    assign _1427 = _1423[1:1];
    assign _1438 = _1427 ? _1437 : _1434;
    assign _1426 = _1423[2:2];
    assign _1442 = _1426 ? _1441 : _1438;
    assign _1425 = _1423[3:3];
    assign _1446 = _1425 ? _1445 : _1442;
    assign _1422 = 5'b10000;
    assign _1423 = _1422 - _1261;
    assign _1424 = _1423[4:4];
    assign _1450 = _1424 ? _1449 : _1446;
    assign _1451 = _1450[15:0];
    assign _2118 = _2117[15:0];
    assign _2120 = { _2118,
                     _423 };
    assign _2114 = _2113[23:0];
    assign _2116 = { _2114,
                     _942 };
    assign _2110 = _2109[27:0];
    assign _2112 = { _2110,
                     _1050 };
    assign _2106 = _2105[29:0];
    assign _2108 = { _2106,
                     _8394 };
    assign _2102 = _2101[30:0];
    assign _2104 = { _2102,
                     _988 };
    assign _2101 = { _423,
                     t0_osr };
    assign _2099 = _1261[0:0];
    assign _2105 = _2099 ? _2104 : _2101;
    assign _2098 = _1261[1:1];
    assign _2109 = _2098 ? _2108 : _2105;
    assign _2097 = _1261[2:2];
    assign _2113 = _2097 ? _2112 : _2109;
    assign _2096 = _1261[3:3];
    assign _2117 = _2096 ? _2116 : _2113;
    assign _2095 = _1261[4:4];
    assign _2121 = _2095 ? _2120 : _2117;
    assign _2122 = _2121[15:0];
    assign _2091 = _2089[31:16];
    assign _2092 = { _423,
                     _2091 };
    assign _2087 = _2085[31:8];
    assign _2088 = { _942,
                     _2087 };
    assign _2083 = _2081[31:4];
    assign _2084 = { _1050,
                     _2083 };
    assign _2079 = _2077[31:2];
    assign _2080 = { _8394,
                     _2079 };
    assign _2075 = _2073[31:1];
    assign _2076 = { _988,
                     _2075 };
    assign _2073 = { _423,
                     t0_osr };
    assign _2071 = _1261[0:0];
    assign _2077 = _2071 ? _2076 : _2073;
    assign _2070 = _1261[1:1];
    assign _2081 = _2070 ? _2080 : _2077;
    assign _2069 = _1261[2:2];
    assign _2085 = _2069 ? _2084 : _2081;
    assign _2068 = _1261[3:3];
    assign _2089 = _2068 ? _2088 : _2085;
    assign _2067 = _1261[4:4];
    assign _2093 = _2067 ? _2092 : _2089;
    assign _2094 = _2093[15:0];
    assign _2123 = _1389 ? _2122 : _2094;
    assign _2124 = _1982 ? _2041 : _2123;
    assign _2065 = _1225 ? _2041 : _2042;
    assign _2046 = _1352 == _8462;
    assign _2062 = _2046 ? _2061 : _2042;
    assign _2063 = _1358 ? _2062 : _2042;
    assign _2045 = _1053 == _1137;
    assign _2064 = _2045 ? _2063 : _2042;
    assign _2044 = _1053 == _8462;
    assign _2066 = _2044 ? _2065 : _2064;
    assign _2043 = _1053 == _1375;
    assign _2125 = _2043 ? _2124 : _2066;
    assign _2038 = t0_tx_wr == _1278;
    assign _2039 = _1945 & _2038;
    always @(posedge _259) begin
        if (_257)
            t0_tx_mem_3 <= _423;
        else
            if (_2039)
                t0_tx_mem_3 <= _2016;
    end
    assign _2032 = t0_tx_wr == _345;
    assign _2033 = _1945 & _2032;
    always @(posedge _259) begin
        if (_257)
            t0_tx_mem_2 <= _423;
        else
            if (_2033)
                t0_tx_mem_2 <= _2016;
    end
    assign _2026 = t0_tx_wr == _342;
    assign _2027 = _1945 & _2026;
    always @(posedge _259) begin
        if (_257)
            t0_tx_mem_1 <= _423;
        else
            if (_2027)
                t0_tx_mem_1 <= _2016;
    end
    assign _1950 = t0_tx_wr + _342;
    assign _1951 = _1945 ? _1950 : t0_tx_wr;
    assign _41 = _1951;
    always @(posedge _259) begin
        if (_257)
            t0_tx_wr <= _8394;
        else
            t0_tx_wr <= _41;
    end
    assign _2020 = t0_tx_wr == _8394;
    assign _2021 = _1945 & _2020;
    assign _2016 = _1928 ? _198 : _1016;
    always @(posedge _259) begin
        if (_257)
            t0_tx_mem_0 <= _423;
        else
            if (_2021)
                t0_tx_mem_0 <= _2016;
    end
    assign _1958 = t0_tx_rd + _342;
    assign _1959 = _1953 ? _1958 : t0_tx_rd;
    assign _42 = _1959;
    always @(posedge _259) begin
        if (_257)
            t0_tx_rd <= _8394;
        else
            t0_tx_rd <= _42;
    end
    always @* begin
        case (t0_tx_rd)
        0:
            _2041 <= t0_tx_mem_0;
        1:
            _2041 <= t0_tx_mem_1;
        2:
            _2041 <= t0_tx_mem_2;
        default:
            _2041 <= t0_tx_mem_3;
        endcase
    end
    assign _1952 = ~ _1228;
    assign _1964 = ~ _1228;
    assign _1961 = _1053 == _8462;
    assign _1962 = _1052 & _1961;
    assign _1963 = _1962 & _1225;
    assign _1965 = _1963 & _1964;
    assign _1983 = _1965 | _1982;
    assign _1986 = _1983 | _1985;
    assign _43 = _1986;
    assign _1953 = _43 & _1952;
    assign _1991 = { _8394,
                     _1953 };
    assign _1943 = t0_tx_level == _8462;
    assign _1944 = ~ _1943;
    assign _1937 = _1925 == _8394;
    assign _1935 = _867 == _342;
    assign _1938 = _1935 & _1937;
    assign _1939 = ~ _1938;
    assign _1930 = 7'b1001000;
    assign _1931 = _1009 == _1930;
    assign _1929 = _1003 & _1007;
    assign _1932 = _1929 & _1931;
    assign _1933 = _1932 & _1014;
    assign _1940 = _1933 & _1939;
    assign _1927 = _1925 == _8394;
    assign _1928 = _251 & _1927;
    assign _1941 = _1928 | _1940;
    assign _1945 = _1941 & _1944;
    assign _1988 = { _8394,
                     _1945 };
    assign _1989 = t0_tx_level + _1988;
    assign _1992 = _1989 - _1991;
    assign _44 = _1992;
    always @(posedge _259) begin
        if (_257)
            t0_tx_level <= _780;
        else
            t0_tx_level <= _44;
    end
    assign _1228 = t0_tx_level == _780;
    assign _1981 = ~ _1228;
    assign _1975 = _1973[4:0];
    assign _1972 = { gnd,
                     _1261 };
    assign _1971 = { gnd,
                     t0_osr_count };
    assign _1973 = _1971 + _1972;
    assign _1970 = 6'b010000;
    assign _1974 = _1970 < _1973;
    assign _1977 = _1974 ? _1422 : _1975;
    assign _1978 = _1977 < cfg_t0_threshold;
    assign _1979 = ~ _1978;
    assign _1967 = _1053 == _1375;
    assign _1968 = _1271 & _1967;
    assign _1969 = _1968 & _1239;
    assign _1980 = _1969 & _1979;
    assign _1982 = _1980 & _1981;
    assign _2010 = _1982 ? _1656 : _1977;
    assign _2007 = _1225 ? _1656 : _1994;
    assign _2001 = _1352 == _8462;
    assign _2003 = _2001 ? _1656 : _1994;
    assign _2004 = _1358 ? _2003 : _1994;
    assign _1999 = _1053 == _1137;
    assign _2005 = _1999 ? _2004 : _1994;
    assign _1998 = _1053 == _8462;
    assign _2008 = _1998 ? _2007 : _2005;
    assign _1996 = _1053 == _1375;
    assign _2011 = _1996 ? _2010 : _2008;
    assign _1994 = _1985 ? _1656 : t0_osr_count;
    assign _2012 = _1271 ? _2011 : _1994;
    assign _2013 = _1048 ? t0_osr_count : _2012;
    assign _2014 = _1042 ? t0_osr_count : _2013;
    assign _2015 = _1036 ? cfg_t0_threshold : _2014;
    assign _45 = _2015;
    assign _46 = _45;
    always @(posedge _259) begin
        if (_257)
            t0_osr_count <= _1656;
        else
            t0_osr_count <= _46;
    end
    assign _1244 = t0_osr_count < cfg_t0_threshold;
    assign _1245 = ~ _1244;
    assign _1239 = cfg_t0_shift[2:2];
    assign _1238 = _1053 == _1375;
    assign _1240 = _1238 & _1239;
    assign _1246 = _1240 & _1245;
    assign _1984 = _1052 & _1246;
    assign _1985 = _1984 & _1981;
    assign _2042 = _1985 ? _2041 : t0_osr;
    assign _2126 = _1271 ? _2125 : _2042;
    assign _2127 = _1048 ? t0_osr : _2126;
    assign _2128 = _1042 ? t0_osr : _2127;
    assign _2130 = _1036 ? _423 : _2128;
    assign _47 = _2130;
    assign _48 = _47;
    always @(posedge _259) begin
        if (_257)
            t0_osr <= _423;
        else
            t0_osr <= _48;
    end
    assign _1421 = t0_osr & _1420;
    assign _1389 = cfg_t0_shift[0:0];
    assign _1452 = _1389 ? _1451 : _1421;
    assign _2437 = _1452[0:0];
    always @* begin
        case (_2433)
        0:
            _2445 <= _2437;
        1:
            _2445 <= _2438;
        2:
            _2445 <= _2439;
        3:
            _2445 <= _2440;
        4:
            _2445 <= _2441;
        5:
            _2445 <= _2442;
        6:
            _2445 <= _2443;
        default:
            _2445 <= _2444;
        endcase
    end
    assign _2436 = pin_out[7:7];
    assign _2433 = _1190 - _2308;
    assign _2434 = { _8394,
                     _2433 };
    assign _2435 = _2434 < _1261;
    assign _2446 = _2435 ? _2445 : _2436;
    assign _2559 = { _2446,
                     _2462,
                     _2478,
                     _2494,
                     _2510,
                     _2526,
                     _2542,
                     _2558 };
    assign _2426 = _2061[7:7];
    assign _2425 = _2061[6:6];
    assign _2424 = _2061[5:5];
    assign _2423 = _2061[4:4];
    assign _2422 = _2061[3:3];
    assign _2421 = _2061[2:2];
    assign _2420 = _2061[1:1];
    assign _2419 = _2061[0:0];
    always @* begin
        case (_2415)
        0:
            _2427 <= _2419;
        1:
            _2427 <= _2420;
        2:
            _2427 <= _2421;
        3:
            _2427 <= _2422;
        4:
            _2427 <= _2423;
        5:
            _2427 <= _2424;
        6:
            _2427 <= _2425;
        default:
            _2427 <= _2426;
        endcase
    end
    assign _2418 = pin_out[0:0];
    assign _2415 = _780 - _2308;
    assign _2416 = { gnd,
                     _2415 };
    assign _2417 = _2416 < _2311;
    assign _2428 = _2417 ? _2427 : _2418;
    assign _2411 = _2061[7:7];
    assign _2410 = _2061[6:6];
    assign _2409 = _2061[5:5];
    assign _2408 = _2061[4:4];
    assign _2407 = _2061[3:3];
    assign _2406 = _2061[2:2];
    assign _2405 = _2061[1:1];
    assign _2404 = _2061[0:0];
    always @* begin
        case (_2400)
        0:
            _2412 <= _2404;
        1:
            _2412 <= _2405;
        2:
            _2412 <= _2406;
        3:
            _2412 <= _2407;
        4:
            _2412 <= _2408;
        5:
            _2412 <= _2409;
        6:
            _2412 <= _2410;
        default:
            _2412 <= _2411;
        endcase
    end
    assign _2403 = pin_out[1:1];
    assign _2400 = _1054 - _2308;
    assign _2401 = { gnd,
                     _2400 };
    assign _2402 = _2401 < _2311;
    assign _2413 = _2402 ? _2412 : _2403;
    assign _2396 = _2061[7:7];
    assign _2395 = _2061[6:6];
    assign _2394 = _2061[5:5];
    assign _2393 = _2061[4:4];
    assign _2392 = _2061[3:3];
    assign _2391 = _2061[2:2];
    assign _2390 = _2061[1:1];
    assign _2389 = _2061[0:0];
    always @* begin
        case (_2385)
        0:
            _2397 <= _2389;
        1:
            _2397 <= _2390;
        2:
            _2397 <= _2391;
        3:
            _2397 <= _2392;
        4:
            _2397 <= _2393;
        5:
            _2397 <= _2394;
        6:
            _2397 <= _2395;
        default:
            _2397 <= _2396;
        endcase
    end
    assign _2388 = pin_out[2:2];
    assign _2385 = _8255 - _2308;
    assign _2386 = { gnd,
                     _2385 };
    assign _2387 = _2386 < _2311;
    assign _2398 = _2387 ? _2397 : _2388;
    assign _2381 = _2061[7:7];
    assign _2380 = _2061[6:6];
    assign _2379 = _2061[5:5];
    assign _2378 = _2061[4:4];
    assign _2377 = _2061[3:3];
    assign _2376 = _2061[2:2];
    assign _2375 = _2061[1:1];
    assign _2374 = _2061[0:0];
    always @* begin
        case (_2370)
        0:
            _2382 <= _2374;
        1:
            _2382 <= _2375;
        2:
            _2382 <= _2376;
        3:
            _2382 <= _2377;
        4:
            _2382 <= _2378;
        5:
            _2382 <= _2379;
        6:
            _2382 <= _2380;
        default:
            _2382 <= _2381;
        endcase
    end
    assign _2373 = pin_out[3:3];
    assign _2370 = _1375 - _2308;
    assign _2371 = { gnd,
                     _2370 };
    assign _2372 = _2371 < _2311;
    assign _2383 = _2372 ? _2382 : _2373;
    assign _2366 = _2061[7:7];
    assign _2365 = _2061[6:6];
    assign _2364 = _2061[5:5];
    assign _2363 = _2061[4:4];
    assign _2362 = _2061[3:3];
    assign _2361 = _2061[2:2];
    assign _2360 = _2061[1:1];
    assign _2359 = _2061[0:0];
    always @* begin
        case (_2355)
        0:
            _2367 <= _2359;
        1:
            _2367 <= _2360;
        2:
            _2367 <= _2361;
        3:
            _2367 <= _2362;
        4:
            _2367 <= _2363;
        5:
            _2367 <= _2364;
        6:
            _2367 <= _2365;
        default:
            _2367 <= _2366;
        endcase
    end
    assign _2358 = pin_out[4:4];
    assign _2355 = _8462 - _2308;
    assign _2356 = { gnd,
                     _2355 };
    assign _2357 = _2356 < _2311;
    assign _2368 = _2357 ? _2367 : _2358;
    assign _2351 = _2061[7:7];
    assign _2350 = _2061[6:6];
    assign _2349 = _2061[5:5];
    assign _2348 = _2061[4:4];
    assign _2347 = _2061[3:3];
    assign _2346 = _2061[2:2];
    assign _2345 = _2061[1:1];
    assign _2344 = _2061[0:0];
    always @* begin
        case (_2340)
        0:
            _2352 <= _2344;
        1:
            _2352 <= _2345;
        2:
            _2352 <= _2346;
        3:
            _2352 <= _2347;
        4:
            _2352 <= _2348;
        5:
            _2352 <= _2349;
        6:
            _2352 <= _2350;
        default:
            _2352 <= _2351;
        endcase
    end
    assign _2343 = pin_out[5:5];
    assign _2340 = _1137 - _2308;
    assign _2341 = { gnd,
                     _2340 };
    assign _2342 = _2341 < _2311;
    assign _2353 = _2342 ? _2352 : _2343;
    assign _2336 = _2061[7:7];
    assign _2335 = _2061[6:6];
    assign _2334 = _2061[5:5];
    assign _2333 = _2061[4:4];
    assign _2332 = _2061[3:3];
    assign _2331 = _2061[2:2];
    assign _2330 = _2061[1:1];
    assign _2329 = _2061[0:0];
    always @* begin
        case (_2325)
        0:
            _2337 <= _2329;
        1:
            _2337 <= _2330;
        2:
            _2337 <= _2331;
        3:
            _2337 <= _2332;
        4:
            _2337 <= _2333;
        5:
            _2337 <= _2334;
        6:
            _2337 <= _2335;
        default:
            _2337 <= _2336;
        endcase
    end
    assign _2328 = pin_out[6:6];
    assign _2325 = _1361 - _2308;
    assign _2326 = { gnd,
                     _2325 };
    assign _2327 = _2326 < _2311;
    assign _2338 = _2327 ? _2337 : _2328;
    assign _2321 = _2061[7:7];
    assign _2320 = _2061[6:6];
    assign _2319 = _2061[5:5];
    assign _2318 = _2061[4:4];
    assign _2317 = _2061[3:3];
    assign _2316 = _2061[2:2];
    assign _2315 = _2061[1:1];
    assign _2314 = _2061[0:0];
    always @* begin
        case (_2309)
        0:
            _2322 <= _2314;
        1:
            _2322 <= _2315;
        2:
            _2322 <= _2316;
        3:
            _2322 <= _2317;
        4:
            _2322 <= _2318;
        5:
            _2322 <= _2319;
        6:
            _2322 <= _2320;
        default:
            _2322 <= _2321;
        endcase
    end
    assign _2313 = pin_out[7:7];
    assign _2311 = cfg_t0_out_cfg[7:4];
    assign _2136 = _1016[7:0];
    assign _2133 = _1009 == _1894;
    assign _2131 = _1003 & _1007;
    assign _2134 = _2131 & _2133;
    assign _2135 = _2134 & _1014;
    assign _2137 = _2135 ? _2136 : cfg_t0_out_cfg;
    assign _49 = _2137;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_out_cfg <= _681;
        else
            cfg_t0_out_cfg <= _49;
    end
    assign _2308 = cfg_t0_out_cfg[2:0];
    assign _2309 = _1190 - _2308;
    assign _2310 = { gnd,
                     _2309 };
    assign _2312 = _2310 < _2311;
    assign _2323 = _2312 ? _2322 : _2313;
    assign _2429 = { _2323,
                     _2338,
                     _2353,
                     _2368,
                     _2383,
                     _2398,
                     _2413,
                     _2428 };
    assign _2302 = _2189[7:7];
    assign _2301 = _2189[6:6];
    assign _2300 = _2189[5:5];
    assign _2299 = _2189[4:4];
    assign _2298 = _2189[3:3];
    assign _2297 = _2189[2:2];
    assign _2296 = _2189[1:1];
    assign _2295 = _2189[0:0];
    always @* begin
        case (_2291)
        0:
            _2303 <= _2295;
        1:
            _2303 <= _2296;
        2:
            _2303 <= _2297;
        3:
            _2303 <= _2298;
        4:
            _2303 <= _2299;
        5:
            _2303 <= _2300;
        6:
            _2303 <= _2301;
        default:
            _2303 <= _2302;
        endcase
    end
    assign _2294 = pin_out[0:0];
    assign _2291 = _780 - _2181;
    assign _2292 = { gnd,
                     _2291 };
    assign _2293 = _2292 < _2184;
    assign _2304 = _2293 ? _2303 : _2294;
    assign _2287 = _2189[7:7];
    assign _2286 = _2189[6:6];
    assign _2285 = _2189[5:5];
    assign _2284 = _2189[4:4];
    assign _2283 = _2189[3:3];
    assign _2282 = _2189[2:2];
    assign _2281 = _2189[1:1];
    assign _2280 = _2189[0:0];
    always @* begin
        case (_2276)
        0:
            _2288 <= _2280;
        1:
            _2288 <= _2281;
        2:
            _2288 <= _2282;
        3:
            _2288 <= _2283;
        4:
            _2288 <= _2284;
        5:
            _2288 <= _2285;
        6:
            _2288 <= _2286;
        default:
            _2288 <= _2287;
        endcase
    end
    assign _2279 = pin_out[1:1];
    assign _2276 = _1054 - _2181;
    assign _2277 = { gnd,
                     _2276 };
    assign _2278 = _2277 < _2184;
    assign _2289 = _2278 ? _2288 : _2279;
    assign _2272 = _2189[7:7];
    assign _2271 = _2189[6:6];
    assign _2270 = _2189[5:5];
    assign _2269 = _2189[4:4];
    assign _2268 = _2189[3:3];
    assign _2267 = _2189[2:2];
    assign _2266 = _2189[1:1];
    assign _2265 = _2189[0:0];
    always @* begin
        case (_2261)
        0:
            _2273 <= _2265;
        1:
            _2273 <= _2266;
        2:
            _2273 <= _2267;
        3:
            _2273 <= _2268;
        4:
            _2273 <= _2269;
        5:
            _2273 <= _2270;
        6:
            _2273 <= _2271;
        default:
            _2273 <= _2272;
        endcase
    end
    assign _2264 = pin_out[2:2];
    assign _2261 = _8255 - _2181;
    assign _2262 = { gnd,
                     _2261 };
    assign _2263 = _2262 < _2184;
    assign _2274 = _2263 ? _2273 : _2264;
    assign _2257 = _2189[7:7];
    assign _2256 = _2189[6:6];
    assign _2255 = _2189[5:5];
    assign _2254 = _2189[4:4];
    assign _2253 = _2189[3:3];
    assign _2252 = _2189[2:2];
    assign _2251 = _2189[1:1];
    assign _2250 = _2189[0:0];
    always @* begin
        case (_2246)
        0:
            _2258 <= _2250;
        1:
            _2258 <= _2251;
        2:
            _2258 <= _2252;
        3:
            _2258 <= _2253;
        4:
            _2258 <= _2254;
        5:
            _2258 <= _2255;
        6:
            _2258 <= _2256;
        default:
            _2258 <= _2257;
        endcase
    end
    assign _2249 = pin_out[3:3];
    assign _2246 = _1375 - _2181;
    assign _2247 = { gnd,
                     _2246 };
    assign _2248 = _2247 < _2184;
    assign _2259 = _2248 ? _2258 : _2249;
    assign _2242 = _2189[7:7];
    assign _2241 = _2189[6:6];
    assign _2240 = _2189[5:5];
    assign _2239 = _2189[4:4];
    assign _2238 = _2189[3:3];
    assign _2237 = _2189[2:2];
    assign _2236 = _2189[1:1];
    assign _2235 = _2189[0:0];
    always @* begin
        case (_2231)
        0:
            _2243 <= _2235;
        1:
            _2243 <= _2236;
        2:
            _2243 <= _2237;
        3:
            _2243 <= _2238;
        4:
            _2243 <= _2239;
        5:
            _2243 <= _2240;
        6:
            _2243 <= _2241;
        default:
            _2243 <= _2242;
        endcase
    end
    assign _2234 = pin_out[4:4];
    assign _2231 = _8462 - _2181;
    assign _2232 = { gnd,
                     _2231 };
    assign _2233 = _2232 < _2184;
    assign _2244 = _2233 ? _2243 : _2234;
    assign _2227 = _2189[7:7];
    assign _2226 = _2189[6:6];
    assign _2225 = _2189[5:5];
    assign _2224 = _2189[4:4];
    assign _2223 = _2189[3:3];
    assign _2222 = _2189[2:2];
    assign _2221 = _2189[1:1];
    assign _2220 = _2189[0:0];
    always @* begin
        case (_2216)
        0:
            _2228 <= _2220;
        1:
            _2228 <= _2221;
        2:
            _2228 <= _2222;
        3:
            _2228 <= _2223;
        4:
            _2228 <= _2224;
        5:
            _2228 <= _2225;
        6:
            _2228 <= _2226;
        default:
            _2228 <= _2227;
        endcase
    end
    assign _2219 = pin_out[5:5];
    assign _2216 = _1137 - _2181;
    assign _2217 = { gnd,
                     _2216 };
    assign _2218 = _2217 < _2184;
    assign _2229 = _2218 ? _2228 : _2219;
    assign _2212 = _2189[7:7];
    assign _2211 = _2189[6:6];
    assign _2210 = _2189[5:5];
    assign _2209 = _2189[4:4];
    assign _2208 = _2189[3:3];
    assign _2207 = _2189[2:2];
    assign _2206 = _2189[1:1];
    assign _2205 = _2189[0:0];
    always @* begin
        case (_2201)
        0:
            _2213 <= _2205;
        1:
            _2213 <= _2206;
        2:
            _2213 <= _2207;
        3:
            _2213 <= _2208;
        4:
            _2213 <= _2209;
        5:
            _2213 <= _2210;
        6:
            _2213 <= _2211;
        default:
            _2213 <= _2212;
        endcase
    end
    assign _2204 = pin_out[6:6];
    assign _2201 = _1361 - _2181;
    assign _2202 = { gnd,
                     _2201 };
    assign _2203 = _2202 < _2184;
    assign _2214 = _2203 ? _2213 : _2204;
    assign _2197 = _2189[7:7];
    assign _2196 = _2189[6:6];
    assign _2195 = _2189[5:5];
    assign _2194 = _2189[4:4];
    assign _2193 = _2189[3:3];
    assign _2192 = _2189[2:2];
    assign _2191 = _2189[1:1];
    assign _2190 = _2189[0:0];
    always @* begin
        case (_2182)
        0:
            _2198 <= _2190;
        1:
            _2198 <= _2191;
        2:
            _2198 <= _2192;
        3:
            _2198 <= _2193;
        4:
            _2198 <= _2194;
        5:
            _2198 <= _2195;
        6:
            _2198 <= _2196;
        default:
            _2198 <= _2197;
        endcase
    end
    assign _2186 = pin_out[7:7];
    assign _2184 = cfg_t0_set_cfg[7:4];
    assign _2143 = _1016[7:0];
    assign _2140 = _1009 == _1903;
    assign _2138 = _1003 & _1007;
    assign _2141 = _2138 & _2140;
    assign _2142 = _2141 & _1014;
    assign _2144 = _2142 ? _2143 : cfg_t0_set_cfg;
    assign _50 = _2144;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_set_cfg <= _681;
        else
            cfg_t0_set_cfg <= _50;
    end
    assign _2181 = cfg_t0_set_cfg[2:0];
    assign _2182 = _1190 - _2181;
    assign _2183 = { gnd,
                     _2182 };
    assign _2185 = _2183 < _2184;
    assign _2199 = _2185 ? _2198 : _2186;
    assign _2305 = { _2199,
                     _2214,
                     _2229,
                     _2244,
                     _2259,
                     _2274,
                     _2289,
                     _2304 };
    assign _2178 = _1277 == _8394;
    assign _2175 = _1053 == _1361;
    assign _2176 = _1271 & _2175;
    assign _2179 = _2176 & _2178;
    assign _2306 = _2179 ? _2305 : pin_out;
    assign _2171 = _1352 == _8255;
    assign _2172 = _1358 & _2171;
    assign _2168 = _1053 == _1137;
    assign _2169 = _1271 & _2168;
    assign _2173 = _2169 & _2172;
    assign _2430 = _2173 ? _2429 : _2306;
    assign _2163 = _238[8:7];
    assign _2165 = _2163 == _8394;
    assign _2161 = _1053 == _1375;
    assign _2162 = _1271 & _2161;
    assign _2166 = _2162 & _2165;
    assign _2560 = _2166 ? _2559 : _2430;
    assign _2561 = _2560[7:7];
    assign _2157 = cfg_t0_sideset[5:4];
    assign _2158 = { _8394,
                     _2157 };
    assign _2150 = _1016[5:0];
    assign _2146 = 7'b1001100;
    assign _2147 = _1009 == _2146;
    assign _2145 = _1003 & _1007;
    assign _2148 = _2145 & _2147;
    assign _2149 = _2148 & _1014;
    assign _2151 = _2149 ? _2150 : cfg_t0_sideset;
    assign _51 = _2151;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_sideset <= _931;
        else
            cfg_t0_sideset <= _51;
    end
    assign _2153 = cfg_t0_sideset[2:0];
    assign _2154 = _1190 - _2153;
    assign _2155 = { gnd,
                     _2154 };
    assign _2159 = _2155 < _2158;
    assign _2590 = _2159 ? _2589 : _2561;
    assign _2710 = { _2590,
                     _2607,
                     _2624,
                     _2641,
                     _2658,
                     _2675,
                     _2692,
                     _2709 };
    assign _2711 = _1048 ? pin_out : _2710;
    assign _2712 = _1042 ? pin_out : _2711;
    assign _2713 = _1036 ? pin_out : _2712;
    assign _52 = _2713;
    assign _2853 = _2851 == _8394;
    assign _2849 = _2748 == _1361;
    assign _2850 = _2826 & _2849;
    assign _2854 = _2850 & _2853;
    assign _2981 = _2854 ? _2980 : _52;
    assign _2845 = _2837 == _8255;
    assign _2846 = _2843 & _2845;
    assign _2835 = _2748 == _1137;
    assign _2836 = _2826 & _2835;
    assign _2847 = _2836 & _2846;
    assign _3132 = _2847 ? _3131 : _2981;
    assign _2830 = _184[8:7];
    assign _2832 = _2830 == _8394;
    assign _2828 = _2748 == _1375;
    assign _2829 = _2826 & _2828;
    assign _2833 = _2829 & _2832;
    assign _3321 = _2833 ? _3320 : _3132;
    assign _3322 = _3321[7:7];
    assign _2742 = { _8394,
                     _2741 };
    assign _2737 = cfg_t1_sideset[2:0];
    assign _2738 = _1190 - _2737;
    assign _2739 = { gnd,
                     _2738 };
    assign _2743 = _2739 < _2742;
    assign _3351 = _2743 ? _3350 : _3322;
    assign _3471 = { _3351,
                     _3368,
                     _3385,
                     _3402,
                     _3419,
                     _3436,
                     _3453,
                     _3470 };
    assign _3472 = _2735 ? _52 : _3471;
    assign _3473 = _2729 ? _52 : _3472;
    assign _3474 = _2723 ? _52 : _3473;
    assign _53 = _3474;
    assign _3614 = _3612 == _8394;
    assign _3610 = _3509 == _1361;
    assign _3611 = _3587 & _3610;
    assign _3615 = _3611 & _3614;
    assign _3742 = _3615 ? _3741 : _53;
    assign _3606 = _3598 == _8255;
    assign _3607 = _3604 & _3606;
    assign _3596 = _3509 == _1137;
    assign _3597 = _3587 & _3596;
    assign _3608 = _3597 & _3607;
    assign _3893 = _3608 ? _3892 : _3742;
    assign _3591 = _121[8:7];
    assign _3593 = _3591 == _8394;
    assign _3589 = _3509 == _1375;
    assign _3590 = _3587 & _3589;
    assign _3594 = _3590 & _3593;
    assign _4082 = _3594 ? _4081 : _3893;
    assign _4083 = _4082[7:7];
    assign _3503 = { _8394,
                     _3502 };
    assign _3498 = cfg_t2_sideset[2:0];
    assign _3499 = _1190 - _3498;
    assign _3500 = { gnd,
                     _3499 };
    assign _3504 = _3500 < _3503;
    assign _4112 = _3504 ? _4111 : _4083;
    assign _4232 = { _4112,
                     _4129,
                     _4146,
                     _4163,
                     _4180,
                     _4197,
                     _4214,
                     _4231 };
    assign _4233 = _3496 ? _53 : _4232;
    assign _4234 = _3490 ? _53 : _4233;
    assign _4235 = _3484 ? _53 : _4234;
    assign _54 = _4235;
    assign _7624 = _4360 == _8394;
    assign _7621 = _4276 == _1361;
    assign _7622 = _4354 & _7621;
    assign _7625 = _7622 & _7624;
    assign _7749 = _7625 ? _7748 : _54;
    assign _7617 = _4435 == _8255;
    assign _7618 = _4441 & _7617;
    assign _7614 = _4276 == _1137;
    assign _7615 = _4354 & _7614;
    assign _7619 = _7615 & _7618;
    assign _7873 = _7619 ? _7872 : _7749;
    assign _7609 = _219[8:7];
    assign _7611 = _7609 == _8394;
    assign _7607 = _4276 == _1375;
    assign _7608 = _4354 & _7607;
    assign _7612 = _7608 & _7611;
    assign _8003 = _7612 ? _8002 : _7873;
    assign _8004 = _8003[7:7];
    assign _7604 = { _8394,
                     _7563 };
    assign _7600 = cfg_t3_sideset[2:0];
    assign _7601 = _1190 - _7600;
    assign _7602 = { gnd,
                     _7601 };
    assign _7605 = _7602 < _7604;
    assign _8032 = _7605 ? _8031 : _8004;
    assign _8152 = { _8032,
                     _8049,
                     _8066,
                     _8083,
                     _8100,
                     _8117,
                     _8134,
                     _8151 };
    assign _7576 = t3_delay_left - _8319;
    assign _7570 = _7568[3:2];
    assign _7571 = { _8394,
                     _7570 };
    assign _7565 = _7563[0:0];
    assign _7568 = _7565 ? _8311 : _8310;
    assign _4241 = _1016[5:0];
    assign _4237 = 7'b1011100;
    assign _4238 = _1009 == _4237;
    assign _4236 = _1003 & _1007;
    assign _4239 = _4236 & _4238;
    assign _4240 = _4239 & _1882;
    assign _4242 = _4240 ? _4241 : cfg_t3_sideset;
    assign _55 = _4242;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_sideset <= _931;
        else
            cfg_t3_sideset <= _55;
    end
    assign _7563 = cfg_t3_sideset[5:4];
    assign _7564 = _7563[1:1];
    assign _7572 = _7564 ? _7571 : _7568;
    assign _7562 = _219[12:9];
    assign _7573 = _7562 & _7572;
    assign _4351 = _4350 & _790;
    assign _4316 = ~ _4308;
    assign _4315 = _4276 == _8462;
    assign _4317 = _4315 & _4316;
    assign _4318 = _4317 & _790;
    assign _4307 = _4276 == _8462;
    assign _4309 = _4307 & _4308;
    assign _4312 = _4309 & _4311;
    assign _4304 = ~ _4303;
    assign _4291 = ~ _4290;
    assign _7546 = _219[5:0];
    assign _4248 = _1016[7:0];
    assign _4244 = 7'b1010001;
    assign _4245 = _1009 == _4244;
    assign _4243 = _1003 & _1007;
    assign _4246 = _4243 & _4245;
    assign _4247 = _4246 & _1882;
    assign _4249 = _4247 ? _4248 : cfg_t3_start;
    assign _56 = _4249;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_start <= _942;
        else
            cfg_t3_start <= _56;
    end
    assign _4369 = cfg_t3_start[7:6];
    assign _4363 = _219[1:0];
    assign _4362 = _4360 == _1278;
    assign _4364 = _4362 ? _4363 : t3_page;
    assign _4359 = _4276 == _1361;
    assign _4365 = _4359 ? _4364 : t3_page;
    assign _4366 = _4354 ? _4365 : t3_page;
    assign _4367 = _4271 ? t3_page : _4366;
    assign _4368 = _4265 ? t3_page : _4367;
    assign _4370 = _4259 ? _4369 : _4368;
    assign _57 = _4370;
    assign _58 = _57;
    always @(posedge _259) begin
        if (_257)
            t3_page <= _8394;
        else
            t3_page <= _58;
    end
    assign _7547 = { t3_page,
                     _7546 };
    assign _4376 = _1016[7:0];
    assign _4372 = 7'b1010110;
    assign _4373 = _1009 == _4372;
    assign _4371 = _1003 & _1007;
    assign _4374 = _4371 & _4373;
    assign _4375 = _4374 & _1882;
    assign _4377 = _4375 ? _4376 : cfg_t3_timeout_vector;
    assign _59 = _4377;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_timeout_vector <= _942;
        else
            cfg_t3_timeout_vector <= _59;
    end
    assign _7545 = _4276 == _780;
    assign _7548 = _7545 ? _7547 : cfg_t3_timeout_vector;
    assign _7543 = t3_pc + _8288;
    assign _4386 = _4300 - _1302;
    assign _4387 = _4384 ? _4386 : t3_wait_count;
    assign _4388 = _4271 ? t3_wait_count : _4387;
    assign _4389 = _4265 ? t3_wait_count : _4388;
    assign _4391 = _4259 ? _423 : _4389;
    assign _60 = _4391;
    assign _61 = _60;
    always @(posedge _259) begin
        if (_257)
            t3_wait_count <= _423;
        else
            t3_wait_count <= _61;
    end
    assign _4393 = 7'b1011011;
    assign _4394 = _1009 == _4393;
    assign _4392 = _1003 & _1007;
    assign _4395 = _4392 & _4394;
    assign _4396 = _4395 & _1882;
    assign _4397 = _4396 ? _1016 : cfg_t3_timeout;
    assign _62 = _4397;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_timeout <= _423;
        else
            cfg_t3_timeout <= _62;
    end
    assign _4383 = ~ _4302;
    assign _4380 = ~ _4290;
    assign _4379 = _4276 == _1054;
    assign _4381 = _4379 & _4380;
    assign _4382 = _4381 & _4293;
    assign _4384 = _4382 & _4383;
    assign _4399 = _4384 ? _1315 : t3_waiting;
    assign _4401 = _4354 ? _988 : _4399;
    assign _4402 = _4271 ? t3_waiting : _4401;
    assign _4403 = _4265 ? t3_waiting : _4402;
    assign _4405 = _4259 ? _988 : _4403;
    assign _63 = _4405;
    assign _64 = _63;
    always @(posedge _259) begin
        if (_257)
            t3_waiting <= _988;
        else
            t3_waiting <= _64;
    end
    assign _4300 = t3_waiting ? t3_wait_count : cfg_t3_timeout;
    assign _4302 = _4300 == _423;
    assign _4293 = _219[4:4];
    assign _4303 = _4293 & _4302;
    assign _4289 = _219[8:8];
    assign _4287 = _1196[7:7];
    assign _4286 = _1196[6:6];
    assign _4285 = _1196[5:5];
    assign _4284 = _1196[4:4];
    assign _4283 = _1196[3:3];
    assign _4282 = _1196[2:2];
    assign _4281 = _1196[1:1];
    assign _4280 = _1196[0:0];
    assign _4279 = _219[7:5];
    always @* begin
        case (_4279)
        0:
            _4288 <= _4280;
        1:
            _4288 <= _4281;
        2:
            _4288 <= _4282;
        3:
            _4288 <= _4283;
        4:
            _4288 <= _4284;
        5:
            _4288 <= _4285;
        6:
            _4288 <= _4286;
        default:
            _4288 <= _4287;
        endcase
    end
    assign _4290 = _4288 == _4289;
    assign _7538 = ~ _4290;
    assign _7537 = _4276 == _1054;
    assign _7539 = _7537 & _7538;
    assign _7540 = _7539 & _4303;
    assign _7533 = t3_isr_count < cfg_t3_threshold;
    assign _7532 = t3_osr_count < cfg_t3_threshold;
    assign _7530 = t3_x == t3_y;
    assign _7531 = ~ _7530;
    assign _7527 = t3_y == _423;
    assign _7528 = ~ _7527;
    assign _7529 = ~ _7528;
    assign _7512 = t3_x - _1302;
    assign _7510 = _7476 == _8255;
    assign _7513 = _7510 ? _7512 : t3_x;
    assign _7506 = _7471 == _342;
    assign _7507 = _7506 ? _4535 : t3_x;
    assign _7501 = _4435 == _780;
    assign _7502 = _7501 ? _7299 : t3_x;
    assign _7503 = _4441 ? _7502 : t3_x;
    assign _7497 = _4360 == _342;
    assign _7498 = _7497 ? _7463 : t3_x;
    assign _7454 = ~ _7450;
    assign _7453 = _7448 | _7450;
    assign _7452 = _7448 & _7450;
    assign _7449 = _219[4:4];
    assign _7450 = _7449 ? t3_y : t3_x;
    assign _7480 = t3_y - _1302;
    assign _7478 = _7476 == _8462;
    assign _7481 = _7478 ? _7480 : t3_y;
    assign _7471 = _219[8:7];
    assign _7473 = _7471 == _345;
    assign _7474 = _7473 ? _4535 : t3_y;
    assign _7291 = cfg_t3_shift[4:4];
    assign _7292 = { _7291,
                     _7291 };
    assign _7293 = { _7292,
                     _7292 };
    assign _7294 = { _7293,
                     _7293 };
    assign _7295 = { _7294,
                     _7294 };
    assign _7296 = { _7295,
                     _7295 };
    assign _4407 = 7'b1110011;
    assign _4408 = _1009 == _4407;
    assign _4406 = _1003 & _1007;
    assign _4409 = _4406 & _4408;
    assign _4410 = _4409 & _1882;
    assign _4411 = _4410 ? _1016 : cfg_t3_crc_init_lo;
    assign _65 = _4411;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_crc_init_lo <= _423;
        else
            cfg_t3_crc_init_lo <= _65;
    end
    assign _4413 = 7'b1110100;
    assign _4414 = _1009 == _4413;
    assign _4412 = _1003 & _1007;
    assign _4415 = _4412 & _4414;
    assign _4416 = _4415 & _1882;
    assign _4417 = _4416 ? _1016 : cfg_t3_crc_init_hi;
    assign _66 = _4417;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_crc_init_hi <= _423;
        else
            cfg_t3_crc_init_hi <= _66;
    end
    assign _4696 = { cfg_t3_crc_init_hi,
                     cfg_t3_crc_init_lo };
    assign _4693 = t3_crc[31:16];
    assign _4694 = { _423,
                     _4693 };
    assign _4695 = _4445 ? _4694 : _4690;
    assign _4697 = _4443 ? _4696 : _4695;
    assign _4698 = _4441 ? _4697 : _4690;
    assign _4691 = _4276 == _1137;
    assign _4699 = _4691 ? _4698 : _4690;
    assign _4679 = _4659[15:15];
    assign _4678 = _4659[14:14];
    assign _4677 = _4659[13:13];
    assign _4676 = _4659[12:12];
    assign _4675 = _4659[11:11];
    assign _4674 = _4659[10:10];
    assign _4673 = _4659[9:9];
    assign _4672 = _4659[8:8];
    assign _4671 = _4659[7:7];
    assign _4670 = _4659[6:6];
    assign _4669 = _4659[5:5];
    assign _4668 = _4659[4:4];
    assign _4667 = _4659[3:3];
    assign _4666 = _4659[2:2];
    assign _4665 = _4659[1:1];
    assign _4664 = _4659[0:0];
    assign _4662 = _4344 - _1578;
    assign _4663 = _4662[3:0];
    always @* begin
        case (_4663)
        0:
            _4680 <= _4664;
        1:
            _4680 <= _4665;
        2:
            _4680 <= _4666;
        3:
            _4680 <= _4667;
        4:
            _4680 <= _4668;
        5:
            _4680 <= _4669;
        6:
            _4680 <= _4670;
        7:
            _4680 <= _4671;
        8:
            _4680 <= _4672;
        9:
            _4680 <= _4673;
        10:
            _4680 <= _4674;
        11:
            _4680 <= _4675;
        12:
            _4680 <= _4676;
        13:
            _4680 <= _4677;
        14:
            _4680 <= _4678;
        default:
            _4680 <= _4679;
        endcase
    end
    assign _4658 = _4657 & _4503;
    assign _4531 = _4529[31:16];
    assign _4532 = { _423,
                     _4531 };
    assign _4527 = _4525[31:8];
    assign _4528 = { _942,
                     _4527 };
    assign _4523 = _4521[31:4];
    assign _4524 = { _1050,
                     _4523 };
    assign _4519 = _4517[31:2];
    assign _4520 = { _8394,
                     _4519 };
    assign _4515 = _4513[31:1];
    assign _4516 = { _988,
                     _4515 };
    assign _4513 = { _423,
                     t3_osr };
    assign _4511 = _4506[0:0];
    assign _4517 = _4511 ? _4516 : _4513;
    assign _4510 = _4506[1:1];
    assign _4521 = _4510 ? _4520 : _4517;
    assign _4509 = _4506[2:2];
    assign _4525 = _4509 ? _4524 : _4521;
    assign _4508 = _4506[3:3];
    assign _4529 = _4508 ? _4528 : _4525;
    assign _4506 = _1422 - _4344;
    assign _4507 = _4506[4:4];
    assign _4533 = _4507 ? _4532 : _4529;
    assign _4534 = _4533[15:0];
    assign _4504 = t3_osr & _4503;
    assign _4535 = _4472 ? _4534 : _4504;
    assign _4659 = _4457 ? _4658 : _4535;
    assign _4660 = _4659[0:0];
    assign _4474 = _4457 ? _4473 : _4472;
    assign _4681 = _4474 ? _4680 : _4660;
    assign _4471 = t3_crc[0:0];
    assign _4682 = _4471 ^ _4681;
    assign _4683 = { _4682,
                     _4682 };
    assign _4684 = { _4683,
                     _4683 };
    assign _4685 = { _4684,
                     _4684 };
    assign _4686 = { _4685,
                     _4685 };
    assign _4687 = { _4686,
                     _4686 };
    assign _4419 = 7'b1110001;
    assign _4420 = _1009 == _4419;
    assign _4418 = _1003 & _1007;
    assign _4421 = _4418 & _4420;
    assign _4422 = _4421 & _1882;
    assign _4423 = _4422 ? _1016 : cfg_t3_crc_poly_lo;
    assign _67 = _4423;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_crc_poly_lo <= _423;
        else
            cfg_t3_crc_poly_lo <= _67;
    end
    assign _4425 = 7'b1110010;
    assign _4426 = _1009 == _4425;
    assign _4424 = _1003 & _1007;
    assign _4427 = _4424 & _4426;
    assign _4428 = _4427 & _1882;
    assign _4429 = _4428 ? _1016 : cfg_t3_crc_poly_hi;
    assign _68 = _4429;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_crc_poly_hi <= _423;
        else
            cfg_t3_crc_poly_hi <= _68;
    end
    assign _4470 = { cfg_t3_crc_poly_hi,
                     cfg_t3_crc_poly_lo };
    assign _4688 = _4470 & _4687;
    assign _4468 = t3_crc[31:1];
    assign _4469 = { _988,
                     _4468 };
    assign _4689 = _4469 ^ _4688;
    assign _4461 = _4276 == _8255;
    assign _4459 = _4276 == _1375;
    assign _4457 = cfg_t3_shift[5:5];
    assign _4462 = _4457 ? _4461 : _4459;
    assign _4445 = _4438 == _1361;
    assign _4446 = _4445 ? gnd : t3_crc_run;
    assign _4443 = _4435 == _1361;
    assign _4448 = _4443 ? _1315 : _4446;
    assign _4449 = _4441 ? _4448 : t3_crc_run;
    assign _4434 = _4276 == _1137;
    assign _4450 = _4434 ? _4449 : t3_crc_run;
    assign _4451 = _4354 ? _4450 : t3_crc_run;
    assign _4452 = _4271 ? t3_crc_run : _4451;
    assign _4453 = _4265 ? t3_crc_run : _4452;
    assign _4455 = _4259 ? _1315 : _4453;
    assign _69 = _4455;
    assign _70 = _69;
    always @(posedge _259) begin
        if (_257)
            t3_crc_run <= _988;
        else
            t3_crc_run <= _70;
    end
    assign _4456 = _4354 & t3_crc_run;
    assign _4463 = _4456 & _4462;
    assign _4690 = _4463 ? _4689 : t3_crc;
    assign _4700 = _4354 ? _4699 : _4690;
    assign _4701 = _4271 ? t3_crc : _4700;
    assign _4702 = _4265 ? t3_crc : _4701;
    assign _4703 = _4259 ? _4696 : _4702;
    assign _71 = _4703;
    assign _72 = _71;
    always @(posedge _259) begin
        if (_257)
            t3_crc <= _1382;
        else
            t3_crc <= _72;
    end
    assign _7297 = t3_crc ^ _7296;
    assign _7298 = _7297[15:0];
    assign _7356 = _7355[15:0];
    assign _7358 = { _7356,
                     _423 };
    assign _7352 = _7351[23:0];
    assign _7354 = { _7352,
                     _942 };
    assign _7348 = _7347[27:0];
    assign _7350 = { _7348,
                     _1050 };
    assign _7344 = _7343[29:0];
    assign _7346 = { _7344,
                     _8394 };
    assign _7340 = _7339[30:0];
    assign _7342 = { _7340,
                     _988 };
    assign _7339 = { _423,
                     t3_osr };
    assign _7337 = _4344[0:0];
    assign _7343 = _7337 ? _7342 : _7339;
    assign _7336 = _4344[1:1];
    assign _7347 = _7336 ? _7346 : _7343;
    assign _7335 = _4344[2:2];
    assign _7351 = _7335 ? _7350 : _7347;
    assign _7334 = _4344[3:3];
    assign _7355 = _7334 ? _7354 : _7351;
    assign _7333 = _4344[4:4];
    assign _7359 = _7333 ? _7358 : _7355;
    assign _7360 = _7359[15:0];
    assign _7329 = _7327[31:16];
    assign _7330 = { _423,
                     _7329 };
    assign _7325 = _7323[31:8];
    assign _7326 = { _942,
                     _7325 };
    assign _7321 = _7319[31:4];
    assign _7322 = { _1050,
                     _7321 };
    assign _7317 = _7315[31:2];
    assign _7318 = { _8394,
                     _7317 };
    assign _7313 = _7311[31:1];
    assign _7314 = { _988,
                     _7313 };
    assign _7311 = { _423,
                     t3_osr };
    assign _7309 = _4344[0:0];
    assign _7315 = _7309 ? _7314 : _7311;
    assign _7308 = _4344[1:1];
    assign _7319 = _7308 ? _7318 : _7315;
    assign _7307 = _4344[2:2];
    assign _7323 = _7307 ? _7322 : _7319;
    assign _7306 = _4344[3:3];
    assign _7327 = _7306 ? _7326 : _7323;
    assign _7305 = _4344[4:4];
    assign _7331 = _7305 ? _7330 : _7327;
    assign _7332 = _7331[15:0];
    assign _4472 = cfg_t3_shift[0:0];
    assign _7361 = _4472 ? _7360 : _7332;
    assign _7362 = _7223 ? _7282 : _7361;
    assign _7303 = _4308 ? _7282 : _7283;
    assign _7287 = _4435 == _8462;
    assign _7300 = _7287 ? _7299 : _7283;
    assign _7301 = _4441 ? _7300 : _7283;
    assign _7286 = _4276 == _1137;
    assign _7302 = _7286 ? _7301 : _7283;
    assign _7285 = _4276 == _8462;
    assign _7304 = _7285 ? _7303 : _7302;
    assign _7284 = _4276 == _1375;
    assign _7363 = _7284 ? _7362 : _7304;
    assign _7279 = t3_tx_wr == _1278;
    assign _7280 = _4723 & _7279;
    always @(posedge _259) begin
        if (_257)
            t3_tx_mem_3 <= _423;
        else
            if (_7280)
                t3_tx_mem_3 <= _7257;
    end
    assign _7273 = t3_tx_wr == _345;
    assign _7274 = _4723 & _7273;
    always @(posedge _259) begin
        if (_257)
            t3_tx_mem_2 <= _423;
        else
            if (_7274)
                t3_tx_mem_2 <= _7257;
    end
    assign _7267 = t3_tx_wr == _342;
    assign _7268 = _4723 & _7267;
    always @(posedge _259) begin
        if (_257)
            t3_tx_mem_1 <= _423;
        else
            if (_7268)
                t3_tx_mem_1 <= _7257;
    end
    assign _4728 = t3_tx_wr + _342;
    assign _4729 = _4723 ? _4728 : t3_tx_wr;
    assign _73 = _4729;
    always @(posedge _259) begin
        if (_257)
            t3_tx_wr <= _8394;
        else
            t3_tx_wr <= _73;
    end
    assign _7261 = t3_tx_wr == _8394;
    assign _7262 = _4723 & _7261;
    assign _815 = t3_rx_wr == _1278;
    assign _816 = _792 & _815;
    always @(posedge _259) begin
        if (_257)
            t3_rx_mem_3 <= _423;
        else
            if (_816)
                t3_rx_mem_3 <= _75;
    end
    assign _809 = t3_rx_wr == _345;
    assign _810 = _792 & _809;
    always @(posedge _259) begin
        if (_257)
            t3_rx_mem_2 <= _423;
        else
            if (_810)
                t3_rx_mem_2 <= _75;
    end
    assign _803 = t3_rx_wr == _342;
    assign _804 = _792 & _803;
    always @(posedge _259) begin
        if (_257)
            t3_rx_mem_1 <= _423;
        else
            if (_804)
                t3_rx_mem_1 <= _75;
    end
    assign _4731 = t3_rx_wr + _342;
    assign _4732 = _792 ? _4731 : t3_rx_wr;
    assign _74 = _4732;
    always @(posedge _259) begin
        if (_257)
            t3_rx_wr <= _8394;
        else
            t3_rx_wr <= _74;
    end
    assign _797 = t3_rx_wr == _8394;
    assign _798 = _792 & _797;
    assign _4912 = _4911[15:0];
    assign _4914 = { _4912,
                     _423 };
    assign _4908 = _4907[23:0];
    assign _4910 = { _4908,
                     _942 };
    assign _4904 = _4903[27:0];
    assign _4906 = { _4904,
                     _1050 };
    assign _4900 = _4899[29:0];
    assign _4902 = { _4900,
                     _8394 };
    assign _4898 = 32'b11111111111111111111111111111110;
    assign _4897 = 32'b11111111111111111111111111111111;
    assign _4896 = _4804[0:0];
    assign _4899 = _4896 ? _4898 : _4897;
    assign _4895 = _4804[1:1];
    assign _4903 = _4895 ? _4902 : _4899;
    assign _4894 = _4804[2:2];
    assign _4907 = _4894 ? _4906 : _4903;
    assign _4893 = _4804[3:3];
    assign _4911 = _4893 ? _4910 : _4907;
    assign _4892 = _4804[4:4];
    assign _4915 = _4892 ? _4914 : _4911;
    assign _4916 = _4915[15:0];
    assign _4917 = ~ _4916;
    assign _4918 = _4869 & _4917;
    assign _4888 = _4886[31:16];
    assign _4889 = { _423,
                     _4888 };
    assign _4884 = _4882[31:8];
    assign _4885 = { _942,
                     _4884 };
    assign _4880 = _4878[31:4];
    assign _4881 = { _1050,
                     _4880 };
    assign _4876 = _4874[31:2];
    assign _4877 = { _8394,
                     _4876 };
    assign _4872 = _4870[31:1];
    assign _4873 = { _988,
                     _4872 };
    assign _4870 = { _423,
                     _4869 };
    assign _4810 = _4805[0:0];
    assign _4874 = _4810 ? _4873 : _4870;
    assign _4809 = _4805[1:1];
    assign _4878 = _4809 ? _4877 : _4874;
    assign _4808 = _4805[2:2];
    assign _4882 = _4808 ? _4881 : _4878;
    assign _4807 = _4805[3:3];
    assign _4886 = _4807 ? _4885 : _4882;
    assign _4805 = _1422 - _4804;
    assign _4806 = _4805[4:4];
    assign _4890 = _4806 ? _4889 : _4886;
    assign _4891 = _4890[15:0];
    assign _4919 = _4473 ? _4918 : _4891;
    assign _4788 = _4787[15:0];
    assign _4790 = { _4788,
                     _423 };
    assign _4784 = _4783[23:0];
    assign _4786 = { _4784,
                     _942 };
    assign _4780 = _4779[27:0];
    assign _4782 = { _4780,
                     _1050 };
    assign _4776 = _4775[29:0];
    assign _4778 = { _4776,
                     _8394 };
    assign _4772 = t3_isr_count[0:0];
    assign _4775 = _4772 ? _4898 : _4897;
    assign _4771 = t3_isr_count[1:1];
    assign _4779 = _4771 ? _4778 : _4775;
    assign _4770 = t3_isr_count[2:2];
    assign _4783 = _4770 ? _4782 : _4779;
    assign _4769 = t3_isr_count[3:3];
    assign _4787 = _4769 ? _4786 : _4783;
    assign _4768 = t3_isr_count[4:4];
    assign _4791 = _4768 ? _4790 : _4787;
    assign _4792 = _4791[15:0];
    assign _4793 = ~ _4792;
    assign _4794 = t3_isr & _4793;
    assign _4764 = _4762[31:16];
    assign _4765 = { _423,
                     _4764 };
    assign _4760 = _4758[31:8];
    assign _4761 = { _942,
                     _4760 };
    assign _4756 = _4754[31:4];
    assign _4757 = { _1050,
                     _4756 };
    assign _4752 = _4750[31:2];
    assign _4753 = { _8394,
                     _4752 };
    assign _4748 = _4746[31:1];
    assign _4749 = { _988,
                     _4748 };
    assign _4746 = { _423,
                     t3_isr };
    assign _4741 = _4736[0:0];
    assign _4750 = _4741 ? _4749 : _4746;
    assign _4740 = _4736[1:1];
    assign _4754 = _4740 ? _4753 : _4750;
    assign _4739 = _4736[2:2];
    assign _4758 = _4739 ? _4757 : _4754;
    assign _4738 = _4736[3:3];
    assign _4762 = _4738 ? _4761 : _4758;
    assign _4736 = _1422 - t3_isr_count;
    assign _4737 = _4736[4:4];
    assign _4766 = _4737 ? _4765 : _4762;
    assign _4767 = _4766[15:0];
    assign _4795 = _4473 ? _4794 : _4767;
    assign _4734 = _4276 == _8255;
    assign _4920 = _4734 ? _4919 : _4795;
    assign _75 = _4920;
    always @(posedge _259) begin
        if (_257)
            t3_rx_mem_0 <= _423;
        else
            if (_798)
                t3_rx_mem_0 <= _75;
    end
    assign _4965 = t3_rx_rd + _342;
    assign _4946 = t3_rx_level == _780;
    assign _4947 = ~ _4946;
    assign _4942 = _1925 == _1278;
    assign _4943 = _248 & _4942;
    assign _4937 = _1925 == _1278;
    assign _4935 = _867 == _345;
    assign _4938 = _4935 & _4937;
    assign _4939 = ~ _4938;
    assign _4949 = { _8394,
                     _4948 };
    assign _791 = ~ _790;
    assign _4928 = _4354 & _4350;
    assign _790 = t3_rx_level == _8462;
    assign _4926 = ~ _790;
    assign _4924 = ~ _4308;
    assign _4922 = _4276 == _8462;
    assign _4923 = _4275 & _4922;
    assign _4925 = _4923 & _4924;
    assign _4927 = _4925 & _4926;
    assign _4929 = _4927 | _4928;
    assign _76 = _4929;
    assign _792 = _76 & _791;
    assign _4931 = { _8394,
                     _792 };
    assign _4932 = t3_rx_level + _4931;
    assign _4950 = _4932 - _4949;
    assign _77 = _4950;
    always @(posedge _259) begin
        if (_257)
            t3_rx_level <= _780;
        else
            t3_rx_level <= _77;
    end
    assign _4961 = t3_rx_level == _780;
    assign _4962 = ~ _4961;
    assign _4958 = cfg_pair == _1315;
    assign _4954 = 7'b1011001;
    assign _4955 = _437 == _4954;
    assign _4951 = _436[7:7];
    assign _4952 = ~ _4951;
    assign _4953 = _994 & _4952;
    assign _4956 = _4953 & _4955;
    assign _4959 = _4956 & _4958;
    assign _4963 = _4959 & _4962;
    assign _78 = _4963;
    assign _4940 = _78 & _4939;
    assign _4944 = _4940 | _4943;
    assign _4948 = _4944 & _4947;
    assign _4966 = _4948 ? _4965 : t3_rx_rd;
    assign _79 = _4966;
    always @(posedge _259) begin
        if (_257)
            t3_rx_rd <= _8394;
        else
            t3_rx_rd <= _79;
    end
    always @* begin
        case (t3_rx_rd)
        0:
            _818 <= t3_rx_mem_0;
        1:
            _818 <= t3_rx_mem_1;
        2:
            _818 <= t3_rx_mem_2;
        default:
            _818 <= t3_rx_mem_3;
        endcase
    end
    assign _594 = t2_rx_wr == _1278;
    assign _595 = _571 & _594;
    always @(posedge _259) begin
        if (_257)
            t2_rx_mem_3 <= _423;
        else
            if (_595)
                t2_rx_mem_3 <= _81;
    end
    assign _588 = t2_rx_wr == _345;
    assign _589 = _571 & _588;
    always @(posedge _259) begin
        if (_257)
            t2_rx_mem_2 <= _423;
        else
            if (_589)
                t2_rx_mem_2 <= _81;
    end
    assign _582 = t2_rx_wr == _342;
    assign _583 = _571 & _582;
    always @(posedge _259) begin
        if (_257)
            t2_rx_mem_1 <= _423;
        else
            if (_583)
                t2_rx_mem_1 <= _81;
    end
    assign _4968 = t2_rx_wr + _342;
    assign _4969 = _571 ? _4968 : t2_rx_wr;
    assign _80 = _4969;
    always @(posedge _259) begin
        if (_257)
            t2_rx_wr <= _8394;
        else
            t2_rx_wr <= _80;
    end
    assign _576 = t2_rx_wr == _8394;
    assign _577 = _571 & _576;
    assign _5263 = _5262[15:0];
    assign _5265 = { _5263,
                     _423 };
    assign _5259 = _5258[23:0];
    assign _5261 = { _5259,
                     _942 };
    assign _5255 = _5254[27:0];
    assign _5257 = { _5255,
                     _1050 };
    assign _5251 = _5250[29:0];
    assign _5253 = { _5251,
                     _8394 };
    assign _5247 = _5039[0:0];
    assign _5250 = _5247 ? _4898 : _4897;
    assign _5246 = _5039[1:1];
    assign _5254 = _5246 ? _5253 : _5250;
    assign _5245 = _5039[2:2];
    assign _5258 = _5245 ? _5257 : _5254;
    assign _5244 = _5039[3:3];
    assign _5262 = _5244 ? _5261 : _5258;
    assign _5243 = _5039[4:4];
    assign _5266 = _5243 ? _5265 : _5262;
    assign _5267 = _5266[15:0];
    assign _5268 = ~ _5267;
    assign _5269 = _5220 & _5268;
    assign _5239 = _5237[31:16];
    assign _5240 = { _423,
                     _5239 };
    assign _5235 = _5233[31:8];
    assign _5236 = { _942,
                     _5235 };
    assign _5231 = _5229[31:4];
    assign _5232 = { _1050,
                     _5231 };
    assign _5227 = _5225[31:2];
    assign _5228 = { _8394,
                     _5227 };
    assign _5223 = _5221[31:1];
    assign _5224 = { _988,
                     _5223 };
    assign _5221 = { _423,
                     _5220 };
    assign _5045 = _5040[0:0];
    assign _5225 = _5045 ? _5224 : _5221;
    assign _5044 = _5040[1:1];
    assign _5229 = _5044 ? _5228 : _5225;
    assign _5043 = _5040[2:2];
    assign _5233 = _5043 ? _5232 : _5229;
    assign _5042 = _5040[3:3];
    assign _5237 = _5042 ? _5236 : _5233;
    assign _5040 = _1422 - _5039;
    assign _5041 = _5040[4:4];
    assign _5241 = _5041 ? _5240 : _5237;
    assign _5242 = _5241[15:0];
    assign _5270 = _4972 ? _5269 : _5242;
    assign _5023 = _5022[15:0];
    assign _5025 = { _5023,
                     _423 };
    assign _5019 = _5018[23:0];
    assign _5021 = { _5019,
                     _942 };
    assign _5015 = _5014[27:0];
    assign _5017 = { _5015,
                     _1050 };
    assign _5011 = _5010[29:0];
    assign _5013 = { _5011,
                     _8394 };
    assign _5007 = t2_isr_count[0:0];
    assign _5010 = _5007 ? _4898 : _4897;
    assign _5006 = t2_isr_count[1:1];
    assign _5014 = _5006 ? _5013 : _5010;
    assign _5005 = t2_isr_count[2:2];
    assign _5018 = _5005 ? _5017 : _5014;
    assign _5004 = t2_isr_count[3:3];
    assign _5022 = _5004 ? _5021 : _5018;
    assign _5003 = t2_isr_count[4:4];
    assign _5026 = _5003 ? _5025 : _5022;
    assign _5027 = _5026[15:0];
    assign _5028 = ~ _5027;
    assign _5029 = t2_isr & _5028;
    assign _4999 = _4997[31:16];
    assign _5000 = { _423,
                     _4999 };
    assign _4995 = _4993[31:8];
    assign _4996 = { _942,
                     _4995 };
    assign _4991 = _4989[31:4];
    assign _4992 = { _1050,
                     _4991 };
    assign _4987 = _4985[31:2];
    assign _4988 = { _8394,
                     _4987 };
    assign _4983 = _4981[31:1];
    assign _4984 = { _988,
                     _4983 };
    assign _4981 = { _423,
                     t2_isr };
    assign _4979 = _4974[0:0];
    assign _4985 = _4979 ? _4984 : _4981;
    assign _4978 = _4974[1:1];
    assign _4989 = _4978 ? _4988 : _4985;
    assign _4977 = _4974[2:2];
    assign _4993 = _4977 ? _4992 : _4989;
    assign _4976 = _4974[3:3];
    assign _4997 = _4976 ? _4996 : _4993;
    assign _4974 = _1422 - t2_isr_count;
    assign _4975 = _4974[4:4];
    assign _5001 = _4975 ? _5000 : _4997;
    assign _5002 = _5001[15:0];
    assign _5030 = _4972 ? _5029 : _5002;
    assign _4971 = _3509 == _8255;
    assign _5271 = _4971 ? _5270 : _5030;
    assign _81 = _5271;
    always @(posedge _259) begin
        if (_257)
            t2_rx_mem_0 <= _423;
        else
            if (_577)
                t2_rx_mem_0 <= _81;
    end
    assign _5901 = t2_rx_rd + _342;
    assign _5882 = t2_rx_level == _780;
    assign _5883 = ~ _5882;
    assign _5878 = _1925 == _345;
    assign _5879 = _248 & _5878;
    assign _5873 = _1925 == _345;
    assign _5871 = _867 == _345;
    assign _5874 = _5871 & _5873;
    assign _5875 = ~ _5874;
    assign _5885 = { _8394,
                     _5884 };
    assign _570 = ~ _569;
    assign _5864 = _3587 & _3583;
    assign _5862 = ~ _569;
    assign _5860 = ~ _3541;
    assign _5858 = _3509 == _8462;
    assign _5834 = t2_delay_left - _8319;
    assign _5828 = _5826[3:2];
    assign _5829 = { _8394,
                     _5828 };
    assign _5823 = _3502[0:0];
    assign _5826 = _5823 ? _8311 : _8310;
    assign _5277 = _1016[5:0];
    assign _5274 = _1009 == _2146;
    assign _5272 = _1003 & _1007;
    assign _5275 = _5272 & _5274;
    assign _5276 = _5275 & _1898;
    assign _5278 = _5276 ? _5277 : cfg_t2_sideset;
    assign _82 = _5278;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_sideset <= _931;
        else
            cfg_t2_sideset <= _82;
    end
    assign _3502 = cfg_t2_sideset[5:4];
    assign _5822 = _3502[1:1];
    assign _5830 = _5822 ? _5829 : _5826;
    assign _4091 = _121[12:9];
    assign _5831 = _4091 & _5830;
    assign _3584 = _3583 & _569;
    assign _569 = t2_rx_level == _8462;
    assign _3549 = ~ _3541;
    assign _3548 = _3509 == _8462;
    assign _3550 = _3548 & _3549;
    assign _3551 = _3550 & _569;
    assign _3540 = _3509 == _8462;
    assign _3542 = _3540 & _3541;
    assign _3545 = _3542 & _3544;
    assign _3537 = ~ _3536;
    assign _3524 = ~ _3523;
    assign _5803 = _121[5:0];
    assign _5284 = _1016[7:0];
    assign _5281 = _1009 == _1010;
    assign _5279 = _1003 & _1007;
    assign _5282 = _5279 & _5281;
    assign _5283 = _5282 & _1898;
    assign _5285 = _5283 ? _5284 : cfg_t2_start;
    assign _83 = _5285;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_start <= _942;
        else
            cfg_t2_start <= _83;
    end
    assign _5299 = cfg_t2_start[7:6];
    assign _5293 = _121[1:0];
    assign _5292 = _3612 == _1278;
    assign _5294 = _5292 ? _5293 : t2_page;
    assign _5290 = _3509 == _1361;
    assign _5295 = _5290 ? _5294 : t2_page;
    assign _5296 = _3587 ? _5295 : t2_page;
    assign _5297 = _3496 ? t2_page : _5296;
    assign _5298 = _3490 ? t2_page : _5297;
    assign _5300 = _3484 ? _5299 : _5298;
    assign _84 = _5300;
    assign _85 = _84;
    always @(posedge _259) begin
        if (_257)
            t2_page <= _8394;
        else
            t2_page <= _85;
    end
    assign _5804 = { t2_page,
                     _5803 };
    assign _5306 = _1016[7:0];
    assign _5303 = _1009 == _1289;
    assign _5301 = _1003 & _1007;
    assign _5304 = _5301 & _5303;
    assign _5305 = _5304 & _1898;
    assign _5307 = _5305 ? _5306 : cfg_t2_timeout_vector;
    assign _86 = _5307;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_timeout_vector <= _942;
        else
            cfg_t2_timeout_vector <= _86;
    end
    assign _5802 = _3509 == _780;
    assign _5805 = _5802 ? _5804 : cfg_t2_timeout_vector;
    assign _5800 = t2_pc + _8288;
    assign _5316 = _3533 - _1302;
    assign _5317 = _5314 ? _5316 : t2_wait_count;
    assign _5318 = _3496 ? t2_wait_count : _5317;
    assign _5319 = _3490 ? t2_wait_count : _5318;
    assign _5321 = _3484 ? _423 : _5319;
    assign _87 = _5321;
    assign _88 = _87;
    always @(posedge _259) begin
        if (_257)
            t2_wait_count <= _423;
        else
            t2_wait_count <= _88;
    end
    assign _5324 = _1009 == _1310;
    assign _5322 = _1003 & _1007;
    assign _5325 = _5322 & _5324;
    assign _5326 = _5325 & _1898;
    assign _5327 = _5326 ? _1016 : cfg_t2_timeout;
    assign _89 = _5327;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_timeout <= _423;
        else
            cfg_t2_timeout <= _89;
    end
    assign _5313 = ~ _3535;
    assign _5310 = ~ _3523;
    assign _5309 = _3509 == _1054;
    assign _5311 = _5309 & _5310;
    assign _5312 = _5311 & _3526;
    assign _5314 = _5312 & _5313;
    assign _5329 = _5314 ? _1315 : t2_waiting;
    assign _5331 = _3587 ? _988 : _5329;
    assign _5332 = _3496 ? t2_waiting : _5331;
    assign _5333 = _3490 ? t2_waiting : _5332;
    assign _5335 = _3484 ? _988 : _5333;
    assign _90 = _5335;
    assign _91 = _90;
    always @(posedge _259) begin
        if (_257)
            t2_waiting <= _988;
        else
            t2_waiting <= _91;
    end
    assign _3533 = t2_waiting ? t2_wait_count : cfg_t2_timeout;
    assign _3535 = _3533 == _423;
    assign _3526 = _121[4:4];
    assign _3536 = _3526 & _3535;
    assign _3522 = _121[8:8];
    assign _3520 = _1196[7:7];
    assign _3519 = _1196[6:6];
    assign _3518 = _1196[5:5];
    assign _3517 = _1196[4:4];
    assign _3516 = _1196[3:3];
    assign _3515 = _1196[2:2];
    assign _3514 = _1196[1:1];
    assign _3513 = _1196[0:0];
    assign _3512 = _121[7:5];
    always @* begin
        case (_3512)
        0:
            _3521 <= _3513;
        1:
            _3521 <= _3514;
        2:
            _3521 <= _3515;
        3:
            _3521 <= _3516;
        4:
            _3521 <= _3517;
        5:
            _3521 <= _3518;
        6:
            _3521 <= _3519;
        default:
            _3521 <= _3520;
        endcase
    end
    assign _3523 = _3521 == _3522;
    assign _5795 = ~ _3523;
    assign _5794 = _3509 == _1054;
    assign _5796 = _5794 & _5795;
    assign _5797 = _5796 & _3536;
    assign _5790 = t2_isr_count < cfg_t2_threshold;
    assign _5789 = t2_osr_count < cfg_t2_threshold;
    assign _5787 = t2_x == t2_y;
    assign _5788 = ~ _5787;
    assign _5784 = t2_y == _423;
    assign _5785 = ~ _5784;
    assign _5786 = ~ _5785;
    assign _5769 = t2_x - _1302;
    assign _5767 = _5733 == _8255;
    assign _5770 = _5767 ? _5769 : t2_x;
    assign _5763 = _5728 == _342;
    assign _5764 = _5763 ? _3958 : t2_x;
    assign _5758 = _3598 == _780;
    assign _5759 = _5758 ? _3776 : t2_x;
    assign _5760 = _3604 ? _5759 : t2_x;
    assign _5754 = _3612 == _342;
    assign _5755 = _5754 ? _3625 : t2_x;
    assign _5714 = ~ _5710;
    assign _5713 = _5708 | _5710;
    assign _5712 = _5708 & _5710;
    assign _5709 = _121[4:4];
    assign _5710 = _5709 ? t2_y : t2_x;
    assign _5737 = t2_y - _1302;
    assign _5735 = _5733 == _8462;
    assign _5738 = _5735 ? _5737 : t2_y;
    assign _5728 = _121[8:7];
    assign _5730 = _5728 == _345;
    assign _5731 = _5730 ? _3958 : t2_y;
    assign _3768 = cfg_t2_shift[4:4];
    assign _3769 = { _3768,
                     _3768 };
    assign _3770 = { _3769,
                     _3769 };
    assign _3771 = { _3770,
                     _3770 };
    assign _3772 = { _3771,
                     _3771 };
    assign _3773 = { _3772,
                     _3772 };
    assign _5338 = _1009 == _1324;
    assign _5336 = _1003 & _1007;
    assign _5339 = _5336 & _5338;
    assign _5340 = _5339 & _1898;
    assign _5341 = _5340 ? _1016 : cfg_t2_crc_init_lo;
    assign _92 = _5341;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_crc_init_lo <= _423;
        else
            cfg_t2_crc_init_lo <= _92;
    end
    assign _5344 = _1009 == _1330;
    assign _5342 = _1003 & _1007;
    assign _5345 = _5342 & _5344;
    assign _5346 = _5345 & _1898;
    assign _5347 = _5346 ? _1016 : cfg_t2_crc_init_hi;
    assign _93 = _5347;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_crc_init_hi <= _423;
        else
            cfg_t2_crc_init_hi <= _93;
    end
    assign _5431 = { cfg_t2_crc_init_hi,
                     cfg_t2_crc_init_lo };
    assign _5428 = t2_crc[31:16];
    assign _5429 = { _423,
                     _5428 };
    assign _5430 = _5368 ? _5429 : _5425;
    assign _5432 = _5366 ? _5431 : _5430;
    assign _5433 = _3604 ? _5432 : _5425;
    assign _5426 = _3509 == _1137;
    assign _5434 = _5426 ? _5433 : _5425;
    assign _5414 = _5394[15:15];
    assign _5413 = _5394[14:14];
    assign _5412 = _5394[13:13];
    assign _5411 = _5394[12:12];
    assign _5410 = _5394[11:11];
    assign _5409 = _5394[10:10];
    assign _5408 = _5394[9:9];
    assign _5407 = _5394[8:8];
    assign _5406 = _5394[7:7];
    assign _5405 = _5394[6:6];
    assign _5404 = _5394[5:5];
    assign _5403 = _5394[4:4];
    assign _5402 = _5394[3:3];
    assign _5401 = _5394[2:2];
    assign _5400 = _5394[1:1];
    assign _5399 = _5394[0:0];
    assign _5397 = _3577 - _1578;
    assign _5398 = _5397[3:0];
    always @* begin
        case (_5398)
        0:
            _5415 <= _5399;
        1:
            _5415 <= _5400;
        2:
            _5415 <= _5401;
        3:
            _5415 <= _5402;
        4:
            _5415 <= _5403;
        5:
            _5415 <= _5404;
        6:
            _5415 <= _5405;
        7:
            _5415 <= _5406;
        8:
            _5415 <= _5407;
        9:
            _5415 <= _5408;
        10:
            _5415 <= _5409;
        11:
            _5415 <= _5410;
        12:
            _5415 <= _5411;
        13:
            _5415 <= _5412;
        14:
            _5415 <= _5413;
        default:
            _5415 <= _5414;
        endcase
    end
    assign _5393 = _5167 & _3926;
    assign _3954 = _3952[31:16];
    assign _3955 = { _423,
                     _3954 };
    assign _3950 = _3948[31:8];
    assign _3951 = { _942,
                     _3950 };
    assign _3946 = _3944[31:4];
    assign _3947 = { _1050,
                     _3946 };
    assign _3942 = _3940[31:2];
    assign _3943 = { _8394,
                     _3942 };
    assign _3938 = _3936[31:1];
    assign _3939 = { _988,
                     _3938 };
    assign _3936 = { _423,
                     t2_osr };
    assign _3934 = _3929[0:0];
    assign _3940 = _3934 ? _3939 : _3936;
    assign _3933 = _3929[1:1];
    assign _3944 = _3933 ? _3943 : _3940;
    assign _3932 = _3929[2:2];
    assign _3948 = _3932 ? _3947 : _3944;
    assign _3931 = _3929[3:3];
    assign _3952 = _3931 ? _3951 : _3948;
    assign _3929 = _1422 - _3577;
    assign _3930 = _3929[4:4];
    assign _3956 = _3930 ? _3955 : _3952;
    assign _3957 = _3956[15:0];
    assign _3927 = t2_osr & _3926;
    assign _3958 = _3900 ? _3957 : _3927;
    assign _5394 = _5380 ? _5393 : _3958;
    assign _5395 = _5394[0:0];
    assign _5392 = _5380 ? _4972 : _3900;
    assign _5416 = _5392 ? _5415 : _5395;
    assign _5391 = t2_crc[0:0];
    assign _5417 = _5391 ^ _5416;
    assign _5418 = { _5417,
                     _5417 };
    assign _5419 = { _5418,
                     _5418 };
    assign _5420 = { _5419,
                     _5419 };
    assign _5421 = { _5420,
                     _5420 };
    assign _5422 = { _5421,
                     _5421 };
    assign _5350 = _1009 == _1336;
    assign _5348 = _1003 & _1007;
    assign _5351 = _5348 & _5350;
    assign _5352 = _5351 & _1898;
    assign _5353 = _5352 ? _1016 : cfg_t2_crc_poly_lo;
    assign _94 = _5353;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_crc_poly_lo <= _423;
        else
            cfg_t2_crc_poly_lo <= _94;
    end
    assign _5356 = _1009 == _1342;
    assign _5354 = _1003 & _1007;
    assign _5357 = _5354 & _5356;
    assign _5358 = _5357 & _1898;
    assign _5359 = _5358 ? _1016 : cfg_t2_crc_poly_hi;
    assign _95 = _5359;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_crc_poly_hi <= _423;
        else
            cfg_t2_crc_poly_hi <= _95;
    end
    assign _5390 = { cfg_t2_crc_poly_hi,
                     cfg_t2_crc_poly_lo };
    assign _5423 = _5390 & _5422;
    assign _5388 = t2_crc[31:1];
    assign _5389 = { _988,
                     _5388 };
    assign _5424 = _5389 ^ _5423;
    assign _5384 = _3509 == _8255;
    assign _5382 = _3509 == _1375;
    assign _5380 = cfg_t2_shift[5:5];
    assign _5385 = _5380 ? _5384 : _5382;
    assign _5368 = _3601 == _1361;
    assign _5369 = _5368 ? gnd : t2_crc_run;
    assign _5366 = _3598 == _1361;
    assign _5371 = _5366 ? _1315 : _5369;
    assign _5372 = _3604 ? _5371 : t2_crc_run;
    assign _5364 = _3509 == _1137;
    assign _5373 = _5364 ? _5372 : t2_crc_run;
    assign _5374 = _3587 ? _5373 : t2_crc_run;
    assign _5375 = _3496 ? t2_crc_run : _5374;
    assign _5376 = _3490 ? t2_crc_run : _5375;
    assign _5378 = _3484 ? _1315 : _5376;
    assign _96 = _5378;
    assign _97 = _96;
    always @(posedge _259) begin
        if (_257)
            t2_crc_run <= _988;
        else
            t2_crc_run <= _97;
    end
    assign _5379 = _3587 & t2_crc_run;
    assign _5386 = _5379 & _5385;
    assign _5425 = _5386 ? _5424 : t2_crc;
    assign _5435 = _3587 ? _5434 : _5425;
    assign _5436 = _3496 ? t2_crc : _5435;
    assign _5437 = _3490 ? t2_crc : _5436;
    assign _5438 = _3484 ? _5431 : _5437;
    assign _98 = _5438;
    assign _99 = _98;
    always @(posedge _259) begin
        if (_257)
            t2_crc <= _1382;
        else
            t2_crc <= _99;
    end
    assign _3774 = t2_crc ^ _3773;
    assign _3775 = _3774[15:0];
    assign _5616 = _5615[15:0];
    assign _5618 = { _5616,
                     _423 };
    assign _5612 = _5611[23:0];
    assign _5614 = { _5612,
                     _942 };
    assign _5608 = _5607[27:0];
    assign _5610 = { _5608,
                     _1050 };
    assign _5604 = _5603[29:0];
    assign _5606 = { _5604,
                     _8394 };
    assign _5600 = _5599[30:0];
    assign _5602 = { _5600,
                     _988 };
    assign _5599 = { _423,
                     t2_osr };
    assign _5597 = _3577[0:0];
    assign _5603 = _5597 ? _5602 : _5599;
    assign _5596 = _3577[1:1];
    assign _5607 = _5596 ? _5606 : _5603;
    assign _5595 = _3577[2:2];
    assign _5611 = _5595 ? _5610 : _5607;
    assign _5594 = _3577[3:3];
    assign _5615 = _5594 ? _5614 : _5611;
    assign _5593 = _3577[4:4];
    assign _5619 = _5593 ? _5618 : _5615;
    assign _5620 = _5619[15:0];
    assign _5589 = _5587[31:16];
    assign _5590 = { _423,
                     _5589 };
    assign _5585 = _5583[31:8];
    assign _5586 = { _942,
                     _5585 };
    assign _5581 = _5579[31:4];
    assign _5582 = { _1050,
                     _5581 };
    assign _5577 = _5575[31:2];
    assign _5578 = { _8394,
                     _5577 };
    assign _5573 = _5571[31:1];
    assign _5574 = { _988,
                     _5573 };
    assign _5571 = { _423,
                     t2_osr };
    assign _5569 = _3577[0:0];
    assign _5575 = _5569 ? _5574 : _5571;
    assign _5568 = _3577[1:1];
    assign _5579 = _5568 ? _5578 : _5575;
    assign _5567 = _3577[2:2];
    assign _5583 = _5567 ? _5582 : _5579;
    assign _5566 = _3577[3:3];
    assign _5587 = _5566 ? _5586 : _5583;
    assign _5565 = _3577[4:4];
    assign _5591 = _5565 ? _5590 : _5587;
    assign _5592 = _5591[15:0];
    assign _3900 = cfg_t2_shift[0:0];
    assign _5621 = _3900 ? _5620 : _5592;
    assign _5622 = _5495 ? _5554 : _5621;
    assign _5563 = _3541 ? _5554 : _5555;
    assign _5559 = _3598 == _8462;
    assign _5560 = _5559 ? _3776 : _5555;
    assign _5561 = _3604 ? _5560 : _5555;
    assign _5558 = _3509 == _1137;
    assign _5562 = _5558 ? _5561 : _5555;
    assign _5557 = _3509 == _8462;
    assign _5564 = _5557 ? _5563 : _5562;
    assign _5556 = _3509 == _1375;
    assign _5623 = _5556 ? _5622 : _5564;
    assign _5551 = t2_tx_wr == _1278;
    assign _5552 = _5458 & _5551;
    always @(posedge _259) begin
        if (_257)
            t2_tx_mem_3 <= _423;
        else
            if (_5552)
                t2_tx_mem_3 <= _5529;
    end
    assign _5545 = t2_tx_wr == _345;
    assign _5546 = _5458 & _5545;
    always @(posedge _259) begin
        if (_257)
            t2_tx_mem_2 <= _423;
        else
            if (_5546)
                t2_tx_mem_2 <= _5529;
    end
    assign _5539 = t2_tx_wr == _342;
    assign _5540 = _5458 & _5539;
    always @(posedge _259) begin
        if (_257)
            t2_tx_mem_1 <= _423;
        else
            if (_5540)
                t2_tx_mem_1 <= _5529;
    end
    assign _5463 = t2_tx_wr + _342;
    assign _5464 = _5458 ? _5463 : t2_tx_wr;
    assign _100 = _5464;
    always @(posedge _259) begin
        if (_257)
            t2_tx_wr <= _8394;
        else
            t2_tx_wr <= _100;
    end
    assign _5533 = t2_tx_wr == _8394;
    assign _5534 = _5458 & _5533;
    assign _5529 = _5441 ? _198 : _1016;
    always @(posedge _259) begin
        if (_257)
            t2_tx_mem_0 <= _423;
        else
            if (_5534)
                t2_tx_mem_0 <= _5529;
    end
    assign _5471 = t2_tx_rd + _342;
    assign _5472 = _5466 ? _5471 : t2_tx_rd;
    assign _101 = _5472;
    always @(posedge _259) begin
        if (_257)
            t2_tx_rd <= _8394;
        else
            t2_tx_rd <= _101;
    end
    always @* begin
        case (t2_tx_rd)
        0:
            _5554 <= t2_tx_mem_0;
        1:
            _5554 <= t2_tx_mem_1;
        2:
            _5554 <= t2_tx_mem_2;
        default:
            _5554 <= t2_tx_mem_3;
        endcase
    end
    assign _5465 = ~ _3544;
    assign _5477 = ~ _3544;
    assign _5474 = _3509 == _8462;
    assign _5475 = _3508 & _5474;
    assign _5476 = _5475 & _3541;
    assign _5478 = _5476 & _5477;
    assign _5496 = _5478 | _5495;
    assign _5499 = _5496 | _5498;
    assign _102 = _5499;
    assign _5466 = _102 & _5465;
    assign _5504 = { _8394,
                     _5466 };
    assign _5456 = t2_tx_level == _8462;
    assign _5457 = ~ _5456;
    assign _5450 = _1925 == _345;
    assign _5448 = _867 == _342;
    assign _5451 = _5448 & _5450;
    assign _5452 = ~ _5451;
    assign _5444 = _1009 == _1930;
    assign _5442 = _1003 & _1007;
    assign _5445 = _5442 & _5444;
    assign _5446 = _5445 & _1898;
    assign _5453 = _5446 & _5452;
    assign _5440 = _1925 == _345;
    assign _5441 = _251 & _5440;
    assign _5454 = _5441 | _5453;
    assign _5458 = _5454 & _5457;
    assign _5501 = { _8394,
                     _5458 };
    assign _5502 = t2_tx_level + _5501;
    assign _5505 = _5502 - _5504;
    assign _103 = _5505;
    always @(posedge _259) begin
        if (_257)
            t2_tx_level <= _780;
        else
            t2_tx_level <= _103;
    end
    assign _3544 = t2_tx_level == _780;
    assign _5494 = ~ _3544;
    assign _5488 = _5486[4:0];
    assign _5485 = { gnd,
                     _3577 };
    assign _5484 = { gnd,
                     t2_osr_count };
    assign _5486 = _5484 + _5485;
    assign _5487 = _1970 < _5486;
    assign _5490 = _5487 ? _1422 : _5488;
    assign _5491 = _5490 < cfg_t2_threshold;
    assign _5492 = ~ _5491;
    assign _5480 = _3509 == _1375;
    assign _5481 = _3587 & _5480;
    assign _5482 = _5481 & _3555;
    assign _5493 = _5482 & _5492;
    assign _5495 = _5493 & _5494;
    assign _5523 = _5495 ? _1656 : _5490;
    assign _5520 = _3541 ? _1656 : _5507;
    assign _5514 = _3598 == _8462;
    assign _5516 = _5514 ? _1656 : _5507;
    assign _5517 = _3604 ? _5516 : _5507;
    assign _5512 = _3509 == _1137;
    assign _5518 = _5512 ? _5517 : _5507;
    assign _5511 = _3509 == _8462;
    assign _5521 = _5511 ? _5520 : _5518;
    assign _5509 = _3509 == _1375;
    assign _5524 = _5509 ? _5523 : _5521;
    assign _5507 = _5498 ? _1656 : t2_osr_count;
    assign _5525 = _3587 ? _5524 : _5507;
    assign _5526 = _3496 ? t2_osr_count : _5525;
    assign _5527 = _3490 ? t2_osr_count : _5526;
    assign _5528 = _3484 ? cfg_t2_threshold : _5527;
    assign _104 = _5528;
    assign _105 = _104;
    always @(posedge _259) begin
        if (_257)
            t2_osr_count <= _1656;
        else
            t2_osr_count <= _105;
    end
    assign _3560 = t2_osr_count < cfg_t2_threshold;
    assign _3561 = ~ _3560;
    assign _3555 = cfg_t2_shift[2:2];
    assign _3554 = _3509 == _1375;
    assign _3556 = _3554 & _3555;
    assign _3562 = _3556 & _3561;
    assign _5497 = _3508 & _3562;
    assign _5498 = _5497 & _5494;
    assign _5555 = _5498 ? _5554 : t2_osr;
    assign _5624 = _3587 ? _5623 : _5555;
    assign _5625 = _3496 ? t2_osr : _5624;
    assign _5626 = _3490 ? t2_osr : _5625;
    assign _5628 = _3484 ? _423 : _5626;
    assign _106 = _5628;
    assign _107 = _106;
    always @(posedge _259) begin
        if (_257)
            t2_osr <= _423;
        else
            t2_osr <= _107;
    end
    assign _3921 = _3920[15:0];
    assign _3923 = { _3921,
                     _423 };
    assign _3917 = _3916[23:0];
    assign _3919 = { _3917,
                     _942 };
    assign _3913 = _3912[27:0];
    assign _3915 = { _3913,
                     _1050 };
    assign _3909 = _3908[29:0];
    assign _3911 = { _3909,
                     _8394 };
    assign _3905 = _3577[0:0];
    assign _3908 = _3905 ? _4898 : _4897;
    assign _3904 = _3577[1:1];
    assign _3912 = _3904 ? _3911 : _3908;
    assign _3903 = _3577[2:2];
    assign _3916 = _3903 ? _3915 : _3912;
    assign _3902 = _3577[3:3];
    assign _3920 = _3902 ? _3919 : _3916;
    assign _3901 = _3577[4:4];
    assign _3924 = _3901 ? _3923 : _3920;
    assign _3925 = _3924[15:0];
    assign _3926 = ~ _3925;
    assign _5218 = _5167 & _3926;
    assign _5213 = _5212[15:0];
    assign _5215 = { _5213,
                     _423 };
    assign _5209 = _5208[23:0];
    assign _5211 = { _5209,
                     _942 };
    assign _5205 = _5204[27:0];
    assign _5207 = { _5205,
                     _1050 };
    assign _5201 = _5200[29:0];
    assign _5203 = { _5201,
                     _8394 };
    assign _5197 = _5196[30:0];
    assign _5199 = { _5197,
                     _988 };
    assign _5196 = { _423,
                     t2_isr };
    assign _5194 = _3577[0:0];
    assign _5200 = _5194 ? _5199 : _5196;
    assign _5193 = _3577[1:1];
    assign _5204 = _5193 ? _5203 : _5200;
    assign _5192 = _3577[2:2];
    assign _5208 = _5192 ? _5207 : _5204;
    assign _5191 = _3577[3:3];
    assign _5212 = _5191 ? _5211 : _5208;
    assign _5190 = _3577[4:4];
    assign _5216 = _5190 ? _5215 : _5212;
    assign _5217 = _5216[15:0];
    assign _5219 = _5217 | _5218;
    assign _5186 = _5184[31:16];
    assign _5187 = { _423,
                     _5186 };
    assign _5182 = _5180[31:8];
    assign _5183 = { _942,
                     _5182 };
    assign _5178 = _5176[31:4];
    assign _5179 = { _1050,
                     _5178 };
    assign _5174 = _5172[31:2];
    assign _5175 = { _8394,
                     _5174 };
    assign _5170 = _5168[31:1];
    assign _5171 = { _988,
                     _5170 };
    assign _5162 = _1656 < _3577;
    assign _5159 = _1196[7:7];
    assign _5158 = _1196[6:6];
    assign _5157 = _1196[5:5];
    assign _5156 = _1196[4:4];
    assign _5155 = _1196[3:3];
    assign _5154 = _1196[2:2];
    assign _5153 = _1196[1:1];
    assign _5152 = _1196[0:0];
    always @* begin
        case (cfg_t2_in_base)
        0:
            _5160 <= _5152;
        1:
            _5160 <= _5153;
        2:
            _5160 <= _5154;
        3:
            _5160 <= _5155;
        4:
            _5160 <= _5156;
        5:
            _5160 <= _5157;
        6:
            _5160 <= _5158;
        default:
            _5160 <= _5159;
        endcase
    end
    assign _5163 = _5160 & _5162;
    assign _5150 = _1578 < _3577;
    assign _5147 = _1196[7:7];
    assign _5146 = _1196[6:6];
    assign _5145 = _1196[5:5];
    assign _5144 = _1196[4:4];
    assign _5143 = _1196[3:3];
    assign _5142 = _1196[2:2];
    assign _5141 = _1196[1:1];
    assign _5140 = _1196[0:0];
    assign _5139 = cfg_t2_in_base + _1054;
    always @* begin
        case (_5139)
        0:
            _5148 <= _5140;
        1:
            _5148 <= _5141;
        2:
            _5148 <= _5142;
        3:
            _5148 <= _5143;
        4:
            _5148 <= _5144;
        5:
            _5148 <= _5145;
        6:
            _5148 <= _5146;
        default:
            _5148 <= _5147;
        endcase
    end
    assign _5151 = _5148 & _5150;
    assign _5135 = 5'b00010;
    assign _5136 = _5135 < _3577;
    assign _5133 = _1196[7:7];
    assign _5132 = _1196[6:6];
    assign _5131 = _1196[5:5];
    assign _5130 = _1196[4:4];
    assign _5129 = _1196[3:3];
    assign _5128 = _1196[2:2];
    assign _5127 = _1196[1:1];
    assign _5126 = _1196[0:0];
    assign _5125 = cfg_t2_in_base + _8255;
    always @* begin
        case (_5125)
        0:
            _5134 <= _5126;
        1:
            _5134 <= _5127;
        2:
            _5134 <= _5128;
        3:
            _5134 <= _5129;
        4:
            _5134 <= _5130;
        5:
            _5134 <= _5131;
        6:
            _5134 <= _5132;
        default:
            _5134 <= _5133;
        endcase
    end
    assign _5137 = _5134 & _5136;
    assign _5121 = 5'b00011;
    assign _5122 = _5121 < _3577;
    assign _5119 = _1196[7:7];
    assign _5118 = _1196[6:6];
    assign _5117 = _1196[5:5];
    assign _5116 = _1196[4:4];
    assign _5115 = _1196[3:3];
    assign _5114 = _1196[2:2];
    assign _5113 = _1196[1:1];
    assign _5112 = _1196[0:0];
    assign _5111 = cfg_t2_in_base + _1375;
    always @* begin
        case (_5111)
        0:
            _5120 <= _5112;
        1:
            _5120 <= _5113;
        2:
            _5120 <= _5114;
        3:
            _5120 <= _5115;
        4:
            _5120 <= _5116;
        5:
            _5120 <= _5117;
        6:
            _5120 <= _5118;
        default:
            _5120 <= _5119;
        endcase
    end
    assign _5123 = _5120 & _5122;
    assign _5107 = 5'b00100;
    assign _5108 = _5107 < _3577;
    assign _5105 = _1196[7:7];
    assign _5104 = _1196[6:6];
    assign _5103 = _1196[5:5];
    assign _5102 = _1196[4:4];
    assign _5101 = _1196[3:3];
    assign _5100 = _1196[2:2];
    assign _5099 = _1196[1:1];
    assign _5098 = _1196[0:0];
    assign _5097 = cfg_t2_in_base + _8462;
    always @* begin
        case (_5097)
        0:
            _5106 <= _5098;
        1:
            _5106 <= _5099;
        2:
            _5106 <= _5100;
        3:
            _5106 <= _5101;
        4:
            _5106 <= _5102;
        5:
            _5106 <= _5103;
        6:
            _5106 <= _5104;
        default:
            _5106 <= _5105;
        endcase
    end
    assign _5109 = _5106 & _5108;
    assign _5093 = 5'b00101;
    assign _5094 = _5093 < _3577;
    assign _5091 = _1196[7:7];
    assign _5090 = _1196[6:6];
    assign _5089 = _1196[5:5];
    assign _5088 = _1196[4:4];
    assign _5087 = _1196[3:3];
    assign _5086 = _1196[2:2];
    assign _5085 = _1196[1:1];
    assign _5084 = _1196[0:0];
    assign _5083 = cfg_t2_in_base + _1137;
    always @* begin
        case (_5083)
        0:
            _5092 <= _5084;
        1:
            _5092 <= _5085;
        2:
            _5092 <= _5086;
        3:
            _5092 <= _5087;
        4:
            _5092 <= _5088;
        5:
            _5092 <= _5089;
        6:
            _5092 <= _5090;
        default:
            _5092 <= _5091;
        endcase
    end
    assign _5095 = _5092 & _5094;
    assign _5079 = 5'b00110;
    assign _5080 = _5079 < _3577;
    assign _5077 = _1196[7:7];
    assign _5076 = _1196[6:6];
    assign _5075 = _1196[5:5];
    assign _5074 = _1196[4:4];
    assign _5073 = _1196[3:3];
    assign _5072 = _1196[2:2];
    assign _5071 = _1196[1:1];
    assign _5070 = _1196[0:0];
    assign _5069 = cfg_t2_in_base + _1361;
    always @* begin
        case (_5069)
        0:
            _5078 <= _5070;
        1:
            _5078 <= _5071;
        2:
            _5078 <= _5072;
        3:
            _5078 <= _5073;
        4:
            _5078 <= _5074;
        5:
            _5078 <= _5075;
        6:
            _5078 <= _5076;
        default:
            _5078 <= _5077;
        endcase
    end
    assign _5081 = _5078 & _5080;
    assign _5065 = 5'b00111;
    assign _5066 = _5065 < _3577;
    assign _5063 = _1196[7:7];
    assign _5062 = _1196[6:6];
    assign _5061 = _1196[5:5];
    assign _5060 = _1196[4:4];
    assign _5059 = _1196[3:3];
    assign _5058 = _1196[2:2];
    assign _5057 = _1196[1:1];
    assign _5056 = _1196[0:0];
    assign _5634 = _1016[2:0];
    assign _5630 = 7'b1000100;
    assign _5631 = _1009 == _5630;
    assign _5629 = _1003 & _1007;
    assign _5632 = _5629 & _5631;
    assign _5633 = _5632 & _1898;
    assign _5635 = _5633 ? _5634 : cfg_t2_in_base;
    assign _108 = _5635;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_in_base <= _780;
        else
            cfg_t2_in_base <= _108;
    end
    assign _5055 = cfg_t2_in_base + _1190;
    always @* begin
        case (_5055)
        0:
            _5064 <= _5056;
        1:
            _5064 <= _5057;
        2:
            _5064 <= _5058;
        3:
            _5064 <= _5059;
        4:
            _5064 <= _5060;
        5:
            _5064 <= _5061;
        6:
            _5064 <= _5062;
        default:
            _5064 <= _5063;
        endcase
    end
    assign _5067 = _5064 & _5066;
    assign _5164 = { _5067,
                     _5081,
                     _5095,
                     _5109,
                     _5123,
                     _5137,
                     _5151,
                     _5163 };
    assign _5165 = { _942,
                     _5164 };
    assign _5052 = _121[8:7];
    always @* begin
        case (_5052)
        0:
            _5167 <= _5165;
        1:
            _5167 <= t2_x;
        2:
            _5167 <= t2_y;
        default:
            _5167 <= _423;
        endcase
    end
    assign _5168 = { _5167,
                     t2_isr };
    assign _5051 = _3577[0:0];
    assign _5172 = _5051 ? _5171 : _5168;
    assign _5050 = _3577[1:1];
    assign _5176 = _5050 ? _5175 : _5172;
    assign _5049 = _3577[2:2];
    assign _5180 = _5049 ? _5179 : _5176;
    assign _5048 = _3577[3:3];
    assign _5184 = _5048 ? _5183 : _5180;
    assign _5047 = _3577[4:4];
    assign _5188 = _5047 ? _5187 : _5184;
    assign _5189 = _5188[15:0];
    assign _4972 = cfg_t2_shift[1:1];
    assign _5220 = _4972 ? _5219 : _5189;
    assign _498 = 5'b01000;
    assign _5641 = _1016[4:0];
    assign _5637 = 7'b1000101;
    assign _5638 = _1009 == _5637;
    assign _5636 = _1003 & _1007;
    assign _5639 = _5636 & _5638;
    assign _5640 = _5639 & _1898;
    assign _5642 = _5640 ? _5641 : cfg_t2_threshold;
    assign _109 = _5642;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_threshold <= _498;
        else
            cfg_t2_threshold <= _109;
    end
    assign _3580 = { gnd,
                     cfg_t2_threshold };
    assign _3578 = { gnd,
                     _3577 };
    assign _5037 = _5035[4:0];
    assign _3575 = { gnd,
                     _3572 };
    assign _3572 = _121[3:0];
    assign _3574 = _3572 == _1050;
    assign _3577 = _3574 ? _1422 : _3575;
    assign _5034 = { gnd,
                     _3577 };
    assign _5033 = { gnd,
                     t2_isr_count };
    assign _5035 = _5033 + _5034;
    assign _5036 = _1970 < _5035;
    assign _5039 = _5036 ? _1422 : _5037;
    assign _5657 = _3583 ? _1656 : _5039;
    assign _5654 = _3541 ? t2_isr_count : _1656;
    assign _5648 = _3598 == _1375;
    assign _5650 = _5648 ? _1656 : t2_isr_count;
    assign _5651 = _3604 ? _5650 : t2_isr_count;
    assign _5646 = _3509 == _1137;
    assign _5652 = _5646 ? _5651 : t2_isr_count;
    assign _5645 = _3509 == _8462;
    assign _5655 = _5645 ? _5654 : _5652;
    assign _5644 = _3509 == _8255;
    assign _5658 = _5644 ? _5657 : _5655;
    assign _5659 = _3587 ? _5658 : t2_isr_count;
    assign _5660 = _3496 ? t2_isr_count : _5659;
    assign _5661 = _3490 ? t2_isr_count : _5660;
    assign _5663 = _3484 ? _1656 : _5661;
    assign _110 = _5663;
    assign _111 = _110;
    always @(posedge _259) begin
        if (_257)
            t2_isr_count <= _1656;
        else
            t2_isr_count <= _111;
    end
    assign _3571 = { gnd,
                     t2_isr_count };
    assign _3579 = _3571 + _3578;
    assign _3581 = _3579 < _3580;
    assign _3582 = ~ _3581;
    assign _5669 = _1016[5:0];
    assign _5665 = 7'b1001111;
    assign _5666 = _1009 == _5665;
    assign _5664 = _1003 & _1007;
    assign _5667 = _5664 & _5666;
    assign _5668 = _5667 & _1898;
    assign _5670 = _5668 ? _5669 : cfg_t2_shift;
    assign _112 = _5670;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_shift <= _931;
        else
            cfg_t2_shift <= _112;
    end
    assign _3566 = cfg_t2_shift[3:3];
    assign _3565 = _3509 == _8255;
    assign _3567 = _3565 & _3566;
    assign _3583 = _3567 & _3582;
    assign _5682 = _3583 ? _423 : _5220;
    assign _3541 = _121[8:8];
    assign _5679 = _3541 ? t2_isr : _423;
    assign _5674 = _3598 == _1375;
    assign _5675 = _5674 ? _3776 : t2_isr;
    assign _5676 = _3604 ? _5675 : t2_isr;
    assign _5673 = _3509 == _1137;
    assign _5677 = _5673 ? _5676 : t2_isr;
    assign _5672 = _3509 == _8462;
    assign _5680 = _5672 ? _5679 : _5677;
    assign _5671 = _3509 == _8255;
    assign _5683 = _5671 ? _5682 : _5680;
    assign _5684 = _3587 ? _5683 : t2_isr;
    assign _5685 = _3496 ? t2_isr : _5684;
    assign _5686 = _3490 ? t2_isr : _5685;
    assign _5688 = _3484 ? _423 : _5686;
    assign _113 = _5688;
    assign _114 = _113;
    always @(posedge _259) begin
        if (_257)
            t2_isr <= _423;
        else
            t2_isr <= _114;
    end
    assign _3757 = { _942,
                     _1196 };
    always @* begin
        case (_3601)
        0:
            _3776 <= t2_x;
        1:
            _3776 <= t2_y;
        2:
            _3776 <= _3757;
        3:
            _3776 <= t2_isr;
        4:
            _3776 <= t2_osr;
        5:
            _3776 <= _423;
        default:
            _3776 <= _3775;
        endcase
    end
    assign _5724 = _3598 == _1054;
    assign _5725 = _5724 ? _3776 : t2_y;
    assign _3601 = _121[5:3];
    assign _3603 = _3601 < _1190;
    assign _3598 = _121[8:6];
    assign _3600 = _3598 < _1190;
    assign _3604 = _3600 & _3603;
    assign _5726 = _3604 ? _5725 : t2_y;
    assign _3624 = _121[4:0];
    assign _3625 = { _712,
                     _3624 };
    assign _3612 = _121[8:7];
    assign _5720 = _3612 == _345;
    assign _5721 = _5720 ? _3625 : t2_y;
    assign _5716 = _5704 ? _5715 : t2_y;
    assign _5717 = _5703 ? _5716 : t2_y;
    assign _5695 = _3509 == _1190;
    assign _5718 = _5695 ? _5717 : t2_y;
    assign _5693 = _3509 == _1361;
    assign _5722 = _5693 ? _5721 : _5718;
    assign _5692 = _3509 == _1137;
    assign _5727 = _5692 ? _5726 : _5722;
    assign _5691 = _3509 == _1375;
    assign _5732 = _5691 ? _5731 : _5727;
    assign _5690 = _3509 == _780;
    assign _5739 = _5690 ? _5738 : _5732;
    assign _5740 = _3587 ? _5739 : t2_y;
    assign _5741 = _3496 ? t2_y : _5740;
    assign _5742 = _3490 ? t2_y : _5741;
    assign _5744 = _3484 ? _423 : _5742;
    assign _115 = _5744;
    assign _116 = _115;
    always @(posedge _259) begin
        if (_257)
            t2_y <= _423;
        else
            t2_y <= _116;
    end
    assign _5708 = _5704 ? t2_y : t2_x;
    assign _5711 = _5708 ^ _5710;
    assign _5706 = _5696 - _1054;
    assign _5707 = _5706[1:0];
    always @* begin
        case (_5707)
        0:
            _5715 <= _5711;
        1:
            _5715 <= _5712;
        2:
            _5715 <= _5713;
        default:
            _5715 <= _5714;
        endcase
    end
    assign _5704 = _121[5:5];
    assign _5750 = _5704 ? t2_x : _5715;
    assign _5701 = _8462 < _5696;
    assign _5702 = ~ _5701;
    assign _5696 = _121[8:6];
    assign _5698 = _5696 < _1054;
    assign _5699 = ~ _5698;
    assign _5703 = _5699 & _5702;
    assign _5751 = _5703 ? _5750 : t2_x;
    assign _5749 = _3509 == _1190;
    assign _5752 = _5749 ? _5751 : t2_x;
    assign _5748 = _3509 == _1361;
    assign _5756 = _5748 ? _5755 : _5752;
    assign _5747 = _3509 == _1137;
    assign _5761 = _5747 ? _5760 : _5756;
    assign _5746 = _3509 == _1375;
    assign _5765 = _5746 ? _5764 : _5761;
    assign _5745 = _3509 == _780;
    assign _5771 = _5745 ? _5770 : _5765;
    assign _5772 = _3587 ? _5771 : t2_x;
    assign _5773 = _3496 ? t2_x : _5772;
    assign _5774 = _3490 ? t2_x : _5773;
    assign _5776 = _3484 ? _423 : _5774;
    assign _117 = _5776;
    assign _118 = _117;
    always @(posedge _259) begin
        if (_257)
            t2_x <= _423;
        else
            t2_x <= _118;
    end
    assign _5780 = t2_x == _423;
    assign _5781 = ~ _5780;
    assign _5782 = ~ _5781;
    assign _5733 = _121[8:6];
    always @* begin
        case (_5733)
        0:
            _5791 <= vdd;
        1:
            _5791 <= _5782;
        2:
            _5791 <= _5781;
        3:
            _5791 <= _5786;
        4:
            _5791 <= _5785;
        5:
            _5791 <= _5788;
        6:
            _5791 <= _5789;
        default:
            _5791 <= _5790;
        endcase
    end
    assign _5778 = _3509 == _780;
    assign _5792 = _5778 & _5791;
    assign _5798 = _5792 | _5797;
    assign _5806 = _5798 ? _5805 : _5800;
    always @(posedge _259) begin
        if (_257)
            t2_pc <= _942;
        else
            t2_pc <= _120;
    end
    assign _5807 = _3587 ? _5806 : t2_pc;
    assign _5808 = _3496 ? t2_pc : _5807;
    assign _5809 = _3490 ? t2_pc : _5808;
    assign _5810 = _3484 ? cfg_t2_start : _5809;
    assign _119 = _5810;
    assign _120 = _119;
    assign _5815 = _3478 ? _5814 : _120;
    assign _5811 = ~ _3478;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram2
        ( .A_CLK(_259),
          .A_MEN(vdd),
          .A_WEN(_3478),
          .A_REN(_5811),
          .A_ADDR(_5815),
          .A_DIN(_1016),
          .A_DLY(vdd),
          .A_BM(_8302),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_942),
          .A_BIST_DIN(_423),
          .A_BIST_BM(_423),
          .A_DOUT(_5821[15:0]) );
    assign _121 = _5821;
    assign _3509 = _121[15:13];
    assign _3511 = _3509 == _1054;
    assign _3525 = _3511 & _3524;
    assign _3538 = _3525 & _3537;
    assign _3546 = _3538 | _3545;
    assign _3552 = _3546 | _3551;
    assign _3563 = _3552 | _3562;
    assign _3585 = _3563 | _3584;
    assign _3586 = ~ _3585;
    assign _3587 = _3508 & _3586;
    assign _5832 = _3587 ? _5831 : t2_delay_left;
    assign _3495 = t2_delay_left == _1050;
    assign _3496 = ~ _3495;
    assign _5835 = _3496 ? _5834 : _5832;
    assign _3490 = ~ _3489;
    assign _5836 = _3490 ? t2_delay_left : _5835;
    assign _3484 = ~ _3483;
    assign _5838 = _3484 ? _1050 : _5836;
    assign _122 = _5838;
    assign _123 = _122;
    always @(posedge _259) begin
        if (_257)
            t2_delay_left <= _1050;
        else
            t2_delay_left <= _123;
    end
    assign _3507 = t2_delay_left == _1050;
    assign _5851 = cfg_t2_clkdiv - _1302;
    assign _1898 = cfg_pair == _1315;
    assign _5840 = 7'b1001101;
    assign _5841 = _1009 == _5840;
    assign _5839 = _1003 & _1007;
    assign _5842 = _5839 & _5841;
    assign _5843 = _5842 & _1898;
    assign _5844 = _5843 ? _1016 : cfg_t2_clkdiv;
    assign _124 = _5844;
    always @(posedge _259) begin
        if (_257)
            cfg_t2_clkdiv <= _423;
        else
            cfg_t2_clkdiv <= _124;
    end
    assign _5849 = cfg_t2_clkdiv == _423;
    assign _5853 = _5849 ? _423 : _5851;
    assign _5847 = t2_div_count - _1302;
    assign _5854 = _3489 ? _5853 : _5847;
    assign _5845 = ~ _3483;
    assign _5856 = _5845 ? _423 : _5854;
    assign _125 = _5856;
    always @(posedge _259) begin
        if (_257)
            t2_div_count <= _423;
        else
            t2_div_count <= _125;
    end
    assign _3489 = t2_div_count == _423;
    assign _3477 = ~ _3475;
    assign _3476 = _1027[2:2];
    assign _3478 = _3476 & _3477;
    always @(posedge _259) begin
        if (_257)
            t2_loaded <= _988;
        else
            t2_loaded <= _3478;
    end
    assign _3482 = ~ t2_loaded;
    assign _3475 = cfg_ctrl[3:3];
    assign _3483 = _3475 & _3482;
    assign _3505 = _3483 & _3489;
    assign _3508 = _3505 & _3507;
    assign _5859 = _3508 & _5858;
    assign _5861 = _5859 & _5860;
    assign _5863 = _5861 & _5862;
    assign _5865 = _5863 | _5864;
    assign _126 = _5865;
    assign _571 = _126 & _570;
    assign _5867 = { _8394,
                     _571 };
    assign _5868 = t2_rx_level + _5867;
    assign _5886 = _5868 - _5885;
    assign _127 = _5886;
    always @(posedge _259) begin
        if (_257)
            t2_rx_level <= _780;
        else
            t2_rx_level <= _127;
    end
    assign _5897 = t2_rx_level == _780;
    assign _5898 = ~ _5897;
    assign _5894 = cfg_pair == _1315;
    assign _5890 = 7'b1001001;
    assign _5891 = _437 == _5890;
    assign _5887 = _436[7:7];
    assign _5888 = ~ _5887;
    assign _5889 = _994 & _5888;
    assign _5892 = _5889 & _5891;
    assign _5895 = _5892 & _5894;
    assign _5899 = _5895 & _5898;
    assign _128 = _5899;
    assign _5876 = _128 & _5875;
    assign _5880 = _5876 | _5879;
    assign _5884 = _5880 & _5883;
    assign _5902 = _5884 ? _5901 : t2_rx_rd;
    assign _129 = _5902;
    always @(posedge _259) begin
        if (_257)
            t2_rx_rd <= _8394;
        else
            t2_rx_rd <= _129;
    end
    always @* begin
        case (t2_rx_rd)
        0:
            _597 <= t2_rx_mem_0;
        1:
            _597 <= t2_rx_mem_1;
        2:
            _597 <= t2_rx_mem_2;
        default:
            _597 <= t2_rx_mem_3;
        endcase
    end
    assign _772 = t1_rx_wr == _1278;
    assign _773 = _749 & _772;
    always @(posedge _259) begin
        if (_257)
            t1_rx_mem_3 <= _423;
        else
            if (_773)
                t1_rx_mem_3 <= _131;
    end
    assign _766 = t1_rx_wr == _345;
    assign _767 = _749 & _766;
    always @(posedge _259) begin
        if (_257)
            t1_rx_mem_2 <= _423;
        else
            if (_767)
                t1_rx_mem_2 <= _131;
    end
    assign _760 = t1_rx_wr == _342;
    assign _761 = _749 & _760;
    always @(posedge _259) begin
        if (_257)
            t1_rx_mem_1 <= _423;
        else
            if (_761)
                t1_rx_mem_1 <= _131;
    end
    assign _5904 = t1_rx_wr + _342;
    assign _5905 = _749 ? _5904 : t1_rx_wr;
    assign _130 = _5905;
    always @(posedge _259) begin
        if (_257)
            t1_rx_wr <= _8394;
        else
            t1_rx_wr <= _130;
    end
    assign _754 = t1_rx_wr == _8394;
    assign _755 = _749 & _754;
    assign _6199 = _6198[15:0];
    assign _6201 = { _6199,
                     _423 };
    assign _6195 = _6194[23:0];
    assign _6197 = { _6195,
                     _942 };
    assign _6191 = _6190[27:0];
    assign _6193 = { _6191,
                     _1050 };
    assign _6187 = _6186[29:0];
    assign _6189 = { _6187,
                     _8394 };
    assign _6183 = _5975[0:0];
    assign _6186 = _6183 ? _4898 : _4897;
    assign _6182 = _5975[1:1];
    assign _6190 = _6182 ? _6189 : _6186;
    assign _6181 = _5975[2:2];
    assign _6194 = _6181 ? _6193 : _6190;
    assign _6180 = _5975[3:3];
    assign _6198 = _6180 ? _6197 : _6194;
    assign _6179 = _5975[4:4];
    assign _6202 = _6179 ? _6201 : _6198;
    assign _6203 = _6202[15:0];
    assign _6204 = ~ _6203;
    assign _6205 = _6156 & _6204;
    assign _6175 = _6173[31:16];
    assign _6176 = { _423,
                     _6175 };
    assign _6171 = _6169[31:8];
    assign _6172 = { _942,
                     _6171 };
    assign _6167 = _6165[31:4];
    assign _6168 = { _1050,
                     _6167 };
    assign _6163 = _6161[31:2];
    assign _6164 = { _8394,
                     _6163 };
    assign _6159 = _6157[31:1];
    assign _6160 = { _988,
                     _6159 };
    assign _6157 = { _423,
                     _6156 };
    assign _5981 = _5976[0:0];
    assign _6161 = _5981 ? _6160 : _6157;
    assign _5980 = _5976[1:1];
    assign _6165 = _5980 ? _6164 : _6161;
    assign _5979 = _5976[2:2];
    assign _6169 = _5979 ? _6168 : _6165;
    assign _5978 = _5976[3:3];
    assign _6173 = _5978 ? _6172 : _6169;
    assign _5976 = _1422 - _5975;
    assign _5977 = _5976[4:4];
    assign _6177 = _5977 ? _6176 : _6173;
    assign _6178 = _6177[15:0];
    assign _6206 = _5908 ? _6205 : _6178;
    assign _5959 = _5958[15:0];
    assign _5961 = { _5959,
                     _423 };
    assign _5955 = _5954[23:0];
    assign _5957 = { _5955,
                     _942 };
    assign _5951 = _5950[27:0];
    assign _5953 = { _5951,
                     _1050 };
    assign _5947 = _5946[29:0];
    assign _5949 = { _5947,
                     _8394 };
    assign _5943 = t1_isr_count[0:0];
    assign _5946 = _5943 ? _4898 : _4897;
    assign _5942 = t1_isr_count[1:1];
    assign _5950 = _5942 ? _5949 : _5946;
    assign _5941 = t1_isr_count[2:2];
    assign _5954 = _5941 ? _5953 : _5950;
    assign _5940 = t1_isr_count[3:3];
    assign _5958 = _5940 ? _5957 : _5954;
    assign _5939 = t1_isr_count[4:4];
    assign _5962 = _5939 ? _5961 : _5958;
    assign _5963 = _5962[15:0];
    assign _5964 = ~ _5963;
    assign _5965 = t1_isr & _5964;
    assign _5935 = _5933[31:16];
    assign _5936 = { _423,
                     _5935 };
    assign _5931 = _5929[31:8];
    assign _5932 = { _942,
                     _5931 };
    assign _5927 = _5925[31:4];
    assign _5928 = { _1050,
                     _5927 };
    assign _5923 = _5921[31:2];
    assign _5924 = { _8394,
                     _5923 };
    assign _5919 = _5917[31:1];
    assign _5920 = { _988,
                     _5919 };
    assign _5917 = { _423,
                     t1_isr };
    assign _5915 = _5910[0:0];
    assign _5921 = _5915 ? _5920 : _5917;
    assign _5914 = _5910[1:1];
    assign _5925 = _5914 ? _5924 : _5921;
    assign _5913 = _5910[2:2];
    assign _5929 = _5913 ? _5928 : _5925;
    assign _5912 = _5910[3:3];
    assign _5933 = _5912 ? _5932 : _5929;
    assign _5910 = _1422 - t1_isr_count;
    assign _5911 = _5910[4:4];
    assign _5937 = _5911 ? _5936 : _5933;
    assign _5938 = _5937[15:0];
    assign _5966 = _5908 ? _5965 : _5938;
    assign _5907 = _2748 == _8255;
    assign _6207 = _5907 ? _6206 : _5966;
    assign _131 = _6207;
    always @(posedge _259) begin
        if (_257)
            t1_rx_mem_0 <= _423;
        else
            if (_755)
                t1_rx_mem_0 <= _131;
    end
    assign _6224 = t1_rx_rd + _342;
    assign _6225 = _6222 ? _6224 : t1_rx_rd;
    assign _132 = _6225;
    always @(posedge _259) begin
        if (_257)
            t1_rx_rd <= _8394;
        else
            t1_rx_rd <= _132;
    end
    always @* begin
        case (t1_rx_rd)
        0:
            _775 <= t1_rx_mem_0;
        1:
            _775 <= t1_rx_mem_1;
        2:
            _775 <= t1_rx_mem_2;
        default:
            _775 <= t1_rx_mem_3;
        endcase
    end
    assign _551 = t0_rx_wr == _1278;
    assign _552 = _528 & _551;
    always @(posedge _259) begin
        if (_257)
            t0_rx_mem_3 <= _423;
        else
            if (_552)
                t0_rx_mem_3 <= _141;
    end
    assign _545 = t0_rx_wr == _345;
    assign _546 = _528 & _545;
    always @(posedge _259) begin
        if (_257)
            t0_rx_mem_2 <= _423;
        else
            if (_546)
                t0_rx_mem_2 <= _141;
    end
    assign _539 = t0_rx_wr == _342;
    assign _540 = _528 & _539;
    always @(posedge _259) begin
        if (_257)
            t0_rx_mem_1 <= _423;
        else
            if (_540)
                t0_rx_mem_1 <= _141;
    end
    assign _6227 = t0_rx_wr + _342;
    assign _6228 = _528 ? _6227 : t0_rx_wr;
    assign _133 = _6228;
    always @(posedge _259) begin
        if (_257)
            t0_rx_wr <= _8394;
        else
            t0_rx_wr <= _133;
    end
    assign _533 = t0_rx_wr == _8394;
    assign _534 = _528 & _533;
    assign _6465 = _6464[15:0];
    assign _6467 = { _6465,
                     _423 };
    assign _6461 = _6460[23:0];
    assign _6463 = { _6461,
                     _942 };
    assign _6457 = _6456[27:0];
    assign _6459 = { _6457,
                     _1050 };
    assign _6453 = _6452[29:0];
    assign _6455 = { _6453,
                     _8394 };
    assign _6449 = _6339[0:0];
    assign _6452 = _6449 ? _4898 : _4897;
    assign _6448 = _6339[1:1];
    assign _6456 = _6448 ? _6455 : _6452;
    assign _6447 = _6339[2:2];
    assign _6460 = _6447 ? _6459 : _6456;
    assign _6446 = _6339[3:3];
    assign _6464 = _6446 ? _6463 : _6460;
    assign _6445 = _6339[4:4];
    assign _6468 = _6445 ? _6467 : _6464;
    assign _6469 = _6468[15:0];
    assign _6470 = ~ _6469;
    assign _6471 = _6305 & _6470;
    assign _6441 = _6439[31:16];
    assign _6442 = { _423,
                     _6441 };
    assign _6437 = _6435[31:8];
    assign _6438 = { _942,
                     _6437 };
    assign _6433 = _6431[31:4];
    assign _6434 = { _1050,
                     _6433 };
    assign _6429 = _6427[31:2];
    assign _6430 = { _8394,
                     _6429 };
    assign _6425 = _6423[31:1];
    assign _6426 = { _988,
                     _6425 };
    assign _6423 = { _423,
                     _6305 };
    assign _6421 = _6416[0:0];
    assign _6427 = _6421 ? _6426 : _6423;
    assign _6420 = _6416[1:1];
    assign _6431 = _6420 ? _6430 : _6427;
    assign _6419 = _6416[2:2];
    assign _6435 = _6419 ? _6434 : _6431;
    assign _6418 = _6416[3:3];
    assign _6439 = _6418 ? _6438 : _6435;
    assign _6416 = _1422 - _6339;
    assign _6417 = _6416[4:4];
    assign _6443 = _6417 ? _6442 : _6439;
    assign _6444 = _6443[15:0];
    assign _6472 = _1390 ? _6471 : _6444;
    assign _6407 = _6406[15:0];
    assign _6409 = { _6407,
                     _423 };
    assign _6403 = _6402[23:0];
    assign _6405 = { _6403,
                     _942 };
    assign _6399 = _6398[27:0];
    assign _6401 = { _6399,
                     _1050 };
    assign _6395 = _6394[29:0];
    assign _6397 = { _6395,
                     _8394 };
    assign _6391 = t0_isr_count[0:0];
    assign _6394 = _6391 ? _4898 : _4897;
    assign _6390 = t0_isr_count[1:1];
    assign _6398 = _6390 ? _6397 : _6394;
    assign _6389 = t0_isr_count[2:2];
    assign _6402 = _6389 ? _6401 : _6398;
    assign _6388 = t0_isr_count[3:3];
    assign _6406 = _6388 ? _6405 : _6402;
    assign _6387 = t0_isr_count[4:4];
    assign _6410 = _6387 ? _6409 : _6406;
    assign _6411 = _6410[15:0];
    assign _6412 = ~ _6411;
    assign _6413 = t0_isr & _6412;
    assign _6383 = _6381[31:16];
    assign _6384 = { _423,
                     _6383 };
    assign _6379 = _6377[31:8];
    assign _6380 = { _942,
                     _6379 };
    assign _6375 = _6373[31:4];
    assign _6376 = { _1050,
                     _6375 };
    assign _6371 = _6369[31:2];
    assign _6372 = { _8394,
                     _6371 };
    assign _6367 = _6365[31:1];
    assign _6368 = { _988,
                     _6367 };
    assign _1415 = _1414[15:0];
    assign _1417 = { _1415,
                     _423 };
    assign _1411 = _1410[23:0];
    assign _1413 = { _1411,
                     _942 };
    assign _1407 = _1406[27:0];
    assign _1409 = { _1407,
                     _1050 };
    assign _1403 = _1402[29:0];
    assign _1405 = { _1403,
                     _8394 };
    assign _1399 = _1261[0:0];
    assign _1402 = _1399 ? _4898 : _4897;
    assign _1398 = _1261[1:1];
    assign _1406 = _1398 ? _1405 : _1402;
    assign _1397 = _1261[2:2];
    assign _1410 = _1397 ? _1409 : _1406;
    assign _1396 = _1261[3:3];
    assign _1414 = _1396 ? _1413 : _1410;
    assign _1395 = _1261[4:4];
    assign _1418 = _1395 ? _1417 : _1414;
    assign _1419 = _1418[15:0];
    assign _1420 = ~ _1419;
    assign _6303 = _1574 & _1420;
    assign _6298 = _6297[15:0];
    assign _6300 = { _6298,
                     _423 };
    assign _6294 = _6293[23:0];
    assign _6296 = { _6294,
                     _942 };
    assign _6290 = _6289[27:0];
    assign _6292 = { _6290,
                     _1050 };
    assign _6286 = _6285[29:0];
    assign _6288 = { _6286,
                     _8394 };
    assign _6282 = _6281[30:0];
    assign _6284 = { _6282,
                     _988 };
    assign _6281 = { _423,
                     t0_isr };
    assign _6279 = _1261[0:0];
    assign _6285 = _6279 ? _6284 : _6281;
    assign _6278 = _1261[1:1];
    assign _6289 = _6278 ? _6288 : _6285;
    assign _6277 = _1261[2:2];
    assign _6293 = _6277 ? _6292 : _6289;
    assign _6276 = _1261[3:3];
    assign _6297 = _6276 ? _6296 : _6293;
    assign _6275 = _1261[4:4];
    assign _6301 = _6275 ? _6300 : _6297;
    assign _6302 = _6301[15:0];
    assign _6304 = _6302 | _6303;
    assign _6271 = _6269[31:16];
    assign _6272 = { _423,
                     _6271 };
    assign _6267 = _6265[31:8];
    assign _6268 = { _942,
                     _6267 };
    assign _6263 = _6261[31:4];
    assign _6264 = { _1050,
                     _6263 };
    assign _6259 = _6257[31:2];
    assign _6260 = { _8394,
                     _6259 };
    assign _6255 = _6253[31:1];
    assign _6256 = { _988,
                     _6255 };
    assign _1563 = _1656 < _1261;
    assign _1560 = _1196[7:7];
    assign _1559 = _1196[6:6];
    assign _1558 = _1196[5:5];
    assign _1557 = _1196[4:4];
    assign _1556 = _1196[3:3];
    assign _1555 = _1196[2:2];
    assign _1554 = _1196[1:1];
    assign _1553 = _1196[0:0];
    always @* begin
        case (cfg_t0_in_base)
        0:
            _1561 <= _1553;
        1:
            _1561 <= _1554;
        2:
            _1561 <= _1555;
        3:
            _1561 <= _1556;
        4:
            _1561 <= _1557;
        5:
            _1561 <= _1558;
        6:
            _1561 <= _1559;
        default:
            _1561 <= _1560;
        endcase
    end
    assign _1564 = _1561 & _1563;
    assign _1551 = _1578 < _1261;
    assign _1548 = _1196[7:7];
    assign _1547 = _1196[6:6];
    assign _1546 = _1196[5:5];
    assign _1545 = _1196[4:4];
    assign _1544 = _1196[3:3];
    assign _1543 = _1196[2:2];
    assign _1542 = _1196[1:1];
    assign _1541 = _1196[0:0];
    assign _1540 = cfg_t0_in_base + _1054;
    always @* begin
        case (_1540)
        0:
            _1549 <= _1541;
        1:
            _1549 <= _1542;
        2:
            _1549 <= _1543;
        3:
            _1549 <= _1544;
        4:
            _1549 <= _1545;
        5:
            _1549 <= _1546;
        6:
            _1549 <= _1547;
        default:
            _1549 <= _1548;
        endcase
    end
    assign _1552 = _1549 & _1551;
    assign _1537 = _5135 < _1261;
    assign _1534 = _1196[7:7];
    assign _1533 = _1196[6:6];
    assign _1532 = _1196[5:5];
    assign _1531 = _1196[4:4];
    assign _1530 = _1196[3:3];
    assign _1529 = _1196[2:2];
    assign _1528 = _1196[1:1];
    assign _1527 = _1196[0:0];
    assign _1526 = cfg_t0_in_base + _8255;
    always @* begin
        case (_1526)
        0:
            _1535 <= _1527;
        1:
            _1535 <= _1528;
        2:
            _1535 <= _1529;
        3:
            _1535 <= _1530;
        4:
            _1535 <= _1531;
        5:
            _1535 <= _1532;
        6:
            _1535 <= _1533;
        default:
            _1535 <= _1534;
        endcase
    end
    assign _1538 = _1535 & _1537;
    assign _1523 = _5121 < _1261;
    assign _1520 = _1196[7:7];
    assign _1519 = _1196[6:6];
    assign _1518 = _1196[5:5];
    assign _1517 = _1196[4:4];
    assign _1516 = _1196[3:3];
    assign _1515 = _1196[2:2];
    assign _1514 = _1196[1:1];
    assign _1513 = _1196[0:0];
    assign _1512 = cfg_t0_in_base + _1375;
    always @* begin
        case (_1512)
        0:
            _1521 <= _1513;
        1:
            _1521 <= _1514;
        2:
            _1521 <= _1515;
        3:
            _1521 <= _1516;
        4:
            _1521 <= _1517;
        5:
            _1521 <= _1518;
        6:
            _1521 <= _1519;
        default:
            _1521 <= _1520;
        endcase
    end
    assign _1524 = _1521 & _1523;
    assign _1509 = _5107 < _1261;
    assign _1506 = _1196[7:7];
    assign _1505 = _1196[6:6];
    assign _1504 = _1196[5:5];
    assign _1503 = _1196[4:4];
    assign _1502 = _1196[3:3];
    assign _1501 = _1196[2:2];
    assign _1500 = _1196[1:1];
    assign _1499 = _1196[0:0];
    assign _1498 = cfg_t0_in_base + _8462;
    always @* begin
        case (_1498)
        0:
            _1507 <= _1499;
        1:
            _1507 <= _1500;
        2:
            _1507 <= _1501;
        3:
            _1507 <= _1502;
        4:
            _1507 <= _1503;
        5:
            _1507 <= _1504;
        6:
            _1507 <= _1505;
        default:
            _1507 <= _1506;
        endcase
    end
    assign _1510 = _1507 & _1509;
    assign _1495 = _5093 < _1261;
    assign _1492 = _1196[7:7];
    assign _1491 = _1196[6:6];
    assign _1490 = _1196[5:5];
    assign _1489 = _1196[4:4];
    assign _1488 = _1196[3:3];
    assign _1487 = _1196[2:2];
    assign _1486 = _1196[1:1];
    assign _1485 = _1196[0:0];
    assign _1484 = cfg_t0_in_base + _1137;
    always @* begin
        case (_1484)
        0:
            _1493 <= _1485;
        1:
            _1493 <= _1486;
        2:
            _1493 <= _1487;
        3:
            _1493 <= _1488;
        4:
            _1493 <= _1489;
        5:
            _1493 <= _1490;
        6:
            _1493 <= _1491;
        default:
            _1493 <= _1492;
        endcase
    end
    assign _1496 = _1493 & _1495;
    assign _1481 = _5079 < _1261;
    assign _1478 = _1196[7:7];
    assign _1477 = _1196[6:6];
    assign _1476 = _1196[5:5];
    assign _1475 = _1196[4:4];
    assign _1474 = _1196[3:3];
    assign _1473 = _1196[2:2];
    assign _1472 = _1196[1:1];
    assign _1471 = _1196[0:0];
    assign _1470 = cfg_t0_in_base + _1361;
    always @* begin
        case (_1470)
        0:
            _1479 <= _1471;
        1:
            _1479 <= _1472;
        2:
            _1479 <= _1473;
        3:
            _1479 <= _1474;
        4:
            _1479 <= _1475;
        5:
            _1479 <= _1476;
        6:
            _1479 <= _1477;
        default:
            _1479 <= _1478;
        endcase
    end
    assign _1482 = _1479 & _1481;
    assign _1467 = _5065 < _1261;
    assign _1464 = _1196[7:7];
    assign _1463 = _1196[6:6];
    assign _1462 = _1196[5:5];
    assign _1461 = _1196[4:4];
    assign _1460 = _1196[3:3];
    assign _1459 = _1196[2:2];
    assign _1458 = _1196[1:1];
    assign _1457 = _1196[0:0];
    assign _6234 = _1016[2:0];
    assign _6231 = _1009 == _5630;
    assign _6229 = _1003 & _1007;
    assign _6232 = _6229 & _6231;
    assign _6233 = _6232 & _1014;
    assign _6235 = _6233 ? _6234 : cfg_t0_in_base;
    assign _134 = _6235;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_in_base <= _780;
        else
            cfg_t0_in_base <= _134;
    end
    assign _1456 = cfg_t0_in_base + _1190;
    always @* begin
        case (_1456)
        0:
            _1465 <= _1457;
        1:
            _1465 <= _1458;
        2:
            _1465 <= _1459;
        3:
            _1465 <= _1460;
        4:
            _1465 <= _1461;
        5:
            _1465 <= _1462;
        6:
            _1465 <= _1463;
        default:
            _1465 <= _1464;
        endcase
    end
    assign _1468 = _1465 & _1467;
    assign _1565 = { _1468,
                     _1482,
                     _1496,
                     _1510,
                     _1524,
                     _1538,
                     _1552,
                     _1564 };
    assign _1566 = { _942,
                     _1565 };
    assign _1453 = _238[8:7];
    always @* begin
        case (_1453)
        0:
            _1574 <= _1566;
        1:
            _1574 <= t0_x;
        2:
            _1574 <= t0_y;
        default:
            _1574 <= _423;
        endcase
    end
    assign _6253 = { _1574,
                     t0_isr };
    assign _6252 = _1261[0:0];
    assign _6257 = _6252 ? _6256 : _6253;
    assign _6251 = _1261[1:1];
    assign _6261 = _6251 ? _6260 : _6257;
    assign _6250 = _1261[2:2];
    assign _6265 = _6250 ? _6264 : _6261;
    assign _6249 = _1261[3:3];
    assign _6269 = _6249 ? _6268 : _6265;
    assign _6248 = _1261[4:4];
    assign _6273 = _6248 ? _6272 : _6269;
    assign _6274 = _6273[15:0];
    assign _6305 = _1390 ? _6304 : _6274;
    assign _6307 = _1267 ? _423 : _6305;
    assign _6246 = _1225 ? t0_isr : _423;
    assign _6241 = _1352 == _1375;
    assign _6242 = _6241 ? _2061 : t0_isr;
    assign _6243 = _1358 ? _6242 : t0_isr;
    assign _6239 = _1053 == _1137;
    assign _6244 = _6239 ? _6243 : t0_isr;
    assign _6238 = _1053 == _8462;
    assign _6247 = _6238 ? _6246 : _6244;
    assign _6237 = _1053 == _8255;
    assign _6308 = _6237 ? _6307 : _6247;
    assign _6309 = _1271 ? _6308 : t0_isr;
    assign _6310 = _1048 ? t0_isr : _6309;
    assign _6311 = _1042 ? t0_isr : _6310;
    assign _6313 = _1036 ? _423 : _6311;
    assign _135 = _6313;
    assign _136 = _135;
    always @(posedge _259) begin
        if (_257)
            t0_isr <= _423;
        else
            t0_isr <= _136;
    end
    assign _6365 = { _423,
                     t0_isr };
    assign _6363 = _6358[0:0];
    assign _6369 = _6363 ? _6368 : _6365;
    assign _6362 = _6358[1:1];
    assign _6373 = _6362 ? _6372 : _6369;
    assign _6361 = _6358[2:2];
    assign _6377 = _6361 ? _6376 : _6373;
    assign _6360 = _6358[3:3];
    assign _6381 = _6360 ? _6380 : _6377;
    assign _6337 = _6335[4:0];
    assign _6334 = { gnd,
                     _1261 };
    assign _6333 = { gnd,
                     t0_isr_count };
    assign _6335 = _6333 + _6334;
    assign _6336 = _1970 < _6335;
    assign _6339 = _6336 ? _1422 : _6337;
    assign _6319 = _1016[4:0];
    assign _6316 = _1009 == _5637;
    assign _6314 = _1003 & _1007;
    assign _6317 = _6314 & _6316;
    assign _6318 = _6317 & _1014;
    assign _6320 = _6318 ? _6319 : cfg_t0_threshold;
    assign _137 = _6320;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_threshold <= _498;
        else
            cfg_t0_threshold <= _137;
    end
    assign _1264 = { gnd,
                     cfg_t0_threshold };
    assign _1259 = { gnd,
                     _1256 };
    assign _1256 = _238[3:0];
    assign _1258 = _1256 == _1050;
    assign _1261 = _1258 ? _1422 : _1259;
    assign _1262 = { gnd,
                     _1261 };
    assign _1255 = { gnd,
                     t0_isr_count };
    assign _1263 = _1255 + _1262;
    assign _1265 = _1263 < _1264;
    assign _1266 = ~ _1265;
    assign _1250 = cfg_t0_shift[3:3];
    assign _1249 = _1053 == _8255;
    assign _1251 = _1249 & _1250;
    assign _1267 = _1251 & _1266;
    assign _6341 = _1267 ? _1656 : _6339;
    assign _1225 = _238[8:8];
    assign _6330 = _1225 ? t0_isr_count : _1656;
    assign _6324 = _1352 == _1375;
    assign _6326 = _6324 ? _1656 : t0_isr_count;
    assign _6327 = _1358 ? _6326 : t0_isr_count;
    assign _6323 = _1053 == _1137;
    assign _6328 = _6323 ? _6327 : t0_isr_count;
    assign _6322 = _1053 == _8462;
    assign _6331 = _6322 ? _6330 : _6328;
    assign _6321 = _1053 == _8255;
    assign _6342 = _6321 ? _6341 : _6331;
    assign _6343 = _1271 ? _6342 : t0_isr_count;
    assign _6344 = _1048 ? t0_isr_count : _6343;
    assign _6345 = _1042 ? t0_isr_count : _6344;
    assign _6347 = _1036 ? _1656 : _6345;
    assign _138 = _6347;
    assign _139 = _138;
    always @(posedge _259) begin
        if (_257)
            t0_isr_count <= _1656;
        else
            t0_isr_count <= _139;
    end
    assign _6358 = _1422 - t0_isr_count;
    assign _6359 = _6358[4:4];
    assign _6385 = _6359 ? _6384 : _6381;
    assign _6386 = _6385[15:0];
    assign _6353 = _1016[5:0];
    assign _6350 = _1009 == _5665;
    assign _6348 = _1003 & _1007;
    assign _6351 = _6348 & _6350;
    assign _6352 = _6351 & _1014;
    assign _6354 = _6352 ? _6353 : cfg_t0_shift;
    assign _140 = _6354;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_shift <= _931;
        else
            cfg_t0_shift <= _140;
    end
    assign _1390 = cfg_t0_shift[1:1];
    assign _6414 = _1390 ? _6413 : _6386;
    assign _6356 = _1053 == _8255;
    assign _6473 = _6356 ? _6472 : _6414;
    assign _141 = _6473;
    always @(posedge _259) begin
        if (_257)
            t0_rx_mem_0 <= _423;
        else
            if (_534)
                t0_rx_mem_0 <= _141;
    end
    assign _7125 = t0_rx_rd + _342;
    assign _7122 = ~ _7103;
    assign _7119 = _1925 == _8394;
    assign _7120 = _248 & _7119;
    assign _7115 = ~ _6698;
    assign _7111 = _1925 == _8394;
    assign _7109 = _867 == _345;
    assign _7112 = _7109 & _7111;
    assign _7113 = ~ _7112;
    assign _6484 = t0_rx_level == _780;
    assign _6485 = ~ _6484;
    assign _6481 = cfg_pair == _988;
    assign _6478 = _437 == _5890;
    assign _6474 = _436[7:7];
    assign _6475 = ~ _6474;
    assign _6476 = _994 & _6475;
    assign _6479 = _6476 & _6478;
    assign _6482 = _6479 & _6481;
    assign _6486 = _6482 & _6485;
    assign _142 = _6486;
    assign _7114 = _142 & _7113;
    assign _7116 = _7114 & _7115;
    assign _6712 = ~ _2783;
    assign _7092 = ~ _2783;
    assign _7089 = _2748 == _8462;
    assign _7065 = t1_delay_left - _8319;
    assign _7059 = _7057[3:2];
    assign _7060 = { _8394,
                     _7059 };
    assign _7054 = _2741[0:0];
    assign _7057 = _7054 ? _8311 : _8310;
    assign _6492 = _1016[5:0];
    assign _6489 = _1009 == _4237;
    assign _6487 = _1003 & _1007;
    assign _6490 = _6487 & _6489;
    assign _6491 = _6490 & _1914;
    assign _6493 = _6491 ? _6492 : cfg_t1_sideset;
    assign _143 = _6493;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_sideset <= _931;
        else
            cfg_t1_sideset <= _143;
    end
    assign _2741 = cfg_t1_sideset[5:4];
    assign _7053 = _2741[1:1];
    assign _7061 = _7053 ? _7060 : _7057;
    assign _3330 = _184[12:9];
    assign _7062 = _3330 & _7061;
    assign _2823 = _2822 & _747;
    assign _6220 = t1_rx_level == _780;
    assign _6221 = ~ _6220;
    assign _6216 = _1925 == _342;
    assign _6217 = _248 & _6216;
    assign _6211 = _1925 == _342;
    assign _6209 = _867 == _345;
    assign _6212 = _6209 & _6211;
    assign _6213 = ~ _6212;
    assign _6504 = t1_rx_level == _780;
    assign _6505 = ~ _6504;
    assign _6501 = cfg_pair == _988;
    assign _437 = _436[6:0];
    assign _6498 = _437 == _4954;
    assign _6494 = _436[7:7];
    assign _6495 = ~ _6494;
    assign _993 = host_bit_count == _5065;
    assign _994 = _421 & _993;
    assign _6496 = _994 & _6495;
    assign _6499 = _6496 & _6498;
    assign _6502 = _6499 & _6501;
    assign _6506 = _6502 & _6505;
    assign _144 = _6506;
    assign _6214 = _144 & _6213;
    assign _6218 = _6214 | _6217;
    assign _6222 = _6218 & _6221;
    assign _6520 = { _8394,
                     _6222 };
    assign _748 = ~ _747;
    assign _6514 = _2826 & _2822;
    assign _6512 = ~ _747;
    assign _6510 = ~ _2780;
    assign _6508 = _2748 == _8462;
    assign _6509 = _2747 & _6508;
    assign _6511 = _6509 & _6510;
    assign _6513 = _6511 & _6512;
    assign _6515 = _6513 | _6514;
    assign _145 = _6515;
    assign _749 = _145 & _748;
    assign _6517 = { _8394,
                     _749 };
    assign _6518 = t1_rx_level + _6517;
    assign _6521 = _6518 - _6520;
    assign _146 = _6521;
    always @(posedge _259) begin
        if (_257)
            t1_rx_level <= _780;
        else
            t1_rx_level <= _146;
    end
    assign _747 = t1_rx_level == _8462;
    assign _2788 = ~ _2780;
    assign _2787 = _2748 == _8462;
    assign _2789 = _2787 & _2788;
    assign _2790 = _2789 & _747;
    assign _2779 = _2748 == _8462;
    assign _2781 = _2779 & _2780;
    assign _2784 = _2781 & _2783;
    assign _2776 = ~ _2775;
    assign _2763 = ~ _2762;
    assign _5813 = _1009[5:0];
    assign _5812 = cfg_load[1:0];
    assign _5814 = { _5812,
                     _5813 };
    assign _7037 = _184[5:0];
    assign _6527 = _1016[7:0];
    assign _6524 = _1009 == _4244;
    assign _6522 = _1003 & _1007;
    assign _6525 = _6522 & _6524;
    assign _6526 = _6525 & _1914;
    assign _6528 = _6526 ? _6527 : cfg_t1_start;
    assign _147 = _6528;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_start <= _942;
        else
            cfg_t1_start <= _147;
    end
    assign _6542 = cfg_t1_start[7:6];
    assign _6536 = _184[1:0];
    assign _6535 = _2851 == _1278;
    assign _6537 = _6535 ? _6536 : t1_page;
    assign _6533 = _2748 == _1361;
    assign _6538 = _6533 ? _6537 : t1_page;
    assign _6539 = _2826 ? _6538 : t1_page;
    assign _6540 = _2735 ? t1_page : _6539;
    assign _6541 = _2729 ? t1_page : _6540;
    assign _6543 = _2723 ? _6542 : _6541;
    assign _148 = _6543;
    assign _149 = _148;
    always @(posedge _259) begin
        if (_257)
            t1_page <= _8394;
        else
            t1_page <= _149;
    end
    assign _7038 = { t1_page,
                     _7037 };
    assign _6549 = _1016[7:0];
    assign _6546 = _1009 == _4372;
    assign _6544 = _1003 & _1007;
    assign _6547 = _6544 & _6546;
    assign _6548 = _6547 & _1914;
    assign _6550 = _6548 ? _6549 : cfg_t1_timeout_vector;
    assign _150 = _6550;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_timeout_vector <= _942;
        else
            cfg_t1_timeout_vector <= _150;
    end
    assign _7036 = _2748 == _780;
    assign _7039 = _7036 ? _7038 : cfg_t1_timeout_vector;
    assign _7034 = t1_pc + _8288;
    assign _6559 = _2772 - _1302;
    assign _6560 = _6557 ? _6559 : t1_wait_count;
    assign _6561 = _2735 ? t1_wait_count : _6560;
    assign _6562 = _2729 ? t1_wait_count : _6561;
    assign _6564 = _2723 ? _423 : _6562;
    assign _151 = _6564;
    assign _152 = _151;
    always @(posedge _259) begin
        if (_257)
            t1_wait_count <= _423;
        else
            t1_wait_count <= _152;
    end
    assign _6567 = _1009 == _4393;
    assign _6565 = _1003 & _1007;
    assign _6568 = _6565 & _6567;
    assign _6569 = _6568 & _1914;
    assign _6570 = _6569 ? _1016 : cfg_t1_timeout;
    assign _153 = _6570;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_timeout <= _423;
        else
            cfg_t1_timeout <= _153;
    end
    assign _6556 = ~ _2774;
    assign _6553 = ~ _2762;
    assign _6552 = _2748 == _1054;
    assign _6554 = _6552 & _6553;
    assign _6555 = _6554 & _2765;
    assign _6557 = _6555 & _6556;
    assign _6572 = _6557 ? _1315 : t1_waiting;
    assign _6574 = _2826 ? _988 : _6572;
    assign _6575 = _2735 ? t1_waiting : _6574;
    assign _6576 = _2729 ? t1_waiting : _6575;
    assign _6578 = _2723 ? _988 : _6576;
    assign _154 = _6578;
    assign _155 = _154;
    always @(posedge _259) begin
        if (_257)
            t1_waiting <= _988;
        else
            t1_waiting <= _155;
    end
    assign _2772 = t1_waiting ? t1_wait_count : cfg_t1_timeout;
    assign _2774 = _2772 == _423;
    assign _2765 = _184[4:4];
    assign _2775 = _2765 & _2774;
    assign _2761 = _184[8:8];
    assign _2759 = _1196[7:7];
    assign _2758 = _1196[6:6];
    assign _2757 = _1196[5:5];
    assign _2756 = _1196[4:4];
    assign _2755 = _1196[3:3];
    assign _2754 = _1196[2:2];
    assign _2753 = _1196[1:1];
    assign _2752 = _1196[0:0];
    assign _2751 = _184[7:5];
    always @* begin
        case (_2751)
        0:
            _2760 <= _2752;
        1:
            _2760 <= _2753;
        2:
            _2760 <= _2754;
        3:
            _2760 <= _2755;
        4:
            _2760 <= _2756;
        5:
            _2760 <= _2757;
        6:
            _2760 <= _2758;
        default:
            _2760 <= _2759;
        endcase
    end
    assign _2762 = _2760 == _2761;
    assign _7029 = ~ _2762;
    assign _7028 = _2748 == _1054;
    assign _7030 = _7028 & _7029;
    assign _7031 = _7030 & _2775;
    assign _7024 = t1_isr_count < cfg_t1_threshold;
    assign _7023 = t1_osr_count < cfg_t1_threshold;
    assign _7021 = t1_x == t1_y;
    assign _7022 = ~ _7021;
    assign _7018 = t1_y == _423;
    assign _7019 = ~ _7018;
    assign _7020 = ~ _7019;
    assign _7003 = t1_x - _1302;
    assign _7001 = _6967 == _8255;
    assign _7004 = _7001 ? _7003 : t1_x;
    assign _6997 = _6962 == _342;
    assign _6998 = _6997 ? _3197 : t1_x;
    assign _6992 = _2837 == _780;
    assign _6993 = _6992 ? _3015 : t1_x;
    assign _6994 = _2843 ? _6993 : t1_x;
    assign _6988 = _2851 == _342;
    assign _6989 = _6988 ? _2864 : t1_x;
    assign _6948 = ~ _6944;
    assign _6947 = _6942 | _6944;
    assign _6946 = _6942 & _6944;
    assign _6943 = _184[4:4];
    assign _6944 = _6943 ? t1_y : t1_x;
    assign _6971 = t1_y - _1302;
    assign _6969 = _6967 == _8462;
    assign _6972 = _6969 ? _6971 : t1_y;
    assign _6962 = _184[8:7];
    assign _6964 = _6962 == _345;
    assign _6965 = _6964 ? _3197 : t1_y;
    assign _3007 = cfg_t1_shift[4:4];
    assign _3008 = { _3007,
                     _3007 };
    assign _3009 = { _3008,
                     _3008 };
    assign _3010 = { _3009,
                     _3009 };
    assign _3011 = { _3010,
                     _3010 };
    assign _3012 = { _3011,
                     _3011 };
    assign _6581 = _1009 == _4407;
    assign _6579 = _1003 & _1007;
    assign _6582 = _6579 & _6581;
    assign _6583 = _6582 & _1914;
    assign _6584 = _6583 ? _1016 : cfg_t1_crc_init_lo;
    assign _156 = _6584;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_crc_init_lo <= _423;
        else
            cfg_t1_crc_init_lo <= _156;
    end
    assign _6587 = _1009 == _4413;
    assign _6585 = _1003 & _1007;
    assign _6588 = _6585 & _6587;
    assign _6589 = _6588 & _1914;
    assign _6590 = _6589 ? _1016 : cfg_t1_crc_init_hi;
    assign _157 = _6590;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_crc_init_hi <= _423;
        else
            cfg_t1_crc_init_hi <= _157;
    end
    assign _6674 = { cfg_t1_crc_init_hi,
                     cfg_t1_crc_init_lo };
    assign _6671 = t1_crc[31:16];
    assign _6672 = { _423,
                     _6671 };
    assign _6673 = _6611 ? _6672 : _6668;
    assign _6675 = _6609 ? _6674 : _6673;
    assign _6676 = _2843 ? _6675 : _6668;
    assign _6669 = _2748 == _1137;
    assign _6677 = _6669 ? _6676 : _6668;
    assign _6657 = _6637[15:15];
    assign _6656 = _6637[14:14];
    assign _6655 = _6637[13:13];
    assign _6654 = _6637[12:12];
    assign _6653 = _6637[11:11];
    assign _6652 = _6637[10:10];
    assign _6651 = _6637[9:9];
    assign _6650 = _6637[8:8];
    assign _6649 = _6637[7:7];
    assign _6648 = _6637[6:6];
    assign _6647 = _6637[5:5];
    assign _6646 = _6637[4:4];
    assign _6645 = _6637[3:3];
    assign _6644 = _6637[2:2];
    assign _6643 = _6637[1:1];
    assign _6642 = _6637[0:0];
    assign _6640 = _2816 - _1578;
    assign _6641 = _6640[3:0];
    always @* begin
        case (_6641)
        0:
            _6658 <= _6642;
        1:
            _6658 <= _6643;
        2:
            _6658 <= _6644;
        3:
            _6658 <= _6645;
        4:
            _6658 <= _6646;
        5:
            _6658 <= _6647;
        6:
            _6658 <= _6648;
        7:
            _6658 <= _6649;
        8:
            _6658 <= _6650;
        9:
            _6658 <= _6651;
        10:
            _6658 <= _6652;
        11:
            _6658 <= _6653;
        12:
            _6658 <= _6654;
        13:
            _6658 <= _6655;
        14:
            _6658 <= _6656;
        default:
            _6658 <= _6657;
        endcase
    end
    assign _6636 = _6103 & _3165;
    assign _3193 = _3191[31:16];
    assign _3194 = { _423,
                     _3193 };
    assign _3189 = _3187[31:8];
    assign _3190 = { _942,
                     _3189 };
    assign _3185 = _3183[31:4];
    assign _3186 = { _1050,
                     _3185 };
    assign _3181 = _3179[31:2];
    assign _3182 = { _8394,
                     _3181 };
    assign _3177 = _3175[31:1];
    assign _3178 = { _988,
                     _3177 };
    assign _3175 = { _423,
                     t1_osr };
    assign _3173 = _3168[0:0];
    assign _3179 = _3173 ? _3178 : _3175;
    assign _3172 = _3168[1:1];
    assign _3183 = _3172 ? _3182 : _3179;
    assign _3171 = _3168[2:2];
    assign _3187 = _3171 ? _3186 : _3183;
    assign _3170 = _3168[3:3];
    assign _3191 = _3170 ? _3190 : _3187;
    assign _3168 = _1422 - _2816;
    assign _3169 = _3168[4:4];
    assign _3195 = _3169 ? _3194 : _3191;
    assign _3196 = _3195[15:0];
    assign _3166 = t1_osr & _3165;
    assign _3197 = _3139 ? _3196 : _3166;
    assign _6637 = _6623 ? _6636 : _3197;
    assign _6638 = _6637[0:0];
    assign _6635 = _6623 ? _5908 : _3139;
    assign _6659 = _6635 ? _6658 : _6638;
    assign _6634 = t1_crc[0:0];
    assign _6660 = _6634 ^ _6659;
    assign _6661 = { _6660,
                     _6660 };
    assign _6662 = { _6661,
                     _6661 };
    assign _6663 = { _6662,
                     _6662 };
    assign _6664 = { _6663,
                     _6663 };
    assign _6665 = { _6664,
                     _6664 };
    assign _6593 = _1009 == _4419;
    assign _6591 = _1003 & _1007;
    assign _6594 = _6591 & _6593;
    assign _6595 = _6594 & _1914;
    assign _6596 = _6595 ? _1016 : cfg_t1_crc_poly_lo;
    assign _158 = _6596;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_crc_poly_lo <= _423;
        else
            cfg_t1_crc_poly_lo <= _158;
    end
    assign _6599 = _1009 == _4425;
    assign _6597 = _1003 & _1007;
    assign _6600 = _6597 & _6599;
    assign _6601 = _6600 & _1914;
    assign _6602 = _6601 ? _1016 : cfg_t1_crc_poly_hi;
    assign _159 = _6602;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_crc_poly_hi <= _423;
        else
            cfg_t1_crc_poly_hi <= _159;
    end
    assign _6633 = { cfg_t1_crc_poly_hi,
                     cfg_t1_crc_poly_lo };
    assign _6666 = _6633 & _6665;
    assign _6631 = t1_crc[31:1];
    assign _6632 = { _988,
                     _6631 };
    assign _6667 = _6632 ^ _6666;
    assign _6627 = _2748 == _8255;
    assign _6625 = _2748 == _1375;
    assign _6623 = cfg_t1_shift[5:5];
    assign _6628 = _6623 ? _6627 : _6625;
    assign _6611 = _2840 == _1361;
    assign _6612 = _6611 ? gnd : t1_crc_run;
    assign _6609 = _2837 == _1361;
    assign _6614 = _6609 ? _1315 : _6612;
    assign _6615 = _2843 ? _6614 : t1_crc_run;
    assign _6607 = _2748 == _1137;
    assign _6616 = _6607 ? _6615 : t1_crc_run;
    assign _6617 = _2826 ? _6616 : t1_crc_run;
    assign _6618 = _2735 ? t1_crc_run : _6617;
    assign _6619 = _2729 ? t1_crc_run : _6618;
    assign _6621 = _2723 ? _1315 : _6619;
    assign _160 = _6621;
    assign _161 = _160;
    always @(posedge _259) begin
        if (_257)
            t1_crc_run <= _988;
        else
            t1_crc_run <= _161;
    end
    assign _6622 = _2826 & t1_crc_run;
    assign _6629 = _6622 & _6628;
    assign _6668 = _6629 ? _6667 : t1_crc;
    assign _6678 = _2826 ? _6677 : _6668;
    assign _6679 = _2735 ? t1_crc : _6678;
    assign _6680 = _2729 ? t1_crc : _6679;
    assign _6681 = _2723 ? _6674 : _6680;
    assign _162 = _6681;
    assign _163 = _162;
    always @(posedge _259) begin
        if (_257)
            t1_crc <= _1382;
        else
            t1_crc <= _163;
    end
    assign _3013 = t1_crc ^ _3012;
    assign _3014 = _3013[15:0];
    assign _6850 = _6849[15:0];
    assign _6852 = { _6850,
                     _423 };
    assign _6846 = _6845[23:0];
    assign _6848 = { _6846,
                     _942 };
    assign _6842 = _6841[27:0];
    assign _6844 = { _6842,
                     _1050 };
    assign _6838 = _6837[29:0];
    assign _6840 = { _6838,
                     _8394 };
    assign _6834 = _6833[30:0];
    assign _6836 = { _6834,
                     _988 };
    assign _6833 = { _423,
                     t1_osr };
    assign _6831 = _2816[0:0];
    assign _6837 = _6831 ? _6836 : _6833;
    assign _6830 = _2816[1:1];
    assign _6841 = _6830 ? _6840 : _6837;
    assign _6829 = _2816[2:2];
    assign _6845 = _6829 ? _6844 : _6841;
    assign _6828 = _2816[3:3];
    assign _6849 = _6828 ? _6848 : _6845;
    assign _6827 = _2816[4:4];
    assign _6853 = _6827 ? _6852 : _6849;
    assign _6854 = _6853[15:0];
    assign _6823 = _6821[31:16];
    assign _6824 = { _423,
                     _6823 };
    assign _6819 = _6817[31:8];
    assign _6820 = { _942,
                     _6819 };
    assign _6815 = _6813[31:4];
    assign _6816 = { _1050,
                     _6815 };
    assign _6811 = _6809[31:2];
    assign _6812 = { _8394,
                     _6811 };
    assign _6807 = _6805[31:1];
    assign _6808 = { _988,
                     _6807 };
    assign _6805 = { _423,
                     t1_osr };
    assign _6803 = _2816[0:0];
    assign _6809 = _6803 ? _6808 : _6805;
    assign _6802 = _2816[1:1];
    assign _6813 = _6802 ? _6812 : _6809;
    assign _6801 = _2816[2:2];
    assign _6817 = _6801 ? _6816 : _6813;
    assign _6800 = _2816[3:3];
    assign _6821 = _6800 ? _6820 : _6817;
    assign _6799 = _2816[4:4];
    assign _6825 = _6799 ? _6824 : _6821;
    assign _6826 = _6825[15:0];
    assign _3139 = cfg_t1_shift[0:0];
    assign _6855 = _3139 ? _6854 : _6826;
    assign _6856 = _6754 ? _6788 : _6855;
    assign _6797 = _2780 ? _6788 : _6789;
    assign _6793 = _2837 == _8462;
    assign _6794 = _6793 ? _3015 : _6789;
    assign _6795 = _2843 ? _6794 : _6789;
    assign _6792 = _2748 == _1137;
    assign _6796 = _6792 ? _6795 : _6789;
    assign _6791 = _2748 == _8462;
    assign _6798 = _6791 ? _6797 : _6796;
    assign _6790 = _2748 == _1375;
    assign _6857 = _6790 ? _6856 : _6798;
    assign _6785 = t1_tx_wr == _1278;
    assign _6786 = _6705 & _6785;
    always @(posedge _259) begin
        if (_257)
            t1_tx_mem_3 <= _423;
        else
            if (_6786)
                t1_tx_mem_3 <= _6763;
    end
    assign _6779 = t1_tx_wr == _345;
    assign _6780 = _6705 & _6779;
    always @(posedge _259) begin
        if (_257)
            t1_tx_mem_2 <= _423;
        else
            if (_6780)
                t1_tx_mem_2 <= _6763;
    end
    assign _6773 = t1_tx_wr == _342;
    assign _6774 = _6705 & _6773;
    always @(posedge _259) begin
        if (_257)
            t1_tx_mem_1 <= _423;
        else
            if (_6774)
                t1_tx_mem_1 <= _6763;
    end
    assign _6710 = t1_tx_wr + _342;
    assign _6711 = _6705 ? _6710 : t1_tx_wr;
    assign _164 = _6711;
    always @(posedge _259) begin
        if (_257)
            t1_tx_wr <= _8394;
        else
            t1_tx_wr <= _164;
    end
    assign _6767 = t1_tx_wr == _8394;
    assign _6768 = _6705 & _6767;
    assign _165 = _554;
    assign _6762 = _6684 ? _198 : _1016;
    assign _6763 = _191 ? _165 : _6762;
    always @(posedge _259) begin
        if (_257)
            t1_tx_mem_0 <= _423;
        else
            if (_6768)
                t1_tx_mem_0 <= _6763;
    end
    assign _6718 = t1_tx_rd + _342;
    assign _6719 = _6713 ? _6718 : t1_tx_rd;
    assign _166 = _6719;
    always @(posedge _259) begin
        if (_257)
            t1_tx_rd <= _8394;
        else
            t1_tx_rd <= _166;
    end
    always @* begin
        case (t1_tx_rd)
        0:
            _6788 <= t1_tx_mem_0;
        1:
            _6788 <= t1_tx_mem_1;
        2:
            _6788 <= t1_tx_mem_2;
        default:
            _6788 <= t1_tx_mem_3;
        endcase
    end
    assign _2783 = t1_tx_level == _780;
    assign _6721 = ~ _2783;
    assign _6748 = _6746[4:0];
    assign _6745 = { gnd,
                     _2816 };
    assign _6744 = { gnd,
                     t1_osr_count };
    assign _6746 = _6744 + _6745;
    assign _6747 = _1970 < _6746;
    assign _6750 = _6747 ? _1422 : _6748;
    assign _6751 = _6750 < cfg_t1_threshold;
    assign _6752 = ~ _6751;
    assign _6740 = _2748 == _1375;
    assign _6741 = _2826 & _6740;
    assign _6742 = _6741 & _2794;
    assign _6753 = _6742 & _6752;
    assign _6754 = _6753 & _6721;
    assign _6756 = _6754 ? _1656 : _6750;
    assign _6737 = _2780 ? _1656 : _6724;
    assign _6731 = _2837 == _8462;
    assign _6733 = _6731 ? _1656 : _6724;
    assign _6734 = _2843 ? _6733 : _6724;
    assign _6729 = _2748 == _1137;
    assign _6735 = _6729 ? _6734 : _6724;
    assign _6728 = _2748 == _8462;
    assign _6738 = _6728 ? _6737 : _6735;
    assign _6726 = _2748 == _1375;
    assign _6757 = _6726 ? _6756 : _6738;
    assign _6724 = _6722 ? _1656 : t1_osr_count;
    assign _6758 = _2826 ? _6757 : _6724;
    assign _6759 = _2735 ? t1_osr_count : _6758;
    assign _6760 = _2729 ? t1_osr_count : _6759;
    assign _6761 = _2723 ? cfg_t1_threshold : _6760;
    assign _167 = _6761;
    assign _168 = _167;
    always @(posedge _259) begin
        if (_257)
            t1_osr_count <= _1656;
        else
            t1_osr_count <= _168;
    end
    assign _2799 = t1_osr_count < cfg_t1_threshold;
    assign _2800 = ~ _2799;
    assign _2794 = cfg_t1_shift[2:2];
    assign _2793 = _2748 == _1375;
    assign _2795 = _2793 & _2794;
    assign _2801 = _2795 & _2800;
    assign _6720 = _2747 & _2801;
    assign _6722 = _6720 & _6721;
    assign _6789 = _6722 ? _6788 : t1_osr;
    assign _6858 = _2826 ? _6857 : _6789;
    assign _6859 = _2735 ? t1_osr : _6858;
    assign _6860 = _2729 ? t1_osr : _6859;
    assign _6862 = _2723 ? _423 : _6860;
    assign _169 = _6862;
    assign _170 = _169;
    always @(posedge _259) begin
        if (_257)
            t1_osr <= _423;
        else
            t1_osr <= _170;
    end
    assign _3160 = _3159[15:0];
    assign _3162 = { _3160,
                     _423 };
    assign _3156 = _3155[23:0];
    assign _3158 = { _3156,
                     _942 };
    assign _3152 = _3151[27:0];
    assign _3154 = { _3152,
                     _1050 };
    assign _3148 = _3147[29:0];
    assign _3150 = { _3148,
                     _8394 };
    assign _3144 = _2816[0:0];
    assign _3147 = _3144 ? _4898 : _4897;
    assign _3143 = _2816[1:1];
    assign _3151 = _3143 ? _3150 : _3147;
    assign _3142 = _2816[2:2];
    assign _3155 = _3142 ? _3154 : _3151;
    assign _3141 = _2816[3:3];
    assign _3159 = _3141 ? _3158 : _3155;
    assign _3140 = _2816[4:4];
    assign _3163 = _3140 ? _3162 : _3159;
    assign _3164 = _3163[15:0];
    assign _3165 = ~ _3164;
    assign _6154 = _6103 & _3165;
    assign _6149 = _6148[15:0];
    assign _6151 = { _6149,
                     _423 };
    assign _6145 = _6144[23:0];
    assign _6147 = { _6145,
                     _942 };
    assign _6141 = _6140[27:0];
    assign _6143 = { _6141,
                     _1050 };
    assign _6137 = _6136[29:0];
    assign _6139 = { _6137,
                     _8394 };
    assign _6133 = _6132[30:0];
    assign _6135 = { _6133,
                     _988 };
    assign _6132 = { _423,
                     t1_isr };
    assign _6130 = _2816[0:0];
    assign _6136 = _6130 ? _6135 : _6132;
    assign _6129 = _2816[1:1];
    assign _6140 = _6129 ? _6139 : _6136;
    assign _6128 = _2816[2:2];
    assign _6144 = _6128 ? _6143 : _6140;
    assign _6127 = _2816[3:3];
    assign _6148 = _6127 ? _6147 : _6144;
    assign _6126 = _2816[4:4];
    assign _6152 = _6126 ? _6151 : _6148;
    assign _6153 = _6152[15:0];
    assign _6155 = _6153 | _6154;
    assign _6122 = _6120[31:16];
    assign _6123 = { _423,
                     _6122 };
    assign _6118 = _6116[31:8];
    assign _6119 = { _942,
                     _6118 };
    assign _6114 = _6112[31:4];
    assign _6115 = { _1050,
                     _6114 };
    assign _6110 = _6108[31:2];
    assign _6111 = { _8394,
                     _6110 };
    assign _6106 = _6104[31:1];
    assign _6107 = { _988,
                     _6106 };
    assign _6098 = _1656 < _2816;
    assign _6095 = _1196[7:7];
    assign _6094 = _1196[6:6];
    assign _6093 = _1196[5:5];
    assign _6092 = _1196[4:4];
    assign _6091 = _1196[3:3];
    assign _6090 = _1196[2:2];
    assign _6089 = _1196[1:1];
    assign _6088 = _1196[0:0];
    always @* begin
        case (cfg_t1_in_base)
        0:
            _6096 <= _6088;
        1:
            _6096 <= _6089;
        2:
            _6096 <= _6090;
        3:
            _6096 <= _6091;
        4:
            _6096 <= _6092;
        5:
            _6096 <= _6093;
        6:
            _6096 <= _6094;
        default:
            _6096 <= _6095;
        endcase
    end
    assign _6099 = _6096 & _6098;
    assign _6086 = _1578 < _2816;
    assign _6083 = _1196[7:7];
    assign _6082 = _1196[6:6];
    assign _6081 = _1196[5:5];
    assign _6080 = _1196[4:4];
    assign _6079 = _1196[3:3];
    assign _6078 = _1196[2:2];
    assign _6077 = _1196[1:1];
    assign _6076 = _1196[0:0];
    assign _6075 = cfg_t1_in_base + _1054;
    always @* begin
        case (_6075)
        0:
            _6084 <= _6076;
        1:
            _6084 <= _6077;
        2:
            _6084 <= _6078;
        3:
            _6084 <= _6079;
        4:
            _6084 <= _6080;
        5:
            _6084 <= _6081;
        6:
            _6084 <= _6082;
        default:
            _6084 <= _6083;
        endcase
    end
    assign _6087 = _6084 & _6086;
    assign _6072 = _5135 < _2816;
    assign _6069 = _1196[7:7];
    assign _6068 = _1196[6:6];
    assign _6067 = _1196[5:5];
    assign _6066 = _1196[4:4];
    assign _6065 = _1196[3:3];
    assign _6064 = _1196[2:2];
    assign _6063 = _1196[1:1];
    assign _6062 = _1196[0:0];
    assign _6061 = cfg_t1_in_base + _8255;
    always @* begin
        case (_6061)
        0:
            _6070 <= _6062;
        1:
            _6070 <= _6063;
        2:
            _6070 <= _6064;
        3:
            _6070 <= _6065;
        4:
            _6070 <= _6066;
        5:
            _6070 <= _6067;
        6:
            _6070 <= _6068;
        default:
            _6070 <= _6069;
        endcase
    end
    assign _6073 = _6070 & _6072;
    assign _6058 = _5121 < _2816;
    assign _6055 = _1196[7:7];
    assign _6054 = _1196[6:6];
    assign _6053 = _1196[5:5];
    assign _6052 = _1196[4:4];
    assign _6051 = _1196[3:3];
    assign _6050 = _1196[2:2];
    assign _6049 = _1196[1:1];
    assign _6048 = _1196[0:0];
    assign _6047 = cfg_t1_in_base + _1375;
    always @* begin
        case (_6047)
        0:
            _6056 <= _6048;
        1:
            _6056 <= _6049;
        2:
            _6056 <= _6050;
        3:
            _6056 <= _6051;
        4:
            _6056 <= _6052;
        5:
            _6056 <= _6053;
        6:
            _6056 <= _6054;
        default:
            _6056 <= _6055;
        endcase
    end
    assign _6059 = _6056 & _6058;
    assign _6044 = _5107 < _2816;
    assign _6041 = _1196[7:7];
    assign _6040 = _1196[6:6];
    assign _6039 = _1196[5:5];
    assign _6038 = _1196[4:4];
    assign _6037 = _1196[3:3];
    assign _6036 = _1196[2:2];
    assign _6035 = _1196[1:1];
    assign _6034 = _1196[0:0];
    assign _6033 = cfg_t1_in_base + _8462;
    always @* begin
        case (_6033)
        0:
            _6042 <= _6034;
        1:
            _6042 <= _6035;
        2:
            _6042 <= _6036;
        3:
            _6042 <= _6037;
        4:
            _6042 <= _6038;
        5:
            _6042 <= _6039;
        6:
            _6042 <= _6040;
        default:
            _6042 <= _6041;
        endcase
    end
    assign _6045 = _6042 & _6044;
    assign _6030 = _5093 < _2816;
    assign _6027 = _1196[7:7];
    assign _6026 = _1196[6:6];
    assign _6025 = _1196[5:5];
    assign _6024 = _1196[4:4];
    assign _6023 = _1196[3:3];
    assign _6022 = _1196[2:2];
    assign _6021 = _1196[1:1];
    assign _6020 = _1196[0:0];
    assign _6019 = cfg_t1_in_base + _1137;
    always @* begin
        case (_6019)
        0:
            _6028 <= _6020;
        1:
            _6028 <= _6021;
        2:
            _6028 <= _6022;
        3:
            _6028 <= _6023;
        4:
            _6028 <= _6024;
        5:
            _6028 <= _6025;
        6:
            _6028 <= _6026;
        default:
            _6028 <= _6027;
        endcase
    end
    assign _6031 = _6028 & _6030;
    assign _6016 = _5079 < _2816;
    assign _6013 = _1196[7:7];
    assign _6012 = _1196[6:6];
    assign _6011 = _1196[5:5];
    assign _6010 = _1196[4:4];
    assign _6009 = _1196[3:3];
    assign _6008 = _1196[2:2];
    assign _6007 = _1196[1:1];
    assign _6006 = _1196[0:0];
    assign _6005 = cfg_t1_in_base + _1361;
    always @* begin
        case (_6005)
        0:
            _6014 <= _6006;
        1:
            _6014 <= _6007;
        2:
            _6014 <= _6008;
        3:
            _6014 <= _6009;
        4:
            _6014 <= _6010;
        5:
            _6014 <= _6011;
        6:
            _6014 <= _6012;
        default:
            _6014 <= _6013;
        endcase
    end
    assign _6017 = _6014 & _6016;
    assign _6002 = _5065 < _2816;
    assign _5999 = _1196[7:7];
    assign _5998 = _1196[6:6];
    assign _5997 = _1196[5:5];
    assign _5996 = _1196[4:4];
    assign _5995 = _1196[3:3];
    assign _5994 = _1196[2:2];
    assign _5993 = _1196[1:1];
    assign _5992 = _1196[0:0];
    assign _6868 = _1016[2:0];
    assign _6864 = 7'b1010100;
    assign _6865 = _1009 == _6864;
    assign _6863 = _1003 & _1007;
    assign _6866 = _6863 & _6865;
    assign _6867 = _6866 & _1914;
    assign _6869 = _6867 ? _6868 : cfg_t1_in_base;
    assign _171 = _6869;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_in_base <= _780;
        else
            cfg_t1_in_base <= _171;
    end
    assign _5991 = cfg_t1_in_base + _1190;
    always @* begin
        case (_5991)
        0:
            _6000 <= _5992;
        1:
            _6000 <= _5993;
        2:
            _6000 <= _5994;
        3:
            _6000 <= _5995;
        4:
            _6000 <= _5996;
        5:
            _6000 <= _5997;
        6:
            _6000 <= _5998;
        default:
            _6000 <= _5999;
        endcase
    end
    assign _6003 = _6000 & _6002;
    assign _6100 = { _6003,
                     _6017,
                     _6031,
                     _6045,
                     _6059,
                     _6073,
                     _6087,
                     _6099 };
    assign _6101 = { _942,
                     _6100 };
    assign _5988 = _184[8:7];
    always @* begin
        case (_5988)
        0:
            _6103 <= _6101;
        1:
            _6103 <= t1_x;
        2:
            _6103 <= t1_y;
        default:
            _6103 <= _423;
        endcase
    end
    assign _6104 = { _6103,
                     t1_isr };
    assign _5987 = _2816[0:0];
    assign _6108 = _5987 ? _6107 : _6104;
    assign _5986 = _2816[1:1];
    assign _6112 = _5986 ? _6111 : _6108;
    assign _5985 = _2816[2:2];
    assign _6116 = _5985 ? _6115 : _6112;
    assign _5984 = _2816[3:3];
    assign _6120 = _5984 ? _6119 : _6116;
    assign _5983 = _2816[4:4];
    assign _6124 = _5983 ? _6123 : _6120;
    assign _6125 = _6124[15:0];
    assign _5908 = cfg_t1_shift[1:1];
    assign _6156 = _5908 ? _6155 : _6125;
    assign _6875 = _1016[4:0];
    assign _6871 = 7'b1010101;
    assign _6872 = _1009 == _6871;
    assign _6870 = _1003 & _1007;
    assign _6873 = _6870 & _6872;
    assign _6874 = _6873 & _1914;
    assign _6876 = _6874 ? _6875 : cfg_t1_threshold;
    assign _172 = _6876;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_threshold <= _498;
        else
            cfg_t1_threshold <= _172;
    end
    assign _2819 = { gnd,
                     cfg_t1_threshold };
    assign _2817 = { gnd,
                     _2816 };
    assign _5973 = _5971[4:0];
    assign _2814 = { gnd,
                     _2811 };
    assign _2811 = _184[3:0];
    assign _2813 = _2811 == _1050;
    assign _2816 = _2813 ? _1422 : _2814;
    assign _5970 = { gnd,
                     _2816 };
    assign _5969 = { gnd,
                     t1_isr_count };
    assign _5971 = _5969 + _5970;
    assign _5972 = _1970 < _5971;
    assign _5975 = _5972 ? _1422 : _5973;
    assign _6891 = _2822 ? _1656 : _5975;
    assign _6888 = _2780 ? t1_isr_count : _1656;
    assign _6882 = _2837 == _1375;
    assign _6884 = _6882 ? _1656 : t1_isr_count;
    assign _6885 = _2843 ? _6884 : t1_isr_count;
    assign _6880 = _2748 == _1137;
    assign _6886 = _6880 ? _6885 : t1_isr_count;
    assign _6879 = _2748 == _8462;
    assign _6889 = _6879 ? _6888 : _6886;
    assign _6878 = _2748 == _8255;
    assign _6892 = _6878 ? _6891 : _6889;
    assign _6893 = _2826 ? _6892 : t1_isr_count;
    assign _6894 = _2735 ? t1_isr_count : _6893;
    assign _6895 = _2729 ? t1_isr_count : _6894;
    assign _6897 = _2723 ? _1656 : _6895;
    assign _173 = _6897;
    assign _174 = _173;
    always @(posedge _259) begin
        if (_257)
            t1_isr_count <= _1656;
        else
            t1_isr_count <= _174;
    end
    assign _2810 = { gnd,
                     t1_isr_count };
    assign _2818 = _2810 + _2817;
    assign _2820 = _2818 < _2819;
    assign _2821 = ~ _2820;
    assign _6903 = _1016[5:0];
    assign _6899 = 7'b1011111;
    assign _6900 = _1009 == _6899;
    assign _6898 = _1003 & _1007;
    assign _6901 = _6898 & _6900;
    assign _6902 = _6901 & _1914;
    assign _6904 = _6902 ? _6903 : cfg_t1_shift;
    assign _175 = _6904;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_shift <= _931;
        else
            cfg_t1_shift <= _175;
    end
    assign _2805 = cfg_t1_shift[3:3];
    assign _2804 = _2748 == _8255;
    assign _2806 = _2804 & _2805;
    assign _2822 = _2806 & _2821;
    assign _6916 = _2822 ? _423 : _6156;
    assign _2780 = _184[8:8];
    assign _6913 = _2780 ? t1_isr : _423;
    assign _6908 = _2837 == _1375;
    assign _6909 = _6908 ? _3015 : t1_isr;
    assign _6910 = _2843 ? _6909 : t1_isr;
    assign _6907 = _2748 == _1137;
    assign _6911 = _6907 ? _6910 : t1_isr;
    assign _6906 = _2748 == _8462;
    assign _6914 = _6906 ? _6913 : _6911;
    assign _6905 = _2748 == _8255;
    assign _6917 = _6905 ? _6916 : _6914;
    assign _6918 = _2826 ? _6917 : t1_isr;
    assign _6919 = _2735 ? t1_isr : _6918;
    assign _6920 = _2729 ? t1_isr : _6919;
    assign _6922 = _2723 ? _423 : _6920;
    assign _176 = _6922;
    assign _177 = _176;
    always @(posedge _259) begin
        if (_257)
            t1_isr <= _423;
        else
            t1_isr <= _177;
    end
    assign _2996 = { _942,
                     _1196 };
    always @* begin
        case (_2840)
        0:
            _3015 <= t1_x;
        1:
            _3015 <= t1_y;
        2:
            _3015 <= _2996;
        3:
            _3015 <= t1_isr;
        4:
            _3015 <= t1_osr;
        5:
            _3015 <= _423;
        default:
            _3015 <= _3014;
        endcase
    end
    assign _6958 = _2837 == _1054;
    assign _6959 = _6958 ? _3015 : t1_y;
    assign _2840 = _184[5:3];
    assign _2842 = _2840 < _1190;
    assign _2837 = _184[8:6];
    assign _2839 = _2837 < _1190;
    assign _2843 = _2839 & _2842;
    assign _6960 = _2843 ? _6959 : t1_y;
    assign _2863 = _184[4:0];
    assign _2864 = { _712,
                     _2863 };
    assign _2851 = _184[8:7];
    assign _6954 = _2851 == _345;
    assign _6955 = _6954 ? _2864 : t1_y;
    assign _6950 = _6938 ? _6949 : t1_y;
    assign _6951 = _6937 ? _6950 : t1_y;
    assign _6929 = _2748 == _1190;
    assign _6952 = _6929 ? _6951 : t1_y;
    assign _6927 = _2748 == _1361;
    assign _6956 = _6927 ? _6955 : _6952;
    assign _6926 = _2748 == _1137;
    assign _6961 = _6926 ? _6960 : _6956;
    assign _6925 = _2748 == _1375;
    assign _6966 = _6925 ? _6965 : _6961;
    assign _6924 = _2748 == _780;
    assign _6973 = _6924 ? _6972 : _6966;
    assign _6974 = _2826 ? _6973 : t1_y;
    assign _6975 = _2735 ? t1_y : _6974;
    assign _6976 = _2729 ? t1_y : _6975;
    assign _6978 = _2723 ? _423 : _6976;
    assign _178 = _6978;
    assign _179 = _178;
    always @(posedge _259) begin
        if (_257)
            t1_y <= _423;
        else
            t1_y <= _179;
    end
    assign _6942 = _6938 ? t1_y : t1_x;
    assign _6945 = _6942 ^ _6944;
    assign _6940 = _6930 - _1054;
    assign _6941 = _6940[1:0];
    always @* begin
        case (_6941)
        0:
            _6949 <= _6945;
        1:
            _6949 <= _6946;
        2:
            _6949 <= _6947;
        default:
            _6949 <= _6948;
        endcase
    end
    assign _6938 = _184[5:5];
    assign _6984 = _6938 ? t1_x : _6949;
    assign _6935 = _8462 < _6930;
    assign _6936 = ~ _6935;
    assign _6930 = _184[8:6];
    assign _6932 = _6930 < _1054;
    assign _6933 = ~ _6932;
    assign _6937 = _6933 & _6936;
    assign _6985 = _6937 ? _6984 : t1_x;
    assign _6983 = _2748 == _1190;
    assign _6986 = _6983 ? _6985 : t1_x;
    assign _6982 = _2748 == _1361;
    assign _6990 = _6982 ? _6989 : _6986;
    assign _6981 = _2748 == _1137;
    assign _6995 = _6981 ? _6994 : _6990;
    assign _6980 = _2748 == _1375;
    assign _6999 = _6980 ? _6998 : _6995;
    assign _6979 = _2748 == _780;
    assign _7005 = _6979 ? _7004 : _6999;
    assign _7006 = _2826 ? _7005 : t1_x;
    assign _7007 = _2735 ? t1_x : _7006;
    assign _7008 = _2729 ? t1_x : _7007;
    assign _7010 = _2723 ? _423 : _7008;
    assign _180 = _7010;
    assign _181 = _180;
    always @(posedge _259) begin
        if (_257)
            t1_x <= _423;
        else
            t1_x <= _181;
    end
    assign _7014 = t1_x == _423;
    assign _7015 = ~ _7014;
    assign _7016 = ~ _7015;
    assign _6967 = _184[8:6];
    always @* begin
        case (_6967)
        0:
            _7025 <= vdd;
        1:
            _7025 <= _7016;
        2:
            _7025 <= _7015;
        3:
            _7025 <= _7020;
        4:
            _7025 <= _7019;
        5:
            _7025 <= _7022;
        6:
            _7025 <= _7023;
        default:
            _7025 <= _7024;
        endcase
    end
    assign _7012 = _2748 == _780;
    assign _7026 = _7012 & _7025;
    assign _7032 = _7026 | _7031;
    assign _7040 = _7032 ? _7039 : _7034;
    always @(posedge _259) begin
        if (_257)
            t1_pc <= _942;
        else
            t1_pc <= _183;
    end
    assign _7041 = _2826 ? _7040 : t1_pc;
    assign _7042 = _2735 ? t1_pc : _7041;
    assign _7043 = _2729 ? t1_pc : _7042;
    assign _7044 = _2723 ? cfg_t1_start : _7043;
    assign _182 = _7044;
    assign _183 = _182;
    assign _7046 = _2717 ? _5814 : _183;
    assign _7045 = ~ _2717;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram1
        ( .A_CLK(_259),
          .A_MEN(vdd),
          .A_WEN(_2717),
          .A_REN(_7045),
          .A_ADDR(_7046),
          .A_DIN(_1016),
          .A_DLY(vdd),
          .A_BM(_8302),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_942),
          .A_BIST_DIN(_423),
          .A_BIST_BM(_423),
          .A_DOUT(_7052[15:0]) );
    assign _184 = _7052;
    assign _2748 = _184[15:13];
    assign _2750 = _2748 == _1054;
    assign _2764 = _2750 & _2763;
    assign _2777 = _2764 & _2776;
    assign _2785 = _2777 | _2784;
    assign _2791 = _2785 | _2790;
    assign _2802 = _2791 | _2801;
    assign _2824 = _2802 | _2823;
    assign _2825 = ~ _2824;
    assign _2826 = _2747 & _2825;
    assign _7063 = _2826 ? _7062 : t1_delay_left;
    assign _2734 = t1_delay_left == _1050;
    assign _2735 = ~ _2734;
    assign _7066 = _2735 ? _7065 : _7063;
    assign _2729 = ~ _2728;
    assign _7067 = _2729 ? t1_delay_left : _7066;
    assign _2723 = ~ _2722;
    assign _7069 = _2723 ? _1050 : _7067;
    assign _185 = _7069;
    assign _186 = _185;
    always @(posedge _259) begin
        if (_257)
            t1_delay_left <= _1050;
        else
            t1_delay_left <= _186;
    end
    assign _2746 = t1_delay_left == _1050;
    assign _7082 = cfg_t1_clkdiv - _1302;
    assign _7071 = 7'b1011101;
    assign _7072 = _1009 == _7071;
    assign _7070 = _1003 & _1007;
    assign _7073 = _7070 & _7072;
    assign _7074 = _7073 & _1914;
    assign _7075 = _7074 ? _1016 : cfg_t1_clkdiv;
    assign _187 = _7075;
    always @(posedge _259) begin
        if (_257)
            cfg_t1_clkdiv <= _423;
        else
            cfg_t1_clkdiv <= _187;
    end
    assign _7080 = cfg_t1_clkdiv == _423;
    assign _7084 = _7080 ? _423 : _7082;
    assign _7078 = t1_div_count - _1302;
    assign _7085 = _2728 ? _7084 : _7078;
    assign _7076 = ~ _2722;
    assign _7087 = _7076 ? _423 : _7085;
    assign _188 = _7087;
    always @(posedge _259) begin
        if (_257)
            t1_div_count <= _423;
        else
            t1_div_count <= _188;
    end
    assign _2728 = t1_div_count == _423;
    assign _2716 = ~ _2714;
    assign _2715 = _1027[1:1];
    assign _2717 = _2715 & _2716;
    always @(posedge _259) begin
        if (_257)
            t1_loaded <= _988;
        else
            t1_loaded <= _2717;
    end
    assign _2721 = ~ t1_loaded;
    assign _2714 = cfg_ctrl[1:1];
    assign _2722 = _2714 & _2721;
    assign _2744 = _2722 & _2728;
    assign _2747 = _2744 & _2746;
    assign _7090 = _2747 & _7089;
    assign _7091 = _7090 & _2780;
    assign _7093 = _7091 & _7092;
    assign _7094 = _7093 | _6754;
    assign _7095 = _7094 | _6722;
    assign _189 = _7095;
    assign _6713 = _189 & _6712;
    assign _7100 = { _8394,
                     _6713 };
    assign _6704 = ~ _6703;
    assign _6699 = ~ _6698;
    assign _6694 = _1925 == _342;
    assign _6692 = _867 == _342;
    assign _6695 = _6692 & _6694;
    assign _6696 = ~ _6695;
    assign _1914 = cfg_pair == _988;
    assign _6687 = 7'b1011000;
    assign _6688 = _1009 == _6687;
    assign _6686 = _1003 & _1007;
    assign _6689 = _6686 & _6688;
    assign _6690 = _6689 & _1914;
    assign _6697 = _6690 & _6696;
    assign _6700 = _6697 & _6699;
    assign _6683 = _1925 == _342;
    assign _6684 = _251 & _6683;
    assign _6685 = _191 | _6684;
    assign _6701 = _6685 | _6700;
    assign _6705 = _6701 & _6704;
    assign _7097 = { _8394,
                     _6705 };
    assign _7098 = t1_tx_level + _7097;
    assign _7101 = _7098 - _7100;
    assign _190 = _7101;
    always @(posedge _259) begin
        if (_257)
            t1_tx_level <= _780;
        else
            t1_tx_level <= _190;
    end
    assign _6703 = t1_tx_level == _8462;
    assign _7106 = ~ _6703;
    assign _7104 = ~ _7103;
    assign _7105 = _6698 & _7104;
    assign _7107 = _7105 & _7106;
    assign _191 = _7107;
    assign _7117 = _191 | _7116;
    assign _7121 = _7117 | _7120;
    assign _7123 = _7121 & _7122;
    assign _7126 = _7123 ? _7125 : t0_rx_rd;
    assign _192 = _7126;
    always @(posedge _259) begin
        if (_257)
            t0_rx_rd <= _8394;
        else
            t0_rx_rd <= _192;
    end
    always @* begin
        case (t0_rx_rd)
        0:
            _554 <= t0_rx_mem_0;
        1:
            _554 <= t0_rx_mem_1;
        2:
            _554 <= t0_rx_mem_2;
        default:
            _554 <= t0_rx_mem_3;
        endcase
    end
    always @* begin
        case (_1925)
        0:
            _7185 <= _554;
        1:
            _7185 <= _775;
        2:
            _7185 <= _597;
        default:
            _7185 <= _818;
        endcase
    end
    assign _7183 = { cap_delta,
                     _1116 };
    assign _7165 = cap_delta + _8288;
    assign _7163 = _7129 & cap_triggered;
    assign _7166 = _7163 ? _7165 : cap_delta;
    assign _7168 = _7162 ? _942 : _7166;
    assign _7169 = _869 ? _7168 : _942;
    assign _193 = _7169;
    always @(posedge _259) begin
        if (_257)
            cap_delta <= _942;
        else
            cap_delta <= _193;
    end
    assign _7159 = cap_delta == _275;
    assign _7150 = cfg_cap_ctrl[7:0];
    assign _7171 = _7162 ? _1116 : cap_prev;
    assign _7172 = _869 ? _7171 : _942;
    assign _194 = _7172;
    always @(posedge _259) begin
        if (_257)
            cap_prev <= _942;
        else
            cap_prev <= _194;
    end
    assign _7149 = _1116 ^ cap_prev;
    assign _7151 = _7149 & _7150;
    assign _7153 = _7151 == _942;
    assign _7154 = ~ _7153;
    assign _7160 = _7154 | _7159;
    assign _7143 = cfg_cap_ctrl[11:11];
    assign _7141 = _1116[7:7];
    assign _7140 = _1116[6:6];
    assign _7139 = _1116[5:5];
    assign _7138 = _1116[4:4];
    assign _7137 = _1116[3:3];
    assign _7136 = _1116[2:2];
    assign _7135 = _1116[1:1];
    assign _7134 = _1116[0:0];
    assign _7133 = cfg_cap_ctrl[10:8];
    always @* begin
        case (_7133)
        0:
            _7142 <= _7134;
        1:
            _7142 <= _7135;
        2:
            _7142 <= _7136;
        3:
            _7142 <= _7137;
        4:
            _7142 <= _7138;
        5:
            _7142 <= _7139;
        6:
            _7142 <= _7140;
        default:
            _7142 <= _7141;
        endcase
    end
    assign _7144 = _7142 == _7143;
    assign _7177 = _1016[12:0];
    assign _7174 = 7'b1010111;
    assign _7175 = _1009 == _7174;
    assign _7173 = _1003 & _1007;
    assign _7176 = _7173 & _7175;
    assign _7178 = _7176 ? _7177 : cfg_cap_ctrl;
    assign _195 = _7178;
    always @(posedge _259) begin
        if (_257)
            cfg_cap_ctrl <= _701;
        else
            cfg_cap_ctrl <= _195;
    end
    assign _7131 = cfg_cap_ctrl[12:12];
    assign _7132 = ~ _7131;
    assign _7145 = _7132 | _7144;
    assign _7179 = cap_triggered | _7162;
    assign _7180 = _869 & _7179;
    assign _196 = _7180;
    always @(posedge _259) begin
        if (_257)
            cap_triggered <= _988;
        else
            cap_triggered <= _196;
    end
    assign _7161 = cap_triggered ? _7160 : _7145;
    assign _7128 = buf_ptr == cfg_buf_end;
    assign _7129 = ~ _7128;
    assign _7130 = _869 & _7129;
    assign _7162 = _7130 & _7161;
    assign _7184 = _7162 ? _7183 : _1016;
    assign _7186 = _248 ? _7185 : _7184;
    assign _7182 = _249 ? buf_ptr : _252;
    assign _7181 = ~ _249;
    RM_IHPSG13_1P_1024x16_c2_bm_bist
        sram_buf
        ( .A_CLK(_259),
          .A_MEN(vdd),
          .A_WEN(_249),
          .A_REN(_7181),
          .A_ADDR(_7182),
          .A_DIN(_7186),
          .A_DLY(vdd),
          .A_BM(_8302),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_888),
          .A_BIST_DIN(_423),
          .A_BIST_BM(_423),
          .A_DOUT(_7192[15:0]) );
    assign _197 = _7192;
    assign _198 = _197;
    assign _7257 = _4706 ? _198 : _1016;
    always @(posedge _259) begin
        if (_257)
            t3_tx_mem_0 <= _423;
        else
            if (_7262)
                t3_tx_mem_0 <= _7257;
    end
    assign _7199 = t3_tx_rd + _342;
    assign _7200 = _7194 ? _7199 : t3_tx_rd;
    assign _199 = _7200;
    always @(posedge _259) begin
        if (_257)
            t3_tx_rd <= _8394;
        else
            t3_tx_rd <= _199;
    end
    always @* begin
        case (t3_tx_rd)
        0:
            _7282 <= t3_tx_mem_0;
        1:
            _7282 <= t3_tx_mem_1;
        2:
            _7282 <= t3_tx_mem_2;
        default:
            _7282 <= t3_tx_mem_3;
        endcase
    end
    assign _7193 = ~ _4311;
    assign _7205 = ~ _4311;
    assign _7202 = _4276 == _8462;
    assign _7203 = _4275 & _7202;
    assign _7204 = _7203 & _4308;
    assign _7206 = _7204 & _7205;
    assign _7224 = _7206 | _7223;
    assign _7227 = _7224 | _7226;
    assign _200 = _7227;
    assign _7194 = _200 & _7193;
    assign _7232 = { _8394,
                     _7194 };
    assign _4721 = t3_tx_level == _8462;
    assign _4722 = ~ _4721;
    assign _4715 = _1925 == _1278;
    assign _4713 = _867 == _342;
    assign _4716 = _4713 & _4715;
    assign _4717 = ~ _4716;
    assign _4709 = _1009 == _6687;
    assign _4707 = _1003 & _1007;
    assign _4710 = _4707 & _4709;
    assign _4711 = _4710 & _1882;
    assign _4718 = _4711 & _4717;
    assign _4705 = _1925 == _1278;
    assign _4706 = _251 & _4705;
    assign _4719 = _4706 | _4718;
    assign _4723 = _4719 & _4722;
    assign _7229 = { _8394,
                     _4723 };
    assign _7230 = t3_tx_level + _7229;
    assign _7233 = _7230 - _7232;
    assign _201 = _7233;
    always @(posedge _259) begin
        if (_257)
            t3_tx_level <= _780;
        else
            t3_tx_level <= _201;
    end
    assign _4311 = t3_tx_level == _780;
    assign _7222 = ~ _4311;
    assign _7216 = _7214[4:0];
    assign _7213 = { gnd,
                     _4344 };
    assign _7212 = { gnd,
                     t3_osr_count };
    assign _7214 = _7212 + _7213;
    assign _7215 = _1970 < _7214;
    assign _7218 = _7215 ? _1422 : _7216;
    assign _7219 = _7218 < cfg_t3_threshold;
    assign _7220 = ~ _7219;
    assign _7208 = _4276 == _1375;
    assign _7209 = _4354 & _7208;
    assign _7210 = _7209 & _4322;
    assign _7221 = _7210 & _7220;
    assign _7223 = _7221 & _7222;
    assign _7251 = _7223 ? _1656 : _7218;
    assign _7248 = _4308 ? _1656 : _7235;
    assign _7242 = _4435 == _8462;
    assign _7244 = _7242 ? _1656 : _7235;
    assign _7245 = _4441 ? _7244 : _7235;
    assign _7240 = _4276 == _1137;
    assign _7246 = _7240 ? _7245 : _7235;
    assign _7239 = _4276 == _8462;
    assign _7249 = _7239 ? _7248 : _7246;
    assign _7237 = _4276 == _1375;
    assign _7252 = _7237 ? _7251 : _7249;
    assign _7235 = _7226 ? _1656 : t3_osr_count;
    assign _7253 = _4354 ? _7252 : _7235;
    assign _7254 = _4271 ? t3_osr_count : _7253;
    assign _7255 = _4265 ? t3_osr_count : _7254;
    assign _7256 = _4259 ? cfg_t3_threshold : _7255;
    assign _202 = _7256;
    assign _203 = _202;
    always @(posedge _259) begin
        if (_257)
            t3_osr_count <= _1656;
        else
            t3_osr_count <= _203;
    end
    assign _4327 = t3_osr_count < cfg_t3_threshold;
    assign _4328 = ~ _4327;
    assign _4322 = cfg_t3_shift[2:2];
    assign _4321 = _4276 == _1375;
    assign _4323 = _4321 & _4322;
    assign _4329 = _4323 & _4328;
    assign _7225 = _4275 & _4329;
    assign _7226 = _7225 & _7222;
    assign _7283 = _7226 ? _7282 : t3_osr;
    assign _7364 = _4354 ? _7363 : _7283;
    assign _7365 = _4271 ? t3_osr : _7364;
    assign _7366 = _4265 ? t3_osr : _7365;
    assign _7368 = _4259 ? _423 : _7366;
    assign _204 = _7368;
    assign _205 = _204;
    always @(posedge _259) begin
        if (_257)
            t3_osr <= _423;
        else
            t3_osr <= _205;
    end
    assign _4498 = _4497[15:0];
    assign _4500 = { _4498,
                     _423 };
    assign _4494 = _4493[23:0];
    assign _4496 = { _4494,
                     _942 };
    assign _4490 = _4489[27:0];
    assign _4492 = { _4490,
                     _1050 };
    assign _4486 = _4485[29:0];
    assign _4488 = { _4486,
                     _8394 };
    assign _4482 = _4344[0:0];
    assign _4485 = _4482 ? _4898 : _4897;
    assign _4481 = _4344[1:1];
    assign _4489 = _4481 ? _4488 : _4485;
    assign _4480 = _4344[2:2];
    assign _4493 = _4480 ? _4492 : _4489;
    assign _4479 = _4344[3:3];
    assign _4497 = _4479 ? _4496 : _4493;
    assign _4478 = _4344[4:4];
    assign _4501 = _4478 ? _4500 : _4497;
    assign _4502 = _4501[15:0];
    assign _4503 = ~ _4502;
    assign _4867 = _4657 & _4503;
    assign _4862 = _4861[15:0];
    assign _4864 = { _4862,
                     _423 };
    assign _4858 = _4857[23:0];
    assign _4860 = { _4858,
                     _942 };
    assign _4854 = _4853[27:0];
    assign _4856 = { _4854,
                     _1050 };
    assign _4850 = _4849[29:0];
    assign _4852 = { _4850,
                     _8394 };
    assign _4846 = _4845[30:0];
    assign _4848 = { _4846,
                     _988 };
    assign _4845 = { _423,
                     t3_isr };
    assign _4843 = _4344[0:0];
    assign _4849 = _4843 ? _4848 : _4845;
    assign _4842 = _4344[1:1];
    assign _4853 = _4842 ? _4852 : _4849;
    assign _4841 = _4344[2:2];
    assign _4857 = _4841 ? _4856 : _4853;
    assign _4840 = _4344[3:3];
    assign _4861 = _4840 ? _4860 : _4857;
    assign _4839 = _4344[4:4];
    assign _4865 = _4839 ? _4864 : _4861;
    assign _4866 = _4865[15:0];
    assign _4868 = _4866 | _4867;
    assign _4835 = _4833[31:16];
    assign _4836 = { _423,
                     _4835 };
    assign _4831 = _4829[31:8];
    assign _4832 = { _942,
                     _4831 };
    assign _4827 = _4825[31:4];
    assign _4828 = { _1050,
                     _4827 };
    assign _4823 = _4821[31:2];
    assign _4824 = { _8394,
                     _4823 };
    assign _4819 = _4817[31:1];
    assign _4820 = { _988,
                     _4819 };
    assign _4646 = _1656 < _4344;
    assign _4643 = _1196[7:7];
    assign _4642 = _1196[6:6];
    assign _4641 = _1196[5:5];
    assign _4640 = _1196[4:4];
    assign _4639 = _1196[3:3];
    assign _4638 = _1196[2:2];
    assign _4637 = _1196[1:1];
    assign _4636 = _1196[0:0];
    always @* begin
        case (cfg_t3_in_base)
        0:
            _4644 <= _4636;
        1:
            _4644 <= _4637;
        2:
            _4644 <= _4638;
        3:
            _4644 <= _4639;
        4:
            _4644 <= _4640;
        5:
            _4644 <= _4641;
        6:
            _4644 <= _4642;
        default:
            _4644 <= _4643;
        endcase
    end
    assign _4647 = _4644 & _4646;
    assign _4634 = _1578 < _4344;
    assign _4631 = _1196[7:7];
    assign _4630 = _1196[6:6];
    assign _4629 = _1196[5:5];
    assign _4628 = _1196[4:4];
    assign _4627 = _1196[3:3];
    assign _4626 = _1196[2:2];
    assign _4625 = _1196[1:1];
    assign _4624 = _1196[0:0];
    assign _4623 = cfg_t3_in_base + _1054;
    always @* begin
        case (_4623)
        0:
            _4632 <= _4624;
        1:
            _4632 <= _4625;
        2:
            _4632 <= _4626;
        3:
            _4632 <= _4627;
        4:
            _4632 <= _4628;
        5:
            _4632 <= _4629;
        6:
            _4632 <= _4630;
        default:
            _4632 <= _4631;
        endcase
    end
    assign _4635 = _4632 & _4634;
    assign _4620 = _5135 < _4344;
    assign _4617 = _1196[7:7];
    assign _4616 = _1196[6:6];
    assign _4615 = _1196[5:5];
    assign _4614 = _1196[4:4];
    assign _4613 = _1196[3:3];
    assign _4612 = _1196[2:2];
    assign _4611 = _1196[1:1];
    assign _4610 = _1196[0:0];
    assign _4609 = cfg_t3_in_base + _8255;
    always @* begin
        case (_4609)
        0:
            _4618 <= _4610;
        1:
            _4618 <= _4611;
        2:
            _4618 <= _4612;
        3:
            _4618 <= _4613;
        4:
            _4618 <= _4614;
        5:
            _4618 <= _4615;
        6:
            _4618 <= _4616;
        default:
            _4618 <= _4617;
        endcase
    end
    assign _4621 = _4618 & _4620;
    assign _4606 = _5121 < _4344;
    assign _4603 = _1196[7:7];
    assign _4602 = _1196[6:6];
    assign _4601 = _1196[5:5];
    assign _4600 = _1196[4:4];
    assign _4599 = _1196[3:3];
    assign _4598 = _1196[2:2];
    assign _4597 = _1196[1:1];
    assign _4596 = _1196[0:0];
    assign _4595 = cfg_t3_in_base + _1375;
    always @* begin
        case (_4595)
        0:
            _4604 <= _4596;
        1:
            _4604 <= _4597;
        2:
            _4604 <= _4598;
        3:
            _4604 <= _4599;
        4:
            _4604 <= _4600;
        5:
            _4604 <= _4601;
        6:
            _4604 <= _4602;
        default:
            _4604 <= _4603;
        endcase
    end
    assign _4607 = _4604 & _4606;
    assign _4592 = _5107 < _4344;
    assign _4589 = _1196[7:7];
    assign _4588 = _1196[6:6];
    assign _4587 = _1196[5:5];
    assign _4586 = _1196[4:4];
    assign _4585 = _1196[3:3];
    assign _4584 = _1196[2:2];
    assign _4583 = _1196[1:1];
    assign _4582 = _1196[0:0];
    assign _4581 = cfg_t3_in_base + _8462;
    always @* begin
        case (_4581)
        0:
            _4590 <= _4582;
        1:
            _4590 <= _4583;
        2:
            _4590 <= _4584;
        3:
            _4590 <= _4585;
        4:
            _4590 <= _4586;
        5:
            _4590 <= _4587;
        6:
            _4590 <= _4588;
        default:
            _4590 <= _4589;
        endcase
    end
    assign _4593 = _4590 & _4592;
    assign _4578 = _5093 < _4344;
    assign _4575 = _1196[7:7];
    assign _4574 = _1196[6:6];
    assign _4573 = _1196[5:5];
    assign _4572 = _1196[4:4];
    assign _4571 = _1196[3:3];
    assign _4570 = _1196[2:2];
    assign _4569 = _1196[1:1];
    assign _4568 = _1196[0:0];
    assign _4567 = cfg_t3_in_base + _1137;
    always @* begin
        case (_4567)
        0:
            _4576 <= _4568;
        1:
            _4576 <= _4569;
        2:
            _4576 <= _4570;
        3:
            _4576 <= _4571;
        4:
            _4576 <= _4572;
        5:
            _4576 <= _4573;
        6:
            _4576 <= _4574;
        default:
            _4576 <= _4575;
        endcase
    end
    assign _4579 = _4576 & _4578;
    assign _4564 = _5079 < _4344;
    assign _4561 = _1196[7:7];
    assign _4560 = _1196[6:6];
    assign _4559 = _1196[5:5];
    assign _4558 = _1196[4:4];
    assign _4557 = _1196[3:3];
    assign _4556 = _1196[2:2];
    assign _4555 = _1196[1:1];
    assign _4554 = _1196[0:0];
    assign _4553 = cfg_t3_in_base + _1361;
    always @* begin
        case (_4553)
        0:
            _4562 <= _4554;
        1:
            _4562 <= _4555;
        2:
            _4562 <= _4556;
        3:
            _4562 <= _4557;
        4:
            _4562 <= _4558;
        5:
            _4562 <= _4559;
        6:
            _4562 <= _4560;
        default:
            _4562 <= _4561;
        endcase
    end
    assign _4565 = _4562 & _4564;
    assign _4550 = _5065 < _4344;
    assign _4547 = _1196[7:7];
    assign _4546 = _1196[6:6];
    assign _4545 = _1196[5:5];
    assign _4544 = _1196[4:4];
    assign _4543 = _1196[3:3];
    assign _4542 = _1196[2:2];
    assign _4541 = _1196[1:1];
    assign _4540 = _1196[0:0];
    assign _7374 = _1016[2:0];
    assign _7371 = _1009 == _6864;
    assign _7369 = _1003 & _1007;
    assign _7372 = _7369 & _7371;
    assign _7373 = _7372 & _1882;
    assign _7375 = _7373 ? _7374 : cfg_t3_in_base;
    assign _206 = _7375;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_in_base <= _780;
        else
            cfg_t3_in_base <= _206;
    end
    assign _4539 = cfg_t3_in_base + _1190;
    always @* begin
        case (_4539)
        0:
            _4548 <= _4540;
        1:
            _4548 <= _4541;
        2:
            _4548 <= _4542;
        3:
            _4548 <= _4543;
        4:
            _4548 <= _4544;
        5:
            _4548 <= _4545;
        6:
            _4548 <= _4546;
        default:
            _4548 <= _4547;
        endcase
    end
    assign _4551 = _4548 & _4550;
    assign _4648 = { _4551,
                     _4565,
                     _4579,
                     _4593,
                     _4607,
                     _4621,
                     _4635,
                     _4647 };
    assign _4649 = { _942,
                     _4648 };
    assign _4536 = _219[8:7];
    always @* begin
        case (_4536)
        0:
            _4657 <= _4649;
        1:
            _4657 <= t3_x;
        2:
            _4657 <= t3_y;
        default:
            _4657 <= _423;
        endcase
    end
    assign _4817 = { _4657,
                     t3_isr };
    assign _4816 = _4344[0:0];
    assign _4821 = _4816 ? _4820 : _4817;
    assign _4815 = _4344[1:1];
    assign _4825 = _4815 ? _4824 : _4821;
    assign _4814 = _4344[2:2];
    assign _4829 = _4814 ? _4828 : _4825;
    assign _4813 = _4344[3:3];
    assign _4833 = _4813 ? _4832 : _4829;
    assign _4812 = _4344[4:4];
    assign _4837 = _4812 ? _4836 : _4833;
    assign _4838 = _4837[15:0];
    assign _4473 = cfg_t3_shift[1:1];
    assign _4869 = _4473 ? _4868 : _4838;
    assign _7381 = _1016[4:0];
    assign _7378 = _1009 == _6871;
    assign _7376 = _1003 & _1007;
    assign _7379 = _7376 & _7378;
    assign _7380 = _7379 & _1882;
    assign _7382 = _7380 ? _7381 : cfg_t3_threshold;
    assign _207 = _7382;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_threshold <= _498;
        else
            cfg_t3_threshold <= _207;
    end
    assign _4347 = { gnd,
                     cfg_t3_threshold };
    assign _4345 = { gnd,
                     _4344 };
    assign _4802 = _4800[4:0];
    assign _4342 = { gnd,
                     _4339 };
    assign _4339 = _219[3:0];
    assign _4341 = _4339 == _1050;
    assign _4344 = _4341 ? _1422 : _4342;
    assign _4799 = { gnd,
                     _4344 };
    assign _4798 = { gnd,
                     t3_isr_count };
    assign _4800 = _4798 + _4799;
    assign _4801 = _1970 < _4800;
    assign _4804 = _4801 ? _1422 : _4802;
    assign _7397 = _4350 ? _1656 : _4804;
    assign _7394 = _4308 ? t3_isr_count : _1656;
    assign _7388 = _4435 == _1375;
    assign _7390 = _7388 ? _1656 : t3_isr_count;
    assign _7391 = _4441 ? _7390 : t3_isr_count;
    assign _7386 = _4276 == _1137;
    assign _7392 = _7386 ? _7391 : t3_isr_count;
    assign _7385 = _4276 == _8462;
    assign _7395 = _7385 ? _7394 : _7392;
    assign _7384 = _4276 == _8255;
    assign _7398 = _7384 ? _7397 : _7395;
    assign _7399 = _4354 ? _7398 : t3_isr_count;
    assign _7400 = _4271 ? t3_isr_count : _7399;
    assign _7401 = _4265 ? t3_isr_count : _7400;
    assign _7403 = _4259 ? _1656 : _7401;
    assign _208 = _7403;
    assign _209 = _208;
    always @(posedge _259) begin
        if (_257)
            t3_isr_count <= _1656;
        else
            t3_isr_count <= _209;
    end
    assign _4338 = { gnd,
                     t3_isr_count };
    assign _4346 = _4338 + _4345;
    assign _4348 = _4346 < _4347;
    assign _4349 = ~ _4348;
    assign _7409 = _1016[5:0];
    assign _7406 = _1009 == _6899;
    assign _7404 = _1003 & _1007;
    assign _7407 = _7404 & _7406;
    assign _7408 = _7407 & _1882;
    assign _7410 = _7408 ? _7409 : cfg_t3_shift;
    assign _210 = _7410;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_shift <= _931;
        else
            cfg_t3_shift <= _210;
    end
    assign _4333 = cfg_t3_shift[3:3];
    assign _4332 = _4276 == _8255;
    assign _4334 = _4332 & _4333;
    assign _4350 = _4334 & _4349;
    assign _7422 = _4350 ? _423 : _4869;
    assign _4308 = _219[8:8];
    assign _7419 = _4308 ? t3_isr : _423;
    assign _7414 = _4435 == _1375;
    assign _7415 = _7414 ? _7299 : t3_isr;
    assign _7416 = _4441 ? _7415 : t3_isr;
    assign _7413 = _4276 == _1137;
    assign _7417 = _7413 ? _7416 : t3_isr;
    assign _7412 = _4276 == _8462;
    assign _7420 = _7412 ? _7419 : _7417;
    assign _7411 = _4276 == _8255;
    assign _7423 = _7411 ? _7422 : _7420;
    assign _7424 = _4354 ? _7423 : t3_isr;
    assign _7425 = _4271 ? t3_isr : _7424;
    assign _7426 = _4265 ? t3_isr : _7425;
    assign _7428 = _4259 ? _423 : _7426;
    assign _211 = _7428;
    assign _212 = _211;
    always @(posedge _259) begin
        if (_257)
            t3_isr <= _423;
        else
            t3_isr <= _212;
    end
    assign _7289 = { _942,
                     _1196 };
    always @* begin
        case (_4438)
        0:
            _7299 <= t3_x;
        1:
            _7299 <= t3_y;
        2:
            _7299 <= _7289;
        3:
            _7299 <= t3_isr;
        4:
            _7299 <= t3_osr;
        5:
            _7299 <= _423;
        default:
            _7299 <= _7298;
        endcase
    end
    assign _7467 = _4435 == _1054;
    assign _7468 = _7467 ? _7299 : t3_y;
    assign _4438 = _219[5:3];
    assign _4440 = _4438 < _1190;
    assign _4435 = _219[8:6];
    assign _4437 = _4435 < _1190;
    assign _4441 = _4437 & _4440;
    assign _7469 = _4441 ? _7468 : t3_y;
    assign _7462 = _219[4:0];
    assign _7463 = { _712,
                     _7462 };
    assign _4360 = _219[8:7];
    assign _7460 = _4360 == _345;
    assign _7464 = _7460 ? _7463 : t3_y;
    assign _7456 = _7444 ? _7455 : t3_y;
    assign _7457 = _7443 ? _7456 : t3_y;
    assign _7435 = _4276 == _1190;
    assign _7458 = _7435 ? _7457 : t3_y;
    assign _7433 = _4276 == _1361;
    assign _7465 = _7433 ? _7464 : _7458;
    assign _7432 = _4276 == _1137;
    assign _7470 = _7432 ? _7469 : _7465;
    assign _7431 = _4276 == _1375;
    assign _7475 = _7431 ? _7474 : _7470;
    assign _7430 = _4276 == _780;
    assign _7482 = _7430 ? _7481 : _7475;
    assign _7483 = _4354 ? _7482 : t3_y;
    assign _7484 = _4271 ? t3_y : _7483;
    assign _7485 = _4265 ? t3_y : _7484;
    assign _7487 = _4259 ? _423 : _7485;
    assign _213 = _7487;
    assign _214 = _213;
    always @(posedge _259) begin
        if (_257)
            t3_y <= _423;
        else
            t3_y <= _214;
    end
    assign _7448 = _7444 ? t3_y : t3_x;
    assign _7451 = _7448 ^ _7450;
    assign _7446 = _7436 - _1054;
    assign _7447 = _7446[1:0];
    always @* begin
        case (_7447)
        0:
            _7455 <= _7451;
        1:
            _7455 <= _7452;
        2:
            _7455 <= _7453;
        default:
            _7455 <= _7454;
        endcase
    end
    assign _7444 = _219[5:5];
    assign _7493 = _7444 ? t3_x : _7455;
    assign _7441 = _8462 < _7436;
    assign _7442 = ~ _7441;
    assign _7436 = _219[8:6];
    assign _7438 = _7436 < _1054;
    assign _7439 = ~ _7438;
    assign _7443 = _7439 & _7442;
    assign _7494 = _7443 ? _7493 : t3_x;
    assign _7492 = _4276 == _1190;
    assign _7495 = _7492 ? _7494 : t3_x;
    assign _7491 = _4276 == _1361;
    assign _7499 = _7491 ? _7498 : _7495;
    assign _7490 = _4276 == _1137;
    assign _7504 = _7490 ? _7503 : _7499;
    assign _7489 = _4276 == _1375;
    assign _7508 = _7489 ? _7507 : _7504;
    assign _7488 = _4276 == _780;
    assign _7514 = _7488 ? _7513 : _7508;
    assign _7515 = _4354 ? _7514 : t3_x;
    assign _7516 = _4271 ? t3_x : _7515;
    assign _7517 = _4265 ? t3_x : _7516;
    assign _7519 = _4259 ? _423 : _7517;
    assign _215 = _7519;
    assign _216 = _215;
    always @(posedge _259) begin
        if (_257)
            t3_x <= _423;
        else
            t3_x <= _216;
    end
    assign _7523 = t3_x == _423;
    assign _7524 = ~ _7523;
    assign _7525 = ~ _7524;
    assign _7476 = _219[8:6];
    always @* begin
        case (_7476)
        0:
            _7534 <= vdd;
        1:
            _7534 <= _7525;
        2:
            _7534 <= _7524;
        3:
            _7534 <= _7529;
        4:
            _7534 <= _7528;
        5:
            _7534 <= _7531;
        6:
            _7534 <= _7532;
        default:
            _7534 <= _7533;
        endcase
    end
    assign _7521 = _4276 == _780;
    assign _7535 = _7521 & _7534;
    assign _7541 = _7535 | _7540;
    assign _7549 = _7541 ? _7548 : _7543;
    always @(posedge _259) begin
        if (_257)
            t3_pc <= _942;
        else
            t3_pc <= _218;
    end
    assign _7550 = _4354 ? _7549 : t3_pc;
    assign _7551 = _4271 ? t3_pc : _7550;
    assign _7552 = _4265 ? t3_pc : _7551;
    assign _7553 = _4259 ? cfg_t3_start : _7552;
    assign _217 = _7553;
    assign _218 = _217;
    assign _7555 = _4253 ? _5814 : _218;
    assign _7554 = ~ _4253;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram3
        ( .A_CLK(_259),
          .A_MEN(vdd),
          .A_WEN(_4253),
          .A_REN(_7554),
          .A_ADDR(_7555),
          .A_DIN(_1016),
          .A_DLY(vdd),
          .A_BM(_8302),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_942),
          .A_BIST_DIN(_423),
          .A_BIST_BM(_423),
          .A_DOUT(_7561[15:0]) );
    assign _219 = _7561;
    assign _4276 = _219[15:13];
    assign _4278 = _4276 == _1054;
    assign _4292 = _4278 & _4291;
    assign _4305 = _4292 & _4304;
    assign _4313 = _4305 | _4312;
    assign _4319 = _4313 | _4318;
    assign _4330 = _4319 | _4329;
    assign _4352 = _4330 | _4351;
    assign _4353 = ~ _4352;
    assign _4274 = t3_delay_left == _1050;
    assign _4272 = _4258 & _4264;
    assign _4275 = _4272 & _4274;
    assign _4354 = _4275 & _4353;
    assign _7574 = _4354 ? _7573 : t3_delay_left;
    assign _7577 = _4271 ? _7576 : _7574;
    assign _7578 = _4265 ? t3_delay_left : _7577;
    assign _7580 = _4259 ? _1050 : _7578;
    assign _220 = _7580;
    assign _221 = _220;
    always @(posedge _259) begin
        if (_257)
            t3_delay_left <= _1050;
        else
            t3_delay_left <= _221;
    end
    assign _4270 = t3_delay_left == _1050;
    assign _4271 = ~ _4270;
    assign _8153 = _4271 ? _54 : _8152;
    assign _7593 = cfg_t3_clkdiv - _1302;
    assign _1882 = cfg_pair == _1315;
    assign _7583 = _1009 == _7071;
    assign _7581 = _1003 & _1007;
    assign _7584 = _7581 & _7583;
    assign _7585 = _7584 & _1882;
    assign _7586 = _7585 ? _1016 : cfg_t3_clkdiv;
    assign _222 = _7586;
    always @(posedge _259) begin
        if (_257)
            cfg_t3_clkdiv <= _423;
        else
            cfg_t3_clkdiv <= _222;
    end
    assign _7591 = cfg_t3_clkdiv == _423;
    assign _7595 = _7591 ? _423 : _7593;
    assign _7589 = t3_div_count - _1302;
    assign _7596 = _4264 ? _7595 : _7589;
    assign _7587 = ~ _4258;
    assign _7598 = _7587 ? _423 : _7596;
    assign _223 = _7598;
    always @(posedge _259) begin
        if (_257)
            t3_div_count <= _423;
        else
            t3_div_count <= _223;
    end
    assign _4264 = t3_div_count == _423;
    assign _4265 = ~ _4264;
    assign _8154 = _4265 ? _54 : _8153;
    assign _4252 = ~ _4250;
    assign _4251 = _1027[3:3];
    assign _4253 = _4251 & _4252;
    always @(posedge _259) begin
        if (_257)
            t3_loaded <= _988;
        else
            t3_loaded <= _4253;
    end
    assign _4257 = ~ t3_loaded;
    assign _4250 = cfg_ctrl[4:4];
    assign _4258 = _4250 & _4257;
    assign _4259 = ~ _4258;
    assign _8155 = _4259 ? _54 : _8154;
    assign _224 = _8155;
    assign _225 = _224;
    always @(posedge _259) begin
        if (_257)
            pin_out <= _275;
        else
            pin_out <= _225;
    end
    assign _1078 = pin_out[7:7];
    assign _1074 = ~ cfg_sync_bypass;
    always @(posedge _259) begin
        if (_257)
            pins_sync1 <= _275;
        else
            pins_sync1 <= _228;
    end
    always @(posedge _259) begin
        if (_257)
            pins_sync2 <= _275;
        else
            pins_sync2 <= pins_sync1;
    end
    assign _1075 = pins_sync2 & _1074;
    assign _8160 = _1016[7:0];
    assign _8157 = 7'b1001110;
    assign _8158 = _1009 == _8157;
    assign _8156 = _1003 & _1007;
    assign _8159 = _8156 & _8158;
    assign _8161 = _8159 ? _8160 : cfg_sync_bypass;
    assign _226 = _8161;
    always @(posedge _259) begin
        if (_257)
            cfg_sync_bypass <= _942;
        else
            cfg_sync_bypass <= _226;
    end
    assign _228 = uio_in;
    assign _1068 = _228 & cfg_sync_bypass;
    assign _1076 = _1068 | _1075;
    assign _1077 = _1076[7:7];
    assign _8163 = 7'b1000111;
    assign _8164 = _1009 == _8163;
    assign _8162 = _1003 & _1007;
    assign _8165 = _8162 & _8164;
    assign _8166 = _8165 ? _1016 : cfg_pin_modes;
    assign _229 = _8166;
    always @(posedge _259) begin
        if (_257)
            cfg_pin_modes <= _423;
        else
            cfg_pin_modes <= _229;
    end
    assign _1067 = cfg_pin_modes[15:14];
    always @* begin
        case (_1067)
        0:
            _1080 <= _1077;
        1:
            _1080 <= _1078;
        2:
            _1080 <= _1079;
        default:
            _1080 <= _1077;
        endcase
    end
    assign _1116 = { _1080,
                     _1085,
                     _1090,
                     _1095,
                     _1100,
                     _1105,
                     _1110,
                     _1115 };
    assign _1117 = _1116[7:7];
    assign _1065 = _1060 == _1361;
    assign _1066 = _1057 & _1065;
    assign _1121 = _1066 ? smp_strobe : _1117;
    assign _8168 = 7'b1100111;
    assign _8169 = _1009 == _8168;
    assign _8167 = _1003 & _1007;
    assign _8170 = _8167 & _8169;
    assign _8171 = _8170 ? _1016 : cfg_smp_pre;
    assign _230 = _8171;
    always @(posedge _259) begin
        if (_257)
            cfg_smp_pre <= _423;
        else
            cfg_smp_pre <= _230;
    end
    assign _1059 = cfg_smp_pre[12:10];
    assign _1058 = cfg_smp_ctrl[3:1];
    assign _1060 = _1058 + _1059;
    assign _1062 = _1060 == _1190;
    assign _935 = 9'b000000000;
    assign _8176 = _1016[8:0];
    assign _8173 = 7'b1101100;
    assign _8174 = _1009 == _8173;
    assign _8172 = _1003 & _1007;
    assign _8175 = _8172 & _8174;
    assign _8177 = _8175 ? _8176 : cfg_smp_ctrl;
    assign _231 = _8177;
    always @(posedge _259) begin
        if (_257)
            cfg_smp_ctrl <= _935;
        else
            cfg_smp_ctrl <= _231;
    end
    assign _1057 = cfg_smp_ctrl[0:0];
    assign _1063 = _1057 & _1062;
    assign _1125 = _1063 ? smp_data : _1121;
    assign _1196 = { _1125,
                     _1135,
                     _1145,
                     _1155,
                     _1165,
                     _1175,
                     _1185,
                     _1195 };
    assign _2048 = { _942,
                     _1196 };
    always @* begin
        case (_1355)
        0:
            _2061 <= t0_x;
        1:
            _2061 <= t0_y;
        2:
            _2061 <= _2048;
        3:
            _2061 <= t0_isr;
        4:
            _2061 <= t0_osr;
        5:
            _2061 <= _423;
        default:
            _2061 <= _2060;
        endcase
    end
    assign _8213 = _1352 == _1054;
    assign _8214 = _8213 ? _2061 : t0_y;
    assign _1355 = _238[5:3];
    assign _1357 = _1355 < _1190;
    assign _1352 = _238[8:6];
    assign _1354 = _1352 < _1190;
    assign _1358 = _1354 & _1357;
    assign _8215 = _1358 ? _8214 : t0_y;
    assign _2188 = _238[4:0];
    assign _2189 = { _712,
                     _2188 };
    assign _1277 = _238[8:7];
    assign _8209 = _1277 == _345;
    assign _8210 = _8209 ? _2189 : t0_y;
    assign _8205 = _8193 ? _8204 : t0_y;
    assign _8206 = _8192 ? _8205 : t0_y;
    assign _8184 = _1053 == _1190;
    assign _8207 = _8184 ? _8206 : t0_y;
    assign _8182 = _1053 == _1361;
    assign _8211 = _8182 ? _8210 : _8207;
    assign _8181 = _1053 == _1137;
    assign _8216 = _8181 ? _8215 : _8211;
    assign _8180 = _1053 == _1375;
    assign _8221 = _8180 ? _8220 : _8216;
    assign _8179 = _1053 == _780;
    assign _8228 = _8179 ? _8227 : _8221;
    assign _8229 = _1271 ? _8228 : t0_y;
    assign _8230 = _1048 ? t0_y : _8229;
    assign _8231 = _1042 ? t0_y : _8230;
    assign _8233 = _1036 ? _423 : _8231;
    assign _232 = _8233;
    assign _233 = _232;
    always @(posedge _259) begin
        if (_257)
            t0_y <= _423;
        else
            t0_y <= _233;
    end
    assign _8197 = _8193 ? t0_y : t0_x;
    assign _8200 = _8197 ^ _8199;
    assign _8195 = _8185 - _1054;
    assign _8196 = _8195[1:0];
    always @* begin
        case (_8196)
        0:
            _8204 <= _8200;
        1:
            _8204 <= _8201;
        2:
            _8204 <= _8202;
        default:
            _8204 <= _8203;
        endcase
    end
    assign _8193 = _238[5:5];
    assign _8239 = _8193 ? t0_x : _8204;
    assign _8190 = _8462 < _8185;
    assign _8191 = ~ _8190;
    assign _8185 = _238[8:6];
    assign _8187 = _8185 < _1054;
    assign _8188 = ~ _8187;
    assign _8192 = _8188 & _8191;
    assign _8240 = _8192 ? _8239 : t0_x;
    assign _8238 = _1053 == _1190;
    assign _8241 = _8238 ? _8240 : t0_x;
    assign _8237 = _1053 == _1361;
    assign _8245 = _8237 ? _8244 : _8241;
    assign _8236 = _1053 == _1137;
    assign _8250 = _8236 ? _8249 : _8245;
    assign _8235 = _1053 == _1375;
    assign _8254 = _8235 ? _8253 : _8250;
    assign _8234 = _1053 == _780;
    assign _8260 = _8234 ? _8259 : _8254;
    assign _8261 = _1271 ? _8260 : t0_x;
    assign _8262 = _1048 ? t0_x : _8261;
    assign _8263 = _1042 ? t0_x : _8262;
    assign _8265 = _1036 ? _423 : _8263;
    assign _234 = _8265;
    assign _235 = _234;
    always @(posedge _259) begin
        if (_257)
            t0_x <= _423;
        else
            t0_x <= _235;
    end
    assign _8269 = t0_x == _423;
    assign _8270 = ~ _8269;
    assign _8271 = ~ _8270;
    assign _8222 = _238[8:6];
    always @* begin
        case (_8222)
        0:
            _8280 <= vdd;
        1:
            _8280 <= _8271;
        2:
            _8280 <= _8270;
        3:
            _8280 <= _8275;
        4:
            _8280 <= _8274;
        5:
            _8280 <= _8277;
        6:
            _8280 <= _8278;
        default:
            _8280 <= _8279;
        endcase
    end
    assign _8267 = _1053 == _780;
    assign _8281 = _8267 & _8280;
    assign _8287 = _8281 | _8286;
    assign _8295 = _8287 ? _8294 : _8289;
    always @(posedge _259) begin
        if (_257)
            t0_pc <= _942;
        else
            t0_pc <= _237;
    end
    assign _8296 = _1271 ? _8295 : t0_pc;
    assign _8297 = _1048 ? t0_pc : _8296;
    assign _8298 = _1042 ? t0_pc : _8297;
    assign _8299 = _1036 ? cfg_t0_start : _8298;
    assign _236 = _8299;
    assign _237 = _236;
    assign _8301 = _1030 ? _5814 : _237;
    assign _8300 = ~ _1030;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram0
        ( .A_CLK(_259),
          .A_MEN(vdd),
          .A_WEN(_1030),
          .A_REN(_8300),
          .A_ADDR(_8301),
          .A_DIN(_1016),
          .A_DLY(vdd),
          .A_BM(_8302),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_942),
          .A_BIST_DIN(_423),
          .A_BIST_BM(_423),
          .A_DOUT(_8307[15:0]) );
    assign _238 = _8307;
    assign _1053 = _238[15:13];
    assign _1055 = _1053 == _1054;
    assign _1209 = _1055 & _1208;
    assign _1222 = _1209 & _1221;
    assign _1230 = _1222 | _1229;
    assign _1236 = _1230 | _1235;
    assign _1247 = _1236 | _1246;
    assign _1269 = _1247 | _1268;
    assign _1270 = ~ _1269;
    assign _1271 = _1052 & _1270;
    assign _8318 = _1271 ? _8317 : t0_delay_left;
    assign _1047 = t0_delay_left == _1050;
    assign _1048 = ~ _1047;
    assign _8321 = _1048 ? _8320 : _8318;
    assign _1042 = ~ _1041;
    assign _8322 = _1042 ? t0_delay_left : _8321;
    assign _1036 = ~ _1035;
    assign _8324 = _1036 ? _1050 : _8322;
    assign _239 = _8324;
    assign _240 = _239;
    always @(posedge _259) begin
        if (_257)
            t0_delay_left <= _1050;
        else
            t0_delay_left <= _240;
    end
    assign _1051 = t0_delay_left == _1050;
    assign _8343 = cfg_t0_clkdiv - _1302;
    assign _8329 = _1016[0:0];
    assign _8326 = 7'b1100000;
    assign _8327 = _1009 == _8326;
    assign _8325 = _1003 & _1007;
    assign _8328 = _8325 & _8327;
    assign _8330 = _8328 ? _8329 : cfg_pair;
    assign _241 = _8330;
    always @(posedge _259) begin
        if (_257)
            cfg_pair <= _988;
        else
            cfg_pair <= _241;
    end
    assign _1014 = cfg_pair == _988;
    assign _8333 = _1009 == _5840;
    assign _8331 = _1003 & _1007;
    assign _8334 = _8331 & _8333;
    assign _8335 = _8334 & _1014;
    assign _8336 = _8335 ? _1016 : cfg_t0_clkdiv;
    assign _242 = _8336;
    always @(posedge _259) begin
        if (_257)
            cfg_t0_clkdiv <= _423;
        else
            cfg_t0_clkdiv <= _242;
    end
    assign _8341 = cfg_t0_clkdiv == _423;
    assign _8345 = _8341 ? _423 : _8343;
    assign _8339 = t0_div_count - _1302;
    assign _8346 = _1041 ? _8345 : _8339;
    assign _8337 = ~ _1035;
    assign _8348 = _8337 ? _423 : _8346;
    assign _243 = _8348;
    always @(posedge _259) begin
        if (_257)
            t0_div_count <= _423;
        else
            t0_div_count <= _243;
    end
    assign _1041 = t0_div_count == _423;
    assign _1029 = ~ _1019;
    assign _660 = 8'b00110000;
    assign _8353 = _1016[7:0];
    assign _8350 = 7'b1010000;
    assign _8351 = _1009 == _8350;
    assign _8349 = _1003 & _1007;
    assign _8352 = _8349 & _8351;
    assign _8354 = _8352 ? _8353 : cfg_load;
    assign _244 = _8354;
    always @(posedge _259) begin
        if (_257)
            cfg_load <= _660;
        else
            cfg_load <= _244;
    end
    assign _1026 = cfg_load[7:4];
    assign _1021 = 7'b1000000;
    assign _1022 = _1009 < _1021;
    assign _1020 = _1003 & _1007;
    assign _1023 = _1020 & _1022;
    assign _1024 = { _1023,
                     _1023 };
    assign _1025 = { _1024,
                     _1024 };
    assign _1027 = _1025 & _1026;
    assign _1028 = _1027[0:0];
    assign _1030 = _1028 & _1029;
    always @(posedge _259) begin
        if (_257)
            t0_loaded <= _988;
        else
            t0_loaded <= _1030;
    end
    assign _1034 = ~ t0_loaded;
    assign _1019 = cfg_ctrl[0:0];
    assign _1035 = _1019 & _1034;
    assign _1049 = _1035 & _1041;
    assign _1052 = _1049 & _1051;
    assign _8357 = _1052 & _8356;
    assign _8359 = _8357 & _8358;
    assign _8361 = _8359 & _8360;
    assign _8363 = _8361 | _8362;
    assign _245 = _8363;
    assign _528 = _245 & _527;
    assign _8365 = { _8394,
                     _528 };
    assign _8366 = t0_rx_level + _8365;
    assign _8369 = _8366 - _8368;
    assign _246 = _8369;
    always @(posedge _259) begin
        if (_257)
            t0_rx_level <= _780;
        else
            t0_rx_level <= _246;
    end
    assign _7103 = t0_rx_level == _780;
    always @* begin
        case (_1925)
        0:
            _8386 <= _7103;
        1:
            _8386 <= _6220;
        2:
            _8386 <= _5882;
        default:
            _8386 <= _4946;
        endcase
    end
    assign _8387 = ~ _8386;
    assign _1925 = cfg_buf_ctrl[3:2];
    assign _8382 = _1925 == _8394;
    assign _8374 = _1016[4:0];
    assign _8372 = _1009 == _1021;
    assign _8370 = _1003 & _1007;
    assign _8373 = _8370 & _8372;
    assign _8375 = _8373 ? _8374 : cfg_ctrl;
    assign _247 = _8375;
    always @(posedge _259) begin
        if (_257)
            cfg_ctrl <= _1656;
        else
            cfg_ctrl <= _247;
    end
    assign _6698 = cfg_ctrl[2:2];
    assign _8383 = _6698 & _8382;
    assign _8384 = ~ _8383;
    assign _8378 = buf_ptr == cfg_buf_end;
    assign _8379 = ~ _8378;
    assign _8377 = _867 == _345;
    assign _8380 = _8377 & _8379;
    assign _8385 = _8380 & _8384;
    assign _8388 = _8385 & _8387;
    assign _248 = _8388;
    assign _8389 = _248 | _7162;
    assign _8397 = _8389 | _8396;
    assign _249 = _8397;
    always @(posedge _259) begin
        if (_257)
            buf_wrote <= _988;
        else
            buf_wrote <= _249;
    end
    assign _8412 = ~ buf_wrote;
    assign _8402 = _1016[9:0];
    assign _8399 = 7'b1101010;
    assign _8400 = _1009 == _8399;
    assign _8398 = _1003 & _1007;
    assign _8401 = _8398 & _8400;
    assign _8403 = _8401 ? _8402 : cfg_buf_end;
    assign _250 = _8403;
    always @(posedge _259) begin
        if (_257)
            cfg_buf_end <= _888;
        else
            cfg_buf_end <= _250;
    end
    assign _8406 = buf_ptr == cfg_buf_end;
    assign _8407 = ~ _8406;
    assign _8405 = _867 == _342;
    assign _8408 = _8405 & _8407;
    assign _8413 = _8408 & _8412;
    assign _8418 = _8413 & _8417;
    assign _8421 = _8418 & _8420;
    assign _251 = _8421;
    assign _8426 = _251 | _248;
    assign _8427 = _8426 | _7162;
    assign _8428 = _8427 | _8396;
    assign _8430 = _8428 | _8429;
    assign _8433 = _8430 ? _8432 : buf_ptr;
    assign _8423 = 7'b1101001;
    assign _8424 = _1009 == _8423;
    assign _8422 = _1003 & _1007;
    assign _8425 = _8422 & _8424;
    assign _8435 = _8425 ? _8434 : _8433;
    assign _252 = _8435;
    always @(posedge _259) begin
        if (_257)
            buf_ptr <= _888;
        else
            buf_ptr <= _252;
    end
    assign _876 = buf_ptr == cfg_buf_end;
    assign _1016 = _435[15:0];
    assign _8454 = _1016[3:0];
    assign _8451 = 7'b1101000;
    assign _1009 = host_cmd[6:0];
    assign _8452 = _1009 == _8451;
    assign _430 = _261[2:2];
    always @(posedge _259) begin
        if (_257)
            host_mosi_s1 <= gnd;
        else
            host_mosi_s1 <= _430;
    end
    always @(posedge _259) begin
        if (_257)
            host_mosi_s2 <= gnd;
        else
            host_mosi_s2 <= host_mosi_s1;
    end
    assign _428 = 23'b00000000000000000000000;
    assign _8436 = _435[22:0];
    assign _8437 = _421 ? _8436 : host_shift_in;
    assign _8438 = host_cs_n_s2 ? host_shift_in : _8437;
    assign _253 = _8438;
    always @(posedge _259) begin
        if (_257)
            host_shift_in <= _428;
        else
            host_shift_in <= _253;
    end
    assign _435 = { host_shift_in,
                    host_mosi_s2 };
    assign _436 = _435[7:0];
    assign _426 = host_bit_count == _5065;
    assign _8439 = _426 ? _436 : host_cmd;
    assign _8440 = _421 ? _8439 : host_cmd;
    assign _8441 = host_cs_n_s2 ? host_cmd : _8440;
    assign _254 = _8441;
    always @(posedge _259) begin
        if (_257)
            host_cmd <= _942;
        else
            host_cmd <= _254;
    end
    assign _1007 = host_cmd[7:7];
    assign _1001 = 5'b10111;
    assign _8445 = host_bit_count + _1578;
    assign _8442 = 5'b11000;
    assign _8443 = host_bit_count < _8442;
    assign _8446 = _8443 ? _8445 : host_bit_count;
    assign _8447 = _421 ? _8446 : host_bit_count;
    assign _8449 = host_cs_n_s2 ? _1656 : _8447;
    assign _255 = _8449;
    always @(posedge _259) begin
        if (_257)
            host_bit_count <= _1656;
        else
            host_bit_count <= _255;
    end
    assign _1002 = host_bit_count == _1001;
    assign _393 = _261[1:1];
    always @(posedge _259) begin
        if (_257)
            host_cs_n_s1 <= vdd;
        else
            host_cs_n_s1 <= _393;
    end
    always @(posedge _259) begin
        if (_257)
            host_cs_n_s2 <= vdd;
        else
            host_cs_n_s2 <= host_cs_n_s1;
    end
    assign _420 = ~ host_cs_n_s2;
    always @(posedge _259) begin
        if (_257)
            host_sck_prev <= _988;
        else
            host_sck_prev <= host_sck_s2;
    end
    assign _418 = ~ host_sck_prev;
    assign vdd = 1'b1;
    assign gnd = 1'b0;
    assign _257 = clear;
    assign _259 = clock;
    assign _261 = ui_in;
    assign _398 = _261[0:0];
    always @(posedge _259) begin
        if (_257)
            host_sck_s1 <= gnd;
        else
            host_sck_s1 <= _398;
    end
    always @(posedge _259) begin
        if (_257)
            host_sck_s2 <= gnd;
        else
            host_sck_s2 <= host_sck_s1;
    end
    assign _419 = host_sck_s2 & _418;
    assign _421 = _419 & _420;
    assign _1003 = _421 & _1002;
    assign _8450 = _1003 & _1007;
    assign _8453 = _8450 & _8452;
    assign _8455 = _8453 ? _8454 : cfg_buf_ctrl;
    assign _262 = _8455;
    always @(posedge _259) begin
        if (_257)
            cfg_buf_ctrl <= _1050;
        else
            cfg_buf_ctrl <= _262;
    end
    assign _867 = cfg_buf_ctrl[1:0];
    assign _869 = _867 == _1278;
    assign _877 = _869 & _876;
    assign _8469 = { _877,
                     _8457,
                     _8460,
                     _8461,
                     _8463,
                     _8466,
                     _8467,
                     _8468 };
    assign uo_out = _8469;
    assign uio_out = _392;
    assign uio_oe = _351;

endmodule
