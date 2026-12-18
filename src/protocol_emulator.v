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

    wire _356;
    wire _357;
    wire [1:0] _354;
    wire [1:0] _353;
    wire _355;
    wire _358;
    wire [1:0] _351;
    wire [1:0] _350;
    wire _352;
    wire _359;
    wire _346;
    wire _347;
    wire [1:0] _343;
    wire _345;
    wire _348;
    wire [1:0] _340;
    wire _342;
    wire _349;
    wire _336;
    wire _337;
    wire [1:0] _333;
    wire _335;
    wire _338;
    wire [1:0] _330;
    wire _332;
    wire _339;
    wire _326;
    wire _327;
    wire [1:0] _323;
    wire _325;
    wire _328;
    wire [1:0] _320;
    wire _322;
    wire _329;
    wire _316;
    wire _317;
    wire [1:0] _313;
    wire _315;
    wire _318;
    wire [1:0] _310;
    wire _312;
    wire _319;
    wire _306;
    wire _307;
    wire [1:0] _303;
    wire _305;
    wire _308;
    wire [1:0] _300;
    wire _302;
    wire _309;
    wire _296;
    wire _297;
    wire [1:0] _293;
    wire _295;
    wire _298;
    wire [1:0] _290;
    wire _292;
    wire _299;
    wire _286;
    wire _287;
    wire [1:0] _280;
    wire _282;
    wire _288;
    wire [1:0] _277;
    wire _279;
    wire _289;
    wire [7:0] _360;
    wire _399;
    wire [1:0] _396;
    wire _398;
    wire _400;
    wire _394;
    wire [1:0] _391;
    wire _393;
    wire _395;
    wire _389;
    wire [1:0] _386;
    wire _388;
    wire _390;
    wire _384;
    wire [1:0] _381;
    wire _383;
    wire _385;
    wire _379;
    wire [1:0] _376;
    wire _378;
    wire _380;
    wire _374;
    wire [1:0] _371;
    wire _373;
    wire _375;
    wire _369;
    wire [1:0] _366;
    wire _368;
    wire _370;
    wire _364;
    wire [1:0] _361;
    wire _363;
    wire _365;
    wire [7:0] _401;
    wire [15:0] _600;
    wire _1164;
    wire [14:0] _1163;
    wire [15:0] _1165;
    wire [15:0] _1159;
    wire [15:0] _1152;
    wire [15:0] _1145;
    wire [15:0] _1138;
    wire [7:0] _284;
    wire [7:0] _283;
    wire [8:0] _478;
    wire _479;
    wire _480;
    wire _477;
    wire _481;
    wire _534;
    wire _468;
    wire _469;
    wire _470;
    wire _475;
    wire _535;
    wire [1:0] _536;
    wire [3:0] _537;
    wire [7:0] _538;
    wire [7:0] _539;
    wire [7:0] _540;
    wire [7:0] _3;
    reg [7:0] inj_pads;
    wire _1125;
    wire _1126;
    wire [1:0] _1127;
    wire _558;
    wire _548;
    wire _559;
    wire _4;
    reg inj_fired;
    wire [2:0] _1128;
    wire _474;
    wire _564;
    wire _565;
    wire _566;
    wire _560;
    wire _567;
    wire _5;
    reg inj_overlap;
    wire [3:0] _1129;
    wire [7:0] _577;
    wire [7:0] _578;
    wire _519;
    wire _518;
    wire [1:0] _492;
    reg _520;
    wire _487;
    wire _485;
    wire _555;
    wire _556;
    wire [7:0] _471;
    wire [8:0] _472;
    wire [6:0] _449;
    wire _450;
    wire _448;
    wire _451;
    wire [15:0] _465;
    wire [7:0] _466;
    wire [8:0] _467;
    wire [8:0] _473;
    wire [8:0] _445;
    wire [8:0] _446;
    wire [8:0] _443;
    wire [8:0] _569;
    wire [8:0] _6;
    reg [8:0] inj_elapsed;
    wire _444;
    wire [8:0] _447;
    wire _552;
    wire _438;
    wire _571;
    wire [7:0] _528;
    wire _530;
    wire _531;
    wire [2:0] _511;
    wire _512;
    wire [2:0] _509;
    wire _510;
    wire [2:0] _507;
    wire _508;
    wire [2:0] _505;
    wire _506;
    wire [2:0] _503;
    wire _504;
    wire [2:0] _501;
    wire _502;
    wire [2:0] _499;
    wire _500;
    wire [2:0] _497;
    wire [2:0] _496;
    wire _498;
    wire [7:0] _513;
    wire [7:0] _514;
    wire _516;
    wire _517;
    wire _532;
    wire _526;
    wire _527;
    wire _533;
    wire _570;
    wire _572;
    wire _7;
    reg inj_after;
    wire _439;
    wire _553;
    wire _557;
    wire _573;
    wire _574;
    wire _575;
    wire _8;
    reg inj_armed;
    wire _486;
    wire _488;
    wire _521;
    wire _576;
    wire [7:0] _579;
    wire [7:0] _543;
    wire _545;
    wire _546;
    wire _541;
    wire [6:0] _435;
    wire _436;
    wire _433;
    wire _437;
    wire _542;
    wire _547;
    wire [7:0] _580;
    wire [7:0] _9;
    reg [7:0] inj_remaining;
    wire [11:0] _1130;
    wire [3:0] _1124;
    wire [15:0] _1131;
    wire [1:0] _1122;
    wire [13:0] _1115;
    wire [15:0] _1123;
    wire [15:0] _1114;
    wire [15:0] _1109;
    wire [6:0] _1101;
    wire [15:0] _1105;
    wire [5:0] _1099;
    wire [15:0] _1100;
    wire [15:0] _1098;
    wire [11:0] _1095;
    wire [15:0] _1096;
    wire _583;
    wire _581;
    wire _584;
    wire [15:0] _585;
    wire [15:0] _10;
    reg [15:0] cfg_inj_time;
    wire _588;
    wire _586;
    wire _589;
    wire [15:0] _590;
    wire [15:0] _11;
    reg [15:0] cfg_inj_ctrl;
    wire [15:0] _1091;
    wire [15:0] _1084;
    wire [15:0] _1077;
    wire [15:0] _1070;
    wire [14:0] _1062;
    wire [15:0] _1063;
    wire [9:0] _1056;
    wire [15:0] _1060;
    wire [15:0] _1055;
    wire [15:0] _1061;
    wire [1:0] _1049;
    wire [15:0] _1050;
    wire [15:0] _1030;
    wire [15:0] _1022;
    wire [15:0] _1017;
    wire [15:0] _1023;
    wire [15:0] _1012;
    wire _1000;
    wire [15:0] _1004;
    wire _992;
    wire [15:0] _996;
    wire [15:0] _1005;
    wire _949;
    wire _950;
    wire [15:0] _987;
    wire _906;
    wire _907;
    wire [15:0] _944;
    wire [15:0] _988;
    wire [15:0] _901;
    wire [15:0] _895;
    wire [15:0] _890;
    wire [15:0] _896;
    wire [10:0] _880;
    wire [15:0] _884;
    wire [15:0] _879;
    wire [15:0] _885;
    wire [12:0] _869;
    wire [15:0] _873;
    wire [15:0] _868;
    wire [15:0] _874;
    wire [15:0] _862;
    wire [15:0] _857;
    wire [15:0] _863;
    wire [15:0] _851;
    wire [15:0] _846;
    wire [15:0] _852;
    wire [15:0] _840;
    wire [15:0] _835;
    wire [15:0] _841;
    wire [15:0] _830;
    wire [15:0] _824;
    wire [15:0] _819;
    wire [15:0] _825;
    wire [15:0] _814;
    wire [15:0] _809;
    wire [15:0] _801;
    wire [15:0] _796;
    wire [15:0] _802;
    wire [15:0] _791;
    wire _779;
    wire [15:0] _783;
    wire _771;
    wire [15:0] _775;
    wire [15:0] _784;
    wire _728;
    wire _729;
    wire [15:0] _766;
    wire _685;
    wire _686;
    wire [15:0] _723;
    wire [15:0] _767;
    wire [15:0] _679;
    wire [15:0] _674;
    wire [15:0] _680;
    wire [15:0] _668;
    wire [15:0] _663;
    wire [15:0] _669;
    wire [15:0] _657;
    wire [15:0] _652;
    wire [15:0] _658;
    wire [15:0] _646;
    wire [15:0] _641;
    wire [15:0] _647;
    wire [15:0] _635;
    wire [15:0] _630;
    wire [15:0] _636;
    wire [15:0] _624;
    wire [15:0] _619;
    wire [15:0] _625;
    wire [15:0] _611;
    reg [15:0] _1160;
    wire [15:0] _1161;
    wire [15:0] _1162;
    wire [4:0] _595;
    wire _596;
    wire _597;
    wire _593;
    wire _591;
    wire _592;
    wire _594;
    wire _598;
    wire [15:0] _1166;
    wire [15:0] _1167;
    wire [15:0] _12;
    reg [15:0] host_miso_shift;
    wire _8635;
    wire _8634;
    wire _8632;
    wire _8633;
    wire _8630;
    wire _8628;
    wire _8626;
    wire _8627;
    wire _8624;
    wire [9:0] _8601;
    wire [9:0] _8598;
    wire [9:0] _8599;
    wire [6:0] _1174;
    wire _1175;
    wire _1171;
    wire _1172;
    wire _1173;
    wire _1176;
    wire _13;
    wire _8596;
    reg _8586;
    wire _8587;
    wire _8582;
    wire _8583;
    wire _8584;
    wire [1:0] _8561;
    wire _8562;
    wire _8559;
    wire _8557;
    wire _8560;
    wire _8563;
    wire [2:0] _8535;
    wire _695;
    wire _8529;
    wire _8527;
    wire _8525;
    wire _8523;
    wire [3:0] _8486;
    wire [3:0] _8487;
    wire [1:0] _8481;
    wire [3:0] _8482;
    wire [3:0] _8478;
    wire [3:0] _8477;
    wire _8476;
    wire [3:0] _8479;
    wire _8475;
    wire [3:0] _8483;
    wire [3:0] _8484;
    wire _1435;
    wire _694;
    wire _1400;
    wire _1399;
    wire _1401;
    wire _1402;
    wire _1391;
    wire _1393;
    wire _1396;
    wire _1388;
    wire _1375;
    wire [15:0] _8469;
    wire [5:0] _8459;
    wire [7:0] _1184;
    wire [6:0] _1178;
    wire _1179;
    wire _1177;
    wire _1180;
    wire _1183;
    wire [7:0] _1185;
    wire [7:0] _14;
    reg [7:0] cfg_t0_start;
    wire [1:0] _1453;
    wire [1:0] _1447;
    wire [1:0] _1445;
    wire _1446;
    wire [1:0] _1448;
    wire _1443;
    wire [1:0] _1449;
    wire [1:0] _1450;
    wire [1:0] _1451;
    wire [1:0] _1452;
    wire [1:0] _1454;
    wire [1:0] _15;
    wire [1:0] _16;
    reg [1:0] t0_page;
    wire [7:0] _8460;
    wire [7:0] _1460;
    wire [6:0] _1456;
    wire _1457;
    wire _1455;
    wire _1458;
    wire _1459;
    wire [7:0] _1461;
    wire [7:0] _17;
    reg [7:0] cfg_t0_timeout_vector;
    wire _8458;
    wire [7:0] _8461;
    wire [7:0] _8456;
    wire [15:0] _1469;
    wire [15:0] _1470;
    wire [15:0] _1471;
    wire [15:0] _1472;
    wire [15:0] _1473;
    wire [15:0] _1475;
    wire [15:0] _18;
    wire [15:0] _19;
    reg [15:0] t0_wait_count;
    wire [6:0] _1477;
    wire _1478;
    wire _1476;
    wire _1479;
    wire _1480;
    wire [15:0] _1481;
    wire [15:0] _20;
    reg [15:0] cfg_t0_timeout;
    wire _1482;
    wire _1467;
    wire _1464;
    wire _1463;
    wire _1465;
    wire _1466;
    wire _1468;
    wire _1483;
    wire _1485;
    wire _1486;
    wire _1487;
    wire _1489;
    wire _21;
    wire _22;
    reg t0_waiting;
    wire [15:0] _1384;
    wire _1386;
    wire _1377;
    wire _1387;
    wire _1373;
    wire _1371;
    wire _1370;
    wire _1369;
    wire _1368;
    wire _1367;
    wire _1366;
    wire _1365;
    wire _1364;
    wire [2:0] _1223;
    reg _1372;
    wire _1374;
    wire _8451;
    wire _8450;
    wire _8452;
    wire _8453;
    wire _8446;
    wire _8445;
    wire _8443;
    wire _8444;
    wire _8440;
    wire _8441;
    wire _8442;
    wire [15:0] _8425;
    wire _8423;
    wire [15:0] _8426;
    wire _8419;
    wire [15:0] _8420;
    wire _8414;
    wire [15:0] _8415;
    wire [15:0] _8416;
    wire _8410;
    wire [15:0] _8411;
    wire [15:0] _8370;
    wire [15:0] _8369;
    wire [15:0] _8368;
    wire _8365;
    wire [15:0] _8366;
    wire [15:0] _8393;
    wire _8391;
    wire [15:0] _8394;
    wire [1:0] _8384;
    wire _8386;
    wire [15:0] _8387;
    wire _2220;
    wire [1:0] _2221;
    wire [3:0] _2222;
    wire [7:0] _2223;
    wire [15:0] _2224;
    wire [31:0] _2225;
    wire [31:0] _1549;
    wire [6:0] _1491;
    wire _1492;
    wire _1490;
    wire _1493;
    wire _1494;
    wire [15:0] _1495;
    wire [15:0] _23;
    reg [15:0] cfg_t0_crc_init_lo;
    wire [6:0] _1497;
    wire _1498;
    wire _1496;
    wire _1499;
    wire _1500;
    wire [15:0] _1501;
    wire [15:0] _24;
    reg [15:0] cfg_t0_crc_init_hi;
    wire [31:0] _1780;
    wire [15:0] _1777;
    wire [31:0] _1778;
    wire [31:0] _1779;
    wire [31:0] _1781;
    wire [31:0] _1782;
    wire _1775;
    wire [31:0] _1783;
    wire _1763;
    wire _1762;
    wire _1761;
    wire _1760;
    wire _1759;
    wire _1758;
    wire _1757;
    wire _1756;
    wire _1755;
    wire _1754;
    wire _1753;
    wire _1752;
    wire _1751;
    wire _1750;
    wire _1749;
    wire _1748;
    wire [4:0] _1745;
    wire [4:0] _1746;
    wire [3:0] _1747;
    reg _1764;
    wire [15:0] _1742;
    wire [15:0] _1743;
    wire _1744;
    wire _1558;
    wire _1765;
    wire _1555;
    wire _1766;
    wire [1:0] _1767;
    wire [3:0] _1768;
    wire [7:0] _1769;
    wire [15:0] _1770;
    wire [31:0] _1771;
    wire [6:0] _1503;
    wire _1504;
    wire _1502;
    wire _1505;
    wire _1506;
    wire [15:0] _1507;
    wire [15:0] _25;
    reg [15:0] cfg_t0_crc_poly_lo;
    wire [6:0] _1509;
    wire _1510;
    wire _1508;
    wire _1511;
    wire _1512;
    wire [15:0] _1513;
    wire [15:0] _26;
    reg [15:0] cfg_t0_crc_poly_hi;
    wire [31:0] _1554;
    wire [31:0] _1772;
    wire [30:0] _1552;
    wire [31:0] _1553;
    wire [31:0] _1773;
    wire _1545;
    wire _1543;
    wire _1541;
    wire _1546;
    wire _1529;
    wire _1530;
    wire _1527;
    wire _1532;
    wire _1533;
    wire _1518;
    wire _1534;
    wire _1535;
    wire _1536;
    wire _1537;
    wire _1539;
    wire _27;
    wire _28;
    reg t0_crc_run;
    wire _1540;
    wire _1547;
    wire [31:0] _1774;
    wire [31:0] _1784;
    wire [31:0] _1785;
    wire [31:0] _1786;
    wire [31:0] _1787;
    wire [31:0] _29;
    wire [31:0] _30;
    reg [31:0] t0_crc;
    wire [31:0] _2226;
    wire [15:0] _2227;
    wire _1360;
    wire _1358;
    wire _1359;
    wire _1361;
    wire [2:0] _1353;
    wire _1355;
    wire _1356;
    wire _1362;
    wire _1350;
    wire _1348;
    wire _1349;
    wire _1351;
    wire [2:0] _1343;
    wire _1345;
    wire _1346;
    wire _1352;
    wire _1340;
    wire _1338;
    wire _1339;
    wire _1341;
    wire [2:0] _1333;
    wire _1335;
    wire _1336;
    wire _1342;
    wire _1330;
    wire _1328;
    wire _1329;
    wire _1331;
    wire [2:0] _1323;
    wire _1325;
    wire _1326;
    wire _1332;
    wire _1320;
    wire _1318;
    wire _1319;
    wire _1321;
    wire [2:0] _1313;
    wire _1315;
    wire _1316;
    wire _1322;
    wire _1310;
    wire _1308;
    wire _1309;
    wire _1311;
    wire [2:0] _1303;
    wire _1305;
    wire _1306;
    wire _1312;
    wire _1300;
    wire _1298;
    wire _1299;
    wire _1301;
    wire [2:0] _1293;
    wire _1295;
    wire _1296;
    wire _1302;
    wire _1952;
    wire _1945;
    wire _1946;
    wire _1953;
    wire _1954;
    wire _31;
    reg smp_data;
    wire _2041;
    wire _1939;
    wire _1940;
    wire _1941;
    wire _1938;
    wire _1942;
    wire _1978;
    wire _1974;
    wire _1975;
    wire [7:0] _1959;
    wire [6:0] _1956;
    wire _1957;
    wire _1955;
    wire _1958;
    wire [7:0] _1960;
    wire [7:0] _32;
    reg [7:0] cfg_smp_sync;
    wire [7:0] _1970;
    wire [6:0] _1966;
    wire [7:0] _1967;
    wire [7:0] _1964;
    wire [7:0] _1965;
    wire _1915;
    wire _1908;
    wire _1881;
    wire _1882;
    wire _1883;
    wire _1909;
    wire _1916;
    wire _1917;
    wire _1918;
    wire [7:0] _1968;
    wire [7:0] _1969;
    wire [7:0] _1971;
    wire [7:0] _1972;
    wire [7:0] _33;
    reg [7:0] smp_history;
    wire [6:0] _1932;
    wire [7:0] _1933;
    wire _1934;
    wire _1935;
    wire _1936;
    wire _1937;
    wire _1976;
    wire _1977;
    wire _1979;
    wire _1980;
    wire _34;
    reg smp_synced;
    wire _1943;
    wire _1925;
    wire [3:0] _1998;
    wire [3:0] _1993;
    wire [3:0] _1907;
    wire _1990;
    wire _1991;
    wire [3:0] _1994;
    wire _1913;
    wire _1914;
    wire [3:0] _1995;
    wire [3:0] _1902;
    wire [3:0] _1898;
    wire _1899;
    wire _1900;
    wire [3:0] _1903;
    wire _1984;
    wire _1910;
    wire _1911;
    wire _1912;
    wire _1982;
    wire _1983;
    wire _1985;
    wire _1986;
    wire _35;
    reg smp_slevel;
    wire _1890;
    wire _1891;
    wire _1895;
    wire _1896;
    wire [3:0] _1904;
    wire [3:0] _1905;
    wire [3:0] _1906;
    wire _1877;
    wire _1878;
    wire [3:0] _1996;
    wire [3:0] _1997;
    wire [3:0] _1999;
    wire [3:0] _2000;
    wire [3:0] _36;
    reg [3:0] smp_run;
    wire _1923;
    wire [2:0] _1879;
    wire _1920;
    wire _1921;
    wire _1922;
    wire _1924;
    wire _1926;
    wire _1927;
    wire [4:0] _1876;
    wire _1885;
    wire _1853;
    wire [4:0] _1823;
    wire [4:0] _2023;
    wire [4:0] _1872;
    wire [4:0] _1873;
    wire [4:0] _1825;
    wire [4:0] _1844;
    wire [4:0] _1845;
    wire _1839;
    wire _1840;
    wire _2013;
    wire [2:0] _1861;
    wire [2:0] _2009;
    wire [2:0] _2005;
    wire _2002;
    wire _2003;
    wire [2:0] _2006;
    wire [2:0] _2008;
    wire [2:0] _2010;
    wire [2:0] _2011;
    wire [2:0] _37;
    reg [2:0] smp_missed;
    wire _1835;
    wire _1858;
    wire _1859;
    wire [2:0] _1862;
    wire [2:0] _1864;
    wire _1865;
    wire [2:0] _1833;
    wire _1857;
    wire _1866;
    wire _1855;
    wire _1867;
    wire _1851;
    wire _1852;
    wire _1868;
    wire _1869;
    wire _2014;
    wire _2015;
    wire _38;
    reg smp_carrier;
    wire [14:0] _2020;
    wire [6:0] _2017;
    wire _2018;
    wire _2016;
    wire _2019;
    wire [14:0] _2021;
    wire [14:0] _39;
    reg [14:0] cfg_smp_time;
    wire [4:0] _1829;
    wire _1830;
    wire _1831;
    wire _1832;
    wire _1841;
    wire _1842;
    wire [4:0] _1847;
    wire _1848;
    wire _1849;
    wire _1817;
    wire _1850;
    wire _1870;
    wire [4:0] _1875;
    wire [4:0] _2024;
    wire [4:0] _2025;
    wire [4:0] _40;
    reg [4:0] smp_phase;
    wire _1826;
    wire _1827;
    wire [9:0] _2029;
    wire _2030;
    wire _2031;
    wire [9:0] _2033;
    wire [9:0] _2034;
    wire [9:0] _2035;
    wire [9:0] _41;
    reg [9:0] smp_pre;
    wire _1951;
    wire _2037;
    wire _1800;
    wire _1799;
    wire _1798;
    wire _1797;
    wire _1796;
    wire _1795;
    wire _1794;
    wire _1793;
    reg _1801;
    reg smp_fall;
    reg smp_mid;
    wire _2038;
    wire _2039;
    wire _42;
    reg smp_last;
    wire _1815;
    wire _1814;
    wire _1813;
    wire _1812;
    wire _1811;
    wire _1810;
    wire _1809;
    wire _1808;
    reg _1816;
    wire _1821;
    wire _1828;
    wire _1854;
    wire _1886;
    wire _1928;
    wire _1944;
    wire _2040;
    wire [9:0] _1789;
    wire _1791;
    wire _1792;
    wire _2042;
    wire _2043;
    wire _43;
    reg smp_strobe;
    wire _1281;
    wire _1280;
    wire _1279;
    wire [1:0] _1278;
    reg _1282;
    wire _1276;
    wire _1275;
    wire _1274;
    wire [1:0] _1273;
    reg _1277;
    wire _1271;
    wire _1270;
    wire _1269;
    wire [1:0] _1268;
    reg _1272;
    wire _1266;
    wire _1265;
    wire _1264;
    wire [1:0] _1263;
    reg _1267;
    wire _1261;
    wire _1260;
    wire _1259;
    wire [1:0] _1258;
    reg _1262;
    wire _1256;
    wire _1255;
    wire _1254;
    wire [1:0] _1253;
    reg _1257;
    wire _1251;
    wire _1250;
    wire _1249;
    wire [1:0] _1248;
    reg _1252;
    wire _1246;
    wire _8316;
    wire _8315;
    wire _8314;
    wire _8313;
    wire _8312;
    wire _8311;
    wire _8310;
    wire _8309;
    reg _8317;
    wire _8308;
    wire [3:0] _8306;
    wire [2:0] _8303;
    wire [3:0] _8304;
    wire _8307;
    wire _8318;
    wire _8299;
    wire _8298;
    wire _8297;
    wire _8296;
    wire _8295;
    wire _8294;
    wire _8293;
    wire _8292;
    reg _8300;
    wire _8291;
    wire [3:0] _8289;
    wire [2:0] _8286;
    wire [3:0] _8287;
    wire _8290;
    wire _8301;
    wire _8282;
    wire _8281;
    wire _8280;
    wire _8279;
    wire _8278;
    wire _8277;
    wire _8276;
    wire _8275;
    reg _8283;
    wire _8274;
    wire [3:0] _8272;
    wire [2:0] _8269;
    wire [3:0] _8270;
    wire _8273;
    wire _8284;
    wire _8265;
    wire _8264;
    wire _8263;
    wire _8262;
    wire _8261;
    wire _8260;
    wire _8259;
    wire _8258;
    reg _8266;
    wire _8257;
    wire [3:0] _8255;
    wire [2:0] _8252;
    wire [3:0] _8253;
    wire _8256;
    wire _8267;
    wire _8248;
    wire _8247;
    wire _8246;
    wire _8245;
    wire _8244;
    wire _8243;
    wire _8242;
    wire _8241;
    reg _8249;
    wire _8240;
    wire [3:0] _8238;
    wire [2:0] _8235;
    wire [3:0] _8236;
    wire _8239;
    wire _8250;
    wire _8231;
    wire _8230;
    wire _8229;
    wire _8228;
    wire _8227;
    wire _8226;
    wire _8225;
    wire _8224;
    reg _8232;
    wire _8223;
    wire [3:0] _8221;
    wire [2:0] _8218;
    wire [3:0] _8219;
    wire _8222;
    wire _8233;
    wire _8214;
    wire _8213;
    wire _8212;
    wire _8211;
    wire _8210;
    wire _8209;
    wire _8208;
    wire _8207;
    reg _8215;
    wire _8206;
    wire [3:0] _8204;
    wire [2:0] _8201;
    wire [3:0] _8202;
    wire _8205;
    wire _8216;
    wire _8197;
    wire _8196;
    wire _8195;
    wire _8194;
    wire _8193;
    wire _8192;
    wire _8191;
    wire [1:0] _8184;
    wire [3:0] _8185;
    wire [2:0] _8180;
    wire [3:0] _8181;
    wire _8178;
    wire [3:0] _8182;
    wire _8177;
    wire [3:0] _8186;
    wire [2:0] _8174;
    wire [2:0] _8175;
    wire _8176;
    wire [3:0] _8188;
    wire [7:0] _8189;
    wire _8190;
    reg _8198;
    wire _8166;
    wire _8165;
    wire _8164;
    wire _8163;
    wire _8162;
    wire _8161;
    wire _8160;
    wire _8159;
    reg _8167;
    wire _8158;
    wire [2:0] _8155;
    wire [4:0] _8156;
    wire _8157;
    wire _8168;
    wire _8150;
    wire _8149;
    wire _8148;
    wire _8147;
    wire _8146;
    wire _8145;
    wire _8144;
    wire _8143;
    reg _8151;
    wire _8142;
    wire [2:0] _8139;
    wire [4:0] _8140;
    wire _8141;
    wire _8152;
    wire _8134;
    wire _8133;
    wire _8132;
    wire _8131;
    wire _8130;
    wire _8129;
    wire _8128;
    wire _8127;
    reg _8135;
    wire _8126;
    wire [2:0] _8123;
    wire [4:0] _8124;
    wire _8125;
    wire _8136;
    wire _8118;
    wire _8117;
    wire _8116;
    wire _8115;
    wire _8114;
    wire _8113;
    wire _8112;
    wire _8111;
    reg _8119;
    wire _8110;
    wire [2:0] _8107;
    wire [4:0] _8108;
    wire _8109;
    wire _8120;
    wire _8102;
    wire _8101;
    wire _8100;
    wire _8099;
    wire _8098;
    wire _8097;
    wire _8096;
    wire _8095;
    reg _8103;
    wire _8094;
    wire [2:0] _8091;
    wire [4:0] _8092;
    wire _8093;
    wire _8104;
    wire _8086;
    wire _8085;
    wire _8084;
    wire _8083;
    wire _8082;
    wire _8081;
    wire _8080;
    wire _8079;
    reg _8087;
    wire _8078;
    wire [2:0] _8075;
    wire [4:0] _8076;
    wire _8077;
    wire _8088;
    wire _8070;
    wire _8069;
    wire _8068;
    wire _8067;
    wire _8066;
    wire _8065;
    wire _8064;
    wire _8063;
    reg _8071;
    wire _8062;
    wire [2:0] _8059;
    wire [4:0] _8060;
    wire _8061;
    wire _8072;
    wire _8054;
    wire _8053;
    wire _8052;
    wire _8051;
    wire _8050;
    wire _8049;
    wire _8048;
    wire _8047;
    reg _8055;
    wire _8046;
    wire [2:0] _8043;
    wire [4:0] _8044;
    wire _8045;
    wire _8056;
    wire [7:0] _8169;
    wire _8036;
    wire _8035;
    wire _8034;
    wire _8033;
    wire _8032;
    wire _8031;
    wire _8030;
    wire _8029;
    reg _8037;
    wire _8028;
    wire [2:0] _8025;
    wire [3:0] _8026;
    wire _8027;
    wire _8038;
    wire _8021;
    wire _8020;
    wire _8019;
    wire _8018;
    wire _8017;
    wire _8016;
    wire _8015;
    wire _8014;
    reg _8022;
    wire _8013;
    wire [2:0] _8010;
    wire [3:0] _8011;
    wire _8012;
    wire _8023;
    wire _8006;
    wire _8005;
    wire _8004;
    wire _8003;
    wire _8002;
    wire _8001;
    wire _8000;
    wire _7999;
    reg _8007;
    wire _7998;
    wire [2:0] _7995;
    wire [3:0] _7996;
    wire _7997;
    wire _8008;
    wire _7991;
    wire _7990;
    wire _7989;
    wire _7988;
    wire _7987;
    wire _7986;
    wire _7985;
    wire _7984;
    reg _7992;
    wire _7983;
    wire [2:0] _7980;
    wire [3:0] _7981;
    wire _7982;
    wire _7993;
    wire _7976;
    wire _7975;
    wire _7974;
    wire _7973;
    wire _7972;
    wire _7971;
    wire _7970;
    wire _7969;
    reg _7977;
    wire _7968;
    wire [2:0] _7965;
    wire [3:0] _7966;
    wire _7967;
    wire _7978;
    wire _7961;
    wire _7960;
    wire _7959;
    wire _7958;
    wire _7957;
    wire _7956;
    wire _7955;
    wire _7954;
    reg _7962;
    wire _7953;
    wire [2:0] _7950;
    wire [3:0] _7951;
    wire _7952;
    wire _7963;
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
    wire [3:0] _7936;
    wire _7937;
    wire _7948;
    wire _7931;
    wire _7930;
    wire _7929;
    wire _7928;
    wire _7927;
    wire _7926;
    wire _7925;
    wire _7924;
    reg _7932;
    wire _7923;
    wire [3:0] _7921;
    wire [7:0] _849;
    wire [7:0] _2051;
    wire [6:0] _2045;
    wire _2046;
    wire _2044;
    wire _2047;
    wire _2050;
    wire [7:0] _2052;
    wire [7:0] _44;
    reg [7:0] cfg_t3_out_cfg;
    wire [2:0] _7918;
    wire [2:0] _7919;
    wire [3:0] _7920;
    wire _7922;
    wire _7933;
    wire [7:0] _8039;
    wire _7912;
    wire _7911;
    wire _7910;
    wire _7909;
    wire _7908;
    wire _7907;
    wire _7906;
    wire _7905;
    reg _7913;
    wire _7904;
    wire [2:0] _7901;
    wire [3:0] _7902;
    wire _7903;
    wire _7914;
    wire _7897;
    wire _7896;
    wire _7895;
    wire _7894;
    wire _7893;
    wire _7892;
    wire _7891;
    wire _7890;
    reg _7898;
    wire _7889;
    wire [2:0] _7886;
    wire [3:0] _7887;
    wire _7888;
    wire _7899;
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
    wire [3:0] _7872;
    wire _7873;
    wire _7884;
    wire _7867;
    wire _7866;
    wire _7865;
    wire _7864;
    wire _7863;
    wire _7862;
    wire _7861;
    wire _7860;
    reg _7868;
    wire _7859;
    wire [2:0] _7856;
    wire [3:0] _7857;
    wire _7858;
    wire _7869;
    wire _7852;
    wire _7851;
    wire _7850;
    wire _7849;
    wire _7848;
    wire _7847;
    wire _7846;
    wire _7845;
    reg _7853;
    wire _7844;
    wire [2:0] _7841;
    wire [3:0] _7842;
    wire _7843;
    wire _7854;
    wire _7837;
    wire _7836;
    wire _7835;
    wire _7834;
    wire _7833;
    wire _7832;
    wire _7831;
    wire _7830;
    reg _7838;
    wire _7829;
    wire [2:0] _7826;
    wire [3:0] _7827;
    wire _7828;
    wire _7839;
    wire _7822;
    wire _7821;
    wire _7820;
    wire _7819;
    wire _7818;
    wire _7817;
    wire _7816;
    wire _7815;
    reg _7823;
    wire _7814;
    wire [2:0] _7811;
    wire [3:0] _7812;
    wire _7813;
    wire _7824;
    wire _7807;
    wire _7806;
    wire _7805;
    wire _7804;
    wire _7803;
    wire _7802;
    wire _7801;
    wire _7800;
    reg _7808;
    wire _7799;
    wire [3:0] _7797;
    wire [7:0] _2058;
    wire [6:0] _2054;
    wire _2055;
    wire _2053;
    wire _2056;
    wire _2057;
    wire [7:0] _2059;
    wire [7:0] _45;
    reg [7:0] cfg_t3_set_cfg;
    wire [2:0] _7794;
    wire [2:0] _7795;
    wire [3:0] _7796;
    wire _7798;
    wire _7809;
    wire [7:0] _7915;
    wire _4396;
    wire _4395;
    wire _4394;
    wire _4393;
    wire _4392;
    wire _4391;
    wire _4390;
    wire _4389;
    reg _4397;
    wire _4388;
    wire [3:0] _4386;
    wire [2:0] _4383;
    wire [3:0] _4384;
    wire _4387;
    wire _4398;
    wire _4379;
    wire _4378;
    wire _4377;
    wire _4376;
    wire _4375;
    wire _4374;
    wire _4373;
    wire _4372;
    reg _4380;
    wire _4371;
    wire [3:0] _4369;
    wire [2:0] _4366;
    wire [3:0] _4367;
    wire _4370;
    wire _4381;
    wire _4362;
    wire _4361;
    wire _4360;
    wire _4359;
    wire _4358;
    wire _4357;
    wire _4356;
    wire _4355;
    reg _4363;
    wire _4354;
    wire [3:0] _4352;
    wire [2:0] _4349;
    wire [3:0] _4350;
    wire _4353;
    wire _4364;
    wire _4345;
    wire _4344;
    wire _4343;
    wire _4342;
    wire _4341;
    wire _4340;
    wire _4339;
    wire _4338;
    reg _4346;
    wire _4337;
    wire [3:0] _4335;
    wire [2:0] _4332;
    wire [3:0] _4333;
    wire _4336;
    wire _4347;
    wire _4328;
    wire _4327;
    wire _4326;
    wire _4325;
    wire _4324;
    wire _4323;
    wire _4322;
    wire _4321;
    reg _4329;
    wire _4320;
    wire [3:0] _4318;
    wire [2:0] _4315;
    wire [3:0] _4316;
    wire _4319;
    wire _4330;
    wire _4311;
    wire _4310;
    wire _4309;
    wire _4308;
    wire _4307;
    wire _4306;
    wire _4305;
    wire _4304;
    reg _4312;
    wire _4303;
    wire [3:0] _4301;
    wire [2:0] _4298;
    wire [3:0] _4299;
    wire _4302;
    wire _4313;
    wire _4294;
    wire _4293;
    wire _4292;
    wire _4291;
    wire _4290;
    wire _4289;
    wire _4288;
    wire _4287;
    reg _4295;
    wire _4286;
    wire [3:0] _4284;
    wire [2:0] _4281;
    wire [3:0] _4282;
    wire _4285;
    wire _4296;
    wire _4277;
    wire _4276;
    wire _4275;
    wire _4274;
    wire _4273;
    wire _4272;
    wire _4271;
    wire [1:0] _4264;
    wire [3:0] _4265;
    wire [2:0] _4260;
    wire [3:0] _4261;
    wire _4257;
    wire [3:0] _4262;
    wire _4256;
    wire [3:0] _4266;
    wire [2:0] _4253;
    wire [2:0] _4254;
    wire _4255;
    wire [3:0] _4268;
    wire [7:0] _4269;
    wire _4270;
    reg _4278;
    wire _4245;
    wire _4244;
    wire _4243;
    wire _4242;
    wire _4241;
    wire _4240;
    wire _4239;
    wire _4238;
    reg _4246;
    wire _4237;
    wire [2:0] _4234;
    wire [4:0] _4235;
    wire _4236;
    wire _4247;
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
    wire [2:0] _4218;
    wire [4:0] _4219;
    wire _4220;
    wire _4231;
    wire _4213;
    wire _4212;
    wire _4211;
    wire _4210;
    wire _4209;
    wire _4208;
    wire _4207;
    wire _4206;
    reg _4214;
    wire _4205;
    wire [2:0] _4202;
    wire [4:0] _4203;
    wire _4204;
    wire _4215;
    wire _4197;
    wire _4196;
    wire _4195;
    wire _4194;
    wire _4193;
    wire _4192;
    wire _4191;
    wire _4190;
    reg _4198;
    wire _4189;
    wire [2:0] _4186;
    wire [4:0] _4187;
    wire _4188;
    wire _4199;
    wire _4181;
    wire _4180;
    wire _4179;
    wire _4178;
    wire _4177;
    wire _4176;
    wire _4175;
    wire _4174;
    reg _4182;
    wire _4173;
    wire [2:0] _4170;
    wire [4:0] _4171;
    wire _4172;
    wire _4183;
    wire _4165;
    wire _4164;
    wire _4163;
    wire _4162;
    wire _4161;
    wire _4160;
    wire _4159;
    wire _4158;
    reg _4166;
    wire _4157;
    wire [2:0] _4154;
    wire [4:0] _4155;
    wire _4156;
    wire _4167;
    wire _4149;
    wire _4148;
    wire _4147;
    wire _4146;
    wire _4145;
    wire _4144;
    wire _4143;
    wire _4142;
    reg _4150;
    wire _4141;
    wire [2:0] _4138;
    wire [4:0] _4139;
    wire _4140;
    wire _4151;
    wire _4133;
    wire _4132;
    wire _4131;
    wire _4130;
    wire _4129;
    wire _4128;
    wire _4127;
    wire _4126;
    reg _4134;
    wire _4066;
    wire [2:0] _4063;
    wire [4:0] _4064;
    wire _4065;
    wire _4135;
    wire [7:0] _4248;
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
    wire [2:0] _4045;
    wire [3:0] _4046;
    wire _4047;
    wire _4058;
    wire _4041;
    wire _4040;
    wire _4039;
    wire _4038;
    wire _4037;
    wire _4036;
    wire _4035;
    wire _4034;
    reg _4042;
    wire _4033;
    wire [2:0] _4030;
    wire [3:0] _4031;
    wire _4032;
    wire _4043;
    wire _4026;
    wire _4025;
    wire _4024;
    wire _4023;
    wire _4022;
    wire _4021;
    wire _4020;
    wire _4019;
    reg _4027;
    wire _4018;
    wire [2:0] _4015;
    wire [3:0] _4016;
    wire _4017;
    wire _4028;
    wire _4011;
    wire _4010;
    wire _4009;
    wire _4008;
    wire _4007;
    wire _4006;
    wire _4005;
    wire _4004;
    reg _4012;
    wire _4003;
    wire [2:0] _4000;
    wire [3:0] _4001;
    wire _4002;
    wire _4013;
    wire _3996;
    wire _3995;
    wire _3994;
    wire _3993;
    wire _3992;
    wire _3991;
    wire _3990;
    wire _3989;
    reg _3997;
    wire _3988;
    wire [2:0] _3985;
    wire [3:0] _3986;
    wire _3987;
    wire _3998;
    wire _3981;
    wire _3980;
    wire _3979;
    wire _3978;
    wire _3977;
    wire _3976;
    wire _3975;
    wire _3974;
    reg _3982;
    wire _3973;
    wire [2:0] _3970;
    wire [3:0] _3971;
    wire _3972;
    wire _3983;
    wire _3966;
    wire _3965;
    wire _3964;
    wire _3963;
    wire _3962;
    wire _3961;
    wire _3960;
    wire _3959;
    reg _3967;
    wire _3958;
    wire [2:0] _3955;
    wire [3:0] _3956;
    wire _3957;
    wire _3968;
    wire _3951;
    wire _3950;
    wire _3949;
    wire _3948;
    wire _3947;
    wire _3946;
    wire _3945;
    wire _3944;
    reg _3952;
    wire _3916;
    wire [3:0] _3914;
    wire [7:0] _2067;
    wire [6:0] _2061;
    wire _2062;
    wire _2060;
    wire _2063;
    wire _2066;
    wire [7:0] _2068;
    wire [7:0] _46;
    reg [7:0] cfg_t2_out_cfg;
    wire [2:0] _3911;
    wire [2:0] _3912;
    wire [3:0] _3913;
    wire _3915;
    wire _3953;
    wire [7:0] _4059;
    wire _3905;
    wire _3904;
    wire _3903;
    wire _3902;
    wire _3901;
    wire _3900;
    wire _3899;
    wire _3898;
    reg _3906;
    wire _3897;
    wire [2:0] _3894;
    wire [3:0] _3895;
    wire _3896;
    wire _3907;
    wire _3890;
    wire _3889;
    wire _3888;
    wire _3887;
    wire _3886;
    wire _3885;
    wire _3884;
    wire _3883;
    reg _3891;
    wire _3882;
    wire [2:0] _3879;
    wire [3:0] _3880;
    wire _3881;
    wire _3892;
    wire _3875;
    wire _3874;
    wire _3873;
    wire _3872;
    wire _3871;
    wire _3870;
    wire _3869;
    wire _3868;
    reg _3876;
    wire _3867;
    wire [2:0] _3864;
    wire [3:0] _3865;
    wire _3866;
    wire _3877;
    wire _3860;
    wire _3859;
    wire _3858;
    wire _3857;
    wire _3856;
    wire _3855;
    wire _3854;
    wire _3853;
    reg _3861;
    wire _3852;
    wire [2:0] _3849;
    wire [3:0] _3850;
    wire _3851;
    wire _3862;
    wire _3845;
    wire _3844;
    wire _3843;
    wire _3842;
    wire _3841;
    wire _3840;
    wire _3839;
    wire _3838;
    reg _3846;
    wire _3837;
    wire [2:0] _3834;
    wire [3:0] _3835;
    wire _3836;
    wire _3847;
    wire _3830;
    wire _3829;
    wire _3828;
    wire _3827;
    wire _3826;
    wire _3825;
    wire _3824;
    wire _3823;
    reg _3831;
    wire _3822;
    wire [2:0] _3819;
    wire [3:0] _3820;
    wire _3821;
    wire _3832;
    wire _3815;
    wire _3814;
    wire _3813;
    wire _3812;
    wire _3811;
    wire _3810;
    wire _3809;
    wire _3808;
    reg _3816;
    wire _3807;
    wire [2:0] _3804;
    wire [3:0] _3805;
    wire _3806;
    wire _3817;
    wire _3800;
    wire _3799;
    wire _3798;
    wire _3797;
    wire _3796;
    wire _3795;
    wire _3794;
    wire _3793;
    reg _3801;
    wire _3789;
    wire [3:0] _3787;
    wire [7:0] _2074;
    wire [6:0] _2070;
    wire _2071;
    wire _2069;
    wire _2072;
    wire _2073;
    wire [7:0] _2075;
    wire [7:0] _47;
    reg [7:0] cfg_t2_set_cfg;
    wire [2:0] _3784;
    wire [2:0] _3785;
    wire [3:0] _3786;
    wire _3788;
    wire _3802;
    wire [7:0] _3908;
    wire _3635;
    wire _3634;
    wire _3633;
    wire _3632;
    wire _3631;
    wire _3630;
    wire _3629;
    wire _3628;
    reg _3636;
    wire _3627;
    wire [3:0] _3625;
    wire [2:0] _3622;
    wire [3:0] _3623;
    wire _3626;
    wire _3637;
    wire _3618;
    wire _3617;
    wire _3616;
    wire _3615;
    wire _3614;
    wire _3613;
    wire _3612;
    wire _3611;
    reg _3619;
    wire _3610;
    wire [3:0] _3608;
    wire [2:0] _3605;
    wire [3:0] _3606;
    wire _3609;
    wire _3620;
    wire _3601;
    wire _3600;
    wire _3599;
    wire _3598;
    wire _3597;
    wire _3596;
    wire _3595;
    wire _3594;
    reg _3602;
    wire _3593;
    wire [3:0] _3591;
    wire [2:0] _3588;
    wire [3:0] _3589;
    wire _3592;
    wire _3603;
    wire _3584;
    wire _3583;
    wire _3582;
    wire _3581;
    wire _3580;
    wire _3579;
    wire _3578;
    wire _3577;
    reg _3585;
    wire _3576;
    wire [3:0] _3574;
    wire [2:0] _3571;
    wire [3:0] _3572;
    wire _3575;
    wire _3586;
    wire _3567;
    wire _3566;
    wire _3565;
    wire _3564;
    wire _3563;
    wire _3562;
    wire _3561;
    wire _3560;
    reg _3568;
    wire _3559;
    wire [3:0] _3557;
    wire [2:0] _3554;
    wire [3:0] _3555;
    wire _3558;
    wire _3569;
    wire _3550;
    wire _3549;
    wire _3548;
    wire _3547;
    wire _3546;
    wire _3545;
    wire _3544;
    wire _3543;
    reg _3551;
    wire _3542;
    wire [3:0] _3540;
    wire [2:0] _3537;
    wire [3:0] _3538;
    wire _3541;
    wire _3552;
    wire _3533;
    wire _3532;
    wire _3531;
    wire _3530;
    wire _3529;
    wire _3528;
    wire _3527;
    wire _3526;
    reg _3534;
    wire _3525;
    wire [3:0] _3523;
    wire [2:0] _3520;
    wire [3:0] _3521;
    wire _3524;
    wire _3535;
    wire _3516;
    wire _3515;
    wire _3514;
    wire _3513;
    wire _3512;
    wire _3511;
    wire _3510;
    wire [1:0] _3503;
    wire [3:0] _3504;
    wire [2:0] _3499;
    wire [3:0] _3500;
    wire _3496;
    wire [3:0] _3501;
    wire _3495;
    wire [3:0] _3505;
    wire [2:0] _3492;
    wire [2:0] _3493;
    wire _3494;
    wire [3:0] _3507;
    wire [7:0] _3508;
    wire _3509;
    reg _3517;
    wire _3484;
    wire _3483;
    wire _3482;
    wire _3481;
    wire _3480;
    wire _3479;
    wire _3478;
    wire _3477;
    reg _3485;
    wire _3476;
    wire [2:0] _3473;
    wire [4:0] _3474;
    wire _3475;
    wire _3486;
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
    wire [2:0] _3457;
    wire [4:0] _3458;
    wire _3459;
    wire _3470;
    wire _3452;
    wire _3451;
    wire _3450;
    wire _3449;
    wire _3448;
    wire _3447;
    wire _3446;
    wire _3445;
    reg _3453;
    wire _3444;
    wire [2:0] _3441;
    wire [4:0] _3442;
    wire _3443;
    wire _3454;
    wire _3436;
    wire _3435;
    wire _3434;
    wire _3433;
    wire _3432;
    wire _3431;
    wire _3430;
    wire _3429;
    reg _3437;
    wire _3428;
    wire [2:0] _3425;
    wire [4:0] _3426;
    wire _3427;
    wire _3438;
    wire _3420;
    wire _3419;
    wire _3418;
    wire _3417;
    wire _3416;
    wire _3415;
    wire _3414;
    wire _3413;
    reg _3421;
    wire _3412;
    wire [2:0] _3409;
    wire [4:0] _3410;
    wire _3411;
    wire _3422;
    wire _3404;
    wire _3403;
    wire _3402;
    wire _3401;
    wire _3400;
    wire _3399;
    wire _3398;
    wire _3397;
    reg _3405;
    wire _3396;
    wire [2:0] _3393;
    wire [4:0] _3394;
    wire _3395;
    wire _3406;
    wire _3388;
    wire _3387;
    wire _3386;
    wire _3385;
    wire _3384;
    wire _3383;
    wire _3382;
    wire _3381;
    reg _3389;
    wire _3380;
    wire [2:0] _3377;
    wire [4:0] _3378;
    wire _3379;
    wire _3390;
    wire _3372;
    wire _3371;
    wire _3370;
    wire _3369;
    wire _3368;
    wire _3367;
    wire _3366;
    wire _3365;
    reg _3373;
    wire _3305;
    wire [2:0] _3302;
    wire [4:0] _3303;
    wire _3304;
    wire _3374;
    wire [7:0] _3487;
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
    wire [2:0] _3284;
    wire [3:0] _3285;
    wire _3286;
    wire _3297;
    wire _3280;
    wire _3279;
    wire _3278;
    wire _3277;
    wire _3276;
    wire _3275;
    wire _3274;
    wire _3273;
    reg _3281;
    wire _3272;
    wire [2:0] _3269;
    wire [3:0] _3270;
    wire _3271;
    wire _3282;
    wire _3265;
    wire _3264;
    wire _3263;
    wire _3262;
    wire _3261;
    wire _3260;
    wire _3259;
    wire _3258;
    reg _3266;
    wire _3257;
    wire [2:0] _3254;
    wire [3:0] _3255;
    wire _3256;
    wire _3267;
    wire _3250;
    wire _3249;
    wire _3248;
    wire _3247;
    wire _3246;
    wire _3245;
    wire _3244;
    wire _3243;
    reg _3251;
    wire _3242;
    wire [2:0] _3239;
    wire [3:0] _3240;
    wire _3241;
    wire _3252;
    wire _3235;
    wire _3234;
    wire _3233;
    wire _3232;
    wire _3231;
    wire _3230;
    wire _3229;
    wire _3228;
    reg _3236;
    wire _3227;
    wire [2:0] _3224;
    wire [3:0] _3225;
    wire _3226;
    wire _3237;
    wire _3220;
    wire _3219;
    wire _3218;
    wire _3217;
    wire _3216;
    wire _3215;
    wire _3214;
    wire _3213;
    reg _3221;
    wire _3212;
    wire [2:0] _3209;
    wire [3:0] _3210;
    wire _3211;
    wire _3222;
    wire _3205;
    wire _3204;
    wire _3203;
    wire _3202;
    wire _3201;
    wire _3200;
    wire _3199;
    wire _3198;
    reg _3206;
    wire _3197;
    wire [2:0] _3194;
    wire [3:0] _3195;
    wire _3196;
    wire _3207;
    wire _3190;
    wire _3189;
    wire _3188;
    wire _3187;
    wire _3186;
    wire _3185;
    wire _3184;
    wire _3183;
    reg _3191;
    wire _3155;
    wire [3:0] _3153;
    wire [7:0] _2083;
    wire _2078;
    wire _2076;
    wire _2079;
    wire _2082;
    wire [7:0] _2084;
    wire [7:0] _48;
    reg [7:0] cfg_t1_out_cfg;
    wire [2:0] _3150;
    wire [2:0] _3151;
    wire [3:0] _3152;
    wire _3154;
    wire _3192;
    wire [7:0] _3298;
    wire _3144;
    wire _3143;
    wire _3142;
    wire _3141;
    wire _3140;
    wire _3139;
    wire _3138;
    wire _3137;
    reg _3145;
    wire _3136;
    wire [2:0] _3133;
    wire [3:0] _3134;
    wire _3135;
    wire _3146;
    wire _3129;
    wire _3128;
    wire _3127;
    wire _3126;
    wire _3125;
    wire _3124;
    wire _3123;
    wire _3122;
    reg _3130;
    wire _3121;
    wire [2:0] _3118;
    wire [3:0] _3119;
    wire _3120;
    wire _3131;
    wire _3114;
    wire _3113;
    wire _3112;
    wire _3111;
    wire _3110;
    wire _3109;
    wire _3108;
    wire _3107;
    reg _3115;
    wire _3106;
    wire [2:0] _3103;
    wire [3:0] _3104;
    wire _3105;
    wire _3116;
    wire _3099;
    wire _3098;
    wire _3097;
    wire _3096;
    wire _3095;
    wire _3094;
    wire _3093;
    wire _3092;
    reg _3100;
    wire _3091;
    wire [2:0] _3088;
    wire [3:0] _3089;
    wire _3090;
    wire _3101;
    wire _3084;
    wire _3083;
    wire _3082;
    wire _3081;
    wire _3080;
    wire _3079;
    wire _3078;
    wire _3077;
    reg _3085;
    wire _3076;
    wire [2:0] _3073;
    wire [3:0] _3074;
    wire _3075;
    wire _3086;
    wire _3069;
    wire _3068;
    wire _3067;
    wire _3066;
    wire _3065;
    wire _3064;
    wire _3063;
    wire _3062;
    reg _3070;
    wire _3061;
    wire [2:0] _3058;
    wire [3:0] _3059;
    wire _3060;
    wire _3071;
    wire _3054;
    wire _3053;
    wire _3052;
    wire _3051;
    wire _3050;
    wire _3049;
    wire _3048;
    wire _3047;
    reg _3055;
    wire _3046;
    wire [2:0] _3043;
    wire [3:0] _3044;
    wire _3045;
    wire _3056;
    wire _3039;
    wire _3038;
    wire _3037;
    wire _3036;
    wire _3035;
    wire _3034;
    wire _3033;
    wire _3032;
    reg _3040;
    wire _3028;
    wire [3:0] _3026;
    wire [7:0] _2090;
    wire _2087;
    wire _2085;
    wire _2088;
    wire _2089;
    wire [7:0] _2091;
    wire [7:0] _49;
    reg [7:0] cfg_t1_set_cfg;
    wire [2:0] _3023;
    wire [2:0] _3024;
    wire [3:0] _3025;
    wire _3027;
    wire _3041;
    wire [7:0] _3147;
    wire _2874;
    wire _2873;
    wire _2872;
    wire _2871;
    wire _2870;
    wire _2869;
    wire _2868;
    wire _2867;
    reg _2875;
    wire _2866;
    wire [3:0] _2864;
    wire [2:0] _2861;
    wire [3:0] _2862;
    wire _2865;
    wire _2876;
    wire _2857;
    wire _2856;
    wire _2855;
    wire _2854;
    wire _2853;
    wire _2852;
    wire _2851;
    wire _2850;
    reg _2858;
    wire _2849;
    wire [3:0] _2847;
    wire [2:0] _2844;
    wire [3:0] _2845;
    wire _2848;
    wire _2859;
    wire _2840;
    wire _2839;
    wire _2838;
    wire _2837;
    wire _2836;
    wire _2835;
    wire _2834;
    wire _2833;
    reg _2841;
    wire _2832;
    wire [3:0] _2830;
    wire [2:0] _2827;
    wire [3:0] _2828;
    wire _2831;
    wire _2842;
    wire _2823;
    wire _2822;
    wire _2821;
    wire _2820;
    wire _2819;
    wire _2818;
    wire _2817;
    wire _2816;
    reg _2824;
    wire _2815;
    wire [3:0] _2813;
    wire [2:0] _2810;
    wire [3:0] _2811;
    wire _2814;
    wire _2825;
    wire _2806;
    wire _2805;
    wire _2804;
    wire _2803;
    wire _2802;
    wire _2801;
    wire _2800;
    wire _2799;
    reg _2807;
    wire _2798;
    wire [3:0] _2796;
    wire [2:0] _2793;
    wire [3:0] _2794;
    wire _2797;
    wire _2808;
    wire _2789;
    wire _2788;
    wire _2787;
    wire _2786;
    wire _2785;
    wire _2784;
    wire _2783;
    wire _2782;
    reg _2790;
    wire _2781;
    wire [3:0] _2779;
    wire [2:0] _2776;
    wire [3:0] _2777;
    wire _2780;
    wire _2791;
    wire _2772;
    wire _2771;
    wire _2770;
    wire _2769;
    wire _2768;
    wire _2767;
    wire _2766;
    wire _2765;
    reg _2773;
    wire _2764;
    wire [3:0] _2762;
    wire [2:0] _2759;
    wire [3:0] _2760;
    wire _2763;
    wire _2774;
    wire _2755;
    wire _2754;
    wire _2753;
    wire _2752;
    wire _2751;
    wire _2750;
    wire _2749;
    wire [1:0] _2742;
    wire [3:0] _2743;
    wire [2:0] _2738;
    wire [3:0] _2739;
    wire [3:0] _2736;
    wire _2735;
    wire [3:0] _2740;
    wire _2734;
    wire [3:0] _2744;
    wire [2:0] _2731;
    wire [2:0] _2732;
    wire _2733;
    wire [3:0] _2746;
    wire [7:0] _2747;
    wire _2748;
    reg _2756;
    wire _2723;
    wire _2722;
    wire _2721;
    wire _2720;
    wire _2719;
    wire _2718;
    wire _2717;
    wire _2716;
    reg _2724;
    wire _2715;
    wire [2:0] _2712;
    wire [4:0] _2713;
    wire _2714;
    wire _2725;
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
    wire [2:0] _2696;
    wire [4:0] _2697;
    wire _2698;
    wire _2709;
    wire _2691;
    wire _2690;
    wire _2689;
    wire _2688;
    wire _2687;
    wire _2686;
    wire _2685;
    wire _2684;
    reg _2692;
    wire _2683;
    wire [2:0] _2680;
    wire [4:0] _2681;
    wire _2682;
    wire _2693;
    wire _2675;
    wire _2674;
    wire _2673;
    wire _2672;
    wire _2671;
    wire _2670;
    wire _2669;
    wire _2668;
    reg _2676;
    wire _2667;
    wire [2:0] _2664;
    wire [4:0] _2665;
    wire _2666;
    wire _2677;
    wire _2659;
    wire _2658;
    wire _2657;
    wire _2656;
    wire _2655;
    wire _2654;
    wire _2653;
    wire _2652;
    reg _2660;
    wire _2651;
    wire [2:0] _2648;
    wire [4:0] _2649;
    wire _2650;
    wire _2661;
    wire _2643;
    wire _2642;
    wire _2641;
    wire _2640;
    wire _2639;
    wire _2638;
    wire _2637;
    wire _2636;
    reg _2644;
    wire _2635;
    wire [2:0] _2632;
    wire [4:0] _2633;
    wire _2634;
    wire _2645;
    wire _2627;
    wire _2626;
    wire _2625;
    wire _2624;
    wire _2623;
    wire _2622;
    wire _2621;
    wire _2620;
    reg _2628;
    wire _2619;
    wire [2:0] _2616;
    wire [4:0] _2617;
    wire _2618;
    wire _2629;
    wire _2611;
    wire _2610;
    wire _2609;
    wire _2608;
    wire _2607;
    wire _2606;
    wire _2605;
    wire [15:0] _1615;
    wire [31:0] _1616;
    wire [23:0] _1611;
    wire [31:0] _1612;
    wire [27:0] _1607;
    wire [31:0] _1608;
    wire [29:0] _1603;
    wire [31:0] _1604;
    wire [30:0] _1599;
    wire [31:0] _1600;
    wire [31:0] _1597;
    wire _1595;
    wire [31:0] _1601;
    wire _1594;
    wire [31:0] _1605;
    wire _1593;
    wire [31:0] _1609;
    wire _1592;
    wire [31:0] _1613;
    wire [4:0] _1589;
    wire [4:0] _1590;
    wire _1591;
    wire [31:0] _1617;
    wire [15:0] _1618;
    wire [15:0] _2285;
    wire [31:0] _2287;
    wire [23:0] _2281;
    wire [31:0] _2283;
    wire [27:0] _2277;
    wire [31:0] _2279;
    wire [29:0] _2273;
    wire [31:0] _2275;
    wire [30:0] _2269;
    wire [31:0] _2271;
    wire [31:0] _2268;
    wire _2266;
    wire [31:0] _2272;
    wire _2265;
    wire [31:0] _2276;
    wire _2264;
    wire [31:0] _2280;
    wire _2263;
    wire [31:0] _2284;
    wire _2262;
    wire [31:0] _2288;
    wire [15:0] _2289;
    wire [15:0] _2258;
    wire [31:0] _2259;
    wire [23:0] _2254;
    wire [31:0] _2255;
    wire [27:0] _2250;
    wire [31:0] _2251;
    wire [29:0] _2246;
    wire [31:0] _2247;
    wire [30:0] _2242;
    wire [31:0] _2243;
    wire [31:0] _2240;
    wire _2238;
    wire [31:0] _2244;
    wire _2237;
    wire [31:0] _2248;
    wire _2236;
    wire [31:0] _2252;
    wire _2235;
    wire [31:0] _2256;
    wire _2234;
    wire [31:0] _2260;
    wire [15:0] _2261;
    wire [15:0] _2290;
    wire [15:0] _2291;
    wire [15:0] _2232;
    wire _2213;
    wire [15:0] _2229;
    wire [15:0] _2230;
    wire _2212;
    wire [15:0] _2231;
    wire _2211;
    wire [15:0] _2233;
    wire _2210;
    wire [15:0] _2292;
    wire _2205;
    wire _2206;
    reg [15:0] t0_tx_mem_3;
    wire _2199;
    wire _2200;
    reg [15:0] t0_tx_mem_2;
    wire _2193;
    wire _2194;
    reg [15:0] t0_tx_mem_1;
    wire [1:0] _2117;
    wire [1:0] _2118;
    wire [1:0] _50;
    reg [1:0] t0_tx_wr;
    wire _2187;
    wire _2188;
    wire [15:0] _2183;
    reg [15:0] t0_tx_mem_0;
    wire [1:0] _2125;
    wire [1:0] _2126;
    wire [1:0] _51;
    reg [1:0] t0_tx_rd;
    reg [15:0] _2208;
    wire _2119;
    wire _2131;
    wire _2128;
    wire _2129;
    wire _2130;
    wire _2132;
    wire _2150;
    wire _2153;
    wire _52;
    wire _2120;
    wire [2:0] _2158;
    wire _2110;
    wire _2111;
    wire _2104;
    wire _2102;
    wire _2105;
    wire _2106;
    wire [6:0] _2097;
    wire _2098;
    wire _2096;
    wire _2099;
    wire _2100;
    wire _2107;
    wire _2094;
    wire _2095;
    wire _2108;
    wire _2112;
    wire [2:0] _2155;
    wire [2:0] _2156;
    wire [2:0] _2159;
    wire [2:0] _53;
    reg [2:0] t0_tx_level;
    wire _1395;
    wire _2148;
    wire [4:0] _2142;
    wire [5:0] _2139;
    wire [5:0] _2138;
    wire [5:0] _2140;
    wire [5:0] _2137;
    wire _2141;
    wire [4:0] _2144;
    wire _2145;
    wire _2146;
    wire _2134;
    wire _2135;
    wire _2136;
    wire _2147;
    wire _2149;
    wire [4:0] _2177;
    wire [4:0] _2174;
    wire _2168;
    wire [4:0] _2170;
    wire [4:0] _2171;
    wire _2166;
    wire [4:0] _2172;
    wire _2165;
    wire [4:0] _2175;
    wire _2163;
    wire [4:0] _2178;
    wire [4:0] _2161;
    wire [4:0] _2179;
    wire [4:0] _2180;
    wire [4:0] _2181;
    wire [4:0] _2182;
    wire [4:0] _54;
    wire [4:0] _55;
    reg [4:0] t0_osr_count;
    wire _1411;
    wire _1412;
    wire _1406;
    wire _1405;
    wire _1407;
    wire _1413;
    wire _2151;
    wire _2152;
    wire [15:0] _2209;
    wire [15:0] _2293;
    wire [15:0] _2294;
    wire [15:0] _2295;
    wire [15:0] _2297;
    wire [15:0] _56;
    wire [15:0] _57;
    reg [15:0] t0_osr;
    wire [15:0] _1588;
    wire _1556;
    wire [15:0] _1619;
    wire _2604;
    reg _2612;
    wire _2603;
    wire [2:0] _2600;
    wire [4:0] _2601;
    wire _2602;
    wire _2613;
    wire [7:0] _2726;
    wire _2593;
    wire _2592;
    wire _2591;
    wire _2590;
    wire _2589;
    wire _2588;
    wire _2587;
    wire _2586;
    reg _2594;
    wire _2585;
    wire [2:0] _2582;
    wire [3:0] _2583;
    wire _2584;
    wire _2595;
    wire _2578;
    wire _2577;
    wire _2576;
    wire _2575;
    wire _2574;
    wire _2573;
    wire _2572;
    wire _2571;
    reg _2579;
    wire _2570;
    wire [2:0] _2567;
    wire [3:0] _2568;
    wire _2569;
    wire _2580;
    wire _2563;
    wire _2562;
    wire _2561;
    wire _2560;
    wire _2559;
    wire _2558;
    wire _2557;
    wire _2556;
    reg _2564;
    wire _2555;
    wire [2:0] _2552;
    wire [3:0] _2553;
    wire _2554;
    wire _2565;
    wire _2548;
    wire _2547;
    wire _2546;
    wire _2545;
    wire _2544;
    wire _2543;
    wire _2542;
    wire _2541;
    reg _2549;
    wire _2540;
    wire [2:0] _2537;
    wire [3:0] _2538;
    wire _2539;
    wire _2550;
    wire _2533;
    wire _2532;
    wire _2531;
    wire _2530;
    wire _2529;
    wire _2528;
    wire _2527;
    wire _2526;
    reg _2534;
    wire _2525;
    wire [2:0] _2522;
    wire [3:0] _2523;
    wire _2524;
    wire _2535;
    wire _2518;
    wire _2517;
    wire _2516;
    wire _2515;
    wire _2514;
    wire _2513;
    wire _2512;
    wire _2511;
    reg _2519;
    wire _2510;
    wire [2:0] _2507;
    wire [3:0] _2508;
    wire _2509;
    wire _2520;
    wire _2503;
    wire _2502;
    wire _2501;
    wire _2500;
    wire _2499;
    wire _2498;
    wire _2497;
    wire _2496;
    reg _2504;
    wire _2495;
    wire [2:0] _2492;
    wire [3:0] _2493;
    wire _2494;
    wire _2505;
    wire _2488;
    wire _2487;
    wire _2486;
    wire _2485;
    wire _2484;
    wire _2483;
    wire _2482;
    wire _2481;
    reg _2489;
    wire _2480;
    wire [3:0] _2478;
    wire [7:0] _2303;
    wire _2300;
    wire _2298;
    wire _2301;
    wire _2302;
    wire [7:0] _2304;
    wire [7:0] _58;
    reg [7:0] cfg_t0_out_cfg;
    wire [2:0] _2475;
    wire [2:0] _2476;
    wire [3:0] _2477;
    wire _2479;
    wire _2490;
    wire [7:0] _2596;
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
    wire [3:0] _2459;
    wire _2460;
    wire _2471;
    wire _2454;
    wire _2453;
    wire _2452;
    wire _2451;
    wire _2450;
    wire _2449;
    wire _2448;
    wire _2447;
    reg _2455;
    wire _2446;
    wire [2:0] _2443;
    wire [3:0] _2444;
    wire _2445;
    wire _2456;
    wire _2439;
    wire _2438;
    wire _2437;
    wire _2436;
    wire _2435;
    wire _2434;
    wire _2433;
    wire _2432;
    reg _2440;
    wire _2431;
    wire [2:0] _2428;
    wire [3:0] _2429;
    wire _2430;
    wire _2441;
    wire _2424;
    wire _2423;
    wire _2422;
    wire _2421;
    wire _2420;
    wire _2419;
    wire _2418;
    wire _2417;
    reg _2425;
    wire _2416;
    wire [2:0] _2413;
    wire [3:0] _2414;
    wire _2415;
    wire _2426;
    wire _2409;
    wire _2408;
    wire _2407;
    wire _2406;
    wire _2405;
    wire _2404;
    wire _2403;
    wire _2402;
    reg _2410;
    wire _2401;
    wire [2:0] _2398;
    wire [3:0] _2399;
    wire _2400;
    wire _2411;
    wire _2394;
    wire _2393;
    wire _2392;
    wire _2391;
    wire _2390;
    wire _2389;
    wire _2388;
    wire _2387;
    reg _2395;
    wire _2386;
    wire [2:0] _2383;
    wire [3:0] _2384;
    wire _2385;
    wire _2396;
    wire _2379;
    wire _2378;
    wire _2377;
    wire _2376;
    wire _2375;
    wire _2374;
    wire _2373;
    wire _2372;
    reg _2380;
    wire _2371;
    wire [2:0] _2368;
    wire [3:0] _2369;
    wire _2370;
    wire _2381;
    wire _2364;
    wire _2363;
    wire _2362;
    wire _2361;
    wire _2360;
    wire _2359;
    wire _2358;
    wire _2357;
    reg _2365;
    wire _2353;
    wire [3:0] _2351;
    wire [7:0] _2310;
    wire _2307;
    wire _2305;
    wire _2308;
    wire _2309;
    wire [7:0] _2311;
    wire [7:0] _59;
    reg [7:0] cfg_t0_set_cfg;
    wire [2:0] _2348;
    wire [2:0] _2349;
    wire [3:0] _2350;
    wire _2352;
    wire _2366;
    wire [7:0] _2472;
    wire _2345;
    wire _2342;
    wire _2343;
    wire _2346;
    wire [7:0] _2473;
    wire _2338;
    wire _2339;
    wire _2335;
    wire _2336;
    wire _2340;
    wire [7:0] _2597;
    wire [1:0] _2330;
    wire _2332;
    wire _2328;
    wire _2329;
    wire _2333;
    wire [7:0] _2727;
    wire _2728;
    wire [1:0] _2324;
    wire [3:0] _2325;
    wire [5:0] _2317;
    wire [6:0] _2313;
    wire _2314;
    wire _2312;
    wire _2315;
    wire _2316;
    wire [5:0] _2318;
    wire [5:0] _60;
    reg [5:0] cfg_t0_sideset;
    wire [2:0] _2320;
    wire [2:0] _2321;
    wire [3:0] _2322;
    wire _2326;
    wire _2757;
    wire [7:0] _2877;
    wire [7:0] _2878;
    wire [7:0] _2879;
    wire [7:0] _2880;
    wire [7:0] _61;
    wire _3020;
    wire _3016;
    wire _3017;
    wire _3021;
    wire [7:0] _3148;
    wire _3012;
    wire _3013;
    wire _3002;
    wire _3003;
    wire _3014;
    wire [7:0] _3299;
    wire [1:0] _2997;
    wire _2999;
    wire _2995;
    wire _2996;
    wire _3000;
    wire [7:0] _3488;
    wire _3489;
    wire [3:0] _2909;
    wire [2:0] _2904;
    wire [2:0] _2905;
    wire [3:0] _2906;
    wire _2910;
    wire _3518;
    wire [7:0] _3638;
    wire [7:0] _3639;
    wire [7:0] _3640;
    wire [7:0] _3641;
    wire [7:0] _62;
    wire _3781;
    wire _3777;
    wire _3778;
    wire _3782;
    wire [7:0] _3909;
    wire _3773;
    wire _3774;
    wire _3763;
    wire _3764;
    wire _3775;
    wire [7:0] _4060;
    wire [1:0] _3758;
    wire _3760;
    wire _3756;
    wire _3757;
    wire _3761;
    wire [7:0] _4249;
    wire _4250;
    wire [3:0] _3670;
    wire [2:0] _3665;
    wire [2:0] _3666;
    wire [3:0] _3667;
    wire _3671;
    wire _4279;
    wire [7:0] _4399;
    wire [7:0] _4400;
    wire [7:0] _4401;
    wire [7:0] _4402;
    wire [7:0] _63;
    wire _7791;
    wire _7788;
    wire _7789;
    wire _7792;
    wire [7:0] _7916;
    wire _7784;
    wire _7785;
    wire _7781;
    wire _7782;
    wire _7786;
    wire [7:0] _8040;
    wire [1:0] _7776;
    wire _7778;
    wire _7774;
    wire _7775;
    wire _7779;
    wire [7:0] _8170;
    wire _8171;
    wire [3:0] _7771;
    wire [2:0] _7767;
    wire [2:0] _7768;
    wire [3:0] _7769;
    wire _7772;
    wire _8199;
    wire [7:0] _8319;
    wire [3:0] _7743;
    wire [1:0] _7737;
    wire [3:0] _7738;
    wire _7732;
    wire [3:0] _7735;
    wire [5:0] _4408;
    wire [6:0] _4404;
    wire _4405;
    wire _4403;
    wire _4406;
    wire _4407;
    wire [5:0] _4409;
    wire [5:0] _64;
    reg [5:0] cfg_t3_sideset;
    wire [1:0] _7730;
    wire _7731;
    wire [3:0] _7739;
    wire [3:0] _7729;
    wire [3:0] _7740;
    wire _4518;
    wire _4483;
    wire _4482;
    wire _4484;
    wire _4485;
    wire _4474;
    wire _4476;
    wire _4479;
    wire _4471;
    wire _4458;
    wire [5:0] _7713;
    wire [7:0] _4415;
    wire [6:0] _4411;
    wire _4412;
    wire _4410;
    wire _4413;
    wire _4414;
    wire [7:0] _4416;
    wire [7:0] _65;
    reg [7:0] cfg_t3_start;
    wire [1:0] _4536;
    wire [1:0] _4530;
    wire _4529;
    wire [1:0] _4531;
    wire _4526;
    wire [1:0] _4532;
    wire [1:0] _4533;
    wire [1:0] _4534;
    wire [1:0] _4535;
    wire [1:0] _4537;
    wire [1:0] _66;
    wire [1:0] _67;
    reg [1:0] t3_page;
    wire [7:0] _7714;
    wire [7:0] _4543;
    wire [6:0] _4539;
    wire _4540;
    wire _4538;
    wire _4541;
    wire _4542;
    wire [7:0] _4544;
    wire [7:0] _68;
    reg [7:0] cfg_t3_timeout_vector;
    wire _7712;
    wire [7:0] _7715;
    wire [7:0] _7710;
    wire [15:0] _4553;
    wire [15:0] _4554;
    wire [15:0] _4555;
    wire [15:0] _4556;
    wire [15:0] _4558;
    wire [15:0] _69;
    wire [15:0] _70;
    reg [15:0] t3_wait_count;
    wire [6:0] _4560;
    wire _4561;
    wire _4559;
    wire _4562;
    wire _4563;
    wire [15:0] _4564;
    wire [15:0] _71;
    reg [15:0] cfg_t3_timeout;
    wire _4550;
    wire _4547;
    wire _4546;
    wire _4548;
    wire _4549;
    wire _4551;
    wire _4566;
    wire _4568;
    wire _4569;
    wire _4570;
    wire _4572;
    wire _72;
    wire _73;
    reg t3_waiting;
    wire [15:0] _4467;
    wire _4469;
    wire _4460;
    wire _4470;
    wire _4456;
    wire _4454;
    wire _4453;
    wire _4452;
    wire _4451;
    wire _4450;
    wire _4449;
    wire _4448;
    wire _4447;
    wire [2:0] _4446;
    reg _4455;
    wire _4457;
    wire _7705;
    wire _7704;
    wire _7706;
    wire _7707;
    wire _7700;
    wire _7699;
    wire _7697;
    wire _7698;
    wire _7694;
    wire _7695;
    wire _7696;
    wire [15:0] _7679;
    wire _7677;
    wire [15:0] _7680;
    wire _7673;
    wire [15:0] _7674;
    wire _7668;
    wire [15:0] _7669;
    wire [15:0] _7670;
    wire _7664;
    wire [15:0] _7665;
    wire [15:0] _7621;
    wire [15:0] _7620;
    wire [15:0] _7619;
    wire _7616;
    wire [15:0] _7617;
    wire [15:0] _7647;
    wire _7645;
    wire [15:0] _7648;
    wire [1:0] _7638;
    wire _7640;
    wire [15:0] _7641;
    wire _7458;
    wire [1:0] _7459;
    wire [3:0] _7460;
    wire [7:0] _7461;
    wire [15:0] _7462;
    wire [31:0] _7463;
    wire [6:0] _4574;
    wire _4575;
    wire _4573;
    wire _4576;
    wire _4577;
    wire [15:0] _4578;
    wire [15:0] _74;
    reg [15:0] cfg_t3_crc_init_lo;
    wire [6:0] _4580;
    wire _4581;
    wire _4579;
    wire _4582;
    wire _4583;
    wire [15:0] _4584;
    wire [15:0] _75;
    reg [15:0] cfg_t3_crc_init_hi;
    wire [31:0] _4863;
    wire [15:0] _4860;
    wire [31:0] _4861;
    wire [31:0] _4862;
    wire [31:0] _4864;
    wire [31:0] _4865;
    wire _4858;
    wire [31:0] _4866;
    wire _4846;
    wire _4845;
    wire _4844;
    wire _4843;
    wire _4842;
    wire _4841;
    wire _4840;
    wire _4839;
    wire _4838;
    wire _4837;
    wire _4836;
    wire _4835;
    wire _4834;
    wire _4833;
    wire _4832;
    wire _4831;
    wire [4:0] _4829;
    wire [3:0] _4830;
    reg _4847;
    wire [15:0] _4825;
    wire [15:0] _4698;
    wire [31:0] _4699;
    wire [23:0] _4694;
    wire [31:0] _4695;
    wire [27:0] _4690;
    wire [31:0] _4691;
    wire [29:0] _4686;
    wire [31:0] _4687;
    wire [30:0] _4682;
    wire [31:0] _4683;
    wire [31:0] _4680;
    wire _4678;
    wire [31:0] _4684;
    wire _4677;
    wire [31:0] _4688;
    wire _4676;
    wire [31:0] _4692;
    wire _4675;
    wire [31:0] _4696;
    wire [4:0] _4673;
    wire _4674;
    wire [31:0] _4700;
    wire [15:0] _4701;
    wire [15:0] _4671;
    wire [15:0] _4702;
    wire [15:0] _4826;
    wire _4827;
    wire _4641;
    wire _4848;
    wire _4638;
    wire _4849;
    wire [1:0] _4850;
    wire [3:0] _4851;
    wire [7:0] _4852;
    wire [15:0] _4853;
    wire [31:0] _4854;
    wire [6:0] _4586;
    wire _4587;
    wire _4585;
    wire _4588;
    wire _4589;
    wire [15:0] _4590;
    wire [15:0] _76;
    reg [15:0] cfg_t3_crc_poly_lo;
    wire [6:0] _4592;
    wire _4593;
    wire _4591;
    wire _4594;
    wire _4595;
    wire [15:0] _4596;
    wire [15:0] _77;
    reg [15:0] cfg_t3_crc_poly_hi;
    wire [31:0] _4637;
    wire [31:0] _4855;
    wire [30:0] _4635;
    wire [31:0] _4636;
    wire [31:0] _4856;
    wire _4628;
    wire _4626;
    wire _4624;
    wire _4629;
    wire _4612;
    wire _4613;
    wire _4610;
    wire _4615;
    wire _4616;
    wire _4601;
    wire _4617;
    wire _4618;
    wire _4619;
    wire _4620;
    wire _4622;
    wire _78;
    wire _79;
    reg t3_crc_run;
    wire _4623;
    wire _4630;
    wire [31:0] _4857;
    wire [31:0] _4867;
    wire [31:0] _4868;
    wire [31:0] _4869;
    wire [31:0] _4870;
    wire [31:0] _80;
    wire [31:0] _81;
    reg [31:0] t3_crc;
    wire [31:0] _7464;
    wire [15:0] _7465;
    wire [15:0] _7523;
    wire [31:0] _7525;
    wire [23:0] _7519;
    wire [31:0] _7521;
    wire [27:0] _7515;
    wire [31:0] _7517;
    wire [29:0] _7511;
    wire [31:0] _7513;
    wire [30:0] _7507;
    wire [31:0] _7509;
    wire [31:0] _7506;
    wire _7504;
    wire [31:0] _7510;
    wire _7503;
    wire [31:0] _7514;
    wire _7502;
    wire [31:0] _7518;
    wire _7501;
    wire [31:0] _7522;
    wire _7500;
    wire [31:0] _7526;
    wire [15:0] _7527;
    wire [15:0] _7496;
    wire [31:0] _7497;
    wire [23:0] _7492;
    wire [31:0] _7493;
    wire [27:0] _7488;
    wire [31:0] _7489;
    wire [29:0] _7484;
    wire [31:0] _7485;
    wire [30:0] _7480;
    wire [31:0] _7481;
    wire [31:0] _7478;
    wire _7476;
    wire [31:0] _7482;
    wire _7475;
    wire [31:0] _7486;
    wire _7474;
    wire [31:0] _7490;
    wire _7473;
    wire [31:0] _7494;
    wire _7472;
    wire [31:0] _7498;
    wire [15:0] _7499;
    wire _4639;
    wire [15:0] _7528;
    wire [15:0] _7529;
    wire [15:0] _7470;
    wire _7454;
    wire [15:0] _7467;
    wire [15:0] _7468;
    wire _7453;
    wire [15:0] _7469;
    wire _7452;
    wire [15:0] _7471;
    wire _7451;
    wire [15:0] _7530;
    wire _7446;
    wire _7447;
    reg [15:0] t3_tx_mem_3;
    wire _7440;
    wire _7441;
    reg [15:0] t3_tx_mem_2;
    wire _7434;
    wire _7435;
    reg [15:0] t3_tx_mem_1;
    wire [1:0] _4895;
    wire [1:0] _4896;
    wire [1:0] _82;
    reg [1:0] t3_tx_wr;
    wire _7428;
    wire _7429;
    wire _983;
    wire _984;
    reg [15:0] t3_rx_mem_3;
    wire _977;
    wire _978;
    reg [15:0] t3_rx_mem_2;
    wire _971;
    wire _972;
    reg [15:0] t3_rx_mem_1;
    wire [1:0] _4898;
    wire [1:0] _4899;
    wire [1:0] _83;
    reg [1:0] t3_rx_wr;
    wire _965;
    wire _966;
    wire [15:0] _5079;
    wire [31:0] _5081;
    wire [23:0] _5075;
    wire [31:0] _5077;
    wire [27:0] _5071;
    wire [31:0] _5073;
    wire [29:0] _5067;
    wire [31:0] _5069;
    wire [31:0] _5065;
    wire [31:0] _5064;
    wire _5063;
    wire [31:0] _5066;
    wire _5062;
    wire [31:0] _5070;
    wire _5061;
    wire [31:0] _5074;
    wire _5060;
    wire [31:0] _5078;
    wire _5059;
    wire [31:0] _5082;
    wire [15:0] _5083;
    wire [15:0] _5084;
    wire [15:0] _5085;
    wire [15:0] _5055;
    wire [31:0] _5056;
    wire [23:0] _5051;
    wire [31:0] _5052;
    wire [27:0] _5047;
    wire [31:0] _5048;
    wire [29:0] _5043;
    wire [31:0] _5044;
    wire [30:0] _5039;
    wire [31:0] _5040;
    wire [31:0] _5037;
    wire _4977;
    wire [31:0] _5041;
    wire _4976;
    wire [31:0] _5045;
    wire _4975;
    wire [31:0] _5049;
    wire _4974;
    wire [31:0] _5053;
    wire [4:0] _4972;
    wire _4973;
    wire [31:0] _5057;
    wire [15:0] _5058;
    wire [15:0] _5086;
    wire [15:0] _4955;
    wire [31:0] _4957;
    wire [23:0] _4951;
    wire [31:0] _4953;
    wire [27:0] _4947;
    wire [31:0] _4949;
    wire [29:0] _4943;
    wire [31:0] _4945;
    wire _4939;
    wire [31:0] _4942;
    wire _4938;
    wire [31:0] _4946;
    wire _4937;
    wire [31:0] _4950;
    wire _4936;
    wire [31:0] _4954;
    wire _4935;
    wire [31:0] _4958;
    wire [15:0] _4959;
    wire [15:0] _4960;
    wire [15:0] _4961;
    wire [15:0] _4931;
    wire [31:0] _4932;
    wire [23:0] _4927;
    wire [31:0] _4928;
    wire [27:0] _4923;
    wire [31:0] _4924;
    wire [29:0] _4919;
    wire [31:0] _4920;
    wire [30:0] _4915;
    wire [31:0] _4916;
    wire [31:0] _4913;
    wire _4908;
    wire [31:0] _4917;
    wire _4907;
    wire [31:0] _4921;
    wire _4906;
    wire [31:0] _4925;
    wire _4905;
    wire [31:0] _4929;
    wire [4:0] _4903;
    wire _4904;
    wire [31:0] _4933;
    wire [15:0] _4934;
    wire [15:0] _4962;
    wire _4901;
    wire [15:0] _5087;
    wire [15:0] _84;
    reg [15:0] t3_rx_mem_0;
    wire [1:0] _5132;
    wire _5113;
    wire _5114;
    wire _5109;
    wire _5110;
    wire _5104;
    wire _5102;
    wire _5105;
    wire _5106;
    wire [2:0] _5116;
    wire _959;
    wire _5095;
    wire _958;
    wire _5093;
    wire _5091;
    wire _5089;
    wire _5090;
    wire _5092;
    wire _5094;
    wire _5096;
    wire _85;
    wire _960;
    wire [2:0] _5098;
    wire [2:0] _5099;
    wire [2:0] _5117;
    wire [2:0] _86;
    reg [2:0] t3_rx_level;
    wire _5128;
    wire _5129;
    wire _5125;
    wire [6:0] _5121;
    wire _5122;
    wire _5118;
    wire _5119;
    wire _5120;
    wire _5123;
    wire _5126;
    wire _5130;
    wire _87;
    wire _5107;
    wire _5111;
    wire _5115;
    wire [1:0] _5133;
    wire [1:0] _88;
    reg [1:0] t3_rx_rd;
    reg [15:0] _986;
    wire _762;
    wire _763;
    reg [15:0] t2_rx_mem_3;
    wire _756;
    wire _757;
    reg [15:0] t2_rx_mem_2;
    wire _750;
    wire _751;
    reg [15:0] t2_rx_mem_1;
    wire [1:0] _5135;
    wire [1:0] _5136;
    wire [1:0] _89;
    reg [1:0] t2_rx_wr;
    wire _744;
    wire _745;
    wire [15:0] _5430;
    wire [31:0] _5432;
    wire [23:0] _5426;
    wire [31:0] _5428;
    wire [27:0] _5422;
    wire [31:0] _5424;
    wire [29:0] _5418;
    wire [31:0] _5420;
    wire _5414;
    wire [31:0] _5417;
    wire _5413;
    wire [31:0] _5421;
    wire _5412;
    wire [31:0] _5425;
    wire _5411;
    wire [31:0] _5429;
    wire _5410;
    wire [31:0] _5433;
    wire [15:0] _5434;
    wire [15:0] _5435;
    wire [15:0] _5436;
    wire [15:0] _5406;
    wire [31:0] _5407;
    wire [23:0] _5402;
    wire [31:0] _5403;
    wire [27:0] _5398;
    wire [31:0] _5399;
    wire [29:0] _5394;
    wire [31:0] _5395;
    wire [30:0] _5390;
    wire [31:0] _5391;
    wire [31:0] _5388;
    wire _5212;
    wire [31:0] _5392;
    wire _5211;
    wire [31:0] _5396;
    wire _5210;
    wire [31:0] _5400;
    wire _5209;
    wire [31:0] _5404;
    wire [4:0] _5207;
    wire _5208;
    wire [31:0] _5408;
    wire [15:0] _5409;
    wire [15:0] _5437;
    wire [15:0] _5190;
    wire [31:0] _5192;
    wire [23:0] _5186;
    wire [31:0] _5188;
    wire [27:0] _5182;
    wire [31:0] _5184;
    wire [29:0] _5178;
    wire [31:0] _5180;
    wire _5174;
    wire [31:0] _5177;
    wire _5173;
    wire [31:0] _5181;
    wire _5172;
    wire [31:0] _5185;
    wire _5171;
    wire [31:0] _5189;
    wire _5170;
    wire [31:0] _5193;
    wire [15:0] _5194;
    wire [15:0] _5195;
    wire [15:0] _5196;
    wire [15:0] _5166;
    wire [31:0] _5167;
    wire [23:0] _5162;
    wire [31:0] _5163;
    wire [27:0] _5158;
    wire [31:0] _5159;
    wire [29:0] _5154;
    wire [31:0] _5155;
    wire [30:0] _5150;
    wire [31:0] _5151;
    wire [31:0] _5148;
    wire _5146;
    wire [31:0] _5152;
    wire _5145;
    wire [31:0] _5156;
    wire _5144;
    wire [31:0] _5160;
    wire _5143;
    wire [31:0] _5164;
    wire [4:0] _5141;
    wire _5142;
    wire [31:0] _5168;
    wire [15:0] _5169;
    wire [15:0] _5197;
    wire _5138;
    wire [15:0] _5438;
    wire [15:0] _90;
    reg [15:0] t2_rx_mem_0;
    wire [1:0] _6068;
    wire _6049;
    wire _6050;
    wire _6045;
    wire _6046;
    wire _6040;
    wire _6038;
    wire _6041;
    wire _6042;
    wire [2:0] _6052;
    wire _738;
    wire _6031;
    wire _6029;
    wire _6027;
    wire _6025;
    wire [3:0] _6001;
    wire [1:0] _5995;
    wire [3:0] _5996;
    wire _5990;
    wire [3:0] _5993;
    wire [5:0] _5444;
    wire _5441;
    wire _5439;
    wire _5442;
    wire _5443;
    wire [5:0] _5445;
    wire [5:0] _91;
    reg [5:0] cfg_t2_sideset;
    wire [1:0] _3669;
    wire _5989;
    wire [3:0] _5997;
    wire [3:0] _4258;
    wire [3:0] _5998;
    wire _3751;
    wire _737;
    wire _3716;
    wire _3715;
    wire _3717;
    wire _3718;
    wire _3707;
    wire _3709;
    wire _3712;
    wire _3704;
    wire _3691;
    wire [5:0] _5970;
    wire [7:0] _5451;
    wire _5448;
    wire _5446;
    wire _5449;
    wire _5450;
    wire [7:0] _5452;
    wire [7:0] _92;
    reg [7:0] cfg_t2_start;
    wire [1:0] _5466;
    wire [1:0] _5460;
    wire _5459;
    wire [1:0] _5461;
    wire _5457;
    wire [1:0] _5462;
    wire [1:0] _5463;
    wire [1:0] _5464;
    wire [1:0] _5465;
    wire [1:0] _5467;
    wire [1:0] _93;
    wire [1:0] _94;
    reg [1:0] t2_page;
    wire [7:0] _5971;
    wire [7:0] _5473;
    wire _5470;
    wire _5468;
    wire _5471;
    wire _5472;
    wire [7:0] _5474;
    wire [7:0] _95;
    reg [7:0] cfg_t2_timeout_vector;
    wire _5969;
    wire [7:0] _5972;
    wire [7:0] _5967;
    wire [15:0] _5483;
    wire [15:0] _5484;
    wire [15:0] _5485;
    wire [15:0] _5486;
    wire [15:0] _5488;
    wire [15:0] _96;
    wire [15:0] _97;
    reg [15:0] t2_wait_count;
    wire _5491;
    wire _5489;
    wire _5492;
    wire _5493;
    wire [15:0] _5494;
    wire [15:0] _98;
    reg [15:0] cfg_t2_timeout;
    wire _5480;
    wire _5477;
    wire _5476;
    wire _5478;
    wire _5479;
    wire _5481;
    wire _5496;
    wire _5498;
    wire _5499;
    wire _5500;
    wire _5502;
    wire _99;
    wire _100;
    reg t2_waiting;
    wire [15:0] _3700;
    wire _3702;
    wire _3693;
    wire _3703;
    wire _3689;
    wire _3687;
    wire _3686;
    wire _3685;
    wire _3684;
    wire _3683;
    wire _3682;
    wire _3681;
    wire _3680;
    wire [2:0] _3679;
    reg _3688;
    wire _3690;
    wire _5962;
    wire _5961;
    wire _5963;
    wire _5964;
    wire _5957;
    wire _5956;
    wire _5954;
    wire _5955;
    wire _5951;
    wire _5952;
    wire _5953;
    wire [15:0] _5936;
    wire _5934;
    wire [15:0] _5937;
    wire _5930;
    wire [15:0] _5931;
    wire _5925;
    wire [15:0] _5926;
    wire [15:0] _5927;
    wire _5921;
    wire [15:0] _5922;
    wire [15:0] _5881;
    wire [15:0] _5880;
    wire [15:0] _5879;
    wire _5876;
    wire [15:0] _5877;
    wire [15:0] _5904;
    wire _5902;
    wire [15:0] _5905;
    wire [1:0] _5895;
    wire _5897;
    wire [15:0] _5898;
    wire _3935;
    wire [1:0] _3936;
    wire [3:0] _3937;
    wire [7:0] _3938;
    wire [15:0] _3939;
    wire [31:0] _3940;
    wire _5505;
    wire _5503;
    wire _5506;
    wire _5507;
    wire [15:0] _5508;
    wire [15:0] _101;
    reg [15:0] cfg_t2_crc_init_lo;
    wire _5511;
    wire _5509;
    wire _5512;
    wire _5513;
    wire [15:0] _5514;
    wire [15:0] _102;
    reg [15:0] cfg_t2_crc_init_hi;
    wire [31:0] _5598;
    wire [15:0] _5595;
    wire [31:0] _5596;
    wire [31:0] _5597;
    wire [31:0] _5599;
    wire [31:0] _5600;
    wire _5593;
    wire [31:0] _5601;
    wire _5581;
    wire _5580;
    wire _5579;
    wire _5578;
    wire _5577;
    wire _5576;
    wire _5575;
    wire _5574;
    wire _5573;
    wire _5572;
    wire _5571;
    wire _5570;
    wire _5569;
    wire _5568;
    wire _5567;
    wire _5566;
    wire [4:0] _5564;
    wire [3:0] _5565;
    reg _5582;
    wire [15:0] _5560;
    wire [15:0] _4121;
    wire [31:0] _4122;
    wire [23:0] _4117;
    wire [31:0] _4118;
    wire [27:0] _4113;
    wire [31:0] _4114;
    wire [29:0] _4109;
    wire [31:0] _4110;
    wire [30:0] _4105;
    wire [31:0] _4106;
    wire [31:0] _4103;
    wire _4101;
    wire [31:0] _4107;
    wire _4100;
    wire [31:0] _4111;
    wire _4099;
    wire [31:0] _4115;
    wire _4098;
    wire [31:0] _4119;
    wire [4:0] _4096;
    wire _4097;
    wire [31:0] _4123;
    wire [15:0] _4124;
    wire [15:0] _4094;
    wire [15:0] _4125;
    wire [15:0] _5561;
    wire _5562;
    wire _5559;
    wire _5583;
    wire _5558;
    wire _5584;
    wire [1:0] _5585;
    wire [3:0] _5586;
    wire [7:0] _5587;
    wire [15:0] _5588;
    wire [31:0] _5589;
    wire _5517;
    wire _5515;
    wire _5518;
    wire _5519;
    wire [15:0] _5520;
    wire [15:0] _103;
    reg [15:0] cfg_t2_crc_poly_lo;
    wire _5523;
    wire _5521;
    wire _5524;
    wire _5525;
    wire [15:0] _5526;
    wire [15:0] _104;
    reg [15:0] cfg_t2_crc_poly_hi;
    wire [31:0] _5557;
    wire [31:0] _5590;
    wire [30:0] _5555;
    wire [31:0] _5556;
    wire [31:0] _5591;
    wire _5551;
    wire _5549;
    wire _5547;
    wire _5552;
    wire _5535;
    wire _5536;
    wire _5533;
    wire _5538;
    wire _5539;
    wire _5531;
    wire _5540;
    wire _5541;
    wire _5542;
    wire _5543;
    wire _5545;
    wire _105;
    wire _106;
    reg t2_crc_run;
    wire _5546;
    wire _5553;
    wire [31:0] _5592;
    wire [31:0] _5602;
    wire [31:0] _5603;
    wire [31:0] _5604;
    wire [31:0] _5605;
    wire [31:0] _107;
    wire [31:0] _108;
    reg [31:0] t2_crc;
    wire [31:0] _3941;
    wire [15:0] _3942;
    wire [15:0] _5783;
    wire [31:0] _5785;
    wire [23:0] _5779;
    wire [31:0] _5781;
    wire [27:0] _5775;
    wire [31:0] _5777;
    wire [29:0] _5771;
    wire [31:0] _5773;
    wire [30:0] _5767;
    wire [31:0] _5769;
    wire [31:0] _5766;
    wire _5764;
    wire [31:0] _5770;
    wire _5763;
    wire [31:0] _5774;
    wire _5762;
    wire [31:0] _5778;
    wire _5761;
    wire [31:0] _5782;
    wire _5760;
    wire [31:0] _5786;
    wire [15:0] _5787;
    wire [15:0] _5756;
    wire [31:0] _5757;
    wire [23:0] _5752;
    wire [31:0] _5753;
    wire [27:0] _5748;
    wire [31:0] _5749;
    wire [29:0] _5744;
    wire [31:0] _5745;
    wire [30:0] _5740;
    wire [31:0] _5741;
    wire [31:0] _5738;
    wire _5736;
    wire [31:0] _5742;
    wire _5735;
    wire [31:0] _5746;
    wire _5734;
    wire [31:0] _5750;
    wire _5733;
    wire [31:0] _5754;
    wire _5732;
    wire [31:0] _5758;
    wire [15:0] _5759;
    wire _4067;
    wire [15:0] _5788;
    wire [15:0] _5789;
    wire [15:0] _5730;
    wire _5726;
    wire [15:0] _5727;
    wire [15:0] _5728;
    wire _5725;
    wire [15:0] _5729;
    wire _5724;
    wire [15:0] _5731;
    wire _5723;
    wire [15:0] _5790;
    wire _5718;
    wire _5719;
    reg [15:0] t2_tx_mem_3;
    wire _5712;
    wire _5713;
    reg [15:0] t2_tx_mem_2;
    wire _5706;
    wire _5707;
    reg [15:0] t2_tx_mem_1;
    wire [1:0] _5630;
    wire [1:0] _5631;
    wire [1:0] _109;
    reg [1:0] t2_tx_wr;
    wire _5700;
    wire _5701;
    wire [15:0] _5696;
    reg [15:0] t2_tx_mem_0;
    wire [1:0] _5638;
    wire [1:0] _5639;
    wire [1:0] _110;
    reg [1:0] t2_tx_rd;
    reg [15:0] _5721;
    wire _5632;
    wire _5644;
    wire _5641;
    wire _5642;
    wire _5643;
    wire _5645;
    wire _5663;
    wire _5666;
    wire _111;
    wire _5633;
    wire [2:0] _5671;
    wire _5623;
    wire _5624;
    wire _5617;
    wire _5615;
    wire _5618;
    wire _5619;
    wire _5611;
    wire _5609;
    wire _5612;
    wire _5613;
    wire _5620;
    wire _5607;
    wire _5608;
    wire _5621;
    wire _5625;
    wire [2:0] _5668;
    wire [2:0] _5669;
    wire [2:0] _5672;
    wire [2:0] _112;
    reg [2:0] t2_tx_level;
    wire _3711;
    wire _5661;
    wire [4:0] _5655;
    wire [5:0] _5652;
    wire [5:0] _5651;
    wire [5:0] _5653;
    wire _5654;
    wire [4:0] _5657;
    wire _5658;
    wire _5659;
    wire _5647;
    wire _5648;
    wire _5649;
    wire _5660;
    wire _5662;
    wire [4:0] _5690;
    wire [4:0] _5687;
    wire _5681;
    wire [4:0] _5683;
    wire [4:0] _5684;
    wire _5679;
    wire [4:0] _5685;
    wire _5678;
    wire [4:0] _5688;
    wire _5676;
    wire [4:0] _5691;
    wire [4:0] _5674;
    wire [4:0] _5692;
    wire [4:0] _5693;
    wire [4:0] _5694;
    wire [4:0] _5695;
    wire [4:0] _113;
    wire [4:0] _114;
    reg [4:0] t2_osr_count;
    wire _3727;
    wire _3728;
    wire _3722;
    wire _3721;
    wire _3723;
    wire _3729;
    wire _5664;
    wire _5665;
    wire [15:0] _5722;
    wire [15:0] _5791;
    wire [15:0] _5792;
    wire [15:0] _5793;
    wire [15:0] _5795;
    wire [15:0] _115;
    wire [15:0] _116;
    reg [15:0] t2_osr;
    wire [15:0] _4088;
    wire [31:0] _4090;
    wire [23:0] _4084;
    wire [31:0] _4086;
    wire [27:0] _4080;
    wire [31:0] _4082;
    wire [29:0] _4076;
    wire [31:0] _4078;
    wire _4072;
    wire [31:0] _4075;
    wire _4071;
    wire [31:0] _4079;
    wire _4070;
    wire [31:0] _4083;
    wire _4069;
    wire [31:0] _4087;
    wire _4068;
    wire [31:0] _4091;
    wire [15:0] _4092;
    wire [15:0] _4093;
    wire [15:0] _5385;
    wire [15:0] _5380;
    wire [31:0] _5382;
    wire [23:0] _5376;
    wire [31:0] _5378;
    wire [27:0] _5372;
    wire [31:0] _5374;
    wire [29:0] _5368;
    wire [31:0] _5370;
    wire [30:0] _5364;
    wire [31:0] _5366;
    wire [31:0] _5363;
    wire _5361;
    wire [31:0] _5367;
    wire _5360;
    wire [31:0] _5371;
    wire _5359;
    wire [31:0] _5375;
    wire _5358;
    wire [31:0] _5379;
    wire _5357;
    wire [31:0] _5383;
    wire [15:0] _5384;
    wire [15:0] _5386;
    wire [15:0] _5353;
    wire [31:0] _5354;
    wire [23:0] _5349;
    wire [31:0] _5350;
    wire [27:0] _5345;
    wire [31:0] _5346;
    wire [29:0] _5341;
    wire [31:0] _5342;
    wire [30:0] _5337;
    wire [31:0] _5338;
    wire _5329;
    wire _5326;
    wire _5325;
    wire _5324;
    wire _5323;
    wire _5322;
    wire _5321;
    wire _5320;
    wire _5319;
    reg _5327;
    wire _5330;
    wire _5317;
    wire _5314;
    wire _5313;
    wire _5312;
    wire _5311;
    wire _5310;
    wire _5309;
    wire _5308;
    wire _5307;
    wire [2:0] _5306;
    reg _5315;
    wire _5318;
    wire [4:0] _5302;
    wire _5303;
    wire _5300;
    wire _5299;
    wire _5298;
    wire _5297;
    wire _5296;
    wire _5295;
    wire _5294;
    wire _5293;
    wire [2:0] _5292;
    reg _5301;
    wire _5304;
    wire [4:0] _5288;
    wire _5289;
    wire _5286;
    wire _5285;
    wire _5284;
    wire _5283;
    wire _5282;
    wire _5281;
    wire _5280;
    wire _5279;
    wire [2:0] _5278;
    reg _5287;
    wire _5290;
    wire [4:0] _5274;
    wire _5275;
    wire _5272;
    wire _5271;
    wire _5270;
    wire _5269;
    wire _5268;
    wire _5267;
    wire _5266;
    wire _5265;
    wire [2:0] _5264;
    reg _5273;
    wire _5276;
    wire [4:0] _5260;
    wire _5261;
    wire _5258;
    wire _5257;
    wire _5256;
    wire _5255;
    wire _5254;
    wire _5253;
    wire _5252;
    wire _5251;
    wire [2:0] _5250;
    reg _5259;
    wire _5262;
    wire [4:0] _5246;
    wire _5247;
    wire _5244;
    wire _5243;
    wire _5242;
    wire _5241;
    wire _5240;
    wire _5239;
    wire _5238;
    wire _5237;
    wire [2:0] _5236;
    reg _5245;
    wire _5248;
    wire [4:0] _5232;
    wire _5233;
    wire _5230;
    wire _5229;
    wire _5228;
    wire _5227;
    wire _5226;
    wire _5225;
    wire _5224;
    wire _5223;
    wire [2:0] _5801;
    wire [6:0] _5797;
    wire _5798;
    wire _5796;
    wire _5799;
    wire _5800;
    wire [2:0] _5802;
    wire [2:0] _117;
    reg [2:0] cfg_t2_in_base;
    wire [2:0] _5222;
    reg _5231;
    wire _5234;
    wire [7:0] _5331;
    wire [15:0] _5332;
    wire [1:0] _5219;
    reg [15:0] _5334;
    wire [31:0] _5335;
    wire _5218;
    wire [31:0] _5339;
    wire _5217;
    wire [31:0] _5343;
    wire _5216;
    wire [31:0] _5347;
    wire _5215;
    wire [31:0] _5351;
    wire _5214;
    wire [31:0] _5355;
    wire [15:0] _5356;
    wire _5139;
    wire [15:0] _5387;
    wire [4:0] _666;
    wire [4:0] _5808;
    wire [6:0] _5804;
    wire _5805;
    wire _5803;
    wire _5806;
    wire _5807;
    wire [4:0] _5809;
    wire [4:0] _118;
    reg [4:0] cfg_t2_threshold;
    wire [5:0] _3747;
    wire [5:0] _3745;
    wire [4:0] _5204;
    wire [4:0] _3742;
    wire [3:0] _3739;
    wire _3741;
    wire [4:0] _3744;
    wire [5:0] _5201;
    wire [5:0] _5200;
    wire [5:0] _5202;
    wire _5203;
    wire [4:0] _5206;
    wire [4:0] _5824;
    wire [4:0] _5821;
    wire _5815;
    wire [4:0] _5817;
    wire [4:0] _5818;
    wire _5813;
    wire [4:0] _5819;
    wire _5812;
    wire [4:0] _5822;
    wire _5811;
    wire [4:0] _5825;
    wire [4:0] _5826;
    wire [4:0] _5827;
    wire [4:0] _5828;
    wire [4:0] _5830;
    wire [4:0] _119;
    wire [4:0] _120;
    reg [4:0] t2_isr_count;
    wire [5:0] _3738;
    wire [5:0] _3746;
    wire _3748;
    wire _3749;
    wire [5:0] _5836;
    wire [6:0] _5832;
    wire _5833;
    wire _5831;
    wire _5834;
    wire _5835;
    wire [5:0] _5837;
    wire [5:0] _121;
    reg [5:0] cfg_t2_shift;
    wire _3733;
    wire _3732;
    wire _3734;
    wire _3750;
    wire [15:0] _5849;
    wire _3708;
    wire [15:0] _5846;
    wire _5841;
    wire [15:0] _5842;
    wire [15:0] _5843;
    wire _5840;
    wire [15:0] _5844;
    wire _5839;
    wire [15:0] _5847;
    wire _5838;
    wire [15:0] _5850;
    wire [15:0] _5851;
    wire [15:0] _5852;
    wire [15:0] _5853;
    wire [15:0] _5855;
    wire [15:0] _122;
    wire [15:0] _123;
    reg [15:0] t2_isr;
    wire [15:0] _3924;
    reg [15:0] _3943;
    wire _5891;
    wire [15:0] _5892;
    wire [2:0] _3768;
    wire _3770;
    wire [2:0] _3765;
    wire _3767;
    wire _3771;
    wire [15:0] _5893;
    wire [4:0] _3791;
    wire [15:0] _3792;
    wire [1:0] _3779;
    wire _5887;
    wire [15:0] _5888;
    wire [15:0] _5883;
    wire [15:0] _5884;
    wire _5862;
    wire [15:0] _5885;
    wire _5860;
    wire [15:0] _5889;
    wire _5859;
    wire [15:0] _5894;
    wire _5858;
    wire [15:0] _5899;
    wire _5857;
    wire [15:0] _5906;
    wire [15:0] _5907;
    wire [15:0] _5908;
    wire [15:0] _5909;
    wire [15:0] _5911;
    wire [15:0] _124;
    wire [15:0] _125;
    reg [15:0] t2_y;
    wire [15:0] _5875;
    wire [15:0] _5878;
    wire [2:0] _5873;
    wire [1:0] _5874;
    reg [15:0] _5882;
    wire _5871;
    wire [15:0] _5917;
    wire _5868;
    wire _5869;
    wire [2:0] _5863;
    wire _5865;
    wire _5866;
    wire _5870;
    wire [15:0] _5918;
    wire _5916;
    wire [15:0] _5919;
    wire _5915;
    wire [15:0] _5923;
    wire _5914;
    wire [15:0] _5928;
    wire _5913;
    wire [15:0] _5932;
    wire _5912;
    wire [15:0] _5938;
    wire [15:0] _5939;
    wire [15:0] _5940;
    wire [15:0] _5941;
    wire [15:0] _5943;
    wire [15:0] _126;
    wire [15:0] _127;
    reg [15:0] t2_x;
    wire _5947;
    wire _5948;
    wire _5949;
    wire [2:0] _5900;
    reg _5958;
    wire _5945;
    wire _5959;
    wire _5965;
    wire [7:0] _5973;
    reg [7:0] t2_pc;
    wire [7:0] _5974;
    wire [7:0] _5975;
    wire [7:0] _5976;
    wire [7:0] _5977;
    wire [7:0] _128;
    wire [7:0] _129;
    wire [7:0] _5982;
    wire _5978;
    wire [15:0] _5988;
    wire [15:0] _130;
    wire [2:0] _3676;
    wire _3678;
    wire _3692;
    wire _3705;
    wire _3713;
    wire _3719;
    wire _3730;
    wire _3752;
    wire _3753;
    wire _3754;
    wire [3:0] _5999;
    wire _3662;
    wire _3663;
    wire [3:0] _6002;
    wire _3657;
    wire [3:0] _6003;
    wire _3651;
    wire [3:0] _6005;
    wire [3:0] _131;
    wire [3:0] _132;
    reg [3:0] t2_delay_left;
    wire _3674;
    wire [15:0] _6018;
    wire _2065;
    wire [6:0] _6007;
    wire _6008;
    wire _6006;
    wire _6009;
    wire _6010;
    wire [15:0] _6011;
    wire [15:0] _133;
    reg [15:0] cfg_t2_clkdiv;
    wire _6016;
    wire [15:0] _6020;
    wire [15:0] _6014;
    wire [15:0] _6021;
    wire _6012;
    wire [15:0] _6023;
    wire [15:0] _134;
    reg [15:0] t2_div_count;
    wire _3656;
    wire _3644;
    wire _3643;
    wire _3645;
    reg t2_loaded;
    wire _3649;
    wire _3642;
    wire _3650;
    wire _3672;
    wire _3675;
    wire _6026;
    wire _6028;
    wire _6030;
    wire _6032;
    wire _135;
    wire _739;
    wire [2:0] _6034;
    wire [2:0] _6035;
    wire [2:0] _6053;
    wire [2:0] _136;
    reg [2:0] t2_rx_level;
    wire _6064;
    wire _6065;
    wire _6061;
    wire [6:0] _6057;
    wire _6058;
    wire _6054;
    wire _6055;
    wire _6056;
    wire _6059;
    wire _6062;
    wire _6066;
    wire _137;
    wire _6043;
    wire _6047;
    wire _6051;
    wire [1:0] _6069;
    wire [1:0] _138;
    reg [1:0] t2_rx_rd;
    reg [15:0] _765;
    wire _940;
    wire _941;
    reg [15:0] t1_rx_mem_3;
    wire _934;
    wire _935;
    reg [15:0] t1_rx_mem_2;
    wire _928;
    wire _929;
    reg [15:0] t1_rx_mem_1;
    wire [1:0] _6071;
    wire [1:0] _6072;
    wire [1:0] _139;
    reg [1:0] t1_rx_wr;
    wire _922;
    wire _923;
    wire [15:0] _6366;
    wire [31:0] _6368;
    wire [23:0] _6362;
    wire [31:0] _6364;
    wire [27:0] _6358;
    wire [31:0] _6360;
    wire [29:0] _6354;
    wire [31:0] _6356;
    wire _6350;
    wire [31:0] _6353;
    wire _6349;
    wire [31:0] _6357;
    wire _6348;
    wire [31:0] _6361;
    wire _6347;
    wire [31:0] _6365;
    wire _6346;
    wire [31:0] _6369;
    wire [15:0] _6370;
    wire [15:0] _6371;
    wire [15:0] _6372;
    wire [15:0] _6342;
    wire [31:0] _6343;
    wire [23:0] _6338;
    wire [31:0] _6339;
    wire [27:0] _6334;
    wire [31:0] _6335;
    wire [29:0] _6330;
    wire [31:0] _6331;
    wire [30:0] _6326;
    wire [31:0] _6327;
    wire [31:0] _6324;
    wire _6148;
    wire [31:0] _6328;
    wire _6147;
    wire [31:0] _6332;
    wire _6146;
    wire [31:0] _6336;
    wire _6145;
    wire [31:0] _6340;
    wire [4:0] _6143;
    wire _6144;
    wire [31:0] _6344;
    wire [15:0] _6345;
    wire [15:0] _6373;
    wire [15:0] _6126;
    wire [31:0] _6128;
    wire [23:0] _6122;
    wire [31:0] _6124;
    wire [27:0] _6118;
    wire [31:0] _6120;
    wire [29:0] _6114;
    wire [31:0] _6116;
    wire _6110;
    wire [31:0] _6113;
    wire _6109;
    wire [31:0] _6117;
    wire _6108;
    wire [31:0] _6121;
    wire _6107;
    wire [31:0] _6125;
    wire _6106;
    wire [31:0] _6129;
    wire [15:0] _6130;
    wire [15:0] _6131;
    wire [15:0] _6132;
    wire [15:0] _6102;
    wire [31:0] _6103;
    wire [23:0] _6098;
    wire [31:0] _6099;
    wire [27:0] _6094;
    wire [31:0] _6095;
    wire [29:0] _6090;
    wire [31:0] _6091;
    wire [30:0] _6086;
    wire [31:0] _6087;
    wire [31:0] _6084;
    wire _6082;
    wire [31:0] _6088;
    wire _6081;
    wire [31:0] _6092;
    wire _6080;
    wire [31:0] _6096;
    wire _6079;
    wire [31:0] _6100;
    wire [4:0] _6077;
    wire _6078;
    wire [31:0] _6104;
    wire [15:0] _6105;
    wire [15:0] _6133;
    wire _6074;
    wire [15:0] _6374;
    wire [15:0] _140;
    reg [15:0] t1_rx_mem_0;
    wire [1:0] _6391;
    wire [1:0] _6392;
    wire [1:0] _141;
    reg [1:0] t1_rx_rd;
    reg [15:0] _943;
    wire _719;
    wire _720;
    reg [15:0] t0_rx_mem_3;
    wire _713;
    wire _714;
    reg [15:0] t0_rx_mem_2;
    wire _707;
    wire _708;
    reg [15:0] t0_rx_mem_1;
    wire [1:0] _6394;
    wire [1:0] _6395;
    wire [1:0] _142;
    reg [1:0] t0_rx_wr;
    wire _701;
    wire _702;
    wire [15:0] _6632;
    wire [31:0] _6634;
    wire [23:0] _6628;
    wire [31:0] _6630;
    wire [27:0] _6624;
    wire [31:0] _6626;
    wire [29:0] _6620;
    wire [31:0] _6622;
    wire _6616;
    wire [31:0] _6619;
    wire _6615;
    wire [31:0] _6623;
    wire _6614;
    wire [31:0] _6627;
    wire _6613;
    wire [31:0] _6631;
    wire _6612;
    wire [31:0] _6635;
    wire [15:0] _6636;
    wire [15:0] _6637;
    wire [15:0] _6638;
    wire [15:0] _6608;
    wire [31:0] _6609;
    wire [23:0] _6604;
    wire [31:0] _6605;
    wire [27:0] _6600;
    wire [31:0] _6601;
    wire [29:0] _6596;
    wire [31:0] _6597;
    wire [30:0] _6592;
    wire [31:0] _6593;
    wire [31:0] _6590;
    wire _6588;
    wire [31:0] _6594;
    wire _6587;
    wire [31:0] _6598;
    wire _6586;
    wire [31:0] _6602;
    wire _6585;
    wire [31:0] _6606;
    wire [4:0] _6583;
    wire _6584;
    wire [31:0] _6610;
    wire [15:0] _6611;
    wire [15:0] _6639;
    wire [15:0] _6574;
    wire [31:0] _6576;
    wire [23:0] _6570;
    wire [31:0] _6572;
    wire [27:0] _6566;
    wire [31:0] _6568;
    wire [29:0] _6562;
    wire [31:0] _6564;
    wire _6558;
    wire [31:0] _6561;
    wire _6557;
    wire [31:0] _6565;
    wire _6556;
    wire [31:0] _6569;
    wire _6555;
    wire [31:0] _6573;
    wire _6554;
    wire [31:0] _6577;
    wire [15:0] _6578;
    wire [15:0] _6579;
    wire [15:0] _6580;
    wire [15:0] _6550;
    wire [31:0] _6551;
    wire [23:0] _6546;
    wire [31:0] _6547;
    wire [27:0] _6542;
    wire [31:0] _6543;
    wire [29:0] _6538;
    wire [31:0] _6539;
    wire [30:0] _6534;
    wire [31:0] _6535;
    wire [15:0] _1582;
    wire [31:0] _1584;
    wire [23:0] _1578;
    wire [31:0] _1580;
    wire [27:0] _1574;
    wire [31:0] _1576;
    wire [29:0] _1570;
    wire [31:0] _1572;
    wire _1566;
    wire [31:0] _1569;
    wire _1565;
    wire [31:0] _1573;
    wire _1564;
    wire [31:0] _1577;
    wire _1563;
    wire [31:0] _1581;
    wire _1562;
    wire [31:0] _1585;
    wire [15:0] _1586;
    wire [15:0] _1587;
    wire [15:0] _6470;
    wire [15:0] _6465;
    wire [31:0] _6467;
    wire [23:0] _6461;
    wire [31:0] _6463;
    wire [27:0] _6457;
    wire [31:0] _6459;
    wire [29:0] _6453;
    wire [31:0] _6455;
    wire [30:0] _6449;
    wire [31:0] _6451;
    wire [31:0] _6448;
    wire _6446;
    wire [31:0] _6452;
    wire _6445;
    wire [31:0] _6456;
    wire _6444;
    wire [31:0] _6460;
    wire _6443;
    wire [31:0] _6464;
    wire _6442;
    wire [31:0] _6468;
    wire [15:0] _6469;
    wire [15:0] _6471;
    wire [15:0] _6438;
    wire [31:0] _6439;
    wire [23:0] _6434;
    wire [31:0] _6435;
    wire [27:0] _6430;
    wire [31:0] _6431;
    wire [29:0] _6426;
    wire [31:0] _6427;
    wire [30:0] _6422;
    wire [31:0] _6423;
    wire _1730;
    wire _1727;
    wire _1726;
    wire _1725;
    wire _1724;
    wire _1723;
    wire _1722;
    wire _1721;
    wire _1720;
    reg _1728;
    wire _1731;
    wire _1718;
    wire _1715;
    wire _1714;
    wire _1713;
    wire _1712;
    wire _1711;
    wire _1710;
    wire _1709;
    wire _1708;
    wire [2:0] _1707;
    reg _1716;
    wire _1719;
    wire _1704;
    wire _1701;
    wire _1700;
    wire _1699;
    wire _1698;
    wire _1697;
    wire _1696;
    wire _1695;
    wire _1694;
    wire [2:0] _1693;
    reg _1702;
    wire _1705;
    wire _1690;
    wire _1687;
    wire _1686;
    wire _1685;
    wire _1684;
    wire _1683;
    wire _1682;
    wire _1681;
    wire _1680;
    wire [2:0] _1679;
    reg _1688;
    wire _1691;
    wire _1676;
    wire _1673;
    wire _1672;
    wire _1671;
    wire _1670;
    wire _1669;
    wire _1668;
    wire _1667;
    wire _1666;
    wire [2:0] _1665;
    reg _1674;
    wire _1677;
    wire _1662;
    wire _1659;
    wire _1658;
    wire _1657;
    wire _1656;
    wire _1655;
    wire _1654;
    wire _1653;
    wire _1652;
    wire [2:0] _1651;
    reg _1660;
    wire _1663;
    wire _1648;
    wire _1645;
    wire _1644;
    wire _1643;
    wire _1642;
    wire _1641;
    wire _1640;
    wire _1639;
    wire _1638;
    wire [2:0] _1637;
    reg _1646;
    wire _1649;
    wire _1634;
    wire _1631;
    wire _1630;
    wire _1629;
    wire _1628;
    wire _1627;
    wire _1626;
    wire _1625;
    wire _1624;
    wire [2:0] _6401;
    wire _6398;
    wire _6396;
    wire _6399;
    wire _6400;
    wire [2:0] _6402;
    wire [2:0] _143;
    reg [2:0] cfg_t0_in_base;
    wire [2:0] _1623;
    reg _1632;
    wire _1635;
    wire [7:0] _1732;
    wire [15:0] _1733;
    wire [1:0] _1620;
    reg [15:0] _1741;
    wire [31:0] _6420;
    wire _6419;
    wire [31:0] _6424;
    wire _6418;
    wire [31:0] _6428;
    wire _6417;
    wire [31:0] _6432;
    wire _6416;
    wire [31:0] _6436;
    wire _6415;
    wire [31:0] _6440;
    wire [15:0] _6441;
    wire [15:0] _6472;
    wire [15:0] _6474;
    wire [15:0] _6413;
    wire _6408;
    wire [15:0] _6409;
    wire [15:0] _6410;
    wire _6406;
    wire [15:0] _6411;
    wire _6405;
    wire [15:0] _6414;
    wire _6404;
    wire [15:0] _6475;
    wire [15:0] _6476;
    wire [15:0] _6477;
    wire [15:0] _6478;
    wire [15:0] _6480;
    wire [15:0] _144;
    wire [15:0] _145;
    reg [15:0] t0_isr;
    wire [31:0] _6532;
    wire _6530;
    wire [31:0] _6536;
    wire _6529;
    wire [31:0] _6540;
    wire _6528;
    wire [31:0] _6544;
    wire _6527;
    wire [31:0] _6548;
    wire [4:0] _6504;
    wire [5:0] _6501;
    wire [5:0] _6500;
    wire [5:0] _6502;
    wire _6503;
    wire [4:0] _6506;
    wire [4:0] _6486;
    wire _6483;
    wire _6481;
    wire _6484;
    wire _6485;
    wire [4:0] _6487;
    wire [4:0] _146;
    reg [4:0] cfg_t0_threshold;
    wire [5:0] _1431;
    wire [4:0] _1426;
    wire [3:0] _1423;
    wire _1425;
    wire [4:0] _1428;
    wire [5:0] _1429;
    wire [5:0] _1422;
    wire [5:0] _1430;
    wire _1432;
    wire _1433;
    wire _1417;
    wire _1416;
    wire _1418;
    wire _1434;
    wire [4:0] _6508;
    wire _1392;
    wire [4:0] _6497;
    wire _6491;
    wire [4:0] _6493;
    wire [4:0] _6494;
    wire _6490;
    wire [4:0] _6495;
    wire _6489;
    wire [4:0] _6498;
    wire _6488;
    wire [4:0] _6509;
    wire [4:0] _6510;
    wire [4:0] _6511;
    wire [4:0] _6512;
    wire [4:0] _6514;
    wire [4:0] _147;
    wire [4:0] _148;
    reg [4:0] t0_isr_count;
    wire [4:0] _6525;
    wire _6526;
    wire [31:0] _6552;
    wire [15:0] _6553;
    wire [5:0] _6520;
    wire _6517;
    wire _6515;
    wire _6518;
    wire _6519;
    wire [5:0] _6521;
    wire [5:0] _149;
    reg [5:0] cfg_t0_shift;
    wire _1557;
    wire [15:0] _6581;
    wire _6523;
    wire [15:0] _6640;
    wire [15:0] _150;
    reg [15:0] t0_rx_mem_0;
    wire [1:0] _7292;
    wire _7289;
    wire _7286;
    wire _7287;
    wire _7282;
    wire _7278;
    wire _7276;
    wire _7279;
    wire _7280;
    wire _6651;
    wire _6652;
    wire _6648;
    wire _6645;
    wire _6641;
    wire _6642;
    wire _6643;
    wire _6646;
    wire _6649;
    wire _6653;
    wire _151;
    wire _7281;
    wire _7283;
    wire _6879;
    wire _7259;
    wire _7256;
    wire [3:0] _7232;
    wire [1:0] _7226;
    wire [3:0] _7227;
    wire _7221;
    wire [3:0] _7224;
    wire [5:0] _6659;
    wire _6656;
    wire _6654;
    wire _6657;
    wire _6658;
    wire [5:0] _6660;
    wire [5:0] _152;
    reg [5:0] cfg_t1_sideset;
    wire [1:0] _2908;
    wire _7220;
    wire [3:0] _7228;
    wire [3:0] _3497;
    wire [3:0] _7229;
    wire _2990;
    wire _6387;
    wire _6388;
    wire _6383;
    wire _6384;
    wire _6378;
    wire _6376;
    wire _6379;
    wire _6380;
    wire _6671;
    wire _6672;
    wire _6668;
    wire [6:0] _605;
    wire _6665;
    wire _6661;
    wire _6662;
    wire _1169;
    wire _1170;
    wire _6663;
    wire _6666;
    wire _6669;
    wire _6673;
    wire _153;
    wire _6381;
    wire _6385;
    wire _6389;
    wire [2:0] _6687;
    wire _916;
    wire _6681;
    wire _6679;
    wire _6677;
    wire _6675;
    wire _6676;
    wire _6678;
    wire _6680;
    wire _6682;
    wire _154;
    wire _917;
    wire [2:0] _6684;
    wire [2:0] _6685;
    wire [2:0] _6688;
    wire [2:0] _155;
    reg [2:0] t1_rx_level;
    wire _915;
    wire _2955;
    wire _2954;
    wire _2956;
    wire _2957;
    wire _2946;
    wire _2948;
    wire _2951;
    wire _2943;
    wire _2930;
    wire [5:0] _5980;
    wire [1:0] _5979;
    wire [7:0] _5981;
    wire [5:0] _7204;
    wire [7:0] _6694;
    wire _6691;
    wire _6689;
    wire _6692;
    wire _6693;
    wire [7:0] _6695;
    wire [7:0] _156;
    reg [7:0] cfg_t1_start;
    wire [1:0] _6709;
    wire [1:0] _6703;
    wire _6702;
    wire [1:0] _6704;
    wire _6700;
    wire [1:0] _6705;
    wire [1:0] _6706;
    wire [1:0] _6707;
    wire [1:0] _6708;
    wire [1:0] _6710;
    wire [1:0] _157;
    wire [1:0] _158;
    reg [1:0] t1_page;
    wire [7:0] _7205;
    wire [7:0] _6716;
    wire _6713;
    wire _6711;
    wire _6714;
    wire _6715;
    wire [7:0] _6717;
    wire [7:0] _159;
    reg [7:0] cfg_t1_timeout_vector;
    wire _7203;
    wire [7:0] _7206;
    wire [7:0] _7201;
    wire [15:0] _6726;
    wire [15:0] _6727;
    wire [15:0] _6728;
    wire [15:0] _6729;
    wire [15:0] _6731;
    wire [15:0] _160;
    wire [15:0] _161;
    reg [15:0] t1_wait_count;
    wire _6734;
    wire _6732;
    wire _6735;
    wire _6736;
    wire [15:0] _6737;
    wire [15:0] _162;
    reg [15:0] cfg_t1_timeout;
    wire _6723;
    wire _6720;
    wire _6719;
    wire _6721;
    wire _6722;
    wire _6724;
    wire _6739;
    wire _6741;
    wire _6742;
    wire _6743;
    wire _6745;
    wire _163;
    wire _164;
    reg t1_waiting;
    wire [15:0] _2939;
    wire _2941;
    wire _2932;
    wire _2942;
    wire _2928;
    wire _2926;
    wire _2925;
    wire _2924;
    wire _2923;
    wire _2922;
    wire _2921;
    wire _2920;
    wire _2919;
    wire [2:0] _2918;
    reg _2927;
    wire _2929;
    wire _7196;
    wire _7195;
    wire _7197;
    wire _7198;
    wire _7191;
    wire _7190;
    wire _7188;
    wire _7189;
    wire _7185;
    wire _7186;
    wire _7187;
    wire [15:0] _7170;
    wire _7168;
    wire [15:0] _7171;
    wire _7164;
    wire [15:0] _7165;
    wire _7159;
    wire [15:0] _7160;
    wire [15:0] _7161;
    wire _7155;
    wire [15:0] _7156;
    wire [15:0] _7115;
    wire [15:0] _7114;
    wire [15:0] _7113;
    wire _7110;
    wire [15:0] _7111;
    wire [15:0] _7138;
    wire _7136;
    wire [15:0] _7139;
    wire [1:0] _7129;
    wire _7131;
    wire [15:0] _7132;
    wire _3174;
    wire [1:0] _3175;
    wire [3:0] _3176;
    wire [7:0] _3177;
    wire [15:0] _3178;
    wire [31:0] _3179;
    wire _6748;
    wire _6746;
    wire _6749;
    wire _6750;
    wire [15:0] _6751;
    wire [15:0] _165;
    reg [15:0] cfg_t1_crc_init_lo;
    wire _6754;
    wire _6752;
    wire _6755;
    wire _6756;
    wire [15:0] _6757;
    wire [15:0] _166;
    reg [15:0] cfg_t1_crc_init_hi;
    wire [31:0] _6841;
    wire [15:0] _6838;
    wire [31:0] _6839;
    wire [31:0] _6840;
    wire [31:0] _6842;
    wire [31:0] _6843;
    wire _6836;
    wire [31:0] _6844;
    wire _6824;
    wire _6823;
    wire _6822;
    wire _6821;
    wire _6820;
    wire _6819;
    wire _6818;
    wire _6817;
    wire _6816;
    wire _6815;
    wire _6814;
    wire _6813;
    wire _6812;
    wire _6811;
    wire _6810;
    wire _6809;
    wire [4:0] _6807;
    wire [3:0] _6808;
    reg _6825;
    wire [15:0] _6803;
    wire [15:0] _3360;
    wire [31:0] _3361;
    wire [23:0] _3356;
    wire [31:0] _3357;
    wire [27:0] _3352;
    wire [31:0] _3353;
    wire [29:0] _3348;
    wire [31:0] _3349;
    wire [30:0] _3344;
    wire [31:0] _3345;
    wire [31:0] _3342;
    wire _3340;
    wire [31:0] _3346;
    wire _3339;
    wire [31:0] _3350;
    wire _3338;
    wire [31:0] _3354;
    wire _3337;
    wire [31:0] _3358;
    wire [4:0] _3335;
    wire _3336;
    wire [31:0] _3362;
    wire [15:0] _3363;
    wire [15:0] _3333;
    wire [15:0] _3364;
    wire [15:0] _6804;
    wire _6805;
    wire _6802;
    wire _6826;
    wire _6801;
    wire _6827;
    wire [1:0] _6828;
    wire [3:0] _6829;
    wire [7:0] _6830;
    wire [15:0] _6831;
    wire [31:0] _6832;
    wire _6760;
    wire _6758;
    wire _6761;
    wire _6762;
    wire [15:0] _6763;
    wire [15:0] _167;
    reg [15:0] cfg_t1_crc_poly_lo;
    wire _6766;
    wire _6764;
    wire _6767;
    wire _6768;
    wire [15:0] _6769;
    wire [15:0] _168;
    reg [15:0] cfg_t1_crc_poly_hi;
    wire [31:0] _6800;
    wire [31:0] _6833;
    wire [30:0] _6798;
    wire [31:0] _6799;
    wire [31:0] _6834;
    wire _6794;
    wire _6792;
    wire _6790;
    wire _6795;
    wire _6778;
    wire _6779;
    wire _6776;
    wire _6781;
    wire _6782;
    wire _6774;
    wire _6783;
    wire _6784;
    wire _6785;
    wire _6786;
    wire _6788;
    wire _169;
    wire _170;
    reg t1_crc_run;
    wire _6789;
    wire _6796;
    wire [31:0] _6835;
    wire [31:0] _6845;
    wire [31:0] _6846;
    wire [31:0] _6847;
    wire [31:0] _6848;
    wire [31:0] _171;
    wire [31:0] _172;
    reg [31:0] t1_crc;
    wire [31:0] _3180;
    wire [15:0] _3181;
    wire [15:0] _7017;
    wire [31:0] _7019;
    wire [23:0] _7013;
    wire [31:0] _7015;
    wire [27:0] _7009;
    wire [31:0] _7011;
    wire [29:0] _7005;
    wire [31:0] _7007;
    wire [30:0] _7001;
    wire [31:0] _7003;
    wire [31:0] _7000;
    wire _6998;
    wire [31:0] _7004;
    wire _6997;
    wire [31:0] _7008;
    wire _6996;
    wire [31:0] _7012;
    wire _6995;
    wire [31:0] _7016;
    wire _6994;
    wire [31:0] _7020;
    wire [15:0] _7021;
    wire [15:0] _6990;
    wire [31:0] _6991;
    wire [23:0] _6986;
    wire [31:0] _6987;
    wire [27:0] _6982;
    wire [31:0] _6983;
    wire [29:0] _6978;
    wire [31:0] _6979;
    wire [30:0] _6974;
    wire [31:0] _6975;
    wire [31:0] _6972;
    wire _6970;
    wire [31:0] _6976;
    wire _6969;
    wire [31:0] _6980;
    wire _6968;
    wire [31:0] _6984;
    wire _6967;
    wire [31:0] _6988;
    wire _6966;
    wire [31:0] _6992;
    wire [15:0] _6993;
    wire _3306;
    wire [15:0] _7022;
    wire [15:0] _7023;
    wire [15:0] _6964;
    wire _6960;
    wire [15:0] _6961;
    wire [15:0] _6962;
    wire _6959;
    wire [15:0] _6963;
    wire _6958;
    wire [15:0] _6965;
    wire _6957;
    wire [15:0] _7024;
    wire _6952;
    wire _6953;
    reg [15:0] t1_tx_mem_3;
    wire _6946;
    wire _6947;
    reg [15:0] t1_tx_mem_2;
    wire _6940;
    wire _6941;
    reg [15:0] t1_tx_mem_1;
    wire [1:0] _6877;
    wire [1:0] _6878;
    wire [1:0] _173;
    reg [1:0] t1_tx_wr;
    wire _6934;
    wire _6935;
    wire [15:0] _174;
    wire [15:0] _6929;
    wire [15:0] _6930;
    reg [15:0] t1_tx_mem_0;
    wire [1:0] _6885;
    wire [1:0] _6886;
    wire [1:0] _175;
    reg [1:0] t1_tx_rd;
    reg [15:0] _6955;
    wire _2950;
    wire _6888;
    wire [4:0] _6915;
    wire [5:0] _6912;
    wire [5:0] _6911;
    wire [5:0] _6913;
    wire _6914;
    wire [4:0] _6917;
    wire _6918;
    wire _6919;
    wire _6907;
    wire _6908;
    wire _6909;
    wire _6920;
    wire _6921;
    wire [4:0] _6923;
    wire [4:0] _6904;
    wire _6898;
    wire [4:0] _6900;
    wire [4:0] _6901;
    wire _6896;
    wire [4:0] _6902;
    wire _6895;
    wire [4:0] _6905;
    wire _6893;
    wire [4:0] _6924;
    wire [4:0] _6891;
    wire [4:0] _6925;
    wire [4:0] _6926;
    wire [4:0] _6927;
    wire [4:0] _6928;
    wire [4:0] _176;
    wire [4:0] _177;
    reg [4:0] t1_osr_count;
    wire _2966;
    wire _2967;
    wire _2961;
    wire _2960;
    wire _2962;
    wire _2968;
    wire _6887;
    wire _6889;
    wire [15:0] _6956;
    wire [15:0] _7025;
    wire [15:0] _7026;
    wire [15:0] _7027;
    wire [15:0] _7029;
    wire [15:0] _178;
    wire [15:0] _179;
    reg [15:0] t1_osr;
    wire [15:0] _3327;
    wire [31:0] _3329;
    wire [23:0] _3323;
    wire [31:0] _3325;
    wire [27:0] _3319;
    wire [31:0] _3321;
    wire [29:0] _3315;
    wire [31:0] _3317;
    wire _3311;
    wire [31:0] _3314;
    wire _3310;
    wire [31:0] _3318;
    wire _3309;
    wire [31:0] _3322;
    wire _3308;
    wire [31:0] _3326;
    wire _3307;
    wire [31:0] _3330;
    wire [15:0] _3331;
    wire [15:0] _3332;
    wire [15:0] _6321;
    wire [15:0] _6316;
    wire [31:0] _6318;
    wire [23:0] _6312;
    wire [31:0] _6314;
    wire [27:0] _6308;
    wire [31:0] _6310;
    wire [29:0] _6304;
    wire [31:0] _6306;
    wire [30:0] _6300;
    wire [31:0] _6302;
    wire [31:0] _6299;
    wire _6297;
    wire [31:0] _6303;
    wire _6296;
    wire [31:0] _6307;
    wire _6295;
    wire [31:0] _6311;
    wire _6294;
    wire [31:0] _6315;
    wire _6293;
    wire [31:0] _6319;
    wire [15:0] _6320;
    wire [15:0] _6322;
    wire [15:0] _6289;
    wire [31:0] _6290;
    wire [23:0] _6285;
    wire [31:0] _6286;
    wire [27:0] _6281;
    wire [31:0] _6282;
    wire [29:0] _6277;
    wire [31:0] _6278;
    wire [30:0] _6273;
    wire [31:0] _6274;
    wire _6265;
    wire _6262;
    wire _6261;
    wire _6260;
    wire _6259;
    wire _6258;
    wire _6257;
    wire _6256;
    wire _6255;
    reg _6263;
    wire _6266;
    wire _6253;
    wire _6250;
    wire _6249;
    wire _6248;
    wire _6247;
    wire _6246;
    wire _6245;
    wire _6244;
    wire _6243;
    wire [2:0] _6242;
    reg _6251;
    wire _6254;
    wire _6239;
    wire _6236;
    wire _6235;
    wire _6234;
    wire _6233;
    wire _6232;
    wire _6231;
    wire _6230;
    wire _6229;
    wire [2:0] _6228;
    reg _6237;
    wire _6240;
    wire _6225;
    wire _6222;
    wire _6221;
    wire _6220;
    wire _6219;
    wire _6218;
    wire _6217;
    wire _6216;
    wire _6215;
    wire [2:0] _6214;
    reg _6223;
    wire _6226;
    wire _6211;
    wire _6208;
    wire _6207;
    wire _6206;
    wire _6205;
    wire _6204;
    wire _6203;
    wire _6202;
    wire _6201;
    wire [2:0] _6200;
    reg _6209;
    wire _6212;
    wire _6197;
    wire _6194;
    wire _6193;
    wire _6192;
    wire _6191;
    wire _6190;
    wire _6189;
    wire _6188;
    wire _6187;
    wire [2:0] _6186;
    reg _6195;
    wire _6198;
    wire _6183;
    wire _6180;
    wire _6179;
    wire _6178;
    wire _6177;
    wire _6176;
    wire _6175;
    wire _6174;
    wire _6173;
    wire [2:0] _6172;
    reg _6181;
    wire _6184;
    wire _6169;
    wire _6166;
    wire _6165;
    wire _6164;
    wire _6163;
    wire _6162;
    wire _6161;
    wire _6160;
    wire _6159;
    wire [2:0] _7035;
    wire [6:0] _7031;
    wire _7032;
    wire _7030;
    wire _7033;
    wire _7034;
    wire [2:0] _7036;
    wire [2:0] _180;
    reg [2:0] cfg_t1_in_base;
    wire [2:0] _6158;
    reg _6167;
    wire _6170;
    wire [7:0] _6267;
    wire [15:0] _6268;
    wire [1:0] _6155;
    reg [15:0] _6270;
    wire [31:0] _6271;
    wire _6154;
    wire [31:0] _6275;
    wire _6153;
    wire [31:0] _6279;
    wire _6152;
    wire [31:0] _6283;
    wire _6151;
    wire [31:0] _6287;
    wire _6150;
    wire [31:0] _6291;
    wire [15:0] _6292;
    wire _6075;
    wire [15:0] _6323;
    wire [4:0] _7042;
    wire [6:0] _7038;
    wire _7039;
    wire _7037;
    wire _7040;
    wire _7041;
    wire [4:0] _7043;
    wire [4:0] _181;
    reg [4:0] cfg_t1_threshold;
    wire [5:0] _2986;
    wire [5:0] _2984;
    wire [4:0] _6140;
    wire [4:0] _2981;
    wire [3:0] _2978;
    wire _2980;
    wire [4:0] _2983;
    wire [5:0] _6137;
    wire [5:0] _6136;
    wire [5:0] _6138;
    wire _6139;
    wire [4:0] _6142;
    wire [4:0] _7058;
    wire [4:0] _7055;
    wire _7049;
    wire [4:0] _7051;
    wire [4:0] _7052;
    wire _7047;
    wire [4:0] _7053;
    wire _7046;
    wire [4:0] _7056;
    wire _7045;
    wire [4:0] _7059;
    wire [4:0] _7060;
    wire [4:0] _7061;
    wire [4:0] _7062;
    wire [4:0] _7064;
    wire [4:0] _182;
    wire [4:0] _183;
    reg [4:0] t1_isr_count;
    wire [5:0] _2977;
    wire [5:0] _2985;
    wire _2987;
    wire _2988;
    wire [5:0] _7070;
    wire [6:0] _7066;
    wire _7067;
    wire _7065;
    wire _7068;
    wire _7069;
    wire [5:0] _7071;
    wire [5:0] _184;
    reg [5:0] cfg_t1_shift;
    wire _2972;
    wire _2971;
    wire _2973;
    wire _2989;
    wire [15:0] _7083;
    wire _2947;
    wire [15:0] _7080;
    wire _7075;
    wire [15:0] _7076;
    wire [15:0] _7077;
    wire _7074;
    wire [15:0] _7078;
    wire _7073;
    wire [15:0] _7081;
    wire _7072;
    wire [15:0] _7084;
    wire [15:0] _7085;
    wire [15:0] _7086;
    wire [15:0] _7087;
    wire [15:0] _7089;
    wire [15:0] _185;
    wire [15:0] _186;
    reg [15:0] t1_isr;
    wire [15:0] _3163;
    reg [15:0] _3182;
    wire _7125;
    wire [15:0] _7126;
    wire [2:0] _3007;
    wire _3009;
    wire [2:0] _3004;
    wire _3006;
    wire _3010;
    wire [15:0] _7127;
    wire [4:0] _3030;
    wire [15:0] _3031;
    wire [1:0] _3018;
    wire _7121;
    wire [15:0] _7122;
    wire [15:0] _7117;
    wire [15:0] _7118;
    wire _7096;
    wire [15:0] _7119;
    wire _7094;
    wire [15:0] _7123;
    wire _7093;
    wire [15:0] _7128;
    wire _7092;
    wire [15:0] _7133;
    wire _7091;
    wire [15:0] _7140;
    wire [15:0] _7141;
    wire [15:0] _7142;
    wire [15:0] _7143;
    wire [15:0] _7145;
    wire [15:0] _187;
    wire [15:0] _188;
    reg [15:0] t1_y;
    wire [15:0] _7109;
    wire [15:0] _7112;
    wire [2:0] _7107;
    wire [1:0] _7108;
    reg [15:0] _7116;
    wire _7105;
    wire [15:0] _7151;
    wire _7102;
    wire _7103;
    wire [2:0] _7097;
    wire _7099;
    wire _7100;
    wire _7104;
    wire [15:0] _7152;
    wire _7150;
    wire [15:0] _7153;
    wire _7149;
    wire [15:0] _7157;
    wire _7148;
    wire [15:0] _7162;
    wire _7147;
    wire [15:0] _7166;
    wire _7146;
    wire [15:0] _7172;
    wire [15:0] _7173;
    wire [15:0] _7174;
    wire [15:0] _7175;
    wire [15:0] _7177;
    wire [15:0] _189;
    wire [15:0] _190;
    reg [15:0] t1_x;
    wire _7181;
    wire _7182;
    wire _7183;
    wire [2:0] _7134;
    reg _7192;
    wire _7179;
    wire _7193;
    wire _7199;
    wire [7:0] _7207;
    reg [7:0] t1_pc;
    wire [7:0] _7208;
    wire [7:0] _7209;
    wire [7:0] _7210;
    wire [7:0] _7211;
    wire [7:0] _191;
    wire [7:0] _192;
    wire [7:0] _7213;
    wire _7212;
    wire [15:0] _7219;
    wire [15:0] _193;
    wire [2:0] _2915;
    wire _2917;
    wire _2931;
    wire _2944;
    wire _2952;
    wire _2958;
    wire _2969;
    wire _2991;
    wire _2992;
    wire _2993;
    wire [3:0] _7230;
    wire _2901;
    wire _2902;
    wire [3:0] _7233;
    wire _2896;
    wire [3:0] _7234;
    wire _2890;
    wire [3:0] _7236;
    wire [3:0] _194;
    wire [3:0] _195;
    reg [3:0] t1_delay_left;
    wire _2913;
    wire [15:0] _7249;
    wire [6:0] _7238;
    wire _7239;
    wire _7237;
    wire _7240;
    wire _7241;
    wire [15:0] _7242;
    wire [15:0] _196;
    reg [15:0] cfg_t1_clkdiv;
    wire _7247;
    wire [15:0] _7251;
    wire [15:0] _7245;
    wire [15:0] _7252;
    wire _7243;
    wire [15:0] _7254;
    wire [15:0] _197;
    reg [15:0] t1_div_count;
    wire _2895;
    wire _2883;
    wire _2882;
    wire _2884;
    reg t1_loaded;
    wire _2888;
    wire _2881;
    wire _2889;
    wire _2911;
    wire _2914;
    wire _7257;
    wire _7258;
    wire _7260;
    wire _7261;
    wire _7262;
    wire _198;
    wire _6880;
    wire [2:0] _7267;
    wire _6871;
    wire _6866;
    wire _6861;
    wire _6859;
    wire _6862;
    wire _6863;
    wire _2081;
    wire [6:0] _6854;
    wire _6855;
    wire _6853;
    wire _6856;
    wire _6857;
    wire _6864;
    wire _6867;
    wire _6850;
    wire _6851;
    wire _6852;
    wire _6868;
    wire _6872;
    wire [2:0] _7264;
    wire [2:0] _7265;
    wire [2:0] _7268;
    wire [2:0] _199;
    reg [2:0] t1_tx_level;
    wire _6870;
    wire _7273;
    wire _7271;
    wire _7272;
    wire _7274;
    wire _200;
    wire _7284;
    wire _7288;
    wire _7290;
    wire [1:0] _7293;
    wire [1:0] _201;
    reg [1:0] t0_rx_rd;
    reg [15:0] _722;
    reg [15:0] _7352;
    wire [15:0] _7350;
    wire [7:0] _7332;
    wire _7330;
    wire [7:0] _7333;
    wire [7:0] _7335;
    wire [7:0] _7336;
    wire [7:0] _202;
    reg [7:0] cap_delta;
    wire _7326;
    wire [7:0] _7317;
    wire [7:0] _7338;
    wire [7:0] _7339;
    wire [7:0] _203;
    reg [7:0] cap_prev;
    wire [7:0] _7316;
    wire [7:0] _7318;
    wire _7320;
    wire _7321;
    wire _7327;
    wire _7310;
    wire _7308;
    wire _7307;
    wire _7306;
    wire _7305;
    wire _7304;
    wire _7303;
    wire _7302;
    wire _7301;
    wire [2:0] _7300;
    reg _7309;
    wire _7311;
    wire [12:0] _7344;
    wire [6:0] _7341;
    wire _7342;
    wire _7340;
    wire _7343;
    wire [12:0] _7345;
    wire [12:0] _204;
    reg [12:0] cfg_cap_ctrl;
    wire _7298;
    wire _7299;
    wire _7312;
    wire _7346;
    wire _7347;
    wire _205;
    reg cap_triggered;
    wire _7328;
    wire _7295;
    wire _7296;
    wire _7297;
    wire _7329;
    wire [15:0] _7351;
    wire [15:0] _7353;
    wire [9:0] _7349;
    wire _7348;
    wire [15:0] _7359;
    wire [15:0] _206;
    wire [15:0] _207;
    wire [15:0] _7424;
    reg [15:0] t3_tx_mem_0;
    wire [1:0] _7366;
    wire [1:0] _7367;
    wire [1:0] _208;
    reg [1:0] t3_tx_rd;
    reg [15:0] _7449;
    wire _7360;
    wire _7372;
    wire _7369;
    wire _7370;
    wire _7371;
    wire _7373;
    wire _7391;
    wire _7394;
    wire _209;
    wire _7361;
    wire [2:0] _7399;
    wire _4888;
    wire _4889;
    wire _4882;
    wire _4880;
    wire _4883;
    wire _4884;
    wire _4876;
    wire _4874;
    wire _4877;
    wire _4878;
    wire _4885;
    wire _4872;
    wire _4873;
    wire _4886;
    wire _4890;
    wire [2:0] _7396;
    wire [2:0] _7397;
    wire [2:0] _7400;
    wire [2:0] _210;
    reg [2:0] t3_tx_level;
    wire _4478;
    wire _7389;
    wire [4:0] _7383;
    wire [5:0] _7380;
    wire [5:0] _7379;
    wire [5:0] _7381;
    wire _7382;
    wire [4:0] _7385;
    wire _7386;
    wire _7387;
    wire _7375;
    wire _7376;
    wire _7377;
    wire _7388;
    wire _7390;
    wire [4:0] _7418;
    wire [4:0] _7415;
    wire _7409;
    wire [4:0] _7411;
    wire [4:0] _7412;
    wire _7407;
    wire [4:0] _7413;
    wire _7406;
    wire [4:0] _7416;
    wire _7404;
    wire [4:0] _7419;
    wire [4:0] _7402;
    wire [4:0] _7420;
    wire [4:0] _7421;
    wire [4:0] _7422;
    wire [4:0] _7423;
    wire [4:0] _211;
    wire [4:0] _212;
    reg [4:0] t3_osr_count;
    wire _4494;
    wire _4495;
    wire _4489;
    wire _4488;
    wire _4490;
    wire _4496;
    wire _7392;
    wire _7393;
    wire [15:0] _7450;
    wire [15:0] _7531;
    wire [15:0] _7532;
    wire [15:0] _7533;
    wire [15:0] _7535;
    wire [15:0] _213;
    wire [15:0] _214;
    reg [15:0] t3_osr;
    wire [15:0] _4665;
    wire [31:0] _4667;
    wire [23:0] _4661;
    wire [31:0] _4663;
    wire [27:0] _4657;
    wire [31:0] _4659;
    wire [29:0] _4653;
    wire [31:0] _4655;
    wire _4649;
    wire [31:0] _4652;
    wire _4648;
    wire [31:0] _4656;
    wire _4647;
    wire [31:0] _4660;
    wire _4646;
    wire [31:0] _4664;
    wire _4645;
    wire [31:0] _4668;
    wire [15:0] _4669;
    wire [15:0] _4670;
    wire [15:0] _5034;
    wire [15:0] _5029;
    wire [31:0] _5031;
    wire [23:0] _5025;
    wire [31:0] _5027;
    wire [27:0] _5021;
    wire [31:0] _5023;
    wire [29:0] _5017;
    wire [31:0] _5019;
    wire [30:0] _5013;
    wire [31:0] _5015;
    wire [31:0] _5012;
    wire _5010;
    wire [31:0] _5016;
    wire _5009;
    wire [31:0] _5020;
    wire _5008;
    wire [31:0] _5024;
    wire _5007;
    wire [31:0] _5028;
    wire _5006;
    wire [31:0] _5032;
    wire [15:0] _5033;
    wire [15:0] _5035;
    wire [15:0] _5002;
    wire [31:0] _5003;
    wire [23:0] _4998;
    wire [31:0] _4999;
    wire [27:0] _4994;
    wire [31:0] _4995;
    wire [29:0] _4990;
    wire [31:0] _4991;
    wire [30:0] _4986;
    wire [31:0] _4987;
    wire _4813;
    wire _4810;
    wire _4809;
    wire _4808;
    wire _4807;
    wire _4806;
    wire _4805;
    wire _4804;
    wire _4803;
    reg _4811;
    wire _4814;
    wire _4801;
    wire _4798;
    wire _4797;
    wire _4796;
    wire _4795;
    wire _4794;
    wire _4793;
    wire _4792;
    wire _4791;
    wire [2:0] _4790;
    reg _4799;
    wire _4802;
    wire _4787;
    wire _4784;
    wire _4783;
    wire _4782;
    wire _4781;
    wire _4780;
    wire _4779;
    wire _4778;
    wire _4777;
    wire [2:0] _4776;
    reg _4785;
    wire _4788;
    wire _4773;
    wire _4770;
    wire _4769;
    wire _4768;
    wire _4767;
    wire _4766;
    wire _4765;
    wire _4764;
    wire _4763;
    wire [2:0] _4762;
    reg _4771;
    wire _4774;
    wire _4759;
    wire _4756;
    wire _4755;
    wire _4754;
    wire _4753;
    wire _4752;
    wire _4751;
    wire _4750;
    wire _4749;
    wire [2:0] _4748;
    reg _4757;
    wire _4760;
    wire _4745;
    wire _4742;
    wire _4741;
    wire _4740;
    wire _4739;
    wire _4738;
    wire _4737;
    wire _4736;
    wire _4735;
    wire [2:0] _4734;
    reg _4743;
    wire _4746;
    wire _4731;
    wire _4728;
    wire _4727;
    wire _4726;
    wire _4725;
    wire _4724;
    wire _4723;
    wire _4722;
    wire _4721;
    wire [2:0] _4720;
    reg _4729;
    wire _4732;
    wire _4717;
    wire _4714;
    wire _4713;
    wire _4712;
    wire _4711;
    wire _4710;
    wire _4709;
    wire _4708;
    wire _4707;
    wire [2:0] _7541;
    wire _7538;
    wire _7536;
    wire _7539;
    wire _7540;
    wire [2:0] _7542;
    wire [2:0] _215;
    reg [2:0] cfg_t3_in_base;
    wire [2:0] _4706;
    reg _4715;
    wire _4718;
    wire [7:0] _4815;
    wire [15:0] _4816;
    wire [1:0] _4703;
    reg [15:0] _4824;
    wire [31:0] _4984;
    wire _4983;
    wire [31:0] _4988;
    wire _4982;
    wire [31:0] _4992;
    wire _4981;
    wire [31:0] _4996;
    wire _4980;
    wire [31:0] _5000;
    wire _4979;
    wire [31:0] _5004;
    wire [15:0] _5005;
    wire _4640;
    wire [15:0] _5036;
    wire [4:0] _7548;
    wire _7545;
    wire _7543;
    wire _7546;
    wire _7547;
    wire [4:0] _7549;
    wire [4:0] _216;
    reg [4:0] cfg_t3_threshold;
    wire [5:0] _4514;
    wire [5:0] _4512;
    wire [4:0] _4969;
    wire [4:0] _4509;
    wire [3:0] _4506;
    wire _4508;
    wire [4:0] _4511;
    wire [5:0] _4966;
    wire [5:0] _4965;
    wire [5:0] _4967;
    wire _4968;
    wire [4:0] _4971;
    wire [4:0] _7564;
    wire [4:0] _7561;
    wire _7555;
    wire [4:0] _7557;
    wire [4:0] _7558;
    wire _7553;
    wire [4:0] _7559;
    wire _7552;
    wire [4:0] _7562;
    wire _7551;
    wire [4:0] _7565;
    wire [4:0] _7566;
    wire [4:0] _7567;
    wire [4:0] _7568;
    wire [4:0] _7570;
    wire [4:0] _217;
    wire [4:0] _218;
    reg [4:0] t3_isr_count;
    wire [5:0] _4505;
    wire [5:0] _4513;
    wire _4515;
    wire _4516;
    wire [5:0] _7576;
    wire _7573;
    wire _7571;
    wire _7574;
    wire _7575;
    wire [5:0] _7577;
    wire [5:0] _219;
    reg [5:0] cfg_t3_shift;
    wire _4500;
    wire _4499;
    wire _4501;
    wire _4517;
    wire [15:0] _7589;
    wire _4475;
    wire [15:0] _7586;
    wire _7581;
    wire [15:0] _7582;
    wire [15:0] _7583;
    wire _7580;
    wire [15:0] _7584;
    wire _7579;
    wire [15:0] _7587;
    wire _7578;
    wire [15:0] _7590;
    wire [15:0] _7591;
    wire [15:0] _7592;
    wire [15:0] _7593;
    wire [15:0] _7595;
    wire [15:0] _220;
    wire [15:0] _221;
    reg [15:0] t3_isr;
    wire [15:0] _7456;
    reg [15:0] _7466;
    wire _7634;
    wire [15:0] _7635;
    wire [2:0] _4605;
    wire _4607;
    wire [2:0] _4602;
    wire _4604;
    wire _4608;
    wire [15:0] _7636;
    wire [4:0] _7629;
    wire [15:0] _7630;
    wire [1:0] _4527;
    wire _7627;
    wire [15:0] _7631;
    wire [15:0] _7623;
    wire [15:0] _7624;
    wire _7602;
    wire [15:0] _7625;
    wire _7600;
    wire [15:0] _7632;
    wire _7599;
    wire [15:0] _7637;
    wire _7598;
    wire [15:0] _7642;
    wire _7597;
    wire [15:0] _7649;
    wire [15:0] _7650;
    wire [15:0] _7651;
    wire [15:0] _7652;
    wire [15:0] _7654;
    wire [15:0] _222;
    wire [15:0] _223;
    reg [15:0] t3_y;
    wire [15:0] _7615;
    wire [15:0] _7618;
    wire [2:0] _7613;
    wire [1:0] _7614;
    reg [15:0] _7622;
    wire _7611;
    wire [15:0] _7660;
    wire _7608;
    wire _7609;
    wire [2:0] _7603;
    wire _7605;
    wire _7606;
    wire _7610;
    wire [15:0] _7661;
    wire _7659;
    wire [15:0] _7662;
    wire _7658;
    wire [15:0] _7666;
    wire _7657;
    wire [15:0] _7671;
    wire _7656;
    wire [15:0] _7675;
    wire _7655;
    wire [15:0] _7681;
    wire [15:0] _7682;
    wire [15:0] _7683;
    wire [15:0] _7684;
    wire [15:0] _7686;
    wire [15:0] _224;
    wire [15:0] _225;
    reg [15:0] t3_x;
    wire _7690;
    wire _7691;
    wire _7692;
    wire [2:0] _7643;
    reg _7701;
    wire _7688;
    wire _7702;
    wire _7708;
    wire [7:0] _7716;
    reg [7:0] t3_pc;
    wire [7:0] _7717;
    wire [7:0] _7718;
    wire [7:0] _7719;
    wire [7:0] _7720;
    wire [7:0] _226;
    wire [7:0] _227;
    wire [7:0] _7722;
    wire _7721;
    wire [15:0] _7728;
    wire [15:0] _228;
    wire [2:0] _4443;
    wire _4445;
    wire _4459;
    wire _4472;
    wire _4480;
    wire _4486;
    wire _4497;
    wire _4519;
    wire _4520;
    wire _4441;
    wire _4439;
    wire _4442;
    wire _4521;
    wire [3:0] _7741;
    wire [3:0] _7744;
    wire [3:0] _7745;
    wire [3:0] _7747;
    wire [3:0] _229;
    wire [3:0] _230;
    reg [3:0] t3_delay_left;
    wire _4437;
    wire _4438;
    wire [7:0] _8320;
    wire [15:0] _7760;
    wire _2049;
    wire _7750;
    wire _7748;
    wire _7751;
    wire _7752;
    wire [15:0] _7753;
    wire [15:0] _231;
    reg [15:0] cfg_t3_clkdiv;
    wire _7758;
    wire [15:0] _7762;
    wire [15:0] _7756;
    wire [15:0] _7763;
    wire _7754;
    wire [15:0] _7765;
    wire [15:0] _232;
    reg [15:0] t3_div_count;
    wire _4431;
    wire _4432;
    wire [7:0] _8321;
    wire _4419;
    wire _4418;
    wire _4420;
    reg t3_loaded;
    wire _4424;
    wire _4417;
    wire _4425;
    wire _4426;
    wire [7:0] _8322;
    wire [7:0] _233;
    wire [7:0] _234;
    reg [7:0] pin_out;
    wire _1245;
    wire [7:0] _1241;
    reg [7:0] pins_sync1;
    reg [7:0] pins_sync2;
    wire [7:0] _1242;
    wire [7:0] _8327;
    wire [6:0] _8324;
    wire _8325;
    wire _8323;
    wire _8326;
    wire [7:0] _8328;
    wire [7:0] _235;
    reg [7:0] cfg_sync_bypass;
    wire [7:0] _237;
    wire [7:0] _1235;
    wire [7:0] _1243;
    wire _1244;
    wire [6:0] _8330;
    wire _8331;
    wire _8329;
    wire _8332;
    wire [15:0] _8333;
    wire [15:0] _238;
    reg [15:0] cfg_pin_modes;
    wire [1:0] _1234;
    reg _1247;
    wire [7:0] _1283;
    wire _1284;
    wire _1232;
    wire _1233;
    wire _1288;
    wire [6:0] _8335;
    wire _8336;
    wire _8334;
    wire _8337;
    wire [15:0] _8338;
    wire [15:0] _239;
    reg [15:0] cfg_smp_pre;
    wire [2:0] _1226;
    wire [2:0] _1225;
    wire [2:0] _1227;
    wire _1229;
    wire [8:0] _8343;
    wire [6:0] _8340;
    wire _8341;
    wire _8339;
    wire _8342;
    wire [8:0] _8344;
    wire [8:0] _240;
    reg [8:0] cfg_smp_ctrl;
    wire _1224;
    wire _1230;
    wire _1292;
    wire [7:0] _1363;
    wire [15:0] _2215;
    reg [15:0] _2228;
    wire _8380;
    wire [15:0] _8381;
    wire [2:0] _1522;
    wire _1524;
    wire [2:0] _1519;
    wire _1521;
    wire _1525;
    wire [15:0] _8382;
    wire [4:0] _2355;
    wire [15:0] _2356;
    wire [1:0] _1444;
    wire _8376;
    wire [15:0] _8377;
    wire [15:0] _8372;
    wire [15:0] _8373;
    wire _8351;
    wire [15:0] _8374;
    wire _8349;
    wire [15:0] _8378;
    wire _8348;
    wire [15:0] _8383;
    wire _8347;
    wire [15:0] _8388;
    wire _8346;
    wire [15:0] _8395;
    wire [15:0] _8396;
    wire [15:0] _8397;
    wire [15:0] _8398;
    wire [15:0] _8400;
    wire [15:0] _241;
    wire [15:0] _242;
    reg [15:0] t0_y;
    wire [15:0] _8364;
    wire [15:0] _8367;
    wire [2:0] _8362;
    wire [1:0] _8363;
    reg [15:0] _8371;
    wire _8360;
    wire [15:0] _8406;
    wire _8357;
    wire _8358;
    wire [2:0] _8352;
    wire _8354;
    wire _8355;
    wire _8359;
    wire [15:0] _8407;
    wire _8405;
    wire [15:0] _8408;
    wire _8404;
    wire [15:0] _8412;
    wire _8403;
    wire [15:0] _8417;
    wire _8402;
    wire [15:0] _8421;
    wire _8401;
    wire [15:0] _8427;
    wire [15:0] _8428;
    wire [15:0] _8429;
    wire [15:0] _8430;
    wire [15:0] _8432;
    wire [15:0] _243;
    wire [15:0] _244;
    reg [15:0] t0_x;
    wire _8436;
    wire _8437;
    wire _8438;
    wire [2:0] _8389;
    reg _8447;
    wire _8434;
    wire _8448;
    wire _8454;
    wire [7:0] _8462;
    reg [7:0] t0_pc;
    wire [7:0] _8463;
    wire [7:0] _8464;
    wire [7:0] _8465;
    wire [7:0] _8466;
    wire [7:0] _245;
    wire [7:0] _246;
    wire [7:0] _8468;
    wire _8467;
    wire [15:0] _8474;
    wire [15:0] _247;
    wire [2:0] _1220;
    wire _1222;
    wire _1376;
    wire _1389;
    wire _1397;
    wire _1403;
    wire _1414;
    wire _1436;
    wire _1437;
    wire _1438;
    wire [3:0] _8485;
    wire _1214;
    wire _1215;
    wire [3:0] _8488;
    wire _1209;
    wire [3:0] _8489;
    wire _1203;
    wire [3:0] _8491;
    wire [3:0] _248;
    wire [3:0] _249;
    reg [3:0] t0_delay_left;
    wire _1218;
    wire [15:0] _8510;
    wire _8496;
    wire [6:0] _8493;
    wire _8494;
    wire _8492;
    wire _8495;
    wire _8497;
    wire _250;
    reg cfg_pair;
    wire _1182;
    wire _8500;
    wire _8498;
    wire _8501;
    wire _8502;
    wire [15:0] _8503;
    wire [15:0] _251;
    reg [15:0] cfg_t0_clkdiv;
    wire _8508;
    wire [15:0] _8512;
    wire [15:0] _8506;
    wire [15:0] _8513;
    wire _8504;
    wire [15:0] _8515;
    wire [15:0] _252;
    reg [15:0] t0_div_count;
    wire _1208;
    wire _1196;
    wire [7:0] _828;
    wire [7:0] _8520;
    wire [6:0] _8517;
    wire _8518;
    wire _8516;
    wire _8519;
    wire [7:0] _8521;
    wire [7:0] _253;
    reg [7:0] cfg_load;
    wire [3:0] _1193;
    wire [6:0] _1188;
    wire _1189;
    wire _1187;
    wire _1190;
    wire [1:0] _1191;
    wire [3:0] _1192;
    wire [3:0] _1194;
    wire _1195;
    wire _1197;
    reg t0_loaded;
    wire _1201;
    wire _1186;
    wire _1202;
    wire _1216;
    wire _1219;
    wire _8524;
    wire _8526;
    wire _8528;
    wire _8530;
    wire _254;
    wire _696;
    wire [2:0] _8532;
    wire [2:0] _8533;
    wire [2:0] _8536;
    wire [2:0] _255;
    reg [2:0] t0_rx_level;
    wire _7270;
    reg _8553;
    wire _8554;
    wire [1:0] _2092;
    wire _8549;
    wire [4:0] _8541;
    wire _8539;
    wire _8537;
    wire _8540;
    wire [4:0] _8542;
    wire [4:0] _256;
    reg [4:0] cfg_ctrl;
    wire _6865;
    wire _8550;
    wire _8551;
    wire _8545;
    wire _8546;
    wire _8544;
    wire _8547;
    wire _8552;
    wire _8555;
    wire _257;
    wire _8556;
    wire _8564;
    wire _258;
    reg buf_wrote;
    wire _8579;
    wire [9:0] _8569;
    wire [6:0] _8566;
    wire _8567;
    wire _8565;
    wire _8568;
    wire [9:0] _8570;
    wire [9:0] _259;
    reg [9:0] cfg_buf_end;
    wire _8573;
    wire _8574;
    wire _8572;
    wire _8575;
    wire _8580;
    wire _8585;
    wire _8588;
    wire _260;
    wire _8593;
    wire _8594;
    wire _8595;
    wire _8597;
    wire [9:0] _8600;
    wire [6:0] _8590;
    wire _8591;
    wire _8589;
    wire _8592;
    wire [9:0] _8602;
    wire [9:0] _261;
    reg [9:0] buf_ptr;
    wire _1044;
    wire [15:0] _464;
    wire [3:0] _8621;
    wire [6:0] _8618;
    wire [6:0] _434;
    wire _8619;
    wire _458;
    reg host_mosi_s1;
    reg host_mosi_s2;
    wire [22:0] _456;
    wire [22:0] _8603;
    wire [22:0] _8604;
    wire [22:0] _8605;
    wire [22:0] _262;
    reg [22:0] host_shift_in;
    wire [23:0] _463;
    wire [7:0] _604;
    wire _603;
    wire [7:0] _8606;
    wire [7:0] _8607;
    wire [7:0] _8608;
    wire [7:0] _263;
    reg [7:0] host_cmd;
    wire _432;
    wire [4:0] _426;
    wire [4:0] _8612;
    wire [4:0] _8609;
    wire _8610;
    wire [4:0] _8613;
    wire [4:0] _8614;
    wire [4:0] _8616;
    wire [4:0] _264;
    reg [4:0] host_bit_count;
    wire _427;
    wire _416;
    reg host_cs_n_s1;
    reg host_cs_n_s2;
    wire _421;
    reg host_sck_prev;
    wire _414;
    wire vdd;
    wire gnd;
    wire _266;
    wire _268;
    wire [7:0] _270;
    wire _405;
    reg host_sck_s1;
    reg host_sck_s2;
    wire _415;
    wire _422;
    wire _428;
    wire _8617;
    wire _8620;
    wire [3:0] _8622;
    wire [3:0] _271;
    reg [3:0] cfg_buf_ctrl;
    wire [1:0] _1035;
    wire _1037;
    wire _1045;
    wire [7:0] _8636;
    assign _356 = inj_pads[0:0];
    assign _357 = ~ _356;
    assign _354 = 2'b10;
    assign _353 = cfg_pin_modes[1:0];
    assign _355 = _353 == _354;
    assign _358 = _355 & _357;
    assign _351 = 2'b01;
    assign _350 = cfg_pin_modes[1:0];
    assign _352 = _350 == _351;
    assign _359 = _352 | _358;
    assign _346 = inj_pads[1:1];
    assign _347 = ~ _346;
    assign _343 = cfg_pin_modes[3:2];
    assign _345 = _343 == _354;
    assign _348 = _345 & _347;
    assign _340 = cfg_pin_modes[3:2];
    assign _342 = _340 == _351;
    assign _349 = _342 | _348;
    assign _336 = inj_pads[2:2];
    assign _337 = ~ _336;
    assign _333 = cfg_pin_modes[5:4];
    assign _335 = _333 == _354;
    assign _338 = _335 & _337;
    assign _330 = cfg_pin_modes[5:4];
    assign _332 = _330 == _351;
    assign _339 = _332 | _338;
    assign _326 = inj_pads[3:3];
    assign _327 = ~ _326;
    assign _323 = cfg_pin_modes[7:6];
    assign _325 = _323 == _354;
    assign _328 = _325 & _327;
    assign _320 = cfg_pin_modes[7:6];
    assign _322 = _320 == _351;
    assign _329 = _322 | _328;
    assign _316 = inj_pads[4:4];
    assign _317 = ~ _316;
    assign _313 = cfg_pin_modes[9:8];
    assign _315 = _313 == _354;
    assign _318 = _315 & _317;
    assign _310 = cfg_pin_modes[9:8];
    assign _312 = _310 == _351;
    assign _319 = _312 | _318;
    assign _306 = inj_pads[5:5];
    assign _307 = ~ _306;
    assign _303 = cfg_pin_modes[11:10];
    assign _305 = _303 == _354;
    assign _308 = _305 & _307;
    assign _300 = cfg_pin_modes[11:10];
    assign _302 = _300 == _351;
    assign _309 = _302 | _308;
    assign _296 = inj_pads[6:6];
    assign _297 = ~ _296;
    assign _293 = cfg_pin_modes[13:12];
    assign _295 = _293 == _354;
    assign _298 = _295 & _297;
    assign _290 = cfg_pin_modes[13:12];
    assign _292 = _290 == _351;
    assign _299 = _292 | _298;
    assign _286 = inj_pads[7:7];
    assign _287 = ~ _286;
    assign _280 = cfg_pin_modes[15:14];
    assign _282 = _280 == _354;
    assign _288 = _282 & _287;
    assign _277 = cfg_pin_modes[15:14];
    assign _279 = _277 == _351;
    assign _289 = _279 | _288;
    assign _360 = { _289,
                    _299,
                    _309,
                    _319,
                    _329,
                    _339,
                    _349,
                    _359 };
    assign _399 = inj_pads[0:0];
    assign _396 = cfg_pin_modes[1:0];
    assign _398 = _396 == _351;
    assign _400 = _398 & _399;
    assign _394 = inj_pads[1:1];
    assign _391 = cfg_pin_modes[3:2];
    assign _393 = _391 == _351;
    assign _395 = _393 & _394;
    assign _389 = inj_pads[2:2];
    assign _386 = cfg_pin_modes[5:4];
    assign _388 = _386 == _351;
    assign _390 = _388 & _389;
    assign _384 = inj_pads[3:3];
    assign _381 = cfg_pin_modes[7:6];
    assign _383 = _381 == _351;
    assign _385 = _383 & _384;
    assign _379 = inj_pads[4:4];
    assign _376 = cfg_pin_modes[9:8];
    assign _378 = _376 == _351;
    assign _380 = _378 & _379;
    assign _374 = inj_pads[5:5];
    assign _371 = cfg_pin_modes[11:10];
    assign _373 = _371 == _351;
    assign _375 = _373 & _374;
    assign _369 = inj_pads[6:6];
    assign _366 = cfg_pin_modes[13:12];
    assign _368 = _366 == _351;
    assign _370 = _368 & _369;
    assign _364 = inj_pads[7:7];
    assign _361 = cfg_pin_modes[15:14];
    assign _363 = _361 == _351;
    assign _365 = _363 & _364;
    assign _401 = { _365,
                    _370,
                    _375,
                    _380,
                    _385,
                    _390,
                    _395,
                    _400 };
    assign _600 = 16'b0000000000000000;
    assign _1164 = 1'b0;
    assign _1163 = host_miso_shift[14:0];
    assign _1165 = { _1163,
                     _1164 };
    assign _1159 = cfg_pair ? cfg_t3_crc_init_hi : cfg_t1_crc_init_hi;
    assign _1152 = cfg_pair ? cfg_t3_crc_init_lo : cfg_t1_crc_init_lo;
    assign _1145 = cfg_pair ? cfg_t3_crc_poly_hi : cfg_t1_crc_poly_hi;
    assign _1138 = cfg_pair ? cfg_t3_crc_poly_lo : cfg_t1_crc_poly_lo;
    assign _284 = 8'b11111111;
    assign _283 = 8'b00000000;
    assign _478 = 9'b000000000;
    assign _479 = _472 == _478;
    assign _480 = ~ _479;
    assign _477 = _467 == _478;
    assign _481 = _477 & _480;
    assign _534 = _481 & _533;
    assign _468 = _447 < _467;
    assign _469 = ~ _468;
    assign _470 = _439 & _469;
    assign _475 = _470 & _474;
    assign _535 = _475 | _534;
    assign _536 = { _535,
                    _535 };
    assign _537 = { _536,
                    _536 };
    assign _538 = { _537,
                    _537 };
    assign _539 = _538 & _513;
    assign _540 = _233 ^ _539;
    assign _3 = _540;
    always @(posedge _268) begin
        if (_266)
            inj_pads <= _284;
        else
            inj_pads <= _3;
    end
    assign _1125 = inj_pads == pin_out;
    assign _1126 = ~ _1125;
    assign _1127 = { _1126,
                     inj_armed };
    assign _558 = inj_fired | _557;
    assign _548 = ~ _547;
    assign _559 = _548 & _558;
    assign _4 = _559;
    always @(posedge _268) begin
        if (_266)
            inj_fired <= _1164;
        else
            inj_fired <= _4;
    end
    assign _1128 = { inj_fired,
                     _1127 };
    assign _474 = _447 < _473;
    assign _564 = _439 & _474;
    assign _565 = _564 & _532;
    assign _566 = inj_overlap | _565;
    assign _560 = ~ _547;
    assign _567 = _560 & _566;
    assign _5 = _567;
    always @(posedge _268) begin
        if (_266)
            inj_overlap <= _1164;
        else
            inj_overlap <= _5;
    end
    assign _1129 = { inj_overlap,
                     _1128 };
    assign _577 = 8'b00000001;
    assign _578 = inj_remaining - _577;
    assign _519 = ~ _518;
    assign _518 = ~ _517;
    assign _492 = cfg_inj_ctrl[4:3];
    always @* begin
        case (_492)
        0:
            _520 <= vdd;
        1:
            _520 <= _518;
        2:
            _520 <= _519;
        default:
            _520 <= vdd;
        endcase
    end
    assign _487 = ~ _437;
    assign _485 = ~ inj_after;
    assign _555 = _473 == _478;
    assign _556 = _555 & _533;
    assign _471 = _465[7:0];
    assign _472 = { gnd,
                    _471 };
    assign _449 = 7'b1100110;
    assign _450 = _434 == _449;
    assign _448 = _428 & _432;
    assign _451 = _448 & _450;
    assign _465 = _451 ? _464 : cfg_inj_time;
    assign _466 = _465[15:8];
    assign _467 = { gnd,
                    _466 };
    assign _473 = _467 + _472;
    assign _445 = 9'b000000001;
    assign _446 = inj_elapsed + _445;
    assign _443 = 9'b111111111;
    assign _569 = _439 ? _447 : _478;
    assign _6 = _569;
    always @(posedge _268) begin
        if (_266)
            inj_elapsed <= _478;
        else
            inj_elapsed <= _6;
    end
    assign _444 = inj_elapsed == _443;
    assign _447 = _444 ? inj_elapsed : _446;
    assign _552 = _447 == _473;
    assign _438 = ~ _437;
    assign _571 = ~ _557;
    assign _528 = _233 & _513;
    assign _530 = _528 == _283;
    assign _531 = ~ _530;
    assign _511 = 3'b000;
    assign _512 = _496 == _511;
    assign _509 = 3'b001;
    assign _510 = _496 == _509;
    assign _507 = 3'b010;
    assign _508 = _496 == _507;
    assign _505 = 3'b011;
    assign _506 = _496 == _505;
    assign _503 = 3'b100;
    assign _504 = _496 == _503;
    assign _501 = 3'b101;
    assign _502 = _496 == _501;
    assign _499 = 3'b110;
    assign _500 = _496 == _499;
    assign _497 = 3'b111;
    assign _496 = cfg_inj_ctrl[2:0];
    assign _498 = _496 == _497;
    assign _513 = { _498,
                    _500,
                    _502,
                    _504,
                    _506,
                    _508,
                    _510,
                    _512 };
    assign _514 = pin_out & _513;
    assign _516 = _514 == _283;
    assign _517 = ~ _516;
    assign _532 = _517 ^ _531;
    assign _526 = inj_remaining == _577;
    assign _527 = _521 & _526;
    assign _533 = _527 & _532;
    assign _570 = _439 | _533;
    assign _572 = _570 & _571;
    assign _7 = _572;
    always @(posedge _268) begin
        if (_266)
            inj_after <= _1164;
        else
            inj_after <= _7;
    end
    assign _439 = inj_after & _438;
    assign _553 = _439 & _552;
    assign _557 = _553 | _556;
    assign _573 = ~ _557;
    assign _574 = inj_armed & _573;
    assign _575 = _437 ? _547 : _574;
    assign _8 = _575;
    always @(posedge _268) begin
        if (_266)
            inj_armed <= _1164;
        else
            inj_armed <= _8;
    end
    assign _486 = inj_armed & _485;
    assign _488 = _486 & _487;
    assign _521 = _488 & _520;
    assign _576 = _521 & _532;
    assign _579 = _576 ? _578 : inj_remaining;
    assign _543 = _464[15:8];
    assign _545 = _543 == _283;
    assign _546 = ~ _545;
    assign _541 = _464[5:5];
    assign _435 = 7'b1100101;
    assign _436 = _434 == _435;
    assign _433 = _428 & _432;
    assign _437 = _433 & _436;
    assign _542 = _437 & _541;
    assign _547 = _542 & _546;
    assign _580 = _547 ? _543 : _579;
    assign _9 = _580;
    always @(posedge _268) begin
        if (_266)
            inj_remaining <= _283;
        else
            inj_remaining <= _9;
    end
    assign _1130 = { inj_remaining,
                     _1129 };
    assign _1124 = 4'b0000;
    assign _1131 = { _1124,
                     _1130 };
    assign _1122 = { smp_synced,
                     smp_carrier };
    assign _1115 = 14'b00000000000000;
    assign _1123 = { _1115,
                     _1122 };
    assign _1114 = { _283,
                     cfg_smp_sync };
    assign _1109 = { gnd,
                     cfg_smp_time };
    assign _1101 = 7'b0000000;
    assign _1105 = { _1101,
                     cfg_smp_ctrl };
    assign _1099 = 6'b000000;
    assign _1100 = { _1099,
                     cfg_buf_end };
    assign _1098 = { _1099,
                     buf_ptr };
    assign _1095 = 12'b000000000000;
    assign _1096 = { _1095,
                     cfg_buf_ctrl };
    assign _583 = _434 == _449;
    assign _581 = _428 & _432;
    assign _584 = _581 & _583;
    assign _585 = _584 ? _464 : cfg_inj_time;
    assign _10 = _585;
    always @(posedge _268) begin
        if (_266)
            cfg_inj_time <= _600;
        else
            cfg_inj_time <= _10;
    end
    assign _588 = _434 == _435;
    assign _586 = _428 & _432;
    assign _589 = _586 & _588;
    assign _590 = _589 ? _464 : cfg_inj_ctrl;
    assign _11 = _590;
    always @(posedge _268) begin
        if (_266)
            cfg_inj_ctrl <= _600;
        else
            cfg_inj_ctrl <= _11;
    end
    assign _1091 = cfg_pair ? cfg_t2_crc_init_hi : cfg_t0_crc_init_hi;
    assign _1084 = cfg_pair ? cfg_t2_crc_init_lo : cfg_t0_crc_init_lo;
    assign _1077 = cfg_pair ? cfg_t2_crc_poly_hi : cfg_t0_crc_poly_hi;
    assign _1070 = cfg_pair ? cfg_t2_crc_poly_lo : cfg_t0_crc_poly_lo;
    assign _1062 = 15'b000000000000000;
    assign _1063 = { _1062,
                     cfg_pair };
    assign _1056 = 10'b0000000000;
    assign _1060 = { _1056,
                     cfg_t3_shift };
    assign _1055 = { _1056,
                     cfg_t1_shift };
    assign _1061 = cfg_pair ? _1060 : _1055;
    assign _1049 = { _1045,
                     cap_triggered };
    assign _1050 = { _1115,
                     _1049 };
    assign _1030 = cfg_pair ? cfg_t3_clkdiv : cfg_t1_clkdiv;
    assign _1022 = { _1056,
                     cfg_t3_sideset };
    assign _1017 = { _1056,
                     cfg_t1_sideset };
    assign _1023 = cfg_pair ? _1022 : _1017;
    assign _1012 = cfg_pair ? cfg_t3_timeout : cfg_t1_timeout;
    assign _1000 = cfg_ctrl[4:4];
    assign _1004 = { t3_pc,
                     _1000,
                     t3_rx_level,
                     gnd,
                     t3_tx_level };
    assign _992 = cfg_ctrl[1:1];
    assign _996 = { t1_pc,
                    _992,
                    t1_rx_level,
                    gnd,
                    t1_tx_level };
    assign _1005 = cfg_pair ? _1004 : _996;
    assign _949 = t3_rx_level == _511;
    assign _950 = ~ _949;
    assign _987 = _950 ? _986 : _600;
    assign _906 = t1_rx_level == _511;
    assign _907 = ~ _906;
    assign _944 = _907 ? _943 : _600;
    assign _988 = cfg_pair ? _987 : _944;
    assign _901 = { _511,
                    cfg_cap_ctrl };
    assign _895 = { _283,
                    cfg_t3_timeout_vector };
    assign _890 = { _283,
                    cfg_t1_timeout_vector };
    assign _896 = cfg_pair ? _895 : _890;
    assign _880 = 11'b00000000000;
    assign _884 = { _880,
                    cfg_t3_threshold };
    assign _879 = { _880,
                    cfg_t1_threshold };
    assign _885 = cfg_pair ? _884 : _879;
    assign _869 = 13'b0000000000000;
    assign _873 = { _869,
                    cfg_t3_in_base };
    assign _868 = { _869,
                    cfg_t1_in_base };
    assign _874 = cfg_pair ? _873 : _868;
    assign _862 = { _283,
                    cfg_t3_set_cfg };
    assign _857 = { _283,
                    cfg_t1_set_cfg };
    assign _863 = cfg_pair ? _862 : _857;
    assign _851 = { _283,
                    cfg_t3_out_cfg };
    assign _846 = { _283,
                    cfg_t1_out_cfg };
    assign _852 = cfg_pair ? _851 : _846;
    assign _840 = { _283,
                    cfg_t3_start };
    assign _835 = { _283,
                    cfg_t1_start };
    assign _841 = cfg_pair ? _840 : _835;
    assign _830 = { _283,
                    cfg_load };
    assign _824 = { _1056,
                    cfg_t2_shift };
    assign _819 = { _1056,
                    cfg_t0_shift };
    assign _825 = cfg_pair ? _824 : _819;
    assign _814 = { _283,
                    cfg_sync_bypass };
    assign _809 = cfg_pair ? cfg_t2_clkdiv : cfg_t0_clkdiv;
    assign _801 = { _1056,
                    cfg_t2_sideset };
    assign _796 = { _1056,
                    cfg_t0_sideset };
    assign _802 = cfg_pair ? _801 : _796;
    assign _791 = cfg_pair ? cfg_t2_timeout : cfg_t0_timeout;
    assign _779 = cfg_ctrl[3:3];
    assign _783 = { t2_pc,
                    _779,
                    t2_rx_level,
                    gnd,
                    t2_tx_level };
    assign _771 = cfg_ctrl[0:0];
    assign _775 = { t0_pc,
                    _771,
                    t0_rx_level,
                    gnd,
                    t0_tx_level };
    assign _784 = cfg_pair ? _783 : _775;
    assign _728 = t2_rx_level == _511;
    assign _729 = ~ _728;
    assign _766 = _729 ? _765 : _600;
    assign _685 = t0_rx_level == _511;
    assign _686 = ~ _685;
    assign _723 = _686 ? _722 : _600;
    assign _767 = cfg_pair ? _766 : _723;
    assign _679 = { _283,
                    cfg_t2_timeout_vector };
    assign _674 = { _283,
                    cfg_t0_timeout_vector };
    assign _680 = cfg_pair ? _679 : _674;
    assign _668 = { _880,
                    cfg_t2_threshold };
    assign _663 = { _880,
                    cfg_t0_threshold };
    assign _669 = cfg_pair ? _668 : _663;
    assign _657 = { _869,
                    cfg_t2_in_base };
    assign _652 = { _869,
                    cfg_t0_in_base };
    assign _658 = cfg_pair ? _657 : _652;
    assign _646 = { _283,
                    cfg_t2_set_cfg };
    assign _641 = { _283,
                    cfg_t0_set_cfg };
    assign _647 = cfg_pair ? _646 : _641;
    assign _635 = { _283,
                    cfg_t2_out_cfg };
    assign _630 = { _283,
                    cfg_t0_out_cfg };
    assign _636 = cfg_pair ? _635 : _630;
    assign _624 = { _283,
                    cfg_t2_start };
    assign _619 = { _283,
                    cfg_t0_start };
    assign _625 = cfg_pair ? _624 : _619;
    assign _611 = { _880,
                    cfg_ctrl };
    always @* begin
        case (_605)
        0:
            _1160 <= _600;
        1:
            _1160 <= _600;
        2:
            _1160 <= _600;
        3:
            _1160 <= _600;
        4:
            _1160 <= _600;
        5:
            _1160 <= _600;
        6:
            _1160 <= _600;
        7:
            _1160 <= _600;
        8:
            _1160 <= _600;
        9:
            _1160 <= _600;
        10:
            _1160 <= _600;
        11:
            _1160 <= _600;
        12:
            _1160 <= _600;
        13:
            _1160 <= _600;
        14:
            _1160 <= _600;
        15:
            _1160 <= _600;
        16:
            _1160 <= _600;
        17:
            _1160 <= _600;
        18:
            _1160 <= _600;
        19:
            _1160 <= _600;
        20:
            _1160 <= _600;
        21:
            _1160 <= _600;
        22:
            _1160 <= _600;
        23:
            _1160 <= _600;
        24:
            _1160 <= _600;
        25:
            _1160 <= _600;
        26:
            _1160 <= _600;
        27:
            _1160 <= _600;
        28:
            _1160 <= _600;
        29:
            _1160 <= _600;
        30:
            _1160 <= _600;
        31:
            _1160 <= _600;
        32:
            _1160 <= _600;
        33:
            _1160 <= _600;
        34:
            _1160 <= _600;
        35:
            _1160 <= _600;
        36:
            _1160 <= _600;
        37:
            _1160 <= _600;
        38:
            _1160 <= _600;
        39:
            _1160 <= _600;
        40:
            _1160 <= _600;
        41:
            _1160 <= _600;
        42:
            _1160 <= _600;
        43:
            _1160 <= _600;
        44:
            _1160 <= _600;
        45:
            _1160 <= _600;
        46:
            _1160 <= _600;
        47:
            _1160 <= _600;
        48:
            _1160 <= _600;
        49:
            _1160 <= _600;
        50:
            _1160 <= _600;
        51:
            _1160 <= _600;
        52:
            _1160 <= _600;
        53:
            _1160 <= _600;
        54:
            _1160 <= _600;
        55:
            _1160 <= _600;
        56:
            _1160 <= _600;
        57:
            _1160 <= _600;
        58:
            _1160 <= _600;
        59:
            _1160 <= _600;
        60:
            _1160 <= _600;
        61:
            _1160 <= _600;
        62:
            _1160 <= _600;
        63:
            _1160 <= _600;
        64:
            _1160 <= _611;
        65:
            _1160 <= _625;
        66:
            _1160 <= _636;
        67:
            _1160 <= _647;
        68:
            _1160 <= _658;
        69:
            _1160 <= _669;
        70:
            _1160 <= _680;
        71:
            _1160 <= cfg_pin_modes;
        72:
            _1160 <= _600;
        73:
            _1160 <= _767;
        74:
            _1160 <= _784;
        75:
            _1160 <= _791;
        76:
            _1160 <= _802;
        77:
            _1160 <= _809;
        78:
            _1160 <= _814;
        79:
            _1160 <= _825;
        80:
            _1160 <= _830;
        81:
            _1160 <= _841;
        82:
            _1160 <= _852;
        83:
            _1160 <= _863;
        84:
            _1160 <= _874;
        85:
            _1160 <= _885;
        86:
            _1160 <= _896;
        87:
            _1160 <= _901;
        88:
            _1160 <= _600;
        89:
            _1160 <= _988;
        90:
            _1160 <= _1005;
        91:
            _1160 <= _1012;
        92:
            _1160 <= _1023;
        93:
            _1160 <= _1030;
        94:
            _1160 <= _1050;
        95:
            _1160 <= _1061;
        96:
            _1160 <= _1063;
        97:
            _1160 <= _1070;
        98:
            _1160 <= _1077;
        99:
            _1160 <= _1084;
        100:
            _1160 <= _1091;
        101:
            _1160 <= cfg_inj_ctrl;
        102:
            _1160 <= cfg_inj_time;
        103:
            _1160 <= cfg_smp_pre;
        104:
            _1160 <= _1096;
        105:
            _1160 <= _1098;
        106:
            _1160 <= _1100;
        107:
            _1160 <= _207;
        108:
            _1160 <= _1105;
        109:
            _1160 <= _1109;
        110:
            _1160 <= _1114;
        111:
            _1160 <= _1123;
        112:
            _1160 <= _1131;
        113:
            _1160 <= _1138;
        114:
            _1160 <= _1145;
        115:
            _1160 <= _1152;
        116:
            _1160 <= _1159;
        default:
            _1160 <= _600;
        endcase
    end
    assign _1161 = _603 ? _1160 : host_miso_shift;
    assign _1162 = _422 ? _1161 : host_miso_shift;
    assign _595 = 5'b01001;
    assign _596 = host_bit_count < _595;
    assign _597 = ~ _596;
    assign _593 = ~ host_cs_n_s2;
    assign _591 = ~ host_sck_s2;
    assign _592 = _591 & host_sck_prev;
    assign _594 = _592 & _593;
    assign _598 = _594 & _597;
    assign _1166 = _598 ? _1165 : _1162;
    assign _1167 = host_cs_n_s2 ? host_miso_shift : _1166;
    assign _12 = _1167;
    always @(posedge _268) begin
        if (_266)
            host_miso_shift <= _600;
        else
            host_miso_shift <= _12;
    end
    assign _8635 = host_miso_shift[15:15];
    assign _8634 = cfg_ctrl[0:0];
    assign _8632 = t0_rx_level == _511;
    assign _8633 = ~ _8632;
    assign _8630 = t0_tx_level == _503;
    assign _8628 = cfg_ctrl[1:1];
    assign _8626 = t1_rx_level == _511;
    assign _8627 = ~ _8626;
    assign _8624 = t1_tx_level == _503;
    assign _8601 = _464[9:0];
    assign _8598 = 10'b0000000001;
    assign _8599 = buf_ptr + _8598;
    assign _1174 = 7'b1101011;
    assign _1175 = _605 == _1174;
    assign _1171 = _604[7:7];
    assign _1172 = ~ _1171;
    assign _1173 = _1170 & _1172;
    assign _1176 = _1173 & _1175;
    assign _13 = _1176;
    assign _8596 = _13 & _8562;
    always @* begin
        case (_2092)
        0:
            _8586 <= _2110;
        1:
            _8586 <= _6870;
        2:
            _8586 <= _5623;
        default:
            _8586 <= _4888;
        endcase
    end
    assign _8587 = ~ _8586;
    assign _8582 = _2092 == _351;
    assign _8583 = _6865 & _8582;
    assign _8584 = ~ _8583;
    assign _8561 = 2'b00;
    assign _8562 = _1035 == _8561;
    assign _8559 = _434 == _1174;
    assign _8557 = _428 & _432;
    assign _8560 = _8557 & _8559;
    assign _8563 = _8560 & _8562;
    assign _8535 = { _8561,
                     _7290 };
    assign _695 = ~ _694;
    assign _8529 = _1438 & _1434;
    assign _8527 = ~ _694;
    assign _8525 = ~ _1392;
    assign _8523 = _1220 == _503;
    assign _8486 = 4'b0001;
    assign _8487 = t0_delay_left - _8486;
    assign _8481 = _8479[3:2];
    assign _8482 = { _8561,
                     _8481 };
    assign _8478 = 4'b0111;
    assign _8477 = 4'b1111;
    assign _8476 = _2324[0:0];
    assign _8479 = _8476 ? _8478 : _8477;
    assign _8475 = _2324[1:1];
    assign _8483 = _8475 ? _8482 : _8479;
    assign _8484 = _2736 & _8483;
    assign _1435 = _1434 & _694;
    assign _694 = t0_rx_level == _503;
    assign _1400 = ~ _1392;
    assign _1399 = _1220 == _503;
    assign _1401 = _1399 & _1400;
    assign _1402 = _1401 & _694;
    assign _1391 = _1220 == _503;
    assign _1393 = _1391 & _1392;
    assign _1396 = _1393 & _1395;
    assign _1388 = ~ _1387;
    assign _1375 = ~ _1374;
    assign _8469 = 16'b1111111111111111;
    assign _8459 = _247[5:0];
    assign _1184 = _464[7:0];
    assign _1178 = 7'b1000001;
    assign _1179 = _434 == _1178;
    assign _1177 = _428 & _432;
    assign _1180 = _1177 & _1179;
    assign _1183 = _1180 & _1182;
    assign _1185 = _1183 ? _1184 : cfg_t0_start;
    assign _14 = _1185;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_start <= _283;
        else
            cfg_t0_start <= _14;
    end
    assign _1453 = cfg_t0_start[7:6];
    assign _1447 = _247[1:0];
    assign _1445 = 2'b11;
    assign _1446 = _1444 == _1445;
    assign _1448 = _1446 ? _1447 : t0_page;
    assign _1443 = _1220 == _499;
    assign _1449 = _1443 ? _1448 : t0_page;
    assign _1450 = _1438 ? _1449 : t0_page;
    assign _1451 = _1215 ? t0_page : _1450;
    assign _1452 = _1209 ? t0_page : _1451;
    assign _1454 = _1203 ? _1453 : _1452;
    assign _15 = _1454;
    assign _16 = _15;
    always @(posedge _268) begin
        if (_266)
            t0_page <= _8561;
        else
            t0_page <= _16;
    end
    assign _8460 = { t0_page,
                     _8459 };
    assign _1460 = _464[7:0];
    assign _1456 = 7'b1000110;
    assign _1457 = _434 == _1456;
    assign _1455 = _428 & _432;
    assign _1458 = _1455 & _1457;
    assign _1459 = _1458 & _1182;
    assign _1461 = _1459 ? _1460 : cfg_t0_timeout_vector;
    assign _17 = _1461;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_timeout_vector <= _283;
        else
            cfg_t0_timeout_vector <= _17;
    end
    assign _8458 = _1220 == _511;
    assign _8461 = _8458 ? _8460 : cfg_t0_timeout_vector;
    assign _8456 = t0_pc + _577;
    assign _1469 = 16'b0000000000000001;
    assign _1470 = _1384 - _1469;
    assign _1471 = _1468 ? _1470 : t0_wait_count;
    assign _1472 = _1215 ? t0_wait_count : _1471;
    assign _1473 = _1209 ? t0_wait_count : _1472;
    assign _1475 = _1203 ? _600 : _1473;
    assign _18 = _1475;
    assign _19 = _18;
    always @(posedge _268) begin
        if (_266)
            t0_wait_count <= _600;
        else
            t0_wait_count <= _19;
    end
    assign _1477 = 7'b1001011;
    assign _1478 = _434 == _1477;
    assign _1476 = _428 & _432;
    assign _1479 = _1476 & _1478;
    assign _1480 = _1479 & _1182;
    assign _1481 = _1480 ? _464 : cfg_t0_timeout;
    assign _20 = _1481;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_timeout <= _600;
        else
            cfg_t0_timeout <= _20;
    end
    assign _1482 = 1'b1;
    assign _1467 = ~ _1386;
    assign _1464 = ~ _1374;
    assign _1463 = _1220 == _509;
    assign _1465 = _1463 & _1464;
    assign _1466 = _1465 & _1377;
    assign _1468 = _1466 & _1467;
    assign _1483 = _1468 ? _1482 : t0_waiting;
    assign _1485 = _1438 ? _1164 : _1483;
    assign _1486 = _1215 ? t0_waiting : _1485;
    assign _1487 = _1209 ? t0_waiting : _1486;
    assign _1489 = _1203 ? _1164 : _1487;
    assign _21 = _1489;
    assign _22 = _21;
    always @(posedge _268) begin
        if (_266)
            t0_waiting <= _1164;
        else
            t0_waiting <= _22;
    end
    assign _1384 = t0_waiting ? t0_wait_count : cfg_t0_timeout;
    assign _1386 = _1384 == _600;
    assign _1377 = _247[4:4];
    assign _1387 = _1377 & _1386;
    assign _1373 = _247[8:8];
    assign _1371 = _1363[7:7];
    assign _1370 = _1363[6:6];
    assign _1369 = _1363[5:5];
    assign _1368 = _1363[4:4];
    assign _1367 = _1363[3:3];
    assign _1366 = _1363[2:2];
    assign _1365 = _1363[1:1];
    assign _1364 = _1363[0:0];
    assign _1223 = _247[7:5];
    always @* begin
        case (_1223)
        0:
            _1372 <= _1364;
        1:
            _1372 <= _1365;
        2:
            _1372 <= _1366;
        3:
            _1372 <= _1367;
        4:
            _1372 <= _1368;
        5:
            _1372 <= _1369;
        6:
            _1372 <= _1370;
        default:
            _1372 <= _1371;
        endcase
    end
    assign _1374 = _1372 == _1373;
    assign _8451 = ~ _1374;
    assign _8450 = _1220 == _509;
    assign _8452 = _8450 & _8451;
    assign _8453 = _8452 & _1387;
    assign _8446 = t0_isr_count < cfg_t0_threshold;
    assign _8445 = t0_osr_count < cfg_t0_threshold;
    assign _8443 = t0_x == t0_y;
    assign _8444 = ~ _8443;
    assign _8440 = t0_y == _600;
    assign _8441 = ~ _8440;
    assign _8442 = ~ _8441;
    assign _8425 = t0_x - _1469;
    assign _8423 = _8389 == _507;
    assign _8426 = _8423 ? _8425 : t0_x;
    assign _8419 = _8384 == _351;
    assign _8420 = _8419 ? _1619 : t0_x;
    assign _8414 = _1519 == _511;
    assign _8415 = _8414 ? _2228 : t0_x;
    assign _8416 = _1525 ? _8415 : t0_x;
    assign _8410 = _1444 == _351;
    assign _8411 = _8410 ? _2356 : t0_x;
    assign _8370 = ~ _8366;
    assign _8369 = _8364 | _8366;
    assign _8368 = _8364 & _8366;
    assign _8365 = _247[4:4];
    assign _8366 = _8365 ? t0_y : t0_x;
    assign _8393 = t0_y - _1469;
    assign _8391 = _8389 == _503;
    assign _8394 = _8391 ? _8393 : t0_y;
    assign _8384 = _247[8:7];
    assign _8386 = _8384 == _354;
    assign _8387 = _8386 ? _1619 : t0_y;
    assign _2220 = cfg_t0_shift[4:4];
    assign _2221 = { _2220,
                     _2220 };
    assign _2222 = { _2221,
                     _2221 };
    assign _2223 = { _2222,
                     _2222 };
    assign _2224 = { _2223,
                     _2223 };
    assign _2225 = { _2224,
                     _2224 };
    assign _1549 = 32'b00000000000000000000000000000000;
    assign _1491 = 7'b1100011;
    assign _1492 = _434 == _1491;
    assign _1490 = _428 & _432;
    assign _1493 = _1490 & _1492;
    assign _1494 = _1493 & _1182;
    assign _1495 = _1494 ? _464 : cfg_t0_crc_init_lo;
    assign _23 = _1495;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_crc_init_lo <= _600;
        else
            cfg_t0_crc_init_lo <= _23;
    end
    assign _1497 = 7'b1100100;
    assign _1498 = _434 == _1497;
    assign _1496 = _428 & _432;
    assign _1499 = _1496 & _1498;
    assign _1500 = _1499 & _1182;
    assign _1501 = _1500 ? _464 : cfg_t0_crc_init_hi;
    assign _24 = _1501;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_crc_init_hi <= _600;
        else
            cfg_t0_crc_init_hi <= _24;
    end
    assign _1780 = { cfg_t0_crc_init_hi,
                     cfg_t0_crc_init_lo };
    assign _1777 = t0_crc[31:16];
    assign _1778 = { _600,
                     _1777 };
    assign _1779 = _1529 ? _1778 : _1774;
    assign _1781 = _1527 ? _1780 : _1779;
    assign _1782 = _1525 ? _1781 : _1774;
    assign _1775 = _1220 == _501;
    assign _1783 = _1775 ? _1782 : _1774;
    assign _1763 = _1743[15:15];
    assign _1762 = _1743[14:14];
    assign _1761 = _1743[13:13];
    assign _1760 = _1743[12:12];
    assign _1759 = _1743[11:11];
    assign _1758 = _1743[10:10];
    assign _1757 = _1743[9:9];
    assign _1756 = _1743[8:8];
    assign _1755 = _1743[7:7];
    assign _1754 = _1743[6:6];
    assign _1753 = _1743[5:5];
    assign _1752 = _1743[4:4];
    assign _1751 = _1743[3:3];
    assign _1750 = _1743[2:2];
    assign _1749 = _1743[1:1];
    assign _1748 = _1743[0:0];
    assign _1745 = 5'b00001;
    assign _1746 = _1428 - _1745;
    assign _1747 = _1746[3:0];
    always @* begin
        case (_1747)
        0:
            _1764 <= _1748;
        1:
            _1764 <= _1749;
        2:
            _1764 <= _1750;
        3:
            _1764 <= _1751;
        4:
            _1764 <= _1752;
        5:
            _1764 <= _1753;
        6:
            _1764 <= _1754;
        7:
            _1764 <= _1755;
        8:
            _1764 <= _1756;
        9:
            _1764 <= _1757;
        10:
            _1764 <= _1758;
        11:
            _1764 <= _1759;
        12:
            _1764 <= _1760;
        13:
            _1764 <= _1761;
        14:
            _1764 <= _1762;
        default:
            _1764 <= _1763;
        endcase
    end
    assign _1742 = _1741 & _1587;
    assign _1743 = _1541 ? _1742 : _1619;
    assign _1744 = _1743[0:0];
    assign _1558 = _1541 ? _1557 : _1556;
    assign _1765 = _1558 ? _1764 : _1744;
    assign _1555 = t0_crc[0:0];
    assign _1766 = _1555 ^ _1765;
    assign _1767 = { _1766,
                     _1766 };
    assign _1768 = { _1767,
                     _1767 };
    assign _1769 = { _1768,
                     _1768 };
    assign _1770 = { _1769,
                     _1769 };
    assign _1771 = { _1770,
                     _1770 };
    assign _1503 = 7'b1100001;
    assign _1504 = _434 == _1503;
    assign _1502 = _428 & _432;
    assign _1505 = _1502 & _1504;
    assign _1506 = _1505 & _1182;
    assign _1507 = _1506 ? _464 : cfg_t0_crc_poly_lo;
    assign _25 = _1507;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_crc_poly_lo <= _600;
        else
            cfg_t0_crc_poly_lo <= _25;
    end
    assign _1509 = 7'b1100010;
    assign _1510 = _434 == _1509;
    assign _1508 = _428 & _432;
    assign _1511 = _1508 & _1510;
    assign _1512 = _1511 & _1182;
    assign _1513 = _1512 ? _464 : cfg_t0_crc_poly_hi;
    assign _26 = _1513;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_crc_poly_hi <= _600;
        else
            cfg_t0_crc_poly_hi <= _26;
    end
    assign _1554 = { cfg_t0_crc_poly_hi,
                     cfg_t0_crc_poly_lo };
    assign _1772 = _1554 & _1771;
    assign _1552 = t0_crc[31:1];
    assign _1553 = { _1164,
                     _1552 };
    assign _1773 = _1553 ^ _1772;
    assign _1545 = _1220 == _507;
    assign _1543 = _1220 == _505;
    assign _1541 = cfg_t0_shift[5:5];
    assign _1546 = _1541 ? _1545 : _1543;
    assign _1529 = _1522 == _499;
    assign _1530 = _1529 ? gnd : t0_crc_run;
    assign _1527 = _1519 == _499;
    assign _1532 = _1527 ? _1482 : _1530;
    assign _1533 = _1525 ? _1532 : t0_crc_run;
    assign _1518 = _1220 == _501;
    assign _1534 = _1518 ? _1533 : t0_crc_run;
    assign _1535 = _1438 ? _1534 : t0_crc_run;
    assign _1536 = _1215 ? t0_crc_run : _1535;
    assign _1537 = _1209 ? t0_crc_run : _1536;
    assign _1539 = _1203 ? _1482 : _1537;
    assign _27 = _1539;
    assign _28 = _27;
    always @(posedge _268) begin
        if (_266)
            t0_crc_run <= _1164;
        else
            t0_crc_run <= _28;
    end
    assign _1540 = _1438 & t0_crc_run;
    assign _1547 = _1540 & _1546;
    assign _1774 = _1547 ? _1773 : t0_crc;
    assign _1784 = _1438 ? _1783 : _1774;
    assign _1785 = _1215 ? t0_crc : _1784;
    assign _1786 = _1209 ? t0_crc : _1785;
    assign _1787 = _1203 ? _1780 : _1786;
    assign _29 = _1787;
    assign _30 = _29;
    always @(posedge _268) begin
        if (_266)
            t0_crc <= _1549;
        else
            t0_crc <= _30;
    end
    assign _2226 = t0_crc ^ _2225;
    assign _2227 = _2226[15:0];
    assign _1360 = _1283[0:0];
    assign _1358 = _1353 == _497;
    assign _1359 = _1224 & _1358;
    assign _1361 = _1359 ? smp_strobe : _1360;
    assign _1353 = _1225 + _1226;
    assign _1355 = _1353 == _511;
    assign _1356 = _1224 & _1355;
    assign _1362 = _1356 ? smp_data : _1361;
    assign _1350 = _1283[1:1];
    assign _1348 = _1343 == _511;
    assign _1349 = _1224 & _1348;
    assign _1351 = _1349 ? smp_strobe : _1350;
    assign _1343 = _1225 + _1226;
    assign _1345 = _1343 == _509;
    assign _1346 = _1224 & _1345;
    assign _1352 = _1346 ? smp_data : _1351;
    assign _1340 = _1283[2:2];
    assign _1338 = _1333 == _509;
    assign _1339 = _1224 & _1338;
    assign _1341 = _1339 ? smp_strobe : _1340;
    assign _1333 = _1225 + _1226;
    assign _1335 = _1333 == _507;
    assign _1336 = _1224 & _1335;
    assign _1342 = _1336 ? smp_data : _1341;
    assign _1330 = _1283[3:3];
    assign _1328 = _1323 == _507;
    assign _1329 = _1224 & _1328;
    assign _1331 = _1329 ? smp_strobe : _1330;
    assign _1323 = _1225 + _1226;
    assign _1325 = _1323 == _505;
    assign _1326 = _1224 & _1325;
    assign _1332 = _1326 ? smp_data : _1331;
    assign _1320 = _1283[4:4];
    assign _1318 = _1313 == _505;
    assign _1319 = _1224 & _1318;
    assign _1321 = _1319 ? smp_strobe : _1320;
    assign _1313 = _1225 + _1226;
    assign _1315 = _1313 == _503;
    assign _1316 = _1224 & _1315;
    assign _1322 = _1316 ? smp_data : _1321;
    assign _1310 = _1283[5:5];
    assign _1308 = _1303 == _503;
    assign _1309 = _1224 & _1308;
    assign _1311 = _1309 ? smp_strobe : _1310;
    assign _1303 = _1225 + _1226;
    assign _1305 = _1303 == _501;
    assign _1306 = _1224 & _1305;
    assign _1312 = _1306 ? smp_data : _1311;
    assign _1300 = _1283[6:6];
    assign _1298 = _1293 == _501;
    assign _1299 = _1224 & _1298;
    assign _1301 = _1299 ? smp_strobe : _1300;
    assign _1293 = _1225 + _1226;
    assign _1295 = _1293 == _499;
    assign _1296 = _1224 & _1295;
    assign _1302 = _1296 ? smp_data : _1301;
    assign _1952 = _1951 ? _1945 : smp_data;
    assign _1945 = _1944 ? _1891 : smp_data;
    assign _1946 = _1941 ? _1910 : _1945;
    assign _1953 = _1792 ? _1952 : _1946;
    assign _1954 = _1224 ? _1953 : _1164;
    assign _31 = _1954;
    always @(posedge _268) begin
        if (_266)
            smp_data <= _1164;
        else
            smp_data <= _31;
    end
    assign _2041 = _1951 ? _1944 : smp_strobe;
    assign _1939 = ~ _1938;
    assign _1940 = _1937 | _1939;
    assign _1941 = _1918 & _1940;
    assign _1938 = cfg_smp_ctrl[5:5];
    assign _1942 = ~ _1938;
    assign _1978 = _1951 ? _1937 : smp_synced;
    assign _1974 = _1967 == cfg_smp_sync;
    assign _1975 = _1918 & _1974;
    assign _1959 = _464[7:0];
    assign _1956 = 7'b1101110;
    assign _1957 = _434 == _1956;
    assign _1955 = _428 & _432;
    assign _1958 = _1955 & _1957;
    assign _1960 = _1958 ? _1959 : cfg_smp_sync;
    assign _32 = _1960;
    always @(posedge _268) begin
        if (_266)
            cfg_smp_sync <= _283;
        else
            cfg_smp_sync <= _32;
    end
    assign _1970 = _1951 ? _1965 : smp_history;
    assign _1966 = _1965[7:1];
    assign _1967 = { _1910,
                     _1966 };
    assign _1964 = _1928 ? _1933 : smp_history;
    assign _1965 = _1854 ? _1964 : _283;
    assign _1915 = ~ _1914;
    assign _1908 = _1906 == _1907;
    assign _1881 = _1879 == _511;
    assign _1882 = ~ _1881;
    assign _1883 = _1878 & _1882;
    assign _1909 = _1883 & _1908;
    assign _1916 = _1909 & _1915;
    assign _1917 = ~ _1916;
    assign _1918 = _1878 & _1917;
    assign _1968 = _1918 ? _1967 : _1965;
    assign _1969 = _1869 ? _1968 : _283;
    assign _1971 = _1792 ? _1970 : _1969;
    assign _1972 = _1224 ? _1971 : _283;
    assign _33 = _1972;
    always @(posedge _268) begin
        if (_266)
            smp_history <= _283;
        else
            smp_history <= _33;
    end
    assign _1932 = smp_history[7:1];
    assign _1933 = { _1891,
                     _1932 };
    assign _1934 = _1933 == cfg_smp_sync;
    assign _1935 = _1928 & _1934;
    assign _1936 = smp_synced | _1935;
    assign _1937 = _1854 & _1936;
    assign _1976 = _1937 | _1975;
    assign _1977 = _1869 & _1976;
    assign _1979 = _1792 ? _1978 : _1977;
    assign _1980 = _1224 ? _1979 : _1164;
    assign _34 = _1980;
    always @(posedge _268) begin
        if (_266)
            smp_synced <= _1164;
        else
            smp_synced <= _34;
    end
    assign _1943 = smp_synced | _1942;
    assign _1925 = ~ _1896;
    assign _1998 = _1951 ? _1906 : smp_run;
    assign _1993 = _1906 + _8486;
    assign _1907 = { gnd,
                     _1879 };
    assign _1990 = _1907 < _1906;
    assign _1991 = ~ _1990;
    assign _1994 = _1991 ? _1993 : _1906;
    assign _1913 = _1910 ^ _1912;
    assign _1914 = ~ _1913;
    assign _1995 = _1914 ? _1994 : _8486;
    assign _1902 = smp_run + _8486;
    assign _1898 = { gnd,
                     _1879 };
    assign _1899 = _1898 < smp_run;
    assign _1900 = ~ _1899;
    assign _1903 = _1900 ? _1902 : smp_run;
    assign _1984 = _1951 ? _1912 : smp_slevel;
    assign _1910 = smp_mid ^ _1890;
    assign _1911 = _1886 ? _1891 : smp_slevel;
    assign _1912 = _1854 & _1911;
    assign _1982 = _1878 ? _1910 : _1912;
    assign _1983 = _1869 & _1982;
    assign _1985 = _1792 ? _1984 : _1983;
    assign _1986 = _1224 ? _1985 : _1164;
    assign _35 = _1986;
    always @(posedge _268) begin
        if (_266)
            smp_slevel <= _1164;
        else
            smp_slevel <= _35;
    end
    assign _1890 = cfg_smp_ctrl[4:4];
    assign _1891 = _1816 ^ _1890;
    assign _1895 = _1891 ^ smp_slevel;
    assign _1896 = ~ _1895;
    assign _1904 = _1896 ? _1903 : _8486;
    assign _1905 = _1886 ? _1904 : smp_run;
    assign _1906 = _1854 ? _1905 : _1124;
    assign _1877 = _1875 == _1876;
    assign _1878 = _1869 & _1877;
    assign _1996 = _1878 ? _1995 : _1906;
    assign _1997 = _1869 ? _1996 : _1124;
    assign _1999 = _1792 ? _1998 : _1997;
    assign _2000 = _1224 ? _1999 : _1124;
    assign _36 = _2000;
    always @(posedge _268) begin
        if (_266)
            smp_run <= _1124;
        else
            smp_run <= _36;
    end
    assign _1923 = smp_run == _1898;
    assign _1879 = cfg_smp_pre[15:13];
    assign _1920 = _1879 == _511;
    assign _1921 = ~ _1920;
    assign _1922 = _1886 & _1921;
    assign _1924 = _1922 & _1923;
    assign _1926 = _1924 & _1925;
    assign _1927 = ~ _1926;
    assign _1876 = cfg_smp_time[9:5];
    assign _1885 = _1847 == _1876;
    assign _1853 = _1831 ? _1841 : smp_carrier;
    assign _1823 = 5'b00000;
    assign _2023 = _1951 ? _1847 : smp_phase;
    assign _1872 = _1847 + _1745;
    assign _1873 = _1852 ? _1847 : _1872;
    assign _1825 = cfg_smp_time[4:0];
    assign _1844 = smp_phase + _1745;
    assign _1845 = _1831 ? smp_phase : _1844;
    assign _1839 = smp_missed < _1833;
    assign _1840 = _1835 | _1839;
    assign _2013 = _1951 ? _1854 : smp_carrier;
    assign _1861 = smp_missed + _509;
    assign _2009 = _1951 ? _1864 : smp_missed;
    assign _2005 = _1864 + _509;
    assign _2002 = ~ _1857;
    assign _2003 = _1867 & _2002;
    assign _2006 = _2003 ? _2005 : _1864;
    assign _2008 = _1850 ? _511 : _2006;
    assign _2010 = _1792 ? _2009 : _2008;
    assign _2011 = _1224 ? _2010 : _511;
    assign _37 = _2011;
    always @(posedge _268) begin
        if (_266)
            smp_missed <= _511;
        else
            smp_missed <= _37;
    end
    assign _1835 = _1833 == _497;
    assign _1858 = ~ _1835;
    assign _1859 = _1841 & _1858;
    assign _1862 = _1859 ? _1861 : smp_missed;
    assign _1864 = _1828 ? _511 : _1862;
    assign _1865 = _1864 < _1833;
    assign _1833 = cfg_smp_ctrl[8:6];
    assign _1857 = _1833 == _497;
    assign _1866 = _1857 | _1865;
    assign _1855 = _1852 & _1854;
    assign _1867 = _1855 & _1866;
    assign _1851 = _1847 < _1829;
    assign _1852 = ~ _1851;
    assign _1868 = _1852 ? _1867 : _1854;
    assign _1869 = _1850 | _1868;
    assign _2014 = _1792 ? _2013 : _1869;
    assign _2015 = _1224 ? _2014 : _1164;
    assign _38 = _2015;
    always @(posedge _268) begin
        if (_266)
            smp_carrier <= _1164;
        else
            smp_carrier <= _38;
    end
    assign _2020 = _464[14:0];
    assign _2017 = 7'b1101101;
    assign _2018 = _434 == _2017;
    assign _2016 = _428 & _432;
    assign _2019 = _2016 & _2018;
    assign _2021 = _2019 ? _2020 : cfg_smp_time;
    assign _39 = _2021;
    always @(posedge _268) begin
        if (_266)
            cfg_smp_time <= _1062;
        else
            cfg_smp_time <= _39;
    end
    assign _1829 = cfg_smp_time[14:10];
    assign _1830 = smp_phase < _1829;
    assign _1831 = ~ _1830;
    assign _1832 = _1831 & smp_carrier;
    assign _1841 = _1832 & _1840;
    assign _1842 = _1828 | _1841;
    assign _1847 = _1842 ? _1823 : _1845;
    assign _1848 = _1847 < _1825;
    assign _1849 = ~ _1848;
    assign _1817 = smp_mid ^ _1816;
    assign _1850 = _1817 & _1849;
    assign _1870 = _1850 | _1867;
    assign _1875 = _1870 ? _1823 : _1873;
    assign _2024 = _1792 ? _2023 : _1875;
    assign _2025 = _1224 ? _2024 : _1823;
    assign _40 = _2025;
    always @(posedge _268) begin
        if (_266)
            smp_phase <= _1823;
        else
            smp_phase <= _40;
    end
    assign _1826 = smp_phase < _1825;
    assign _1827 = ~ _1826;
    assign _2029 = smp_pre + _8598;
    assign _2030 = _2029 < _1789;
    assign _2031 = ~ _2030;
    assign _2033 = _2031 ? _1056 : _2029;
    assign _2034 = _1792 ? _2033 : _1056;
    assign _2035 = _1224 ? _2034 : _1056;
    assign _41 = _2035;
    always @(posedge _268) begin
        if (_266)
            smp_pre <= _1056;
        else
            smp_pre <= _41;
    end
    assign _1951 = smp_pre == _1056;
    assign _2037 = _1951 ? _1816 : smp_last;
    assign _1800 = _237[7:7];
    assign _1799 = _237[6:6];
    assign _1798 = _237[5:5];
    assign _1797 = _237[4:4];
    assign _1796 = _237[3:3];
    assign _1795 = _237[2:2];
    assign _1794 = _237[1:1];
    assign _1793 = _237[0:0];
    always @* begin
        case (_1225)
        0:
            _1801 <= _1793;
        1:
            _1801 <= _1794;
        2:
            _1801 <= _1795;
        3:
            _1801 <= _1796;
        4:
            _1801 <= _1797;
        5:
            _1801 <= _1798;
        6:
            _1801 <= _1799;
        default:
            _1801 <= _1800;
        endcase
    end
    always @(negedge _268) begin
        if (_266)
            smp_fall <= _1164;
        else
            smp_fall <= _1801;
    end
    always @(posedge _268) begin
        if (_266)
            smp_mid <= _1164;
        else
            smp_mid <= smp_fall;
    end
    assign _2038 = _1792 ? _2037 : smp_mid;
    assign _2039 = _1224 ? _2038 : _1164;
    assign _42 = _2039;
    always @(posedge _268) begin
        if (_266)
            smp_last <= _1164;
        else
            smp_last <= _42;
    end
    assign _1815 = pins_sync2[7:7];
    assign _1814 = pins_sync2[6:6];
    assign _1813 = pins_sync2[5:5];
    assign _1812 = pins_sync2[4:4];
    assign _1811 = pins_sync2[3:3];
    assign _1810 = pins_sync2[2:2];
    assign _1809 = pins_sync2[1:1];
    assign _1808 = pins_sync2[0:0];
    always @* begin
        case (_1225)
        0:
            _1816 <= _1808;
        1:
            _1816 <= _1809;
        2:
            _1816 <= _1810;
        3:
            _1816 <= _1811;
        4:
            _1816 <= _1812;
        5:
            _1816 <= _1813;
        6:
            _1816 <= _1814;
        default:
            _1816 <= _1815;
        endcase
    end
    assign _1821 = _1816 ^ smp_last;
    assign _1828 = _1821 & _1827;
    assign _1854 = _1828 | _1853;
    assign _1886 = _1854 & _1885;
    assign _1928 = _1886 & _1927;
    assign _1944 = _1928 & _1943;
    assign _2040 = _1944 | _1941;
    assign _1789 = cfg_smp_pre[9:0];
    assign _1791 = _1789 == _1056;
    assign _1792 = ~ _1791;
    assign _2042 = _1792 ? _2041 : _2040;
    assign _2043 = _1224 & _2042;
    assign _43 = _2043;
    always @(posedge _268) begin
        if (_266)
            smp_strobe <= _1164;
        else
            smp_strobe <= _43;
    end
    assign _1281 = _1280 & _1279;
    assign _1280 = pin_out[0:0];
    assign _1279 = _1243[0:0];
    assign _1278 = cfg_pin_modes[1:0];
    always @* begin
        case (_1278)
        0:
            _1282 <= _1279;
        1:
            _1282 <= _1280;
        2:
            _1282 <= _1281;
        default:
            _1282 <= _1279;
        endcase
    end
    assign _1276 = _1275 & _1274;
    assign _1275 = pin_out[1:1];
    assign _1274 = _1243[1:1];
    assign _1273 = cfg_pin_modes[3:2];
    always @* begin
        case (_1273)
        0:
            _1277 <= _1274;
        1:
            _1277 <= _1275;
        2:
            _1277 <= _1276;
        default:
            _1277 <= _1274;
        endcase
    end
    assign _1271 = _1270 & _1269;
    assign _1270 = pin_out[2:2];
    assign _1269 = _1243[2:2];
    assign _1268 = cfg_pin_modes[5:4];
    always @* begin
        case (_1268)
        0:
            _1272 <= _1269;
        1:
            _1272 <= _1270;
        2:
            _1272 <= _1271;
        default:
            _1272 <= _1269;
        endcase
    end
    assign _1266 = _1265 & _1264;
    assign _1265 = pin_out[3:3];
    assign _1264 = _1243[3:3];
    assign _1263 = cfg_pin_modes[7:6];
    always @* begin
        case (_1263)
        0:
            _1267 <= _1264;
        1:
            _1267 <= _1265;
        2:
            _1267 <= _1266;
        default:
            _1267 <= _1264;
        endcase
    end
    assign _1261 = _1260 & _1259;
    assign _1260 = pin_out[4:4];
    assign _1259 = _1243[4:4];
    assign _1258 = cfg_pin_modes[9:8];
    always @* begin
        case (_1258)
        0:
            _1262 <= _1259;
        1:
            _1262 <= _1260;
        2:
            _1262 <= _1261;
        default:
            _1262 <= _1259;
        endcase
    end
    assign _1256 = _1255 & _1254;
    assign _1255 = pin_out[5:5];
    assign _1254 = _1243[5:5];
    assign _1253 = cfg_pin_modes[11:10];
    always @* begin
        case (_1253)
        0:
            _1257 <= _1254;
        1:
            _1257 <= _1255;
        2:
            _1257 <= _1256;
        default:
            _1257 <= _1254;
        endcase
    end
    assign _1251 = _1250 & _1249;
    assign _1250 = pin_out[6:6];
    assign _1249 = _1243[6:6];
    assign _1248 = cfg_pin_modes[13:12];
    always @* begin
        case (_1248)
        0:
            _1252 <= _1249;
        1:
            _1252 <= _1250;
        2:
            _1252 <= _1251;
        default:
            _1252 <= _1249;
        endcase
    end
    assign _1246 = _1245 & _1244;
    assign _8316 = _8189[7:7];
    assign _8315 = _8189[6:6];
    assign _8314 = _8189[5:5];
    assign _8313 = _8189[4:4];
    assign _8312 = _8189[3:3];
    assign _8311 = _8189[2:2];
    assign _8310 = _8189[1:1];
    assign _8309 = _8189[0:0];
    always @* begin
        case (_8303)
        0:
            _8317 <= _8309;
        1:
            _8317 <= _8310;
        2:
            _8317 <= _8311;
        3:
            _8317 <= _8312;
        4:
            _8317 <= _8313;
        5:
            _8317 <= _8314;
        6:
            _8317 <= _8315;
        default:
            _8317 <= _8316;
        endcase
    end
    assign _8308 = _8170[0:0];
    assign _8306 = { _8561,
                     _7730 };
    assign _8303 = _511 - _7767;
    assign _8304 = { gnd,
                     _8303 };
    assign _8307 = _8304 < _8306;
    assign _8318 = _8307 ? _8317 : _8308;
    assign _8299 = _8189[7:7];
    assign _8298 = _8189[6:6];
    assign _8297 = _8189[5:5];
    assign _8296 = _8189[4:4];
    assign _8295 = _8189[3:3];
    assign _8294 = _8189[2:2];
    assign _8293 = _8189[1:1];
    assign _8292 = _8189[0:0];
    always @* begin
        case (_8286)
        0:
            _8300 <= _8292;
        1:
            _8300 <= _8293;
        2:
            _8300 <= _8294;
        3:
            _8300 <= _8295;
        4:
            _8300 <= _8296;
        5:
            _8300 <= _8297;
        6:
            _8300 <= _8298;
        default:
            _8300 <= _8299;
        endcase
    end
    assign _8291 = _8170[1:1];
    assign _8289 = { _8561,
                     _7730 };
    assign _8286 = _509 - _7767;
    assign _8287 = { gnd,
                     _8286 };
    assign _8290 = _8287 < _8289;
    assign _8301 = _8290 ? _8300 : _8291;
    assign _8282 = _8189[7:7];
    assign _8281 = _8189[6:6];
    assign _8280 = _8189[5:5];
    assign _8279 = _8189[4:4];
    assign _8278 = _8189[3:3];
    assign _8277 = _8189[2:2];
    assign _8276 = _8189[1:1];
    assign _8275 = _8189[0:0];
    always @* begin
        case (_8269)
        0:
            _8283 <= _8275;
        1:
            _8283 <= _8276;
        2:
            _8283 <= _8277;
        3:
            _8283 <= _8278;
        4:
            _8283 <= _8279;
        5:
            _8283 <= _8280;
        6:
            _8283 <= _8281;
        default:
            _8283 <= _8282;
        endcase
    end
    assign _8274 = _8170[2:2];
    assign _8272 = { _8561,
                     _7730 };
    assign _8269 = _507 - _7767;
    assign _8270 = { gnd,
                     _8269 };
    assign _8273 = _8270 < _8272;
    assign _8284 = _8273 ? _8283 : _8274;
    assign _8265 = _8189[7:7];
    assign _8264 = _8189[6:6];
    assign _8263 = _8189[5:5];
    assign _8262 = _8189[4:4];
    assign _8261 = _8189[3:3];
    assign _8260 = _8189[2:2];
    assign _8259 = _8189[1:1];
    assign _8258 = _8189[0:0];
    always @* begin
        case (_8252)
        0:
            _8266 <= _8258;
        1:
            _8266 <= _8259;
        2:
            _8266 <= _8260;
        3:
            _8266 <= _8261;
        4:
            _8266 <= _8262;
        5:
            _8266 <= _8263;
        6:
            _8266 <= _8264;
        default:
            _8266 <= _8265;
        endcase
    end
    assign _8257 = _8170[3:3];
    assign _8255 = { _8561,
                     _7730 };
    assign _8252 = _505 - _7767;
    assign _8253 = { gnd,
                     _8252 };
    assign _8256 = _8253 < _8255;
    assign _8267 = _8256 ? _8266 : _8257;
    assign _8248 = _8189[7:7];
    assign _8247 = _8189[6:6];
    assign _8246 = _8189[5:5];
    assign _8245 = _8189[4:4];
    assign _8244 = _8189[3:3];
    assign _8243 = _8189[2:2];
    assign _8242 = _8189[1:1];
    assign _8241 = _8189[0:0];
    always @* begin
        case (_8235)
        0:
            _8249 <= _8241;
        1:
            _8249 <= _8242;
        2:
            _8249 <= _8243;
        3:
            _8249 <= _8244;
        4:
            _8249 <= _8245;
        5:
            _8249 <= _8246;
        6:
            _8249 <= _8247;
        default:
            _8249 <= _8248;
        endcase
    end
    assign _8240 = _8170[4:4];
    assign _8238 = { _8561,
                     _7730 };
    assign _8235 = _503 - _7767;
    assign _8236 = { gnd,
                     _8235 };
    assign _8239 = _8236 < _8238;
    assign _8250 = _8239 ? _8249 : _8240;
    assign _8231 = _8189[7:7];
    assign _8230 = _8189[6:6];
    assign _8229 = _8189[5:5];
    assign _8228 = _8189[4:4];
    assign _8227 = _8189[3:3];
    assign _8226 = _8189[2:2];
    assign _8225 = _8189[1:1];
    assign _8224 = _8189[0:0];
    always @* begin
        case (_8218)
        0:
            _8232 <= _8224;
        1:
            _8232 <= _8225;
        2:
            _8232 <= _8226;
        3:
            _8232 <= _8227;
        4:
            _8232 <= _8228;
        5:
            _8232 <= _8229;
        6:
            _8232 <= _8230;
        default:
            _8232 <= _8231;
        endcase
    end
    assign _8223 = _8170[5:5];
    assign _8221 = { _8561,
                     _7730 };
    assign _8218 = _501 - _7767;
    assign _8219 = { gnd,
                     _8218 };
    assign _8222 = _8219 < _8221;
    assign _8233 = _8222 ? _8232 : _8223;
    assign _8214 = _8189[7:7];
    assign _8213 = _8189[6:6];
    assign _8212 = _8189[5:5];
    assign _8211 = _8189[4:4];
    assign _8210 = _8189[3:3];
    assign _8209 = _8189[2:2];
    assign _8208 = _8189[1:1];
    assign _8207 = _8189[0:0];
    always @* begin
        case (_8201)
        0:
            _8215 <= _8207;
        1:
            _8215 <= _8208;
        2:
            _8215 <= _8209;
        3:
            _8215 <= _8210;
        4:
            _8215 <= _8211;
        5:
            _8215 <= _8212;
        6:
            _8215 <= _8213;
        default:
            _8215 <= _8214;
        endcase
    end
    assign _8206 = _8170[6:6];
    assign _8204 = { _8561,
                     _7730 };
    assign _8201 = _499 - _7767;
    assign _8202 = { gnd,
                     _8201 };
    assign _8205 = _8202 < _8204;
    assign _8216 = _8205 ? _8215 : _8206;
    assign _8197 = _8189[7:7];
    assign _8196 = _8189[6:6];
    assign _8195 = _8189[5:5];
    assign _8194 = _8189[4:4];
    assign _8193 = _8189[3:3];
    assign _8192 = _8189[2:2];
    assign _8191 = _8189[1:1];
    assign _8184 = _8182[3:2];
    assign _8185 = { _8561,
                     _8184 };
    assign _8180 = _7729[3:1];
    assign _8181 = { _1164,
                     _8180 };
    assign _8178 = _8175[0:0];
    assign _8182 = _8178 ? _8181 : _7729;
    assign _8177 = _8175[1:1];
    assign _8186 = _8177 ? _8185 : _8182;
    assign _8174 = { gnd,
                     _7730 };
    assign _8175 = _503 - _8174;
    assign _8176 = _8175[2:2];
    assign _8188 = _8176 ? _1124 : _8186;
    assign _8189 = { _1124,
                     _8188 };
    assign _8190 = _8189[0:0];
    always @* begin
        case (_7768)
        0:
            _8198 <= _8190;
        1:
            _8198 <= _8191;
        2:
            _8198 <= _8192;
        3:
            _8198 <= _8193;
        4:
            _8198 <= _8194;
        5:
            _8198 <= _8195;
        6:
            _8198 <= _8196;
        default:
            _8198 <= _8197;
        endcase
    end
    assign _8166 = _4702[7:7];
    assign _8165 = _4702[6:6];
    assign _8164 = _4702[5:5];
    assign _8163 = _4702[4:4];
    assign _8162 = _4702[3:3];
    assign _8161 = _4702[2:2];
    assign _8160 = _4702[1:1];
    assign _8159 = _4702[0:0];
    always @* begin
        case (_8155)
        0:
            _8167 <= _8159;
        1:
            _8167 <= _8160;
        2:
            _8167 <= _8161;
        3:
            _8167 <= _8162;
        4:
            _8167 <= _8163;
        5:
            _8167 <= _8164;
        6:
            _8167 <= _8165;
        default:
            _8167 <= _8166;
        endcase
    end
    assign _8158 = _63[0:0];
    assign _8155 = _511 - _7918;
    assign _8156 = { _8561,
                     _8155 };
    assign _8157 = _8156 < _4511;
    assign _8168 = _8157 ? _8167 : _8158;
    assign _8150 = _4702[7:7];
    assign _8149 = _4702[6:6];
    assign _8148 = _4702[5:5];
    assign _8147 = _4702[4:4];
    assign _8146 = _4702[3:3];
    assign _8145 = _4702[2:2];
    assign _8144 = _4702[1:1];
    assign _8143 = _4702[0:0];
    always @* begin
        case (_8139)
        0:
            _8151 <= _8143;
        1:
            _8151 <= _8144;
        2:
            _8151 <= _8145;
        3:
            _8151 <= _8146;
        4:
            _8151 <= _8147;
        5:
            _8151 <= _8148;
        6:
            _8151 <= _8149;
        default:
            _8151 <= _8150;
        endcase
    end
    assign _8142 = _63[1:1];
    assign _8139 = _509 - _7918;
    assign _8140 = { _8561,
                     _8139 };
    assign _8141 = _8140 < _4511;
    assign _8152 = _8141 ? _8151 : _8142;
    assign _8134 = _4702[7:7];
    assign _8133 = _4702[6:6];
    assign _8132 = _4702[5:5];
    assign _8131 = _4702[4:4];
    assign _8130 = _4702[3:3];
    assign _8129 = _4702[2:2];
    assign _8128 = _4702[1:1];
    assign _8127 = _4702[0:0];
    always @* begin
        case (_8123)
        0:
            _8135 <= _8127;
        1:
            _8135 <= _8128;
        2:
            _8135 <= _8129;
        3:
            _8135 <= _8130;
        4:
            _8135 <= _8131;
        5:
            _8135 <= _8132;
        6:
            _8135 <= _8133;
        default:
            _8135 <= _8134;
        endcase
    end
    assign _8126 = _63[2:2];
    assign _8123 = _507 - _7918;
    assign _8124 = { _8561,
                     _8123 };
    assign _8125 = _8124 < _4511;
    assign _8136 = _8125 ? _8135 : _8126;
    assign _8118 = _4702[7:7];
    assign _8117 = _4702[6:6];
    assign _8116 = _4702[5:5];
    assign _8115 = _4702[4:4];
    assign _8114 = _4702[3:3];
    assign _8113 = _4702[2:2];
    assign _8112 = _4702[1:1];
    assign _8111 = _4702[0:0];
    always @* begin
        case (_8107)
        0:
            _8119 <= _8111;
        1:
            _8119 <= _8112;
        2:
            _8119 <= _8113;
        3:
            _8119 <= _8114;
        4:
            _8119 <= _8115;
        5:
            _8119 <= _8116;
        6:
            _8119 <= _8117;
        default:
            _8119 <= _8118;
        endcase
    end
    assign _8110 = _63[3:3];
    assign _8107 = _505 - _7918;
    assign _8108 = { _8561,
                     _8107 };
    assign _8109 = _8108 < _4511;
    assign _8120 = _8109 ? _8119 : _8110;
    assign _8102 = _4702[7:7];
    assign _8101 = _4702[6:6];
    assign _8100 = _4702[5:5];
    assign _8099 = _4702[4:4];
    assign _8098 = _4702[3:3];
    assign _8097 = _4702[2:2];
    assign _8096 = _4702[1:1];
    assign _8095 = _4702[0:0];
    always @* begin
        case (_8091)
        0:
            _8103 <= _8095;
        1:
            _8103 <= _8096;
        2:
            _8103 <= _8097;
        3:
            _8103 <= _8098;
        4:
            _8103 <= _8099;
        5:
            _8103 <= _8100;
        6:
            _8103 <= _8101;
        default:
            _8103 <= _8102;
        endcase
    end
    assign _8094 = _63[4:4];
    assign _8091 = _503 - _7918;
    assign _8092 = { _8561,
                     _8091 };
    assign _8093 = _8092 < _4511;
    assign _8104 = _8093 ? _8103 : _8094;
    assign _8086 = _4702[7:7];
    assign _8085 = _4702[6:6];
    assign _8084 = _4702[5:5];
    assign _8083 = _4702[4:4];
    assign _8082 = _4702[3:3];
    assign _8081 = _4702[2:2];
    assign _8080 = _4702[1:1];
    assign _8079 = _4702[0:0];
    always @* begin
        case (_8075)
        0:
            _8087 <= _8079;
        1:
            _8087 <= _8080;
        2:
            _8087 <= _8081;
        3:
            _8087 <= _8082;
        4:
            _8087 <= _8083;
        5:
            _8087 <= _8084;
        6:
            _8087 <= _8085;
        default:
            _8087 <= _8086;
        endcase
    end
    assign _8078 = _63[5:5];
    assign _8075 = _501 - _7918;
    assign _8076 = { _8561,
                     _8075 };
    assign _8077 = _8076 < _4511;
    assign _8088 = _8077 ? _8087 : _8078;
    assign _8070 = _4702[7:7];
    assign _8069 = _4702[6:6];
    assign _8068 = _4702[5:5];
    assign _8067 = _4702[4:4];
    assign _8066 = _4702[3:3];
    assign _8065 = _4702[2:2];
    assign _8064 = _4702[1:1];
    assign _8063 = _4702[0:0];
    always @* begin
        case (_8059)
        0:
            _8071 <= _8063;
        1:
            _8071 <= _8064;
        2:
            _8071 <= _8065;
        3:
            _8071 <= _8066;
        4:
            _8071 <= _8067;
        5:
            _8071 <= _8068;
        6:
            _8071 <= _8069;
        default:
            _8071 <= _8070;
        endcase
    end
    assign _8062 = _63[6:6];
    assign _8059 = _499 - _7918;
    assign _8060 = { _8561,
                     _8059 };
    assign _8061 = _8060 < _4511;
    assign _8072 = _8061 ? _8071 : _8062;
    assign _8054 = _4702[7:7];
    assign _8053 = _4702[6:6];
    assign _8052 = _4702[5:5];
    assign _8051 = _4702[4:4];
    assign _8050 = _4702[3:3];
    assign _8049 = _4702[2:2];
    assign _8048 = _4702[1:1];
    assign _8047 = _4702[0:0];
    always @* begin
        case (_8043)
        0:
            _8055 <= _8047;
        1:
            _8055 <= _8048;
        2:
            _8055 <= _8049;
        3:
            _8055 <= _8050;
        4:
            _8055 <= _8051;
        5:
            _8055 <= _8052;
        6:
            _8055 <= _8053;
        default:
            _8055 <= _8054;
        endcase
    end
    assign _8046 = _63[7:7];
    assign _8043 = _497 - _7918;
    assign _8044 = { _8561,
                     _8043 };
    assign _8045 = _8044 < _4511;
    assign _8056 = _8045 ? _8055 : _8046;
    assign _8169 = { _8056,
                     _8072,
                     _8088,
                     _8104,
                     _8120,
                     _8136,
                     _8152,
                     _8168 };
    assign _8036 = _7466[7:7];
    assign _8035 = _7466[6:6];
    assign _8034 = _7466[5:5];
    assign _8033 = _7466[4:4];
    assign _8032 = _7466[3:3];
    assign _8031 = _7466[2:2];
    assign _8030 = _7466[1:1];
    assign _8029 = _7466[0:0];
    always @* begin
        case (_8025)
        0:
            _8037 <= _8029;
        1:
            _8037 <= _8030;
        2:
            _8037 <= _8031;
        3:
            _8037 <= _8032;
        4:
            _8037 <= _8033;
        5:
            _8037 <= _8034;
        6:
            _8037 <= _8035;
        default:
            _8037 <= _8036;
        endcase
    end
    assign _8028 = _63[0:0];
    assign _8025 = _511 - _7918;
    assign _8026 = { gnd,
                     _8025 };
    assign _8027 = _8026 < _7921;
    assign _8038 = _8027 ? _8037 : _8028;
    assign _8021 = _7466[7:7];
    assign _8020 = _7466[6:6];
    assign _8019 = _7466[5:5];
    assign _8018 = _7466[4:4];
    assign _8017 = _7466[3:3];
    assign _8016 = _7466[2:2];
    assign _8015 = _7466[1:1];
    assign _8014 = _7466[0:0];
    always @* begin
        case (_8010)
        0:
            _8022 <= _8014;
        1:
            _8022 <= _8015;
        2:
            _8022 <= _8016;
        3:
            _8022 <= _8017;
        4:
            _8022 <= _8018;
        5:
            _8022 <= _8019;
        6:
            _8022 <= _8020;
        default:
            _8022 <= _8021;
        endcase
    end
    assign _8013 = _63[1:1];
    assign _8010 = _509 - _7918;
    assign _8011 = { gnd,
                     _8010 };
    assign _8012 = _8011 < _7921;
    assign _8023 = _8012 ? _8022 : _8013;
    assign _8006 = _7466[7:7];
    assign _8005 = _7466[6:6];
    assign _8004 = _7466[5:5];
    assign _8003 = _7466[4:4];
    assign _8002 = _7466[3:3];
    assign _8001 = _7466[2:2];
    assign _8000 = _7466[1:1];
    assign _7999 = _7466[0:0];
    always @* begin
        case (_7995)
        0:
            _8007 <= _7999;
        1:
            _8007 <= _8000;
        2:
            _8007 <= _8001;
        3:
            _8007 <= _8002;
        4:
            _8007 <= _8003;
        5:
            _8007 <= _8004;
        6:
            _8007 <= _8005;
        default:
            _8007 <= _8006;
        endcase
    end
    assign _7998 = _63[2:2];
    assign _7995 = _507 - _7918;
    assign _7996 = { gnd,
                     _7995 };
    assign _7997 = _7996 < _7921;
    assign _8008 = _7997 ? _8007 : _7998;
    assign _7991 = _7466[7:7];
    assign _7990 = _7466[6:6];
    assign _7989 = _7466[5:5];
    assign _7988 = _7466[4:4];
    assign _7987 = _7466[3:3];
    assign _7986 = _7466[2:2];
    assign _7985 = _7466[1:1];
    assign _7984 = _7466[0:0];
    always @* begin
        case (_7980)
        0:
            _7992 <= _7984;
        1:
            _7992 <= _7985;
        2:
            _7992 <= _7986;
        3:
            _7992 <= _7987;
        4:
            _7992 <= _7988;
        5:
            _7992 <= _7989;
        6:
            _7992 <= _7990;
        default:
            _7992 <= _7991;
        endcase
    end
    assign _7983 = _63[3:3];
    assign _7980 = _505 - _7918;
    assign _7981 = { gnd,
                     _7980 };
    assign _7982 = _7981 < _7921;
    assign _7993 = _7982 ? _7992 : _7983;
    assign _7976 = _7466[7:7];
    assign _7975 = _7466[6:6];
    assign _7974 = _7466[5:5];
    assign _7973 = _7466[4:4];
    assign _7972 = _7466[3:3];
    assign _7971 = _7466[2:2];
    assign _7970 = _7466[1:1];
    assign _7969 = _7466[0:0];
    always @* begin
        case (_7965)
        0:
            _7977 <= _7969;
        1:
            _7977 <= _7970;
        2:
            _7977 <= _7971;
        3:
            _7977 <= _7972;
        4:
            _7977 <= _7973;
        5:
            _7977 <= _7974;
        6:
            _7977 <= _7975;
        default:
            _7977 <= _7976;
        endcase
    end
    assign _7968 = _63[4:4];
    assign _7965 = _503 - _7918;
    assign _7966 = { gnd,
                     _7965 };
    assign _7967 = _7966 < _7921;
    assign _7978 = _7967 ? _7977 : _7968;
    assign _7961 = _7466[7:7];
    assign _7960 = _7466[6:6];
    assign _7959 = _7466[5:5];
    assign _7958 = _7466[4:4];
    assign _7957 = _7466[3:3];
    assign _7956 = _7466[2:2];
    assign _7955 = _7466[1:1];
    assign _7954 = _7466[0:0];
    always @* begin
        case (_7950)
        0:
            _7962 <= _7954;
        1:
            _7962 <= _7955;
        2:
            _7962 <= _7956;
        3:
            _7962 <= _7957;
        4:
            _7962 <= _7958;
        5:
            _7962 <= _7959;
        6:
            _7962 <= _7960;
        default:
            _7962 <= _7961;
        endcase
    end
    assign _7953 = _63[5:5];
    assign _7950 = _501 - _7918;
    assign _7951 = { gnd,
                     _7950 };
    assign _7952 = _7951 < _7921;
    assign _7963 = _7952 ? _7962 : _7953;
    assign _7946 = _7466[7:7];
    assign _7945 = _7466[6:6];
    assign _7944 = _7466[5:5];
    assign _7943 = _7466[4:4];
    assign _7942 = _7466[3:3];
    assign _7941 = _7466[2:2];
    assign _7940 = _7466[1:1];
    assign _7939 = _7466[0:0];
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
    assign _7938 = _63[6:6];
    assign _7935 = _499 - _7918;
    assign _7936 = { gnd,
                     _7935 };
    assign _7937 = _7936 < _7921;
    assign _7948 = _7937 ? _7947 : _7938;
    assign _7931 = _7466[7:7];
    assign _7930 = _7466[6:6];
    assign _7929 = _7466[5:5];
    assign _7928 = _7466[4:4];
    assign _7927 = _7466[3:3];
    assign _7926 = _7466[2:2];
    assign _7925 = _7466[1:1];
    assign _7924 = _7466[0:0];
    always @* begin
        case (_7919)
        0:
            _7932 <= _7924;
        1:
            _7932 <= _7925;
        2:
            _7932 <= _7926;
        3:
            _7932 <= _7927;
        4:
            _7932 <= _7928;
        5:
            _7932 <= _7929;
        6:
            _7932 <= _7930;
        default:
            _7932 <= _7931;
        endcase
    end
    assign _7923 = _63[7:7];
    assign _7921 = cfg_t3_out_cfg[7:4];
    assign _849 = 8'b00010000;
    assign _2051 = _464[7:0];
    assign _2045 = 7'b1010010;
    assign _2046 = _434 == _2045;
    assign _2044 = _428 & _432;
    assign _2047 = _2044 & _2046;
    assign _2050 = _2047 & _2049;
    assign _2052 = _2050 ? _2051 : cfg_t3_out_cfg;
    assign _44 = _2052;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_out_cfg <= _849;
        else
            cfg_t3_out_cfg <= _44;
    end
    assign _7918 = cfg_t3_out_cfg[2:0];
    assign _7919 = _497 - _7918;
    assign _7920 = { gnd,
                     _7919 };
    assign _7922 = _7920 < _7921;
    assign _7933 = _7922 ? _7932 : _7923;
    assign _8039 = { _7933,
                     _7948,
                     _7963,
                     _7978,
                     _7993,
                     _8008,
                     _8023,
                     _8038 };
    assign _7912 = _7630[7:7];
    assign _7911 = _7630[6:6];
    assign _7910 = _7630[5:5];
    assign _7909 = _7630[4:4];
    assign _7908 = _7630[3:3];
    assign _7907 = _7630[2:2];
    assign _7906 = _7630[1:1];
    assign _7905 = _7630[0:0];
    always @* begin
        case (_7901)
        0:
            _7913 <= _7905;
        1:
            _7913 <= _7906;
        2:
            _7913 <= _7907;
        3:
            _7913 <= _7908;
        4:
            _7913 <= _7909;
        5:
            _7913 <= _7910;
        6:
            _7913 <= _7911;
        default:
            _7913 <= _7912;
        endcase
    end
    assign _7904 = _63[0:0];
    assign _7901 = _511 - _7794;
    assign _7902 = { gnd,
                     _7901 };
    assign _7903 = _7902 < _7797;
    assign _7914 = _7903 ? _7913 : _7904;
    assign _7897 = _7630[7:7];
    assign _7896 = _7630[6:6];
    assign _7895 = _7630[5:5];
    assign _7894 = _7630[4:4];
    assign _7893 = _7630[3:3];
    assign _7892 = _7630[2:2];
    assign _7891 = _7630[1:1];
    assign _7890 = _7630[0:0];
    always @* begin
        case (_7886)
        0:
            _7898 <= _7890;
        1:
            _7898 <= _7891;
        2:
            _7898 <= _7892;
        3:
            _7898 <= _7893;
        4:
            _7898 <= _7894;
        5:
            _7898 <= _7895;
        6:
            _7898 <= _7896;
        default:
            _7898 <= _7897;
        endcase
    end
    assign _7889 = _63[1:1];
    assign _7886 = _509 - _7794;
    assign _7887 = { gnd,
                     _7886 };
    assign _7888 = _7887 < _7797;
    assign _7899 = _7888 ? _7898 : _7889;
    assign _7882 = _7630[7:7];
    assign _7881 = _7630[6:6];
    assign _7880 = _7630[5:5];
    assign _7879 = _7630[4:4];
    assign _7878 = _7630[3:3];
    assign _7877 = _7630[2:2];
    assign _7876 = _7630[1:1];
    assign _7875 = _7630[0:0];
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
    assign _7874 = _63[2:2];
    assign _7871 = _507 - _7794;
    assign _7872 = { gnd,
                     _7871 };
    assign _7873 = _7872 < _7797;
    assign _7884 = _7873 ? _7883 : _7874;
    assign _7867 = _7630[7:7];
    assign _7866 = _7630[6:6];
    assign _7865 = _7630[5:5];
    assign _7864 = _7630[4:4];
    assign _7863 = _7630[3:3];
    assign _7862 = _7630[2:2];
    assign _7861 = _7630[1:1];
    assign _7860 = _7630[0:0];
    always @* begin
        case (_7856)
        0:
            _7868 <= _7860;
        1:
            _7868 <= _7861;
        2:
            _7868 <= _7862;
        3:
            _7868 <= _7863;
        4:
            _7868 <= _7864;
        5:
            _7868 <= _7865;
        6:
            _7868 <= _7866;
        default:
            _7868 <= _7867;
        endcase
    end
    assign _7859 = _63[3:3];
    assign _7856 = _505 - _7794;
    assign _7857 = { gnd,
                     _7856 };
    assign _7858 = _7857 < _7797;
    assign _7869 = _7858 ? _7868 : _7859;
    assign _7852 = _7630[7:7];
    assign _7851 = _7630[6:6];
    assign _7850 = _7630[5:5];
    assign _7849 = _7630[4:4];
    assign _7848 = _7630[3:3];
    assign _7847 = _7630[2:2];
    assign _7846 = _7630[1:1];
    assign _7845 = _7630[0:0];
    always @* begin
        case (_7841)
        0:
            _7853 <= _7845;
        1:
            _7853 <= _7846;
        2:
            _7853 <= _7847;
        3:
            _7853 <= _7848;
        4:
            _7853 <= _7849;
        5:
            _7853 <= _7850;
        6:
            _7853 <= _7851;
        default:
            _7853 <= _7852;
        endcase
    end
    assign _7844 = _63[4:4];
    assign _7841 = _503 - _7794;
    assign _7842 = { gnd,
                     _7841 };
    assign _7843 = _7842 < _7797;
    assign _7854 = _7843 ? _7853 : _7844;
    assign _7837 = _7630[7:7];
    assign _7836 = _7630[6:6];
    assign _7835 = _7630[5:5];
    assign _7834 = _7630[4:4];
    assign _7833 = _7630[3:3];
    assign _7832 = _7630[2:2];
    assign _7831 = _7630[1:1];
    assign _7830 = _7630[0:0];
    always @* begin
        case (_7826)
        0:
            _7838 <= _7830;
        1:
            _7838 <= _7831;
        2:
            _7838 <= _7832;
        3:
            _7838 <= _7833;
        4:
            _7838 <= _7834;
        5:
            _7838 <= _7835;
        6:
            _7838 <= _7836;
        default:
            _7838 <= _7837;
        endcase
    end
    assign _7829 = _63[5:5];
    assign _7826 = _501 - _7794;
    assign _7827 = { gnd,
                     _7826 };
    assign _7828 = _7827 < _7797;
    assign _7839 = _7828 ? _7838 : _7829;
    assign _7822 = _7630[7:7];
    assign _7821 = _7630[6:6];
    assign _7820 = _7630[5:5];
    assign _7819 = _7630[4:4];
    assign _7818 = _7630[3:3];
    assign _7817 = _7630[2:2];
    assign _7816 = _7630[1:1];
    assign _7815 = _7630[0:0];
    always @* begin
        case (_7811)
        0:
            _7823 <= _7815;
        1:
            _7823 <= _7816;
        2:
            _7823 <= _7817;
        3:
            _7823 <= _7818;
        4:
            _7823 <= _7819;
        5:
            _7823 <= _7820;
        6:
            _7823 <= _7821;
        default:
            _7823 <= _7822;
        endcase
    end
    assign _7814 = _63[6:6];
    assign _7811 = _499 - _7794;
    assign _7812 = { gnd,
                     _7811 };
    assign _7813 = _7812 < _7797;
    assign _7824 = _7813 ? _7823 : _7814;
    assign _7807 = _7630[7:7];
    assign _7806 = _7630[6:6];
    assign _7805 = _7630[5:5];
    assign _7804 = _7630[4:4];
    assign _7803 = _7630[3:3];
    assign _7802 = _7630[2:2];
    assign _7801 = _7630[1:1];
    assign _7800 = _7630[0:0];
    always @* begin
        case (_7795)
        0:
            _7808 <= _7800;
        1:
            _7808 <= _7801;
        2:
            _7808 <= _7802;
        3:
            _7808 <= _7803;
        4:
            _7808 <= _7804;
        5:
            _7808 <= _7805;
        6:
            _7808 <= _7806;
        default:
            _7808 <= _7807;
        endcase
    end
    assign _7799 = _63[7:7];
    assign _7797 = cfg_t3_set_cfg[7:4];
    assign _2058 = _464[7:0];
    assign _2054 = 7'b1010011;
    assign _2055 = _434 == _2054;
    assign _2053 = _428 & _432;
    assign _2056 = _2053 & _2055;
    assign _2057 = _2056 & _2049;
    assign _2059 = _2057 ? _2058 : cfg_t3_set_cfg;
    assign _45 = _2059;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_set_cfg <= _849;
        else
            cfg_t3_set_cfg <= _45;
    end
    assign _7794 = cfg_t3_set_cfg[2:0];
    assign _7795 = _497 - _7794;
    assign _7796 = { gnd,
                     _7795 };
    assign _7798 = _7796 < _7797;
    assign _7809 = _7798 ? _7808 : _7799;
    assign _7915 = { _7809,
                     _7824,
                     _7839,
                     _7854,
                     _7869,
                     _7884,
                     _7899,
                     _7914 };
    assign _4396 = _4269[7:7];
    assign _4395 = _4269[6:6];
    assign _4394 = _4269[5:5];
    assign _4393 = _4269[4:4];
    assign _4392 = _4269[3:3];
    assign _4391 = _4269[2:2];
    assign _4390 = _4269[1:1];
    assign _4389 = _4269[0:0];
    always @* begin
        case (_4383)
        0:
            _4397 <= _4389;
        1:
            _4397 <= _4390;
        2:
            _4397 <= _4391;
        3:
            _4397 <= _4392;
        4:
            _4397 <= _4393;
        5:
            _4397 <= _4394;
        6:
            _4397 <= _4395;
        default:
            _4397 <= _4396;
        endcase
    end
    assign _4388 = _4249[0:0];
    assign _4386 = { _8561,
                     _3669 };
    assign _4383 = _511 - _3665;
    assign _4384 = { gnd,
                     _4383 };
    assign _4387 = _4384 < _4386;
    assign _4398 = _4387 ? _4397 : _4388;
    assign _4379 = _4269[7:7];
    assign _4378 = _4269[6:6];
    assign _4377 = _4269[5:5];
    assign _4376 = _4269[4:4];
    assign _4375 = _4269[3:3];
    assign _4374 = _4269[2:2];
    assign _4373 = _4269[1:1];
    assign _4372 = _4269[0:0];
    always @* begin
        case (_4366)
        0:
            _4380 <= _4372;
        1:
            _4380 <= _4373;
        2:
            _4380 <= _4374;
        3:
            _4380 <= _4375;
        4:
            _4380 <= _4376;
        5:
            _4380 <= _4377;
        6:
            _4380 <= _4378;
        default:
            _4380 <= _4379;
        endcase
    end
    assign _4371 = _4249[1:1];
    assign _4369 = { _8561,
                     _3669 };
    assign _4366 = _509 - _3665;
    assign _4367 = { gnd,
                     _4366 };
    assign _4370 = _4367 < _4369;
    assign _4381 = _4370 ? _4380 : _4371;
    assign _4362 = _4269[7:7];
    assign _4361 = _4269[6:6];
    assign _4360 = _4269[5:5];
    assign _4359 = _4269[4:4];
    assign _4358 = _4269[3:3];
    assign _4357 = _4269[2:2];
    assign _4356 = _4269[1:1];
    assign _4355 = _4269[0:0];
    always @* begin
        case (_4349)
        0:
            _4363 <= _4355;
        1:
            _4363 <= _4356;
        2:
            _4363 <= _4357;
        3:
            _4363 <= _4358;
        4:
            _4363 <= _4359;
        5:
            _4363 <= _4360;
        6:
            _4363 <= _4361;
        default:
            _4363 <= _4362;
        endcase
    end
    assign _4354 = _4249[2:2];
    assign _4352 = { _8561,
                     _3669 };
    assign _4349 = _507 - _3665;
    assign _4350 = { gnd,
                     _4349 };
    assign _4353 = _4350 < _4352;
    assign _4364 = _4353 ? _4363 : _4354;
    assign _4345 = _4269[7:7];
    assign _4344 = _4269[6:6];
    assign _4343 = _4269[5:5];
    assign _4342 = _4269[4:4];
    assign _4341 = _4269[3:3];
    assign _4340 = _4269[2:2];
    assign _4339 = _4269[1:1];
    assign _4338 = _4269[0:0];
    always @* begin
        case (_4332)
        0:
            _4346 <= _4338;
        1:
            _4346 <= _4339;
        2:
            _4346 <= _4340;
        3:
            _4346 <= _4341;
        4:
            _4346 <= _4342;
        5:
            _4346 <= _4343;
        6:
            _4346 <= _4344;
        default:
            _4346 <= _4345;
        endcase
    end
    assign _4337 = _4249[3:3];
    assign _4335 = { _8561,
                     _3669 };
    assign _4332 = _505 - _3665;
    assign _4333 = { gnd,
                     _4332 };
    assign _4336 = _4333 < _4335;
    assign _4347 = _4336 ? _4346 : _4337;
    assign _4328 = _4269[7:7];
    assign _4327 = _4269[6:6];
    assign _4326 = _4269[5:5];
    assign _4325 = _4269[4:4];
    assign _4324 = _4269[3:3];
    assign _4323 = _4269[2:2];
    assign _4322 = _4269[1:1];
    assign _4321 = _4269[0:0];
    always @* begin
        case (_4315)
        0:
            _4329 <= _4321;
        1:
            _4329 <= _4322;
        2:
            _4329 <= _4323;
        3:
            _4329 <= _4324;
        4:
            _4329 <= _4325;
        5:
            _4329 <= _4326;
        6:
            _4329 <= _4327;
        default:
            _4329 <= _4328;
        endcase
    end
    assign _4320 = _4249[4:4];
    assign _4318 = { _8561,
                     _3669 };
    assign _4315 = _503 - _3665;
    assign _4316 = { gnd,
                     _4315 };
    assign _4319 = _4316 < _4318;
    assign _4330 = _4319 ? _4329 : _4320;
    assign _4311 = _4269[7:7];
    assign _4310 = _4269[6:6];
    assign _4309 = _4269[5:5];
    assign _4308 = _4269[4:4];
    assign _4307 = _4269[3:3];
    assign _4306 = _4269[2:2];
    assign _4305 = _4269[1:1];
    assign _4304 = _4269[0:0];
    always @* begin
        case (_4298)
        0:
            _4312 <= _4304;
        1:
            _4312 <= _4305;
        2:
            _4312 <= _4306;
        3:
            _4312 <= _4307;
        4:
            _4312 <= _4308;
        5:
            _4312 <= _4309;
        6:
            _4312 <= _4310;
        default:
            _4312 <= _4311;
        endcase
    end
    assign _4303 = _4249[5:5];
    assign _4301 = { _8561,
                     _3669 };
    assign _4298 = _501 - _3665;
    assign _4299 = { gnd,
                     _4298 };
    assign _4302 = _4299 < _4301;
    assign _4313 = _4302 ? _4312 : _4303;
    assign _4294 = _4269[7:7];
    assign _4293 = _4269[6:6];
    assign _4292 = _4269[5:5];
    assign _4291 = _4269[4:4];
    assign _4290 = _4269[3:3];
    assign _4289 = _4269[2:2];
    assign _4288 = _4269[1:1];
    assign _4287 = _4269[0:0];
    always @* begin
        case (_4281)
        0:
            _4295 <= _4287;
        1:
            _4295 <= _4288;
        2:
            _4295 <= _4289;
        3:
            _4295 <= _4290;
        4:
            _4295 <= _4291;
        5:
            _4295 <= _4292;
        6:
            _4295 <= _4293;
        default:
            _4295 <= _4294;
        endcase
    end
    assign _4286 = _4249[6:6];
    assign _4284 = { _8561,
                     _3669 };
    assign _4281 = _499 - _3665;
    assign _4282 = { gnd,
                     _4281 };
    assign _4285 = _4282 < _4284;
    assign _4296 = _4285 ? _4295 : _4286;
    assign _4277 = _4269[7:7];
    assign _4276 = _4269[6:6];
    assign _4275 = _4269[5:5];
    assign _4274 = _4269[4:4];
    assign _4273 = _4269[3:3];
    assign _4272 = _4269[2:2];
    assign _4271 = _4269[1:1];
    assign _4264 = _4262[3:2];
    assign _4265 = { _8561,
                     _4264 };
    assign _4260 = _4258[3:1];
    assign _4261 = { _1164,
                     _4260 };
    assign _4257 = _4254[0:0];
    assign _4262 = _4257 ? _4261 : _4258;
    assign _4256 = _4254[1:1];
    assign _4266 = _4256 ? _4265 : _4262;
    assign _4253 = { gnd,
                     _3669 };
    assign _4254 = _503 - _4253;
    assign _4255 = _4254[2:2];
    assign _4268 = _4255 ? _1124 : _4266;
    assign _4269 = { _1124,
                     _4268 };
    assign _4270 = _4269[0:0];
    always @* begin
        case (_3666)
        0:
            _4278 <= _4270;
        1:
            _4278 <= _4271;
        2:
            _4278 <= _4272;
        3:
            _4278 <= _4273;
        4:
            _4278 <= _4274;
        5:
            _4278 <= _4275;
        6:
            _4278 <= _4276;
        default:
            _4278 <= _4277;
        endcase
    end
    assign _4245 = _4125[7:7];
    assign _4244 = _4125[6:6];
    assign _4243 = _4125[5:5];
    assign _4242 = _4125[4:4];
    assign _4241 = _4125[3:3];
    assign _4240 = _4125[2:2];
    assign _4239 = _4125[1:1];
    assign _4238 = _4125[0:0];
    always @* begin
        case (_4234)
        0:
            _4246 <= _4238;
        1:
            _4246 <= _4239;
        2:
            _4246 <= _4240;
        3:
            _4246 <= _4241;
        4:
            _4246 <= _4242;
        5:
            _4246 <= _4243;
        6:
            _4246 <= _4244;
        default:
            _4246 <= _4245;
        endcase
    end
    assign _4237 = _62[0:0];
    assign _4234 = _511 - _3911;
    assign _4235 = { _8561,
                     _4234 };
    assign _4236 = _4235 < _3744;
    assign _4247 = _4236 ? _4246 : _4237;
    assign _4229 = _4125[7:7];
    assign _4228 = _4125[6:6];
    assign _4227 = _4125[5:5];
    assign _4226 = _4125[4:4];
    assign _4225 = _4125[3:3];
    assign _4224 = _4125[2:2];
    assign _4223 = _4125[1:1];
    assign _4222 = _4125[0:0];
    always @* begin
        case (_4218)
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
    assign _4221 = _62[1:1];
    assign _4218 = _509 - _3911;
    assign _4219 = { _8561,
                     _4218 };
    assign _4220 = _4219 < _3744;
    assign _4231 = _4220 ? _4230 : _4221;
    assign _4213 = _4125[7:7];
    assign _4212 = _4125[6:6];
    assign _4211 = _4125[5:5];
    assign _4210 = _4125[4:4];
    assign _4209 = _4125[3:3];
    assign _4208 = _4125[2:2];
    assign _4207 = _4125[1:1];
    assign _4206 = _4125[0:0];
    always @* begin
        case (_4202)
        0:
            _4214 <= _4206;
        1:
            _4214 <= _4207;
        2:
            _4214 <= _4208;
        3:
            _4214 <= _4209;
        4:
            _4214 <= _4210;
        5:
            _4214 <= _4211;
        6:
            _4214 <= _4212;
        default:
            _4214 <= _4213;
        endcase
    end
    assign _4205 = _62[2:2];
    assign _4202 = _507 - _3911;
    assign _4203 = { _8561,
                     _4202 };
    assign _4204 = _4203 < _3744;
    assign _4215 = _4204 ? _4214 : _4205;
    assign _4197 = _4125[7:7];
    assign _4196 = _4125[6:6];
    assign _4195 = _4125[5:5];
    assign _4194 = _4125[4:4];
    assign _4193 = _4125[3:3];
    assign _4192 = _4125[2:2];
    assign _4191 = _4125[1:1];
    assign _4190 = _4125[0:0];
    always @* begin
        case (_4186)
        0:
            _4198 <= _4190;
        1:
            _4198 <= _4191;
        2:
            _4198 <= _4192;
        3:
            _4198 <= _4193;
        4:
            _4198 <= _4194;
        5:
            _4198 <= _4195;
        6:
            _4198 <= _4196;
        default:
            _4198 <= _4197;
        endcase
    end
    assign _4189 = _62[3:3];
    assign _4186 = _505 - _3911;
    assign _4187 = { _8561,
                     _4186 };
    assign _4188 = _4187 < _3744;
    assign _4199 = _4188 ? _4198 : _4189;
    assign _4181 = _4125[7:7];
    assign _4180 = _4125[6:6];
    assign _4179 = _4125[5:5];
    assign _4178 = _4125[4:4];
    assign _4177 = _4125[3:3];
    assign _4176 = _4125[2:2];
    assign _4175 = _4125[1:1];
    assign _4174 = _4125[0:0];
    always @* begin
        case (_4170)
        0:
            _4182 <= _4174;
        1:
            _4182 <= _4175;
        2:
            _4182 <= _4176;
        3:
            _4182 <= _4177;
        4:
            _4182 <= _4178;
        5:
            _4182 <= _4179;
        6:
            _4182 <= _4180;
        default:
            _4182 <= _4181;
        endcase
    end
    assign _4173 = _62[4:4];
    assign _4170 = _503 - _3911;
    assign _4171 = { _8561,
                     _4170 };
    assign _4172 = _4171 < _3744;
    assign _4183 = _4172 ? _4182 : _4173;
    assign _4165 = _4125[7:7];
    assign _4164 = _4125[6:6];
    assign _4163 = _4125[5:5];
    assign _4162 = _4125[4:4];
    assign _4161 = _4125[3:3];
    assign _4160 = _4125[2:2];
    assign _4159 = _4125[1:1];
    assign _4158 = _4125[0:0];
    always @* begin
        case (_4154)
        0:
            _4166 <= _4158;
        1:
            _4166 <= _4159;
        2:
            _4166 <= _4160;
        3:
            _4166 <= _4161;
        4:
            _4166 <= _4162;
        5:
            _4166 <= _4163;
        6:
            _4166 <= _4164;
        default:
            _4166 <= _4165;
        endcase
    end
    assign _4157 = _62[5:5];
    assign _4154 = _501 - _3911;
    assign _4155 = { _8561,
                     _4154 };
    assign _4156 = _4155 < _3744;
    assign _4167 = _4156 ? _4166 : _4157;
    assign _4149 = _4125[7:7];
    assign _4148 = _4125[6:6];
    assign _4147 = _4125[5:5];
    assign _4146 = _4125[4:4];
    assign _4145 = _4125[3:3];
    assign _4144 = _4125[2:2];
    assign _4143 = _4125[1:1];
    assign _4142 = _4125[0:0];
    always @* begin
        case (_4138)
        0:
            _4150 <= _4142;
        1:
            _4150 <= _4143;
        2:
            _4150 <= _4144;
        3:
            _4150 <= _4145;
        4:
            _4150 <= _4146;
        5:
            _4150 <= _4147;
        6:
            _4150 <= _4148;
        default:
            _4150 <= _4149;
        endcase
    end
    assign _4141 = _62[6:6];
    assign _4138 = _499 - _3911;
    assign _4139 = { _8561,
                     _4138 };
    assign _4140 = _4139 < _3744;
    assign _4151 = _4140 ? _4150 : _4141;
    assign _4133 = _4125[7:7];
    assign _4132 = _4125[6:6];
    assign _4131 = _4125[5:5];
    assign _4130 = _4125[4:4];
    assign _4129 = _4125[3:3];
    assign _4128 = _4125[2:2];
    assign _4127 = _4125[1:1];
    assign _4126 = _4125[0:0];
    always @* begin
        case (_4063)
        0:
            _4134 <= _4126;
        1:
            _4134 <= _4127;
        2:
            _4134 <= _4128;
        3:
            _4134 <= _4129;
        4:
            _4134 <= _4130;
        5:
            _4134 <= _4131;
        6:
            _4134 <= _4132;
        default:
            _4134 <= _4133;
        endcase
    end
    assign _4066 = _62[7:7];
    assign _4063 = _497 - _3911;
    assign _4064 = { _8561,
                     _4063 };
    assign _4065 = _4064 < _3744;
    assign _4135 = _4065 ? _4134 : _4066;
    assign _4248 = { _4135,
                     _4151,
                     _4167,
                     _4183,
                     _4199,
                     _4215,
                     _4231,
                     _4247 };
    assign _4056 = _3943[7:7];
    assign _4055 = _3943[6:6];
    assign _4054 = _3943[5:5];
    assign _4053 = _3943[4:4];
    assign _4052 = _3943[3:3];
    assign _4051 = _3943[2:2];
    assign _4050 = _3943[1:1];
    assign _4049 = _3943[0:0];
    always @* begin
        case (_4045)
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
    assign _4048 = _62[0:0];
    assign _4045 = _511 - _3911;
    assign _4046 = { gnd,
                     _4045 };
    assign _4047 = _4046 < _3914;
    assign _4058 = _4047 ? _4057 : _4048;
    assign _4041 = _3943[7:7];
    assign _4040 = _3943[6:6];
    assign _4039 = _3943[5:5];
    assign _4038 = _3943[4:4];
    assign _4037 = _3943[3:3];
    assign _4036 = _3943[2:2];
    assign _4035 = _3943[1:1];
    assign _4034 = _3943[0:0];
    always @* begin
        case (_4030)
        0:
            _4042 <= _4034;
        1:
            _4042 <= _4035;
        2:
            _4042 <= _4036;
        3:
            _4042 <= _4037;
        4:
            _4042 <= _4038;
        5:
            _4042 <= _4039;
        6:
            _4042 <= _4040;
        default:
            _4042 <= _4041;
        endcase
    end
    assign _4033 = _62[1:1];
    assign _4030 = _509 - _3911;
    assign _4031 = { gnd,
                     _4030 };
    assign _4032 = _4031 < _3914;
    assign _4043 = _4032 ? _4042 : _4033;
    assign _4026 = _3943[7:7];
    assign _4025 = _3943[6:6];
    assign _4024 = _3943[5:5];
    assign _4023 = _3943[4:4];
    assign _4022 = _3943[3:3];
    assign _4021 = _3943[2:2];
    assign _4020 = _3943[1:1];
    assign _4019 = _3943[0:0];
    always @* begin
        case (_4015)
        0:
            _4027 <= _4019;
        1:
            _4027 <= _4020;
        2:
            _4027 <= _4021;
        3:
            _4027 <= _4022;
        4:
            _4027 <= _4023;
        5:
            _4027 <= _4024;
        6:
            _4027 <= _4025;
        default:
            _4027 <= _4026;
        endcase
    end
    assign _4018 = _62[2:2];
    assign _4015 = _507 - _3911;
    assign _4016 = { gnd,
                     _4015 };
    assign _4017 = _4016 < _3914;
    assign _4028 = _4017 ? _4027 : _4018;
    assign _4011 = _3943[7:7];
    assign _4010 = _3943[6:6];
    assign _4009 = _3943[5:5];
    assign _4008 = _3943[4:4];
    assign _4007 = _3943[3:3];
    assign _4006 = _3943[2:2];
    assign _4005 = _3943[1:1];
    assign _4004 = _3943[0:0];
    always @* begin
        case (_4000)
        0:
            _4012 <= _4004;
        1:
            _4012 <= _4005;
        2:
            _4012 <= _4006;
        3:
            _4012 <= _4007;
        4:
            _4012 <= _4008;
        5:
            _4012 <= _4009;
        6:
            _4012 <= _4010;
        default:
            _4012 <= _4011;
        endcase
    end
    assign _4003 = _62[3:3];
    assign _4000 = _505 - _3911;
    assign _4001 = { gnd,
                     _4000 };
    assign _4002 = _4001 < _3914;
    assign _4013 = _4002 ? _4012 : _4003;
    assign _3996 = _3943[7:7];
    assign _3995 = _3943[6:6];
    assign _3994 = _3943[5:5];
    assign _3993 = _3943[4:4];
    assign _3992 = _3943[3:3];
    assign _3991 = _3943[2:2];
    assign _3990 = _3943[1:1];
    assign _3989 = _3943[0:0];
    always @* begin
        case (_3985)
        0:
            _3997 <= _3989;
        1:
            _3997 <= _3990;
        2:
            _3997 <= _3991;
        3:
            _3997 <= _3992;
        4:
            _3997 <= _3993;
        5:
            _3997 <= _3994;
        6:
            _3997 <= _3995;
        default:
            _3997 <= _3996;
        endcase
    end
    assign _3988 = _62[4:4];
    assign _3985 = _503 - _3911;
    assign _3986 = { gnd,
                     _3985 };
    assign _3987 = _3986 < _3914;
    assign _3998 = _3987 ? _3997 : _3988;
    assign _3981 = _3943[7:7];
    assign _3980 = _3943[6:6];
    assign _3979 = _3943[5:5];
    assign _3978 = _3943[4:4];
    assign _3977 = _3943[3:3];
    assign _3976 = _3943[2:2];
    assign _3975 = _3943[1:1];
    assign _3974 = _3943[0:0];
    always @* begin
        case (_3970)
        0:
            _3982 <= _3974;
        1:
            _3982 <= _3975;
        2:
            _3982 <= _3976;
        3:
            _3982 <= _3977;
        4:
            _3982 <= _3978;
        5:
            _3982 <= _3979;
        6:
            _3982 <= _3980;
        default:
            _3982 <= _3981;
        endcase
    end
    assign _3973 = _62[5:5];
    assign _3970 = _501 - _3911;
    assign _3971 = { gnd,
                     _3970 };
    assign _3972 = _3971 < _3914;
    assign _3983 = _3972 ? _3982 : _3973;
    assign _3966 = _3943[7:7];
    assign _3965 = _3943[6:6];
    assign _3964 = _3943[5:5];
    assign _3963 = _3943[4:4];
    assign _3962 = _3943[3:3];
    assign _3961 = _3943[2:2];
    assign _3960 = _3943[1:1];
    assign _3959 = _3943[0:0];
    always @* begin
        case (_3955)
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
    assign _3958 = _62[6:6];
    assign _3955 = _499 - _3911;
    assign _3956 = { gnd,
                     _3955 };
    assign _3957 = _3956 < _3914;
    assign _3968 = _3957 ? _3967 : _3958;
    assign _3951 = _3943[7:7];
    assign _3950 = _3943[6:6];
    assign _3949 = _3943[5:5];
    assign _3948 = _3943[4:4];
    assign _3947 = _3943[3:3];
    assign _3946 = _3943[2:2];
    assign _3945 = _3943[1:1];
    assign _3944 = _3943[0:0];
    always @* begin
        case (_3912)
        0:
            _3952 <= _3944;
        1:
            _3952 <= _3945;
        2:
            _3952 <= _3946;
        3:
            _3952 <= _3947;
        4:
            _3952 <= _3948;
        5:
            _3952 <= _3949;
        6:
            _3952 <= _3950;
        default:
            _3952 <= _3951;
        endcase
    end
    assign _3916 = _62[7:7];
    assign _3914 = cfg_t2_out_cfg[7:4];
    assign _2067 = _464[7:0];
    assign _2061 = 7'b1000010;
    assign _2062 = _434 == _2061;
    assign _2060 = _428 & _432;
    assign _2063 = _2060 & _2062;
    assign _2066 = _2063 & _2065;
    assign _2068 = _2066 ? _2067 : cfg_t2_out_cfg;
    assign _46 = _2068;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_out_cfg <= _849;
        else
            cfg_t2_out_cfg <= _46;
    end
    assign _3911 = cfg_t2_out_cfg[2:0];
    assign _3912 = _497 - _3911;
    assign _3913 = { gnd,
                     _3912 };
    assign _3915 = _3913 < _3914;
    assign _3953 = _3915 ? _3952 : _3916;
    assign _4059 = { _3953,
                     _3968,
                     _3983,
                     _3998,
                     _4013,
                     _4028,
                     _4043,
                     _4058 };
    assign _3905 = _3792[7:7];
    assign _3904 = _3792[6:6];
    assign _3903 = _3792[5:5];
    assign _3902 = _3792[4:4];
    assign _3901 = _3792[3:3];
    assign _3900 = _3792[2:2];
    assign _3899 = _3792[1:1];
    assign _3898 = _3792[0:0];
    always @* begin
        case (_3894)
        0:
            _3906 <= _3898;
        1:
            _3906 <= _3899;
        2:
            _3906 <= _3900;
        3:
            _3906 <= _3901;
        4:
            _3906 <= _3902;
        5:
            _3906 <= _3903;
        6:
            _3906 <= _3904;
        default:
            _3906 <= _3905;
        endcase
    end
    assign _3897 = _62[0:0];
    assign _3894 = _511 - _3784;
    assign _3895 = { gnd,
                     _3894 };
    assign _3896 = _3895 < _3787;
    assign _3907 = _3896 ? _3906 : _3897;
    assign _3890 = _3792[7:7];
    assign _3889 = _3792[6:6];
    assign _3888 = _3792[5:5];
    assign _3887 = _3792[4:4];
    assign _3886 = _3792[3:3];
    assign _3885 = _3792[2:2];
    assign _3884 = _3792[1:1];
    assign _3883 = _3792[0:0];
    always @* begin
        case (_3879)
        0:
            _3891 <= _3883;
        1:
            _3891 <= _3884;
        2:
            _3891 <= _3885;
        3:
            _3891 <= _3886;
        4:
            _3891 <= _3887;
        5:
            _3891 <= _3888;
        6:
            _3891 <= _3889;
        default:
            _3891 <= _3890;
        endcase
    end
    assign _3882 = _62[1:1];
    assign _3879 = _509 - _3784;
    assign _3880 = { gnd,
                     _3879 };
    assign _3881 = _3880 < _3787;
    assign _3892 = _3881 ? _3891 : _3882;
    assign _3875 = _3792[7:7];
    assign _3874 = _3792[6:6];
    assign _3873 = _3792[5:5];
    assign _3872 = _3792[4:4];
    assign _3871 = _3792[3:3];
    assign _3870 = _3792[2:2];
    assign _3869 = _3792[1:1];
    assign _3868 = _3792[0:0];
    always @* begin
        case (_3864)
        0:
            _3876 <= _3868;
        1:
            _3876 <= _3869;
        2:
            _3876 <= _3870;
        3:
            _3876 <= _3871;
        4:
            _3876 <= _3872;
        5:
            _3876 <= _3873;
        6:
            _3876 <= _3874;
        default:
            _3876 <= _3875;
        endcase
    end
    assign _3867 = _62[2:2];
    assign _3864 = _507 - _3784;
    assign _3865 = { gnd,
                     _3864 };
    assign _3866 = _3865 < _3787;
    assign _3877 = _3866 ? _3876 : _3867;
    assign _3860 = _3792[7:7];
    assign _3859 = _3792[6:6];
    assign _3858 = _3792[5:5];
    assign _3857 = _3792[4:4];
    assign _3856 = _3792[3:3];
    assign _3855 = _3792[2:2];
    assign _3854 = _3792[1:1];
    assign _3853 = _3792[0:0];
    always @* begin
        case (_3849)
        0:
            _3861 <= _3853;
        1:
            _3861 <= _3854;
        2:
            _3861 <= _3855;
        3:
            _3861 <= _3856;
        4:
            _3861 <= _3857;
        5:
            _3861 <= _3858;
        6:
            _3861 <= _3859;
        default:
            _3861 <= _3860;
        endcase
    end
    assign _3852 = _62[3:3];
    assign _3849 = _505 - _3784;
    assign _3850 = { gnd,
                     _3849 };
    assign _3851 = _3850 < _3787;
    assign _3862 = _3851 ? _3861 : _3852;
    assign _3845 = _3792[7:7];
    assign _3844 = _3792[6:6];
    assign _3843 = _3792[5:5];
    assign _3842 = _3792[4:4];
    assign _3841 = _3792[3:3];
    assign _3840 = _3792[2:2];
    assign _3839 = _3792[1:1];
    assign _3838 = _3792[0:0];
    always @* begin
        case (_3834)
        0:
            _3846 <= _3838;
        1:
            _3846 <= _3839;
        2:
            _3846 <= _3840;
        3:
            _3846 <= _3841;
        4:
            _3846 <= _3842;
        5:
            _3846 <= _3843;
        6:
            _3846 <= _3844;
        default:
            _3846 <= _3845;
        endcase
    end
    assign _3837 = _62[4:4];
    assign _3834 = _503 - _3784;
    assign _3835 = { gnd,
                     _3834 };
    assign _3836 = _3835 < _3787;
    assign _3847 = _3836 ? _3846 : _3837;
    assign _3830 = _3792[7:7];
    assign _3829 = _3792[6:6];
    assign _3828 = _3792[5:5];
    assign _3827 = _3792[4:4];
    assign _3826 = _3792[3:3];
    assign _3825 = _3792[2:2];
    assign _3824 = _3792[1:1];
    assign _3823 = _3792[0:0];
    always @* begin
        case (_3819)
        0:
            _3831 <= _3823;
        1:
            _3831 <= _3824;
        2:
            _3831 <= _3825;
        3:
            _3831 <= _3826;
        4:
            _3831 <= _3827;
        5:
            _3831 <= _3828;
        6:
            _3831 <= _3829;
        default:
            _3831 <= _3830;
        endcase
    end
    assign _3822 = _62[5:5];
    assign _3819 = _501 - _3784;
    assign _3820 = { gnd,
                     _3819 };
    assign _3821 = _3820 < _3787;
    assign _3832 = _3821 ? _3831 : _3822;
    assign _3815 = _3792[7:7];
    assign _3814 = _3792[6:6];
    assign _3813 = _3792[5:5];
    assign _3812 = _3792[4:4];
    assign _3811 = _3792[3:3];
    assign _3810 = _3792[2:2];
    assign _3809 = _3792[1:1];
    assign _3808 = _3792[0:0];
    always @* begin
        case (_3804)
        0:
            _3816 <= _3808;
        1:
            _3816 <= _3809;
        2:
            _3816 <= _3810;
        3:
            _3816 <= _3811;
        4:
            _3816 <= _3812;
        5:
            _3816 <= _3813;
        6:
            _3816 <= _3814;
        default:
            _3816 <= _3815;
        endcase
    end
    assign _3807 = _62[6:6];
    assign _3804 = _499 - _3784;
    assign _3805 = { gnd,
                     _3804 };
    assign _3806 = _3805 < _3787;
    assign _3817 = _3806 ? _3816 : _3807;
    assign _3800 = _3792[7:7];
    assign _3799 = _3792[6:6];
    assign _3798 = _3792[5:5];
    assign _3797 = _3792[4:4];
    assign _3796 = _3792[3:3];
    assign _3795 = _3792[2:2];
    assign _3794 = _3792[1:1];
    assign _3793 = _3792[0:0];
    always @* begin
        case (_3785)
        0:
            _3801 <= _3793;
        1:
            _3801 <= _3794;
        2:
            _3801 <= _3795;
        3:
            _3801 <= _3796;
        4:
            _3801 <= _3797;
        5:
            _3801 <= _3798;
        6:
            _3801 <= _3799;
        default:
            _3801 <= _3800;
        endcase
    end
    assign _3789 = _62[7:7];
    assign _3787 = cfg_t2_set_cfg[7:4];
    assign _2074 = _464[7:0];
    assign _2070 = 7'b1000011;
    assign _2071 = _434 == _2070;
    assign _2069 = _428 & _432;
    assign _2072 = _2069 & _2071;
    assign _2073 = _2072 & _2065;
    assign _2075 = _2073 ? _2074 : cfg_t2_set_cfg;
    assign _47 = _2075;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_set_cfg <= _849;
        else
            cfg_t2_set_cfg <= _47;
    end
    assign _3784 = cfg_t2_set_cfg[2:0];
    assign _3785 = _497 - _3784;
    assign _3786 = { gnd,
                     _3785 };
    assign _3788 = _3786 < _3787;
    assign _3802 = _3788 ? _3801 : _3789;
    assign _3908 = { _3802,
                     _3817,
                     _3832,
                     _3847,
                     _3862,
                     _3877,
                     _3892,
                     _3907 };
    assign _3635 = _3508[7:7];
    assign _3634 = _3508[6:6];
    assign _3633 = _3508[5:5];
    assign _3632 = _3508[4:4];
    assign _3631 = _3508[3:3];
    assign _3630 = _3508[2:2];
    assign _3629 = _3508[1:1];
    assign _3628 = _3508[0:0];
    always @* begin
        case (_3622)
        0:
            _3636 <= _3628;
        1:
            _3636 <= _3629;
        2:
            _3636 <= _3630;
        3:
            _3636 <= _3631;
        4:
            _3636 <= _3632;
        5:
            _3636 <= _3633;
        6:
            _3636 <= _3634;
        default:
            _3636 <= _3635;
        endcase
    end
    assign _3627 = _3488[0:0];
    assign _3625 = { _8561,
                     _2908 };
    assign _3622 = _511 - _2904;
    assign _3623 = { gnd,
                     _3622 };
    assign _3626 = _3623 < _3625;
    assign _3637 = _3626 ? _3636 : _3627;
    assign _3618 = _3508[7:7];
    assign _3617 = _3508[6:6];
    assign _3616 = _3508[5:5];
    assign _3615 = _3508[4:4];
    assign _3614 = _3508[3:3];
    assign _3613 = _3508[2:2];
    assign _3612 = _3508[1:1];
    assign _3611 = _3508[0:0];
    always @* begin
        case (_3605)
        0:
            _3619 <= _3611;
        1:
            _3619 <= _3612;
        2:
            _3619 <= _3613;
        3:
            _3619 <= _3614;
        4:
            _3619 <= _3615;
        5:
            _3619 <= _3616;
        6:
            _3619 <= _3617;
        default:
            _3619 <= _3618;
        endcase
    end
    assign _3610 = _3488[1:1];
    assign _3608 = { _8561,
                     _2908 };
    assign _3605 = _509 - _2904;
    assign _3606 = { gnd,
                     _3605 };
    assign _3609 = _3606 < _3608;
    assign _3620 = _3609 ? _3619 : _3610;
    assign _3601 = _3508[7:7];
    assign _3600 = _3508[6:6];
    assign _3599 = _3508[5:5];
    assign _3598 = _3508[4:4];
    assign _3597 = _3508[3:3];
    assign _3596 = _3508[2:2];
    assign _3595 = _3508[1:1];
    assign _3594 = _3508[0:0];
    always @* begin
        case (_3588)
        0:
            _3602 <= _3594;
        1:
            _3602 <= _3595;
        2:
            _3602 <= _3596;
        3:
            _3602 <= _3597;
        4:
            _3602 <= _3598;
        5:
            _3602 <= _3599;
        6:
            _3602 <= _3600;
        default:
            _3602 <= _3601;
        endcase
    end
    assign _3593 = _3488[2:2];
    assign _3591 = { _8561,
                     _2908 };
    assign _3588 = _507 - _2904;
    assign _3589 = { gnd,
                     _3588 };
    assign _3592 = _3589 < _3591;
    assign _3603 = _3592 ? _3602 : _3593;
    assign _3584 = _3508[7:7];
    assign _3583 = _3508[6:6];
    assign _3582 = _3508[5:5];
    assign _3581 = _3508[4:4];
    assign _3580 = _3508[3:3];
    assign _3579 = _3508[2:2];
    assign _3578 = _3508[1:1];
    assign _3577 = _3508[0:0];
    always @* begin
        case (_3571)
        0:
            _3585 <= _3577;
        1:
            _3585 <= _3578;
        2:
            _3585 <= _3579;
        3:
            _3585 <= _3580;
        4:
            _3585 <= _3581;
        5:
            _3585 <= _3582;
        6:
            _3585 <= _3583;
        default:
            _3585 <= _3584;
        endcase
    end
    assign _3576 = _3488[3:3];
    assign _3574 = { _8561,
                     _2908 };
    assign _3571 = _505 - _2904;
    assign _3572 = { gnd,
                     _3571 };
    assign _3575 = _3572 < _3574;
    assign _3586 = _3575 ? _3585 : _3576;
    assign _3567 = _3508[7:7];
    assign _3566 = _3508[6:6];
    assign _3565 = _3508[5:5];
    assign _3564 = _3508[4:4];
    assign _3563 = _3508[3:3];
    assign _3562 = _3508[2:2];
    assign _3561 = _3508[1:1];
    assign _3560 = _3508[0:0];
    always @* begin
        case (_3554)
        0:
            _3568 <= _3560;
        1:
            _3568 <= _3561;
        2:
            _3568 <= _3562;
        3:
            _3568 <= _3563;
        4:
            _3568 <= _3564;
        5:
            _3568 <= _3565;
        6:
            _3568 <= _3566;
        default:
            _3568 <= _3567;
        endcase
    end
    assign _3559 = _3488[4:4];
    assign _3557 = { _8561,
                     _2908 };
    assign _3554 = _503 - _2904;
    assign _3555 = { gnd,
                     _3554 };
    assign _3558 = _3555 < _3557;
    assign _3569 = _3558 ? _3568 : _3559;
    assign _3550 = _3508[7:7];
    assign _3549 = _3508[6:6];
    assign _3548 = _3508[5:5];
    assign _3547 = _3508[4:4];
    assign _3546 = _3508[3:3];
    assign _3545 = _3508[2:2];
    assign _3544 = _3508[1:1];
    assign _3543 = _3508[0:0];
    always @* begin
        case (_3537)
        0:
            _3551 <= _3543;
        1:
            _3551 <= _3544;
        2:
            _3551 <= _3545;
        3:
            _3551 <= _3546;
        4:
            _3551 <= _3547;
        5:
            _3551 <= _3548;
        6:
            _3551 <= _3549;
        default:
            _3551 <= _3550;
        endcase
    end
    assign _3542 = _3488[5:5];
    assign _3540 = { _8561,
                     _2908 };
    assign _3537 = _501 - _2904;
    assign _3538 = { gnd,
                     _3537 };
    assign _3541 = _3538 < _3540;
    assign _3552 = _3541 ? _3551 : _3542;
    assign _3533 = _3508[7:7];
    assign _3532 = _3508[6:6];
    assign _3531 = _3508[5:5];
    assign _3530 = _3508[4:4];
    assign _3529 = _3508[3:3];
    assign _3528 = _3508[2:2];
    assign _3527 = _3508[1:1];
    assign _3526 = _3508[0:0];
    always @* begin
        case (_3520)
        0:
            _3534 <= _3526;
        1:
            _3534 <= _3527;
        2:
            _3534 <= _3528;
        3:
            _3534 <= _3529;
        4:
            _3534 <= _3530;
        5:
            _3534 <= _3531;
        6:
            _3534 <= _3532;
        default:
            _3534 <= _3533;
        endcase
    end
    assign _3525 = _3488[6:6];
    assign _3523 = { _8561,
                     _2908 };
    assign _3520 = _499 - _2904;
    assign _3521 = { gnd,
                     _3520 };
    assign _3524 = _3521 < _3523;
    assign _3535 = _3524 ? _3534 : _3525;
    assign _3516 = _3508[7:7];
    assign _3515 = _3508[6:6];
    assign _3514 = _3508[5:5];
    assign _3513 = _3508[4:4];
    assign _3512 = _3508[3:3];
    assign _3511 = _3508[2:2];
    assign _3510 = _3508[1:1];
    assign _3503 = _3501[3:2];
    assign _3504 = { _8561,
                     _3503 };
    assign _3499 = _3497[3:1];
    assign _3500 = { _1164,
                     _3499 };
    assign _3496 = _3493[0:0];
    assign _3501 = _3496 ? _3500 : _3497;
    assign _3495 = _3493[1:1];
    assign _3505 = _3495 ? _3504 : _3501;
    assign _3492 = { gnd,
                     _2908 };
    assign _3493 = _503 - _3492;
    assign _3494 = _3493[2:2];
    assign _3507 = _3494 ? _1124 : _3505;
    assign _3508 = { _1124,
                     _3507 };
    assign _3509 = _3508[0:0];
    always @* begin
        case (_2905)
        0:
            _3517 <= _3509;
        1:
            _3517 <= _3510;
        2:
            _3517 <= _3511;
        3:
            _3517 <= _3512;
        4:
            _3517 <= _3513;
        5:
            _3517 <= _3514;
        6:
            _3517 <= _3515;
        default:
            _3517 <= _3516;
        endcase
    end
    assign _3484 = _3364[7:7];
    assign _3483 = _3364[6:6];
    assign _3482 = _3364[5:5];
    assign _3481 = _3364[4:4];
    assign _3480 = _3364[3:3];
    assign _3479 = _3364[2:2];
    assign _3478 = _3364[1:1];
    assign _3477 = _3364[0:0];
    always @* begin
        case (_3473)
        0:
            _3485 <= _3477;
        1:
            _3485 <= _3478;
        2:
            _3485 <= _3479;
        3:
            _3485 <= _3480;
        4:
            _3485 <= _3481;
        5:
            _3485 <= _3482;
        6:
            _3485 <= _3483;
        default:
            _3485 <= _3484;
        endcase
    end
    assign _3476 = _61[0:0];
    assign _3473 = _511 - _3150;
    assign _3474 = { _8561,
                     _3473 };
    assign _3475 = _3474 < _2983;
    assign _3486 = _3475 ? _3485 : _3476;
    assign _3468 = _3364[7:7];
    assign _3467 = _3364[6:6];
    assign _3466 = _3364[5:5];
    assign _3465 = _3364[4:4];
    assign _3464 = _3364[3:3];
    assign _3463 = _3364[2:2];
    assign _3462 = _3364[1:1];
    assign _3461 = _3364[0:0];
    always @* begin
        case (_3457)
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
    assign _3460 = _61[1:1];
    assign _3457 = _509 - _3150;
    assign _3458 = { _8561,
                     _3457 };
    assign _3459 = _3458 < _2983;
    assign _3470 = _3459 ? _3469 : _3460;
    assign _3452 = _3364[7:7];
    assign _3451 = _3364[6:6];
    assign _3450 = _3364[5:5];
    assign _3449 = _3364[4:4];
    assign _3448 = _3364[3:3];
    assign _3447 = _3364[2:2];
    assign _3446 = _3364[1:1];
    assign _3445 = _3364[0:0];
    always @* begin
        case (_3441)
        0:
            _3453 <= _3445;
        1:
            _3453 <= _3446;
        2:
            _3453 <= _3447;
        3:
            _3453 <= _3448;
        4:
            _3453 <= _3449;
        5:
            _3453 <= _3450;
        6:
            _3453 <= _3451;
        default:
            _3453 <= _3452;
        endcase
    end
    assign _3444 = _61[2:2];
    assign _3441 = _507 - _3150;
    assign _3442 = { _8561,
                     _3441 };
    assign _3443 = _3442 < _2983;
    assign _3454 = _3443 ? _3453 : _3444;
    assign _3436 = _3364[7:7];
    assign _3435 = _3364[6:6];
    assign _3434 = _3364[5:5];
    assign _3433 = _3364[4:4];
    assign _3432 = _3364[3:3];
    assign _3431 = _3364[2:2];
    assign _3430 = _3364[1:1];
    assign _3429 = _3364[0:0];
    always @* begin
        case (_3425)
        0:
            _3437 <= _3429;
        1:
            _3437 <= _3430;
        2:
            _3437 <= _3431;
        3:
            _3437 <= _3432;
        4:
            _3437 <= _3433;
        5:
            _3437 <= _3434;
        6:
            _3437 <= _3435;
        default:
            _3437 <= _3436;
        endcase
    end
    assign _3428 = _61[3:3];
    assign _3425 = _505 - _3150;
    assign _3426 = { _8561,
                     _3425 };
    assign _3427 = _3426 < _2983;
    assign _3438 = _3427 ? _3437 : _3428;
    assign _3420 = _3364[7:7];
    assign _3419 = _3364[6:6];
    assign _3418 = _3364[5:5];
    assign _3417 = _3364[4:4];
    assign _3416 = _3364[3:3];
    assign _3415 = _3364[2:2];
    assign _3414 = _3364[1:1];
    assign _3413 = _3364[0:0];
    always @* begin
        case (_3409)
        0:
            _3421 <= _3413;
        1:
            _3421 <= _3414;
        2:
            _3421 <= _3415;
        3:
            _3421 <= _3416;
        4:
            _3421 <= _3417;
        5:
            _3421 <= _3418;
        6:
            _3421 <= _3419;
        default:
            _3421 <= _3420;
        endcase
    end
    assign _3412 = _61[4:4];
    assign _3409 = _503 - _3150;
    assign _3410 = { _8561,
                     _3409 };
    assign _3411 = _3410 < _2983;
    assign _3422 = _3411 ? _3421 : _3412;
    assign _3404 = _3364[7:7];
    assign _3403 = _3364[6:6];
    assign _3402 = _3364[5:5];
    assign _3401 = _3364[4:4];
    assign _3400 = _3364[3:3];
    assign _3399 = _3364[2:2];
    assign _3398 = _3364[1:1];
    assign _3397 = _3364[0:0];
    always @* begin
        case (_3393)
        0:
            _3405 <= _3397;
        1:
            _3405 <= _3398;
        2:
            _3405 <= _3399;
        3:
            _3405 <= _3400;
        4:
            _3405 <= _3401;
        5:
            _3405 <= _3402;
        6:
            _3405 <= _3403;
        default:
            _3405 <= _3404;
        endcase
    end
    assign _3396 = _61[5:5];
    assign _3393 = _501 - _3150;
    assign _3394 = { _8561,
                     _3393 };
    assign _3395 = _3394 < _2983;
    assign _3406 = _3395 ? _3405 : _3396;
    assign _3388 = _3364[7:7];
    assign _3387 = _3364[6:6];
    assign _3386 = _3364[5:5];
    assign _3385 = _3364[4:4];
    assign _3384 = _3364[3:3];
    assign _3383 = _3364[2:2];
    assign _3382 = _3364[1:1];
    assign _3381 = _3364[0:0];
    always @* begin
        case (_3377)
        0:
            _3389 <= _3381;
        1:
            _3389 <= _3382;
        2:
            _3389 <= _3383;
        3:
            _3389 <= _3384;
        4:
            _3389 <= _3385;
        5:
            _3389 <= _3386;
        6:
            _3389 <= _3387;
        default:
            _3389 <= _3388;
        endcase
    end
    assign _3380 = _61[6:6];
    assign _3377 = _499 - _3150;
    assign _3378 = { _8561,
                     _3377 };
    assign _3379 = _3378 < _2983;
    assign _3390 = _3379 ? _3389 : _3380;
    assign _3372 = _3364[7:7];
    assign _3371 = _3364[6:6];
    assign _3370 = _3364[5:5];
    assign _3369 = _3364[4:4];
    assign _3368 = _3364[3:3];
    assign _3367 = _3364[2:2];
    assign _3366 = _3364[1:1];
    assign _3365 = _3364[0:0];
    always @* begin
        case (_3302)
        0:
            _3373 <= _3365;
        1:
            _3373 <= _3366;
        2:
            _3373 <= _3367;
        3:
            _3373 <= _3368;
        4:
            _3373 <= _3369;
        5:
            _3373 <= _3370;
        6:
            _3373 <= _3371;
        default:
            _3373 <= _3372;
        endcase
    end
    assign _3305 = _61[7:7];
    assign _3302 = _497 - _3150;
    assign _3303 = { _8561,
                     _3302 };
    assign _3304 = _3303 < _2983;
    assign _3374 = _3304 ? _3373 : _3305;
    assign _3487 = { _3374,
                     _3390,
                     _3406,
                     _3422,
                     _3438,
                     _3454,
                     _3470,
                     _3486 };
    assign _3295 = _3182[7:7];
    assign _3294 = _3182[6:6];
    assign _3293 = _3182[5:5];
    assign _3292 = _3182[4:4];
    assign _3291 = _3182[3:3];
    assign _3290 = _3182[2:2];
    assign _3289 = _3182[1:1];
    assign _3288 = _3182[0:0];
    always @* begin
        case (_3284)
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
    assign _3287 = _61[0:0];
    assign _3284 = _511 - _3150;
    assign _3285 = { gnd,
                     _3284 };
    assign _3286 = _3285 < _3153;
    assign _3297 = _3286 ? _3296 : _3287;
    assign _3280 = _3182[7:7];
    assign _3279 = _3182[6:6];
    assign _3278 = _3182[5:5];
    assign _3277 = _3182[4:4];
    assign _3276 = _3182[3:3];
    assign _3275 = _3182[2:2];
    assign _3274 = _3182[1:1];
    assign _3273 = _3182[0:0];
    always @* begin
        case (_3269)
        0:
            _3281 <= _3273;
        1:
            _3281 <= _3274;
        2:
            _3281 <= _3275;
        3:
            _3281 <= _3276;
        4:
            _3281 <= _3277;
        5:
            _3281 <= _3278;
        6:
            _3281 <= _3279;
        default:
            _3281 <= _3280;
        endcase
    end
    assign _3272 = _61[1:1];
    assign _3269 = _509 - _3150;
    assign _3270 = { gnd,
                     _3269 };
    assign _3271 = _3270 < _3153;
    assign _3282 = _3271 ? _3281 : _3272;
    assign _3265 = _3182[7:7];
    assign _3264 = _3182[6:6];
    assign _3263 = _3182[5:5];
    assign _3262 = _3182[4:4];
    assign _3261 = _3182[3:3];
    assign _3260 = _3182[2:2];
    assign _3259 = _3182[1:1];
    assign _3258 = _3182[0:0];
    always @* begin
        case (_3254)
        0:
            _3266 <= _3258;
        1:
            _3266 <= _3259;
        2:
            _3266 <= _3260;
        3:
            _3266 <= _3261;
        4:
            _3266 <= _3262;
        5:
            _3266 <= _3263;
        6:
            _3266 <= _3264;
        default:
            _3266 <= _3265;
        endcase
    end
    assign _3257 = _61[2:2];
    assign _3254 = _507 - _3150;
    assign _3255 = { gnd,
                     _3254 };
    assign _3256 = _3255 < _3153;
    assign _3267 = _3256 ? _3266 : _3257;
    assign _3250 = _3182[7:7];
    assign _3249 = _3182[6:6];
    assign _3248 = _3182[5:5];
    assign _3247 = _3182[4:4];
    assign _3246 = _3182[3:3];
    assign _3245 = _3182[2:2];
    assign _3244 = _3182[1:1];
    assign _3243 = _3182[0:0];
    always @* begin
        case (_3239)
        0:
            _3251 <= _3243;
        1:
            _3251 <= _3244;
        2:
            _3251 <= _3245;
        3:
            _3251 <= _3246;
        4:
            _3251 <= _3247;
        5:
            _3251 <= _3248;
        6:
            _3251 <= _3249;
        default:
            _3251 <= _3250;
        endcase
    end
    assign _3242 = _61[3:3];
    assign _3239 = _505 - _3150;
    assign _3240 = { gnd,
                     _3239 };
    assign _3241 = _3240 < _3153;
    assign _3252 = _3241 ? _3251 : _3242;
    assign _3235 = _3182[7:7];
    assign _3234 = _3182[6:6];
    assign _3233 = _3182[5:5];
    assign _3232 = _3182[4:4];
    assign _3231 = _3182[3:3];
    assign _3230 = _3182[2:2];
    assign _3229 = _3182[1:1];
    assign _3228 = _3182[0:0];
    always @* begin
        case (_3224)
        0:
            _3236 <= _3228;
        1:
            _3236 <= _3229;
        2:
            _3236 <= _3230;
        3:
            _3236 <= _3231;
        4:
            _3236 <= _3232;
        5:
            _3236 <= _3233;
        6:
            _3236 <= _3234;
        default:
            _3236 <= _3235;
        endcase
    end
    assign _3227 = _61[4:4];
    assign _3224 = _503 - _3150;
    assign _3225 = { gnd,
                     _3224 };
    assign _3226 = _3225 < _3153;
    assign _3237 = _3226 ? _3236 : _3227;
    assign _3220 = _3182[7:7];
    assign _3219 = _3182[6:6];
    assign _3218 = _3182[5:5];
    assign _3217 = _3182[4:4];
    assign _3216 = _3182[3:3];
    assign _3215 = _3182[2:2];
    assign _3214 = _3182[1:1];
    assign _3213 = _3182[0:0];
    always @* begin
        case (_3209)
        0:
            _3221 <= _3213;
        1:
            _3221 <= _3214;
        2:
            _3221 <= _3215;
        3:
            _3221 <= _3216;
        4:
            _3221 <= _3217;
        5:
            _3221 <= _3218;
        6:
            _3221 <= _3219;
        default:
            _3221 <= _3220;
        endcase
    end
    assign _3212 = _61[5:5];
    assign _3209 = _501 - _3150;
    assign _3210 = { gnd,
                     _3209 };
    assign _3211 = _3210 < _3153;
    assign _3222 = _3211 ? _3221 : _3212;
    assign _3205 = _3182[7:7];
    assign _3204 = _3182[6:6];
    assign _3203 = _3182[5:5];
    assign _3202 = _3182[4:4];
    assign _3201 = _3182[3:3];
    assign _3200 = _3182[2:2];
    assign _3199 = _3182[1:1];
    assign _3198 = _3182[0:0];
    always @* begin
        case (_3194)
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
    assign _3197 = _61[6:6];
    assign _3194 = _499 - _3150;
    assign _3195 = { gnd,
                     _3194 };
    assign _3196 = _3195 < _3153;
    assign _3207 = _3196 ? _3206 : _3197;
    assign _3190 = _3182[7:7];
    assign _3189 = _3182[6:6];
    assign _3188 = _3182[5:5];
    assign _3187 = _3182[4:4];
    assign _3186 = _3182[3:3];
    assign _3185 = _3182[2:2];
    assign _3184 = _3182[1:1];
    assign _3183 = _3182[0:0];
    always @* begin
        case (_3151)
        0:
            _3191 <= _3183;
        1:
            _3191 <= _3184;
        2:
            _3191 <= _3185;
        3:
            _3191 <= _3186;
        4:
            _3191 <= _3187;
        5:
            _3191 <= _3188;
        6:
            _3191 <= _3189;
        default:
            _3191 <= _3190;
        endcase
    end
    assign _3155 = _61[7:7];
    assign _3153 = cfg_t1_out_cfg[7:4];
    assign _2083 = _464[7:0];
    assign _2078 = _434 == _2045;
    assign _2076 = _428 & _432;
    assign _2079 = _2076 & _2078;
    assign _2082 = _2079 & _2081;
    assign _2084 = _2082 ? _2083 : cfg_t1_out_cfg;
    assign _48 = _2084;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_out_cfg <= _849;
        else
            cfg_t1_out_cfg <= _48;
    end
    assign _3150 = cfg_t1_out_cfg[2:0];
    assign _3151 = _497 - _3150;
    assign _3152 = { gnd,
                     _3151 };
    assign _3154 = _3152 < _3153;
    assign _3192 = _3154 ? _3191 : _3155;
    assign _3298 = { _3192,
                     _3207,
                     _3222,
                     _3237,
                     _3252,
                     _3267,
                     _3282,
                     _3297 };
    assign _3144 = _3031[7:7];
    assign _3143 = _3031[6:6];
    assign _3142 = _3031[5:5];
    assign _3141 = _3031[4:4];
    assign _3140 = _3031[3:3];
    assign _3139 = _3031[2:2];
    assign _3138 = _3031[1:1];
    assign _3137 = _3031[0:0];
    always @* begin
        case (_3133)
        0:
            _3145 <= _3137;
        1:
            _3145 <= _3138;
        2:
            _3145 <= _3139;
        3:
            _3145 <= _3140;
        4:
            _3145 <= _3141;
        5:
            _3145 <= _3142;
        6:
            _3145 <= _3143;
        default:
            _3145 <= _3144;
        endcase
    end
    assign _3136 = _61[0:0];
    assign _3133 = _511 - _3023;
    assign _3134 = { gnd,
                     _3133 };
    assign _3135 = _3134 < _3026;
    assign _3146 = _3135 ? _3145 : _3136;
    assign _3129 = _3031[7:7];
    assign _3128 = _3031[6:6];
    assign _3127 = _3031[5:5];
    assign _3126 = _3031[4:4];
    assign _3125 = _3031[3:3];
    assign _3124 = _3031[2:2];
    assign _3123 = _3031[1:1];
    assign _3122 = _3031[0:0];
    always @* begin
        case (_3118)
        0:
            _3130 <= _3122;
        1:
            _3130 <= _3123;
        2:
            _3130 <= _3124;
        3:
            _3130 <= _3125;
        4:
            _3130 <= _3126;
        5:
            _3130 <= _3127;
        6:
            _3130 <= _3128;
        default:
            _3130 <= _3129;
        endcase
    end
    assign _3121 = _61[1:1];
    assign _3118 = _509 - _3023;
    assign _3119 = { gnd,
                     _3118 };
    assign _3120 = _3119 < _3026;
    assign _3131 = _3120 ? _3130 : _3121;
    assign _3114 = _3031[7:7];
    assign _3113 = _3031[6:6];
    assign _3112 = _3031[5:5];
    assign _3111 = _3031[4:4];
    assign _3110 = _3031[3:3];
    assign _3109 = _3031[2:2];
    assign _3108 = _3031[1:1];
    assign _3107 = _3031[0:0];
    always @* begin
        case (_3103)
        0:
            _3115 <= _3107;
        1:
            _3115 <= _3108;
        2:
            _3115 <= _3109;
        3:
            _3115 <= _3110;
        4:
            _3115 <= _3111;
        5:
            _3115 <= _3112;
        6:
            _3115 <= _3113;
        default:
            _3115 <= _3114;
        endcase
    end
    assign _3106 = _61[2:2];
    assign _3103 = _507 - _3023;
    assign _3104 = { gnd,
                     _3103 };
    assign _3105 = _3104 < _3026;
    assign _3116 = _3105 ? _3115 : _3106;
    assign _3099 = _3031[7:7];
    assign _3098 = _3031[6:6];
    assign _3097 = _3031[5:5];
    assign _3096 = _3031[4:4];
    assign _3095 = _3031[3:3];
    assign _3094 = _3031[2:2];
    assign _3093 = _3031[1:1];
    assign _3092 = _3031[0:0];
    always @* begin
        case (_3088)
        0:
            _3100 <= _3092;
        1:
            _3100 <= _3093;
        2:
            _3100 <= _3094;
        3:
            _3100 <= _3095;
        4:
            _3100 <= _3096;
        5:
            _3100 <= _3097;
        6:
            _3100 <= _3098;
        default:
            _3100 <= _3099;
        endcase
    end
    assign _3091 = _61[3:3];
    assign _3088 = _505 - _3023;
    assign _3089 = { gnd,
                     _3088 };
    assign _3090 = _3089 < _3026;
    assign _3101 = _3090 ? _3100 : _3091;
    assign _3084 = _3031[7:7];
    assign _3083 = _3031[6:6];
    assign _3082 = _3031[5:5];
    assign _3081 = _3031[4:4];
    assign _3080 = _3031[3:3];
    assign _3079 = _3031[2:2];
    assign _3078 = _3031[1:1];
    assign _3077 = _3031[0:0];
    always @* begin
        case (_3073)
        0:
            _3085 <= _3077;
        1:
            _3085 <= _3078;
        2:
            _3085 <= _3079;
        3:
            _3085 <= _3080;
        4:
            _3085 <= _3081;
        5:
            _3085 <= _3082;
        6:
            _3085 <= _3083;
        default:
            _3085 <= _3084;
        endcase
    end
    assign _3076 = _61[4:4];
    assign _3073 = _503 - _3023;
    assign _3074 = { gnd,
                     _3073 };
    assign _3075 = _3074 < _3026;
    assign _3086 = _3075 ? _3085 : _3076;
    assign _3069 = _3031[7:7];
    assign _3068 = _3031[6:6];
    assign _3067 = _3031[5:5];
    assign _3066 = _3031[4:4];
    assign _3065 = _3031[3:3];
    assign _3064 = _3031[2:2];
    assign _3063 = _3031[1:1];
    assign _3062 = _3031[0:0];
    always @* begin
        case (_3058)
        0:
            _3070 <= _3062;
        1:
            _3070 <= _3063;
        2:
            _3070 <= _3064;
        3:
            _3070 <= _3065;
        4:
            _3070 <= _3066;
        5:
            _3070 <= _3067;
        6:
            _3070 <= _3068;
        default:
            _3070 <= _3069;
        endcase
    end
    assign _3061 = _61[5:5];
    assign _3058 = _501 - _3023;
    assign _3059 = { gnd,
                     _3058 };
    assign _3060 = _3059 < _3026;
    assign _3071 = _3060 ? _3070 : _3061;
    assign _3054 = _3031[7:7];
    assign _3053 = _3031[6:6];
    assign _3052 = _3031[5:5];
    assign _3051 = _3031[4:4];
    assign _3050 = _3031[3:3];
    assign _3049 = _3031[2:2];
    assign _3048 = _3031[1:1];
    assign _3047 = _3031[0:0];
    always @* begin
        case (_3043)
        0:
            _3055 <= _3047;
        1:
            _3055 <= _3048;
        2:
            _3055 <= _3049;
        3:
            _3055 <= _3050;
        4:
            _3055 <= _3051;
        5:
            _3055 <= _3052;
        6:
            _3055 <= _3053;
        default:
            _3055 <= _3054;
        endcase
    end
    assign _3046 = _61[6:6];
    assign _3043 = _499 - _3023;
    assign _3044 = { gnd,
                     _3043 };
    assign _3045 = _3044 < _3026;
    assign _3056 = _3045 ? _3055 : _3046;
    assign _3039 = _3031[7:7];
    assign _3038 = _3031[6:6];
    assign _3037 = _3031[5:5];
    assign _3036 = _3031[4:4];
    assign _3035 = _3031[3:3];
    assign _3034 = _3031[2:2];
    assign _3033 = _3031[1:1];
    assign _3032 = _3031[0:0];
    always @* begin
        case (_3024)
        0:
            _3040 <= _3032;
        1:
            _3040 <= _3033;
        2:
            _3040 <= _3034;
        3:
            _3040 <= _3035;
        4:
            _3040 <= _3036;
        5:
            _3040 <= _3037;
        6:
            _3040 <= _3038;
        default:
            _3040 <= _3039;
        endcase
    end
    assign _3028 = _61[7:7];
    assign _3026 = cfg_t1_set_cfg[7:4];
    assign _2090 = _464[7:0];
    assign _2087 = _434 == _2054;
    assign _2085 = _428 & _432;
    assign _2088 = _2085 & _2087;
    assign _2089 = _2088 & _2081;
    assign _2091 = _2089 ? _2090 : cfg_t1_set_cfg;
    assign _49 = _2091;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_set_cfg <= _849;
        else
            cfg_t1_set_cfg <= _49;
    end
    assign _3023 = cfg_t1_set_cfg[2:0];
    assign _3024 = _497 - _3023;
    assign _3025 = { gnd,
                     _3024 };
    assign _3027 = _3025 < _3026;
    assign _3041 = _3027 ? _3040 : _3028;
    assign _3147 = { _3041,
                     _3056,
                     _3071,
                     _3086,
                     _3101,
                     _3116,
                     _3131,
                     _3146 };
    assign _2874 = _2747[7:7];
    assign _2873 = _2747[6:6];
    assign _2872 = _2747[5:5];
    assign _2871 = _2747[4:4];
    assign _2870 = _2747[3:3];
    assign _2869 = _2747[2:2];
    assign _2868 = _2747[1:1];
    assign _2867 = _2747[0:0];
    always @* begin
        case (_2861)
        0:
            _2875 <= _2867;
        1:
            _2875 <= _2868;
        2:
            _2875 <= _2869;
        3:
            _2875 <= _2870;
        4:
            _2875 <= _2871;
        5:
            _2875 <= _2872;
        6:
            _2875 <= _2873;
        default:
            _2875 <= _2874;
        endcase
    end
    assign _2866 = _2727[0:0];
    assign _2864 = { _8561,
                     _2324 };
    assign _2861 = _511 - _2320;
    assign _2862 = { gnd,
                     _2861 };
    assign _2865 = _2862 < _2864;
    assign _2876 = _2865 ? _2875 : _2866;
    assign _2857 = _2747[7:7];
    assign _2856 = _2747[6:6];
    assign _2855 = _2747[5:5];
    assign _2854 = _2747[4:4];
    assign _2853 = _2747[3:3];
    assign _2852 = _2747[2:2];
    assign _2851 = _2747[1:1];
    assign _2850 = _2747[0:0];
    always @* begin
        case (_2844)
        0:
            _2858 <= _2850;
        1:
            _2858 <= _2851;
        2:
            _2858 <= _2852;
        3:
            _2858 <= _2853;
        4:
            _2858 <= _2854;
        5:
            _2858 <= _2855;
        6:
            _2858 <= _2856;
        default:
            _2858 <= _2857;
        endcase
    end
    assign _2849 = _2727[1:1];
    assign _2847 = { _8561,
                     _2324 };
    assign _2844 = _509 - _2320;
    assign _2845 = { gnd,
                     _2844 };
    assign _2848 = _2845 < _2847;
    assign _2859 = _2848 ? _2858 : _2849;
    assign _2840 = _2747[7:7];
    assign _2839 = _2747[6:6];
    assign _2838 = _2747[5:5];
    assign _2837 = _2747[4:4];
    assign _2836 = _2747[3:3];
    assign _2835 = _2747[2:2];
    assign _2834 = _2747[1:1];
    assign _2833 = _2747[0:0];
    always @* begin
        case (_2827)
        0:
            _2841 <= _2833;
        1:
            _2841 <= _2834;
        2:
            _2841 <= _2835;
        3:
            _2841 <= _2836;
        4:
            _2841 <= _2837;
        5:
            _2841 <= _2838;
        6:
            _2841 <= _2839;
        default:
            _2841 <= _2840;
        endcase
    end
    assign _2832 = _2727[2:2];
    assign _2830 = { _8561,
                     _2324 };
    assign _2827 = _507 - _2320;
    assign _2828 = { gnd,
                     _2827 };
    assign _2831 = _2828 < _2830;
    assign _2842 = _2831 ? _2841 : _2832;
    assign _2823 = _2747[7:7];
    assign _2822 = _2747[6:6];
    assign _2821 = _2747[5:5];
    assign _2820 = _2747[4:4];
    assign _2819 = _2747[3:3];
    assign _2818 = _2747[2:2];
    assign _2817 = _2747[1:1];
    assign _2816 = _2747[0:0];
    always @* begin
        case (_2810)
        0:
            _2824 <= _2816;
        1:
            _2824 <= _2817;
        2:
            _2824 <= _2818;
        3:
            _2824 <= _2819;
        4:
            _2824 <= _2820;
        5:
            _2824 <= _2821;
        6:
            _2824 <= _2822;
        default:
            _2824 <= _2823;
        endcase
    end
    assign _2815 = _2727[3:3];
    assign _2813 = { _8561,
                     _2324 };
    assign _2810 = _505 - _2320;
    assign _2811 = { gnd,
                     _2810 };
    assign _2814 = _2811 < _2813;
    assign _2825 = _2814 ? _2824 : _2815;
    assign _2806 = _2747[7:7];
    assign _2805 = _2747[6:6];
    assign _2804 = _2747[5:5];
    assign _2803 = _2747[4:4];
    assign _2802 = _2747[3:3];
    assign _2801 = _2747[2:2];
    assign _2800 = _2747[1:1];
    assign _2799 = _2747[0:0];
    always @* begin
        case (_2793)
        0:
            _2807 <= _2799;
        1:
            _2807 <= _2800;
        2:
            _2807 <= _2801;
        3:
            _2807 <= _2802;
        4:
            _2807 <= _2803;
        5:
            _2807 <= _2804;
        6:
            _2807 <= _2805;
        default:
            _2807 <= _2806;
        endcase
    end
    assign _2798 = _2727[4:4];
    assign _2796 = { _8561,
                     _2324 };
    assign _2793 = _503 - _2320;
    assign _2794 = { gnd,
                     _2793 };
    assign _2797 = _2794 < _2796;
    assign _2808 = _2797 ? _2807 : _2798;
    assign _2789 = _2747[7:7];
    assign _2788 = _2747[6:6];
    assign _2787 = _2747[5:5];
    assign _2786 = _2747[4:4];
    assign _2785 = _2747[3:3];
    assign _2784 = _2747[2:2];
    assign _2783 = _2747[1:1];
    assign _2782 = _2747[0:0];
    always @* begin
        case (_2776)
        0:
            _2790 <= _2782;
        1:
            _2790 <= _2783;
        2:
            _2790 <= _2784;
        3:
            _2790 <= _2785;
        4:
            _2790 <= _2786;
        5:
            _2790 <= _2787;
        6:
            _2790 <= _2788;
        default:
            _2790 <= _2789;
        endcase
    end
    assign _2781 = _2727[5:5];
    assign _2779 = { _8561,
                     _2324 };
    assign _2776 = _501 - _2320;
    assign _2777 = { gnd,
                     _2776 };
    assign _2780 = _2777 < _2779;
    assign _2791 = _2780 ? _2790 : _2781;
    assign _2772 = _2747[7:7];
    assign _2771 = _2747[6:6];
    assign _2770 = _2747[5:5];
    assign _2769 = _2747[4:4];
    assign _2768 = _2747[3:3];
    assign _2767 = _2747[2:2];
    assign _2766 = _2747[1:1];
    assign _2765 = _2747[0:0];
    always @* begin
        case (_2759)
        0:
            _2773 <= _2765;
        1:
            _2773 <= _2766;
        2:
            _2773 <= _2767;
        3:
            _2773 <= _2768;
        4:
            _2773 <= _2769;
        5:
            _2773 <= _2770;
        6:
            _2773 <= _2771;
        default:
            _2773 <= _2772;
        endcase
    end
    assign _2764 = _2727[6:6];
    assign _2762 = { _8561,
                     _2324 };
    assign _2759 = _499 - _2320;
    assign _2760 = { gnd,
                     _2759 };
    assign _2763 = _2760 < _2762;
    assign _2774 = _2763 ? _2773 : _2764;
    assign _2755 = _2747[7:7];
    assign _2754 = _2747[6:6];
    assign _2753 = _2747[5:5];
    assign _2752 = _2747[4:4];
    assign _2751 = _2747[3:3];
    assign _2750 = _2747[2:2];
    assign _2749 = _2747[1:1];
    assign _2742 = _2740[3:2];
    assign _2743 = { _8561,
                     _2742 };
    assign _2738 = _2736[3:1];
    assign _2739 = { _1164,
                     _2738 };
    assign _2736 = _247[12:9];
    assign _2735 = _2732[0:0];
    assign _2740 = _2735 ? _2739 : _2736;
    assign _2734 = _2732[1:1];
    assign _2744 = _2734 ? _2743 : _2740;
    assign _2731 = { gnd,
                     _2324 };
    assign _2732 = _503 - _2731;
    assign _2733 = _2732[2:2];
    assign _2746 = _2733 ? _1124 : _2744;
    assign _2747 = { _1124,
                     _2746 };
    assign _2748 = _2747[0:0];
    always @* begin
        case (_2321)
        0:
            _2756 <= _2748;
        1:
            _2756 <= _2749;
        2:
            _2756 <= _2750;
        3:
            _2756 <= _2751;
        4:
            _2756 <= _2752;
        5:
            _2756 <= _2753;
        6:
            _2756 <= _2754;
        default:
            _2756 <= _2755;
        endcase
    end
    assign _2723 = _1619[7:7];
    assign _2722 = _1619[6:6];
    assign _2721 = _1619[5:5];
    assign _2720 = _1619[4:4];
    assign _2719 = _1619[3:3];
    assign _2718 = _1619[2:2];
    assign _2717 = _1619[1:1];
    assign _2716 = _1619[0:0];
    always @* begin
        case (_2712)
        0:
            _2724 <= _2716;
        1:
            _2724 <= _2717;
        2:
            _2724 <= _2718;
        3:
            _2724 <= _2719;
        4:
            _2724 <= _2720;
        5:
            _2724 <= _2721;
        6:
            _2724 <= _2722;
        default:
            _2724 <= _2723;
        endcase
    end
    assign _2715 = pin_out[0:0];
    assign _2712 = _511 - _2475;
    assign _2713 = { _8561,
                     _2712 };
    assign _2714 = _2713 < _1428;
    assign _2725 = _2714 ? _2724 : _2715;
    assign _2707 = _1619[7:7];
    assign _2706 = _1619[6:6];
    assign _2705 = _1619[5:5];
    assign _2704 = _1619[4:4];
    assign _2703 = _1619[3:3];
    assign _2702 = _1619[2:2];
    assign _2701 = _1619[1:1];
    assign _2700 = _1619[0:0];
    always @* begin
        case (_2696)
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
    assign _2699 = pin_out[1:1];
    assign _2696 = _509 - _2475;
    assign _2697 = { _8561,
                     _2696 };
    assign _2698 = _2697 < _1428;
    assign _2709 = _2698 ? _2708 : _2699;
    assign _2691 = _1619[7:7];
    assign _2690 = _1619[6:6];
    assign _2689 = _1619[5:5];
    assign _2688 = _1619[4:4];
    assign _2687 = _1619[3:3];
    assign _2686 = _1619[2:2];
    assign _2685 = _1619[1:1];
    assign _2684 = _1619[0:0];
    always @* begin
        case (_2680)
        0:
            _2692 <= _2684;
        1:
            _2692 <= _2685;
        2:
            _2692 <= _2686;
        3:
            _2692 <= _2687;
        4:
            _2692 <= _2688;
        5:
            _2692 <= _2689;
        6:
            _2692 <= _2690;
        default:
            _2692 <= _2691;
        endcase
    end
    assign _2683 = pin_out[2:2];
    assign _2680 = _507 - _2475;
    assign _2681 = { _8561,
                     _2680 };
    assign _2682 = _2681 < _1428;
    assign _2693 = _2682 ? _2692 : _2683;
    assign _2675 = _1619[7:7];
    assign _2674 = _1619[6:6];
    assign _2673 = _1619[5:5];
    assign _2672 = _1619[4:4];
    assign _2671 = _1619[3:3];
    assign _2670 = _1619[2:2];
    assign _2669 = _1619[1:1];
    assign _2668 = _1619[0:0];
    always @* begin
        case (_2664)
        0:
            _2676 <= _2668;
        1:
            _2676 <= _2669;
        2:
            _2676 <= _2670;
        3:
            _2676 <= _2671;
        4:
            _2676 <= _2672;
        5:
            _2676 <= _2673;
        6:
            _2676 <= _2674;
        default:
            _2676 <= _2675;
        endcase
    end
    assign _2667 = pin_out[3:3];
    assign _2664 = _505 - _2475;
    assign _2665 = { _8561,
                     _2664 };
    assign _2666 = _2665 < _1428;
    assign _2677 = _2666 ? _2676 : _2667;
    assign _2659 = _1619[7:7];
    assign _2658 = _1619[6:6];
    assign _2657 = _1619[5:5];
    assign _2656 = _1619[4:4];
    assign _2655 = _1619[3:3];
    assign _2654 = _1619[2:2];
    assign _2653 = _1619[1:1];
    assign _2652 = _1619[0:0];
    always @* begin
        case (_2648)
        0:
            _2660 <= _2652;
        1:
            _2660 <= _2653;
        2:
            _2660 <= _2654;
        3:
            _2660 <= _2655;
        4:
            _2660 <= _2656;
        5:
            _2660 <= _2657;
        6:
            _2660 <= _2658;
        default:
            _2660 <= _2659;
        endcase
    end
    assign _2651 = pin_out[4:4];
    assign _2648 = _503 - _2475;
    assign _2649 = { _8561,
                     _2648 };
    assign _2650 = _2649 < _1428;
    assign _2661 = _2650 ? _2660 : _2651;
    assign _2643 = _1619[7:7];
    assign _2642 = _1619[6:6];
    assign _2641 = _1619[5:5];
    assign _2640 = _1619[4:4];
    assign _2639 = _1619[3:3];
    assign _2638 = _1619[2:2];
    assign _2637 = _1619[1:1];
    assign _2636 = _1619[0:0];
    always @* begin
        case (_2632)
        0:
            _2644 <= _2636;
        1:
            _2644 <= _2637;
        2:
            _2644 <= _2638;
        3:
            _2644 <= _2639;
        4:
            _2644 <= _2640;
        5:
            _2644 <= _2641;
        6:
            _2644 <= _2642;
        default:
            _2644 <= _2643;
        endcase
    end
    assign _2635 = pin_out[5:5];
    assign _2632 = _501 - _2475;
    assign _2633 = { _8561,
                     _2632 };
    assign _2634 = _2633 < _1428;
    assign _2645 = _2634 ? _2644 : _2635;
    assign _2627 = _1619[7:7];
    assign _2626 = _1619[6:6];
    assign _2625 = _1619[5:5];
    assign _2624 = _1619[4:4];
    assign _2623 = _1619[3:3];
    assign _2622 = _1619[2:2];
    assign _2621 = _1619[1:1];
    assign _2620 = _1619[0:0];
    always @* begin
        case (_2616)
        0:
            _2628 <= _2620;
        1:
            _2628 <= _2621;
        2:
            _2628 <= _2622;
        3:
            _2628 <= _2623;
        4:
            _2628 <= _2624;
        5:
            _2628 <= _2625;
        6:
            _2628 <= _2626;
        default:
            _2628 <= _2627;
        endcase
    end
    assign _2619 = pin_out[6:6];
    assign _2616 = _499 - _2475;
    assign _2617 = { _8561,
                     _2616 };
    assign _2618 = _2617 < _1428;
    assign _2629 = _2618 ? _2628 : _2619;
    assign _2611 = _1619[7:7];
    assign _2610 = _1619[6:6];
    assign _2609 = _1619[5:5];
    assign _2608 = _1619[4:4];
    assign _2607 = _1619[3:3];
    assign _2606 = _1619[2:2];
    assign _2605 = _1619[1:1];
    assign _1615 = _1613[31:16];
    assign _1616 = { _600,
                     _1615 };
    assign _1611 = _1609[31:8];
    assign _1612 = { _283,
                     _1611 };
    assign _1607 = _1605[31:4];
    assign _1608 = { _1124,
                     _1607 };
    assign _1603 = _1601[31:2];
    assign _1604 = { _8561,
                     _1603 };
    assign _1599 = _1597[31:1];
    assign _1600 = { _1164,
                     _1599 };
    assign _1597 = { _600,
                     t0_osr };
    assign _1595 = _1590[0:0];
    assign _1601 = _1595 ? _1600 : _1597;
    assign _1594 = _1590[1:1];
    assign _1605 = _1594 ? _1604 : _1601;
    assign _1593 = _1590[2:2];
    assign _1609 = _1593 ? _1608 : _1605;
    assign _1592 = _1590[3:3];
    assign _1613 = _1592 ? _1612 : _1609;
    assign _1589 = 5'b10000;
    assign _1590 = _1589 - _1428;
    assign _1591 = _1590[4:4];
    assign _1617 = _1591 ? _1616 : _1613;
    assign _1618 = _1617[15:0];
    assign _2285 = _2284[15:0];
    assign _2287 = { _2285,
                     _600 };
    assign _2281 = _2280[23:0];
    assign _2283 = { _2281,
                     _283 };
    assign _2277 = _2276[27:0];
    assign _2279 = { _2277,
                     _1124 };
    assign _2273 = _2272[29:0];
    assign _2275 = { _2273,
                     _8561 };
    assign _2269 = _2268[30:0];
    assign _2271 = { _2269,
                     _1164 };
    assign _2268 = { _600,
                     t0_osr };
    assign _2266 = _1428[0:0];
    assign _2272 = _2266 ? _2271 : _2268;
    assign _2265 = _1428[1:1];
    assign _2276 = _2265 ? _2275 : _2272;
    assign _2264 = _1428[2:2];
    assign _2280 = _2264 ? _2279 : _2276;
    assign _2263 = _1428[3:3];
    assign _2284 = _2263 ? _2283 : _2280;
    assign _2262 = _1428[4:4];
    assign _2288 = _2262 ? _2287 : _2284;
    assign _2289 = _2288[15:0];
    assign _2258 = _2256[31:16];
    assign _2259 = { _600,
                     _2258 };
    assign _2254 = _2252[31:8];
    assign _2255 = { _283,
                     _2254 };
    assign _2250 = _2248[31:4];
    assign _2251 = { _1124,
                     _2250 };
    assign _2246 = _2244[31:2];
    assign _2247 = { _8561,
                     _2246 };
    assign _2242 = _2240[31:1];
    assign _2243 = { _1164,
                     _2242 };
    assign _2240 = { _600,
                     t0_osr };
    assign _2238 = _1428[0:0];
    assign _2244 = _2238 ? _2243 : _2240;
    assign _2237 = _1428[1:1];
    assign _2248 = _2237 ? _2247 : _2244;
    assign _2236 = _1428[2:2];
    assign _2252 = _2236 ? _2251 : _2248;
    assign _2235 = _1428[3:3];
    assign _2256 = _2235 ? _2255 : _2252;
    assign _2234 = _1428[4:4];
    assign _2260 = _2234 ? _2259 : _2256;
    assign _2261 = _2260[15:0];
    assign _2290 = _1556 ? _2289 : _2261;
    assign _2291 = _2149 ? _2208 : _2290;
    assign _2232 = _1392 ? _2208 : _2209;
    assign _2213 = _1519 == _503;
    assign _2229 = _2213 ? _2228 : _2209;
    assign _2230 = _1525 ? _2229 : _2209;
    assign _2212 = _1220 == _501;
    assign _2231 = _2212 ? _2230 : _2209;
    assign _2211 = _1220 == _503;
    assign _2233 = _2211 ? _2232 : _2231;
    assign _2210 = _1220 == _505;
    assign _2292 = _2210 ? _2291 : _2233;
    assign _2205 = t0_tx_wr == _1445;
    assign _2206 = _2112 & _2205;
    always @(posedge _268) begin
        if (_266)
            t0_tx_mem_3 <= _600;
        else
            if (_2206)
                t0_tx_mem_3 <= _2183;
    end
    assign _2199 = t0_tx_wr == _354;
    assign _2200 = _2112 & _2199;
    always @(posedge _268) begin
        if (_266)
            t0_tx_mem_2 <= _600;
        else
            if (_2200)
                t0_tx_mem_2 <= _2183;
    end
    assign _2193 = t0_tx_wr == _351;
    assign _2194 = _2112 & _2193;
    always @(posedge _268) begin
        if (_266)
            t0_tx_mem_1 <= _600;
        else
            if (_2194)
                t0_tx_mem_1 <= _2183;
    end
    assign _2117 = t0_tx_wr + _351;
    assign _2118 = _2112 ? _2117 : t0_tx_wr;
    assign _50 = _2118;
    always @(posedge _268) begin
        if (_266)
            t0_tx_wr <= _8561;
        else
            t0_tx_wr <= _50;
    end
    assign _2187 = t0_tx_wr == _8561;
    assign _2188 = _2112 & _2187;
    assign _2183 = _2095 ? _207 : _464;
    always @(posedge _268) begin
        if (_266)
            t0_tx_mem_0 <= _600;
        else
            if (_2188)
                t0_tx_mem_0 <= _2183;
    end
    assign _2125 = t0_tx_rd + _351;
    assign _2126 = _2120 ? _2125 : t0_tx_rd;
    assign _51 = _2126;
    always @(posedge _268) begin
        if (_266)
            t0_tx_rd <= _8561;
        else
            t0_tx_rd <= _51;
    end
    always @* begin
        case (t0_tx_rd)
        0:
            _2208 <= t0_tx_mem_0;
        1:
            _2208 <= t0_tx_mem_1;
        2:
            _2208 <= t0_tx_mem_2;
        default:
            _2208 <= t0_tx_mem_3;
        endcase
    end
    assign _2119 = ~ _1395;
    assign _2131 = ~ _1395;
    assign _2128 = _1220 == _503;
    assign _2129 = _1219 & _2128;
    assign _2130 = _2129 & _1392;
    assign _2132 = _2130 & _2131;
    assign _2150 = _2132 | _2149;
    assign _2153 = _2150 | _2152;
    assign _52 = _2153;
    assign _2120 = _52 & _2119;
    assign _2158 = { _8561,
                     _2120 };
    assign _2110 = t0_tx_level == _503;
    assign _2111 = ~ _2110;
    assign _2104 = _2092 == _8561;
    assign _2102 = _1035 == _351;
    assign _2105 = _2102 & _2104;
    assign _2106 = ~ _2105;
    assign _2097 = 7'b1001000;
    assign _2098 = _434 == _2097;
    assign _2096 = _428 & _432;
    assign _2099 = _2096 & _2098;
    assign _2100 = _2099 & _1182;
    assign _2107 = _2100 & _2106;
    assign _2094 = _2092 == _8561;
    assign _2095 = _260 & _2094;
    assign _2108 = _2095 | _2107;
    assign _2112 = _2108 & _2111;
    assign _2155 = { _8561,
                     _2112 };
    assign _2156 = t0_tx_level + _2155;
    assign _2159 = _2156 - _2158;
    assign _53 = _2159;
    always @(posedge _268) begin
        if (_266)
            t0_tx_level <= _511;
        else
            t0_tx_level <= _53;
    end
    assign _1395 = t0_tx_level == _511;
    assign _2148 = ~ _1395;
    assign _2142 = _2140[4:0];
    assign _2139 = { gnd,
                     _1428 };
    assign _2138 = { gnd,
                     t0_osr_count };
    assign _2140 = _2138 + _2139;
    assign _2137 = 6'b010000;
    assign _2141 = _2137 < _2140;
    assign _2144 = _2141 ? _1589 : _2142;
    assign _2145 = _2144 < cfg_t0_threshold;
    assign _2146 = ~ _2145;
    assign _2134 = _1220 == _505;
    assign _2135 = _1438 & _2134;
    assign _2136 = _2135 & _1406;
    assign _2147 = _2136 & _2146;
    assign _2149 = _2147 & _2148;
    assign _2177 = _2149 ? _1823 : _2144;
    assign _2174 = _1392 ? _1823 : _2161;
    assign _2168 = _1519 == _503;
    assign _2170 = _2168 ? _1823 : _2161;
    assign _2171 = _1525 ? _2170 : _2161;
    assign _2166 = _1220 == _501;
    assign _2172 = _2166 ? _2171 : _2161;
    assign _2165 = _1220 == _503;
    assign _2175 = _2165 ? _2174 : _2172;
    assign _2163 = _1220 == _505;
    assign _2178 = _2163 ? _2177 : _2175;
    assign _2161 = _2152 ? _1823 : t0_osr_count;
    assign _2179 = _1438 ? _2178 : _2161;
    assign _2180 = _1215 ? t0_osr_count : _2179;
    assign _2181 = _1209 ? t0_osr_count : _2180;
    assign _2182 = _1203 ? cfg_t0_threshold : _2181;
    assign _54 = _2182;
    assign _55 = _54;
    always @(posedge _268) begin
        if (_266)
            t0_osr_count <= _1823;
        else
            t0_osr_count <= _55;
    end
    assign _1411 = t0_osr_count < cfg_t0_threshold;
    assign _1412 = ~ _1411;
    assign _1406 = cfg_t0_shift[2:2];
    assign _1405 = _1220 == _505;
    assign _1407 = _1405 & _1406;
    assign _1413 = _1407 & _1412;
    assign _2151 = _1219 & _1413;
    assign _2152 = _2151 & _2148;
    assign _2209 = _2152 ? _2208 : t0_osr;
    assign _2293 = _1438 ? _2292 : _2209;
    assign _2294 = _1215 ? t0_osr : _2293;
    assign _2295 = _1209 ? t0_osr : _2294;
    assign _2297 = _1203 ? _600 : _2295;
    assign _56 = _2297;
    assign _57 = _56;
    always @(posedge _268) begin
        if (_266)
            t0_osr <= _600;
        else
            t0_osr <= _57;
    end
    assign _1588 = t0_osr & _1587;
    assign _1556 = cfg_t0_shift[0:0];
    assign _1619 = _1556 ? _1618 : _1588;
    assign _2604 = _1619[0:0];
    always @* begin
        case (_2600)
        0:
            _2612 <= _2604;
        1:
            _2612 <= _2605;
        2:
            _2612 <= _2606;
        3:
            _2612 <= _2607;
        4:
            _2612 <= _2608;
        5:
            _2612 <= _2609;
        6:
            _2612 <= _2610;
        default:
            _2612 <= _2611;
        endcase
    end
    assign _2603 = pin_out[7:7];
    assign _2600 = _497 - _2475;
    assign _2601 = { _8561,
                     _2600 };
    assign _2602 = _2601 < _1428;
    assign _2613 = _2602 ? _2612 : _2603;
    assign _2726 = { _2613,
                     _2629,
                     _2645,
                     _2661,
                     _2677,
                     _2693,
                     _2709,
                     _2725 };
    assign _2593 = _2228[7:7];
    assign _2592 = _2228[6:6];
    assign _2591 = _2228[5:5];
    assign _2590 = _2228[4:4];
    assign _2589 = _2228[3:3];
    assign _2588 = _2228[2:2];
    assign _2587 = _2228[1:1];
    assign _2586 = _2228[0:0];
    always @* begin
        case (_2582)
        0:
            _2594 <= _2586;
        1:
            _2594 <= _2587;
        2:
            _2594 <= _2588;
        3:
            _2594 <= _2589;
        4:
            _2594 <= _2590;
        5:
            _2594 <= _2591;
        6:
            _2594 <= _2592;
        default:
            _2594 <= _2593;
        endcase
    end
    assign _2585 = pin_out[0:0];
    assign _2582 = _511 - _2475;
    assign _2583 = { gnd,
                     _2582 };
    assign _2584 = _2583 < _2478;
    assign _2595 = _2584 ? _2594 : _2585;
    assign _2578 = _2228[7:7];
    assign _2577 = _2228[6:6];
    assign _2576 = _2228[5:5];
    assign _2575 = _2228[4:4];
    assign _2574 = _2228[3:3];
    assign _2573 = _2228[2:2];
    assign _2572 = _2228[1:1];
    assign _2571 = _2228[0:0];
    always @* begin
        case (_2567)
        0:
            _2579 <= _2571;
        1:
            _2579 <= _2572;
        2:
            _2579 <= _2573;
        3:
            _2579 <= _2574;
        4:
            _2579 <= _2575;
        5:
            _2579 <= _2576;
        6:
            _2579 <= _2577;
        default:
            _2579 <= _2578;
        endcase
    end
    assign _2570 = pin_out[1:1];
    assign _2567 = _509 - _2475;
    assign _2568 = { gnd,
                     _2567 };
    assign _2569 = _2568 < _2478;
    assign _2580 = _2569 ? _2579 : _2570;
    assign _2563 = _2228[7:7];
    assign _2562 = _2228[6:6];
    assign _2561 = _2228[5:5];
    assign _2560 = _2228[4:4];
    assign _2559 = _2228[3:3];
    assign _2558 = _2228[2:2];
    assign _2557 = _2228[1:1];
    assign _2556 = _2228[0:0];
    always @* begin
        case (_2552)
        0:
            _2564 <= _2556;
        1:
            _2564 <= _2557;
        2:
            _2564 <= _2558;
        3:
            _2564 <= _2559;
        4:
            _2564 <= _2560;
        5:
            _2564 <= _2561;
        6:
            _2564 <= _2562;
        default:
            _2564 <= _2563;
        endcase
    end
    assign _2555 = pin_out[2:2];
    assign _2552 = _507 - _2475;
    assign _2553 = { gnd,
                     _2552 };
    assign _2554 = _2553 < _2478;
    assign _2565 = _2554 ? _2564 : _2555;
    assign _2548 = _2228[7:7];
    assign _2547 = _2228[6:6];
    assign _2546 = _2228[5:5];
    assign _2545 = _2228[4:4];
    assign _2544 = _2228[3:3];
    assign _2543 = _2228[2:2];
    assign _2542 = _2228[1:1];
    assign _2541 = _2228[0:0];
    always @* begin
        case (_2537)
        0:
            _2549 <= _2541;
        1:
            _2549 <= _2542;
        2:
            _2549 <= _2543;
        3:
            _2549 <= _2544;
        4:
            _2549 <= _2545;
        5:
            _2549 <= _2546;
        6:
            _2549 <= _2547;
        default:
            _2549 <= _2548;
        endcase
    end
    assign _2540 = pin_out[3:3];
    assign _2537 = _505 - _2475;
    assign _2538 = { gnd,
                     _2537 };
    assign _2539 = _2538 < _2478;
    assign _2550 = _2539 ? _2549 : _2540;
    assign _2533 = _2228[7:7];
    assign _2532 = _2228[6:6];
    assign _2531 = _2228[5:5];
    assign _2530 = _2228[4:4];
    assign _2529 = _2228[3:3];
    assign _2528 = _2228[2:2];
    assign _2527 = _2228[1:1];
    assign _2526 = _2228[0:0];
    always @* begin
        case (_2522)
        0:
            _2534 <= _2526;
        1:
            _2534 <= _2527;
        2:
            _2534 <= _2528;
        3:
            _2534 <= _2529;
        4:
            _2534 <= _2530;
        5:
            _2534 <= _2531;
        6:
            _2534 <= _2532;
        default:
            _2534 <= _2533;
        endcase
    end
    assign _2525 = pin_out[4:4];
    assign _2522 = _503 - _2475;
    assign _2523 = { gnd,
                     _2522 };
    assign _2524 = _2523 < _2478;
    assign _2535 = _2524 ? _2534 : _2525;
    assign _2518 = _2228[7:7];
    assign _2517 = _2228[6:6];
    assign _2516 = _2228[5:5];
    assign _2515 = _2228[4:4];
    assign _2514 = _2228[3:3];
    assign _2513 = _2228[2:2];
    assign _2512 = _2228[1:1];
    assign _2511 = _2228[0:0];
    always @* begin
        case (_2507)
        0:
            _2519 <= _2511;
        1:
            _2519 <= _2512;
        2:
            _2519 <= _2513;
        3:
            _2519 <= _2514;
        4:
            _2519 <= _2515;
        5:
            _2519 <= _2516;
        6:
            _2519 <= _2517;
        default:
            _2519 <= _2518;
        endcase
    end
    assign _2510 = pin_out[5:5];
    assign _2507 = _501 - _2475;
    assign _2508 = { gnd,
                     _2507 };
    assign _2509 = _2508 < _2478;
    assign _2520 = _2509 ? _2519 : _2510;
    assign _2503 = _2228[7:7];
    assign _2502 = _2228[6:6];
    assign _2501 = _2228[5:5];
    assign _2500 = _2228[4:4];
    assign _2499 = _2228[3:3];
    assign _2498 = _2228[2:2];
    assign _2497 = _2228[1:1];
    assign _2496 = _2228[0:0];
    always @* begin
        case (_2492)
        0:
            _2504 <= _2496;
        1:
            _2504 <= _2497;
        2:
            _2504 <= _2498;
        3:
            _2504 <= _2499;
        4:
            _2504 <= _2500;
        5:
            _2504 <= _2501;
        6:
            _2504 <= _2502;
        default:
            _2504 <= _2503;
        endcase
    end
    assign _2495 = pin_out[6:6];
    assign _2492 = _499 - _2475;
    assign _2493 = { gnd,
                     _2492 };
    assign _2494 = _2493 < _2478;
    assign _2505 = _2494 ? _2504 : _2495;
    assign _2488 = _2228[7:7];
    assign _2487 = _2228[6:6];
    assign _2486 = _2228[5:5];
    assign _2485 = _2228[4:4];
    assign _2484 = _2228[3:3];
    assign _2483 = _2228[2:2];
    assign _2482 = _2228[1:1];
    assign _2481 = _2228[0:0];
    always @* begin
        case (_2476)
        0:
            _2489 <= _2481;
        1:
            _2489 <= _2482;
        2:
            _2489 <= _2483;
        3:
            _2489 <= _2484;
        4:
            _2489 <= _2485;
        5:
            _2489 <= _2486;
        6:
            _2489 <= _2487;
        default:
            _2489 <= _2488;
        endcase
    end
    assign _2480 = pin_out[7:7];
    assign _2478 = cfg_t0_out_cfg[7:4];
    assign _2303 = _464[7:0];
    assign _2300 = _434 == _2061;
    assign _2298 = _428 & _432;
    assign _2301 = _2298 & _2300;
    assign _2302 = _2301 & _1182;
    assign _2304 = _2302 ? _2303 : cfg_t0_out_cfg;
    assign _58 = _2304;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_out_cfg <= _849;
        else
            cfg_t0_out_cfg <= _58;
    end
    assign _2475 = cfg_t0_out_cfg[2:0];
    assign _2476 = _497 - _2475;
    assign _2477 = { gnd,
                     _2476 };
    assign _2479 = _2477 < _2478;
    assign _2490 = _2479 ? _2489 : _2480;
    assign _2596 = { _2490,
                     _2505,
                     _2520,
                     _2535,
                     _2550,
                     _2565,
                     _2580,
                     _2595 };
    assign _2469 = _2356[7:7];
    assign _2468 = _2356[6:6];
    assign _2467 = _2356[5:5];
    assign _2466 = _2356[4:4];
    assign _2465 = _2356[3:3];
    assign _2464 = _2356[2:2];
    assign _2463 = _2356[1:1];
    assign _2462 = _2356[0:0];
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
    assign _2461 = pin_out[0:0];
    assign _2458 = _511 - _2348;
    assign _2459 = { gnd,
                     _2458 };
    assign _2460 = _2459 < _2351;
    assign _2471 = _2460 ? _2470 : _2461;
    assign _2454 = _2356[7:7];
    assign _2453 = _2356[6:6];
    assign _2452 = _2356[5:5];
    assign _2451 = _2356[4:4];
    assign _2450 = _2356[3:3];
    assign _2449 = _2356[2:2];
    assign _2448 = _2356[1:1];
    assign _2447 = _2356[0:0];
    always @* begin
        case (_2443)
        0:
            _2455 <= _2447;
        1:
            _2455 <= _2448;
        2:
            _2455 <= _2449;
        3:
            _2455 <= _2450;
        4:
            _2455 <= _2451;
        5:
            _2455 <= _2452;
        6:
            _2455 <= _2453;
        default:
            _2455 <= _2454;
        endcase
    end
    assign _2446 = pin_out[1:1];
    assign _2443 = _509 - _2348;
    assign _2444 = { gnd,
                     _2443 };
    assign _2445 = _2444 < _2351;
    assign _2456 = _2445 ? _2455 : _2446;
    assign _2439 = _2356[7:7];
    assign _2438 = _2356[6:6];
    assign _2437 = _2356[5:5];
    assign _2436 = _2356[4:4];
    assign _2435 = _2356[3:3];
    assign _2434 = _2356[2:2];
    assign _2433 = _2356[1:1];
    assign _2432 = _2356[0:0];
    always @* begin
        case (_2428)
        0:
            _2440 <= _2432;
        1:
            _2440 <= _2433;
        2:
            _2440 <= _2434;
        3:
            _2440 <= _2435;
        4:
            _2440 <= _2436;
        5:
            _2440 <= _2437;
        6:
            _2440 <= _2438;
        default:
            _2440 <= _2439;
        endcase
    end
    assign _2431 = pin_out[2:2];
    assign _2428 = _507 - _2348;
    assign _2429 = { gnd,
                     _2428 };
    assign _2430 = _2429 < _2351;
    assign _2441 = _2430 ? _2440 : _2431;
    assign _2424 = _2356[7:7];
    assign _2423 = _2356[6:6];
    assign _2422 = _2356[5:5];
    assign _2421 = _2356[4:4];
    assign _2420 = _2356[3:3];
    assign _2419 = _2356[2:2];
    assign _2418 = _2356[1:1];
    assign _2417 = _2356[0:0];
    always @* begin
        case (_2413)
        0:
            _2425 <= _2417;
        1:
            _2425 <= _2418;
        2:
            _2425 <= _2419;
        3:
            _2425 <= _2420;
        4:
            _2425 <= _2421;
        5:
            _2425 <= _2422;
        6:
            _2425 <= _2423;
        default:
            _2425 <= _2424;
        endcase
    end
    assign _2416 = pin_out[3:3];
    assign _2413 = _505 - _2348;
    assign _2414 = { gnd,
                     _2413 };
    assign _2415 = _2414 < _2351;
    assign _2426 = _2415 ? _2425 : _2416;
    assign _2409 = _2356[7:7];
    assign _2408 = _2356[6:6];
    assign _2407 = _2356[5:5];
    assign _2406 = _2356[4:4];
    assign _2405 = _2356[3:3];
    assign _2404 = _2356[2:2];
    assign _2403 = _2356[1:1];
    assign _2402 = _2356[0:0];
    always @* begin
        case (_2398)
        0:
            _2410 <= _2402;
        1:
            _2410 <= _2403;
        2:
            _2410 <= _2404;
        3:
            _2410 <= _2405;
        4:
            _2410 <= _2406;
        5:
            _2410 <= _2407;
        6:
            _2410 <= _2408;
        default:
            _2410 <= _2409;
        endcase
    end
    assign _2401 = pin_out[4:4];
    assign _2398 = _503 - _2348;
    assign _2399 = { gnd,
                     _2398 };
    assign _2400 = _2399 < _2351;
    assign _2411 = _2400 ? _2410 : _2401;
    assign _2394 = _2356[7:7];
    assign _2393 = _2356[6:6];
    assign _2392 = _2356[5:5];
    assign _2391 = _2356[4:4];
    assign _2390 = _2356[3:3];
    assign _2389 = _2356[2:2];
    assign _2388 = _2356[1:1];
    assign _2387 = _2356[0:0];
    always @* begin
        case (_2383)
        0:
            _2395 <= _2387;
        1:
            _2395 <= _2388;
        2:
            _2395 <= _2389;
        3:
            _2395 <= _2390;
        4:
            _2395 <= _2391;
        5:
            _2395 <= _2392;
        6:
            _2395 <= _2393;
        default:
            _2395 <= _2394;
        endcase
    end
    assign _2386 = pin_out[5:5];
    assign _2383 = _501 - _2348;
    assign _2384 = { gnd,
                     _2383 };
    assign _2385 = _2384 < _2351;
    assign _2396 = _2385 ? _2395 : _2386;
    assign _2379 = _2356[7:7];
    assign _2378 = _2356[6:6];
    assign _2377 = _2356[5:5];
    assign _2376 = _2356[4:4];
    assign _2375 = _2356[3:3];
    assign _2374 = _2356[2:2];
    assign _2373 = _2356[1:1];
    assign _2372 = _2356[0:0];
    always @* begin
        case (_2368)
        0:
            _2380 <= _2372;
        1:
            _2380 <= _2373;
        2:
            _2380 <= _2374;
        3:
            _2380 <= _2375;
        4:
            _2380 <= _2376;
        5:
            _2380 <= _2377;
        6:
            _2380 <= _2378;
        default:
            _2380 <= _2379;
        endcase
    end
    assign _2371 = pin_out[6:6];
    assign _2368 = _499 - _2348;
    assign _2369 = { gnd,
                     _2368 };
    assign _2370 = _2369 < _2351;
    assign _2381 = _2370 ? _2380 : _2371;
    assign _2364 = _2356[7:7];
    assign _2363 = _2356[6:6];
    assign _2362 = _2356[5:5];
    assign _2361 = _2356[4:4];
    assign _2360 = _2356[3:3];
    assign _2359 = _2356[2:2];
    assign _2358 = _2356[1:1];
    assign _2357 = _2356[0:0];
    always @* begin
        case (_2349)
        0:
            _2365 <= _2357;
        1:
            _2365 <= _2358;
        2:
            _2365 <= _2359;
        3:
            _2365 <= _2360;
        4:
            _2365 <= _2361;
        5:
            _2365 <= _2362;
        6:
            _2365 <= _2363;
        default:
            _2365 <= _2364;
        endcase
    end
    assign _2353 = pin_out[7:7];
    assign _2351 = cfg_t0_set_cfg[7:4];
    assign _2310 = _464[7:0];
    assign _2307 = _434 == _2070;
    assign _2305 = _428 & _432;
    assign _2308 = _2305 & _2307;
    assign _2309 = _2308 & _1182;
    assign _2311 = _2309 ? _2310 : cfg_t0_set_cfg;
    assign _59 = _2311;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_set_cfg <= _849;
        else
            cfg_t0_set_cfg <= _59;
    end
    assign _2348 = cfg_t0_set_cfg[2:0];
    assign _2349 = _497 - _2348;
    assign _2350 = { gnd,
                     _2349 };
    assign _2352 = _2350 < _2351;
    assign _2366 = _2352 ? _2365 : _2353;
    assign _2472 = { _2366,
                     _2381,
                     _2396,
                     _2411,
                     _2426,
                     _2441,
                     _2456,
                     _2471 };
    assign _2345 = _1444 == _8561;
    assign _2342 = _1220 == _499;
    assign _2343 = _1438 & _2342;
    assign _2346 = _2343 & _2345;
    assign _2473 = _2346 ? _2472 : pin_out;
    assign _2338 = _1519 == _507;
    assign _2339 = _1525 & _2338;
    assign _2335 = _1220 == _501;
    assign _2336 = _1438 & _2335;
    assign _2340 = _2336 & _2339;
    assign _2597 = _2340 ? _2596 : _2473;
    assign _2330 = _247[8:7];
    assign _2332 = _2330 == _8561;
    assign _2328 = _1220 == _505;
    assign _2329 = _1438 & _2328;
    assign _2333 = _2329 & _2332;
    assign _2727 = _2333 ? _2726 : _2597;
    assign _2728 = _2727[7:7];
    assign _2324 = cfg_t0_sideset[5:4];
    assign _2325 = { _8561,
                     _2324 };
    assign _2317 = _464[5:0];
    assign _2313 = 7'b1001100;
    assign _2314 = _434 == _2313;
    assign _2312 = _428 & _432;
    assign _2315 = _2312 & _2314;
    assign _2316 = _2315 & _1182;
    assign _2318 = _2316 ? _2317 : cfg_t0_sideset;
    assign _60 = _2318;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_sideset <= _1099;
        else
            cfg_t0_sideset <= _60;
    end
    assign _2320 = cfg_t0_sideset[2:0];
    assign _2321 = _497 - _2320;
    assign _2322 = { gnd,
                     _2321 };
    assign _2326 = _2322 < _2325;
    assign _2757 = _2326 ? _2756 : _2728;
    assign _2877 = { _2757,
                     _2774,
                     _2791,
                     _2808,
                     _2825,
                     _2842,
                     _2859,
                     _2876 };
    assign _2878 = _1215 ? pin_out : _2877;
    assign _2879 = _1209 ? pin_out : _2878;
    assign _2880 = _1203 ? pin_out : _2879;
    assign _61 = _2880;
    assign _3020 = _3018 == _8561;
    assign _3016 = _2915 == _499;
    assign _3017 = _2993 & _3016;
    assign _3021 = _3017 & _3020;
    assign _3148 = _3021 ? _3147 : _61;
    assign _3012 = _3004 == _507;
    assign _3013 = _3010 & _3012;
    assign _3002 = _2915 == _501;
    assign _3003 = _2993 & _3002;
    assign _3014 = _3003 & _3013;
    assign _3299 = _3014 ? _3298 : _3148;
    assign _2997 = _193[8:7];
    assign _2999 = _2997 == _8561;
    assign _2995 = _2915 == _505;
    assign _2996 = _2993 & _2995;
    assign _3000 = _2996 & _2999;
    assign _3488 = _3000 ? _3487 : _3299;
    assign _3489 = _3488[7:7];
    assign _2909 = { _8561,
                     _2908 };
    assign _2904 = cfg_t1_sideset[2:0];
    assign _2905 = _497 - _2904;
    assign _2906 = { gnd,
                     _2905 };
    assign _2910 = _2906 < _2909;
    assign _3518 = _2910 ? _3517 : _3489;
    assign _3638 = { _3518,
                     _3535,
                     _3552,
                     _3569,
                     _3586,
                     _3603,
                     _3620,
                     _3637 };
    assign _3639 = _2902 ? _61 : _3638;
    assign _3640 = _2896 ? _61 : _3639;
    assign _3641 = _2890 ? _61 : _3640;
    assign _62 = _3641;
    assign _3781 = _3779 == _8561;
    assign _3777 = _3676 == _499;
    assign _3778 = _3754 & _3777;
    assign _3782 = _3778 & _3781;
    assign _3909 = _3782 ? _3908 : _62;
    assign _3773 = _3765 == _507;
    assign _3774 = _3771 & _3773;
    assign _3763 = _3676 == _501;
    assign _3764 = _3754 & _3763;
    assign _3775 = _3764 & _3774;
    assign _4060 = _3775 ? _4059 : _3909;
    assign _3758 = _130[8:7];
    assign _3760 = _3758 == _8561;
    assign _3756 = _3676 == _505;
    assign _3757 = _3754 & _3756;
    assign _3761 = _3757 & _3760;
    assign _4249 = _3761 ? _4248 : _4060;
    assign _4250 = _4249[7:7];
    assign _3670 = { _8561,
                     _3669 };
    assign _3665 = cfg_t2_sideset[2:0];
    assign _3666 = _497 - _3665;
    assign _3667 = { gnd,
                     _3666 };
    assign _3671 = _3667 < _3670;
    assign _4279 = _3671 ? _4278 : _4250;
    assign _4399 = { _4279,
                     _4296,
                     _4313,
                     _4330,
                     _4347,
                     _4364,
                     _4381,
                     _4398 };
    assign _4400 = _3663 ? _62 : _4399;
    assign _4401 = _3657 ? _62 : _4400;
    assign _4402 = _3651 ? _62 : _4401;
    assign _63 = _4402;
    assign _7791 = _4527 == _8561;
    assign _7788 = _4443 == _499;
    assign _7789 = _4521 & _7788;
    assign _7792 = _7789 & _7791;
    assign _7916 = _7792 ? _7915 : _63;
    assign _7784 = _4602 == _507;
    assign _7785 = _4608 & _7784;
    assign _7781 = _4443 == _501;
    assign _7782 = _4521 & _7781;
    assign _7786 = _7782 & _7785;
    assign _8040 = _7786 ? _8039 : _7916;
    assign _7776 = _228[8:7];
    assign _7778 = _7776 == _8561;
    assign _7774 = _4443 == _505;
    assign _7775 = _4521 & _7774;
    assign _7779 = _7775 & _7778;
    assign _8170 = _7779 ? _8169 : _8040;
    assign _8171 = _8170[7:7];
    assign _7771 = { _8561,
                     _7730 };
    assign _7767 = cfg_t3_sideset[2:0];
    assign _7768 = _497 - _7767;
    assign _7769 = { gnd,
                     _7768 };
    assign _7772 = _7769 < _7771;
    assign _8199 = _7772 ? _8198 : _8171;
    assign _8319 = { _8199,
                     _8216,
                     _8233,
                     _8250,
                     _8267,
                     _8284,
                     _8301,
                     _8318 };
    assign _7743 = t3_delay_left - _8486;
    assign _7737 = _7735[3:2];
    assign _7738 = { _8561,
                     _7737 };
    assign _7732 = _7730[0:0];
    assign _7735 = _7732 ? _8478 : _8477;
    assign _4408 = _464[5:0];
    assign _4404 = 7'b1011100;
    assign _4405 = _434 == _4404;
    assign _4403 = _428 & _432;
    assign _4406 = _4403 & _4405;
    assign _4407 = _4406 & _2049;
    assign _4409 = _4407 ? _4408 : cfg_t3_sideset;
    assign _64 = _4409;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_sideset <= _1099;
        else
            cfg_t3_sideset <= _64;
    end
    assign _7730 = cfg_t3_sideset[5:4];
    assign _7731 = _7730[1:1];
    assign _7739 = _7731 ? _7738 : _7735;
    assign _7729 = _228[12:9];
    assign _7740 = _7729 & _7739;
    assign _4518 = _4517 & _958;
    assign _4483 = ~ _4475;
    assign _4482 = _4443 == _503;
    assign _4484 = _4482 & _4483;
    assign _4485 = _4484 & _958;
    assign _4474 = _4443 == _503;
    assign _4476 = _4474 & _4475;
    assign _4479 = _4476 & _4478;
    assign _4471 = ~ _4470;
    assign _4458 = ~ _4457;
    assign _7713 = _228[5:0];
    assign _4415 = _464[7:0];
    assign _4411 = 7'b1010001;
    assign _4412 = _434 == _4411;
    assign _4410 = _428 & _432;
    assign _4413 = _4410 & _4412;
    assign _4414 = _4413 & _2049;
    assign _4416 = _4414 ? _4415 : cfg_t3_start;
    assign _65 = _4416;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_start <= _283;
        else
            cfg_t3_start <= _65;
    end
    assign _4536 = cfg_t3_start[7:6];
    assign _4530 = _228[1:0];
    assign _4529 = _4527 == _1445;
    assign _4531 = _4529 ? _4530 : t3_page;
    assign _4526 = _4443 == _499;
    assign _4532 = _4526 ? _4531 : t3_page;
    assign _4533 = _4521 ? _4532 : t3_page;
    assign _4534 = _4438 ? t3_page : _4533;
    assign _4535 = _4432 ? t3_page : _4534;
    assign _4537 = _4426 ? _4536 : _4535;
    assign _66 = _4537;
    assign _67 = _66;
    always @(posedge _268) begin
        if (_266)
            t3_page <= _8561;
        else
            t3_page <= _67;
    end
    assign _7714 = { t3_page,
                     _7713 };
    assign _4543 = _464[7:0];
    assign _4539 = 7'b1010110;
    assign _4540 = _434 == _4539;
    assign _4538 = _428 & _432;
    assign _4541 = _4538 & _4540;
    assign _4542 = _4541 & _2049;
    assign _4544 = _4542 ? _4543 : cfg_t3_timeout_vector;
    assign _68 = _4544;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_timeout_vector <= _283;
        else
            cfg_t3_timeout_vector <= _68;
    end
    assign _7712 = _4443 == _511;
    assign _7715 = _7712 ? _7714 : cfg_t3_timeout_vector;
    assign _7710 = t3_pc + _577;
    assign _4553 = _4467 - _1469;
    assign _4554 = _4551 ? _4553 : t3_wait_count;
    assign _4555 = _4438 ? t3_wait_count : _4554;
    assign _4556 = _4432 ? t3_wait_count : _4555;
    assign _4558 = _4426 ? _600 : _4556;
    assign _69 = _4558;
    assign _70 = _69;
    always @(posedge _268) begin
        if (_266)
            t3_wait_count <= _600;
        else
            t3_wait_count <= _70;
    end
    assign _4560 = 7'b1011011;
    assign _4561 = _434 == _4560;
    assign _4559 = _428 & _432;
    assign _4562 = _4559 & _4561;
    assign _4563 = _4562 & _2049;
    assign _4564 = _4563 ? _464 : cfg_t3_timeout;
    assign _71 = _4564;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_timeout <= _600;
        else
            cfg_t3_timeout <= _71;
    end
    assign _4550 = ~ _4469;
    assign _4547 = ~ _4457;
    assign _4546 = _4443 == _509;
    assign _4548 = _4546 & _4547;
    assign _4549 = _4548 & _4460;
    assign _4551 = _4549 & _4550;
    assign _4566 = _4551 ? _1482 : t3_waiting;
    assign _4568 = _4521 ? _1164 : _4566;
    assign _4569 = _4438 ? t3_waiting : _4568;
    assign _4570 = _4432 ? t3_waiting : _4569;
    assign _4572 = _4426 ? _1164 : _4570;
    assign _72 = _4572;
    assign _73 = _72;
    always @(posedge _268) begin
        if (_266)
            t3_waiting <= _1164;
        else
            t3_waiting <= _73;
    end
    assign _4467 = t3_waiting ? t3_wait_count : cfg_t3_timeout;
    assign _4469 = _4467 == _600;
    assign _4460 = _228[4:4];
    assign _4470 = _4460 & _4469;
    assign _4456 = _228[8:8];
    assign _4454 = _1363[7:7];
    assign _4453 = _1363[6:6];
    assign _4452 = _1363[5:5];
    assign _4451 = _1363[4:4];
    assign _4450 = _1363[3:3];
    assign _4449 = _1363[2:2];
    assign _4448 = _1363[1:1];
    assign _4447 = _1363[0:0];
    assign _4446 = _228[7:5];
    always @* begin
        case (_4446)
        0:
            _4455 <= _4447;
        1:
            _4455 <= _4448;
        2:
            _4455 <= _4449;
        3:
            _4455 <= _4450;
        4:
            _4455 <= _4451;
        5:
            _4455 <= _4452;
        6:
            _4455 <= _4453;
        default:
            _4455 <= _4454;
        endcase
    end
    assign _4457 = _4455 == _4456;
    assign _7705 = ~ _4457;
    assign _7704 = _4443 == _509;
    assign _7706 = _7704 & _7705;
    assign _7707 = _7706 & _4470;
    assign _7700 = t3_isr_count < cfg_t3_threshold;
    assign _7699 = t3_osr_count < cfg_t3_threshold;
    assign _7697 = t3_x == t3_y;
    assign _7698 = ~ _7697;
    assign _7694 = t3_y == _600;
    assign _7695 = ~ _7694;
    assign _7696 = ~ _7695;
    assign _7679 = t3_x - _1469;
    assign _7677 = _7643 == _507;
    assign _7680 = _7677 ? _7679 : t3_x;
    assign _7673 = _7638 == _351;
    assign _7674 = _7673 ? _4702 : t3_x;
    assign _7668 = _4602 == _511;
    assign _7669 = _7668 ? _7466 : t3_x;
    assign _7670 = _4608 ? _7669 : t3_x;
    assign _7664 = _4527 == _351;
    assign _7665 = _7664 ? _7630 : t3_x;
    assign _7621 = ~ _7617;
    assign _7620 = _7615 | _7617;
    assign _7619 = _7615 & _7617;
    assign _7616 = _228[4:4];
    assign _7617 = _7616 ? t3_y : t3_x;
    assign _7647 = t3_y - _1469;
    assign _7645 = _7643 == _503;
    assign _7648 = _7645 ? _7647 : t3_y;
    assign _7638 = _228[8:7];
    assign _7640 = _7638 == _354;
    assign _7641 = _7640 ? _4702 : t3_y;
    assign _7458 = cfg_t3_shift[4:4];
    assign _7459 = { _7458,
                     _7458 };
    assign _7460 = { _7459,
                     _7459 };
    assign _7461 = { _7460,
                     _7460 };
    assign _7462 = { _7461,
                     _7461 };
    assign _7463 = { _7462,
                     _7462 };
    assign _4574 = 7'b1110011;
    assign _4575 = _434 == _4574;
    assign _4573 = _428 & _432;
    assign _4576 = _4573 & _4575;
    assign _4577 = _4576 & _2049;
    assign _4578 = _4577 ? _464 : cfg_t3_crc_init_lo;
    assign _74 = _4578;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_crc_init_lo <= _600;
        else
            cfg_t3_crc_init_lo <= _74;
    end
    assign _4580 = 7'b1110100;
    assign _4581 = _434 == _4580;
    assign _4579 = _428 & _432;
    assign _4582 = _4579 & _4581;
    assign _4583 = _4582 & _2049;
    assign _4584 = _4583 ? _464 : cfg_t3_crc_init_hi;
    assign _75 = _4584;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_crc_init_hi <= _600;
        else
            cfg_t3_crc_init_hi <= _75;
    end
    assign _4863 = { cfg_t3_crc_init_hi,
                     cfg_t3_crc_init_lo };
    assign _4860 = t3_crc[31:16];
    assign _4861 = { _600,
                     _4860 };
    assign _4862 = _4612 ? _4861 : _4857;
    assign _4864 = _4610 ? _4863 : _4862;
    assign _4865 = _4608 ? _4864 : _4857;
    assign _4858 = _4443 == _501;
    assign _4866 = _4858 ? _4865 : _4857;
    assign _4846 = _4826[15:15];
    assign _4845 = _4826[14:14];
    assign _4844 = _4826[13:13];
    assign _4843 = _4826[12:12];
    assign _4842 = _4826[11:11];
    assign _4841 = _4826[10:10];
    assign _4840 = _4826[9:9];
    assign _4839 = _4826[8:8];
    assign _4838 = _4826[7:7];
    assign _4837 = _4826[6:6];
    assign _4836 = _4826[5:5];
    assign _4835 = _4826[4:4];
    assign _4834 = _4826[3:3];
    assign _4833 = _4826[2:2];
    assign _4832 = _4826[1:1];
    assign _4831 = _4826[0:0];
    assign _4829 = _4511 - _1745;
    assign _4830 = _4829[3:0];
    always @* begin
        case (_4830)
        0:
            _4847 <= _4831;
        1:
            _4847 <= _4832;
        2:
            _4847 <= _4833;
        3:
            _4847 <= _4834;
        4:
            _4847 <= _4835;
        5:
            _4847 <= _4836;
        6:
            _4847 <= _4837;
        7:
            _4847 <= _4838;
        8:
            _4847 <= _4839;
        9:
            _4847 <= _4840;
        10:
            _4847 <= _4841;
        11:
            _4847 <= _4842;
        12:
            _4847 <= _4843;
        13:
            _4847 <= _4844;
        14:
            _4847 <= _4845;
        default:
            _4847 <= _4846;
        endcase
    end
    assign _4825 = _4824 & _4670;
    assign _4698 = _4696[31:16];
    assign _4699 = { _600,
                     _4698 };
    assign _4694 = _4692[31:8];
    assign _4695 = { _283,
                     _4694 };
    assign _4690 = _4688[31:4];
    assign _4691 = { _1124,
                     _4690 };
    assign _4686 = _4684[31:2];
    assign _4687 = { _8561,
                     _4686 };
    assign _4682 = _4680[31:1];
    assign _4683 = { _1164,
                     _4682 };
    assign _4680 = { _600,
                     t3_osr };
    assign _4678 = _4673[0:0];
    assign _4684 = _4678 ? _4683 : _4680;
    assign _4677 = _4673[1:1];
    assign _4688 = _4677 ? _4687 : _4684;
    assign _4676 = _4673[2:2];
    assign _4692 = _4676 ? _4691 : _4688;
    assign _4675 = _4673[3:3];
    assign _4696 = _4675 ? _4695 : _4692;
    assign _4673 = _1589 - _4511;
    assign _4674 = _4673[4:4];
    assign _4700 = _4674 ? _4699 : _4696;
    assign _4701 = _4700[15:0];
    assign _4671 = t3_osr & _4670;
    assign _4702 = _4639 ? _4701 : _4671;
    assign _4826 = _4624 ? _4825 : _4702;
    assign _4827 = _4826[0:0];
    assign _4641 = _4624 ? _4640 : _4639;
    assign _4848 = _4641 ? _4847 : _4827;
    assign _4638 = t3_crc[0:0];
    assign _4849 = _4638 ^ _4848;
    assign _4850 = { _4849,
                     _4849 };
    assign _4851 = { _4850,
                     _4850 };
    assign _4852 = { _4851,
                     _4851 };
    assign _4853 = { _4852,
                     _4852 };
    assign _4854 = { _4853,
                     _4853 };
    assign _4586 = 7'b1110001;
    assign _4587 = _434 == _4586;
    assign _4585 = _428 & _432;
    assign _4588 = _4585 & _4587;
    assign _4589 = _4588 & _2049;
    assign _4590 = _4589 ? _464 : cfg_t3_crc_poly_lo;
    assign _76 = _4590;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_crc_poly_lo <= _600;
        else
            cfg_t3_crc_poly_lo <= _76;
    end
    assign _4592 = 7'b1110010;
    assign _4593 = _434 == _4592;
    assign _4591 = _428 & _432;
    assign _4594 = _4591 & _4593;
    assign _4595 = _4594 & _2049;
    assign _4596 = _4595 ? _464 : cfg_t3_crc_poly_hi;
    assign _77 = _4596;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_crc_poly_hi <= _600;
        else
            cfg_t3_crc_poly_hi <= _77;
    end
    assign _4637 = { cfg_t3_crc_poly_hi,
                     cfg_t3_crc_poly_lo };
    assign _4855 = _4637 & _4854;
    assign _4635 = t3_crc[31:1];
    assign _4636 = { _1164,
                     _4635 };
    assign _4856 = _4636 ^ _4855;
    assign _4628 = _4443 == _507;
    assign _4626 = _4443 == _505;
    assign _4624 = cfg_t3_shift[5:5];
    assign _4629 = _4624 ? _4628 : _4626;
    assign _4612 = _4605 == _499;
    assign _4613 = _4612 ? gnd : t3_crc_run;
    assign _4610 = _4602 == _499;
    assign _4615 = _4610 ? _1482 : _4613;
    assign _4616 = _4608 ? _4615 : t3_crc_run;
    assign _4601 = _4443 == _501;
    assign _4617 = _4601 ? _4616 : t3_crc_run;
    assign _4618 = _4521 ? _4617 : t3_crc_run;
    assign _4619 = _4438 ? t3_crc_run : _4618;
    assign _4620 = _4432 ? t3_crc_run : _4619;
    assign _4622 = _4426 ? _1482 : _4620;
    assign _78 = _4622;
    assign _79 = _78;
    always @(posedge _268) begin
        if (_266)
            t3_crc_run <= _1164;
        else
            t3_crc_run <= _79;
    end
    assign _4623 = _4521 & t3_crc_run;
    assign _4630 = _4623 & _4629;
    assign _4857 = _4630 ? _4856 : t3_crc;
    assign _4867 = _4521 ? _4866 : _4857;
    assign _4868 = _4438 ? t3_crc : _4867;
    assign _4869 = _4432 ? t3_crc : _4868;
    assign _4870 = _4426 ? _4863 : _4869;
    assign _80 = _4870;
    assign _81 = _80;
    always @(posedge _268) begin
        if (_266)
            t3_crc <= _1549;
        else
            t3_crc <= _81;
    end
    assign _7464 = t3_crc ^ _7463;
    assign _7465 = _7464[15:0];
    assign _7523 = _7522[15:0];
    assign _7525 = { _7523,
                     _600 };
    assign _7519 = _7518[23:0];
    assign _7521 = { _7519,
                     _283 };
    assign _7515 = _7514[27:0];
    assign _7517 = { _7515,
                     _1124 };
    assign _7511 = _7510[29:0];
    assign _7513 = { _7511,
                     _8561 };
    assign _7507 = _7506[30:0];
    assign _7509 = { _7507,
                     _1164 };
    assign _7506 = { _600,
                     t3_osr };
    assign _7504 = _4511[0:0];
    assign _7510 = _7504 ? _7509 : _7506;
    assign _7503 = _4511[1:1];
    assign _7514 = _7503 ? _7513 : _7510;
    assign _7502 = _4511[2:2];
    assign _7518 = _7502 ? _7517 : _7514;
    assign _7501 = _4511[3:3];
    assign _7522 = _7501 ? _7521 : _7518;
    assign _7500 = _4511[4:4];
    assign _7526 = _7500 ? _7525 : _7522;
    assign _7527 = _7526[15:0];
    assign _7496 = _7494[31:16];
    assign _7497 = { _600,
                     _7496 };
    assign _7492 = _7490[31:8];
    assign _7493 = { _283,
                     _7492 };
    assign _7488 = _7486[31:4];
    assign _7489 = { _1124,
                     _7488 };
    assign _7484 = _7482[31:2];
    assign _7485 = { _8561,
                     _7484 };
    assign _7480 = _7478[31:1];
    assign _7481 = { _1164,
                     _7480 };
    assign _7478 = { _600,
                     t3_osr };
    assign _7476 = _4511[0:0];
    assign _7482 = _7476 ? _7481 : _7478;
    assign _7475 = _4511[1:1];
    assign _7486 = _7475 ? _7485 : _7482;
    assign _7474 = _4511[2:2];
    assign _7490 = _7474 ? _7489 : _7486;
    assign _7473 = _4511[3:3];
    assign _7494 = _7473 ? _7493 : _7490;
    assign _7472 = _4511[4:4];
    assign _7498 = _7472 ? _7497 : _7494;
    assign _7499 = _7498[15:0];
    assign _4639 = cfg_t3_shift[0:0];
    assign _7528 = _4639 ? _7527 : _7499;
    assign _7529 = _7390 ? _7449 : _7528;
    assign _7470 = _4475 ? _7449 : _7450;
    assign _7454 = _4602 == _503;
    assign _7467 = _7454 ? _7466 : _7450;
    assign _7468 = _4608 ? _7467 : _7450;
    assign _7453 = _4443 == _501;
    assign _7469 = _7453 ? _7468 : _7450;
    assign _7452 = _4443 == _503;
    assign _7471 = _7452 ? _7470 : _7469;
    assign _7451 = _4443 == _505;
    assign _7530 = _7451 ? _7529 : _7471;
    assign _7446 = t3_tx_wr == _1445;
    assign _7447 = _4890 & _7446;
    always @(posedge _268) begin
        if (_266)
            t3_tx_mem_3 <= _600;
        else
            if (_7447)
                t3_tx_mem_3 <= _7424;
    end
    assign _7440 = t3_tx_wr == _354;
    assign _7441 = _4890 & _7440;
    always @(posedge _268) begin
        if (_266)
            t3_tx_mem_2 <= _600;
        else
            if (_7441)
                t3_tx_mem_2 <= _7424;
    end
    assign _7434 = t3_tx_wr == _351;
    assign _7435 = _4890 & _7434;
    always @(posedge _268) begin
        if (_266)
            t3_tx_mem_1 <= _600;
        else
            if (_7435)
                t3_tx_mem_1 <= _7424;
    end
    assign _4895 = t3_tx_wr + _351;
    assign _4896 = _4890 ? _4895 : t3_tx_wr;
    assign _82 = _4896;
    always @(posedge _268) begin
        if (_266)
            t3_tx_wr <= _8561;
        else
            t3_tx_wr <= _82;
    end
    assign _7428 = t3_tx_wr == _8561;
    assign _7429 = _4890 & _7428;
    assign _983 = t3_rx_wr == _1445;
    assign _984 = _960 & _983;
    always @(posedge _268) begin
        if (_266)
            t3_rx_mem_3 <= _600;
        else
            if (_984)
                t3_rx_mem_3 <= _84;
    end
    assign _977 = t3_rx_wr == _354;
    assign _978 = _960 & _977;
    always @(posedge _268) begin
        if (_266)
            t3_rx_mem_2 <= _600;
        else
            if (_978)
                t3_rx_mem_2 <= _84;
    end
    assign _971 = t3_rx_wr == _351;
    assign _972 = _960 & _971;
    always @(posedge _268) begin
        if (_266)
            t3_rx_mem_1 <= _600;
        else
            if (_972)
                t3_rx_mem_1 <= _84;
    end
    assign _4898 = t3_rx_wr + _351;
    assign _4899 = _960 ? _4898 : t3_rx_wr;
    assign _83 = _4899;
    always @(posedge _268) begin
        if (_266)
            t3_rx_wr <= _8561;
        else
            t3_rx_wr <= _83;
    end
    assign _965 = t3_rx_wr == _8561;
    assign _966 = _960 & _965;
    assign _5079 = _5078[15:0];
    assign _5081 = { _5079,
                     _600 };
    assign _5075 = _5074[23:0];
    assign _5077 = { _5075,
                     _283 };
    assign _5071 = _5070[27:0];
    assign _5073 = { _5071,
                     _1124 };
    assign _5067 = _5066[29:0];
    assign _5069 = { _5067,
                     _8561 };
    assign _5065 = 32'b11111111111111111111111111111110;
    assign _5064 = 32'b11111111111111111111111111111111;
    assign _5063 = _4971[0:0];
    assign _5066 = _5063 ? _5065 : _5064;
    assign _5062 = _4971[1:1];
    assign _5070 = _5062 ? _5069 : _5066;
    assign _5061 = _4971[2:2];
    assign _5074 = _5061 ? _5073 : _5070;
    assign _5060 = _4971[3:3];
    assign _5078 = _5060 ? _5077 : _5074;
    assign _5059 = _4971[4:4];
    assign _5082 = _5059 ? _5081 : _5078;
    assign _5083 = _5082[15:0];
    assign _5084 = ~ _5083;
    assign _5085 = _5036 & _5084;
    assign _5055 = _5053[31:16];
    assign _5056 = { _600,
                     _5055 };
    assign _5051 = _5049[31:8];
    assign _5052 = { _283,
                     _5051 };
    assign _5047 = _5045[31:4];
    assign _5048 = { _1124,
                     _5047 };
    assign _5043 = _5041[31:2];
    assign _5044 = { _8561,
                     _5043 };
    assign _5039 = _5037[31:1];
    assign _5040 = { _1164,
                     _5039 };
    assign _5037 = { _600,
                     _5036 };
    assign _4977 = _4972[0:0];
    assign _5041 = _4977 ? _5040 : _5037;
    assign _4976 = _4972[1:1];
    assign _5045 = _4976 ? _5044 : _5041;
    assign _4975 = _4972[2:2];
    assign _5049 = _4975 ? _5048 : _5045;
    assign _4974 = _4972[3:3];
    assign _5053 = _4974 ? _5052 : _5049;
    assign _4972 = _1589 - _4971;
    assign _4973 = _4972[4:4];
    assign _5057 = _4973 ? _5056 : _5053;
    assign _5058 = _5057[15:0];
    assign _5086 = _4640 ? _5085 : _5058;
    assign _4955 = _4954[15:0];
    assign _4957 = { _4955,
                     _600 };
    assign _4951 = _4950[23:0];
    assign _4953 = { _4951,
                     _283 };
    assign _4947 = _4946[27:0];
    assign _4949 = { _4947,
                     _1124 };
    assign _4943 = _4942[29:0];
    assign _4945 = { _4943,
                     _8561 };
    assign _4939 = t3_isr_count[0:0];
    assign _4942 = _4939 ? _5065 : _5064;
    assign _4938 = t3_isr_count[1:1];
    assign _4946 = _4938 ? _4945 : _4942;
    assign _4937 = t3_isr_count[2:2];
    assign _4950 = _4937 ? _4949 : _4946;
    assign _4936 = t3_isr_count[3:3];
    assign _4954 = _4936 ? _4953 : _4950;
    assign _4935 = t3_isr_count[4:4];
    assign _4958 = _4935 ? _4957 : _4954;
    assign _4959 = _4958[15:0];
    assign _4960 = ~ _4959;
    assign _4961 = t3_isr & _4960;
    assign _4931 = _4929[31:16];
    assign _4932 = { _600,
                     _4931 };
    assign _4927 = _4925[31:8];
    assign _4928 = { _283,
                     _4927 };
    assign _4923 = _4921[31:4];
    assign _4924 = { _1124,
                     _4923 };
    assign _4919 = _4917[31:2];
    assign _4920 = { _8561,
                     _4919 };
    assign _4915 = _4913[31:1];
    assign _4916 = { _1164,
                     _4915 };
    assign _4913 = { _600,
                     t3_isr };
    assign _4908 = _4903[0:0];
    assign _4917 = _4908 ? _4916 : _4913;
    assign _4907 = _4903[1:1];
    assign _4921 = _4907 ? _4920 : _4917;
    assign _4906 = _4903[2:2];
    assign _4925 = _4906 ? _4924 : _4921;
    assign _4905 = _4903[3:3];
    assign _4929 = _4905 ? _4928 : _4925;
    assign _4903 = _1589 - t3_isr_count;
    assign _4904 = _4903[4:4];
    assign _4933 = _4904 ? _4932 : _4929;
    assign _4934 = _4933[15:0];
    assign _4962 = _4640 ? _4961 : _4934;
    assign _4901 = _4443 == _507;
    assign _5087 = _4901 ? _5086 : _4962;
    assign _84 = _5087;
    always @(posedge _268) begin
        if (_266)
            t3_rx_mem_0 <= _600;
        else
            if (_966)
                t3_rx_mem_0 <= _84;
    end
    assign _5132 = t3_rx_rd + _351;
    assign _5113 = t3_rx_level == _511;
    assign _5114 = ~ _5113;
    assign _5109 = _2092 == _1445;
    assign _5110 = _257 & _5109;
    assign _5104 = _2092 == _1445;
    assign _5102 = _1035 == _354;
    assign _5105 = _5102 & _5104;
    assign _5106 = ~ _5105;
    assign _5116 = { _8561,
                     _5115 };
    assign _959 = ~ _958;
    assign _5095 = _4521 & _4517;
    assign _958 = t3_rx_level == _503;
    assign _5093 = ~ _958;
    assign _5091 = ~ _4475;
    assign _5089 = _4443 == _503;
    assign _5090 = _4442 & _5089;
    assign _5092 = _5090 & _5091;
    assign _5094 = _5092 & _5093;
    assign _5096 = _5094 | _5095;
    assign _85 = _5096;
    assign _960 = _85 & _959;
    assign _5098 = { _8561,
                     _960 };
    assign _5099 = t3_rx_level + _5098;
    assign _5117 = _5099 - _5116;
    assign _86 = _5117;
    always @(posedge _268) begin
        if (_266)
            t3_rx_level <= _511;
        else
            t3_rx_level <= _86;
    end
    assign _5128 = t3_rx_level == _511;
    assign _5129 = ~ _5128;
    assign _5125 = cfg_pair == _1482;
    assign _5121 = 7'b1011001;
    assign _5122 = _605 == _5121;
    assign _5118 = _604[7:7];
    assign _5119 = ~ _5118;
    assign _5120 = _1170 & _5119;
    assign _5123 = _5120 & _5122;
    assign _5126 = _5123 & _5125;
    assign _5130 = _5126 & _5129;
    assign _87 = _5130;
    assign _5107 = _87 & _5106;
    assign _5111 = _5107 | _5110;
    assign _5115 = _5111 & _5114;
    assign _5133 = _5115 ? _5132 : t3_rx_rd;
    assign _88 = _5133;
    always @(posedge _268) begin
        if (_266)
            t3_rx_rd <= _8561;
        else
            t3_rx_rd <= _88;
    end
    always @* begin
        case (t3_rx_rd)
        0:
            _986 <= t3_rx_mem_0;
        1:
            _986 <= t3_rx_mem_1;
        2:
            _986 <= t3_rx_mem_2;
        default:
            _986 <= t3_rx_mem_3;
        endcase
    end
    assign _762 = t2_rx_wr == _1445;
    assign _763 = _739 & _762;
    always @(posedge _268) begin
        if (_266)
            t2_rx_mem_3 <= _600;
        else
            if (_763)
                t2_rx_mem_3 <= _90;
    end
    assign _756 = t2_rx_wr == _354;
    assign _757 = _739 & _756;
    always @(posedge _268) begin
        if (_266)
            t2_rx_mem_2 <= _600;
        else
            if (_757)
                t2_rx_mem_2 <= _90;
    end
    assign _750 = t2_rx_wr == _351;
    assign _751 = _739 & _750;
    always @(posedge _268) begin
        if (_266)
            t2_rx_mem_1 <= _600;
        else
            if (_751)
                t2_rx_mem_1 <= _90;
    end
    assign _5135 = t2_rx_wr + _351;
    assign _5136 = _739 ? _5135 : t2_rx_wr;
    assign _89 = _5136;
    always @(posedge _268) begin
        if (_266)
            t2_rx_wr <= _8561;
        else
            t2_rx_wr <= _89;
    end
    assign _744 = t2_rx_wr == _8561;
    assign _745 = _739 & _744;
    assign _5430 = _5429[15:0];
    assign _5432 = { _5430,
                     _600 };
    assign _5426 = _5425[23:0];
    assign _5428 = { _5426,
                     _283 };
    assign _5422 = _5421[27:0];
    assign _5424 = { _5422,
                     _1124 };
    assign _5418 = _5417[29:0];
    assign _5420 = { _5418,
                     _8561 };
    assign _5414 = _5206[0:0];
    assign _5417 = _5414 ? _5065 : _5064;
    assign _5413 = _5206[1:1];
    assign _5421 = _5413 ? _5420 : _5417;
    assign _5412 = _5206[2:2];
    assign _5425 = _5412 ? _5424 : _5421;
    assign _5411 = _5206[3:3];
    assign _5429 = _5411 ? _5428 : _5425;
    assign _5410 = _5206[4:4];
    assign _5433 = _5410 ? _5432 : _5429;
    assign _5434 = _5433[15:0];
    assign _5435 = ~ _5434;
    assign _5436 = _5387 & _5435;
    assign _5406 = _5404[31:16];
    assign _5407 = { _600,
                     _5406 };
    assign _5402 = _5400[31:8];
    assign _5403 = { _283,
                     _5402 };
    assign _5398 = _5396[31:4];
    assign _5399 = { _1124,
                     _5398 };
    assign _5394 = _5392[31:2];
    assign _5395 = { _8561,
                     _5394 };
    assign _5390 = _5388[31:1];
    assign _5391 = { _1164,
                     _5390 };
    assign _5388 = { _600,
                     _5387 };
    assign _5212 = _5207[0:0];
    assign _5392 = _5212 ? _5391 : _5388;
    assign _5211 = _5207[1:1];
    assign _5396 = _5211 ? _5395 : _5392;
    assign _5210 = _5207[2:2];
    assign _5400 = _5210 ? _5399 : _5396;
    assign _5209 = _5207[3:3];
    assign _5404 = _5209 ? _5403 : _5400;
    assign _5207 = _1589 - _5206;
    assign _5208 = _5207[4:4];
    assign _5408 = _5208 ? _5407 : _5404;
    assign _5409 = _5408[15:0];
    assign _5437 = _5139 ? _5436 : _5409;
    assign _5190 = _5189[15:0];
    assign _5192 = { _5190,
                     _600 };
    assign _5186 = _5185[23:0];
    assign _5188 = { _5186,
                     _283 };
    assign _5182 = _5181[27:0];
    assign _5184 = { _5182,
                     _1124 };
    assign _5178 = _5177[29:0];
    assign _5180 = { _5178,
                     _8561 };
    assign _5174 = t2_isr_count[0:0];
    assign _5177 = _5174 ? _5065 : _5064;
    assign _5173 = t2_isr_count[1:1];
    assign _5181 = _5173 ? _5180 : _5177;
    assign _5172 = t2_isr_count[2:2];
    assign _5185 = _5172 ? _5184 : _5181;
    assign _5171 = t2_isr_count[3:3];
    assign _5189 = _5171 ? _5188 : _5185;
    assign _5170 = t2_isr_count[4:4];
    assign _5193 = _5170 ? _5192 : _5189;
    assign _5194 = _5193[15:0];
    assign _5195 = ~ _5194;
    assign _5196 = t2_isr & _5195;
    assign _5166 = _5164[31:16];
    assign _5167 = { _600,
                     _5166 };
    assign _5162 = _5160[31:8];
    assign _5163 = { _283,
                     _5162 };
    assign _5158 = _5156[31:4];
    assign _5159 = { _1124,
                     _5158 };
    assign _5154 = _5152[31:2];
    assign _5155 = { _8561,
                     _5154 };
    assign _5150 = _5148[31:1];
    assign _5151 = { _1164,
                     _5150 };
    assign _5148 = { _600,
                     t2_isr };
    assign _5146 = _5141[0:0];
    assign _5152 = _5146 ? _5151 : _5148;
    assign _5145 = _5141[1:1];
    assign _5156 = _5145 ? _5155 : _5152;
    assign _5144 = _5141[2:2];
    assign _5160 = _5144 ? _5159 : _5156;
    assign _5143 = _5141[3:3];
    assign _5164 = _5143 ? _5163 : _5160;
    assign _5141 = _1589 - t2_isr_count;
    assign _5142 = _5141[4:4];
    assign _5168 = _5142 ? _5167 : _5164;
    assign _5169 = _5168[15:0];
    assign _5197 = _5139 ? _5196 : _5169;
    assign _5138 = _3676 == _507;
    assign _5438 = _5138 ? _5437 : _5197;
    assign _90 = _5438;
    always @(posedge _268) begin
        if (_266)
            t2_rx_mem_0 <= _600;
        else
            if (_745)
                t2_rx_mem_0 <= _90;
    end
    assign _6068 = t2_rx_rd + _351;
    assign _6049 = t2_rx_level == _511;
    assign _6050 = ~ _6049;
    assign _6045 = _2092 == _354;
    assign _6046 = _257 & _6045;
    assign _6040 = _2092 == _354;
    assign _6038 = _1035 == _354;
    assign _6041 = _6038 & _6040;
    assign _6042 = ~ _6041;
    assign _6052 = { _8561,
                     _6051 };
    assign _738 = ~ _737;
    assign _6031 = _3754 & _3750;
    assign _6029 = ~ _737;
    assign _6027 = ~ _3708;
    assign _6025 = _3676 == _503;
    assign _6001 = t2_delay_left - _8486;
    assign _5995 = _5993[3:2];
    assign _5996 = { _8561,
                     _5995 };
    assign _5990 = _3669[0:0];
    assign _5993 = _5990 ? _8478 : _8477;
    assign _5444 = _464[5:0];
    assign _5441 = _434 == _2313;
    assign _5439 = _428 & _432;
    assign _5442 = _5439 & _5441;
    assign _5443 = _5442 & _2065;
    assign _5445 = _5443 ? _5444 : cfg_t2_sideset;
    assign _91 = _5445;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_sideset <= _1099;
        else
            cfg_t2_sideset <= _91;
    end
    assign _3669 = cfg_t2_sideset[5:4];
    assign _5989 = _3669[1:1];
    assign _5997 = _5989 ? _5996 : _5993;
    assign _4258 = _130[12:9];
    assign _5998 = _4258 & _5997;
    assign _3751 = _3750 & _737;
    assign _737 = t2_rx_level == _503;
    assign _3716 = ~ _3708;
    assign _3715 = _3676 == _503;
    assign _3717 = _3715 & _3716;
    assign _3718 = _3717 & _737;
    assign _3707 = _3676 == _503;
    assign _3709 = _3707 & _3708;
    assign _3712 = _3709 & _3711;
    assign _3704 = ~ _3703;
    assign _3691 = ~ _3690;
    assign _5970 = _130[5:0];
    assign _5451 = _464[7:0];
    assign _5448 = _434 == _1178;
    assign _5446 = _428 & _432;
    assign _5449 = _5446 & _5448;
    assign _5450 = _5449 & _2065;
    assign _5452 = _5450 ? _5451 : cfg_t2_start;
    assign _92 = _5452;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_start <= _283;
        else
            cfg_t2_start <= _92;
    end
    assign _5466 = cfg_t2_start[7:6];
    assign _5460 = _130[1:0];
    assign _5459 = _3779 == _1445;
    assign _5461 = _5459 ? _5460 : t2_page;
    assign _5457 = _3676 == _499;
    assign _5462 = _5457 ? _5461 : t2_page;
    assign _5463 = _3754 ? _5462 : t2_page;
    assign _5464 = _3663 ? t2_page : _5463;
    assign _5465 = _3657 ? t2_page : _5464;
    assign _5467 = _3651 ? _5466 : _5465;
    assign _93 = _5467;
    assign _94 = _93;
    always @(posedge _268) begin
        if (_266)
            t2_page <= _8561;
        else
            t2_page <= _94;
    end
    assign _5971 = { t2_page,
                     _5970 };
    assign _5473 = _464[7:0];
    assign _5470 = _434 == _1456;
    assign _5468 = _428 & _432;
    assign _5471 = _5468 & _5470;
    assign _5472 = _5471 & _2065;
    assign _5474 = _5472 ? _5473 : cfg_t2_timeout_vector;
    assign _95 = _5474;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_timeout_vector <= _283;
        else
            cfg_t2_timeout_vector <= _95;
    end
    assign _5969 = _3676 == _511;
    assign _5972 = _5969 ? _5971 : cfg_t2_timeout_vector;
    assign _5967 = t2_pc + _577;
    assign _5483 = _3700 - _1469;
    assign _5484 = _5481 ? _5483 : t2_wait_count;
    assign _5485 = _3663 ? t2_wait_count : _5484;
    assign _5486 = _3657 ? t2_wait_count : _5485;
    assign _5488 = _3651 ? _600 : _5486;
    assign _96 = _5488;
    assign _97 = _96;
    always @(posedge _268) begin
        if (_266)
            t2_wait_count <= _600;
        else
            t2_wait_count <= _97;
    end
    assign _5491 = _434 == _1477;
    assign _5489 = _428 & _432;
    assign _5492 = _5489 & _5491;
    assign _5493 = _5492 & _2065;
    assign _5494 = _5493 ? _464 : cfg_t2_timeout;
    assign _98 = _5494;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_timeout <= _600;
        else
            cfg_t2_timeout <= _98;
    end
    assign _5480 = ~ _3702;
    assign _5477 = ~ _3690;
    assign _5476 = _3676 == _509;
    assign _5478 = _5476 & _5477;
    assign _5479 = _5478 & _3693;
    assign _5481 = _5479 & _5480;
    assign _5496 = _5481 ? _1482 : t2_waiting;
    assign _5498 = _3754 ? _1164 : _5496;
    assign _5499 = _3663 ? t2_waiting : _5498;
    assign _5500 = _3657 ? t2_waiting : _5499;
    assign _5502 = _3651 ? _1164 : _5500;
    assign _99 = _5502;
    assign _100 = _99;
    always @(posedge _268) begin
        if (_266)
            t2_waiting <= _1164;
        else
            t2_waiting <= _100;
    end
    assign _3700 = t2_waiting ? t2_wait_count : cfg_t2_timeout;
    assign _3702 = _3700 == _600;
    assign _3693 = _130[4:4];
    assign _3703 = _3693 & _3702;
    assign _3689 = _130[8:8];
    assign _3687 = _1363[7:7];
    assign _3686 = _1363[6:6];
    assign _3685 = _1363[5:5];
    assign _3684 = _1363[4:4];
    assign _3683 = _1363[3:3];
    assign _3682 = _1363[2:2];
    assign _3681 = _1363[1:1];
    assign _3680 = _1363[0:0];
    assign _3679 = _130[7:5];
    always @* begin
        case (_3679)
        0:
            _3688 <= _3680;
        1:
            _3688 <= _3681;
        2:
            _3688 <= _3682;
        3:
            _3688 <= _3683;
        4:
            _3688 <= _3684;
        5:
            _3688 <= _3685;
        6:
            _3688 <= _3686;
        default:
            _3688 <= _3687;
        endcase
    end
    assign _3690 = _3688 == _3689;
    assign _5962 = ~ _3690;
    assign _5961 = _3676 == _509;
    assign _5963 = _5961 & _5962;
    assign _5964 = _5963 & _3703;
    assign _5957 = t2_isr_count < cfg_t2_threshold;
    assign _5956 = t2_osr_count < cfg_t2_threshold;
    assign _5954 = t2_x == t2_y;
    assign _5955 = ~ _5954;
    assign _5951 = t2_y == _600;
    assign _5952 = ~ _5951;
    assign _5953 = ~ _5952;
    assign _5936 = t2_x - _1469;
    assign _5934 = _5900 == _507;
    assign _5937 = _5934 ? _5936 : t2_x;
    assign _5930 = _5895 == _351;
    assign _5931 = _5930 ? _4125 : t2_x;
    assign _5925 = _3765 == _511;
    assign _5926 = _5925 ? _3943 : t2_x;
    assign _5927 = _3771 ? _5926 : t2_x;
    assign _5921 = _3779 == _351;
    assign _5922 = _5921 ? _3792 : t2_x;
    assign _5881 = ~ _5877;
    assign _5880 = _5875 | _5877;
    assign _5879 = _5875 & _5877;
    assign _5876 = _130[4:4];
    assign _5877 = _5876 ? t2_y : t2_x;
    assign _5904 = t2_y - _1469;
    assign _5902 = _5900 == _503;
    assign _5905 = _5902 ? _5904 : t2_y;
    assign _5895 = _130[8:7];
    assign _5897 = _5895 == _354;
    assign _5898 = _5897 ? _4125 : t2_y;
    assign _3935 = cfg_t2_shift[4:4];
    assign _3936 = { _3935,
                     _3935 };
    assign _3937 = { _3936,
                     _3936 };
    assign _3938 = { _3937,
                     _3937 };
    assign _3939 = { _3938,
                     _3938 };
    assign _3940 = { _3939,
                     _3939 };
    assign _5505 = _434 == _1491;
    assign _5503 = _428 & _432;
    assign _5506 = _5503 & _5505;
    assign _5507 = _5506 & _2065;
    assign _5508 = _5507 ? _464 : cfg_t2_crc_init_lo;
    assign _101 = _5508;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_crc_init_lo <= _600;
        else
            cfg_t2_crc_init_lo <= _101;
    end
    assign _5511 = _434 == _1497;
    assign _5509 = _428 & _432;
    assign _5512 = _5509 & _5511;
    assign _5513 = _5512 & _2065;
    assign _5514 = _5513 ? _464 : cfg_t2_crc_init_hi;
    assign _102 = _5514;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_crc_init_hi <= _600;
        else
            cfg_t2_crc_init_hi <= _102;
    end
    assign _5598 = { cfg_t2_crc_init_hi,
                     cfg_t2_crc_init_lo };
    assign _5595 = t2_crc[31:16];
    assign _5596 = { _600,
                     _5595 };
    assign _5597 = _5535 ? _5596 : _5592;
    assign _5599 = _5533 ? _5598 : _5597;
    assign _5600 = _3771 ? _5599 : _5592;
    assign _5593 = _3676 == _501;
    assign _5601 = _5593 ? _5600 : _5592;
    assign _5581 = _5561[15:15];
    assign _5580 = _5561[14:14];
    assign _5579 = _5561[13:13];
    assign _5578 = _5561[12:12];
    assign _5577 = _5561[11:11];
    assign _5576 = _5561[10:10];
    assign _5575 = _5561[9:9];
    assign _5574 = _5561[8:8];
    assign _5573 = _5561[7:7];
    assign _5572 = _5561[6:6];
    assign _5571 = _5561[5:5];
    assign _5570 = _5561[4:4];
    assign _5569 = _5561[3:3];
    assign _5568 = _5561[2:2];
    assign _5567 = _5561[1:1];
    assign _5566 = _5561[0:0];
    assign _5564 = _3744 - _1745;
    assign _5565 = _5564[3:0];
    always @* begin
        case (_5565)
        0:
            _5582 <= _5566;
        1:
            _5582 <= _5567;
        2:
            _5582 <= _5568;
        3:
            _5582 <= _5569;
        4:
            _5582 <= _5570;
        5:
            _5582 <= _5571;
        6:
            _5582 <= _5572;
        7:
            _5582 <= _5573;
        8:
            _5582 <= _5574;
        9:
            _5582 <= _5575;
        10:
            _5582 <= _5576;
        11:
            _5582 <= _5577;
        12:
            _5582 <= _5578;
        13:
            _5582 <= _5579;
        14:
            _5582 <= _5580;
        default:
            _5582 <= _5581;
        endcase
    end
    assign _5560 = _5334 & _4093;
    assign _4121 = _4119[31:16];
    assign _4122 = { _600,
                     _4121 };
    assign _4117 = _4115[31:8];
    assign _4118 = { _283,
                     _4117 };
    assign _4113 = _4111[31:4];
    assign _4114 = { _1124,
                     _4113 };
    assign _4109 = _4107[31:2];
    assign _4110 = { _8561,
                     _4109 };
    assign _4105 = _4103[31:1];
    assign _4106 = { _1164,
                     _4105 };
    assign _4103 = { _600,
                     t2_osr };
    assign _4101 = _4096[0:0];
    assign _4107 = _4101 ? _4106 : _4103;
    assign _4100 = _4096[1:1];
    assign _4111 = _4100 ? _4110 : _4107;
    assign _4099 = _4096[2:2];
    assign _4115 = _4099 ? _4114 : _4111;
    assign _4098 = _4096[3:3];
    assign _4119 = _4098 ? _4118 : _4115;
    assign _4096 = _1589 - _3744;
    assign _4097 = _4096[4:4];
    assign _4123 = _4097 ? _4122 : _4119;
    assign _4124 = _4123[15:0];
    assign _4094 = t2_osr & _4093;
    assign _4125 = _4067 ? _4124 : _4094;
    assign _5561 = _5547 ? _5560 : _4125;
    assign _5562 = _5561[0:0];
    assign _5559 = _5547 ? _5139 : _4067;
    assign _5583 = _5559 ? _5582 : _5562;
    assign _5558 = t2_crc[0:0];
    assign _5584 = _5558 ^ _5583;
    assign _5585 = { _5584,
                     _5584 };
    assign _5586 = { _5585,
                     _5585 };
    assign _5587 = { _5586,
                     _5586 };
    assign _5588 = { _5587,
                     _5587 };
    assign _5589 = { _5588,
                     _5588 };
    assign _5517 = _434 == _1503;
    assign _5515 = _428 & _432;
    assign _5518 = _5515 & _5517;
    assign _5519 = _5518 & _2065;
    assign _5520 = _5519 ? _464 : cfg_t2_crc_poly_lo;
    assign _103 = _5520;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_crc_poly_lo <= _600;
        else
            cfg_t2_crc_poly_lo <= _103;
    end
    assign _5523 = _434 == _1509;
    assign _5521 = _428 & _432;
    assign _5524 = _5521 & _5523;
    assign _5525 = _5524 & _2065;
    assign _5526 = _5525 ? _464 : cfg_t2_crc_poly_hi;
    assign _104 = _5526;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_crc_poly_hi <= _600;
        else
            cfg_t2_crc_poly_hi <= _104;
    end
    assign _5557 = { cfg_t2_crc_poly_hi,
                     cfg_t2_crc_poly_lo };
    assign _5590 = _5557 & _5589;
    assign _5555 = t2_crc[31:1];
    assign _5556 = { _1164,
                     _5555 };
    assign _5591 = _5556 ^ _5590;
    assign _5551 = _3676 == _507;
    assign _5549 = _3676 == _505;
    assign _5547 = cfg_t2_shift[5:5];
    assign _5552 = _5547 ? _5551 : _5549;
    assign _5535 = _3768 == _499;
    assign _5536 = _5535 ? gnd : t2_crc_run;
    assign _5533 = _3765 == _499;
    assign _5538 = _5533 ? _1482 : _5536;
    assign _5539 = _3771 ? _5538 : t2_crc_run;
    assign _5531 = _3676 == _501;
    assign _5540 = _5531 ? _5539 : t2_crc_run;
    assign _5541 = _3754 ? _5540 : t2_crc_run;
    assign _5542 = _3663 ? t2_crc_run : _5541;
    assign _5543 = _3657 ? t2_crc_run : _5542;
    assign _5545 = _3651 ? _1482 : _5543;
    assign _105 = _5545;
    assign _106 = _105;
    always @(posedge _268) begin
        if (_266)
            t2_crc_run <= _1164;
        else
            t2_crc_run <= _106;
    end
    assign _5546 = _3754 & t2_crc_run;
    assign _5553 = _5546 & _5552;
    assign _5592 = _5553 ? _5591 : t2_crc;
    assign _5602 = _3754 ? _5601 : _5592;
    assign _5603 = _3663 ? t2_crc : _5602;
    assign _5604 = _3657 ? t2_crc : _5603;
    assign _5605 = _3651 ? _5598 : _5604;
    assign _107 = _5605;
    assign _108 = _107;
    always @(posedge _268) begin
        if (_266)
            t2_crc <= _1549;
        else
            t2_crc <= _108;
    end
    assign _3941 = t2_crc ^ _3940;
    assign _3942 = _3941[15:0];
    assign _5783 = _5782[15:0];
    assign _5785 = { _5783,
                     _600 };
    assign _5779 = _5778[23:0];
    assign _5781 = { _5779,
                     _283 };
    assign _5775 = _5774[27:0];
    assign _5777 = { _5775,
                     _1124 };
    assign _5771 = _5770[29:0];
    assign _5773 = { _5771,
                     _8561 };
    assign _5767 = _5766[30:0];
    assign _5769 = { _5767,
                     _1164 };
    assign _5766 = { _600,
                     t2_osr };
    assign _5764 = _3744[0:0];
    assign _5770 = _5764 ? _5769 : _5766;
    assign _5763 = _3744[1:1];
    assign _5774 = _5763 ? _5773 : _5770;
    assign _5762 = _3744[2:2];
    assign _5778 = _5762 ? _5777 : _5774;
    assign _5761 = _3744[3:3];
    assign _5782 = _5761 ? _5781 : _5778;
    assign _5760 = _3744[4:4];
    assign _5786 = _5760 ? _5785 : _5782;
    assign _5787 = _5786[15:0];
    assign _5756 = _5754[31:16];
    assign _5757 = { _600,
                     _5756 };
    assign _5752 = _5750[31:8];
    assign _5753 = { _283,
                     _5752 };
    assign _5748 = _5746[31:4];
    assign _5749 = { _1124,
                     _5748 };
    assign _5744 = _5742[31:2];
    assign _5745 = { _8561,
                     _5744 };
    assign _5740 = _5738[31:1];
    assign _5741 = { _1164,
                     _5740 };
    assign _5738 = { _600,
                     t2_osr };
    assign _5736 = _3744[0:0];
    assign _5742 = _5736 ? _5741 : _5738;
    assign _5735 = _3744[1:1];
    assign _5746 = _5735 ? _5745 : _5742;
    assign _5734 = _3744[2:2];
    assign _5750 = _5734 ? _5749 : _5746;
    assign _5733 = _3744[3:3];
    assign _5754 = _5733 ? _5753 : _5750;
    assign _5732 = _3744[4:4];
    assign _5758 = _5732 ? _5757 : _5754;
    assign _5759 = _5758[15:0];
    assign _4067 = cfg_t2_shift[0:0];
    assign _5788 = _4067 ? _5787 : _5759;
    assign _5789 = _5662 ? _5721 : _5788;
    assign _5730 = _3708 ? _5721 : _5722;
    assign _5726 = _3765 == _503;
    assign _5727 = _5726 ? _3943 : _5722;
    assign _5728 = _3771 ? _5727 : _5722;
    assign _5725 = _3676 == _501;
    assign _5729 = _5725 ? _5728 : _5722;
    assign _5724 = _3676 == _503;
    assign _5731 = _5724 ? _5730 : _5729;
    assign _5723 = _3676 == _505;
    assign _5790 = _5723 ? _5789 : _5731;
    assign _5718 = t2_tx_wr == _1445;
    assign _5719 = _5625 & _5718;
    always @(posedge _268) begin
        if (_266)
            t2_tx_mem_3 <= _600;
        else
            if (_5719)
                t2_tx_mem_3 <= _5696;
    end
    assign _5712 = t2_tx_wr == _354;
    assign _5713 = _5625 & _5712;
    always @(posedge _268) begin
        if (_266)
            t2_tx_mem_2 <= _600;
        else
            if (_5713)
                t2_tx_mem_2 <= _5696;
    end
    assign _5706 = t2_tx_wr == _351;
    assign _5707 = _5625 & _5706;
    always @(posedge _268) begin
        if (_266)
            t2_tx_mem_1 <= _600;
        else
            if (_5707)
                t2_tx_mem_1 <= _5696;
    end
    assign _5630 = t2_tx_wr + _351;
    assign _5631 = _5625 ? _5630 : t2_tx_wr;
    assign _109 = _5631;
    always @(posedge _268) begin
        if (_266)
            t2_tx_wr <= _8561;
        else
            t2_tx_wr <= _109;
    end
    assign _5700 = t2_tx_wr == _8561;
    assign _5701 = _5625 & _5700;
    assign _5696 = _5608 ? _207 : _464;
    always @(posedge _268) begin
        if (_266)
            t2_tx_mem_0 <= _600;
        else
            if (_5701)
                t2_tx_mem_0 <= _5696;
    end
    assign _5638 = t2_tx_rd + _351;
    assign _5639 = _5633 ? _5638 : t2_tx_rd;
    assign _110 = _5639;
    always @(posedge _268) begin
        if (_266)
            t2_tx_rd <= _8561;
        else
            t2_tx_rd <= _110;
    end
    always @* begin
        case (t2_tx_rd)
        0:
            _5721 <= t2_tx_mem_0;
        1:
            _5721 <= t2_tx_mem_1;
        2:
            _5721 <= t2_tx_mem_2;
        default:
            _5721 <= t2_tx_mem_3;
        endcase
    end
    assign _5632 = ~ _3711;
    assign _5644 = ~ _3711;
    assign _5641 = _3676 == _503;
    assign _5642 = _3675 & _5641;
    assign _5643 = _5642 & _3708;
    assign _5645 = _5643 & _5644;
    assign _5663 = _5645 | _5662;
    assign _5666 = _5663 | _5665;
    assign _111 = _5666;
    assign _5633 = _111 & _5632;
    assign _5671 = { _8561,
                     _5633 };
    assign _5623 = t2_tx_level == _503;
    assign _5624 = ~ _5623;
    assign _5617 = _2092 == _354;
    assign _5615 = _1035 == _351;
    assign _5618 = _5615 & _5617;
    assign _5619 = ~ _5618;
    assign _5611 = _434 == _2097;
    assign _5609 = _428 & _432;
    assign _5612 = _5609 & _5611;
    assign _5613 = _5612 & _2065;
    assign _5620 = _5613 & _5619;
    assign _5607 = _2092 == _354;
    assign _5608 = _260 & _5607;
    assign _5621 = _5608 | _5620;
    assign _5625 = _5621 & _5624;
    assign _5668 = { _8561,
                     _5625 };
    assign _5669 = t2_tx_level + _5668;
    assign _5672 = _5669 - _5671;
    assign _112 = _5672;
    always @(posedge _268) begin
        if (_266)
            t2_tx_level <= _511;
        else
            t2_tx_level <= _112;
    end
    assign _3711 = t2_tx_level == _511;
    assign _5661 = ~ _3711;
    assign _5655 = _5653[4:0];
    assign _5652 = { gnd,
                     _3744 };
    assign _5651 = { gnd,
                     t2_osr_count };
    assign _5653 = _5651 + _5652;
    assign _5654 = _2137 < _5653;
    assign _5657 = _5654 ? _1589 : _5655;
    assign _5658 = _5657 < cfg_t2_threshold;
    assign _5659 = ~ _5658;
    assign _5647 = _3676 == _505;
    assign _5648 = _3754 & _5647;
    assign _5649 = _5648 & _3722;
    assign _5660 = _5649 & _5659;
    assign _5662 = _5660 & _5661;
    assign _5690 = _5662 ? _1823 : _5657;
    assign _5687 = _3708 ? _1823 : _5674;
    assign _5681 = _3765 == _503;
    assign _5683 = _5681 ? _1823 : _5674;
    assign _5684 = _3771 ? _5683 : _5674;
    assign _5679 = _3676 == _501;
    assign _5685 = _5679 ? _5684 : _5674;
    assign _5678 = _3676 == _503;
    assign _5688 = _5678 ? _5687 : _5685;
    assign _5676 = _3676 == _505;
    assign _5691 = _5676 ? _5690 : _5688;
    assign _5674 = _5665 ? _1823 : t2_osr_count;
    assign _5692 = _3754 ? _5691 : _5674;
    assign _5693 = _3663 ? t2_osr_count : _5692;
    assign _5694 = _3657 ? t2_osr_count : _5693;
    assign _5695 = _3651 ? cfg_t2_threshold : _5694;
    assign _113 = _5695;
    assign _114 = _113;
    always @(posedge _268) begin
        if (_266)
            t2_osr_count <= _1823;
        else
            t2_osr_count <= _114;
    end
    assign _3727 = t2_osr_count < cfg_t2_threshold;
    assign _3728 = ~ _3727;
    assign _3722 = cfg_t2_shift[2:2];
    assign _3721 = _3676 == _505;
    assign _3723 = _3721 & _3722;
    assign _3729 = _3723 & _3728;
    assign _5664 = _3675 & _3729;
    assign _5665 = _5664 & _5661;
    assign _5722 = _5665 ? _5721 : t2_osr;
    assign _5791 = _3754 ? _5790 : _5722;
    assign _5792 = _3663 ? t2_osr : _5791;
    assign _5793 = _3657 ? t2_osr : _5792;
    assign _5795 = _3651 ? _600 : _5793;
    assign _115 = _5795;
    assign _116 = _115;
    always @(posedge _268) begin
        if (_266)
            t2_osr <= _600;
        else
            t2_osr <= _116;
    end
    assign _4088 = _4087[15:0];
    assign _4090 = { _4088,
                     _600 };
    assign _4084 = _4083[23:0];
    assign _4086 = { _4084,
                     _283 };
    assign _4080 = _4079[27:0];
    assign _4082 = { _4080,
                     _1124 };
    assign _4076 = _4075[29:0];
    assign _4078 = { _4076,
                     _8561 };
    assign _4072 = _3744[0:0];
    assign _4075 = _4072 ? _5065 : _5064;
    assign _4071 = _3744[1:1];
    assign _4079 = _4071 ? _4078 : _4075;
    assign _4070 = _3744[2:2];
    assign _4083 = _4070 ? _4082 : _4079;
    assign _4069 = _3744[3:3];
    assign _4087 = _4069 ? _4086 : _4083;
    assign _4068 = _3744[4:4];
    assign _4091 = _4068 ? _4090 : _4087;
    assign _4092 = _4091[15:0];
    assign _4093 = ~ _4092;
    assign _5385 = _5334 & _4093;
    assign _5380 = _5379[15:0];
    assign _5382 = { _5380,
                     _600 };
    assign _5376 = _5375[23:0];
    assign _5378 = { _5376,
                     _283 };
    assign _5372 = _5371[27:0];
    assign _5374 = { _5372,
                     _1124 };
    assign _5368 = _5367[29:0];
    assign _5370 = { _5368,
                     _8561 };
    assign _5364 = _5363[30:0];
    assign _5366 = { _5364,
                     _1164 };
    assign _5363 = { _600,
                     t2_isr };
    assign _5361 = _3744[0:0];
    assign _5367 = _5361 ? _5366 : _5363;
    assign _5360 = _3744[1:1];
    assign _5371 = _5360 ? _5370 : _5367;
    assign _5359 = _3744[2:2];
    assign _5375 = _5359 ? _5374 : _5371;
    assign _5358 = _3744[3:3];
    assign _5379 = _5358 ? _5378 : _5375;
    assign _5357 = _3744[4:4];
    assign _5383 = _5357 ? _5382 : _5379;
    assign _5384 = _5383[15:0];
    assign _5386 = _5384 | _5385;
    assign _5353 = _5351[31:16];
    assign _5354 = { _600,
                     _5353 };
    assign _5349 = _5347[31:8];
    assign _5350 = { _283,
                     _5349 };
    assign _5345 = _5343[31:4];
    assign _5346 = { _1124,
                     _5345 };
    assign _5341 = _5339[31:2];
    assign _5342 = { _8561,
                     _5341 };
    assign _5337 = _5335[31:1];
    assign _5338 = { _1164,
                     _5337 };
    assign _5329 = _1823 < _3744;
    assign _5326 = _1363[7:7];
    assign _5325 = _1363[6:6];
    assign _5324 = _1363[5:5];
    assign _5323 = _1363[4:4];
    assign _5322 = _1363[3:3];
    assign _5321 = _1363[2:2];
    assign _5320 = _1363[1:1];
    assign _5319 = _1363[0:0];
    always @* begin
        case (cfg_t2_in_base)
        0:
            _5327 <= _5319;
        1:
            _5327 <= _5320;
        2:
            _5327 <= _5321;
        3:
            _5327 <= _5322;
        4:
            _5327 <= _5323;
        5:
            _5327 <= _5324;
        6:
            _5327 <= _5325;
        default:
            _5327 <= _5326;
        endcase
    end
    assign _5330 = _5327 & _5329;
    assign _5317 = _1745 < _3744;
    assign _5314 = _1363[7:7];
    assign _5313 = _1363[6:6];
    assign _5312 = _1363[5:5];
    assign _5311 = _1363[4:4];
    assign _5310 = _1363[3:3];
    assign _5309 = _1363[2:2];
    assign _5308 = _1363[1:1];
    assign _5307 = _1363[0:0];
    assign _5306 = cfg_t2_in_base + _509;
    always @* begin
        case (_5306)
        0:
            _5315 <= _5307;
        1:
            _5315 <= _5308;
        2:
            _5315 <= _5309;
        3:
            _5315 <= _5310;
        4:
            _5315 <= _5311;
        5:
            _5315 <= _5312;
        6:
            _5315 <= _5313;
        default:
            _5315 <= _5314;
        endcase
    end
    assign _5318 = _5315 & _5317;
    assign _5302 = 5'b00010;
    assign _5303 = _5302 < _3744;
    assign _5300 = _1363[7:7];
    assign _5299 = _1363[6:6];
    assign _5298 = _1363[5:5];
    assign _5297 = _1363[4:4];
    assign _5296 = _1363[3:3];
    assign _5295 = _1363[2:2];
    assign _5294 = _1363[1:1];
    assign _5293 = _1363[0:0];
    assign _5292 = cfg_t2_in_base + _507;
    always @* begin
        case (_5292)
        0:
            _5301 <= _5293;
        1:
            _5301 <= _5294;
        2:
            _5301 <= _5295;
        3:
            _5301 <= _5296;
        4:
            _5301 <= _5297;
        5:
            _5301 <= _5298;
        6:
            _5301 <= _5299;
        default:
            _5301 <= _5300;
        endcase
    end
    assign _5304 = _5301 & _5303;
    assign _5288 = 5'b00011;
    assign _5289 = _5288 < _3744;
    assign _5286 = _1363[7:7];
    assign _5285 = _1363[6:6];
    assign _5284 = _1363[5:5];
    assign _5283 = _1363[4:4];
    assign _5282 = _1363[3:3];
    assign _5281 = _1363[2:2];
    assign _5280 = _1363[1:1];
    assign _5279 = _1363[0:0];
    assign _5278 = cfg_t2_in_base + _505;
    always @* begin
        case (_5278)
        0:
            _5287 <= _5279;
        1:
            _5287 <= _5280;
        2:
            _5287 <= _5281;
        3:
            _5287 <= _5282;
        4:
            _5287 <= _5283;
        5:
            _5287 <= _5284;
        6:
            _5287 <= _5285;
        default:
            _5287 <= _5286;
        endcase
    end
    assign _5290 = _5287 & _5289;
    assign _5274 = 5'b00100;
    assign _5275 = _5274 < _3744;
    assign _5272 = _1363[7:7];
    assign _5271 = _1363[6:6];
    assign _5270 = _1363[5:5];
    assign _5269 = _1363[4:4];
    assign _5268 = _1363[3:3];
    assign _5267 = _1363[2:2];
    assign _5266 = _1363[1:1];
    assign _5265 = _1363[0:0];
    assign _5264 = cfg_t2_in_base + _503;
    always @* begin
        case (_5264)
        0:
            _5273 <= _5265;
        1:
            _5273 <= _5266;
        2:
            _5273 <= _5267;
        3:
            _5273 <= _5268;
        4:
            _5273 <= _5269;
        5:
            _5273 <= _5270;
        6:
            _5273 <= _5271;
        default:
            _5273 <= _5272;
        endcase
    end
    assign _5276 = _5273 & _5275;
    assign _5260 = 5'b00101;
    assign _5261 = _5260 < _3744;
    assign _5258 = _1363[7:7];
    assign _5257 = _1363[6:6];
    assign _5256 = _1363[5:5];
    assign _5255 = _1363[4:4];
    assign _5254 = _1363[3:3];
    assign _5253 = _1363[2:2];
    assign _5252 = _1363[1:1];
    assign _5251 = _1363[0:0];
    assign _5250 = cfg_t2_in_base + _501;
    always @* begin
        case (_5250)
        0:
            _5259 <= _5251;
        1:
            _5259 <= _5252;
        2:
            _5259 <= _5253;
        3:
            _5259 <= _5254;
        4:
            _5259 <= _5255;
        5:
            _5259 <= _5256;
        6:
            _5259 <= _5257;
        default:
            _5259 <= _5258;
        endcase
    end
    assign _5262 = _5259 & _5261;
    assign _5246 = 5'b00110;
    assign _5247 = _5246 < _3744;
    assign _5244 = _1363[7:7];
    assign _5243 = _1363[6:6];
    assign _5242 = _1363[5:5];
    assign _5241 = _1363[4:4];
    assign _5240 = _1363[3:3];
    assign _5239 = _1363[2:2];
    assign _5238 = _1363[1:1];
    assign _5237 = _1363[0:0];
    assign _5236 = cfg_t2_in_base + _499;
    always @* begin
        case (_5236)
        0:
            _5245 <= _5237;
        1:
            _5245 <= _5238;
        2:
            _5245 <= _5239;
        3:
            _5245 <= _5240;
        4:
            _5245 <= _5241;
        5:
            _5245 <= _5242;
        6:
            _5245 <= _5243;
        default:
            _5245 <= _5244;
        endcase
    end
    assign _5248 = _5245 & _5247;
    assign _5232 = 5'b00111;
    assign _5233 = _5232 < _3744;
    assign _5230 = _1363[7:7];
    assign _5229 = _1363[6:6];
    assign _5228 = _1363[5:5];
    assign _5227 = _1363[4:4];
    assign _5226 = _1363[3:3];
    assign _5225 = _1363[2:2];
    assign _5224 = _1363[1:1];
    assign _5223 = _1363[0:0];
    assign _5801 = _464[2:0];
    assign _5797 = 7'b1000100;
    assign _5798 = _434 == _5797;
    assign _5796 = _428 & _432;
    assign _5799 = _5796 & _5798;
    assign _5800 = _5799 & _2065;
    assign _5802 = _5800 ? _5801 : cfg_t2_in_base;
    assign _117 = _5802;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_in_base <= _511;
        else
            cfg_t2_in_base <= _117;
    end
    assign _5222 = cfg_t2_in_base + _497;
    always @* begin
        case (_5222)
        0:
            _5231 <= _5223;
        1:
            _5231 <= _5224;
        2:
            _5231 <= _5225;
        3:
            _5231 <= _5226;
        4:
            _5231 <= _5227;
        5:
            _5231 <= _5228;
        6:
            _5231 <= _5229;
        default:
            _5231 <= _5230;
        endcase
    end
    assign _5234 = _5231 & _5233;
    assign _5331 = { _5234,
                     _5248,
                     _5262,
                     _5276,
                     _5290,
                     _5304,
                     _5318,
                     _5330 };
    assign _5332 = { _283,
                     _5331 };
    assign _5219 = _130[8:7];
    always @* begin
        case (_5219)
        0:
            _5334 <= _5332;
        1:
            _5334 <= t2_x;
        2:
            _5334 <= t2_y;
        default:
            _5334 <= _600;
        endcase
    end
    assign _5335 = { _5334,
                     t2_isr };
    assign _5218 = _3744[0:0];
    assign _5339 = _5218 ? _5338 : _5335;
    assign _5217 = _3744[1:1];
    assign _5343 = _5217 ? _5342 : _5339;
    assign _5216 = _3744[2:2];
    assign _5347 = _5216 ? _5346 : _5343;
    assign _5215 = _3744[3:3];
    assign _5351 = _5215 ? _5350 : _5347;
    assign _5214 = _3744[4:4];
    assign _5355 = _5214 ? _5354 : _5351;
    assign _5356 = _5355[15:0];
    assign _5139 = cfg_t2_shift[1:1];
    assign _5387 = _5139 ? _5386 : _5356;
    assign _666 = 5'b01000;
    assign _5808 = _464[4:0];
    assign _5804 = 7'b1000101;
    assign _5805 = _434 == _5804;
    assign _5803 = _428 & _432;
    assign _5806 = _5803 & _5805;
    assign _5807 = _5806 & _2065;
    assign _5809 = _5807 ? _5808 : cfg_t2_threshold;
    assign _118 = _5809;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_threshold <= _666;
        else
            cfg_t2_threshold <= _118;
    end
    assign _3747 = { gnd,
                     cfg_t2_threshold };
    assign _3745 = { gnd,
                     _3744 };
    assign _5204 = _5202[4:0];
    assign _3742 = { gnd,
                     _3739 };
    assign _3739 = _130[3:0];
    assign _3741 = _3739 == _1124;
    assign _3744 = _3741 ? _1589 : _3742;
    assign _5201 = { gnd,
                     _3744 };
    assign _5200 = { gnd,
                     t2_isr_count };
    assign _5202 = _5200 + _5201;
    assign _5203 = _2137 < _5202;
    assign _5206 = _5203 ? _1589 : _5204;
    assign _5824 = _3750 ? _1823 : _5206;
    assign _5821 = _3708 ? t2_isr_count : _1823;
    assign _5815 = _3765 == _505;
    assign _5817 = _5815 ? _1823 : t2_isr_count;
    assign _5818 = _3771 ? _5817 : t2_isr_count;
    assign _5813 = _3676 == _501;
    assign _5819 = _5813 ? _5818 : t2_isr_count;
    assign _5812 = _3676 == _503;
    assign _5822 = _5812 ? _5821 : _5819;
    assign _5811 = _3676 == _507;
    assign _5825 = _5811 ? _5824 : _5822;
    assign _5826 = _3754 ? _5825 : t2_isr_count;
    assign _5827 = _3663 ? t2_isr_count : _5826;
    assign _5828 = _3657 ? t2_isr_count : _5827;
    assign _5830 = _3651 ? _1823 : _5828;
    assign _119 = _5830;
    assign _120 = _119;
    always @(posedge _268) begin
        if (_266)
            t2_isr_count <= _1823;
        else
            t2_isr_count <= _120;
    end
    assign _3738 = { gnd,
                     t2_isr_count };
    assign _3746 = _3738 + _3745;
    assign _3748 = _3746 < _3747;
    assign _3749 = ~ _3748;
    assign _5836 = _464[5:0];
    assign _5832 = 7'b1001111;
    assign _5833 = _434 == _5832;
    assign _5831 = _428 & _432;
    assign _5834 = _5831 & _5833;
    assign _5835 = _5834 & _2065;
    assign _5837 = _5835 ? _5836 : cfg_t2_shift;
    assign _121 = _5837;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_shift <= _1099;
        else
            cfg_t2_shift <= _121;
    end
    assign _3733 = cfg_t2_shift[3:3];
    assign _3732 = _3676 == _507;
    assign _3734 = _3732 & _3733;
    assign _3750 = _3734 & _3749;
    assign _5849 = _3750 ? _600 : _5387;
    assign _3708 = _130[8:8];
    assign _5846 = _3708 ? t2_isr : _600;
    assign _5841 = _3765 == _505;
    assign _5842 = _5841 ? _3943 : t2_isr;
    assign _5843 = _3771 ? _5842 : t2_isr;
    assign _5840 = _3676 == _501;
    assign _5844 = _5840 ? _5843 : t2_isr;
    assign _5839 = _3676 == _503;
    assign _5847 = _5839 ? _5846 : _5844;
    assign _5838 = _3676 == _507;
    assign _5850 = _5838 ? _5849 : _5847;
    assign _5851 = _3754 ? _5850 : t2_isr;
    assign _5852 = _3663 ? t2_isr : _5851;
    assign _5853 = _3657 ? t2_isr : _5852;
    assign _5855 = _3651 ? _600 : _5853;
    assign _122 = _5855;
    assign _123 = _122;
    always @(posedge _268) begin
        if (_266)
            t2_isr <= _600;
        else
            t2_isr <= _123;
    end
    assign _3924 = { _283,
                     _1363 };
    always @* begin
        case (_3768)
        0:
            _3943 <= t2_x;
        1:
            _3943 <= t2_y;
        2:
            _3943 <= _3924;
        3:
            _3943 <= t2_isr;
        4:
            _3943 <= t2_osr;
        5:
            _3943 <= _600;
        default:
            _3943 <= _3942;
        endcase
    end
    assign _5891 = _3765 == _509;
    assign _5892 = _5891 ? _3943 : t2_y;
    assign _3768 = _130[5:3];
    assign _3770 = _3768 < _497;
    assign _3765 = _130[8:6];
    assign _3767 = _3765 < _497;
    assign _3771 = _3767 & _3770;
    assign _5893 = _3771 ? _5892 : t2_y;
    assign _3791 = _130[4:0];
    assign _3792 = { _880,
                     _3791 };
    assign _3779 = _130[8:7];
    assign _5887 = _3779 == _354;
    assign _5888 = _5887 ? _3792 : t2_y;
    assign _5883 = _5871 ? _5882 : t2_y;
    assign _5884 = _5870 ? _5883 : t2_y;
    assign _5862 = _3676 == _497;
    assign _5885 = _5862 ? _5884 : t2_y;
    assign _5860 = _3676 == _499;
    assign _5889 = _5860 ? _5888 : _5885;
    assign _5859 = _3676 == _501;
    assign _5894 = _5859 ? _5893 : _5889;
    assign _5858 = _3676 == _505;
    assign _5899 = _5858 ? _5898 : _5894;
    assign _5857 = _3676 == _511;
    assign _5906 = _5857 ? _5905 : _5899;
    assign _5907 = _3754 ? _5906 : t2_y;
    assign _5908 = _3663 ? t2_y : _5907;
    assign _5909 = _3657 ? t2_y : _5908;
    assign _5911 = _3651 ? _600 : _5909;
    assign _124 = _5911;
    assign _125 = _124;
    always @(posedge _268) begin
        if (_266)
            t2_y <= _600;
        else
            t2_y <= _125;
    end
    assign _5875 = _5871 ? t2_y : t2_x;
    assign _5878 = _5875 ^ _5877;
    assign _5873 = _5863 - _509;
    assign _5874 = _5873[1:0];
    always @* begin
        case (_5874)
        0:
            _5882 <= _5878;
        1:
            _5882 <= _5879;
        2:
            _5882 <= _5880;
        default:
            _5882 <= _5881;
        endcase
    end
    assign _5871 = _130[5:5];
    assign _5917 = _5871 ? t2_x : _5882;
    assign _5868 = _503 < _5863;
    assign _5869 = ~ _5868;
    assign _5863 = _130[8:6];
    assign _5865 = _5863 < _509;
    assign _5866 = ~ _5865;
    assign _5870 = _5866 & _5869;
    assign _5918 = _5870 ? _5917 : t2_x;
    assign _5916 = _3676 == _497;
    assign _5919 = _5916 ? _5918 : t2_x;
    assign _5915 = _3676 == _499;
    assign _5923 = _5915 ? _5922 : _5919;
    assign _5914 = _3676 == _501;
    assign _5928 = _5914 ? _5927 : _5923;
    assign _5913 = _3676 == _505;
    assign _5932 = _5913 ? _5931 : _5928;
    assign _5912 = _3676 == _511;
    assign _5938 = _5912 ? _5937 : _5932;
    assign _5939 = _3754 ? _5938 : t2_x;
    assign _5940 = _3663 ? t2_x : _5939;
    assign _5941 = _3657 ? t2_x : _5940;
    assign _5943 = _3651 ? _600 : _5941;
    assign _126 = _5943;
    assign _127 = _126;
    always @(posedge _268) begin
        if (_266)
            t2_x <= _600;
        else
            t2_x <= _127;
    end
    assign _5947 = t2_x == _600;
    assign _5948 = ~ _5947;
    assign _5949 = ~ _5948;
    assign _5900 = _130[8:6];
    always @* begin
        case (_5900)
        0:
            _5958 <= vdd;
        1:
            _5958 <= _5949;
        2:
            _5958 <= _5948;
        3:
            _5958 <= _5953;
        4:
            _5958 <= _5952;
        5:
            _5958 <= _5955;
        6:
            _5958 <= _5956;
        default:
            _5958 <= _5957;
        endcase
    end
    assign _5945 = _3676 == _511;
    assign _5959 = _5945 & _5958;
    assign _5965 = _5959 | _5964;
    assign _5973 = _5965 ? _5972 : _5967;
    always @(posedge _268) begin
        if (_266)
            t2_pc <= _283;
        else
            t2_pc <= _129;
    end
    assign _5974 = _3754 ? _5973 : t2_pc;
    assign _5975 = _3663 ? t2_pc : _5974;
    assign _5976 = _3657 ? t2_pc : _5975;
    assign _5977 = _3651 ? cfg_t2_start : _5976;
    assign _128 = _5977;
    assign _129 = _128;
    assign _5982 = _3645 ? _5981 : _129;
    assign _5978 = ~ _3645;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram2
        ( .A_CLK(_268),
          .A_MEN(vdd),
          .A_WEN(_3645),
          .A_REN(_5978),
          .A_ADDR(_5982),
          .A_DIN(_464),
          .A_DLY(vdd),
          .A_BM(_8469),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_283),
          .A_BIST_DIN(_600),
          .A_BIST_BM(_600),
          .A_DOUT(_5988[15:0]) );
    assign _130 = _5988;
    assign _3676 = _130[15:13];
    assign _3678 = _3676 == _509;
    assign _3692 = _3678 & _3691;
    assign _3705 = _3692 & _3704;
    assign _3713 = _3705 | _3712;
    assign _3719 = _3713 | _3718;
    assign _3730 = _3719 | _3729;
    assign _3752 = _3730 | _3751;
    assign _3753 = ~ _3752;
    assign _3754 = _3675 & _3753;
    assign _5999 = _3754 ? _5998 : t2_delay_left;
    assign _3662 = t2_delay_left == _1124;
    assign _3663 = ~ _3662;
    assign _6002 = _3663 ? _6001 : _5999;
    assign _3657 = ~ _3656;
    assign _6003 = _3657 ? t2_delay_left : _6002;
    assign _3651 = ~ _3650;
    assign _6005 = _3651 ? _1124 : _6003;
    assign _131 = _6005;
    assign _132 = _131;
    always @(posedge _268) begin
        if (_266)
            t2_delay_left <= _1124;
        else
            t2_delay_left <= _132;
    end
    assign _3674 = t2_delay_left == _1124;
    assign _6018 = cfg_t2_clkdiv - _1469;
    assign _2065 = cfg_pair == _1482;
    assign _6007 = 7'b1001101;
    assign _6008 = _434 == _6007;
    assign _6006 = _428 & _432;
    assign _6009 = _6006 & _6008;
    assign _6010 = _6009 & _2065;
    assign _6011 = _6010 ? _464 : cfg_t2_clkdiv;
    assign _133 = _6011;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_clkdiv <= _600;
        else
            cfg_t2_clkdiv <= _133;
    end
    assign _6016 = cfg_t2_clkdiv == _600;
    assign _6020 = _6016 ? _600 : _6018;
    assign _6014 = t2_div_count - _1469;
    assign _6021 = _3656 ? _6020 : _6014;
    assign _6012 = ~ _3650;
    assign _6023 = _6012 ? _600 : _6021;
    assign _134 = _6023;
    always @(posedge _268) begin
        if (_266)
            t2_div_count <= _600;
        else
            t2_div_count <= _134;
    end
    assign _3656 = t2_div_count == _600;
    assign _3644 = ~ _3642;
    assign _3643 = _1194[2:2];
    assign _3645 = _3643 & _3644;
    always @(posedge _268) begin
        if (_266)
            t2_loaded <= _1164;
        else
            t2_loaded <= _3645;
    end
    assign _3649 = ~ t2_loaded;
    assign _3642 = cfg_ctrl[3:3];
    assign _3650 = _3642 & _3649;
    assign _3672 = _3650 & _3656;
    assign _3675 = _3672 & _3674;
    assign _6026 = _3675 & _6025;
    assign _6028 = _6026 & _6027;
    assign _6030 = _6028 & _6029;
    assign _6032 = _6030 | _6031;
    assign _135 = _6032;
    assign _739 = _135 & _738;
    assign _6034 = { _8561,
                     _739 };
    assign _6035 = t2_rx_level + _6034;
    assign _6053 = _6035 - _6052;
    assign _136 = _6053;
    always @(posedge _268) begin
        if (_266)
            t2_rx_level <= _511;
        else
            t2_rx_level <= _136;
    end
    assign _6064 = t2_rx_level == _511;
    assign _6065 = ~ _6064;
    assign _6061 = cfg_pair == _1482;
    assign _6057 = 7'b1001001;
    assign _6058 = _605 == _6057;
    assign _6054 = _604[7:7];
    assign _6055 = ~ _6054;
    assign _6056 = _1170 & _6055;
    assign _6059 = _6056 & _6058;
    assign _6062 = _6059 & _6061;
    assign _6066 = _6062 & _6065;
    assign _137 = _6066;
    assign _6043 = _137 & _6042;
    assign _6047 = _6043 | _6046;
    assign _6051 = _6047 & _6050;
    assign _6069 = _6051 ? _6068 : t2_rx_rd;
    assign _138 = _6069;
    always @(posedge _268) begin
        if (_266)
            t2_rx_rd <= _8561;
        else
            t2_rx_rd <= _138;
    end
    always @* begin
        case (t2_rx_rd)
        0:
            _765 <= t2_rx_mem_0;
        1:
            _765 <= t2_rx_mem_1;
        2:
            _765 <= t2_rx_mem_2;
        default:
            _765 <= t2_rx_mem_3;
        endcase
    end
    assign _940 = t1_rx_wr == _1445;
    assign _941 = _917 & _940;
    always @(posedge _268) begin
        if (_266)
            t1_rx_mem_3 <= _600;
        else
            if (_941)
                t1_rx_mem_3 <= _140;
    end
    assign _934 = t1_rx_wr == _354;
    assign _935 = _917 & _934;
    always @(posedge _268) begin
        if (_266)
            t1_rx_mem_2 <= _600;
        else
            if (_935)
                t1_rx_mem_2 <= _140;
    end
    assign _928 = t1_rx_wr == _351;
    assign _929 = _917 & _928;
    always @(posedge _268) begin
        if (_266)
            t1_rx_mem_1 <= _600;
        else
            if (_929)
                t1_rx_mem_1 <= _140;
    end
    assign _6071 = t1_rx_wr + _351;
    assign _6072 = _917 ? _6071 : t1_rx_wr;
    assign _139 = _6072;
    always @(posedge _268) begin
        if (_266)
            t1_rx_wr <= _8561;
        else
            t1_rx_wr <= _139;
    end
    assign _922 = t1_rx_wr == _8561;
    assign _923 = _917 & _922;
    assign _6366 = _6365[15:0];
    assign _6368 = { _6366,
                     _600 };
    assign _6362 = _6361[23:0];
    assign _6364 = { _6362,
                     _283 };
    assign _6358 = _6357[27:0];
    assign _6360 = { _6358,
                     _1124 };
    assign _6354 = _6353[29:0];
    assign _6356 = { _6354,
                     _8561 };
    assign _6350 = _6142[0:0];
    assign _6353 = _6350 ? _5065 : _5064;
    assign _6349 = _6142[1:1];
    assign _6357 = _6349 ? _6356 : _6353;
    assign _6348 = _6142[2:2];
    assign _6361 = _6348 ? _6360 : _6357;
    assign _6347 = _6142[3:3];
    assign _6365 = _6347 ? _6364 : _6361;
    assign _6346 = _6142[4:4];
    assign _6369 = _6346 ? _6368 : _6365;
    assign _6370 = _6369[15:0];
    assign _6371 = ~ _6370;
    assign _6372 = _6323 & _6371;
    assign _6342 = _6340[31:16];
    assign _6343 = { _600,
                     _6342 };
    assign _6338 = _6336[31:8];
    assign _6339 = { _283,
                     _6338 };
    assign _6334 = _6332[31:4];
    assign _6335 = { _1124,
                     _6334 };
    assign _6330 = _6328[31:2];
    assign _6331 = { _8561,
                     _6330 };
    assign _6326 = _6324[31:1];
    assign _6327 = { _1164,
                     _6326 };
    assign _6324 = { _600,
                     _6323 };
    assign _6148 = _6143[0:0];
    assign _6328 = _6148 ? _6327 : _6324;
    assign _6147 = _6143[1:1];
    assign _6332 = _6147 ? _6331 : _6328;
    assign _6146 = _6143[2:2];
    assign _6336 = _6146 ? _6335 : _6332;
    assign _6145 = _6143[3:3];
    assign _6340 = _6145 ? _6339 : _6336;
    assign _6143 = _1589 - _6142;
    assign _6144 = _6143[4:4];
    assign _6344 = _6144 ? _6343 : _6340;
    assign _6345 = _6344[15:0];
    assign _6373 = _6075 ? _6372 : _6345;
    assign _6126 = _6125[15:0];
    assign _6128 = { _6126,
                     _600 };
    assign _6122 = _6121[23:0];
    assign _6124 = { _6122,
                     _283 };
    assign _6118 = _6117[27:0];
    assign _6120 = { _6118,
                     _1124 };
    assign _6114 = _6113[29:0];
    assign _6116 = { _6114,
                     _8561 };
    assign _6110 = t1_isr_count[0:0];
    assign _6113 = _6110 ? _5065 : _5064;
    assign _6109 = t1_isr_count[1:1];
    assign _6117 = _6109 ? _6116 : _6113;
    assign _6108 = t1_isr_count[2:2];
    assign _6121 = _6108 ? _6120 : _6117;
    assign _6107 = t1_isr_count[3:3];
    assign _6125 = _6107 ? _6124 : _6121;
    assign _6106 = t1_isr_count[4:4];
    assign _6129 = _6106 ? _6128 : _6125;
    assign _6130 = _6129[15:0];
    assign _6131 = ~ _6130;
    assign _6132 = t1_isr & _6131;
    assign _6102 = _6100[31:16];
    assign _6103 = { _600,
                     _6102 };
    assign _6098 = _6096[31:8];
    assign _6099 = { _283,
                     _6098 };
    assign _6094 = _6092[31:4];
    assign _6095 = { _1124,
                     _6094 };
    assign _6090 = _6088[31:2];
    assign _6091 = { _8561,
                     _6090 };
    assign _6086 = _6084[31:1];
    assign _6087 = { _1164,
                     _6086 };
    assign _6084 = { _600,
                     t1_isr };
    assign _6082 = _6077[0:0];
    assign _6088 = _6082 ? _6087 : _6084;
    assign _6081 = _6077[1:1];
    assign _6092 = _6081 ? _6091 : _6088;
    assign _6080 = _6077[2:2];
    assign _6096 = _6080 ? _6095 : _6092;
    assign _6079 = _6077[3:3];
    assign _6100 = _6079 ? _6099 : _6096;
    assign _6077 = _1589 - t1_isr_count;
    assign _6078 = _6077[4:4];
    assign _6104 = _6078 ? _6103 : _6100;
    assign _6105 = _6104[15:0];
    assign _6133 = _6075 ? _6132 : _6105;
    assign _6074 = _2915 == _507;
    assign _6374 = _6074 ? _6373 : _6133;
    assign _140 = _6374;
    always @(posedge _268) begin
        if (_266)
            t1_rx_mem_0 <= _600;
        else
            if (_923)
                t1_rx_mem_0 <= _140;
    end
    assign _6391 = t1_rx_rd + _351;
    assign _6392 = _6389 ? _6391 : t1_rx_rd;
    assign _141 = _6392;
    always @(posedge _268) begin
        if (_266)
            t1_rx_rd <= _8561;
        else
            t1_rx_rd <= _141;
    end
    always @* begin
        case (t1_rx_rd)
        0:
            _943 <= t1_rx_mem_0;
        1:
            _943 <= t1_rx_mem_1;
        2:
            _943 <= t1_rx_mem_2;
        default:
            _943 <= t1_rx_mem_3;
        endcase
    end
    assign _719 = t0_rx_wr == _1445;
    assign _720 = _696 & _719;
    always @(posedge _268) begin
        if (_266)
            t0_rx_mem_3 <= _600;
        else
            if (_720)
                t0_rx_mem_3 <= _150;
    end
    assign _713 = t0_rx_wr == _354;
    assign _714 = _696 & _713;
    always @(posedge _268) begin
        if (_266)
            t0_rx_mem_2 <= _600;
        else
            if (_714)
                t0_rx_mem_2 <= _150;
    end
    assign _707 = t0_rx_wr == _351;
    assign _708 = _696 & _707;
    always @(posedge _268) begin
        if (_266)
            t0_rx_mem_1 <= _600;
        else
            if (_708)
                t0_rx_mem_1 <= _150;
    end
    assign _6394 = t0_rx_wr + _351;
    assign _6395 = _696 ? _6394 : t0_rx_wr;
    assign _142 = _6395;
    always @(posedge _268) begin
        if (_266)
            t0_rx_wr <= _8561;
        else
            t0_rx_wr <= _142;
    end
    assign _701 = t0_rx_wr == _8561;
    assign _702 = _696 & _701;
    assign _6632 = _6631[15:0];
    assign _6634 = { _6632,
                     _600 };
    assign _6628 = _6627[23:0];
    assign _6630 = { _6628,
                     _283 };
    assign _6624 = _6623[27:0];
    assign _6626 = { _6624,
                     _1124 };
    assign _6620 = _6619[29:0];
    assign _6622 = { _6620,
                     _8561 };
    assign _6616 = _6506[0:0];
    assign _6619 = _6616 ? _5065 : _5064;
    assign _6615 = _6506[1:1];
    assign _6623 = _6615 ? _6622 : _6619;
    assign _6614 = _6506[2:2];
    assign _6627 = _6614 ? _6626 : _6623;
    assign _6613 = _6506[3:3];
    assign _6631 = _6613 ? _6630 : _6627;
    assign _6612 = _6506[4:4];
    assign _6635 = _6612 ? _6634 : _6631;
    assign _6636 = _6635[15:0];
    assign _6637 = ~ _6636;
    assign _6638 = _6472 & _6637;
    assign _6608 = _6606[31:16];
    assign _6609 = { _600,
                     _6608 };
    assign _6604 = _6602[31:8];
    assign _6605 = { _283,
                     _6604 };
    assign _6600 = _6598[31:4];
    assign _6601 = { _1124,
                     _6600 };
    assign _6596 = _6594[31:2];
    assign _6597 = { _8561,
                     _6596 };
    assign _6592 = _6590[31:1];
    assign _6593 = { _1164,
                     _6592 };
    assign _6590 = { _600,
                     _6472 };
    assign _6588 = _6583[0:0];
    assign _6594 = _6588 ? _6593 : _6590;
    assign _6587 = _6583[1:1];
    assign _6598 = _6587 ? _6597 : _6594;
    assign _6586 = _6583[2:2];
    assign _6602 = _6586 ? _6601 : _6598;
    assign _6585 = _6583[3:3];
    assign _6606 = _6585 ? _6605 : _6602;
    assign _6583 = _1589 - _6506;
    assign _6584 = _6583[4:4];
    assign _6610 = _6584 ? _6609 : _6606;
    assign _6611 = _6610[15:0];
    assign _6639 = _1557 ? _6638 : _6611;
    assign _6574 = _6573[15:0];
    assign _6576 = { _6574,
                     _600 };
    assign _6570 = _6569[23:0];
    assign _6572 = { _6570,
                     _283 };
    assign _6566 = _6565[27:0];
    assign _6568 = { _6566,
                     _1124 };
    assign _6562 = _6561[29:0];
    assign _6564 = { _6562,
                     _8561 };
    assign _6558 = t0_isr_count[0:0];
    assign _6561 = _6558 ? _5065 : _5064;
    assign _6557 = t0_isr_count[1:1];
    assign _6565 = _6557 ? _6564 : _6561;
    assign _6556 = t0_isr_count[2:2];
    assign _6569 = _6556 ? _6568 : _6565;
    assign _6555 = t0_isr_count[3:3];
    assign _6573 = _6555 ? _6572 : _6569;
    assign _6554 = t0_isr_count[4:4];
    assign _6577 = _6554 ? _6576 : _6573;
    assign _6578 = _6577[15:0];
    assign _6579 = ~ _6578;
    assign _6580 = t0_isr & _6579;
    assign _6550 = _6548[31:16];
    assign _6551 = { _600,
                     _6550 };
    assign _6546 = _6544[31:8];
    assign _6547 = { _283,
                     _6546 };
    assign _6542 = _6540[31:4];
    assign _6543 = { _1124,
                     _6542 };
    assign _6538 = _6536[31:2];
    assign _6539 = { _8561,
                     _6538 };
    assign _6534 = _6532[31:1];
    assign _6535 = { _1164,
                     _6534 };
    assign _1582 = _1581[15:0];
    assign _1584 = { _1582,
                     _600 };
    assign _1578 = _1577[23:0];
    assign _1580 = { _1578,
                     _283 };
    assign _1574 = _1573[27:0];
    assign _1576 = { _1574,
                     _1124 };
    assign _1570 = _1569[29:0];
    assign _1572 = { _1570,
                     _8561 };
    assign _1566 = _1428[0:0];
    assign _1569 = _1566 ? _5065 : _5064;
    assign _1565 = _1428[1:1];
    assign _1573 = _1565 ? _1572 : _1569;
    assign _1564 = _1428[2:2];
    assign _1577 = _1564 ? _1576 : _1573;
    assign _1563 = _1428[3:3];
    assign _1581 = _1563 ? _1580 : _1577;
    assign _1562 = _1428[4:4];
    assign _1585 = _1562 ? _1584 : _1581;
    assign _1586 = _1585[15:0];
    assign _1587 = ~ _1586;
    assign _6470 = _1741 & _1587;
    assign _6465 = _6464[15:0];
    assign _6467 = { _6465,
                     _600 };
    assign _6461 = _6460[23:0];
    assign _6463 = { _6461,
                     _283 };
    assign _6457 = _6456[27:0];
    assign _6459 = { _6457,
                     _1124 };
    assign _6453 = _6452[29:0];
    assign _6455 = { _6453,
                     _8561 };
    assign _6449 = _6448[30:0];
    assign _6451 = { _6449,
                     _1164 };
    assign _6448 = { _600,
                     t0_isr };
    assign _6446 = _1428[0:0];
    assign _6452 = _6446 ? _6451 : _6448;
    assign _6445 = _1428[1:1];
    assign _6456 = _6445 ? _6455 : _6452;
    assign _6444 = _1428[2:2];
    assign _6460 = _6444 ? _6459 : _6456;
    assign _6443 = _1428[3:3];
    assign _6464 = _6443 ? _6463 : _6460;
    assign _6442 = _1428[4:4];
    assign _6468 = _6442 ? _6467 : _6464;
    assign _6469 = _6468[15:0];
    assign _6471 = _6469 | _6470;
    assign _6438 = _6436[31:16];
    assign _6439 = { _600,
                     _6438 };
    assign _6434 = _6432[31:8];
    assign _6435 = { _283,
                     _6434 };
    assign _6430 = _6428[31:4];
    assign _6431 = { _1124,
                     _6430 };
    assign _6426 = _6424[31:2];
    assign _6427 = { _8561,
                     _6426 };
    assign _6422 = _6420[31:1];
    assign _6423 = { _1164,
                     _6422 };
    assign _1730 = _1823 < _1428;
    assign _1727 = _1363[7:7];
    assign _1726 = _1363[6:6];
    assign _1725 = _1363[5:5];
    assign _1724 = _1363[4:4];
    assign _1723 = _1363[3:3];
    assign _1722 = _1363[2:2];
    assign _1721 = _1363[1:1];
    assign _1720 = _1363[0:0];
    always @* begin
        case (cfg_t0_in_base)
        0:
            _1728 <= _1720;
        1:
            _1728 <= _1721;
        2:
            _1728 <= _1722;
        3:
            _1728 <= _1723;
        4:
            _1728 <= _1724;
        5:
            _1728 <= _1725;
        6:
            _1728 <= _1726;
        default:
            _1728 <= _1727;
        endcase
    end
    assign _1731 = _1728 & _1730;
    assign _1718 = _1745 < _1428;
    assign _1715 = _1363[7:7];
    assign _1714 = _1363[6:6];
    assign _1713 = _1363[5:5];
    assign _1712 = _1363[4:4];
    assign _1711 = _1363[3:3];
    assign _1710 = _1363[2:2];
    assign _1709 = _1363[1:1];
    assign _1708 = _1363[0:0];
    assign _1707 = cfg_t0_in_base + _509;
    always @* begin
        case (_1707)
        0:
            _1716 <= _1708;
        1:
            _1716 <= _1709;
        2:
            _1716 <= _1710;
        3:
            _1716 <= _1711;
        4:
            _1716 <= _1712;
        5:
            _1716 <= _1713;
        6:
            _1716 <= _1714;
        default:
            _1716 <= _1715;
        endcase
    end
    assign _1719 = _1716 & _1718;
    assign _1704 = _5302 < _1428;
    assign _1701 = _1363[7:7];
    assign _1700 = _1363[6:6];
    assign _1699 = _1363[5:5];
    assign _1698 = _1363[4:4];
    assign _1697 = _1363[3:3];
    assign _1696 = _1363[2:2];
    assign _1695 = _1363[1:1];
    assign _1694 = _1363[0:0];
    assign _1693 = cfg_t0_in_base + _507;
    always @* begin
        case (_1693)
        0:
            _1702 <= _1694;
        1:
            _1702 <= _1695;
        2:
            _1702 <= _1696;
        3:
            _1702 <= _1697;
        4:
            _1702 <= _1698;
        5:
            _1702 <= _1699;
        6:
            _1702 <= _1700;
        default:
            _1702 <= _1701;
        endcase
    end
    assign _1705 = _1702 & _1704;
    assign _1690 = _5288 < _1428;
    assign _1687 = _1363[7:7];
    assign _1686 = _1363[6:6];
    assign _1685 = _1363[5:5];
    assign _1684 = _1363[4:4];
    assign _1683 = _1363[3:3];
    assign _1682 = _1363[2:2];
    assign _1681 = _1363[1:1];
    assign _1680 = _1363[0:0];
    assign _1679 = cfg_t0_in_base + _505;
    always @* begin
        case (_1679)
        0:
            _1688 <= _1680;
        1:
            _1688 <= _1681;
        2:
            _1688 <= _1682;
        3:
            _1688 <= _1683;
        4:
            _1688 <= _1684;
        5:
            _1688 <= _1685;
        6:
            _1688 <= _1686;
        default:
            _1688 <= _1687;
        endcase
    end
    assign _1691 = _1688 & _1690;
    assign _1676 = _5274 < _1428;
    assign _1673 = _1363[7:7];
    assign _1672 = _1363[6:6];
    assign _1671 = _1363[5:5];
    assign _1670 = _1363[4:4];
    assign _1669 = _1363[3:3];
    assign _1668 = _1363[2:2];
    assign _1667 = _1363[1:1];
    assign _1666 = _1363[0:0];
    assign _1665 = cfg_t0_in_base + _503;
    always @* begin
        case (_1665)
        0:
            _1674 <= _1666;
        1:
            _1674 <= _1667;
        2:
            _1674 <= _1668;
        3:
            _1674 <= _1669;
        4:
            _1674 <= _1670;
        5:
            _1674 <= _1671;
        6:
            _1674 <= _1672;
        default:
            _1674 <= _1673;
        endcase
    end
    assign _1677 = _1674 & _1676;
    assign _1662 = _5260 < _1428;
    assign _1659 = _1363[7:7];
    assign _1658 = _1363[6:6];
    assign _1657 = _1363[5:5];
    assign _1656 = _1363[4:4];
    assign _1655 = _1363[3:3];
    assign _1654 = _1363[2:2];
    assign _1653 = _1363[1:1];
    assign _1652 = _1363[0:0];
    assign _1651 = cfg_t0_in_base + _501;
    always @* begin
        case (_1651)
        0:
            _1660 <= _1652;
        1:
            _1660 <= _1653;
        2:
            _1660 <= _1654;
        3:
            _1660 <= _1655;
        4:
            _1660 <= _1656;
        5:
            _1660 <= _1657;
        6:
            _1660 <= _1658;
        default:
            _1660 <= _1659;
        endcase
    end
    assign _1663 = _1660 & _1662;
    assign _1648 = _5246 < _1428;
    assign _1645 = _1363[7:7];
    assign _1644 = _1363[6:6];
    assign _1643 = _1363[5:5];
    assign _1642 = _1363[4:4];
    assign _1641 = _1363[3:3];
    assign _1640 = _1363[2:2];
    assign _1639 = _1363[1:1];
    assign _1638 = _1363[0:0];
    assign _1637 = cfg_t0_in_base + _499;
    always @* begin
        case (_1637)
        0:
            _1646 <= _1638;
        1:
            _1646 <= _1639;
        2:
            _1646 <= _1640;
        3:
            _1646 <= _1641;
        4:
            _1646 <= _1642;
        5:
            _1646 <= _1643;
        6:
            _1646 <= _1644;
        default:
            _1646 <= _1645;
        endcase
    end
    assign _1649 = _1646 & _1648;
    assign _1634 = _5232 < _1428;
    assign _1631 = _1363[7:7];
    assign _1630 = _1363[6:6];
    assign _1629 = _1363[5:5];
    assign _1628 = _1363[4:4];
    assign _1627 = _1363[3:3];
    assign _1626 = _1363[2:2];
    assign _1625 = _1363[1:1];
    assign _1624 = _1363[0:0];
    assign _6401 = _464[2:0];
    assign _6398 = _434 == _5797;
    assign _6396 = _428 & _432;
    assign _6399 = _6396 & _6398;
    assign _6400 = _6399 & _1182;
    assign _6402 = _6400 ? _6401 : cfg_t0_in_base;
    assign _143 = _6402;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_in_base <= _511;
        else
            cfg_t0_in_base <= _143;
    end
    assign _1623 = cfg_t0_in_base + _497;
    always @* begin
        case (_1623)
        0:
            _1632 <= _1624;
        1:
            _1632 <= _1625;
        2:
            _1632 <= _1626;
        3:
            _1632 <= _1627;
        4:
            _1632 <= _1628;
        5:
            _1632 <= _1629;
        6:
            _1632 <= _1630;
        default:
            _1632 <= _1631;
        endcase
    end
    assign _1635 = _1632 & _1634;
    assign _1732 = { _1635,
                     _1649,
                     _1663,
                     _1677,
                     _1691,
                     _1705,
                     _1719,
                     _1731 };
    assign _1733 = { _283,
                     _1732 };
    assign _1620 = _247[8:7];
    always @* begin
        case (_1620)
        0:
            _1741 <= _1733;
        1:
            _1741 <= t0_x;
        2:
            _1741 <= t0_y;
        default:
            _1741 <= _600;
        endcase
    end
    assign _6420 = { _1741,
                     t0_isr };
    assign _6419 = _1428[0:0];
    assign _6424 = _6419 ? _6423 : _6420;
    assign _6418 = _1428[1:1];
    assign _6428 = _6418 ? _6427 : _6424;
    assign _6417 = _1428[2:2];
    assign _6432 = _6417 ? _6431 : _6428;
    assign _6416 = _1428[3:3];
    assign _6436 = _6416 ? _6435 : _6432;
    assign _6415 = _1428[4:4];
    assign _6440 = _6415 ? _6439 : _6436;
    assign _6441 = _6440[15:0];
    assign _6472 = _1557 ? _6471 : _6441;
    assign _6474 = _1434 ? _600 : _6472;
    assign _6413 = _1392 ? t0_isr : _600;
    assign _6408 = _1519 == _505;
    assign _6409 = _6408 ? _2228 : t0_isr;
    assign _6410 = _1525 ? _6409 : t0_isr;
    assign _6406 = _1220 == _501;
    assign _6411 = _6406 ? _6410 : t0_isr;
    assign _6405 = _1220 == _503;
    assign _6414 = _6405 ? _6413 : _6411;
    assign _6404 = _1220 == _507;
    assign _6475 = _6404 ? _6474 : _6414;
    assign _6476 = _1438 ? _6475 : t0_isr;
    assign _6477 = _1215 ? t0_isr : _6476;
    assign _6478 = _1209 ? t0_isr : _6477;
    assign _6480 = _1203 ? _600 : _6478;
    assign _144 = _6480;
    assign _145 = _144;
    always @(posedge _268) begin
        if (_266)
            t0_isr <= _600;
        else
            t0_isr <= _145;
    end
    assign _6532 = { _600,
                     t0_isr };
    assign _6530 = _6525[0:0];
    assign _6536 = _6530 ? _6535 : _6532;
    assign _6529 = _6525[1:1];
    assign _6540 = _6529 ? _6539 : _6536;
    assign _6528 = _6525[2:2];
    assign _6544 = _6528 ? _6543 : _6540;
    assign _6527 = _6525[3:3];
    assign _6548 = _6527 ? _6547 : _6544;
    assign _6504 = _6502[4:0];
    assign _6501 = { gnd,
                     _1428 };
    assign _6500 = { gnd,
                     t0_isr_count };
    assign _6502 = _6500 + _6501;
    assign _6503 = _2137 < _6502;
    assign _6506 = _6503 ? _1589 : _6504;
    assign _6486 = _464[4:0];
    assign _6483 = _434 == _5804;
    assign _6481 = _428 & _432;
    assign _6484 = _6481 & _6483;
    assign _6485 = _6484 & _1182;
    assign _6487 = _6485 ? _6486 : cfg_t0_threshold;
    assign _146 = _6487;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_threshold <= _666;
        else
            cfg_t0_threshold <= _146;
    end
    assign _1431 = { gnd,
                     cfg_t0_threshold };
    assign _1426 = { gnd,
                     _1423 };
    assign _1423 = _247[3:0];
    assign _1425 = _1423 == _1124;
    assign _1428 = _1425 ? _1589 : _1426;
    assign _1429 = { gnd,
                     _1428 };
    assign _1422 = { gnd,
                     t0_isr_count };
    assign _1430 = _1422 + _1429;
    assign _1432 = _1430 < _1431;
    assign _1433 = ~ _1432;
    assign _1417 = cfg_t0_shift[3:3];
    assign _1416 = _1220 == _507;
    assign _1418 = _1416 & _1417;
    assign _1434 = _1418 & _1433;
    assign _6508 = _1434 ? _1823 : _6506;
    assign _1392 = _247[8:8];
    assign _6497 = _1392 ? t0_isr_count : _1823;
    assign _6491 = _1519 == _505;
    assign _6493 = _6491 ? _1823 : t0_isr_count;
    assign _6494 = _1525 ? _6493 : t0_isr_count;
    assign _6490 = _1220 == _501;
    assign _6495 = _6490 ? _6494 : t0_isr_count;
    assign _6489 = _1220 == _503;
    assign _6498 = _6489 ? _6497 : _6495;
    assign _6488 = _1220 == _507;
    assign _6509 = _6488 ? _6508 : _6498;
    assign _6510 = _1438 ? _6509 : t0_isr_count;
    assign _6511 = _1215 ? t0_isr_count : _6510;
    assign _6512 = _1209 ? t0_isr_count : _6511;
    assign _6514 = _1203 ? _1823 : _6512;
    assign _147 = _6514;
    assign _148 = _147;
    always @(posedge _268) begin
        if (_266)
            t0_isr_count <= _1823;
        else
            t0_isr_count <= _148;
    end
    assign _6525 = _1589 - t0_isr_count;
    assign _6526 = _6525[4:4];
    assign _6552 = _6526 ? _6551 : _6548;
    assign _6553 = _6552[15:0];
    assign _6520 = _464[5:0];
    assign _6517 = _434 == _5832;
    assign _6515 = _428 & _432;
    assign _6518 = _6515 & _6517;
    assign _6519 = _6518 & _1182;
    assign _6521 = _6519 ? _6520 : cfg_t0_shift;
    assign _149 = _6521;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_shift <= _1099;
        else
            cfg_t0_shift <= _149;
    end
    assign _1557 = cfg_t0_shift[1:1];
    assign _6581 = _1557 ? _6580 : _6553;
    assign _6523 = _1220 == _507;
    assign _6640 = _6523 ? _6639 : _6581;
    assign _150 = _6640;
    always @(posedge _268) begin
        if (_266)
            t0_rx_mem_0 <= _600;
        else
            if (_702)
                t0_rx_mem_0 <= _150;
    end
    assign _7292 = t0_rx_rd + _351;
    assign _7289 = ~ _7270;
    assign _7286 = _2092 == _8561;
    assign _7287 = _257 & _7286;
    assign _7282 = ~ _6865;
    assign _7278 = _2092 == _8561;
    assign _7276 = _1035 == _354;
    assign _7279 = _7276 & _7278;
    assign _7280 = ~ _7279;
    assign _6651 = t0_rx_level == _511;
    assign _6652 = ~ _6651;
    assign _6648 = cfg_pair == _1164;
    assign _6645 = _605 == _6057;
    assign _6641 = _604[7:7];
    assign _6642 = ~ _6641;
    assign _6643 = _1170 & _6642;
    assign _6646 = _6643 & _6645;
    assign _6649 = _6646 & _6648;
    assign _6653 = _6649 & _6652;
    assign _151 = _6653;
    assign _7281 = _151 & _7280;
    assign _7283 = _7281 & _7282;
    assign _6879 = ~ _2950;
    assign _7259 = ~ _2950;
    assign _7256 = _2915 == _503;
    assign _7232 = t1_delay_left - _8486;
    assign _7226 = _7224[3:2];
    assign _7227 = { _8561,
                     _7226 };
    assign _7221 = _2908[0:0];
    assign _7224 = _7221 ? _8478 : _8477;
    assign _6659 = _464[5:0];
    assign _6656 = _434 == _4404;
    assign _6654 = _428 & _432;
    assign _6657 = _6654 & _6656;
    assign _6658 = _6657 & _2081;
    assign _6660 = _6658 ? _6659 : cfg_t1_sideset;
    assign _152 = _6660;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_sideset <= _1099;
        else
            cfg_t1_sideset <= _152;
    end
    assign _2908 = cfg_t1_sideset[5:4];
    assign _7220 = _2908[1:1];
    assign _7228 = _7220 ? _7227 : _7224;
    assign _3497 = _193[12:9];
    assign _7229 = _3497 & _7228;
    assign _2990 = _2989 & _915;
    assign _6387 = t1_rx_level == _511;
    assign _6388 = ~ _6387;
    assign _6383 = _2092 == _351;
    assign _6384 = _257 & _6383;
    assign _6378 = _2092 == _351;
    assign _6376 = _1035 == _354;
    assign _6379 = _6376 & _6378;
    assign _6380 = ~ _6379;
    assign _6671 = t1_rx_level == _511;
    assign _6672 = ~ _6671;
    assign _6668 = cfg_pair == _1164;
    assign _605 = _604[6:0];
    assign _6665 = _605 == _5121;
    assign _6661 = _604[7:7];
    assign _6662 = ~ _6661;
    assign _1169 = host_bit_count == _5232;
    assign _1170 = _422 & _1169;
    assign _6663 = _1170 & _6662;
    assign _6666 = _6663 & _6665;
    assign _6669 = _6666 & _6668;
    assign _6673 = _6669 & _6672;
    assign _153 = _6673;
    assign _6381 = _153 & _6380;
    assign _6385 = _6381 | _6384;
    assign _6389 = _6385 & _6388;
    assign _6687 = { _8561,
                     _6389 };
    assign _916 = ~ _915;
    assign _6681 = _2993 & _2989;
    assign _6679 = ~ _915;
    assign _6677 = ~ _2947;
    assign _6675 = _2915 == _503;
    assign _6676 = _2914 & _6675;
    assign _6678 = _6676 & _6677;
    assign _6680 = _6678 & _6679;
    assign _6682 = _6680 | _6681;
    assign _154 = _6682;
    assign _917 = _154 & _916;
    assign _6684 = { _8561,
                     _917 };
    assign _6685 = t1_rx_level + _6684;
    assign _6688 = _6685 - _6687;
    assign _155 = _6688;
    always @(posedge _268) begin
        if (_266)
            t1_rx_level <= _511;
        else
            t1_rx_level <= _155;
    end
    assign _915 = t1_rx_level == _503;
    assign _2955 = ~ _2947;
    assign _2954 = _2915 == _503;
    assign _2956 = _2954 & _2955;
    assign _2957 = _2956 & _915;
    assign _2946 = _2915 == _503;
    assign _2948 = _2946 & _2947;
    assign _2951 = _2948 & _2950;
    assign _2943 = ~ _2942;
    assign _2930 = ~ _2929;
    assign _5980 = _434[5:0];
    assign _5979 = cfg_load[1:0];
    assign _5981 = { _5979,
                     _5980 };
    assign _7204 = _193[5:0];
    assign _6694 = _464[7:0];
    assign _6691 = _434 == _4411;
    assign _6689 = _428 & _432;
    assign _6692 = _6689 & _6691;
    assign _6693 = _6692 & _2081;
    assign _6695 = _6693 ? _6694 : cfg_t1_start;
    assign _156 = _6695;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_start <= _283;
        else
            cfg_t1_start <= _156;
    end
    assign _6709 = cfg_t1_start[7:6];
    assign _6703 = _193[1:0];
    assign _6702 = _3018 == _1445;
    assign _6704 = _6702 ? _6703 : t1_page;
    assign _6700 = _2915 == _499;
    assign _6705 = _6700 ? _6704 : t1_page;
    assign _6706 = _2993 ? _6705 : t1_page;
    assign _6707 = _2902 ? t1_page : _6706;
    assign _6708 = _2896 ? t1_page : _6707;
    assign _6710 = _2890 ? _6709 : _6708;
    assign _157 = _6710;
    assign _158 = _157;
    always @(posedge _268) begin
        if (_266)
            t1_page <= _8561;
        else
            t1_page <= _158;
    end
    assign _7205 = { t1_page,
                     _7204 };
    assign _6716 = _464[7:0];
    assign _6713 = _434 == _4539;
    assign _6711 = _428 & _432;
    assign _6714 = _6711 & _6713;
    assign _6715 = _6714 & _2081;
    assign _6717 = _6715 ? _6716 : cfg_t1_timeout_vector;
    assign _159 = _6717;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_timeout_vector <= _283;
        else
            cfg_t1_timeout_vector <= _159;
    end
    assign _7203 = _2915 == _511;
    assign _7206 = _7203 ? _7205 : cfg_t1_timeout_vector;
    assign _7201 = t1_pc + _577;
    assign _6726 = _2939 - _1469;
    assign _6727 = _6724 ? _6726 : t1_wait_count;
    assign _6728 = _2902 ? t1_wait_count : _6727;
    assign _6729 = _2896 ? t1_wait_count : _6728;
    assign _6731 = _2890 ? _600 : _6729;
    assign _160 = _6731;
    assign _161 = _160;
    always @(posedge _268) begin
        if (_266)
            t1_wait_count <= _600;
        else
            t1_wait_count <= _161;
    end
    assign _6734 = _434 == _4560;
    assign _6732 = _428 & _432;
    assign _6735 = _6732 & _6734;
    assign _6736 = _6735 & _2081;
    assign _6737 = _6736 ? _464 : cfg_t1_timeout;
    assign _162 = _6737;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_timeout <= _600;
        else
            cfg_t1_timeout <= _162;
    end
    assign _6723 = ~ _2941;
    assign _6720 = ~ _2929;
    assign _6719 = _2915 == _509;
    assign _6721 = _6719 & _6720;
    assign _6722 = _6721 & _2932;
    assign _6724 = _6722 & _6723;
    assign _6739 = _6724 ? _1482 : t1_waiting;
    assign _6741 = _2993 ? _1164 : _6739;
    assign _6742 = _2902 ? t1_waiting : _6741;
    assign _6743 = _2896 ? t1_waiting : _6742;
    assign _6745 = _2890 ? _1164 : _6743;
    assign _163 = _6745;
    assign _164 = _163;
    always @(posedge _268) begin
        if (_266)
            t1_waiting <= _1164;
        else
            t1_waiting <= _164;
    end
    assign _2939 = t1_waiting ? t1_wait_count : cfg_t1_timeout;
    assign _2941 = _2939 == _600;
    assign _2932 = _193[4:4];
    assign _2942 = _2932 & _2941;
    assign _2928 = _193[8:8];
    assign _2926 = _1363[7:7];
    assign _2925 = _1363[6:6];
    assign _2924 = _1363[5:5];
    assign _2923 = _1363[4:4];
    assign _2922 = _1363[3:3];
    assign _2921 = _1363[2:2];
    assign _2920 = _1363[1:1];
    assign _2919 = _1363[0:0];
    assign _2918 = _193[7:5];
    always @* begin
        case (_2918)
        0:
            _2927 <= _2919;
        1:
            _2927 <= _2920;
        2:
            _2927 <= _2921;
        3:
            _2927 <= _2922;
        4:
            _2927 <= _2923;
        5:
            _2927 <= _2924;
        6:
            _2927 <= _2925;
        default:
            _2927 <= _2926;
        endcase
    end
    assign _2929 = _2927 == _2928;
    assign _7196 = ~ _2929;
    assign _7195 = _2915 == _509;
    assign _7197 = _7195 & _7196;
    assign _7198 = _7197 & _2942;
    assign _7191 = t1_isr_count < cfg_t1_threshold;
    assign _7190 = t1_osr_count < cfg_t1_threshold;
    assign _7188 = t1_x == t1_y;
    assign _7189 = ~ _7188;
    assign _7185 = t1_y == _600;
    assign _7186 = ~ _7185;
    assign _7187 = ~ _7186;
    assign _7170 = t1_x - _1469;
    assign _7168 = _7134 == _507;
    assign _7171 = _7168 ? _7170 : t1_x;
    assign _7164 = _7129 == _351;
    assign _7165 = _7164 ? _3364 : t1_x;
    assign _7159 = _3004 == _511;
    assign _7160 = _7159 ? _3182 : t1_x;
    assign _7161 = _3010 ? _7160 : t1_x;
    assign _7155 = _3018 == _351;
    assign _7156 = _7155 ? _3031 : t1_x;
    assign _7115 = ~ _7111;
    assign _7114 = _7109 | _7111;
    assign _7113 = _7109 & _7111;
    assign _7110 = _193[4:4];
    assign _7111 = _7110 ? t1_y : t1_x;
    assign _7138 = t1_y - _1469;
    assign _7136 = _7134 == _503;
    assign _7139 = _7136 ? _7138 : t1_y;
    assign _7129 = _193[8:7];
    assign _7131 = _7129 == _354;
    assign _7132 = _7131 ? _3364 : t1_y;
    assign _3174 = cfg_t1_shift[4:4];
    assign _3175 = { _3174,
                     _3174 };
    assign _3176 = { _3175,
                     _3175 };
    assign _3177 = { _3176,
                     _3176 };
    assign _3178 = { _3177,
                     _3177 };
    assign _3179 = { _3178,
                     _3178 };
    assign _6748 = _434 == _4574;
    assign _6746 = _428 & _432;
    assign _6749 = _6746 & _6748;
    assign _6750 = _6749 & _2081;
    assign _6751 = _6750 ? _464 : cfg_t1_crc_init_lo;
    assign _165 = _6751;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_crc_init_lo <= _600;
        else
            cfg_t1_crc_init_lo <= _165;
    end
    assign _6754 = _434 == _4580;
    assign _6752 = _428 & _432;
    assign _6755 = _6752 & _6754;
    assign _6756 = _6755 & _2081;
    assign _6757 = _6756 ? _464 : cfg_t1_crc_init_hi;
    assign _166 = _6757;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_crc_init_hi <= _600;
        else
            cfg_t1_crc_init_hi <= _166;
    end
    assign _6841 = { cfg_t1_crc_init_hi,
                     cfg_t1_crc_init_lo };
    assign _6838 = t1_crc[31:16];
    assign _6839 = { _600,
                     _6838 };
    assign _6840 = _6778 ? _6839 : _6835;
    assign _6842 = _6776 ? _6841 : _6840;
    assign _6843 = _3010 ? _6842 : _6835;
    assign _6836 = _2915 == _501;
    assign _6844 = _6836 ? _6843 : _6835;
    assign _6824 = _6804[15:15];
    assign _6823 = _6804[14:14];
    assign _6822 = _6804[13:13];
    assign _6821 = _6804[12:12];
    assign _6820 = _6804[11:11];
    assign _6819 = _6804[10:10];
    assign _6818 = _6804[9:9];
    assign _6817 = _6804[8:8];
    assign _6816 = _6804[7:7];
    assign _6815 = _6804[6:6];
    assign _6814 = _6804[5:5];
    assign _6813 = _6804[4:4];
    assign _6812 = _6804[3:3];
    assign _6811 = _6804[2:2];
    assign _6810 = _6804[1:1];
    assign _6809 = _6804[0:0];
    assign _6807 = _2983 - _1745;
    assign _6808 = _6807[3:0];
    always @* begin
        case (_6808)
        0:
            _6825 <= _6809;
        1:
            _6825 <= _6810;
        2:
            _6825 <= _6811;
        3:
            _6825 <= _6812;
        4:
            _6825 <= _6813;
        5:
            _6825 <= _6814;
        6:
            _6825 <= _6815;
        7:
            _6825 <= _6816;
        8:
            _6825 <= _6817;
        9:
            _6825 <= _6818;
        10:
            _6825 <= _6819;
        11:
            _6825 <= _6820;
        12:
            _6825 <= _6821;
        13:
            _6825 <= _6822;
        14:
            _6825 <= _6823;
        default:
            _6825 <= _6824;
        endcase
    end
    assign _6803 = _6270 & _3332;
    assign _3360 = _3358[31:16];
    assign _3361 = { _600,
                     _3360 };
    assign _3356 = _3354[31:8];
    assign _3357 = { _283,
                     _3356 };
    assign _3352 = _3350[31:4];
    assign _3353 = { _1124,
                     _3352 };
    assign _3348 = _3346[31:2];
    assign _3349 = { _8561,
                     _3348 };
    assign _3344 = _3342[31:1];
    assign _3345 = { _1164,
                     _3344 };
    assign _3342 = { _600,
                     t1_osr };
    assign _3340 = _3335[0:0];
    assign _3346 = _3340 ? _3345 : _3342;
    assign _3339 = _3335[1:1];
    assign _3350 = _3339 ? _3349 : _3346;
    assign _3338 = _3335[2:2];
    assign _3354 = _3338 ? _3353 : _3350;
    assign _3337 = _3335[3:3];
    assign _3358 = _3337 ? _3357 : _3354;
    assign _3335 = _1589 - _2983;
    assign _3336 = _3335[4:4];
    assign _3362 = _3336 ? _3361 : _3358;
    assign _3363 = _3362[15:0];
    assign _3333 = t1_osr & _3332;
    assign _3364 = _3306 ? _3363 : _3333;
    assign _6804 = _6790 ? _6803 : _3364;
    assign _6805 = _6804[0:0];
    assign _6802 = _6790 ? _6075 : _3306;
    assign _6826 = _6802 ? _6825 : _6805;
    assign _6801 = t1_crc[0:0];
    assign _6827 = _6801 ^ _6826;
    assign _6828 = { _6827,
                     _6827 };
    assign _6829 = { _6828,
                     _6828 };
    assign _6830 = { _6829,
                     _6829 };
    assign _6831 = { _6830,
                     _6830 };
    assign _6832 = { _6831,
                     _6831 };
    assign _6760 = _434 == _4586;
    assign _6758 = _428 & _432;
    assign _6761 = _6758 & _6760;
    assign _6762 = _6761 & _2081;
    assign _6763 = _6762 ? _464 : cfg_t1_crc_poly_lo;
    assign _167 = _6763;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_crc_poly_lo <= _600;
        else
            cfg_t1_crc_poly_lo <= _167;
    end
    assign _6766 = _434 == _4592;
    assign _6764 = _428 & _432;
    assign _6767 = _6764 & _6766;
    assign _6768 = _6767 & _2081;
    assign _6769 = _6768 ? _464 : cfg_t1_crc_poly_hi;
    assign _168 = _6769;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_crc_poly_hi <= _600;
        else
            cfg_t1_crc_poly_hi <= _168;
    end
    assign _6800 = { cfg_t1_crc_poly_hi,
                     cfg_t1_crc_poly_lo };
    assign _6833 = _6800 & _6832;
    assign _6798 = t1_crc[31:1];
    assign _6799 = { _1164,
                     _6798 };
    assign _6834 = _6799 ^ _6833;
    assign _6794 = _2915 == _507;
    assign _6792 = _2915 == _505;
    assign _6790 = cfg_t1_shift[5:5];
    assign _6795 = _6790 ? _6794 : _6792;
    assign _6778 = _3007 == _499;
    assign _6779 = _6778 ? gnd : t1_crc_run;
    assign _6776 = _3004 == _499;
    assign _6781 = _6776 ? _1482 : _6779;
    assign _6782 = _3010 ? _6781 : t1_crc_run;
    assign _6774 = _2915 == _501;
    assign _6783 = _6774 ? _6782 : t1_crc_run;
    assign _6784 = _2993 ? _6783 : t1_crc_run;
    assign _6785 = _2902 ? t1_crc_run : _6784;
    assign _6786 = _2896 ? t1_crc_run : _6785;
    assign _6788 = _2890 ? _1482 : _6786;
    assign _169 = _6788;
    assign _170 = _169;
    always @(posedge _268) begin
        if (_266)
            t1_crc_run <= _1164;
        else
            t1_crc_run <= _170;
    end
    assign _6789 = _2993 & t1_crc_run;
    assign _6796 = _6789 & _6795;
    assign _6835 = _6796 ? _6834 : t1_crc;
    assign _6845 = _2993 ? _6844 : _6835;
    assign _6846 = _2902 ? t1_crc : _6845;
    assign _6847 = _2896 ? t1_crc : _6846;
    assign _6848 = _2890 ? _6841 : _6847;
    assign _171 = _6848;
    assign _172 = _171;
    always @(posedge _268) begin
        if (_266)
            t1_crc <= _1549;
        else
            t1_crc <= _172;
    end
    assign _3180 = t1_crc ^ _3179;
    assign _3181 = _3180[15:0];
    assign _7017 = _7016[15:0];
    assign _7019 = { _7017,
                     _600 };
    assign _7013 = _7012[23:0];
    assign _7015 = { _7013,
                     _283 };
    assign _7009 = _7008[27:0];
    assign _7011 = { _7009,
                     _1124 };
    assign _7005 = _7004[29:0];
    assign _7007 = { _7005,
                     _8561 };
    assign _7001 = _7000[30:0];
    assign _7003 = { _7001,
                     _1164 };
    assign _7000 = { _600,
                     t1_osr };
    assign _6998 = _2983[0:0];
    assign _7004 = _6998 ? _7003 : _7000;
    assign _6997 = _2983[1:1];
    assign _7008 = _6997 ? _7007 : _7004;
    assign _6996 = _2983[2:2];
    assign _7012 = _6996 ? _7011 : _7008;
    assign _6995 = _2983[3:3];
    assign _7016 = _6995 ? _7015 : _7012;
    assign _6994 = _2983[4:4];
    assign _7020 = _6994 ? _7019 : _7016;
    assign _7021 = _7020[15:0];
    assign _6990 = _6988[31:16];
    assign _6991 = { _600,
                     _6990 };
    assign _6986 = _6984[31:8];
    assign _6987 = { _283,
                     _6986 };
    assign _6982 = _6980[31:4];
    assign _6983 = { _1124,
                     _6982 };
    assign _6978 = _6976[31:2];
    assign _6979 = { _8561,
                     _6978 };
    assign _6974 = _6972[31:1];
    assign _6975 = { _1164,
                     _6974 };
    assign _6972 = { _600,
                     t1_osr };
    assign _6970 = _2983[0:0];
    assign _6976 = _6970 ? _6975 : _6972;
    assign _6969 = _2983[1:1];
    assign _6980 = _6969 ? _6979 : _6976;
    assign _6968 = _2983[2:2];
    assign _6984 = _6968 ? _6983 : _6980;
    assign _6967 = _2983[3:3];
    assign _6988 = _6967 ? _6987 : _6984;
    assign _6966 = _2983[4:4];
    assign _6992 = _6966 ? _6991 : _6988;
    assign _6993 = _6992[15:0];
    assign _3306 = cfg_t1_shift[0:0];
    assign _7022 = _3306 ? _7021 : _6993;
    assign _7023 = _6921 ? _6955 : _7022;
    assign _6964 = _2947 ? _6955 : _6956;
    assign _6960 = _3004 == _503;
    assign _6961 = _6960 ? _3182 : _6956;
    assign _6962 = _3010 ? _6961 : _6956;
    assign _6959 = _2915 == _501;
    assign _6963 = _6959 ? _6962 : _6956;
    assign _6958 = _2915 == _503;
    assign _6965 = _6958 ? _6964 : _6963;
    assign _6957 = _2915 == _505;
    assign _7024 = _6957 ? _7023 : _6965;
    assign _6952 = t1_tx_wr == _1445;
    assign _6953 = _6872 & _6952;
    always @(posedge _268) begin
        if (_266)
            t1_tx_mem_3 <= _600;
        else
            if (_6953)
                t1_tx_mem_3 <= _6930;
    end
    assign _6946 = t1_tx_wr == _354;
    assign _6947 = _6872 & _6946;
    always @(posedge _268) begin
        if (_266)
            t1_tx_mem_2 <= _600;
        else
            if (_6947)
                t1_tx_mem_2 <= _6930;
    end
    assign _6940 = t1_tx_wr == _351;
    assign _6941 = _6872 & _6940;
    always @(posedge _268) begin
        if (_266)
            t1_tx_mem_1 <= _600;
        else
            if (_6941)
                t1_tx_mem_1 <= _6930;
    end
    assign _6877 = t1_tx_wr + _351;
    assign _6878 = _6872 ? _6877 : t1_tx_wr;
    assign _173 = _6878;
    always @(posedge _268) begin
        if (_266)
            t1_tx_wr <= _8561;
        else
            t1_tx_wr <= _173;
    end
    assign _6934 = t1_tx_wr == _8561;
    assign _6935 = _6872 & _6934;
    assign _174 = _722;
    assign _6929 = _6851 ? _207 : _464;
    assign _6930 = _200 ? _174 : _6929;
    always @(posedge _268) begin
        if (_266)
            t1_tx_mem_0 <= _600;
        else
            if (_6935)
                t1_tx_mem_0 <= _6930;
    end
    assign _6885 = t1_tx_rd + _351;
    assign _6886 = _6880 ? _6885 : t1_tx_rd;
    assign _175 = _6886;
    always @(posedge _268) begin
        if (_266)
            t1_tx_rd <= _8561;
        else
            t1_tx_rd <= _175;
    end
    always @* begin
        case (t1_tx_rd)
        0:
            _6955 <= t1_tx_mem_0;
        1:
            _6955 <= t1_tx_mem_1;
        2:
            _6955 <= t1_tx_mem_2;
        default:
            _6955 <= t1_tx_mem_3;
        endcase
    end
    assign _2950 = t1_tx_level == _511;
    assign _6888 = ~ _2950;
    assign _6915 = _6913[4:0];
    assign _6912 = { gnd,
                     _2983 };
    assign _6911 = { gnd,
                     t1_osr_count };
    assign _6913 = _6911 + _6912;
    assign _6914 = _2137 < _6913;
    assign _6917 = _6914 ? _1589 : _6915;
    assign _6918 = _6917 < cfg_t1_threshold;
    assign _6919 = ~ _6918;
    assign _6907 = _2915 == _505;
    assign _6908 = _2993 & _6907;
    assign _6909 = _6908 & _2961;
    assign _6920 = _6909 & _6919;
    assign _6921 = _6920 & _6888;
    assign _6923 = _6921 ? _1823 : _6917;
    assign _6904 = _2947 ? _1823 : _6891;
    assign _6898 = _3004 == _503;
    assign _6900 = _6898 ? _1823 : _6891;
    assign _6901 = _3010 ? _6900 : _6891;
    assign _6896 = _2915 == _501;
    assign _6902 = _6896 ? _6901 : _6891;
    assign _6895 = _2915 == _503;
    assign _6905 = _6895 ? _6904 : _6902;
    assign _6893 = _2915 == _505;
    assign _6924 = _6893 ? _6923 : _6905;
    assign _6891 = _6889 ? _1823 : t1_osr_count;
    assign _6925 = _2993 ? _6924 : _6891;
    assign _6926 = _2902 ? t1_osr_count : _6925;
    assign _6927 = _2896 ? t1_osr_count : _6926;
    assign _6928 = _2890 ? cfg_t1_threshold : _6927;
    assign _176 = _6928;
    assign _177 = _176;
    always @(posedge _268) begin
        if (_266)
            t1_osr_count <= _1823;
        else
            t1_osr_count <= _177;
    end
    assign _2966 = t1_osr_count < cfg_t1_threshold;
    assign _2967 = ~ _2966;
    assign _2961 = cfg_t1_shift[2:2];
    assign _2960 = _2915 == _505;
    assign _2962 = _2960 & _2961;
    assign _2968 = _2962 & _2967;
    assign _6887 = _2914 & _2968;
    assign _6889 = _6887 & _6888;
    assign _6956 = _6889 ? _6955 : t1_osr;
    assign _7025 = _2993 ? _7024 : _6956;
    assign _7026 = _2902 ? t1_osr : _7025;
    assign _7027 = _2896 ? t1_osr : _7026;
    assign _7029 = _2890 ? _600 : _7027;
    assign _178 = _7029;
    assign _179 = _178;
    always @(posedge _268) begin
        if (_266)
            t1_osr <= _600;
        else
            t1_osr <= _179;
    end
    assign _3327 = _3326[15:0];
    assign _3329 = { _3327,
                     _600 };
    assign _3323 = _3322[23:0];
    assign _3325 = { _3323,
                     _283 };
    assign _3319 = _3318[27:0];
    assign _3321 = { _3319,
                     _1124 };
    assign _3315 = _3314[29:0];
    assign _3317 = { _3315,
                     _8561 };
    assign _3311 = _2983[0:0];
    assign _3314 = _3311 ? _5065 : _5064;
    assign _3310 = _2983[1:1];
    assign _3318 = _3310 ? _3317 : _3314;
    assign _3309 = _2983[2:2];
    assign _3322 = _3309 ? _3321 : _3318;
    assign _3308 = _2983[3:3];
    assign _3326 = _3308 ? _3325 : _3322;
    assign _3307 = _2983[4:4];
    assign _3330 = _3307 ? _3329 : _3326;
    assign _3331 = _3330[15:0];
    assign _3332 = ~ _3331;
    assign _6321 = _6270 & _3332;
    assign _6316 = _6315[15:0];
    assign _6318 = { _6316,
                     _600 };
    assign _6312 = _6311[23:0];
    assign _6314 = { _6312,
                     _283 };
    assign _6308 = _6307[27:0];
    assign _6310 = { _6308,
                     _1124 };
    assign _6304 = _6303[29:0];
    assign _6306 = { _6304,
                     _8561 };
    assign _6300 = _6299[30:0];
    assign _6302 = { _6300,
                     _1164 };
    assign _6299 = { _600,
                     t1_isr };
    assign _6297 = _2983[0:0];
    assign _6303 = _6297 ? _6302 : _6299;
    assign _6296 = _2983[1:1];
    assign _6307 = _6296 ? _6306 : _6303;
    assign _6295 = _2983[2:2];
    assign _6311 = _6295 ? _6310 : _6307;
    assign _6294 = _2983[3:3];
    assign _6315 = _6294 ? _6314 : _6311;
    assign _6293 = _2983[4:4];
    assign _6319 = _6293 ? _6318 : _6315;
    assign _6320 = _6319[15:0];
    assign _6322 = _6320 | _6321;
    assign _6289 = _6287[31:16];
    assign _6290 = { _600,
                     _6289 };
    assign _6285 = _6283[31:8];
    assign _6286 = { _283,
                     _6285 };
    assign _6281 = _6279[31:4];
    assign _6282 = { _1124,
                     _6281 };
    assign _6277 = _6275[31:2];
    assign _6278 = { _8561,
                     _6277 };
    assign _6273 = _6271[31:1];
    assign _6274 = { _1164,
                     _6273 };
    assign _6265 = _1823 < _2983;
    assign _6262 = _1363[7:7];
    assign _6261 = _1363[6:6];
    assign _6260 = _1363[5:5];
    assign _6259 = _1363[4:4];
    assign _6258 = _1363[3:3];
    assign _6257 = _1363[2:2];
    assign _6256 = _1363[1:1];
    assign _6255 = _1363[0:0];
    always @* begin
        case (cfg_t1_in_base)
        0:
            _6263 <= _6255;
        1:
            _6263 <= _6256;
        2:
            _6263 <= _6257;
        3:
            _6263 <= _6258;
        4:
            _6263 <= _6259;
        5:
            _6263 <= _6260;
        6:
            _6263 <= _6261;
        default:
            _6263 <= _6262;
        endcase
    end
    assign _6266 = _6263 & _6265;
    assign _6253 = _1745 < _2983;
    assign _6250 = _1363[7:7];
    assign _6249 = _1363[6:6];
    assign _6248 = _1363[5:5];
    assign _6247 = _1363[4:4];
    assign _6246 = _1363[3:3];
    assign _6245 = _1363[2:2];
    assign _6244 = _1363[1:1];
    assign _6243 = _1363[0:0];
    assign _6242 = cfg_t1_in_base + _509;
    always @* begin
        case (_6242)
        0:
            _6251 <= _6243;
        1:
            _6251 <= _6244;
        2:
            _6251 <= _6245;
        3:
            _6251 <= _6246;
        4:
            _6251 <= _6247;
        5:
            _6251 <= _6248;
        6:
            _6251 <= _6249;
        default:
            _6251 <= _6250;
        endcase
    end
    assign _6254 = _6251 & _6253;
    assign _6239 = _5302 < _2983;
    assign _6236 = _1363[7:7];
    assign _6235 = _1363[6:6];
    assign _6234 = _1363[5:5];
    assign _6233 = _1363[4:4];
    assign _6232 = _1363[3:3];
    assign _6231 = _1363[2:2];
    assign _6230 = _1363[1:1];
    assign _6229 = _1363[0:0];
    assign _6228 = cfg_t1_in_base + _507;
    always @* begin
        case (_6228)
        0:
            _6237 <= _6229;
        1:
            _6237 <= _6230;
        2:
            _6237 <= _6231;
        3:
            _6237 <= _6232;
        4:
            _6237 <= _6233;
        5:
            _6237 <= _6234;
        6:
            _6237 <= _6235;
        default:
            _6237 <= _6236;
        endcase
    end
    assign _6240 = _6237 & _6239;
    assign _6225 = _5288 < _2983;
    assign _6222 = _1363[7:7];
    assign _6221 = _1363[6:6];
    assign _6220 = _1363[5:5];
    assign _6219 = _1363[4:4];
    assign _6218 = _1363[3:3];
    assign _6217 = _1363[2:2];
    assign _6216 = _1363[1:1];
    assign _6215 = _1363[0:0];
    assign _6214 = cfg_t1_in_base + _505;
    always @* begin
        case (_6214)
        0:
            _6223 <= _6215;
        1:
            _6223 <= _6216;
        2:
            _6223 <= _6217;
        3:
            _6223 <= _6218;
        4:
            _6223 <= _6219;
        5:
            _6223 <= _6220;
        6:
            _6223 <= _6221;
        default:
            _6223 <= _6222;
        endcase
    end
    assign _6226 = _6223 & _6225;
    assign _6211 = _5274 < _2983;
    assign _6208 = _1363[7:7];
    assign _6207 = _1363[6:6];
    assign _6206 = _1363[5:5];
    assign _6205 = _1363[4:4];
    assign _6204 = _1363[3:3];
    assign _6203 = _1363[2:2];
    assign _6202 = _1363[1:1];
    assign _6201 = _1363[0:0];
    assign _6200 = cfg_t1_in_base + _503;
    always @* begin
        case (_6200)
        0:
            _6209 <= _6201;
        1:
            _6209 <= _6202;
        2:
            _6209 <= _6203;
        3:
            _6209 <= _6204;
        4:
            _6209 <= _6205;
        5:
            _6209 <= _6206;
        6:
            _6209 <= _6207;
        default:
            _6209 <= _6208;
        endcase
    end
    assign _6212 = _6209 & _6211;
    assign _6197 = _5260 < _2983;
    assign _6194 = _1363[7:7];
    assign _6193 = _1363[6:6];
    assign _6192 = _1363[5:5];
    assign _6191 = _1363[4:4];
    assign _6190 = _1363[3:3];
    assign _6189 = _1363[2:2];
    assign _6188 = _1363[1:1];
    assign _6187 = _1363[0:0];
    assign _6186 = cfg_t1_in_base + _501;
    always @* begin
        case (_6186)
        0:
            _6195 <= _6187;
        1:
            _6195 <= _6188;
        2:
            _6195 <= _6189;
        3:
            _6195 <= _6190;
        4:
            _6195 <= _6191;
        5:
            _6195 <= _6192;
        6:
            _6195 <= _6193;
        default:
            _6195 <= _6194;
        endcase
    end
    assign _6198 = _6195 & _6197;
    assign _6183 = _5246 < _2983;
    assign _6180 = _1363[7:7];
    assign _6179 = _1363[6:6];
    assign _6178 = _1363[5:5];
    assign _6177 = _1363[4:4];
    assign _6176 = _1363[3:3];
    assign _6175 = _1363[2:2];
    assign _6174 = _1363[1:1];
    assign _6173 = _1363[0:0];
    assign _6172 = cfg_t1_in_base + _499;
    always @* begin
        case (_6172)
        0:
            _6181 <= _6173;
        1:
            _6181 <= _6174;
        2:
            _6181 <= _6175;
        3:
            _6181 <= _6176;
        4:
            _6181 <= _6177;
        5:
            _6181 <= _6178;
        6:
            _6181 <= _6179;
        default:
            _6181 <= _6180;
        endcase
    end
    assign _6184 = _6181 & _6183;
    assign _6169 = _5232 < _2983;
    assign _6166 = _1363[7:7];
    assign _6165 = _1363[6:6];
    assign _6164 = _1363[5:5];
    assign _6163 = _1363[4:4];
    assign _6162 = _1363[3:3];
    assign _6161 = _1363[2:2];
    assign _6160 = _1363[1:1];
    assign _6159 = _1363[0:0];
    assign _7035 = _464[2:0];
    assign _7031 = 7'b1010100;
    assign _7032 = _434 == _7031;
    assign _7030 = _428 & _432;
    assign _7033 = _7030 & _7032;
    assign _7034 = _7033 & _2081;
    assign _7036 = _7034 ? _7035 : cfg_t1_in_base;
    assign _180 = _7036;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_in_base <= _511;
        else
            cfg_t1_in_base <= _180;
    end
    assign _6158 = cfg_t1_in_base + _497;
    always @* begin
        case (_6158)
        0:
            _6167 <= _6159;
        1:
            _6167 <= _6160;
        2:
            _6167 <= _6161;
        3:
            _6167 <= _6162;
        4:
            _6167 <= _6163;
        5:
            _6167 <= _6164;
        6:
            _6167 <= _6165;
        default:
            _6167 <= _6166;
        endcase
    end
    assign _6170 = _6167 & _6169;
    assign _6267 = { _6170,
                     _6184,
                     _6198,
                     _6212,
                     _6226,
                     _6240,
                     _6254,
                     _6266 };
    assign _6268 = { _283,
                     _6267 };
    assign _6155 = _193[8:7];
    always @* begin
        case (_6155)
        0:
            _6270 <= _6268;
        1:
            _6270 <= t1_x;
        2:
            _6270 <= t1_y;
        default:
            _6270 <= _600;
        endcase
    end
    assign _6271 = { _6270,
                     t1_isr };
    assign _6154 = _2983[0:0];
    assign _6275 = _6154 ? _6274 : _6271;
    assign _6153 = _2983[1:1];
    assign _6279 = _6153 ? _6278 : _6275;
    assign _6152 = _2983[2:2];
    assign _6283 = _6152 ? _6282 : _6279;
    assign _6151 = _2983[3:3];
    assign _6287 = _6151 ? _6286 : _6283;
    assign _6150 = _2983[4:4];
    assign _6291 = _6150 ? _6290 : _6287;
    assign _6292 = _6291[15:0];
    assign _6075 = cfg_t1_shift[1:1];
    assign _6323 = _6075 ? _6322 : _6292;
    assign _7042 = _464[4:0];
    assign _7038 = 7'b1010101;
    assign _7039 = _434 == _7038;
    assign _7037 = _428 & _432;
    assign _7040 = _7037 & _7039;
    assign _7041 = _7040 & _2081;
    assign _7043 = _7041 ? _7042 : cfg_t1_threshold;
    assign _181 = _7043;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_threshold <= _666;
        else
            cfg_t1_threshold <= _181;
    end
    assign _2986 = { gnd,
                     cfg_t1_threshold };
    assign _2984 = { gnd,
                     _2983 };
    assign _6140 = _6138[4:0];
    assign _2981 = { gnd,
                     _2978 };
    assign _2978 = _193[3:0];
    assign _2980 = _2978 == _1124;
    assign _2983 = _2980 ? _1589 : _2981;
    assign _6137 = { gnd,
                     _2983 };
    assign _6136 = { gnd,
                     t1_isr_count };
    assign _6138 = _6136 + _6137;
    assign _6139 = _2137 < _6138;
    assign _6142 = _6139 ? _1589 : _6140;
    assign _7058 = _2989 ? _1823 : _6142;
    assign _7055 = _2947 ? t1_isr_count : _1823;
    assign _7049 = _3004 == _505;
    assign _7051 = _7049 ? _1823 : t1_isr_count;
    assign _7052 = _3010 ? _7051 : t1_isr_count;
    assign _7047 = _2915 == _501;
    assign _7053 = _7047 ? _7052 : t1_isr_count;
    assign _7046 = _2915 == _503;
    assign _7056 = _7046 ? _7055 : _7053;
    assign _7045 = _2915 == _507;
    assign _7059 = _7045 ? _7058 : _7056;
    assign _7060 = _2993 ? _7059 : t1_isr_count;
    assign _7061 = _2902 ? t1_isr_count : _7060;
    assign _7062 = _2896 ? t1_isr_count : _7061;
    assign _7064 = _2890 ? _1823 : _7062;
    assign _182 = _7064;
    assign _183 = _182;
    always @(posedge _268) begin
        if (_266)
            t1_isr_count <= _1823;
        else
            t1_isr_count <= _183;
    end
    assign _2977 = { gnd,
                     t1_isr_count };
    assign _2985 = _2977 + _2984;
    assign _2987 = _2985 < _2986;
    assign _2988 = ~ _2987;
    assign _7070 = _464[5:0];
    assign _7066 = 7'b1011111;
    assign _7067 = _434 == _7066;
    assign _7065 = _428 & _432;
    assign _7068 = _7065 & _7067;
    assign _7069 = _7068 & _2081;
    assign _7071 = _7069 ? _7070 : cfg_t1_shift;
    assign _184 = _7071;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_shift <= _1099;
        else
            cfg_t1_shift <= _184;
    end
    assign _2972 = cfg_t1_shift[3:3];
    assign _2971 = _2915 == _507;
    assign _2973 = _2971 & _2972;
    assign _2989 = _2973 & _2988;
    assign _7083 = _2989 ? _600 : _6323;
    assign _2947 = _193[8:8];
    assign _7080 = _2947 ? t1_isr : _600;
    assign _7075 = _3004 == _505;
    assign _7076 = _7075 ? _3182 : t1_isr;
    assign _7077 = _3010 ? _7076 : t1_isr;
    assign _7074 = _2915 == _501;
    assign _7078 = _7074 ? _7077 : t1_isr;
    assign _7073 = _2915 == _503;
    assign _7081 = _7073 ? _7080 : _7078;
    assign _7072 = _2915 == _507;
    assign _7084 = _7072 ? _7083 : _7081;
    assign _7085 = _2993 ? _7084 : t1_isr;
    assign _7086 = _2902 ? t1_isr : _7085;
    assign _7087 = _2896 ? t1_isr : _7086;
    assign _7089 = _2890 ? _600 : _7087;
    assign _185 = _7089;
    assign _186 = _185;
    always @(posedge _268) begin
        if (_266)
            t1_isr <= _600;
        else
            t1_isr <= _186;
    end
    assign _3163 = { _283,
                     _1363 };
    always @* begin
        case (_3007)
        0:
            _3182 <= t1_x;
        1:
            _3182 <= t1_y;
        2:
            _3182 <= _3163;
        3:
            _3182 <= t1_isr;
        4:
            _3182 <= t1_osr;
        5:
            _3182 <= _600;
        default:
            _3182 <= _3181;
        endcase
    end
    assign _7125 = _3004 == _509;
    assign _7126 = _7125 ? _3182 : t1_y;
    assign _3007 = _193[5:3];
    assign _3009 = _3007 < _497;
    assign _3004 = _193[8:6];
    assign _3006 = _3004 < _497;
    assign _3010 = _3006 & _3009;
    assign _7127 = _3010 ? _7126 : t1_y;
    assign _3030 = _193[4:0];
    assign _3031 = { _880,
                     _3030 };
    assign _3018 = _193[8:7];
    assign _7121 = _3018 == _354;
    assign _7122 = _7121 ? _3031 : t1_y;
    assign _7117 = _7105 ? _7116 : t1_y;
    assign _7118 = _7104 ? _7117 : t1_y;
    assign _7096 = _2915 == _497;
    assign _7119 = _7096 ? _7118 : t1_y;
    assign _7094 = _2915 == _499;
    assign _7123 = _7094 ? _7122 : _7119;
    assign _7093 = _2915 == _501;
    assign _7128 = _7093 ? _7127 : _7123;
    assign _7092 = _2915 == _505;
    assign _7133 = _7092 ? _7132 : _7128;
    assign _7091 = _2915 == _511;
    assign _7140 = _7091 ? _7139 : _7133;
    assign _7141 = _2993 ? _7140 : t1_y;
    assign _7142 = _2902 ? t1_y : _7141;
    assign _7143 = _2896 ? t1_y : _7142;
    assign _7145 = _2890 ? _600 : _7143;
    assign _187 = _7145;
    assign _188 = _187;
    always @(posedge _268) begin
        if (_266)
            t1_y <= _600;
        else
            t1_y <= _188;
    end
    assign _7109 = _7105 ? t1_y : t1_x;
    assign _7112 = _7109 ^ _7111;
    assign _7107 = _7097 - _509;
    assign _7108 = _7107[1:0];
    always @* begin
        case (_7108)
        0:
            _7116 <= _7112;
        1:
            _7116 <= _7113;
        2:
            _7116 <= _7114;
        default:
            _7116 <= _7115;
        endcase
    end
    assign _7105 = _193[5:5];
    assign _7151 = _7105 ? t1_x : _7116;
    assign _7102 = _503 < _7097;
    assign _7103 = ~ _7102;
    assign _7097 = _193[8:6];
    assign _7099 = _7097 < _509;
    assign _7100 = ~ _7099;
    assign _7104 = _7100 & _7103;
    assign _7152 = _7104 ? _7151 : t1_x;
    assign _7150 = _2915 == _497;
    assign _7153 = _7150 ? _7152 : t1_x;
    assign _7149 = _2915 == _499;
    assign _7157 = _7149 ? _7156 : _7153;
    assign _7148 = _2915 == _501;
    assign _7162 = _7148 ? _7161 : _7157;
    assign _7147 = _2915 == _505;
    assign _7166 = _7147 ? _7165 : _7162;
    assign _7146 = _2915 == _511;
    assign _7172 = _7146 ? _7171 : _7166;
    assign _7173 = _2993 ? _7172 : t1_x;
    assign _7174 = _2902 ? t1_x : _7173;
    assign _7175 = _2896 ? t1_x : _7174;
    assign _7177 = _2890 ? _600 : _7175;
    assign _189 = _7177;
    assign _190 = _189;
    always @(posedge _268) begin
        if (_266)
            t1_x <= _600;
        else
            t1_x <= _190;
    end
    assign _7181 = t1_x == _600;
    assign _7182 = ~ _7181;
    assign _7183 = ~ _7182;
    assign _7134 = _193[8:6];
    always @* begin
        case (_7134)
        0:
            _7192 <= vdd;
        1:
            _7192 <= _7183;
        2:
            _7192 <= _7182;
        3:
            _7192 <= _7187;
        4:
            _7192 <= _7186;
        5:
            _7192 <= _7189;
        6:
            _7192 <= _7190;
        default:
            _7192 <= _7191;
        endcase
    end
    assign _7179 = _2915 == _511;
    assign _7193 = _7179 & _7192;
    assign _7199 = _7193 | _7198;
    assign _7207 = _7199 ? _7206 : _7201;
    always @(posedge _268) begin
        if (_266)
            t1_pc <= _283;
        else
            t1_pc <= _192;
    end
    assign _7208 = _2993 ? _7207 : t1_pc;
    assign _7209 = _2902 ? t1_pc : _7208;
    assign _7210 = _2896 ? t1_pc : _7209;
    assign _7211 = _2890 ? cfg_t1_start : _7210;
    assign _191 = _7211;
    assign _192 = _191;
    assign _7213 = _2884 ? _5981 : _192;
    assign _7212 = ~ _2884;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram1
        ( .A_CLK(_268),
          .A_MEN(vdd),
          .A_WEN(_2884),
          .A_REN(_7212),
          .A_ADDR(_7213),
          .A_DIN(_464),
          .A_DLY(vdd),
          .A_BM(_8469),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_283),
          .A_BIST_DIN(_600),
          .A_BIST_BM(_600),
          .A_DOUT(_7219[15:0]) );
    assign _193 = _7219;
    assign _2915 = _193[15:13];
    assign _2917 = _2915 == _509;
    assign _2931 = _2917 & _2930;
    assign _2944 = _2931 & _2943;
    assign _2952 = _2944 | _2951;
    assign _2958 = _2952 | _2957;
    assign _2969 = _2958 | _2968;
    assign _2991 = _2969 | _2990;
    assign _2992 = ~ _2991;
    assign _2993 = _2914 & _2992;
    assign _7230 = _2993 ? _7229 : t1_delay_left;
    assign _2901 = t1_delay_left == _1124;
    assign _2902 = ~ _2901;
    assign _7233 = _2902 ? _7232 : _7230;
    assign _2896 = ~ _2895;
    assign _7234 = _2896 ? t1_delay_left : _7233;
    assign _2890 = ~ _2889;
    assign _7236 = _2890 ? _1124 : _7234;
    assign _194 = _7236;
    assign _195 = _194;
    always @(posedge _268) begin
        if (_266)
            t1_delay_left <= _1124;
        else
            t1_delay_left <= _195;
    end
    assign _2913 = t1_delay_left == _1124;
    assign _7249 = cfg_t1_clkdiv - _1469;
    assign _7238 = 7'b1011101;
    assign _7239 = _434 == _7238;
    assign _7237 = _428 & _432;
    assign _7240 = _7237 & _7239;
    assign _7241 = _7240 & _2081;
    assign _7242 = _7241 ? _464 : cfg_t1_clkdiv;
    assign _196 = _7242;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_clkdiv <= _600;
        else
            cfg_t1_clkdiv <= _196;
    end
    assign _7247 = cfg_t1_clkdiv == _600;
    assign _7251 = _7247 ? _600 : _7249;
    assign _7245 = t1_div_count - _1469;
    assign _7252 = _2895 ? _7251 : _7245;
    assign _7243 = ~ _2889;
    assign _7254 = _7243 ? _600 : _7252;
    assign _197 = _7254;
    always @(posedge _268) begin
        if (_266)
            t1_div_count <= _600;
        else
            t1_div_count <= _197;
    end
    assign _2895 = t1_div_count == _600;
    assign _2883 = ~ _2881;
    assign _2882 = _1194[1:1];
    assign _2884 = _2882 & _2883;
    always @(posedge _268) begin
        if (_266)
            t1_loaded <= _1164;
        else
            t1_loaded <= _2884;
    end
    assign _2888 = ~ t1_loaded;
    assign _2881 = cfg_ctrl[1:1];
    assign _2889 = _2881 & _2888;
    assign _2911 = _2889 & _2895;
    assign _2914 = _2911 & _2913;
    assign _7257 = _2914 & _7256;
    assign _7258 = _7257 & _2947;
    assign _7260 = _7258 & _7259;
    assign _7261 = _7260 | _6921;
    assign _7262 = _7261 | _6889;
    assign _198 = _7262;
    assign _6880 = _198 & _6879;
    assign _7267 = { _8561,
                     _6880 };
    assign _6871 = ~ _6870;
    assign _6866 = ~ _6865;
    assign _6861 = _2092 == _351;
    assign _6859 = _1035 == _351;
    assign _6862 = _6859 & _6861;
    assign _6863 = ~ _6862;
    assign _2081 = cfg_pair == _1164;
    assign _6854 = 7'b1011000;
    assign _6855 = _434 == _6854;
    assign _6853 = _428 & _432;
    assign _6856 = _6853 & _6855;
    assign _6857 = _6856 & _2081;
    assign _6864 = _6857 & _6863;
    assign _6867 = _6864 & _6866;
    assign _6850 = _2092 == _351;
    assign _6851 = _260 & _6850;
    assign _6852 = _200 | _6851;
    assign _6868 = _6852 | _6867;
    assign _6872 = _6868 & _6871;
    assign _7264 = { _8561,
                     _6872 };
    assign _7265 = t1_tx_level + _7264;
    assign _7268 = _7265 - _7267;
    assign _199 = _7268;
    always @(posedge _268) begin
        if (_266)
            t1_tx_level <= _511;
        else
            t1_tx_level <= _199;
    end
    assign _6870 = t1_tx_level == _503;
    assign _7273 = ~ _6870;
    assign _7271 = ~ _7270;
    assign _7272 = _6865 & _7271;
    assign _7274 = _7272 & _7273;
    assign _200 = _7274;
    assign _7284 = _200 | _7283;
    assign _7288 = _7284 | _7287;
    assign _7290 = _7288 & _7289;
    assign _7293 = _7290 ? _7292 : t0_rx_rd;
    assign _201 = _7293;
    always @(posedge _268) begin
        if (_266)
            t0_rx_rd <= _8561;
        else
            t0_rx_rd <= _201;
    end
    always @* begin
        case (t0_rx_rd)
        0:
            _722 <= t0_rx_mem_0;
        1:
            _722 <= t0_rx_mem_1;
        2:
            _722 <= t0_rx_mem_2;
        default:
            _722 <= t0_rx_mem_3;
        endcase
    end
    always @* begin
        case (_2092)
        0:
            _7352 <= _722;
        1:
            _7352 <= _943;
        2:
            _7352 <= _765;
        default:
            _7352 <= _986;
        endcase
    end
    assign _7350 = { cap_delta,
                     _1283 };
    assign _7332 = cap_delta + _577;
    assign _7330 = _7296 & cap_triggered;
    assign _7333 = _7330 ? _7332 : cap_delta;
    assign _7335 = _7329 ? _283 : _7333;
    assign _7336 = _1037 ? _7335 : _283;
    assign _202 = _7336;
    always @(posedge _268) begin
        if (_266)
            cap_delta <= _283;
        else
            cap_delta <= _202;
    end
    assign _7326 = cap_delta == _284;
    assign _7317 = cfg_cap_ctrl[7:0];
    assign _7338 = _7329 ? _1283 : cap_prev;
    assign _7339 = _1037 ? _7338 : _283;
    assign _203 = _7339;
    always @(posedge _268) begin
        if (_266)
            cap_prev <= _283;
        else
            cap_prev <= _203;
    end
    assign _7316 = _1283 ^ cap_prev;
    assign _7318 = _7316 & _7317;
    assign _7320 = _7318 == _283;
    assign _7321 = ~ _7320;
    assign _7327 = _7321 | _7326;
    assign _7310 = cfg_cap_ctrl[11:11];
    assign _7308 = _1283[7:7];
    assign _7307 = _1283[6:6];
    assign _7306 = _1283[5:5];
    assign _7305 = _1283[4:4];
    assign _7304 = _1283[3:3];
    assign _7303 = _1283[2:2];
    assign _7302 = _1283[1:1];
    assign _7301 = _1283[0:0];
    assign _7300 = cfg_cap_ctrl[10:8];
    always @* begin
        case (_7300)
        0:
            _7309 <= _7301;
        1:
            _7309 <= _7302;
        2:
            _7309 <= _7303;
        3:
            _7309 <= _7304;
        4:
            _7309 <= _7305;
        5:
            _7309 <= _7306;
        6:
            _7309 <= _7307;
        default:
            _7309 <= _7308;
        endcase
    end
    assign _7311 = _7309 == _7310;
    assign _7344 = _464[12:0];
    assign _7341 = 7'b1010111;
    assign _7342 = _434 == _7341;
    assign _7340 = _428 & _432;
    assign _7343 = _7340 & _7342;
    assign _7345 = _7343 ? _7344 : cfg_cap_ctrl;
    assign _204 = _7345;
    always @(posedge _268) begin
        if (_266)
            cfg_cap_ctrl <= _869;
        else
            cfg_cap_ctrl <= _204;
    end
    assign _7298 = cfg_cap_ctrl[12:12];
    assign _7299 = ~ _7298;
    assign _7312 = _7299 | _7311;
    assign _7346 = cap_triggered | _7329;
    assign _7347 = _1037 & _7346;
    assign _205 = _7347;
    always @(posedge _268) begin
        if (_266)
            cap_triggered <= _1164;
        else
            cap_triggered <= _205;
    end
    assign _7328 = cap_triggered ? _7327 : _7312;
    assign _7295 = buf_ptr == cfg_buf_end;
    assign _7296 = ~ _7295;
    assign _7297 = _1037 & _7296;
    assign _7329 = _7297 & _7328;
    assign _7351 = _7329 ? _7350 : _464;
    assign _7353 = _257 ? _7352 : _7351;
    assign _7349 = _258 ? buf_ptr : _261;
    assign _7348 = ~ _258;
    RM_IHPSG13_1P_1024x16_c2_bm_bist
        sram_buf
        ( .A_CLK(_268),
          .A_MEN(vdd),
          .A_WEN(_258),
          .A_REN(_7348),
          .A_ADDR(_7349),
          .A_DIN(_7353),
          .A_DLY(vdd),
          .A_BM(_8469),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_1056),
          .A_BIST_DIN(_600),
          .A_BIST_BM(_600),
          .A_DOUT(_7359[15:0]) );
    assign _206 = _7359;
    assign _207 = _206;
    assign _7424 = _4873 ? _207 : _464;
    always @(posedge _268) begin
        if (_266)
            t3_tx_mem_0 <= _600;
        else
            if (_7429)
                t3_tx_mem_0 <= _7424;
    end
    assign _7366 = t3_tx_rd + _351;
    assign _7367 = _7361 ? _7366 : t3_tx_rd;
    assign _208 = _7367;
    always @(posedge _268) begin
        if (_266)
            t3_tx_rd <= _8561;
        else
            t3_tx_rd <= _208;
    end
    always @* begin
        case (t3_tx_rd)
        0:
            _7449 <= t3_tx_mem_0;
        1:
            _7449 <= t3_tx_mem_1;
        2:
            _7449 <= t3_tx_mem_2;
        default:
            _7449 <= t3_tx_mem_3;
        endcase
    end
    assign _7360 = ~ _4478;
    assign _7372 = ~ _4478;
    assign _7369 = _4443 == _503;
    assign _7370 = _4442 & _7369;
    assign _7371 = _7370 & _4475;
    assign _7373 = _7371 & _7372;
    assign _7391 = _7373 | _7390;
    assign _7394 = _7391 | _7393;
    assign _209 = _7394;
    assign _7361 = _209 & _7360;
    assign _7399 = { _8561,
                     _7361 };
    assign _4888 = t3_tx_level == _503;
    assign _4889 = ~ _4888;
    assign _4882 = _2092 == _1445;
    assign _4880 = _1035 == _351;
    assign _4883 = _4880 & _4882;
    assign _4884 = ~ _4883;
    assign _4876 = _434 == _6854;
    assign _4874 = _428 & _432;
    assign _4877 = _4874 & _4876;
    assign _4878 = _4877 & _2049;
    assign _4885 = _4878 & _4884;
    assign _4872 = _2092 == _1445;
    assign _4873 = _260 & _4872;
    assign _4886 = _4873 | _4885;
    assign _4890 = _4886 & _4889;
    assign _7396 = { _8561,
                     _4890 };
    assign _7397 = t3_tx_level + _7396;
    assign _7400 = _7397 - _7399;
    assign _210 = _7400;
    always @(posedge _268) begin
        if (_266)
            t3_tx_level <= _511;
        else
            t3_tx_level <= _210;
    end
    assign _4478 = t3_tx_level == _511;
    assign _7389 = ~ _4478;
    assign _7383 = _7381[4:0];
    assign _7380 = { gnd,
                     _4511 };
    assign _7379 = { gnd,
                     t3_osr_count };
    assign _7381 = _7379 + _7380;
    assign _7382 = _2137 < _7381;
    assign _7385 = _7382 ? _1589 : _7383;
    assign _7386 = _7385 < cfg_t3_threshold;
    assign _7387 = ~ _7386;
    assign _7375 = _4443 == _505;
    assign _7376 = _4521 & _7375;
    assign _7377 = _7376 & _4489;
    assign _7388 = _7377 & _7387;
    assign _7390 = _7388 & _7389;
    assign _7418 = _7390 ? _1823 : _7385;
    assign _7415 = _4475 ? _1823 : _7402;
    assign _7409 = _4602 == _503;
    assign _7411 = _7409 ? _1823 : _7402;
    assign _7412 = _4608 ? _7411 : _7402;
    assign _7407 = _4443 == _501;
    assign _7413 = _7407 ? _7412 : _7402;
    assign _7406 = _4443 == _503;
    assign _7416 = _7406 ? _7415 : _7413;
    assign _7404 = _4443 == _505;
    assign _7419 = _7404 ? _7418 : _7416;
    assign _7402 = _7393 ? _1823 : t3_osr_count;
    assign _7420 = _4521 ? _7419 : _7402;
    assign _7421 = _4438 ? t3_osr_count : _7420;
    assign _7422 = _4432 ? t3_osr_count : _7421;
    assign _7423 = _4426 ? cfg_t3_threshold : _7422;
    assign _211 = _7423;
    assign _212 = _211;
    always @(posedge _268) begin
        if (_266)
            t3_osr_count <= _1823;
        else
            t3_osr_count <= _212;
    end
    assign _4494 = t3_osr_count < cfg_t3_threshold;
    assign _4495 = ~ _4494;
    assign _4489 = cfg_t3_shift[2:2];
    assign _4488 = _4443 == _505;
    assign _4490 = _4488 & _4489;
    assign _4496 = _4490 & _4495;
    assign _7392 = _4442 & _4496;
    assign _7393 = _7392 & _7389;
    assign _7450 = _7393 ? _7449 : t3_osr;
    assign _7531 = _4521 ? _7530 : _7450;
    assign _7532 = _4438 ? t3_osr : _7531;
    assign _7533 = _4432 ? t3_osr : _7532;
    assign _7535 = _4426 ? _600 : _7533;
    assign _213 = _7535;
    assign _214 = _213;
    always @(posedge _268) begin
        if (_266)
            t3_osr <= _600;
        else
            t3_osr <= _214;
    end
    assign _4665 = _4664[15:0];
    assign _4667 = { _4665,
                     _600 };
    assign _4661 = _4660[23:0];
    assign _4663 = { _4661,
                     _283 };
    assign _4657 = _4656[27:0];
    assign _4659 = { _4657,
                     _1124 };
    assign _4653 = _4652[29:0];
    assign _4655 = { _4653,
                     _8561 };
    assign _4649 = _4511[0:0];
    assign _4652 = _4649 ? _5065 : _5064;
    assign _4648 = _4511[1:1];
    assign _4656 = _4648 ? _4655 : _4652;
    assign _4647 = _4511[2:2];
    assign _4660 = _4647 ? _4659 : _4656;
    assign _4646 = _4511[3:3];
    assign _4664 = _4646 ? _4663 : _4660;
    assign _4645 = _4511[4:4];
    assign _4668 = _4645 ? _4667 : _4664;
    assign _4669 = _4668[15:0];
    assign _4670 = ~ _4669;
    assign _5034 = _4824 & _4670;
    assign _5029 = _5028[15:0];
    assign _5031 = { _5029,
                     _600 };
    assign _5025 = _5024[23:0];
    assign _5027 = { _5025,
                     _283 };
    assign _5021 = _5020[27:0];
    assign _5023 = { _5021,
                     _1124 };
    assign _5017 = _5016[29:0];
    assign _5019 = { _5017,
                     _8561 };
    assign _5013 = _5012[30:0];
    assign _5015 = { _5013,
                     _1164 };
    assign _5012 = { _600,
                     t3_isr };
    assign _5010 = _4511[0:0];
    assign _5016 = _5010 ? _5015 : _5012;
    assign _5009 = _4511[1:1];
    assign _5020 = _5009 ? _5019 : _5016;
    assign _5008 = _4511[2:2];
    assign _5024 = _5008 ? _5023 : _5020;
    assign _5007 = _4511[3:3];
    assign _5028 = _5007 ? _5027 : _5024;
    assign _5006 = _4511[4:4];
    assign _5032 = _5006 ? _5031 : _5028;
    assign _5033 = _5032[15:0];
    assign _5035 = _5033 | _5034;
    assign _5002 = _5000[31:16];
    assign _5003 = { _600,
                     _5002 };
    assign _4998 = _4996[31:8];
    assign _4999 = { _283,
                     _4998 };
    assign _4994 = _4992[31:4];
    assign _4995 = { _1124,
                     _4994 };
    assign _4990 = _4988[31:2];
    assign _4991 = { _8561,
                     _4990 };
    assign _4986 = _4984[31:1];
    assign _4987 = { _1164,
                     _4986 };
    assign _4813 = _1823 < _4511;
    assign _4810 = _1363[7:7];
    assign _4809 = _1363[6:6];
    assign _4808 = _1363[5:5];
    assign _4807 = _1363[4:4];
    assign _4806 = _1363[3:3];
    assign _4805 = _1363[2:2];
    assign _4804 = _1363[1:1];
    assign _4803 = _1363[0:0];
    always @* begin
        case (cfg_t3_in_base)
        0:
            _4811 <= _4803;
        1:
            _4811 <= _4804;
        2:
            _4811 <= _4805;
        3:
            _4811 <= _4806;
        4:
            _4811 <= _4807;
        5:
            _4811 <= _4808;
        6:
            _4811 <= _4809;
        default:
            _4811 <= _4810;
        endcase
    end
    assign _4814 = _4811 & _4813;
    assign _4801 = _1745 < _4511;
    assign _4798 = _1363[7:7];
    assign _4797 = _1363[6:6];
    assign _4796 = _1363[5:5];
    assign _4795 = _1363[4:4];
    assign _4794 = _1363[3:3];
    assign _4793 = _1363[2:2];
    assign _4792 = _1363[1:1];
    assign _4791 = _1363[0:0];
    assign _4790 = cfg_t3_in_base + _509;
    always @* begin
        case (_4790)
        0:
            _4799 <= _4791;
        1:
            _4799 <= _4792;
        2:
            _4799 <= _4793;
        3:
            _4799 <= _4794;
        4:
            _4799 <= _4795;
        5:
            _4799 <= _4796;
        6:
            _4799 <= _4797;
        default:
            _4799 <= _4798;
        endcase
    end
    assign _4802 = _4799 & _4801;
    assign _4787 = _5302 < _4511;
    assign _4784 = _1363[7:7];
    assign _4783 = _1363[6:6];
    assign _4782 = _1363[5:5];
    assign _4781 = _1363[4:4];
    assign _4780 = _1363[3:3];
    assign _4779 = _1363[2:2];
    assign _4778 = _1363[1:1];
    assign _4777 = _1363[0:0];
    assign _4776 = cfg_t3_in_base + _507;
    always @* begin
        case (_4776)
        0:
            _4785 <= _4777;
        1:
            _4785 <= _4778;
        2:
            _4785 <= _4779;
        3:
            _4785 <= _4780;
        4:
            _4785 <= _4781;
        5:
            _4785 <= _4782;
        6:
            _4785 <= _4783;
        default:
            _4785 <= _4784;
        endcase
    end
    assign _4788 = _4785 & _4787;
    assign _4773 = _5288 < _4511;
    assign _4770 = _1363[7:7];
    assign _4769 = _1363[6:6];
    assign _4768 = _1363[5:5];
    assign _4767 = _1363[4:4];
    assign _4766 = _1363[3:3];
    assign _4765 = _1363[2:2];
    assign _4764 = _1363[1:1];
    assign _4763 = _1363[0:0];
    assign _4762 = cfg_t3_in_base + _505;
    always @* begin
        case (_4762)
        0:
            _4771 <= _4763;
        1:
            _4771 <= _4764;
        2:
            _4771 <= _4765;
        3:
            _4771 <= _4766;
        4:
            _4771 <= _4767;
        5:
            _4771 <= _4768;
        6:
            _4771 <= _4769;
        default:
            _4771 <= _4770;
        endcase
    end
    assign _4774 = _4771 & _4773;
    assign _4759 = _5274 < _4511;
    assign _4756 = _1363[7:7];
    assign _4755 = _1363[6:6];
    assign _4754 = _1363[5:5];
    assign _4753 = _1363[4:4];
    assign _4752 = _1363[3:3];
    assign _4751 = _1363[2:2];
    assign _4750 = _1363[1:1];
    assign _4749 = _1363[0:0];
    assign _4748 = cfg_t3_in_base + _503;
    always @* begin
        case (_4748)
        0:
            _4757 <= _4749;
        1:
            _4757 <= _4750;
        2:
            _4757 <= _4751;
        3:
            _4757 <= _4752;
        4:
            _4757 <= _4753;
        5:
            _4757 <= _4754;
        6:
            _4757 <= _4755;
        default:
            _4757 <= _4756;
        endcase
    end
    assign _4760 = _4757 & _4759;
    assign _4745 = _5260 < _4511;
    assign _4742 = _1363[7:7];
    assign _4741 = _1363[6:6];
    assign _4740 = _1363[5:5];
    assign _4739 = _1363[4:4];
    assign _4738 = _1363[3:3];
    assign _4737 = _1363[2:2];
    assign _4736 = _1363[1:1];
    assign _4735 = _1363[0:0];
    assign _4734 = cfg_t3_in_base + _501;
    always @* begin
        case (_4734)
        0:
            _4743 <= _4735;
        1:
            _4743 <= _4736;
        2:
            _4743 <= _4737;
        3:
            _4743 <= _4738;
        4:
            _4743 <= _4739;
        5:
            _4743 <= _4740;
        6:
            _4743 <= _4741;
        default:
            _4743 <= _4742;
        endcase
    end
    assign _4746 = _4743 & _4745;
    assign _4731 = _5246 < _4511;
    assign _4728 = _1363[7:7];
    assign _4727 = _1363[6:6];
    assign _4726 = _1363[5:5];
    assign _4725 = _1363[4:4];
    assign _4724 = _1363[3:3];
    assign _4723 = _1363[2:2];
    assign _4722 = _1363[1:1];
    assign _4721 = _1363[0:0];
    assign _4720 = cfg_t3_in_base + _499;
    always @* begin
        case (_4720)
        0:
            _4729 <= _4721;
        1:
            _4729 <= _4722;
        2:
            _4729 <= _4723;
        3:
            _4729 <= _4724;
        4:
            _4729 <= _4725;
        5:
            _4729 <= _4726;
        6:
            _4729 <= _4727;
        default:
            _4729 <= _4728;
        endcase
    end
    assign _4732 = _4729 & _4731;
    assign _4717 = _5232 < _4511;
    assign _4714 = _1363[7:7];
    assign _4713 = _1363[6:6];
    assign _4712 = _1363[5:5];
    assign _4711 = _1363[4:4];
    assign _4710 = _1363[3:3];
    assign _4709 = _1363[2:2];
    assign _4708 = _1363[1:1];
    assign _4707 = _1363[0:0];
    assign _7541 = _464[2:0];
    assign _7538 = _434 == _7031;
    assign _7536 = _428 & _432;
    assign _7539 = _7536 & _7538;
    assign _7540 = _7539 & _2049;
    assign _7542 = _7540 ? _7541 : cfg_t3_in_base;
    assign _215 = _7542;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_in_base <= _511;
        else
            cfg_t3_in_base <= _215;
    end
    assign _4706 = cfg_t3_in_base + _497;
    always @* begin
        case (_4706)
        0:
            _4715 <= _4707;
        1:
            _4715 <= _4708;
        2:
            _4715 <= _4709;
        3:
            _4715 <= _4710;
        4:
            _4715 <= _4711;
        5:
            _4715 <= _4712;
        6:
            _4715 <= _4713;
        default:
            _4715 <= _4714;
        endcase
    end
    assign _4718 = _4715 & _4717;
    assign _4815 = { _4718,
                     _4732,
                     _4746,
                     _4760,
                     _4774,
                     _4788,
                     _4802,
                     _4814 };
    assign _4816 = { _283,
                     _4815 };
    assign _4703 = _228[8:7];
    always @* begin
        case (_4703)
        0:
            _4824 <= _4816;
        1:
            _4824 <= t3_x;
        2:
            _4824 <= t3_y;
        default:
            _4824 <= _600;
        endcase
    end
    assign _4984 = { _4824,
                     t3_isr };
    assign _4983 = _4511[0:0];
    assign _4988 = _4983 ? _4987 : _4984;
    assign _4982 = _4511[1:1];
    assign _4992 = _4982 ? _4991 : _4988;
    assign _4981 = _4511[2:2];
    assign _4996 = _4981 ? _4995 : _4992;
    assign _4980 = _4511[3:3];
    assign _5000 = _4980 ? _4999 : _4996;
    assign _4979 = _4511[4:4];
    assign _5004 = _4979 ? _5003 : _5000;
    assign _5005 = _5004[15:0];
    assign _4640 = cfg_t3_shift[1:1];
    assign _5036 = _4640 ? _5035 : _5005;
    assign _7548 = _464[4:0];
    assign _7545 = _434 == _7038;
    assign _7543 = _428 & _432;
    assign _7546 = _7543 & _7545;
    assign _7547 = _7546 & _2049;
    assign _7549 = _7547 ? _7548 : cfg_t3_threshold;
    assign _216 = _7549;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_threshold <= _666;
        else
            cfg_t3_threshold <= _216;
    end
    assign _4514 = { gnd,
                     cfg_t3_threshold };
    assign _4512 = { gnd,
                     _4511 };
    assign _4969 = _4967[4:0];
    assign _4509 = { gnd,
                     _4506 };
    assign _4506 = _228[3:0];
    assign _4508 = _4506 == _1124;
    assign _4511 = _4508 ? _1589 : _4509;
    assign _4966 = { gnd,
                     _4511 };
    assign _4965 = { gnd,
                     t3_isr_count };
    assign _4967 = _4965 + _4966;
    assign _4968 = _2137 < _4967;
    assign _4971 = _4968 ? _1589 : _4969;
    assign _7564 = _4517 ? _1823 : _4971;
    assign _7561 = _4475 ? t3_isr_count : _1823;
    assign _7555 = _4602 == _505;
    assign _7557 = _7555 ? _1823 : t3_isr_count;
    assign _7558 = _4608 ? _7557 : t3_isr_count;
    assign _7553 = _4443 == _501;
    assign _7559 = _7553 ? _7558 : t3_isr_count;
    assign _7552 = _4443 == _503;
    assign _7562 = _7552 ? _7561 : _7559;
    assign _7551 = _4443 == _507;
    assign _7565 = _7551 ? _7564 : _7562;
    assign _7566 = _4521 ? _7565 : t3_isr_count;
    assign _7567 = _4438 ? t3_isr_count : _7566;
    assign _7568 = _4432 ? t3_isr_count : _7567;
    assign _7570 = _4426 ? _1823 : _7568;
    assign _217 = _7570;
    assign _218 = _217;
    always @(posedge _268) begin
        if (_266)
            t3_isr_count <= _1823;
        else
            t3_isr_count <= _218;
    end
    assign _4505 = { gnd,
                     t3_isr_count };
    assign _4513 = _4505 + _4512;
    assign _4515 = _4513 < _4514;
    assign _4516 = ~ _4515;
    assign _7576 = _464[5:0];
    assign _7573 = _434 == _7066;
    assign _7571 = _428 & _432;
    assign _7574 = _7571 & _7573;
    assign _7575 = _7574 & _2049;
    assign _7577 = _7575 ? _7576 : cfg_t3_shift;
    assign _219 = _7577;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_shift <= _1099;
        else
            cfg_t3_shift <= _219;
    end
    assign _4500 = cfg_t3_shift[3:3];
    assign _4499 = _4443 == _507;
    assign _4501 = _4499 & _4500;
    assign _4517 = _4501 & _4516;
    assign _7589 = _4517 ? _600 : _5036;
    assign _4475 = _228[8:8];
    assign _7586 = _4475 ? t3_isr : _600;
    assign _7581 = _4602 == _505;
    assign _7582 = _7581 ? _7466 : t3_isr;
    assign _7583 = _4608 ? _7582 : t3_isr;
    assign _7580 = _4443 == _501;
    assign _7584 = _7580 ? _7583 : t3_isr;
    assign _7579 = _4443 == _503;
    assign _7587 = _7579 ? _7586 : _7584;
    assign _7578 = _4443 == _507;
    assign _7590 = _7578 ? _7589 : _7587;
    assign _7591 = _4521 ? _7590 : t3_isr;
    assign _7592 = _4438 ? t3_isr : _7591;
    assign _7593 = _4432 ? t3_isr : _7592;
    assign _7595 = _4426 ? _600 : _7593;
    assign _220 = _7595;
    assign _221 = _220;
    always @(posedge _268) begin
        if (_266)
            t3_isr <= _600;
        else
            t3_isr <= _221;
    end
    assign _7456 = { _283,
                     _1363 };
    always @* begin
        case (_4605)
        0:
            _7466 <= t3_x;
        1:
            _7466 <= t3_y;
        2:
            _7466 <= _7456;
        3:
            _7466 <= t3_isr;
        4:
            _7466 <= t3_osr;
        5:
            _7466 <= _600;
        default:
            _7466 <= _7465;
        endcase
    end
    assign _7634 = _4602 == _509;
    assign _7635 = _7634 ? _7466 : t3_y;
    assign _4605 = _228[5:3];
    assign _4607 = _4605 < _497;
    assign _4602 = _228[8:6];
    assign _4604 = _4602 < _497;
    assign _4608 = _4604 & _4607;
    assign _7636 = _4608 ? _7635 : t3_y;
    assign _7629 = _228[4:0];
    assign _7630 = { _880,
                     _7629 };
    assign _4527 = _228[8:7];
    assign _7627 = _4527 == _354;
    assign _7631 = _7627 ? _7630 : t3_y;
    assign _7623 = _7611 ? _7622 : t3_y;
    assign _7624 = _7610 ? _7623 : t3_y;
    assign _7602 = _4443 == _497;
    assign _7625 = _7602 ? _7624 : t3_y;
    assign _7600 = _4443 == _499;
    assign _7632 = _7600 ? _7631 : _7625;
    assign _7599 = _4443 == _501;
    assign _7637 = _7599 ? _7636 : _7632;
    assign _7598 = _4443 == _505;
    assign _7642 = _7598 ? _7641 : _7637;
    assign _7597 = _4443 == _511;
    assign _7649 = _7597 ? _7648 : _7642;
    assign _7650 = _4521 ? _7649 : t3_y;
    assign _7651 = _4438 ? t3_y : _7650;
    assign _7652 = _4432 ? t3_y : _7651;
    assign _7654 = _4426 ? _600 : _7652;
    assign _222 = _7654;
    assign _223 = _222;
    always @(posedge _268) begin
        if (_266)
            t3_y <= _600;
        else
            t3_y <= _223;
    end
    assign _7615 = _7611 ? t3_y : t3_x;
    assign _7618 = _7615 ^ _7617;
    assign _7613 = _7603 - _509;
    assign _7614 = _7613[1:0];
    always @* begin
        case (_7614)
        0:
            _7622 <= _7618;
        1:
            _7622 <= _7619;
        2:
            _7622 <= _7620;
        default:
            _7622 <= _7621;
        endcase
    end
    assign _7611 = _228[5:5];
    assign _7660 = _7611 ? t3_x : _7622;
    assign _7608 = _503 < _7603;
    assign _7609 = ~ _7608;
    assign _7603 = _228[8:6];
    assign _7605 = _7603 < _509;
    assign _7606 = ~ _7605;
    assign _7610 = _7606 & _7609;
    assign _7661 = _7610 ? _7660 : t3_x;
    assign _7659 = _4443 == _497;
    assign _7662 = _7659 ? _7661 : t3_x;
    assign _7658 = _4443 == _499;
    assign _7666 = _7658 ? _7665 : _7662;
    assign _7657 = _4443 == _501;
    assign _7671 = _7657 ? _7670 : _7666;
    assign _7656 = _4443 == _505;
    assign _7675 = _7656 ? _7674 : _7671;
    assign _7655 = _4443 == _511;
    assign _7681 = _7655 ? _7680 : _7675;
    assign _7682 = _4521 ? _7681 : t3_x;
    assign _7683 = _4438 ? t3_x : _7682;
    assign _7684 = _4432 ? t3_x : _7683;
    assign _7686 = _4426 ? _600 : _7684;
    assign _224 = _7686;
    assign _225 = _224;
    always @(posedge _268) begin
        if (_266)
            t3_x <= _600;
        else
            t3_x <= _225;
    end
    assign _7690 = t3_x == _600;
    assign _7691 = ~ _7690;
    assign _7692 = ~ _7691;
    assign _7643 = _228[8:6];
    always @* begin
        case (_7643)
        0:
            _7701 <= vdd;
        1:
            _7701 <= _7692;
        2:
            _7701 <= _7691;
        3:
            _7701 <= _7696;
        4:
            _7701 <= _7695;
        5:
            _7701 <= _7698;
        6:
            _7701 <= _7699;
        default:
            _7701 <= _7700;
        endcase
    end
    assign _7688 = _4443 == _511;
    assign _7702 = _7688 & _7701;
    assign _7708 = _7702 | _7707;
    assign _7716 = _7708 ? _7715 : _7710;
    always @(posedge _268) begin
        if (_266)
            t3_pc <= _283;
        else
            t3_pc <= _227;
    end
    assign _7717 = _4521 ? _7716 : t3_pc;
    assign _7718 = _4438 ? t3_pc : _7717;
    assign _7719 = _4432 ? t3_pc : _7718;
    assign _7720 = _4426 ? cfg_t3_start : _7719;
    assign _226 = _7720;
    assign _227 = _226;
    assign _7722 = _4420 ? _5981 : _227;
    assign _7721 = ~ _4420;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram3
        ( .A_CLK(_268),
          .A_MEN(vdd),
          .A_WEN(_4420),
          .A_REN(_7721),
          .A_ADDR(_7722),
          .A_DIN(_464),
          .A_DLY(vdd),
          .A_BM(_8469),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_283),
          .A_BIST_DIN(_600),
          .A_BIST_BM(_600),
          .A_DOUT(_7728[15:0]) );
    assign _228 = _7728;
    assign _4443 = _228[15:13];
    assign _4445 = _4443 == _509;
    assign _4459 = _4445 & _4458;
    assign _4472 = _4459 & _4471;
    assign _4480 = _4472 | _4479;
    assign _4486 = _4480 | _4485;
    assign _4497 = _4486 | _4496;
    assign _4519 = _4497 | _4518;
    assign _4520 = ~ _4519;
    assign _4441 = t3_delay_left == _1124;
    assign _4439 = _4425 & _4431;
    assign _4442 = _4439 & _4441;
    assign _4521 = _4442 & _4520;
    assign _7741 = _4521 ? _7740 : t3_delay_left;
    assign _7744 = _4438 ? _7743 : _7741;
    assign _7745 = _4432 ? t3_delay_left : _7744;
    assign _7747 = _4426 ? _1124 : _7745;
    assign _229 = _7747;
    assign _230 = _229;
    always @(posedge _268) begin
        if (_266)
            t3_delay_left <= _1124;
        else
            t3_delay_left <= _230;
    end
    assign _4437 = t3_delay_left == _1124;
    assign _4438 = ~ _4437;
    assign _8320 = _4438 ? _63 : _8319;
    assign _7760 = cfg_t3_clkdiv - _1469;
    assign _2049 = cfg_pair == _1482;
    assign _7750 = _434 == _7238;
    assign _7748 = _428 & _432;
    assign _7751 = _7748 & _7750;
    assign _7752 = _7751 & _2049;
    assign _7753 = _7752 ? _464 : cfg_t3_clkdiv;
    assign _231 = _7753;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_clkdiv <= _600;
        else
            cfg_t3_clkdiv <= _231;
    end
    assign _7758 = cfg_t3_clkdiv == _600;
    assign _7762 = _7758 ? _600 : _7760;
    assign _7756 = t3_div_count - _1469;
    assign _7763 = _4431 ? _7762 : _7756;
    assign _7754 = ~ _4425;
    assign _7765 = _7754 ? _600 : _7763;
    assign _232 = _7765;
    always @(posedge _268) begin
        if (_266)
            t3_div_count <= _600;
        else
            t3_div_count <= _232;
    end
    assign _4431 = t3_div_count == _600;
    assign _4432 = ~ _4431;
    assign _8321 = _4432 ? _63 : _8320;
    assign _4419 = ~ _4417;
    assign _4418 = _1194[3:3];
    assign _4420 = _4418 & _4419;
    always @(posedge _268) begin
        if (_266)
            t3_loaded <= _1164;
        else
            t3_loaded <= _4420;
    end
    assign _4424 = ~ t3_loaded;
    assign _4417 = cfg_ctrl[4:4];
    assign _4425 = _4417 & _4424;
    assign _4426 = ~ _4425;
    assign _8322 = _4426 ? _63 : _8321;
    assign _233 = _8322;
    assign _234 = _233;
    always @(posedge _268) begin
        if (_266)
            pin_out <= _284;
        else
            pin_out <= _234;
    end
    assign _1245 = pin_out[7:7];
    assign _1241 = ~ cfg_sync_bypass;
    always @(posedge _268) begin
        if (_266)
            pins_sync1 <= _284;
        else
            pins_sync1 <= _237;
    end
    always @(posedge _268) begin
        if (_266)
            pins_sync2 <= _284;
        else
            pins_sync2 <= pins_sync1;
    end
    assign _1242 = pins_sync2 & _1241;
    assign _8327 = _464[7:0];
    assign _8324 = 7'b1001110;
    assign _8325 = _434 == _8324;
    assign _8323 = _428 & _432;
    assign _8326 = _8323 & _8325;
    assign _8328 = _8326 ? _8327 : cfg_sync_bypass;
    assign _235 = _8328;
    always @(posedge _268) begin
        if (_266)
            cfg_sync_bypass <= _283;
        else
            cfg_sync_bypass <= _235;
    end
    assign _237 = uio_in;
    assign _1235 = _237 & cfg_sync_bypass;
    assign _1243 = _1235 | _1242;
    assign _1244 = _1243[7:7];
    assign _8330 = 7'b1000111;
    assign _8331 = _434 == _8330;
    assign _8329 = _428 & _432;
    assign _8332 = _8329 & _8331;
    assign _8333 = _8332 ? _464 : cfg_pin_modes;
    assign _238 = _8333;
    always @(posedge _268) begin
        if (_266)
            cfg_pin_modes <= _600;
        else
            cfg_pin_modes <= _238;
    end
    assign _1234 = cfg_pin_modes[15:14];
    always @* begin
        case (_1234)
        0:
            _1247 <= _1244;
        1:
            _1247 <= _1245;
        2:
            _1247 <= _1246;
        default:
            _1247 <= _1244;
        endcase
    end
    assign _1283 = { _1247,
                     _1252,
                     _1257,
                     _1262,
                     _1267,
                     _1272,
                     _1277,
                     _1282 };
    assign _1284 = _1283[7:7];
    assign _1232 = _1227 == _499;
    assign _1233 = _1224 & _1232;
    assign _1288 = _1233 ? smp_strobe : _1284;
    assign _8335 = 7'b1100111;
    assign _8336 = _434 == _8335;
    assign _8334 = _428 & _432;
    assign _8337 = _8334 & _8336;
    assign _8338 = _8337 ? _464 : cfg_smp_pre;
    assign _239 = _8338;
    always @(posedge _268) begin
        if (_266)
            cfg_smp_pre <= _600;
        else
            cfg_smp_pre <= _239;
    end
    assign _1226 = cfg_smp_pre[12:10];
    assign _1225 = cfg_smp_ctrl[3:1];
    assign _1227 = _1225 + _1226;
    assign _1229 = _1227 == _497;
    assign _8343 = _464[8:0];
    assign _8340 = 7'b1101100;
    assign _8341 = _434 == _8340;
    assign _8339 = _428 & _432;
    assign _8342 = _8339 & _8341;
    assign _8344 = _8342 ? _8343 : cfg_smp_ctrl;
    assign _240 = _8344;
    always @(posedge _268) begin
        if (_266)
            cfg_smp_ctrl <= _478;
        else
            cfg_smp_ctrl <= _240;
    end
    assign _1224 = cfg_smp_ctrl[0:0];
    assign _1230 = _1224 & _1229;
    assign _1292 = _1230 ? smp_data : _1288;
    assign _1363 = { _1292,
                     _1302,
                     _1312,
                     _1322,
                     _1332,
                     _1342,
                     _1352,
                     _1362 };
    assign _2215 = { _283,
                     _1363 };
    always @* begin
        case (_1522)
        0:
            _2228 <= t0_x;
        1:
            _2228 <= t0_y;
        2:
            _2228 <= _2215;
        3:
            _2228 <= t0_isr;
        4:
            _2228 <= t0_osr;
        5:
            _2228 <= _600;
        default:
            _2228 <= _2227;
        endcase
    end
    assign _8380 = _1519 == _509;
    assign _8381 = _8380 ? _2228 : t0_y;
    assign _1522 = _247[5:3];
    assign _1524 = _1522 < _497;
    assign _1519 = _247[8:6];
    assign _1521 = _1519 < _497;
    assign _1525 = _1521 & _1524;
    assign _8382 = _1525 ? _8381 : t0_y;
    assign _2355 = _247[4:0];
    assign _2356 = { _880,
                     _2355 };
    assign _1444 = _247[8:7];
    assign _8376 = _1444 == _354;
    assign _8377 = _8376 ? _2356 : t0_y;
    assign _8372 = _8360 ? _8371 : t0_y;
    assign _8373 = _8359 ? _8372 : t0_y;
    assign _8351 = _1220 == _497;
    assign _8374 = _8351 ? _8373 : t0_y;
    assign _8349 = _1220 == _499;
    assign _8378 = _8349 ? _8377 : _8374;
    assign _8348 = _1220 == _501;
    assign _8383 = _8348 ? _8382 : _8378;
    assign _8347 = _1220 == _505;
    assign _8388 = _8347 ? _8387 : _8383;
    assign _8346 = _1220 == _511;
    assign _8395 = _8346 ? _8394 : _8388;
    assign _8396 = _1438 ? _8395 : t0_y;
    assign _8397 = _1215 ? t0_y : _8396;
    assign _8398 = _1209 ? t0_y : _8397;
    assign _8400 = _1203 ? _600 : _8398;
    assign _241 = _8400;
    assign _242 = _241;
    always @(posedge _268) begin
        if (_266)
            t0_y <= _600;
        else
            t0_y <= _242;
    end
    assign _8364 = _8360 ? t0_y : t0_x;
    assign _8367 = _8364 ^ _8366;
    assign _8362 = _8352 - _509;
    assign _8363 = _8362[1:0];
    always @* begin
        case (_8363)
        0:
            _8371 <= _8367;
        1:
            _8371 <= _8368;
        2:
            _8371 <= _8369;
        default:
            _8371 <= _8370;
        endcase
    end
    assign _8360 = _247[5:5];
    assign _8406 = _8360 ? t0_x : _8371;
    assign _8357 = _503 < _8352;
    assign _8358 = ~ _8357;
    assign _8352 = _247[8:6];
    assign _8354 = _8352 < _509;
    assign _8355 = ~ _8354;
    assign _8359 = _8355 & _8358;
    assign _8407 = _8359 ? _8406 : t0_x;
    assign _8405 = _1220 == _497;
    assign _8408 = _8405 ? _8407 : t0_x;
    assign _8404 = _1220 == _499;
    assign _8412 = _8404 ? _8411 : _8408;
    assign _8403 = _1220 == _501;
    assign _8417 = _8403 ? _8416 : _8412;
    assign _8402 = _1220 == _505;
    assign _8421 = _8402 ? _8420 : _8417;
    assign _8401 = _1220 == _511;
    assign _8427 = _8401 ? _8426 : _8421;
    assign _8428 = _1438 ? _8427 : t0_x;
    assign _8429 = _1215 ? t0_x : _8428;
    assign _8430 = _1209 ? t0_x : _8429;
    assign _8432 = _1203 ? _600 : _8430;
    assign _243 = _8432;
    assign _244 = _243;
    always @(posedge _268) begin
        if (_266)
            t0_x <= _600;
        else
            t0_x <= _244;
    end
    assign _8436 = t0_x == _600;
    assign _8437 = ~ _8436;
    assign _8438 = ~ _8437;
    assign _8389 = _247[8:6];
    always @* begin
        case (_8389)
        0:
            _8447 <= vdd;
        1:
            _8447 <= _8438;
        2:
            _8447 <= _8437;
        3:
            _8447 <= _8442;
        4:
            _8447 <= _8441;
        5:
            _8447 <= _8444;
        6:
            _8447 <= _8445;
        default:
            _8447 <= _8446;
        endcase
    end
    assign _8434 = _1220 == _511;
    assign _8448 = _8434 & _8447;
    assign _8454 = _8448 | _8453;
    assign _8462 = _8454 ? _8461 : _8456;
    always @(posedge _268) begin
        if (_266)
            t0_pc <= _283;
        else
            t0_pc <= _246;
    end
    assign _8463 = _1438 ? _8462 : t0_pc;
    assign _8464 = _1215 ? t0_pc : _8463;
    assign _8465 = _1209 ? t0_pc : _8464;
    assign _8466 = _1203 ? cfg_t0_start : _8465;
    assign _245 = _8466;
    assign _246 = _245;
    assign _8468 = _1197 ? _5981 : _246;
    assign _8467 = ~ _1197;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram0
        ( .A_CLK(_268),
          .A_MEN(vdd),
          .A_WEN(_1197),
          .A_REN(_8467),
          .A_ADDR(_8468),
          .A_DIN(_464),
          .A_DLY(vdd),
          .A_BM(_8469),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_283),
          .A_BIST_DIN(_600),
          .A_BIST_BM(_600),
          .A_DOUT(_8474[15:0]) );
    assign _247 = _8474;
    assign _1220 = _247[15:13];
    assign _1222 = _1220 == _509;
    assign _1376 = _1222 & _1375;
    assign _1389 = _1376 & _1388;
    assign _1397 = _1389 | _1396;
    assign _1403 = _1397 | _1402;
    assign _1414 = _1403 | _1413;
    assign _1436 = _1414 | _1435;
    assign _1437 = ~ _1436;
    assign _1438 = _1219 & _1437;
    assign _8485 = _1438 ? _8484 : t0_delay_left;
    assign _1214 = t0_delay_left == _1124;
    assign _1215 = ~ _1214;
    assign _8488 = _1215 ? _8487 : _8485;
    assign _1209 = ~ _1208;
    assign _8489 = _1209 ? t0_delay_left : _8488;
    assign _1203 = ~ _1202;
    assign _8491 = _1203 ? _1124 : _8489;
    assign _248 = _8491;
    assign _249 = _248;
    always @(posedge _268) begin
        if (_266)
            t0_delay_left <= _1124;
        else
            t0_delay_left <= _249;
    end
    assign _1218 = t0_delay_left == _1124;
    assign _8510 = cfg_t0_clkdiv - _1469;
    assign _8496 = _464[0:0];
    assign _8493 = 7'b1100000;
    assign _8494 = _434 == _8493;
    assign _8492 = _428 & _432;
    assign _8495 = _8492 & _8494;
    assign _8497 = _8495 ? _8496 : cfg_pair;
    assign _250 = _8497;
    always @(posedge _268) begin
        if (_266)
            cfg_pair <= _1164;
        else
            cfg_pair <= _250;
    end
    assign _1182 = cfg_pair == _1164;
    assign _8500 = _434 == _6007;
    assign _8498 = _428 & _432;
    assign _8501 = _8498 & _8500;
    assign _8502 = _8501 & _1182;
    assign _8503 = _8502 ? _464 : cfg_t0_clkdiv;
    assign _251 = _8503;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_clkdiv <= _600;
        else
            cfg_t0_clkdiv <= _251;
    end
    assign _8508 = cfg_t0_clkdiv == _600;
    assign _8512 = _8508 ? _600 : _8510;
    assign _8506 = t0_div_count - _1469;
    assign _8513 = _1208 ? _8512 : _8506;
    assign _8504 = ~ _1202;
    assign _8515 = _8504 ? _600 : _8513;
    assign _252 = _8515;
    always @(posedge _268) begin
        if (_266)
            t0_div_count <= _600;
        else
            t0_div_count <= _252;
    end
    assign _1208 = t0_div_count == _600;
    assign _1196 = ~ _1186;
    assign _828 = 8'b00110000;
    assign _8520 = _464[7:0];
    assign _8517 = 7'b1010000;
    assign _8518 = _434 == _8517;
    assign _8516 = _428 & _432;
    assign _8519 = _8516 & _8518;
    assign _8521 = _8519 ? _8520 : cfg_load;
    assign _253 = _8521;
    always @(posedge _268) begin
        if (_266)
            cfg_load <= _828;
        else
            cfg_load <= _253;
    end
    assign _1193 = cfg_load[7:4];
    assign _1188 = 7'b1000000;
    assign _1189 = _434 < _1188;
    assign _1187 = _428 & _432;
    assign _1190 = _1187 & _1189;
    assign _1191 = { _1190,
                     _1190 };
    assign _1192 = { _1191,
                     _1191 };
    assign _1194 = _1192 & _1193;
    assign _1195 = _1194[0:0];
    assign _1197 = _1195 & _1196;
    always @(posedge _268) begin
        if (_266)
            t0_loaded <= _1164;
        else
            t0_loaded <= _1197;
    end
    assign _1201 = ~ t0_loaded;
    assign _1186 = cfg_ctrl[0:0];
    assign _1202 = _1186 & _1201;
    assign _1216 = _1202 & _1208;
    assign _1219 = _1216 & _1218;
    assign _8524 = _1219 & _8523;
    assign _8526 = _8524 & _8525;
    assign _8528 = _8526 & _8527;
    assign _8530 = _8528 | _8529;
    assign _254 = _8530;
    assign _696 = _254 & _695;
    assign _8532 = { _8561,
                     _696 };
    assign _8533 = t0_rx_level + _8532;
    assign _8536 = _8533 - _8535;
    assign _255 = _8536;
    always @(posedge _268) begin
        if (_266)
            t0_rx_level <= _511;
        else
            t0_rx_level <= _255;
    end
    assign _7270 = t0_rx_level == _511;
    always @* begin
        case (_2092)
        0:
            _8553 <= _7270;
        1:
            _8553 <= _6387;
        2:
            _8553 <= _6049;
        default:
            _8553 <= _5113;
        endcase
    end
    assign _8554 = ~ _8553;
    assign _2092 = cfg_buf_ctrl[3:2];
    assign _8549 = _2092 == _8561;
    assign _8541 = _464[4:0];
    assign _8539 = _434 == _1188;
    assign _8537 = _428 & _432;
    assign _8540 = _8537 & _8539;
    assign _8542 = _8540 ? _8541 : cfg_ctrl;
    assign _256 = _8542;
    always @(posedge _268) begin
        if (_266)
            cfg_ctrl <= _1823;
        else
            cfg_ctrl <= _256;
    end
    assign _6865 = cfg_ctrl[2:2];
    assign _8550 = _6865 & _8549;
    assign _8551 = ~ _8550;
    assign _8545 = buf_ptr == cfg_buf_end;
    assign _8546 = ~ _8545;
    assign _8544 = _1035 == _354;
    assign _8547 = _8544 & _8546;
    assign _8552 = _8547 & _8551;
    assign _8555 = _8552 & _8554;
    assign _257 = _8555;
    assign _8556 = _257 | _7329;
    assign _8564 = _8556 | _8563;
    assign _258 = _8564;
    always @(posedge _268) begin
        if (_266)
            buf_wrote <= _1164;
        else
            buf_wrote <= _258;
    end
    assign _8579 = ~ buf_wrote;
    assign _8569 = _464[9:0];
    assign _8566 = 7'b1101010;
    assign _8567 = _434 == _8566;
    assign _8565 = _428 & _432;
    assign _8568 = _8565 & _8567;
    assign _8570 = _8568 ? _8569 : cfg_buf_end;
    assign _259 = _8570;
    always @(posedge _268) begin
        if (_266)
            cfg_buf_end <= _1056;
        else
            cfg_buf_end <= _259;
    end
    assign _8573 = buf_ptr == cfg_buf_end;
    assign _8574 = ~ _8573;
    assign _8572 = _1035 == _351;
    assign _8575 = _8572 & _8574;
    assign _8580 = _8575 & _8579;
    assign _8585 = _8580 & _8584;
    assign _8588 = _8585 & _8587;
    assign _260 = _8588;
    assign _8593 = _260 | _257;
    assign _8594 = _8593 | _7329;
    assign _8595 = _8594 | _8563;
    assign _8597 = _8595 | _8596;
    assign _8600 = _8597 ? _8599 : buf_ptr;
    assign _8590 = 7'b1101001;
    assign _8591 = _434 == _8590;
    assign _8589 = _428 & _432;
    assign _8592 = _8589 & _8591;
    assign _8602 = _8592 ? _8601 : _8600;
    assign _261 = _8602;
    always @(posedge _268) begin
        if (_266)
            buf_ptr <= _1056;
        else
            buf_ptr <= _261;
    end
    assign _1044 = buf_ptr == cfg_buf_end;
    assign _464 = _463[15:0];
    assign _8621 = _464[3:0];
    assign _8618 = 7'b1101000;
    assign _434 = host_cmd[6:0];
    assign _8619 = _434 == _8618;
    assign _458 = _270[2:2];
    always @(posedge _268) begin
        if (_266)
            host_mosi_s1 <= gnd;
        else
            host_mosi_s1 <= _458;
    end
    always @(posedge _268) begin
        if (_266)
            host_mosi_s2 <= gnd;
        else
            host_mosi_s2 <= host_mosi_s1;
    end
    assign _456 = 23'b00000000000000000000000;
    assign _8603 = _463[22:0];
    assign _8604 = _422 ? _8603 : host_shift_in;
    assign _8605 = host_cs_n_s2 ? host_shift_in : _8604;
    assign _262 = _8605;
    always @(posedge _268) begin
        if (_266)
            host_shift_in <= _456;
        else
            host_shift_in <= _262;
    end
    assign _463 = { host_shift_in,
                    host_mosi_s2 };
    assign _604 = _463[7:0];
    assign _603 = host_bit_count == _5232;
    assign _8606 = _603 ? _604 : host_cmd;
    assign _8607 = _422 ? _8606 : host_cmd;
    assign _8608 = host_cs_n_s2 ? host_cmd : _8607;
    assign _263 = _8608;
    always @(posedge _268) begin
        if (_266)
            host_cmd <= _283;
        else
            host_cmd <= _263;
    end
    assign _432 = host_cmd[7:7];
    assign _426 = 5'b10111;
    assign _8612 = host_bit_count + _1745;
    assign _8609 = 5'b11000;
    assign _8610 = host_bit_count < _8609;
    assign _8613 = _8610 ? _8612 : host_bit_count;
    assign _8614 = _422 ? _8613 : host_bit_count;
    assign _8616 = host_cs_n_s2 ? _1823 : _8614;
    assign _264 = _8616;
    always @(posedge _268) begin
        if (_266)
            host_bit_count <= _1823;
        else
            host_bit_count <= _264;
    end
    assign _427 = host_bit_count == _426;
    assign _416 = _270[1:1];
    always @(posedge _268) begin
        if (_266)
            host_cs_n_s1 <= vdd;
        else
            host_cs_n_s1 <= _416;
    end
    always @(posedge _268) begin
        if (_266)
            host_cs_n_s2 <= vdd;
        else
            host_cs_n_s2 <= host_cs_n_s1;
    end
    assign _421 = ~ host_cs_n_s2;
    always @(posedge _268) begin
        if (_266)
            host_sck_prev <= _1164;
        else
            host_sck_prev <= host_sck_s2;
    end
    assign _414 = ~ host_sck_prev;
    assign vdd = 1'b1;
    assign gnd = 1'b0;
    assign _266 = clear;
    assign _268 = clock;
    assign _270 = ui_in;
    assign _405 = _270[0:0];
    always @(posedge _268) begin
        if (_266)
            host_sck_s1 <= gnd;
        else
            host_sck_s1 <= _405;
    end
    always @(posedge _268) begin
        if (_266)
            host_sck_s2 <= gnd;
        else
            host_sck_s2 <= host_sck_s1;
    end
    assign _415 = host_sck_s2 & _414;
    assign _422 = _415 & _421;
    assign _428 = _422 & _427;
    assign _8617 = _428 & _432;
    assign _8620 = _8617 & _8619;
    assign _8622 = _8620 ? _8621 : cfg_buf_ctrl;
    assign _271 = _8622;
    always @(posedge _268) begin
        if (_266)
            cfg_buf_ctrl <= _1124;
        else
            cfg_buf_ctrl <= _271;
    end
    assign _1035 = cfg_buf_ctrl[1:0];
    assign _1037 = _1035 == _1445;
    assign _1045 = _1037 & _1044;
    assign _8636 = { _1045,
                     _8624,
                     _8627,
                     _8628,
                     _8630,
                     _8633,
                     _8634,
                     _8635 };
    assign uo_out = _8636;
    assign uio_out = _401;
    assign uio_oe = _360;

endmodule
