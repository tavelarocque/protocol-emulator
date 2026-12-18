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
    wire [15:0] _607;
    wire _1171;
    wire [14:0] _1170;
    wire [15:0] _1172;
    wire [15:0] _1166;
    wire [15:0] _1159;
    wire [15:0] _1152;
    wire [15:0] _1145;
    wire [7:0] _284;
    wire [7:0] _283;
    wire [8:0] _478;
    wire _479;
    wire _480;
    wire _477;
    wire _481;
    wire _539;
    wire _468;
    wire _469;
    wire _470;
    wire _475;
    wire _540;
    wire [1:0] _541;
    wire [3:0] _542;
    wire [7:0] _543;
    wire [7:0] _544;
    wire [7:0] _545;
    wire [7:0] _3;
    reg [7:0] inj_pads;
    wire _1132;
    wire _1133;
    wire [1:0] _1134;
    wire _563;
    wire _553;
    wire _564;
    wire _4;
    reg inj_fired;
    wire [2:0] _1135;
    wire _569;
    wire _570;
    wire _571;
    wire _565;
    wire _572;
    wire _5;
    reg inj_overlap;
    wire [3:0] _1136;
    wire [7:0] _584;
    wire [7:0] _585;
    wire _524;
    wire _523;
    wire [1:0] _497;
    reg _525;
    wire _487;
    wire _485;
    wire _560;
    wire _561;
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
    wire _573;
    wire _574;
    wire [8:0] _576;
    wire [8:0] _6;
    reg [8:0] inj_elapsed;
    wire _444;
    wire [8:0] _447;
    wire _474;
    wire _557;
    wire _438;
    wire _578;
    wire [7:0] _533;
    wire _535;
    wire _536;
    wire [2:0] _516;
    wire _517;
    wire [2:0] _514;
    wire _515;
    wire [2:0] _512;
    wire _513;
    wire [2:0] _510;
    wire _511;
    wire [2:0] _508;
    wire _509;
    wire [2:0] _506;
    wire _507;
    wire [2:0] _504;
    wire _505;
    wire [2:0] _502;
    wire [2:0] _501;
    wire _503;
    wire [7:0] _518;
    wire [7:0] _519;
    wire _521;
    wire _522;
    wire _537;
    wire _531;
    wire _532;
    wire _538;
    wire _577;
    wire _579;
    wire _7;
    reg inj_after;
    wire _439;
    wire _558;
    wire _562;
    wire _580;
    wire _581;
    wire _582;
    wire _8;
    reg inj_armed;
    wire _486;
    wire _488;
    wire _526;
    wire _583;
    wire [7:0] _586;
    wire [7:0] _548;
    wire _550;
    wire _551;
    wire [6:0] _490;
    wire _491;
    wire _489;
    wire _492;
    wire [15:0] _496;
    wire _546;
    wire _436;
    wire _433;
    wire _437;
    wire _547;
    wire _552;
    wire [7:0] _587;
    wire [7:0] _9;
    reg [7:0] inj_remaining;
    wire [11:0] _1137;
    wire [3:0] _1131;
    wire [15:0] _1138;
    wire [1:0] _1129;
    wire [13:0] _1122;
    wire [15:0] _1130;
    wire [15:0] _1121;
    wire [15:0] _1116;
    wire [6:0] _1108;
    wire [15:0] _1112;
    wire [5:0] _1106;
    wire [15:0] _1107;
    wire [15:0] _1105;
    wire [11:0] _1102;
    wire [15:0] _1103;
    wire _590;
    wire _588;
    wire _591;
    wire [15:0] _592;
    wire [15:0] _10;
    reg [15:0] cfg_inj_time;
    wire _595;
    wire _593;
    wire _596;
    wire [15:0] _597;
    wire [15:0] _11;
    reg [15:0] cfg_inj_ctrl;
    wire [15:0] _1098;
    wire [15:0] _1091;
    wire [15:0] _1084;
    wire [15:0] _1077;
    wire [14:0] _1069;
    wire [15:0] _1070;
    wire [9:0] _1063;
    wire [15:0] _1067;
    wire [15:0] _1062;
    wire [15:0] _1068;
    wire [1:0] _1056;
    wire [15:0] _1057;
    wire [15:0] _1037;
    wire [15:0] _1029;
    wire [15:0] _1024;
    wire [15:0] _1030;
    wire [15:0] _1019;
    wire _1007;
    wire [15:0] _1011;
    wire _999;
    wire [15:0] _1003;
    wire [15:0] _1012;
    wire _956;
    wire _957;
    wire [15:0] _994;
    wire _913;
    wire _914;
    wire [15:0] _951;
    wire [15:0] _995;
    wire [15:0] _908;
    wire [15:0] _902;
    wire [15:0] _897;
    wire [15:0] _903;
    wire [10:0] _887;
    wire [15:0] _891;
    wire [15:0] _886;
    wire [15:0] _892;
    wire [12:0] _876;
    wire [15:0] _880;
    wire [15:0] _875;
    wire [15:0] _881;
    wire [15:0] _869;
    wire [15:0] _864;
    wire [15:0] _870;
    wire [15:0] _858;
    wire [15:0] _853;
    wire [15:0] _859;
    wire [15:0] _847;
    wire [15:0] _842;
    wire [15:0] _848;
    wire [15:0] _837;
    wire [15:0] _831;
    wire [15:0] _826;
    wire [15:0] _832;
    wire [15:0] _821;
    wire [15:0] _816;
    wire [15:0] _808;
    wire [15:0] _803;
    wire [15:0] _809;
    wire [15:0] _798;
    wire _786;
    wire [15:0] _790;
    wire _778;
    wire [15:0] _782;
    wire [15:0] _791;
    wire _735;
    wire _736;
    wire [15:0] _773;
    wire _692;
    wire _693;
    wire [15:0] _730;
    wire [15:0] _774;
    wire [15:0] _686;
    wire [15:0] _681;
    wire [15:0] _687;
    wire [15:0] _675;
    wire [15:0] _670;
    wire [15:0] _676;
    wire [15:0] _664;
    wire [15:0] _659;
    wire [15:0] _665;
    wire [15:0] _653;
    wire [15:0] _648;
    wire [15:0] _654;
    wire [15:0] _642;
    wire [15:0] _637;
    wire [15:0] _643;
    wire [15:0] _631;
    wire [15:0] _626;
    wire [15:0] _632;
    wire [15:0] _618;
    reg [15:0] _1167;
    wire [15:0] _1168;
    wire [15:0] _1169;
    wire [4:0] _602;
    wire _603;
    wire _604;
    wire _600;
    wire _598;
    wire _599;
    wire _601;
    wire _605;
    wire [15:0] _1173;
    wire [15:0] _1174;
    wire [15:0] _12;
    reg [15:0] host_miso_shift;
    wire _8642;
    wire _8641;
    wire _8639;
    wire _8640;
    wire _8637;
    wire _8635;
    wire _8633;
    wire _8634;
    wire _8631;
    wire [9:0] _8608;
    wire [9:0] _8605;
    wire [9:0] _8606;
    wire [6:0] _1181;
    wire _1182;
    wire _1178;
    wire _1179;
    wire _1180;
    wire _1183;
    wire _13;
    wire _8603;
    reg _8593;
    wire _8594;
    wire _8589;
    wire _8590;
    wire _8591;
    wire [1:0] _8568;
    wire _8569;
    wire _8566;
    wire _8564;
    wire _8567;
    wire _8570;
    wire [2:0] _8542;
    wire _702;
    wire _8536;
    wire _8534;
    wire _8532;
    wire _8530;
    wire [3:0] _8493;
    wire [3:0] _8494;
    wire [1:0] _8488;
    wire [3:0] _8489;
    wire [3:0] _8485;
    wire [3:0] _8484;
    wire _8483;
    wire [3:0] _8486;
    wire _8482;
    wire [3:0] _8490;
    wire [3:0] _8491;
    wire _1442;
    wire _701;
    wire _1407;
    wire _1406;
    wire _1408;
    wire _1409;
    wire _1398;
    wire _1400;
    wire _1403;
    wire _1395;
    wire _1382;
    wire [15:0] _8476;
    wire [5:0] _8466;
    wire [7:0] _1191;
    wire [6:0] _1185;
    wire _1186;
    wire _1184;
    wire _1187;
    wire _1190;
    wire [7:0] _1192;
    wire [7:0] _14;
    reg [7:0] cfg_t0_start;
    wire [1:0] _1460;
    wire [1:0] _1454;
    wire [1:0] _1452;
    wire _1453;
    wire [1:0] _1455;
    wire _1450;
    wire [1:0] _1456;
    wire [1:0] _1457;
    wire [1:0] _1458;
    wire [1:0] _1459;
    wire [1:0] _1461;
    wire [1:0] _15;
    wire [1:0] _16;
    reg [1:0] t0_page;
    wire [7:0] _8467;
    wire [7:0] _1467;
    wire [6:0] _1463;
    wire _1464;
    wire _1462;
    wire _1465;
    wire _1466;
    wire [7:0] _1468;
    wire [7:0] _17;
    reg [7:0] cfg_t0_timeout_vector;
    wire _8465;
    wire [7:0] _8468;
    wire [7:0] _8463;
    wire [15:0] _1476;
    wire [15:0] _1477;
    wire [15:0] _1478;
    wire [15:0] _1479;
    wire [15:0] _1480;
    wire [15:0] _1482;
    wire [15:0] _18;
    wire [15:0] _19;
    reg [15:0] t0_wait_count;
    wire [6:0] _1484;
    wire _1485;
    wire _1483;
    wire _1486;
    wire _1487;
    wire [15:0] _1488;
    wire [15:0] _20;
    reg [15:0] cfg_t0_timeout;
    wire _1489;
    wire _1474;
    wire _1471;
    wire _1470;
    wire _1472;
    wire _1473;
    wire _1475;
    wire _1490;
    wire _1492;
    wire _1493;
    wire _1494;
    wire _1496;
    wire _21;
    wire _22;
    reg t0_waiting;
    wire [15:0] _1391;
    wire _1393;
    wire _1384;
    wire _1394;
    wire _1380;
    wire _1378;
    wire _1377;
    wire _1376;
    wire _1375;
    wire _1374;
    wire _1373;
    wire _1372;
    wire _1371;
    wire [2:0] _1230;
    reg _1379;
    wire _1381;
    wire _8458;
    wire _8457;
    wire _8459;
    wire _8460;
    wire _8453;
    wire _8452;
    wire _8450;
    wire _8451;
    wire _8447;
    wire _8448;
    wire _8449;
    wire [15:0] _8432;
    wire _8430;
    wire [15:0] _8433;
    wire _8426;
    wire [15:0] _8427;
    wire _8421;
    wire [15:0] _8422;
    wire [15:0] _8423;
    wire _8417;
    wire [15:0] _8418;
    wire [15:0] _8377;
    wire [15:0] _8376;
    wire [15:0] _8375;
    wire _8372;
    wire [15:0] _8373;
    wire [15:0] _8400;
    wire _8398;
    wire [15:0] _8401;
    wire [1:0] _8391;
    wire _8393;
    wire [15:0] _8394;
    wire _2227;
    wire [1:0] _2228;
    wire [3:0] _2229;
    wire [7:0] _2230;
    wire [15:0] _2231;
    wire [31:0] _2232;
    wire [31:0] _1556;
    wire [6:0] _1498;
    wire _1499;
    wire _1497;
    wire _1500;
    wire _1501;
    wire [15:0] _1502;
    wire [15:0] _23;
    reg [15:0] cfg_t0_crc_init_lo;
    wire [6:0] _1504;
    wire _1505;
    wire _1503;
    wire _1506;
    wire _1507;
    wire [15:0] _1508;
    wire [15:0] _24;
    reg [15:0] cfg_t0_crc_init_hi;
    wire [31:0] _1787;
    wire [15:0] _1784;
    wire [31:0] _1785;
    wire [31:0] _1786;
    wire [31:0] _1788;
    wire [31:0] _1789;
    wire _1782;
    wire [31:0] _1790;
    wire _1770;
    wire _1769;
    wire _1768;
    wire _1767;
    wire _1766;
    wire _1765;
    wire _1764;
    wire _1763;
    wire _1762;
    wire _1761;
    wire _1760;
    wire _1759;
    wire _1758;
    wire _1757;
    wire _1756;
    wire _1755;
    wire [4:0] _1752;
    wire [4:0] _1753;
    wire [3:0] _1754;
    reg _1771;
    wire [15:0] _1749;
    wire [15:0] _1750;
    wire _1751;
    wire _1565;
    wire _1772;
    wire _1562;
    wire _1773;
    wire [1:0] _1774;
    wire [3:0] _1775;
    wire [7:0] _1776;
    wire [15:0] _1777;
    wire [31:0] _1778;
    wire [6:0] _1510;
    wire _1511;
    wire _1509;
    wire _1512;
    wire _1513;
    wire [15:0] _1514;
    wire [15:0] _25;
    reg [15:0] cfg_t0_crc_poly_lo;
    wire [6:0] _1516;
    wire _1517;
    wire _1515;
    wire _1518;
    wire _1519;
    wire [15:0] _1520;
    wire [15:0] _26;
    reg [15:0] cfg_t0_crc_poly_hi;
    wire [31:0] _1561;
    wire [31:0] _1779;
    wire [30:0] _1559;
    wire [31:0] _1560;
    wire [31:0] _1780;
    wire _1552;
    wire _1550;
    wire _1548;
    wire _1553;
    wire _1536;
    wire _1537;
    wire _1534;
    wire _1539;
    wire _1540;
    wire _1525;
    wire _1541;
    wire _1542;
    wire _1543;
    wire _1544;
    wire _1546;
    wire _27;
    wire _28;
    reg t0_crc_run;
    wire _1547;
    wire _1554;
    wire [31:0] _1781;
    wire [31:0] _1791;
    wire [31:0] _1792;
    wire [31:0] _1793;
    wire [31:0] _1794;
    wire [31:0] _29;
    wire [31:0] _30;
    reg [31:0] t0_crc;
    wire [31:0] _2233;
    wire [15:0] _2234;
    wire _1367;
    wire _1365;
    wire _1366;
    wire _1368;
    wire [2:0] _1360;
    wire _1362;
    wire _1363;
    wire _1369;
    wire _1357;
    wire _1355;
    wire _1356;
    wire _1358;
    wire [2:0] _1350;
    wire _1352;
    wire _1353;
    wire _1359;
    wire _1347;
    wire _1345;
    wire _1346;
    wire _1348;
    wire [2:0] _1340;
    wire _1342;
    wire _1343;
    wire _1349;
    wire _1337;
    wire _1335;
    wire _1336;
    wire _1338;
    wire [2:0] _1330;
    wire _1332;
    wire _1333;
    wire _1339;
    wire _1327;
    wire _1325;
    wire _1326;
    wire _1328;
    wire [2:0] _1320;
    wire _1322;
    wire _1323;
    wire _1329;
    wire _1317;
    wire _1315;
    wire _1316;
    wire _1318;
    wire [2:0] _1310;
    wire _1312;
    wire _1313;
    wire _1319;
    wire _1307;
    wire _1305;
    wire _1306;
    wire _1308;
    wire [2:0] _1300;
    wire _1302;
    wire _1303;
    wire _1309;
    wire _1959;
    wire _1952;
    wire _1953;
    wire _1960;
    wire _1961;
    wire _31;
    reg smp_data;
    wire _2048;
    wire _1946;
    wire _1947;
    wire _1948;
    wire _1945;
    wire _1949;
    wire _1985;
    wire _1981;
    wire _1982;
    wire [7:0] _1966;
    wire [6:0] _1963;
    wire _1964;
    wire _1962;
    wire _1965;
    wire [7:0] _1967;
    wire [7:0] _32;
    reg [7:0] cfg_smp_sync;
    wire [7:0] _1977;
    wire [6:0] _1973;
    wire [7:0] _1974;
    wire [7:0] _1971;
    wire [7:0] _1972;
    wire _1922;
    wire _1915;
    wire _1888;
    wire _1889;
    wire _1890;
    wire _1916;
    wire _1923;
    wire _1924;
    wire _1925;
    wire [7:0] _1975;
    wire [7:0] _1976;
    wire [7:0] _1978;
    wire [7:0] _1979;
    wire [7:0] _33;
    reg [7:0] smp_history;
    wire [6:0] _1939;
    wire [7:0] _1940;
    wire _1941;
    wire _1942;
    wire _1943;
    wire _1944;
    wire _1983;
    wire _1984;
    wire _1986;
    wire _1987;
    wire _34;
    reg smp_synced;
    wire _1950;
    wire _1932;
    wire [3:0] _2005;
    wire [3:0] _2000;
    wire [3:0] _1914;
    wire _1997;
    wire _1998;
    wire [3:0] _2001;
    wire _1920;
    wire _1921;
    wire [3:0] _2002;
    wire [3:0] _1909;
    wire [3:0] _1905;
    wire _1906;
    wire _1907;
    wire [3:0] _1910;
    wire _1991;
    wire _1917;
    wire _1918;
    wire _1919;
    wire _1989;
    wire _1990;
    wire _1992;
    wire _1993;
    wire _35;
    reg smp_slevel;
    wire _1897;
    wire _1898;
    wire _1902;
    wire _1903;
    wire [3:0] _1911;
    wire [3:0] _1912;
    wire [3:0] _1913;
    wire _1884;
    wire _1885;
    wire [3:0] _2003;
    wire [3:0] _2004;
    wire [3:0] _2006;
    wire [3:0] _2007;
    wire [3:0] _36;
    reg [3:0] smp_run;
    wire _1930;
    wire [2:0] _1886;
    wire _1927;
    wire _1928;
    wire _1929;
    wire _1931;
    wire _1933;
    wire _1934;
    wire [4:0] _1883;
    wire _1892;
    wire _1860;
    wire [4:0] _1830;
    wire [4:0] _2030;
    wire [4:0] _1879;
    wire [4:0] _1880;
    wire [4:0] _1832;
    wire [4:0] _1851;
    wire [4:0] _1852;
    wire _1846;
    wire _1847;
    wire _2020;
    wire [2:0] _1868;
    wire [2:0] _2016;
    wire [2:0] _2012;
    wire _2009;
    wire _2010;
    wire [2:0] _2013;
    wire [2:0] _2015;
    wire [2:0] _2017;
    wire [2:0] _2018;
    wire [2:0] _37;
    reg [2:0] smp_missed;
    wire _1842;
    wire _1865;
    wire _1866;
    wire [2:0] _1869;
    wire [2:0] _1871;
    wire _1872;
    wire [2:0] _1840;
    wire _1864;
    wire _1873;
    wire _1862;
    wire _1874;
    wire _1858;
    wire _1859;
    wire _1875;
    wire _1876;
    wire _2021;
    wire _2022;
    wire _38;
    reg smp_carrier;
    wire [14:0] _2027;
    wire [6:0] _2024;
    wire _2025;
    wire _2023;
    wire _2026;
    wire [14:0] _2028;
    wire [14:0] _39;
    reg [14:0] cfg_smp_time;
    wire [4:0] _1836;
    wire _1837;
    wire _1838;
    wire _1839;
    wire _1848;
    wire _1849;
    wire [4:0] _1854;
    wire _1855;
    wire _1856;
    wire _1824;
    wire _1857;
    wire _1877;
    wire [4:0] _1882;
    wire [4:0] _2031;
    wire [4:0] _2032;
    wire [4:0] _40;
    reg [4:0] smp_phase;
    wire _1833;
    wire _1834;
    wire [9:0] _2036;
    wire _2037;
    wire _2038;
    wire [9:0] _2040;
    wire [9:0] _2041;
    wire [9:0] _2042;
    wire [9:0] _41;
    reg [9:0] smp_pre;
    wire _1958;
    wire _2044;
    wire _1807;
    wire _1806;
    wire _1805;
    wire _1804;
    wire _1803;
    wire _1802;
    wire _1801;
    wire _1800;
    reg _1808;
    reg smp_fall;
    reg smp_mid;
    wire _2045;
    wire _2046;
    wire _42;
    reg smp_last;
    wire _1822;
    wire _1821;
    wire _1820;
    wire _1819;
    wire _1818;
    wire _1817;
    wire _1816;
    wire _1815;
    reg _1823;
    wire _1828;
    wire _1835;
    wire _1861;
    wire _1893;
    wire _1935;
    wire _1951;
    wire _2047;
    wire [9:0] _1796;
    wire _1798;
    wire _1799;
    wire _2049;
    wire _2050;
    wire _43;
    reg smp_strobe;
    wire _1288;
    wire _1287;
    wire _1286;
    wire [1:0] _1285;
    reg _1289;
    wire _1283;
    wire _1282;
    wire _1281;
    wire [1:0] _1280;
    reg _1284;
    wire _1278;
    wire _1277;
    wire _1276;
    wire [1:0] _1275;
    reg _1279;
    wire _1273;
    wire _1272;
    wire _1271;
    wire [1:0] _1270;
    reg _1274;
    wire _1268;
    wire _1267;
    wire _1266;
    wire [1:0] _1265;
    reg _1269;
    wire _1263;
    wire _1262;
    wire _1261;
    wire [1:0] _1260;
    reg _1264;
    wire _1258;
    wire _1257;
    wire _1256;
    wire [1:0] _1255;
    reg _1259;
    wire _1253;
    wire _8323;
    wire _8322;
    wire _8321;
    wire _8320;
    wire _8319;
    wire _8318;
    wire _8317;
    wire _8316;
    reg _8324;
    wire _8315;
    wire [3:0] _8313;
    wire [2:0] _8310;
    wire [3:0] _8311;
    wire _8314;
    wire _8325;
    wire _8306;
    wire _8305;
    wire _8304;
    wire _8303;
    wire _8302;
    wire _8301;
    wire _8300;
    wire _8299;
    reg _8307;
    wire _8298;
    wire [3:0] _8296;
    wire [2:0] _8293;
    wire [3:0] _8294;
    wire _8297;
    wire _8308;
    wire _8289;
    wire _8288;
    wire _8287;
    wire _8286;
    wire _8285;
    wire _8284;
    wire _8283;
    wire _8282;
    reg _8290;
    wire _8281;
    wire [3:0] _8279;
    wire [2:0] _8276;
    wire [3:0] _8277;
    wire _8280;
    wire _8291;
    wire _8272;
    wire _8271;
    wire _8270;
    wire _8269;
    wire _8268;
    wire _8267;
    wire _8266;
    wire _8265;
    reg _8273;
    wire _8264;
    wire [3:0] _8262;
    wire [2:0] _8259;
    wire [3:0] _8260;
    wire _8263;
    wire _8274;
    wire _8255;
    wire _8254;
    wire _8253;
    wire _8252;
    wire _8251;
    wire _8250;
    wire _8249;
    wire _8248;
    reg _8256;
    wire _8247;
    wire [3:0] _8245;
    wire [2:0] _8242;
    wire [3:0] _8243;
    wire _8246;
    wire _8257;
    wire _8238;
    wire _8237;
    wire _8236;
    wire _8235;
    wire _8234;
    wire _8233;
    wire _8232;
    wire _8231;
    reg _8239;
    wire _8230;
    wire [3:0] _8228;
    wire [2:0] _8225;
    wire [3:0] _8226;
    wire _8229;
    wire _8240;
    wire _8221;
    wire _8220;
    wire _8219;
    wire _8218;
    wire _8217;
    wire _8216;
    wire _8215;
    wire _8214;
    reg _8222;
    wire _8213;
    wire [3:0] _8211;
    wire [2:0] _8208;
    wire [3:0] _8209;
    wire _8212;
    wire _8223;
    wire _8204;
    wire _8203;
    wire _8202;
    wire _8201;
    wire _8200;
    wire _8199;
    wire _8198;
    wire [1:0] _8191;
    wire [3:0] _8192;
    wire [2:0] _8187;
    wire [3:0] _8188;
    wire _8185;
    wire [3:0] _8189;
    wire _8184;
    wire [3:0] _8193;
    wire [2:0] _8181;
    wire [2:0] _8182;
    wire _8183;
    wire [3:0] _8195;
    wire [7:0] _8196;
    wire _8197;
    reg _8205;
    wire _8173;
    wire _8172;
    wire _8171;
    wire _8170;
    wire _8169;
    wire _8168;
    wire _8167;
    wire _8166;
    reg _8174;
    wire _8165;
    wire [2:0] _8162;
    wire [4:0] _8163;
    wire _8164;
    wire _8175;
    wire _8157;
    wire _8156;
    wire _8155;
    wire _8154;
    wire _8153;
    wire _8152;
    wire _8151;
    wire _8150;
    reg _8158;
    wire _8149;
    wire [2:0] _8146;
    wire [4:0] _8147;
    wire _8148;
    wire _8159;
    wire _8141;
    wire _8140;
    wire _8139;
    wire _8138;
    wire _8137;
    wire _8136;
    wire _8135;
    wire _8134;
    reg _8142;
    wire _8133;
    wire [2:0] _8130;
    wire [4:0] _8131;
    wire _8132;
    wire _8143;
    wire _8125;
    wire _8124;
    wire _8123;
    wire _8122;
    wire _8121;
    wire _8120;
    wire _8119;
    wire _8118;
    reg _8126;
    wire _8117;
    wire [2:0] _8114;
    wire [4:0] _8115;
    wire _8116;
    wire _8127;
    wire _8109;
    wire _8108;
    wire _8107;
    wire _8106;
    wire _8105;
    wire _8104;
    wire _8103;
    wire _8102;
    reg _8110;
    wire _8101;
    wire [2:0] _8098;
    wire [4:0] _8099;
    wire _8100;
    wire _8111;
    wire _8093;
    wire _8092;
    wire _8091;
    wire _8090;
    wire _8089;
    wire _8088;
    wire _8087;
    wire _8086;
    reg _8094;
    wire _8085;
    wire [2:0] _8082;
    wire [4:0] _8083;
    wire _8084;
    wire _8095;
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
    wire [2:0] _8066;
    wire [4:0] _8067;
    wire _8068;
    wire _8079;
    wire _8061;
    wire _8060;
    wire _8059;
    wire _8058;
    wire _8057;
    wire _8056;
    wire _8055;
    wire _8054;
    reg _8062;
    wire _8053;
    wire [2:0] _8050;
    wire [4:0] _8051;
    wire _8052;
    wire _8063;
    wire [7:0] _8176;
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
    wire [2:0] _8032;
    wire [3:0] _8033;
    wire _8034;
    wire _8045;
    wire _8028;
    wire _8027;
    wire _8026;
    wire _8025;
    wire _8024;
    wire _8023;
    wire _8022;
    wire _8021;
    reg _8029;
    wire _8020;
    wire [2:0] _8017;
    wire [3:0] _8018;
    wire _8019;
    wire _8030;
    wire _8013;
    wire _8012;
    wire _8011;
    wire _8010;
    wire _8009;
    wire _8008;
    wire _8007;
    wire _8006;
    reg _8014;
    wire _8005;
    wire [2:0] _8002;
    wire [3:0] _8003;
    wire _8004;
    wire _8015;
    wire _7998;
    wire _7997;
    wire _7996;
    wire _7995;
    wire _7994;
    wire _7993;
    wire _7992;
    wire _7991;
    reg _7999;
    wire _7990;
    wire [2:0] _7987;
    wire [3:0] _7988;
    wire _7989;
    wire _8000;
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
    wire [3:0] _7973;
    wire _7974;
    wire _7985;
    wire _7968;
    wire _7967;
    wire _7966;
    wire _7965;
    wire _7964;
    wire _7963;
    wire _7962;
    wire _7961;
    reg _7969;
    wire _7960;
    wire [2:0] _7957;
    wire [3:0] _7958;
    wire _7959;
    wire _7970;
    wire _7953;
    wire _7952;
    wire _7951;
    wire _7950;
    wire _7949;
    wire _7948;
    wire _7947;
    wire _7946;
    reg _7954;
    wire _7945;
    wire [2:0] _7942;
    wire [3:0] _7943;
    wire _7944;
    wire _7955;
    wire _7938;
    wire _7937;
    wire _7936;
    wire _7935;
    wire _7934;
    wire _7933;
    wire _7932;
    wire _7931;
    reg _7939;
    wire _7930;
    wire [3:0] _7928;
    wire [7:0] _856;
    wire [7:0] _2058;
    wire [6:0] _2052;
    wire _2053;
    wire _2051;
    wire _2054;
    wire _2057;
    wire [7:0] _2059;
    wire [7:0] _44;
    reg [7:0] cfg_t3_out_cfg;
    wire [2:0] _7925;
    wire [2:0] _7926;
    wire [3:0] _7927;
    wire _7929;
    wire _7940;
    wire [7:0] _8046;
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
    wire [3:0] _7909;
    wire _7910;
    wire _7921;
    wire _7904;
    wire _7903;
    wire _7902;
    wire _7901;
    wire _7900;
    wire _7899;
    wire _7898;
    wire _7897;
    reg _7905;
    wire _7896;
    wire [2:0] _7893;
    wire [3:0] _7894;
    wire _7895;
    wire _7906;
    wire _7889;
    wire _7888;
    wire _7887;
    wire _7886;
    wire _7885;
    wire _7884;
    wire _7883;
    wire _7882;
    reg _7890;
    wire _7881;
    wire [2:0] _7878;
    wire [3:0] _7879;
    wire _7880;
    wire _7891;
    wire _7874;
    wire _7873;
    wire _7872;
    wire _7871;
    wire _7870;
    wire _7869;
    wire _7868;
    wire _7867;
    reg _7875;
    wire _7866;
    wire [2:0] _7863;
    wire [3:0] _7864;
    wire _7865;
    wire _7876;
    wire _7859;
    wire _7858;
    wire _7857;
    wire _7856;
    wire _7855;
    wire _7854;
    wire _7853;
    wire _7852;
    reg _7860;
    wire _7851;
    wire [2:0] _7848;
    wire [3:0] _7849;
    wire _7850;
    wire _7861;
    wire _7844;
    wire _7843;
    wire _7842;
    wire _7841;
    wire _7840;
    wire _7839;
    wire _7838;
    wire _7837;
    reg _7845;
    wire _7836;
    wire [2:0] _7833;
    wire [3:0] _7834;
    wire _7835;
    wire _7846;
    wire _7829;
    wire _7828;
    wire _7827;
    wire _7826;
    wire _7825;
    wire _7824;
    wire _7823;
    wire _7822;
    reg _7830;
    wire _7821;
    wire [2:0] _7818;
    wire [3:0] _7819;
    wire _7820;
    wire _7831;
    wire _7814;
    wire _7813;
    wire _7812;
    wire _7811;
    wire _7810;
    wire _7809;
    wire _7808;
    wire _7807;
    reg _7815;
    wire _7806;
    wire [3:0] _7804;
    wire [7:0] _2065;
    wire [6:0] _2061;
    wire _2062;
    wire _2060;
    wire _2063;
    wire _2064;
    wire [7:0] _2066;
    wire [7:0] _45;
    reg [7:0] cfg_t3_set_cfg;
    wire [2:0] _7801;
    wire [2:0] _7802;
    wire [3:0] _7803;
    wire _7805;
    wire _7816;
    wire [7:0] _7922;
    wire _4403;
    wire _4402;
    wire _4401;
    wire _4400;
    wire _4399;
    wire _4398;
    wire _4397;
    wire _4396;
    reg _4404;
    wire _4395;
    wire [3:0] _4393;
    wire [2:0] _4390;
    wire [3:0] _4391;
    wire _4394;
    wire _4405;
    wire _4386;
    wire _4385;
    wire _4384;
    wire _4383;
    wire _4382;
    wire _4381;
    wire _4380;
    wire _4379;
    reg _4387;
    wire _4378;
    wire [3:0] _4376;
    wire [2:0] _4373;
    wire [3:0] _4374;
    wire _4377;
    wire _4388;
    wire _4369;
    wire _4368;
    wire _4367;
    wire _4366;
    wire _4365;
    wire _4364;
    wire _4363;
    wire _4362;
    reg _4370;
    wire _4361;
    wire [3:0] _4359;
    wire [2:0] _4356;
    wire [3:0] _4357;
    wire _4360;
    wire _4371;
    wire _4352;
    wire _4351;
    wire _4350;
    wire _4349;
    wire _4348;
    wire _4347;
    wire _4346;
    wire _4345;
    reg _4353;
    wire _4344;
    wire [3:0] _4342;
    wire [2:0] _4339;
    wire [3:0] _4340;
    wire _4343;
    wire _4354;
    wire _4335;
    wire _4334;
    wire _4333;
    wire _4332;
    wire _4331;
    wire _4330;
    wire _4329;
    wire _4328;
    reg _4336;
    wire _4327;
    wire [3:0] _4325;
    wire [2:0] _4322;
    wire [3:0] _4323;
    wire _4326;
    wire _4337;
    wire _4318;
    wire _4317;
    wire _4316;
    wire _4315;
    wire _4314;
    wire _4313;
    wire _4312;
    wire _4311;
    reg _4319;
    wire _4310;
    wire [3:0] _4308;
    wire [2:0] _4305;
    wire [3:0] _4306;
    wire _4309;
    wire _4320;
    wire _4301;
    wire _4300;
    wire _4299;
    wire _4298;
    wire _4297;
    wire _4296;
    wire _4295;
    wire _4294;
    reg _4302;
    wire _4293;
    wire [3:0] _4291;
    wire [2:0] _4288;
    wire [3:0] _4289;
    wire _4292;
    wire _4303;
    wire _4284;
    wire _4283;
    wire _4282;
    wire _4281;
    wire _4280;
    wire _4279;
    wire _4278;
    wire [1:0] _4271;
    wire [3:0] _4272;
    wire [2:0] _4267;
    wire [3:0] _4268;
    wire _4264;
    wire [3:0] _4269;
    wire _4263;
    wire [3:0] _4273;
    wire [2:0] _4260;
    wire [2:0] _4261;
    wire _4262;
    wire [3:0] _4275;
    wire [7:0] _4276;
    wire _4277;
    reg _4285;
    wire _4252;
    wire _4251;
    wire _4250;
    wire _4249;
    wire _4248;
    wire _4247;
    wire _4246;
    wire _4245;
    reg _4253;
    wire _4244;
    wire [2:0] _4241;
    wire [4:0] _4242;
    wire _4243;
    wire _4254;
    wire _4236;
    wire _4235;
    wire _4234;
    wire _4233;
    wire _4232;
    wire _4231;
    wire _4230;
    wire _4229;
    reg _4237;
    wire _4228;
    wire [2:0] _4225;
    wire [4:0] _4226;
    wire _4227;
    wire _4238;
    wire _4220;
    wire _4219;
    wire _4218;
    wire _4217;
    wire _4216;
    wire _4215;
    wire _4214;
    wire _4213;
    reg _4221;
    wire _4212;
    wire [2:0] _4209;
    wire [4:0] _4210;
    wire _4211;
    wire _4222;
    wire _4204;
    wire _4203;
    wire _4202;
    wire _4201;
    wire _4200;
    wire _4199;
    wire _4198;
    wire _4197;
    reg _4205;
    wire _4196;
    wire [2:0] _4193;
    wire [4:0] _4194;
    wire _4195;
    wire _4206;
    wire _4188;
    wire _4187;
    wire _4186;
    wire _4185;
    wire _4184;
    wire _4183;
    wire _4182;
    wire _4181;
    reg _4189;
    wire _4180;
    wire [2:0] _4177;
    wire [4:0] _4178;
    wire _4179;
    wire _4190;
    wire _4172;
    wire _4171;
    wire _4170;
    wire _4169;
    wire _4168;
    wire _4167;
    wire _4166;
    wire _4165;
    reg _4173;
    wire _4164;
    wire [2:0] _4161;
    wire [4:0] _4162;
    wire _4163;
    wire _4174;
    wire _4156;
    wire _4155;
    wire _4154;
    wire _4153;
    wire _4152;
    wire _4151;
    wire _4150;
    wire _4149;
    reg _4157;
    wire _4148;
    wire [2:0] _4145;
    wire [4:0] _4146;
    wire _4147;
    wire _4158;
    wire _4140;
    wire _4139;
    wire _4138;
    wire _4137;
    wire _4136;
    wire _4135;
    wire _4134;
    wire _4133;
    reg _4141;
    wire _4073;
    wire [2:0] _4070;
    wire [4:0] _4071;
    wire _4072;
    wire _4142;
    wire [7:0] _4255;
    wire _4063;
    wire _4062;
    wire _4061;
    wire _4060;
    wire _4059;
    wire _4058;
    wire _4057;
    wire _4056;
    reg _4064;
    wire _4055;
    wire [2:0] _4052;
    wire [3:0] _4053;
    wire _4054;
    wire _4065;
    wire _4048;
    wire _4047;
    wire _4046;
    wire _4045;
    wire _4044;
    wire _4043;
    wire _4042;
    wire _4041;
    reg _4049;
    wire _4040;
    wire [2:0] _4037;
    wire [3:0] _4038;
    wire _4039;
    wire _4050;
    wire _4033;
    wire _4032;
    wire _4031;
    wire _4030;
    wire _4029;
    wire _4028;
    wire _4027;
    wire _4026;
    reg _4034;
    wire _4025;
    wire [2:0] _4022;
    wire [3:0] _4023;
    wire _4024;
    wire _4035;
    wire _4018;
    wire _4017;
    wire _4016;
    wire _4015;
    wire _4014;
    wire _4013;
    wire _4012;
    wire _4011;
    reg _4019;
    wire _4010;
    wire [2:0] _4007;
    wire [3:0] _4008;
    wire _4009;
    wire _4020;
    wire _4003;
    wire _4002;
    wire _4001;
    wire _4000;
    wire _3999;
    wire _3998;
    wire _3997;
    wire _3996;
    reg _4004;
    wire _3995;
    wire [2:0] _3992;
    wire [3:0] _3993;
    wire _3994;
    wire _4005;
    wire _3988;
    wire _3987;
    wire _3986;
    wire _3985;
    wire _3984;
    wire _3983;
    wire _3982;
    wire _3981;
    reg _3989;
    wire _3980;
    wire [2:0] _3977;
    wire [3:0] _3978;
    wire _3979;
    wire _3990;
    wire _3973;
    wire _3972;
    wire _3971;
    wire _3970;
    wire _3969;
    wire _3968;
    wire _3967;
    wire _3966;
    reg _3974;
    wire _3965;
    wire [2:0] _3962;
    wire [3:0] _3963;
    wire _3964;
    wire _3975;
    wire _3958;
    wire _3957;
    wire _3956;
    wire _3955;
    wire _3954;
    wire _3953;
    wire _3952;
    wire _3951;
    reg _3959;
    wire _3923;
    wire [3:0] _3921;
    wire [7:0] _2074;
    wire [6:0] _2068;
    wire _2069;
    wire _2067;
    wire _2070;
    wire _2073;
    wire [7:0] _2075;
    wire [7:0] _46;
    reg [7:0] cfg_t2_out_cfg;
    wire [2:0] _3918;
    wire [2:0] _3919;
    wire [3:0] _3920;
    wire _3922;
    wire _3960;
    wire [7:0] _4066;
    wire _3912;
    wire _3911;
    wire _3910;
    wire _3909;
    wire _3908;
    wire _3907;
    wire _3906;
    wire _3905;
    reg _3913;
    wire _3904;
    wire [2:0] _3901;
    wire [3:0] _3902;
    wire _3903;
    wire _3914;
    wire _3897;
    wire _3896;
    wire _3895;
    wire _3894;
    wire _3893;
    wire _3892;
    wire _3891;
    wire _3890;
    reg _3898;
    wire _3889;
    wire [2:0] _3886;
    wire [3:0] _3887;
    wire _3888;
    wire _3899;
    wire _3882;
    wire _3881;
    wire _3880;
    wire _3879;
    wire _3878;
    wire _3877;
    wire _3876;
    wire _3875;
    reg _3883;
    wire _3874;
    wire [2:0] _3871;
    wire [3:0] _3872;
    wire _3873;
    wire _3884;
    wire _3867;
    wire _3866;
    wire _3865;
    wire _3864;
    wire _3863;
    wire _3862;
    wire _3861;
    wire _3860;
    reg _3868;
    wire _3859;
    wire [2:0] _3856;
    wire [3:0] _3857;
    wire _3858;
    wire _3869;
    wire _3852;
    wire _3851;
    wire _3850;
    wire _3849;
    wire _3848;
    wire _3847;
    wire _3846;
    wire _3845;
    reg _3853;
    wire _3844;
    wire [2:0] _3841;
    wire [3:0] _3842;
    wire _3843;
    wire _3854;
    wire _3837;
    wire _3836;
    wire _3835;
    wire _3834;
    wire _3833;
    wire _3832;
    wire _3831;
    wire _3830;
    reg _3838;
    wire _3829;
    wire [2:0] _3826;
    wire [3:0] _3827;
    wire _3828;
    wire _3839;
    wire _3822;
    wire _3821;
    wire _3820;
    wire _3819;
    wire _3818;
    wire _3817;
    wire _3816;
    wire _3815;
    reg _3823;
    wire _3814;
    wire [2:0] _3811;
    wire [3:0] _3812;
    wire _3813;
    wire _3824;
    wire _3807;
    wire _3806;
    wire _3805;
    wire _3804;
    wire _3803;
    wire _3802;
    wire _3801;
    wire _3800;
    reg _3808;
    wire _3796;
    wire [3:0] _3794;
    wire [7:0] _2081;
    wire [6:0] _2077;
    wire _2078;
    wire _2076;
    wire _2079;
    wire _2080;
    wire [7:0] _2082;
    wire [7:0] _47;
    reg [7:0] cfg_t2_set_cfg;
    wire [2:0] _3791;
    wire [2:0] _3792;
    wire [3:0] _3793;
    wire _3795;
    wire _3809;
    wire [7:0] _3915;
    wire _3642;
    wire _3641;
    wire _3640;
    wire _3639;
    wire _3638;
    wire _3637;
    wire _3636;
    wire _3635;
    reg _3643;
    wire _3634;
    wire [3:0] _3632;
    wire [2:0] _3629;
    wire [3:0] _3630;
    wire _3633;
    wire _3644;
    wire _3625;
    wire _3624;
    wire _3623;
    wire _3622;
    wire _3621;
    wire _3620;
    wire _3619;
    wire _3618;
    reg _3626;
    wire _3617;
    wire [3:0] _3615;
    wire [2:0] _3612;
    wire [3:0] _3613;
    wire _3616;
    wire _3627;
    wire _3608;
    wire _3607;
    wire _3606;
    wire _3605;
    wire _3604;
    wire _3603;
    wire _3602;
    wire _3601;
    reg _3609;
    wire _3600;
    wire [3:0] _3598;
    wire [2:0] _3595;
    wire [3:0] _3596;
    wire _3599;
    wire _3610;
    wire _3591;
    wire _3590;
    wire _3589;
    wire _3588;
    wire _3587;
    wire _3586;
    wire _3585;
    wire _3584;
    reg _3592;
    wire _3583;
    wire [3:0] _3581;
    wire [2:0] _3578;
    wire [3:0] _3579;
    wire _3582;
    wire _3593;
    wire _3574;
    wire _3573;
    wire _3572;
    wire _3571;
    wire _3570;
    wire _3569;
    wire _3568;
    wire _3567;
    reg _3575;
    wire _3566;
    wire [3:0] _3564;
    wire [2:0] _3561;
    wire [3:0] _3562;
    wire _3565;
    wire _3576;
    wire _3557;
    wire _3556;
    wire _3555;
    wire _3554;
    wire _3553;
    wire _3552;
    wire _3551;
    wire _3550;
    reg _3558;
    wire _3549;
    wire [3:0] _3547;
    wire [2:0] _3544;
    wire [3:0] _3545;
    wire _3548;
    wire _3559;
    wire _3540;
    wire _3539;
    wire _3538;
    wire _3537;
    wire _3536;
    wire _3535;
    wire _3534;
    wire _3533;
    reg _3541;
    wire _3532;
    wire [3:0] _3530;
    wire [2:0] _3527;
    wire [3:0] _3528;
    wire _3531;
    wire _3542;
    wire _3523;
    wire _3522;
    wire _3521;
    wire _3520;
    wire _3519;
    wire _3518;
    wire _3517;
    wire [1:0] _3510;
    wire [3:0] _3511;
    wire [2:0] _3506;
    wire [3:0] _3507;
    wire _3503;
    wire [3:0] _3508;
    wire _3502;
    wire [3:0] _3512;
    wire [2:0] _3499;
    wire [2:0] _3500;
    wire _3501;
    wire [3:0] _3514;
    wire [7:0] _3515;
    wire _3516;
    reg _3524;
    wire _3491;
    wire _3490;
    wire _3489;
    wire _3488;
    wire _3487;
    wire _3486;
    wire _3485;
    wire _3484;
    reg _3492;
    wire _3483;
    wire [2:0] _3480;
    wire [4:0] _3481;
    wire _3482;
    wire _3493;
    wire _3475;
    wire _3474;
    wire _3473;
    wire _3472;
    wire _3471;
    wire _3470;
    wire _3469;
    wire _3468;
    reg _3476;
    wire _3467;
    wire [2:0] _3464;
    wire [4:0] _3465;
    wire _3466;
    wire _3477;
    wire _3459;
    wire _3458;
    wire _3457;
    wire _3456;
    wire _3455;
    wire _3454;
    wire _3453;
    wire _3452;
    reg _3460;
    wire _3451;
    wire [2:0] _3448;
    wire [4:0] _3449;
    wire _3450;
    wire _3461;
    wire _3443;
    wire _3442;
    wire _3441;
    wire _3440;
    wire _3439;
    wire _3438;
    wire _3437;
    wire _3436;
    reg _3444;
    wire _3435;
    wire [2:0] _3432;
    wire [4:0] _3433;
    wire _3434;
    wire _3445;
    wire _3427;
    wire _3426;
    wire _3425;
    wire _3424;
    wire _3423;
    wire _3422;
    wire _3421;
    wire _3420;
    reg _3428;
    wire _3419;
    wire [2:0] _3416;
    wire [4:0] _3417;
    wire _3418;
    wire _3429;
    wire _3411;
    wire _3410;
    wire _3409;
    wire _3408;
    wire _3407;
    wire _3406;
    wire _3405;
    wire _3404;
    reg _3412;
    wire _3403;
    wire [2:0] _3400;
    wire [4:0] _3401;
    wire _3402;
    wire _3413;
    wire _3395;
    wire _3394;
    wire _3393;
    wire _3392;
    wire _3391;
    wire _3390;
    wire _3389;
    wire _3388;
    reg _3396;
    wire _3387;
    wire [2:0] _3384;
    wire [4:0] _3385;
    wire _3386;
    wire _3397;
    wire _3379;
    wire _3378;
    wire _3377;
    wire _3376;
    wire _3375;
    wire _3374;
    wire _3373;
    wire _3372;
    reg _3380;
    wire _3312;
    wire [2:0] _3309;
    wire [4:0] _3310;
    wire _3311;
    wire _3381;
    wire [7:0] _3494;
    wire _3302;
    wire _3301;
    wire _3300;
    wire _3299;
    wire _3298;
    wire _3297;
    wire _3296;
    wire _3295;
    reg _3303;
    wire _3294;
    wire [2:0] _3291;
    wire [3:0] _3292;
    wire _3293;
    wire _3304;
    wire _3287;
    wire _3286;
    wire _3285;
    wire _3284;
    wire _3283;
    wire _3282;
    wire _3281;
    wire _3280;
    reg _3288;
    wire _3279;
    wire [2:0] _3276;
    wire [3:0] _3277;
    wire _3278;
    wire _3289;
    wire _3272;
    wire _3271;
    wire _3270;
    wire _3269;
    wire _3268;
    wire _3267;
    wire _3266;
    wire _3265;
    reg _3273;
    wire _3264;
    wire [2:0] _3261;
    wire [3:0] _3262;
    wire _3263;
    wire _3274;
    wire _3257;
    wire _3256;
    wire _3255;
    wire _3254;
    wire _3253;
    wire _3252;
    wire _3251;
    wire _3250;
    reg _3258;
    wire _3249;
    wire [2:0] _3246;
    wire [3:0] _3247;
    wire _3248;
    wire _3259;
    wire _3242;
    wire _3241;
    wire _3240;
    wire _3239;
    wire _3238;
    wire _3237;
    wire _3236;
    wire _3235;
    reg _3243;
    wire _3234;
    wire [2:0] _3231;
    wire [3:0] _3232;
    wire _3233;
    wire _3244;
    wire _3227;
    wire _3226;
    wire _3225;
    wire _3224;
    wire _3223;
    wire _3222;
    wire _3221;
    wire _3220;
    reg _3228;
    wire _3219;
    wire [2:0] _3216;
    wire [3:0] _3217;
    wire _3218;
    wire _3229;
    wire _3212;
    wire _3211;
    wire _3210;
    wire _3209;
    wire _3208;
    wire _3207;
    wire _3206;
    wire _3205;
    reg _3213;
    wire _3204;
    wire [2:0] _3201;
    wire [3:0] _3202;
    wire _3203;
    wire _3214;
    wire _3197;
    wire _3196;
    wire _3195;
    wire _3194;
    wire _3193;
    wire _3192;
    wire _3191;
    wire _3190;
    reg _3198;
    wire _3162;
    wire [3:0] _3160;
    wire [7:0] _2090;
    wire _2085;
    wire _2083;
    wire _2086;
    wire _2089;
    wire [7:0] _2091;
    wire [7:0] _48;
    reg [7:0] cfg_t1_out_cfg;
    wire [2:0] _3157;
    wire [2:0] _3158;
    wire [3:0] _3159;
    wire _3161;
    wire _3199;
    wire [7:0] _3305;
    wire _3151;
    wire _3150;
    wire _3149;
    wire _3148;
    wire _3147;
    wire _3146;
    wire _3145;
    wire _3144;
    reg _3152;
    wire _3143;
    wire [2:0] _3140;
    wire [3:0] _3141;
    wire _3142;
    wire _3153;
    wire _3136;
    wire _3135;
    wire _3134;
    wire _3133;
    wire _3132;
    wire _3131;
    wire _3130;
    wire _3129;
    reg _3137;
    wire _3128;
    wire [2:0] _3125;
    wire [3:0] _3126;
    wire _3127;
    wire _3138;
    wire _3121;
    wire _3120;
    wire _3119;
    wire _3118;
    wire _3117;
    wire _3116;
    wire _3115;
    wire _3114;
    reg _3122;
    wire _3113;
    wire [2:0] _3110;
    wire [3:0] _3111;
    wire _3112;
    wire _3123;
    wire _3106;
    wire _3105;
    wire _3104;
    wire _3103;
    wire _3102;
    wire _3101;
    wire _3100;
    wire _3099;
    reg _3107;
    wire _3098;
    wire [2:0] _3095;
    wire [3:0] _3096;
    wire _3097;
    wire _3108;
    wire _3091;
    wire _3090;
    wire _3089;
    wire _3088;
    wire _3087;
    wire _3086;
    wire _3085;
    wire _3084;
    reg _3092;
    wire _3083;
    wire [2:0] _3080;
    wire [3:0] _3081;
    wire _3082;
    wire _3093;
    wire _3076;
    wire _3075;
    wire _3074;
    wire _3073;
    wire _3072;
    wire _3071;
    wire _3070;
    wire _3069;
    reg _3077;
    wire _3068;
    wire [2:0] _3065;
    wire [3:0] _3066;
    wire _3067;
    wire _3078;
    wire _3061;
    wire _3060;
    wire _3059;
    wire _3058;
    wire _3057;
    wire _3056;
    wire _3055;
    wire _3054;
    reg _3062;
    wire _3053;
    wire [2:0] _3050;
    wire [3:0] _3051;
    wire _3052;
    wire _3063;
    wire _3046;
    wire _3045;
    wire _3044;
    wire _3043;
    wire _3042;
    wire _3041;
    wire _3040;
    wire _3039;
    reg _3047;
    wire _3035;
    wire [3:0] _3033;
    wire [7:0] _2097;
    wire _2094;
    wire _2092;
    wire _2095;
    wire _2096;
    wire [7:0] _2098;
    wire [7:0] _49;
    reg [7:0] cfg_t1_set_cfg;
    wire [2:0] _3030;
    wire [2:0] _3031;
    wire [3:0] _3032;
    wire _3034;
    wire _3048;
    wire [7:0] _3154;
    wire _2881;
    wire _2880;
    wire _2879;
    wire _2878;
    wire _2877;
    wire _2876;
    wire _2875;
    wire _2874;
    reg _2882;
    wire _2873;
    wire [3:0] _2871;
    wire [2:0] _2868;
    wire [3:0] _2869;
    wire _2872;
    wire _2883;
    wire _2864;
    wire _2863;
    wire _2862;
    wire _2861;
    wire _2860;
    wire _2859;
    wire _2858;
    wire _2857;
    reg _2865;
    wire _2856;
    wire [3:0] _2854;
    wire [2:0] _2851;
    wire [3:0] _2852;
    wire _2855;
    wire _2866;
    wire _2847;
    wire _2846;
    wire _2845;
    wire _2844;
    wire _2843;
    wire _2842;
    wire _2841;
    wire _2840;
    reg _2848;
    wire _2839;
    wire [3:0] _2837;
    wire [2:0] _2834;
    wire [3:0] _2835;
    wire _2838;
    wire _2849;
    wire _2830;
    wire _2829;
    wire _2828;
    wire _2827;
    wire _2826;
    wire _2825;
    wire _2824;
    wire _2823;
    reg _2831;
    wire _2822;
    wire [3:0] _2820;
    wire [2:0] _2817;
    wire [3:0] _2818;
    wire _2821;
    wire _2832;
    wire _2813;
    wire _2812;
    wire _2811;
    wire _2810;
    wire _2809;
    wire _2808;
    wire _2807;
    wire _2806;
    reg _2814;
    wire _2805;
    wire [3:0] _2803;
    wire [2:0] _2800;
    wire [3:0] _2801;
    wire _2804;
    wire _2815;
    wire _2796;
    wire _2795;
    wire _2794;
    wire _2793;
    wire _2792;
    wire _2791;
    wire _2790;
    wire _2789;
    reg _2797;
    wire _2788;
    wire [3:0] _2786;
    wire [2:0] _2783;
    wire [3:0] _2784;
    wire _2787;
    wire _2798;
    wire _2779;
    wire _2778;
    wire _2777;
    wire _2776;
    wire _2775;
    wire _2774;
    wire _2773;
    wire _2772;
    reg _2780;
    wire _2771;
    wire [3:0] _2769;
    wire [2:0] _2766;
    wire [3:0] _2767;
    wire _2770;
    wire _2781;
    wire _2762;
    wire _2761;
    wire _2760;
    wire _2759;
    wire _2758;
    wire _2757;
    wire _2756;
    wire [1:0] _2749;
    wire [3:0] _2750;
    wire [2:0] _2745;
    wire [3:0] _2746;
    wire [3:0] _2743;
    wire _2742;
    wire [3:0] _2747;
    wire _2741;
    wire [3:0] _2751;
    wire [2:0] _2738;
    wire [2:0] _2739;
    wire _2740;
    wire [3:0] _2753;
    wire [7:0] _2754;
    wire _2755;
    reg _2763;
    wire _2730;
    wire _2729;
    wire _2728;
    wire _2727;
    wire _2726;
    wire _2725;
    wire _2724;
    wire _2723;
    reg _2731;
    wire _2722;
    wire [2:0] _2719;
    wire [4:0] _2720;
    wire _2721;
    wire _2732;
    wire _2714;
    wire _2713;
    wire _2712;
    wire _2711;
    wire _2710;
    wire _2709;
    wire _2708;
    wire _2707;
    reg _2715;
    wire _2706;
    wire [2:0] _2703;
    wire [4:0] _2704;
    wire _2705;
    wire _2716;
    wire _2698;
    wire _2697;
    wire _2696;
    wire _2695;
    wire _2694;
    wire _2693;
    wire _2692;
    wire _2691;
    reg _2699;
    wire _2690;
    wire [2:0] _2687;
    wire [4:0] _2688;
    wire _2689;
    wire _2700;
    wire _2682;
    wire _2681;
    wire _2680;
    wire _2679;
    wire _2678;
    wire _2677;
    wire _2676;
    wire _2675;
    reg _2683;
    wire _2674;
    wire [2:0] _2671;
    wire [4:0] _2672;
    wire _2673;
    wire _2684;
    wire _2666;
    wire _2665;
    wire _2664;
    wire _2663;
    wire _2662;
    wire _2661;
    wire _2660;
    wire _2659;
    reg _2667;
    wire _2658;
    wire [2:0] _2655;
    wire [4:0] _2656;
    wire _2657;
    wire _2668;
    wire _2650;
    wire _2649;
    wire _2648;
    wire _2647;
    wire _2646;
    wire _2645;
    wire _2644;
    wire _2643;
    reg _2651;
    wire _2642;
    wire [2:0] _2639;
    wire [4:0] _2640;
    wire _2641;
    wire _2652;
    wire _2634;
    wire _2633;
    wire _2632;
    wire _2631;
    wire _2630;
    wire _2629;
    wire _2628;
    wire _2627;
    reg _2635;
    wire _2626;
    wire [2:0] _2623;
    wire [4:0] _2624;
    wire _2625;
    wire _2636;
    wire _2618;
    wire _2617;
    wire _2616;
    wire _2615;
    wire _2614;
    wire _2613;
    wire _2612;
    wire [15:0] _1622;
    wire [31:0] _1623;
    wire [23:0] _1618;
    wire [31:0] _1619;
    wire [27:0] _1614;
    wire [31:0] _1615;
    wire [29:0] _1610;
    wire [31:0] _1611;
    wire [30:0] _1606;
    wire [31:0] _1607;
    wire [31:0] _1604;
    wire _1602;
    wire [31:0] _1608;
    wire _1601;
    wire [31:0] _1612;
    wire _1600;
    wire [31:0] _1616;
    wire _1599;
    wire [31:0] _1620;
    wire [4:0] _1596;
    wire [4:0] _1597;
    wire _1598;
    wire [31:0] _1624;
    wire [15:0] _1625;
    wire [15:0] _2292;
    wire [31:0] _2294;
    wire [23:0] _2288;
    wire [31:0] _2290;
    wire [27:0] _2284;
    wire [31:0] _2286;
    wire [29:0] _2280;
    wire [31:0] _2282;
    wire [30:0] _2276;
    wire [31:0] _2278;
    wire [31:0] _2275;
    wire _2273;
    wire [31:0] _2279;
    wire _2272;
    wire [31:0] _2283;
    wire _2271;
    wire [31:0] _2287;
    wire _2270;
    wire [31:0] _2291;
    wire _2269;
    wire [31:0] _2295;
    wire [15:0] _2296;
    wire [15:0] _2265;
    wire [31:0] _2266;
    wire [23:0] _2261;
    wire [31:0] _2262;
    wire [27:0] _2257;
    wire [31:0] _2258;
    wire [29:0] _2253;
    wire [31:0] _2254;
    wire [30:0] _2249;
    wire [31:0] _2250;
    wire [31:0] _2247;
    wire _2245;
    wire [31:0] _2251;
    wire _2244;
    wire [31:0] _2255;
    wire _2243;
    wire [31:0] _2259;
    wire _2242;
    wire [31:0] _2263;
    wire _2241;
    wire [31:0] _2267;
    wire [15:0] _2268;
    wire [15:0] _2297;
    wire [15:0] _2298;
    wire [15:0] _2239;
    wire _2220;
    wire [15:0] _2236;
    wire [15:0] _2237;
    wire _2219;
    wire [15:0] _2238;
    wire _2218;
    wire [15:0] _2240;
    wire _2217;
    wire [15:0] _2299;
    wire _2212;
    wire _2213;
    reg [15:0] t0_tx_mem_3;
    wire _2206;
    wire _2207;
    reg [15:0] t0_tx_mem_2;
    wire _2200;
    wire _2201;
    reg [15:0] t0_tx_mem_1;
    wire [1:0] _2124;
    wire [1:0] _2125;
    wire [1:0] _50;
    reg [1:0] t0_tx_wr;
    wire _2194;
    wire _2195;
    wire [15:0] _2190;
    reg [15:0] t0_tx_mem_0;
    wire [1:0] _2132;
    wire [1:0] _2133;
    wire [1:0] _51;
    reg [1:0] t0_tx_rd;
    reg [15:0] _2215;
    wire _2126;
    wire _2138;
    wire _2135;
    wire _2136;
    wire _2137;
    wire _2139;
    wire _2157;
    wire _2160;
    wire _52;
    wire _2127;
    wire [2:0] _2165;
    wire _2117;
    wire _2118;
    wire _2111;
    wire _2109;
    wire _2112;
    wire _2113;
    wire [6:0] _2104;
    wire _2105;
    wire _2103;
    wire _2106;
    wire _2107;
    wire _2114;
    wire _2101;
    wire _2102;
    wire _2115;
    wire _2119;
    wire [2:0] _2162;
    wire [2:0] _2163;
    wire [2:0] _2166;
    wire [2:0] _53;
    reg [2:0] t0_tx_level;
    wire _1402;
    wire _2155;
    wire [4:0] _2149;
    wire [5:0] _2146;
    wire [5:0] _2145;
    wire [5:0] _2147;
    wire [5:0] _2144;
    wire _2148;
    wire [4:0] _2151;
    wire _2152;
    wire _2153;
    wire _2141;
    wire _2142;
    wire _2143;
    wire _2154;
    wire _2156;
    wire [4:0] _2184;
    wire [4:0] _2181;
    wire _2175;
    wire [4:0] _2177;
    wire [4:0] _2178;
    wire _2173;
    wire [4:0] _2179;
    wire _2172;
    wire [4:0] _2182;
    wire _2170;
    wire [4:0] _2185;
    wire [4:0] _2168;
    wire [4:0] _2186;
    wire [4:0] _2187;
    wire [4:0] _2188;
    wire [4:0] _2189;
    wire [4:0] _54;
    wire [4:0] _55;
    reg [4:0] t0_osr_count;
    wire _1418;
    wire _1419;
    wire _1413;
    wire _1412;
    wire _1414;
    wire _1420;
    wire _2158;
    wire _2159;
    wire [15:0] _2216;
    wire [15:0] _2300;
    wire [15:0] _2301;
    wire [15:0] _2302;
    wire [15:0] _2304;
    wire [15:0] _56;
    wire [15:0] _57;
    reg [15:0] t0_osr;
    wire [15:0] _1595;
    wire _1563;
    wire [15:0] _1626;
    wire _2611;
    reg _2619;
    wire _2610;
    wire [2:0] _2607;
    wire [4:0] _2608;
    wire _2609;
    wire _2620;
    wire [7:0] _2733;
    wire _2600;
    wire _2599;
    wire _2598;
    wire _2597;
    wire _2596;
    wire _2595;
    wire _2594;
    wire _2593;
    reg _2601;
    wire _2592;
    wire [2:0] _2589;
    wire [3:0] _2590;
    wire _2591;
    wire _2602;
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
    wire [2:0] _2574;
    wire [3:0] _2575;
    wire _2576;
    wire _2587;
    wire _2570;
    wire _2569;
    wire _2568;
    wire _2567;
    wire _2566;
    wire _2565;
    wire _2564;
    wire _2563;
    reg _2571;
    wire _2562;
    wire [2:0] _2559;
    wire [3:0] _2560;
    wire _2561;
    wire _2572;
    wire _2555;
    wire _2554;
    wire _2553;
    wire _2552;
    wire _2551;
    wire _2550;
    wire _2549;
    wire _2548;
    reg _2556;
    wire _2547;
    wire [2:0] _2544;
    wire [3:0] _2545;
    wire _2546;
    wire _2557;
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
    wire [3:0] _2530;
    wire _2531;
    wire _2542;
    wire _2525;
    wire _2524;
    wire _2523;
    wire _2522;
    wire _2521;
    wire _2520;
    wire _2519;
    wire _2518;
    reg _2526;
    wire _2517;
    wire [2:0] _2514;
    wire [3:0] _2515;
    wire _2516;
    wire _2527;
    wire _2510;
    wire _2509;
    wire _2508;
    wire _2507;
    wire _2506;
    wire _2505;
    wire _2504;
    wire _2503;
    reg _2511;
    wire _2502;
    wire [2:0] _2499;
    wire [3:0] _2500;
    wire _2501;
    wire _2512;
    wire _2495;
    wire _2494;
    wire _2493;
    wire _2492;
    wire _2491;
    wire _2490;
    wire _2489;
    wire _2488;
    reg _2496;
    wire _2487;
    wire [3:0] _2485;
    wire [7:0] _2310;
    wire _2307;
    wire _2305;
    wire _2308;
    wire _2309;
    wire [7:0] _2311;
    wire [7:0] _58;
    reg [7:0] cfg_t0_out_cfg;
    wire [2:0] _2482;
    wire [2:0] _2483;
    wire [3:0] _2484;
    wire _2486;
    wire _2497;
    wire [7:0] _2603;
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
    wire [3:0] _2466;
    wire _2467;
    wire _2478;
    wire _2461;
    wire _2460;
    wire _2459;
    wire _2458;
    wire _2457;
    wire _2456;
    wire _2455;
    wire _2454;
    reg _2462;
    wire _2453;
    wire [2:0] _2450;
    wire [3:0] _2451;
    wire _2452;
    wire _2463;
    wire _2446;
    wire _2445;
    wire _2444;
    wire _2443;
    wire _2442;
    wire _2441;
    wire _2440;
    wire _2439;
    reg _2447;
    wire _2438;
    wire [2:0] _2435;
    wire [3:0] _2436;
    wire _2437;
    wire _2448;
    wire _2431;
    wire _2430;
    wire _2429;
    wire _2428;
    wire _2427;
    wire _2426;
    wire _2425;
    wire _2424;
    reg _2432;
    wire _2423;
    wire [2:0] _2420;
    wire [3:0] _2421;
    wire _2422;
    wire _2433;
    wire _2416;
    wire _2415;
    wire _2414;
    wire _2413;
    wire _2412;
    wire _2411;
    wire _2410;
    wire _2409;
    reg _2417;
    wire _2408;
    wire [2:0] _2405;
    wire [3:0] _2406;
    wire _2407;
    wire _2418;
    wire _2401;
    wire _2400;
    wire _2399;
    wire _2398;
    wire _2397;
    wire _2396;
    wire _2395;
    wire _2394;
    reg _2402;
    wire _2393;
    wire [2:0] _2390;
    wire [3:0] _2391;
    wire _2392;
    wire _2403;
    wire _2386;
    wire _2385;
    wire _2384;
    wire _2383;
    wire _2382;
    wire _2381;
    wire _2380;
    wire _2379;
    reg _2387;
    wire _2378;
    wire [2:0] _2375;
    wire [3:0] _2376;
    wire _2377;
    wire _2388;
    wire _2371;
    wire _2370;
    wire _2369;
    wire _2368;
    wire _2367;
    wire _2366;
    wire _2365;
    wire _2364;
    reg _2372;
    wire _2360;
    wire [3:0] _2358;
    wire [7:0] _2317;
    wire _2314;
    wire _2312;
    wire _2315;
    wire _2316;
    wire [7:0] _2318;
    wire [7:0] _59;
    reg [7:0] cfg_t0_set_cfg;
    wire [2:0] _2355;
    wire [2:0] _2356;
    wire [3:0] _2357;
    wire _2359;
    wire _2373;
    wire [7:0] _2479;
    wire _2352;
    wire _2349;
    wire _2350;
    wire _2353;
    wire [7:0] _2480;
    wire _2345;
    wire _2346;
    wire _2342;
    wire _2343;
    wire _2347;
    wire [7:0] _2604;
    wire [1:0] _2337;
    wire _2339;
    wire _2335;
    wire _2336;
    wire _2340;
    wire [7:0] _2734;
    wire _2735;
    wire [1:0] _2331;
    wire [3:0] _2332;
    wire [5:0] _2324;
    wire [6:0] _2320;
    wire _2321;
    wire _2319;
    wire _2322;
    wire _2323;
    wire [5:0] _2325;
    wire [5:0] _60;
    reg [5:0] cfg_t0_sideset;
    wire [2:0] _2327;
    wire [2:0] _2328;
    wire [3:0] _2329;
    wire _2333;
    wire _2764;
    wire [7:0] _2884;
    wire [7:0] _2885;
    wire [7:0] _2886;
    wire [7:0] _2887;
    wire [7:0] _61;
    wire _3027;
    wire _3023;
    wire _3024;
    wire _3028;
    wire [7:0] _3155;
    wire _3019;
    wire _3020;
    wire _3009;
    wire _3010;
    wire _3021;
    wire [7:0] _3306;
    wire [1:0] _3004;
    wire _3006;
    wire _3002;
    wire _3003;
    wire _3007;
    wire [7:0] _3495;
    wire _3496;
    wire [3:0] _2916;
    wire [2:0] _2911;
    wire [2:0] _2912;
    wire [3:0] _2913;
    wire _2917;
    wire _3525;
    wire [7:0] _3645;
    wire [7:0] _3646;
    wire [7:0] _3647;
    wire [7:0] _3648;
    wire [7:0] _62;
    wire _3788;
    wire _3784;
    wire _3785;
    wire _3789;
    wire [7:0] _3916;
    wire _3780;
    wire _3781;
    wire _3770;
    wire _3771;
    wire _3782;
    wire [7:0] _4067;
    wire [1:0] _3765;
    wire _3767;
    wire _3763;
    wire _3764;
    wire _3768;
    wire [7:0] _4256;
    wire _4257;
    wire [3:0] _3677;
    wire [2:0] _3672;
    wire [2:0] _3673;
    wire [3:0] _3674;
    wire _3678;
    wire _4286;
    wire [7:0] _4406;
    wire [7:0] _4407;
    wire [7:0] _4408;
    wire [7:0] _4409;
    wire [7:0] _63;
    wire _7798;
    wire _7795;
    wire _7796;
    wire _7799;
    wire [7:0] _7923;
    wire _7791;
    wire _7792;
    wire _7788;
    wire _7789;
    wire _7793;
    wire [7:0] _8047;
    wire [1:0] _7783;
    wire _7785;
    wire _7781;
    wire _7782;
    wire _7786;
    wire [7:0] _8177;
    wire _8178;
    wire [3:0] _7778;
    wire [2:0] _7774;
    wire [2:0] _7775;
    wire [3:0] _7776;
    wire _7779;
    wire _8206;
    wire [7:0] _8326;
    wire [3:0] _7750;
    wire [1:0] _7744;
    wire [3:0] _7745;
    wire _7739;
    wire [3:0] _7742;
    wire [5:0] _4415;
    wire [6:0] _4411;
    wire _4412;
    wire _4410;
    wire _4413;
    wire _4414;
    wire [5:0] _4416;
    wire [5:0] _64;
    reg [5:0] cfg_t3_sideset;
    wire [1:0] _7737;
    wire _7738;
    wire [3:0] _7746;
    wire [3:0] _7736;
    wire [3:0] _7747;
    wire _4525;
    wire _4490;
    wire _4489;
    wire _4491;
    wire _4492;
    wire _4481;
    wire _4483;
    wire _4486;
    wire _4478;
    wire _4465;
    wire [5:0] _7720;
    wire [7:0] _4422;
    wire [6:0] _4418;
    wire _4419;
    wire _4417;
    wire _4420;
    wire _4421;
    wire [7:0] _4423;
    wire [7:0] _65;
    reg [7:0] cfg_t3_start;
    wire [1:0] _4543;
    wire [1:0] _4537;
    wire _4536;
    wire [1:0] _4538;
    wire _4533;
    wire [1:0] _4539;
    wire [1:0] _4540;
    wire [1:0] _4541;
    wire [1:0] _4542;
    wire [1:0] _4544;
    wire [1:0] _66;
    wire [1:0] _67;
    reg [1:0] t3_page;
    wire [7:0] _7721;
    wire [7:0] _4550;
    wire [6:0] _4546;
    wire _4547;
    wire _4545;
    wire _4548;
    wire _4549;
    wire [7:0] _4551;
    wire [7:0] _68;
    reg [7:0] cfg_t3_timeout_vector;
    wire _7719;
    wire [7:0] _7722;
    wire [7:0] _7717;
    wire [15:0] _4560;
    wire [15:0] _4561;
    wire [15:0] _4562;
    wire [15:0] _4563;
    wire [15:0] _4565;
    wire [15:0] _69;
    wire [15:0] _70;
    reg [15:0] t3_wait_count;
    wire [6:0] _4567;
    wire _4568;
    wire _4566;
    wire _4569;
    wire _4570;
    wire [15:0] _4571;
    wire [15:0] _71;
    reg [15:0] cfg_t3_timeout;
    wire _4557;
    wire _4554;
    wire _4553;
    wire _4555;
    wire _4556;
    wire _4558;
    wire _4573;
    wire _4575;
    wire _4576;
    wire _4577;
    wire _4579;
    wire _72;
    wire _73;
    reg t3_waiting;
    wire [15:0] _4474;
    wire _4476;
    wire _4467;
    wire _4477;
    wire _4463;
    wire _4461;
    wire _4460;
    wire _4459;
    wire _4458;
    wire _4457;
    wire _4456;
    wire _4455;
    wire _4454;
    wire [2:0] _4453;
    reg _4462;
    wire _4464;
    wire _7712;
    wire _7711;
    wire _7713;
    wire _7714;
    wire _7707;
    wire _7706;
    wire _7704;
    wire _7705;
    wire _7701;
    wire _7702;
    wire _7703;
    wire [15:0] _7686;
    wire _7684;
    wire [15:0] _7687;
    wire _7680;
    wire [15:0] _7681;
    wire _7675;
    wire [15:0] _7676;
    wire [15:0] _7677;
    wire _7671;
    wire [15:0] _7672;
    wire [15:0] _7628;
    wire [15:0] _7627;
    wire [15:0] _7626;
    wire _7623;
    wire [15:0] _7624;
    wire [15:0] _7654;
    wire _7652;
    wire [15:0] _7655;
    wire [1:0] _7645;
    wire _7647;
    wire [15:0] _7648;
    wire _7465;
    wire [1:0] _7466;
    wire [3:0] _7467;
    wire [7:0] _7468;
    wire [15:0] _7469;
    wire [31:0] _7470;
    wire [6:0] _4581;
    wire _4582;
    wire _4580;
    wire _4583;
    wire _4584;
    wire [15:0] _4585;
    wire [15:0] _74;
    reg [15:0] cfg_t3_crc_init_lo;
    wire [6:0] _4587;
    wire _4588;
    wire _4586;
    wire _4589;
    wire _4590;
    wire [15:0] _4591;
    wire [15:0] _75;
    reg [15:0] cfg_t3_crc_init_hi;
    wire [31:0] _4870;
    wire [15:0] _4867;
    wire [31:0] _4868;
    wire [31:0] _4869;
    wire [31:0] _4871;
    wire [31:0] _4872;
    wire _4865;
    wire [31:0] _4873;
    wire _4853;
    wire _4852;
    wire _4851;
    wire _4850;
    wire _4849;
    wire _4848;
    wire _4847;
    wire _4846;
    wire _4845;
    wire _4844;
    wire _4843;
    wire _4842;
    wire _4841;
    wire _4840;
    wire _4839;
    wire _4838;
    wire [4:0] _4836;
    wire [3:0] _4837;
    reg _4854;
    wire [15:0] _4832;
    wire [15:0] _4705;
    wire [31:0] _4706;
    wire [23:0] _4701;
    wire [31:0] _4702;
    wire [27:0] _4697;
    wire [31:0] _4698;
    wire [29:0] _4693;
    wire [31:0] _4694;
    wire [30:0] _4689;
    wire [31:0] _4690;
    wire [31:0] _4687;
    wire _4685;
    wire [31:0] _4691;
    wire _4684;
    wire [31:0] _4695;
    wire _4683;
    wire [31:0] _4699;
    wire _4682;
    wire [31:0] _4703;
    wire [4:0] _4680;
    wire _4681;
    wire [31:0] _4707;
    wire [15:0] _4708;
    wire [15:0] _4678;
    wire [15:0] _4709;
    wire [15:0] _4833;
    wire _4834;
    wire _4648;
    wire _4855;
    wire _4645;
    wire _4856;
    wire [1:0] _4857;
    wire [3:0] _4858;
    wire [7:0] _4859;
    wire [15:0] _4860;
    wire [31:0] _4861;
    wire [6:0] _4593;
    wire _4594;
    wire _4592;
    wire _4595;
    wire _4596;
    wire [15:0] _4597;
    wire [15:0] _76;
    reg [15:0] cfg_t3_crc_poly_lo;
    wire [6:0] _4599;
    wire _4600;
    wire _4598;
    wire _4601;
    wire _4602;
    wire [15:0] _4603;
    wire [15:0] _77;
    reg [15:0] cfg_t3_crc_poly_hi;
    wire [31:0] _4644;
    wire [31:0] _4862;
    wire [30:0] _4642;
    wire [31:0] _4643;
    wire [31:0] _4863;
    wire _4635;
    wire _4633;
    wire _4631;
    wire _4636;
    wire _4619;
    wire _4620;
    wire _4617;
    wire _4622;
    wire _4623;
    wire _4608;
    wire _4624;
    wire _4625;
    wire _4626;
    wire _4627;
    wire _4629;
    wire _78;
    wire _79;
    reg t3_crc_run;
    wire _4630;
    wire _4637;
    wire [31:0] _4864;
    wire [31:0] _4874;
    wire [31:0] _4875;
    wire [31:0] _4876;
    wire [31:0] _4877;
    wire [31:0] _80;
    wire [31:0] _81;
    reg [31:0] t3_crc;
    wire [31:0] _7471;
    wire [15:0] _7472;
    wire [15:0] _7530;
    wire [31:0] _7532;
    wire [23:0] _7526;
    wire [31:0] _7528;
    wire [27:0] _7522;
    wire [31:0] _7524;
    wire [29:0] _7518;
    wire [31:0] _7520;
    wire [30:0] _7514;
    wire [31:0] _7516;
    wire [31:0] _7513;
    wire _7511;
    wire [31:0] _7517;
    wire _7510;
    wire [31:0] _7521;
    wire _7509;
    wire [31:0] _7525;
    wire _7508;
    wire [31:0] _7529;
    wire _7507;
    wire [31:0] _7533;
    wire [15:0] _7534;
    wire [15:0] _7503;
    wire [31:0] _7504;
    wire [23:0] _7499;
    wire [31:0] _7500;
    wire [27:0] _7495;
    wire [31:0] _7496;
    wire [29:0] _7491;
    wire [31:0] _7492;
    wire [30:0] _7487;
    wire [31:0] _7488;
    wire [31:0] _7485;
    wire _7483;
    wire [31:0] _7489;
    wire _7482;
    wire [31:0] _7493;
    wire _7481;
    wire [31:0] _7497;
    wire _7480;
    wire [31:0] _7501;
    wire _7479;
    wire [31:0] _7505;
    wire [15:0] _7506;
    wire _4646;
    wire [15:0] _7535;
    wire [15:0] _7536;
    wire [15:0] _7477;
    wire _7461;
    wire [15:0] _7474;
    wire [15:0] _7475;
    wire _7460;
    wire [15:0] _7476;
    wire _7459;
    wire [15:0] _7478;
    wire _7458;
    wire [15:0] _7537;
    wire _7453;
    wire _7454;
    reg [15:0] t3_tx_mem_3;
    wire _7447;
    wire _7448;
    reg [15:0] t3_tx_mem_2;
    wire _7441;
    wire _7442;
    reg [15:0] t3_tx_mem_1;
    wire [1:0] _4902;
    wire [1:0] _4903;
    wire [1:0] _82;
    reg [1:0] t3_tx_wr;
    wire _7435;
    wire _7436;
    wire _990;
    wire _991;
    reg [15:0] t3_rx_mem_3;
    wire _984;
    wire _985;
    reg [15:0] t3_rx_mem_2;
    wire _978;
    wire _979;
    reg [15:0] t3_rx_mem_1;
    wire [1:0] _4905;
    wire [1:0] _4906;
    wire [1:0] _83;
    reg [1:0] t3_rx_wr;
    wire _972;
    wire _973;
    wire [15:0] _5086;
    wire [31:0] _5088;
    wire [23:0] _5082;
    wire [31:0] _5084;
    wire [27:0] _5078;
    wire [31:0] _5080;
    wire [29:0] _5074;
    wire [31:0] _5076;
    wire [31:0] _5072;
    wire [31:0] _5071;
    wire _5070;
    wire [31:0] _5073;
    wire _5069;
    wire [31:0] _5077;
    wire _5068;
    wire [31:0] _5081;
    wire _5067;
    wire [31:0] _5085;
    wire _5066;
    wire [31:0] _5089;
    wire [15:0] _5090;
    wire [15:0] _5091;
    wire [15:0] _5092;
    wire [15:0] _5062;
    wire [31:0] _5063;
    wire [23:0] _5058;
    wire [31:0] _5059;
    wire [27:0] _5054;
    wire [31:0] _5055;
    wire [29:0] _5050;
    wire [31:0] _5051;
    wire [30:0] _5046;
    wire [31:0] _5047;
    wire [31:0] _5044;
    wire _4984;
    wire [31:0] _5048;
    wire _4983;
    wire [31:0] _5052;
    wire _4982;
    wire [31:0] _5056;
    wire _4981;
    wire [31:0] _5060;
    wire [4:0] _4979;
    wire _4980;
    wire [31:0] _5064;
    wire [15:0] _5065;
    wire [15:0] _5093;
    wire [15:0] _4962;
    wire [31:0] _4964;
    wire [23:0] _4958;
    wire [31:0] _4960;
    wire [27:0] _4954;
    wire [31:0] _4956;
    wire [29:0] _4950;
    wire [31:0] _4952;
    wire _4946;
    wire [31:0] _4949;
    wire _4945;
    wire [31:0] _4953;
    wire _4944;
    wire [31:0] _4957;
    wire _4943;
    wire [31:0] _4961;
    wire _4942;
    wire [31:0] _4965;
    wire [15:0] _4966;
    wire [15:0] _4967;
    wire [15:0] _4968;
    wire [15:0] _4938;
    wire [31:0] _4939;
    wire [23:0] _4934;
    wire [31:0] _4935;
    wire [27:0] _4930;
    wire [31:0] _4931;
    wire [29:0] _4926;
    wire [31:0] _4927;
    wire [30:0] _4922;
    wire [31:0] _4923;
    wire [31:0] _4920;
    wire _4915;
    wire [31:0] _4924;
    wire _4914;
    wire [31:0] _4928;
    wire _4913;
    wire [31:0] _4932;
    wire _4912;
    wire [31:0] _4936;
    wire [4:0] _4910;
    wire _4911;
    wire [31:0] _4940;
    wire [15:0] _4941;
    wire [15:0] _4969;
    wire _4908;
    wire [15:0] _5094;
    wire [15:0] _84;
    reg [15:0] t3_rx_mem_0;
    wire [1:0] _5139;
    wire _5120;
    wire _5121;
    wire _5116;
    wire _5117;
    wire _5111;
    wire _5109;
    wire _5112;
    wire _5113;
    wire [2:0] _5123;
    wire _966;
    wire _5102;
    wire _965;
    wire _5100;
    wire _5098;
    wire _5096;
    wire _5097;
    wire _5099;
    wire _5101;
    wire _5103;
    wire _85;
    wire _967;
    wire [2:0] _5105;
    wire [2:0] _5106;
    wire [2:0] _5124;
    wire [2:0] _86;
    reg [2:0] t3_rx_level;
    wire _5135;
    wire _5136;
    wire _5132;
    wire [6:0] _5128;
    wire _5129;
    wire _5125;
    wire _5126;
    wire _5127;
    wire _5130;
    wire _5133;
    wire _5137;
    wire _87;
    wire _5114;
    wire _5118;
    wire _5122;
    wire [1:0] _5140;
    wire [1:0] _88;
    reg [1:0] t3_rx_rd;
    reg [15:0] _993;
    wire _769;
    wire _770;
    reg [15:0] t2_rx_mem_3;
    wire _763;
    wire _764;
    reg [15:0] t2_rx_mem_2;
    wire _757;
    wire _758;
    reg [15:0] t2_rx_mem_1;
    wire [1:0] _5142;
    wire [1:0] _5143;
    wire [1:0] _89;
    reg [1:0] t2_rx_wr;
    wire _751;
    wire _752;
    wire [15:0] _5437;
    wire [31:0] _5439;
    wire [23:0] _5433;
    wire [31:0] _5435;
    wire [27:0] _5429;
    wire [31:0] _5431;
    wire [29:0] _5425;
    wire [31:0] _5427;
    wire _5421;
    wire [31:0] _5424;
    wire _5420;
    wire [31:0] _5428;
    wire _5419;
    wire [31:0] _5432;
    wire _5418;
    wire [31:0] _5436;
    wire _5417;
    wire [31:0] _5440;
    wire [15:0] _5441;
    wire [15:0] _5442;
    wire [15:0] _5443;
    wire [15:0] _5413;
    wire [31:0] _5414;
    wire [23:0] _5409;
    wire [31:0] _5410;
    wire [27:0] _5405;
    wire [31:0] _5406;
    wire [29:0] _5401;
    wire [31:0] _5402;
    wire [30:0] _5397;
    wire [31:0] _5398;
    wire [31:0] _5395;
    wire _5219;
    wire [31:0] _5399;
    wire _5218;
    wire [31:0] _5403;
    wire _5217;
    wire [31:0] _5407;
    wire _5216;
    wire [31:0] _5411;
    wire [4:0] _5214;
    wire _5215;
    wire [31:0] _5415;
    wire [15:0] _5416;
    wire [15:0] _5444;
    wire [15:0] _5197;
    wire [31:0] _5199;
    wire [23:0] _5193;
    wire [31:0] _5195;
    wire [27:0] _5189;
    wire [31:0] _5191;
    wire [29:0] _5185;
    wire [31:0] _5187;
    wire _5181;
    wire [31:0] _5184;
    wire _5180;
    wire [31:0] _5188;
    wire _5179;
    wire [31:0] _5192;
    wire _5178;
    wire [31:0] _5196;
    wire _5177;
    wire [31:0] _5200;
    wire [15:0] _5201;
    wire [15:0] _5202;
    wire [15:0] _5203;
    wire [15:0] _5173;
    wire [31:0] _5174;
    wire [23:0] _5169;
    wire [31:0] _5170;
    wire [27:0] _5165;
    wire [31:0] _5166;
    wire [29:0] _5161;
    wire [31:0] _5162;
    wire [30:0] _5157;
    wire [31:0] _5158;
    wire [31:0] _5155;
    wire _5153;
    wire [31:0] _5159;
    wire _5152;
    wire [31:0] _5163;
    wire _5151;
    wire [31:0] _5167;
    wire _5150;
    wire [31:0] _5171;
    wire [4:0] _5148;
    wire _5149;
    wire [31:0] _5175;
    wire [15:0] _5176;
    wire [15:0] _5204;
    wire _5145;
    wire [15:0] _5445;
    wire [15:0] _90;
    reg [15:0] t2_rx_mem_0;
    wire [1:0] _6075;
    wire _6056;
    wire _6057;
    wire _6052;
    wire _6053;
    wire _6047;
    wire _6045;
    wire _6048;
    wire _6049;
    wire [2:0] _6059;
    wire _745;
    wire _6038;
    wire _6036;
    wire _6034;
    wire _6032;
    wire [3:0] _6008;
    wire [1:0] _6002;
    wire [3:0] _6003;
    wire _5997;
    wire [3:0] _6000;
    wire [5:0] _5451;
    wire _5448;
    wire _5446;
    wire _5449;
    wire _5450;
    wire [5:0] _5452;
    wire [5:0] _91;
    reg [5:0] cfg_t2_sideset;
    wire [1:0] _3676;
    wire _5996;
    wire [3:0] _6004;
    wire [3:0] _4265;
    wire [3:0] _6005;
    wire _3758;
    wire _744;
    wire _3723;
    wire _3722;
    wire _3724;
    wire _3725;
    wire _3714;
    wire _3716;
    wire _3719;
    wire _3711;
    wire _3698;
    wire [5:0] _5977;
    wire [7:0] _5458;
    wire _5455;
    wire _5453;
    wire _5456;
    wire _5457;
    wire [7:0] _5459;
    wire [7:0] _92;
    reg [7:0] cfg_t2_start;
    wire [1:0] _5473;
    wire [1:0] _5467;
    wire _5466;
    wire [1:0] _5468;
    wire _5464;
    wire [1:0] _5469;
    wire [1:0] _5470;
    wire [1:0] _5471;
    wire [1:0] _5472;
    wire [1:0] _5474;
    wire [1:0] _93;
    wire [1:0] _94;
    reg [1:0] t2_page;
    wire [7:0] _5978;
    wire [7:0] _5480;
    wire _5477;
    wire _5475;
    wire _5478;
    wire _5479;
    wire [7:0] _5481;
    wire [7:0] _95;
    reg [7:0] cfg_t2_timeout_vector;
    wire _5976;
    wire [7:0] _5979;
    wire [7:0] _5974;
    wire [15:0] _5490;
    wire [15:0] _5491;
    wire [15:0] _5492;
    wire [15:0] _5493;
    wire [15:0] _5495;
    wire [15:0] _96;
    wire [15:0] _97;
    reg [15:0] t2_wait_count;
    wire _5498;
    wire _5496;
    wire _5499;
    wire _5500;
    wire [15:0] _5501;
    wire [15:0] _98;
    reg [15:0] cfg_t2_timeout;
    wire _5487;
    wire _5484;
    wire _5483;
    wire _5485;
    wire _5486;
    wire _5488;
    wire _5503;
    wire _5505;
    wire _5506;
    wire _5507;
    wire _5509;
    wire _99;
    wire _100;
    reg t2_waiting;
    wire [15:0] _3707;
    wire _3709;
    wire _3700;
    wire _3710;
    wire _3696;
    wire _3694;
    wire _3693;
    wire _3692;
    wire _3691;
    wire _3690;
    wire _3689;
    wire _3688;
    wire _3687;
    wire [2:0] _3686;
    reg _3695;
    wire _3697;
    wire _5969;
    wire _5968;
    wire _5970;
    wire _5971;
    wire _5964;
    wire _5963;
    wire _5961;
    wire _5962;
    wire _5958;
    wire _5959;
    wire _5960;
    wire [15:0] _5943;
    wire _5941;
    wire [15:0] _5944;
    wire _5937;
    wire [15:0] _5938;
    wire _5932;
    wire [15:0] _5933;
    wire [15:0] _5934;
    wire _5928;
    wire [15:0] _5929;
    wire [15:0] _5888;
    wire [15:0] _5887;
    wire [15:0] _5886;
    wire _5883;
    wire [15:0] _5884;
    wire [15:0] _5911;
    wire _5909;
    wire [15:0] _5912;
    wire [1:0] _5902;
    wire _5904;
    wire [15:0] _5905;
    wire _3942;
    wire [1:0] _3943;
    wire [3:0] _3944;
    wire [7:0] _3945;
    wire [15:0] _3946;
    wire [31:0] _3947;
    wire _5512;
    wire _5510;
    wire _5513;
    wire _5514;
    wire [15:0] _5515;
    wire [15:0] _101;
    reg [15:0] cfg_t2_crc_init_lo;
    wire _5518;
    wire _5516;
    wire _5519;
    wire _5520;
    wire [15:0] _5521;
    wire [15:0] _102;
    reg [15:0] cfg_t2_crc_init_hi;
    wire [31:0] _5605;
    wire [15:0] _5602;
    wire [31:0] _5603;
    wire [31:0] _5604;
    wire [31:0] _5606;
    wire [31:0] _5607;
    wire _5600;
    wire [31:0] _5608;
    wire _5588;
    wire _5587;
    wire _5586;
    wire _5585;
    wire _5584;
    wire _5583;
    wire _5582;
    wire _5581;
    wire _5580;
    wire _5579;
    wire _5578;
    wire _5577;
    wire _5576;
    wire _5575;
    wire _5574;
    wire _5573;
    wire [4:0] _5571;
    wire [3:0] _5572;
    reg _5589;
    wire [15:0] _5567;
    wire [15:0] _4128;
    wire [31:0] _4129;
    wire [23:0] _4124;
    wire [31:0] _4125;
    wire [27:0] _4120;
    wire [31:0] _4121;
    wire [29:0] _4116;
    wire [31:0] _4117;
    wire [30:0] _4112;
    wire [31:0] _4113;
    wire [31:0] _4110;
    wire _4108;
    wire [31:0] _4114;
    wire _4107;
    wire [31:0] _4118;
    wire _4106;
    wire [31:0] _4122;
    wire _4105;
    wire [31:0] _4126;
    wire [4:0] _4103;
    wire _4104;
    wire [31:0] _4130;
    wire [15:0] _4131;
    wire [15:0] _4101;
    wire [15:0] _4132;
    wire [15:0] _5568;
    wire _5569;
    wire _5566;
    wire _5590;
    wire _5565;
    wire _5591;
    wire [1:0] _5592;
    wire [3:0] _5593;
    wire [7:0] _5594;
    wire [15:0] _5595;
    wire [31:0] _5596;
    wire _5524;
    wire _5522;
    wire _5525;
    wire _5526;
    wire [15:0] _5527;
    wire [15:0] _103;
    reg [15:0] cfg_t2_crc_poly_lo;
    wire _5530;
    wire _5528;
    wire _5531;
    wire _5532;
    wire [15:0] _5533;
    wire [15:0] _104;
    reg [15:0] cfg_t2_crc_poly_hi;
    wire [31:0] _5564;
    wire [31:0] _5597;
    wire [30:0] _5562;
    wire [31:0] _5563;
    wire [31:0] _5598;
    wire _5558;
    wire _5556;
    wire _5554;
    wire _5559;
    wire _5542;
    wire _5543;
    wire _5540;
    wire _5545;
    wire _5546;
    wire _5538;
    wire _5547;
    wire _5548;
    wire _5549;
    wire _5550;
    wire _5552;
    wire _105;
    wire _106;
    reg t2_crc_run;
    wire _5553;
    wire _5560;
    wire [31:0] _5599;
    wire [31:0] _5609;
    wire [31:0] _5610;
    wire [31:0] _5611;
    wire [31:0] _5612;
    wire [31:0] _107;
    wire [31:0] _108;
    reg [31:0] t2_crc;
    wire [31:0] _3948;
    wire [15:0] _3949;
    wire [15:0] _5790;
    wire [31:0] _5792;
    wire [23:0] _5786;
    wire [31:0] _5788;
    wire [27:0] _5782;
    wire [31:0] _5784;
    wire [29:0] _5778;
    wire [31:0] _5780;
    wire [30:0] _5774;
    wire [31:0] _5776;
    wire [31:0] _5773;
    wire _5771;
    wire [31:0] _5777;
    wire _5770;
    wire [31:0] _5781;
    wire _5769;
    wire [31:0] _5785;
    wire _5768;
    wire [31:0] _5789;
    wire _5767;
    wire [31:0] _5793;
    wire [15:0] _5794;
    wire [15:0] _5763;
    wire [31:0] _5764;
    wire [23:0] _5759;
    wire [31:0] _5760;
    wire [27:0] _5755;
    wire [31:0] _5756;
    wire [29:0] _5751;
    wire [31:0] _5752;
    wire [30:0] _5747;
    wire [31:0] _5748;
    wire [31:0] _5745;
    wire _5743;
    wire [31:0] _5749;
    wire _5742;
    wire [31:0] _5753;
    wire _5741;
    wire [31:0] _5757;
    wire _5740;
    wire [31:0] _5761;
    wire _5739;
    wire [31:0] _5765;
    wire [15:0] _5766;
    wire _4074;
    wire [15:0] _5795;
    wire [15:0] _5796;
    wire [15:0] _5737;
    wire _5733;
    wire [15:0] _5734;
    wire [15:0] _5735;
    wire _5732;
    wire [15:0] _5736;
    wire _5731;
    wire [15:0] _5738;
    wire _5730;
    wire [15:0] _5797;
    wire _5725;
    wire _5726;
    reg [15:0] t2_tx_mem_3;
    wire _5719;
    wire _5720;
    reg [15:0] t2_tx_mem_2;
    wire _5713;
    wire _5714;
    reg [15:0] t2_tx_mem_1;
    wire [1:0] _5637;
    wire [1:0] _5638;
    wire [1:0] _109;
    reg [1:0] t2_tx_wr;
    wire _5707;
    wire _5708;
    wire [15:0] _5703;
    reg [15:0] t2_tx_mem_0;
    wire [1:0] _5645;
    wire [1:0] _5646;
    wire [1:0] _110;
    reg [1:0] t2_tx_rd;
    reg [15:0] _5728;
    wire _5639;
    wire _5651;
    wire _5648;
    wire _5649;
    wire _5650;
    wire _5652;
    wire _5670;
    wire _5673;
    wire _111;
    wire _5640;
    wire [2:0] _5678;
    wire _5630;
    wire _5631;
    wire _5624;
    wire _5622;
    wire _5625;
    wire _5626;
    wire _5618;
    wire _5616;
    wire _5619;
    wire _5620;
    wire _5627;
    wire _5614;
    wire _5615;
    wire _5628;
    wire _5632;
    wire [2:0] _5675;
    wire [2:0] _5676;
    wire [2:0] _5679;
    wire [2:0] _112;
    reg [2:0] t2_tx_level;
    wire _3718;
    wire _5668;
    wire [4:0] _5662;
    wire [5:0] _5659;
    wire [5:0] _5658;
    wire [5:0] _5660;
    wire _5661;
    wire [4:0] _5664;
    wire _5665;
    wire _5666;
    wire _5654;
    wire _5655;
    wire _5656;
    wire _5667;
    wire _5669;
    wire [4:0] _5697;
    wire [4:0] _5694;
    wire _5688;
    wire [4:0] _5690;
    wire [4:0] _5691;
    wire _5686;
    wire [4:0] _5692;
    wire _5685;
    wire [4:0] _5695;
    wire _5683;
    wire [4:0] _5698;
    wire [4:0] _5681;
    wire [4:0] _5699;
    wire [4:0] _5700;
    wire [4:0] _5701;
    wire [4:0] _5702;
    wire [4:0] _113;
    wire [4:0] _114;
    reg [4:0] t2_osr_count;
    wire _3734;
    wire _3735;
    wire _3729;
    wire _3728;
    wire _3730;
    wire _3736;
    wire _5671;
    wire _5672;
    wire [15:0] _5729;
    wire [15:0] _5798;
    wire [15:0] _5799;
    wire [15:0] _5800;
    wire [15:0] _5802;
    wire [15:0] _115;
    wire [15:0] _116;
    reg [15:0] t2_osr;
    wire [15:0] _4095;
    wire [31:0] _4097;
    wire [23:0] _4091;
    wire [31:0] _4093;
    wire [27:0] _4087;
    wire [31:0] _4089;
    wire [29:0] _4083;
    wire [31:0] _4085;
    wire _4079;
    wire [31:0] _4082;
    wire _4078;
    wire [31:0] _4086;
    wire _4077;
    wire [31:0] _4090;
    wire _4076;
    wire [31:0] _4094;
    wire _4075;
    wire [31:0] _4098;
    wire [15:0] _4099;
    wire [15:0] _4100;
    wire [15:0] _5392;
    wire [15:0] _5387;
    wire [31:0] _5389;
    wire [23:0] _5383;
    wire [31:0] _5385;
    wire [27:0] _5379;
    wire [31:0] _5381;
    wire [29:0] _5375;
    wire [31:0] _5377;
    wire [30:0] _5371;
    wire [31:0] _5373;
    wire [31:0] _5370;
    wire _5368;
    wire [31:0] _5374;
    wire _5367;
    wire [31:0] _5378;
    wire _5366;
    wire [31:0] _5382;
    wire _5365;
    wire [31:0] _5386;
    wire _5364;
    wire [31:0] _5390;
    wire [15:0] _5391;
    wire [15:0] _5393;
    wire [15:0] _5360;
    wire [31:0] _5361;
    wire [23:0] _5356;
    wire [31:0] _5357;
    wire [27:0] _5352;
    wire [31:0] _5353;
    wire [29:0] _5348;
    wire [31:0] _5349;
    wire [30:0] _5344;
    wire [31:0] _5345;
    wire _5336;
    wire _5333;
    wire _5332;
    wire _5331;
    wire _5330;
    wire _5329;
    wire _5328;
    wire _5327;
    wire _5326;
    reg _5334;
    wire _5337;
    wire _5324;
    wire _5321;
    wire _5320;
    wire _5319;
    wire _5318;
    wire _5317;
    wire _5316;
    wire _5315;
    wire _5314;
    wire [2:0] _5313;
    reg _5322;
    wire _5325;
    wire [4:0] _5309;
    wire _5310;
    wire _5307;
    wire _5306;
    wire _5305;
    wire _5304;
    wire _5303;
    wire _5302;
    wire _5301;
    wire _5300;
    wire [2:0] _5299;
    reg _5308;
    wire _5311;
    wire [4:0] _5295;
    wire _5296;
    wire _5293;
    wire _5292;
    wire _5291;
    wire _5290;
    wire _5289;
    wire _5288;
    wire _5287;
    wire _5286;
    wire [2:0] _5285;
    reg _5294;
    wire _5297;
    wire [4:0] _5281;
    wire _5282;
    wire _5279;
    wire _5278;
    wire _5277;
    wire _5276;
    wire _5275;
    wire _5274;
    wire _5273;
    wire _5272;
    wire [2:0] _5271;
    reg _5280;
    wire _5283;
    wire [4:0] _5267;
    wire _5268;
    wire _5265;
    wire _5264;
    wire _5263;
    wire _5262;
    wire _5261;
    wire _5260;
    wire _5259;
    wire _5258;
    wire [2:0] _5257;
    reg _5266;
    wire _5269;
    wire [4:0] _5253;
    wire _5254;
    wire _5251;
    wire _5250;
    wire _5249;
    wire _5248;
    wire _5247;
    wire _5246;
    wire _5245;
    wire _5244;
    wire [2:0] _5243;
    reg _5252;
    wire _5255;
    wire [4:0] _5239;
    wire _5240;
    wire _5237;
    wire _5236;
    wire _5235;
    wire _5234;
    wire _5233;
    wire _5232;
    wire _5231;
    wire _5230;
    wire [2:0] _5808;
    wire [6:0] _5804;
    wire _5805;
    wire _5803;
    wire _5806;
    wire _5807;
    wire [2:0] _5809;
    wire [2:0] _117;
    reg [2:0] cfg_t2_in_base;
    wire [2:0] _5229;
    reg _5238;
    wire _5241;
    wire [7:0] _5338;
    wire [15:0] _5339;
    wire [1:0] _5226;
    reg [15:0] _5341;
    wire [31:0] _5342;
    wire _5225;
    wire [31:0] _5346;
    wire _5224;
    wire [31:0] _5350;
    wire _5223;
    wire [31:0] _5354;
    wire _5222;
    wire [31:0] _5358;
    wire _5221;
    wire [31:0] _5362;
    wire [15:0] _5363;
    wire _5146;
    wire [15:0] _5394;
    wire [4:0] _673;
    wire [4:0] _5815;
    wire [6:0] _5811;
    wire _5812;
    wire _5810;
    wire _5813;
    wire _5814;
    wire [4:0] _5816;
    wire [4:0] _118;
    reg [4:0] cfg_t2_threshold;
    wire [5:0] _3754;
    wire [5:0] _3752;
    wire [4:0] _5211;
    wire [4:0] _3749;
    wire [3:0] _3746;
    wire _3748;
    wire [4:0] _3751;
    wire [5:0] _5208;
    wire [5:0] _5207;
    wire [5:0] _5209;
    wire _5210;
    wire [4:0] _5213;
    wire [4:0] _5831;
    wire [4:0] _5828;
    wire _5822;
    wire [4:0] _5824;
    wire [4:0] _5825;
    wire _5820;
    wire [4:0] _5826;
    wire _5819;
    wire [4:0] _5829;
    wire _5818;
    wire [4:0] _5832;
    wire [4:0] _5833;
    wire [4:0] _5834;
    wire [4:0] _5835;
    wire [4:0] _5837;
    wire [4:0] _119;
    wire [4:0] _120;
    reg [4:0] t2_isr_count;
    wire [5:0] _3745;
    wire [5:0] _3753;
    wire _3755;
    wire _3756;
    wire [5:0] _5843;
    wire [6:0] _5839;
    wire _5840;
    wire _5838;
    wire _5841;
    wire _5842;
    wire [5:0] _5844;
    wire [5:0] _121;
    reg [5:0] cfg_t2_shift;
    wire _3740;
    wire _3739;
    wire _3741;
    wire _3757;
    wire [15:0] _5856;
    wire _3715;
    wire [15:0] _5853;
    wire _5848;
    wire [15:0] _5849;
    wire [15:0] _5850;
    wire _5847;
    wire [15:0] _5851;
    wire _5846;
    wire [15:0] _5854;
    wire _5845;
    wire [15:0] _5857;
    wire [15:0] _5858;
    wire [15:0] _5859;
    wire [15:0] _5860;
    wire [15:0] _5862;
    wire [15:0] _122;
    wire [15:0] _123;
    reg [15:0] t2_isr;
    wire [15:0] _3931;
    reg [15:0] _3950;
    wire _5898;
    wire [15:0] _5899;
    wire [2:0] _3775;
    wire _3777;
    wire [2:0] _3772;
    wire _3774;
    wire _3778;
    wire [15:0] _5900;
    wire [4:0] _3798;
    wire [15:0] _3799;
    wire [1:0] _3786;
    wire _5894;
    wire [15:0] _5895;
    wire [15:0] _5890;
    wire [15:0] _5891;
    wire _5869;
    wire [15:0] _5892;
    wire _5867;
    wire [15:0] _5896;
    wire _5866;
    wire [15:0] _5901;
    wire _5865;
    wire [15:0] _5906;
    wire _5864;
    wire [15:0] _5913;
    wire [15:0] _5914;
    wire [15:0] _5915;
    wire [15:0] _5916;
    wire [15:0] _5918;
    wire [15:0] _124;
    wire [15:0] _125;
    reg [15:0] t2_y;
    wire [15:0] _5882;
    wire [15:0] _5885;
    wire [2:0] _5880;
    wire [1:0] _5881;
    reg [15:0] _5889;
    wire _5878;
    wire [15:0] _5924;
    wire _5875;
    wire _5876;
    wire [2:0] _5870;
    wire _5872;
    wire _5873;
    wire _5877;
    wire [15:0] _5925;
    wire _5923;
    wire [15:0] _5926;
    wire _5922;
    wire [15:0] _5930;
    wire _5921;
    wire [15:0] _5935;
    wire _5920;
    wire [15:0] _5939;
    wire _5919;
    wire [15:0] _5945;
    wire [15:0] _5946;
    wire [15:0] _5947;
    wire [15:0] _5948;
    wire [15:0] _5950;
    wire [15:0] _126;
    wire [15:0] _127;
    reg [15:0] t2_x;
    wire _5954;
    wire _5955;
    wire _5956;
    wire [2:0] _5907;
    reg _5965;
    wire _5952;
    wire _5966;
    wire _5972;
    wire [7:0] _5980;
    reg [7:0] t2_pc;
    wire [7:0] _5981;
    wire [7:0] _5982;
    wire [7:0] _5983;
    wire [7:0] _5984;
    wire [7:0] _128;
    wire [7:0] _129;
    wire [7:0] _5989;
    wire _5985;
    wire [15:0] _5995;
    wire [15:0] _130;
    wire [2:0] _3683;
    wire _3685;
    wire _3699;
    wire _3712;
    wire _3720;
    wire _3726;
    wire _3737;
    wire _3759;
    wire _3760;
    wire _3761;
    wire [3:0] _6006;
    wire _3669;
    wire _3670;
    wire [3:0] _6009;
    wire _3664;
    wire [3:0] _6010;
    wire _3658;
    wire [3:0] _6012;
    wire [3:0] _131;
    wire [3:0] _132;
    reg [3:0] t2_delay_left;
    wire _3681;
    wire [15:0] _6025;
    wire _2072;
    wire [6:0] _6014;
    wire _6015;
    wire _6013;
    wire _6016;
    wire _6017;
    wire [15:0] _6018;
    wire [15:0] _133;
    reg [15:0] cfg_t2_clkdiv;
    wire _6023;
    wire [15:0] _6027;
    wire [15:0] _6021;
    wire [15:0] _6028;
    wire _6019;
    wire [15:0] _6030;
    wire [15:0] _134;
    reg [15:0] t2_div_count;
    wire _3663;
    wire _3651;
    wire _3650;
    wire _3652;
    reg t2_loaded;
    wire _3656;
    wire _3649;
    wire _3657;
    wire _3679;
    wire _3682;
    wire _6033;
    wire _6035;
    wire _6037;
    wire _6039;
    wire _135;
    wire _746;
    wire [2:0] _6041;
    wire [2:0] _6042;
    wire [2:0] _6060;
    wire [2:0] _136;
    reg [2:0] t2_rx_level;
    wire _6071;
    wire _6072;
    wire _6068;
    wire [6:0] _6064;
    wire _6065;
    wire _6061;
    wire _6062;
    wire _6063;
    wire _6066;
    wire _6069;
    wire _6073;
    wire _137;
    wire _6050;
    wire _6054;
    wire _6058;
    wire [1:0] _6076;
    wire [1:0] _138;
    reg [1:0] t2_rx_rd;
    reg [15:0] _772;
    wire _947;
    wire _948;
    reg [15:0] t1_rx_mem_3;
    wire _941;
    wire _942;
    reg [15:0] t1_rx_mem_2;
    wire _935;
    wire _936;
    reg [15:0] t1_rx_mem_1;
    wire [1:0] _6078;
    wire [1:0] _6079;
    wire [1:0] _139;
    reg [1:0] t1_rx_wr;
    wire _929;
    wire _930;
    wire [15:0] _6373;
    wire [31:0] _6375;
    wire [23:0] _6369;
    wire [31:0] _6371;
    wire [27:0] _6365;
    wire [31:0] _6367;
    wire [29:0] _6361;
    wire [31:0] _6363;
    wire _6357;
    wire [31:0] _6360;
    wire _6356;
    wire [31:0] _6364;
    wire _6355;
    wire [31:0] _6368;
    wire _6354;
    wire [31:0] _6372;
    wire _6353;
    wire [31:0] _6376;
    wire [15:0] _6377;
    wire [15:0] _6378;
    wire [15:0] _6379;
    wire [15:0] _6349;
    wire [31:0] _6350;
    wire [23:0] _6345;
    wire [31:0] _6346;
    wire [27:0] _6341;
    wire [31:0] _6342;
    wire [29:0] _6337;
    wire [31:0] _6338;
    wire [30:0] _6333;
    wire [31:0] _6334;
    wire [31:0] _6331;
    wire _6155;
    wire [31:0] _6335;
    wire _6154;
    wire [31:0] _6339;
    wire _6153;
    wire [31:0] _6343;
    wire _6152;
    wire [31:0] _6347;
    wire [4:0] _6150;
    wire _6151;
    wire [31:0] _6351;
    wire [15:0] _6352;
    wire [15:0] _6380;
    wire [15:0] _6133;
    wire [31:0] _6135;
    wire [23:0] _6129;
    wire [31:0] _6131;
    wire [27:0] _6125;
    wire [31:0] _6127;
    wire [29:0] _6121;
    wire [31:0] _6123;
    wire _6117;
    wire [31:0] _6120;
    wire _6116;
    wire [31:0] _6124;
    wire _6115;
    wire [31:0] _6128;
    wire _6114;
    wire [31:0] _6132;
    wire _6113;
    wire [31:0] _6136;
    wire [15:0] _6137;
    wire [15:0] _6138;
    wire [15:0] _6139;
    wire [15:0] _6109;
    wire [31:0] _6110;
    wire [23:0] _6105;
    wire [31:0] _6106;
    wire [27:0] _6101;
    wire [31:0] _6102;
    wire [29:0] _6097;
    wire [31:0] _6098;
    wire [30:0] _6093;
    wire [31:0] _6094;
    wire [31:0] _6091;
    wire _6089;
    wire [31:0] _6095;
    wire _6088;
    wire [31:0] _6099;
    wire _6087;
    wire [31:0] _6103;
    wire _6086;
    wire [31:0] _6107;
    wire [4:0] _6084;
    wire _6085;
    wire [31:0] _6111;
    wire [15:0] _6112;
    wire [15:0] _6140;
    wire _6081;
    wire [15:0] _6381;
    wire [15:0] _140;
    reg [15:0] t1_rx_mem_0;
    wire [1:0] _6398;
    wire [1:0] _6399;
    wire [1:0] _141;
    reg [1:0] t1_rx_rd;
    reg [15:0] _950;
    wire _726;
    wire _727;
    reg [15:0] t0_rx_mem_3;
    wire _720;
    wire _721;
    reg [15:0] t0_rx_mem_2;
    wire _714;
    wire _715;
    reg [15:0] t0_rx_mem_1;
    wire [1:0] _6401;
    wire [1:0] _6402;
    wire [1:0] _142;
    reg [1:0] t0_rx_wr;
    wire _708;
    wire _709;
    wire [15:0] _6639;
    wire [31:0] _6641;
    wire [23:0] _6635;
    wire [31:0] _6637;
    wire [27:0] _6631;
    wire [31:0] _6633;
    wire [29:0] _6627;
    wire [31:0] _6629;
    wire _6623;
    wire [31:0] _6626;
    wire _6622;
    wire [31:0] _6630;
    wire _6621;
    wire [31:0] _6634;
    wire _6620;
    wire [31:0] _6638;
    wire _6619;
    wire [31:0] _6642;
    wire [15:0] _6643;
    wire [15:0] _6644;
    wire [15:0] _6645;
    wire [15:0] _6615;
    wire [31:0] _6616;
    wire [23:0] _6611;
    wire [31:0] _6612;
    wire [27:0] _6607;
    wire [31:0] _6608;
    wire [29:0] _6603;
    wire [31:0] _6604;
    wire [30:0] _6599;
    wire [31:0] _6600;
    wire [31:0] _6597;
    wire _6595;
    wire [31:0] _6601;
    wire _6594;
    wire [31:0] _6605;
    wire _6593;
    wire [31:0] _6609;
    wire _6592;
    wire [31:0] _6613;
    wire [4:0] _6590;
    wire _6591;
    wire [31:0] _6617;
    wire [15:0] _6618;
    wire [15:0] _6646;
    wire [15:0] _6581;
    wire [31:0] _6583;
    wire [23:0] _6577;
    wire [31:0] _6579;
    wire [27:0] _6573;
    wire [31:0] _6575;
    wire [29:0] _6569;
    wire [31:0] _6571;
    wire _6565;
    wire [31:0] _6568;
    wire _6564;
    wire [31:0] _6572;
    wire _6563;
    wire [31:0] _6576;
    wire _6562;
    wire [31:0] _6580;
    wire _6561;
    wire [31:0] _6584;
    wire [15:0] _6585;
    wire [15:0] _6586;
    wire [15:0] _6587;
    wire [15:0] _6557;
    wire [31:0] _6558;
    wire [23:0] _6553;
    wire [31:0] _6554;
    wire [27:0] _6549;
    wire [31:0] _6550;
    wire [29:0] _6545;
    wire [31:0] _6546;
    wire [30:0] _6541;
    wire [31:0] _6542;
    wire [15:0] _1589;
    wire [31:0] _1591;
    wire [23:0] _1585;
    wire [31:0] _1587;
    wire [27:0] _1581;
    wire [31:0] _1583;
    wire [29:0] _1577;
    wire [31:0] _1579;
    wire _1573;
    wire [31:0] _1576;
    wire _1572;
    wire [31:0] _1580;
    wire _1571;
    wire [31:0] _1584;
    wire _1570;
    wire [31:0] _1588;
    wire _1569;
    wire [31:0] _1592;
    wire [15:0] _1593;
    wire [15:0] _1594;
    wire [15:0] _6477;
    wire [15:0] _6472;
    wire [31:0] _6474;
    wire [23:0] _6468;
    wire [31:0] _6470;
    wire [27:0] _6464;
    wire [31:0] _6466;
    wire [29:0] _6460;
    wire [31:0] _6462;
    wire [30:0] _6456;
    wire [31:0] _6458;
    wire [31:0] _6455;
    wire _6453;
    wire [31:0] _6459;
    wire _6452;
    wire [31:0] _6463;
    wire _6451;
    wire [31:0] _6467;
    wire _6450;
    wire [31:0] _6471;
    wire _6449;
    wire [31:0] _6475;
    wire [15:0] _6476;
    wire [15:0] _6478;
    wire [15:0] _6445;
    wire [31:0] _6446;
    wire [23:0] _6441;
    wire [31:0] _6442;
    wire [27:0] _6437;
    wire [31:0] _6438;
    wire [29:0] _6433;
    wire [31:0] _6434;
    wire [30:0] _6429;
    wire [31:0] _6430;
    wire _1737;
    wire _1734;
    wire _1733;
    wire _1732;
    wire _1731;
    wire _1730;
    wire _1729;
    wire _1728;
    wire _1727;
    reg _1735;
    wire _1738;
    wire _1725;
    wire _1722;
    wire _1721;
    wire _1720;
    wire _1719;
    wire _1718;
    wire _1717;
    wire _1716;
    wire _1715;
    wire [2:0] _1714;
    reg _1723;
    wire _1726;
    wire _1711;
    wire _1708;
    wire _1707;
    wire _1706;
    wire _1705;
    wire _1704;
    wire _1703;
    wire _1702;
    wire _1701;
    wire [2:0] _1700;
    reg _1709;
    wire _1712;
    wire _1697;
    wire _1694;
    wire _1693;
    wire _1692;
    wire _1691;
    wire _1690;
    wire _1689;
    wire _1688;
    wire _1687;
    wire [2:0] _1686;
    reg _1695;
    wire _1698;
    wire _1683;
    wire _1680;
    wire _1679;
    wire _1678;
    wire _1677;
    wire _1676;
    wire _1675;
    wire _1674;
    wire _1673;
    wire [2:0] _1672;
    reg _1681;
    wire _1684;
    wire _1669;
    wire _1666;
    wire _1665;
    wire _1664;
    wire _1663;
    wire _1662;
    wire _1661;
    wire _1660;
    wire _1659;
    wire [2:0] _1658;
    reg _1667;
    wire _1670;
    wire _1655;
    wire _1652;
    wire _1651;
    wire _1650;
    wire _1649;
    wire _1648;
    wire _1647;
    wire _1646;
    wire _1645;
    wire [2:0] _1644;
    reg _1653;
    wire _1656;
    wire _1641;
    wire _1638;
    wire _1637;
    wire _1636;
    wire _1635;
    wire _1634;
    wire _1633;
    wire _1632;
    wire _1631;
    wire [2:0] _6408;
    wire _6405;
    wire _6403;
    wire _6406;
    wire _6407;
    wire [2:0] _6409;
    wire [2:0] _143;
    reg [2:0] cfg_t0_in_base;
    wire [2:0] _1630;
    reg _1639;
    wire _1642;
    wire [7:0] _1739;
    wire [15:0] _1740;
    wire [1:0] _1627;
    reg [15:0] _1748;
    wire [31:0] _6427;
    wire _6426;
    wire [31:0] _6431;
    wire _6425;
    wire [31:0] _6435;
    wire _6424;
    wire [31:0] _6439;
    wire _6423;
    wire [31:0] _6443;
    wire _6422;
    wire [31:0] _6447;
    wire [15:0] _6448;
    wire [15:0] _6479;
    wire [15:0] _6481;
    wire [15:0] _6420;
    wire _6415;
    wire [15:0] _6416;
    wire [15:0] _6417;
    wire _6413;
    wire [15:0] _6418;
    wire _6412;
    wire [15:0] _6421;
    wire _6411;
    wire [15:0] _6482;
    wire [15:0] _6483;
    wire [15:0] _6484;
    wire [15:0] _6485;
    wire [15:0] _6487;
    wire [15:0] _144;
    wire [15:0] _145;
    reg [15:0] t0_isr;
    wire [31:0] _6539;
    wire _6537;
    wire [31:0] _6543;
    wire _6536;
    wire [31:0] _6547;
    wire _6535;
    wire [31:0] _6551;
    wire _6534;
    wire [31:0] _6555;
    wire [4:0] _6511;
    wire [5:0] _6508;
    wire [5:0] _6507;
    wire [5:0] _6509;
    wire _6510;
    wire [4:0] _6513;
    wire [4:0] _6493;
    wire _6490;
    wire _6488;
    wire _6491;
    wire _6492;
    wire [4:0] _6494;
    wire [4:0] _146;
    reg [4:0] cfg_t0_threshold;
    wire [5:0] _1438;
    wire [4:0] _1433;
    wire [3:0] _1430;
    wire _1432;
    wire [4:0] _1435;
    wire [5:0] _1436;
    wire [5:0] _1429;
    wire [5:0] _1437;
    wire _1439;
    wire _1440;
    wire _1424;
    wire _1423;
    wire _1425;
    wire _1441;
    wire [4:0] _6515;
    wire _1399;
    wire [4:0] _6504;
    wire _6498;
    wire [4:0] _6500;
    wire [4:0] _6501;
    wire _6497;
    wire [4:0] _6502;
    wire _6496;
    wire [4:0] _6505;
    wire _6495;
    wire [4:0] _6516;
    wire [4:0] _6517;
    wire [4:0] _6518;
    wire [4:0] _6519;
    wire [4:0] _6521;
    wire [4:0] _147;
    wire [4:0] _148;
    reg [4:0] t0_isr_count;
    wire [4:0] _6532;
    wire _6533;
    wire [31:0] _6559;
    wire [15:0] _6560;
    wire [5:0] _6527;
    wire _6524;
    wire _6522;
    wire _6525;
    wire _6526;
    wire [5:0] _6528;
    wire [5:0] _149;
    reg [5:0] cfg_t0_shift;
    wire _1564;
    wire [15:0] _6588;
    wire _6530;
    wire [15:0] _6647;
    wire [15:0] _150;
    reg [15:0] t0_rx_mem_0;
    wire [1:0] _7299;
    wire _7296;
    wire _7293;
    wire _7294;
    wire _7289;
    wire _7285;
    wire _7283;
    wire _7286;
    wire _7287;
    wire _6658;
    wire _6659;
    wire _6655;
    wire _6652;
    wire _6648;
    wire _6649;
    wire _6650;
    wire _6653;
    wire _6656;
    wire _6660;
    wire _151;
    wire _7288;
    wire _7290;
    wire _6886;
    wire _7266;
    wire _7263;
    wire [3:0] _7239;
    wire [1:0] _7233;
    wire [3:0] _7234;
    wire _7228;
    wire [3:0] _7231;
    wire [5:0] _6666;
    wire _6663;
    wire _6661;
    wire _6664;
    wire _6665;
    wire [5:0] _6667;
    wire [5:0] _152;
    reg [5:0] cfg_t1_sideset;
    wire [1:0] _2915;
    wire _7227;
    wire [3:0] _7235;
    wire [3:0] _3504;
    wire [3:0] _7236;
    wire _2997;
    wire _6394;
    wire _6395;
    wire _6390;
    wire _6391;
    wire _6385;
    wire _6383;
    wire _6386;
    wire _6387;
    wire _6678;
    wire _6679;
    wire _6675;
    wire [6:0] _612;
    wire _6672;
    wire _6668;
    wire _6669;
    wire _1176;
    wire _1177;
    wire _6670;
    wire _6673;
    wire _6676;
    wire _6680;
    wire _153;
    wire _6388;
    wire _6392;
    wire _6396;
    wire [2:0] _6694;
    wire _923;
    wire _6688;
    wire _6686;
    wire _6684;
    wire _6682;
    wire _6683;
    wire _6685;
    wire _6687;
    wire _6689;
    wire _154;
    wire _924;
    wire [2:0] _6691;
    wire [2:0] _6692;
    wire [2:0] _6695;
    wire [2:0] _155;
    reg [2:0] t1_rx_level;
    wire _922;
    wire _2962;
    wire _2961;
    wire _2963;
    wire _2964;
    wire _2953;
    wire _2955;
    wire _2958;
    wire _2950;
    wire _2937;
    wire [5:0] _5987;
    wire [1:0] _5986;
    wire [7:0] _5988;
    wire [5:0] _7211;
    wire [7:0] _6701;
    wire _6698;
    wire _6696;
    wire _6699;
    wire _6700;
    wire [7:0] _6702;
    wire [7:0] _156;
    reg [7:0] cfg_t1_start;
    wire [1:0] _6716;
    wire [1:0] _6710;
    wire _6709;
    wire [1:0] _6711;
    wire _6707;
    wire [1:0] _6712;
    wire [1:0] _6713;
    wire [1:0] _6714;
    wire [1:0] _6715;
    wire [1:0] _6717;
    wire [1:0] _157;
    wire [1:0] _158;
    reg [1:0] t1_page;
    wire [7:0] _7212;
    wire [7:0] _6723;
    wire _6720;
    wire _6718;
    wire _6721;
    wire _6722;
    wire [7:0] _6724;
    wire [7:0] _159;
    reg [7:0] cfg_t1_timeout_vector;
    wire _7210;
    wire [7:0] _7213;
    wire [7:0] _7208;
    wire [15:0] _6733;
    wire [15:0] _6734;
    wire [15:0] _6735;
    wire [15:0] _6736;
    wire [15:0] _6738;
    wire [15:0] _160;
    wire [15:0] _161;
    reg [15:0] t1_wait_count;
    wire _6741;
    wire _6739;
    wire _6742;
    wire _6743;
    wire [15:0] _6744;
    wire [15:0] _162;
    reg [15:0] cfg_t1_timeout;
    wire _6730;
    wire _6727;
    wire _6726;
    wire _6728;
    wire _6729;
    wire _6731;
    wire _6746;
    wire _6748;
    wire _6749;
    wire _6750;
    wire _6752;
    wire _163;
    wire _164;
    reg t1_waiting;
    wire [15:0] _2946;
    wire _2948;
    wire _2939;
    wire _2949;
    wire _2935;
    wire _2933;
    wire _2932;
    wire _2931;
    wire _2930;
    wire _2929;
    wire _2928;
    wire _2927;
    wire _2926;
    wire [2:0] _2925;
    reg _2934;
    wire _2936;
    wire _7203;
    wire _7202;
    wire _7204;
    wire _7205;
    wire _7198;
    wire _7197;
    wire _7195;
    wire _7196;
    wire _7192;
    wire _7193;
    wire _7194;
    wire [15:0] _7177;
    wire _7175;
    wire [15:0] _7178;
    wire _7171;
    wire [15:0] _7172;
    wire _7166;
    wire [15:0] _7167;
    wire [15:0] _7168;
    wire _7162;
    wire [15:0] _7163;
    wire [15:0] _7122;
    wire [15:0] _7121;
    wire [15:0] _7120;
    wire _7117;
    wire [15:0] _7118;
    wire [15:0] _7145;
    wire _7143;
    wire [15:0] _7146;
    wire [1:0] _7136;
    wire _7138;
    wire [15:0] _7139;
    wire _3181;
    wire [1:0] _3182;
    wire [3:0] _3183;
    wire [7:0] _3184;
    wire [15:0] _3185;
    wire [31:0] _3186;
    wire _6755;
    wire _6753;
    wire _6756;
    wire _6757;
    wire [15:0] _6758;
    wire [15:0] _165;
    reg [15:0] cfg_t1_crc_init_lo;
    wire _6761;
    wire _6759;
    wire _6762;
    wire _6763;
    wire [15:0] _6764;
    wire [15:0] _166;
    reg [15:0] cfg_t1_crc_init_hi;
    wire [31:0] _6848;
    wire [15:0] _6845;
    wire [31:0] _6846;
    wire [31:0] _6847;
    wire [31:0] _6849;
    wire [31:0] _6850;
    wire _6843;
    wire [31:0] _6851;
    wire _6831;
    wire _6830;
    wire _6829;
    wire _6828;
    wire _6827;
    wire _6826;
    wire _6825;
    wire _6824;
    wire _6823;
    wire _6822;
    wire _6821;
    wire _6820;
    wire _6819;
    wire _6818;
    wire _6817;
    wire _6816;
    wire [4:0] _6814;
    wire [3:0] _6815;
    reg _6832;
    wire [15:0] _6810;
    wire [15:0] _3367;
    wire [31:0] _3368;
    wire [23:0] _3363;
    wire [31:0] _3364;
    wire [27:0] _3359;
    wire [31:0] _3360;
    wire [29:0] _3355;
    wire [31:0] _3356;
    wire [30:0] _3351;
    wire [31:0] _3352;
    wire [31:0] _3349;
    wire _3347;
    wire [31:0] _3353;
    wire _3346;
    wire [31:0] _3357;
    wire _3345;
    wire [31:0] _3361;
    wire _3344;
    wire [31:0] _3365;
    wire [4:0] _3342;
    wire _3343;
    wire [31:0] _3369;
    wire [15:0] _3370;
    wire [15:0] _3340;
    wire [15:0] _3371;
    wire [15:0] _6811;
    wire _6812;
    wire _6809;
    wire _6833;
    wire _6808;
    wire _6834;
    wire [1:0] _6835;
    wire [3:0] _6836;
    wire [7:0] _6837;
    wire [15:0] _6838;
    wire [31:0] _6839;
    wire _6767;
    wire _6765;
    wire _6768;
    wire _6769;
    wire [15:0] _6770;
    wire [15:0] _167;
    reg [15:0] cfg_t1_crc_poly_lo;
    wire _6773;
    wire _6771;
    wire _6774;
    wire _6775;
    wire [15:0] _6776;
    wire [15:0] _168;
    reg [15:0] cfg_t1_crc_poly_hi;
    wire [31:0] _6807;
    wire [31:0] _6840;
    wire [30:0] _6805;
    wire [31:0] _6806;
    wire [31:0] _6841;
    wire _6801;
    wire _6799;
    wire _6797;
    wire _6802;
    wire _6785;
    wire _6786;
    wire _6783;
    wire _6788;
    wire _6789;
    wire _6781;
    wire _6790;
    wire _6791;
    wire _6792;
    wire _6793;
    wire _6795;
    wire _169;
    wire _170;
    reg t1_crc_run;
    wire _6796;
    wire _6803;
    wire [31:0] _6842;
    wire [31:0] _6852;
    wire [31:0] _6853;
    wire [31:0] _6854;
    wire [31:0] _6855;
    wire [31:0] _171;
    wire [31:0] _172;
    reg [31:0] t1_crc;
    wire [31:0] _3187;
    wire [15:0] _3188;
    wire [15:0] _7024;
    wire [31:0] _7026;
    wire [23:0] _7020;
    wire [31:0] _7022;
    wire [27:0] _7016;
    wire [31:0] _7018;
    wire [29:0] _7012;
    wire [31:0] _7014;
    wire [30:0] _7008;
    wire [31:0] _7010;
    wire [31:0] _7007;
    wire _7005;
    wire [31:0] _7011;
    wire _7004;
    wire [31:0] _7015;
    wire _7003;
    wire [31:0] _7019;
    wire _7002;
    wire [31:0] _7023;
    wire _7001;
    wire [31:0] _7027;
    wire [15:0] _7028;
    wire [15:0] _6997;
    wire [31:0] _6998;
    wire [23:0] _6993;
    wire [31:0] _6994;
    wire [27:0] _6989;
    wire [31:0] _6990;
    wire [29:0] _6985;
    wire [31:0] _6986;
    wire [30:0] _6981;
    wire [31:0] _6982;
    wire [31:0] _6979;
    wire _6977;
    wire [31:0] _6983;
    wire _6976;
    wire [31:0] _6987;
    wire _6975;
    wire [31:0] _6991;
    wire _6974;
    wire [31:0] _6995;
    wire _6973;
    wire [31:0] _6999;
    wire [15:0] _7000;
    wire _3313;
    wire [15:0] _7029;
    wire [15:0] _7030;
    wire [15:0] _6971;
    wire _6967;
    wire [15:0] _6968;
    wire [15:0] _6969;
    wire _6966;
    wire [15:0] _6970;
    wire _6965;
    wire [15:0] _6972;
    wire _6964;
    wire [15:0] _7031;
    wire _6959;
    wire _6960;
    reg [15:0] t1_tx_mem_3;
    wire _6953;
    wire _6954;
    reg [15:0] t1_tx_mem_2;
    wire _6947;
    wire _6948;
    reg [15:0] t1_tx_mem_1;
    wire [1:0] _6884;
    wire [1:0] _6885;
    wire [1:0] _173;
    reg [1:0] t1_tx_wr;
    wire _6941;
    wire _6942;
    wire [15:0] _174;
    wire [15:0] _6936;
    wire [15:0] _6937;
    reg [15:0] t1_tx_mem_0;
    wire [1:0] _6892;
    wire [1:0] _6893;
    wire [1:0] _175;
    reg [1:0] t1_tx_rd;
    reg [15:0] _6962;
    wire _2957;
    wire _6895;
    wire [4:0] _6922;
    wire [5:0] _6919;
    wire [5:0] _6918;
    wire [5:0] _6920;
    wire _6921;
    wire [4:0] _6924;
    wire _6925;
    wire _6926;
    wire _6914;
    wire _6915;
    wire _6916;
    wire _6927;
    wire _6928;
    wire [4:0] _6930;
    wire [4:0] _6911;
    wire _6905;
    wire [4:0] _6907;
    wire [4:0] _6908;
    wire _6903;
    wire [4:0] _6909;
    wire _6902;
    wire [4:0] _6912;
    wire _6900;
    wire [4:0] _6931;
    wire [4:0] _6898;
    wire [4:0] _6932;
    wire [4:0] _6933;
    wire [4:0] _6934;
    wire [4:0] _6935;
    wire [4:0] _176;
    wire [4:0] _177;
    reg [4:0] t1_osr_count;
    wire _2973;
    wire _2974;
    wire _2968;
    wire _2967;
    wire _2969;
    wire _2975;
    wire _6894;
    wire _6896;
    wire [15:0] _6963;
    wire [15:0] _7032;
    wire [15:0] _7033;
    wire [15:0] _7034;
    wire [15:0] _7036;
    wire [15:0] _178;
    wire [15:0] _179;
    reg [15:0] t1_osr;
    wire [15:0] _3334;
    wire [31:0] _3336;
    wire [23:0] _3330;
    wire [31:0] _3332;
    wire [27:0] _3326;
    wire [31:0] _3328;
    wire [29:0] _3322;
    wire [31:0] _3324;
    wire _3318;
    wire [31:0] _3321;
    wire _3317;
    wire [31:0] _3325;
    wire _3316;
    wire [31:0] _3329;
    wire _3315;
    wire [31:0] _3333;
    wire _3314;
    wire [31:0] _3337;
    wire [15:0] _3338;
    wire [15:0] _3339;
    wire [15:0] _6328;
    wire [15:0] _6323;
    wire [31:0] _6325;
    wire [23:0] _6319;
    wire [31:0] _6321;
    wire [27:0] _6315;
    wire [31:0] _6317;
    wire [29:0] _6311;
    wire [31:0] _6313;
    wire [30:0] _6307;
    wire [31:0] _6309;
    wire [31:0] _6306;
    wire _6304;
    wire [31:0] _6310;
    wire _6303;
    wire [31:0] _6314;
    wire _6302;
    wire [31:0] _6318;
    wire _6301;
    wire [31:0] _6322;
    wire _6300;
    wire [31:0] _6326;
    wire [15:0] _6327;
    wire [15:0] _6329;
    wire [15:0] _6296;
    wire [31:0] _6297;
    wire [23:0] _6292;
    wire [31:0] _6293;
    wire [27:0] _6288;
    wire [31:0] _6289;
    wire [29:0] _6284;
    wire [31:0] _6285;
    wire [30:0] _6280;
    wire [31:0] _6281;
    wire _6272;
    wire _6269;
    wire _6268;
    wire _6267;
    wire _6266;
    wire _6265;
    wire _6264;
    wire _6263;
    wire _6262;
    reg _6270;
    wire _6273;
    wire _6260;
    wire _6257;
    wire _6256;
    wire _6255;
    wire _6254;
    wire _6253;
    wire _6252;
    wire _6251;
    wire _6250;
    wire [2:0] _6249;
    reg _6258;
    wire _6261;
    wire _6246;
    wire _6243;
    wire _6242;
    wire _6241;
    wire _6240;
    wire _6239;
    wire _6238;
    wire _6237;
    wire _6236;
    wire [2:0] _6235;
    reg _6244;
    wire _6247;
    wire _6232;
    wire _6229;
    wire _6228;
    wire _6227;
    wire _6226;
    wire _6225;
    wire _6224;
    wire _6223;
    wire _6222;
    wire [2:0] _6221;
    reg _6230;
    wire _6233;
    wire _6218;
    wire _6215;
    wire _6214;
    wire _6213;
    wire _6212;
    wire _6211;
    wire _6210;
    wire _6209;
    wire _6208;
    wire [2:0] _6207;
    reg _6216;
    wire _6219;
    wire _6204;
    wire _6201;
    wire _6200;
    wire _6199;
    wire _6198;
    wire _6197;
    wire _6196;
    wire _6195;
    wire _6194;
    wire [2:0] _6193;
    reg _6202;
    wire _6205;
    wire _6190;
    wire _6187;
    wire _6186;
    wire _6185;
    wire _6184;
    wire _6183;
    wire _6182;
    wire _6181;
    wire _6180;
    wire [2:0] _6179;
    reg _6188;
    wire _6191;
    wire _6176;
    wire _6173;
    wire _6172;
    wire _6171;
    wire _6170;
    wire _6169;
    wire _6168;
    wire _6167;
    wire _6166;
    wire [2:0] _7042;
    wire [6:0] _7038;
    wire _7039;
    wire _7037;
    wire _7040;
    wire _7041;
    wire [2:0] _7043;
    wire [2:0] _180;
    reg [2:0] cfg_t1_in_base;
    wire [2:0] _6165;
    reg _6174;
    wire _6177;
    wire [7:0] _6274;
    wire [15:0] _6275;
    wire [1:0] _6162;
    reg [15:0] _6277;
    wire [31:0] _6278;
    wire _6161;
    wire [31:0] _6282;
    wire _6160;
    wire [31:0] _6286;
    wire _6159;
    wire [31:0] _6290;
    wire _6158;
    wire [31:0] _6294;
    wire _6157;
    wire [31:0] _6298;
    wire [15:0] _6299;
    wire _6082;
    wire [15:0] _6330;
    wire [4:0] _7049;
    wire [6:0] _7045;
    wire _7046;
    wire _7044;
    wire _7047;
    wire _7048;
    wire [4:0] _7050;
    wire [4:0] _181;
    reg [4:0] cfg_t1_threshold;
    wire [5:0] _2993;
    wire [5:0] _2991;
    wire [4:0] _6147;
    wire [4:0] _2988;
    wire [3:0] _2985;
    wire _2987;
    wire [4:0] _2990;
    wire [5:0] _6144;
    wire [5:0] _6143;
    wire [5:0] _6145;
    wire _6146;
    wire [4:0] _6149;
    wire [4:0] _7065;
    wire [4:0] _7062;
    wire _7056;
    wire [4:0] _7058;
    wire [4:0] _7059;
    wire _7054;
    wire [4:0] _7060;
    wire _7053;
    wire [4:0] _7063;
    wire _7052;
    wire [4:0] _7066;
    wire [4:0] _7067;
    wire [4:0] _7068;
    wire [4:0] _7069;
    wire [4:0] _7071;
    wire [4:0] _182;
    wire [4:0] _183;
    reg [4:0] t1_isr_count;
    wire [5:0] _2984;
    wire [5:0] _2992;
    wire _2994;
    wire _2995;
    wire [5:0] _7077;
    wire [6:0] _7073;
    wire _7074;
    wire _7072;
    wire _7075;
    wire _7076;
    wire [5:0] _7078;
    wire [5:0] _184;
    reg [5:0] cfg_t1_shift;
    wire _2979;
    wire _2978;
    wire _2980;
    wire _2996;
    wire [15:0] _7090;
    wire _2954;
    wire [15:0] _7087;
    wire _7082;
    wire [15:0] _7083;
    wire [15:0] _7084;
    wire _7081;
    wire [15:0] _7085;
    wire _7080;
    wire [15:0] _7088;
    wire _7079;
    wire [15:0] _7091;
    wire [15:0] _7092;
    wire [15:0] _7093;
    wire [15:0] _7094;
    wire [15:0] _7096;
    wire [15:0] _185;
    wire [15:0] _186;
    reg [15:0] t1_isr;
    wire [15:0] _3170;
    reg [15:0] _3189;
    wire _7132;
    wire [15:0] _7133;
    wire [2:0] _3014;
    wire _3016;
    wire [2:0] _3011;
    wire _3013;
    wire _3017;
    wire [15:0] _7134;
    wire [4:0] _3037;
    wire [15:0] _3038;
    wire [1:0] _3025;
    wire _7128;
    wire [15:0] _7129;
    wire [15:0] _7124;
    wire [15:0] _7125;
    wire _7103;
    wire [15:0] _7126;
    wire _7101;
    wire [15:0] _7130;
    wire _7100;
    wire [15:0] _7135;
    wire _7099;
    wire [15:0] _7140;
    wire _7098;
    wire [15:0] _7147;
    wire [15:0] _7148;
    wire [15:0] _7149;
    wire [15:0] _7150;
    wire [15:0] _7152;
    wire [15:0] _187;
    wire [15:0] _188;
    reg [15:0] t1_y;
    wire [15:0] _7116;
    wire [15:0] _7119;
    wire [2:0] _7114;
    wire [1:0] _7115;
    reg [15:0] _7123;
    wire _7112;
    wire [15:0] _7158;
    wire _7109;
    wire _7110;
    wire [2:0] _7104;
    wire _7106;
    wire _7107;
    wire _7111;
    wire [15:0] _7159;
    wire _7157;
    wire [15:0] _7160;
    wire _7156;
    wire [15:0] _7164;
    wire _7155;
    wire [15:0] _7169;
    wire _7154;
    wire [15:0] _7173;
    wire _7153;
    wire [15:0] _7179;
    wire [15:0] _7180;
    wire [15:0] _7181;
    wire [15:0] _7182;
    wire [15:0] _7184;
    wire [15:0] _189;
    wire [15:0] _190;
    reg [15:0] t1_x;
    wire _7188;
    wire _7189;
    wire _7190;
    wire [2:0] _7141;
    reg _7199;
    wire _7186;
    wire _7200;
    wire _7206;
    wire [7:0] _7214;
    reg [7:0] t1_pc;
    wire [7:0] _7215;
    wire [7:0] _7216;
    wire [7:0] _7217;
    wire [7:0] _7218;
    wire [7:0] _191;
    wire [7:0] _192;
    wire [7:0] _7220;
    wire _7219;
    wire [15:0] _7226;
    wire [15:0] _193;
    wire [2:0] _2922;
    wire _2924;
    wire _2938;
    wire _2951;
    wire _2959;
    wire _2965;
    wire _2976;
    wire _2998;
    wire _2999;
    wire _3000;
    wire [3:0] _7237;
    wire _2908;
    wire _2909;
    wire [3:0] _7240;
    wire _2903;
    wire [3:0] _7241;
    wire _2897;
    wire [3:0] _7243;
    wire [3:0] _194;
    wire [3:0] _195;
    reg [3:0] t1_delay_left;
    wire _2920;
    wire [15:0] _7256;
    wire [6:0] _7245;
    wire _7246;
    wire _7244;
    wire _7247;
    wire _7248;
    wire [15:0] _7249;
    wire [15:0] _196;
    reg [15:0] cfg_t1_clkdiv;
    wire _7254;
    wire [15:0] _7258;
    wire [15:0] _7252;
    wire [15:0] _7259;
    wire _7250;
    wire [15:0] _7261;
    wire [15:0] _197;
    reg [15:0] t1_div_count;
    wire _2902;
    wire _2890;
    wire _2889;
    wire _2891;
    reg t1_loaded;
    wire _2895;
    wire _2888;
    wire _2896;
    wire _2918;
    wire _2921;
    wire _7264;
    wire _7265;
    wire _7267;
    wire _7268;
    wire _7269;
    wire _198;
    wire _6887;
    wire [2:0] _7274;
    wire _6878;
    wire _6873;
    wire _6868;
    wire _6866;
    wire _6869;
    wire _6870;
    wire _2088;
    wire [6:0] _6861;
    wire _6862;
    wire _6860;
    wire _6863;
    wire _6864;
    wire _6871;
    wire _6874;
    wire _6857;
    wire _6858;
    wire _6859;
    wire _6875;
    wire _6879;
    wire [2:0] _7271;
    wire [2:0] _7272;
    wire [2:0] _7275;
    wire [2:0] _199;
    reg [2:0] t1_tx_level;
    wire _6877;
    wire _7280;
    wire _7278;
    wire _7279;
    wire _7281;
    wire _200;
    wire _7291;
    wire _7295;
    wire _7297;
    wire [1:0] _7300;
    wire [1:0] _201;
    reg [1:0] t0_rx_rd;
    reg [15:0] _729;
    reg [15:0] _7359;
    wire [15:0] _7357;
    wire [7:0] _7339;
    wire _7337;
    wire [7:0] _7340;
    wire [7:0] _7342;
    wire [7:0] _7343;
    wire [7:0] _202;
    reg [7:0] cap_delta;
    wire _7333;
    wire [7:0] _7324;
    wire [7:0] _7345;
    wire [7:0] _7346;
    wire [7:0] _203;
    reg [7:0] cap_prev;
    wire [7:0] _7323;
    wire [7:0] _7325;
    wire _7327;
    wire _7328;
    wire _7334;
    wire _7317;
    wire _7315;
    wire _7314;
    wire _7313;
    wire _7312;
    wire _7311;
    wire _7310;
    wire _7309;
    wire _7308;
    wire [2:0] _7307;
    reg _7316;
    wire _7318;
    wire [12:0] _7351;
    wire [6:0] _7348;
    wire _7349;
    wire _7347;
    wire _7350;
    wire [12:0] _7352;
    wire [12:0] _204;
    reg [12:0] cfg_cap_ctrl;
    wire _7305;
    wire _7306;
    wire _7319;
    wire _7353;
    wire _7354;
    wire _205;
    reg cap_triggered;
    wire _7335;
    wire _7302;
    wire _7303;
    wire _7304;
    wire _7336;
    wire [15:0] _7358;
    wire [15:0] _7360;
    wire [9:0] _7356;
    wire _7355;
    wire [15:0] _7366;
    wire [15:0] _206;
    wire [15:0] _207;
    wire [15:0] _7431;
    reg [15:0] t3_tx_mem_0;
    wire [1:0] _7373;
    wire [1:0] _7374;
    wire [1:0] _208;
    reg [1:0] t3_tx_rd;
    reg [15:0] _7456;
    wire _7367;
    wire _7379;
    wire _7376;
    wire _7377;
    wire _7378;
    wire _7380;
    wire _7398;
    wire _7401;
    wire _209;
    wire _7368;
    wire [2:0] _7406;
    wire _4895;
    wire _4896;
    wire _4889;
    wire _4887;
    wire _4890;
    wire _4891;
    wire _4883;
    wire _4881;
    wire _4884;
    wire _4885;
    wire _4892;
    wire _4879;
    wire _4880;
    wire _4893;
    wire _4897;
    wire [2:0] _7403;
    wire [2:0] _7404;
    wire [2:0] _7407;
    wire [2:0] _210;
    reg [2:0] t3_tx_level;
    wire _4485;
    wire _7396;
    wire [4:0] _7390;
    wire [5:0] _7387;
    wire [5:0] _7386;
    wire [5:0] _7388;
    wire _7389;
    wire [4:0] _7392;
    wire _7393;
    wire _7394;
    wire _7382;
    wire _7383;
    wire _7384;
    wire _7395;
    wire _7397;
    wire [4:0] _7425;
    wire [4:0] _7422;
    wire _7416;
    wire [4:0] _7418;
    wire [4:0] _7419;
    wire _7414;
    wire [4:0] _7420;
    wire _7413;
    wire [4:0] _7423;
    wire _7411;
    wire [4:0] _7426;
    wire [4:0] _7409;
    wire [4:0] _7427;
    wire [4:0] _7428;
    wire [4:0] _7429;
    wire [4:0] _7430;
    wire [4:0] _211;
    wire [4:0] _212;
    reg [4:0] t3_osr_count;
    wire _4501;
    wire _4502;
    wire _4496;
    wire _4495;
    wire _4497;
    wire _4503;
    wire _7399;
    wire _7400;
    wire [15:0] _7457;
    wire [15:0] _7538;
    wire [15:0] _7539;
    wire [15:0] _7540;
    wire [15:0] _7542;
    wire [15:0] _213;
    wire [15:0] _214;
    reg [15:0] t3_osr;
    wire [15:0] _4672;
    wire [31:0] _4674;
    wire [23:0] _4668;
    wire [31:0] _4670;
    wire [27:0] _4664;
    wire [31:0] _4666;
    wire [29:0] _4660;
    wire [31:0] _4662;
    wire _4656;
    wire [31:0] _4659;
    wire _4655;
    wire [31:0] _4663;
    wire _4654;
    wire [31:0] _4667;
    wire _4653;
    wire [31:0] _4671;
    wire _4652;
    wire [31:0] _4675;
    wire [15:0] _4676;
    wire [15:0] _4677;
    wire [15:0] _5041;
    wire [15:0] _5036;
    wire [31:0] _5038;
    wire [23:0] _5032;
    wire [31:0] _5034;
    wire [27:0] _5028;
    wire [31:0] _5030;
    wire [29:0] _5024;
    wire [31:0] _5026;
    wire [30:0] _5020;
    wire [31:0] _5022;
    wire [31:0] _5019;
    wire _5017;
    wire [31:0] _5023;
    wire _5016;
    wire [31:0] _5027;
    wire _5015;
    wire [31:0] _5031;
    wire _5014;
    wire [31:0] _5035;
    wire _5013;
    wire [31:0] _5039;
    wire [15:0] _5040;
    wire [15:0] _5042;
    wire [15:0] _5009;
    wire [31:0] _5010;
    wire [23:0] _5005;
    wire [31:0] _5006;
    wire [27:0] _5001;
    wire [31:0] _5002;
    wire [29:0] _4997;
    wire [31:0] _4998;
    wire [30:0] _4993;
    wire [31:0] _4994;
    wire _4820;
    wire _4817;
    wire _4816;
    wire _4815;
    wire _4814;
    wire _4813;
    wire _4812;
    wire _4811;
    wire _4810;
    reg _4818;
    wire _4821;
    wire _4808;
    wire _4805;
    wire _4804;
    wire _4803;
    wire _4802;
    wire _4801;
    wire _4800;
    wire _4799;
    wire _4798;
    wire [2:0] _4797;
    reg _4806;
    wire _4809;
    wire _4794;
    wire _4791;
    wire _4790;
    wire _4789;
    wire _4788;
    wire _4787;
    wire _4786;
    wire _4785;
    wire _4784;
    wire [2:0] _4783;
    reg _4792;
    wire _4795;
    wire _4780;
    wire _4777;
    wire _4776;
    wire _4775;
    wire _4774;
    wire _4773;
    wire _4772;
    wire _4771;
    wire _4770;
    wire [2:0] _4769;
    reg _4778;
    wire _4781;
    wire _4766;
    wire _4763;
    wire _4762;
    wire _4761;
    wire _4760;
    wire _4759;
    wire _4758;
    wire _4757;
    wire _4756;
    wire [2:0] _4755;
    reg _4764;
    wire _4767;
    wire _4752;
    wire _4749;
    wire _4748;
    wire _4747;
    wire _4746;
    wire _4745;
    wire _4744;
    wire _4743;
    wire _4742;
    wire [2:0] _4741;
    reg _4750;
    wire _4753;
    wire _4738;
    wire _4735;
    wire _4734;
    wire _4733;
    wire _4732;
    wire _4731;
    wire _4730;
    wire _4729;
    wire _4728;
    wire [2:0] _4727;
    reg _4736;
    wire _4739;
    wire _4724;
    wire _4721;
    wire _4720;
    wire _4719;
    wire _4718;
    wire _4717;
    wire _4716;
    wire _4715;
    wire _4714;
    wire [2:0] _7548;
    wire _7545;
    wire _7543;
    wire _7546;
    wire _7547;
    wire [2:0] _7549;
    wire [2:0] _215;
    reg [2:0] cfg_t3_in_base;
    wire [2:0] _4713;
    reg _4722;
    wire _4725;
    wire [7:0] _4822;
    wire [15:0] _4823;
    wire [1:0] _4710;
    reg [15:0] _4831;
    wire [31:0] _4991;
    wire _4990;
    wire [31:0] _4995;
    wire _4989;
    wire [31:0] _4999;
    wire _4988;
    wire [31:0] _5003;
    wire _4987;
    wire [31:0] _5007;
    wire _4986;
    wire [31:0] _5011;
    wire [15:0] _5012;
    wire _4647;
    wire [15:0] _5043;
    wire [4:0] _7555;
    wire _7552;
    wire _7550;
    wire _7553;
    wire _7554;
    wire [4:0] _7556;
    wire [4:0] _216;
    reg [4:0] cfg_t3_threshold;
    wire [5:0] _4521;
    wire [5:0] _4519;
    wire [4:0] _4976;
    wire [4:0] _4516;
    wire [3:0] _4513;
    wire _4515;
    wire [4:0] _4518;
    wire [5:0] _4973;
    wire [5:0] _4972;
    wire [5:0] _4974;
    wire _4975;
    wire [4:0] _4978;
    wire [4:0] _7571;
    wire [4:0] _7568;
    wire _7562;
    wire [4:0] _7564;
    wire [4:0] _7565;
    wire _7560;
    wire [4:0] _7566;
    wire _7559;
    wire [4:0] _7569;
    wire _7558;
    wire [4:0] _7572;
    wire [4:0] _7573;
    wire [4:0] _7574;
    wire [4:0] _7575;
    wire [4:0] _7577;
    wire [4:0] _217;
    wire [4:0] _218;
    reg [4:0] t3_isr_count;
    wire [5:0] _4512;
    wire [5:0] _4520;
    wire _4522;
    wire _4523;
    wire [5:0] _7583;
    wire _7580;
    wire _7578;
    wire _7581;
    wire _7582;
    wire [5:0] _7584;
    wire [5:0] _219;
    reg [5:0] cfg_t3_shift;
    wire _4507;
    wire _4506;
    wire _4508;
    wire _4524;
    wire [15:0] _7596;
    wire _4482;
    wire [15:0] _7593;
    wire _7588;
    wire [15:0] _7589;
    wire [15:0] _7590;
    wire _7587;
    wire [15:0] _7591;
    wire _7586;
    wire [15:0] _7594;
    wire _7585;
    wire [15:0] _7597;
    wire [15:0] _7598;
    wire [15:0] _7599;
    wire [15:0] _7600;
    wire [15:0] _7602;
    wire [15:0] _220;
    wire [15:0] _221;
    reg [15:0] t3_isr;
    wire [15:0] _7463;
    reg [15:0] _7473;
    wire _7641;
    wire [15:0] _7642;
    wire [2:0] _4612;
    wire _4614;
    wire [2:0] _4609;
    wire _4611;
    wire _4615;
    wire [15:0] _7643;
    wire [4:0] _7636;
    wire [15:0] _7637;
    wire [1:0] _4534;
    wire _7634;
    wire [15:0] _7638;
    wire [15:0] _7630;
    wire [15:0] _7631;
    wire _7609;
    wire [15:0] _7632;
    wire _7607;
    wire [15:0] _7639;
    wire _7606;
    wire [15:0] _7644;
    wire _7605;
    wire [15:0] _7649;
    wire _7604;
    wire [15:0] _7656;
    wire [15:0] _7657;
    wire [15:0] _7658;
    wire [15:0] _7659;
    wire [15:0] _7661;
    wire [15:0] _222;
    wire [15:0] _223;
    reg [15:0] t3_y;
    wire [15:0] _7622;
    wire [15:0] _7625;
    wire [2:0] _7620;
    wire [1:0] _7621;
    reg [15:0] _7629;
    wire _7618;
    wire [15:0] _7667;
    wire _7615;
    wire _7616;
    wire [2:0] _7610;
    wire _7612;
    wire _7613;
    wire _7617;
    wire [15:0] _7668;
    wire _7666;
    wire [15:0] _7669;
    wire _7665;
    wire [15:0] _7673;
    wire _7664;
    wire [15:0] _7678;
    wire _7663;
    wire [15:0] _7682;
    wire _7662;
    wire [15:0] _7688;
    wire [15:0] _7689;
    wire [15:0] _7690;
    wire [15:0] _7691;
    wire [15:0] _7693;
    wire [15:0] _224;
    wire [15:0] _225;
    reg [15:0] t3_x;
    wire _7697;
    wire _7698;
    wire _7699;
    wire [2:0] _7650;
    reg _7708;
    wire _7695;
    wire _7709;
    wire _7715;
    wire [7:0] _7723;
    reg [7:0] t3_pc;
    wire [7:0] _7724;
    wire [7:0] _7725;
    wire [7:0] _7726;
    wire [7:0] _7727;
    wire [7:0] _226;
    wire [7:0] _227;
    wire [7:0] _7729;
    wire _7728;
    wire [15:0] _7735;
    wire [15:0] _228;
    wire [2:0] _4450;
    wire _4452;
    wire _4466;
    wire _4479;
    wire _4487;
    wire _4493;
    wire _4504;
    wire _4526;
    wire _4527;
    wire _4448;
    wire _4446;
    wire _4449;
    wire _4528;
    wire [3:0] _7748;
    wire [3:0] _7751;
    wire [3:0] _7752;
    wire [3:0] _7754;
    wire [3:0] _229;
    wire [3:0] _230;
    reg [3:0] t3_delay_left;
    wire _4444;
    wire _4445;
    wire [7:0] _8327;
    wire [15:0] _7767;
    wire _2056;
    wire _7757;
    wire _7755;
    wire _7758;
    wire _7759;
    wire [15:0] _7760;
    wire [15:0] _231;
    reg [15:0] cfg_t3_clkdiv;
    wire _7765;
    wire [15:0] _7769;
    wire [15:0] _7763;
    wire [15:0] _7770;
    wire _7761;
    wire [15:0] _7772;
    wire [15:0] _232;
    reg [15:0] t3_div_count;
    wire _4438;
    wire _4439;
    wire [7:0] _8328;
    wire _4426;
    wire _4425;
    wire _4427;
    reg t3_loaded;
    wire _4431;
    wire _4424;
    wire _4432;
    wire _4433;
    wire [7:0] _8329;
    wire [7:0] _233;
    wire [7:0] _234;
    reg [7:0] pin_out;
    wire _1252;
    wire [7:0] _1248;
    reg [7:0] pins_sync1;
    reg [7:0] pins_sync2;
    wire [7:0] _1249;
    wire [7:0] _8334;
    wire [6:0] _8331;
    wire _8332;
    wire _8330;
    wire _8333;
    wire [7:0] _8335;
    wire [7:0] _235;
    reg [7:0] cfg_sync_bypass;
    wire [7:0] _237;
    wire [7:0] _1242;
    wire [7:0] _1250;
    wire _1251;
    wire [6:0] _8337;
    wire _8338;
    wire _8336;
    wire _8339;
    wire [15:0] _8340;
    wire [15:0] _238;
    reg [15:0] cfg_pin_modes;
    wire [1:0] _1241;
    reg _1254;
    wire [7:0] _1290;
    wire _1291;
    wire _1239;
    wire _1240;
    wire _1295;
    wire [6:0] _8342;
    wire _8343;
    wire _8341;
    wire _8344;
    wire [15:0] _8345;
    wire [15:0] _239;
    reg [15:0] cfg_smp_pre;
    wire [2:0] _1233;
    wire [2:0] _1232;
    wire [2:0] _1234;
    wire _1236;
    wire [8:0] _8350;
    wire [6:0] _8347;
    wire _8348;
    wire _8346;
    wire _8349;
    wire [8:0] _8351;
    wire [8:0] _240;
    reg [8:0] cfg_smp_ctrl;
    wire _1231;
    wire _1237;
    wire _1299;
    wire [7:0] _1370;
    wire [15:0] _2222;
    reg [15:0] _2235;
    wire _8387;
    wire [15:0] _8388;
    wire [2:0] _1529;
    wire _1531;
    wire [2:0] _1526;
    wire _1528;
    wire _1532;
    wire [15:0] _8389;
    wire [4:0] _2362;
    wire [15:0] _2363;
    wire [1:0] _1451;
    wire _8383;
    wire [15:0] _8384;
    wire [15:0] _8379;
    wire [15:0] _8380;
    wire _8358;
    wire [15:0] _8381;
    wire _8356;
    wire [15:0] _8385;
    wire _8355;
    wire [15:0] _8390;
    wire _8354;
    wire [15:0] _8395;
    wire _8353;
    wire [15:0] _8402;
    wire [15:0] _8403;
    wire [15:0] _8404;
    wire [15:0] _8405;
    wire [15:0] _8407;
    wire [15:0] _241;
    wire [15:0] _242;
    reg [15:0] t0_y;
    wire [15:0] _8371;
    wire [15:0] _8374;
    wire [2:0] _8369;
    wire [1:0] _8370;
    reg [15:0] _8378;
    wire _8367;
    wire [15:0] _8413;
    wire _8364;
    wire _8365;
    wire [2:0] _8359;
    wire _8361;
    wire _8362;
    wire _8366;
    wire [15:0] _8414;
    wire _8412;
    wire [15:0] _8415;
    wire _8411;
    wire [15:0] _8419;
    wire _8410;
    wire [15:0] _8424;
    wire _8409;
    wire [15:0] _8428;
    wire _8408;
    wire [15:0] _8434;
    wire [15:0] _8435;
    wire [15:0] _8436;
    wire [15:0] _8437;
    wire [15:0] _8439;
    wire [15:0] _243;
    wire [15:0] _244;
    reg [15:0] t0_x;
    wire _8443;
    wire _8444;
    wire _8445;
    wire [2:0] _8396;
    reg _8454;
    wire _8441;
    wire _8455;
    wire _8461;
    wire [7:0] _8469;
    reg [7:0] t0_pc;
    wire [7:0] _8470;
    wire [7:0] _8471;
    wire [7:0] _8472;
    wire [7:0] _8473;
    wire [7:0] _245;
    wire [7:0] _246;
    wire [7:0] _8475;
    wire _8474;
    wire [15:0] _8481;
    wire [15:0] _247;
    wire [2:0] _1227;
    wire _1229;
    wire _1383;
    wire _1396;
    wire _1404;
    wire _1410;
    wire _1421;
    wire _1443;
    wire _1444;
    wire _1445;
    wire [3:0] _8492;
    wire _1221;
    wire _1222;
    wire [3:0] _8495;
    wire _1216;
    wire [3:0] _8496;
    wire _1210;
    wire [3:0] _8498;
    wire [3:0] _248;
    wire [3:0] _249;
    reg [3:0] t0_delay_left;
    wire _1225;
    wire [15:0] _8517;
    wire _8503;
    wire [6:0] _8500;
    wire _8501;
    wire _8499;
    wire _8502;
    wire _8504;
    wire _250;
    reg cfg_pair;
    wire _1189;
    wire _8507;
    wire _8505;
    wire _8508;
    wire _8509;
    wire [15:0] _8510;
    wire [15:0] _251;
    reg [15:0] cfg_t0_clkdiv;
    wire _8515;
    wire [15:0] _8519;
    wire [15:0] _8513;
    wire [15:0] _8520;
    wire _8511;
    wire [15:0] _8522;
    wire [15:0] _252;
    reg [15:0] t0_div_count;
    wire _1215;
    wire _1203;
    wire [7:0] _835;
    wire [7:0] _8527;
    wire [6:0] _8524;
    wire _8525;
    wire _8523;
    wire _8526;
    wire [7:0] _8528;
    wire [7:0] _253;
    reg [7:0] cfg_load;
    wire [3:0] _1200;
    wire [6:0] _1195;
    wire _1196;
    wire _1194;
    wire _1197;
    wire [1:0] _1198;
    wire [3:0] _1199;
    wire [3:0] _1201;
    wire _1202;
    wire _1204;
    reg t0_loaded;
    wire _1208;
    wire _1193;
    wire _1209;
    wire _1223;
    wire _1226;
    wire _8531;
    wire _8533;
    wire _8535;
    wire _8537;
    wire _254;
    wire _703;
    wire [2:0] _8539;
    wire [2:0] _8540;
    wire [2:0] _8543;
    wire [2:0] _255;
    reg [2:0] t0_rx_level;
    wire _7277;
    reg _8560;
    wire _8561;
    wire [1:0] _2099;
    wire _8556;
    wire [4:0] _8548;
    wire _8546;
    wire _8544;
    wire _8547;
    wire [4:0] _8549;
    wire [4:0] _256;
    reg [4:0] cfg_ctrl;
    wire _6872;
    wire _8557;
    wire _8558;
    wire _8552;
    wire _8553;
    wire _8551;
    wire _8554;
    wire _8559;
    wire _8562;
    wire _257;
    wire _8563;
    wire _8571;
    wire _258;
    reg buf_wrote;
    wire _8586;
    wire [9:0] _8576;
    wire [6:0] _8573;
    wire _8574;
    wire _8572;
    wire _8575;
    wire [9:0] _8577;
    wire [9:0] _259;
    reg [9:0] cfg_buf_end;
    wire _8580;
    wire _8581;
    wire _8579;
    wire _8582;
    wire _8587;
    wire _8592;
    wire _8595;
    wire _260;
    wire _8600;
    wire _8601;
    wire _8602;
    wire _8604;
    wire [9:0] _8607;
    wire [6:0] _8597;
    wire _8598;
    wire _8596;
    wire _8599;
    wire [9:0] _8609;
    wire [9:0] _261;
    reg [9:0] buf_ptr;
    wire _1051;
    wire [15:0] _464;
    wire [3:0] _8628;
    wire [6:0] _8625;
    wire [6:0] _434;
    wire _8626;
    wire _458;
    reg host_mosi_s1;
    reg host_mosi_s2;
    wire [22:0] _456;
    wire [22:0] _8610;
    wire [22:0] _8611;
    wire [22:0] _8612;
    wire [22:0] _262;
    reg [22:0] host_shift_in;
    wire [23:0] _463;
    wire [7:0] _611;
    wire _610;
    wire [7:0] _8613;
    wire [7:0] _8614;
    wire [7:0] _8615;
    wire [7:0] _263;
    reg [7:0] host_cmd;
    wire _432;
    wire [4:0] _426;
    wire [4:0] _8619;
    wire [4:0] _8616;
    wire _8617;
    wire [4:0] _8620;
    wire [4:0] _8621;
    wire [4:0] _8623;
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
    wire _8624;
    wire _8627;
    wire [3:0] _8629;
    wire [3:0] _271;
    reg [3:0] cfg_buf_ctrl;
    wire [1:0] _1042;
    wire _1044;
    wire _1052;
    wire [7:0] _8643;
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
    assign _607 = 16'b0000000000000000;
    assign _1171 = 1'b0;
    assign _1170 = host_miso_shift[14:0];
    assign _1172 = { _1170,
                     _1171 };
    assign _1166 = cfg_pair ? cfg_t3_crc_init_hi : cfg_t1_crc_init_hi;
    assign _1159 = cfg_pair ? cfg_t3_crc_init_lo : cfg_t1_crc_init_lo;
    assign _1152 = cfg_pair ? cfg_t3_crc_poly_hi : cfg_t1_crc_poly_hi;
    assign _1145 = cfg_pair ? cfg_t3_crc_poly_lo : cfg_t1_crc_poly_lo;
    assign _284 = 8'b11111111;
    assign _283 = 8'b00000000;
    assign _478 = 9'b000000000;
    assign _479 = _472 == _478;
    assign _480 = ~ _479;
    assign _477 = _467 == _478;
    assign _481 = _477 & _480;
    assign _539 = _481 & _538;
    assign _468 = _447 < _467;
    assign _469 = ~ _468;
    assign _470 = _439 & _469;
    assign _475 = _470 & _474;
    assign _540 = _475 | _539;
    assign _541 = { _540,
                    _540 };
    assign _542 = { _541,
                    _541 };
    assign _543 = { _542,
                    _542 };
    assign _544 = _543 & _518;
    assign _545 = _233 ^ _544;
    assign _3 = _545;
    always @(posedge _268) begin
        if (_266)
            inj_pads <= _284;
        else
            inj_pads <= _3;
    end
    assign _1132 = inj_pads == pin_out;
    assign _1133 = ~ _1132;
    assign _1134 = { _1133,
                     inj_armed };
    assign _563 = inj_fired | _562;
    assign _553 = ~ _552;
    assign _564 = _553 & _563;
    assign _4 = _564;
    always @(posedge _268) begin
        if (_266)
            inj_fired <= _1171;
        else
            inj_fired <= _4;
    end
    assign _1135 = { inj_fired,
                     _1134 };
    assign _569 = _439 & _474;
    assign _570 = _569 & _537;
    assign _571 = inj_overlap | _570;
    assign _565 = ~ _552;
    assign _572 = _565 & _571;
    assign _5 = _572;
    always @(posedge _268) begin
        if (_266)
            inj_overlap <= _1171;
        else
            inj_overlap <= _5;
    end
    assign _1136 = { inj_overlap,
                     _1135 };
    assign _584 = 8'b00000001;
    assign _585 = inj_remaining - _584;
    assign _524 = ~ _523;
    assign _523 = ~ _522;
    assign _497 = _496[4:3];
    always @* begin
        case (_497)
        0:
            _525 <= vdd;
        1:
            _525 <= _523;
        2:
            _525 <= _524;
        default:
            _525 <= vdd;
        endcase
    end
    assign _487 = ~ _437;
    assign _485 = ~ inj_after;
    assign _560 = _473 == _478;
    assign _561 = _560 & _538;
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
    assign _573 = ~ _562;
    assign _574 = _439 & _573;
    assign _576 = _574 ? _447 : _478;
    assign _6 = _576;
    always @(posedge _268) begin
        if (_266)
            inj_elapsed <= _478;
        else
            inj_elapsed <= _6;
    end
    assign _444 = inj_elapsed == _443;
    assign _447 = _444 ? inj_elapsed : _446;
    assign _474 = _447 < _473;
    assign _557 = ~ _474;
    assign _438 = ~ _437;
    assign _578 = ~ _562;
    assign _533 = _233 & _518;
    assign _535 = _533 == _283;
    assign _536 = ~ _535;
    assign _516 = 3'b000;
    assign _517 = _501 == _516;
    assign _514 = 3'b001;
    assign _515 = _501 == _514;
    assign _512 = 3'b010;
    assign _513 = _501 == _512;
    assign _510 = 3'b011;
    assign _511 = _501 == _510;
    assign _508 = 3'b100;
    assign _509 = _501 == _508;
    assign _506 = 3'b101;
    assign _507 = _501 == _506;
    assign _504 = 3'b110;
    assign _505 = _501 == _504;
    assign _502 = 3'b111;
    assign _501 = _496[2:0];
    assign _503 = _501 == _502;
    assign _518 = { _503,
                    _505,
                    _507,
                    _509,
                    _511,
                    _513,
                    _515,
                    _517 };
    assign _519 = pin_out & _518;
    assign _521 = _519 == _283;
    assign _522 = ~ _521;
    assign _537 = _522 ^ _536;
    assign _531 = inj_remaining == _584;
    assign _532 = _526 & _531;
    assign _538 = _532 & _537;
    assign _577 = _439 | _538;
    assign _579 = _577 & _578;
    assign _7 = _579;
    always @(posedge _268) begin
        if (_266)
            inj_after <= _1171;
        else
            inj_after <= _7;
    end
    assign _439 = inj_after & _438;
    assign _558 = _439 & _557;
    assign _562 = _558 | _561;
    assign _580 = ~ _562;
    assign _581 = inj_armed & _580;
    assign _582 = _437 ? _552 : _581;
    assign _8 = _582;
    always @(posedge _268) begin
        if (_266)
            inj_armed <= _1171;
        else
            inj_armed <= _8;
    end
    assign _486 = inj_armed & _485;
    assign _488 = _486 & _487;
    assign _526 = _488 & _525;
    assign _583 = _526 & _537;
    assign _586 = _583 ? _585 : inj_remaining;
    assign _548 = _496[15:8];
    assign _550 = _548 == _283;
    assign _551 = ~ _550;
    assign _490 = 7'b1100101;
    assign _491 = _434 == _490;
    assign _489 = _428 & _432;
    assign _492 = _489 & _491;
    assign _496 = _492 ? _464 : cfg_inj_ctrl;
    assign _546 = _496[5:5];
    assign _436 = _434 == _490;
    assign _433 = _428 & _432;
    assign _437 = _433 & _436;
    assign _547 = _437 & _546;
    assign _552 = _547 & _551;
    assign _587 = _552 ? _548 : _586;
    assign _9 = _587;
    always @(posedge _268) begin
        if (_266)
            inj_remaining <= _283;
        else
            inj_remaining <= _9;
    end
    assign _1137 = { inj_remaining,
                     _1136 };
    assign _1131 = 4'b0000;
    assign _1138 = { _1131,
                     _1137 };
    assign _1129 = { smp_synced,
                     smp_carrier };
    assign _1122 = 14'b00000000000000;
    assign _1130 = { _1122,
                     _1129 };
    assign _1121 = { _283,
                     cfg_smp_sync };
    assign _1116 = { gnd,
                     cfg_smp_time };
    assign _1108 = 7'b0000000;
    assign _1112 = { _1108,
                     cfg_smp_ctrl };
    assign _1106 = 6'b000000;
    assign _1107 = { _1106,
                     cfg_buf_end };
    assign _1105 = { _1106,
                     buf_ptr };
    assign _1102 = 12'b000000000000;
    assign _1103 = { _1102,
                     cfg_buf_ctrl };
    assign _590 = _434 == _449;
    assign _588 = _428 & _432;
    assign _591 = _588 & _590;
    assign _592 = _591 ? _464 : cfg_inj_time;
    assign _10 = _592;
    always @(posedge _268) begin
        if (_266)
            cfg_inj_time <= _607;
        else
            cfg_inj_time <= _10;
    end
    assign _595 = _434 == _490;
    assign _593 = _428 & _432;
    assign _596 = _593 & _595;
    assign _597 = _596 ? _464 : cfg_inj_ctrl;
    assign _11 = _597;
    always @(posedge _268) begin
        if (_266)
            cfg_inj_ctrl <= _607;
        else
            cfg_inj_ctrl <= _11;
    end
    assign _1098 = cfg_pair ? cfg_t2_crc_init_hi : cfg_t0_crc_init_hi;
    assign _1091 = cfg_pair ? cfg_t2_crc_init_lo : cfg_t0_crc_init_lo;
    assign _1084 = cfg_pair ? cfg_t2_crc_poly_hi : cfg_t0_crc_poly_hi;
    assign _1077 = cfg_pair ? cfg_t2_crc_poly_lo : cfg_t0_crc_poly_lo;
    assign _1069 = 15'b000000000000000;
    assign _1070 = { _1069,
                     cfg_pair };
    assign _1063 = 10'b0000000000;
    assign _1067 = { _1063,
                     cfg_t3_shift };
    assign _1062 = { _1063,
                     cfg_t1_shift };
    assign _1068 = cfg_pair ? _1067 : _1062;
    assign _1056 = { _1052,
                     cap_triggered };
    assign _1057 = { _1122,
                     _1056 };
    assign _1037 = cfg_pair ? cfg_t3_clkdiv : cfg_t1_clkdiv;
    assign _1029 = { _1063,
                     cfg_t3_sideset };
    assign _1024 = { _1063,
                     cfg_t1_sideset };
    assign _1030 = cfg_pair ? _1029 : _1024;
    assign _1019 = cfg_pair ? cfg_t3_timeout : cfg_t1_timeout;
    assign _1007 = cfg_ctrl[4:4];
    assign _1011 = { t3_pc,
                     _1007,
                     t3_rx_level,
                     gnd,
                     t3_tx_level };
    assign _999 = cfg_ctrl[1:1];
    assign _1003 = { t1_pc,
                     _999,
                     t1_rx_level,
                     gnd,
                     t1_tx_level };
    assign _1012 = cfg_pair ? _1011 : _1003;
    assign _956 = t3_rx_level == _516;
    assign _957 = ~ _956;
    assign _994 = _957 ? _993 : _607;
    assign _913 = t1_rx_level == _516;
    assign _914 = ~ _913;
    assign _951 = _914 ? _950 : _607;
    assign _995 = cfg_pair ? _994 : _951;
    assign _908 = { _516,
                    cfg_cap_ctrl };
    assign _902 = { _283,
                    cfg_t3_timeout_vector };
    assign _897 = { _283,
                    cfg_t1_timeout_vector };
    assign _903 = cfg_pair ? _902 : _897;
    assign _887 = 11'b00000000000;
    assign _891 = { _887,
                    cfg_t3_threshold };
    assign _886 = { _887,
                    cfg_t1_threshold };
    assign _892 = cfg_pair ? _891 : _886;
    assign _876 = 13'b0000000000000;
    assign _880 = { _876,
                    cfg_t3_in_base };
    assign _875 = { _876,
                    cfg_t1_in_base };
    assign _881 = cfg_pair ? _880 : _875;
    assign _869 = { _283,
                    cfg_t3_set_cfg };
    assign _864 = { _283,
                    cfg_t1_set_cfg };
    assign _870 = cfg_pair ? _869 : _864;
    assign _858 = { _283,
                    cfg_t3_out_cfg };
    assign _853 = { _283,
                    cfg_t1_out_cfg };
    assign _859 = cfg_pair ? _858 : _853;
    assign _847 = { _283,
                    cfg_t3_start };
    assign _842 = { _283,
                    cfg_t1_start };
    assign _848 = cfg_pair ? _847 : _842;
    assign _837 = { _283,
                    cfg_load };
    assign _831 = { _1063,
                    cfg_t2_shift };
    assign _826 = { _1063,
                    cfg_t0_shift };
    assign _832 = cfg_pair ? _831 : _826;
    assign _821 = { _283,
                    cfg_sync_bypass };
    assign _816 = cfg_pair ? cfg_t2_clkdiv : cfg_t0_clkdiv;
    assign _808 = { _1063,
                    cfg_t2_sideset };
    assign _803 = { _1063,
                    cfg_t0_sideset };
    assign _809 = cfg_pair ? _808 : _803;
    assign _798 = cfg_pair ? cfg_t2_timeout : cfg_t0_timeout;
    assign _786 = cfg_ctrl[3:3];
    assign _790 = { t2_pc,
                    _786,
                    t2_rx_level,
                    gnd,
                    t2_tx_level };
    assign _778 = cfg_ctrl[0:0];
    assign _782 = { t0_pc,
                    _778,
                    t0_rx_level,
                    gnd,
                    t0_tx_level };
    assign _791 = cfg_pair ? _790 : _782;
    assign _735 = t2_rx_level == _516;
    assign _736 = ~ _735;
    assign _773 = _736 ? _772 : _607;
    assign _692 = t0_rx_level == _516;
    assign _693 = ~ _692;
    assign _730 = _693 ? _729 : _607;
    assign _774 = cfg_pair ? _773 : _730;
    assign _686 = { _283,
                    cfg_t2_timeout_vector };
    assign _681 = { _283,
                    cfg_t0_timeout_vector };
    assign _687 = cfg_pair ? _686 : _681;
    assign _675 = { _887,
                    cfg_t2_threshold };
    assign _670 = { _887,
                    cfg_t0_threshold };
    assign _676 = cfg_pair ? _675 : _670;
    assign _664 = { _876,
                    cfg_t2_in_base };
    assign _659 = { _876,
                    cfg_t0_in_base };
    assign _665 = cfg_pair ? _664 : _659;
    assign _653 = { _283,
                    cfg_t2_set_cfg };
    assign _648 = { _283,
                    cfg_t0_set_cfg };
    assign _654 = cfg_pair ? _653 : _648;
    assign _642 = { _283,
                    cfg_t2_out_cfg };
    assign _637 = { _283,
                    cfg_t0_out_cfg };
    assign _643 = cfg_pair ? _642 : _637;
    assign _631 = { _283,
                    cfg_t2_start };
    assign _626 = { _283,
                    cfg_t0_start };
    assign _632 = cfg_pair ? _631 : _626;
    assign _618 = { _887,
                    cfg_ctrl };
    always @* begin
        case (_612)
        0:
            _1167 <= _607;
        1:
            _1167 <= _607;
        2:
            _1167 <= _607;
        3:
            _1167 <= _607;
        4:
            _1167 <= _607;
        5:
            _1167 <= _607;
        6:
            _1167 <= _607;
        7:
            _1167 <= _607;
        8:
            _1167 <= _607;
        9:
            _1167 <= _607;
        10:
            _1167 <= _607;
        11:
            _1167 <= _607;
        12:
            _1167 <= _607;
        13:
            _1167 <= _607;
        14:
            _1167 <= _607;
        15:
            _1167 <= _607;
        16:
            _1167 <= _607;
        17:
            _1167 <= _607;
        18:
            _1167 <= _607;
        19:
            _1167 <= _607;
        20:
            _1167 <= _607;
        21:
            _1167 <= _607;
        22:
            _1167 <= _607;
        23:
            _1167 <= _607;
        24:
            _1167 <= _607;
        25:
            _1167 <= _607;
        26:
            _1167 <= _607;
        27:
            _1167 <= _607;
        28:
            _1167 <= _607;
        29:
            _1167 <= _607;
        30:
            _1167 <= _607;
        31:
            _1167 <= _607;
        32:
            _1167 <= _607;
        33:
            _1167 <= _607;
        34:
            _1167 <= _607;
        35:
            _1167 <= _607;
        36:
            _1167 <= _607;
        37:
            _1167 <= _607;
        38:
            _1167 <= _607;
        39:
            _1167 <= _607;
        40:
            _1167 <= _607;
        41:
            _1167 <= _607;
        42:
            _1167 <= _607;
        43:
            _1167 <= _607;
        44:
            _1167 <= _607;
        45:
            _1167 <= _607;
        46:
            _1167 <= _607;
        47:
            _1167 <= _607;
        48:
            _1167 <= _607;
        49:
            _1167 <= _607;
        50:
            _1167 <= _607;
        51:
            _1167 <= _607;
        52:
            _1167 <= _607;
        53:
            _1167 <= _607;
        54:
            _1167 <= _607;
        55:
            _1167 <= _607;
        56:
            _1167 <= _607;
        57:
            _1167 <= _607;
        58:
            _1167 <= _607;
        59:
            _1167 <= _607;
        60:
            _1167 <= _607;
        61:
            _1167 <= _607;
        62:
            _1167 <= _607;
        63:
            _1167 <= _607;
        64:
            _1167 <= _618;
        65:
            _1167 <= _632;
        66:
            _1167 <= _643;
        67:
            _1167 <= _654;
        68:
            _1167 <= _665;
        69:
            _1167 <= _676;
        70:
            _1167 <= _687;
        71:
            _1167 <= cfg_pin_modes;
        72:
            _1167 <= _607;
        73:
            _1167 <= _774;
        74:
            _1167 <= _791;
        75:
            _1167 <= _798;
        76:
            _1167 <= _809;
        77:
            _1167 <= _816;
        78:
            _1167 <= _821;
        79:
            _1167 <= _832;
        80:
            _1167 <= _837;
        81:
            _1167 <= _848;
        82:
            _1167 <= _859;
        83:
            _1167 <= _870;
        84:
            _1167 <= _881;
        85:
            _1167 <= _892;
        86:
            _1167 <= _903;
        87:
            _1167 <= _908;
        88:
            _1167 <= _607;
        89:
            _1167 <= _995;
        90:
            _1167 <= _1012;
        91:
            _1167 <= _1019;
        92:
            _1167 <= _1030;
        93:
            _1167 <= _1037;
        94:
            _1167 <= _1057;
        95:
            _1167 <= _1068;
        96:
            _1167 <= _1070;
        97:
            _1167 <= _1077;
        98:
            _1167 <= _1084;
        99:
            _1167 <= _1091;
        100:
            _1167 <= _1098;
        101:
            _1167 <= cfg_inj_ctrl;
        102:
            _1167 <= cfg_inj_time;
        103:
            _1167 <= cfg_smp_pre;
        104:
            _1167 <= _1103;
        105:
            _1167 <= _1105;
        106:
            _1167 <= _1107;
        107:
            _1167 <= _207;
        108:
            _1167 <= _1112;
        109:
            _1167 <= _1116;
        110:
            _1167 <= _1121;
        111:
            _1167 <= _1130;
        112:
            _1167 <= _1138;
        113:
            _1167 <= _1145;
        114:
            _1167 <= _1152;
        115:
            _1167 <= _1159;
        116:
            _1167 <= _1166;
        default:
            _1167 <= _607;
        endcase
    end
    assign _1168 = _610 ? _1167 : host_miso_shift;
    assign _1169 = _422 ? _1168 : host_miso_shift;
    assign _602 = 5'b01001;
    assign _603 = host_bit_count < _602;
    assign _604 = ~ _603;
    assign _600 = ~ host_cs_n_s2;
    assign _598 = ~ host_sck_s2;
    assign _599 = _598 & host_sck_prev;
    assign _601 = _599 & _600;
    assign _605 = _601 & _604;
    assign _1173 = _605 ? _1172 : _1169;
    assign _1174 = host_cs_n_s2 ? host_miso_shift : _1173;
    assign _12 = _1174;
    always @(posedge _268) begin
        if (_266)
            host_miso_shift <= _607;
        else
            host_miso_shift <= _12;
    end
    assign _8642 = host_miso_shift[15:15];
    assign _8641 = cfg_ctrl[0:0];
    assign _8639 = t0_rx_level == _516;
    assign _8640 = ~ _8639;
    assign _8637 = t0_tx_level == _508;
    assign _8635 = cfg_ctrl[1:1];
    assign _8633 = t1_rx_level == _516;
    assign _8634 = ~ _8633;
    assign _8631 = t1_tx_level == _508;
    assign _8608 = _464[9:0];
    assign _8605 = 10'b0000000001;
    assign _8606 = buf_ptr + _8605;
    assign _1181 = 7'b1101011;
    assign _1182 = _612 == _1181;
    assign _1178 = _611[7:7];
    assign _1179 = ~ _1178;
    assign _1180 = _1177 & _1179;
    assign _1183 = _1180 & _1182;
    assign _13 = _1183;
    assign _8603 = _13 & _8569;
    always @* begin
        case (_2099)
        0:
            _8593 <= _2117;
        1:
            _8593 <= _6877;
        2:
            _8593 <= _5630;
        default:
            _8593 <= _4895;
        endcase
    end
    assign _8594 = ~ _8593;
    assign _8589 = _2099 == _351;
    assign _8590 = _6872 & _8589;
    assign _8591 = ~ _8590;
    assign _8568 = 2'b00;
    assign _8569 = _1042 == _8568;
    assign _8566 = _434 == _1181;
    assign _8564 = _428 & _432;
    assign _8567 = _8564 & _8566;
    assign _8570 = _8567 & _8569;
    assign _8542 = { _8568,
                     _7297 };
    assign _702 = ~ _701;
    assign _8536 = _1445 & _1441;
    assign _8534 = ~ _701;
    assign _8532 = ~ _1399;
    assign _8530 = _1227 == _508;
    assign _8493 = 4'b0001;
    assign _8494 = t0_delay_left - _8493;
    assign _8488 = _8486[3:2];
    assign _8489 = { _8568,
                     _8488 };
    assign _8485 = 4'b0111;
    assign _8484 = 4'b1111;
    assign _8483 = _2331[0:0];
    assign _8486 = _8483 ? _8485 : _8484;
    assign _8482 = _2331[1:1];
    assign _8490 = _8482 ? _8489 : _8486;
    assign _8491 = _2743 & _8490;
    assign _1442 = _1441 & _701;
    assign _701 = t0_rx_level == _508;
    assign _1407 = ~ _1399;
    assign _1406 = _1227 == _508;
    assign _1408 = _1406 & _1407;
    assign _1409 = _1408 & _701;
    assign _1398 = _1227 == _508;
    assign _1400 = _1398 & _1399;
    assign _1403 = _1400 & _1402;
    assign _1395 = ~ _1394;
    assign _1382 = ~ _1381;
    assign _8476 = 16'b1111111111111111;
    assign _8466 = _247[5:0];
    assign _1191 = _464[7:0];
    assign _1185 = 7'b1000001;
    assign _1186 = _434 == _1185;
    assign _1184 = _428 & _432;
    assign _1187 = _1184 & _1186;
    assign _1190 = _1187 & _1189;
    assign _1192 = _1190 ? _1191 : cfg_t0_start;
    assign _14 = _1192;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_start <= _283;
        else
            cfg_t0_start <= _14;
    end
    assign _1460 = cfg_t0_start[7:6];
    assign _1454 = _247[1:0];
    assign _1452 = 2'b11;
    assign _1453 = _1451 == _1452;
    assign _1455 = _1453 ? _1454 : t0_page;
    assign _1450 = _1227 == _504;
    assign _1456 = _1450 ? _1455 : t0_page;
    assign _1457 = _1445 ? _1456 : t0_page;
    assign _1458 = _1222 ? t0_page : _1457;
    assign _1459 = _1216 ? t0_page : _1458;
    assign _1461 = _1210 ? _1460 : _1459;
    assign _15 = _1461;
    assign _16 = _15;
    always @(posedge _268) begin
        if (_266)
            t0_page <= _8568;
        else
            t0_page <= _16;
    end
    assign _8467 = { t0_page,
                     _8466 };
    assign _1467 = _464[7:0];
    assign _1463 = 7'b1000110;
    assign _1464 = _434 == _1463;
    assign _1462 = _428 & _432;
    assign _1465 = _1462 & _1464;
    assign _1466 = _1465 & _1189;
    assign _1468 = _1466 ? _1467 : cfg_t0_timeout_vector;
    assign _17 = _1468;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_timeout_vector <= _283;
        else
            cfg_t0_timeout_vector <= _17;
    end
    assign _8465 = _1227 == _516;
    assign _8468 = _8465 ? _8467 : cfg_t0_timeout_vector;
    assign _8463 = t0_pc + _584;
    assign _1476 = 16'b0000000000000001;
    assign _1477 = _1391 - _1476;
    assign _1478 = _1475 ? _1477 : t0_wait_count;
    assign _1479 = _1222 ? t0_wait_count : _1478;
    assign _1480 = _1216 ? t0_wait_count : _1479;
    assign _1482 = _1210 ? _607 : _1480;
    assign _18 = _1482;
    assign _19 = _18;
    always @(posedge _268) begin
        if (_266)
            t0_wait_count <= _607;
        else
            t0_wait_count <= _19;
    end
    assign _1484 = 7'b1001011;
    assign _1485 = _434 == _1484;
    assign _1483 = _428 & _432;
    assign _1486 = _1483 & _1485;
    assign _1487 = _1486 & _1189;
    assign _1488 = _1487 ? _464 : cfg_t0_timeout;
    assign _20 = _1488;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_timeout <= _607;
        else
            cfg_t0_timeout <= _20;
    end
    assign _1489 = 1'b1;
    assign _1474 = ~ _1393;
    assign _1471 = ~ _1381;
    assign _1470 = _1227 == _514;
    assign _1472 = _1470 & _1471;
    assign _1473 = _1472 & _1384;
    assign _1475 = _1473 & _1474;
    assign _1490 = _1475 ? _1489 : t0_waiting;
    assign _1492 = _1445 ? _1171 : _1490;
    assign _1493 = _1222 ? t0_waiting : _1492;
    assign _1494 = _1216 ? t0_waiting : _1493;
    assign _1496 = _1210 ? _1171 : _1494;
    assign _21 = _1496;
    assign _22 = _21;
    always @(posedge _268) begin
        if (_266)
            t0_waiting <= _1171;
        else
            t0_waiting <= _22;
    end
    assign _1391 = t0_waiting ? t0_wait_count : cfg_t0_timeout;
    assign _1393 = _1391 == _607;
    assign _1384 = _247[4:4];
    assign _1394 = _1384 & _1393;
    assign _1380 = _247[8:8];
    assign _1378 = _1370[7:7];
    assign _1377 = _1370[6:6];
    assign _1376 = _1370[5:5];
    assign _1375 = _1370[4:4];
    assign _1374 = _1370[3:3];
    assign _1373 = _1370[2:2];
    assign _1372 = _1370[1:1];
    assign _1371 = _1370[0:0];
    assign _1230 = _247[7:5];
    always @* begin
        case (_1230)
        0:
            _1379 <= _1371;
        1:
            _1379 <= _1372;
        2:
            _1379 <= _1373;
        3:
            _1379 <= _1374;
        4:
            _1379 <= _1375;
        5:
            _1379 <= _1376;
        6:
            _1379 <= _1377;
        default:
            _1379 <= _1378;
        endcase
    end
    assign _1381 = _1379 == _1380;
    assign _8458 = ~ _1381;
    assign _8457 = _1227 == _514;
    assign _8459 = _8457 & _8458;
    assign _8460 = _8459 & _1394;
    assign _8453 = t0_isr_count < cfg_t0_threshold;
    assign _8452 = t0_osr_count < cfg_t0_threshold;
    assign _8450 = t0_x == t0_y;
    assign _8451 = ~ _8450;
    assign _8447 = t0_y == _607;
    assign _8448 = ~ _8447;
    assign _8449 = ~ _8448;
    assign _8432 = t0_x - _1476;
    assign _8430 = _8396 == _512;
    assign _8433 = _8430 ? _8432 : t0_x;
    assign _8426 = _8391 == _351;
    assign _8427 = _8426 ? _1626 : t0_x;
    assign _8421 = _1526 == _516;
    assign _8422 = _8421 ? _2235 : t0_x;
    assign _8423 = _1532 ? _8422 : t0_x;
    assign _8417 = _1451 == _351;
    assign _8418 = _8417 ? _2363 : t0_x;
    assign _8377 = ~ _8373;
    assign _8376 = _8371 | _8373;
    assign _8375 = _8371 & _8373;
    assign _8372 = _247[4:4];
    assign _8373 = _8372 ? t0_y : t0_x;
    assign _8400 = t0_y - _1476;
    assign _8398 = _8396 == _508;
    assign _8401 = _8398 ? _8400 : t0_y;
    assign _8391 = _247[8:7];
    assign _8393 = _8391 == _354;
    assign _8394 = _8393 ? _1626 : t0_y;
    assign _2227 = cfg_t0_shift[4:4];
    assign _2228 = { _2227,
                     _2227 };
    assign _2229 = { _2228,
                     _2228 };
    assign _2230 = { _2229,
                     _2229 };
    assign _2231 = { _2230,
                     _2230 };
    assign _2232 = { _2231,
                     _2231 };
    assign _1556 = 32'b00000000000000000000000000000000;
    assign _1498 = 7'b1100011;
    assign _1499 = _434 == _1498;
    assign _1497 = _428 & _432;
    assign _1500 = _1497 & _1499;
    assign _1501 = _1500 & _1189;
    assign _1502 = _1501 ? _464 : cfg_t0_crc_init_lo;
    assign _23 = _1502;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_crc_init_lo <= _607;
        else
            cfg_t0_crc_init_lo <= _23;
    end
    assign _1504 = 7'b1100100;
    assign _1505 = _434 == _1504;
    assign _1503 = _428 & _432;
    assign _1506 = _1503 & _1505;
    assign _1507 = _1506 & _1189;
    assign _1508 = _1507 ? _464 : cfg_t0_crc_init_hi;
    assign _24 = _1508;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_crc_init_hi <= _607;
        else
            cfg_t0_crc_init_hi <= _24;
    end
    assign _1787 = { cfg_t0_crc_init_hi,
                     cfg_t0_crc_init_lo };
    assign _1784 = t0_crc[31:16];
    assign _1785 = { _607,
                     _1784 };
    assign _1786 = _1536 ? _1785 : _1781;
    assign _1788 = _1534 ? _1787 : _1786;
    assign _1789 = _1532 ? _1788 : _1781;
    assign _1782 = _1227 == _506;
    assign _1790 = _1782 ? _1789 : _1781;
    assign _1770 = _1750[15:15];
    assign _1769 = _1750[14:14];
    assign _1768 = _1750[13:13];
    assign _1767 = _1750[12:12];
    assign _1766 = _1750[11:11];
    assign _1765 = _1750[10:10];
    assign _1764 = _1750[9:9];
    assign _1763 = _1750[8:8];
    assign _1762 = _1750[7:7];
    assign _1761 = _1750[6:6];
    assign _1760 = _1750[5:5];
    assign _1759 = _1750[4:4];
    assign _1758 = _1750[3:3];
    assign _1757 = _1750[2:2];
    assign _1756 = _1750[1:1];
    assign _1755 = _1750[0:0];
    assign _1752 = 5'b00001;
    assign _1753 = _1435 - _1752;
    assign _1754 = _1753[3:0];
    always @* begin
        case (_1754)
        0:
            _1771 <= _1755;
        1:
            _1771 <= _1756;
        2:
            _1771 <= _1757;
        3:
            _1771 <= _1758;
        4:
            _1771 <= _1759;
        5:
            _1771 <= _1760;
        6:
            _1771 <= _1761;
        7:
            _1771 <= _1762;
        8:
            _1771 <= _1763;
        9:
            _1771 <= _1764;
        10:
            _1771 <= _1765;
        11:
            _1771 <= _1766;
        12:
            _1771 <= _1767;
        13:
            _1771 <= _1768;
        14:
            _1771 <= _1769;
        default:
            _1771 <= _1770;
        endcase
    end
    assign _1749 = _1748 & _1594;
    assign _1750 = _1548 ? _1749 : _1626;
    assign _1751 = _1750[0:0];
    assign _1565 = _1548 ? _1564 : _1563;
    assign _1772 = _1565 ? _1771 : _1751;
    assign _1562 = t0_crc[0:0];
    assign _1773 = _1562 ^ _1772;
    assign _1774 = { _1773,
                     _1773 };
    assign _1775 = { _1774,
                     _1774 };
    assign _1776 = { _1775,
                     _1775 };
    assign _1777 = { _1776,
                     _1776 };
    assign _1778 = { _1777,
                     _1777 };
    assign _1510 = 7'b1100001;
    assign _1511 = _434 == _1510;
    assign _1509 = _428 & _432;
    assign _1512 = _1509 & _1511;
    assign _1513 = _1512 & _1189;
    assign _1514 = _1513 ? _464 : cfg_t0_crc_poly_lo;
    assign _25 = _1514;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_crc_poly_lo <= _607;
        else
            cfg_t0_crc_poly_lo <= _25;
    end
    assign _1516 = 7'b1100010;
    assign _1517 = _434 == _1516;
    assign _1515 = _428 & _432;
    assign _1518 = _1515 & _1517;
    assign _1519 = _1518 & _1189;
    assign _1520 = _1519 ? _464 : cfg_t0_crc_poly_hi;
    assign _26 = _1520;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_crc_poly_hi <= _607;
        else
            cfg_t0_crc_poly_hi <= _26;
    end
    assign _1561 = { cfg_t0_crc_poly_hi,
                     cfg_t0_crc_poly_lo };
    assign _1779 = _1561 & _1778;
    assign _1559 = t0_crc[31:1];
    assign _1560 = { _1171,
                     _1559 };
    assign _1780 = _1560 ^ _1779;
    assign _1552 = _1227 == _512;
    assign _1550 = _1227 == _510;
    assign _1548 = cfg_t0_shift[5:5];
    assign _1553 = _1548 ? _1552 : _1550;
    assign _1536 = _1529 == _504;
    assign _1537 = _1536 ? gnd : t0_crc_run;
    assign _1534 = _1526 == _504;
    assign _1539 = _1534 ? _1489 : _1537;
    assign _1540 = _1532 ? _1539 : t0_crc_run;
    assign _1525 = _1227 == _506;
    assign _1541 = _1525 ? _1540 : t0_crc_run;
    assign _1542 = _1445 ? _1541 : t0_crc_run;
    assign _1543 = _1222 ? t0_crc_run : _1542;
    assign _1544 = _1216 ? t0_crc_run : _1543;
    assign _1546 = _1210 ? _1489 : _1544;
    assign _27 = _1546;
    assign _28 = _27;
    always @(posedge _268) begin
        if (_266)
            t0_crc_run <= _1171;
        else
            t0_crc_run <= _28;
    end
    assign _1547 = _1445 & t0_crc_run;
    assign _1554 = _1547 & _1553;
    assign _1781 = _1554 ? _1780 : t0_crc;
    assign _1791 = _1445 ? _1790 : _1781;
    assign _1792 = _1222 ? t0_crc : _1791;
    assign _1793 = _1216 ? t0_crc : _1792;
    assign _1794 = _1210 ? _1787 : _1793;
    assign _29 = _1794;
    assign _30 = _29;
    always @(posedge _268) begin
        if (_266)
            t0_crc <= _1556;
        else
            t0_crc <= _30;
    end
    assign _2233 = t0_crc ^ _2232;
    assign _2234 = _2233[15:0];
    assign _1367 = _1290[0:0];
    assign _1365 = _1360 == _502;
    assign _1366 = _1231 & _1365;
    assign _1368 = _1366 ? smp_strobe : _1367;
    assign _1360 = _1232 + _1233;
    assign _1362 = _1360 == _516;
    assign _1363 = _1231 & _1362;
    assign _1369 = _1363 ? smp_data : _1368;
    assign _1357 = _1290[1:1];
    assign _1355 = _1350 == _516;
    assign _1356 = _1231 & _1355;
    assign _1358 = _1356 ? smp_strobe : _1357;
    assign _1350 = _1232 + _1233;
    assign _1352 = _1350 == _514;
    assign _1353 = _1231 & _1352;
    assign _1359 = _1353 ? smp_data : _1358;
    assign _1347 = _1290[2:2];
    assign _1345 = _1340 == _514;
    assign _1346 = _1231 & _1345;
    assign _1348 = _1346 ? smp_strobe : _1347;
    assign _1340 = _1232 + _1233;
    assign _1342 = _1340 == _512;
    assign _1343 = _1231 & _1342;
    assign _1349 = _1343 ? smp_data : _1348;
    assign _1337 = _1290[3:3];
    assign _1335 = _1330 == _512;
    assign _1336 = _1231 & _1335;
    assign _1338 = _1336 ? smp_strobe : _1337;
    assign _1330 = _1232 + _1233;
    assign _1332 = _1330 == _510;
    assign _1333 = _1231 & _1332;
    assign _1339 = _1333 ? smp_data : _1338;
    assign _1327 = _1290[4:4];
    assign _1325 = _1320 == _510;
    assign _1326 = _1231 & _1325;
    assign _1328 = _1326 ? smp_strobe : _1327;
    assign _1320 = _1232 + _1233;
    assign _1322 = _1320 == _508;
    assign _1323 = _1231 & _1322;
    assign _1329 = _1323 ? smp_data : _1328;
    assign _1317 = _1290[5:5];
    assign _1315 = _1310 == _508;
    assign _1316 = _1231 & _1315;
    assign _1318 = _1316 ? smp_strobe : _1317;
    assign _1310 = _1232 + _1233;
    assign _1312 = _1310 == _506;
    assign _1313 = _1231 & _1312;
    assign _1319 = _1313 ? smp_data : _1318;
    assign _1307 = _1290[6:6];
    assign _1305 = _1300 == _506;
    assign _1306 = _1231 & _1305;
    assign _1308 = _1306 ? smp_strobe : _1307;
    assign _1300 = _1232 + _1233;
    assign _1302 = _1300 == _504;
    assign _1303 = _1231 & _1302;
    assign _1309 = _1303 ? smp_data : _1308;
    assign _1959 = _1958 ? _1952 : smp_data;
    assign _1952 = _1951 ? _1898 : smp_data;
    assign _1953 = _1948 ? _1917 : _1952;
    assign _1960 = _1799 ? _1959 : _1953;
    assign _1961 = _1231 ? _1960 : _1171;
    assign _31 = _1961;
    always @(posedge _268) begin
        if (_266)
            smp_data <= _1171;
        else
            smp_data <= _31;
    end
    assign _2048 = _1958 ? _1951 : smp_strobe;
    assign _1946 = ~ _1945;
    assign _1947 = _1944 | _1946;
    assign _1948 = _1925 & _1947;
    assign _1945 = cfg_smp_ctrl[5:5];
    assign _1949 = ~ _1945;
    assign _1985 = _1958 ? _1944 : smp_synced;
    assign _1981 = _1974 == cfg_smp_sync;
    assign _1982 = _1925 & _1981;
    assign _1966 = _464[7:0];
    assign _1963 = 7'b1101110;
    assign _1964 = _434 == _1963;
    assign _1962 = _428 & _432;
    assign _1965 = _1962 & _1964;
    assign _1967 = _1965 ? _1966 : cfg_smp_sync;
    assign _32 = _1967;
    always @(posedge _268) begin
        if (_266)
            cfg_smp_sync <= _283;
        else
            cfg_smp_sync <= _32;
    end
    assign _1977 = _1958 ? _1972 : smp_history;
    assign _1973 = _1972[7:1];
    assign _1974 = { _1917,
                     _1973 };
    assign _1971 = _1935 ? _1940 : smp_history;
    assign _1972 = _1861 ? _1971 : _283;
    assign _1922 = ~ _1921;
    assign _1915 = _1913 == _1914;
    assign _1888 = _1886 == _516;
    assign _1889 = ~ _1888;
    assign _1890 = _1885 & _1889;
    assign _1916 = _1890 & _1915;
    assign _1923 = _1916 & _1922;
    assign _1924 = ~ _1923;
    assign _1925 = _1885 & _1924;
    assign _1975 = _1925 ? _1974 : _1972;
    assign _1976 = _1876 ? _1975 : _283;
    assign _1978 = _1799 ? _1977 : _1976;
    assign _1979 = _1231 ? _1978 : _283;
    assign _33 = _1979;
    always @(posedge _268) begin
        if (_266)
            smp_history <= _283;
        else
            smp_history <= _33;
    end
    assign _1939 = smp_history[7:1];
    assign _1940 = { _1898,
                     _1939 };
    assign _1941 = _1940 == cfg_smp_sync;
    assign _1942 = _1935 & _1941;
    assign _1943 = smp_synced | _1942;
    assign _1944 = _1861 & _1943;
    assign _1983 = _1944 | _1982;
    assign _1984 = _1876 & _1983;
    assign _1986 = _1799 ? _1985 : _1984;
    assign _1987 = _1231 ? _1986 : _1171;
    assign _34 = _1987;
    always @(posedge _268) begin
        if (_266)
            smp_synced <= _1171;
        else
            smp_synced <= _34;
    end
    assign _1950 = smp_synced | _1949;
    assign _1932 = ~ _1903;
    assign _2005 = _1958 ? _1913 : smp_run;
    assign _2000 = _1913 + _8493;
    assign _1914 = { gnd,
                     _1886 };
    assign _1997 = _1914 < _1913;
    assign _1998 = ~ _1997;
    assign _2001 = _1998 ? _2000 : _1913;
    assign _1920 = _1917 ^ _1919;
    assign _1921 = ~ _1920;
    assign _2002 = _1921 ? _2001 : _8493;
    assign _1909 = smp_run + _8493;
    assign _1905 = { gnd,
                     _1886 };
    assign _1906 = _1905 < smp_run;
    assign _1907 = ~ _1906;
    assign _1910 = _1907 ? _1909 : smp_run;
    assign _1991 = _1958 ? _1919 : smp_slevel;
    assign _1917 = smp_mid ^ _1897;
    assign _1918 = _1893 ? _1898 : smp_slevel;
    assign _1919 = _1861 & _1918;
    assign _1989 = _1885 ? _1917 : _1919;
    assign _1990 = _1876 & _1989;
    assign _1992 = _1799 ? _1991 : _1990;
    assign _1993 = _1231 ? _1992 : _1171;
    assign _35 = _1993;
    always @(posedge _268) begin
        if (_266)
            smp_slevel <= _1171;
        else
            smp_slevel <= _35;
    end
    assign _1897 = cfg_smp_ctrl[4:4];
    assign _1898 = _1823 ^ _1897;
    assign _1902 = _1898 ^ smp_slevel;
    assign _1903 = ~ _1902;
    assign _1911 = _1903 ? _1910 : _8493;
    assign _1912 = _1893 ? _1911 : smp_run;
    assign _1913 = _1861 ? _1912 : _1131;
    assign _1884 = _1882 == _1883;
    assign _1885 = _1876 & _1884;
    assign _2003 = _1885 ? _2002 : _1913;
    assign _2004 = _1876 ? _2003 : _1131;
    assign _2006 = _1799 ? _2005 : _2004;
    assign _2007 = _1231 ? _2006 : _1131;
    assign _36 = _2007;
    always @(posedge _268) begin
        if (_266)
            smp_run <= _1131;
        else
            smp_run <= _36;
    end
    assign _1930 = smp_run == _1905;
    assign _1886 = cfg_smp_pre[15:13];
    assign _1927 = _1886 == _516;
    assign _1928 = ~ _1927;
    assign _1929 = _1893 & _1928;
    assign _1931 = _1929 & _1930;
    assign _1933 = _1931 & _1932;
    assign _1934 = ~ _1933;
    assign _1883 = cfg_smp_time[9:5];
    assign _1892 = _1854 == _1883;
    assign _1860 = _1838 ? _1848 : smp_carrier;
    assign _1830 = 5'b00000;
    assign _2030 = _1958 ? _1854 : smp_phase;
    assign _1879 = _1854 + _1752;
    assign _1880 = _1859 ? _1854 : _1879;
    assign _1832 = cfg_smp_time[4:0];
    assign _1851 = smp_phase + _1752;
    assign _1852 = _1838 ? smp_phase : _1851;
    assign _1846 = smp_missed < _1840;
    assign _1847 = _1842 | _1846;
    assign _2020 = _1958 ? _1861 : smp_carrier;
    assign _1868 = smp_missed + _514;
    assign _2016 = _1958 ? _1871 : smp_missed;
    assign _2012 = _1871 + _514;
    assign _2009 = ~ _1864;
    assign _2010 = _1874 & _2009;
    assign _2013 = _2010 ? _2012 : _1871;
    assign _2015 = _1857 ? _516 : _2013;
    assign _2017 = _1799 ? _2016 : _2015;
    assign _2018 = _1231 ? _2017 : _516;
    assign _37 = _2018;
    always @(posedge _268) begin
        if (_266)
            smp_missed <= _516;
        else
            smp_missed <= _37;
    end
    assign _1842 = _1840 == _502;
    assign _1865 = ~ _1842;
    assign _1866 = _1848 & _1865;
    assign _1869 = _1866 ? _1868 : smp_missed;
    assign _1871 = _1835 ? _516 : _1869;
    assign _1872 = _1871 < _1840;
    assign _1840 = cfg_smp_ctrl[8:6];
    assign _1864 = _1840 == _502;
    assign _1873 = _1864 | _1872;
    assign _1862 = _1859 & _1861;
    assign _1874 = _1862 & _1873;
    assign _1858 = _1854 < _1836;
    assign _1859 = ~ _1858;
    assign _1875 = _1859 ? _1874 : _1861;
    assign _1876 = _1857 | _1875;
    assign _2021 = _1799 ? _2020 : _1876;
    assign _2022 = _1231 ? _2021 : _1171;
    assign _38 = _2022;
    always @(posedge _268) begin
        if (_266)
            smp_carrier <= _1171;
        else
            smp_carrier <= _38;
    end
    assign _2027 = _464[14:0];
    assign _2024 = 7'b1101101;
    assign _2025 = _434 == _2024;
    assign _2023 = _428 & _432;
    assign _2026 = _2023 & _2025;
    assign _2028 = _2026 ? _2027 : cfg_smp_time;
    assign _39 = _2028;
    always @(posedge _268) begin
        if (_266)
            cfg_smp_time <= _1069;
        else
            cfg_smp_time <= _39;
    end
    assign _1836 = cfg_smp_time[14:10];
    assign _1837 = smp_phase < _1836;
    assign _1838 = ~ _1837;
    assign _1839 = _1838 & smp_carrier;
    assign _1848 = _1839 & _1847;
    assign _1849 = _1835 | _1848;
    assign _1854 = _1849 ? _1830 : _1852;
    assign _1855 = _1854 < _1832;
    assign _1856 = ~ _1855;
    assign _1824 = smp_mid ^ _1823;
    assign _1857 = _1824 & _1856;
    assign _1877 = _1857 | _1874;
    assign _1882 = _1877 ? _1830 : _1880;
    assign _2031 = _1799 ? _2030 : _1882;
    assign _2032 = _1231 ? _2031 : _1830;
    assign _40 = _2032;
    always @(posedge _268) begin
        if (_266)
            smp_phase <= _1830;
        else
            smp_phase <= _40;
    end
    assign _1833 = smp_phase < _1832;
    assign _1834 = ~ _1833;
    assign _2036 = smp_pre + _8605;
    assign _2037 = _2036 < _1796;
    assign _2038 = ~ _2037;
    assign _2040 = _2038 ? _1063 : _2036;
    assign _2041 = _1799 ? _2040 : _1063;
    assign _2042 = _1231 ? _2041 : _1063;
    assign _41 = _2042;
    always @(posedge _268) begin
        if (_266)
            smp_pre <= _1063;
        else
            smp_pre <= _41;
    end
    assign _1958 = smp_pre == _1063;
    assign _2044 = _1958 ? _1823 : smp_last;
    assign _1807 = _237[7:7];
    assign _1806 = _237[6:6];
    assign _1805 = _237[5:5];
    assign _1804 = _237[4:4];
    assign _1803 = _237[3:3];
    assign _1802 = _237[2:2];
    assign _1801 = _237[1:1];
    assign _1800 = _237[0:0];
    always @* begin
        case (_1232)
        0:
            _1808 <= _1800;
        1:
            _1808 <= _1801;
        2:
            _1808 <= _1802;
        3:
            _1808 <= _1803;
        4:
            _1808 <= _1804;
        5:
            _1808 <= _1805;
        6:
            _1808 <= _1806;
        default:
            _1808 <= _1807;
        endcase
    end
    always @(negedge _268) begin
        if (_266)
            smp_fall <= _1171;
        else
            smp_fall <= _1808;
    end
    always @(posedge _268) begin
        if (_266)
            smp_mid <= _1171;
        else
            smp_mid <= smp_fall;
    end
    assign _2045 = _1799 ? _2044 : smp_mid;
    assign _2046 = _1231 ? _2045 : _1171;
    assign _42 = _2046;
    always @(posedge _268) begin
        if (_266)
            smp_last <= _1171;
        else
            smp_last <= _42;
    end
    assign _1822 = pins_sync2[7:7];
    assign _1821 = pins_sync2[6:6];
    assign _1820 = pins_sync2[5:5];
    assign _1819 = pins_sync2[4:4];
    assign _1818 = pins_sync2[3:3];
    assign _1817 = pins_sync2[2:2];
    assign _1816 = pins_sync2[1:1];
    assign _1815 = pins_sync2[0:0];
    always @* begin
        case (_1232)
        0:
            _1823 <= _1815;
        1:
            _1823 <= _1816;
        2:
            _1823 <= _1817;
        3:
            _1823 <= _1818;
        4:
            _1823 <= _1819;
        5:
            _1823 <= _1820;
        6:
            _1823 <= _1821;
        default:
            _1823 <= _1822;
        endcase
    end
    assign _1828 = _1823 ^ smp_last;
    assign _1835 = _1828 & _1834;
    assign _1861 = _1835 | _1860;
    assign _1893 = _1861 & _1892;
    assign _1935 = _1893 & _1934;
    assign _1951 = _1935 & _1950;
    assign _2047 = _1951 | _1948;
    assign _1796 = cfg_smp_pre[9:0];
    assign _1798 = _1796 == _1063;
    assign _1799 = ~ _1798;
    assign _2049 = _1799 ? _2048 : _2047;
    assign _2050 = _1231 & _2049;
    assign _43 = _2050;
    always @(posedge _268) begin
        if (_266)
            smp_strobe <= _1171;
        else
            smp_strobe <= _43;
    end
    assign _1288 = _1287 & _1286;
    assign _1287 = pin_out[0:0];
    assign _1286 = _1250[0:0];
    assign _1285 = cfg_pin_modes[1:0];
    always @* begin
        case (_1285)
        0:
            _1289 <= _1286;
        1:
            _1289 <= _1287;
        2:
            _1289 <= _1288;
        default:
            _1289 <= _1286;
        endcase
    end
    assign _1283 = _1282 & _1281;
    assign _1282 = pin_out[1:1];
    assign _1281 = _1250[1:1];
    assign _1280 = cfg_pin_modes[3:2];
    always @* begin
        case (_1280)
        0:
            _1284 <= _1281;
        1:
            _1284 <= _1282;
        2:
            _1284 <= _1283;
        default:
            _1284 <= _1281;
        endcase
    end
    assign _1278 = _1277 & _1276;
    assign _1277 = pin_out[2:2];
    assign _1276 = _1250[2:2];
    assign _1275 = cfg_pin_modes[5:4];
    always @* begin
        case (_1275)
        0:
            _1279 <= _1276;
        1:
            _1279 <= _1277;
        2:
            _1279 <= _1278;
        default:
            _1279 <= _1276;
        endcase
    end
    assign _1273 = _1272 & _1271;
    assign _1272 = pin_out[3:3];
    assign _1271 = _1250[3:3];
    assign _1270 = cfg_pin_modes[7:6];
    always @* begin
        case (_1270)
        0:
            _1274 <= _1271;
        1:
            _1274 <= _1272;
        2:
            _1274 <= _1273;
        default:
            _1274 <= _1271;
        endcase
    end
    assign _1268 = _1267 & _1266;
    assign _1267 = pin_out[4:4];
    assign _1266 = _1250[4:4];
    assign _1265 = cfg_pin_modes[9:8];
    always @* begin
        case (_1265)
        0:
            _1269 <= _1266;
        1:
            _1269 <= _1267;
        2:
            _1269 <= _1268;
        default:
            _1269 <= _1266;
        endcase
    end
    assign _1263 = _1262 & _1261;
    assign _1262 = pin_out[5:5];
    assign _1261 = _1250[5:5];
    assign _1260 = cfg_pin_modes[11:10];
    always @* begin
        case (_1260)
        0:
            _1264 <= _1261;
        1:
            _1264 <= _1262;
        2:
            _1264 <= _1263;
        default:
            _1264 <= _1261;
        endcase
    end
    assign _1258 = _1257 & _1256;
    assign _1257 = pin_out[6:6];
    assign _1256 = _1250[6:6];
    assign _1255 = cfg_pin_modes[13:12];
    always @* begin
        case (_1255)
        0:
            _1259 <= _1256;
        1:
            _1259 <= _1257;
        2:
            _1259 <= _1258;
        default:
            _1259 <= _1256;
        endcase
    end
    assign _1253 = _1252 & _1251;
    assign _8323 = _8196[7:7];
    assign _8322 = _8196[6:6];
    assign _8321 = _8196[5:5];
    assign _8320 = _8196[4:4];
    assign _8319 = _8196[3:3];
    assign _8318 = _8196[2:2];
    assign _8317 = _8196[1:1];
    assign _8316 = _8196[0:0];
    always @* begin
        case (_8310)
        0:
            _8324 <= _8316;
        1:
            _8324 <= _8317;
        2:
            _8324 <= _8318;
        3:
            _8324 <= _8319;
        4:
            _8324 <= _8320;
        5:
            _8324 <= _8321;
        6:
            _8324 <= _8322;
        default:
            _8324 <= _8323;
        endcase
    end
    assign _8315 = _8177[0:0];
    assign _8313 = { _8568,
                     _7737 };
    assign _8310 = _516 - _7774;
    assign _8311 = { gnd,
                     _8310 };
    assign _8314 = _8311 < _8313;
    assign _8325 = _8314 ? _8324 : _8315;
    assign _8306 = _8196[7:7];
    assign _8305 = _8196[6:6];
    assign _8304 = _8196[5:5];
    assign _8303 = _8196[4:4];
    assign _8302 = _8196[3:3];
    assign _8301 = _8196[2:2];
    assign _8300 = _8196[1:1];
    assign _8299 = _8196[0:0];
    always @* begin
        case (_8293)
        0:
            _8307 <= _8299;
        1:
            _8307 <= _8300;
        2:
            _8307 <= _8301;
        3:
            _8307 <= _8302;
        4:
            _8307 <= _8303;
        5:
            _8307 <= _8304;
        6:
            _8307 <= _8305;
        default:
            _8307 <= _8306;
        endcase
    end
    assign _8298 = _8177[1:1];
    assign _8296 = { _8568,
                     _7737 };
    assign _8293 = _514 - _7774;
    assign _8294 = { gnd,
                     _8293 };
    assign _8297 = _8294 < _8296;
    assign _8308 = _8297 ? _8307 : _8298;
    assign _8289 = _8196[7:7];
    assign _8288 = _8196[6:6];
    assign _8287 = _8196[5:5];
    assign _8286 = _8196[4:4];
    assign _8285 = _8196[3:3];
    assign _8284 = _8196[2:2];
    assign _8283 = _8196[1:1];
    assign _8282 = _8196[0:0];
    always @* begin
        case (_8276)
        0:
            _8290 <= _8282;
        1:
            _8290 <= _8283;
        2:
            _8290 <= _8284;
        3:
            _8290 <= _8285;
        4:
            _8290 <= _8286;
        5:
            _8290 <= _8287;
        6:
            _8290 <= _8288;
        default:
            _8290 <= _8289;
        endcase
    end
    assign _8281 = _8177[2:2];
    assign _8279 = { _8568,
                     _7737 };
    assign _8276 = _512 - _7774;
    assign _8277 = { gnd,
                     _8276 };
    assign _8280 = _8277 < _8279;
    assign _8291 = _8280 ? _8290 : _8281;
    assign _8272 = _8196[7:7];
    assign _8271 = _8196[6:6];
    assign _8270 = _8196[5:5];
    assign _8269 = _8196[4:4];
    assign _8268 = _8196[3:3];
    assign _8267 = _8196[2:2];
    assign _8266 = _8196[1:1];
    assign _8265 = _8196[0:0];
    always @* begin
        case (_8259)
        0:
            _8273 <= _8265;
        1:
            _8273 <= _8266;
        2:
            _8273 <= _8267;
        3:
            _8273 <= _8268;
        4:
            _8273 <= _8269;
        5:
            _8273 <= _8270;
        6:
            _8273 <= _8271;
        default:
            _8273 <= _8272;
        endcase
    end
    assign _8264 = _8177[3:3];
    assign _8262 = { _8568,
                     _7737 };
    assign _8259 = _510 - _7774;
    assign _8260 = { gnd,
                     _8259 };
    assign _8263 = _8260 < _8262;
    assign _8274 = _8263 ? _8273 : _8264;
    assign _8255 = _8196[7:7];
    assign _8254 = _8196[6:6];
    assign _8253 = _8196[5:5];
    assign _8252 = _8196[4:4];
    assign _8251 = _8196[3:3];
    assign _8250 = _8196[2:2];
    assign _8249 = _8196[1:1];
    assign _8248 = _8196[0:0];
    always @* begin
        case (_8242)
        0:
            _8256 <= _8248;
        1:
            _8256 <= _8249;
        2:
            _8256 <= _8250;
        3:
            _8256 <= _8251;
        4:
            _8256 <= _8252;
        5:
            _8256 <= _8253;
        6:
            _8256 <= _8254;
        default:
            _8256 <= _8255;
        endcase
    end
    assign _8247 = _8177[4:4];
    assign _8245 = { _8568,
                     _7737 };
    assign _8242 = _508 - _7774;
    assign _8243 = { gnd,
                     _8242 };
    assign _8246 = _8243 < _8245;
    assign _8257 = _8246 ? _8256 : _8247;
    assign _8238 = _8196[7:7];
    assign _8237 = _8196[6:6];
    assign _8236 = _8196[5:5];
    assign _8235 = _8196[4:4];
    assign _8234 = _8196[3:3];
    assign _8233 = _8196[2:2];
    assign _8232 = _8196[1:1];
    assign _8231 = _8196[0:0];
    always @* begin
        case (_8225)
        0:
            _8239 <= _8231;
        1:
            _8239 <= _8232;
        2:
            _8239 <= _8233;
        3:
            _8239 <= _8234;
        4:
            _8239 <= _8235;
        5:
            _8239 <= _8236;
        6:
            _8239 <= _8237;
        default:
            _8239 <= _8238;
        endcase
    end
    assign _8230 = _8177[5:5];
    assign _8228 = { _8568,
                     _7737 };
    assign _8225 = _506 - _7774;
    assign _8226 = { gnd,
                     _8225 };
    assign _8229 = _8226 < _8228;
    assign _8240 = _8229 ? _8239 : _8230;
    assign _8221 = _8196[7:7];
    assign _8220 = _8196[6:6];
    assign _8219 = _8196[5:5];
    assign _8218 = _8196[4:4];
    assign _8217 = _8196[3:3];
    assign _8216 = _8196[2:2];
    assign _8215 = _8196[1:1];
    assign _8214 = _8196[0:0];
    always @* begin
        case (_8208)
        0:
            _8222 <= _8214;
        1:
            _8222 <= _8215;
        2:
            _8222 <= _8216;
        3:
            _8222 <= _8217;
        4:
            _8222 <= _8218;
        5:
            _8222 <= _8219;
        6:
            _8222 <= _8220;
        default:
            _8222 <= _8221;
        endcase
    end
    assign _8213 = _8177[6:6];
    assign _8211 = { _8568,
                     _7737 };
    assign _8208 = _504 - _7774;
    assign _8209 = { gnd,
                     _8208 };
    assign _8212 = _8209 < _8211;
    assign _8223 = _8212 ? _8222 : _8213;
    assign _8204 = _8196[7:7];
    assign _8203 = _8196[6:6];
    assign _8202 = _8196[5:5];
    assign _8201 = _8196[4:4];
    assign _8200 = _8196[3:3];
    assign _8199 = _8196[2:2];
    assign _8198 = _8196[1:1];
    assign _8191 = _8189[3:2];
    assign _8192 = { _8568,
                     _8191 };
    assign _8187 = _7736[3:1];
    assign _8188 = { _1171,
                     _8187 };
    assign _8185 = _8182[0:0];
    assign _8189 = _8185 ? _8188 : _7736;
    assign _8184 = _8182[1:1];
    assign _8193 = _8184 ? _8192 : _8189;
    assign _8181 = { gnd,
                     _7737 };
    assign _8182 = _508 - _8181;
    assign _8183 = _8182[2:2];
    assign _8195 = _8183 ? _1131 : _8193;
    assign _8196 = { _1131,
                     _8195 };
    assign _8197 = _8196[0:0];
    always @* begin
        case (_7775)
        0:
            _8205 <= _8197;
        1:
            _8205 <= _8198;
        2:
            _8205 <= _8199;
        3:
            _8205 <= _8200;
        4:
            _8205 <= _8201;
        5:
            _8205 <= _8202;
        6:
            _8205 <= _8203;
        default:
            _8205 <= _8204;
        endcase
    end
    assign _8173 = _4709[7:7];
    assign _8172 = _4709[6:6];
    assign _8171 = _4709[5:5];
    assign _8170 = _4709[4:4];
    assign _8169 = _4709[3:3];
    assign _8168 = _4709[2:2];
    assign _8167 = _4709[1:1];
    assign _8166 = _4709[0:0];
    always @* begin
        case (_8162)
        0:
            _8174 <= _8166;
        1:
            _8174 <= _8167;
        2:
            _8174 <= _8168;
        3:
            _8174 <= _8169;
        4:
            _8174 <= _8170;
        5:
            _8174 <= _8171;
        6:
            _8174 <= _8172;
        default:
            _8174 <= _8173;
        endcase
    end
    assign _8165 = _63[0:0];
    assign _8162 = _516 - _7925;
    assign _8163 = { _8568,
                     _8162 };
    assign _8164 = _8163 < _4518;
    assign _8175 = _8164 ? _8174 : _8165;
    assign _8157 = _4709[7:7];
    assign _8156 = _4709[6:6];
    assign _8155 = _4709[5:5];
    assign _8154 = _4709[4:4];
    assign _8153 = _4709[3:3];
    assign _8152 = _4709[2:2];
    assign _8151 = _4709[1:1];
    assign _8150 = _4709[0:0];
    always @* begin
        case (_8146)
        0:
            _8158 <= _8150;
        1:
            _8158 <= _8151;
        2:
            _8158 <= _8152;
        3:
            _8158 <= _8153;
        4:
            _8158 <= _8154;
        5:
            _8158 <= _8155;
        6:
            _8158 <= _8156;
        default:
            _8158 <= _8157;
        endcase
    end
    assign _8149 = _63[1:1];
    assign _8146 = _514 - _7925;
    assign _8147 = { _8568,
                     _8146 };
    assign _8148 = _8147 < _4518;
    assign _8159 = _8148 ? _8158 : _8149;
    assign _8141 = _4709[7:7];
    assign _8140 = _4709[6:6];
    assign _8139 = _4709[5:5];
    assign _8138 = _4709[4:4];
    assign _8137 = _4709[3:3];
    assign _8136 = _4709[2:2];
    assign _8135 = _4709[1:1];
    assign _8134 = _4709[0:0];
    always @* begin
        case (_8130)
        0:
            _8142 <= _8134;
        1:
            _8142 <= _8135;
        2:
            _8142 <= _8136;
        3:
            _8142 <= _8137;
        4:
            _8142 <= _8138;
        5:
            _8142 <= _8139;
        6:
            _8142 <= _8140;
        default:
            _8142 <= _8141;
        endcase
    end
    assign _8133 = _63[2:2];
    assign _8130 = _512 - _7925;
    assign _8131 = { _8568,
                     _8130 };
    assign _8132 = _8131 < _4518;
    assign _8143 = _8132 ? _8142 : _8133;
    assign _8125 = _4709[7:7];
    assign _8124 = _4709[6:6];
    assign _8123 = _4709[5:5];
    assign _8122 = _4709[4:4];
    assign _8121 = _4709[3:3];
    assign _8120 = _4709[2:2];
    assign _8119 = _4709[1:1];
    assign _8118 = _4709[0:0];
    always @* begin
        case (_8114)
        0:
            _8126 <= _8118;
        1:
            _8126 <= _8119;
        2:
            _8126 <= _8120;
        3:
            _8126 <= _8121;
        4:
            _8126 <= _8122;
        5:
            _8126 <= _8123;
        6:
            _8126 <= _8124;
        default:
            _8126 <= _8125;
        endcase
    end
    assign _8117 = _63[3:3];
    assign _8114 = _510 - _7925;
    assign _8115 = { _8568,
                     _8114 };
    assign _8116 = _8115 < _4518;
    assign _8127 = _8116 ? _8126 : _8117;
    assign _8109 = _4709[7:7];
    assign _8108 = _4709[6:6];
    assign _8107 = _4709[5:5];
    assign _8106 = _4709[4:4];
    assign _8105 = _4709[3:3];
    assign _8104 = _4709[2:2];
    assign _8103 = _4709[1:1];
    assign _8102 = _4709[0:0];
    always @* begin
        case (_8098)
        0:
            _8110 <= _8102;
        1:
            _8110 <= _8103;
        2:
            _8110 <= _8104;
        3:
            _8110 <= _8105;
        4:
            _8110 <= _8106;
        5:
            _8110 <= _8107;
        6:
            _8110 <= _8108;
        default:
            _8110 <= _8109;
        endcase
    end
    assign _8101 = _63[4:4];
    assign _8098 = _508 - _7925;
    assign _8099 = { _8568,
                     _8098 };
    assign _8100 = _8099 < _4518;
    assign _8111 = _8100 ? _8110 : _8101;
    assign _8093 = _4709[7:7];
    assign _8092 = _4709[6:6];
    assign _8091 = _4709[5:5];
    assign _8090 = _4709[4:4];
    assign _8089 = _4709[3:3];
    assign _8088 = _4709[2:2];
    assign _8087 = _4709[1:1];
    assign _8086 = _4709[0:0];
    always @* begin
        case (_8082)
        0:
            _8094 <= _8086;
        1:
            _8094 <= _8087;
        2:
            _8094 <= _8088;
        3:
            _8094 <= _8089;
        4:
            _8094 <= _8090;
        5:
            _8094 <= _8091;
        6:
            _8094 <= _8092;
        default:
            _8094 <= _8093;
        endcase
    end
    assign _8085 = _63[5:5];
    assign _8082 = _506 - _7925;
    assign _8083 = { _8568,
                     _8082 };
    assign _8084 = _8083 < _4518;
    assign _8095 = _8084 ? _8094 : _8085;
    assign _8077 = _4709[7:7];
    assign _8076 = _4709[6:6];
    assign _8075 = _4709[5:5];
    assign _8074 = _4709[4:4];
    assign _8073 = _4709[3:3];
    assign _8072 = _4709[2:2];
    assign _8071 = _4709[1:1];
    assign _8070 = _4709[0:0];
    always @* begin
        case (_8066)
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
    assign _8069 = _63[6:6];
    assign _8066 = _504 - _7925;
    assign _8067 = { _8568,
                     _8066 };
    assign _8068 = _8067 < _4518;
    assign _8079 = _8068 ? _8078 : _8069;
    assign _8061 = _4709[7:7];
    assign _8060 = _4709[6:6];
    assign _8059 = _4709[5:5];
    assign _8058 = _4709[4:4];
    assign _8057 = _4709[3:3];
    assign _8056 = _4709[2:2];
    assign _8055 = _4709[1:1];
    assign _8054 = _4709[0:0];
    always @* begin
        case (_8050)
        0:
            _8062 <= _8054;
        1:
            _8062 <= _8055;
        2:
            _8062 <= _8056;
        3:
            _8062 <= _8057;
        4:
            _8062 <= _8058;
        5:
            _8062 <= _8059;
        6:
            _8062 <= _8060;
        default:
            _8062 <= _8061;
        endcase
    end
    assign _8053 = _63[7:7];
    assign _8050 = _502 - _7925;
    assign _8051 = { _8568,
                     _8050 };
    assign _8052 = _8051 < _4518;
    assign _8063 = _8052 ? _8062 : _8053;
    assign _8176 = { _8063,
                     _8079,
                     _8095,
                     _8111,
                     _8127,
                     _8143,
                     _8159,
                     _8175 };
    assign _8043 = _7473[7:7];
    assign _8042 = _7473[6:6];
    assign _8041 = _7473[5:5];
    assign _8040 = _7473[4:4];
    assign _8039 = _7473[3:3];
    assign _8038 = _7473[2:2];
    assign _8037 = _7473[1:1];
    assign _8036 = _7473[0:0];
    always @* begin
        case (_8032)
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
    assign _8035 = _63[0:0];
    assign _8032 = _516 - _7925;
    assign _8033 = { gnd,
                     _8032 };
    assign _8034 = _8033 < _7928;
    assign _8045 = _8034 ? _8044 : _8035;
    assign _8028 = _7473[7:7];
    assign _8027 = _7473[6:6];
    assign _8026 = _7473[5:5];
    assign _8025 = _7473[4:4];
    assign _8024 = _7473[3:3];
    assign _8023 = _7473[2:2];
    assign _8022 = _7473[1:1];
    assign _8021 = _7473[0:0];
    always @* begin
        case (_8017)
        0:
            _8029 <= _8021;
        1:
            _8029 <= _8022;
        2:
            _8029 <= _8023;
        3:
            _8029 <= _8024;
        4:
            _8029 <= _8025;
        5:
            _8029 <= _8026;
        6:
            _8029 <= _8027;
        default:
            _8029 <= _8028;
        endcase
    end
    assign _8020 = _63[1:1];
    assign _8017 = _514 - _7925;
    assign _8018 = { gnd,
                     _8017 };
    assign _8019 = _8018 < _7928;
    assign _8030 = _8019 ? _8029 : _8020;
    assign _8013 = _7473[7:7];
    assign _8012 = _7473[6:6];
    assign _8011 = _7473[5:5];
    assign _8010 = _7473[4:4];
    assign _8009 = _7473[3:3];
    assign _8008 = _7473[2:2];
    assign _8007 = _7473[1:1];
    assign _8006 = _7473[0:0];
    always @* begin
        case (_8002)
        0:
            _8014 <= _8006;
        1:
            _8014 <= _8007;
        2:
            _8014 <= _8008;
        3:
            _8014 <= _8009;
        4:
            _8014 <= _8010;
        5:
            _8014 <= _8011;
        6:
            _8014 <= _8012;
        default:
            _8014 <= _8013;
        endcase
    end
    assign _8005 = _63[2:2];
    assign _8002 = _512 - _7925;
    assign _8003 = { gnd,
                     _8002 };
    assign _8004 = _8003 < _7928;
    assign _8015 = _8004 ? _8014 : _8005;
    assign _7998 = _7473[7:7];
    assign _7997 = _7473[6:6];
    assign _7996 = _7473[5:5];
    assign _7995 = _7473[4:4];
    assign _7994 = _7473[3:3];
    assign _7993 = _7473[2:2];
    assign _7992 = _7473[1:1];
    assign _7991 = _7473[0:0];
    always @* begin
        case (_7987)
        0:
            _7999 <= _7991;
        1:
            _7999 <= _7992;
        2:
            _7999 <= _7993;
        3:
            _7999 <= _7994;
        4:
            _7999 <= _7995;
        5:
            _7999 <= _7996;
        6:
            _7999 <= _7997;
        default:
            _7999 <= _7998;
        endcase
    end
    assign _7990 = _63[3:3];
    assign _7987 = _510 - _7925;
    assign _7988 = { gnd,
                     _7987 };
    assign _7989 = _7988 < _7928;
    assign _8000 = _7989 ? _7999 : _7990;
    assign _7983 = _7473[7:7];
    assign _7982 = _7473[6:6];
    assign _7981 = _7473[5:5];
    assign _7980 = _7473[4:4];
    assign _7979 = _7473[3:3];
    assign _7978 = _7473[2:2];
    assign _7977 = _7473[1:1];
    assign _7976 = _7473[0:0];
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
    assign _7975 = _63[4:4];
    assign _7972 = _508 - _7925;
    assign _7973 = { gnd,
                     _7972 };
    assign _7974 = _7973 < _7928;
    assign _7985 = _7974 ? _7984 : _7975;
    assign _7968 = _7473[7:7];
    assign _7967 = _7473[6:6];
    assign _7966 = _7473[5:5];
    assign _7965 = _7473[4:4];
    assign _7964 = _7473[3:3];
    assign _7963 = _7473[2:2];
    assign _7962 = _7473[1:1];
    assign _7961 = _7473[0:0];
    always @* begin
        case (_7957)
        0:
            _7969 <= _7961;
        1:
            _7969 <= _7962;
        2:
            _7969 <= _7963;
        3:
            _7969 <= _7964;
        4:
            _7969 <= _7965;
        5:
            _7969 <= _7966;
        6:
            _7969 <= _7967;
        default:
            _7969 <= _7968;
        endcase
    end
    assign _7960 = _63[5:5];
    assign _7957 = _506 - _7925;
    assign _7958 = { gnd,
                     _7957 };
    assign _7959 = _7958 < _7928;
    assign _7970 = _7959 ? _7969 : _7960;
    assign _7953 = _7473[7:7];
    assign _7952 = _7473[6:6];
    assign _7951 = _7473[5:5];
    assign _7950 = _7473[4:4];
    assign _7949 = _7473[3:3];
    assign _7948 = _7473[2:2];
    assign _7947 = _7473[1:1];
    assign _7946 = _7473[0:0];
    always @* begin
        case (_7942)
        0:
            _7954 <= _7946;
        1:
            _7954 <= _7947;
        2:
            _7954 <= _7948;
        3:
            _7954 <= _7949;
        4:
            _7954 <= _7950;
        5:
            _7954 <= _7951;
        6:
            _7954 <= _7952;
        default:
            _7954 <= _7953;
        endcase
    end
    assign _7945 = _63[6:6];
    assign _7942 = _504 - _7925;
    assign _7943 = { gnd,
                     _7942 };
    assign _7944 = _7943 < _7928;
    assign _7955 = _7944 ? _7954 : _7945;
    assign _7938 = _7473[7:7];
    assign _7937 = _7473[6:6];
    assign _7936 = _7473[5:5];
    assign _7935 = _7473[4:4];
    assign _7934 = _7473[3:3];
    assign _7933 = _7473[2:2];
    assign _7932 = _7473[1:1];
    assign _7931 = _7473[0:0];
    always @* begin
        case (_7926)
        0:
            _7939 <= _7931;
        1:
            _7939 <= _7932;
        2:
            _7939 <= _7933;
        3:
            _7939 <= _7934;
        4:
            _7939 <= _7935;
        5:
            _7939 <= _7936;
        6:
            _7939 <= _7937;
        default:
            _7939 <= _7938;
        endcase
    end
    assign _7930 = _63[7:7];
    assign _7928 = cfg_t3_out_cfg[7:4];
    assign _856 = 8'b00010000;
    assign _2058 = _464[7:0];
    assign _2052 = 7'b1010010;
    assign _2053 = _434 == _2052;
    assign _2051 = _428 & _432;
    assign _2054 = _2051 & _2053;
    assign _2057 = _2054 & _2056;
    assign _2059 = _2057 ? _2058 : cfg_t3_out_cfg;
    assign _44 = _2059;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_out_cfg <= _856;
        else
            cfg_t3_out_cfg <= _44;
    end
    assign _7925 = cfg_t3_out_cfg[2:0];
    assign _7926 = _502 - _7925;
    assign _7927 = { gnd,
                     _7926 };
    assign _7929 = _7927 < _7928;
    assign _7940 = _7929 ? _7939 : _7930;
    assign _8046 = { _7940,
                     _7955,
                     _7970,
                     _7985,
                     _8000,
                     _8015,
                     _8030,
                     _8045 };
    assign _7919 = _7637[7:7];
    assign _7918 = _7637[6:6];
    assign _7917 = _7637[5:5];
    assign _7916 = _7637[4:4];
    assign _7915 = _7637[3:3];
    assign _7914 = _7637[2:2];
    assign _7913 = _7637[1:1];
    assign _7912 = _7637[0:0];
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
    assign _7911 = _63[0:0];
    assign _7908 = _516 - _7801;
    assign _7909 = { gnd,
                     _7908 };
    assign _7910 = _7909 < _7804;
    assign _7921 = _7910 ? _7920 : _7911;
    assign _7904 = _7637[7:7];
    assign _7903 = _7637[6:6];
    assign _7902 = _7637[5:5];
    assign _7901 = _7637[4:4];
    assign _7900 = _7637[3:3];
    assign _7899 = _7637[2:2];
    assign _7898 = _7637[1:1];
    assign _7897 = _7637[0:0];
    always @* begin
        case (_7893)
        0:
            _7905 <= _7897;
        1:
            _7905 <= _7898;
        2:
            _7905 <= _7899;
        3:
            _7905 <= _7900;
        4:
            _7905 <= _7901;
        5:
            _7905 <= _7902;
        6:
            _7905 <= _7903;
        default:
            _7905 <= _7904;
        endcase
    end
    assign _7896 = _63[1:1];
    assign _7893 = _514 - _7801;
    assign _7894 = { gnd,
                     _7893 };
    assign _7895 = _7894 < _7804;
    assign _7906 = _7895 ? _7905 : _7896;
    assign _7889 = _7637[7:7];
    assign _7888 = _7637[6:6];
    assign _7887 = _7637[5:5];
    assign _7886 = _7637[4:4];
    assign _7885 = _7637[3:3];
    assign _7884 = _7637[2:2];
    assign _7883 = _7637[1:1];
    assign _7882 = _7637[0:0];
    always @* begin
        case (_7878)
        0:
            _7890 <= _7882;
        1:
            _7890 <= _7883;
        2:
            _7890 <= _7884;
        3:
            _7890 <= _7885;
        4:
            _7890 <= _7886;
        5:
            _7890 <= _7887;
        6:
            _7890 <= _7888;
        default:
            _7890 <= _7889;
        endcase
    end
    assign _7881 = _63[2:2];
    assign _7878 = _512 - _7801;
    assign _7879 = { gnd,
                     _7878 };
    assign _7880 = _7879 < _7804;
    assign _7891 = _7880 ? _7890 : _7881;
    assign _7874 = _7637[7:7];
    assign _7873 = _7637[6:6];
    assign _7872 = _7637[5:5];
    assign _7871 = _7637[4:4];
    assign _7870 = _7637[3:3];
    assign _7869 = _7637[2:2];
    assign _7868 = _7637[1:1];
    assign _7867 = _7637[0:0];
    always @* begin
        case (_7863)
        0:
            _7875 <= _7867;
        1:
            _7875 <= _7868;
        2:
            _7875 <= _7869;
        3:
            _7875 <= _7870;
        4:
            _7875 <= _7871;
        5:
            _7875 <= _7872;
        6:
            _7875 <= _7873;
        default:
            _7875 <= _7874;
        endcase
    end
    assign _7866 = _63[3:3];
    assign _7863 = _510 - _7801;
    assign _7864 = { gnd,
                     _7863 };
    assign _7865 = _7864 < _7804;
    assign _7876 = _7865 ? _7875 : _7866;
    assign _7859 = _7637[7:7];
    assign _7858 = _7637[6:6];
    assign _7857 = _7637[5:5];
    assign _7856 = _7637[4:4];
    assign _7855 = _7637[3:3];
    assign _7854 = _7637[2:2];
    assign _7853 = _7637[1:1];
    assign _7852 = _7637[0:0];
    always @* begin
        case (_7848)
        0:
            _7860 <= _7852;
        1:
            _7860 <= _7853;
        2:
            _7860 <= _7854;
        3:
            _7860 <= _7855;
        4:
            _7860 <= _7856;
        5:
            _7860 <= _7857;
        6:
            _7860 <= _7858;
        default:
            _7860 <= _7859;
        endcase
    end
    assign _7851 = _63[4:4];
    assign _7848 = _508 - _7801;
    assign _7849 = { gnd,
                     _7848 };
    assign _7850 = _7849 < _7804;
    assign _7861 = _7850 ? _7860 : _7851;
    assign _7844 = _7637[7:7];
    assign _7843 = _7637[6:6];
    assign _7842 = _7637[5:5];
    assign _7841 = _7637[4:4];
    assign _7840 = _7637[3:3];
    assign _7839 = _7637[2:2];
    assign _7838 = _7637[1:1];
    assign _7837 = _7637[0:0];
    always @* begin
        case (_7833)
        0:
            _7845 <= _7837;
        1:
            _7845 <= _7838;
        2:
            _7845 <= _7839;
        3:
            _7845 <= _7840;
        4:
            _7845 <= _7841;
        5:
            _7845 <= _7842;
        6:
            _7845 <= _7843;
        default:
            _7845 <= _7844;
        endcase
    end
    assign _7836 = _63[5:5];
    assign _7833 = _506 - _7801;
    assign _7834 = { gnd,
                     _7833 };
    assign _7835 = _7834 < _7804;
    assign _7846 = _7835 ? _7845 : _7836;
    assign _7829 = _7637[7:7];
    assign _7828 = _7637[6:6];
    assign _7827 = _7637[5:5];
    assign _7826 = _7637[4:4];
    assign _7825 = _7637[3:3];
    assign _7824 = _7637[2:2];
    assign _7823 = _7637[1:1];
    assign _7822 = _7637[0:0];
    always @* begin
        case (_7818)
        0:
            _7830 <= _7822;
        1:
            _7830 <= _7823;
        2:
            _7830 <= _7824;
        3:
            _7830 <= _7825;
        4:
            _7830 <= _7826;
        5:
            _7830 <= _7827;
        6:
            _7830 <= _7828;
        default:
            _7830 <= _7829;
        endcase
    end
    assign _7821 = _63[6:6];
    assign _7818 = _504 - _7801;
    assign _7819 = { gnd,
                     _7818 };
    assign _7820 = _7819 < _7804;
    assign _7831 = _7820 ? _7830 : _7821;
    assign _7814 = _7637[7:7];
    assign _7813 = _7637[6:6];
    assign _7812 = _7637[5:5];
    assign _7811 = _7637[4:4];
    assign _7810 = _7637[3:3];
    assign _7809 = _7637[2:2];
    assign _7808 = _7637[1:1];
    assign _7807 = _7637[0:0];
    always @* begin
        case (_7802)
        0:
            _7815 <= _7807;
        1:
            _7815 <= _7808;
        2:
            _7815 <= _7809;
        3:
            _7815 <= _7810;
        4:
            _7815 <= _7811;
        5:
            _7815 <= _7812;
        6:
            _7815 <= _7813;
        default:
            _7815 <= _7814;
        endcase
    end
    assign _7806 = _63[7:7];
    assign _7804 = cfg_t3_set_cfg[7:4];
    assign _2065 = _464[7:0];
    assign _2061 = 7'b1010011;
    assign _2062 = _434 == _2061;
    assign _2060 = _428 & _432;
    assign _2063 = _2060 & _2062;
    assign _2064 = _2063 & _2056;
    assign _2066 = _2064 ? _2065 : cfg_t3_set_cfg;
    assign _45 = _2066;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_set_cfg <= _856;
        else
            cfg_t3_set_cfg <= _45;
    end
    assign _7801 = cfg_t3_set_cfg[2:0];
    assign _7802 = _502 - _7801;
    assign _7803 = { gnd,
                     _7802 };
    assign _7805 = _7803 < _7804;
    assign _7816 = _7805 ? _7815 : _7806;
    assign _7922 = { _7816,
                     _7831,
                     _7846,
                     _7861,
                     _7876,
                     _7891,
                     _7906,
                     _7921 };
    assign _4403 = _4276[7:7];
    assign _4402 = _4276[6:6];
    assign _4401 = _4276[5:5];
    assign _4400 = _4276[4:4];
    assign _4399 = _4276[3:3];
    assign _4398 = _4276[2:2];
    assign _4397 = _4276[1:1];
    assign _4396 = _4276[0:0];
    always @* begin
        case (_4390)
        0:
            _4404 <= _4396;
        1:
            _4404 <= _4397;
        2:
            _4404 <= _4398;
        3:
            _4404 <= _4399;
        4:
            _4404 <= _4400;
        5:
            _4404 <= _4401;
        6:
            _4404 <= _4402;
        default:
            _4404 <= _4403;
        endcase
    end
    assign _4395 = _4256[0:0];
    assign _4393 = { _8568,
                     _3676 };
    assign _4390 = _516 - _3672;
    assign _4391 = { gnd,
                     _4390 };
    assign _4394 = _4391 < _4393;
    assign _4405 = _4394 ? _4404 : _4395;
    assign _4386 = _4276[7:7];
    assign _4385 = _4276[6:6];
    assign _4384 = _4276[5:5];
    assign _4383 = _4276[4:4];
    assign _4382 = _4276[3:3];
    assign _4381 = _4276[2:2];
    assign _4380 = _4276[1:1];
    assign _4379 = _4276[0:0];
    always @* begin
        case (_4373)
        0:
            _4387 <= _4379;
        1:
            _4387 <= _4380;
        2:
            _4387 <= _4381;
        3:
            _4387 <= _4382;
        4:
            _4387 <= _4383;
        5:
            _4387 <= _4384;
        6:
            _4387 <= _4385;
        default:
            _4387 <= _4386;
        endcase
    end
    assign _4378 = _4256[1:1];
    assign _4376 = { _8568,
                     _3676 };
    assign _4373 = _514 - _3672;
    assign _4374 = { gnd,
                     _4373 };
    assign _4377 = _4374 < _4376;
    assign _4388 = _4377 ? _4387 : _4378;
    assign _4369 = _4276[7:7];
    assign _4368 = _4276[6:6];
    assign _4367 = _4276[5:5];
    assign _4366 = _4276[4:4];
    assign _4365 = _4276[3:3];
    assign _4364 = _4276[2:2];
    assign _4363 = _4276[1:1];
    assign _4362 = _4276[0:0];
    always @* begin
        case (_4356)
        0:
            _4370 <= _4362;
        1:
            _4370 <= _4363;
        2:
            _4370 <= _4364;
        3:
            _4370 <= _4365;
        4:
            _4370 <= _4366;
        5:
            _4370 <= _4367;
        6:
            _4370 <= _4368;
        default:
            _4370 <= _4369;
        endcase
    end
    assign _4361 = _4256[2:2];
    assign _4359 = { _8568,
                     _3676 };
    assign _4356 = _512 - _3672;
    assign _4357 = { gnd,
                     _4356 };
    assign _4360 = _4357 < _4359;
    assign _4371 = _4360 ? _4370 : _4361;
    assign _4352 = _4276[7:7];
    assign _4351 = _4276[6:6];
    assign _4350 = _4276[5:5];
    assign _4349 = _4276[4:4];
    assign _4348 = _4276[3:3];
    assign _4347 = _4276[2:2];
    assign _4346 = _4276[1:1];
    assign _4345 = _4276[0:0];
    always @* begin
        case (_4339)
        0:
            _4353 <= _4345;
        1:
            _4353 <= _4346;
        2:
            _4353 <= _4347;
        3:
            _4353 <= _4348;
        4:
            _4353 <= _4349;
        5:
            _4353 <= _4350;
        6:
            _4353 <= _4351;
        default:
            _4353 <= _4352;
        endcase
    end
    assign _4344 = _4256[3:3];
    assign _4342 = { _8568,
                     _3676 };
    assign _4339 = _510 - _3672;
    assign _4340 = { gnd,
                     _4339 };
    assign _4343 = _4340 < _4342;
    assign _4354 = _4343 ? _4353 : _4344;
    assign _4335 = _4276[7:7];
    assign _4334 = _4276[6:6];
    assign _4333 = _4276[5:5];
    assign _4332 = _4276[4:4];
    assign _4331 = _4276[3:3];
    assign _4330 = _4276[2:2];
    assign _4329 = _4276[1:1];
    assign _4328 = _4276[0:0];
    always @* begin
        case (_4322)
        0:
            _4336 <= _4328;
        1:
            _4336 <= _4329;
        2:
            _4336 <= _4330;
        3:
            _4336 <= _4331;
        4:
            _4336 <= _4332;
        5:
            _4336 <= _4333;
        6:
            _4336 <= _4334;
        default:
            _4336 <= _4335;
        endcase
    end
    assign _4327 = _4256[4:4];
    assign _4325 = { _8568,
                     _3676 };
    assign _4322 = _508 - _3672;
    assign _4323 = { gnd,
                     _4322 };
    assign _4326 = _4323 < _4325;
    assign _4337 = _4326 ? _4336 : _4327;
    assign _4318 = _4276[7:7];
    assign _4317 = _4276[6:6];
    assign _4316 = _4276[5:5];
    assign _4315 = _4276[4:4];
    assign _4314 = _4276[3:3];
    assign _4313 = _4276[2:2];
    assign _4312 = _4276[1:1];
    assign _4311 = _4276[0:0];
    always @* begin
        case (_4305)
        0:
            _4319 <= _4311;
        1:
            _4319 <= _4312;
        2:
            _4319 <= _4313;
        3:
            _4319 <= _4314;
        4:
            _4319 <= _4315;
        5:
            _4319 <= _4316;
        6:
            _4319 <= _4317;
        default:
            _4319 <= _4318;
        endcase
    end
    assign _4310 = _4256[5:5];
    assign _4308 = { _8568,
                     _3676 };
    assign _4305 = _506 - _3672;
    assign _4306 = { gnd,
                     _4305 };
    assign _4309 = _4306 < _4308;
    assign _4320 = _4309 ? _4319 : _4310;
    assign _4301 = _4276[7:7];
    assign _4300 = _4276[6:6];
    assign _4299 = _4276[5:5];
    assign _4298 = _4276[4:4];
    assign _4297 = _4276[3:3];
    assign _4296 = _4276[2:2];
    assign _4295 = _4276[1:1];
    assign _4294 = _4276[0:0];
    always @* begin
        case (_4288)
        0:
            _4302 <= _4294;
        1:
            _4302 <= _4295;
        2:
            _4302 <= _4296;
        3:
            _4302 <= _4297;
        4:
            _4302 <= _4298;
        5:
            _4302 <= _4299;
        6:
            _4302 <= _4300;
        default:
            _4302 <= _4301;
        endcase
    end
    assign _4293 = _4256[6:6];
    assign _4291 = { _8568,
                     _3676 };
    assign _4288 = _504 - _3672;
    assign _4289 = { gnd,
                     _4288 };
    assign _4292 = _4289 < _4291;
    assign _4303 = _4292 ? _4302 : _4293;
    assign _4284 = _4276[7:7];
    assign _4283 = _4276[6:6];
    assign _4282 = _4276[5:5];
    assign _4281 = _4276[4:4];
    assign _4280 = _4276[3:3];
    assign _4279 = _4276[2:2];
    assign _4278 = _4276[1:1];
    assign _4271 = _4269[3:2];
    assign _4272 = { _8568,
                     _4271 };
    assign _4267 = _4265[3:1];
    assign _4268 = { _1171,
                     _4267 };
    assign _4264 = _4261[0:0];
    assign _4269 = _4264 ? _4268 : _4265;
    assign _4263 = _4261[1:1];
    assign _4273 = _4263 ? _4272 : _4269;
    assign _4260 = { gnd,
                     _3676 };
    assign _4261 = _508 - _4260;
    assign _4262 = _4261[2:2];
    assign _4275 = _4262 ? _1131 : _4273;
    assign _4276 = { _1131,
                     _4275 };
    assign _4277 = _4276[0:0];
    always @* begin
        case (_3673)
        0:
            _4285 <= _4277;
        1:
            _4285 <= _4278;
        2:
            _4285 <= _4279;
        3:
            _4285 <= _4280;
        4:
            _4285 <= _4281;
        5:
            _4285 <= _4282;
        6:
            _4285 <= _4283;
        default:
            _4285 <= _4284;
        endcase
    end
    assign _4252 = _4132[7:7];
    assign _4251 = _4132[6:6];
    assign _4250 = _4132[5:5];
    assign _4249 = _4132[4:4];
    assign _4248 = _4132[3:3];
    assign _4247 = _4132[2:2];
    assign _4246 = _4132[1:1];
    assign _4245 = _4132[0:0];
    always @* begin
        case (_4241)
        0:
            _4253 <= _4245;
        1:
            _4253 <= _4246;
        2:
            _4253 <= _4247;
        3:
            _4253 <= _4248;
        4:
            _4253 <= _4249;
        5:
            _4253 <= _4250;
        6:
            _4253 <= _4251;
        default:
            _4253 <= _4252;
        endcase
    end
    assign _4244 = _62[0:0];
    assign _4241 = _516 - _3918;
    assign _4242 = { _8568,
                     _4241 };
    assign _4243 = _4242 < _3751;
    assign _4254 = _4243 ? _4253 : _4244;
    assign _4236 = _4132[7:7];
    assign _4235 = _4132[6:6];
    assign _4234 = _4132[5:5];
    assign _4233 = _4132[4:4];
    assign _4232 = _4132[3:3];
    assign _4231 = _4132[2:2];
    assign _4230 = _4132[1:1];
    assign _4229 = _4132[0:0];
    always @* begin
        case (_4225)
        0:
            _4237 <= _4229;
        1:
            _4237 <= _4230;
        2:
            _4237 <= _4231;
        3:
            _4237 <= _4232;
        4:
            _4237 <= _4233;
        5:
            _4237 <= _4234;
        6:
            _4237 <= _4235;
        default:
            _4237 <= _4236;
        endcase
    end
    assign _4228 = _62[1:1];
    assign _4225 = _514 - _3918;
    assign _4226 = { _8568,
                     _4225 };
    assign _4227 = _4226 < _3751;
    assign _4238 = _4227 ? _4237 : _4228;
    assign _4220 = _4132[7:7];
    assign _4219 = _4132[6:6];
    assign _4218 = _4132[5:5];
    assign _4217 = _4132[4:4];
    assign _4216 = _4132[3:3];
    assign _4215 = _4132[2:2];
    assign _4214 = _4132[1:1];
    assign _4213 = _4132[0:0];
    always @* begin
        case (_4209)
        0:
            _4221 <= _4213;
        1:
            _4221 <= _4214;
        2:
            _4221 <= _4215;
        3:
            _4221 <= _4216;
        4:
            _4221 <= _4217;
        5:
            _4221 <= _4218;
        6:
            _4221 <= _4219;
        default:
            _4221 <= _4220;
        endcase
    end
    assign _4212 = _62[2:2];
    assign _4209 = _512 - _3918;
    assign _4210 = { _8568,
                     _4209 };
    assign _4211 = _4210 < _3751;
    assign _4222 = _4211 ? _4221 : _4212;
    assign _4204 = _4132[7:7];
    assign _4203 = _4132[6:6];
    assign _4202 = _4132[5:5];
    assign _4201 = _4132[4:4];
    assign _4200 = _4132[3:3];
    assign _4199 = _4132[2:2];
    assign _4198 = _4132[1:1];
    assign _4197 = _4132[0:0];
    always @* begin
        case (_4193)
        0:
            _4205 <= _4197;
        1:
            _4205 <= _4198;
        2:
            _4205 <= _4199;
        3:
            _4205 <= _4200;
        4:
            _4205 <= _4201;
        5:
            _4205 <= _4202;
        6:
            _4205 <= _4203;
        default:
            _4205 <= _4204;
        endcase
    end
    assign _4196 = _62[3:3];
    assign _4193 = _510 - _3918;
    assign _4194 = { _8568,
                     _4193 };
    assign _4195 = _4194 < _3751;
    assign _4206 = _4195 ? _4205 : _4196;
    assign _4188 = _4132[7:7];
    assign _4187 = _4132[6:6];
    assign _4186 = _4132[5:5];
    assign _4185 = _4132[4:4];
    assign _4184 = _4132[3:3];
    assign _4183 = _4132[2:2];
    assign _4182 = _4132[1:1];
    assign _4181 = _4132[0:0];
    always @* begin
        case (_4177)
        0:
            _4189 <= _4181;
        1:
            _4189 <= _4182;
        2:
            _4189 <= _4183;
        3:
            _4189 <= _4184;
        4:
            _4189 <= _4185;
        5:
            _4189 <= _4186;
        6:
            _4189 <= _4187;
        default:
            _4189 <= _4188;
        endcase
    end
    assign _4180 = _62[4:4];
    assign _4177 = _508 - _3918;
    assign _4178 = { _8568,
                     _4177 };
    assign _4179 = _4178 < _3751;
    assign _4190 = _4179 ? _4189 : _4180;
    assign _4172 = _4132[7:7];
    assign _4171 = _4132[6:6];
    assign _4170 = _4132[5:5];
    assign _4169 = _4132[4:4];
    assign _4168 = _4132[3:3];
    assign _4167 = _4132[2:2];
    assign _4166 = _4132[1:1];
    assign _4165 = _4132[0:0];
    always @* begin
        case (_4161)
        0:
            _4173 <= _4165;
        1:
            _4173 <= _4166;
        2:
            _4173 <= _4167;
        3:
            _4173 <= _4168;
        4:
            _4173 <= _4169;
        5:
            _4173 <= _4170;
        6:
            _4173 <= _4171;
        default:
            _4173 <= _4172;
        endcase
    end
    assign _4164 = _62[5:5];
    assign _4161 = _506 - _3918;
    assign _4162 = { _8568,
                     _4161 };
    assign _4163 = _4162 < _3751;
    assign _4174 = _4163 ? _4173 : _4164;
    assign _4156 = _4132[7:7];
    assign _4155 = _4132[6:6];
    assign _4154 = _4132[5:5];
    assign _4153 = _4132[4:4];
    assign _4152 = _4132[3:3];
    assign _4151 = _4132[2:2];
    assign _4150 = _4132[1:1];
    assign _4149 = _4132[0:0];
    always @* begin
        case (_4145)
        0:
            _4157 <= _4149;
        1:
            _4157 <= _4150;
        2:
            _4157 <= _4151;
        3:
            _4157 <= _4152;
        4:
            _4157 <= _4153;
        5:
            _4157 <= _4154;
        6:
            _4157 <= _4155;
        default:
            _4157 <= _4156;
        endcase
    end
    assign _4148 = _62[6:6];
    assign _4145 = _504 - _3918;
    assign _4146 = { _8568,
                     _4145 };
    assign _4147 = _4146 < _3751;
    assign _4158 = _4147 ? _4157 : _4148;
    assign _4140 = _4132[7:7];
    assign _4139 = _4132[6:6];
    assign _4138 = _4132[5:5];
    assign _4137 = _4132[4:4];
    assign _4136 = _4132[3:3];
    assign _4135 = _4132[2:2];
    assign _4134 = _4132[1:1];
    assign _4133 = _4132[0:0];
    always @* begin
        case (_4070)
        0:
            _4141 <= _4133;
        1:
            _4141 <= _4134;
        2:
            _4141 <= _4135;
        3:
            _4141 <= _4136;
        4:
            _4141 <= _4137;
        5:
            _4141 <= _4138;
        6:
            _4141 <= _4139;
        default:
            _4141 <= _4140;
        endcase
    end
    assign _4073 = _62[7:7];
    assign _4070 = _502 - _3918;
    assign _4071 = { _8568,
                     _4070 };
    assign _4072 = _4071 < _3751;
    assign _4142 = _4072 ? _4141 : _4073;
    assign _4255 = { _4142,
                     _4158,
                     _4174,
                     _4190,
                     _4206,
                     _4222,
                     _4238,
                     _4254 };
    assign _4063 = _3950[7:7];
    assign _4062 = _3950[6:6];
    assign _4061 = _3950[5:5];
    assign _4060 = _3950[4:4];
    assign _4059 = _3950[3:3];
    assign _4058 = _3950[2:2];
    assign _4057 = _3950[1:1];
    assign _4056 = _3950[0:0];
    always @* begin
        case (_4052)
        0:
            _4064 <= _4056;
        1:
            _4064 <= _4057;
        2:
            _4064 <= _4058;
        3:
            _4064 <= _4059;
        4:
            _4064 <= _4060;
        5:
            _4064 <= _4061;
        6:
            _4064 <= _4062;
        default:
            _4064 <= _4063;
        endcase
    end
    assign _4055 = _62[0:0];
    assign _4052 = _516 - _3918;
    assign _4053 = { gnd,
                     _4052 };
    assign _4054 = _4053 < _3921;
    assign _4065 = _4054 ? _4064 : _4055;
    assign _4048 = _3950[7:7];
    assign _4047 = _3950[6:6];
    assign _4046 = _3950[5:5];
    assign _4045 = _3950[4:4];
    assign _4044 = _3950[3:3];
    assign _4043 = _3950[2:2];
    assign _4042 = _3950[1:1];
    assign _4041 = _3950[0:0];
    always @* begin
        case (_4037)
        0:
            _4049 <= _4041;
        1:
            _4049 <= _4042;
        2:
            _4049 <= _4043;
        3:
            _4049 <= _4044;
        4:
            _4049 <= _4045;
        5:
            _4049 <= _4046;
        6:
            _4049 <= _4047;
        default:
            _4049 <= _4048;
        endcase
    end
    assign _4040 = _62[1:1];
    assign _4037 = _514 - _3918;
    assign _4038 = { gnd,
                     _4037 };
    assign _4039 = _4038 < _3921;
    assign _4050 = _4039 ? _4049 : _4040;
    assign _4033 = _3950[7:7];
    assign _4032 = _3950[6:6];
    assign _4031 = _3950[5:5];
    assign _4030 = _3950[4:4];
    assign _4029 = _3950[3:3];
    assign _4028 = _3950[2:2];
    assign _4027 = _3950[1:1];
    assign _4026 = _3950[0:0];
    always @* begin
        case (_4022)
        0:
            _4034 <= _4026;
        1:
            _4034 <= _4027;
        2:
            _4034 <= _4028;
        3:
            _4034 <= _4029;
        4:
            _4034 <= _4030;
        5:
            _4034 <= _4031;
        6:
            _4034 <= _4032;
        default:
            _4034 <= _4033;
        endcase
    end
    assign _4025 = _62[2:2];
    assign _4022 = _512 - _3918;
    assign _4023 = { gnd,
                     _4022 };
    assign _4024 = _4023 < _3921;
    assign _4035 = _4024 ? _4034 : _4025;
    assign _4018 = _3950[7:7];
    assign _4017 = _3950[6:6];
    assign _4016 = _3950[5:5];
    assign _4015 = _3950[4:4];
    assign _4014 = _3950[3:3];
    assign _4013 = _3950[2:2];
    assign _4012 = _3950[1:1];
    assign _4011 = _3950[0:0];
    always @* begin
        case (_4007)
        0:
            _4019 <= _4011;
        1:
            _4019 <= _4012;
        2:
            _4019 <= _4013;
        3:
            _4019 <= _4014;
        4:
            _4019 <= _4015;
        5:
            _4019 <= _4016;
        6:
            _4019 <= _4017;
        default:
            _4019 <= _4018;
        endcase
    end
    assign _4010 = _62[3:3];
    assign _4007 = _510 - _3918;
    assign _4008 = { gnd,
                     _4007 };
    assign _4009 = _4008 < _3921;
    assign _4020 = _4009 ? _4019 : _4010;
    assign _4003 = _3950[7:7];
    assign _4002 = _3950[6:6];
    assign _4001 = _3950[5:5];
    assign _4000 = _3950[4:4];
    assign _3999 = _3950[3:3];
    assign _3998 = _3950[2:2];
    assign _3997 = _3950[1:1];
    assign _3996 = _3950[0:0];
    always @* begin
        case (_3992)
        0:
            _4004 <= _3996;
        1:
            _4004 <= _3997;
        2:
            _4004 <= _3998;
        3:
            _4004 <= _3999;
        4:
            _4004 <= _4000;
        5:
            _4004 <= _4001;
        6:
            _4004 <= _4002;
        default:
            _4004 <= _4003;
        endcase
    end
    assign _3995 = _62[4:4];
    assign _3992 = _508 - _3918;
    assign _3993 = { gnd,
                     _3992 };
    assign _3994 = _3993 < _3921;
    assign _4005 = _3994 ? _4004 : _3995;
    assign _3988 = _3950[7:7];
    assign _3987 = _3950[6:6];
    assign _3986 = _3950[5:5];
    assign _3985 = _3950[4:4];
    assign _3984 = _3950[3:3];
    assign _3983 = _3950[2:2];
    assign _3982 = _3950[1:1];
    assign _3981 = _3950[0:0];
    always @* begin
        case (_3977)
        0:
            _3989 <= _3981;
        1:
            _3989 <= _3982;
        2:
            _3989 <= _3983;
        3:
            _3989 <= _3984;
        4:
            _3989 <= _3985;
        5:
            _3989 <= _3986;
        6:
            _3989 <= _3987;
        default:
            _3989 <= _3988;
        endcase
    end
    assign _3980 = _62[5:5];
    assign _3977 = _506 - _3918;
    assign _3978 = { gnd,
                     _3977 };
    assign _3979 = _3978 < _3921;
    assign _3990 = _3979 ? _3989 : _3980;
    assign _3973 = _3950[7:7];
    assign _3972 = _3950[6:6];
    assign _3971 = _3950[5:5];
    assign _3970 = _3950[4:4];
    assign _3969 = _3950[3:3];
    assign _3968 = _3950[2:2];
    assign _3967 = _3950[1:1];
    assign _3966 = _3950[0:0];
    always @* begin
        case (_3962)
        0:
            _3974 <= _3966;
        1:
            _3974 <= _3967;
        2:
            _3974 <= _3968;
        3:
            _3974 <= _3969;
        4:
            _3974 <= _3970;
        5:
            _3974 <= _3971;
        6:
            _3974 <= _3972;
        default:
            _3974 <= _3973;
        endcase
    end
    assign _3965 = _62[6:6];
    assign _3962 = _504 - _3918;
    assign _3963 = { gnd,
                     _3962 };
    assign _3964 = _3963 < _3921;
    assign _3975 = _3964 ? _3974 : _3965;
    assign _3958 = _3950[7:7];
    assign _3957 = _3950[6:6];
    assign _3956 = _3950[5:5];
    assign _3955 = _3950[4:4];
    assign _3954 = _3950[3:3];
    assign _3953 = _3950[2:2];
    assign _3952 = _3950[1:1];
    assign _3951 = _3950[0:0];
    always @* begin
        case (_3919)
        0:
            _3959 <= _3951;
        1:
            _3959 <= _3952;
        2:
            _3959 <= _3953;
        3:
            _3959 <= _3954;
        4:
            _3959 <= _3955;
        5:
            _3959 <= _3956;
        6:
            _3959 <= _3957;
        default:
            _3959 <= _3958;
        endcase
    end
    assign _3923 = _62[7:7];
    assign _3921 = cfg_t2_out_cfg[7:4];
    assign _2074 = _464[7:0];
    assign _2068 = 7'b1000010;
    assign _2069 = _434 == _2068;
    assign _2067 = _428 & _432;
    assign _2070 = _2067 & _2069;
    assign _2073 = _2070 & _2072;
    assign _2075 = _2073 ? _2074 : cfg_t2_out_cfg;
    assign _46 = _2075;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_out_cfg <= _856;
        else
            cfg_t2_out_cfg <= _46;
    end
    assign _3918 = cfg_t2_out_cfg[2:0];
    assign _3919 = _502 - _3918;
    assign _3920 = { gnd,
                     _3919 };
    assign _3922 = _3920 < _3921;
    assign _3960 = _3922 ? _3959 : _3923;
    assign _4066 = { _3960,
                     _3975,
                     _3990,
                     _4005,
                     _4020,
                     _4035,
                     _4050,
                     _4065 };
    assign _3912 = _3799[7:7];
    assign _3911 = _3799[6:6];
    assign _3910 = _3799[5:5];
    assign _3909 = _3799[4:4];
    assign _3908 = _3799[3:3];
    assign _3907 = _3799[2:2];
    assign _3906 = _3799[1:1];
    assign _3905 = _3799[0:0];
    always @* begin
        case (_3901)
        0:
            _3913 <= _3905;
        1:
            _3913 <= _3906;
        2:
            _3913 <= _3907;
        3:
            _3913 <= _3908;
        4:
            _3913 <= _3909;
        5:
            _3913 <= _3910;
        6:
            _3913 <= _3911;
        default:
            _3913 <= _3912;
        endcase
    end
    assign _3904 = _62[0:0];
    assign _3901 = _516 - _3791;
    assign _3902 = { gnd,
                     _3901 };
    assign _3903 = _3902 < _3794;
    assign _3914 = _3903 ? _3913 : _3904;
    assign _3897 = _3799[7:7];
    assign _3896 = _3799[6:6];
    assign _3895 = _3799[5:5];
    assign _3894 = _3799[4:4];
    assign _3893 = _3799[3:3];
    assign _3892 = _3799[2:2];
    assign _3891 = _3799[1:1];
    assign _3890 = _3799[0:0];
    always @* begin
        case (_3886)
        0:
            _3898 <= _3890;
        1:
            _3898 <= _3891;
        2:
            _3898 <= _3892;
        3:
            _3898 <= _3893;
        4:
            _3898 <= _3894;
        5:
            _3898 <= _3895;
        6:
            _3898 <= _3896;
        default:
            _3898 <= _3897;
        endcase
    end
    assign _3889 = _62[1:1];
    assign _3886 = _514 - _3791;
    assign _3887 = { gnd,
                     _3886 };
    assign _3888 = _3887 < _3794;
    assign _3899 = _3888 ? _3898 : _3889;
    assign _3882 = _3799[7:7];
    assign _3881 = _3799[6:6];
    assign _3880 = _3799[5:5];
    assign _3879 = _3799[4:4];
    assign _3878 = _3799[3:3];
    assign _3877 = _3799[2:2];
    assign _3876 = _3799[1:1];
    assign _3875 = _3799[0:0];
    always @* begin
        case (_3871)
        0:
            _3883 <= _3875;
        1:
            _3883 <= _3876;
        2:
            _3883 <= _3877;
        3:
            _3883 <= _3878;
        4:
            _3883 <= _3879;
        5:
            _3883 <= _3880;
        6:
            _3883 <= _3881;
        default:
            _3883 <= _3882;
        endcase
    end
    assign _3874 = _62[2:2];
    assign _3871 = _512 - _3791;
    assign _3872 = { gnd,
                     _3871 };
    assign _3873 = _3872 < _3794;
    assign _3884 = _3873 ? _3883 : _3874;
    assign _3867 = _3799[7:7];
    assign _3866 = _3799[6:6];
    assign _3865 = _3799[5:5];
    assign _3864 = _3799[4:4];
    assign _3863 = _3799[3:3];
    assign _3862 = _3799[2:2];
    assign _3861 = _3799[1:1];
    assign _3860 = _3799[0:0];
    always @* begin
        case (_3856)
        0:
            _3868 <= _3860;
        1:
            _3868 <= _3861;
        2:
            _3868 <= _3862;
        3:
            _3868 <= _3863;
        4:
            _3868 <= _3864;
        5:
            _3868 <= _3865;
        6:
            _3868 <= _3866;
        default:
            _3868 <= _3867;
        endcase
    end
    assign _3859 = _62[3:3];
    assign _3856 = _510 - _3791;
    assign _3857 = { gnd,
                     _3856 };
    assign _3858 = _3857 < _3794;
    assign _3869 = _3858 ? _3868 : _3859;
    assign _3852 = _3799[7:7];
    assign _3851 = _3799[6:6];
    assign _3850 = _3799[5:5];
    assign _3849 = _3799[4:4];
    assign _3848 = _3799[3:3];
    assign _3847 = _3799[2:2];
    assign _3846 = _3799[1:1];
    assign _3845 = _3799[0:0];
    always @* begin
        case (_3841)
        0:
            _3853 <= _3845;
        1:
            _3853 <= _3846;
        2:
            _3853 <= _3847;
        3:
            _3853 <= _3848;
        4:
            _3853 <= _3849;
        5:
            _3853 <= _3850;
        6:
            _3853 <= _3851;
        default:
            _3853 <= _3852;
        endcase
    end
    assign _3844 = _62[4:4];
    assign _3841 = _508 - _3791;
    assign _3842 = { gnd,
                     _3841 };
    assign _3843 = _3842 < _3794;
    assign _3854 = _3843 ? _3853 : _3844;
    assign _3837 = _3799[7:7];
    assign _3836 = _3799[6:6];
    assign _3835 = _3799[5:5];
    assign _3834 = _3799[4:4];
    assign _3833 = _3799[3:3];
    assign _3832 = _3799[2:2];
    assign _3831 = _3799[1:1];
    assign _3830 = _3799[0:0];
    always @* begin
        case (_3826)
        0:
            _3838 <= _3830;
        1:
            _3838 <= _3831;
        2:
            _3838 <= _3832;
        3:
            _3838 <= _3833;
        4:
            _3838 <= _3834;
        5:
            _3838 <= _3835;
        6:
            _3838 <= _3836;
        default:
            _3838 <= _3837;
        endcase
    end
    assign _3829 = _62[5:5];
    assign _3826 = _506 - _3791;
    assign _3827 = { gnd,
                     _3826 };
    assign _3828 = _3827 < _3794;
    assign _3839 = _3828 ? _3838 : _3829;
    assign _3822 = _3799[7:7];
    assign _3821 = _3799[6:6];
    assign _3820 = _3799[5:5];
    assign _3819 = _3799[4:4];
    assign _3818 = _3799[3:3];
    assign _3817 = _3799[2:2];
    assign _3816 = _3799[1:1];
    assign _3815 = _3799[0:0];
    always @* begin
        case (_3811)
        0:
            _3823 <= _3815;
        1:
            _3823 <= _3816;
        2:
            _3823 <= _3817;
        3:
            _3823 <= _3818;
        4:
            _3823 <= _3819;
        5:
            _3823 <= _3820;
        6:
            _3823 <= _3821;
        default:
            _3823 <= _3822;
        endcase
    end
    assign _3814 = _62[6:6];
    assign _3811 = _504 - _3791;
    assign _3812 = { gnd,
                     _3811 };
    assign _3813 = _3812 < _3794;
    assign _3824 = _3813 ? _3823 : _3814;
    assign _3807 = _3799[7:7];
    assign _3806 = _3799[6:6];
    assign _3805 = _3799[5:5];
    assign _3804 = _3799[4:4];
    assign _3803 = _3799[3:3];
    assign _3802 = _3799[2:2];
    assign _3801 = _3799[1:1];
    assign _3800 = _3799[0:0];
    always @* begin
        case (_3792)
        0:
            _3808 <= _3800;
        1:
            _3808 <= _3801;
        2:
            _3808 <= _3802;
        3:
            _3808 <= _3803;
        4:
            _3808 <= _3804;
        5:
            _3808 <= _3805;
        6:
            _3808 <= _3806;
        default:
            _3808 <= _3807;
        endcase
    end
    assign _3796 = _62[7:7];
    assign _3794 = cfg_t2_set_cfg[7:4];
    assign _2081 = _464[7:0];
    assign _2077 = 7'b1000011;
    assign _2078 = _434 == _2077;
    assign _2076 = _428 & _432;
    assign _2079 = _2076 & _2078;
    assign _2080 = _2079 & _2072;
    assign _2082 = _2080 ? _2081 : cfg_t2_set_cfg;
    assign _47 = _2082;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_set_cfg <= _856;
        else
            cfg_t2_set_cfg <= _47;
    end
    assign _3791 = cfg_t2_set_cfg[2:0];
    assign _3792 = _502 - _3791;
    assign _3793 = { gnd,
                     _3792 };
    assign _3795 = _3793 < _3794;
    assign _3809 = _3795 ? _3808 : _3796;
    assign _3915 = { _3809,
                     _3824,
                     _3839,
                     _3854,
                     _3869,
                     _3884,
                     _3899,
                     _3914 };
    assign _3642 = _3515[7:7];
    assign _3641 = _3515[6:6];
    assign _3640 = _3515[5:5];
    assign _3639 = _3515[4:4];
    assign _3638 = _3515[3:3];
    assign _3637 = _3515[2:2];
    assign _3636 = _3515[1:1];
    assign _3635 = _3515[0:0];
    always @* begin
        case (_3629)
        0:
            _3643 <= _3635;
        1:
            _3643 <= _3636;
        2:
            _3643 <= _3637;
        3:
            _3643 <= _3638;
        4:
            _3643 <= _3639;
        5:
            _3643 <= _3640;
        6:
            _3643 <= _3641;
        default:
            _3643 <= _3642;
        endcase
    end
    assign _3634 = _3495[0:0];
    assign _3632 = { _8568,
                     _2915 };
    assign _3629 = _516 - _2911;
    assign _3630 = { gnd,
                     _3629 };
    assign _3633 = _3630 < _3632;
    assign _3644 = _3633 ? _3643 : _3634;
    assign _3625 = _3515[7:7];
    assign _3624 = _3515[6:6];
    assign _3623 = _3515[5:5];
    assign _3622 = _3515[4:4];
    assign _3621 = _3515[3:3];
    assign _3620 = _3515[2:2];
    assign _3619 = _3515[1:1];
    assign _3618 = _3515[0:0];
    always @* begin
        case (_3612)
        0:
            _3626 <= _3618;
        1:
            _3626 <= _3619;
        2:
            _3626 <= _3620;
        3:
            _3626 <= _3621;
        4:
            _3626 <= _3622;
        5:
            _3626 <= _3623;
        6:
            _3626 <= _3624;
        default:
            _3626 <= _3625;
        endcase
    end
    assign _3617 = _3495[1:1];
    assign _3615 = { _8568,
                     _2915 };
    assign _3612 = _514 - _2911;
    assign _3613 = { gnd,
                     _3612 };
    assign _3616 = _3613 < _3615;
    assign _3627 = _3616 ? _3626 : _3617;
    assign _3608 = _3515[7:7];
    assign _3607 = _3515[6:6];
    assign _3606 = _3515[5:5];
    assign _3605 = _3515[4:4];
    assign _3604 = _3515[3:3];
    assign _3603 = _3515[2:2];
    assign _3602 = _3515[1:1];
    assign _3601 = _3515[0:0];
    always @* begin
        case (_3595)
        0:
            _3609 <= _3601;
        1:
            _3609 <= _3602;
        2:
            _3609 <= _3603;
        3:
            _3609 <= _3604;
        4:
            _3609 <= _3605;
        5:
            _3609 <= _3606;
        6:
            _3609 <= _3607;
        default:
            _3609 <= _3608;
        endcase
    end
    assign _3600 = _3495[2:2];
    assign _3598 = { _8568,
                     _2915 };
    assign _3595 = _512 - _2911;
    assign _3596 = { gnd,
                     _3595 };
    assign _3599 = _3596 < _3598;
    assign _3610 = _3599 ? _3609 : _3600;
    assign _3591 = _3515[7:7];
    assign _3590 = _3515[6:6];
    assign _3589 = _3515[5:5];
    assign _3588 = _3515[4:4];
    assign _3587 = _3515[3:3];
    assign _3586 = _3515[2:2];
    assign _3585 = _3515[1:1];
    assign _3584 = _3515[0:0];
    always @* begin
        case (_3578)
        0:
            _3592 <= _3584;
        1:
            _3592 <= _3585;
        2:
            _3592 <= _3586;
        3:
            _3592 <= _3587;
        4:
            _3592 <= _3588;
        5:
            _3592 <= _3589;
        6:
            _3592 <= _3590;
        default:
            _3592 <= _3591;
        endcase
    end
    assign _3583 = _3495[3:3];
    assign _3581 = { _8568,
                     _2915 };
    assign _3578 = _510 - _2911;
    assign _3579 = { gnd,
                     _3578 };
    assign _3582 = _3579 < _3581;
    assign _3593 = _3582 ? _3592 : _3583;
    assign _3574 = _3515[7:7];
    assign _3573 = _3515[6:6];
    assign _3572 = _3515[5:5];
    assign _3571 = _3515[4:4];
    assign _3570 = _3515[3:3];
    assign _3569 = _3515[2:2];
    assign _3568 = _3515[1:1];
    assign _3567 = _3515[0:0];
    always @* begin
        case (_3561)
        0:
            _3575 <= _3567;
        1:
            _3575 <= _3568;
        2:
            _3575 <= _3569;
        3:
            _3575 <= _3570;
        4:
            _3575 <= _3571;
        5:
            _3575 <= _3572;
        6:
            _3575 <= _3573;
        default:
            _3575 <= _3574;
        endcase
    end
    assign _3566 = _3495[4:4];
    assign _3564 = { _8568,
                     _2915 };
    assign _3561 = _508 - _2911;
    assign _3562 = { gnd,
                     _3561 };
    assign _3565 = _3562 < _3564;
    assign _3576 = _3565 ? _3575 : _3566;
    assign _3557 = _3515[7:7];
    assign _3556 = _3515[6:6];
    assign _3555 = _3515[5:5];
    assign _3554 = _3515[4:4];
    assign _3553 = _3515[3:3];
    assign _3552 = _3515[2:2];
    assign _3551 = _3515[1:1];
    assign _3550 = _3515[0:0];
    always @* begin
        case (_3544)
        0:
            _3558 <= _3550;
        1:
            _3558 <= _3551;
        2:
            _3558 <= _3552;
        3:
            _3558 <= _3553;
        4:
            _3558 <= _3554;
        5:
            _3558 <= _3555;
        6:
            _3558 <= _3556;
        default:
            _3558 <= _3557;
        endcase
    end
    assign _3549 = _3495[5:5];
    assign _3547 = { _8568,
                     _2915 };
    assign _3544 = _506 - _2911;
    assign _3545 = { gnd,
                     _3544 };
    assign _3548 = _3545 < _3547;
    assign _3559 = _3548 ? _3558 : _3549;
    assign _3540 = _3515[7:7];
    assign _3539 = _3515[6:6];
    assign _3538 = _3515[5:5];
    assign _3537 = _3515[4:4];
    assign _3536 = _3515[3:3];
    assign _3535 = _3515[2:2];
    assign _3534 = _3515[1:1];
    assign _3533 = _3515[0:0];
    always @* begin
        case (_3527)
        0:
            _3541 <= _3533;
        1:
            _3541 <= _3534;
        2:
            _3541 <= _3535;
        3:
            _3541 <= _3536;
        4:
            _3541 <= _3537;
        5:
            _3541 <= _3538;
        6:
            _3541 <= _3539;
        default:
            _3541 <= _3540;
        endcase
    end
    assign _3532 = _3495[6:6];
    assign _3530 = { _8568,
                     _2915 };
    assign _3527 = _504 - _2911;
    assign _3528 = { gnd,
                     _3527 };
    assign _3531 = _3528 < _3530;
    assign _3542 = _3531 ? _3541 : _3532;
    assign _3523 = _3515[7:7];
    assign _3522 = _3515[6:6];
    assign _3521 = _3515[5:5];
    assign _3520 = _3515[4:4];
    assign _3519 = _3515[3:3];
    assign _3518 = _3515[2:2];
    assign _3517 = _3515[1:1];
    assign _3510 = _3508[3:2];
    assign _3511 = { _8568,
                     _3510 };
    assign _3506 = _3504[3:1];
    assign _3507 = { _1171,
                     _3506 };
    assign _3503 = _3500[0:0];
    assign _3508 = _3503 ? _3507 : _3504;
    assign _3502 = _3500[1:1];
    assign _3512 = _3502 ? _3511 : _3508;
    assign _3499 = { gnd,
                     _2915 };
    assign _3500 = _508 - _3499;
    assign _3501 = _3500[2:2];
    assign _3514 = _3501 ? _1131 : _3512;
    assign _3515 = { _1131,
                     _3514 };
    assign _3516 = _3515[0:0];
    always @* begin
        case (_2912)
        0:
            _3524 <= _3516;
        1:
            _3524 <= _3517;
        2:
            _3524 <= _3518;
        3:
            _3524 <= _3519;
        4:
            _3524 <= _3520;
        5:
            _3524 <= _3521;
        6:
            _3524 <= _3522;
        default:
            _3524 <= _3523;
        endcase
    end
    assign _3491 = _3371[7:7];
    assign _3490 = _3371[6:6];
    assign _3489 = _3371[5:5];
    assign _3488 = _3371[4:4];
    assign _3487 = _3371[3:3];
    assign _3486 = _3371[2:2];
    assign _3485 = _3371[1:1];
    assign _3484 = _3371[0:0];
    always @* begin
        case (_3480)
        0:
            _3492 <= _3484;
        1:
            _3492 <= _3485;
        2:
            _3492 <= _3486;
        3:
            _3492 <= _3487;
        4:
            _3492 <= _3488;
        5:
            _3492 <= _3489;
        6:
            _3492 <= _3490;
        default:
            _3492 <= _3491;
        endcase
    end
    assign _3483 = _61[0:0];
    assign _3480 = _516 - _3157;
    assign _3481 = { _8568,
                     _3480 };
    assign _3482 = _3481 < _2990;
    assign _3493 = _3482 ? _3492 : _3483;
    assign _3475 = _3371[7:7];
    assign _3474 = _3371[6:6];
    assign _3473 = _3371[5:5];
    assign _3472 = _3371[4:4];
    assign _3471 = _3371[3:3];
    assign _3470 = _3371[2:2];
    assign _3469 = _3371[1:1];
    assign _3468 = _3371[0:0];
    always @* begin
        case (_3464)
        0:
            _3476 <= _3468;
        1:
            _3476 <= _3469;
        2:
            _3476 <= _3470;
        3:
            _3476 <= _3471;
        4:
            _3476 <= _3472;
        5:
            _3476 <= _3473;
        6:
            _3476 <= _3474;
        default:
            _3476 <= _3475;
        endcase
    end
    assign _3467 = _61[1:1];
    assign _3464 = _514 - _3157;
    assign _3465 = { _8568,
                     _3464 };
    assign _3466 = _3465 < _2990;
    assign _3477 = _3466 ? _3476 : _3467;
    assign _3459 = _3371[7:7];
    assign _3458 = _3371[6:6];
    assign _3457 = _3371[5:5];
    assign _3456 = _3371[4:4];
    assign _3455 = _3371[3:3];
    assign _3454 = _3371[2:2];
    assign _3453 = _3371[1:1];
    assign _3452 = _3371[0:0];
    always @* begin
        case (_3448)
        0:
            _3460 <= _3452;
        1:
            _3460 <= _3453;
        2:
            _3460 <= _3454;
        3:
            _3460 <= _3455;
        4:
            _3460 <= _3456;
        5:
            _3460 <= _3457;
        6:
            _3460 <= _3458;
        default:
            _3460 <= _3459;
        endcase
    end
    assign _3451 = _61[2:2];
    assign _3448 = _512 - _3157;
    assign _3449 = { _8568,
                     _3448 };
    assign _3450 = _3449 < _2990;
    assign _3461 = _3450 ? _3460 : _3451;
    assign _3443 = _3371[7:7];
    assign _3442 = _3371[6:6];
    assign _3441 = _3371[5:5];
    assign _3440 = _3371[4:4];
    assign _3439 = _3371[3:3];
    assign _3438 = _3371[2:2];
    assign _3437 = _3371[1:1];
    assign _3436 = _3371[0:0];
    always @* begin
        case (_3432)
        0:
            _3444 <= _3436;
        1:
            _3444 <= _3437;
        2:
            _3444 <= _3438;
        3:
            _3444 <= _3439;
        4:
            _3444 <= _3440;
        5:
            _3444 <= _3441;
        6:
            _3444 <= _3442;
        default:
            _3444 <= _3443;
        endcase
    end
    assign _3435 = _61[3:3];
    assign _3432 = _510 - _3157;
    assign _3433 = { _8568,
                     _3432 };
    assign _3434 = _3433 < _2990;
    assign _3445 = _3434 ? _3444 : _3435;
    assign _3427 = _3371[7:7];
    assign _3426 = _3371[6:6];
    assign _3425 = _3371[5:5];
    assign _3424 = _3371[4:4];
    assign _3423 = _3371[3:3];
    assign _3422 = _3371[2:2];
    assign _3421 = _3371[1:1];
    assign _3420 = _3371[0:0];
    always @* begin
        case (_3416)
        0:
            _3428 <= _3420;
        1:
            _3428 <= _3421;
        2:
            _3428 <= _3422;
        3:
            _3428 <= _3423;
        4:
            _3428 <= _3424;
        5:
            _3428 <= _3425;
        6:
            _3428 <= _3426;
        default:
            _3428 <= _3427;
        endcase
    end
    assign _3419 = _61[4:4];
    assign _3416 = _508 - _3157;
    assign _3417 = { _8568,
                     _3416 };
    assign _3418 = _3417 < _2990;
    assign _3429 = _3418 ? _3428 : _3419;
    assign _3411 = _3371[7:7];
    assign _3410 = _3371[6:6];
    assign _3409 = _3371[5:5];
    assign _3408 = _3371[4:4];
    assign _3407 = _3371[3:3];
    assign _3406 = _3371[2:2];
    assign _3405 = _3371[1:1];
    assign _3404 = _3371[0:0];
    always @* begin
        case (_3400)
        0:
            _3412 <= _3404;
        1:
            _3412 <= _3405;
        2:
            _3412 <= _3406;
        3:
            _3412 <= _3407;
        4:
            _3412 <= _3408;
        5:
            _3412 <= _3409;
        6:
            _3412 <= _3410;
        default:
            _3412 <= _3411;
        endcase
    end
    assign _3403 = _61[5:5];
    assign _3400 = _506 - _3157;
    assign _3401 = { _8568,
                     _3400 };
    assign _3402 = _3401 < _2990;
    assign _3413 = _3402 ? _3412 : _3403;
    assign _3395 = _3371[7:7];
    assign _3394 = _3371[6:6];
    assign _3393 = _3371[5:5];
    assign _3392 = _3371[4:4];
    assign _3391 = _3371[3:3];
    assign _3390 = _3371[2:2];
    assign _3389 = _3371[1:1];
    assign _3388 = _3371[0:0];
    always @* begin
        case (_3384)
        0:
            _3396 <= _3388;
        1:
            _3396 <= _3389;
        2:
            _3396 <= _3390;
        3:
            _3396 <= _3391;
        4:
            _3396 <= _3392;
        5:
            _3396 <= _3393;
        6:
            _3396 <= _3394;
        default:
            _3396 <= _3395;
        endcase
    end
    assign _3387 = _61[6:6];
    assign _3384 = _504 - _3157;
    assign _3385 = { _8568,
                     _3384 };
    assign _3386 = _3385 < _2990;
    assign _3397 = _3386 ? _3396 : _3387;
    assign _3379 = _3371[7:7];
    assign _3378 = _3371[6:6];
    assign _3377 = _3371[5:5];
    assign _3376 = _3371[4:4];
    assign _3375 = _3371[3:3];
    assign _3374 = _3371[2:2];
    assign _3373 = _3371[1:1];
    assign _3372 = _3371[0:0];
    always @* begin
        case (_3309)
        0:
            _3380 <= _3372;
        1:
            _3380 <= _3373;
        2:
            _3380 <= _3374;
        3:
            _3380 <= _3375;
        4:
            _3380 <= _3376;
        5:
            _3380 <= _3377;
        6:
            _3380 <= _3378;
        default:
            _3380 <= _3379;
        endcase
    end
    assign _3312 = _61[7:7];
    assign _3309 = _502 - _3157;
    assign _3310 = { _8568,
                     _3309 };
    assign _3311 = _3310 < _2990;
    assign _3381 = _3311 ? _3380 : _3312;
    assign _3494 = { _3381,
                     _3397,
                     _3413,
                     _3429,
                     _3445,
                     _3461,
                     _3477,
                     _3493 };
    assign _3302 = _3189[7:7];
    assign _3301 = _3189[6:6];
    assign _3300 = _3189[5:5];
    assign _3299 = _3189[4:4];
    assign _3298 = _3189[3:3];
    assign _3297 = _3189[2:2];
    assign _3296 = _3189[1:1];
    assign _3295 = _3189[0:0];
    always @* begin
        case (_3291)
        0:
            _3303 <= _3295;
        1:
            _3303 <= _3296;
        2:
            _3303 <= _3297;
        3:
            _3303 <= _3298;
        4:
            _3303 <= _3299;
        5:
            _3303 <= _3300;
        6:
            _3303 <= _3301;
        default:
            _3303 <= _3302;
        endcase
    end
    assign _3294 = _61[0:0];
    assign _3291 = _516 - _3157;
    assign _3292 = { gnd,
                     _3291 };
    assign _3293 = _3292 < _3160;
    assign _3304 = _3293 ? _3303 : _3294;
    assign _3287 = _3189[7:7];
    assign _3286 = _3189[6:6];
    assign _3285 = _3189[5:5];
    assign _3284 = _3189[4:4];
    assign _3283 = _3189[3:3];
    assign _3282 = _3189[2:2];
    assign _3281 = _3189[1:1];
    assign _3280 = _3189[0:0];
    always @* begin
        case (_3276)
        0:
            _3288 <= _3280;
        1:
            _3288 <= _3281;
        2:
            _3288 <= _3282;
        3:
            _3288 <= _3283;
        4:
            _3288 <= _3284;
        5:
            _3288 <= _3285;
        6:
            _3288 <= _3286;
        default:
            _3288 <= _3287;
        endcase
    end
    assign _3279 = _61[1:1];
    assign _3276 = _514 - _3157;
    assign _3277 = { gnd,
                     _3276 };
    assign _3278 = _3277 < _3160;
    assign _3289 = _3278 ? _3288 : _3279;
    assign _3272 = _3189[7:7];
    assign _3271 = _3189[6:6];
    assign _3270 = _3189[5:5];
    assign _3269 = _3189[4:4];
    assign _3268 = _3189[3:3];
    assign _3267 = _3189[2:2];
    assign _3266 = _3189[1:1];
    assign _3265 = _3189[0:0];
    always @* begin
        case (_3261)
        0:
            _3273 <= _3265;
        1:
            _3273 <= _3266;
        2:
            _3273 <= _3267;
        3:
            _3273 <= _3268;
        4:
            _3273 <= _3269;
        5:
            _3273 <= _3270;
        6:
            _3273 <= _3271;
        default:
            _3273 <= _3272;
        endcase
    end
    assign _3264 = _61[2:2];
    assign _3261 = _512 - _3157;
    assign _3262 = { gnd,
                     _3261 };
    assign _3263 = _3262 < _3160;
    assign _3274 = _3263 ? _3273 : _3264;
    assign _3257 = _3189[7:7];
    assign _3256 = _3189[6:6];
    assign _3255 = _3189[5:5];
    assign _3254 = _3189[4:4];
    assign _3253 = _3189[3:3];
    assign _3252 = _3189[2:2];
    assign _3251 = _3189[1:1];
    assign _3250 = _3189[0:0];
    always @* begin
        case (_3246)
        0:
            _3258 <= _3250;
        1:
            _3258 <= _3251;
        2:
            _3258 <= _3252;
        3:
            _3258 <= _3253;
        4:
            _3258 <= _3254;
        5:
            _3258 <= _3255;
        6:
            _3258 <= _3256;
        default:
            _3258 <= _3257;
        endcase
    end
    assign _3249 = _61[3:3];
    assign _3246 = _510 - _3157;
    assign _3247 = { gnd,
                     _3246 };
    assign _3248 = _3247 < _3160;
    assign _3259 = _3248 ? _3258 : _3249;
    assign _3242 = _3189[7:7];
    assign _3241 = _3189[6:6];
    assign _3240 = _3189[5:5];
    assign _3239 = _3189[4:4];
    assign _3238 = _3189[3:3];
    assign _3237 = _3189[2:2];
    assign _3236 = _3189[1:1];
    assign _3235 = _3189[0:0];
    always @* begin
        case (_3231)
        0:
            _3243 <= _3235;
        1:
            _3243 <= _3236;
        2:
            _3243 <= _3237;
        3:
            _3243 <= _3238;
        4:
            _3243 <= _3239;
        5:
            _3243 <= _3240;
        6:
            _3243 <= _3241;
        default:
            _3243 <= _3242;
        endcase
    end
    assign _3234 = _61[4:4];
    assign _3231 = _508 - _3157;
    assign _3232 = { gnd,
                     _3231 };
    assign _3233 = _3232 < _3160;
    assign _3244 = _3233 ? _3243 : _3234;
    assign _3227 = _3189[7:7];
    assign _3226 = _3189[6:6];
    assign _3225 = _3189[5:5];
    assign _3224 = _3189[4:4];
    assign _3223 = _3189[3:3];
    assign _3222 = _3189[2:2];
    assign _3221 = _3189[1:1];
    assign _3220 = _3189[0:0];
    always @* begin
        case (_3216)
        0:
            _3228 <= _3220;
        1:
            _3228 <= _3221;
        2:
            _3228 <= _3222;
        3:
            _3228 <= _3223;
        4:
            _3228 <= _3224;
        5:
            _3228 <= _3225;
        6:
            _3228 <= _3226;
        default:
            _3228 <= _3227;
        endcase
    end
    assign _3219 = _61[5:5];
    assign _3216 = _506 - _3157;
    assign _3217 = { gnd,
                     _3216 };
    assign _3218 = _3217 < _3160;
    assign _3229 = _3218 ? _3228 : _3219;
    assign _3212 = _3189[7:7];
    assign _3211 = _3189[6:6];
    assign _3210 = _3189[5:5];
    assign _3209 = _3189[4:4];
    assign _3208 = _3189[3:3];
    assign _3207 = _3189[2:2];
    assign _3206 = _3189[1:1];
    assign _3205 = _3189[0:0];
    always @* begin
        case (_3201)
        0:
            _3213 <= _3205;
        1:
            _3213 <= _3206;
        2:
            _3213 <= _3207;
        3:
            _3213 <= _3208;
        4:
            _3213 <= _3209;
        5:
            _3213 <= _3210;
        6:
            _3213 <= _3211;
        default:
            _3213 <= _3212;
        endcase
    end
    assign _3204 = _61[6:6];
    assign _3201 = _504 - _3157;
    assign _3202 = { gnd,
                     _3201 };
    assign _3203 = _3202 < _3160;
    assign _3214 = _3203 ? _3213 : _3204;
    assign _3197 = _3189[7:7];
    assign _3196 = _3189[6:6];
    assign _3195 = _3189[5:5];
    assign _3194 = _3189[4:4];
    assign _3193 = _3189[3:3];
    assign _3192 = _3189[2:2];
    assign _3191 = _3189[1:1];
    assign _3190 = _3189[0:0];
    always @* begin
        case (_3158)
        0:
            _3198 <= _3190;
        1:
            _3198 <= _3191;
        2:
            _3198 <= _3192;
        3:
            _3198 <= _3193;
        4:
            _3198 <= _3194;
        5:
            _3198 <= _3195;
        6:
            _3198 <= _3196;
        default:
            _3198 <= _3197;
        endcase
    end
    assign _3162 = _61[7:7];
    assign _3160 = cfg_t1_out_cfg[7:4];
    assign _2090 = _464[7:0];
    assign _2085 = _434 == _2052;
    assign _2083 = _428 & _432;
    assign _2086 = _2083 & _2085;
    assign _2089 = _2086 & _2088;
    assign _2091 = _2089 ? _2090 : cfg_t1_out_cfg;
    assign _48 = _2091;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_out_cfg <= _856;
        else
            cfg_t1_out_cfg <= _48;
    end
    assign _3157 = cfg_t1_out_cfg[2:0];
    assign _3158 = _502 - _3157;
    assign _3159 = { gnd,
                     _3158 };
    assign _3161 = _3159 < _3160;
    assign _3199 = _3161 ? _3198 : _3162;
    assign _3305 = { _3199,
                     _3214,
                     _3229,
                     _3244,
                     _3259,
                     _3274,
                     _3289,
                     _3304 };
    assign _3151 = _3038[7:7];
    assign _3150 = _3038[6:6];
    assign _3149 = _3038[5:5];
    assign _3148 = _3038[4:4];
    assign _3147 = _3038[3:3];
    assign _3146 = _3038[2:2];
    assign _3145 = _3038[1:1];
    assign _3144 = _3038[0:0];
    always @* begin
        case (_3140)
        0:
            _3152 <= _3144;
        1:
            _3152 <= _3145;
        2:
            _3152 <= _3146;
        3:
            _3152 <= _3147;
        4:
            _3152 <= _3148;
        5:
            _3152 <= _3149;
        6:
            _3152 <= _3150;
        default:
            _3152 <= _3151;
        endcase
    end
    assign _3143 = _61[0:0];
    assign _3140 = _516 - _3030;
    assign _3141 = { gnd,
                     _3140 };
    assign _3142 = _3141 < _3033;
    assign _3153 = _3142 ? _3152 : _3143;
    assign _3136 = _3038[7:7];
    assign _3135 = _3038[6:6];
    assign _3134 = _3038[5:5];
    assign _3133 = _3038[4:4];
    assign _3132 = _3038[3:3];
    assign _3131 = _3038[2:2];
    assign _3130 = _3038[1:1];
    assign _3129 = _3038[0:0];
    always @* begin
        case (_3125)
        0:
            _3137 <= _3129;
        1:
            _3137 <= _3130;
        2:
            _3137 <= _3131;
        3:
            _3137 <= _3132;
        4:
            _3137 <= _3133;
        5:
            _3137 <= _3134;
        6:
            _3137 <= _3135;
        default:
            _3137 <= _3136;
        endcase
    end
    assign _3128 = _61[1:1];
    assign _3125 = _514 - _3030;
    assign _3126 = { gnd,
                     _3125 };
    assign _3127 = _3126 < _3033;
    assign _3138 = _3127 ? _3137 : _3128;
    assign _3121 = _3038[7:7];
    assign _3120 = _3038[6:6];
    assign _3119 = _3038[5:5];
    assign _3118 = _3038[4:4];
    assign _3117 = _3038[3:3];
    assign _3116 = _3038[2:2];
    assign _3115 = _3038[1:1];
    assign _3114 = _3038[0:0];
    always @* begin
        case (_3110)
        0:
            _3122 <= _3114;
        1:
            _3122 <= _3115;
        2:
            _3122 <= _3116;
        3:
            _3122 <= _3117;
        4:
            _3122 <= _3118;
        5:
            _3122 <= _3119;
        6:
            _3122 <= _3120;
        default:
            _3122 <= _3121;
        endcase
    end
    assign _3113 = _61[2:2];
    assign _3110 = _512 - _3030;
    assign _3111 = { gnd,
                     _3110 };
    assign _3112 = _3111 < _3033;
    assign _3123 = _3112 ? _3122 : _3113;
    assign _3106 = _3038[7:7];
    assign _3105 = _3038[6:6];
    assign _3104 = _3038[5:5];
    assign _3103 = _3038[4:4];
    assign _3102 = _3038[3:3];
    assign _3101 = _3038[2:2];
    assign _3100 = _3038[1:1];
    assign _3099 = _3038[0:0];
    always @* begin
        case (_3095)
        0:
            _3107 <= _3099;
        1:
            _3107 <= _3100;
        2:
            _3107 <= _3101;
        3:
            _3107 <= _3102;
        4:
            _3107 <= _3103;
        5:
            _3107 <= _3104;
        6:
            _3107 <= _3105;
        default:
            _3107 <= _3106;
        endcase
    end
    assign _3098 = _61[3:3];
    assign _3095 = _510 - _3030;
    assign _3096 = { gnd,
                     _3095 };
    assign _3097 = _3096 < _3033;
    assign _3108 = _3097 ? _3107 : _3098;
    assign _3091 = _3038[7:7];
    assign _3090 = _3038[6:6];
    assign _3089 = _3038[5:5];
    assign _3088 = _3038[4:4];
    assign _3087 = _3038[3:3];
    assign _3086 = _3038[2:2];
    assign _3085 = _3038[1:1];
    assign _3084 = _3038[0:0];
    always @* begin
        case (_3080)
        0:
            _3092 <= _3084;
        1:
            _3092 <= _3085;
        2:
            _3092 <= _3086;
        3:
            _3092 <= _3087;
        4:
            _3092 <= _3088;
        5:
            _3092 <= _3089;
        6:
            _3092 <= _3090;
        default:
            _3092 <= _3091;
        endcase
    end
    assign _3083 = _61[4:4];
    assign _3080 = _508 - _3030;
    assign _3081 = { gnd,
                     _3080 };
    assign _3082 = _3081 < _3033;
    assign _3093 = _3082 ? _3092 : _3083;
    assign _3076 = _3038[7:7];
    assign _3075 = _3038[6:6];
    assign _3074 = _3038[5:5];
    assign _3073 = _3038[4:4];
    assign _3072 = _3038[3:3];
    assign _3071 = _3038[2:2];
    assign _3070 = _3038[1:1];
    assign _3069 = _3038[0:0];
    always @* begin
        case (_3065)
        0:
            _3077 <= _3069;
        1:
            _3077 <= _3070;
        2:
            _3077 <= _3071;
        3:
            _3077 <= _3072;
        4:
            _3077 <= _3073;
        5:
            _3077 <= _3074;
        6:
            _3077 <= _3075;
        default:
            _3077 <= _3076;
        endcase
    end
    assign _3068 = _61[5:5];
    assign _3065 = _506 - _3030;
    assign _3066 = { gnd,
                     _3065 };
    assign _3067 = _3066 < _3033;
    assign _3078 = _3067 ? _3077 : _3068;
    assign _3061 = _3038[7:7];
    assign _3060 = _3038[6:6];
    assign _3059 = _3038[5:5];
    assign _3058 = _3038[4:4];
    assign _3057 = _3038[3:3];
    assign _3056 = _3038[2:2];
    assign _3055 = _3038[1:1];
    assign _3054 = _3038[0:0];
    always @* begin
        case (_3050)
        0:
            _3062 <= _3054;
        1:
            _3062 <= _3055;
        2:
            _3062 <= _3056;
        3:
            _3062 <= _3057;
        4:
            _3062 <= _3058;
        5:
            _3062 <= _3059;
        6:
            _3062 <= _3060;
        default:
            _3062 <= _3061;
        endcase
    end
    assign _3053 = _61[6:6];
    assign _3050 = _504 - _3030;
    assign _3051 = { gnd,
                     _3050 };
    assign _3052 = _3051 < _3033;
    assign _3063 = _3052 ? _3062 : _3053;
    assign _3046 = _3038[7:7];
    assign _3045 = _3038[6:6];
    assign _3044 = _3038[5:5];
    assign _3043 = _3038[4:4];
    assign _3042 = _3038[3:3];
    assign _3041 = _3038[2:2];
    assign _3040 = _3038[1:1];
    assign _3039 = _3038[0:0];
    always @* begin
        case (_3031)
        0:
            _3047 <= _3039;
        1:
            _3047 <= _3040;
        2:
            _3047 <= _3041;
        3:
            _3047 <= _3042;
        4:
            _3047 <= _3043;
        5:
            _3047 <= _3044;
        6:
            _3047 <= _3045;
        default:
            _3047 <= _3046;
        endcase
    end
    assign _3035 = _61[7:7];
    assign _3033 = cfg_t1_set_cfg[7:4];
    assign _2097 = _464[7:0];
    assign _2094 = _434 == _2061;
    assign _2092 = _428 & _432;
    assign _2095 = _2092 & _2094;
    assign _2096 = _2095 & _2088;
    assign _2098 = _2096 ? _2097 : cfg_t1_set_cfg;
    assign _49 = _2098;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_set_cfg <= _856;
        else
            cfg_t1_set_cfg <= _49;
    end
    assign _3030 = cfg_t1_set_cfg[2:0];
    assign _3031 = _502 - _3030;
    assign _3032 = { gnd,
                     _3031 };
    assign _3034 = _3032 < _3033;
    assign _3048 = _3034 ? _3047 : _3035;
    assign _3154 = { _3048,
                     _3063,
                     _3078,
                     _3093,
                     _3108,
                     _3123,
                     _3138,
                     _3153 };
    assign _2881 = _2754[7:7];
    assign _2880 = _2754[6:6];
    assign _2879 = _2754[5:5];
    assign _2878 = _2754[4:4];
    assign _2877 = _2754[3:3];
    assign _2876 = _2754[2:2];
    assign _2875 = _2754[1:1];
    assign _2874 = _2754[0:0];
    always @* begin
        case (_2868)
        0:
            _2882 <= _2874;
        1:
            _2882 <= _2875;
        2:
            _2882 <= _2876;
        3:
            _2882 <= _2877;
        4:
            _2882 <= _2878;
        5:
            _2882 <= _2879;
        6:
            _2882 <= _2880;
        default:
            _2882 <= _2881;
        endcase
    end
    assign _2873 = _2734[0:0];
    assign _2871 = { _8568,
                     _2331 };
    assign _2868 = _516 - _2327;
    assign _2869 = { gnd,
                     _2868 };
    assign _2872 = _2869 < _2871;
    assign _2883 = _2872 ? _2882 : _2873;
    assign _2864 = _2754[7:7];
    assign _2863 = _2754[6:6];
    assign _2862 = _2754[5:5];
    assign _2861 = _2754[4:4];
    assign _2860 = _2754[3:3];
    assign _2859 = _2754[2:2];
    assign _2858 = _2754[1:1];
    assign _2857 = _2754[0:0];
    always @* begin
        case (_2851)
        0:
            _2865 <= _2857;
        1:
            _2865 <= _2858;
        2:
            _2865 <= _2859;
        3:
            _2865 <= _2860;
        4:
            _2865 <= _2861;
        5:
            _2865 <= _2862;
        6:
            _2865 <= _2863;
        default:
            _2865 <= _2864;
        endcase
    end
    assign _2856 = _2734[1:1];
    assign _2854 = { _8568,
                     _2331 };
    assign _2851 = _514 - _2327;
    assign _2852 = { gnd,
                     _2851 };
    assign _2855 = _2852 < _2854;
    assign _2866 = _2855 ? _2865 : _2856;
    assign _2847 = _2754[7:7];
    assign _2846 = _2754[6:6];
    assign _2845 = _2754[5:5];
    assign _2844 = _2754[4:4];
    assign _2843 = _2754[3:3];
    assign _2842 = _2754[2:2];
    assign _2841 = _2754[1:1];
    assign _2840 = _2754[0:0];
    always @* begin
        case (_2834)
        0:
            _2848 <= _2840;
        1:
            _2848 <= _2841;
        2:
            _2848 <= _2842;
        3:
            _2848 <= _2843;
        4:
            _2848 <= _2844;
        5:
            _2848 <= _2845;
        6:
            _2848 <= _2846;
        default:
            _2848 <= _2847;
        endcase
    end
    assign _2839 = _2734[2:2];
    assign _2837 = { _8568,
                     _2331 };
    assign _2834 = _512 - _2327;
    assign _2835 = { gnd,
                     _2834 };
    assign _2838 = _2835 < _2837;
    assign _2849 = _2838 ? _2848 : _2839;
    assign _2830 = _2754[7:7];
    assign _2829 = _2754[6:6];
    assign _2828 = _2754[5:5];
    assign _2827 = _2754[4:4];
    assign _2826 = _2754[3:3];
    assign _2825 = _2754[2:2];
    assign _2824 = _2754[1:1];
    assign _2823 = _2754[0:0];
    always @* begin
        case (_2817)
        0:
            _2831 <= _2823;
        1:
            _2831 <= _2824;
        2:
            _2831 <= _2825;
        3:
            _2831 <= _2826;
        4:
            _2831 <= _2827;
        5:
            _2831 <= _2828;
        6:
            _2831 <= _2829;
        default:
            _2831 <= _2830;
        endcase
    end
    assign _2822 = _2734[3:3];
    assign _2820 = { _8568,
                     _2331 };
    assign _2817 = _510 - _2327;
    assign _2818 = { gnd,
                     _2817 };
    assign _2821 = _2818 < _2820;
    assign _2832 = _2821 ? _2831 : _2822;
    assign _2813 = _2754[7:7];
    assign _2812 = _2754[6:6];
    assign _2811 = _2754[5:5];
    assign _2810 = _2754[4:4];
    assign _2809 = _2754[3:3];
    assign _2808 = _2754[2:2];
    assign _2807 = _2754[1:1];
    assign _2806 = _2754[0:0];
    always @* begin
        case (_2800)
        0:
            _2814 <= _2806;
        1:
            _2814 <= _2807;
        2:
            _2814 <= _2808;
        3:
            _2814 <= _2809;
        4:
            _2814 <= _2810;
        5:
            _2814 <= _2811;
        6:
            _2814 <= _2812;
        default:
            _2814 <= _2813;
        endcase
    end
    assign _2805 = _2734[4:4];
    assign _2803 = { _8568,
                     _2331 };
    assign _2800 = _508 - _2327;
    assign _2801 = { gnd,
                     _2800 };
    assign _2804 = _2801 < _2803;
    assign _2815 = _2804 ? _2814 : _2805;
    assign _2796 = _2754[7:7];
    assign _2795 = _2754[6:6];
    assign _2794 = _2754[5:5];
    assign _2793 = _2754[4:4];
    assign _2792 = _2754[3:3];
    assign _2791 = _2754[2:2];
    assign _2790 = _2754[1:1];
    assign _2789 = _2754[0:0];
    always @* begin
        case (_2783)
        0:
            _2797 <= _2789;
        1:
            _2797 <= _2790;
        2:
            _2797 <= _2791;
        3:
            _2797 <= _2792;
        4:
            _2797 <= _2793;
        5:
            _2797 <= _2794;
        6:
            _2797 <= _2795;
        default:
            _2797 <= _2796;
        endcase
    end
    assign _2788 = _2734[5:5];
    assign _2786 = { _8568,
                     _2331 };
    assign _2783 = _506 - _2327;
    assign _2784 = { gnd,
                     _2783 };
    assign _2787 = _2784 < _2786;
    assign _2798 = _2787 ? _2797 : _2788;
    assign _2779 = _2754[7:7];
    assign _2778 = _2754[6:6];
    assign _2777 = _2754[5:5];
    assign _2776 = _2754[4:4];
    assign _2775 = _2754[3:3];
    assign _2774 = _2754[2:2];
    assign _2773 = _2754[1:1];
    assign _2772 = _2754[0:0];
    always @* begin
        case (_2766)
        0:
            _2780 <= _2772;
        1:
            _2780 <= _2773;
        2:
            _2780 <= _2774;
        3:
            _2780 <= _2775;
        4:
            _2780 <= _2776;
        5:
            _2780 <= _2777;
        6:
            _2780 <= _2778;
        default:
            _2780 <= _2779;
        endcase
    end
    assign _2771 = _2734[6:6];
    assign _2769 = { _8568,
                     _2331 };
    assign _2766 = _504 - _2327;
    assign _2767 = { gnd,
                     _2766 };
    assign _2770 = _2767 < _2769;
    assign _2781 = _2770 ? _2780 : _2771;
    assign _2762 = _2754[7:7];
    assign _2761 = _2754[6:6];
    assign _2760 = _2754[5:5];
    assign _2759 = _2754[4:4];
    assign _2758 = _2754[3:3];
    assign _2757 = _2754[2:2];
    assign _2756 = _2754[1:1];
    assign _2749 = _2747[3:2];
    assign _2750 = { _8568,
                     _2749 };
    assign _2745 = _2743[3:1];
    assign _2746 = { _1171,
                     _2745 };
    assign _2743 = _247[12:9];
    assign _2742 = _2739[0:0];
    assign _2747 = _2742 ? _2746 : _2743;
    assign _2741 = _2739[1:1];
    assign _2751 = _2741 ? _2750 : _2747;
    assign _2738 = { gnd,
                     _2331 };
    assign _2739 = _508 - _2738;
    assign _2740 = _2739[2:2];
    assign _2753 = _2740 ? _1131 : _2751;
    assign _2754 = { _1131,
                     _2753 };
    assign _2755 = _2754[0:0];
    always @* begin
        case (_2328)
        0:
            _2763 <= _2755;
        1:
            _2763 <= _2756;
        2:
            _2763 <= _2757;
        3:
            _2763 <= _2758;
        4:
            _2763 <= _2759;
        5:
            _2763 <= _2760;
        6:
            _2763 <= _2761;
        default:
            _2763 <= _2762;
        endcase
    end
    assign _2730 = _1626[7:7];
    assign _2729 = _1626[6:6];
    assign _2728 = _1626[5:5];
    assign _2727 = _1626[4:4];
    assign _2726 = _1626[3:3];
    assign _2725 = _1626[2:2];
    assign _2724 = _1626[1:1];
    assign _2723 = _1626[0:0];
    always @* begin
        case (_2719)
        0:
            _2731 <= _2723;
        1:
            _2731 <= _2724;
        2:
            _2731 <= _2725;
        3:
            _2731 <= _2726;
        4:
            _2731 <= _2727;
        5:
            _2731 <= _2728;
        6:
            _2731 <= _2729;
        default:
            _2731 <= _2730;
        endcase
    end
    assign _2722 = pin_out[0:0];
    assign _2719 = _516 - _2482;
    assign _2720 = { _8568,
                     _2719 };
    assign _2721 = _2720 < _1435;
    assign _2732 = _2721 ? _2731 : _2722;
    assign _2714 = _1626[7:7];
    assign _2713 = _1626[6:6];
    assign _2712 = _1626[5:5];
    assign _2711 = _1626[4:4];
    assign _2710 = _1626[3:3];
    assign _2709 = _1626[2:2];
    assign _2708 = _1626[1:1];
    assign _2707 = _1626[0:0];
    always @* begin
        case (_2703)
        0:
            _2715 <= _2707;
        1:
            _2715 <= _2708;
        2:
            _2715 <= _2709;
        3:
            _2715 <= _2710;
        4:
            _2715 <= _2711;
        5:
            _2715 <= _2712;
        6:
            _2715 <= _2713;
        default:
            _2715 <= _2714;
        endcase
    end
    assign _2706 = pin_out[1:1];
    assign _2703 = _514 - _2482;
    assign _2704 = { _8568,
                     _2703 };
    assign _2705 = _2704 < _1435;
    assign _2716 = _2705 ? _2715 : _2706;
    assign _2698 = _1626[7:7];
    assign _2697 = _1626[6:6];
    assign _2696 = _1626[5:5];
    assign _2695 = _1626[4:4];
    assign _2694 = _1626[3:3];
    assign _2693 = _1626[2:2];
    assign _2692 = _1626[1:1];
    assign _2691 = _1626[0:0];
    always @* begin
        case (_2687)
        0:
            _2699 <= _2691;
        1:
            _2699 <= _2692;
        2:
            _2699 <= _2693;
        3:
            _2699 <= _2694;
        4:
            _2699 <= _2695;
        5:
            _2699 <= _2696;
        6:
            _2699 <= _2697;
        default:
            _2699 <= _2698;
        endcase
    end
    assign _2690 = pin_out[2:2];
    assign _2687 = _512 - _2482;
    assign _2688 = { _8568,
                     _2687 };
    assign _2689 = _2688 < _1435;
    assign _2700 = _2689 ? _2699 : _2690;
    assign _2682 = _1626[7:7];
    assign _2681 = _1626[6:6];
    assign _2680 = _1626[5:5];
    assign _2679 = _1626[4:4];
    assign _2678 = _1626[3:3];
    assign _2677 = _1626[2:2];
    assign _2676 = _1626[1:1];
    assign _2675 = _1626[0:0];
    always @* begin
        case (_2671)
        0:
            _2683 <= _2675;
        1:
            _2683 <= _2676;
        2:
            _2683 <= _2677;
        3:
            _2683 <= _2678;
        4:
            _2683 <= _2679;
        5:
            _2683 <= _2680;
        6:
            _2683 <= _2681;
        default:
            _2683 <= _2682;
        endcase
    end
    assign _2674 = pin_out[3:3];
    assign _2671 = _510 - _2482;
    assign _2672 = { _8568,
                     _2671 };
    assign _2673 = _2672 < _1435;
    assign _2684 = _2673 ? _2683 : _2674;
    assign _2666 = _1626[7:7];
    assign _2665 = _1626[6:6];
    assign _2664 = _1626[5:5];
    assign _2663 = _1626[4:4];
    assign _2662 = _1626[3:3];
    assign _2661 = _1626[2:2];
    assign _2660 = _1626[1:1];
    assign _2659 = _1626[0:0];
    always @* begin
        case (_2655)
        0:
            _2667 <= _2659;
        1:
            _2667 <= _2660;
        2:
            _2667 <= _2661;
        3:
            _2667 <= _2662;
        4:
            _2667 <= _2663;
        5:
            _2667 <= _2664;
        6:
            _2667 <= _2665;
        default:
            _2667 <= _2666;
        endcase
    end
    assign _2658 = pin_out[4:4];
    assign _2655 = _508 - _2482;
    assign _2656 = { _8568,
                     _2655 };
    assign _2657 = _2656 < _1435;
    assign _2668 = _2657 ? _2667 : _2658;
    assign _2650 = _1626[7:7];
    assign _2649 = _1626[6:6];
    assign _2648 = _1626[5:5];
    assign _2647 = _1626[4:4];
    assign _2646 = _1626[3:3];
    assign _2645 = _1626[2:2];
    assign _2644 = _1626[1:1];
    assign _2643 = _1626[0:0];
    always @* begin
        case (_2639)
        0:
            _2651 <= _2643;
        1:
            _2651 <= _2644;
        2:
            _2651 <= _2645;
        3:
            _2651 <= _2646;
        4:
            _2651 <= _2647;
        5:
            _2651 <= _2648;
        6:
            _2651 <= _2649;
        default:
            _2651 <= _2650;
        endcase
    end
    assign _2642 = pin_out[5:5];
    assign _2639 = _506 - _2482;
    assign _2640 = { _8568,
                     _2639 };
    assign _2641 = _2640 < _1435;
    assign _2652 = _2641 ? _2651 : _2642;
    assign _2634 = _1626[7:7];
    assign _2633 = _1626[6:6];
    assign _2632 = _1626[5:5];
    assign _2631 = _1626[4:4];
    assign _2630 = _1626[3:3];
    assign _2629 = _1626[2:2];
    assign _2628 = _1626[1:1];
    assign _2627 = _1626[0:0];
    always @* begin
        case (_2623)
        0:
            _2635 <= _2627;
        1:
            _2635 <= _2628;
        2:
            _2635 <= _2629;
        3:
            _2635 <= _2630;
        4:
            _2635 <= _2631;
        5:
            _2635 <= _2632;
        6:
            _2635 <= _2633;
        default:
            _2635 <= _2634;
        endcase
    end
    assign _2626 = pin_out[6:6];
    assign _2623 = _504 - _2482;
    assign _2624 = { _8568,
                     _2623 };
    assign _2625 = _2624 < _1435;
    assign _2636 = _2625 ? _2635 : _2626;
    assign _2618 = _1626[7:7];
    assign _2617 = _1626[6:6];
    assign _2616 = _1626[5:5];
    assign _2615 = _1626[4:4];
    assign _2614 = _1626[3:3];
    assign _2613 = _1626[2:2];
    assign _2612 = _1626[1:1];
    assign _1622 = _1620[31:16];
    assign _1623 = { _607,
                     _1622 };
    assign _1618 = _1616[31:8];
    assign _1619 = { _283,
                     _1618 };
    assign _1614 = _1612[31:4];
    assign _1615 = { _1131,
                     _1614 };
    assign _1610 = _1608[31:2];
    assign _1611 = { _8568,
                     _1610 };
    assign _1606 = _1604[31:1];
    assign _1607 = { _1171,
                     _1606 };
    assign _1604 = { _607,
                     t0_osr };
    assign _1602 = _1597[0:0];
    assign _1608 = _1602 ? _1607 : _1604;
    assign _1601 = _1597[1:1];
    assign _1612 = _1601 ? _1611 : _1608;
    assign _1600 = _1597[2:2];
    assign _1616 = _1600 ? _1615 : _1612;
    assign _1599 = _1597[3:3];
    assign _1620 = _1599 ? _1619 : _1616;
    assign _1596 = 5'b10000;
    assign _1597 = _1596 - _1435;
    assign _1598 = _1597[4:4];
    assign _1624 = _1598 ? _1623 : _1620;
    assign _1625 = _1624[15:0];
    assign _2292 = _2291[15:0];
    assign _2294 = { _2292,
                     _607 };
    assign _2288 = _2287[23:0];
    assign _2290 = { _2288,
                     _283 };
    assign _2284 = _2283[27:0];
    assign _2286 = { _2284,
                     _1131 };
    assign _2280 = _2279[29:0];
    assign _2282 = { _2280,
                     _8568 };
    assign _2276 = _2275[30:0];
    assign _2278 = { _2276,
                     _1171 };
    assign _2275 = { _607,
                     t0_osr };
    assign _2273 = _1435[0:0];
    assign _2279 = _2273 ? _2278 : _2275;
    assign _2272 = _1435[1:1];
    assign _2283 = _2272 ? _2282 : _2279;
    assign _2271 = _1435[2:2];
    assign _2287 = _2271 ? _2286 : _2283;
    assign _2270 = _1435[3:3];
    assign _2291 = _2270 ? _2290 : _2287;
    assign _2269 = _1435[4:4];
    assign _2295 = _2269 ? _2294 : _2291;
    assign _2296 = _2295[15:0];
    assign _2265 = _2263[31:16];
    assign _2266 = { _607,
                     _2265 };
    assign _2261 = _2259[31:8];
    assign _2262 = { _283,
                     _2261 };
    assign _2257 = _2255[31:4];
    assign _2258 = { _1131,
                     _2257 };
    assign _2253 = _2251[31:2];
    assign _2254 = { _8568,
                     _2253 };
    assign _2249 = _2247[31:1];
    assign _2250 = { _1171,
                     _2249 };
    assign _2247 = { _607,
                     t0_osr };
    assign _2245 = _1435[0:0];
    assign _2251 = _2245 ? _2250 : _2247;
    assign _2244 = _1435[1:1];
    assign _2255 = _2244 ? _2254 : _2251;
    assign _2243 = _1435[2:2];
    assign _2259 = _2243 ? _2258 : _2255;
    assign _2242 = _1435[3:3];
    assign _2263 = _2242 ? _2262 : _2259;
    assign _2241 = _1435[4:4];
    assign _2267 = _2241 ? _2266 : _2263;
    assign _2268 = _2267[15:0];
    assign _2297 = _1563 ? _2296 : _2268;
    assign _2298 = _2156 ? _2215 : _2297;
    assign _2239 = _1399 ? _2215 : _2216;
    assign _2220 = _1526 == _508;
    assign _2236 = _2220 ? _2235 : _2216;
    assign _2237 = _1532 ? _2236 : _2216;
    assign _2219 = _1227 == _506;
    assign _2238 = _2219 ? _2237 : _2216;
    assign _2218 = _1227 == _508;
    assign _2240 = _2218 ? _2239 : _2238;
    assign _2217 = _1227 == _510;
    assign _2299 = _2217 ? _2298 : _2240;
    assign _2212 = t0_tx_wr == _1452;
    assign _2213 = _2119 & _2212;
    always @(posedge _268) begin
        if (_266)
            t0_tx_mem_3 <= _607;
        else
            if (_2213)
                t0_tx_mem_3 <= _2190;
    end
    assign _2206 = t0_tx_wr == _354;
    assign _2207 = _2119 & _2206;
    always @(posedge _268) begin
        if (_266)
            t0_tx_mem_2 <= _607;
        else
            if (_2207)
                t0_tx_mem_2 <= _2190;
    end
    assign _2200 = t0_tx_wr == _351;
    assign _2201 = _2119 & _2200;
    always @(posedge _268) begin
        if (_266)
            t0_tx_mem_1 <= _607;
        else
            if (_2201)
                t0_tx_mem_1 <= _2190;
    end
    assign _2124 = t0_tx_wr + _351;
    assign _2125 = _2119 ? _2124 : t0_tx_wr;
    assign _50 = _2125;
    always @(posedge _268) begin
        if (_266)
            t0_tx_wr <= _8568;
        else
            t0_tx_wr <= _50;
    end
    assign _2194 = t0_tx_wr == _8568;
    assign _2195 = _2119 & _2194;
    assign _2190 = _2102 ? _207 : _464;
    always @(posedge _268) begin
        if (_266)
            t0_tx_mem_0 <= _607;
        else
            if (_2195)
                t0_tx_mem_0 <= _2190;
    end
    assign _2132 = t0_tx_rd + _351;
    assign _2133 = _2127 ? _2132 : t0_tx_rd;
    assign _51 = _2133;
    always @(posedge _268) begin
        if (_266)
            t0_tx_rd <= _8568;
        else
            t0_tx_rd <= _51;
    end
    always @* begin
        case (t0_tx_rd)
        0:
            _2215 <= t0_tx_mem_0;
        1:
            _2215 <= t0_tx_mem_1;
        2:
            _2215 <= t0_tx_mem_2;
        default:
            _2215 <= t0_tx_mem_3;
        endcase
    end
    assign _2126 = ~ _1402;
    assign _2138 = ~ _1402;
    assign _2135 = _1227 == _508;
    assign _2136 = _1226 & _2135;
    assign _2137 = _2136 & _1399;
    assign _2139 = _2137 & _2138;
    assign _2157 = _2139 | _2156;
    assign _2160 = _2157 | _2159;
    assign _52 = _2160;
    assign _2127 = _52 & _2126;
    assign _2165 = { _8568,
                     _2127 };
    assign _2117 = t0_tx_level == _508;
    assign _2118 = ~ _2117;
    assign _2111 = _2099 == _8568;
    assign _2109 = _1042 == _351;
    assign _2112 = _2109 & _2111;
    assign _2113 = ~ _2112;
    assign _2104 = 7'b1001000;
    assign _2105 = _434 == _2104;
    assign _2103 = _428 & _432;
    assign _2106 = _2103 & _2105;
    assign _2107 = _2106 & _1189;
    assign _2114 = _2107 & _2113;
    assign _2101 = _2099 == _8568;
    assign _2102 = _260 & _2101;
    assign _2115 = _2102 | _2114;
    assign _2119 = _2115 & _2118;
    assign _2162 = { _8568,
                     _2119 };
    assign _2163 = t0_tx_level + _2162;
    assign _2166 = _2163 - _2165;
    assign _53 = _2166;
    always @(posedge _268) begin
        if (_266)
            t0_tx_level <= _516;
        else
            t0_tx_level <= _53;
    end
    assign _1402 = t0_tx_level == _516;
    assign _2155 = ~ _1402;
    assign _2149 = _2147[4:0];
    assign _2146 = { gnd,
                     _1435 };
    assign _2145 = { gnd,
                     t0_osr_count };
    assign _2147 = _2145 + _2146;
    assign _2144 = 6'b010000;
    assign _2148 = _2144 < _2147;
    assign _2151 = _2148 ? _1596 : _2149;
    assign _2152 = _2151 < cfg_t0_threshold;
    assign _2153 = ~ _2152;
    assign _2141 = _1227 == _510;
    assign _2142 = _1445 & _2141;
    assign _2143 = _2142 & _1413;
    assign _2154 = _2143 & _2153;
    assign _2156 = _2154 & _2155;
    assign _2184 = _2156 ? _1830 : _2151;
    assign _2181 = _1399 ? _1830 : _2168;
    assign _2175 = _1526 == _508;
    assign _2177 = _2175 ? _1830 : _2168;
    assign _2178 = _1532 ? _2177 : _2168;
    assign _2173 = _1227 == _506;
    assign _2179 = _2173 ? _2178 : _2168;
    assign _2172 = _1227 == _508;
    assign _2182 = _2172 ? _2181 : _2179;
    assign _2170 = _1227 == _510;
    assign _2185 = _2170 ? _2184 : _2182;
    assign _2168 = _2159 ? _1830 : t0_osr_count;
    assign _2186 = _1445 ? _2185 : _2168;
    assign _2187 = _1222 ? t0_osr_count : _2186;
    assign _2188 = _1216 ? t0_osr_count : _2187;
    assign _2189 = _1210 ? cfg_t0_threshold : _2188;
    assign _54 = _2189;
    assign _55 = _54;
    always @(posedge _268) begin
        if (_266)
            t0_osr_count <= _1830;
        else
            t0_osr_count <= _55;
    end
    assign _1418 = t0_osr_count < cfg_t0_threshold;
    assign _1419 = ~ _1418;
    assign _1413 = cfg_t0_shift[2:2];
    assign _1412 = _1227 == _510;
    assign _1414 = _1412 & _1413;
    assign _1420 = _1414 & _1419;
    assign _2158 = _1226 & _1420;
    assign _2159 = _2158 & _2155;
    assign _2216 = _2159 ? _2215 : t0_osr;
    assign _2300 = _1445 ? _2299 : _2216;
    assign _2301 = _1222 ? t0_osr : _2300;
    assign _2302 = _1216 ? t0_osr : _2301;
    assign _2304 = _1210 ? _607 : _2302;
    assign _56 = _2304;
    assign _57 = _56;
    always @(posedge _268) begin
        if (_266)
            t0_osr <= _607;
        else
            t0_osr <= _57;
    end
    assign _1595 = t0_osr & _1594;
    assign _1563 = cfg_t0_shift[0:0];
    assign _1626 = _1563 ? _1625 : _1595;
    assign _2611 = _1626[0:0];
    always @* begin
        case (_2607)
        0:
            _2619 <= _2611;
        1:
            _2619 <= _2612;
        2:
            _2619 <= _2613;
        3:
            _2619 <= _2614;
        4:
            _2619 <= _2615;
        5:
            _2619 <= _2616;
        6:
            _2619 <= _2617;
        default:
            _2619 <= _2618;
        endcase
    end
    assign _2610 = pin_out[7:7];
    assign _2607 = _502 - _2482;
    assign _2608 = { _8568,
                     _2607 };
    assign _2609 = _2608 < _1435;
    assign _2620 = _2609 ? _2619 : _2610;
    assign _2733 = { _2620,
                     _2636,
                     _2652,
                     _2668,
                     _2684,
                     _2700,
                     _2716,
                     _2732 };
    assign _2600 = _2235[7:7];
    assign _2599 = _2235[6:6];
    assign _2598 = _2235[5:5];
    assign _2597 = _2235[4:4];
    assign _2596 = _2235[3:3];
    assign _2595 = _2235[2:2];
    assign _2594 = _2235[1:1];
    assign _2593 = _2235[0:0];
    always @* begin
        case (_2589)
        0:
            _2601 <= _2593;
        1:
            _2601 <= _2594;
        2:
            _2601 <= _2595;
        3:
            _2601 <= _2596;
        4:
            _2601 <= _2597;
        5:
            _2601 <= _2598;
        6:
            _2601 <= _2599;
        default:
            _2601 <= _2600;
        endcase
    end
    assign _2592 = pin_out[0:0];
    assign _2589 = _516 - _2482;
    assign _2590 = { gnd,
                     _2589 };
    assign _2591 = _2590 < _2485;
    assign _2602 = _2591 ? _2601 : _2592;
    assign _2585 = _2235[7:7];
    assign _2584 = _2235[6:6];
    assign _2583 = _2235[5:5];
    assign _2582 = _2235[4:4];
    assign _2581 = _2235[3:3];
    assign _2580 = _2235[2:2];
    assign _2579 = _2235[1:1];
    assign _2578 = _2235[0:0];
    always @* begin
        case (_2574)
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
    assign _2577 = pin_out[1:1];
    assign _2574 = _514 - _2482;
    assign _2575 = { gnd,
                     _2574 };
    assign _2576 = _2575 < _2485;
    assign _2587 = _2576 ? _2586 : _2577;
    assign _2570 = _2235[7:7];
    assign _2569 = _2235[6:6];
    assign _2568 = _2235[5:5];
    assign _2567 = _2235[4:4];
    assign _2566 = _2235[3:3];
    assign _2565 = _2235[2:2];
    assign _2564 = _2235[1:1];
    assign _2563 = _2235[0:0];
    always @* begin
        case (_2559)
        0:
            _2571 <= _2563;
        1:
            _2571 <= _2564;
        2:
            _2571 <= _2565;
        3:
            _2571 <= _2566;
        4:
            _2571 <= _2567;
        5:
            _2571 <= _2568;
        6:
            _2571 <= _2569;
        default:
            _2571 <= _2570;
        endcase
    end
    assign _2562 = pin_out[2:2];
    assign _2559 = _512 - _2482;
    assign _2560 = { gnd,
                     _2559 };
    assign _2561 = _2560 < _2485;
    assign _2572 = _2561 ? _2571 : _2562;
    assign _2555 = _2235[7:7];
    assign _2554 = _2235[6:6];
    assign _2553 = _2235[5:5];
    assign _2552 = _2235[4:4];
    assign _2551 = _2235[3:3];
    assign _2550 = _2235[2:2];
    assign _2549 = _2235[1:1];
    assign _2548 = _2235[0:0];
    always @* begin
        case (_2544)
        0:
            _2556 <= _2548;
        1:
            _2556 <= _2549;
        2:
            _2556 <= _2550;
        3:
            _2556 <= _2551;
        4:
            _2556 <= _2552;
        5:
            _2556 <= _2553;
        6:
            _2556 <= _2554;
        default:
            _2556 <= _2555;
        endcase
    end
    assign _2547 = pin_out[3:3];
    assign _2544 = _510 - _2482;
    assign _2545 = { gnd,
                     _2544 };
    assign _2546 = _2545 < _2485;
    assign _2557 = _2546 ? _2556 : _2547;
    assign _2540 = _2235[7:7];
    assign _2539 = _2235[6:6];
    assign _2538 = _2235[5:5];
    assign _2537 = _2235[4:4];
    assign _2536 = _2235[3:3];
    assign _2535 = _2235[2:2];
    assign _2534 = _2235[1:1];
    assign _2533 = _2235[0:0];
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
    assign _2532 = pin_out[4:4];
    assign _2529 = _508 - _2482;
    assign _2530 = { gnd,
                     _2529 };
    assign _2531 = _2530 < _2485;
    assign _2542 = _2531 ? _2541 : _2532;
    assign _2525 = _2235[7:7];
    assign _2524 = _2235[6:6];
    assign _2523 = _2235[5:5];
    assign _2522 = _2235[4:4];
    assign _2521 = _2235[3:3];
    assign _2520 = _2235[2:2];
    assign _2519 = _2235[1:1];
    assign _2518 = _2235[0:0];
    always @* begin
        case (_2514)
        0:
            _2526 <= _2518;
        1:
            _2526 <= _2519;
        2:
            _2526 <= _2520;
        3:
            _2526 <= _2521;
        4:
            _2526 <= _2522;
        5:
            _2526 <= _2523;
        6:
            _2526 <= _2524;
        default:
            _2526 <= _2525;
        endcase
    end
    assign _2517 = pin_out[5:5];
    assign _2514 = _506 - _2482;
    assign _2515 = { gnd,
                     _2514 };
    assign _2516 = _2515 < _2485;
    assign _2527 = _2516 ? _2526 : _2517;
    assign _2510 = _2235[7:7];
    assign _2509 = _2235[6:6];
    assign _2508 = _2235[5:5];
    assign _2507 = _2235[4:4];
    assign _2506 = _2235[3:3];
    assign _2505 = _2235[2:2];
    assign _2504 = _2235[1:1];
    assign _2503 = _2235[0:0];
    always @* begin
        case (_2499)
        0:
            _2511 <= _2503;
        1:
            _2511 <= _2504;
        2:
            _2511 <= _2505;
        3:
            _2511 <= _2506;
        4:
            _2511 <= _2507;
        5:
            _2511 <= _2508;
        6:
            _2511 <= _2509;
        default:
            _2511 <= _2510;
        endcase
    end
    assign _2502 = pin_out[6:6];
    assign _2499 = _504 - _2482;
    assign _2500 = { gnd,
                     _2499 };
    assign _2501 = _2500 < _2485;
    assign _2512 = _2501 ? _2511 : _2502;
    assign _2495 = _2235[7:7];
    assign _2494 = _2235[6:6];
    assign _2493 = _2235[5:5];
    assign _2492 = _2235[4:4];
    assign _2491 = _2235[3:3];
    assign _2490 = _2235[2:2];
    assign _2489 = _2235[1:1];
    assign _2488 = _2235[0:0];
    always @* begin
        case (_2483)
        0:
            _2496 <= _2488;
        1:
            _2496 <= _2489;
        2:
            _2496 <= _2490;
        3:
            _2496 <= _2491;
        4:
            _2496 <= _2492;
        5:
            _2496 <= _2493;
        6:
            _2496 <= _2494;
        default:
            _2496 <= _2495;
        endcase
    end
    assign _2487 = pin_out[7:7];
    assign _2485 = cfg_t0_out_cfg[7:4];
    assign _2310 = _464[7:0];
    assign _2307 = _434 == _2068;
    assign _2305 = _428 & _432;
    assign _2308 = _2305 & _2307;
    assign _2309 = _2308 & _1189;
    assign _2311 = _2309 ? _2310 : cfg_t0_out_cfg;
    assign _58 = _2311;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_out_cfg <= _856;
        else
            cfg_t0_out_cfg <= _58;
    end
    assign _2482 = cfg_t0_out_cfg[2:0];
    assign _2483 = _502 - _2482;
    assign _2484 = { gnd,
                     _2483 };
    assign _2486 = _2484 < _2485;
    assign _2497 = _2486 ? _2496 : _2487;
    assign _2603 = { _2497,
                     _2512,
                     _2527,
                     _2542,
                     _2557,
                     _2572,
                     _2587,
                     _2602 };
    assign _2476 = _2363[7:7];
    assign _2475 = _2363[6:6];
    assign _2474 = _2363[5:5];
    assign _2473 = _2363[4:4];
    assign _2472 = _2363[3:3];
    assign _2471 = _2363[2:2];
    assign _2470 = _2363[1:1];
    assign _2469 = _2363[0:0];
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
    assign _2468 = pin_out[0:0];
    assign _2465 = _516 - _2355;
    assign _2466 = { gnd,
                     _2465 };
    assign _2467 = _2466 < _2358;
    assign _2478 = _2467 ? _2477 : _2468;
    assign _2461 = _2363[7:7];
    assign _2460 = _2363[6:6];
    assign _2459 = _2363[5:5];
    assign _2458 = _2363[4:4];
    assign _2457 = _2363[3:3];
    assign _2456 = _2363[2:2];
    assign _2455 = _2363[1:1];
    assign _2454 = _2363[0:0];
    always @* begin
        case (_2450)
        0:
            _2462 <= _2454;
        1:
            _2462 <= _2455;
        2:
            _2462 <= _2456;
        3:
            _2462 <= _2457;
        4:
            _2462 <= _2458;
        5:
            _2462 <= _2459;
        6:
            _2462 <= _2460;
        default:
            _2462 <= _2461;
        endcase
    end
    assign _2453 = pin_out[1:1];
    assign _2450 = _514 - _2355;
    assign _2451 = { gnd,
                     _2450 };
    assign _2452 = _2451 < _2358;
    assign _2463 = _2452 ? _2462 : _2453;
    assign _2446 = _2363[7:7];
    assign _2445 = _2363[6:6];
    assign _2444 = _2363[5:5];
    assign _2443 = _2363[4:4];
    assign _2442 = _2363[3:3];
    assign _2441 = _2363[2:2];
    assign _2440 = _2363[1:1];
    assign _2439 = _2363[0:0];
    always @* begin
        case (_2435)
        0:
            _2447 <= _2439;
        1:
            _2447 <= _2440;
        2:
            _2447 <= _2441;
        3:
            _2447 <= _2442;
        4:
            _2447 <= _2443;
        5:
            _2447 <= _2444;
        6:
            _2447 <= _2445;
        default:
            _2447 <= _2446;
        endcase
    end
    assign _2438 = pin_out[2:2];
    assign _2435 = _512 - _2355;
    assign _2436 = { gnd,
                     _2435 };
    assign _2437 = _2436 < _2358;
    assign _2448 = _2437 ? _2447 : _2438;
    assign _2431 = _2363[7:7];
    assign _2430 = _2363[6:6];
    assign _2429 = _2363[5:5];
    assign _2428 = _2363[4:4];
    assign _2427 = _2363[3:3];
    assign _2426 = _2363[2:2];
    assign _2425 = _2363[1:1];
    assign _2424 = _2363[0:0];
    always @* begin
        case (_2420)
        0:
            _2432 <= _2424;
        1:
            _2432 <= _2425;
        2:
            _2432 <= _2426;
        3:
            _2432 <= _2427;
        4:
            _2432 <= _2428;
        5:
            _2432 <= _2429;
        6:
            _2432 <= _2430;
        default:
            _2432 <= _2431;
        endcase
    end
    assign _2423 = pin_out[3:3];
    assign _2420 = _510 - _2355;
    assign _2421 = { gnd,
                     _2420 };
    assign _2422 = _2421 < _2358;
    assign _2433 = _2422 ? _2432 : _2423;
    assign _2416 = _2363[7:7];
    assign _2415 = _2363[6:6];
    assign _2414 = _2363[5:5];
    assign _2413 = _2363[4:4];
    assign _2412 = _2363[3:3];
    assign _2411 = _2363[2:2];
    assign _2410 = _2363[1:1];
    assign _2409 = _2363[0:0];
    always @* begin
        case (_2405)
        0:
            _2417 <= _2409;
        1:
            _2417 <= _2410;
        2:
            _2417 <= _2411;
        3:
            _2417 <= _2412;
        4:
            _2417 <= _2413;
        5:
            _2417 <= _2414;
        6:
            _2417 <= _2415;
        default:
            _2417 <= _2416;
        endcase
    end
    assign _2408 = pin_out[4:4];
    assign _2405 = _508 - _2355;
    assign _2406 = { gnd,
                     _2405 };
    assign _2407 = _2406 < _2358;
    assign _2418 = _2407 ? _2417 : _2408;
    assign _2401 = _2363[7:7];
    assign _2400 = _2363[6:6];
    assign _2399 = _2363[5:5];
    assign _2398 = _2363[4:4];
    assign _2397 = _2363[3:3];
    assign _2396 = _2363[2:2];
    assign _2395 = _2363[1:1];
    assign _2394 = _2363[0:0];
    always @* begin
        case (_2390)
        0:
            _2402 <= _2394;
        1:
            _2402 <= _2395;
        2:
            _2402 <= _2396;
        3:
            _2402 <= _2397;
        4:
            _2402 <= _2398;
        5:
            _2402 <= _2399;
        6:
            _2402 <= _2400;
        default:
            _2402 <= _2401;
        endcase
    end
    assign _2393 = pin_out[5:5];
    assign _2390 = _506 - _2355;
    assign _2391 = { gnd,
                     _2390 };
    assign _2392 = _2391 < _2358;
    assign _2403 = _2392 ? _2402 : _2393;
    assign _2386 = _2363[7:7];
    assign _2385 = _2363[6:6];
    assign _2384 = _2363[5:5];
    assign _2383 = _2363[4:4];
    assign _2382 = _2363[3:3];
    assign _2381 = _2363[2:2];
    assign _2380 = _2363[1:1];
    assign _2379 = _2363[0:0];
    always @* begin
        case (_2375)
        0:
            _2387 <= _2379;
        1:
            _2387 <= _2380;
        2:
            _2387 <= _2381;
        3:
            _2387 <= _2382;
        4:
            _2387 <= _2383;
        5:
            _2387 <= _2384;
        6:
            _2387 <= _2385;
        default:
            _2387 <= _2386;
        endcase
    end
    assign _2378 = pin_out[6:6];
    assign _2375 = _504 - _2355;
    assign _2376 = { gnd,
                     _2375 };
    assign _2377 = _2376 < _2358;
    assign _2388 = _2377 ? _2387 : _2378;
    assign _2371 = _2363[7:7];
    assign _2370 = _2363[6:6];
    assign _2369 = _2363[5:5];
    assign _2368 = _2363[4:4];
    assign _2367 = _2363[3:3];
    assign _2366 = _2363[2:2];
    assign _2365 = _2363[1:1];
    assign _2364 = _2363[0:0];
    always @* begin
        case (_2356)
        0:
            _2372 <= _2364;
        1:
            _2372 <= _2365;
        2:
            _2372 <= _2366;
        3:
            _2372 <= _2367;
        4:
            _2372 <= _2368;
        5:
            _2372 <= _2369;
        6:
            _2372 <= _2370;
        default:
            _2372 <= _2371;
        endcase
    end
    assign _2360 = pin_out[7:7];
    assign _2358 = cfg_t0_set_cfg[7:4];
    assign _2317 = _464[7:0];
    assign _2314 = _434 == _2077;
    assign _2312 = _428 & _432;
    assign _2315 = _2312 & _2314;
    assign _2316 = _2315 & _1189;
    assign _2318 = _2316 ? _2317 : cfg_t0_set_cfg;
    assign _59 = _2318;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_set_cfg <= _856;
        else
            cfg_t0_set_cfg <= _59;
    end
    assign _2355 = cfg_t0_set_cfg[2:0];
    assign _2356 = _502 - _2355;
    assign _2357 = { gnd,
                     _2356 };
    assign _2359 = _2357 < _2358;
    assign _2373 = _2359 ? _2372 : _2360;
    assign _2479 = { _2373,
                     _2388,
                     _2403,
                     _2418,
                     _2433,
                     _2448,
                     _2463,
                     _2478 };
    assign _2352 = _1451 == _8568;
    assign _2349 = _1227 == _504;
    assign _2350 = _1445 & _2349;
    assign _2353 = _2350 & _2352;
    assign _2480 = _2353 ? _2479 : pin_out;
    assign _2345 = _1526 == _512;
    assign _2346 = _1532 & _2345;
    assign _2342 = _1227 == _506;
    assign _2343 = _1445 & _2342;
    assign _2347 = _2343 & _2346;
    assign _2604 = _2347 ? _2603 : _2480;
    assign _2337 = _247[8:7];
    assign _2339 = _2337 == _8568;
    assign _2335 = _1227 == _510;
    assign _2336 = _1445 & _2335;
    assign _2340 = _2336 & _2339;
    assign _2734 = _2340 ? _2733 : _2604;
    assign _2735 = _2734[7:7];
    assign _2331 = cfg_t0_sideset[5:4];
    assign _2332 = { _8568,
                     _2331 };
    assign _2324 = _464[5:0];
    assign _2320 = 7'b1001100;
    assign _2321 = _434 == _2320;
    assign _2319 = _428 & _432;
    assign _2322 = _2319 & _2321;
    assign _2323 = _2322 & _1189;
    assign _2325 = _2323 ? _2324 : cfg_t0_sideset;
    assign _60 = _2325;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_sideset <= _1106;
        else
            cfg_t0_sideset <= _60;
    end
    assign _2327 = cfg_t0_sideset[2:0];
    assign _2328 = _502 - _2327;
    assign _2329 = { gnd,
                     _2328 };
    assign _2333 = _2329 < _2332;
    assign _2764 = _2333 ? _2763 : _2735;
    assign _2884 = { _2764,
                     _2781,
                     _2798,
                     _2815,
                     _2832,
                     _2849,
                     _2866,
                     _2883 };
    assign _2885 = _1222 ? pin_out : _2884;
    assign _2886 = _1216 ? pin_out : _2885;
    assign _2887 = _1210 ? pin_out : _2886;
    assign _61 = _2887;
    assign _3027 = _3025 == _8568;
    assign _3023 = _2922 == _504;
    assign _3024 = _3000 & _3023;
    assign _3028 = _3024 & _3027;
    assign _3155 = _3028 ? _3154 : _61;
    assign _3019 = _3011 == _512;
    assign _3020 = _3017 & _3019;
    assign _3009 = _2922 == _506;
    assign _3010 = _3000 & _3009;
    assign _3021 = _3010 & _3020;
    assign _3306 = _3021 ? _3305 : _3155;
    assign _3004 = _193[8:7];
    assign _3006 = _3004 == _8568;
    assign _3002 = _2922 == _510;
    assign _3003 = _3000 & _3002;
    assign _3007 = _3003 & _3006;
    assign _3495 = _3007 ? _3494 : _3306;
    assign _3496 = _3495[7:7];
    assign _2916 = { _8568,
                     _2915 };
    assign _2911 = cfg_t1_sideset[2:0];
    assign _2912 = _502 - _2911;
    assign _2913 = { gnd,
                     _2912 };
    assign _2917 = _2913 < _2916;
    assign _3525 = _2917 ? _3524 : _3496;
    assign _3645 = { _3525,
                     _3542,
                     _3559,
                     _3576,
                     _3593,
                     _3610,
                     _3627,
                     _3644 };
    assign _3646 = _2909 ? _61 : _3645;
    assign _3647 = _2903 ? _61 : _3646;
    assign _3648 = _2897 ? _61 : _3647;
    assign _62 = _3648;
    assign _3788 = _3786 == _8568;
    assign _3784 = _3683 == _504;
    assign _3785 = _3761 & _3784;
    assign _3789 = _3785 & _3788;
    assign _3916 = _3789 ? _3915 : _62;
    assign _3780 = _3772 == _512;
    assign _3781 = _3778 & _3780;
    assign _3770 = _3683 == _506;
    assign _3771 = _3761 & _3770;
    assign _3782 = _3771 & _3781;
    assign _4067 = _3782 ? _4066 : _3916;
    assign _3765 = _130[8:7];
    assign _3767 = _3765 == _8568;
    assign _3763 = _3683 == _510;
    assign _3764 = _3761 & _3763;
    assign _3768 = _3764 & _3767;
    assign _4256 = _3768 ? _4255 : _4067;
    assign _4257 = _4256[7:7];
    assign _3677 = { _8568,
                     _3676 };
    assign _3672 = cfg_t2_sideset[2:0];
    assign _3673 = _502 - _3672;
    assign _3674 = { gnd,
                     _3673 };
    assign _3678 = _3674 < _3677;
    assign _4286 = _3678 ? _4285 : _4257;
    assign _4406 = { _4286,
                     _4303,
                     _4320,
                     _4337,
                     _4354,
                     _4371,
                     _4388,
                     _4405 };
    assign _4407 = _3670 ? _62 : _4406;
    assign _4408 = _3664 ? _62 : _4407;
    assign _4409 = _3658 ? _62 : _4408;
    assign _63 = _4409;
    assign _7798 = _4534 == _8568;
    assign _7795 = _4450 == _504;
    assign _7796 = _4528 & _7795;
    assign _7799 = _7796 & _7798;
    assign _7923 = _7799 ? _7922 : _63;
    assign _7791 = _4609 == _512;
    assign _7792 = _4615 & _7791;
    assign _7788 = _4450 == _506;
    assign _7789 = _4528 & _7788;
    assign _7793 = _7789 & _7792;
    assign _8047 = _7793 ? _8046 : _7923;
    assign _7783 = _228[8:7];
    assign _7785 = _7783 == _8568;
    assign _7781 = _4450 == _510;
    assign _7782 = _4528 & _7781;
    assign _7786 = _7782 & _7785;
    assign _8177 = _7786 ? _8176 : _8047;
    assign _8178 = _8177[7:7];
    assign _7778 = { _8568,
                     _7737 };
    assign _7774 = cfg_t3_sideset[2:0];
    assign _7775 = _502 - _7774;
    assign _7776 = { gnd,
                     _7775 };
    assign _7779 = _7776 < _7778;
    assign _8206 = _7779 ? _8205 : _8178;
    assign _8326 = { _8206,
                     _8223,
                     _8240,
                     _8257,
                     _8274,
                     _8291,
                     _8308,
                     _8325 };
    assign _7750 = t3_delay_left - _8493;
    assign _7744 = _7742[3:2];
    assign _7745 = { _8568,
                     _7744 };
    assign _7739 = _7737[0:0];
    assign _7742 = _7739 ? _8485 : _8484;
    assign _4415 = _464[5:0];
    assign _4411 = 7'b1011100;
    assign _4412 = _434 == _4411;
    assign _4410 = _428 & _432;
    assign _4413 = _4410 & _4412;
    assign _4414 = _4413 & _2056;
    assign _4416 = _4414 ? _4415 : cfg_t3_sideset;
    assign _64 = _4416;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_sideset <= _1106;
        else
            cfg_t3_sideset <= _64;
    end
    assign _7737 = cfg_t3_sideset[5:4];
    assign _7738 = _7737[1:1];
    assign _7746 = _7738 ? _7745 : _7742;
    assign _7736 = _228[12:9];
    assign _7747 = _7736 & _7746;
    assign _4525 = _4524 & _965;
    assign _4490 = ~ _4482;
    assign _4489 = _4450 == _508;
    assign _4491 = _4489 & _4490;
    assign _4492 = _4491 & _965;
    assign _4481 = _4450 == _508;
    assign _4483 = _4481 & _4482;
    assign _4486 = _4483 & _4485;
    assign _4478 = ~ _4477;
    assign _4465 = ~ _4464;
    assign _7720 = _228[5:0];
    assign _4422 = _464[7:0];
    assign _4418 = 7'b1010001;
    assign _4419 = _434 == _4418;
    assign _4417 = _428 & _432;
    assign _4420 = _4417 & _4419;
    assign _4421 = _4420 & _2056;
    assign _4423 = _4421 ? _4422 : cfg_t3_start;
    assign _65 = _4423;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_start <= _283;
        else
            cfg_t3_start <= _65;
    end
    assign _4543 = cfg_t3_start[7:6];
    assign _4537 = _228[1:0];
    assign _4536 = _4534 == _1452;
    assign _4538 = _4536 ? _4537 : t3_page;
    assign _4533 = _4450 == _504;
    assign _4539 = _4533 ? _4538 : t3_page;
    assign _4540 = _4528 ? _4539 : t3_page;
    assign _4541 = _4445 ? t3_page : _4540;
    assign _4542 = _4439 ? t3_page : _4541;
    assign _4544 = _4433 ? _4543 : _4542;
    assign _66 = _4544;
    assign _67 = _66;
    always @(posedge _268) begin
        if (_266)
            t3_page <= _8568;
        else
            t3_page <= _67;
    end
    assign _7721 = { t3_page,
                     _7720 };
    assign _4550 = _464[7:0];
    assign _4546 = 7'b1010110;
    assign _4547 = _434 == _4546;
    assign _4545 = _428 & _432;
    assign _4548 = _4545 & _4547;
    assign _4549 = _4548 & _2056;
    assign _4551 = _4549 ? _4550 : cfg_t3_timeout_vector;
    assign _68 = _4551;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_timeout_vector <= _283;
        else
            cfg_t3_timeout_vector <= _68;
    end
    assign _7719 = _4450 == _516;
    assign _7722 = _7719 ? _7721 : cfg_t3_timeout_vector;
    assign _7717 = t3_pc + _584;
    assign _4560 = _4474 - _1476;
    assign _4561 = _4558 ? _4560 : t3_wait_count;
    assign _4562 = _4445 ? t3_wait_count : _4561;
    assign _4563 = _4439 ? t3_wait_count : _4562;
    assign _4565 = _4433 ? _607 : _4563;
    assign _69 = _4565;
    assign _70 = _69;
    always @(posedge _268) begin
        if (_266)
            t3_wait_count <= _607;
        else
            t3_wait_count <= _70;
    end
    assign _4567 = 7'b1011011;
    assign _4568 = _434 == _4567;
    assign _4566 = _428 & _432;
    assign _4569 = _4566 & _4568;
    assign _4570 = _4569 & _2056;
    assign _4571 = _4570 ? _464 : cfg_t3_timeout;
    assign _71 = _4571;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_timeout <= _607;
        else
            cfg_t3_timeout <= _71;
    end
    assign _4557 = ~ _4476;
    assign _4554 = ~ _4464;
    assign _4553 = _4450 == _514;
    assign _4555 = _4553 & _4554;
    assign _4556 = _4555 & _4467;
    assign _4558 = _4556 & _4557;
    assign _4573 = _4558 ? _1489 : t3_waiting;
    assign _4575 = _4528 ? _1171 : _4573;
    assign _4576 = _4445 ? t3_waiting : _4575;
    assign _4577 = _4439 ? t3_waiting : _4576;
    assign _4579 = _4433 ? _1171 : _4577;
    assign _72 = _4579;
    assign _73 = _72;
    always @(posedge _268) begin
        if (_266)
            t3_waiting <= _1171;
        else
            t3_waiting <= _73;
    end
    assign _4474 = t3_waiting ? t3_wait_count : cfg_t3_timeout;
    assign _4476 = _4474 == _607;
    assign _4467 = _228[4:4];
    assign _4477 = _4467 & _4476;
    assign _4463 = _228[8:8];
    assign _4461 = _1370[7:7];
    assign _4460 = _1370[6:6];
    assign _4459 = _1370[5:5];
    assign _4458 = _1370[4:4];
    assign _4457 = _1370[3:3];
    assign _4456 = _1370[2:2];
    assign _4455 = _1370[1:1];
    assign _4454 = _1370[0:0];
    assign _4453 = _228[7:5];
    always @* begin
        case (_4453)
        0:
            _4462 <= _4454;
        1:
            _4462 <= _4455;
        2:
            _4462 <= _4456;
        3:
            _4462 <= _4457;
        4:
            _4462 <= _4458;
        5:
            _4462 <= _4459;
        6:
            _4462 <= _4460;
        default:
            _4462 <= _4461;
        endcase
    end
    assign _4464 = _4462 == _4463;
    assign _7712 = ~ _4464;
    assign _7711 = _4450 == _514;
    assign _7713 = _7711 & _7712;
    assign _7714 = _7713 & _4477;
    assign _7707 = t3_isr_count < cfg_t3_threshold;
    assign _7706 = t3_osr_count < cfg_t3_threshold;
    assign _7704 = t3_x == t3_y;
    assign _7705 = ~ _7704;
    assign _7701 = t3_y == _607;
    assign _7702 = ~ _7701;
    assign _7703 = ~ _7702;
    assign _7686 = t3_x - _1476;
    assign _7684 = _7650 == _512;
    assign _7687 = _7684 ? _7686 : t3_x;
    assign _7680 = _7645 == _351;
    assign _7681 = _7680 ? _4709 : t3_x;
    assign _7675 = _4609 == _516;
    assign _7676 = _7675 ? _7473 : t3_x;
    assign _7677 = _4615 ? _7676 : t3_x;
    assign _7671 = _4534 == _351;
    assign _7672 = _7671 ? _7637 : t3_x;
    assign _7628 = ~ _7624;
    assign _7627 = _7622 | _7624;
    assign _7626 = _7622 & _7624;
    assign _7623 = _228[4:4];
    assign _7624 = _7623 ? t3_y : t3_x;
    assign _7654 = t3_y - _1476;
    assign _7652 = _7650 == _508;
    assign _7655 = _7652 ? _7654 : t3_y;
    assign _7645 = _228[8:7];
    assign _7647 = _7645 == _354;
    assign _7648 = _7647 ? _4709 : t3_y;
    assign _7465 = cfg_t3_shift[4:4];
    assign _7466 = { _7465,
                     _7465 };
    assign _7467 = { _7466,
                     _7466 };
    assign _7468 = { _7467,
                     _7467 };
    assign _7469 = { _7468,
                     _7468 };
    assign _7470 = { _7469,
                     _7469 };
    assign _4581 = 7'b1110011;
    assign _4582 = _434 == _4581;
    assign _4580 = _428 & _432;
    assign _4583 = _4580 & _4582;
    assign _4584 = _4583 & _2056;
    assign _4585 = _4584 ? _464 : cfg_t3_crc_init_lo;
    assign _74 = _4585;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_crc_init_lo <= _607;
        else
            cfg_t3_crc_init_lo <= _74;
    end
    assign _4587 = 7'b1110100;
    assign _4588 = _434 == _4587;
    assign _4586 = _428 & _432;
    assign _4589 = _4586 & _4588;
    assign _4590 = _4589 & _2056;
    assign _4591 = _4590 ? _464 : cfg_t3_crc_init_hi;
    assign _75 = _4591;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_crc_init_hi <= _607;
        else
            cfg_t3_crc_init_hi <= _75;
    end
    assign _4870 = { cfg_t3_crc_init_hi,
                     cfg_t3_crc_init_lo };
    assign _4867 = t3_crc[31:16];
    assign _4868 = { _607,
                     _4867 };
    assign _4869 = _4619 ? _4868 : _4864;
    assign _4871 = _4617 ? _4870 : _4869;
    assign _4872 = _4615 ? _4871 : _4864;
    assign _4865 = _4450 == _506;
    assign _4873 = _4865 ? _4872 : _4864;
    assign _4853 = _4833[15:15];
    assign _4852 = _4833[14:14];
    assign _4851 = _4833[13:13];
    assign _4850 = _4833[12:12];
    assign _4849 = _4833[11:11];
    assign _4848 = _4833[10:10];
    assign _4847 = _4833[9:9];
    assign _4846 = _4833[8:8];
    assign _4845 = _4833[7:7];
    assign _4844 = _4833[6:6];
    assign _4843 = _4833[5:5];
    assign _4842 = _4833[4:4];
    assign _4841 = _4833[3:3];
    assign _4840 = _4833[2:2];
    assign _4839 = _4833[1:1];
    assign _4838 = _4833[0:0];
    assign _4836 = _4518 - _1752;
    assign _4837 = _4836[3:0];
    always @* begin
        case (_4837)
        0:
            _4854 <= _4838;
        1:
            _4854 <= _4839;
        2:
            _4854 <= _4840;
        3:
            _4854 <= _4841;
        4:
            _4854 <= _4842;
        5:
            _4854 <= _4843;
        6:
            _4854 <= _4844;
        7:
            _4854 <= _4845;
        8:
            _4854 <= _4846;
        9:
            _4854 <= _4847;
        10:
            _4854 <= _4848;
        11:
            _4854 <= _4849;
        12:
            _4854 <= _4850;
        13:
            _4854 <= _4851;
        14:
            _4854 <= _4852;
        default:
            _4854 <= _4853;
        endcase
    end
    assign _4832 = _4831 & _4677;
    assign _4705 = _4703[31:16];
    assign _4706 = { _607,
                     _4705 };
    assign _4701 = _4699[31:8];
    assign _4702 = { _283,
                     _4701 };
    assign _4697 = _4695[31:4];
    assign _4698 = { _1131,
                     _4697 };
    assign _4693 = _4691[31:2];
    assign _4694 = { _8568,
                     _4693 };
    assign _4689 = _4687[31:1];
    assign _4690 = { _1171,
                     _4689 };
    assign _4687 = { _607,
                     t3_osr };
    assign _4685 = _4680[0:0];
    assign _4691 = _4685 ? _4690 : _4687;
    assign _4684 = _4680[1:1];
    assign _4695 = _4684 ? _4694 : _4691;
    assign _4683 = _4680[2:2];
    assign _4699 = _4683 ? _4698 : _4695;
    assign _4682 = _4680[3:3];
    assign _4703 = _4682 ? _4702 : _4699;
    assign _4680 = _1596 - _4518;
    assign _4681 = _4680[4:4];
    assign _4707 = _4681 ? _4706 : _4703;
    assign _4708 = _4707[15:0];
    assign _4678 = t3_osr & _4677;
    assign _4709 = _4646 ? _4708 : _4678;
    assign _4833 = _4631 ? _4832 : _4709;
    assign _4834 = _4833[0:0];
    assign _4648 = _4631 ? _4647 : _4646;
    assign _4855 = _4648 ? _4854 : _4834;
    assign _4645 = t3_crc[0:0];
    assign _4856 = _4645 ^ _4855;
    assign _4857 = { _4856,
                     _4856 };
    assign _4858 = { _4857,
                     _4857 };
    assign _4859 = { _4858,
                     _4858 };
    assign _4860 = { _4859,
                     _4859 };
    assign _4861 = { _4860,
                     _4860 };
    assign _4593 = 7'b1110001;
    assign _4594 = _434 == _4593;
    assign _4592 = _428 & _432;
    assign _4595 = _4592 & _4594;
    assign _4596 = _4595 & _2056;
    assign _4597 = _4596 ? _464 : cfg_t3_crc_poly_lo;
    assign _76 = _4597;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_crc_poly_lo <= _607;
        else
            cfg_t3_crc_poly_lo <= _76;
    end
    assign _4599 = 7'b1110010;
    assign _4600 = _434 == _4599;
    assign _4598 = _428 & _432;
    assign _4601 = _4598 & _4600;
    assign _4602 = _4601 & _2056;
    assign _4603 = _4602 ? _464 : cfg_t3_crc_poly_hi;
    assign _77 = _4603;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_crc_poly_hi <= _607;
        else
            cfg_t3_crc_poly_hi <= _77;
    end
    assign _4644 = { cfg_t3_crc_poly_hi,
                     cfg_t3_crc_poly_lo };
    assign _4862 = _4644 & _4861;
    assign _4642 = t3_crc[31:1];
    assign _4643 = { _1171,
                     _4642 };
    assign _4863 = _4643 ^ _4862;
    assign _4635 = _4450 == _512;
    assign _4633 = _4450 == _510;
    assign _4631 = cfg_t3_shift[5:5];
    assign _4636 = _4631 ? _4635 : _4633;
    assign _4619 = _4612 == _504;
    assign _4620 = _4619 ? gnd : t3_crc_run;
    assign _4617 = _4609 == _504;
    assign _4622 = _4617 ? _1489 : _4620;
    assign _4623 = _4615 ? _4622 : t3_crc_run;
    assign _4608 = _4450 == _506;
    assign _4624 = _4608 ? _4623 : t3_crc_run;
    assign _4625 = _4528 ? _4624 : t3_crc_run;
    assign _4626 = _4445 ? t3_crc_run : _4625;
    assign _4627 = _4439 ? t3_crc_run : _4626;
    assign _4629 = _4433 ? _1489 : _4627;
    assign _78 = _4629;
    assign _79 = _78;
    always @(posedge _268) begin
        if (_266)
            t3_crc_run <= _1171;
        else
            t3_crc_run <= _79;
    end
    assign _4630 = _4528 & t3_crc_run;
    assign _4637 = _4630 & _4636;
    assign _4864 = _4637 ? _4863 : t3_crc;
    assign _4874 = _4528 ? _4873 : _4864;
    assign _4875 = _4445 ? t3_crc : _4874;
    assign _4876 = _4439 ? t3_crc : _4875;
    assign _4877 = _4433 ? _4870 : _4876;
    assign _80 = _4877;
    assign _81 = _80;
    always @(posedge _268) begin
        if (_266)
            t3_crc <= _1556;
        else
            t3_crc <= _81;
    end
    assign _7471 = t3_crc ^ _7470;
    assign _7472 = _7471[15:0];
    assign _7530 = _7529[15:0];
    assign _7532 = { _7530,
                     _607 };
    assign _7526 = _7525[23:0];
    assign _7528 = { _7526,
                     _283 };
    assign _7522 = _7521[27:0];
    assign _7524 = { _7522,
                     _1131 };
    assign _7518 = _7517[29:0];
    assign _7520 = { _7518,
                     _8568 };
    assign _7514 = _7513[30:0];
    assign _7516 = { _7514,
                     _1171 };
    assign _7513 = { _607,
                     t3_osr };
    assign _7511 = _4518[0:0];
    assign _7517 = _7511 ? _7516 : _7513;
    assign _7510 = _4518[1:1];
    assign _7521 = _7510 ? _7520 : _7517;
    assign _7509 = _4518[2:2];
    assign _7525 = _7509 ? _7524 : _7521;
    assign _7508 = _4518[3:3];
    assign _7529 = _7508 ? _7528 : _7525;
    assign _7507 = _4518[4:4];
    assign _7533 = _7507 ? _7532 : _7529;
    assign _7534 = _7533[15:0];
    assign _7503 = _7501[31:16];
    assign _7504 = { _607,
                     _7503 };
    assign _7499 = _7497[31:8];
    assign _7500 = { _283,
                     _7499 };
    assign _7495 = _7493[31:4];
    assign _7496 = { _1131,
                     _7495 };
    assign _7491 = _7489[31:2];
    assign _7492 = { _8568,
                     _7491 };
    assign _7487 = _7485[31:1];
    assign _7488 = { _1171,
                     _7487 };
    assign _7485 = { _607,
                     t3_osr };
    assign _7483 = _4518[0:0];
    assign _7489 = _7483 ? _7488 : _7485;
    assign _7482 = _4518[1:1];
    assign _7493 = _7482 ? _7492 : _7489;
    assign _7481 = _4518[2:2];
    assign _7497 = _7481 ? _7496 : _7493;
    assign _7480 = _4518[3:3];
    assign _7501 = _7480 ? _7500 : _7497;
    assign _7479 = _4518[4:4];
    assign _7505 = _7479 ? _7504 : _7501;
    assign _7506 = _7505[15:0];
    assign _4646 = cfg_t3_shift[0:0];
    assign _7535 = _4646 ? _7534 : _7506;
    assign _7536 = _7397 ? _7456 : _7535;
    assign _7477 = _4482 ? _7456 : _7457;
    assign _7461 = _4609 == _508;
    assign _7474 = _7461 ? _7473 : _7457;
    assign _7475 = _4615 ? _7474 : _7457;
    assign _7460 = _4450 == _506;
    assign _7476 = _7460 ? _7475 : _7457;
    assign _7459 = _4450 == _508;
    assign _7478 = _7459 ? _7477 : _7476;
    assign _7458 = _4450 == _510;
    assign _7537 = _7458 ? _7536 : _7478;
    assign _7453 = t3_tx_wr == _1452;
    assign _7454 = _4897 & _7453;
    always @(posedge _268) begin
        if (_266)
            t3_tx_mem_3 <= _607;
        else
            if (_7454)
                t3_tx_mem_3 <= _7431;
    end
    assign _7447 = t3_tx_wr == _354;
    assign _7448 = _4897 & _7447;
    always @(posedge _268) begin
        if (_266)
            t3_tx_mem_2 <= _607;
        else
            if (_7448)
                t3_tx_mem_2 <= _7431;
    end
    assign _7441 = t3_tx_wr == _351;
    assign _7442 = _4897 & _7441;
    always @(posedge _268) begin
        if (_266)
            t3_tx_mem_1 <= _607;
        else
            if (_7442)
                t3_tx_mem_1 <= _7431;
    end
    assign _4902 = t3_tx_wr + _351;
    assign _4903 = _4897 ? _4902 : t3_tx_wr;
    assign _82 = _4903;
    always @(posedge _268) begin
        if (_266)
            t3_tx_wr <= _8568;
        else
            t3_tx_wr <= _82;
    end
    assign _7435 = t3_tx_wr == _8568;
    assign _7436 = _4897 & _7435;
    assign _990 = t3_rx_wr == _1452;
    assign _991 = _967 & _990;
    always @(posedge _268) begin
        if (_266)
            t3_rx_mem_3 <= _607;
        else
            if (_991)
                t3_rx_mem_3 <= _84;
    end
    assign _984 = t3_rx_wr == _354;
    assign _985 = _967 & _984;
    always @(posedge _268) begin
        if (_266)
            t3_rx_mem_2 <= _607;
        else
            if (_985)
                t3_rx_mem_2 <= _84;
    end
    assign _978 = t3_rx_wr == _351;
    assign _979 = _967 & _978;
    always @(posedge _268) begin
        if (_266)
            t3_rx_mem_1 <= _607;
        else
            if (_979)
                t3_rx_mem_1 <= _84;
    end
    assign _4905 = t3_rx_wr + _351;
    assign _4906 = _967 ? _4905 : t3_rx_wr;
    assign _83 = _4906;
    always @(posedge _268) begin
        if (_266)
            t3_rx_wr <= _8568;
        else
            t3_rx_wr <= _83;
    end
    assign _972 = t3_rx_wr == _8568;
    assign _973 = _967 & _972;
    assign _5086 = _5085[15:0];
    assign _5088 = { _5086,
                     _607 };
    assign _5082 = _5081[23:0];
    assign _5084 = { _5082,
                     _283 };
    assign _5078 = _5077[27:0];
    assign _5080 = { _5078,
                     _1131 };
    assign _5074 = _5073[29:0];
    assign _5076 = { _5074,
                     _8568 };
    assign _5072 = 32'b11111111111111111111111111111110;
    assign _5071 = 32'b11111111111111111111111111111111;
    assign _5070 = _4978[0:0];
    assign _5073 = _5070 ? _5072 : _5071;
    assign _5069 = _4978[1:1];
    assign _5077 = _5069 ? _5076 : _5073;
    assign _5068 = _4978[2:2];
    assign _5081 = _5068 ? _5080 : _5077;
    assign _5067 = _4978[3:3];
    assign _5085 = _5067 ? _5084 : _5081;
    assign _5066 = _4978[4:4];
    assign _5089 = _5066 ? _5088 : _5085;
    assign _5090 = _5089[15:0];
    assign _5091 = ~ _5090;
    assign _5092 = _5043 & _5091;
    assign _5062 = _5060[31:16];
    assign _5063 = { _607,
                     _5062 };
    assign _5058 = _5056[31:8];
    assign _5059 = { _283,
                     _5058 };
    assign _5054 = _5052[31:4];
    assign _5055 = { _1131,
                     _5054 };
    assign _5050 = _5048[31:2];
    assign _5051 = { _8568,
                     _5050 };
    assign _5046 = _5044[31:1];
    assign _5047 = { _1171,
                     _5046 };
    assign _5044 = { _607,
                     _5043 };
    assign _4984 = _4979[0:0];
    assign _5048 = _4984 ? _5047 : _5044;
    assign _4983 = _4979[1:1];
    assign _5052 = _4983 ? _5051 : _5048;
    assign _4982 = _4979[2:2];
    assign _5056 = _4982 ? _5055 : _5052;
    assign _4981 = _4979[3:3];
    assign _5060 = _4981 ? _5059 : _5056;
    assign _4979 = _1596 - _4978;
    assign _4980 = _4979[4:4];
    assign _5064 = _4980 ? _5063 : _5060;
    assign _5065 = _5064[15:0];
    assign _5093 = _4647 ? _5092 : _5065;
    assign _4962 = _4961[15:0];
    assign _4964 = { _4962,
                     _607 };
    assign _4958 = _4957[23:0];
    assign _4960 = { _4958,
                     _283 };
    assign _4954 = _4953[27:0];
    assign _4956 = { _4954,
                     _1131 };
    assign _4950 = _4949[29:0];
    assign _4952 = { _4950,
                     _8568 };
    assign _4946 = t3_isr_count[0:0];
    assign _4949 = _4946 ? _5072 : _5071;
    assign _4945 = t3_isr_count[1:1];
    assign _4953 = _4945 ? _4952 : _4949;
    assign _4944 = t3_isr_count[2:2];
    assign _4957 = _4944 ? _4956 : _4953;
    assign _4943 = t3_isr_count[3:3];
    assign _4961 = _4943 ? _4960 : _4957;
    assign _4942 = t3_isr_count[4:4];
    assign _4965 = _4942 ? _4964 : _4961;
    assign _4966 = _4965[15:0];
    assign _4967 = ~ _4966;
    assign _4968 = t3_isr & _4967;
    assign _4938 = _4936[31:16];
    assign _4939 = { _607,
                     _4938 };
    assign _4934 = _4932[31:8];
    assign _4935 = { _283,
                     _4934 };
    assign _4930 = _4928[31:4];
    assign _4931 = { _1131,
                     _4930 };
    assign _4926 = _4924[31:2];
    assign _4927 = { _8568,
                     _4926 };
    assign _4922 = _4920[31:1];
    assign _4923 = { _1171,
                     _4922 };
    assign _4920 = { _607,
                     t3_isr };
    assign _4915 = _4910[0:0];
    assign _4924 = _4915 ? _4923 : _4920;
    assign _4914 = _4910[1:1];
    assign _4928 = _4914 ? _4927 : _4924;
    assign _4913 = _4910[2:2];
    assign _4932 = _4913 ? _4931 : _4928;
    assign _4912 = _4910[3:3];
    assign _4936 = _4912 ? _4935 : _4932;
    assign _4910 = _1596 - t3_isr_count;
    assign _4911 = _4910[4:4];
    assign _4940 = _4911 ? _4939 : _4936;
    assign _4941 = _4940[15:0];
    assign _4969 = _4647 ? _4968 : _4941;
    assign _4908 = _4450 == _512;
    assign _5094 = _4908 ? _5093 : _4969;
    assign _84 = _5094;
    always @(posedge _268) begin
        if (_266)
            t3_rx_mem_0 <= _607;
        else
            if (_973)
                t3_rx_mem_0 <= _84;
    end
    assign _5139 = t3_rx_rd + _351;
    assign _5120 = t3_rx_level == _516;
    assign _5121 = ~ _5120;
    assign _5116 = _2099 == _1452;
    assign _5117 = _257 & _5116;
    assign _5111 = _2099 == _1452;
    assign _5109 = _1042 == _354;
    assign _5112 = _5109 & _5111;
    assign _5113 = ~ _5112;
    assign _5123 = { _8568,
                     _5122 };
    assign _966 = ~ _965;
    assign _5102 = _4528 & _4524;
    assign _965 = t3_rx_level == _508;
    assign _5100 = ~ _965;
    assign _5098 = ~ _4482;
    assign _5096 = _4450 == _508;
    assign _5097 = _4449 & _5096;
    assign _5099 = _5097 & _5098;
    assign _5101 = _5099 & _5100;
    assign _5103 = _5101 | _5102;
    assign _85 = _5103;
    assign _967 = _85 & _966;
    assign _5105 = { _8568,
                     _967 };
    assign _5106 = t3_rx_level + _5105;
    assign _5124 = _5106 - _5123;
    assign _86 = _5124;
    always @(posedge _268) begin
        if (_266)
            t3_rx_level <= _516;
        else
            t3_rx_level <= _86;
    end
    assign _5135 = t3_rx_level == _516;
    assign _5136 = ~ _5135;
    assign _5132 = cfg_pair == _1489;
    assign _5128 = 7'b1011001;
    assign _5129 = _612 == _5128;
    assign _5125 = _611[7:7];
    assign _5126 = ~ _5125;
    assign _5127 = _1177 & _5126;
    assign _5130 = _5127 & _5129;
    assign _5133 = _5130 & _5132;
    assign _5137 = _5133 & _5136;
    assign _87 = _5137;
    assign _5114 = _87 & _5113;
    assign _5118 = _5114 | _5117;
    assign _5122 = _5118 & _5121;
    assign _5140 = _5122 ? _5139 : t3_rx_rd;
    assign _88 = _5140;
    always @(posedge _268) begin
        if (_266)
            t3_rx_rd <= _8568;
        else
            t3_rx_rd <= _88;
    end
    always @* begin
        case (t3_rx_rd)
        0:
            _993 <= t3_rx_mem_0;
        1:
            _993 <= t3_rx_mem_1;
        2:
            _993 <= t3_rx_mem_2;
        default:
            _993 <= t3_rx_mem_3;
        endcase
    end
    assign _769 = t2_rx_wr == _1452;
    assign _770 = _746 & _769;
    always @(posedge _268) begin
        if (_266)
            t2_rx_mem_3 <= _607;
        else
            if (_770)
                t2_rx_mem_3 <= _90;
    end
    assign _763 = t2_rx_wr == _354;
    assign _764 = _746 & _763;
    always @(posedge _268) begin
        if (_266)
            t2_rx_mem_2 <= _607;
        else
            if (_764)
                t2_rx_mem_2 <= _90;
    end
    assign _757 = t2_rx_wr == _351;
    assign _758 = _746 & _757;
    always @(posedge _268) begin
        if (_266)
            t2_rx_mem_1 <= _607;
        else
            if (_758)
                t2_rx_mem_1 <= _90;
    end
    assign _5142 = t2_rx_wr + _351;
    assign _5143 = _746 ? _5142 : t2_rx_wr;
    assign _89 = _5143;
    always @(posedge _268) begin
        if (_266)
            t2_rx_wr <= _8568;
        else
            t2_rx_wr <= _89;
    end
    assign _751 = t2_rx_wr == _8568;
    assign _752 = _746 & _751;
    assign _5437 = _5436[15:0];
    assign _5439 = { _5437,
                     _607 };
    assign _5433 = _5432[23:0];
    assign _5435 = { _5433,
                     _283 };
    assign _5429 = _5428[27:0];
    assign _5431 = { _5429,
                     _1131 };
    assign _5425 = _5424[29:0];
    assign _5427 = { _5425,
                     _8568 };
    assign _5421 = _5213[0:0];
    assign _5424 = _5421 ? _5072 : _5071;
    assign _5420 = _5213[1:1];
    assign _5428 = _5420 ? _5427 : _5424;
    assign _5419 = _5213[2:2];
    assign _5432 = _5419 ? _5431 : _5428;
    assign _5418 = _5213[3:3];
    assign _5436 = _5418 ? _5435 : _5432;
    assign _5417 = _5213[4:4];
    assign _5440 = _5417 ? _5439 : _5436;
    assign _5441 = _5440[15:0];
    assign _5442 = ~ _5441;
    assign _5443 = _5394 & _5442;
    assign _5413 = _5411[31:16];
    assign _5414 = { _607,
                     _5413 };
    assign _5409 = _5407[31:8];
    assign _5410 = { _283,
                     _5409 };
    assign _5405 = _5403[31:4];
    assign _5406 = { _1131,
                     _5405 };
    assign _5401 = _5399[31:2];
    assign _5402 = { _8568,
                     _5401 };
    assign _5397 = _5395[31:1];
    assign _5398 = { _1171,
                     _5397 };
    assign _5395 = { _607,
                     _5394 };
    assign _5219 = _5214[0:0];
    assign _5399 = _5219 ? _5398 : _5395;
    assign _5218 = _5214[1:1];
    assign _5403 = _5218 ? _5402 : _5399;
    assign _5217 = _5214[2:2];
    assign _5407 = _5217 ? _5406 : _5403;
    assign _5216 = _5214[3:3];
    assign _5411 = _5216 ? _5410 : _5407;
    assign _5214 = _1596 - _5213;
    assign _5215 = _5214[4:4];
    assign _5415 = _5215 ? _5414 : _5411;
    assign _5416 = _5415[15:0];
    assign _5444 = _5146 ? _5443 : _5416;
    assign _5197 = _5196[15:0];
    assign _5199 = { _5197,
                     _607 };
    assign _5193 = _5192[23:0];
    assign _5195 = { _5193,
                     _283 };
    assign _5189 = _5188[27:0];
    assign _5191 = { _5189,
                     _1131 };
    assign _5185 = _5184[29:0];
    assign _5187 = { _5185,
                     _8568 };
    assign _5181 = t2_isr_count[0:0];
    assign _5184 = _5181 ? _5072 : _5071;
    assign _5180 = t2_isr_count[1:1];
    assign _5188 = _5180 ? _5187 : _5184;
    assign _5179 = t2_isr_count[2:2];
    assign _5192 = _5179 ? _5191 : _5188;
    assign _5178 = t2_isr_count[3:3];
    assign _5196 = _5178 ? _5195 : _5192;
    assign _5177 = t2_isr_count[4:4];
    assign _5200 = _5177 ? _5199 : _5196;
    assign _5201 = _5200[15:0];
    assign _5202 = ~ _5201;
    assign _5203 = t2_isr & _5202;
    assign _5173 = _5171[31:16];
    assign _5174 = { _607,
                     _5173 };
    assign _5169 = _5167[31:8];
    assign _5170 = { _283,
                     _5169 };
    assign _5165 = _5163[31:4];
    assign _5166 = { _1131,
                     _5165 };
    assign _5161 = _5159[31:2];
    assign _5162 = { _8568,
                     _5161 };
    assign _5157 = _5155[31:1];
    assign _5158 = { _1171,
                     _5157 };
    assign _5155 = { _607,
                     t2_isr };
    assign _5153 = _5148[0:0];
    assign _5159 = _5153 ? _5158 : _5155;
    assign _5152 = _5148[1:1];
    assign _5163 = _5152 ? _5162 : _5159;
    assign _5151 = _5148[2:2];
    assign _5167 = _5151 ? _5166 : _5163;
    assign _5150 = _5148[3:3];
    assign _5171 = _5150 ? _5170 : _5167;
    assign _5148 = _1596 - t2_isr_count;
    assign _5149 = _5148[4:4];
    assign _5175 = _5149 ? _5174 : _5171;
    assign _5176 = _5175[15:0];
    assign _5204 = _5146 ? _5203 : _5176;
    assign _5145 = _3683 == _512;
    assign _5445 = _5145 ? _5444 : _5204;
    assign _90 = _5445;
    always @(posedge _268) begin
        if (_266)
            t2_rx_mem_0 <= _607;
        else
            if (_752)
                t2_rx_mem_0 <= _90;
    end
    assign _6075 = t2_rx_rd + _351;
    assign _6056 = t2_rx_level == _516;
    assign _6057 = ~ _6056;
    assign _6052 = _2099 == _354;
    assign _6053 = _257 & _6052;
    assign _6047 = _2099 == _354;
    assign _6045 = _1042 == _354;
    assign _6048 = _6045 & _6047;
    assign _6049 = ~ _6048;
    assign _6059 = { _8568,
                     _6058 };
    assign _745 = ~ _744;
    assign _6038 = _3761 & _3757;
    assign _6036 = ~ _744;
    assign _6034 = ~ _3715;
    assign _6032 = _3683 == _508;
    assign _6008 = t2_delay_left - _8493;
    assign _6002 = _6000[3:2];
    assign _6003 = { _8568,
                     _6002 };
    assign _5997 = _3676[0:0];
    assign _6000 = _5997 ? _8485 : _8484;
    assign _5451 = _464[5:0];
    assign _5448 = _434 == _2320;
    assign _5446 = _428 & _432;
    assign _5449 = _5446 & _5448;
    assign _5450 = _5449 & _2072;
    assign _5452 = _5450 ? _5451 : cfg_t2_sideset;
    assign _91 = _5452;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_sideset <= _1106;
        else
            cfg_t2_sideset <= _91;
    end
    assign _3676 = cfg_t2_sideset[5:4];
    assign _5996 = _3676[1:1];
    assign _6004 = _5996 ? _6003 : _6000;
    assign _4265 = _130[12:9];
    assign _6005 = _4265 & _6004;
    assign _3758 = _3757 & _744;
    assign _744 = t2_rx_level == _508;
    assign _3723 = ~ _3715;
    assign _3722 = _3683 == _508;
    assign _3724 = _3722 & _3723;
    assign _3725 = _3724 & _744;
    assign _3714 = _3683 == _508;
    assign _3716 = _3714 & _3715;
    assign _3719 = _3716 & _3718;
    assign _3711 = ~ _3710;
    assign _3698 = ~ _3697;
    assign _5977 = _130[5:0];
    assign _5458 = _464[7:0];
    assign _5455 = _434 == _1185;
    assign _5453 = _428 & _432;
    assign _5456 = _5453 & _5455;
    assign _5457 = _5456 & _2072;
    assign _5459 = _5457 ? _5458 : cfg_t2_start;
    assign _92 = _5459;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_start <= _283;
        else
            cfg_t2_start <= _92;
    end
    assign _5473 = cfg_t2_start[7:6];
    assign _5467 = _130[1:0];
    assign _5466 = _3786 == _1452;
    assign _5468 = _5466 ? _5467 : t2_page;
    assign _5464 = _3683 == _504;
    assign _5469 = _5464 ? _5468 : t2_page;
    assign _5470 = _3761 ? _5469 : t2_page;
    assign _5471 = _3670 ? t2_page : _5470;
    assign _5472 = _3664 ? t2_page : _5471;
    assign _5474 = _3658 ? _5473 : _5472;
    assign _93 = _5474;
    assign _94 = _93;
    always @(posedge _268) begin
        if (_266)
            t2_page <= _8568;
        else
            t2_page <= _94;
    end
    assign _5978 = { t2_page,
                     _5977 };
    assign _5480 = _464[7:0];
    assign _5477 = _434 == _1463;
    assign _5475 = _428 & _432;
    assign _5478 = _5475 & _5477;
    assign _5479 = _5478 & _2072;
    assign _5481 = _5479 ? _5480 : cfg_t2_timeout_vector;
    assign _95 = _5481;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_timeout_vector <= _283;
        else
            cfg_t2_timeout_vector <= _95;
    end
    assign _5976 = _3683 == _516;
    assign _5979 = _5976 ? _5978 : cfg_t2_timeout_vector;
    assign _5974 = t2_pc + _584;
    assign _5490 = _3707 - _1476;
    assign _5491 = _5488 ? _5490 : t2_wait_count;
    assign _5492 = _3670 ? t2_wait_count : _5491;
    assign _5493 = _3664 ? t2_wait_count : _5492;
    assign _5495 = _3658 ? _607 : _5493;
    assign _96 = _5495;
    assign _97 = _96;
    always @(posedge _268) begin
        if (_266)
            t2_wait_count <= _607;
        else
            t2_wait_count <= _97;
    end
    assign _5498 = _434 == _1484;
    assign _5496 = _428 & _432;
    assign _5499 = _5496 & _5498;
    assign _5500 = _5499 & _2072;
    assign _5501 = _5500 ? _464 : cfg_t2_timeout;
    assign _98 = _5501;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_timeout <= _607;
        else
            cfg_t2_timeout <= _98;
    end
    assign _5487 = ~ _3709;
    assign _5484 = ~ _3697;
    assign _5483 = _3683 == _514;
    assign _5485 = _5483 & _5484;
    assign _5486 = _5485 & _3700;
    assign _5488 = _5486 & _5487;
    assign _5503 = _5488 ? _1489 : t2_waiting;
    assign _5505 = _3761 ? _1171 : _5503;
    assign _5506 = _3670 ? t2_waiting : _5505;
    assign _5507 = _3664 ? t2_waiting : _5506;
    assign _5509 = _3658 ? _1171 : _5507;
    assign _99 = _5509;
    assign _100 = _99;
    always @(posedge _268) begin
        if (_266)
            t2_waiting <= _1171;
        else
            t2_waiting <= _100;
    end
    assign _3707 = t2_waiting ? t2_wait_count : cfg_t2_timeout;
    assign _3709 = _3707 == _607;
    assign _3700 = _130[4:4];
    assign _3710 = _3700 & _3709;
    assign _3696 = _130[8:8];
    assign _3694 = _1370[7:7];
    assign _3693 = _1370[6:6];
    assign _3692 = _1370[5:5];
    assign _3691 = _1370[4:4];
    assign _3690 = _1370[3:3];
    assign _3689 = _1370[2:2];
    assign _3688 = _1370[1:1];
    assign _3687 = _1370[0:0];
    assign _3686 = _130[7:5];
    always @* begin
        case (_3686)
        0:
            _3695 <= _3687;
        1:
            _3695 <= _3688;
        2:
            _3695 <= _3689;
        3:
            _3695 <= _3690;
        4:
            _3695 <= _3691;
        5:
            _3695 <= _3692;
        6:
            _3695 <= _3693;
        default:
            _3695 <= _3694;
        endcase
    end
    assign _3697 = _3695 == _3696;
    assign _5969 = ~ _3697;
    assign _5968 = _3683 == _514;
    assign _5970 = _5968 & _5969;
    assign _5971 = _5970 & _3710;
    assign _5964 = t2_isr_count < cfg_t2_threshold;
    assign _5963 = t2_osr_count < cfg_t2_threshold;
    assign _5961 = t2_x == t2_y;
    assign _5962 = ~ _5961;
    assign _5958 = t2_y == _607;
    assign _5959 = ~ _5958;
    assign _5960 = ~ _5959;
    assign _5943 = t2_x - _1476;
    assign _5941 = _5907 == _512;
    assign _5944 = _5941 ? _5943 : t2_x;
    assign _5937 = _5902 == _351;
    assign _5938 = _5937 ? _4132 : t2_x;
    assign _5932 = _3772 == _516;
    assign _5933 = _5932 ? _3950 : t2_x;
    assign _5934 = _3778 ? _5933 : t2_x;
    assign _5928 = _3786 == _351;
    assign _5929 = _5928 ? _3799 : t2_x;
    assign _5888 = ~ _5884;
    assign _5887 = _5882 | _5884;
    assign _5886 = _5882 & _5884;
    assign _5883 = _130[4:4];
    assign _5884 = _5883 ? t2_y : t2_x;
    assign _5911 = t2_y - _1476;
    assign _5909 = _5907 == _508;
    assign _5912 = _5909 ? _5911 : t2_y;
    assign _5902 = _130[8:7];
    assign _5904 = _5902 == _354;
    assign _5905 = _5904 ? _4132 : t2_y;
    assign _3942 = cfg_t2_shift[4:4];
    assign _3943 = { _3942,
                     _3942 };
    assign _3944 = { _3943,
                     _3943 };
    assign _3945 = { _3944,
                     _3944 };
    assign _3946 = { _3945,
                     _3945 };
    assign _3947 = { _3946,
                     _3946 };
    assign _5512 = _434 == _1498;
    assign _5510 = _428 & _432;
    assign _5513 = _5510 & _5512;
    assign _5514 = _5513 & _2072;
    assign _5515 = _5514 ? _464 : cfg_t2_crc_init_lo;
    assign _101 = _5515;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_crc_init_lo <= _607;
        else
            cfg_t2_crc_init_lo <= _101;
    end
    assign _5518 = _434 == _1504;
    assign _5516 = _428 & _432;
    assign _5519 = _5516 & _5518;
    assign _5520 = _5519 & _2072;
    assign _5521 = _5520 ? _464 : cfg_t2_crc_init_hi;
    assign _102 = _5521;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_crc_init_hi <= _607;
        else
            cfg_t2_crc_init_hi <= _102;
    end
    assign _5605 = { cfg_t2_crc_init_hi,
                     cfg_t2_crc_init_lo };
    assign _5602 = t2_crc[31:16];
    assign _5603 = { _607,
                     _5602 };
    assign _5604 = _5542 ? _5603 : _5599;
    assign _5606 = _5540 ? _5605 : _5604;
    assign _5607 = _3778 ? _5606 : _5599;
    assign _5600 = _3683 == _506;
    assign _5608 = _5600 ? _5607 : _5599;
    assign _5588 = _5568[15:15];
    assign _5587 = _5568[14:14];
    assign _5586 = _5568[13:13];
    assign _5585 = _5568[12:12];
    assign _5584 = _5568[11:11];
    assign _5583 = _5568[10:10];
    assign _5582 = _5568[9:9];
    assign _5581 = _5568[8:8];
    assign _5580 = _5568[7:7];
    assign _5579 = _5568[6:6];
    assign _5578 = _5568[5:5];
    assign _5577 = _5568[4:4];
    assign _5576 = _5568[3:3];
    assign _5575 = _5568[2:2];
    assign _5574 = _5568[1:1];
    assign _5573 = _5568[0:0];
    assign _5571 = _3751 - _1752;
    assign _5572 = _5571[3:0];
    always @* begin
        case (_5572)
        0:
            _5589 <= _5573;
        1:
            _5589 <= _5574;
        2:
            _5589 <= _5575;
        3:
            _5589 <= _5576;
        4:
            _5589 <= _5577;
        5:
            _5589 <= _5578;
        6:
            _5589 <= _5579;
        7:
            _5589 <= _5580;
        8:
            _5589 <= _5581;
        9:
            _5589 <= _5582;
        10:
            _5589 <= _5583;
        11:
            _5589 <= _5584;
        12:
            _5589 <= _5585;
        13:
            _5589 <= _5586;
        14:
            _5589 <= _5587;
        default:
            _5589 <= _5588;
        endcase
    end
    assign _5567 = _5341 & _4100;
    assign _4128 = _4126[31:16];
    assign _4129 = { _607,
                     _4128 };
    assign _4124 = _4122[31:8];
    assign _4125 = { _283,
                     _4124 };
    assign _4120 = _4118[31:4];
    assign _4121 = { _1131,
                     _4120 };
    assign _4116 = _4114[31:2];
    assign _4117 = { _8568,
                     _4116 };
    assign _4112 = _4110[31:1];
    assign _4113 = { _1171,
                     _4112 };
    assign _4110 = { _607,
                     t2_osr };
    assign _4108 = _4103[0:0];
    assign _4114 = _4108 ? _4113 : _4110;
    assign _4107 = _4103[1:1];
    assign _4118 = _4107 ? _4117 : _4114;
    assign _4106 = _4103[2:2];
    assign _4122 = _4106 ? _4121 : _4118;
    assign _4105 = _4103[3:3];
    assign _4126 = _4105 ? _4125 : _4122;
    assign _4103 = _1596 - _3751;
    assign _4104 = _4103[4:4];
    assign _4130 = _4104 ? _4129 : _4126;
    assign _4131 = _4130[15:0];
    assign _4101 = t2_osr & _4100;
    assign _4132 = _4074 ? _4131 : _4101;
    assign _5568 = _5554 ? _5567 : _4132;
    assign _5569 = _5568[0:0];
    assign _5566 = _5554 ? _5146 : _4074;
    assign _5590 = _5566 ? _5589 : _5569;
    assign _5565 = t2_crc[0:0];
    assign _5591 = _5565 ^ _5590;
    assign _5592 = { _5591,
                     _5591 };
    assign _5593 = { _5592,
                     _5592 };
    assign _5594 = { _5593,
                     _5593 };
    assign _5595 = { _5594,
                     _5594 };
    assign _5596 = { _5595,
                     _5595 };
    assign _5524 = _434 == _1510;
    assign _5522 = _428 & _432;
    assign _5525 = _5522 & _5524;
    assign _5526 = _5525 & _2072;
    assign _5527 = _5526 ? _464 : cfg_t2_crc_poly_lo;
    assign _103 = _5527;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_crc_poly_lo <= _607;
        else
            cfg_t2_crc_poly_lo <= _103;
    end
    assign _5530 = _434 == _1516;
    assign _5528 = _428 & _432;
    assign _5531 = _5528 & _5530;
    assign _5532 = _5531 & _2072;
    assign _5533 = _5532 ? _464 : cfg_t2_crc_poly_hi;
    assign _104 = _5533;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_crc_poly_hi <= _607;
        else
            cfg_t2_crc_poly_hi <= _104;
    end
    assign _5564 = { cfg_t2_crc_poly_hi,
                     cfg_t2_crc_poly_lo };
    assign _5597 = _5564 & _5596;
    assign _5562 = t2_crc[31:1];
    assign _5563 = { _1171,
                     _5562 };
    assign _5598 = _5563 ^ _5597;
    assign _5558 = _3683 == _512;
    assign _5556 = _3683 == _510;
    assign _5554 = cfg_t2_shift[5:5];
    assign _5559 = _5554 ? _5558 : _5556;
    assign _5542 = _3775 == _504;
    assign _5543 = _5542 ? gnd : t2_crc_run;
    assign _5540 = _3772 == _504;
    assign _5545 = _5540 ? _1489 : _5543;
    assign _5546 = _3778 ? _5545 : t2_crc_run;
    assign _5538 = _3683 == _506;
    assign _5547 = _5538 ? _5546 : t2_crc_run;
    assign _5548 = _3761 ? _5547 : t2_crc_run;
    assign _5549 = _3670 ? t2_crc_run : _5548;
    assign _5550 = _3664 ? t2_crc_run : _5549;
    assign _5552 = _3658 ? _1489 : _5550;
    assign _105 = _5552;
    assign _106 = _105;
    always @(posedge _268) begin
        if (_266)
            t2_crc_run <= _1171;
        else
            t2_crc_run <= _106;
    end
    assign _5553 = _3761 & t2_crc_run;
    assign _5560 = _5553 & _5559;
    assign _5599 = _5560 ? _5598 : t2_crc;
    assign _5609 = _3761 ? _5608 : _5599;
    assign _5610 = _3670 ? t2_crc : _5609;
    assign _5611 = _3664 ? t2_crc : _5610;
    assign _5612 = _3658 ? _5605 : _5611;
    assign _107 = _5612;
    assign _108 = _107;
    always @(posedge _268) begin
        if (_266)
            t2_crc <= _1556;
        else
            t2_crc <= _108;
    end
    assign _3948 = t2_crc ^ _3947;
    assign _3949 = _3948[15:0];
    assign _5790 = _5789[15:0];
    assign _5792 = { _5790,
                     _607 };
    assign _5786 = _5785[23:0];
    assign _5788 = { _5786,
                     _283 };
    assign _5782 = _5781[27:0];
    assign _5784 = { _5782,
                     _1131 };
    assign _5778 = _5777[29:0];
    assign _5780 = { _5778,
                     _8568 };
    assign _5774 = _5773[30:0];
    assign _5776 = { _5774,
                     _1171 };
    assign _5773 = { _607,
                     t2_osr };
    assign _5771 = _3751[0:0];
    assign _5777 = _5771 ? _5776 : _5773;
    assign _5770 = _3751[1:1];
    assign _5781 = _5770 ? _5780 : _5777;
    assign _5769 = _3751[2:2];
    assign _5785 = _5769 ? _5784 : _5781;
    assign _5768 = _3751[3:3];
    assign _5789 = _5768 ? _5788 : _5785;
    assign _5767 = _3751[4:4];
    assign _5793 = _5767 ? _5792 : _5789;
    assign _5794 = _5793[15:0];
    assign _5763 = _5761[31:16];
    assign _5764 = { _607,
                     _5763 };
    assign _5759 = _5757[31:8];
    assign _5760 = { _283,
                     _5759 };
    assign _5755 = _5753[31:4];
    assign _5756 = { _1131,
                     _5755 };
    assign _5751 = _5749[31:2];
    assign _5752 = { _8568,
                     _5751 };
    assign _5747 = _5745[31:1];
    assign _5748 = { _1171,
                     _5747 };
    assign _5745 = { _607,
                     t2_osr };
    assign _5743 = _3751[0:0];
    assign _5749 = _5743 ? _5748 : _5745;
    assign _5742 = _3751[1:1];
    assign _5753 = _5742 ? _5752 : _5749;
    assign _5741 = _3751[2:2];
    assign _5757 = _5741 ? _5756 : _5753;
    assign _5740 = _3751[3:3];
    assign _5761 = _5740 ? _5760 : _5757;
    assign _5739 = _3751[4:4];
    assign _5765 = _5739 ? _5764 : _5761;
    assign _5766 = _5765[15:0];
    assign _4074 = cfg_t2_shift[0:0];
    assign _5795 = _4074 ? _5794 : _5766;
    assign _5796 = _5669 ? _5728 : _5795;
    assign _5737 = _3715 ? _5728 : _5729;
    assign _5733 = _3772 == _508;
    assign _5734 = _5733 ? _3950 : _5729;
    assign _5735 = _3778 ? _5734 : _5729;
    assign _5732 = _3683 == _506;
    assign _5736 = _5732 ? _5735 : _5729;
    assign _5731 = _3683 == _508;
    assign _5738 = _5731 ? _5737 : _5736;
    assign _5730 = _3683 == _510;
    assign _5797 = _5730 ? _5796 : _5738;
    assign _5725 = t2_tx_wr == _1452;
    assign _5726 = _5632 & _5725;
    always @(posedge _268) begin
        if (_266)
            t2_tx_mem_3 <= _607;
        else
            if (_5726)
                t2_tx_mem_3 <= _5703;
    end
    assign _5719 = t2_tx_wr == _354;
    assign _5720 = _5632 & _5719;
    always @(posedge _268) begin
        if (_266)
            t2_tx_mem_2 <= _607;
        else
            if (_5720)
                t2_tx_mem_2 <= _5703;
    end
    assign _5713 = t2_tx_wr == _351;
    assign _5714 = _5632 & _5713;
    always @(posedge _268) begin
        if (_266)
            t2_tx_mem_1 <= _607;
        else
            if (_5714)
                t2_tx_mem_1 <= _5703;
    end
    assign _5637 = t2_tx_wr + _351;
    assign _5638 = _5632 ? _5637 : t2_tx_wr;
    assign _109 = _5638;
    always @(posedge _268) begin
        if (_266)
            t2_tx_wr <= _8568;
        else
            t2_tx_wr <= _109;
    end
    assign _5707 = t2_tx_wr == _8568;
    assign _5708 = _5632 & _5707;
    assign _5703 = _5615 ? _207 : _464;
    always @(posedge _268) begin
        if (_266)
            t2_tx_mem_0 <= _607;
        else
            if (_5708)
                t2_tx_mem_0 <= _5703;
    end
    assign _5645 = t2_tx_rd + _351;
    assign _5646 = _5640 ? _5645 : t2_tx_rd;
    assign _110 = _5646;
    always @(posedge _268) begin
        if (_266)
            t2_tx_rd <= _8568;
        else
            t2_tx_rd <= _110;
    end
    always @* begin
        case (t2_tx_rd)
        0:
            _5728 <= t2_tx_mem_0;
        1:
            _5728 <= t2_tx_mem_1;
        2:
            _5728 <= t2_tx_mem_2;
        default:
            _5728 <= t2_tx_mem_3;
        endcase
    end
    assign _5639 = ~ _3718;
    assign _5651 = ~ _3718;
    assign _5648 = _3683 == _508;
    assign _5649 = _3682 & _5648;
    assign _5650 = _5649 & _3715;
    assign _5652 = _5650 & _5651;
    assign _5670 = _5652 | _5669;
    assign _5673 = _5670 | _5672;
    assign _111 = _5673;
    assign _5640 = _111 & _5639;
    assign _5678 = { _8568,
                     _5640 };
    assign _5630 = t2_tx_level == _508;
    assign _5631 = ~ _5630;
    assign _5624 = _2099 == _354;
    assign _5622 = _1042 == _351;
    assign _5625 = _5622 & _5624;
    assign _5626 = ~ _5625;
    assign _5618 = _434 == _2104;
    assign _5616 = _428 & _432;
    assign _5619 = _5616 & _5618;
    assign _5620 = _5619 & _2072;
    assign _5627 = _5620 & _5626;
    assign _5614 = _2099 == _354;
    assign _5615 = _260 & _5614;
    assign _5628 = _5615 | _5627;
    assign _5632 = _5628 & _5631;
    assign _5675 = { _8568,
                     _5632 };
    assign _5676 = t2_tx_level + _5675;
    assign _5679 = _5676 - _5678;
    assign _112 = _5679;
    always @(posedge _268) begin
        if (_266)
            t2_tx_level <= _516;
        else
            t2_tx_level <= _112;
    end
    assign _3718 = t2_tx_level == _516;
    assign _5668 = ~ _3718;
    assign _5662 = _5660[4:0];
    assign _5659 = { gnd,
                     _3751 };
    assign _5658 = { gnd,
                     t2_osr_count };
    assign _5660 = _5658 + _5659;
    assign _5661 = _2144 < _5660;
    assign _5664 = _5661 ? _1596 : _5662;
    assign _5665 = _5664 < cfg_t2_threshold;
    assign _5666 = ~ _5665;
    assign _5654 = _3683 == _510;
    assign _5655 = _3761 & _5654;
    assign _5656 = _5655 & _3729;
    assign _5667 = _5656 & _5666;
    assign _5669 = _5667 & _5668;
    assign _5697 = _5669 ? _1830 : _5664;
    assign _5694 = _3715 ? _1830 : _5681;
    assign _5688 = _3772 == _508;
    assign _5690 = _5688 ? _1830 : _5681;
    assign _5691 = _3778 ? _5690 : _5681;
    assign _5686 = _3683 == _506;
    assign _5692 = _5686 ? _5691 : _5681;
    assign _5685 = _3683 == _508;
    assign _5695 = _5685 ? _5694 : _5692;
    assign _5683 = _3683 == _510;
    assign _5698 = _5683 ? _5697 : _5695;
    assign _5681 = _5672 ? _1830 : t2_osr_count;
    assign _5699 = _3761 ? _5698 : _5681;
    assign _5700 = _3670 ? t2_osr_count : _5699;
    assign _5701 = _3664 ? t2_osr_count : _5700;
    assign _5702 = _3658 ? cfg_t2_threshold : _5701;
    assign _113 = _5702;
    assign _114 = _113;
    always @(posedge _268) begin
        if (_266)
            t2_osr_count <= _1830;
        else
            t2_osr_count <= _114;
    end
    assign _3734 = t2_osr_count < cfg_t2_threshold;
    assign _3735 = ~ _3734;
    assign _3729 = cfg_t2_shift[2:2];
    assign _3728 = _3683 == _510;
    assign _3730 = _3728 & _3729;
    assign _3736 = _3730 & _3735;
    assign _5671 = _3682 & _3736;
    assign _5672 = _5671 & _5668;
    assign _5729 = _5672 ? _5728 : t2_osr;
    assign _5798 = _3761 ? _5797 : _5729;
    assign _5799 = _3670 ? t2_osr : _5798;
    assign _5800 = _3664 ? t2_osr : _5799;
    assign _5802 = _3658 ? _607 : _5800;
    assign _115 = _5802;
    assign _116 = _115;
    always @(posedge _268) begin
        if (_266)
            t2_osr <= _607;
        else
            t2_osr <= _116;
    end
    assign _4095 = _4094[15:0];
    assign _4097 = { _4095,
                     _607 };
    assign _4091 = _4090[23:0];
    assign _4093 = { _4091,
                     _283 };
    assign _4087 = _4086[27:0];
    assign _4089 = { _4087,
                     _1131 };
    assign _4083 = _4082[29:0];
    assign _4085 = { _4083,
                     _8568 };
    assign _4079 = _3751[0:0];
    assign _4082 = _4079 ? _5072 : _5071;
    assign _4078 = _3751[1:1];
    assign _4086 = _4078 ? _4085 : _4082;
    assign _4077 = _3751[2:2];
    assign _4090 = _4077 ? _4089 : _4086;
    assign _4076 = _3751[3:3];
    assign _4094 = _4076 ? _4093 : _4090;
    assign _4075 = _3751[4:4];
    assign _4098 = _4075 ? _4097 : _4094;
    assign _4099 = _4098[15:0];
    assign _4100 = ~ _4099;
    assign _5392 = _5341 & _4100;
    assign _5387 = _5386[15:0];
    assign _5389 = { _5387,
                     _607 };
    assign _5383 = _5382[23:0];
    assign _5385 = { _5383,
                     _283 };
    assign _5379 = _5378[27:0];
    assign _5381 = { _5379,
                     _1131 };
    assign _5375 = _5374[29:0];
    assign _5377 = { _5375,
                     _8568 };
    assign _5371 = _5370[30:0];
    assign _5373 = { _5371,
                     _1171 };
    assign _5370 = { _607,
                     t2_isr };
    assign _5368 = _3751[0:0];
    assign _5374 = _5368 ? _5373 : _5370;
    assign _5367 = _3751[1:1];
    assign _5378 = _5367 ? _5377 : _5374;
    assign _5366 = _3751[2:2];
    assign _5382 = _5366 ? _5381 : _5378;
    assign _5365 = _3751[3:3];
    assign _5386 = _5365 ? _5385 : _5382;
    assign _5364 = _3751[4:4];
    assign _5390 = _5364 ? _5389 : _5386;
    assign _5391 = _5390[15:0];
    assign _5393 = _5391 | _5392;
    assign _5360 = _5358[31:16];
    assign _5361 = { _607,
                     _5360 };
    assign _5356 = _5354[31:8];
    assign _5357 = { _283,
                     _5356 };
    assign _5352 = _5350[31:4];
    assign _5353 = { _1131,
                     _5352 };
    assign _5348 = _5346[31:2];
    assign _5349 = { _8568,
                     _5348 };
    assign _5344 = _5342[31:1];
    assign _5345 = { _1171,
                     _5344 };
    assign _5336 = _1830 < _3751;
    assign _5333 = _1370[7:7];
    assign _5332 = _1370[6:6];
    assign _5331 = _1370[5:5];
    assign _5330 = _1370[4:4];
    assign _5329 = _1370[3:3];
    assign _5328 = _1370[2:2];
    assign _5327 = _1370[1:1];
    assign _5326 = _1370[0:0];
    always @* begin
        case (cfg_t2_in_base)
        0:
            _5334 <= _5326;
        1:
            _5334 <= _5327;
        2:
            _5334 <= _5328;
        3:
            _5334 <= _5329;
        4:
            _5334 <= _5330;
        5:
            _5334 <= _5331;
        6:
            _5334 <= _5332;
        default:
            _5334 <= _5333;
        endcase
    end
    assign _5337 = _5334 & _5336;
    assign _5324 = _1752 < _3751;
    assign _5321 = _1370[7:7];
    assign _5320 = _1370[6:6];
    assign _5319 = _1370[5:5];
    assign _5318 = _1370[4:4];
    assign _5317 = _1370[3:3];
    assign _5316 = _1370[2:2];
    assign _5315 = _1370[1:1];
    assign _5314 = _1370[0:0];
    assign _5313 = cfg_t2_in_base + _514;
    always @* begin
        case (_5313)
        0:
            _5322 <= _5314;
        1:
            _5322 <= _5315;
        2:
            _5322 <= _5316;
        3:
            _5322 <= _5317;
        4:
            _5322 <= _5318;
        5:
            _5322 <= _5319;
        6:
            _5322 <= _5320;
        default:
            _5322 <= _5321;
        endcase
    end
    assign _5325 = _5322 & _5324;
    assign _5309 = 5'b00010;
    assign _5310 = _5309 < _3751;
    assign _5307 = _1370[7:7];
    assign _5306 = _1370[6:6];
    assign _5305 = _1370[5:5];
    assign _5304 = _1370[4:4];
    assign _5303 = _1370[3:3];
    assign _5302 = _1370[2:2];
    assign _5301 = _1370[1:1];
    assign _5300 = _1370[0:0];
    assign _5299 = cfg_t2_in_base + _512;
    always @* begin
        case (_5299)
        0:
            _5308 <= _5300;
        1:
            _5308 <= _5301;
        2:
            _5308 <= _5302;
        3:
            _5308 <= _5303;
        4:
            _5308 <= _5304;
        5:
            _5308 <= _5305;
        6:
            _5308 <= _5306;
        default:
            _5308 <= _5307;
        endcase
    end
    assign _5311 = _5308 & _5310;
    assign _5295 = 5'b00011;
    assign _5296 = _5295 < _3751;
    assign _5293 = _1370[7:7];
    assign _5292 = _1370[6:6];
    assign _5291 = _1370[5:5];
    assign _5290 = _1370[4:4];
    assign _5289 = _1370[3:3];
    assign _5288 = _1370[2:2];
    assign _5287 = _1370[1:1];
    assign _5286 = _1370[0:0];
    assign _5285 = cfg_t2_in_base + _510;
    always @* begin
        case (_5285)
        0:
            _5294 <= _5286;
        1:
            _5294 <= _5287;
        2:
            _5294 <= _5288;
        3:
            _5294 <= _5289;
        4:
            _5294 <= _5290;
        5:
            _5294 <= _5291;
        6:
            _5294 <= _5292;
        default:
            _5294 <= _5293;
        endcase
    end
    assign _5297 = _5294 & _5296;
    assign _5281 = 5'b00100;
    assign _5282 = _5281 < _3751;
    assign _5279 = _1370[7:7];
    assign _5278 = _1370[6:6];
    assign _5277 = _1370[5:5];
    assign _5276 = _1370[4:4];
    assign _5275 = _1370[3:3];
    assign _5274 = _1370[2:2];
    assign _5273 = _1370[1:1];
    assign _5272 = _1370[0:0];
    assign _5271 = cfg_t2_in_base + _508;
    always @* begin
        case (_5271)
        0:
            _5280 <= _5272;
        1:
            _5280 <= _5273;
        2:
            _5280 <= _5274;
        3:
            _5280 <= _5275;
        4:
            _5280 <= _5276;
        5:
            _5280 <= _5277;
        6:
            _5280 <= _5278;
        default:
            _5280 <= _5279;
        endcase
    end
    assign _5283 = _5280 & _5282;
    assign _5267 = 5'b00101;
    assign _5268 = _5267 < _3751;
    assign _5265 = _1370[7:7];
    assign _5264 = _1370[6:6];
    assign _5263 = _1370[5:5];
    assign _5262 = _1370[4:4];
    assign _5261 = _1370[3:3];
    assign _5260 = _1370[2:2];
    assign _5259 = _1370[1:1];
    assign _5258 = _1370[0:0];
    assign _5257 = cfg_t2_in_base + _506;
    always @* begin
        case (_5257)
        0:
            _5266 <= _5258;
        1:
            _5266 <= _5259;
        2:
            _5266 <= _5260;
        3:
            _5266 <= _5261;
        4:
            _5266 <= _5262;
        5:
            _5266 <= _5263;
        6:
            _5266 <= _5264;
        default:
            _5266 <= _5265;
        endcase
    end
    assign _5269 = _5266 & _5268;
    assign _5253 = 5'b00110;
    assign _5254 = _5253 < _3751;
    assign _5251 = _1370[7:7];
    assign _5250 = _1370[6:6];
    assign _5249 = _1370[5:5];
    assign _5248 = _1370[4:4];
    assign _5247 = _1370[3:3];
    assign _5246 = _1370[2:2];
    assign _5245 = _1370[1:1];
    assign _5244 = _1370[0:0];
    assign _5243 = cfg_t2_in_base + _504;
    always @* begin
        case (_5243)
        0:
            _5252 <= _5244;
        1:
            _5252 <= _5245;
        2:
            _5252 <= _5246;
        3:
            _5252 <= _5247;
        4:
            _5252 <= _5248;
        5:
            _5252 <= _5249;
        6:
            _5252 <= _5250;
        default:
            _5252 <= _5251;
        endcase
    end
    assign _5255 = _5252 & _5254;
    assign _5239 = 5'b00111;
    assign _5240 = _5239 < _3751;
    assign _5237 = _1370[7:7];
    assign _5236 = _1370[6:6];
    assign _5235 = _1370[5:5];
    assign _5234 = _1370[4:4];
    assign _5233 = _1370[3:3];
    assign _5232 = _1370[2:2];
    assign _5231 = _1370[1:1];
    assign _5230 = _1370[0:0];
    assign _5808 = _464[2:0];
    assign _5804 = 7'b1000100;
    assign _5805 = _434 == _5804;
    assign _5803 = _428 & _432;
    assign _5806 = _5803 & _5805;
    assign _5807 = _5806 & _2072;
    assign _5809 = _5807 ? _5808 : cfg_t2_in_base;
    assign _117 = _5809;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_in_base <= _516;
        else
            cfg_t2_in_base <= _117;
    end
    assign _5229 = cfg_t2_in_base + _502;
    always @* begin
        case (_5229)
        0:
            _5238 <= _5230;
        1:
            _5238 <= _5231;
        2:
            _5238 <= _5232;
        3:
            _5238 <= _5233;
        4:
            _5238 <= _5234;
        5:
            _5238 <= _5235;
        6:
            _5238 <= _5236;
        default:
            _5238 <= _5237;
        endcase
    end
    assign _5241 = _5238 & _5240;
    assign _5338 = { _5241,
                     _5255,
                     _5269,
                     _5283,
                     _5297,
                     _5311,
                     _5325,
                     _5337 };
    assign _5339 = { _283,
                     _5338 };
    assign _5226 = _130[8:7];
    always @* begin
        case (_5226)
        0:
            _5341 <= _5339;
        1:
            _5341 <= t2_x;
        2:
            _5341 <= t2_y;
        default:
            _5341 <= _607;
        endcase
    end
    assign _5342 = { _5341,
                     t2_isr };
    assign _5225 = _3751[0:0];
    assign _5346 = _5225 ? _5345 : _5342;
    assign _5224 = _3751[1:1];
    assign _5350 = _5224 ? _5349 : _5346;
    assign _5223 = _3751[2:2];
    assign _5354 = _5223 ? _5353 : _5350;
    assign _5222 = _3751[3:3];
    assign _5358 = _5222 ? _5357 : _5354;
    assign _5221 = _3751[4:4];
    assign _5362 = _5221 ? _5361 : _5358;
    assign _5363 = _5362[15:0];
    assign _5146 = cfg_t2_shift[1:1];
    assign _5394 = _5146 ? _5393 : _5363;
    assign _673 = 5'b01000;
    assign _5815 = _464[4:0];
    assign _5811 = 7'b1000101;
    assign _5812 = _434 == _5811;
    assign _5810 = _428 & _432;
    assign _5813 = _5810 & _5812;
    assign _5814 = _5813 & _2072;
    assign _5816 = _5814 ? _5815 : cfg_t2_threshold;
    assign _118 = _5816;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_threshold <= _673;
        else
            cfg_t2_threshold <= _118;
    end
    assign _3754 = { gnd,
                     cfg_t2_threshold };
    assign _3752 = { gnd,
                     _3751 };
    assign _5211 = _5209[4:0];
    assign _3749 = { gnd,
                     _3746 };
    assign _3746 = _130[3:0];
    assign _3748 = _3746 == _1131;
    assign _3751 = _3748 ? _1596 : _3749;
    assign _5208 = { gnd,
                     _3751 };
    assign _5207 = { gnd,
                     t2_isr_count };
    assign _5209 = _5207 + _5208;
    assign _5210 = _2144 < _5209;
    assign _5213 = _5210 ? _1596 : _5211;
    assign _5831 = _3757 ? _1830 : _5213;
    assign _5828 = _3715 ? t2_isr_count : _1830;
    assign _5822 = _3772 == _510;
    assign _5824 = _5822 ? _1830 : t2_isr_count;
    assign _5825 = _3778 ? _5824 : t2_isr_count;
    assign _5820 = _3683 == _506;
    assign _5826 = _5820 ? _5825 : t2_isr_count;
    assign _5819 = _3683 == _508;
    assign _5829 = _5819 ? _5828 : _5826;
    assign _5818 = _3683 == _512;
    assign _5832 = _5818 ? _5831 : _5829;
    assign _5833 = _3761 ? _5832 : t2_isr_count;
    assign _5834 = _3670 ? t2_isr_count : _5833;
    assign _5835 = _3664 ? t2_isr_count : _5834;
    assign _5837 = _3658 ? _1830 : _5835;
    assign _119 = _5837;
    assign _120 = _119;
    always @(posedge _268) begin
        if (_266)
            t2_isr_count <= _1830;
        else
            t2_isr_count <= _120;
    end
    assign _3745 = { gnd,
                     t2_isr_count };
    assign _3753 = _3745 + _3752;
    assign _3755 = _3753 < _3754;
    assign _3756 = ~ _3755;
    assign _5843 = _464[5:0];
    assign _5839 = 7'b1001111;
    assign _5840 = _434 == _5839;
    assign _5838 = _428 & _432;
    assign _5841 = _5838 & _5840;
    assign _5842 = _5841 & _2072;
    assign _5844 = _5842 ? _5843 : cfg_t2_shift;
    assign _121 = _5844;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_shift <= _1106;
        else
            cfg_t2_shift <= _121;
    end
    assign _3740 = cfg_t2_shift[3:3];
    assign _3739 = _3683 == _512;
    assign _3741 = _3739 & _3740;
    assign _3757 = _3741 & _3756;
    assign _5856 = _3757 ? _607 : _5394;
    assign _3715 = _130[8:8];
    assign _5853 = _3715 ? t2_isr : _607;
    assign _5848 = _3772 == _510;
    assign _5849 = _5848 ? _3950 : t2_isr;
    assign _5850 = _3778 ? _5849 : t2_isr;
    assign _5847 = _3683 == _506;
    assign _5851 = _5847 ? _5850 : t2_isr;
    assign _5846 = _3683 == _508;
    assign _5854 = _5846 ? _5853 : _5851;
    assign _5845 = _3683 == _512;
    assign _5857 = _5845 ? _5856 : _5854;
    assign _5858 = _3761 ? _5857 : t2_isr;
    assign _5859 = _3670 ? t2_isr : _5858;
    assign _5860 = _3664 ? t2_isr : _5859;
    assign _5862 = _3658 ? _607 : _5860;
    assign _122 = _5862;
    assign _123 = _122;
    always @(posedge _268) begin
        if (_266)
            t2_isr <= _607;
        else
            t2_isr <= _123;
    end
    assign _3931 = { _283,
                     _1370 };
    always @* begin
        case (_3775)
        0:
            _3950 <= t2_x;
        1:
            _3950 <= t2_y;
        2:
            _3950 <= _3931;
        3:
            _3950 <= t2_isr;
        4:
            _3950 <= t2_osr;
        5:
            _3950 <= _607;
        default:
            _3950 <= _3949;
        endcase
    end
    assign _5898 = _3772 == _514;
    assign _5899 = _5898 ? _3950 : t2_y;
    assign _3775 = _130[5:3];
    assign _3777 = _3775 < _502;
    assign _3772 = _130[8:6];
    assign _3774 = _3772 < _502;
    assign _3778 = _3774 & _3777;
    assign _5900 = _3778 ? _5899 : t2_y;
    assign _3798 = _130[4:0];
    assign _3799 = { _887,
                     _3798 };
    assign _3786 = _130[8:7];
    assign _5894 = _3786 == _354;
    assign _5895 = _5894 ? _3799 : t2_y;
    assign _5890 = _5878 ? _5889 : t2_y;
    assign _5891 = _5877 ? _5890 : t2_y;
    assign _5869 = _3683 == _502;
    assign _5892 = _5869 ? _5891 : t2_y;
    assign _5867 = _3683 == _504;
    assign _5896 = _5867 ? _5895 : _5892;
    assign _5866 = _3683 == _506;
    assign _5901 = _5866 ? _5900 : _5896;
    assign _5865 = _3683 == _510;
    assign _5906 = _5865 ? _5905 : _5901;
    assign _5864 = _3683 == _516;
    assign _5913 = _5864 ? _5912 : _5906;
    assign _5914 = _3761 ? _5913 : t2_y;
    assign _5915 = _3670 ? t2_y : _5914;
    assign _5916 = _3664 ? t2_y : _5915;
    assign _5918 = _3658 ? _607 : _5916;
    assign _124 = _5918;
    assign _125 = _124;
    always @(posedge _268) begin
        if (_266)
            t2_y <= _607;
        else
            t2_y <= _125;
    end
    assign _5882 = _5878 ? t2_y : t2_x;
    assign _5885 = _5882 ^ _5884;
    assign _5880 = _5870 - _514;
    assign _5881 = _5880[1:0];
    always @* begin
        case (_5881)
        0:
            _5889 <= _5885;
        1:
            _5889 <= _5886;
        2:
            _5889 <= _5887;
        default:
            _5889 <= _5888;
        endcase
    end
    assign _5878 = _130[5:5];
    assign _5924 = _5878 ? t2_x : _5889;
    assign _5875 = _508 < _5870;
    assign _5876 = ~ _5875;
    assign _5870 = _130[8:6];
    assign _5872 = _5870 < _514;
    assign _5873 = ~ _5872;
    assign _5877 = _5873 & _5876;
    assign _5925 = _5877 ? _5924 : t2_x;
    assign _5923 = _3683 == _502;
    assign _5926 = _5923 ? _5925 : t2_x;
    assign _5922 = _3683 == _504;
    assign _5930 = _5922 ? _5929 : _5926;
    assign _5921 = _3683 == _506;
    assign _5935 = _5921 ? _5934 : _5930;
    assign _5920 = _3683 == _510;
    assign _5939 = _5920 ? _5938 : _5935;
    assign _5919 = _3683 == _516;
    assign _5945 = _5919 ? _5944 : _5939;
    assign _5946 = _3761 ? _5945 : t2_x;
    assign _5947 = _3670 ? t2_x : _5946;
    assign _5948 = _3664 ? t2_x : _5947;
    assign _5950 = _3658 ? _607 : _5948;
    assign _126 = _5950;
    assign _127 = _126;
    always @(posedge _268) begin
        if (_266)
            t2_x <= _607;
        else
            t2_x <= _127;
    end
    assign _5954 = t2_x == _607;
    assign _5955 = ~ _5954;
    assign _5956 = ~ _5955;
    assign _5907 = _130[8:6];
    always @* begin
        case (_5907)
        0:
            _5965 <= vdd;
        1:
            _5965 <= _5956;
        2:
            _5965 <= _5955;
        3:
            _5965 <= _5960;
        4:
            _5965 <= _5959;
        5:
            _5965 <= _5962;
        6:
            _5965 <= _5963;
        default:
            _5965 <= _5964;
        endcase
    end
    assign _5952 = _3683 == _516;
    assign _5966 = _5952 & _5965;
    assign _5972 = _5966 | _5971;
    assign _5980 = _5972 ? _5979 : _5974;
    always @(posedge _268) begin
        if (_266)
            t2_pc <= _283;
        else
            t2_pc <= _129;
    end
    assign _5981 = _3761 ? _5980 : t2_pc;
    assign _5982 = _3670 ? t2_pc : _5981;
    assign _5983 = _3664 ? t2_pc : _5982;
    assign _5984 = _3658 ? cfg_t2_start : _5983;
    assign _128 = _5984;
    assign _129 = _128;
    assign _5989 = _3652 ? _5988 : _129;
    assign _5985 = ~ _3652;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram2
        ( .A_CLK(_268),
          .A_MEN(vdd),
          .A_WEN(_3652),
          .A_REN(_5985),
          .A_ADDR(_5989),
          .A_DIN(_464),
          .A_DLY(vdd),
          .A_BM(_8476),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_283),
          .A_BIST_DIN(_607),
          .A_BIST_BM(_607),
          .A_DOUT(_5995[15:0]) );
    assign _130 = _5995;
    assign _3683 = _130[15:13];
    assign _3685 = _3683 == _514;
    assign _3699 = _3685 & _3698;
    assign _3712 = _3699 & _3711;
    assign _3720 = _3712 | _3719;
    assign _3726 = _3720 | _3725;
    assign _3737 = _3726 | _3736;
    assign _3759 = _3737 | _3758;
    assign _3760 = ~ _3759;
    assign _3761 = _3682 & _3760;
    assign _6006 = _3761 ? _6005 : t2_delay_left;
    assign _3669 = t2_delay_left == _1131;
    assign _3670 = ~ _3669;
    assign _6009 = _3670 ? _6008 : _6006;
    assign _3664 = ~ _3663;
    assign _6010 = _3664 ? t2_delay_left : _6009;
    assign _3658 = ~ _3657;
    assign _6012 = _3658 ? _1131 : _6010;
    assign _131 = _6012;
    assign _132 = _131;
    always @(posedge _268) begin
        if (_266)
            t2_delay_left <= _1131;
        else
            t2_delay_left <= _132;
    end
    assign _3681 = t2_delay_left == _1131;
    assign _6025 = cfg_t2_clkdiv - _1476;
    assign _2072 = cfg_pair == _1489;
    assign _6014 = 7'b1001101;
    assign _6015 = _434 == _6014;
    assign _6013 = _428 & _432;
    assign _6016 = _6013 & _6015;
    assign _6017 = _6016 & _2072;
    assign _6018 = _6017 ? _464 : cfg_t2_clkdiv;
    assign _133 = _6018;
    always @(posedge _268) begin
        if (_266)
            cfg_t2_clkdiv <= _607;
        else
            cfg_t2_clkdiv <= _133;
    end
    assign _6023 = cfg_t2_clkdiv == _607;
    assign _6027 = _6023 ? _607 : _6025;
    assign _6021 = t2_div_count - _1476;
    assign _6028 = _3663 ? _6027 : _6021;
    assign _6019 = ~ _3657;
    assign _6030 = _6019 ? _607 : _6028;
    assign _134 = _6030;
    always @(posedge _268) begin
        if (_266)
            t2_div_count <= _607;
        else
            t2_div_count <= _134;
    end
    assign _3663 = t2_div_count == _607;
    assign _3651 = ~ _3649;
    assign _3650 = _1201[2:2];
    assign _3652 = _3650 & _3651;
    always @(posedge _268) begin
        if (_266)
            t2_loaded <= _1171;
        else
            t2_loaded <= _3652;
    end
    assign _3656 = ~ t2_loaded;
    assign _3649 = cfg_ctrl[3:3];
    assign _3657 = _3649 & _3656;
    assign _3679 = _3657 & _3663;
    assign _3682 = _3679 & _3681;
    assign _6033 = _3682 & _6032;
    assign _6035 = _6033 & _6034;
    assign _6037 = _6035 & _6036;
    assign _6039 = _6037 | _6038;
    assign _135 = _6039;
    assign _746 = _135 & _745;
    assign _6041 = { _8568,
                     _746 };
    assign _6042 = t2_rx_level + _6041;
    assign _6060 = _6042 - _6059;
    assign _136 = _6060;
    always @(posedge _268) begin
        if (_266)
            t2_rx_level <= _516;
        else
            t2_rx_level <= _136;
    end
    assign _6071 = t2_rx_level == _516;
    assign _6072 = ~ _6071;
    assign _6068 = cfg_pair == _1489;
    assign _6064 = 7'b1001001;
    assign _6065 = _612 == _6064;
    assign _6061 = _611[7:7];
    assign _6062 = ~ _6061;
    assign _6063 = _1177 & _6062;
    assign _6066 = _6063 & _6065;
    assign _6069 = _6066 & _6068;
    assign _6073 = _6069 & _6072;
    assign _137 = _6073;
    assign _6050 = _137 & _6049;
    assign _6054 = _6050 | _6053;
    assign _6058 = _6054 & _6057;
    assign _6076 = _6058 ? _6075 : t2_rx_rd;
    assign _138 = _6076;
    always @(posedge _268) begin
        if (_266)
            t2_rx_rd <= _8568;
        else
            t2_rx_rd <= _138;
    end
    always @* begin
        case (t2_rx_rd)
        0:
            _772 <= t2_rx_mem_0;
        1:
            _772 <= t2_rx_mem_1;
        2:
            _772 <= t2_rx_mem_2;
        default:
            _772 <= t2_rx_mem_3;
        endcase
    end
    assign _947 = t1_rx_wr == _1452;
    assign _948 = _924 & _947;
    always @(posedge _268) begin
        if (_266)
            t1_rx_mem_3 <= _607;
        else
            if (_948)
                t1_rx_mem_3 <= _140;
    end
    assign _941 = t1_rx_wr == _354;
    assign _942 = _924 & _941;
    always @(posedge _268) begin
        if (_266)
            t1_rx_mem_2 <= _607;
        else
            if (_942)
                t1_rx_mem_2 <= _140;
    end
    assign _935 = t1_rx_wr == _351;
    assign _936 = _924 & _935;
    always @(posedge _268) begin
        if (_266)
            t1_rx_mem_1 <= _607;
        else
            if (_936)
                t1_rx_mem_1 <= _140;
    end
    assign _6078 = t1_rx_wr + _351;
    assign _6079 = _924 ? _6078 : t1_rx_wr;
    assign _139 = _6079;
    always @(posedge _268) begin
        if (_266)
            t1_rx_wr <= _8568;
        else
            t1_rx_wr <= _139;
    end
    assign _929 = t1_rx_wr == _8568;
    assign _930 = _924 & _929;
    assign _6373 = _6372[15:0];
    assign _6375 = { _6373,
                     _607 };
    assign _6369 = _6368[23:0];
    assign _6371 = { _6369,
                     _283 };
    assign _6365 = _6364[27:0];
    assign _6367 = { _6365,
                     _1131 };
    assign _6361 = _6360[29:0];
    assign _6363 = { _6361,
                     _8568 };
    assign _6357 = _6149[0:0];
    assign _6360 = _6357 ? _5072 : _5071;
    assign _6356 = _6149[1:1];
    assign _6364 = _6356 ? _6363 : _6360;
    assign _6355 = _6149[2:2];
    assign _6368 = _6355 ? _6367 : _6364;
    assign _6354 = _6149[3:3];
    assign _6372 = _6354 ? _6371 : _6368;
    assign _6353 = _6149[4:4];
    assign _6376 = _6353 ? _6375 : _6372;
    assign _6377 = _6376[15:0];
    assign _6378 = ~ _6377;
    assign _6379 = _6330 & _6378;
    assign _6349 = _6347[31:16];
    assign _6350 = { _607,
                     _6349 };
    assign _6345 = _6343[31:8];
    assign _6346 = { _283,
                     _6345 };
    assign _6341 = _6339[31:4];
    assign _6342 = { _1131,
                     _6341 };
    assign _6337 = _6335[31:2];
    assign _6338 = { _8568,
                     _6337 };
    assign _6333 = _6331[31:1];
    assign _6334 = { _1171,
                     _6333 };
    assign _6331 = { _607,
                     _6330 };
    assign _6155 = _6150[0:0];
    assign _6335 = _6155 ? _6334 : _6331;
    assign _6154 = _6150[1:1];
    assign _6339 = _6154 ? _6338 : _6335;
    assign _6153 = _6150[2:2];
    assign _6343 = _6153 ? _6342 : _6339;
    assign _6152 = _6150[3:3];
    assign _6347 = _6152 ? _6346 : _6343;
    assign _6150 = _1596 - _6149;
    assign _6151 = _6150[4:4];
    assign _6351 = _6151 ? _6350 : _6347;
    assign _6352 = _6351[15:0];
    assign _6380 = _6082 ? _6379 : _6352;
    assign _6133 = _6132[15:0];
    assign _6135 = { _6133,
                     _607 };
    assign _6129 = _6128[23:0];
    assign _6131 = { _6129,
                     _283 };
    assign _6125 = _6124[27:0];
    assign _6127 = { _6125,
                     _1131 };
    assign _6121 = _6120[29:0];
    assign _6123 = { _6121,
                     _8568 };
    assign _6117 = t1_isr_count[0:0];
    assign _6120 = _6117 ? _5072 : _5071;
    assign _6116 = t1_isr_count[1:1];
    assign _6124 = _6116 ? _6123 : _6120;
    assign _6115 = t1_isr_count[2:2];
    assign _6128 = _6115 ? _6127 : _6124;
    assign _6114 = t1_isr_count[3:3];
    assign _6132 = _6114 ? _6131 : _6128;
    assign _6113 = t1_isr_count[4:4];
    assign _6136 = _6113 ? _6135 : _6132;
    assign _6137 = _6136[15:0];
    assign _6138 = ~ _6137;
    assign _6139 = t1_isr & _6138;
    assign _6109 = _6107[31:16];
    assign _6110 = { _607,
                     _6109 };
    assign _6105 = _6103[31:8];
    assign _6106 = { _283,
                     _6105 };
    assign _6101 = _6099[31:4];
    assign _6102 = { _1131,
                     _6101 };
    assign _6097 = _6095[31:2];
    assign _6098 = { _8568,
                     _6097 };
    assign _6093 = _6091[31:1];
    assign _6094 = { _1171,
                     _6093 };
    assign _6091 = { _607,
                     t1_isr };
    assign _6089 = _6084[0:0];
    assign _6095 = _6089 ? _6094 : _6091;
    assign _6088 = _6084[1:1];
    assign _6099 = _6088 ? _6098 : _6095;
    assign _6087 = _6084[2:2];
    assign _6103 = _6087 ? _6102 : _6099;
    assign _6086 = _6084[3:3];
    assign _6107 = _6086 ? _6106 : _6103;
    assign _6084 = _1596 - t1_isr_count;
    assign _6085 = _6084[4:4];
    assign _6111 = _6085 ? _6110 : _6107;
    assign _6112 = _6111[15:0];
    assign _6140 = _6082 ? _6139 : _6112;
    assign _6081 = _2922 == _512;
    assign _6381 = _6081 ? _6380 : _6140;
    assign _140 = _6381;
    always @(posedge _268) begin
        if (_266)
            t1_rx_mem_0 <= _607;
        else
            if (_930)
                t1_rx_mem_0 <= _140;
    end
    assign _6398 = t1_rx_rd + _351;
    assign _6399 = _6396 ? _6398 : t1_rx_rd;
    assign _141 = _6399;
    always @(posedge _268) begin
        if (_266)
            t1_rx_rd <= _8568;
        else
            t1_rx_rd <= _141;
    end
    always @* begin
        case (t1_rx_rd)
        0:
            _950 <= t1_rx_mem_0;
        1:
            _950 <= t1_rx_mem_1;
        2:
            _950 <= t1_rx_mem_2;
        default:
            _950 <= t1_rx_mem_3;
        endcase
    end
    assign _726 = t0_rx_wr == _1452;
    assign _727 = _703 & _726;
    always @(posedge _268) begin
        if (_266)
            t0_rx_mem_3 <= _607;
        else
            if (_727)
                t0_rx_mem_3 <= _150;
    end
    assign _720 = t0_rx_wr == _354;
    assign _721 = _703 & _720;
    always @(posedge _268) begin
        if (_266)
            t0_rx_mem_2 <= _607;
        else
            if (_721)
                t0_rx_mem_2 <= _150;
    end
    assign _714 = t0_rx_wr == _351;
    assign _715 = _703 & _714;
    always @(posedge _268) begin
        if (_266)
            t0_rx_mem_1 <= _607;
        else
            if (_715)
                t0_rx_mem_1 <= _150;
    end
    assign _6401 = t0_rx_wr + _351;
    assign _6402 = _703 ? _6401 : t0_rx_wr;
    assign _142 = _6402;
    always @(posedge _268) begin
        if (_266)
            t0_rx_wr <= _8568;
        else
            t0_rx_wr <= _142;
    end
    assign _708 = t0_rx_wr == _8568;
    assign _709 = _703 & _708;
    assign _6639 = _6638[15:0];
    assign _6641 = { _6639,
                     _607 };
    assign _6635 = _6634[23:0];
    assign _6637 = { _6635,
                     _283 };
    assign _6631 = _6630[27:0];
    assign _6633 = { _6631,
                     _1131 };
    assign _6627 = _6626[29:0];
    assign _6629 = { _6627,
                     _8568 };
    assign _6623 = _6513[0:0];
    assign _6626 = _6623 ? _5072 : _5071;
    assign _6622 = _6513[1:1];
    assign _6630 = _6622 ? _6629 : _6626;
    assign _6621 = _6513[2:2];
    assign _6634 = _6621 ? _6633 : _6630;
    assign _6620 = _6513[3:3];
    assign _6638 = _6620 ? _6637 : _6634;
    assign _6619 = _6513[4:4];
    assign _6642 = _6619 ? _6641 : _6638;
    assign _6643 = _6642[15:0];
    assign _6644 = ~ _6643;
    assign _6645 = _6479 & _6644;
    assign _6615 = _6613[31:16];
    assign _6616 = { _607,
                     _6615 };
    assign _6611 = _6609[31:8];
    assign _6612 = { _283,
                     _6611 };
    assign _6607 = _6605[31:4];
    assign _6608 = { _1131,
                     _6607 };
    assign _6603 = _6601[31:2];
    assign _6604 = { _8568,
                     _6603 };
    assign _6599 = _6597[31:1];
    assign _6600 = { _1171,
                     _6599 };
    assign _6597 = { _607,
                     _6479 };
    assign _6595 = _6590[0:0];
    assign _6601 = _6595 ? _6600 : _6597;
    assign _6594 = _6590[1:1];
    assign _6605 = _6594 ? _6604 : _6601;
    assign _6593 = _6590[2:2];
    assign _6609 = _6593 ? _6608 : _6605;
    assign _6592 = _6590[3:3];
    assign _6613 = _6592 ? _6612 : _6609;
    assign _6590 = _1596 - _6513;
    assign _6591 = _6590[4:4];
    assign _6617 = _6591 ? _6616 : _6613;
    assign _6618 = _6617[15:0];
    assign _6646 = _1564 ? _6645 : _6618;
    assign _6581 = _6580[15:0];
    assign _6583 = { _6581,
                     _607 };
    assign _6577 = _6576[23:0];
    assign _6579 = { _6577,
                     _283 };
    assign _6573 = _6572[27:0];
    assign _6575 = { _6573,
                     _1131 };
    assign _6569 = _6568[29:0];
    assign _6571 = { _6569,
                     _8568 };
    assign _6565 = t0_isr_count[0:0];
    assign _6568 = _6565 ? _5072 : _5071;
    assign _6564 = t0_isr_count[1:1];
    assign _6572 = _6564 ? _6571 : _6568;
    assign _6563 = t0_isr_count[2:2];
    assign _6576 = _6563 ? _6575 : _6572;
    assign _6562 = t0_isr_count[3:3];
    assign _6580 = _6562 ? _6579 : _6576;
    assign _6561 = t0_isr_count[4:4];
    assign _6584 = _6561 ? _6583 : _6580;
    assign _6585 = _6584[15:0];
    assign _6586 = ~ _6585;
    assign _6587 = t0_isr & _6586;
    assign _6557 = _6555[31:16];
    assign _6558 = { _607,
                     _6557 };
    assign _6553 = _6551[31:8];
    assign _6554 = { _283,
                     _6553 };
    assign _6549 = _6547[31:4];
    assign _6550 = { _1131,
                     _6549 };
    assign _6545 = _6543[31:2];
    assign _6546 = { _8568,
                     _6545 };
    assign _6541 = _6539[31:1];
    assign _6542 = { _1171,
                     _6541 };
    assign _1589 = _1588[15:0];
    assign _1591 = { _1589,
                     _607 };
    assign _1585 = _1584[23:0];
    assign _1587 = { _1585,
                     _283 };
    assign _1581 = _1580[27:0];
    assign _1583 = { _1581,
                     _1131 };
    assign _1577 = _1576[29:0];
    assign _1579 = { _1577,
                     _8568 };
    assign _1573 = _1435[0:0];
    assign _1576 = _1573 ? _5072 : _5071;
    assign _1572 = _1435[1:1];
    assign _1580 = _1572 ? _1579 : _1576;
    assign _1571 = _1435[2:2];
    assign _1584 = _1571 ? _1583 : _1580;
    assign _1570 = _1435[3:3];
    assign _1588 = _1570 ? _1587 : _1584;
    assign _1569 = _1435[4:4];
    assign _1592 = _1569 ? _1591 : _1588;
    assign _1593 = _1592[15:0];
    assign _1594 = ~ _1593;
    assign _6477 = _1748 & _1594;
    assign _6472 = _6471[15:0];
    assign _6474 = { _6472,
                     _607 };
    assign _6468 = _6467[23:0];
    assign _6470 = { _6468,
                     _283 };
    assign _6464 = _6463[27:0];
    assign _6466 = { _6464,
                     _1131 };
    assign _6460 = _6459[29:0];
    assign _6462 = { _6460,
                     _8568 };
    assign _6456 = _6455[30:0];
    assign _6458 = { _6456,
                     _1171 };
    assign _6455 = { _607,
                     t0_isr };
    assign _6453 = _1435[0:0];
    assign _6459 = _6453 ? _6458 : _6455;
    assign _6452 = _1435[1:1];
    assign _6463 = _6452 ? _6462 : _6459;
    assign _6451 = _1435[2:2];
    assign _6467 = _6451 ? _6466 : _6463;
    assign _6450 = _1435[3:3];
    assign _6471 = _6450 ? _6470 : _6467;
    assign _6449 = _1435[4:4];
    assign _6475 = _6449 ? _6474 : _6471;
    assign _6476 = _6475[15:0];
    assign _6478 = _6476 | _6477;
    assign _6445 = _6443[31:16];
    assign _6446 = { _607,
                     _6445 };
    assign _6441 = _6439[31:8];
    assign _6442 = { _283,
                     _6441 };
    assign _6437 = _6435[31:4];
    assign _6438 = { _1131,
                     _6437 };
    assign _6433 = _6431[31:2];
    assign _6434 = { _8568,
                     _6433 };
    assign _6429 = _6427[31:1];
    assign _6430 = { _1171,
                     _6429 };
    assign _1737 = _1830 < _1435;
    assign _1734 = _1370[7:7];
    assign _1733 = _1370[6:6];
    assign _1732 = _1370[5:5];
    assign _1731 = _1370[4:4];
    assign _1730 = _1370[3:3];
    assign _1729 = _1370[2:2];
    assign _1728 = _1370[1:1];
    assign _1727 = _1370[0:0];
    always @* begin
        case (cfg_t0_in_base)
        0:
            _1735 <= _1727;
        1:
            _1735 <= _1728;
        2:
            _1735 <= _1729;
        3:
            _1735 <= _1730;
        4:
            _1735 <= _1731;
        5:
            _1735 <= _1732;
        6:
            _1735 <= _1733;
        default:
            _1735 <= _1734;
        endcase
    end
    assign _1738 = _1735 & _1737;
    assign _1725 = _1752 < _1435;
    assign _1722 = _1370[7:7];
    assign _1721 = _1370[6:6];
    assign _1720 = _1370[5:5];
    assign _1719 = _1370[4:4];
    assign _1718 = _1370[3:3];
    assign _1717 = _1370[2:2];
    assign _1716 = _1370[1:1];
    assign _1715 = _1370[0:0];
    assign _1714 = cfg_t0_in_base + _514;
    always @* begin
        case (_1714)
        0:
            _1723 <= _1715;
        1:
            _1723 <= _1716;
        2:
            _1723 <= _1717;
        3:
            _1723 <= _1718;
        4:
            _1723 <= _1719;
        5:
            _1723 <= _1720;
        6:
            _1723 <= _1721;
        default:
            _1723 <= _1722;
        endcase
    end
    assign _1726 = _1723 & _1725;
    assign _1711 = _5309 < _1435;
    assign _1708 = _1370[7:7];
    assign _1707 = _1370[6:6];
    assign _1706 = _1370[5:5];
    assign _1705 = _1370[4:4];
    assign _1704 = _1370[3:3];
    assign _1703 = _1370[2:2];
    assign _1702 = _1370[1:1];
    assign _1701 = _1370[0:0];
    assign _1700 = cfg_t0_in_base + _512;
    always @* begin
        case (_1700)
        0:
            _1709 <= _1701;
        1:
            _1709 <= _1702;
        2:
            _1709 <= _1703;
        3:
            _1709 <= _1704;
        4:
            _1709 <= _1705;
        5:
            _1709 <= _1706;
        6:
            _1709 <= _1707;
        default:
            _1709 <= _1708;
        endcase
    end
    assign _1712 = _1709 & _1711;
    assign _1697 = _5295 < _1435;
    assign _1694 = _1370[7:7];
    assign _1693 = _1370[6:6];
    assign _1692 = _1370[5:5];
    assign _1691 = _1370[4:4];
    assign _1690 = _1370[3:3];
    assign _1689 = _1370[2:2];
    assign _1688 = _1370[1:1];
    assign _1687 = _1370[0:0];
    assign _1686 = cfg_t0_in_base + _510;
    always @* begin
        case (_1686)
        0:
            _1695 <= _1687;
        1:
            _1695 <= _1688;
        2:
            _1695 <= _1689;
        3:
            _1695 <= _1690;
        4:
            _1695 <= _1691;
        5:
            _1695 <= _1692;
        6:
            _1695 <= _1693;
        default:
            _1695 <= _1694;
        endcase
    end
    assign _1698 = _1695 & _1697;
    assign _1683 = _5281 < _1435;
    assign _1680 = _1370[7:7];
    assign _1679 = _1370[6:6];
    assign _1678 = _1370[5:5];
    assign _1677 = _1370[4:4];
    assign _1676 = _1370[3:3];
    assign _1675 = _1370[2:2];
    assign _1674 = _1370[1:1];
    assign _1673 = _1370[0:0];
    assign _1672 = cfg_t0_in_base + _508;
    always @* begin
        case (_1672)
        0:
            _1681 <= _1673;
        1:
            _1681 <= _1674;
        2:
            _1681 <= _1675;
        3:
            _1681 <= _1676;
        4:
            _1681 <= _1677;
        5:
            _1681 <= _1678;
        6:
            _1681 <= _1679;
        default:
            _1681 <= _1680;
        endcase
    end
    assign _1684 = _1681 & _1683;
    assign _1669 = _5267 < _1435;
    assign _1666 = _1370[7:7];
    assign _1665 = _1370[6:6];
    assign _1664 = _1370[5:5];
    assign _1663 = _1370[4:4];
    assign _1662 = _1370[3:3];
    assign _1661 = _1370[2:2];
    assign _1660 = _1370[1:1];
    assign _1659 = _1370[0:0];
    assign _1658 = cfg_t0_in_base + _506;
    always @* begin
        case (_1658)
        0:
            _1667 <= _1659;
        1:
            _1667 <= _1660;
        2:
            _1667 <= _1661;
        3:
            _1667 <= _1662;
        4:
            _1667 <= _1663;
        5:
            _1667 <= _1664;
        6:
            _1667 <= _1665;
        default:
            _1667 <= _1666;
        endcase
    end
    assign _1670 = _1667 & _1669;
    assign _1655 = _5253 < _1435;
    assign _1652 = _1370[7:7];
    assign _1651 = _1370[6:6];
    assign _1650 = _1370[5:5];
    assign _1649 = _1370[4:4];
    assign _1648 = _1370[3:3];
    assign _1647 = _1370[2:2];
    assign _1646 = _1370[1:1];
    assign _1645 = _1370[0:0];
    assign _1644 = cfg_t0_in_base + _504;
    always @* begin
        case (_1644)
        0:
            _1653 <= _1645;
        1:
            _1653 <= _1646;
        2:
            _1653 <= _1647;
        3:
            _1653 <= _1648;
        4:
            _1653 <= _1649;
        5:
            _1653 <= _1650;
        6:
            _1653 <= _1651;
        default:
            _1653 <= _1652;
        endcase
    end
    assign _1656 = _1653 & _1655;
    assign _1641 = _5239 < _1435;
    assign _1638 = _1370[7:7];
    assign _1637 = _1370[6:6];
    assign _1636 = _1370[5:5];
    assign _1635 = _1370[4:4];
    assign _1634 = _1370[3:3];
    assign _1633 = _1370[2:2];
    assign _1632 = _1370[1:1];
    assign _1631 = _1370[0:0];
    assign _6408 = _464[2:0];
    assign _6405 = _434 == _5804;
    assign _6403 = _428 & _432;
    assign _6406 = _6403 & _6405;
    assign _6407 = _6406 & _1189;
    assign _6409 = _6407 ? _6408 : cfg_t0_in_base;
    assign _143 = _6409;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_in_base <= _516;
        else
            cfg_t0_in_base <= _143;
    end
    assign _1630 = cfg_t0_in_base + _502;
    always @* begin
        case (_1630)
        0:
            _1639 <= _1631;
        1:
            _1639 <= _1632;
        2:
            _1639 <= _1633;
        3:
            _1639 <= _1634;
        4:
            _1639 <= _1635;
        5:
            _1639 <= _1636;
        6:
            _1639 <= _1637;
        default:
            _1639 <= _1638;
        endcase
    end
    assign _1642 = _1639 & _1641;
    assign _1739 = { _1642,
                     _1656,
                     _1670,
                     _1684,
                     _1698,
                     _1712,
                     _1726,
                     _1738 };
    assign _1740 = { _283,
                     _1739 };
    assign _1627 = _247[8:7];
    always @* begin
        case (_1627)
        0:
            _1748 <= _1740;
        1:
            _1748 <= t0_x;
        2:
            _1748 <= t0_y;
        default:
            _1748 <= _607;
        endcase
    end
    assign _6427 = { _1748,
                     t0_isr };
    assign _6426 = _1435[0:0];
    assign _6431 = _6426 ? _6430 : _6427;
    assign _6425 = _1435[1:1];
    assign _6435 = _6425 ? _6434 : _6431;
    assign _6424 = _1435[2:2];
    assign _6439 = _6424 ? _6438 : _6435;
    assign _6423 = _1435[3:3];
    assign _6443 = _6423 ? _6442 : _6439;
    assign _6422 = _1435[4:4];
    assign _6447 = _6422 ? _6446 : _6443;
    assign _6448 = _6447[15:0];
    assign _6479 = _1564 ? _6478 : _6448;
    assign _6481 = _1441 ? _607 : _6479;
    assign _6420 = _1399 ? t0_isr : _607;
    assign _6415 = _1526 == _510;
    assign _6416 = _6415 ? _2235 : t0_isr;
    assign _6417 = _1532 ? _6416 : t0_isr;
    assign _6413 = _1227 == _506;
    assign _6418 = _6413 ? _6417 : t0_isr;
    assign _6412 = _1227 == _508;
    assign _6421 = _6412 ? _6420 : _6418;
    assign _6411 = _1227 == _512;
    assign _6482 = _6411 ? _6481 : _6421;
    assign _6483 = _1445 ? _6482 : t0_isr;
    assign _6484 = _1222 ? t0_isr : _6483;
    assign _6485 = _1216 ? t0_isr : _6484;
    assign _6487 = _1210 ? _607 : _6485;
    assign _144 = _6487;
    assign _145 = _144;
    always @(posedge _268) begin
        if (_266)
            t0_isr <= _607;
        else
            t0_isr <= _145;
    end
    assign _6539 = { _607,
                     t0_isr };
    assign _6537 = _6532[0:0];
    assign _6543 = _6537 ? _6542 : _6539;
    assign _6536 = _6532[1:1];
    assign _6547 = _6536 ? _6546 : _6543;
    assign _6535 = _6532[2:2];
    assign _6551 = _6535 ? _6550 : _6547;
    assign _6534 = _6532[3:3];
    assign _6555 = _6534 ? _6554 : _6551;
    assign _6511 = _6509[4:0];
    assign _6508 = { gnd,
                     _1435 };
    assign _6507 = { gnd,
                     t0_isr_count };
    assign _6509 = _6507 + _6508;
    assign _6510 = _2144 < _6509;
    assign _6513 = _6510 ? _1596 : _6511;
    assign _6493 = _464[4:0];
    assign _6490 = _434 == _5811;
    assign _6488 = _428 & _432;
    assign _6491 = _6488 & _6490;
    assign _6492 = _6491 & _1189;
    assign _6494 = _6492 ? _6493 : cfg_t0_threshold;
    assign _146 = _6494;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_threshold <= _673;
        else
            cfg_t0_threshold <= _146;
    end
    assign _1438 = { gnd,
                     cfg_t0_threshold };
    assign _1433 = { gnd,
                     _1430 };
    assign _1430 = _247[3:0];
    assign _1432 = _1430 == _1131;
    assign _1435 = _1432 ? _1596 : _1433;
    assign _1436 = { gnd,
                     _1435 };
    assign _1429 = { gnd,
                     t0_isr_count };
    assign _1437 = _1429 + _1436;
    assign _1439 = _1437 < _1438;
    assign _1440 = ~ _1439;
    assign _1424 = cfg_t0_shift[3:3];
    assign _1423 = _1227 == _512;
    assign _1425 = _1423 & _1424;
    assign _1441 = _1425 & _1440;
    assign _6515 = _1441 ? _1830 : _6513;
    assign _1399 = _247[8:8];
    assign _6504 = _1399 ? t0_isr_count : _1830;
    assign _6498 = _1526 == _510;
    assign _6500 = _6498 ? _1830 : t0_isr_count;
    assign _6501 = _1532 ? _6500 : t0_isr_count;
    assign _6497 = _1227 == _506;
    assign _6502 = _6497 ? _6501 : t0_isr_count;
    assign _6496 = _1227 == _508;
    assign _6505 = _6496 ? _6504 : _6502;
    assign _6495 = _1227 == _512;
    assign _6516 = _6495 ? _6515 : _6505;
    assign _6517 = _1445 ? _6516 : t0_isr_count;
    assign _6518 = _1222 ? t0_isr_count : _6517;
    assign _6519 = _1216 ? t0_isr_count : _6518;
    assign _6521 = _1210 ? _1830 : _6519;
    assign _147 = _6521;
    assign _148 = _147;
    always @(posedge _268) begin
        if (_266)
            t0_isr_count <= _1830;
        else
            t0_isr_count <= _148;
    end
    assign _6532 = _1596 - t0_isr_count;
    assign _6533 = _6532[4:4];
    assign _6559 = _6533 ? _6558 : _6555;
    assign _6560 = _6559[15:0];
    assign _6527 = _464[5:0];
    assign _6524 = _434 == _5839;
    assign _6522 = _428 & _432;
    assign _6525 = _6522 & _6524;
    assign _6526 = _6525 & _1189;
    assign _6528 = _6526 ? _6527 : cfg_t0_shift;
    assign _149 = _6528;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_shift <= _1106;
        else
            cfg_t0_shift <= _149;
    end
    assign _1564 = cfg_t0_shift[1:1];
    assign _6588 = _1564 ? _6587 : _6560;
    assign _6530 = _1227 == _512;
    assign _6647 = _6530 ? _6646 : _6588;
    assign _150 = _6647;
    always @(posedge _268) begin
        if (_266)
            t0_rx_mem_0 <= _607;
        else
            if (_709)
                t0_rx_mem_0 <= _150;
    end
    assign _7299 = t0_rx_rd + _351;
    assign _7296 = ~ _7277;
    assign _7293 = _2099 == _8568;
    assign _7294 = _257 & _7293;
    assign _7289 = ~ _6872;
    assign _7285 = _2099 == _8568;
    assign _7283 = _1042 == _354;
    assign _7286 = _7283 & _7285;
    assign _7287 = ~ _7286;
    assign _6658 = t0_rx_level == _516;
    assign _6659 = ~ _6658;
    assign _6655 = cfg_pair == _1171;
    assign _6652 = _612 == _6064;
    assign _6648 = _611[7:7];
    assign _6649 = ~ _6648;
    assign _6650 = _1177 & _6649;
    assign _6653 = _6650 & _6652;
    assign _6656 = _6653 & _6655;
    assign _6660 = _6656 & _6659;
    assign _151 = _6660;
    assign _7288 = _151 & _7287;
    assign _7290 = _7288 & _7289;
    assign _6886 = ~ _2957;
    assign _7266 = ~ _2957;
    assign _7263 = _2922 == _508;
    assign _7239 = t1_delay_left - _8493;
    assign _7233 = _7231[3:2];
    assign _7234 = { _8568,
                     _7233 };
    assign _7228 = _2915[0:0];
    assign _7231 = _7228 ? _8485 : _8484;
    assign _6666 = _464[5:0];
    assign _6663 = _434 == _4411;
    assign _6661 = _428 & _432;
    assign _6664 = _6661 & _6663;
    assign _6665 = _6664 & _2088;
    assign _6667 = _6665 ? _6666 : cfg_t1_sideset;
    assign _152 = _6667;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_sideset <= _1106;
        else
            cfg_t1_sideset <= _152;
    end
    assign _2915 = cfg_t1_sideset[5:4];
    assign _7227 = _2915[1:1];
    assign _7235 = _7227 ? _7234 : _7231;
    assign _3504 = _193[12:9];
    assign _7236 = _3504 & _7235;
    assign _2997 = _2996 & _922;
    assign _6394 = t1_rx_level == _516;
    assign _6395 = ~ _6394;
    assign _6390 = _2099 == _351;
    assign _6391 = _257 & _6390;
    assign _6385 = _2099 == _351;
    assign _6383 = _1042 == _354;
    assign _6386 = _6383 & _6385;
    assign _6387 = ~ _6386;
    assign _6678 = t1_rx_level == _516;
    assign _6679 = ~ _6678;
    assign _6675 = cfg_pair == _1171;
    assign _612 = _611[6:0];
    assign _6672 = _612 == _5128;
    assign _6668 = _611[7:7];
    assign _6669 = ~ _6668;
    assign _1176 = host_bit_count == _5239;
    assign _1177 = _422 & _1176;
    assign _6670 = _1177 & _6669;
    assign _6673 = _6670 & _6672;
    assign _6676 = _6673 & _6675;
    assign _6680 = _6676 & _6679;
    assign _153 = _6680;
    assign _6388 = _153 & _6387;
    assign _6392 = _6388 | _6391;
    assign _6396 = _6392 & _6395;
    assign _6694 = { _8568,
                     _6396 };
    assign _923 = ~ _922;
    assign _6688 = _3000 & _2996;
    assign _6686 = ~ _922;
    assign _6684 = ~ _2954;
    assign _6682 = _2922 == _508;
    assign _6683 = _2921 & _6682;
    assign _6685 = _6683 & _6684;
    assign _6687 = _6685 & _6686;
    assign _6689 = _6687 | _6688;
    assign _154 = _6689;
    assign _924 = _154 & _923;
    assign _6691 = { _8568,
                     _924 };
    assign _6692 = t1_rx_level + _6691;
    assign _6695 = _6692 - _6694;
    assign _155 = _6695;
    always @(posedge _268) begin
        if (_266)
            t1_rx_level <= _516;
        else
            t1_rx_level <= _155;
    end
    assign _922 = t1_rx_level == _508;
    assign _2962 = ~ _2954;
    assign _2961 = _2922 == _508;
    assign _2963 = _2961 & _2962;
    assign _2964 = _2963 & _922;
    assign _2953 = _2922 == _508;
    assign _2955 = _2953 & _2954;
    assign _2958 = _2955 & _2957;
    assign _2950 = ~ _2949;
    assign _2937 = ~ _2936;
    assign _5987 = _434[5:0];
    assign _5986 = cfg_load[1:0];
    assign _5988 = { _5986,
                     _5987 };
    assign _7211 = _193[5:0];
    assign _6701 = _464[7:0];
    assign _6698 = _434 == _4418;
    assign _6696 = _428 & _432;
    assign _6699 = _6696 & _6698;
    assign _6700 = _6699 & _2088;
    assign _6702 = _6700 ? _6701 : cfg_t1_start;
    assign _156 = _6702;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_start <= _283;
        else
            cfg_t1_start <= _156;
    end
    assign _6716 = cfg_t1_start[7:6];
    assign _6710 = _193[1:0];
    assign _6709 = _3025 == _1452;
    assign _6711 = _6709 ? _6710 : t1_page;
    assign _6707 = _2922 == _504;
    assign _6712 = _6707 ? _6711 : t1_page;
    assign _6713 = _3000 ? _6712 : t1_page;
    assign _6714 = _2909 ? t1_page : _6713;
    assign _6715 = _2903 ? t1_page : _6714;
    assign _6717 = _2897 ? _6716 : _6715;
    assign _157 = _6717;
    assign _158 = _157;
    always @(posedge _268) begin
        if (_266)
            t1_page <= _8568;
        else
            t1_page <= _158;
    end
    assign _7212 = { t1_page,
                     _7211 };
    assign _6723 = _464[7:0];
    assign _6720 = _434 == _4546;
    assign _6718 = _428 & _432;
    assign _6721 = _6718 & _6720;
    assign _6722 = _6721 & _2088;
    assign _6724 = _6722 ? _6723 : cfg_t1_timeout_vector;
    assign _159 = _6724;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_timeout_vector <= _283;
        else
            cfg_t1_timeout_vector <= _159;
    end
    assign _7210 = _2922 == _516;
    assign _7213 = _7210 ? _7212 : cfg_t1_timeout_vector;
    assign _7208 = t1_pc + _584;
    assign _6733 = _2946 - _1476;
    assign _6734 = _6731 ? _6733 : t1_wait_count;
    assign _6735 = _2909 ? t1_wait_count : _6734;
    assign _6736 = _2903 ? t1_wait_count : _6735;
    assign _6738 = _2897 ? _607 : _6736;
    assign _160 = _6738;
    assign _161 = _160;
    always @(posedge _268) begin
        if (_266)
            t1_wait_count <= _607;
        else
            t1_wait_count <= _161;
    end
    assign _6741 = _434 == _4567;
    assign _6739 = _428 & _432;
    assign _6742 = _6739 & _6741;
    assign _6743 = _6742 & _2088;
    assign _6744 = _6743 ? _464 : cfg_t1_timeout;
    assign _162 = _6744;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_timeout <= _607;
        else
            cfg_t1_timeout <= _162;
    end
    assign _6730 = ~ _2948;
    assign _6727 = ~ _2936;
    assign _6726 = _2922 == _514;
    assign _6728 = _6726 & _6727;
    assign _6729 = _6728 & _2939;
    assign _6731 = _6729 & _6730;
    assign _6746 = _6731 ? _1489 : t1_waiting;
    assign _6748 = _3000 ? _1171 : _6746;
    assign _6749 = _2909 ? t1_waiting : _6748;
    assign _6750 = _2903 ? t1_waiting : _6749;
    assign _6752 = _2897 ? _1171 : _6750;
    assign _163 = _6752;
    assign _164 = _163;
    always @(posedge _268) begin
        if (_266)
            t1_waiting <= _1171;
        else
            t1_waiting <= _164;
    end
    assign _2946 = t1_waiting ? t1_wait_count : cfg_t1_timeout;
    assign _2948 = _2946 == _607;
    assign _2939 = _193[4:4];
    assign _2949 = _2939 & _2948;
    assign _2935 = _193[8:8];
    assign _2933 = _1370[7:7];
    assign _2932 = _1370[6:6];
    assign _2931 = _1370[5:5];
    assign _2930 = _1370[4:4];
    assign _2929 = _1370[3:3];
    assign _2928 = _1370[2:2];
    assign _2927 = _1370[1:1];
    assign _2926 = _1370[0:0];
    assign _2925 = _193[7:5];
    always @* begin
        case (_2925)
        0:
            _2934 <= _2926;
        1:
            _2934 <= _2927;
        2:
            _2934 <= _2928;
        3:
            _2934 <= _2929;
        4:
            _2934 <= _2930;
        5:
            _2934 <= _2931;
        6:
            _2934 <= _2932;
        default:
            _2934 <= _2933;
        endcase
    end
    assign _2936 = _2934 == _2935;
    assign _7203 = ~ _2936;
    assign _7202 = _2922 == _514;
    assign _7204 = _7202 & _7203;
    assign _7205 = _7204 & _2949;
    assign _7198 = t1_isr_count < cfg_t1_threshold;
    assign _7197 = t1_osr_count < cfg_t1_threshold;
    assign _7195 = t1_x == t1_y;
    assign _7196 = ~ _7195;
    assign _7192 = t1_y == _607;
    assign _7193 = ~ _7192;
    assign _7194 = ~ _7193;
    assign _7177 = t1_x - _1476;
    assign _7175 = _7141 == _512;
    assign _7178 = _7175 ? _7177 : t1_x;
    assign _7171 = _7136 == _351;
    assign _7172 = _7171 ? _3371 : t1_x;
    assign _7166 = _3011 == _516;
    assign _7167 = _7166 ? _3189 : t1_x;
    assign _7168 = _3017 ? _7167 : t1_x;
    assign _7162 = _3025 == _351;
    assign _7163 = _7162 ? _3038 : t1_x;
    assign _7122 = ~ _7118;
    assign _7121 = _7116 | _7118;
    assign _7120 = _7116 & _7118;
    assign _7117 = _193[4:4];
    assign _7118 = _7117 ? t1_y : t1_x;
    assign _7145 = t1_y - _1476;
    assign _7143 = _7141 == _508;
    assign _7146 = _7143 ? _7145 : t1_y;
    assign _7136 = _193[8:7];
    assign _7138 = _7136 == _354;
    assign _7139 = _7138 ? _3371 : t1_y;
    assign _3181 = cfg_t1_shift[4:4];
    assign _3182 = { _3181,
                     _3181 };
    assign _3183 = { _3182,
                     _3182 };
    assign _3184 = { _3183,
                     _3183 };
    assign _3185 = { _3184,
                     _3184 };
    assign _3186 = { _3185,
                     _3185 };
    assign _6755 = _434 == _4581;
    assign _6753 = _428 & _432;
    assign _6756 = _6753 & _6755;
    assign _6757 = _6756 & _2088;
    assign _6758 = _6757 ? _464 : cfg_t1_crc_init_lo;
    assign _165 = _6758;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_crc_init_lo <= _607;
        else
            cfg_t1_crc_init_lo <= _165;
    end
    assign _6761 = _434 == _4587;
    assign _6759 = _428 & _432;
    assign _6762 = _6759 & _6761;
    assign _6763 = _6762 & _2088;
    assign _6764 = _6763 ? _464 : cfg_t1_crc_init_hi;
    assign _166 = _6764;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_crc_init_hi <= _607;
        else
            cfg_t1_crc_init_hi <= _166;
    end
    assign _6848 = { cfg_t1_crc_init_hi,
                     cfg_t1_crc_init_lo };
    assign _6845 = t1_crc[31:16];
    assign _6846 = { _607,
                     _6845 };
    assign _6847 = _6785 ? _6846 : _6842;
    assign _6849 = _6783 ? _6848 : _6847;
    assign _6850 = _3017 ? _6849 : _6842;
    assign _6843 = _2922 == _506;
    assign _6851 = _6843 ? _6850 : _6842;
    assign _6831 = _6811[15:15];
    assign _6830 = _6811[14:14];
    assign _6829 = _6811[13:13];
    assign _6828 = _6811[12:12];
    assign _6827 = _6811[11:11];
    assign _6826 = _6811[10:10];
    assign _6825 = _6811[9:9];
    assign _6824 = _6811[8:8];
    assign _6823 = _6811[7:7];
    assign _6822 = _6811[6:6];
    assign _6821 = _6811[5:5];
    assign _6820 = _6811[4:4];
    assign _6819 = _6811[3:3];
    assign _6818 = _6811[2:2];
    assign _6817 = _6811[1:1];
    assign _6816 = _6811[0:0];
    assign _6814 = _2990 - _1752;
    assign _6815 = _6814[3:0];
    always @* begin
        case (_6815)
        0:
            _6832 <= _6816;
        1:
            _6832 <= _6817;
        2:
            _6832 <= _6818;
        3:
            _6832 <= _6819;
        4:
            _6832 <= _6820;
        5:
            _6832 <= _6821;
        6:
            _6832 <= _6822;
        7:
            _6832 <= _6823;
        8:
            _6832 <= _6824;
        9:
            _6832 <= _6825;
        10:
            _6832 <= _6826;
        11:
            _6832 <= _6827;
        12:
            _6832 <= _6828;
        13:
            _6832 <= _6829;
        14:
            _6832 <= _6830;
        default:
            _6832 <= _6831;
        endcase
    end
    assign _6810 = _6277 & _3339;
    assign _3367 = _3365[31:16];
    assign _3368 = { _607,
                     _3367 };
    assign _3363 = _3361[31:8];
    assign _3364 = { _283,
                     _3363 };
    assign _3359 = _3357[31:4];
    assign _3360 = { _1131,
                     _3359 };
    assign _3355 = _3353[31:2];
    assign _3356 = { _8568,
                     _3355 };
    assign _3351 = _3349[31:1];
    assign _3352 = { _1171,
                     _3351 };
    assign _3349 = { _607,
                     t1_osr };
    assign _3347 = _3342[0:0];
    assign _3353 = _3347 ? _3352 : _3349;
    assign _3346 = _3342[1:1];
    assign _3357 = _3346 ? _3356 : _3353;
    assign _3345 = _3342[2:2];
    assign _3361 = _3345 ? _3360 : _3357;
    assign _3344 = _3342[3:3];
    assign _3365 = _3344 ? _3364 : _3361;
    assign _3342 = _1596 - _2990;
    assign _3343 = _3342[4:4];
    assign _3369 = _3343 ? _3368 : _3365;
    assign _3370 = _3369[15:0];
    assign _3340 = t1_osr & _3339;
    assign _3371 = _3313 ? _3370 : _3340;
    assign _6811 = _6797 ? _6810 : _3371;
    assign _6812 = _6811[0:0];
    assign _6809 = _6797 ? _6082 : _3313;
    assign _6833 = _6809 ? _6832 : _6812;
    assign _6808 = t1_crc[0:0];
    assign _6834 = _6808 ^ _6833;
    assign _6835 = { _6834,
                     _6834 };
    assign _6836 = { _6835,
                     _6835 };
    assign _6837 = { _6836,
                     _6836 };
    assign _6838 = { _6837,
                     _6837 };
    assign _6839 = { _6838,
                     _6838 };
    assign _6767 = _434 == _4593;
    assign _6765 = _428 & _432;
    assign _6768 = _6765 & _6767;
    assign _6769 = _6768 & _2088;
    assign _6770 = _6769 ? _464 : cfg_t1_crc_poly_lo;
    assign _167 = _6770;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_crc_poly_lo <= _607;
        else
            cfg_t1_crc_poly_lo <= _167;
    end
    assign _6773 = _434 == _4599;
    assign _6771 = _428 & _432;
    assign _6774 = _6771 & _6773;
    assign _6775 = _6774 & _2088;
    assign _6776 = _6775 ? _464 : cfg_t1_crc_poly_hi;
    assign _168 = _6776;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_crc_poly_hi <= _607;
        else
            cfg_t1_crc_poly_hi <= _168;
    end
    assign _6807 = { cfg_t1_crc_poly_hi,
                     cfg_t1_crc_poly_lo };
    assign _6840 = _6807 & _6839;
    assign _6805 = t1_crc[31:1];
    assign _6806 = { _1171,
                     _6805 };
    assign _6841 = _6806 ^ _6840;
    assign _6801 = _2922 == _512;
    assign _6799 = _2922 == _510;
    assign _6797 = cfg_t1_shift[5:5];
    assign _6802 = _6797 ? _6801 : _6799;
    assign _6785 = _3014 == _504;
    assign _6786 = _6785 ? gnd : t1_crc_run;
    assign _6783 = _3011 == _504;
    assign _6788 = _6783 ? _1489 : _6786;
    assign _6789 = _3017 ? _6788 : t1_crc_run;
    assign _6781 = _2922 == _506;
    assign _6790 = _6781 ? _6789 : t1_crc_run;
    assign _6791 = _3000 ? _6790 : t1_crc_run;
    assign _6792 = _2909 ? t1_crc_run : _6791;
    assign _6793 = _2903 ? t1_crc_run : _6792;
    assign _6795 = _2897 ? _1489 : _6793;
    assign _169 = _6795;
    assign _170 = _169;
    always @(posedge _268) begin
        if (_266)
            t1_crc_run <= _1171;
        else
            t1_crc_run <= _170;
    end
    assign _6796 = _3000 & t1_crc_run;
    assign _6803 = _6796 & _6802;
    assign _6842 = _6803 ? _6841 : t1_crc;
    assign _6852 = _3000 ? _6851 : _6842;
    assign _6853 = _2909 ? t1_crc : _6852;
    assign _6854 = _2903 ? t1_crc : _6853;
    assign _6855 = _2897 ? _6848 : _6854;
    assign _171 = _6855;
    assign _172 = _171;
    always @(posedge _268) begin
        if (_266)
            t1_crc <= _1556;
        else
            t1_crc <= _172;
    end
    assign _3187 = t1_crc ^ _3186;
    assign _3188 = _3187[15:0];
    assign _7024 = _7023[15:0];
    assign _7026 = { _7024,
                     _607 };
    assign _7020 = _7019[23:0];
    assign _7022 = { _7020,
                     _283 };
    assign _7016 = _7015[27:0];
    assign _7018 = { _7016,
                     _1131 };
    assign _7012 = _7011[29:0];
    assign _7014 = { _7012,
                     _8568 };
    assign _7008 = _7007[30:0];
    assign _7010 = { _7008,
                     _1171 };
    assign _7007 = { _607,
                     t1_osr };
    assign _7005 = _2990[0:0];
    assign _7011 = _7005 ? _7010 : _7007;
    assign _7004 = _2990[1:1];
    assign _7015 = _7004 ? _7014 : _7011;
    assign _7003 = _2990[2:2];
    assign _7019 = _7003 ? _7018 : _7015;
    assign _7002 = _2990[3:3];
    assign _7023 = _7002 ? _7022 : _7019;
    assign _7001 = _2990[4:4];
    assign _7027 = _7001 ? _7026 : _7023;
    assign _7028 = _7027[15:0];
    assign _6997 = _6995[31:16];
    assign _6998 = { _607,
                     _6997 };
    assign _6993 = _6991[31:8];
    assign _6994 = { _283,
                     _6993 };
    assign _6989 = _6987[31:4];
    assign _6990 = { _1131,
                     _6989 };
    assign _6985 = _6983[31:2];
    assign _6986 = { _8568,
                     _6985 };
    assign _6981 = _6979[31:1];
    assign _6982 = { _1171,
                     _6981 };
    assign _6979 = { _607,
                     t1_osr };
    assign _6977 = _2990[0:0];
    assign _6983 = _6977 ? _6982 : _6979;
    assign _6976 = _2990[1:1];
    assign _6987 = _6976 ? _6986 : _6983;
    assign _6975 = _2990[2:2];
    assign _6991 = _6975 ? _6990 : _6987;
    assign _6974 = _2990[3:3];
    assign _6995 = _6974 ? _6994 : _6991;
    assign _6973 = _2990[4:4];
    assign _6999 = _6973 ? _6998 : _6995;
    assign _7000 = _6999[15:0];
    assign _3313 = cfg_t1_shift[0:0];
    assign _7029 = _3313 ? _7028 : _7000;
    assign _7030 = _6928 ? _6962 : _7029;
    assign _6971 = _2954 ? _6962 : _6963;
    assign _6967 = _3011 == _508;
    assign _6968 = _6967 ? _3189 : _6963;
    assign _6969 = _3017 ? _6968 : _6963;
    assign _6966 = _2922 == _506;
    assign _6970 = _6966 ? _6969 : _6963;
    assign _6965 = _2922 == _508;
    assign _6972 = _6965 ? _6971 : _6970;
    assign _6964 = _2922 == _510;
    assign _7031 = _6964 ? _7030 : _6972;
    assign _6959 = t1_tx_wr == _1452;
    assign _6960 = _6879 & _6959;
    always @(posedge _268) begin
        if (_266)
            t1_tx_mem_3 <= _607;
        else
            if (_6960)
                t1_tx_mem_3 <= _6937;
    end
    assign _6953 = t1_tx_wr == _354;
    assign _6954 = _6879 & _6953;
    always @(posedge _268) begin
        if (_266)
            t1_tx_mem_2 <= _607;
        else
            if (_6954)
                t1_tx_mem_2 <= _6937;
    end
    assign _6947 = t1_tx_wr == _351;
    assign _6948 = _6879 & _6947;
    always @(posedge _268) begin
        if (_266)
            t1_tx_mem_1 <= _607;
        else
            if (_6948)
                t1_tx_mem_1 <= _6937;
    end
    assign _6884 = t1_tx_wr + _351;
    assign _6885 = _6879 ? _6884 : t1_tx_wr;
    assign _173 = _6885;
    always @(posedge _268) begin
        if (_266)
            t1_tx_wr <= _8568;
        else
            t1_tx_wr <= _173;
    end
    assign _6941 = t1_tx_wr == _8568;
    assign _6942 = _6879 & _6941;
    assign _174 = _729;
    assign _6936 = _6858 ? _207 : _464;
    assign _6937 = _200 ? _174 : _6936;
    always @(posedge _268) begin
        if (_266)
            t1_tx_mem_0 <= _607;
        else
            if (_6942)
                t1_tx_mem_0 <= _6937;
    end
    assign _6892 = t1_tx_rd + _351;
    assign _6893 = _6887 ? _6892 : t1_tx_rd;
    assign _175 = _6893;
    always @(posedge _268) begin
        if (_266)
            t1_tx_rd <= _8568;
        else
            t1_tx_rd <= _175;
    end
    always @* begin
        case (t1_tx_rd)
        0:
            _6962 <= t1_tx_mem_0;
        1:
            _6962 <= t1_tx_mem_1;
        2:
            _6962 <= t1_tx_mem_2;
        default:
            _6962 <= t1_tx_mem_3;
        endcase
    end
    assign _2957 = t1_tx_level == _516;
    assign _6895 = ~ _2957;
    assign _6922 = _6920[4:0];
    assign _6919 = { gnd,
                     _2990 };
    assign _6918 = { gnd,
                     t1_osr_count };
    assign _6920 = _6918 + _6919;
    assign _6921 = _2144 < _6920;
    assign _6924 = _6921 ? _1596 : _6922;
    assign _6925 = _6924 < cfg_t1_threshold;
    assign _6926 = ~ _6925;
    assign _6914 = _2922 == _510;
    assign _6915 = _3000 & _6914;
    assign _6916 = _6915 & _2968;
    assign _6927 = _6916 & _6926;
    assign _6928 = _6927 & _6895;
    assign _6930 = _6928 ? _1830 : _6924;
    assign _6911 = _2954 ? _1830 : _6898;
    assign _6905 = _3011 == _508;
    assign _6907 = _6905 ? _1830 : _6898;
    assign _6908 = _3017 ? _6907 : _6898;
    assign _6903 = _2922 == _506;
    assign _6909 = _6903 ? _6908 : _6898;
    assign _6902 = _2922 == _508;
    assign _6912 = _6902 ? _6911 : _6909;
    assign _6900 = _2922 == _510;
    assign _6931 = _6900 ? _6930 : _6912;
    assign _6898 = _6896 ? _1830 : t1_osr_count;
    assign _6932 = _3000 ? _6931 : _6898;
    assign _6933 = _2909 ? t1_osr_count : _6932;
    assign _6934 = _2903 ? t1_osr_count : _6933;
    assign _6935 = _2897 ? cfg_t1_threshold : _6934;
    assign _176 = _6935;
    assign _177 = _176;
    always @(posedge _268) begin
        if (_266)
            t1_osr_count <= _1830;
        else
            t1_osr_count <= _177;
    end
    assign _2973 = t1_osr_count < cfg_t1_threshold;
    assign _2974 = ~ _2973;
    assign _2968 = cfg_t1_shift[2:2];
    assign _2967 = _2922 == _510;
    assign _2969 = _2967 & _2968;
    assign _2975 = _2969 & _2974;
    assign _6894 = _2921 & _2975;
    assign _6896 = _6894 & _6895;
    assign _6963 = _6896 ? _6962 : t1_osr;
    assign _7032 = _3000 ? _7031 : _6963;
    assign _7033 = _2909 ? t1_osr : _7032;
    assign _7034 = _2903 ? t1_osr : _7033;
    assign _7036 = _2897 ? _607 : _7034;
    assign _178 = _7036;
    assign _179 = _178;
    always @(posedge _268) begin
        if (_266)
            t1_osr <= _607;
        else
            t1_osr <= _179;
    end
    assign _3334 = _3333[15:0];
    assign _3336 = { _3334,
                     _607 };
    assign _3330 = _3329[23:0];
    assign _3332 = { _3330,
                     _283 };
    assign _3326 = _3325[27:0];
    assign _3328 = { _3326,
                     _1131 };
    assign _3322 = _3321[29:0];
    assign _3324 = { _3322,
                     _8568 };
    assign _3318 = _2990[0:0];
    assign _3321 = _3318 ? _5072 : _5071;
    assign _3317 = _2990[1:1];
    assign _3325 = _3317 ? _3324 : _3321;
    assign _3316 = _2990[2:2];
    assign _3329 = _3316 ? _3328 : _3325;
    assign _3315 = _2990[3:3];
    assign _3333 = _3315 ? _3332 : _3329;
    assign _3314 = _2990[4:4];
    assign _3337 = _3314 ? _3336 : _3333;
    assign _3338 = _3337[15:0];
    assign _3339 = ~ _3338;
    assign _6328 = _6277 & _3339;
    assign _6323 = _6322[15:0];
    assign _6325 = { _6323,
                     _607 };
    assign _6319 = _6318[23:0];
    assign _6321 = { _6319,
                     _283 };
    assign _6315 = _6314[27:0];
    assign _6317 = { _6315,
                     _1131 };
    assign _6311 = _6310[29:0];
    assign _6313 = { _6311,
                     _8568 };
    assign _6307 = _6306[30:0];
    assign _6309 = { _6307,
                     _1171 };
    assign _6306 = { _607,
                     t1_isr };
    assign _6304 = _2990[0:0];
    assign _6310 = _6304 ? _6309 : _6306;
    assign _6303 = _2990[1:1];
    assign _6314 = _6303 ? _6313 : _6310;
    assign _6302 = _2990[2:2];
    assign _6318 = _6302 ? _6317 : _6314;
    assign _6301 = _2990[3:3];
    assign _6322 = _6301 ? _6321 : _6318;
    assign _6300 = _2990[4:4];
    assign _6326 = _6300 ? _6325 : _6322;
    assign _6327 = _6326[15:0];
    assign _6329 = _6327 | _6328;
    assign _6296 = _6294[31:16];
    assign _6297 = { _607,
                     _6296 };
    assign _6292 = _6290[31:8];
    assign _6293 = { _283,
                     _6292 };
    assign _6288 = _6286[31:4];
    assign _6289 = { _1131,
                     _6288 };
    assign _6284 = _6282[31:2];
    assign _6285 = { _8568,
                     _6284 };
    assign _6280 = _6278[31:1];
    assign _6281 = { _1171,
                     _6280 };
    assign _6272 = _1830 < _2990;
    assign _6269 = _1370[7:7];
    assign _6268 = _1370[6:6];
    assign _6267 = _1370[5:5];
    assign _6266 = _1370[4:4];
    assign _6265 = _1370[3:3];
    assign _6264 = _1370[2:2];
    assign _6263 = _1370[1:1];
    assign _6262 = _1370[0:0];
    always @* begin
        case (cfg_t1_in_base)
        0:
            _6270 <= _6262;
        1:
            _6270 <= _6263;
        2:
            _6270 <= _6264;
        3:
            _6270 <= _6265;
        4:
            _6270 <= _6266;
        5:
            _6270 <= _6267;
        6:
            _6270 <= _6268;
        default:
            _6270 <= _6269;
        endcase
    end
    assign _6273 = _6270 & _6272;
    assign _6260 = _1752 < _2990;
    assign _6257 = _1370[7:7];
    assign _6256 = _1370[6:6];
    assign _6255 = _1370[5:5];
    assign _6254 = _1370[4:4];
    assign _6253 = _1370[3:3];
    assign _6252 = _1370[2:2];
    assign _6251 = _1370[1:1];
    assign _6250 = _1370[0:0];
    assign _6249 = cfg_t1_in_base + _514;
    always @* begin
        case (_6249)
        0:
            _6258 <= _6250;
        1:
            _6258 <= _6251;
        2:
            _6258 <= _6252;
        3:
            _6258 <= _6253;
        4:
            _6258 <= _6254;
        5:
            _6258 <= _6255;
        6:
            _6258 <= _6256;
        default:
            _6258 <= _6257;
        endcase
    end
    assign _6261 = _6258 & _6260;
    assign _6246 = _5309 < _2990;
    assign _6243 = _1370[7:7];
    assign _6242 = _1370[6:6];
    assign _6241 = _1370[5:5];
    assign _6240 = _1370[4:4];
    assign _6239 = _1370[3:3];
    assign _6238 = _1370[2:2];
    assign _6237 = _1370[1:1];
    assign _6236 = _1370[0:0];
    assign _6235 = cfg_t1_in_base + _512;
    always @* begin
        case (_6235)
        0:
            _6244 <= _6236;
        1:
            _6244 <= _6237;
        2:
            _6244 <= _6238;
        3:
            _6244 <= _6239;
        4:
            _6244 <= _6240;
        5:
            _6244 <= _6241;
        6:
            _6244 <= _6242;
        default:
            _6244 <= _6243;
        endcase
    end
    assign _6247 = _6244 & _6246;
    assign _6232 = _5295 < _2990;
    assign _6229 = _1370[7:7];
    assign _6228 = _1370[6:6];
    assign _6227 = _1370[5:5];
    assign _6226 = _1370[4:4];
    assign _6225 = _1370[3:3];
    assign _6224 = _1370[2:2];
    assign _6223 = _1370[1:1];
    assign _6222 = _1370[0:0];
    assign _6221 = cfg_t1_in_base + _510;
    always @* begin
        case (_6221)
        0:
            _6230 <= _6222;
        1:
            _6230 <= _6223;
        2:
            _6230 <= _6224;
        3:
            _6230 <= _6225;
        4:
            _6230 <= _6226;
        5:
            _6230 <= _6227;
        6:
            _6230 <= _6228;
        default:
            _6230 <= _6229;
        endcase
    end
    assign _6233 = _6230 & _6232;
    assign _6218 = _5281 < _2990;
    assign _6215 = _1370[7:7];
    assign _6214 = _1370[6:6];
    assign _6213 = _1370[5:5];
    assign _6212 = _1370[4:4];
    assign _6211 = _1370[3:3];
    assign _6210 = _1370[2:2];
    assign _6209 = _1370[1:1];
    assign _6208 = _1370[0:0];
    assign _6207 = cfg_t1_in_base + _508;
    always @* begin
        case (_6207)
        0:
            _6216 <= _6208;
        1:
            _6216 <= _6209;
        2:
            _6216 <= _6210;
        3:
            _6216 <= _6211;
        4:
            _6216 <= _6212;
        5:
            _6216 <= _6213;
        6:
            _6216 <= _6214;
        default:
            _6216 <= _6215;
        endcase
    end
    assign _6219 = _6216 & _6218;
    assign _6204 = _5267 < _2990;
    assign _6201 = _1370[7:7];
    assign _6200 = _1370[6:6];
    assign _6199 = _1370[5:5];
    assign _6198 = _1370[4:4];
    assign _6197 = _1370[3:3];
    assign _6196 = _1370[2:2];
    assign _6195 = _1370[1:1];
    assign _6194 = _1370[0:0];
    assign _6193 = cfg_t1_in_base + _506;
    always @* begin
        case (_6193)
        0:
            _6202 <= _6194;
        1:
            _6202 <= _6195;
        2:
            _6202 <= _6196;
        3:
            _6202 <= _6197;
        4:
            _6202 <= _6198;
        5:
            _6202 <= _6199;
        6:
            _6202 <= _6200;
        default:
            _6202 <= _6201;
        endcase
    end
    assign _6205 = _6202 & _6204;
    assign _6190 = _5253 < _2990;
    assign _6187 = _1370[7:7];
    assign _6186 = _1370[6:6];
    assign _6185 = _1370[5:5];
    assign _6184 = _1370[4:4];
    assign _6183 = _1370[3:3];
    assign _6182 = _1370[2:2];
    assign _6181 = _1370[1:1];
    assign _6180 = _1370[0:0];
    assign _6179 = cfg_t1_in_base + _504;
    always @* begin
        case (_6179)
        0:
            _6188 <= _6180;
        1:
            _6188 <= _6181;
        2:
            _6188 <= _6182;
        3:
            _6188 <= _6183;
        4:
            _6188 <= _6184;
        5:
            _6188 <= _6185;
        6:
            _6188 <= _6186;
        default:
            _6188 <= _6187;
        endcase
    end
    assign _6191 = _6188 & _6190;
    assign _6176 = _5239 < _2990;
    assign _6173 = _1370[7:7];
    assign _6172 = _1370[6:6];
    assign _6171 = _1370[5:5];
    assign _6170 = _1370[4:4];
    assign _6169 = _1370[3:3];
    assign _6168 = _1370[2:2];
    assign _6167 = _1370[1:1];
    assign _6166 = _1370[0:0];
    assign _7042 = _464[2:0];
    assign _7038 = 7'b1010100;
    assign _7039 = _434 == _7038;
    assign _7037 = _428 & _432;
    assign _7040 = _7037 & _7039;
    assign _7041 = _7040 & _2088;
    assign _7043 = _7041 ? _7042 : cfg_t1_in_base;
    assign _180 = _7043;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_in_base <= _516;
        else
            cfg_t1_in_base <= _180;
    end
    assign _6165 = cfg_t1_in_base + _502;
    always @* begin
        case (_6165)
        0:
            _6174 <= _6166;
        1:
            _6174 <= _6167;
        2:
            _6174 <= _6168;
        3:
            _6174 <= _6169;
        4:
            _6174 <= _6170;
        5:
            _6174 <= _6171;
        6:
            _6174 <= _6172;
        default:
            _6174 <= _6173;
        endcase
    end
    assign _6177 = _6174 & _6176;
    assign _6274 = { _6177,
                     _6191,
                     _6205,
                     _6219,
                     _6233,
                     _6247,
                     _6261,
                     _6273 };
    assign _6275 = { _283,
                     _6274 };
    assign _6162 = _193[8:7];
    always @* begin
        case (_6162)
        0:
            _6277 <= _6275;
        1:
            _6277 <= t1_x;
        2:
            _6277 <= t1_y;
        default:
            _6277 <= _607;
        endcase
    end
    assign _6278 = { _6277,
                     t1_isr };
    assign _6161 = _2990[0:0];
    assign _6282 = _6161 ? _6281 : _6278;
    assign _6160 = _2990[1:1];
    assign _6286 = _6160 ? _6285 : _6282;
    assign _6159 = _2990[2:2];
    assign _6290 = _6159 ? _6289 : _6286;
    assign _6158 = _2990[3:3];
    assign _6294 = _6158 ? _6293 : _6290;
    assign _6157 = _2990[4:4];
    assign _6298 = _6157 ? _6297 : _6294;
    assign _6299 = _6298[15:0];
    assign _6082 = cfg_t1_shift[1:1];
    assign _6330 = _6082 ? _6329 : _6299;
    assign _7049 = _464[4:0];
    assign _7045 = 7'b1010101;
    assign _7046 = _434 == _7045;
    assign _7044 = _428 & _432;
    assign _7047 = _7044 & _7046;
    assign _7048 = _7047 & _2088;
    assign _7050 = _7048 ? _7049 : cfg_t1_threshold;
    assign _181 = _7050;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_threshold <= _673;
        else
            cfg_t1_threshold <= _181;
    end
    assign _2993 = { gnd,
                     cfg_t1_threshold };
    assign _2991 = { gnd,
                     _2990 };
    assign _6147 = _6145[4:0];
    assign _2988 = { gnd,
                     _2985 };
    assign _2985 = _193[3:0];
    assign _2987 = _2985 == _1131;
    assign _2990 = _2987 ? _1596 : _2988;
    assign _6144 = { gnd,
                     _2990 };
    assign _6143 = { gnd,
                     t1_isr_count };
    assign _6145 = _6143 + _6144;
    assign _6146 = _2144 < _6145;
    assign _6149 = _6146 ? _1596 : _6147;
    assign _7065 = _2996 ? _1830 : _6149;
    assign _7062 = _2954 ? t1_isr_count : _1830;
    assign _7056 = _3011 == _510;
    assign _7058 = _7056 ? _1830 : t1_isr_count;
    assign _7059 = _3017 ? _7058 : t1_isr_count;
    assign _7054 = _2922 == _506;
    assign _7060 = _7054 ? _7059 : t1_isr_count;
    assign _7053 = _2922 == _508;
    assign _7063 = _7053 ? _7062 : _7060;
    assign _7052 = _2922 == _512;
    assign _7066 = _7052 ? _7065 : _7063;
    assign _7067 = _3000 ? _7066 : t1_isr_count;
    assign _7068 = _2909 ? t1_isr_count : _7067;
    assign _7069 = _2903 ? t1_isr_count : _7068;
    assign _7071 = _2897 ? _1830 : _7069;
    assign _182 = _7071;
    assign _183 = _182;
    always @(posedge _268) begin
        if (_266)
            t1_isr_count <= _1830;
        else
            t1_isr_count <= _183;
    end
    assign _2984 = { gnd,
                     t1_isr_count };
    assign _2992 = _2984 + _2991;
    assign _2994 = _2992 < _2993;
    assign _2995 = ~ _2994;
    assign _7077 = _464[5:0];
    assign _7073 = 7'b1011111;
    assign _7074 = _434 == _7073;
    assign _7072 = _428 & _432;
    assign _7075 = _7072 & _7074;
    assign _7076 = _7075 & _2088;
    assign _7078 = _7076 ? _7077 : cfg_t1_shift;
    assign _184 = _7078;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_shift <= _1106;
        else
            cfg_t1_shift <= _184;
    end
    assign _2979 = cfg_t1_shift[3:3];
    assign _2978 = _2922 == _512;
    assign _2980 = _2978 & _2979;
    assign _2996 = _2980 & _2995;
    assign _7090 = _2996 ? _607 : _6330;
    assign _2954 = _193[8:8];
    assign _7087 = _2954 ? t1_isr : _607;
    assign _7082 = _3011 == _510;
    assign _7083 = _7082 ? _3189 : t1_isr;
    assign _7084 = _3017 ? _7083 : t1_isr;
    assign _7081 = _2922 == _506;
    assign _7085 = _7081 ? _7084 : t1_isr;
    assign _7080 = _2922 == _508;
    assign _7088 = _7080 ? _7087 : _7085;
    assign _7079 = _2922 == _512;
    assign _7091 = _7079 ? _7090 : _7088;
    assign _7092 = _3000 ? _7091 : t1_isr;
    assign _7093 = _2909 ? t1_isr : _7092;
    assign _7094 = _2903 ? t1_isr : _7093;
    assign _7096 = _2897 ? _607 : _7094;
    assign _185 = _7096;
    assign _186 = _185;
    always @(posedge _268) begin
        if (_266)
            t1_isr <= _607;
        else
            t1_isr <= _186;
    end
    assign _3170 = { _283,
                     _1370 };
    always @* begin
        case (_3014)
        0:
            _3189 <= t1_x;
        1:
            _3189 <= t1_y;
        2:
            _3189 <= _3170;
        3:
            _3189 <= t1_isr;
        4:
            _3189 <= t1_osr;
        5:
            _3189 <= _607;
        default:
            _3189 <= _3188;
        endcase
    end
    assign _7132 = _3011 == _514;
    assign _7133 = _7132 ? _3189 : t1_y;
    assign _3014 = _193[5:3];
    assign _3016 = _3014 < _502;
    assign _3011 = _193[8:6];
    assign _3013 = _3011 < _502;
    assign _3017 = _3013 & _3016;
    assign _7134 = _3017 ? _7133 : t1_y;
    assign _3037 = _193[4:0];
    assign _3038 = { _887,
                     _3037 };
    assign _3025 = _193[8:7];
    assign _7128 = _3025 == _354;
    assign _7129 = _7128 ? _3038 : t1_y;
    assign _7124 = _7112 ? _7123 : t1_y;
    assign _7125 = _7111 ? _7124 : t1_y;
    assign _7103 = _2922 == _502;
    assign _7126 = _7103 ? _7125 : t1_y;
    assign _7101 = _2922 == _504;
    assign _7130 = _7101 ? _7129 : _7126;
    assign _7100 = _2922 == _506;
    assign _7135 = _7100 ? _7134 : _7130;
    assign _7099 = _2922 == _510;
    assign _7140 = _7099 ? _7139 : _7135;
    assign _7098 = _2922 == _516;
    assign _7147 = _7098 ? _7146 : _7140;
    assign _7148 = _3000 ? _7147 : t1_y;
    assign _7149 = _2909 ? t1_y : _7148;
    assign _7150 = _2903 ? t1_y : _7149;
    assign _7152 = _2897 ? _607 : _7150;
    assign _187 = _7152;
    assign _188 = _187;
    always @(posedge _268) begin
        if (_266)
            t1_y <= _607;
        else
            t1_y <= _188;
    end
    assign _7116 = _7112 ? t1_y : t1_x;
    assign _7119 = _7116 ^ _7118;
    assign _7114 = _7104 - _514;
    assign _7115 = _7114[1:0];
    always @* begin
        case (_7115)
        0:
            _7123 <= _7119;
        1:
            _7123 <= _7120;
        2:
            _7123 <= _7121;
        default:
            _7123 <= _7122;
        endcase
    end
    assign _7112 = _193[5:5];
    assign _7158 = _7112 ? t1_x : _7123;
    assign _7109 = _508 < _7104;
    assign _7110 = ~ _7109;
    assign _7104 = _193[8:6];
    assign _7106 = _7104 < _514;
    assign _7107 = ~ _7106;
    assign _7111 = _7107 & _7110;
    assign _7159 = _7111 ? _7158 : t1_x;
    assign _7157 = _2922 == _502;
    assign _7160 = _7157 ? _7159 : t1_x;
    assign _7156 = _2922 == _504;
    assign _7164 = _7156 ? _7163 : _7160;
    assign _7155 = _2922 == _506;
    assign _7169 = _7155 ? _7168 : _7164;
    assign _7154 = _2922 == _510;
    assign _7173 = _7154 ? _7172 : _7169;
    assign _7153 = _2922 == _516;
    assign _7179 = _7153 ? _7178 : _7173;
    assign _7180 = _3000 ? _7179 : t1_x;
    assign _7181 = _2909 ? t1_x : _7180;
    assign _7182 = _2903 ? t1_x : _7181;
    assign _7184 = _2897 ? _607 : _7182;
    assign _189 = _7184;
    assign _190 = _189;
    always @(posedge _268) begin
        if (_266)
            t1_x <= _607;
        else
            t1_x <= _190;
    end
    assign _7188 = t1_x == _607;
    assign _7189 = ~ _7188;
    assign _7190 = ~ _7189;
    assign _7141 = _193[8:6];
    always @* begin
        case (_7141)
        0:
            _7199 <= vdd;
        1:
            _7199 <= _7190;
        2:
            _7199 <= _7189;
        3:
            _7199 <= _7194;
        4:
            _7199 <= _7193;
        5:
            _7199 <= _7196;
        6:
            _7199 <= _7197;
        default:
            _7199 <= _7198;
        endcase
    end
    assign _7186 = _2922 == _516;
    assign _7200 = _7186 & _7199;
    assign _7206 = _7200 | _7205;
    assign _7214 = _7206 ? _7213 : _7208;
    always @(posedge _268) begin
        if (_266)
            t1_pc <= _283;
        else
            t1_pc <= _192;
    end
    assign _7215 = _3000 ? _7214 : t1_pc;
    assign _7216 = _2909 ? t1_pc : _7215;
    assign _7217 = _2903 ? t1_pc : _7216;
    assign _7218 = _2897 ? cfg_t1_start : _7217;
    assign _191 = _7218;
    assign _192 = _191;
    assign _7220 = _2891 ? _5988 : _192;
    assign _7219 = ~ _2891;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram1
        ( .A_CLK(_268),
          .A_MEN(vdd),
          .A_WEN(_2891),
          .A_REN(_7219),
          .A_ADDR(_7220),
          .A_DIN(_464),
          .A_DLY(vdd),
          .A_BM(_8476),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_283),
          .A_BIST_DIN(_607),
          .A_BIST_BM(_607),
          .A_DOUT(_7226[15:0]) );
    assign _193 = _7226;
    assign _2922 = _193[15:13];
    assign _2924 = _2922 == _514;
    assign _2938 = _2924 & _2937;
    assign _2951 = _2938 & _2950;
    assign _2959 = _2951 | _2958;
    assign _2965 = _2959 | _2964;
    assign _2976 = _2965 | _2975;
    assign _2998 = _2976 | _2997;
    assign _2999 = ~ _2998;
    assign _3000 = _2921 & _2999;
    assign _7237 = _3000 ? _7236 : t1_delay_left;
    assign _2908 = t1_delay_left == _1131;
    assign _2909 = ~ _2908;
    assign _7240 = _2909 ? _7239 : _7237;
    assign _2903 = ~ _2902;
    assign _7241 = _2903 ? t1_delay_left : _7240;
    assign _2897 = ~ _2896;
    assign _7243 = _2897 ? _1131 : _7241;
    assign _194 = _7243;
    assign _195 = _194;
    always @(posedge _268) begin
        if (_266)
            t1_delay_left <= _1131;
        else
            t1_delay_left <= _195;
    end
    assign _2920 = t1_delay_left == _1131;
    assign _7256 = cfg_t1_clkdiv - _1476;
    assign _7245 = 7'b1011101;
    assign _7246 = _434 == _7245;
    assign _7244 = _428 & _432;
    assign _7247 = _7244 & _7246;
    assign _7248 = _7247 & _2088;
    assign _7249 = _7248 ? _464 : cfg_t1_clkdiv;
    assign _196 = _7249;
    always @(posedge _268) begin
        if (_266)
            cfg_t1_clkdiv <= _607;
        else
            cfg_t1_clkdiv <= _196;
    end
    assign _7254 = cfg_t1_clkdiv == _607;
    assign _7258 = _7254 ? _607 : _7256;
    assign _7252 = t1_div_count - _1476;
    assign _7259 = _2902 ? _7258 : _7252;
    assign _7250 = ~ _2896;
    assign _7261 = _7250 ? _607 : _7259;
    assign _197 = _7261;
    always @(posedge _268) begin
        if (_266)
            t1_div_count <= _607;
        else
            t1_div_count <= _197;
    end
    assign _2902 = t1_div_count == _607;
    assign _2890 = ~ _2888;
    assign _2889 = _1201[1:1];
    assign _2891 = _2889 & _2890;
    always @(posedge _268) begin
        if (_266)
            t1_loaded <= _1171;
        else
            t1_loaded <= _2891;
    end
    assign _2895 = ~ t1_loaded;
    assign _2888 = cfg_ctrl[1:1];
    assign _2896 = _2888 & _2895;
    assign _2918 = _2896 & _2902;
    assign _2921 = _2918 & _2920;
    assign _7264 = _2921 & _7263;
    assign _7265 = _7264 & _2954;
    assign _7267 = _7265 & _7266;
    assign _7268 = _7267 | _6928;
    assign _7269 = _7268 | _6896;
    assign _198 = _7269;
    assign _6887 = _198 & _6886;
    assign _7274 = { _8568,
                     _6887 };
    assign _6878 = ~ _6877;
    assign _6873 = ~ _6872;
    assign _6868 = _2099 == _351;
    assign _6866 = _1042 == _351;
    assign _6869 = _6866 & _6868;
    assign _6870 = ~ _6869;
    assign _2088 = cfg_pair == _1171;
    assign _6861 = 7'b1011000;
    assign _6862 = _434 == _6861;
    assign _6860 = _428 & _432;
    assign _6863 = _6860 & _6862;
    assign _6864 = _6863 & _2088;
    assign _6871 = _6864 & _6870;
    assign _6874 = _6871 & _6873;
    assign _6857 = _2099 == _351;
    assign _6858 = _260 & _6857;
    assign _6859 = _200 | _6858;
    assign _6875 = _6859 | _6874;
    assign _6879 = _6875 & _6878;
    assign _7271 = { _8568,
                     _6879 };
    assign _7272 = t1_tx_level + _7271;
    assign _7275 = _7272 - _7274;
    assign _199 = _7275;
    always @(posedge _268) begin
        if (_266)
            t1_tx_level <= _516;
        else
            t1_tx_level <= _199;
    end
    assign _6877 = t1_tx_level == _508;
    assign _7280 = ~ _6877;
    assign _7278 = ~ _7277;
    assign _7279 = _6872 & _7278;
    assign _7281 = _7279 & _7280;
    assign _200 = _7281;
    assign _7291 = _200 | _7290;
    assign _7295 = _7291 | _7294;
    assign _7297 = _7295 & _7296;
    assign _7300 = _7297 ? _7299 : t0_rx_rd;
    assign _201 = _7300;
    always @(posedge _268) begin
        if (_266)
            t0_rx_rd <= _8568;
        else
            t0_rx_rd <= _201;
    end
    always @* begin
        case (t0_rx_rd)
        0:
            _729 <= t0_rx_mem_0;
        1:
            _729 <= t0_rx_mem_1;
        2:
            _729 <= t0_rx_mem_2;
        default:
            _729 <= t0_rx_mem_3;
        endcase
    end
    always @* begin
        case (_2099)
        0:
            _7359 <= _729;
        1:
            _7359 <= _950;
        2:
            _7359 <= _772;
        default:
            _7359 <= _993;
        endcase
    end
    assign _7357 = { cap_delta,
                     _1290 };
    assign _7339 = cap_delta + _584;
    assign _7337 = _7303 & cap_triggered;
    assign _7340 = _7337 ? _7339 : cap_delta;
    assign _7342 = _7336 ? _283 : _7340;
    assign _7343 = _1044 ? _7342 : _283;
    assign _202 = _7343;
    always @(posedge _268) begin
        if (_266)
            cap_delta <= _283;
        else
            cap_delta <= _202;
    end
    assign _7333 = cap_delta == _284;
    assign _7324 = cfg_cap_ctrl[7:0];
    assign _7345 = _7336 ? _1290 : cap_prev;
    assign _7346 = _1044 ? _7345 : _283;
    assign _203 = _7346;
    always @(posedge _268) begin
        if (_266)
            cap_prev <= _283;
        else
            cap_prev <= _203;
    end
    assign _7323 = _1290 ^ cap_prev;
    assign _7325 = _7323 & _7324;
    assign _7327 = _7325 == _283;
    assign _7328 = ~ _7327;
    assign _7334 = _7328 | _7333;
    assign _7317 = cfg_cap_ctrl[11:11];
    assign _7315 = _1290[7:7];
    assign _7314 = _1290[6:6];
    assign _7313 = _1290[5:5];
    assign _7312 = _1290[4:4];
    assign _7311 = _1290[3:3];
    assign _7310 = _1290[2:2];
    assign _7309 = _1290[1:1];
    assign _7308 = _1290[0:0];
    assign _7307 = cfg_cap_ctrl[10:8];
    always @* begin
        case (_7307)
        0:
            _7316 <= _7308;
        1:
            _7316 <= _7309;
        2:
            _7316 <= _7310;
        3:
            _7316 <= _7311;
        4:
            _7316 <= _7312;
        5:
            _7316 <= _7313;
        6:
            _7316 <= _7314;
        default:
            _7316 <= _7315;
        endcase
    end
    assign _7318 = _7316 == _7317;
    assign _7351 = _464[12:0];
    assign _7348 = 7'b1010111;
    assign _7349 = _434 == _7348;
    assign _7347 = _428 & _432;
    assign _7350 = _7347 & _7349;
    assign _7352 = _7350 ? _7351 : cfg_cap_ctrl;
    assign _204 = _7352;
    always @(posedge _268) begin
        if (_266)
            cfg_cap_ctrl <= _876;
        else
            cfg_cap_ctrl <= _204;
    end
    assign _7305 = cfg_cap_ctrl[12:12];
    assign _7306 = ~ _7305;
    assign _7319 = _7306 | _7318;
    assign _7353 = cap_triggered | _7336;
    assign _7354 = _1044 & _7353;
    assign _205 = _7354;
    always @(posedge _268) begin
        if (_266)
            cap_triggered <= _1171;
        else
            cap_triggered <= _205;
    end
    assign _7335 = cap_triggered ? _7334 : _7319;
    assign _7302 = buf_ptr == cfg_buf_end;
    assign _7303 = ~ _7302;
    assign _7304 = _1044 & _7303;
    assign _7336 = _7304 & _7335;
    assign _7358 = _7336 ? _7357 : _464;
    assign _7360 = _257 ? _7359 : _7358;
    assign _7356 = _258 ? buf_ptr : _261;
    assign _7355 = ~ _258;
    RM_IHPSG13_1P_1024x16_c2_bm_bist
        sram_buf
        ( .A_CLK(_268),
          .A_MEN(vdd),
          .A_WEN(_258),
          .A_REN(_7355),
          .A_ADDR(_7356),
          .A_DIN(_7360),
          .A_DLY(vdd),
          .A_BM(_8476),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_1063),
          .A_BIST_DIN(_607),
          .A_BIST_BM(_607),
          .A_DOUT(_7366[15:0]) );
    assign _206 = _7366;
    assign _207 = _206;
    assign _7431 = _4880 ? _207 : _464;
    always @(posedge _268) begin
        if (_266)
            t3_tx_mem_0 <= _607;
        else
            if (_7436)
                t3_tx_mem_0 <= _7431;
    end
    assign _7373 = t3_tx_rd + _351;
    assign _7374 = _7368 ? _7373 : t3_tx_rd;
    assign _208 = _7374;
    always @(posedge _268) begin
        if (_266)
            t3_tx_rd <= _8568;
        else
            t3_tx_rd <= _208;
    end
    always @* begin
        case (t3_tx_rd)
        0:
            _7456 <= t3_tx_mem_0;
        1:
            _7456 <= t3_tx_mem_1;
        2:
            _7456 <= t3_tx_mem_2;
        default:
            _7456 <= t3_tx_mem_3;
        endcase
    end
    assign _7367 = ~ _4485;
    assign _7379 = ~ _4485;
    assign _7376 = _4450 == _508;
    assign _7377 = _4449 & _7376;
    assign _7378 = _7377 & _4482;
    assign _7380 = _7378 & _7379;
    assign _7398 = _7380 | _7397;
    assign _7401 = _7398 | _7400;
    assign _209 = _7401;
    assign _7368 = _209 & _7367;
    assign _7406 = { _8568,
                     _7368 };
    assign _4895 = t3_tx_level == _508;
    assign _4896 = ~ _4895;
    assign _4889 = _2099 == _1452;
    assign _4887 = _1042 == _351;
    assign _4890 = _4887 & _4889;
    assign _4891 = ~ _4890;
    assign _4883 = _434 == _6861;
    assign _4881 = _428 & _432;
    assign _4884 = _4881 & _4883;
    assign _4885 = _4884 & _2056;
    assign _4892 = _4885 & _4891;
    assign _4879 = _2099 == _1452;
    assign _4880 = _260 & _4879;
    assign _4893 = _4880 | _4892;
    assign _4897 = _4893 & _4896;
    assign _7403 = { _8568,
                     _4897 };
    assign _7404 = t3_tx_level + _7403;
    assign _7407 = _7404 - _7406;
    assign _210 = _7407;
    always @(posedge _268) begin
        if (_266)
            t3_tx_level <= _516;
        else
            t3_tx_level <= _210;
    end
    assign _4485 = t3_tx_level == _516;
    assign _7396 = ~ _4485;
    assign _7390 = _7388[4:0];
    assign _7387 = { gnd,
                     _4518 };
    assign _7386 = { gnd,
                     t3_osr_count };
    assign _7388 = _7386 + _7387;
    assign _7389 = _2144 < _7388;
    assign _7392 = _7389 ? _1596 : _7390;
    assign _7393 = _7392 < cfg_t3_threshold;
    assign _7394 = ~ _7393;
    assign _7382 = _4450 == _510;
    assign _7383 = _4528 & _7382;
    assign _7384 = _7383 & _4496;
    assign _7395 = _7384 & _7394;
    assign _7397 = _7395 & _7396;
    assign _7425 = _7397 ? _1830 : _7392;
    assign _7422 = _4482 ? _1830 : _7409;
    assign _7416 = _4609 == _508;
    assign _7418 = _7416 ? _1830 : _7409;
    assign _7419 = _4615 ? _7418 : _7409;
    assign _7414 = _4450 == _506;
    assign _7420 = _7414 ? _7419 : _7409;
    assign _7413 = _4450 == _508;
    assign _7423 = _7413 ? _7422 : _7420;
    assign _7411 = _4450 == _510;
    assign _7426 = _7411 ? _7425 : _7423;
    assign _7409 = _7400 ? _1830 : t3_osr_count;
    assign _7427 = _4528 ? _7426 : _7409;
    assign _7428 = _4445 ? t3_osr_count : _7427;
    assign _7429 = _4439 ? t3_osr_count : _7428;
    assign _7430 = _4433 ? cfg_t3_threshold : _7429;
    assign _211 = _7430;
    assign _212 = _211;
    always @(posedge _268) begin
        if (_266)
            t3_osr_count <= _1830;
        else
            t3_osr_count <= _212;
    end
    assign _4501 = t3_osr_count < cfg_t3_threshold;
    assign _4502 = ~ _4501;
    assign _4496 = cfg_t3_shift[2:2];
    assign _4495 = _4450 == _510;
    assign _4497 = _4495 & _4496;
    assign _4503 = _4497 & _4502;
    assign _7399 = _4449 & _4503;
    assign _7400 = _7399 & _7396;
    assign _7457 = _7400 ? _7456 : t3_osr;
    assign _7538 = _4528 ? _7537 : _7457;
    assign _7539 = _4445 ? t3_osr : _7538;
    assign _7540 = _4439 ? t3_osr : _7539;
    assign _7542 = _4433 ? _607 : _7540;
    assign _213 = _7542;
    assign _214 = _213;
    always @(posedge _268) begin
        if (_266)
            t3_osr <= _607;
        else
            t3_osr <= _214;
    end
    assign _4672 = _4671[15:0];
    assign _4674 = { _4672,
                     _607 };
    assign _4668 = _4667[23:0];
    assign _4670 = { _4668,
                     _283 };
    assign _4664 = _4663[27:0];
    assign _4666 = { _4664,
                     _1131 };
    assign _4660 = _4659[29:0];
    assign _4662 = { _4660,
                     _8568 };
    assign _4656 = _4518[0:0];
    assign _4659 = _4656 ? _5072 : _5071;
    assign _4655 = _4518[1:1];
    assign _4663 = _4655 ? _4662 : _4659;
    assign _4654 = _4518[2:2];
    assign _4667 = _4654 ? _4666 : _4663;
    assign _4653 = _4518[3:3];
    assign _4671 = _4653 ? _4670 : _4667;
    assign _4652 = _4518[4:4];
    assign _4675 = _4652 ? _4674 : _4671;
    assign _4676 = _4675[15:0];
    assign _4677 = ~ _4676;
    assign _5041 = _4831 & _4677;
    assign _5036 = _5035[15:0];
    assign _5038 = { _5036,
                     _607 };
    assign _5032 = _5031[23:0];
    assign _5034 = { _5032,
                     _283 };
    assign _5028 = _5027[27:0];
    assign _5030 = { _5028,
                     _1131 };
    assign _5024 = _5023[29:0];
    assign _5026 = { _5024,
                     _8568 };
    assign _5020 = _5019[30:0];
    assign _5022 = { _5020,
                     _1171 };
    assign _5019 = { _607,
                     t3_isr };
    assign _5017 = _4518[0:0];
    assign _5023 = _5017 ? _5022 : _5019;
    assign _5016 = _4518[1:1];
    assign _5027 = _5016 ? _5026 : _5023;
    assign _5015 = _4518[2:2];
    assign _5031 = _5015 ? _5030 : _5027;
    assign _5014 = _4518[3:3];
    assign _5035 = _5014 ? _5034 : _5031;
    assign _5013 = _4518[4:4];
    assign _5039 = _5013 ? _5038 : _5035;
    assign _5040 = _5039[15:0];
    assign _5042 = _5040 | _5041;
    assign _5009 = _5007[31:16];
    assign _5010 = { _607,
                     _5009 };
    assign _5005 = _5003[31:8];
    assign _5006 = { _283,
                     _5005 };
    assign _5001 = _4999[31:4];
    assign _5002 = { _1131,
                     _5001 };
    assign _4997 = _4995[31:2];
    assign _4998 = { _8568,
                     _4997 };
    assign _4993 = _4991[31:1];
    assign _4994 = { _1171,
                     _4993 };
    assign _4820 = _1830 < _4518;
    assign _4817 = _1370[7:7];
    assign _4816 = _1370[6:6];
    assign _4815 = _1370[5:5];
    assign _4814 = _1370[4:4];
    assign _4813 = _1370[3:3];
    assign _4812 = _1370[2:2];
    assign _4811 = _1370[1:1];
    assign _4810 = _1370[0:0];
    always @* begin
        case (cfg_t3_in_base)
        0:
            _4818 <= _4810;
        1:
            _4818 <= _4811;
        2:
            _4818 <= _4812;
        3:
            _4818 <= _4813;
        4:
            _4818 <= _4814;
        5:
            _4818 <= _4815;
        6:
            _4818 <= _4816;
        default:
            _4818 <= _4817;
        endcase
    end
    assign _4821 = _4818 & _4820;
    assign _4808 = _1752 < _4518;
    assign _4805 = _1370[7:7];
    assign _4804 = _1370[6:6];
    assign _4803 = _1370[5:5];
    assign _4802 = _1370[4:4];
    assign _4801 = _1370[3:3];
    assign _4800 = _1370[2:2];
    assign _4799 = _1370[1:1];
    assign _4798 = _1370[0:0];
    assign _4797 = cfg_t3_in_base + _514;
    always @* begin
        case (_4797)
        0:
            _4806 <= _4798;
        1:
            _4806 <= _4799;
        2:
            _4806 <= _4800;
        3:
            _4806 <= _4801;
        4:
            _4806 <= _4802;
        5:
            _4806 <= _4803;
        6:
            _4806 <= _4804;
        default:
            _4806 <= _4805;
        endcase
    end
    assign _4809 = _4806 & _4808;
    assign _4794 = _5309 < _4518;
    assign _4791 = _1370[7:7];
    assign _4790 = _1370[6:6];
    assign _4789 = _1370[5:5];
    assign _4788 = _1370[4:4];
    assign _4787 = _1370[3:3];
    assign _4786 = _1370[2:2];
    assign _4785 = _1370[1:1];
    assign _4784 = _1370[0:0];
    assign _4783 = cfg_t3_in_base + _512;
    always @* begin
        case (_4783)
        0:
            _4792 <= _4784;
        1:
            _4792 <= _4785;
        2:
            _4792 <= _4786;
        3:
            _4792 <= _4787;
        4:
            _4792 <= _4788;
        5:
            _4792 <= _4789;
        6:
            _4792 <= _4790;
        default:
            _4792 <= _4791;
        endcase
    end
    assign _4795 = _4792 & _4794;
    assign _4780 = _5295 < _4518;
    assign _4777 = _1370[7:7];
    assign _4776 = _1370[6:6];
    assign _4775 = _1370[5:5];
    assign _4774 = _1370[4:4];
    assign _4773 = _1370[3:3];
    assign _4772 = _1370[2:2];
    assign _4771 = _1370[1:1];
    assign _4770 = _1370[0:0];
    assign _4769 = cfg_t3_in_base + _510;
    always @* begin
        case (_4769)
        0:
            _4778 <= _4770;
        1:
            _4778 <= _4771;
        2:
            _4778 <= _4772;
        3:
            _4778 <= _4773;
        4:
            _4778 <= _4774;
        5:
            _4778 <= _4775;
        6:
            _4778 <= _4776;
        default:
            _4778 <= _4777;
        endcase
    end
    assign _4781 = _4778 & _4780;
    assign _4766 = _5281 < _4518;
    assign _4763 = _1370[7:7];
    assign _4762 = _1370[6:6];
    assign _4761 = _1370[5:5];
    assign _4760 = _1370[4:4];
    assign _4759 = _1370[3:3];
    assign _4758 = _1370[2:2];
    assign _4757 = _1370[1:1];
    assign _4756 = _1370[0:0];
    assign _4755 = cfg_t3_in_base + _508;
    always @* begin
        case (_4755)
        0:
            _4764 <= _4756;
        1:
            _4764 <= _4757;
        2:
            _4764 <= _4758;
        3:
            _4764 <= _4759;
        4:
            _4764 <= _4760;
        5:
            _4764 <= _4761;
        6:
            _4764 <= _4762;
        default:
            _4764 <= _4763;
        endcase
    end
    assign _4767 = _4764 & _4766;
    assign _4752 = _5267 < _4518;
    assign _4749 = _1370[7:7];
    assign _4748 = _1370[6:6];
    assign _4747 = _1370[5:5];
    assign _4746 = _1370[4:4];
    assign _4745 = _1370[3:3];
    assign _4744 = _1370[2:2];
    assign _4743 = _1370[1:1];
    assign _4742 = _1370[0:0];
    assign _4741 = cfg_t3_in_base + _506;
    always @* begin
        case (_4741)
        0:
            _4750 <= _4742;
        1:
            _4750 <= _4743;
        2:
            _4750 <= _4744;
        3:
            _4750 <= _4745;
        4:
            _4750 <= _4746;
        5:
            _4750 <= _4747;
        6:
            _4750 <= _4748;
        default:
            _4750 <= _4749;
        endcase
    end
    assign _4753 = _4750 & _4752;
    assign _4738 = _5253 < _4518;
    assign _4735 = _1370[7:7];
    assign _4734 = _1370[6:6];
    assign _4733 = _1370[5:5];
    assign _4732 = _1370[4:4];
    assign _4731 = _1370[3:3];
    assign _4730 = _1370[2:2];
    assign _4729 = _1370[1:1];
    assign _4728 = _1370[0:0];
    assign _4727 = cfg_t3_in_base + _504;
    always @* begin
        case (_4727)
        0:
            _4736 <= _4728;
        1:
            _4736 <= _4729;
        2:
            _4736 <= _4730;
        3:
            _4736 <= _4731;
        4:
            _4736 <= _4732;
        5:
            _4736 <= _4733;
        6:
            _4736 <= _4734;
        default:
            _4736 <= _4735;
        endcase
    end
    assign _4739 = _4736 & _4738;
    assign _4724 = _5239 < _4518;
    assign _4721 = _1370[7:7];
    assign _4720 = _1370[6:6];
    assign _4719 = _1370[5:5];
    assign _4718 = _1370[4:4];
    assign _4717 = _1370[3:3];
    assign _4716 = _1370[2:2];
    assign _4715 = _1370[1:1];
    assign _4714 = _1370[0:0];
    assign _7548 = _464[2:0];
    assign _7545 = _434 == _7038;
    assign _7543 = _428 & _432;
    assign _7546 = _7543 & _7545;
    assign _7547 = _7546 & _2056;
    assign _7549 = _7547 ? _7548 : cfg_t3_in_base;
    assign _215 = _7549;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_in_base <= _516;
        else
            cfg_t3_in_base <= _215;
    end
    assign _4713 = cfg_t3_in_base + _502;
    always @* begin
        case (_4713)
        0:
            _4722 <= _4714;
        1:
            _4722 <= _4715;
        2:
            _4722 <= _4716;
        3:
            _4722 <= _4717;
        4:
            _4722 <= _4718;
        5:
            _4722 <= _4719;
        6:
            _4722 <= _4720;
        default:
            _4722 <= _4721;
        endcase
    end
    assign _4725 = _4722 & _4724;
    assign _4822 = { _4725,
                     _4739,
                     _4753,
                     _4767,
                     _4781,
                     _4795,
                     _4809,
                     _4821 };
    assign _4823 = { _283,
                     _4822 };
    assign _4710 = _228[8:7];
    always @* begin
        case (_4710)
        0:
            _4831 <= _4823;
        1:
            _4831 <= t3_x;
        2:
            _4831 <= t3_y;
        default:
            _4831 <= _607;
        endcase
    end
    assign _4991 = { _4831,
                     t3_isr };
    assign _4990 = _4518[0:0];
    assign _4995 = _4990 ? _4994 : _4991;
    assign _4989 = _4518[1:1];
    assign _4999 = _4989 ? _4998 : _4995;
    assign _4988 = _4518[2:2];
    assign _5003 = _4988 ? _5002 : _4999;
    assign _4987 = _4518[3:3];
    assign _5007 = _4987 ? _5006 : _5003;
    assign _4986 = _4518[4:4];
    assign _5011 = _4986 ? _5010 : _5007;
    assign _5012 = _5011[15:0];
    assign _4647 = cfg_t3_shift[1:1];
    assign _5043 = _4647 ? _5042 : _5012;
    assign _7555 = _464[4:0];
    assign _7552 = _434 == _7045;
    assign _7550 = _428 & _432;
    assign _7553 = _7550 & _7552;
    assign _7554 = _7553 & _2056;
    assign _7556 = _7554 ? _7555 : cfg_t3_threshold;
    assign _216 = _7556;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_threshold <= _673;
        else
            cfg_t3_threshold <= _216;
    end
    assign _4521 = { gnd,
                     cfg_t3_threshold };
    assign _4519 = { gnd,
                     _4518 };
    assign _4976 = _4974[4:0];
    assign _4516 = { gnd,
                     _4513 };
    assign _4513 = _228[3:0];
    assign _4515 = _4513 == _1131;
    assign _4518 = _4515 ? _1596 : _4516;
    assign _4973 = { gnd,
                     _4518 };
    assign _4972 = { gnd,
                     t3_isr_count };
    assign _4974 = _4972 + _4973;
    assign _4975 = _2144 < _4974;
    assign _4978 = _4975 ? _1596 : _4976;
    assign _7571 = _4524 ? _1830 : _4978;
    assign _7568 = _4482 ? t3_isr_count : _1830;
    assign _7562 = _4609 == _510;
    assign _7564 = _7562 ? _1830 : t3_isr_count;
    assign _7565 = _4615 ? _7564 : t3_isr_count;
    assign _7560 = _4450 == _506;
    assign _7566 = _7560 ? _7565 : t3_isr_count;
    assign _7559 = _4450 == _508;
    assign _7569 = _7559 ? _7568 : _7566;
    assign _7558 = _4450 == _512;
    assign _7572 = _7558 ? _7571 : _7569;
    assign _7573 = _4528 ? _7572 : t3_isr_count;
    assign _7574 = _4445 ? t3_isr_count : _7573;
    assign _7575 = _4439 ? t3_isr_count : _7574;
    assign _7577 = _4433 ? _1830 : _7575;
    assign _217 = _7577;
    assign _218 = _217;
    always @(posedge _268) begin
        if (_266)
            t3_isr_count <= _1830;
        else
            t3_isr_count <= _218;
    end
    assign _4512 = { gnd,
                     t3_isr_count };
    assign _4520 = _4512 + _4519;
    assign _4522 = _4520 < _4521;
    assign _4523 = ~ _4522;
    assign _7583 = _464[5:0];
    assign _7580 = _434 == _7073;
    assign _7578 = _428 & _432;
    assign _7581 = _7578 & _7580;
    assign _7582 = _7581 & _2056;
    assign _7584 = _7582 ? _7583 : cfg_t3_shift;
    assign _219 = _7584;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_shift <= _1106;
        else
            cfg_t3_shift <= _219;
    end
    assign _4507 = cfg_t3_shift[3:3];
    assign _4506 = _4450 == _512;
    assign _4508 = _4506 & _4507;
    assign _4524 = _4508 & _4523;
    assign _7596 = _4524 ? _607 : _5043;
    assign _4482 = _228[8:8];
    assign _7593 = _4482 ? t3_isr : _607;
    assign _7588 = _4609 == _510;
    assign _7589 = _7588 ? _7473 : t3_isr;
    assign _7590 = _4615 ? _7589 : t3_isr;
    assign _7587 = _4450 == _506;
    assign _7591 = _7587 ? _7590 : t3_isr;
    assign _7586 = _4450 == _508;
    assign _7594 = _7586 ? _7593 : _7591;
    assign _7585 = _4450 == _512;
    assign _7597 = _7585 ? _7596 : _7594;
    assign _7598 = _4528 ? _7597 : t3_isr;
    assign _7599 = _4445 ? t3_isr : _7598;
    assign _7600 = _4439 ? t3_isr : _7599;
    assign _7602 = _4433 ? _607 : _7600;
    assign _220 = _7602;
    assign _221 = _220;
    always @(posedge _268) begin
        if (_266)
            t3_isr <= _607;
        else
            t3_isr <= _221;
    end
    assign _7463 = { _283,
                     _1370 };
    always @* begin
        case (_4612)
        0:
            _7473 <= t3_x;
        1:
            _7473 <= t3_y;
        2:
            _7473 <= _7463;
        3:
            _7473 <= t3_isr;
        4:
            _7473 <= t3_osr;
        5:
            _7473 <= _607;
        default:
            _7473 <= _7472;
        endcase
    end
    assign _7641 = _4609 == _514;
    assign _7642 = _7641 ? _7473 : t3_y;
    assign _4612 = _228[5:3];
    assign _4614 = _4612 < _502;
    assign _4609 = _228[8:6];
    assign _4611 = _4609 < _502;
    assign _4615 = _4611 & _4614;
    assign _7643 = _4615 ? _7642 : t3_y;
    assign _7636 = _228[4:0];
    assign _7637 = { _887,
                     _7636 };
    assign _4534 = _228[8:7];
    assign _7634 = _4534 == _354;
    assign _7638 = _7634 ? _7637 : t3_y;
    assign _7630 = _7618 ? _7629 : t3_y;
    assign _7631 = _7617 ? _7630 : t3_y;
    assign _7609 = _4450 == _502;
    assign _7632 = _7609 ? _7631 : t3_y;
    assign _7607 = _4450 == _504;
    assign _7639 = _7607 ? _7638 : _7632;
    assign _7606 = _4450 == _506;
    assign _7644 = _7606 ? _7643 : _7639;
    assign _7605 = _4450 == _510;
    assign _7649 = _7605 ? _7648 : _7644;
    assign _7604 = _4450 == _516;
    assign _7656 = _7604 ? _7655 : _7649;
    assign _7657 = _4528 ? _7656 : t3_y;
    assign _7658 = _4445 ? t3_y : _7657;
    assign _7659 = _4439 ? t3_y : _7658;
    assign _7661 = _4433 ? _607 : _7659;
    assign _222 = _7661;
    assign _223 = _222;
    always @(posedge _268) begin
        if (_266)
            t3_y <= _607;
        else
            t3_y <= _223;
    end
    assign _7622 = _7618 ? t3_y : t3_x;
    assign _7625 = _7622 ^ _7624;
    assign _7620 = _7610 - _514;
    assign _7621 = _7620[1:0];
    always @* begin
        case (_7621)
        0:
            _7629 <= _7625;
        1:
            _7629 <= _7626;
        2:
            _7629 <= _7627;
        default:
            _7629 <= _7628;
        endcase
    end
    assign _7618 = _228[5:5];
    assign _7667 = _7618 ? t3_x : _7629;
    assign _7615 = _508 < _7610;
    assign _7616 = ~ _7615;
    assign _7610 = _228[8:6];
    assign _7612 = _7610 < _514;
    assign _7613 = ~ _7612;
    assign _7617 = _7613 & _7616;
    assign _7668 = _7617 ? _7667 : t3_x;
    assign _7666 = _4450 == _502;
    assign _7669 = _7666 ? _7668 : t3_x;
    assign _7665 = _4450 == _504;
    assign _7673 = _7665 ? _7672 : _7669;
    assign _7664 = _4450 == _506;
    assign _7678 = _7664 ? _7677 : _7673;
    assign _7663 = _4450 == _510;
    assign _7682 = _7663 ? _7681 : _7678;
    assign _7662 = _4450 == _516;
    assign _7688 = _7662 ? _7687 : _7682;
    assign _7689 = _4528 ? _7688 : t3_x;
    assign _7690 = _4445 ? t3_x : _7689;
    assign _7691 = _4439 ? t3_x : _7690;
    assign _7693 = _4433 ? _607 : _7691;
    assign _224 = _7693;
    assign _225 = _224;
    always @(posedge _268) begin
        if (_266)
            t3_x <= _607;
        else
            t3_x <= _225;
    end
    assign _7697 = t3_x == _607;
    assign _7698 = ~ _7697;
    assign _7699 = ~ _7698;
    assign _7650 = _228[8:6];
    always @* begin
        case (_7650)
        0:
            _7708 <= vdd;
        1:
            _7708 <= _7699;
        2:
            _7708 <= _7698;
        3:
            _7708 <= _7703;
        4:
            _7708 <= _7702;
        5:
            _7708 <= _7705;
        6:
            _7708 <= _7706;
        default:
            _7708 <= _7707;
        endcase
    end
    assign _7695 = _4450 == _516;
    assign _7709 = _7695 & _7708;
    assign _7715 = _7709 | _7714;
    assign _7723 = _7715 ? _7722 : _7717;
    always @(posedge _268) begin
        if (_266)
            t3_pc <= _283;
        else
            t3_pc <= _227;
    end
    assign _7724 = _4528 ? _7723 : t3_pc;
    assign _7725 = _4445 ? t3_pc : _7724;
    assign _7726 = _4439 ? t3_pc : _7725;
    assign _7727 = _4433 ? cfg_t3_start : _7726;
    assign _226 = _7727;
    assign _227 = _226;
    assign _7729 = _4427 ? _5988 : _227;
    assign _7728 = ~ _4427;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram3
        ( .A_CLK(_268),
          .A_MEN(vdd),
          .A_WEN(_4427),
          .A_REN(_7728),
          .A_ADDR(_7729),
          .A_DIN(_464),
          .A_DLY(vdd),
          .A_BM(_8476),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_283),
          .A_BIST_DIN(_607),
          .A_BIST_BM(_607),
          .A_DOUT(_7735[15:0]) );
    assign _228 = _7735;
    assign _4450 = _228[15:13];
    assign _4452 = _4450 == _514;
    assign _4466 = _4452 & _4465;
    assign _4479 = _4466 & _4478;
    assign _4487 = _4479 | _4486;
    assign _4493 = _4487 | _4492;
    assign _4504 = _4493 | _4503;
    assign _4526 = _4504 | _4525;
    assign _4527 = ~ _4526;
    assign _4448 = t3_delay_left == _1131;
    assign _4446 = _4432 & _4438;
    assign _4449 = _4446 & _4448;
    assign _4528 = _4449 & _4527;
    assign _7748 = _4528 ? _7747 : t3_delay_left;
    assign _7751 = _4445 ? _7750 : _7748;
    assign _7752 = _4439 ? t3_delay_left : _7751;
    assign _7754 = _4433 ? _1131 : _7752;
    assign _229 = _7754;
    assign _230 = _229;
    always @(posedge _268) begin
        if (_266)
            t3_delay_left <= _1131;
        else
            t3_delay_left <= _230;
    end
    assign _4444 = t3_delay_left == _1131;
    assign _4445 = ~ _4444;
    assign _8327 = _4445 ? _63 : _8326;
    assign _7767 = cfg_t3_clkdiv - _1476;
    assign _2056 = cfg_pair == _1489;
    assign _7757 = _434 == _7245;
    assign _7755 = _428 & _432;
    assign _7758 = _7755 & _7757;
    assign _7759 = _7758 & _2056;
    assign _7760 = _7759 ? _464 : cfg_t3_clkdiv;
    assign _231 = _7760;
    always @(posedge _268) begin
        if (_266)
            cfg_t3_clkdiv <= _607;
        else
            cfg_t3_clkdiv <= _231;
    end
    assign _7765 = cfg_t3_clkdiv == _607;
    assign _7769 = _7765 ? _607 : _7767;
    assign _7763 = t3_div_count - _1476;
    assign _7770 = _4438 ? _7769 : _7763;
    assign _7761 = ~ _4432;
    assign _7772 = _7761 ? _607 : _7770;
    assign _232 = _7772;
    always @(posedge _268) begin
        if (_266)
            t3_div_count <= _607;
        else
            t3_div_count <= _232;
    end
    assign _4438 = t3_div_count == _607;
    assign _4439 = ~ _4438;
    assign _8328 = _4439 ? _63 : _8327;
    assign _4426 = ~ _4424;
    assign _4425 = _1201[3:3];
    assign _4427 = _4425 & _4426;
    always @(posedge _268) begin
        if (_266)
            t3_loaded <= _1171;
        else
            t3_loaded <= _4427;
    end
    assign _4431 = ~ t3_loaded;
    assign _4424 = cfg_ctrl[4:4];
    assign _4432 = _4424 & _4431;
    assign _4433 = ~ _4432;
    assign _8329 = _4433 ? _63 : _8328;
    assign _233 = _8329;
    assign _234 = _233;
    always @(posedge _268) begin
        if (_266)
            pin_out <= _284;
        else
            pin_out <= _234;
    end
    assign _1252 = pin_out[7:7];
    assign _1248 = ~ cfg_sync_bypass;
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
    assign _1249 = pins_sync2 & _1248;
    assign _8334 = _464[7:0];
    assign _8331 = 7'b1001110;
    assign _8332 = _434 == _8331;
    assign _8330 = _428 & _432;
    assign _8333 = _8330 & _8332;
    assign _8335 = _8333 ? _8334 : cfg_sync_bypass;
    assign _235 = _8335;
    always @(posedge _268) begin
        if (_266)
            cfg_sync_bypass <= _283;
        else
            cfg_sync_bypass <= _235;
    end
    assign _237 = uio_in;
    assign _1242 = _237 & cfg_sync_bypass;
    assign _1250 = _1242 | _1249;
    assign _1251 = _1250[7:7];
    assign _8337 = 7'b1000111;
    assign _8338 = _434 == _8337;
    assign _8336 = _428 & _432;
    assign _8339 = _8336 & _8338;
    assign _8340 = _8339 ? _464 : cfg_pin_modes;
    assign _238 = _8340;
    always @(posedge _268) begin
        if (_266)
            cfg_pin_modes <= _607;
        else
            cfg_pin_modes <= _238;
    end
    assign _1241 = cfg_pin_modes[15:14];
    always @* begin
        case (_1241)
        0:
            _1254 <= _1251;
        1:
            _1254 <= _1252;
        2:
            _1254 <= _1253;
        default:
            _1254 <= _1251;
        endcase
    end
    assign _1290 = { _1254,
                     _1259,
                     _1264,
                     _1269,
                     _1274,
                     _1279,
                     _1284,
                     _1289 };
    assign _1291 = _1290[7:7];
    assign _1239 = _1234 == _504;
    assign _1240 = _1231 & _1239;
    assign _1295 = _1240 ? smp_strobe : _1291;
    assign _8342 = 7'b1100111;
    assign _8343 = _434 == _8342;
    assign _8341 = _428 & _432;
    assign _8344 = _8341 & _8343;
    assign _8345 = _8344 ? _464 : cfg_smp_pre;
    assign _239 = _8345;
    always @(posedge _268) begin
        if (_266)
            cfg_smp_pre <= _607;
        else
            cfg_smp_pre <= _239;
    end
    assign _1233 = cfg_smp_pre[12:10];
    assign _1232 = cfg_smp_ctrl[3:1];
    assign _1234 = _1232 + _1233;
    assign _1236 = _1234 == _502;
    assign _8350 = _464[8:0];
    assign _8347 = 7'b1101100;
    assign _8348 = _434 == _8347;
    assign _8346 = _428 & _432;
    assign _8349 = _8346 & _8348;
    assign _8351 = _8349 ? _8350 : cfg_smp_ctrl;
    assign _240 = _8351;
    always @(posedge _268) begin
        if (_266)
            cfg_smp_ctrl <= _478;
        else
            cfg_smp_ctrl <= _240;
    end
    assign _1231 = cfg_smp_ctrl[0:0];
    assign _1237 = _1231 & _1236;
    assign _1299 = _1237 ? smp_data : _1295;
    assign _1370 = { _1299,
                     _1309,
                     _1319,
                     _1329,
                     _1339,
                     _1349,
                     _1359,
                     _1369 };
    assign _2222 = { _283,
                     _1370 };
    always @* begin
        case (_1529)
        0:
            _2235 <= t0_x;
        1:
            _2235 <= t0_y;
        2:
            _2235 <= _2222;
        3:
            _2235 <= t0_isr;
        4:
            _2235 <= t0_osr;
        5:
            _2235 <= _607;
        default:
            _2235 <= _2234;
        endcase
    end
    assign _8387 = _1526 == _514;
    assign _8388 = _8387 ? _2235 : t0_y;
    assign _1529 = _247[5:3];
    assign _1531 = _1529 < _502;
    assign _1526 = _247[8:6];
    assign _1528 = _1526 < _502;
    assign _1532 = _1528 & _1531;
    assign _8389 = _1532 ? _8388 : t0_y;
    assign _2362 = _247[4:0];
    assign _2363 = { _887,
                     _2362 };
    assign _1451 = _247[8:7];
    assign _8383 = _1451 == _354;
    assign _8384 = _8383 ? _2363 : t0_y;
    assign _8379 = _8367 ? _8378 : t0_y;
    assign _8380 = _8366 ? _8379 : t0_y;
    assign _8358 = _1227 == _502;
    assign _8381 = _8358 ? _8380 : t0_y;
    assign _8356 = _1227 == _504;
    assign _8385 = _8356 ? _8384 : _8381;
    assign _8355 = _1227 == _506;
    assign _8390 = _8355 ? _8389 : _8385;
    assign _8354 = _1227 == _510;
    assign _8395 = _8354 ? _8394 : _8390;
    assign _8353 = _1227 == _516;
    assign _8402 = _8353 ? _8401 : _8395;
    assign _8403 = _1445 ? _8402 : t0_y;
    assign _8404 = _1222 ? t0_y : _8403;
    assign _8405 = _1216 ? t0_y : _8404;
    assign _8407 = _1210 ? _607 : _8405;
    assign _241 = _8407;
    assign _242 = _241;
    always @(posedge _268) begin
        if (_266)
            t0_y <= _607;
        else
            t0_y <= _242;
    end
    assign _8371 = _8367 ? t0_y : t0_x;
    assign _8374 = _8371 ^ _8373;
    assign _8369 = _8359 - _514;
    assign _8370 = _8369[1:0];
    always @* begin
        case (_8370)
        0:
            _8378 <= _8374;
        1:
            _8378 <= _8375;
        2:
            _8378 <= _8376;
        default:
            _8378 <= _8377;
        endcase
    end
    assign _8367 = _247[5:5];
    assign _8413 = _8367 ? t0_x : _8378;
    assign _8364 = _508 < _8359;
    assign _8365 = ~ _8364;
    assign _8359 = _247[8:6];
    assign _8361 = _8359 < _514;
    assign _8362 = ~ _8361;
    assign _8366 = _8362 & _8365;
    assign _8414 = _8366 ? _8413 : t0_x;
    assign _8412 = _1227 == _502;
    assign _8415 = _8412 ? _8414 : t0_x;
    assign _8411 = _1227 == _504;
    assign _8419 = _8411 ? _8418 : _8415;
    assign _8410 = _1227 == _506;
    assign _8424 = _8410 ? _8423 : _8419;
    assign _8409 = _1227 == _510;
    assign _8428 = _8409 ? _8427 : _8424;
    assign _8408 = _1227 == _516;
    assign _8434 = _8408 ? _8433 : _8428;
    assign _8435 = _1445 ? _8434 : t0_x;
    assign _8436 = _1222 ? t0_x : _8435;
    assign _8437 = _1216 ? t0_x : _8436;
    assign _8439 = _1210 ? _607 : _8437;
    assign _243 = _8439;
    assign _244 = _243;
    always @(posedge _268) begin
        if (_266)
            t0_x <= _607;
        else
            t0_x <= _244;
    end
    assign _8443 = t0_x == _607;
    assign _8444 = ~ _8443;
    assign _8445 = ~ _8444;
    assign _8396 = _247[8:6];
    always @* begin
        case (_8396)
        0:
            _8454 <= vdd;
        1:
            _8454 <= _8445;
        2:
            _8454 <= _8444;
        3:
            _8454 <= _8449;
        4:
            _8454 <= _8448;
        5:
            _8454 <= _8451;
        6:
            _8454 <= _8452;
        default:
            _8454 <= _8453;
        endcase
    end
    assign _8441 = _1227 == _516;
    assign _8455 = _8441 & _8454;
    assign _8461 = _8455 | _8460;
    assign _8469 = _8461 ? _8468 : _8463;
    always @(posedge _268) begin
        if (_266)
            t0_pc <= _283;
        else
            t0_pc <= _246;
    end
    assign _8470 = _1445 ? _8469 : t0_pc;
    assign _8471 = _1222 ? t0_pc : _8470;
    assign _8472 = _1216 ? t0_pc : _8471;
    assign _8473 = _1210 ? cfg_t0_start : _8472;
    assign _245 = _8473;
    assign _246 = _245;
    assign _8475 = _1204 ? _5988 : _246;
    assign _8474 = ~ _1204;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram0
        ( .A_CLK(_268),
          .A_MEN(vdd),
          .A_WEN(_1204),
          .A_REN(_8474),
          .A_ADDR(_8475),
          .A_DIN(_464),
          .A_DLY(vdd),
          .A_BM(_8476),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_283),
          .A_BIST_DIN(_607),
          .A_BIST_BM(_607),
          .A_DOUT(_8481[15:0]) );
    assign _247 = _8481;
    assign _1227 = _247[15:13];
    assign _1229 = _1227 == _514;
    assign _1383 = _1229 & _1382;
    assign _1396 = _1383 & _1395;
    assign _1404 = _1396 | _1403;
    assign _1410 = _1404 | _1409;
    assign _1421 = _1410 | _1420;
    assign _1443 = _1421 | _1442;
    assign _1444 = ~ _1443;
    assign _1445 = _1226 & _1444;
    assign _8492 = _1445 ? _8491 : t0_delay_left;
    assign _1221 = t0_delay_left == _1131;
    assign _1222 = ~ _1221;
    assign _8495 = _1222 ? _8494 : _8492;
    assign _1216 = ~ _1215;
    assign _8496 = _1216 ? t0_delay_left : _8495;
    assign _1210 = ~ _1209;
    assign _8498 = _1210 ? _1131 : _8496;
    assign _248 = _8498;
    assign _249 = _248;
    always @(posedge _268) begin
        if (_266)
            t0_delay_left <= _1131;
        else
            t0_delay_left <= _249;
    end
    assign _1225 = t0_delay_left == _1131;
    assign _8517 = cfg_t0_clkdiv - _1476;
    assign _8503 = _464[0:0];
    assign _8500 = 7'b1100000;
    assign _8501 = _434 == _8500;
    assign _8499 = _428 & _432;
    assign _8502 = _8499 & _8501;
    assign _8504 = _8502 ? _8503 : cfg_pair;
    assign _250 = _8504;
    always @(posedge _268) begin
        if (_266)
            cfg_pair <= _1171;
        else
            cfg_pair <= _250;
    end
    assign _1189 = cfg_pair == _1171;
    assign _8507 = _434 == _6014;
    assign _8505 = _428 & _432;
    assign _8508 = _8505 & _8507;
    assign _8509 = _8508 & _1189;
    assign _8510 = _8509 ? _464 : cfg_t0_clkdiv;
    assign _251 = _8510;
    always @(posedge _268) begin
        if (_266)
            cfg_t0_clkdiv <= _607;
        else
            cfg_t0_clkdiv <= _251;
    end
    assign _8515 = cfg_t0_clkdiv == _607;
    assign _8519 = _8515 ? _607 : _8517;
    assign _8513 = t0_div_count - _1476;
    assign _8520 = _1215 ? _8519 : _8513;
    assign _8511 = ~ _1209;
    assign _8522 = _8511 ? _607 : _8520;
    assign _252 = _8522;
    always @(posedge _268) begin
        if (_266)
            t0_div_count <= _607;
        else
            t0_div_count <= _252;
    end
    assign _1215 = t0_div_count == _607;
    assign _1203 = ~ _1193;
    assign _835 = 8'b00110000;
    assign _8527 = _464[7:0];
    assign _8524 = 7'b1010000;
    assign _8525 = _434 == _8524;
    assign _8523 = _428 & _432;
    assign _8526 = _8523 & _8525;
    assign _8528 = _8526 ? _8527 : cfg_load;
    assign _253 = _8528;
    always @(posedge _268) begin
        if (_266)
            cfg_load <= _835;
        else
            cfg_load <= _253;
    end
    assign _1200 = cfg_load[7:4];
    assign _1195 = 7'b1000000;
    assign _1196 = _434 < _1195;
    assign _1194 = _428 & _432;
    assign _1197 = _1194 & _1196;
    assign _1198 = { _1197,
                     _1197 };
    assign _1199 = { _1198,
                     _1198 };
    assign _1201 = _1199 & _1200;
    assign _1202 = _1201[0:0];
    assign _1204 = _1202 & _1203;
    always @(posedge _268) begin
        if (_266)
            t0_loaded <= _1171;
        else
            t0_loaded <= _1204;
    end
    assign _1208 = ~ t0_loaded;
    assign _1193 = cfg_ctrl[0:0];
    assign _1209 = _1193 & _1208;
    assign _1223 = _1209 & _1215;
    assign _1226 = _1223 & _1225;
    assign _8531 = _1226 & _8530;
    assign _8533 = _8531 & _8532;
    assign _8535 = _8533 & _8534;
    assign _8537 = _8535 | _8536;
    assign _254 = _8537;
    assign _703 = _254 & _702;
    assign _8539 = { _8568,
                     _703 };
    assign _8540 = t0_rx_level + _8539;
    assign _8543 = _8540 - _8542;
    assign _255 = _8543;
    always @(posedge _268) begin
        if (_266)
            t0_rx_level <= _516;
        else
            t0_rx_level <= _255;
    end
    assign _7277 = t0_rx_level == _516;
    always @* begin
        case (_2099)
        0:
            _8560 <= _7277;
        1:
            _8560 <= _6394;
        2:
            _8560 <= _6056;
        default:
            _8560 <= _5120;
        endcase
    end
    assign _8561 = ~ _8560;
    assign _2099 = cfg_buf_ctrl[3:2];
    assign _8556 = _2099 == _8568;
    assign _8548 = _464[4:0];
    assign _8546 = _434 == _1195;
    assign _8544 = _428 & _432;
    assign _8547 = _8544 & _8546;
    assign _8549 = _8547 ? _8548 : cfg_ctrl;
    assign _256 = _8549;
    always @(posedge _268) begin
        if (_266)
            cfg_ctrl <= _1830;
        else
            cfg_ctrl <= _256;
    end
    assign _6872 = cfg_ctrl[2:2];
    assign _8557 = _6872 & _8556;
    assign _8558 = ~ _8557;
    assign _8552 = buf_ptr == cfg_buf_end;
    assign _8553 = ~ _8552;
    assign _8551 = _1042 == _354;
    assign _8554 = _8551 & _8553;
    assign _8559 = _8554 & _8558;
    assign _8562 = _8559 & _8561;
    assign _257 = _8562;
    assign _8563 = _257 | _7336;
    assign _8571 = _8563 | _8570;
    assign _258 = _8571;
    always @(posedge _268) begin
        if (_266)
            buf_wrote <= _1171;
        else
            buf_wrote <= _258;
    end
    assign _8586 = ~ buf_wrote;
    assign _8576 = _464[9:0];
    assign _8573 = 7'b1101010;
    assign _8574 = _434 == _8573;
    assign _8572 = _428 & _432;
    assign _8575 = _8572 & _8574;
    assign _8577 = _8575 ? _8576 : cfg_buf_end;
    assign _259 = _8577;
    always @(posedge _268) begin
        if (_266)
            cfg_buf_end <= _1063;
        else
            cfg_buf_end <= _259;
    end
    assign _8580 = buf_ptr == cfg_buf_end;
    assign _8581 = ~ _8580;
    assign _8579 = _1042 == _351;
    assign _8582 = _8579 & _8581;
    assign _8587 = _8582 & _8586;
    assign _8592 = _8587 & _8591;
    assign _8595 = _8592 & _8594;
    assign _260 = _8595;
    assign _8600 = _260 | _257;
    assign _8601 = _8600 | _7336;
    assign _8602 = _8601 | _8570;
    assign _8604 = _8602 | _8603;
    assign _8607 = _8604 ? _8606 : buf_ptr;
    assign _8597 = 7'b1101001;
    assign _8598 = _434 == _8597;
    assign _8596 = _428 & _432;
    assign _8599 = _8596 & _8598;
    assign _8609 = _8599 ? _8608 : _8607;
    assign _261 = _8609;
    always @(posedge _268) begin
        if (_266)
            buf_ptr <= _1063;
        else
            buf_ptr <= _261;
    end
    assign _1051 = buf_ptr == cfg_buf_end;
    assign _464 = _463[15:0];
    assign _8628 = _464[3:0];
    assign _8625 = 7'b1101000;
    assign _434 = host_cmd[6:0];
    assign _8626 = _434 == _8625;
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
    assign _8610 = _463[22:0];
    assign _8611 = _422 ? _8610 : host_shift_in;
    assign _8612 = host_cs_n_s2 ? host_shift_in : _8611;
    assign _262 = _8612;
    always @(posedge _268) begin
        if (_266)
            host_shift_in <= _456;
        else
            host_shift_in <= _262;
    end
    assign _463 = { host_shift_in,
                    host_mosi_s2 };
    assign _611 = _463[7:0];
    assign _610 = host_bit_count == _5239;
    assign _8613 = _610 ? _611 : host_cmd;
    assign _8614 = _422 ? _8613 : host_cmd;
    assign _8615 = host_cs_n_s2 ? host_cmd : _8614;
    assign _263 = _8615;
    always @(posedge _268) begin
        if (_266)
            host_cmd <= _283;
        else
            host_cmd <= _263;
    end
    assign _432 = host_cmd[7:7];
    assign _426 = 5'b10111;
    assign _8619 = host_bit_count + _1752;
    assign _8616 = 5'b11000;
    assign _8617 = host_bit_count < _8616;
    assign _8620 = _8617 ? _8619 : host_bit_count;
    assign _8621 = _422 ? _8620 : host_bit_count;
    assign _8623 = host_cs_n_s2 ? _1830 : _8621;
    assign _264 = _8623;
    always @(posedge _268) begin
        if (_266)
            host_bit_count <= _1830;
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
            host_sck_prev <= _1171;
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
    assign _8624 = _428 & _432;
    assign _8627 = _8624 & _8626;
    assign _8629 = _8627 ? _8628 : cfg_buf_ctrl;
    assign _271 = _8629;
    always @(posedge _268) begin
        if (_266)
            cfg_buf_ctrl <= _1131;
        else
            cfg_buf_ctrl <= _271;
    end
    assign _1042 = cfg_buf_ctrl[1:0];
    assign _1044 = _1042 == _1452;
    assign _1052 = _1044 & _1051;
    assign _8643 = { _1052,
                     _8631,
                     _8634,
                     _8635,
                     _8637,
                     _8640,
                     _8641,
                     _8642 };
    assign uo_out = _8643;
    assign uio_out = _401;
    assign uio_oe = _360;

endmodule
