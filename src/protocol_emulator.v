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

    wire _359;
    wire _360;
    wire [1:0] _357;
    wire [1:0] _356;
    wire _358;
    wire _361;
    wire [1:0] _354;
    wire [1:0] _353;
    wire _355;
    wire _362;
    wire _349;
    wire _350;
    wire [1:0] _346;
    wire _348;
    wire _351;
    wire [1:0] _343;
    wire _345;
    wire _352;
    wire _339;
    wire _340;
    wire [1:0] _336;
    wire _338;
    wire _341;
    wire [1:0] _333;
    wire _335;
    wire _342;
    wire _329;
    wire _330;
    wire [1:0] _326;
    wire _328;
    wire _331;
    wire [1:0] _323;
    wire _325;
    wire _332;
    wire _319;
    wire _320;
    wire [1:0] _316;
    wire _318;
    wire _321;
    wire [1:0] _313;
    wire _315;
    wire _322;
    wire _309;
    wire _310;
    wire [1:0] _306;
    wire _308;
    wire _311;
    wire [1:0] _303;
    wire _305;
    wire _312;
    wire _299;
    wire _300;
    wire [1:0] _296;
    wire _298;
    wire _301;
    wire [1:0] _293;
    wire _295;
    wire _302;
    wire _289;
    wire _290;
    wire [1:0] _283;
    wire _285;
    wire _291;
    wire [1:0] _280;
    wire _282;
    wire _292;
    wire [7:0] _363;
    wire _402;
    wire [1:0] _399;
    wire _401;
    wire _403;
    wire _397;
    wire [1:0] _394;
    wire _396;
    wire _398;
    wire _392;
    wire [1:0] _389;
    wire _391;
    wire _393;
    wire _387;
    wire [1:0] _384;
    wire _386;
    wire _388;
    wire _382;
    wire [1:0] _379;
    wire _381;
    wire _383;
    wire _377;
    wire [1:0] _374;
    wire _376;
    wire _378;
    wire _372;
    wire [1:0] _369;
    wire _371;
    wire _373;
    wire _367;
    wire [1:0] _364;
    wire _366;
    wire _368;
    wire [7:0] _404;
    wire [15:0] _632;
    wire _1196;
    wire [14:0] _1195;
    wire [15:0] _1197;
    wire [15:0] _1191;
    wire [15:0] _1184;
    wire [15:0] _1177;
    wire [15:0] _1170;
    wire [7:0] _287;
    wire [7:0] _286;
    wire _555;
    wire _556;
    wire _557;
    wire _560;
    wire [1:0] _561;
    wire [3:0] _562;
    wire [7:0] _563;
    wire [7:0] _564;
    wire [7:0] _565;
    wire [7:0] _544;
    wire [7:0] _566;
    wire [8:0] _535;
    wire _536;
    wire _537;
    wire _531;
    wire [7:0] _517;
    wire _518;
    wire _519;
    wire _532;
    wire _538;
    wire [1:0] _539;
    wire [3:0] _540;
    wire [7:0] _541;
    wire [7:0] _542;
    wire [7:0] _543;
    wire [7:0] _567;
    wire [7:0] _3;
    reg [7:0] inj_pads;
    wire _1157;
    wire _1158;
    wire [1:0] _1159;
    wire _582;
    wire _575;
    wire _583;
    wire _4;
    reg inj_fired;
    wire _579;
    wire [2:0] _1160;
    wire _584;
    wire _590;
    wire _5;
    reg inj_also;
    wire _591;
    wire _599;
    wire _6;
    reg inj_overlap;
    wire _598;
    wire [3:0] _1161;
    wire [7:0] _585;
    wire _587;
    wire _588;
    wire _589;
    wire _511;
    wire [2:0] _503;
    wire _504;
    wire [2:0] _501;
    wire _502;
    wire [2:0] _499;
    wire _500;
    wire [2:0] _497;
    wire _498;
    wire [2:0] _495;
    wire _496;
    wire [2:0] _493;
    wire _494;
    wire [2:0] _491;
    wire _492;
    wire [2:0] _489;
    wire [2:0] _488;
    wire _490;
    wire [7:0] _505;
    wire [7:0] _506;
    wire _508;
    wire _509;
    wire _510;
    wire [1:0] _484;
    reg _512;
    wire _464;
    wire _429;
    wire _420;
    wire _421;
    wire [8:0] _552;
    wire [8:0] _553;
    wire [8:0] _550;
    wire _600;
    wire _601;
    wire [8:0] _603;
    wire [8:0] _7;
    reg [8:0] inj_elapsed;
    wire _551;
    wire [8:0] _554;
    wire _559;
    wire _580;
    wire _545;
    wire [7:0] _533;
    wire [8:0] _534;
    wire [6:0] _521;
    wire _522;
    wire _520;
    wire _523;
    wire [15:0] _527;
    wire [7:0] _528;
    wire [8:0] _529;
    wire [8:0] _558;
    wire _605;
    wire _8;
    reg inj_nil;
    wire _426;
    wire _415;
    wire _416;
    wire _427;
    wire _606;
    wire _607;
    wire _9;
    reg inj_after;
    wire _428;
    wire _546;
    wire _581;
    wire _608;
    wire _609;
    wire _610;
    wire _10;
    reg inj_armed;
    wire _422;
    wire _430;
    wire _465;
    wire _513;
    wire _611;
    wire _11;
    reg inj_seen;
    wire [6:0] _514;
    wire [7:0] _515;
    wire [7:0] _570;
    wire _572;
    wire _573;
    wire [6:0] _467;
    wire _468;
    wire _466;
    wire _469;
    wire [15:0] _483;
    wire _568;
    wire _462;
    wire _459;
    wire _463;
    wire _569;
    wire _574;
    wire [7:0] _612;
    wire [7:0] _12;
    reg [7:0] inj_remaining;
    wire [7:0] _516;
    wire [11:0] _1162;
    wire [3:0] _1156;
    wire [15:0] _1163;
    wire [1:0] _1154;
    wire [13:0] _1147;
    wire [15:0] _1155;
    wire [15:0] _1146;
    wire [15:0] _1141;
    wire [15:0] _1137;
    wire [5:0] _1131;
    wire [15:0] _1132;
    wire [15:0] _1130;
    wire [11:0] _1127;
    wire [15:0] _1128;
    wire _615;
    wire _613;
    wire _616;
    wire [15:0] _617;
    wire [15:0] _13;
    reg [15:0] cfg_inj_time;
    wire _620;
    wire _618;
    wire _621;
    wire [15:0] _622;
    wire [15:0] _14;
    reg [15:0] cfg_inj_ctrl;
    wire [15:0] _1123;
    wire [15:0] _1116;
    wire [15:0] _1109;
    wire [15:0] _1102;
    wire [14:0] _1094;
    wire [15:0] _1095;
    wire [9:0] _1088;
    wire [15:0] _1092;
    wire [15:0] _1087;
    wire [15:0] _1093;
    wire [1:0] _1081;
    wire [15:0] _1082;
    wire [15:0] _1062;
    wire [15:0] _1054;
    wire [15:0] _1049;
    wire [15:0] _1055;
    wire [15:0] _1044;
    wire _1032;
    wire [15:0] _1036;
    wire _1024;
    wire [15:0] _1028;
    wire [15:0] _1037;
    wire _981;
    wire _982;
    wire [15:0] _1019;
    wire _938;
    wire _939;
    wire [15:0] _976;
    wire [15:0] _1020;
    wire [15:0] _933;
    wire [15:0] _927;
    wire [15:0] _922;
    wire [15:0] _928;
    wire [10:0] _912;
    wire [15:0] _916;
    wire [15:0] _911;
    wire [15:0] _917;
    wire [12:0] _901;
    wire [15:0] _905;
    wire [15:0] _900;
    wire [15:0] _906;
    wire [15:0] _894;
    wire [15:0] _889;
    wire [15:0] _895;
    wire [15:0] _883;
    wire [15:0] _878;
    wire [15:0] _884;
    wire [15:0] _872;
    wire [15:0] _867;
    wire [15:0] _873;
    wire [15:0] _862;
    wire [15:0] _856;
    wire [15:0] _851;
    wire [15:0] _857;
    wire [15:0] _846;
    wire [15:0] _841;
    wire [15:0] _833;
    wire [15:0] _828;
    wire [15:0] _834;
    wire [15:0] _823;
    wire _811;
    wire [15:0] _815;
    wire _803;
    wire [15:0] _807;
    wire [15:0] _816;
    wire _760;
    wire _761;
    wire [15:0] _798;
    wire _717;
    wire _718;
    wire [15:0] _755;
    wire [15:0] _799;
    wire [15:0] _711;
    wire [15:0] _706;
    wire [15:0] _712;
    wire [15:0] _700;
    wire [15:0] _695;
    wire [15:0] _701;
    wire [15:0] _689;
    wire [15:0] _684;
    wire [15:0] _690;
    wire [15:0] _678;
    wire [15:0] _673;
    wire [15:0] _679;
    wire [15:0] _667;
    wire [15:0] _662;
    wire [15:0] _668;
    wire [15:0] _656;
    wire [15:0] _651;
    wire [15:0] _657;
    wire [15:0] _643;
    reg [15:0] _1192;
    wire [15:0] _1193;
    wire [15:0] _1194;
    wire [4:0] _627;
    wire _628;
    wire _629;
    wire _625;
    wire _623;
    wire _624;
    wire _626;
    wire _630;
    wire [15:0] _1198;
    wire [15:0] _1199;
    wire [15:0] _15;
    reg [15:0] host_miso_shift;
    wire _8667;
    wire _8666;
    wire _8664;
    wire _8665;
    wire _8662;
    wire _8660;
    wire _8658;
    wire _8659;
    wire _8656;
    wire [9:0] _8633;
    wire [9:0] _8630;
    wire [9:0] _8631;
    wire [6:0] _1206;
    wire _1207;
    wire _1203;
    wire _1204;
    wire _1205;
    wire _1208;
    wire _16;
    wire _8628;
    reg _8618;
    wire _8619;
    wire _8614;
    wire _8615;
    wire _8616;
    wire [1:0] _8593;
    wire _8594;
    wire _8591;
    wire _8589;
    wire _8592;
    wire _8595;
    wire [2:0] _8567;
    wire _727;
    wire _8561;
    wire _8559;
    wire _8557;
    wire _8555;
    wire [3:0] _8518;
    wire [3:0] _8519;
    wire [1:0] _8513;
    wire [3:0] _8514;
    wire [3:0] _8510;
    wire [3:0] _8509;
    wire _8508;
    wire [3:0] _8511;
    wire _8507;
    wire [3:0] _8515;
    wire [3:0] _8516;
    wire _1467;
    wire _726;
    wire _1432;
    wire _1431;
    wire _1433;
    wire _1434;
    wire _1423;
    wire _1425;
    wire _1428;
    wire _1420;
    wire _1407;
    wire [15:0] _8501;
    wire [5:0] _8491;
    wire [7:0] _1216;
    wire [6:0] _1210;
    wire _1211;
    wire _1209;
    wire _1212;
    wire _1215;
    wire [7:0] _1217;
    wire [7:0] _17;
    reg [7:0] cfg_t0_start;
    wire [1:0] _1485;
    wire [1:0] _1479;
    wire [1:0] _1477;
    wire _1478;
    wire [1:0] _1480;
    wire _1475;
    wire [1:0] _1481;
    wire [1:0] _1482;
    wire [1:0] _1483;
    wire [1:0] _1484;
    wire [1:0] _1486;
    wire [1:0] _18;
    wire [1:0] _19;
    reg [1:0] t0_page;
    wire [7:0] _8492;
    wire [7:0] _1492;
    wire [6:0] _1488;
    wire _1489;
    wire _1487;
    wire _1490;
    wire _1491;
    wire [7:0] _1493;
    wire [7:0] _20;
    reg [7:0] cfg_t0_timeout_vector;
    wire _8490;
    wire [7:0] _8493;
    wire [7:0] _8488;
    wire [15:0] _1501;
    wire [15:0] _1502;
    wire [15:0] _1503;
    wire [15:0] _1504;
    wire [15:0] _1505;
    wire [15:0] _1507;
    wire [15:0] _21;
    wire [15:0] _22;
    reg [15:0] t0_wait_count;
    wire [6:0] _1509;
    wire _1510;
    wire _1508;
    wire _1511;
    wire _1512;
    wire [15:0] _1513;
    wire [15:0] _23;
    reg [15:0] cfg_t0_timeout;
    wire _1514;
    wire _1499;
    wire _1496;
    wire _1495;
    wire _1497;
    wire _1498;
    wire _1500;
    wire _1515;
    wire _1517;
    wire _1518;
    wire _1519;
    wire _1521;
    wire _24;
    wire _25;
    reg t0_waiting;
    wire [15:0] _1416;
    wire _1418;
    wire _1409;
    wire _1419;
    wire _1405;
    wire _1403;
    wire _1402;
    wire _1401;
    wire _1400;
    wire _1399;
    wire _1398;
    wire _1397;
    wire _1396;
    wire [2:0] _1255;
    reg _1404;
    wire _1406;
    wire _8483;
    wire _8482;
    wire _8484;
    wire _8485;
    wire _8478;
    wire _8477;
    wire _8475;
    wire _8476;
    wire _8472;
    wire _8473;
    wire _8474;
    wire [15:0] _8457;
    wire _8455;
    wire [15:0] _8458;
    wire _8451;
    wire [15:0] _8452;
    wire _8446;
    wire [15:0] _8447;
    wire [15:0] _8448;
    wire _8442;
    wire [15:0] _8443;
    wire [15:0] _8402;
    wire [15:0] _8401;
    wire [15:0] _8400;
    wire _8397;
    wire [15:0] _8398;
    wire [15:0] _8425;
    wire _8423;
    wire [15:0] _8426;
    wire [1:0] _8416;
    wire _8418;
    wire [15:0] _8419;
    wire _2252;
    wire [1:0] _2253;
    wire [3:0] _2254;
    wire [7:0] _2255;
    wire [15:0] _2256;
    wire [31:0] _2257;
    wire [31:0] _1581;
    wire [6:0] _1523;
    wire _1524;
    wire _1522;
    wire _1525;
    wire _1526;
    wire [15:0] _1527;
    wire [15:0] _26;
    reg [15:0] cfg_t0_crc_init_lo;
    wire [6:0] _1529;
    wire _1530;
    wire _1528;
    wire _1531;
    wire _1532;
    wire [15:0] _1533;
    wire [15:0] _27;
    reg [15:0] cfg_t0_crc_init_hi;
    wire [31:0] _1812;
    wire [15:0] _1809;
    wire [31:0] _1810;
    wire [31:0] _1811;
    wire [31:0] _1813;
    wire [31:0] _1814;
    wire _1807;
    wire [31:0] _1815;
    wire _1795;
    wire _1794;
    wire _1793;
    wire _1792;
    wire _1791;
    wire _1790;
    wire _1789;
    wire _1788;
    wire _1787;
    wire _1786;
    wire _1785;
    wire _1784;
    wire _1783;
    wire _1782;
    wire _1781;
    wire _1780;
    wire [4:0] _1777;
    wire [4:0] _1778;
    wire [3:0] _1779;
    reg _1796;
    wire [15:0] _1774;
    wire [15:0] _1775;
    wire _1776;
    wire _1590;
    wire _1797;
    wire _1587;
    wire _1798;
    wire [1:0] _1799;
    wire [3:0] _1800;
    wire [7:0] _1801;
    wire [15:0] _1802;
    wire [31:0] _1803;
    wire [6:0] _1535;
    wire _1536;
    wire _1534;
    wire _1537;
    wire _1538;
    wire [15:0] _1539;
    wire [15:0] _28;
    reg [15:0] cfg_t0_crc_poly_lo;
    wire [6:0] _1541;
    wire _1542;
    wire _1540;
    wire _1543;
    wire _1544;
    wire [15:0] _1545;
    wire [15:0] _29;
    reg [15:0] cfg_t0_crc_poly_hi;
    wire [31:0] _1586;
    wire [31:0] _1804;
    wire [30:0] _1584;
    wire [31:0] _1585;
    wire [31:0] _1805;
    wire _1577;
    wire _1575;
    wire _1573;
    wire _1578;
    wire _1561;
    wire _1562;
    wire _1559;
    wire _1564;
    wire _1565;
    wire _1550;
    wire _1566;
    wire _1567;
    wire _1568;
    wire _1569;
    wire _1571;
    wire _30;
    wire _31;
    reg t0_crc_run;
    wire _1572;
    wire _1579;
    wire [31:0] _1806;
    wire [31:0] _1816;
    wire [31:0] _1817;
    wire [31:0] _1818;
    wire [31:0] _1819;
    wire [31:0] _32;
    wire [31:0] _33;
    reg [31:0] t0_crc;
    wire [31:0] _2258;
    wire [15:0] _2259;
    wire _1392;
    wire _1390;
    wire _1391;
    wire _1393;
    wire [2:0] _1385;
    wire _1387;
    wire _1388;
    wire _1394;
    wire _1382;
    wire _1380;
    wire _1381;
    wire _1383;
    wire [2:0] _1375;
    wire _1377;
    wire _1378;
    wire _1384;
    wire _1372;
    wire _1370;
    wire _1371;
    wire _1373;
    wire [2:0] _1365;
    wire _1367;
    wire _1368;
    wire _1374;
    wire _1362;
    wire _1360;
    wire _1361;
    wire _1363;
    wire [2:0] _1355;
    wire _1357;
    wire _1358;
    wire _1364;
    wire _1352;
    wire _1350;
    wire _1351;
    wire _1353;
    wire [2:0] _1345;
    wire _1347;
    wire _1348;
    wire _1354;
    wire _1342;
    wire _1340;
    wire _1341;
    wire _1343;
    wire [2:0] _1335;
    wire _1337;
    wire _1338;
    wire _1344;
    wire _1332;
    wire _1330;
    wire _1331;
    wire _1333;
    wire [2:0] _1325;
    wire _1327;
    wire _1328;
    wire _1334;
    wire _1984;
    wire _1977;
    wire _1978;
    wire _1985;
    wire _1986;
    wire _34;
    reg smp_data;
    wire _2073;
    wire _1971;
    wire _1972;
    wire _1973;
    wire _1970;
    wire _1974;
    wire _2010;
    wire _2006;
    wire _2007;
    wire [7:0] _1991;
    wire [6:0] _1988;
    wire _1989;
    wire _1987;
    wire _1990;
    wire [7:0] _1992;
    wire [7:0] _35;
    reg [7:0] cfg_smp_sync;
    wire [7:0] _2002;
    wire [6:0] _1998;
    wire [7:0] _1999;
    wire [7:0] _1996;
    wire [7:0] _1997;
    wire _1947;
    wire _1940;
    wire _1913;
    wire _1914;
    wire _1915;
    wire _1941;
    wire _1948;
    wire _1949;
    wire _1950;
    wire [7:0] _2000;
    wire [7:0] _2001;
    wire [7:0] _2003;
    wire [7:0] _2004;
    wire [7:0] _36;
    reg [7:0] smp_history;
    wire [6:0] _1964;
    wire [7:0] _1965;
    wire _1966;
    wire _1967;
    wire _1968;
    wire _1969;
    wire _2008;
    wire _2009;
    wire _2011;
    wire _2012;
    wire _37;
    reg smp_synced;
    wire _1975;
    wire _1957;
    wire [3:0] _2030;
    wire [3:0] _2025;
    wire [3:0] _1939;
    wire _2022;
    wire _2023;
    wire [3:0] _2026;
    wire _1945;
    wire _1946;
    wire [3:0] _2027;
    wire [3:0] _1934;
    wire [3:0] _1930;
    wire _1931;
    wire _1932;
    wire [3:0] _1935;
    wire _2016;
    wire _1942;
    wire _1943;
    wire _1944;
    wire _2014;
    wire _2015;
    wire _2017;
    wire _2018;
    wire _38;
    reg smp_slevel;
    wire _1922;
    wire _1923;
    wire _1927;
    wire _1928;
    wire [3:0] _1936;
    wire [3:0] _1937;
    wire [3:0] _1938;
    wire _1909;
    wire _1910;
    wire [3:0] _2028;
    wire [3:0] _2029;
    wire [3:0] _2031;
    wire [3:0] _2032;
    wire [3:0] _39;
    reg [3:0] smp_run;
    wire _1955;
    wire [2:0] _1911;
    wire _1952;
    wire _1953;
    wire _1954;
    wire _1956;
    wire _1958;
    wire _1959;
    wire [4:0] _1908;
    wire _1917;
    wire _1885;
    wire [4:0] _1855;
    wire [4:0] _2055;
    wire [4:0] _1904;
    wire [4:0] _1905;
    wire [4:0] _1857;
    wire [4:0] _1876;
    wire [4:0] _1877;
    wire _1871;
    wire _1872;
    wire _2045;
    wire [2:0] _1893;
    wire [2:0] _2041;
    wire [2:0] _2037;
    wire _2034;
    wire _2035;
    wire [2:0] _2038;
    wire [2:0] _2040;
    wire [2:0] _2042;
    wire [2:0] _2043;
    wire [2:0] _40;
    reg [2:0] smp_missed;
    wire _1867;
    wire _1890;
    wire _1891;
    wire [2:0] _1894;
    wire [2:0] _1896;
    wire _1897;
    wire [2:0] _1865;
    wire _1889;
    wire _1898;
    wire _1887;
    wire _1899;
    wire _1883;
    wire _1884;
    wire _1900;
    wire _1901;
    wire _2046;
    wire _2047;
    wire _41;
    reg smp_carrier;
    wire [14:0] _2052;
    wire [6:0] _2049;
    wire _2050;
    wire _2048;
    wire _2051;
    wire [14:0] _2053;
    wire [14:0] _42;
    reg [14:0] cfg_smp_time;
    wire [4:0] _1861;
    wire _1862;
    wire _1863;
    wire _1864;
    wire _1873;
    wire _1874;
    wire [4:0] _1879;
    wire _1880;
    wire _1881;
    wire _1849;
    wire _1882;
    wire _1902;
    wire [4:0] _1907;
    wire [4:0] _2056;
    wire [4:0] _2057;
    wire [4:0] _43;
    reg [4:0] smp_phase;
    wire _1858;
    wire _1859;
    wire [9:0] _2061;
    wire _2062;
    wire _2063;
    wire [9:0] _2065;
    wire [9:0] _2066;
    wire [9:0] _2067;
    wire [9:0] _44;
    reg [9:0] smp_pre;
    wire _1983;
    wire _2069;
    wire _1832;
    wire _1831;
    wire _1830;
    wire _1829;
    wire _1828;
    wire _1827;
    wire _1826;
    wire _1825;
    reg _1833;
    reg smp_fall;
    reg smp_mid;
    wire _2070;
    wire _2071;
    wire _45;
    reg smp_last;
    wire _1847;
    wire _1846;
    wire _1845;
    wire _1844;
    wire _1843;
    wire _1842;
    wire _1841;
    wire _1840;
    reg _1848;
    wire _1853;
    wire _1860;
    wire _1886;
    wire _1918;
    wire _1960;
    wire _1976;
    wire _2072;
    wire [9:0] _1821;
    wire _1823;
    wire _1824;
    wire _2074;
    wire _2075;
    wire _46;
    reg smp_strobe;
    wire _1313;
    wire _1312;
    wire _1311;
    wire [1:0] _1310;
    reg _1314;
    wire _1308;
    wire _1307;
    wire _1306;
    wire [1:0] _1305;
    reg _1309;
    wire _1303;
    wire _1302;
    wire _1301;
    wire [1:0] _1300;
    reg _1304;
    wire _1298;
    wire _1297;
    wire _1296;
    wire [1:0] _1295;
    reg _1299;
    wire _1293;
    wire _1292;
    wire _1291;
    wire [1:0] _1290;
    reg _1294;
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
    wire _8348;
    wire _8347;
    wire _8346;
    wire _8345;
    wire _8344;
    wire _8343;
    wire _8342;
    wire _8341;
    reg _8349;
    wire _8340;
    wire [3:0] _8338;
    wire [2:0] _8335;
    wire [3:0] _8336;
    wire _8339;
    wire _8350;
    wire _8331;
    wire _8330;
    wire _8329;
    wire _8328;
    wire _8327;
    wire _8326;
    wire _8325;
    wire _8324;
    reg _8332;
    wire _8323;
    wire [3:0] _8321;
    wire [2:0] _8318;
    wire [3:0] _8319;
    wire _8322;
    wire _8333;
    wire _8314;
    wire _8313;
    wire _8312;
    wire _8311;
    wire _8310;
    wire _8309;
    wire _8308;
    wire _8307;
    reg _8315;
    wire _8306;
    wire [3:0] _8304;
    wire [2:0] _8301;
    wire [3:0] _8302;
    wire _8305;
    wire _8316;
    wire _8297;
    wire _8296;
    wire _8295;
    wire _8294;
    wire _8293;
    wire _8292;
    wire _8291;
    wire _8290;
    reg _8298;
    wire _8289;
    wire [3:0] _8287;
    wire [2:0] _8284;
    wire [3:0] _8285;
    wire _8288;
    wire _8299;
    wire _8280;
    wire _8279;
    wire _8278;
    wire _8277;
    wire _8276;
    wire _8275;
    wire _8274;
    wire _8273;
    reg _8281;
    wire _8272;
    wire [3:0] _8270;
    wire [2:0] _8267;
    wire [3:0] _8268;
    wire _8271;
    wire _8282;
    wire _8263;
    wire _8262;
    wire _8261;
    wire _8260;
    wire _8259;
    wire _8258;
    wire _8257;
    wire _8256;
    reg _8264;
    wire _8255;
    wire [3:0] _8253;
    wire [2:0] _8250;
    wire [3:0] _8251;
    wire _8254;
    wire _8265;
    wire _8246;
    wire _8245;
    wire _8244;
    wire _8243;
    wire _8242;
    wire _8241;
    wire _8240;
    wire _8239;
    reg _8247;
    wire _8238;
    wire [3:0] _8236;
    wire [2:0] _8233;
    wire [3:0] _8234;
    wire _8237;
    wire _8248;
    wire _8229;
    wire _8228;
    wire _8227;
    wire _8226;
    wire _8225;
    wire _8224;
    wire _8223;
    wire [1:0] _8216;
    wire [3:0] _8217;
    wire [2:0] _8212;
    wire [3:0] _8213;
    wire _8210;
    wire [3:0] _8214;
    wire _8209;
    wire [3:0] _8218;
    wire [2:0] _8206;
    wire [2:0] _8207;
    wire _8208;
    wire [3:0] _8220;
    wire [7:0] _8221;
    wire _8222;
    reg _8230;
    wire _8198;
    wire _8197;
    wire _8196;
    wire _8195;
    wire _8194;
    wire _8193;
    wire _8192;
    wire _8191;
    reg _8199;
    wire _8190;
    wire [2:0] _8187;
    wire [4:0] _8188;
    wire _8189;
    wire _8200;
    wire _8182;
    wire _8181;
    wire _8180;
    wire _8179;
    wire _8178;
    wire _8177;
    wire _8176;
    wire _8175;
    reg _8183;
    wire _8174;
    wire [2:0] _8171;
    wire [4:0] _8172;
    wire _8173;
    wire _8184;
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
    wire [7:0] _8201;
    wire _8068;
    wire _8067;
    wire _8066;
    wire _8065;
    wire _8064;
    wire _8063;
    wire _8062;
    wire _8061;
    reg _8069;
    wire _8060;
    wire [2:0] _8057;
    wire [3:0] _8058;
    wire _8059;
    wire _8070;
    wire _8053;
    wire _8052;
    wire _8051;
    wire _8050;
    wire _8049;
    wire _8048;
    wire _8047;
    wire _8046;
    reg _8054;
    wire _8045;
    wire [2:0] _8042;
    wire [3:0] _8043;
    wire _8044;
    wire _8055;
    wire _8038;
    wire _8037;
    wire _8036;
    wire _8035;
    wire _8034;
    wire _8033;
    wire _8032;
    wire _8031;
    reg _8039;
    wire _8030;
    wire [2:0] _8027;
    wire [3:0] _8028;
    wire _8029;
    wire _8040;
    wire _8023;
    wire _8022;
    wire _8021;
    wire _8020;
    wire _8019;
    wire _8018;
    wire _8017;
    wire _8016;
    reg _8024;
    wire _8015;
    wire [2:0] _8012;
    wire [3:0] _8013;
    wire _8014;
    wire _8025;
    wire _8008;
    wire _8007;
    wire _8006;
    wire _8005;
    wire _8004;
    wire _8003;
    wire _8002;
    wire _8001;
    reg _8009;
    wire _8000;
    wire [2:0] _7997;
    wire [3:0] _7998;
    wire _7999;
    wire _8010;
    wire _7993;
    wire _7992;
    wire _7991;
    wire _7990;
    wire _7989;
    wire _7988;
    wire _7987;
    wire _7986;
    reg _7994;
    wire _7985;
    wire [2:0] _7982;
    wire [3:0] _7983;
    wire _7984;
    wire _7995;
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
    wire [3:0] _7968;
    wire _7969;
    wire _7980;
    wire _7963;
    wire _7962;
    wire _7961;
    wire _7960;
    wire _7959;
    wire _7958;
    wire _7957;
    wire _7956;
    reg _7964;
    wire _7955;
    wire [3:0] _7953;
    wire [7:0] _881;
    wire [7:0] _2083;
    wire [6:0] _2077;
    wire _2078;
    wire _2076;
    wire _2079;
    wire _2082;
    wire [7:0] _2084;
    wire [7:0] _47;
    reg [7:0] cfg_t3_out_cfg;
    wire [2:0] _7950;
    wire [2:0] _7951;
    wire [3:0] _7952;
    wire _7954;
    wire _7965;
    wire [7:0] _8071;
    wire _7944;
    wire _7943;
    wire _7942;
    wire _7941;
    wire _7940;
    wire _7939;
    wire _7938;
    wire _7937;
    reg _7945;
    wire _7936;
    wire [2:0] _7933;
    wire [3:0] _7934;
    wire _7935;
    wire _7946;
    wire _7929;
    wire _7928;
    wire _7927;
    wire _7926;
    wire _7925;
    wire _7924;
    wire _7923;
    wire _7922;
    reg _7930;
    wire _7921;
    wire [2:0] _7918;
    wire [3:0] _7919;
    wire _7920;
    wire _7931;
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
    wire [3:0] _7904;
    wire _7905;
    wire _7916;
    wire _7899;
    wire _7898;
    wire _7897;
    wire _7896;
    wire _7895;
    wire _7894;
    wire _7893;
    wire _7892;
    reg _7900;
    wire _7891;
    wire [2:0] _7888;
    wire [3:0] _7889;
    wire _7890;
    wire _7901;
    wire _7884;
    wire _7883;
    wire _7882;
    wire _7881;
    wire _7880;
    wire _7879;
    wire _7878;
    wire _7877;
    reg _7885;
    wire _7876;
    wire [2:0] _7873;
    wire [3:0] _7874;
    wire _7875;
    wire _7886;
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
    wire [3:0] _7829;
    wire [7:0] _2090;
    wire [6:0] _2086;
    wire _2087;
    wire _2085;
    wire _2088;
    wire _2089;
    wire [7:0] _2091;
    wire [7:0] _48;
    reg [7:0] cfg_t3_set_cfg;
    wire [2:0] _7826;
    wire [2:0] _7827;
    wire [3:0] _7828;
    wire _7830;
    wire _7841;
    wire [7:0] _7947;
    wire _4428;
    wire _4427;
    wire _4426;
    wire _4425;
    wire _4424;
    wire _4423;
    wire _4422;
    wire _4421;
    reg _4429;
    wire _4420;
    wire [3:0] _4418;
    wire [2:0] _4415;
    wire [3:0] _4416;
    wire _4419;
    wire _4430;
    wire _4411;
    wire _4410;
    wire _4409;
    wire _4408;
    wire _4407;
    wire _4406;
    wire _4405;
    wire _4404;
    reg _4412;
    wire _4403;
    wire [3:0] _4401;
    wire [2:0] _4398;
    wire [3:0] _4399;
    wire _4402;
    wire _4413;
    wire _4394;
    wire _4393;
    wire _4392;
    wire _4391;
    wire _4390;
    wire _4389;
    wire _4388;
    wire _4387;
    reg _4395;
    wire _4386;
    wire [3:0] _4384;
    wire [2:0] _4381;
    wire [3:0] _4382;
    wire _4385;
    wire _4396;
    wire _4377;
    wire _4376;
    wire _4375;
    wire _4374;
    wire _4373;
    wire _4372;
    wire _4371;
    wire _4370;
    reg _4378;
    wire _4369;
    wire [3:0] _4367;
    wire [2:0] _4364;
    wire [3:0] _4365;
    wire _4368;
    wire _4379;
    wire _4360;
    wire _4359;
    wire _4358;
    wire _4357;
    wire _4356;
    wire _4355;
    wire _4354;
    wire _4353;
    reg _4361;
    wire _4352;
    wire [3:0] _4350;
    wire [2:0] _4347;
    wire [3:0] _4348;
    wire _4351;
    wire _4362;
    wire _4343;
    wire _4342;
    wire _4341;
    wire _4340;
    wire _4339;
    wire _4338;
    wire _4337;
    wire _4336;
    reg _4344;
    wire _4335;
    wire [3:0] _4333;
    wire [2:0] _4330;
    wire [3:0] _4331;
    wire _4334;
    wire _4345;
    wire _4326;
    wire _4325;
    wire _4324;
    wire _4323;
    wire _4322;
    wire _4321;
    wire _4320;
    wire _4319;
    reg _4327;
    wire _4318;
    wire [3:0] _4316;
    wire [2:0] _4313;
    wire [3:0] _4314;
    wire _4317;
    wire _4328;
    wire _4309;
    wire _4308;
    wire _4307;
    wire _4306;
    wire _4305;
    wire _4304;
    wire _4303;
    wire [1:0] _4296;
    wire [3:0] _4297;
    wire [2:0] _4292;
    wire [3:0] _4293;
    wire _4289;
    wire [3:0] _4294;
    wire _4288;
    wire [3:0] _4298;
    wire [2:0] _4285;
    wire [2:0] _4286;
    wire _4287;
    wire [3:0] _4300;
    wire [7:0] _4301;
    wire _4302;
    reg _4310;
    wire _4277;
    wire _4276;
    wire _4275;
    wire _4274;
    wire _4273;
    wire _4272;
    wire _4271;
    wire _4270;
    reg _4278;
    wire _4269;
    wire [2:0] _4266;
    wire [4:0] _4267;
    wire _4268;
    wire _4279;
    wire _4261;
    wire _4260;
    wire _4259;
    wire _4258;
    wire _4257;
    wire _4256;
    wire _4255;
    wire _4254;
    reg _4262;
    wire _4253;
    wire [2:0] _4250;
    wire [4:0] _4251;
    wire _4252;
    wire _4263;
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
    wire _4098;
    wire [2:0] _4095;
    wire [4:0] _4096;
    wire _4097;
    wire _4167;
    wire [7:0] _4280;
    wire _4088;
    wire _4087;
    wire _4086;
    wire _4085;
    wire _4084;
    wire _4083;
    wire _4082;
    wire _4081;
    reg _4089;
    wire _4080;
    wire [2:0] _4077;
    wire [3:0] _4078;
    wire _4079;
    wire _4090;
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
    wire [2:0] _4062;
    wire [3:0] _4063;
    wire _4064;
    wire _4075;
    wire _4058;
    wire _4057;
    wire _4056;
    wire _4055;
    wire _4054;
    wire _4053;
    wire _4052;
    wire _4051;
    reg _4059;
    wire _4050;
    wire [2:0] _4047;
    wire [3:0] _4048;
    wire _4049;
    wire _4060;
    wire _4043;
    wire _4042;
    wire _4041;
    wire _4040;
    wire _4039;
    wire _4038;
    wire _4037;
    wire _4036;
    reg _4044;
    wire _4035;
    wire [2:0] _4032;
    wire [3:0] _4033;
    wire _4034;
    wire _4045;
    wire _4028;
    wire _4027;
    wire _4026;
    wire _4025;
    wire _4024;
    wire _4023;
    wire _4022;
    wire _4021;
    reg _4029;
    wire _4020;
    wire [2:0] _4017;
    wire [3:0] _4018;
    wire _4019;
    wire _4030;
    wire _4013;
    wire _4012;
    wire _4011;
    wire _4010;
    wire _4009;
    wire _4008;
    wire _4007;
    wire _4006;
    reg _4014;
    wire _4005;
    wire [2:0] _4002;
    wire [3:0] _4003;
    wire _4004;
    wire _4015;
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
    wire [3:0] _3988;
    wire _3989;
    wire _4000;
    wire _3983;
    wire _3982;
    wire _3981;
    wire _3980;
    wire _3979;
    wire _3978;
    wire _3977;
    wire _3976;
    reg _3984;
    wire _3948;
    wire [3:0] _3946;
    wire [7:0] _2099;
    wire [6:0] _2093;
    wire _2094;
    wire _2092;
    wire _2095;
    wire _2098;
    wire [7:0] _2100;
    wire [7:0] _49;
    reg [7:0] cfg_t2_out_cfg;
    wire [2:0] _3943;
    wire [2:0] _3944;
    wire [3:0] _3945;
    wire _3947;
    wire _3985;
    wire [7:0] _4091;
    wire _3937;
    wire _3936;
    wire _3935;
    wire _3934;
    wire _3933;
    wire _3932;
    wire _3931;
    wire _3930;
    reg _3938;
    wire _3929;
    wire [2:0] _3926;
    wire [3:0] _3927;
    wire _3928;
    wire _3939;
    wire _3922;
    wire _3921;
    wire _3920;
    wire _3919;
    wire _3918;
    wire _3917;
    wire _3916;
    wire _3915;
    reg _3923;
    wire _3914;
    wire [2:0] _3911;
    wire [3:0] _3912;
    wire _3913;
    wire _3924;
    wire _3907;
    wire _3906;
    wire _3905;
    wire _3904;
    wire _3903;
    wire _3902;
    wire _3901;
    wire _3900;
    reg _3908;
    wire _3899;
    wire [2:0] _3896;
    wire [3:0] _3897;
    wire _3898;
    wire _3909;
    wire _3892;
    wire _3891;
    wire _3890;
    wire _3889;
    wire _3888;
    wire _3887;
    wire _3886;
    wire _3885;
    reg _3893;
    wire _3884;
    wire [2:0] _3881;
    wire [3:0] _3882;
    wire _3883;
    wire _3894;
    wire _3877;
    wire _3876;
    wire _3875;
    wire _3874;
    wire _3873;
    wire _3872;
    wire _3871;
    wire _3870;
    reg _3878;
    wire _3869;
    wire [2:0] _3866;
    wire [3:0] _3867;
    wire _3868;
    wire _3879;
    wire _3862;
    wire _3861;
    wire _3860;
    wire _3859;
    wire _3858;
    wire _3857;
    wire _3856;
    wire _3855;
    reg _3863;
    wire _3854;
    wire [2:0] _3851;
    wire [3:0] _3852;
    wire _3853;
    wire _3864;
    wire _3847;
    wire _3846;
    wire _3845;
    wire _3844;
    wire _3843;
    wire _3842;
    wire _3841;
    wire _3840;
    reg _3848;
    wire _3839;
    wire [2:0] _3836;
    wire [3:0] _3837;
    wire _3838;
    wire _3849;
    wire _3832;
    wire _3831;
    wire _3830;
    wire _3829;
    wire _3828;
    wire _3827;
    wire _3826;
    wire _3825;
    reg _3833;
    wire _3821;
    wire [3:0] _3819;
    wire [7:0] _2106;
    wire [6:0] _2102;
    wire _2103;
    wire _2101;
    wire _2104;
    wire _2105;
    wire [7:0] _2107;
    wire [7:0] _50;
    reg [7:0] cfg_t2_set_cfg;
    wire [2:0] _3816;
    wire [2:0] _3817;
    wire [3:0] _3818;
    wire _3820;
    wire _3834;
    wire [7:0] _3940;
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
    wire [3:0] _3657;
    wire [2:0] _3654;
    wire [3:0] _3655;
    wire _3658;
    wire _3669;
    wire _3650;
    wire _3649;
    wire _3648;
    wire _3647;
    wire _3646;
    wire _3645;
    wire _3644;
    wire _3643;
    reg _3651;
    wire _3642;
    wire [3:0] _3640;
    wire [2:0] _3637;
    wire [3:0] _3638;
    wire _3641;
    wire _3652;
    wire _3633;
    wire _3632;
    wire _3631;
    wire _3630;
    wire _3629;
    wire _3628;
    wire _3627;
    wire _3626;
    reg _3634;
    wire _3625;
    wire [3:0] _3623;
    wire [2:0] _3620;
    wire [3:0] _3621;
    wire _3624;
    wire _3635;
    wire _3616;
    wire _3615;
    wire _3614;
    wire _3613;
    wire _3612;
    wire _3611;
    wire _3610;
    wire _3609;
    reg _3617;
    wire _3608;
    wire [3:0] _3606;
    wire [2:0] _3603;
    wire [3:0] _3604;
    wire _3607;
    wire _3618;
    wire _3599;
    wire _3598;
    wire _3597;
    wire _3596;
    wire _3595;
    wire _3594;
    wire _3593;
    wire _3592;
    reg _3600;
    wire _3591;
    wire [3:0] _3589;
    wire [2:0] _3586;
    wire [3:0] _3587;
    wire _3590;
    wire _3601;
    wire _3582;
    wire _3581;
    wire _3580;
    wire _3579;
    wire _3578;
    wire _3577;
    wire _3576;
    wire _3575;
    reg _3583;
    wire _3574;
    wire [3:0] _3572;
    wire [2:0] _3569;
    wire [3:0] _3570;
    wire _3573;
    wire _3584;
    wire _3565;
    wire _3564;
    wire _3563;
    wire _3562;
    wire _3561;
    wire _3560;
    wire _3559;
    wire _3558;
    reg _3566;
    wire _3557;
    wire [3:0] _3555;
    wire [2:0] _3552;
    wire [3:0] _3553;
    wire _3556;
    wire _3567;
    wire _3548;
    wire _3547;
    wire _3546;
    wire _3545;
    wire _3544;
    wire _3543;
    wire _3542;
    wire [1:0] _3535;
    wire [3:0] _3536;
    wire [2:0] _3531;
    wire [3:0] _3532;
    wire _3528;
    wire [3:0] _3533;
    wire _3527;
    wire [3:0] _3537;
    wire [2:0] _3524;
    wire [2:0] _3525;
    wire _3526;
    wire [3:0] _3539;
    wire [7:0] _3540;
    wire _3541;
    reg _3549;
    wire _3516;
    wire _3515;
    wire _3514;
    wire _3513;
    wire _3512;
    wire _3511;
    wire _3510;
    wire _3509;
    reg _3517;
    wire _3508;
    wire [2:0] _3505;
    wire [4:0] _3506;
    wire _3507;
    wire _3518;
    wire _3500;
    wire _3499;
    wire _3498;
    wire _3497;
    wire _3496;
    wire _3495;
    wire _3494;
    wire _3493;
    reg _3501;
    wire _3492;
    wire [2:0] _3489;
    wire [4:0] _3490;
    wire _3491;
    wire _3502;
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
    wire _3337;
    wire [2:0] _3334;
    wire [4:0] _3335;
    wire _3336;
    wire _3406;
    wire [7:0] _3519;
    wire _3327;
    wire _3326;
    wire _3325;
    wire _3324;
    wire _3323;
    wire _3322;
    wire _3321;
    wire _3320;
    reg _3328;
    wire _3319;
    wire [2:0] _3316;
    wire [3:0] _3317;
    wire _3318;
    wire _3329;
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
    wire [2:0] _3301;
    wire [3:0] _3302;
    wire _3303;
    wire _3314;
    wire _3297;
    wire _3296;
    wire _3295;
    wire _3294;
    wire _3293;
    wire _3292;
    wire _3291;
    wire _3290;
    reg _3298;
    wire _3289;
    wire [2:0] _3286;
    wire [3:0] _3287;
    wire _3288;
    wire _3299;
    wire _3282;
    wire _3281;
    wire _3280;
    wire _3279;
    wire _3278;
    wire _3277;
    wire _3276;
    wire _3275;
    reg _3283;
    wire _3274;
    wire [2:0] _3271;
    wire [3:0] _3272;
    wire _3273;
    wire _3284;
    wire _3267;
    wire _3266;
    wire _3265;
    wire _3264;
    wire _3263;
    wire _3262;
    wire _3261;
    wire _3260;
    reg _3268;
    wire _3259;
    wire [2:0] _3256;
    wire [3:0] _3257;
    wire _3258;
    wire _3269;
    wire _3252;
    wire _3251;
    wire _3250;
    wire _3249;
    wire _3248;
    wire _3247;
    wire _3246;
    wire _3245;
    reg _3253;
    wire _3244;
    wire [2:0] _3241;
    wire [3:0] _3242;
    wire _3243;
    wire _3254;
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
    wire [3:0] _3227;
    wire _3228;
    wire _3239;
    wire _3222;
    wire _3221;
    wire _3220;
    wire _3219;
    wire _3218;
    wire _3217;
    wire _3216;
    wire _3215;
    reg _3223;
    wire _3187;
    wire [3:0] _3185;
    wire [7:0] _2115;
    wire _2110;
    wire _2108;
    wire _2111;
    wire _2114;
    wire [7:0] _2116;
    wire [7:0] _51;
    reg [7:0] cfg_t1_out_cfg;
    wire [2:0] _3182;
    wire [2:0] _3183;
    wire [3:0] _3184;
    wire _3186;
    wire _3224;
    wire [7:0] _3330;
    wire _3176;
    wire _3175;
    wire _3174;
    wire _3173;
    wire _3172;
    wire _3171;
    wire _3170;
    wire _3169;
    reg _3177;
    wire _3168;
    wire [2:0] _3165;
    wire [3:0] _3166;
    wire _3167;
    wire _3178;
    wire _3161;
    wire _3160;
    wire _3159;
    wire _3158;
    wire _3157;
    wire _3156;
    wire _3155;
    wire _3154;
    reg _3162;
    wire _3153;
    wire [2:0] _3150;
    wire [3:0] _3151;
    wire _3152;
    wire _3163;
    wire _3146;
    wire _3145;
    wire _3144;
    wire _3143;
    wire _3142;
    wire _3141;
    wire _3140;
    wire _3139;
    reg _3147;
    wire _3138;
    wire [2:0] _3135;
    wire [3:0] _3136;
    wire _3137;
    wire _3148;
    wire _3131;
    wire _3130;
    wire _3129;
    wire _3128;
    wire _3127;
    wire _3126;
    wire _3125;
    wire _3124;
    reg _3132;
    wire _3123;
    wire [2:0] _3120;
    wire [3:0] _3121;
    wire _3122;
    wire _3133;
    wire _3116;
    wire _3115;
    wire _3114;
    wire _3113;
    wire _3112;
    wire _3111;
    wire _3110;
    wire _3109;
    reg _3117;
    wire _3108;
    wire [2:0] _3105;
    wire [3:0] _3106;
    wire _3107;
    wire _3118;
    wire _3101;
    wire _3100;
    wire _3099;
    wire _3098;
    wire _3097;
    wire _3096;
    wire _3095;
    wire _3094;
    reg _3102;
    wire _3093;
    wire [2:0] _3090;
    wire [3:0] _3091;
    wire _3092;
    wire _3103;
    wire _3086;
    wire _3085;
    wire _3084;
    wire _3083;
    wire _3082;
    wire _3081;
    wire _3080;
    wire _3079;
    reg _3087;
    wire _3078;
    wire [2:0] _3075;
    wire [3:0] _3076;
    wire _3077;
    wire _3088;
    wire _3071;
    wire _3070;
    wire _3069;
    wire _3068;
    wire _3067;
    wire _3066;
    wire _3065;
    wire _3064;
    reg _3072;
    wire _3060;
    wire [3:0] _3058;
    wire [7:0] _2122;
    wire _2119;
    wire _2117;
    wire _2120;
    wire _2121;
    wire [7:0] _2123;
    wire [7:0] _52;
    reg [7:0] cfg_t1_set_cfg;
    wire [2:0] _3055;
    wire [2:0] _3056;
    wire [3:0] _3057;
    wire _3059;
    wire _3073;
    wire [7:0] _3179;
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
    wire [3:0] _2896;
    wire [2:0] _2893;
    wire [3:0] _2894;
    wire _2897;
    wire _2908;
    wire _2889;
    wire _2888;
    wire _2887;
    wire _2886;
    wire _2885;
    wire _2884;
    wire _2883;
    wire _2882;
    reg _2890;
    wire _2881;
    wire [3:0] _2879;
    wire [2:0] _2876;
    wire [3:0] _2877;
    wire _2880;
    wire _2891;
    wire _2872;
    wire _2871;
    wire _2870;
    wire _2869;
    wire _2868;
    wire _2867;
    wire _2866;
    wire _2865;
    reg _2873;
    wire _2864;
    wire [3:0] _2862;
    wire [2:0] _2859;
    wire [3:0] _2860;
    wire _2863;
    wire _2874;
    wire _2855;
    wire _2854;
    wire _2853;
    wire _2852;
    wire _2851;
    wire _2850;
    wire _2849;
    wire _2848;
    reg _2856;
    wire _2847;
    wire [3:0] _2845;
    wire [2:0] _2842;
    wire [3:0] _2843;
    wire _2846;
    wire _2857;
    wire _2838;
    wire _2837;
    wire _2836;
    wire _2835;
    wire _2834;
    wire _2833;
    wire _2832;
    wire _2831;
    reg _2839;
    wire _2830;
    wire [3:0] _2828;
    wire [2:0] _2825;
    wire [3:0] _2826;
    wire _2829;
    wire _2840;
    wire _2821;
    wire _2820;
    wire _2819;
    wire _2818;
    wire _2817;
    wire _2816;
    wire _2815;
    wire _2814;
    reg _2822;
    wire _2813;
    wire [3:0] _2811;
    wire [2:0] _2808;
    wire [3:0] _2809;
    wire _2812;
    wire _2823;
    wire _2804;
    wire _2803;
    wire _2802;
    wire _2801;
    wire _2800;
    wire _2799;
    wire _2798;
    wire _2797;
    reg _2805;
    wire _2796;
    wire [3:0] _2794;
    wire [2:0] _2791;
    wire [3:0] _2792;
    wire _2795;
    wire _2806;
    wire _2787;
    wire _2786;
    wire _2785;
    wire _2784;
    wire _2783;
    wire _2782;
    wire _2781;
    wire [1:0] _2774;
    wire [3:0] _2775;
    wire [2:0] _2770;
    wire [3:0] _2771;
    wire [3:0] _2768;
    wire _2767;
    wire [3:0] _2772;
    wire _2766;
    wire [3:0] _2776;
    wire [2:0] _2763;
    wire [2:0] _2764;
    wire _2765;
    wire [3:0] _2778;
    wire [7:0] _2779;
    wire _2780;
    reg _2788;
    wire _2755;
    wire _2754;
    wire _2753;
    wire _2752;
    wire _2751;
    wire _2750;
    wire _2749;
    wire _2748;
    reg _2756;
    wire _2747;
    wire [2:0] _2744;
    wire [4:0] _2745;
    wire _2746;
    wire _2757;
    wire _2739;
    wire _2738;
    wire _2737;
    wire _2736;
    wire _2735;
    wire _2734;
    wire _2733;
    wire _2732;
    reg _2740;
    wire _2731;
    wire [2:0] _2728;
    wire [4:0] _2729;
    wire _2730;
    wire _2741;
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
    wire [15:0] _1647;
    wire [31:0] _1648;
    wire [23:0] _1643;
    wire [31:0] _1644;
    wire [27:0] _1639;
    wire [31:0] _1640;
    wire [29:0] _1635;
    wire [31:0] _1636;
    wire [30:0] _1631;
    wire [31:0] _1632;
    wire [31:0] _1629;
    wire _1627;
    wire [31:0] _1633;
    wire _1626;
    wire [31:0] _1637;
    wire _1625;
    wire [31:0] _1641;
    wire _1624;
    wire [31:0] _1645;
    wire [4:0] _1621;
    wire [4:0] _1622;
    wire _1623;
    wire [31:0] _1649;
    wire [15:0] _1650;
    wire [15:0] _2317;
    wire [31:0] _2319;
    wire [23:0] _2313;
    wire [31:0] _2315;
    wire [27:0] _2309;
    wire [31:0] _2311;
    wire [29:0] _2305;
    wire [31:0] _2307;
    wire [30:0] _2301;
    wire [31:0] _2303;
    wire [31:0] _2300;
    wire _2298;
    wire [31:0] _2304;
    wire _2297;
    wire [31:0] _2308;
    wire _2296;
    wire [31:0] _2312;
    wire _2295;
    wire [31:0] _2316;
    wire _2294;
    wire [31:0] _2320;
    wire [15:0] _2321;
    wire [15:0] _2290;
    wire [31:0] _2291;
    wire [23:0] _2286;
    wire [31:0] _2287;
    wire [27:0] _2282;
    wire [31:0] _2283;
    wire [29:0] _2278;
    wire [31:0] _2279;
    wire [30:0] _2274;
    wire [31:0] _2275;
    wire [31:0] _2272;
    wire _2270;
    wire [31:0] _2276;
    wire _2269;
    wire [31:0] _2280;
    wire _2268;
    wire [31:0] _2284;
    wire _2267;
    wire [31:0] _2288;
    wire _2266;
    wire [31:0] _2292;
    wire [15:0] _2293;
    wire [15:0] _2322;
    wire [15:0] _2323;
    wire [15:0] _2264;
    wire _2245;
    wire [15:0] _2261;
    wire [15:0] _2262;
    wire _2244;
    wire [15:0] _2263;
    wire _2243;
    wire [15:0] _2265;
    wire _2242;
    wire [15:0] _2324;
    wire _2237;
    wire _2238;
    reg [15:0] t0_tx_mem_3;
    wire _2231;
    wire _2232;
    reg [15:0] t0_tx_mem_2;
    wire _2225;
    wire _2226;
    reg [15:0] t0_tx_mem_1;
    wire [1:0] _2149;
    wire [1:0] _2150;
    wire [1:0] _53;
    reg [1:0] t0_tx_wr;
    wire _2219;
    wire _2220;
    wire [15:0] _2215;
    reg [15:0] t0_tx_mem_0;
    wire [1:0] _2157;
    wire [1:0] _2158;
    wire [1:0] _54;
    reg [1:0] t0_tx_rd;
    reg [15:0] _2240;
    wire _2151;
    wire _2163;
    wire _2160;
    wire _2161;
    wire _2162;
    wire _2164;
    wire _2182;
    wire _2185;
    wire _55;
    wire _2152;
    wire [2:0] _2190;
    wire _2142;
    wire _2143;
    wire _2136;
    wire _2134;
    wire _2137;
    wire _2138;
    wire [6:0] _2129;
    wire _2130;
    wire _2128;
    wire _2131;
    wire _2132;
    wire _2139;
    wire _2126;
    wire _2127;
    wire _2140;
    wire _2144;
    wire [2:0] _2187;
    wire [2:0] _2188;
    wire [2:0] _2191;
    wire [2:0] _56;
    reg [2:0] t0_tx_level;
    wire _1427;
    wire _2180;
    wire [4:0] _2174;
    wire [5:0] _2171;
    wire [5:0] _2170;
    wire [5:0] _2172;
    wire [5:0] _2169;
    wire _2173;
    wire [4:0] _2176;
    wire _2177;
    wire _2178;
    wire _2166;
    wire _2167;
    wire _2168;
    wire _2179;
    wire _2181;
    wire [4:0] _2209;
    wire [4:0] _2206;
    wire _2200;
    wire [4:0] _2202;
    wire [4:0] _2203;
    wire _2198;
    wire [4:0] _2204;
    wire _2197;
    wire [4:0] _2207;
    wire _2195;
    wire [4:0] _2210;
    wire [4:0] _2193;
    wire [4:0] _2211;
    wire [4:0] _2212;
    wire [4:0] _2213;
    wire [4:0] _2214;
    wire [4:0] _57;
    wire [4:0] _58;
    reg [4:0] t0_osr_count;
    wire _1443;
    wire _1444;
    wire _1438;
    wire _1437;
    wire _1439;
    wire _1445;
    wire _2183;
    wire _2184;
    wire [15:0] _2241;
    wire [15:0] _2325;
    wire [15:0] _2326;
    wire [15:0] _2327;
    wire [15:0] _2329;
    wire [15:0] _59;
    wire [15:0] _60;
    reg [15:0] t0_osr;
    wire [15:0] _1620;
    wire _1588;
    wire [15:0] _1651;
    wire _2636;
    reg _2644;
    wire _2635;
    wire [2:0] _2632;
    wire [4:0] _2633;
    wire _2634;
    wire _2645;
    wire [7:0] _2758;
    wire _2625;
    wire _2624;
    wire _2623;
    wire _2622;
    wire _2621;
    wire _2620;
    wire _2619;
    wire _2618;
    reg _2626;
    wire _2617;
    wire [2:0] _2614;
    wire [3:0] _2615;
    wire _2616;
    wire _2627;
    wire _2610;
    wire _2609;
    wire _2608;
    wire _2607;
    wire _2606;
    wire _2605;
    wire _2604;
    wire _2603;
    reg _2611;
    wire _2602;
    wire [2:0] _2599;
    wire [3:0] _2600;
    wire _2601;
    wire _2612;
    wire _2595;
    wire _2594;
    wire _2593;
    wire _2592;
    wire _2591;
    wire _2590;
    wire _2589;
    wire _2588;
    reg _2596;
    wire _2587;
    wire [2:0] _2584;
    wire [3:0] _2585;
    wire _2586;
    wire _2597;
    wire _2580;
    wire _2579;
    wire _2578;
    wire _2577;
    wire _2576;
    wire _2575;
    wire _2574;
    wire _2573;
    reg _2581;
    wire _2572;
    wire [2:0] _2569;
    wire [3:0] _2570;
    wire _2571;
    wire _2582;
    wire _2565;
    wire _2564;
    wire _2563;
    wire _2562;
    wire _2561;
    wire _2560;
    wire _2559;
    wire _2558;
    reg _2566;
    wire _2557;
    wire [2:0] _2554;
    wire [3:0] _2555;
    wire _2556;
    wire _2567;
    wire _2550;
    wire _2549;
    wire _2548;
    wire _2547;
    wire _2546;
    wire _2545;
    wire _2544;
    wire _2543;
    reg _2551;
    wire _2542;
    wire [2:0] _2539;
    wire [3:0] _2540;
    wire _2541;
    wire _2552;
    wire _2535;
    wire _2534;
    wire _2533;
    wire _2532;
    wire _2531;
    wire _2530;
    wire _2529;
    wire _2528;
    reg _2536;
    wire _2527;
    wire [2:0] _2524;
    wire [3:0] _2525;
    wire _2526;
    wire _2537;
    wire _2520;
    wire _2519;
    wire _2518;
    wire _2517;
    wire _2516;
    wire _2515;
    wire _2514;
    wire _2513;
    reg _2521;
    wire _2512;
    wire [3:0] _2510;
    wire [7:0] _2335;
    wire _2332;
    wire _2330;
    wire _2333;
    wire _2334;
    wire [7:0] _2336;
    wire [7:0] _61;
    reg [7:0] cfg_t0_out_cfg;
    wire [2:0] _2507;
    wire [2:0] _2508;
    wire [3:0] _2509;
    wire _2511;
    wire _2522;
    wire [7:0] _2628;
    wire _2501;
    wire _2500;
    wire _2499;
    wire _2498;
    wire _2497;
    wire _2496;
    wire _2495;
    wire _2494;
    reg _2502;
    wire _2493;
    wire [2:0] _2490;
    wire [3:0] _2491;
    wire _2492;
    wire _2503;
    wire _2486;
    wire _2485;
    wire _2484;
    wire _2483;
    wire _2482;
    wire _2481;
    wire _2480;
    wire _2479;
    reg _2487;
    wire _2478;
    wire [2:0] _2475;
    wire [3:0] _2476;
    wire _2477;
    wire _2488;
    wire _2471;
    wire _2470;
    wire _2469;
    wire _2468;
    wire _2467;
    wire _2466;
    wire _2465;
    wire _2464;
    reg _2472;
    wire _2463;
    wire [2:0] _2460;
    wire [3:0] _2461;
    wire _2462;
    wire _2473;
    wire _2456;
    wire _2455;
    wire _2454;
    wire _2453;
    wire _2452;
    wire _2451;
    wire _2450;
    wire _2449;
    reg _2457;
    wire _2448;
    wire [2:0] _2445;
    wire [3:0] _2446;
    wire _2447;
    wire _2458;
    wire _2441;
    wire _2440;
    wire _2439;
    wire _2438;
    wire _2437;
    wire _2436;
    wire _2435;
    wire _2434;
    reg _2442;
    wire _2433;
    wire [2:0] _2430;
    wire [3:0] _2431;
    wire _2432;
    wire _2443;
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
    wire _2385;
    wire [3:0] _2383;
    wire [7:0] _2342;
    wire _2339;
    wire _2337;
    wire _2340;
    wire _2341;
    wire [7:0] _2343;
    wire [7:0] _62;
    reg [7:0] cfg_t0_set_cfg;
    wire [2:0] _2380;
    wire [2:0] _2381;
    wire [3:0] _2382;
    wire _2384;
    wire _2398;
    wire [7:0] _2504;
    wire _2377;
    wire _2374;
    wire _2375;
    wire _2378;
    wire [7:0] _2505;
    wire _2370;
    wire _2371;
    wire _2367;
    wire _2368;
    wire _2372;
    wire [7:0] _2629;
    wire [1:0] _2362;
    wire _2364;
    wire _2360;
    wire _2361;
    wire _2365;
    wire [7:0] _2759;
    wire _2760;
    wire [1:0] _2356;
    wire [3:0] _2357;
    wire [5:0] _2349;
    wire [6:0] _2345;
    wire _2346;
    wire _2344;
    wire _2347;
    wire _2348;
    wire [5:0] _2350;
    wire [5:0] _63;
    reg [5:0] cfg_t0_sideset;
    wire [2:0] _2352;
    wire [2:0] _2353;
    wire [3:0] _2354;
    wire _2358;
    wire _2789;
    wire [7:0] _2909;
    wire [7:0] _2910;
    wire [7:0] _2911;
    wire [7:0] _2912;
    wire [7:0] _64;
    wire _3052;
    wire _3048;
    wire _3049;
    wire _3053;
    wire [7:0] _3180;
    wire _3044;
    wire _3045;
    wire _3034;
    wire _3035;
    wire _3046;
    wire [7:0] _3331;
    wire [1:0] _3029;
    wire _3031;
    wire _3027;
    wire _3028;
    wire _3032;
    wire [7:0] _3520;
    wire _3521;
    wire [3:0] _2941;
    wire [2:0] _2936;
    wire [2:0] _2937;
    wire [3:0] _2938;
    wire _2942;
    wire _3550;
    wire [7:0] _3670;
    wire [7:0] _3671;
    wire [7:0] _3672;
    wire [7:0] _3673;
    wire [7:0] _65;
    wire _3813;
    wire _3809;
    wire _3810;
    wire _3814;
    wire [7:0] _3941;
    wire _3805;
    wire _3806;
    wire _3795;
    wire _3796;
    wire _3807;
    wire [7:0] _4092;
    wire [1:0] _3790;
    wire _3792;
    wire _3788;
    wire _3789;
    wire _3793;
    wire [7:0] _4281;
    wire _4282;
    wire [3:0] _3702;
    wire [2:0] _3697;
    wire [2:0] _3698;
    wire [3:0] _3699;
    wire _3703;
    wire _4311;
    wire [7:0] _4431;
    wire [7:0] _4432;
    wire [7:0] _4433;
    wire [7:0] _4434;
    wire [7:0] _66;
    wire _7823;
    wire _7820;
    wire _7821;
    wire _7824;
    wire [7:0] _7948;
    wire _7816;
    wire _7817;
    wire _7813;
    wire _7814;
    wire _7818;
    wire [7:0] _8072;
    wire [1:0] _7808;
    wire _7810;
    wire _7806;
    wire _7807;
    wire _7811;
    wire [7:0] _8202;
    wire _8203;
    wire [3:0] _7803;
    wire [2:0] _7799;
    wire [2:0] _7800;
    wire [3:0] _7801;
    wire _7804;
    wire _8231;
    wire [7:0] _8351;
    wire [3:0] _7775;
    wire [1:0] _7769;
    wire [3:0] _7770;
    wire _7764;
    wire [3:0] _7767;
    wire [5:0] _4440;
    wire [6:0] _4436;
    wire _4437;
    wire _4435;
    wire _4438;
    wire _4439;
    wire [5:0] _4441;
    wire [5:0] _67;
    reg [5:0] cfg_t3_sideset;
    wire [1:0] _7762;
    wire _7763;
    wire [3:0] _7771;
    wire [3:0] _7761;
    wire [3:0] _7772;
    wire _4550;
    wire _4515;
    wire _4514;
    wire _4516;
    wire _4517;
    wire _4506;
    wire _4508;
    wire _4511;
    wire _4503;
    wire _4490;
    wire [5:0] _7745;
    wire [7:0] _4447;
    wire [6:0] _4443;
    wire _4444;
    wire _4442;
    wire _4445;
    wire _4446;
    wire [7:0] _4448;
    wire [7:0] _68;
    reg [7:0] cfg_t3_start;
    wire [1:0] _4568;
    wire [1:0] _4562;
    wire _4561;
    wire [1:0] _4563;
    wire _4558;
    wire [1:0] _4564;
    wire [1:0] _4565;
    wire [1:0] _4566;
    wire [1:0] _4567;
    wire [1:0] _4569;
    wire [1:0] _69;
    wire [1:0] _70;
    reg [1:0] t3_page;
    wire [7:0] _7746;
    wire [7:0] _4575;
    wire [6:0] _4571;
    wire _4572;
    wire _4570;
    wire _4573;
    wire _4574;
    wire [7:0] _4576;
    wire [7:0] _71;
    reg [7:0] cfg_t3_timeout_vector;
    wire _7744;
    wire [7:0] _7747;
    wire [7:0] _7742;
    wire [15:0] _4585;
    wire [15:0] _4586;
    wire [15:0] _4587;
    wire [15:0] _4588;
    wire [15:0] _4590;
    wire [15:0] _72;
    wire [15:0] _73;
    reg [15:0] t3_wait_count;
    wire [6:0] _4592;
    wire _4593;
    wire _4591;
    wire _4594;
    wire _4595;
    wire [15:0] _4596;
    wire [15:0] _74;
    reg [15:0] cfg_t3_timeout;
    wire _4582;
    wire _4579;
    wire _4578;
    wire _4580;
    wire _4581;
    wire _4583;
    wire _4598;
    wire _4600;
    wire _4601;
    wire _4602;
    wire _4604;
    wire _75;
    wire _76;
    reg t3_waiting;
    wire [15:0] _4499;
    wire _4501;
    wire _4492;
    wire _4502;
    wire _4488;
    wire _4486;
    wire _4485;
    wire _4484;
    wire _4483;
    wire _4482;
    wire _4481;
    wire _4480;
    wire _4479;
    wire [2:0] _4478;
    reg _4487;
    wire _4489;
    wire _7737;
    wire _7736;
    wire _7738;
    wire _7739;
    wire _7732;
    wire _7731;
    wire _7729;
    wire _7730;
    wire _7726;
    wire _7727;
    wire _7728;
    wire [15:0] _7711;
    wire _7709;
    wire [15:0] _7712;
    wire _7705;
    wire [15:0] _7706;
    wire _7700;
    wire [15:0] _7701;
    wire [15:0] _7702;
    wire _7696;
    wire [15:0] _7697;
    wire [15:0] _7653;
    wire [15:0] _7652;
    wire [15:0] _7651;
    wire _7648;
    wire [15:0] _7649;
    wire [15:0] _7679;
    wire _7677;
    wire [15:0] _7680;
    wire [1:0] _7670;
    wire _7672;
    wire [15:0] _7673;
    wire _7490;
    wire [1:0] _7491;
    wire [3:0] _7492;
    wire [7:0] _7493;
    wire [15:0] _7494;
    wire [31:0] _7495;
    wire [6:0] _4606;
    wire _4607;
    wire _4605;
    wire _4608;
    wire _4609;
    wire [15:0] _4610;
    wire [15:0] _77;
    reg [15:0] cfg_t3_crc_init_lo;
    wire [6:0] _4612;
    wire _4613;
    wire _4611;
    wire _4614;
    wire _4615;
    wire [15:0] _4616;
    wire [15:0] _78;
    reg [15:0] cfg_t3_crc_init_hi;
    wire [31:0] _4895;
    wire [15:0] _4892;
    wire [31:0] _4893;
    wire [31:0] _4894;
    wire [31:0] _4896;
    wire [31:0] _4897;
    wire _4890;
    wire [31:0] _4898;
    wire _4878;
    wire _4877;
    wire _4876;
    wire _4875;
    wire _4874;
    wire _4873;
    wire _4872;
    wire _4871;
    wire _4870;
    wire _4869;
    wire _4868;
    wire _4867;
    wire _4866;
    wire _4865;
    wire _4864;
    wire _4863;
    wire [4:0] _4861;
    wire [3:0] _4862;
    reg _4879;
    wire [15:0] _4857;
    wire [15:0] _4730;
    wire [31:0] _4731;
    wire [23:0] _4726;
    wire [31:0] _4727;
    wire [27:0] _4722;
    wire [31:0] _4723;
    wire [29:0] _4718;
    wire [31:0] _4719;
    wire [30:0] _4714;
    wire [31:0] _4715;
    wire [31:0] _4712;
    wire _4710;
    wire [31:0] _4716;
    wire _4709;
    wire [31:0] _4720;
    wire _4708;
    wire [31:0] _4724;
    wire _4707;
    wire [31:0] _4728;
    wire [4:0] _4705;
    wire _4706;
    wire [31:0] _4732;
    wire [15:0] _4733;
    wire [15:0] _4703;
    wire [15:0] _4734;
    wire [15:0] _4858;
    wire _4859;
    wire _4673;
    wire _4880;
    wire _4670;
    wire _4881;
    wire [1:0] _4882;
    wire [3:0] _4883;
    wire [7:0] _4884;
    wire [15:0] _4885;
    wire [31:0] _4886;
    wire [6:0] _4618;
    wire _4619;
    wire _4617;
    wire _4620;
    wire _4621;
    wire [15:0] _4622;
    wire [15:0] _79;
    reg [15:0] cfg_t3_crc_poly_lo;
    wire [6:0] _4624;
    wire _4625;
    wire _4623;
    wire _4626;
    wire _4627;
    wire [15:0] _4628;
    wire [15:0] _80;
    reg [15:0] cfg_t3_crc_poly_hi;
    wire [31:0] _4669;
    wire [31:0] _4887;
    wire [30:0] _4667;
    wire [31:0] _4668;
    wire [31:0] _4888;
    wire _4660;
    wire _4658;
    wire _4656;
    wire _4661;
    wire _4644;
    wire _4645;
    wire _4642;
    wire _4647;
    wire _4648;
    wire _4633;
    wire _4649;
    wire _4650;
    wire _4651;
    wire _4652;
    wire _4654;
    wire _81;
    wire _82;
    reg t3_crc_run;
    wire _4655;
    wire _4662;
    wire [31:0] _4889;
    wire [31:0] _4899;
    wire [31:0] _4900;
    wire [31:0] _4901;
    wire [31:0] _4902;
    wire [31:0] _83;
    wire [31:0] _84;
    reg [31:0] t3_crc;
    wire [31:0] _7496;
    wire [15:0] _7497;
    wire [15:0] _7555;
    wire [31:0] _7557;
    wire [23:0] _7551;
    wire [31:0] _7553;
    wire [27:0] _7547;
    wire [31:0] _7549;
    wire [29:0] _7543;
    wire [31:0] _7545;
    wire [30:0] _7539;
    wire [31:0] _7541;
    wire [31:0] _7538;
    wire _7536;
    wire [31:0] _7542;
    wire _7535;
    wire [31:0] _7546;
    wire _7534;
    wire [31:0] _7550;
    wire _7533;
    wire [31:0] _7554;
    wire _7532;
    wire [31:0] _7558;
    wire [15:0] _7559;
    wire [15:0] _7528;
    wire [31:0] _7529;
    wire [23:0] _7524;
    wire [31:0] _7525;
    wire [27:0] _7520;
    wire [31:0] _7521;
    wire [29:0] _7516;
    wire [31:0] _7517;
    wire [30:0] _7512;
    wire [31:0] _7513;
    wire [31:0] _7510;
    wire _7508;
    wire [31:0] _7514;
    wire _7507;
    wire [31:0] _7518;
    wire _7506;
    wire [31:0] _7522;
    wire _7505;
    wire [31:0] _7526;
    wire _7504;
    wire [31:0] _7530;
    wire [15:0] _7531;
    wire _4671;
    wire [15:0] _7560;
    wire [15:0] _7561;
    wire [15:0] _7502;
    wire _7486;
    wire [15:0] _7499;
    wire [15:0] _7500;
    wire _7485;
    wire [15:0] _7501;
    wire _7484;
    wire [15:0] _7503;
    wire _7483;
    wire [15:0] _7562;
    wire _7478;
    wire _7479;
    reg [15:0] t3_tx_mem_3;
    wire _7472;
    wire _7473;
    reg [15:0] t3_tx_mem_2;
    wire _7466;
    wire _7467;
    reg [15:0] t3_tx_mem_1;
    wire [1:0] _4927;
    wire [1:0] _4928;
    wire [1:0] _85;
    reg [1:0] t3_tx_wr;
    wire _7460;
    wire _7461;
    wire _1015;
    wire _1016;
    reg [15:0] t3_rx_mem_3;
    wire _1009;
    wire _1010;
    reg [15:0] t3_rx_mem_2;
    wire _1003;
    wire _1004;
    reg [15:0] t3_rx_mem_1;
    wire [1:0] _4930;
    wire [1:0] _4931;
    wire [1:0] _86;
    reg [1:0] t3_rx_wr;
    wire _997;
    wire _998;
    wire [15:0] _5111;
    wire [31:0] _5113;
    wire [23:0] _5107;
    wire [31:0] _5109;
    wire [27:0] _5103;
    wire [31:0] _5105;
    wire [29:0] _5099;
    wire [31:0] _5101;
    wire [31:0] _5097;
    wire [31:0] _5096;
    wire _5095;
    wire [31:0] _5098;
    wire _5094;
    wire [31:0] _5102;
    wire _5093;
    wire [31:0] _5106;
    wire _5092;
    wire [31:0] _5110;
    wire _5091;
    wire [31:0] _5114;
    wire [15:0] _5115;
    wire [15:0] _5116;
    wire [15:0] _5117;
    wire [15:0] _5087;
    wire [31:0] _5088;
    wire [23:0] _5083;
    wire [31:0] _5084;
    wire [27:0] _5079;
    wire [31:0] _5080;
    wire [29:0] _5075;
    wire [31:0] _5076;
    wire [30:0] _5071;
    wire [31:0] _5072;
    wire [31:0] _5069;
    wire _5009;
    wire [31:0] _5073;
    wire _5008;
    wire [31:0] _5077;
    wire _5007;
    wire [31:0] _5081;
    wire _5006;
    wire [31:0] _5085;
    wire [4:0] _5004;
    wire _5005;
    wire [31:0] _5089;
    wire [15:0] _5090;
    wire [15:0] _5118;
    wire [15:0] _4987;
    wire [31:0] _4989;
    wire [23:0] _4983;
    wire [31:0] _4985;
    wire [27:0] _4979;
    wire [31:0] _4981;
    wire [29:0] _4975;
    wire [31:0] _4977;
    wire _4971;
    wire [31:0] _4974;
    wire _4970;
    wire [31:0] _4978;
    wire _4969;
    wire [31:0] _4982;
    wire _4968;
    wire [31:0] _4986;
    wire _4967;
    wire [31:0] _4990;
    wire [15:0] _4991;
    wire [15:0] _4992;
    wire [15:0] _4993;
    wire [15:0] _4963;
    wire [31:0] _4964;
    wire [23:0] _4959;
    wire [31:0] _4960;
    wire [27:0] _4955;
    wire [31:0] _4956;
    wire [29:0] _4951;
    wire [31:0] _4952;
    wire [30:0] _4947;
    wire [31:0] _4948;
    wire [31:0] _4945;
    wire _4940;
    wire [31:0] _4949;
    wire _4939;
    wire [31:0] _4953;
    wire _4938;
    wire [31:0] _4957;
    wire _4937;
    wire [31:0] _4961;
    wire [4:0] _4935;
    wire _4936;
    wire [31:0] _4965;
    wire [15:0] _4966;
    wire [15:0] _4994;
    wire _4933;
    wire [15:0] _5119;
    wire [15:0] _87;
    reg [15:0] t3_rx_mem_0;
    wire [1:0] _5164;
    wire _5145;
    wire _5146;
    wire _5141;
    wire _5142;
    wire _5136;
    wire _5134;
    wire _5137;
    wire _5138;
    wire [2:0] _5148;
    wire _991;
    wire _5127;
    wire _990;
    wire _5125;
    wire _5123;
    wire _5121;
    wire _5122;
    wire _5124;
    wire _5126;
    wire _5128;
    wire _88;
    wire _992;
    wire [2:0] _5130;
    wire [2:0] _5131;
    wire [2:0] _5149;
    wire [2:0] _89;
    reg [2:0] t3_rx_level;
    wire _5160;
    wire _5161;
    wire _5157;
    wire [6:0] _5153;
    wire _5154;
    wire _5150;
    wire _5151;
    wire _5152;
    wire _5155;
    wire _5158;
    wire _5162;
    wire _90;
    wire _5139;
    wire _5143;
    wire _5147;
    wire [1:0] _5165;
    wire [1:0] _91;
    reg [1:0] t3_rx_rd;
    reg [15:0] _1018;
    wire _794;
    wire _795;
    reg [15:0] t2_rx_mem_3;
    wire _788;
    wire _789;
    reg [15:0] t2_rx_mem_2;
    wire _782;
    wire _783;
    reg [15:0] t2_rx_mem_1;
    wire [1:0] _5167;
    wire [1:0] _5168;
    wire [1:0] _92;
    reg [1:0] t2_rx_wr;
    wire _776;
    wire _777;
    wire [15:0] _5462;
    wire [31:0] _5464;
    wire [23:0] _5458;
    wire [31:0] _5460;
    wire [27:0] _5454;
    wire [31:0] _5456;
    wire [29:0] _5450;
    wire [31:0] _5452;
    wire _5446;
    wire [31:0] _5449;
    wire _5445;
    wire [31:0] _5453;
    wire _5444;
    wire [31:0] _5457;
    wire _5443;
    wire [31:0] _5461;
    wire _5442;
    wire [31:0] _5465;
    wire [15:0] _5466;
    wire [15:0] _5467;
    wire [15:0] _5468;
    wire [15:0] _5438;
    wire [31:0] _5439;
    wire [23:0] _5434;
    wire [31:0] _5435;
    wire [27:0] _5430;
    wire [31:0] _5431;
    wire [29:0] _5426;
    wire [31:0] _5427;
    wire [30:0] _5422;
    wire [31:0] _5423;
    wire [31:0] _5420;
    wire _5244;
    wire [31:0] _5424;
    wire _5243;
    wire [31:0] _5428;
    wire _5242;
    wire [31:0] _5432;
    wire _5241;
    wire [31:0] _5436;
    wire [4:0] _5239;
    wire _5240;
    wire [31:0] _5440;
    wire [15:0] _5441;
    wire [15:0] _5469;
    wire [15:0] _5222;
    wire [31:0] _5224;
    wire [23:0] _5218;
    wire [31:0] _5220;
    wire [27:0] _5214;
    wire [31:0] _5216;
    wire [29:0] _5210;
    wire [31:0] _5212;
    wire _5206;
    wire [31:0] _5209;
    wire _5205;
    wire [31:0] _5213;
    wire _5204;
    wire [31:0] _5217;
    wire _5203;
    wire [31:0] _5221;
    wire _5202;
    wire [31:0] _5225;
    wire [15:0] _5226;
    wire [15:0] _5227;
    wire [15:0] _5228;
    wire [15:0] _5198;
    wire [31:0] _5199;
    wire [23:0] _5194;
    wire [31:0] _5195;
    wire [27:0] _5190;
    wire [31:0] _5191;
    wire [29:0] _5186;
    wire [31:0] _5187;
    wire [30:0] _5182;
    wire [31:0] _5183;
    wire [31:0] _5180;
    wire _5178;
    wire [31:0] _5184;
    wire _5177;
    wire [31:0] _5188;
    wire _5176;
    wire [31:0] _5192;
    wire _5175;
    wire [31:0] _5196;
    wire [4:0] _5173;
    wire _5174;
    wire [31:0] _5200;
    wire [15:0] _5201;
    wire [15:0] _5229;
    wire _5170;
    wire [15:0] _5470;
    wire [15:0] _93;
    reg [15:0] t2_rx_mem_0;
    wire [1:0] _6100;
    wire _6081;
    wire _6082;
    wire _6077;
    wire _6078;
    wire _6072;
    wire _6070;
    wire _6073;
    wire _6074;
    wire [2:0] _6084;
    wire _770;
    wire _6063;
    wire _6061;
    wire _6059;
    wire _6057;
    wire [3:0] _6033;
    wire [1:0] _6027;
    wire [3:0] _6028;
    wire _6022;
    wire [3:0] _6025;
    wire [5:0] _5476;
    wire _5473;
    wire _5471;
    wire _5474;
    wire _5475;
    wire [5:0] _5477;
    wire [5:0] _94;
    reg [5:0] cfg_t2_sideset;
    wire [1:0] _3701;
    wire _6021;
    wire [3:0] _6029;
    wire [3:0] _4290;
    wire [3:0] _6030;
    wire _3783;
    wire _769;
    wire _3748;
    wire _3747;
    wire _3749;
    wire _3750;
    wire _3739;
    wire _3741;
    wire _3744;
    wire _3736;
    wire _3723;
    wire [5:0] _6002;
    wire [7:0] _5483;
    wire _5480;
    wire _5478;
    wire _5481;
    wire _5482;
    wire [7:0] _5484;
    wire [7:0] _95;
    reg [7:0] cfg_t2_start;
    wire [1:0] _5498;
    wire [1:0] _5492;
    wire _5491;
    wire [1:0] _5493;
    wire _5489;
    wire [1:0] _5494;
    wire [1:0] _5495;
    wire [1:0] _5496;
    wire [1:0] _5497;
    wire [1:0] _5499;
    wire [1:0] _96;
    wire [1:0] _97;
    reg [1:0] t2_page;
    wire [7:0] _6003;
    wire [7:0] _5505;
    wire _5502;
    wire _5500;
    wire _5503;
    wire _5504;
    wire [7:0] _5506;
    wire [7:0] _98;
    reg [7:0] cfg_t2_timeout_vector;
    wire _6001;
    wire [7:0] _6004;
    wire [7:0] _5999;
    wire [15:0] _5515;
    wire [15:0] _5516;
    wire [15:0] _5517;
    wire [15:0] _5518;
    wire [15:0] _5520;
    wire [15:0] _99;
    wire [15:0] _100;
    reg [15:0] t2_wait_count;
    wire _5523;
    wire _5521;
    wire _5524;
    wire _5525;
    wire [15:0] _5526;
    wire [15:0] _101;
    reg [15:0] cfg_t2_timeout;
    wire _5512;
    wire _5509;
    wire _5508;
    wire _5510;
    wire _5511;
    wire _5513;
    wire _5528;
    wire _5530;
    wire _5531;
    wire _5532;
    wire _5534;
    wire _102;
    wire _103;
    reg t2_waiting;
    wire [15:0] _3732;
    wire _3734;
    wire _3725;
    wire _3735;
    wire _3721;
    wire _3719;
    wire _3718;
    wire _3717;
    wire _3716;
    wire _3715;
    wire _3714;
    wire _3713;
    wire _3712;
    wire [2:0] _3711;
    reg _3720;
    wire _3722;
    wire _5994;
    wire _5993;
    wire _5995;
    wire _5996;
    wire _5989;
    wire _5988;
    wire _5986;
    wire _5987;
    wire _5983;
    wire _5984;
    wire _5985;
    wire [15:0] _5968;
    wire _5966;
    wire [15:0] _5969;
    wire _5962;
    wire [15:0] _5963;
    wire _5957;
    wire [15:0] _5958;
    wire [15:0] _5959;
    wire _5953;
    wire [15:0] _5954;
    wire [15:0] _5913;
    wire [15:0] _5912;
    wire [15:0] _5911;
    wire _5908;
    wire [15:0] _5909;
    wire [15:0] _5936;
    wire _5934;
    wire [15:0] _5937;
    wire [1:0] _5927;
    wire _5929;
    wire [15:0] _5930;
    wire _3967;
    wire [1:0] _3968;
    wire [3:0] _3969;
    wire [7:0] _3970;
    wire [15:0] _3971;
    wire [31:0] _3972;
    wire _5537;
    wire _5535;
    wire _5538;
    wire _5539;
    wire [15:0] _5540;
    wire [15:0] _104;
    reg [15:0] cfg_t2_crc_init_lo;
    wire _5543;
    wire _5541;
    wire _5544;
    wire _5545;
    wire [15:0] _5546;
    wire [15:0] _105;
    reg [15:0] cfg_t2_crc_init_hi;
    wire [31:0] _5630;
    wire [15:0] _5627;
    wire [31:0] _5628;
    wire [31:0] _5629;
    wire [31:0] _5631;
    wire [31:0] _5632;
    wire _5625;
    wire [31:0] _5633;
    wire _5613;
    wire _5612;
    wire _5611;
    wire _5610;
    wire _5609;
    wire _5608;
    wire _5607;
    wire _5606;
    wire _5605;
    wire _5604;
    wire _5603;
    wire _5602;
    wire _5601;
    wire _5600;
    wire _5599;
    wire _5598;
    wire [4:0] _5596;
    wire [3:0] _5597;
    reg _5614;
    wire [15:0] _5592;
    wire [15:0] _4153;
    wire [31:0] _4154;
    wire [23:0] _4149;
    wire [31:0] _4150;
    wire [27:0] _4145;
    wire [31:0] _4146;
    wire [29:0] _4141;
    wire [31:0] _4142;
    wire [30:0] _4137;
    wire [31:0] _4138;
    wire [31:0] _4135;
    wire _4133;
    wire [31:0] _4139;
    wire _4132;
    wire [31:0] _4143;
    wire _4131;
    wire [31:0] _4147;
    wire _4130;
    wire [31:0] _4151;
    wire [4:0] _4128;
    wire _4129;
    wire [31:0] _4155;
    wire [15:0] _4156;
    wire [15:0] _4126;
    wire [15:0] _4157;
    wire [15:0] _5593;
    wire _5594;
    wire _5591;
    wire _5615;
    wire _5590;
    wire _5616;
    wire [1:0] _5617;
    wire [3:0] _5618;
    wire [7:0] _5619;
    wire [15:0] _5620;
    wire [31:0] _5621;
    wire _5549;
    wire _5547;
    wire _5550;
    wire _5551;
    wire [15:0] _5552;
    wire [15:0] _106;
    reg [15:0] cfg_t2_crc_poly_lo;
    wire _5555;
    wire _5553;
    wire _5556;
    wire _5557;
    wire [15:0] _5558;
    wire [15:0] _107;
    reg [15:0] cfg_t2_crc_poly_hi;
    wire [31:0] _5589;
    wire [31:0] _5622;
    wire [30:0] _5587;
    wire [31:0] _5588;
    wire [31:0] _5623;
    wire _5583;
    wire _5581;
    wire _5579;
    wire _5584;
    wire _5567;
    wire _5568;
    wire _5565;
    wire _5570;
    wire _5571;
    wire _5563;
    wire _5572;
    wire _5573;
    wire _5574;
    wire _5575;
    wire _5577;
    wire _108;
    wire _109;
    reg t2_crc_run;
    wire _5578;
    wire _5585;
    wire [31:0] _5624;
    wire [31:0] _5634;
    wire [31:0] _5635;
    wire [31:0] _5636;
    wire [31:0] _5637;
    wire [31:0] _110;
    wire [31:0] _111;
    reg [31:0] t2_crc;
    wire [31:0] _3973;
    wire [15:0] _3974;
    wire [15:0] _5815;
    wire [31:0] _5817;
    wire [23:0] _5811;
    wire [31:0] _5813;
    wire [27:0] _5807;
    wire [31:0] _5809;
    wire [29:0] _5803;
    wire [31:0] _5805;
    wire [30:0] _5799;
    wire [31:0] _5801;
    wire [31:0] _5798;
    wire _5796;
    wire [31:0] _5802;
    wire _5795;
    wire [31:0] _5806;
    wire _5794;
    wire [31:0] _5810;
    wire _5793;
    wire [31:0] _5814;
    wire _5792;
    wire [31:0] _5818;
    wire [15:0] _5819;
    wire [15:0] _5788;
    wire [31:0] _5789;
    wire [23:0] _5784;
    wire [31:0] _5785;
    wire [27:0] _5780;
    wire [31:0] _5781;
    wire [29:0] _5776;
    wire [31:0] _5777;
    wire [30:0] _5772;
    wire [31:0] _5773;
    wire [31:0] _5770;
    wire _5768;
    wire [31:0] _5774;
    wire _5767;
    wire [31:0] _5778;
    wire _5766;
    wire [31:0] _5782;
    wire _5765;
    wire [31:0] _5786;
    wire _5764;
    wire [31:0] _5790;
    wire [15:0] _5791;
    wire _4099;
    wire [15:0] _5820;
    wire [15:0] _5821;
    wire [15:0] _5762;
    wire _5758;
    wire [15:0] _5759;
    wire [15:0] _5760;
    wire _5757;
    wire [15:0] _5761;
    wire _5756;
    wire [15:0] _5763;
    wire _5755;
    wire [15:0] _5822;
    wire _5750;
    wire _5751;
    reg [15:0] t2_tx_mem_3;
    wire _5744;
    wire _5745;
    reg [15:0] t2_tx_mem_2;
    wire _5738;
    wire _5739;
    reg [15:0] t2_tx_mem_1;
    wire [1:0] _5662;
    wire [1:0] _5663;
    wire [1:0] _112;
    reg [1:0] t2_tx_wr;
    wire _5732;
    wire _5733;
    wire [15:0] _5728;
    reg [15:0] t2_tx_mem_0;
    wire [1:0] _5670;
    wire [1:0] _5671;
    wire [1:0] _113;
    reg [1:0] t2_tx_rd;
    reg [15:0] _5753;
    wire _5664;
    wire _5676;
    wire _5673;
    wire _5674;
    wire _5675;
    wire _5677;
    wire _5695;
    wire _5698;
    wire _114;
    wire _5665;
    wire [2:0] _5703;
    wire _5655;
    wire _5656;
    wire _5649;
    wire _5647;
    wire _5650;
    wire _5651;
    wire _5643;
    wire _5641;
    wire _5644;
    wire _5645;
    wire _5652;
    wire _5639;
    wire _5640;
    wire _5653;
    wire _5657;
    wire [2:0] _5700;
    wire [2:0] _5701;
    wire [2:0] _5704;
    wire [2:0] _115;
    reg [2:0] t2_tx_level;
    wire _3743;
    wire _5693;
    wire [4:0] _5687;
    wire [5:0] _5684;
    wire [5:0] _5683;
    wire [5:0] _5685;
    wire _5686;
    wire [4:0] _5689;
    wire _5690;
    wire _5691;
    wire _5679;
    wire _5680;
    wire _5681;
    wire _5692;
    wire _5694;
    wire [4:0] _5722;
    wire [4:0] _5719;
    wire _5713;
    wire [4:0] _5715;
    wire [4:0] _5716;
    wire _5711;
    wire [4:0] _5717;
    wire _5710;
    wire [4:0] _5720;
    wire _5708;
    wire [4:0] _5723;
    wire [4:0] _5706;
    wire [4:0] _5724;
    wire [4:0] _5725;
    wire [4:0] _5726;
    wire [4:0] _5727;
    wire [4:0] _116;
    wire [4:0] _117;
    reg [4:0] t2_osr_count;
    wire _3759;
    wire _3760;
    wire _3754;
    wire _3753;
    wire _3755;
    wire _3761;
    wire _5696;
    wire _5697;
    wire [15:0] _5754;
    wire [15:0] _5823;
    wire [15:0] _5824;
    wire [15:0] _5825;
    wire [15:0] _5827;
    wire [15:0] _118;
    wire [15:0] _119;
    reg [15:0] t2_osr;
    wire [15:0] _4120;
    wire [31:0] _4122;
    wire [23:0] _4116;
    wire [31:0] _4118;
    wire [27:0] _4112;
    wire [31:0] _4114;
    wire [29:0] _4108;
    wire [31:0] _4110;
    wire _4104;
    wire [31:0] _4107;
    wire _4103;
    wire [31:0] _4111;
    wire _4102;
    wire [31:0] _4115;
    wire _4101;
    wire [31:0] _4119;
    wire _4100;
    wire [31:0] _4123;
    wire [15:0] _4124;
    wire [15:0] _4125;
    wire [15:0] _5417;
    wire [15:0] _5412;
    wire [31:0] _5414;
    wire [23:0] _5408;
    wire [31:0] _5410;
    wire [27:0] _5404;
    wire [31:0] _5406;
    wire [29:0] _5400;
    wire [31:0] _5402;
    wire [30:0] _5396;
    wire [31:0] _5398;
    wire [31:0] _5395;
    wire _5393;
    wire [31:0] _5399;
    wire _5392;
    wire [31:0] _5403;
    wire _5391;
    wire [31:0] _5407;
    wire _5390;
    wire [31:0] _5411;
    wire _5389;
    wire [31:0] _5415;
    wire [15:0] _5416;
    wire [15:0] _5418;
    wire [15:0] _5385;
    wire [31:0] _5386;
    wire [23:0] _5381;
    wire [31:0] _5382;
    wire [27:0] _5377;
    wire [31:0] _5378;
    wire [29:0] _5373;
    wire [31:0] _5374;
    wire [30:0] _5369;
    wire [31:0] _5370;
    wire _5361;
    wire _5358;
    wire _5357;
    wire _5356;
    wire _5355;
    wire _5354;
    wire _5353;
    wire _5352;
    wire _5351;
    reg _5359;
    wire _5362;
    wire _5349;
    wire _5346;
    wire _5345;
    wire _5344;
    wire _5343;
    wire _5342;
    wire _5341;
    wire _5340;
    wire _5339;
    wire [2:0] _5338;
    reg _5347;
    wire _5350;
    wire [4:0] _5334;
    wire _5335;
    wire _5332;
    wire _5331;
    wire _5330;
    wire _5329;
    wire _5328;
    wire _5327;
    wire _5326;
    wire _5325;
    wire [2:0] _5324;
    reg _5333;
    wire _5336;
    wire [4:0] _5320;
    wire _5321;
    wire _5318;
    wire _5317;
    wire _5316;
    wire _5315;
    wire _5314;
    wire _5313;
    wire _5312;
    wire _5311;
    wire [2:0] _5310;
    reg _5319;
    wire _5322;
    wire [4:0] _5306;
    wire _5307;
    wire _5304;
    wire _5303;
    wire _5302;
    wire _5301;
    wire _5300;
    wire _5299;
    wire _5298;
    wire _5297;
    wire [2:0] _5296;
    reg _5305;
    wire _5308;
    wire [4:0] _5292;
    wire _5293;
    wire _5290;
    wire _5289;
    wire _5288;
    wire _5287;
    wire _5286;
    wire _5285;
    wire _5284;
    wire _5283;
    wire [2:0] _5282;
    reg _5291;
    wire _5294;
    wire [4:0] _5278;
    wire _5279;
    wire _5276;
    wire _5275;
    wire _5274;
    wire _5273;
    wire _5272;
    wire _5271;
    wire _5270;
    wire _5269;
    wire [2:0] _5268;
    reg _5277;
    wire _5280;
    wire [4:0] _5264;
    wire _5265;
    wire _5262;
    wire _5261;
    wire _5260;
    wire _5259;
    wire _5258;
    wire _5257;
    wire _5256;
    wire _5255;
    wire [2:0] _5833;
    wire [6:0] _5829;
    wire _5830;
    wire _5828;
    wire _5831;
    wire _5832;
    wire [2:0] _5834;
    wire [2:0] _120;
    reg [2:0] cfg_t2_in_base;
    wire [2:0] _5254;
    reg _5263;
    wire _5266;
    wire [7:0] _5363;
    wire [15:0] _5364;
    wire [1:0] _5251;
    reg [15:0] _5366;
    wire [31:0] _5367;
    wire _5250;
    wire [31:0] _5371;
    wire _5249;
    wire [31:0] _5375;
    wire _5248;
    wire [31:0] _5379;
    wire _5247;
    wire [31:0] _5383;
    wire _5246;
    wire [31:0] _5387;
    wire [15:0] _5388;
    wire _5171;
    wire [15:0] _5419;
    wire [4:0] _698;
    wire [4:0] _5840;
    wire [6:0] _5836;
    wire _5837;
    wire _5835;
    wire _5838;
    wire _5839;
    wire [4:0] _5841;
    wire [4:0] _121;
    reg [4:0] cfg_t2_threshold;
    wire [5:0] _3779;
    wire [5:0] _3777;
    wire [4:0] _5236;
    wire [4:0] _3774;
    wire [3:0] _3771;
    wire _3773;
    wire [4:0] _3776;
    wire [5:0] _5233;
    wire [5:0] _5232;
    wire [5:0] _5234;
    wire _5235;
    wire [4:0] _5238;
    wire [4:0] _5856;
    wire [4:0] _5853;
    wire _5847;
    wire [4:0] _5849;
    wire [4:0] _5850;
    wire _5845;
    wire [4:0] _5851;
    wire _5844;
    wire [4:0] _5854;
    wire _5843;
    wire [4:0] _5857;
    wire [4:0] _5858;
    wire [4:0] _5859;
    wire [4:0] _5860;
    wire [4:0] _5862;
    wire [4:0] _122;
    wire [4:0] _123;
    reg [4:0] t2_isr_count;
    wire [5:0] _3770;
    wire [5:0] _3778;
    wire _3780;
    wire _3781;
    wire [5:0] _5868;
    wire [6:0] _5864;
    wire _5865;
    wire _5863;
    wire _5866;
    wire _5867;
    wire [5:0] _5869;
    wire [5:0] _124;
    reg [5:0] cfg_t2_shift;
    wire _3765;
    wire _3764;
    wire _3766;
    wire _3782;
    wire [15:0] _5881;
    wire _3740;
    wire [15:0] _5878;
    wire _5873;
    wire [15:0] _5874;
    wire [15:0] _5875;
    wire _5872;
    wire [15:0] _5876;
    wire _5871;
    wire [15:0] _5879;
    wire _5870;
    wire [15:0] _5882;
    wire [15:0] _5883;
    wire [15:0] _5884;
    wire [15:0] _5885;
    wire [15:0] _5887;
    wire [15:0] _125;
    wire [15:0] _126;
    reg [15:0] t2_isr;
    wire [15:0] _3956;
    reg [15:0] _3975;
    wire _5923;
    wire [15:0] _5924;
    wire [2:0] _3800;
    wire _3802;
    wire [2:0] _3797;
    wire _3799;
    wire _3803;
    wire [15:0] _5925;
    wire [4:0] _3823;
    wire [15:0] _3824;
    wire [1:0] _3811;
    wire _5919;
    wire [15:0] _5920;
    wire [15:0] _5915;
    wire [15:0] _5916;
    wire _5894;
    wire [15:0] _5917;
    wire _5892;
    wire [15:0] _5921;
    wire _5891;
    wire [15:0] _5926;
    wire _5890;
    wire [15:0] _5931;
    wire _5889;
    wire [15:0] _5938;
    wire [15:0] _5939;
    wire [15:0] _5940;
    wire [15:0] _5941;
    wire [15:0] _5943;
    wire [15:0] _127;
    wire [15:0] _128;
    reg [15:0] t2_y;
    wire [15:0] _5907;
    wire [15:0] _5910;
    wire [2:0] _5905;
    wire [1:0] _5906;
    reg [15:0] _5914;
    wire _5903;
    wire [15:0] _5949;
    wire _5900;
    wire _5901;
    wire [2:0] _5895;
    wire _5897;
    wire _5898;
    wire _5902;
    wire [15:0] _5950;
    wire _5948;
    wire [15:0] _5951;
    wire _5947;
    wire [15:0] _5955;
    wire _5946;
    wire [15:0] _5960;
    wire _5945;
    wire [15:0] _5964;
    wire _5944;
    wire [15:0] _5970;
    wire [15:0] _5971;
    wire [15:0] _5972;
    wire [15:0] _5973;
    wire [15:0] _5975;
    wire [15:0] _129;
    wire [15:0] _130;
    reg [15:0] t2_x;
    wire _5979;
    wire _5980;
    wire _5981;
    wire [2:0] _5932;
    reg _5990;
    wire _5977;
    wire _5991;
    wire _5997;
    wire [7:0] _6005;
    reg [7:0] t2_pc;
    wire [7:0] _6006;
    wire [7:0] _6007;
    wire [7:0] _6008;
    wire [7:0] _6009;
    wire [7:0] _131;
    wire [7:0] _132;
    wire [7:0] _6014;
    wire _6010;
    wire [15:0] _6020;
    wire [15:0] _133;
    wire [2:0] _3708;
    wire _3710;
    wire _3724;
    wire _3737;
    wire _3745;
    wire _3751;
    wire _3762;
    wire _3784;
    wire _3785;
    wire _3786;
    wire [3:0] _6031;
    wire _3694;
    wire _3695;
    wire [3:0] _6034;
    wire _3689;
    wire [3:0] _6035;
    wire _3683;
    wire [3:0] _6037;
    wire [3:0] _134;
    wire [3:0] _135;
    reg [3:0] t2_delay_left;
    wire _3706;
    wire [15:0] _6050;
    wire _2097;
    wire [6:0] _6039;
    wire _6040;
    wire _6038;
    wire _6041;
    wire _6042;
    wire [15:0] _6043;
    wire [15:0] _136;
    reg [15:0] cfg_t2_clkdiv;
    wire _6048;
    wire [15:0] _6052;
    wire [15:0] _6046;
    wire [15:0] _6053;
    wire _6044;
    wire [15:0] _6055;
    wire [15:0] _137;
    reg [15:0] t2_div_count;
    wire _3688;
    wire _3676;
    wire _3675;
    wire _3677;
    reg t2_loaded;
    wire _3681;
    wire _3674;
    wire _3682;
    wire _3704;
    wire _3707;
    wire _6058;
    wire _6060;
    wire _6062;
    wire _6064;
    wire _138;
    wire _771;
    wire [2:0] _6066;
    wire [2:0] _6067;
    wire [2:0] _6085;
    wire [2:0] _139;
    reg [2:0] t2_rx_level;
    wire _6096;
    wire _6097;
    wire _6093;
    wire [6:0] _6089;
    wire _6090;
    wire _6086;
    wire _6087;
    wire _6088;
    wire _6091;
    wire _6094;
    wire _6098;
    wire _140;
    wire _6075;
    wire _6079;
    wire _6083;
    wire [1:0] _6101;
    wire [1:0] _141;
    reg [1:0] t2_rx_rd;
    reg [15:0] _797;
    wire _972;
    wire _973;
    reg [15:0] t1_rx_mem_3;
    wire _966;
    wire _967;
    reg [15:0] t1_rx_mem_2;
    wire _960;
    wire _961;
    reg [15:0] t1_rx_mem_1;
    wire [1:0] _6103;
    wire [1:0] _6104;
    wire [1:0] _142;
    reg [1:0] t1_rx_wr;
    wire _954;
    wire _955;
    wire [15:0] _6398;
    wire [31:0] _6400;
    wire [23:0] _6394;
    wire [31:0] _6396;
    wire [27:0] _6390;
    wire [31:0] _6392;
    wire [29:0] _6386;
    wire [31:0] _6388;
    wire _6382;
    wire [31:0] _6385;
    wire _6381;
    wire [31:0] _6389;
    wire _6380;
    wire [31:0] _6393;
    wire _6379;
    wire [31:0] _6397;
    wire _6378;
    wire [31:0] _6401;
    wire [15:0] _6402;
    wire [15:0] _6403;
    wire [15:0] _6404;
    wire [15:0] _6374;
    wire [31:0] _6375;
    wire [23:0] _6370;
    wire [31:0] _6371;
    wire [27:0] _6366;
    wire [31:0] _6367;
    wire [29:0] _6362;
    wire [31:0] _6363;
    wire [30:0] _6358;
    wire [31:0] _6359;
    wire [31:0] _6356;
    wire _6180;
    wire [31:0] _6360;
    wire _6179;
    wire [31:0] _6364;
    wire _6178;
    wire [31:0] _6368;
    wire _6177;
    wire [31:0] _6372;
    wire [4:0] _6175;
    wire _6176;
    wire [31:0] _6376;
    wire [15:0] _6377;
    wire [15:0] _6405;
    wire [15:0] _6158;
    wire [31:0] _6160;
    wire [23:0] _6154;
    wire [31:0] _6156;
    wire [27:0] _6150;
    wire [31:0] _6152;
    wire [29:0] _6146;
    wire [31:0] _6148;
    wire _6142;
    wire [31:0] _6145;
    wire _6141;
    wire [31:0] _6149;
    wire _6140;
    wire [31:0] _6153;
    wire _6139;
    wire [31:0] _6157;
    wire _6138;
    wire [31:0] _6161;
    wire [15:0] _6162;
    wire [15:0] _6163;
    wire [15:0] _6164;
    wire [15:0] _6134;
    wire [31:0] _6135;
    wire [23:0] _6130;
    wire [31:0] _6131;
    wire [27:0] _6126;
    wire [31:0] _6127;
    wire [29:0] _6122;
    wire [31:0] _6123;
    wire [30:0] _6118;
    wire [31:0] _6119;
    wire [31:0] _6116;
    wire _6114;
    wire [31:0] _6120;
    wire _6113;
    wire [31:0] _6124;
    wire _6112;
    wire [31:0] _6128;
    wire _6111;
    wire [31:0] _6132;
    wire [4:0] _6109;
    wire _6110;
    wire [31:0] _6136;
    wire [15:0] _6137;
    wire [15:0] _6165;
    wire _6106;
    wire [15:0] _6406;
    wire [15:0] _143;
    reg [15:0] t1_rx_mem_0;
    wire [1:0] _6423;
    wire [1:0] _6424;
    wire [1:0] _144;
    reg [1:0] t1_rx_rd;
    reg [15:0] _975;
    wire _751;
    wire _752;
    reg [15:0] t0_rx_mem_3;
    wire _745;
    wire _746;
    reg [15:0] t0_rx_mem_2;
    wire _739;
    wire _740;
    reg [15:0] t0_rx_mem_1;
    wire [1:0] _6426;
    wire [1:0] _6427;
    wire [1:0] _145;
    reg [1:0] t0_rx_wr;
    wire _733;
    wire _734;
    wire [15:0] _6664;
    wire [31:0] _6666;
    wire [23:0] _6660;
    wire [31:0] _6662;
    wire [27:0] _6656;
    wire [31:0] _6658;
    wire [29:0] _6652;
    wire [31:0] _6654;
    wire _6648;
    wire [31:0] _6651;
    wire _6647;
    wire [31:0] _6655;
    wire _6646;
    wire [31:0] _6659;
    wire _6645;
    wire [31:0] _6663;
    wire _6644;
    wire [31:0] _6667;
    wire [15:0] _6668;
    wire [15:0] _6669;
    wire [15:0] _6670;
    wire [15:0] _6640;
    wire [31:0] _6641;
    wire [23:0] _6636;
    wire [31:0] _6637;
    wire [27:0] _6632;
    wire [31:0] _6633;
    wire [29:0] _6628;
    wire [31:0] _6629;
    wire [30:0] _6624;
    wire [31:0] _6625;
    wire [31:0] _6622;
    wire _6620;
    wire [31:0] _6626;
    wire _6619;
    wire [31:0] _6630;
    wire _6618;
    wire [31:0] _6634;
    wire _6617;
    wire [31:0] _6638;
    wire [4:0] _6615;
    wire _6616;
    wire [31:0] _6642;
    wire [15:0] _6643;
    wire [15:0] _6671;
    wire [15:0] _6606;
    wire [31:0] _6608;
    wire [23:0] _6602;
    wire [31:0] _6604;
    wire [27:0] _6598;
    wire [31:0] _6600;
    wire [29:0] _6594;
    wire [31:0] _6596;
    wire _6590;
    wire [31:0] _6593;
    wire _6589;
    wire [31:0] _6597;
    wire _6588;
    wire [31:0] _6601;
    wire _6587;
    wire [31:0] _6605;
    wire _6586;
    wire [31:0] _6609;
    wire [15:0] _6610;
    wire [15:0] _6611;
    wire [15:0] _6612;
    wire [15:0] _6582;
    wire [31:0] _6583;
    wire [23:0] _6578;
    wire [31:0] _6579;
    wire [27:0] _6574;
    wire [31:0] _6575;
    wire [29:0] _6570;
    wire [31:0] _6571;
    wire [30:0] _6566;
    wire [31:0] _6567;
    wire [15:0] _1614;
    wire [31:0] _1616;
    wire [23:0] _1610;
    wire [31:0] _1612;
    wire [27:0] _1606;
    wire [31:0] _1608;
    wire [29:0] _1602;
    wire [31:0] _1604;
    wire _1598;
    wire [31:0] _1601;
    wire _1597;
    wire [31:0] _1605;
    wire _1596;
    wire [31:0] _1609;
    wire _1595;
    wire [31:0] _1613;
    wire _1594;
    wire [31:0] _1617;
    wire [15:0] _1618;
    wire [15:0] _1619;
    wire [15:0] _6502;
    wire [15:0] _6497;
    wire [31:0] _6499;
    wire [23:0] _6493;
    wire [31:0] _6495;
    wire [27:0] _6489;
    wire [31:0] _6491;
    wire [29:0] _6485;
    wire [31:0] _6487;
    wire [30:0] _6481;
    wire [31:0] _6483;
    wire [31:0] _6480;
    wire _6478;
    wire [31:0] _6484;
    wire _6477;
    wire [31:0] _6488;
    wire _6476;
    wire [31:0] _6492;
    wire _6475;
    wire [31:0] _6496;
    wire _6474;
    wire [31:0] _6500;
    wire [15:0] _6501;
    wire [15:0] _6503;
    wire [15:0] _6470;
    wire [31:0] _6471;
    wire [23:0] _6466;
    wire [31:0] _6467;
    wire [27:0] _6462;
    wire [31:0] _6463;
    wire [29:0] _6458;
    wire [31:0] _6459;
    wire [30:0] _6454;
    wire [31:0] _6455;
    wire _1762;
    wire _1759;
    wire _1758;
    wire _1757;
    wire _1756;
    wire _1755;
    wire _1754;
    wire _1753;
    wire _1752;
    reg _1760;
    wire _1763;
    wire _1750;
    wire _1747;
    wire _1746;
    wire _1745;
    wire _1744;
    wire _1743;
    wire _1742;
    wire _1741;
    wire _1740;
    wire [2:0] _1739;
    reg _1748;
    wire _1751;
    wire _1736;
    wire _1733;
    wire _1732;
    wire _1731;
    wire _1730;
    wire _1729;
    wire _1728;
    wire _1727;
    wire _1726;
    wire [2:0] _1725;
    reg _1734;
    wire _1737;
    wire _1722;
    wire _1719;
    wire _1718;
    wire _1717;
    wire _1716;
    wire _1715;
    wire _1714;
    wire _1713;
    wire _1712;
    wire [2:0] _1711;
    reg _1720;
    wire _1723;
    wire _1708;
    wire _1705;
    wire _1704;
    wire _1703;
    wire _1702;
    wire _1701;
    wire _1700;
    wire _1699;
    wire _1698;
    wire [2:0] _1697;
    reg _1706;
    wire _1709;
    wire _1694;
    wire _1691;
    wire _1690;
    wire _1689;
    wire _1688;
    wire _1687;
    wire _1686;
    wire _1685;
    wire _1684;
    wire [2:0] _1683;
    reg _1692;
    wire _1695;
    wire _1680;
    wire _1677;
    wire _1676;
    wire _1675;
    wire _1674;
    wire _1673;
    wire _1672;
    wire _1671;
    wire _1670;
    wire [2:0] _1669;
    reg _1678;
    wire _1681;
    wire _1666;
    wire _1663;
    wire _1662;
    wire _1661;
    wire _1660;
    wire _1659;
    wire _1658;
    wire _1657;
    wire _1656;
    wire [2:0] _6433;
    wire _6430;
    wire _6428;
    wire _6431;
    wire _6432;
    wire [2:0] _6434;
    wire [2:0] _146;
    reg [2:0] cfg_t0_in_base;
    wire [2:0] _1655;
    reg _1664;
    wire _1667;
    wire [7:0] _1764;
    wire [15:0] _1765;
    wire [1:0] _1652;
    reg [15:0] _1773;
    wire [31:0] _6452;
    wire _6451;
    wire [31:0] _6456;
    wire _6450;
    wire [31:0] _6460;
    wire _6449;
    wire [31:0] _6464;
    wire _6448;
    wire [31:0] _6468;
    wire _6447;
    wire [31:0] _6472;
    wire [15:0] _6473;
    wire [15:0] _6504;
    wire [15:0] _6506;
    wire [15:0] _6445;
    wire _6440;
    wire [15:0] _6441;
    wire [15:0] _6442;
    wire _6438;
    wire [15:0] _6443;
    wire _6437;
    wire [15:0] _6446;
    wire _6436;
    wire [15:0] _6507;
    wire [15:0] _6508;
    wire [15:0] _6509;
    wire [15:0] _6510;
    wire [15:0] _6512;
    wire [15:0] _147;
    wire [15:0] _148;
    reg [15:0] t0_isr;
    wire [31:0] _6564;
    wire _6562;
    wire [31:0] _6568;
    wire _6561;
    wire [31:0] _6572;
    wire _6560;
    wire [31:0] _6576;
    wire _6559;
    wire [31:0] _6580;
    wire [4:0] _6536;
    wire [5:0] _6533;
    wire [5:0] _6532;
    wire [5:0] _6534;
    wire _6535;
    wire [4:0] _6538;
    wire [4:0] _6518;
    wire _6515;
    wire _6513;
    wire _6516;
    wire _6517;
    wire [4:0] _6519;
    wire [4:0] _149;
    reg [4:0] cfg_t0_threshold;
    wire [5:0] _1463;
    wire [4:0] _1458;
    wire [3:0] _1455;
    wire _1457;
    wire [4:0] _1460;
    wire [5:0] _1461;
    wire [5:0] _1454;
    wire [5:0] _1462;
    wire _1464;
    wire _1465;
    wire _1449;
    wire _1448;
    wire _1450;
    wire _1466;
    wire [4:0] _6540;
    wire _1424;
    wire [4:0] _6529;
    wire _6523;
    wire [4:0] _6525;
    wire [4:0] _6526;
    wire _6522;
    wire [4:0] _6527;
    wire _6521;
    wire [4:0] _6530;
    wire _6520;
    wire [4:0] _6541;
    wire [4:0] _6542;
    wire [4:0] _6543;
    wire [4:0] _6544;
    wire [4:0] _6546;
    wire [4:0] _150;
    wire [4:0] _151;
    reg [4:0] t0_isr_count;
    wire [4:0] _6557;
    wire _6558;
    wire [31:0] _6584;
    wire [15:0] _6585;
    wire [5:0] _6552;
    wire _6549;
    wire _6547;
    wire _6550;
    wire _6551;
    wire [5:0] _6553;
    wire [5:0] _152;
    reg [5:0] cfg_t0_shift;
    wire _1589;
    wire [15:0] _6613;
    wire _6555;
    wire [15:0] _6672;
    wire [15:0] _153;
    reg [15:0] t0_rx_mem_0;
    wire [1:0] _7324;
    wire _7321;
    wire _7318;
    wire _7319;
    wire _7314;
    wire _7310;
    wire _7308;
    wire _7311;
    wire _7312;
    wire _6683;
    wire _6684;
    wire _6680;
    wire _6677;
    wire _6673;
    wire _6674;
    wire _6675;
    wire _6678;
    wire _6681;
    wire _6685;
    wire _154;
    wire _7313;
    wire _7315;
    wire _6911;
    wire _7291;
    wire _7288;
    wire [3:0] _7264;
    wire [1:0] _7258;
    wire [3:0] _7259;
    wire _7253;
    wire [3:0] _7256;
    wire [5:0] _6691;
    wire _6688;
    wire _6686;
    wire _6689;
    wire _6690;
    wire [5:0] _6692;
    wire [5:0] _155;
    reg [5:0] cfg_t1_sideset;
    wire [1:0] _2940;
    wire _7252;
    wire [3:0] _7260;
    wire [3:0] _3529;
    wire [3:0] _7261;
    wire _3022;
    wire _6419;
    wire _6420;
    wire _6415;
    wire _6416;
    wire _6410;
    wire _6408;
    wire _6411;
    wire _6412;
    wire _6703;
    wire _6704;
    wire _6700;
    wire [6:0] _637;
    wire _6697;
    wire _6693;
    wire _6694;
    wire _1201;
    wire _1202;
    wire _6695;
    wire _6698;
    wire _6701;
    wire _6705;
    wire _156;
    wire _6413;
    wire _6417;
    wire _6421;
    wire [2:0] _6719;
    wire _948;
    wire _6713;
    wire _6711;
    wire _6709;
    wire _6707;
    wire _6708;
    wire _6710;
    wire _6712;
    wire _6714;
    wire _157;
    wire _949;
    wire [2:0] _6716;
    wire [2:0] _6717;
    wire [2:0] _6720;
    wire [2:0] _158;
    reg [2:0] t1_rx_level;
    wire _947;
    wire _2987;
    wire _2986;
    wire _2988;
    wire _2989;
    wire _2978;
    wire _2980;
    wire _2983;
    wire _2975;
    wire _2962;
    wire [5:0] _6012;
    wire [1:0] _6011;
    wire [7:0] _6013;
    wire [5:0] _7236;
    wire [7:0] _6726;
    wire _6723;
    wire _6721;
    wire _6724;
    wire _6725;
    wire [7:0] _6727;
    wire [7:0] _159;
    reg [7:0] cfg_t1_start;
    wire [1:0] _6741;
    wire [1:0] _6735;
    wire _6734;
    wire [1:0] _6736;
    wire _6732;
    wire [1:0] _6737;
    wire [1:0] _6738;
    wire [1:0] _6739;
    wire [1:0] _6740;
    wire [1:0] _6742;
    wire [1:0] _160;
    wire [1:0] _161;
    reg [1:0] t1_page;
    wire [7:0] _7237;
    wire [7:0] _6748;
    wire _6745;
    wire _6743;
    wire _6746;
    wire _6747;
    wire [7:0] _6749;
    wire [7:0] _162;
    reg [7:0] cfg_t1_timeout_vector;
    wire _7235;
    wire [7:0] _7238;
    wire [7:0] _7233;
    wire [15:0] _6758;
    wire [15:0] _6759;
    wire [15:0] _6760;
    wire [15:0] _6761;
    wire [15:0] _6763;
    wire [15:0] _163;
    wire [15:0] _164;
    reg [15:0] t1_wait_count;
    wire _6766;
    wire _6764;
    wire _6767;
    wire _6768;
    wire [15:0] _6769;
    wire [15:0] _165;
    reg [15:0] cfg_t1_timeout;
    wire _6755;
    wire _6752;
    wire _6751;
    wire _6753;
    wire _6754;
    wire _6756;
    wire _6771;
    wire _6773;
    wire _6774;
    wire _6775;
    wire _6777;
    wire _166;
    wire _167;
    reg t1_waiting;
    wire [15:0] _2971;
    wire _2973;
    wire _2964;
    wire _2974;
    wire _2960;
    wire _2958;
    wire _2957;
    wire _2956;
    wire _2955;
    wire _2954;
    wire _2953;
    wire _2952;
    wire _2951;
    wire [2:0] _2950;
    reg _2959;
    wire _2961;
    wire _7228;
    wire _7227;
    wire _7229;
    wire _7230;
    wire _7223;
    wire _7222;
    wire _7220;
    wire _7221;
    wire _7217;
    wire _7218;
    wire _7219;
    wire [15:0] _7202;
    wire _7200;
    wire [15:0] _7203;
    wire _7196;
    wire [15:0] _7197;
    wire _7191;
    wire [15:0] _7192;
    wire [15:0] _7193;
    wire _7187;
    wire [15:0] _7188;
    wire [15:0] _7147;
    wire [15:0] _7146;
    wire [15:0] _7145;
    wire _7142;
    wire [15:0] _7143;
    wire [15:0] _7170;
    wire _7168;
    wire [15:0] _7171;
    wire [1:0] _7161;
    wire _7163;
    wire [15:0] _7164;
    wire _3206;
    wire [1:0] _3207;
    wire [3:0] _3208;
    wire [7:0] _3209;
    wire [15:0] _3210;
    wire [31:0] _3211;
    wire _6780;
    wire _6778;
    wire _6781;
    wire _6782;
    wire [15:0] _6783;
    wire [15:0] _168;
    reg [15:0] cfg_t1_crc_init_lo;
    wire _6786;
    wire _6784;
    wire _6787;
    wire _6788;
    wire [15:0] _6789;
    wire [15:0] _169;
    reg [15:0] cfg_t1_crc_init_hi;
    wire [31:0] _6873;
    wire [15:0] _6870;
    wire [31:0] _6871;
    wire [31:0] _6872;
    wire [31:0] _6874;
    wire [31:0] _6875;
    wire _6868;
    wire [31:0] _6876;
    wire _6856;
    wire _6855;
    wire _6854;
    wire _6853;
    wire _6852;
    wire _6851;
    wire _6850;
    wire _6849;
    wire _6848;
    wire _6847;
    wire _6846;
    wire _6845;
    wire _6844;
    wire _6843;
    wire _6842;
    wire _6841;
    wire [4:0] _6839;
    wire [3:0] _6840;
    reg _6857;
    wire [15:0] _6835;
    wire [15:0] _3392;
    wire [31:0] _3393;
    wire [23:0] _3388;
    wire [31:0] _3389;
    wire [27:0] _3384;
    wire [31:0] _3385;
    wire [29:0] _3380;
    wire [31:0] _3381;
    wire [30:0] _3376;
    wire [31:0] _3377;
    wire [31:0] _3374;
    wire _3372;
    wire [31:0] _3378;
    wire _3371;
    wire [31:0] _3382;
    wire _3370;
    wire [31:0] _3386;
    wire _3369;
    wire [31:0] _3390;
    wire [4:0] _3367;
    wire _3368;
    wire [31:0] _3394;
    wire [15:0] _3395;
    wire [15:0] _3365;
    wire [15:0] _3396;
    wire [15:0] _6836;
    wire _6837;
    wire _6834;
    wire _6858;
    wire _6833;
    wire _6859;
    wire [1:0] _6860;
    wire [3:0] _6861;
    wire [7:0] _6862;
    wire [15:0] _6863;
    wire [31:0] _6864;
    wire _6792;
    wire _6790;
    wire _6793;
    wire _6794;
    wire [15:0] _6795;
    wire [15:0] _170;
    reg [15:0] cfg_t1_crc_poly_lo;
    wire _6798;
    wire _6796;
    wire _6799;
    wire _6800;
    wire [15:0] _6801;
    wire [15:0] _171;
    reg [15:0] cfg_t1_crc_poly_hi;
    wire [31:0] _6832;
    wire [31:0] _6865;
    wire [30:0] _6830;
    wire [31:0] _6831;
    wire [31:0] _6866;
    wire _6826;
    wire _6824;
    wire _6822;
    wire _6827;
    wire _6810;
    wire _6811;
    wire _6808;
    wire _6813;
    wire _6814;
    wire _6806;
    wire _6815;
    wire _6816;
    wire _6817;
    wire _6818;
    wire _6820;
    wire _172;
    wire _173;
    reg t1_crc_run;
    wire _6821;
    wire _6828;
    wire [31:0] _6867;
    wire [31:0] _6877;
    wire [31:0] _6878;
    wire [31:0] _6879;
    wire [31:0] _6880;
    wire [31:0] _174;
    wire [31:0] _175;
    reg [31:0] t1_crc;
    wire [31:0] _3212;
    wire [15:0] _3213;
    wire [15:0] _7049;
    wire [31:0] _7051;
    wire [23:0] _7045;
    wire [31:0] _7047;
    wire [27:0] _7041;
    wire [31:0] _7043;
    wire [29:0] _7037;
    wire [31:0] _7039;
    wire [30:0] _7033;
    wire [31:0] _7035;
    wire [31:0] _7032;
    wire _7030;
    wire [31:0] _7036;
    wire _7029;
    wire [31:0] _7040;
    wire _7028;
    wire [31:0] _7044;
    wire _7027;
    wire [31:0] _7048;
    wire _7026;
    wire [31:0] _7052;
    wire [15:0] _7053;
    wire [15:0] _7022;
    wire [31:0] _7023;
    wire [23:0] _7018;
    wire [31:0] _7019;
    wire [27:0] _7014;
    wire [31:0] _7015;
    wire [29:0] _7010;
    wire [31:0] _7011;
    wire [30:0] _7006;
    wire [31:0] _7007;
    wire [31:0] _7004;
    wire _7002;
    wire [31:0] _7008;
    wire _7001;
    wire [31:0] _7012;
    wire _7000;
    wire [31:0] _7016;
    wire _6999;
    wire [31:0] _7020;
    wire _6998;
    wire [31:0] _7024;
    wire [15:0] _7025;
    wire _3338;
    wire [15:0] _7054;
    wire [15:0] _7055;
    wire [15:0] _6996;
    wire _6992;
    wire [15:0] _6993;
    wire [15:0] _6994;
    wire _6991;
    wire [15:0] _6995;
    wire _6990;
    wire [15:0] _6997;
    wire _6989;
    wire [15:0] _7056;
    wire _6984;
    wire _6985;
    reg [15:0] t1_tx_mem_3;
    wire _6978;
    wire _6979;
    reg [15:0] t1_tx_mem_2;
    wire _6972;
    wire _6973;
    reg [15:0] t1_tx_mem_1;
    wire [1:0] _6909;
    wire [1:0] _6910;
    wire [1:0] _176;
    reg [1:0] t1_tx_wr;
    wire _6966;
    wire _6967;
    wire [15:0] _177;
    wire [15:0] _6961;
    wire [15:0] _6962;
    reg [15:0] t1_tx_mem_0;
    wire [1:0] _6917;
    wire [1:0] _6918;
    wire [1:0] _178;
    reg [1:0] t1_tx_rd;
    reg [15:0] _6987;
    wire _2982;
    wire _6920;
    wire [4:0] _6947;
    wire [5:0] _6944;
    wire [5:0] _6943;
    wire [5:0] _6945;
    wire _6946;
    wire [4:0] _6949;
    wire _6950;
    wire _6951;
    wire _6939;
    wire _6940;
    wire _6941;
    wire _6952;
    wire _6953;
    wire [4:0] _6955;
    wire [4:0] _6936;
    wire _6930;
    wire [4:0] _6932;
    wire [4:0] _6933;
    wire _6928;
    wire [4:0] _6934;
    wire _6927;
    wire [4:0] _6937;
    wire _6925;
    wire [4:0] _6956;
    wire [4:0] _6923;
    wire [4:0] _6957;
    wire [4:0] _6958;
    wire [4:0] _6959;
    wire [4:0] _6960;
    wire [4:0] _179;
    wire [4:0] _180;
    reg [4:0] t1_osr_count;
    wire _2998;
    wire _2999;
    wire _2993;
    wire _2992;
    wire _2994;
    wire _3000;
    wire _6919;
    wire _6921;
    wire [15:0] _6988;
    wire [15:0] _7057;
    wire [15:0] _7058;
    wire [15:0] _7059;
    wire [15:0] _7061;
    wire [15:0] _181;
    wire [15:0] _182;
    reg [15:0] t1_osr;
    wire [15:0] _3359;
    wire [31:0] _3361;
    wire [23:0] _3355;
    wire [31:0] _3357;
    wire [27:0] _3351;
    wire [31:0] _3353;
    wire [29:0] _3347;
    wire [31:0] _3349;
    wire _3343;
    wire [31:0] _3346;
    wire _3342;
    wire [31:0] _3350;
    wire _3341;
    wire [31:0] _3354;
    wire _3340;
    wire [31:0] _3358;
    wire _3339;
    wire [31:0] _3362;
    wire [15:0] _3363;
    wire [15:0] _3364;
    wire [15:0] _6353;
    wire [15:0] _6348;
    wire [31:0] _6350;
    wire [23:0] _6344;
    wire [31:0] _6346;
    wire [27:0] _6340;
    wire [31:0] _6342;
    wire [29:0] _6336;
    wire [31:0] _6338;
    wire [30:0] _6332;
    wire [31:0] _6334;
    wire [31:0] _6331;
    wire _6329;
    wire [31:0] _6335;
    wire _6328;
    wire [31:0] _6339;
    wire _6327;
    wire [31:0] _6343;
    wire _6326;
    wire [31:0] _6347;
    wire _6325;
    wire [31:0] _6351;
    wire [15:0] _6352;
    wire [15:0] _6354;
    wire [15:0] _6321;
    wire [31:0] _6322;
    wire [23:0] _6317;
    wire [31:0] _6318;
    wire [27:0] _6313;
    wire [31:0] _6314;
    wire [29:0] _6309;
    wire [31:0] _6310;
    wire [30:0] _6305;
    wire [31:0] _6306;
    wire _6297;
    wire _6294;
    wire _6293;
    wire _6292;
    wire _6291;
    wire _6290;
    wire _6289;
    wire _6288;
    wire _6287;
    reg _6295;
    wire _6298;
    wire _6285;
    wire _6282;
    wire _6281;
    wire _6280;
    wire _6279;
    wire _6278;
    wire _6277;
    wire _6276;
    wire _6275;
    wire [2:0] _6274;
    reg _6283;
    wire _6286;
    wire _6271;
    wire _6268;
    wire _6267;
    wire _6266;
    wire _6265;
    wire _6264;
    wire _6263;
    wire _6262;
    wire _6261;
    wire [2:0] _6260;
    reg _6269;
    wire _6272;
    wire _6257;
    wire _6254;
    wire _6253;
    wire _6252;
    wire _6251;
    wire _6250;
    wire _6249;
    wire _6248;
    wire _6247;
    wire [2:0] _6246;
    reg _6255;
    wire _6258;
    wire _6243;
    wire _6240;
    wire _6239;
    wire _6238;
    wire _6237;
    wire _6236;
    wire _6235;
    wire _6234;
    wire _6233;
    wire [2:0] _6232;
    reg _6241;
    wire _6244;
    wire _6229;
    wire _6226;
    wire _6225;
    wire _6224;
    wire _6223;
    wire _6222;
    wire _6221;
    wire _6220;
    wire _6219;
    wire [2:0] _6218;
    reg _6227;
    wire _6230;
    wire _6215;
    wire _6212;
    wire _6211;
    wire _6210;
    wire _6209;
    wire _6208;
    wire _6207;
    wire _6206;
    wire _6205;
    wire [2:0] _6204;
    reg _6213;
    wire _6216;
    wire _6201;
    wire _6198;
    wire _6197;
    wire _6196;
    wire _6195;
    wire _6194;
    wire _6193;
    wire _6192;
    wire _6191;
    wire [2:0] _7067;
    wire [6:0] _7063;
    wire _7064;
    wire _7062;
    wire _7065;
    wire _7066;
    wire [2:0] _7068;
    wire [2:0] _183;
    reg [2:0] cfg_t1_in_base;
    wire [2:0] _6190;
    reg _6199;
    wire _6202;
    wire [7:0] _6299;
    wire [15:0] _6300;
    wire [1:0] _6187;
    reg [15:0] _6302;
    wire [31:0] _6303;
    wire _6186;
    wire [31:0] _6307;
    wire _6185;
    wire [31:0] _6311;
    wire _6184;
    wire [31:0] _6315;
    wire _6183;
    wire [31:0] _6319;
    wire _6182;
    wire [31:0] _6323;
    wire [15:0] _6324;
    wire _6107;
    wire [15:0] _6355;
    wire [4:0] _7074;
    wire [6:0] _7070;
    wire _7071;
    wire _7069;
    wire _7072;
    wire _7073;
    wire [4:0] _7075;
    wire [4:0] _184;
    reg [4:0] cfg_t1_threshold;
    wire [5:0] _3018;
    wire [5:0] _3016;
    wire [4:0] _6172;
    wire [4:0] _3013;
    wire [3:0] _3010;
    wire _3012;
    wire [4:0] _3015;
    wire [5:0] _6169;
    wire [5:0] _6168;
    wire [5:0] _6170;
    wire _6171;
    wire [4:0] _6174;
    wire [4:0] _7090;
    wire [4:0] _7087;
    wire _7081;
    wire [4:0] _7083;
    wire [4:0] _7084;
    wire _7079;
    wire [4:0] _7085;
    wire _7078;
    wire [4:0] _7088;
    wire _7077;
    wire [4:0] _7091;
    wire [4:0] _7092;
    wire [4:0] _7093;
    wire [4:0] _7094;
    wire [4:0] _7096;
    wire [4:0] _185;
    wire [4:0] _186;
    reg [4:0] t1_isr_count;
    wire [5:0] _3009;
    wire [5:0] _3017;
    wire _3019;
    wire _3020;
    wire [5:0] _7102;
    wire [6:0] _7098;
    wire _7099;
    wire _7097;
    wire _7100;
    wire _7101;
    wire [5:0] _7103;
    wire [5:0] _187;
    reg [5:0] cfg_t1_shift;
    wire _3004;
    wire _3003;
    wire _3005;
    wire _3021;
    wire [15:0] _7115;
    wire _2979;
    wire [15:0] _7112;
    wire _7107;
    wire [15:0] _7108;
    wire [15:0] _7109;
    wire _7106;
    wire [15:0] _7110;
    wire _7105;
    wire [15:0] _7113;
    wire _7104;
    wire [15:0] _7116;
    wire [15:0] _7117;
    wire [15:0] _7118;
    wire [15:0] _7119;
    wire [15:0] _7121;
    wire [15:0] _188;
    wire [15:0] _189;
    reg [15:0] t1_isr;
    wire [15:0] _3195;
    reg [15:0] _3214;
    wire _7157;
    wire [15:0] _7158;
    wire [2:0] _3039;
    wire _3041;
    wire [2:0] _3036;
    wire _3038;
    wire _3042;
    wire [15:0] _7159;
    wire [4:0] _3062;
    wire [15:0] _3063;
    wire [1:0] _3050;
    wire _7153;
    wire [15:0] _7154;
    wire [15:0] _7149;
    wire [15:0] _7150;
    wire _7128;
    wire [15:0] _7151;
    wire _7126;
    wire [15:0] _7155;
    wire _7125;
    wire [15:0] _7160;
    wire _7124;
    wire [15:0] _7165;
    wire _7123;
    wire [15:0] _7172;
    wire [15:0] _7173;
    wire [15:0] _7174;
    wire [15:0] _7175;
    wire [15:0] _7177;
    wire [15:0] _190;
    wire [15:0] _191;
    reg [15:0] t1_y;
    wire [15:0] _7141;
    wire [15:0] _7144;
    wire [2:0] _7139;
    wire [1:0] _7140;
    reg [15:0] _7148;
    wire _7137;
    wire [15:0] _7183;
    wire _7134;
    wire _7135;
    wire [2:0] _7129;
    wire _7131;
    wire _7132;
    wire _7136;
    wire [15:0] _7184;
    wire _7182;
    wire [15:0] _7185;
    wire _7181;
    wire [15:0] _7189;
    wire _7180;
    wire [15:0] _7194;
    wire _7179;
    wire [15:0] _7198;
    wire _7178;
    wire [15:0] _7204;
    wire [15:0] _7205;
    wire [15:0] _7206;
    wire [15:0] _7207;
    wire [15:0] _7209;
    wire [15:0] _192;
    wire [15:0] _193;
    reg [15:0] t1_x;
    wire _7213;
    wire _7214;
    wire _7215;
    wire [2:0] _7166;
    reg _7224;
    wire _7211;
    wire _7225;
    wire _7231;
    wire [7:0] _7239;
    reg [7:0] t1_pc;
    wire [7:0] _7240;
    wire [7:0] _7241;
    wire [7:0] _7242;
    wire [7:0] _7243;
    wire [7:0] _194;
    wire [7:0] _195;
    wire [7:0] _7245;
    wire _7244;
    wire [15:0] _7251;
    wire [15:0] _196;
    wire [2:0] _2947;
    wire _2949;
    wire _2963;
    wire _2976;
    wire _2984;
    wire _2990;
    wire _3001;
    wire _3023;
    wire _3024;
    wire _3025;
    wire [3:0] _7262;
    wire _2933;
    wire _2934;
    wire [3:0] _7265;
    wire _2928;
    wire [3:0] _7266;
    wire _2922;
    wire [3:0] _7268;
    wire [3:0] _197;
    wire [3:0] _198;
    reg [3:0] t1_delay_left;
    wire _2945;
    wire [15:0] _7281;
    wire [6:0] _7270;
    wire _7271;
    wire _7269;
    wire _7272;
    wire _7273;
    wire [15:0] _7274;
    wire [15:0] _199;
    reg [15:0] cfg_t1_clkdiv;
    wire _7279;
    wire [15:0] _7283;
    wire [15:0] _7277;
    wire [15:0] _7284;
    wire _7275;
    wire [15:0] _7286;
    wire [15:0] _200;
    reg [15:0] t1_div_count;
    wire _2927;
    wire _2915;
    wire _2914;
    wire _2916;
    reg t1_loaded;
    wire _2920;
    wire _2913;
    wire _2921;
    wire _2943;
    wire _2946;
    wire _7289;
    wire _7290;
    wire _7292;
    wire _7293;
    wire _7294;
    wire _201;
    wire _6912;
    wire [2:0] _7299;
    wire _6903;
    wire _6898;
    wire _6893;
    wire _6891;
    wire _6894;
    wire _6895;
    wire _2113;
    wire [6:0] _6886;
    wire _6887;
    wire _6885;
    wire _6888;
    wire _6889;
    wire _6896;
    wire _6899;
    wire _6882;
    wire _6883;
    wire _6884;
    wire _6900;
    wire _6904;
    wire [2:0] _7296;
    wire [2:0] _7297;
    wire [2:0] _7300;
    wire [2:0] _202;
    reg [2:0] t1_tx_level;
    wire _6902;
    wire _7305;
    wire _7303;
    wire _7304;
    wire _7306;
    wire _203;
    wire _7316;
    wire _7320;
    wire _7322;
    wire [1:0] _7325;
    wire [1:0] _204;
    reg [1:0] t0_rx_rd;
    reg [15:0] _754;
    reg [15:0] _7384;
    wire [15:0] _7382;
    wire [7:0] _7364;
    wire _7362;
    wire [7:0] _7365;
    wire [7:0] _7367;
    wire [7:0] _7368;
    wire [7:0] _205;
    reg [7:0] cap_delta;
    wire _7358;
    wire [7:0] _7349;
    wire [7:0] _7370;
    wire [7:0] _7371;
    wire [7:0] _206;
    reg [7:0] cap_prev;
    wire [7:0] _7348;
    wire [7:0] _7350;
    wire _7352;
    wire _7353;
    wire _7359;
    wire _7342;
    wire _7340;
    wire _7339;
    wire _7338;
    wire _7337;
    wire _7336;
    wire _7335;
    wire _7334;
    wire _7333;
    wire [2:0] _7332;
    reg _7341;
    wire _7343;
    wire [12:0] _7376;
    wire [6:0] _7373;
    wire _7374;
    wire _7372;
    wire _7375;
    wire [12:0] _7377;
    wire [12:0] _207;
    reg [12:0] cfg_cap_ctrl;
    wire _7330;
    wire _7331;
    wire _7344;
    wire _7378;
    wire _7379;
    wire _208;
    reg cap_triggered;
    wire _7360;
    wire _7327;
    wire _7328;
    wire _7329;
    wire _7361;
    wire [15:0] _7383;
    wire [15:0] _7385;
    wire [9:0] _7381;
    wire _7380;
    wire [15:0] _7391;
    wire [15:0] _209;
    wire [15:0] _210;
    wire [15:0] _7456;
    reg [15:0] t3_tx_mem_0;
    wire [1:0] _7398;
    wire [1:0] _7399;
    wire [1:0] _211;
    reg [1:0] t3_tx_rd;
    reg [15:0] _7481;
    wire _7392;
    wire _7404;
    wire _7401;
    wire _7402;
    wire _7403;
    wire _7405;
    wire _7423;
    wire _7426;
    wire _212;
    wire _7393;
    wire [2:0] _7431;
    wire _4920;
    wire _4921;
    wire _4914;
    wire _4912;
    wire _4915;
    wire _4916;
    wire _4908;
    wire _4906;
    wire _4909;
    wire _4910;
    wire _4917;
    wire _4904;
    wire _4905;
    wire _4918;
    wire _4922;
    wire [2:0] _7428;
    wire [2:0] _7429;
    wire [2:0] _7432;
    wire [2:0] _213;
    reg [2:0] t3_tx_level;
    wire _4510;
    wire _7421;
    wire [4:0] _7415;
    wire [5:0] _7412;
    wire [5:0] _7411;
    wire [5:0] _7413;
    wire _7414;
    wire [4:0] _7417;
    wire _7418;
    wire _7419;
    wire _7407;
    wire _7408;
    wire _7409;
    wire _7420;
    wire _7422;
    wire [4:0] _7450;
    wire [4:0] _7447;
    wire _7441;
    wire [4:0] _7443;
    wire [4:0] _7444;
    wire _7439;
    wire [4:0] _7445;
    wire _7438;
    wire [4:0] _7448;
    wire _7436;
    wire [4:0] _7451;
    wire [4:0] _7434;
    wire [4:0] _7452;
    wire [4:0] _7453;
    wire [4:0] _7454;
    wire [4:0] _7455;
    wire [4:0] _214;
    wire [4:0] _215;
    reg [4:0] t3_osr_count;
    wire _4526;
    wire _4527;
    wire _4521;
    wire _4520;
    wire _4522;
    wire _4528;
    wire _7424;
    wire _7425;
    wire [15:0] _7482;
    wire [15:0] _7563;
    wire [15:0] _7564;
    wire [15:0] _7565;
    wire [15:0] _7567;
    wire [15:0] _216;
    wire [15:0] _217;
    reg [15:0] t3_osr;
    wire [15:0] _4697;
    wire [31:0] _4699;
    wire [23:0] _4693;
    wire [31:0] _4695;
    wire [27:0] _4689;
    wire [31:0] _4691;
    wire [29:0] _4685;
    wire [31:0] _4687;
    wire _4681;
    wire [31:0] _4684;
    wire _4680;
    wire [31:0] _4688;
    wire _4679;
    wire [31:0] _4692;
    wire _4678;
    wire [31:0] _4696;
    wire _4677;
    wire [31:0] _4700;
    wire [15:0] _4701;
    wire [15:0] _4702;
    wire [15:0] _5066;
    wire [15:0] _5061;
    wire [31:0] _5063;
    wire [23:0] _5057;
    wire [31:0] _5059;
    wire [27:0] _5053;
    wire [31:0] _5055;
    wire [29:0] _5049;
    wire [31:0] _5051;
    wire [30:0] _5045;
    wire [31:0] _5047;
    wire [31:0] _5044;
    wire _5042;
    wire [31:0] _5048;
    wire _5041;
    wire [31:0] _5052;
    wire _5040;
    wire [31:0] _5056;
    wire _5039;
    wire [31:0] _5060;
    wire _5038;
    wire [31:0] _5064;
    wire [15:0] _5065;
    wire [15:0] _5067;
    wire [15:0] _5034;
    wire [31:0] _5035;
    wire [23:0] _5030;
    wire [31:0] _5031;
    wire [27:0] _5026;
    wire [31:0] _5027;
    wire [29:0] _5022;
    wire [31:0] _5023;
    wire [30:0] _5018;
    wire [31:0] _5019;
    wire _4845;
    wire _4842;
    wire _4841;
    wire _4840;
    wire _4839;
    wire _4838;
    wire _4837;
    wire _4836;
    wire _4835;
    reg _4843;
    wire _4846;
    wire _4833;
    wire _4830;
    wire _4829;
    wire _4828;
    wire _4827;
    wire _4826;
    wire _4825;
    wire _4824;
    wire _4823;
    wire [2:0] _4822;
    reg _4831;
    wire _4834;
    wire _4819;
    wire _4816;
    wire _4815;
    wire _4814;
    wire _4813;
    wire _4812;
    wire _4811;
    wire _4810;
    wire _4809;
    wire [2:0] _4808;
    reg _4817;
    wire _4820;
    wire _4805;
    wire _4802;
    wire _4801;
    wire _4800;
    wire _4799;
    wire _4798;
    wire _4797;
    wire _4796;
    wire _4795;
    wire [2:0] _4794;
    reg _4803;
    wire _4806;
    wire _4791;
    wire _4788;
    wire _4787;
    wire _4786;
    wire _4785;
    wire _4784;
    wire _4783;
    wire _4782;
    wire _4781;
    wire [2:0] _4780;
    reg _4789;
    wire _4792;
    wire _4777;
    wire _4774;
    wire _4773;
    wire _4772;
    wire _4771;
    wire _4770;
    wire _4769;
    wire _4768;
    wire _4767;
    wire [2:0] _4766;
    reg _4775;
    wire _4778;
    wire _4763;
    wire _4760;
    wire _4759;
    wire _4758;
    wire _4757;
    wire _4756;
    wire _4755;
    wire _4754;
    wire _4753;
    wire [2:0] _4752;
    reg _4761;
    wire _4764;
    wire _4749;
    wire _4746;
    wire _4745;
    wire _4744;
    wire _4743;
    wire _4742;
    wire _4741;
    wire _4740;
    wire _4739;
    wire [2:0] _7573;
    wire _7570;
    wire _7568;
    wire _7571;
    wire _7572;
    wire [2:0] _7574;
    wire [2:0] _218;
    reg [2:0] cfg_t3_in_base;
    wire [2:0] _4738;
    reg _4747;
    wire _4750;
    wire [7:0] _4847;
    wire [15:0] _4848;
    wire [1:0] _4735;
    reg [15:0] _4856;
    wire [31:0] _5016;
    wire _5015;
    wire [31:0] _5020;
    wire _5014;
    wire [31:0] _5024;
    wire _5013;
    wire [31:0] _5028;
    wire _5012;
    wire [31:0] _5032;
    wire _5011;
    wire [31:0] _5036;
    wire [15:0] _5037;
    wire _4672;
    wire [15:0] _5068;
    wire [4:0] _7580;
    wire _7577;
    wire _7575;
    wire _7578;
    wire _7579;
    wire [4:0] _7581;
    wire [4:0] _219;
    reg [4:0] cfg_t3_threshold;
    wire [5:0] _4546;
    wire [5:0] _4544;
    wire [4:0] _5001;
    wire [4:0] _4541;
    wire [3:0] _4538;
    wire _4540;
    wire [4:0] _4543;
    wire [5:0] _4998;
    wire [5:0] _4997;
    wire [5:0] _4999;
    wire _5000;
    wire [4:0] _5003;
    wire [4:0] _7596;
    wire [4:0] _7593;
    wire _7587;
    wire [4:0] _7589;
    wire [4:0] _7590;
    wire _7585;
    wire [4:0] _7591;
    wire _7584;
    wire [4:0] _7594;
    wire _7583;
    wire [4:0] _7597;
    wire [4:0] _7598;
    wire [4:0] _7599;
    wire [4:0] _7600;
    wire [4:0] _7602;
    wire [4:0] _220;
    wire [4:0] _221;
    reg [4:0] t3_isr_count;
    wire [5:0] _4537;
    wire [5:0] _4545;
    wire _4547;
    wire _4548;
    wire [5:0] _7608;
    wire _7605;
    wire _7603;
    wire _7606;
    wire _7607;
    wire [5:0] _7609;
    wire [5:0] _222;
    reg [5:0] cfg_t3_shift;
    wire _4532;
    wire _4531;
    wire _4533;
    wire _4549;
    wire [15:0] _7621;
    wire _4507;
    wire [15:0] _7618;
    wire _7613;
    wire [15:0] _7614;
    wire [15:0] _7615;
    wire _7612;
    wire [15:0] _7616;
    wire _7611;
    wire [15:0] _7619;
    wire _7610;
    wire [15:0] _7622;
    wire [15:0] _7623;
    wire [15:0] _7624;
    wire [15:0] _7625;
    wire [15:0] _7627;
    wire [15:0] _223;
    wire [15:0] _224;
    reg [15:0] t3_isr;
    wire [15:0] _7488;
    reg [15:0] _7498;
    wire _7666;
    wire [15:0] _7667;
    wire [2:0] _4637;
    wire _4639;
    wire [2:0] _4634;
    wire _4636;
    wire _4640;
    wire [15:0] _7668;
    wire [4:0] _7661;
    wire [15:0] _7662;
    wire [1:0] _4559;
    wire _7659;
    wire [15:0] _7663;
    wire [15:0] _7655;
    wire [15:0] _7656;
    wire _7634;
    wire [15:0] _7657;
    wire _7632;
    wire [15:0] _7664;
    wire _7631;
    wire [15:0] _7669;
    wire _7630;
    wire [15:0] _7674;
    wire _7629;
    wire [15:0] _7681;
    wire [15:0] _7682;
    wire [15:0] _7683;
    wire [15:0] _7684;
    wire [15:0] _7686;
    wire [15:0] _225;
    wire [15:0] _226;
    reg [15:0] t3_y;
    wire [15:0] _7647;
    wire [15:0] _7650;
    wire [2:0] _7645;
    wire [1:0] _7646;
    reg [15:0] _7654;
    wire _7643;
    wire [15:0] _7692;
    wire _7640;
    wire _7641;
    wire [2:0] _7635;
    wire _7637;
    wire _7638;
    wire _7642;
    wire [15:0] _7693;
    wire _7691;
    wire [15:0] _7694;
    wire _7690;
    wire [15:0] _7698;
    wire _7689;
    wire [15:0] _7703;
    wire _7688;
    wire [15:0] _7707;
    wire _7687;
    wire [15:0] _7713;
    wire [15:0] _7714;
    wire [15:0] _7715;
    wire [15:0] _7716;
    wire [15:0] _7718;
    wire [15:0] _227;
    wire [15:0] _228;
    reg [15:0] t3_x;
    wire _7722;
    wire _7723;
    wire _7724;
    wire [2:0] _7675;
    reg _7733;
    wire _7720;
    wire _7734;
    wire _7740;
    wire [7:0] _7748;
    reg [7:0] t3_pc;
    wire [7:0] _7749;
    wire [7:0] _7750;
    wire [7:0] _7751;
    wire [7:0] _7752;
    wire [7:0] _229;
    wire [7:0] _230;
    wire [7:0] _7754;
    wire _7753;
    wire [15:0] _7760;
    wire [15:0] _231;
    wire [2:0] _4475;
    wire _4477;
    wire _4491;
    wire _4504;
    wire _4512;
    wire _4518;
    wire _4529;
    wire _4551;
    wire _4552;
    wire _4473;
    wire _4471;
    wire _4474;
    wire _4553;
    wire [3:0] _7773;
    wire [3:0] _7776;
    wire [3:0] _7777;
    wire [3:0] _7779;
    wire [3:0] _232;
    wire [3:0] _233;
    reg [3:0] t3_delay_left;
    wire _4469;
    wire _4470;
    wire [7:0] _8352;
    wire [15:0] _7792;
    wire _2081;
    wire _7782;
    wire _7780;
    wire _7783;
    wire _7784;
    wire [15:0] _7785;
    wire [15:0] _234;
    reg [15:0] cfg_t3_clkdiv;
    wire _7790;
    wire [15:0] _7794;
    wire [15:0] _7788;
    wire [15:0] _7795;
    wire _7786;
    wire [15:0] _7797;
    wire [15:0] _235;
    reg [15:0] t3_div_count;
    wire _4463;
    wire _4464;
    wire [7:0] _8353;
    wire _4451;
    wire _4450;
    wire _4452;
    reg t3_loaded;
    wire _4456;
    wire _4449;
    wire _4457;
    wire _4458;
    wire [7:0] _8354;
    wire [7:0] _236;
    wire [7:0] _237;
    reg [7:0] pin_out;
    wire _1277;
    wire [7:0] _1273;
    reg [7:0] pins_sync1;
    reg [7:0] pins_sync2;
    wire [7:0] _1274;
    wire [7:0] _8359;
    wire [6:0] _8356;
    wire _8357;
    wire _8355;
    wire _8358;
    wire [7:0] _8360;
    wire [7:0] _238;
    reg [7:0] cfg_sync_bypass;
    wire [7:0] _240;
    wire [7:0] _1267;
    wire [7:0] _1275;
    wire _1276;
    wire [6:0] _8362;
    wire _8363;
    wire _8361;
    wire _8364;
    wire [15:0] _8365;
    wire [15:0] _241;
    reg [15:0] cfg_pin_modes;
    wire [1:0] _1266;
    reg _1279;
    wire [7:0] _1315;
    wire _1316;
    wire _1264;
    wire _1265;
    wire _1320;
    wire [6:0] _8367;
    wire _8368;
    wire _8366;
    wire _8369;
    wire [15:0] _8370;
    wire [15:0] _242;
    reg [15:0] cfg_smp_pre;
    wire [2:0] _1258;
    wire [2:0] _1257;
    wire [2:0] _1259;
    wire _1261;
    wire [8:0] _8375;
    wire [6:0] _8372;
    wire _8373;
    wire _8371;
    wire _8374;
    wire [8:0] _8376;
    wire [8:0] _243;
    reg [8:0] cfg_smp_ctrl;
    wire _1256;
    wire _1262;
    wire _1324;
    wire [7:0] _1395;
    wire [15:0] _2247;
    reg [15:0] _2260;
    wire _8412;
    wire [15:0] _8413;
    wire [2:0] _1554;
    wire _1556;
    wire [2:0] _1551;
    wire _1553;
    wire _1557;
    wire [15:0] _8414;
    wire [4:0] _2387;
    wire [15:0] _2388;
    wire [1:0] _1476;
    wire _8408;
    wire [15:0] _8409;
    wire [15:0] _8404;
    wire [15:0] _8405;
    wire _8383;
    wire [15:0] _8406;
    wire _8381;
    wire [15:0] _8410;
    wire _8380;
    wire [15:0] _8415;
    wire _8379;
    wire [15:0] _8420;
    wire _8378;
    wire [15:0] _8427;
    wire [15:0] _8428;
    wire [15:0] _8429;
    wire [15:0] _8430;
    wire [15:0] _8432;
    wire [15:0] _244;
    wire [15:0] _245;
    reg [15:0] t0_y;
    wire [15:0] _8396;
    wire [15:0] _8399;
    wire [2:0] _8394;
    wire [1:0] _8395;
    reg [15:0] _8403;
    wire _8392;
    wire [15:0] _8438;
    wire _8389;
    wire _8390;
    wire [2:0] _8384;
    wire _8386;
    wire _8387;
    wire _8391;
    wire [15:0] _8439;
    wire _8437;
    wire [15:0] _8440;
    wire _8436;
    wire [15:0] _8444;
    wire _8435;
    wire [15:0] _8449;
    wire _8434;
    wire [15:0] _8453;
    wire _8433;
    wire [15:0] _8459;
    wire [15:0] _8460;
    wire [15:0] _8461;
    wire [15:0] _8462;
    wire [15:0] _8464;
    wire [15:0] _246;
    wire [15:0] _247;
    reg [15:0] t0_x;
    wire _8468;
    wire _8469;
    wire _8470;
    wire [2:0] _8421;
    reg _8479;
    wire _8466;
    wire _8480;
    wire _8486;
    wire [7:0] _8494;
    reg [7:0] t0_pc;
    wire [7:0] _8495;
    wire [7:0] _8496;
    wire [7:0] _8497;
    wire [7:0] _8498;
    wire [7:0] _248;
    wire [7:0] _249;
    wire [7:0] _8500;
    wire _8499;
    wire [15:0] _8506;
    wire [15:0] _250;
    wire [2:0] _1252;
    wire _1254;
    wire _1408;
    wire _1421;
    wire _1429;
    wire _1435;
    wire _1446;
    wire _1468;
    wire _1469;
    wire _1470;
    wire [3:0] _8517;
    wire _1246;
    wire _1247;
    wire [3:0] _8520;
    wire _1241;
    wire [3:0] _8521;
    wire _1235;
    wire [3:0] _8523;
    wire [3:0] _251;
    wire [3:0] _252;
    reg [3:0] t0_delay_left;
    wire _1250;
    wire [15:0] _8542;
    wire _8528;
    wire [6:0] _8525;
    wire _8526;
    wire _8524;
    wire _8527;
    wire _8529;
    wire _253;
    reg cfg_pair;
    wire _1214;
    wire _8532;
    wire _8530;
    wire _8533;
    wire _8534;
    wire [15:0] _8535;
    wire [15:0] _254;
    reg [15:0] cfg_t0_clkdiv;
    wire _8540;
    wire [15:0] _8544;
    wire [15:0] _8538;
    wire [15:0] _8545;
    wire _8536;
    wire [15:0] _8547;
    wire [15:0] _255;
    reg [15:0] t0_div_count;
    wire _1240;
    wire _1228;
    wire [7:0] _860;
    wire [7:0] _8552;
    wire [6:0] _8549;
    wire _8550;
    wire _8548;
    wire _8551;
    wire [7:0] _8553;
    wire [7:0] _256;
    reg [7:0] cfg_load;
    wire [3:0] _1225;
    wire [6:0] _1220;
    wire _1221;
    wire _1219;
    wire _1222;
    wire [1:0] _1223;
    wire [3:0] _1224;
    wire [3:0] _1226;
    wire _1227;
    wire _1229;
    reg t0_loaded;
    wire _1233;
    wire _1218;
    wire _1234;
    wire _1248;
    wire _1251;
    wire _8556;
    wire _8558;
    wire _8560;
    wire _8562;
    wire _257;
    wire _728;
    wire [2:0] _8564;
    wire [2:0] _8565;
    wire [2:0] _8568;
    wire [2:0] _258;
    reg [2:0] t0_rx_level;
    wire _7302;
    reg _8585;
    wire _8586;
    wire [1:0] _2124;
    wire _8581;
    wire [4:0] _8573;
    wire _8571;
    wire _8569;
    wire _8572;
    wire [4:0] _8574;
    wire [4:0] _259;
    reg [4:0] cfg_ctrl;
    wire _6897;
    wire _8582;
    wire _8583;
    wire _8577;
    wire _8578;
    wire _8576;
    wire _8579;
    wire _8584;
    wire _8587;
    wire _260;
    wire _8588;
    wire _8596;
    wire _261;
    reg buf_wrote;
    wire _8611;
    wire [9:0] _8601;
    wire [6:0] _8598;
    wire _8599;
    wire _8597;
    wire _8600;
    wire [9:0] _8602;
    wire [9:0] _262;
    reg [9:0] cfg_buf_end;
    wire _8605;
    wire _8606;
    wire _8604;
    wire _8607;
    wire _8612;
    wire _8617;
    wire _8620;
    wire _263;
    wire _8625;
    wire _8626;
    wire _8627;
    wire _8629;
    wire [9:0] _8632;
    wire [6:0] _8622;
    wire _8623;
    wire _8621;
    wire _8624;
    wire [9:0] _8634;
    wire [9:0] _264;
    reg [9:0] buf_ptr;
    wire _1076;
    wire [15:0] _482;
    wire [3:0] _8653;
    wire [6:0] _8650;
    wire [6:0] _460;
    wire _8651;
    wire _476;
    reg host_mosi_s1;
    reg host_mosi_s2;
    wire [22:0] _474;
    wire [22:0] _8635;
    wire [22:0] _8636;
    wire [22:0] _8637;
    wire [22:0] _265;
    reg [22:0] host_shift_in;
    wire [23:0] _481;
    wire [7:0] _636;
    wire _635;
    wire [7:0] _8638;
    wire [7:0] _8639;
    wire [7:0] _8640;
    wire [7:0] _266;
    reg [7:0] host_cmd;
    wire _458;
    wire [4:0] _452;
    wire [4:0] _8644;
    wire [4:0] _8641;
    wire _8642;
    wire [4:0] _8645;
    wire [4:0] _8646;
    wire [4:0] _8648;
    wire [4:0] _267;
    reg [4:0] host_bit_count;
    wire _453;
    wire _442;
    reg host_cs_n_s1;
    reg host_cs_n_s2;
    wire _447;
    reg host_sck_prev;
    wire _440;
    wire vdd;
    wire gnd;
    wire _269;
    wire _271;
    wire [7:0] _273;
    wire _431;
    reg host_sck_s1;
    reg host_sck_s2;
    wire _441;
    wire _448;
    wire _454;
    wire _8649;
    wire _8652;
    wire [3:0] _8654;
    wire [3:0] _274;
    reg [3:0] cfg_buf_ctrl;
    wire [1:0] _1067;
    wire _1069;
    wire _1077;
    wire [7:0] _8668;
    assign _359 = inj_pads[0:0];
    assign _360 = ~ _359;
    assign _357 = 2'b10;
    assign _356 = cfg_pin_modes[1:0];
    assign _358 = _356 == _357;
    assign _361 = _358 & _360;
    assign _354 = 2'b01;
    assign _353 = cfg_pin_modes[1:0];
    assign _355 = _353 == _354;
    assign _362 = _355 | _361;
    assign _349 = inj_pads[1:1];
    assign _350 = ~ _349;
    assign _346 = cfg_pin_modes[3:2];
    assign _348 = _346 == _357;
    assign _351 = _348 & _350;
    assign _343 = cfg_pin_modes[3:2];
    assign _345 = _343 == _354;
    assign _352 = _345 | _351;
    assign _339 = inj_pads[2:2];
    assign _340 = ~ _339;
    assign _336 = cfg_pin_modes[5:4];
    assign _338 = _336 == _357;
    assign _341 = _338 & _340;
    assign _333 = cfg_pin_modes[5:4];
    assign _335 = _333 == _354;
    assign _342 = _335 | _341;
    assign _329 = inj_pads[3:3];
    assign _330 = ~ _329;
    assign _326 = cfg_pin_modes[7:6];
    assign _328 = _326 == _357;
    assign _331 = _328 & _330;
    assign _323 = cfg_pin_modes[7:6];
    assign _325 = _323 == _354;
    assign _332 = _325 | _331;
    assign _319 = inj_pads[4:4];
    assign _320 = ~ _319;
    assign _316 = cfg_pin_modes[9:8];
    assign _318 = _316 == _357;
    assign _321 = _318 & _320;
    assign _313 = cfg_pin_modes[9:8];
    assign _315 = _313 == _354;
    assign _322 = _315 | _321;
    assign _309 = inj_pads[5:5];
    assign _310 = ~ _309;
    assign _306 = cfg_pin_modes[11:10];
    assign _308 = _306 == _357;
    assign _311 = _308 & _310;
    assign _303 = cfg_pin_modes[11:10];
    assign _305 = _303 == _354;
    assign _312 = _305 | _311;
    assign _299 = inj_pads[6:6];
    assign _300 = ~ _299;
    assign _296 = cfg_pin_modes[13:12];
    assign _298 = _296 == _357;
    assign _301 = _298 & _300;
    assign _293 = cfg_pin_modes[13:12];
    assign _295 = _293 == _354;
    assign _302 = _295 | _301;
    assign _289 = inj_pads[7:7];
    assign _290 = ~ _289;
    assign _283 = cfg_pin_modes[15:14];
    assign _285 = _283 == _357;
    assign _291 = _285 & _290;
    assign _280 = cfg_pin_modes[15:14];
    assign _282 = _280 == _354;
    assign _292 = _282 | _291;
    assign _363 = { _292,
                    _302,
                    _312,
                    _322,
                    _332,
                    _342,
                    _352,
                    _362 };
    assign _402 = inj_pads[0:0];
    assign _399 = cfg_pin_modes[1:0];
    assign _401 = _399 == _354;
    assign _403 = _401 & _402;
    assign _397 = inj_pads[1:1];
    assign _394 = cfg_pin_modes[3:2];
    assign _396 = _394 == _354;
    assign _398 = _396 & _397;
    assign _392 = inj_pads[2:2];
    assign _389 = cfg_pin_modes[5:4];
    assign _391 = _389 == _354;
    assign _393 = _391 & _392;
    assign _387 = inj_pads[3:3];
    assign _384 = cfg_pin_modes[7:6];
    assign _386 = _384 == _354;
    assign _388 = _386 & _387;
    assign _382 = inj_pads[4:4];
    assign _379 = cfg_pin_modes[9:8];
    assign _381 = _379 == _354;
    assign _383 = _381 & _382;
    assign _377 = inj_pads[5:5];
    assign _374 = cfg_pin_modes[11:10];
    assign _376 = _374 == _354;
    assign _378 = _376 & _377;
    assign _372 = inj_pads[6:6];
    assign _369 = cfg_pin_modes[13:12];
    assign _371 = _369 == _354;
    assign _373 = _371 & _372;
    assign _367 = inj_pads[7:7];
    assign _364 = cfg_pin_modes[15:14];
    assign _366 = _364 == _354;
    assign _368 = _366 & _367;
    assign _404 = { _368,
                    _373,
                    _378,
                    _383,
                    _388,
                    _393,
                    _398,
                    _403 };
    assign _632 = 16'b0000000000000000;
    assign _1196 = 1'b0;
    assign _1195 = host_miso_shift[14:0];
    assign _1197 = { _1195,
                     _1196 };
    assign _1191 = cfg_pair ? cfg_t3_crc_init_hi : cfg_t1_crc_init_hi;
    assign _1184 = cfg_pair ? cfg_t3_crc_init_lo : cfg_t1_crc_init_lo;
    assign _1177 = cfg_pair ? cfg_t3_crc_poly_hi : cfg_t1_crc_poly_hi;
    assign _1170 = cfg_pair ? cfg_t3_crc_poly_lo : cfg_t1_crc_poly_lo;
    assign _287 = 8'b11111111;
    assign _286 = 8'b00000000;
    assign _555 = _554 < _529;
    assign _556 = ~ _555;
    assign _557 = _546 & _556;
    assign _560 = _557 & _559;
    assign _561 = { _560,
                    _560 };
    assign _562 = { _561,
                    _561 };
    assign _563 = { _562,
                    _562 };
    assign _564 = _563 & _505;
    assign _565 = _236 ^ _564;
    assign _544 = ~ _542;
    assign _566 = _544 & _565;
    assign _535 = 9'b000000000;
    assign _536 = _534 == _535;
    assign _537 = ~ _536;
    assign _531 = _529 == _535;
    assign _517 = 8'b00000001;
    assign _518 = _516 == _517;
    assign _519 = _513 & _518;
    assign _532 = _519 & _531;
    assign _538 = _532 & _537;
    assign _539 = { _538,
                    _538 };
    assign _540 = { _539,
                    _539 };
    assign _541 = { _540,
                    _540 };
    assign _542 = _541 & _505;
    assign _543 = _542 & pin_out;
    assign _567 = _543 | _566;
    assign _3 = _567;
    always @(posedge _271) begin
        if (_269)
            inj_pads <= _287;
        else
            inj_pads <= _3;
    end
    assign _1157 = inj_pads == pin_out;
    assign _1158 = ~ _1157;
    assign _1159 = { _1158,
                     _422 };
    assign _582 = _579 | _581;
    assign _575 = ~ _574;
    assign _583 = _575 & _582;
    assign _4 = _583;
    always @(posedge _271) begin
        if (_269)
            inj_fired <= _1196;
        else
            inj_fired <= _4;
    end
    assign _579 = inj_fired | _420;
    assign _1160 = { _579,
                     _1159 };
    assign _584 = _546 & _559;
    assign _590 = _584 & _589;
    assign _5 = _590;
    always @(posedge _271) begin
        if (_269)
            inj_also <= _1196;
        else
            inj_also <= _5;
    end
    assign _591 = ~ _574;
    assign _599 = _591 & _598;
    assign _6 = _599;
    always @(posedge _271) begin
        if (_269)
            inj_overlap <= _1196;
        else
            inj_overlap <= _6;
    end
    assign _598 = inj_overlap | inj_also;
    assign _1161 = { _598,
                     _1160 };
    assign _585 = _236 & _505;
    assign _587 = _585 == _286;
    assign _588 = ~ _587;
    assign _589 = _509 ^ _588;
    assign _511 = ~ _510;
    assign _503 = 3'b000;
    assign _504 = _488 == _503;
    assign _501 = 3'b001;
    assign _502 = _488 == _501;
    assign _499 = 3'b010;
    assign _500 = _488 == _499;
    assign _497 = 3'b011;
    assign _498 = _488 == _497;
    assign _495 = 3'b100;
    assign _496 = _488 == _495;
    assign _493 = 3'b101;
    assign _494 = _488 == _493;
    assign _491 = 3'b110;
    assign _492 = _488 == _491;
    assign _489 = 3'b111;
    assign _488 = _483[2:0];
    assign _490 = _488 == _489;
    assign _505 = { _490,
                    _492,
                    _494,
                    _496,
                    _498,
                    _500,
                    _502,
                    _504 };
    assign _506 = pin_out & _505;
    assign _508 = _506 == _286;
    assign _509 = ~ _508;
    assign _510 = ~ _509;
    assign _484 = _483[4:3];
    always @* begin
        case (_484)
        0:
            _512 <= vdd;
        1:
            _512 <= _510;
        2:
            _512 <= _511;
        default:
            _512 <= vdd;
        endcase
    end
    assign _464 = ~ _463;
    assign _429 = ~ _428;
    assign _420 = _416 & inj_nil;
    assign _421 = ~ _420;
    assign _552 = 9'b000000001;
    assign _553 = inj_elapsed + _552;
    assign _550 = 9'b111111111;
    assign _600 = ~ _581;
    assign _601 = _546 & _600;
    assign _603 = _601 ? _554 : _535;
    assign _7 = _603;
    always @(posedge _271) begin
        if (_269)
            inj_elapsed <= _535;
        else
            inj_elapsed <= _7;
    end
    assign _551 = inj_elapsed == _550;
    assign _554 = _551 ? inj_elapsed : _553;
    assign _559 = _554 < _558;
    assign _580 = ~ _559;
    assign _545 = ~ _463;
    assign _533 = _527[7:0];
    assign _534 = { gnd,
                    _533 };
    assign _521 = 7'b1100110;
    assign _522 = _460 == _521;
    assign _520 = _454 & _458;
    assign _523 = _520 & _522;
    assign _527 = _523 ? _482 : cfg_inj_time;
    assign _528 = _527[15:8];
    assign _529 = { gnd,
                    _528 };
    assign _558 = _529 + _534;
    assign _605 = _558 == _535;
    assign _8 = _605;
    always @(posedge _271) begin
        if (_269)
            inj_nil <= _1196;
        else
            inj_nil <= _8;
    end
    assign _426 = ~ inj_nil;
    assign _415 = inj_remaining == _517;
    assign _416 = inj_seen & _415;
    assign _427 = _416 & _426;
    assign _606 = ~ _581;
    assign _607 = _546 & _606;
    assign _9 = _607;
    always @(posedge _271) begin
        if (_269)
            inj_after <= _1196;
        else
            inj_after <= _9;
    end
    assign _428 = inj_after | _427;
    assign _546 = _428 & _545;
    assign _581 = _546 & _580;
    assign _608 = ~ _581;
    assign _609 = _422 & _608;
    assign _610 = _463 ? _574 : _609;
    assign _10 = _610;
    always @(posedge _271) begin
        if (_269)
            inj_armed <= _1196;
        else
            inj_armed <= _10;
    end
    assign _422 = inj_armed & _421;
    assign _430 = _422 & _429;
    assign _465 = _430 & _464;
    assign _513 = _465 & _512;
    assign _611 = _513 & _589;
    assign _11 = _611;
    always @(posedge _271) begin
        if (_269)
            inj_seen <= _1196;
        else
            inj_seen <= _11;
    end
    assign _514 = 7'b0000000;
    assign _515 = { _514,
                    inj_seen };
    assign _570 = _483[15:8];
    assign _572 = _570 == _286;
    assign _573 = ~ _572;
    assign _467 = 7'b1100101;
    assign _468 = _460 == _467;
    assign _466 = _454 & _458;
    assign _469 = _466 & _468;
    assign _483 = _469 ? _482 : cfg_inj_ctrl;
    assign _568 = _483[5:5];
    assign _462 = _460 == _467;
    assign _459 = _454 & _458;
    assign _463 = _459 & _462;
    assign _569 = _463 & _568;
    assign _574 = _569 & _573;
    assign _612 = _574 ? _570 : _516;
    assign _12 = _612;
    always @(posedge _271) begin
        if (_269)
            inj_remaining <= _286;
        else
            inj_remaining <= _12;
    end
    assign _516 = inj_remaining - _515;
    assign _1162 = { _516,
                     _1161 };
    assign _1156 = 4'b0000;
    assign _1163 = { _1156,
                     _1162 };
    assign _1154 = { smp_synced,
                     smp_carrier };
    assign _1147 = 14'b00000000000000;
    assign _1155 = { _1147,
                     _1154 };
    assign _1146 = { _286,
                     cfg_smp_sync };
    assign _1141 = { gnd,
                     cfg_smp_time };
    assign _1137 = { _514,
                     cfg_smp_ctrl };
    assign _1131 = 6'b000000;
    assign _1132 = { _1131,
                     cfg_buf_end };
    assign _1130 = { _1131,
                     buf_ptr };
    assign _1127 = 12'b000000000000;
    assign _1128 = { _1127,
                     cfg_buf_ctrl };
    assign _615 = _460 == _521;
    assign _613 = _454 & _458;
    assign _616 = _613 & _615;
    assign _617 = _616 ? _482 : cfg_inj_time;
    assign _13 = _617;
    always @(posedge _271) begin
        if (_269)
            cfg_inj_time <= _632;
        else
            cfg_inj_time <= _13;
    end
    assign _620 = _460 == _467;
    assign _618 = _454 & _458;
    assign _621 = _618 & _620;
    assign _622 = _621 ? _482 : cfg_inj_ctrl;
    assign _14 = _622;
    always @(posedge _271) begin
        if (_269)
            cfg_inj_ctrl <= _632;
        else
            cfg_inj_ctrl <= _14;
    end
    assign _1123 = cfg_pair ? cfg_t2_crc_init_hi : cfg_t0_crc_init_hi;
    assign _1116 = cfg_pair ? cfg_t2_crc_init_lo : cfg_t0_crc_init_lo;
    assign _1109 = cfg_pair ? cfg_t2_crc_poly_hi : cfg_t0_crc_poly_hi;
    assign _1102 = cfg_pair ? cfg_t2_crc_poly_lo : cfg_t0_crc_poly_lo;
    assign _1094 = 15'b000000000000000;
    assign _1095 = { _1094,
                     cfg_pair };
    assign _1088 = 10'b0000000000;
    assign _1092 = { _1088,
                     cfg_t3_shift };
    assign _1087 = { _1088,
                     cfg_t1_shift };
    assign _1093 = cfg_pair ? _1092 : _1087;
    assign _1081 = { _1077,
                     cap_triggered };
    assign _1082 = { _1147,
                     _1081 };
    assign _1062 = cfg_pair ? cfg_t3_clkdiv : cfg_t1_clkdiv;
    assign _1054 = { _1088,
                     cfg_t3_sideset };
    assign _1049 = { _1088,
                     cfg_t1_sideset };
    assign _1055 = cfg_pair ? _1054 : _1049;
    assign _1044 = cfg_pair ? cfg_t3_timeout : cfg_t1_timeout;
    assign _1032 = cfg_ctrl[4:4];
    assign _1036 = { t3_pc,
                     _1032,
                     t3_rx_level,
                     gnd,
                     t3_tx_level };
    assign _1024 = cfg_ctrl[1:1];
    assign _1028 = { t1_pc,
                     _1024,
                     t1_rx_level,
                     gnd,
                     t1_tx_level };
    assign _1037 = cfg_pair ? _1036 : _1028;
    assign _981 = t3_rx_level == _503;
    assign _982 = ~ _981;
    assign _1019 = _982 ? _1018 : _632;
    assign _938 = t1_rx_level == _503;
    assign _939 = ~ _938;
    assign _976 = _939 ? _975 : _632;
    assign _1020 = cfg_pair ? _1019 : _976;
    assign _933 = { _503,
                    cfg_cap_ctrl };
    assign _927 = { _286,
                    cfg_t3_timeout_vector };
    assign _922 = { _286,
                    cfg_t1_timeout_vector };
    assign _928 = cfg_pair ? _927 : _922;
    assign _912 = 11'b00000000000;
    assign _916 = { _912,
                    cfg_t3_threshold };
    assign _911 = { _912,
                    cfg_t1_threshold };
    assign _917 = cfg_pair ? _916 : _911;
    assign _901 = 13'b0000000000000;
    assign _905 = { _901,
                    cfg_t3_in_base };
    assign _900 = { _901,
                    cfg_t1_in_base };
    assign _906 = cfg_pair ? _905 : _900;
    assign _894 = { _286,
                    cfg_t3_set_cfg };
    assign _889 = { _286,
                    cfg_t1_set_cfg };
    assign _895 = cfg_pair ? _894 : _889;
    assign _883 = { _286,
                    cfg_t3_out_cfg };
    assign _878 = { _286,
                    cfg_t1_out_cfg };
    assign _884 = cfg_pair ? _883 : _878;
    assign _872 = { _286,
                    cfg_t3_start };
    assign _867 = { _286,
                    cfg_t1_start };
    assign _873 = cfg_pair ? _872 : _867;
    assign _862 = { _286,
                    cfg_load };
    assign _856 = { _1088,
                    cfg_t2_shift };
    assign _851 = { _1088,
                    cfg_t0_shift };
    assign _857 = cfg_pair ? _856 : _851;
    assign _846 = { _286,
                    cfg_sync_bypass };
    assign _841 = cfg_pair ? cfg_t2_clkdiv : cfg_t0_clkdiv;
    assign _833 = { _1088,
                    cfg_t2_sideset };
    assign _828 = { _1088,
                    cfg_t0_sideset };
    assign _834 = cfg_pair ? _833 : _828;
    assign _823 = cfg_pair ? cfg_t2_timeout : cfg_t0_timeout;
    assign _811 = cfg_ctrl[3:3];
    assign _815 = { t2_pc,
                    _811,
                    t2_rx_level,
                    gnd,
                    t2_tx_level };
    assign _803 = cfg_ctrl[0:0];
    assign _807 = { t0_pc,
                    _803,
                    t0_rx_level,
                    gnd,
                    t0_tx_level };
    assign _816 = cfg_pair ? _815 : _807;
    assign _760 = t2_rx_level == _503;
    assign _761 = ~ _760;
    assign _798 = _761 ? _797 : _632;
    assign _717 = t0_rx_level == _503;
    assign _718 = ~ _717;
    assign _755 = _718 ? _754 : _632;
    assign _799 = cfg_pair ? _798 : _755;
    assign _711 = { _286,
                    cfg_t2_timeout_vector };
    assign _706 = { _286,
                    cfg_t0_timeout_vector };
    assign _712 = cfg_pair ? _711 : _706;
    assign _700 = { _912,
                    cfg_t2_threshold };
    assign _695 = { _912,
                    cfg_t0_threshold };
    assign _701 = cfg_pair ? _700 : _695;
    assign _689 = { _901,
                    cfg_t2_in_base };
    assign _684 = { _901,
                    cfg_t0_in_base };
    assign _690 = cfg_pair ? _689 : _684;
    assign _678 = { _286,
                    cfg_t2_set_cfg };
    assign _673 = { _286,
                    cfg_t0_set_cfg };
    assign _679 = cfg_pair ? _678 : _673;
    assign _667 = { _286,
                    cfg_t2_out_cfg };
    assign _662 = { _286,
                    cfg_t0_out_cfg };
    assign _668 = cfg_pair ? _667 : _662;
    assign _656 = { _286,
                    cfg_t2_start };
    assign _651 = { _286,
                    cfg_t0_start };
    assign _657 = cfg_pair ? _656 : _651;
    assign _643 = { _912,
                    cfg_ctrl };
    always @* begin
        case (_637)
        0:
            _1192 <= _632;
        1:
            _1192 <= _632;
        2:
            _1192 <= _632;
        3:
            _1192 <= _632;
        4:
            _1192 <= _632;
        5:
            _1192 <= _632;
        6:
            _1192 <= _632;
        7:
            _1192 <= _632;
        8:
            _1192 <= _632;
        9:
            _1192 <= _632;
        10:
            _1192 <= _632;
        11:
            _1192 <= _632;
        12:
            _1192 <= _632;
        13:
            _1192 <= _632;
        14:
            _1192 <= _632;
        15:
            _1192 <= _632;
        16:
            _1192 <= _632;
        17:
            _1192 <= _632;
        18:
            _1192 <= _632;
        19:
            _1192 <= _632;
        20:
            _1192 <= _632;
        21:
            _1192 <= _632;
        22:
            _1192 <= _632;
        23:
            _1192 <= _632;
        24:
            _1192 <= _632;
        25:
            _1192 <= _632;
        26:
            _1192 <= _632;
        27:
            _1192 <= _632;
        28:
            _1192 <= _632;
        29:
            _1192 <= _632;
        30:
            _1192 <= _632;
        31:
            _1192 <= _632;
        32:
            _1192 <= _632;
        33:
            _1192 <= _632;
        34:
            _1192 <= _632;
        35:
            _1192 <= _632;
        36:
            _1192 <= _632;
        37:
            _1192 <= _632;
        38:
            _1192 <= _632;
        39:
            _1192 <= _632;
        40:
            _1192 <= _632;
        41:
            _1192 <= _632;
        42:
            _1192 <= _632;
        43:
            _1192 <= _632;
        44:
            _1192 <= _632;
        45:
            _1192 <= _632;
        46:
            _1192 <= _632;
        47:
            _1192 <= _632;
        48:
            _1192 <= _632;
        49:
            _1192 <= _632;
        50:
            _1192 <= _632;
        51:
            _1192 <= _632;
        52:
            _1192 <= _632;
        53:
            _1192 <= _632;
        54:
            _1192 <= _632;
        55:
            _1192 <= _632;
        56:
            _1192 <= _632;
        57:
            _1192 <= _632;
        58:
            _1192 <= _632;
        59:
            _1192 <= _632;
        60:
            _1192 <= _632;
        61:
            _1192 <= _632;
        62:
            _1192 <= _632;
        63:
            _1192 <= _632;
        64:
            _1192 <= _643;
        65:
            _1192 <= _657;
        66:
            _1192 <= _668;
        67:
            _1192 <= _679;
        68:
            _1192 <= _690;
        69:
            _1192 <= _701;
        70:
            _1192 <= _712;
        71:
            _1192 <= cfg_pin_modes;
        72:
            _1192 <= _632;
        73:
            _1192 <= _799;
        74:
            _1192 <= _816;
        75:
            _1192 <= _823;
        76:
            _1192 <= _834;
        77:
            _1192 <= _841;
        78:
            _1192 <= _846;
        79:
            _1192 <= _857;
        80:
            _1192 <= _862;
        81:
            _1192 <= _873;
        82:
            _1192 <= _884;
        83:
            _1192 <= _895;
        84:
            _1192 <= _906;
        85:
            _1192 <= _917;
        86:
            _1192 <= _928;
        87:
            _1192 <= _933;
        88:
            _1192 <= _632;
        89:
            _1192 <= _1020;
        90:
            _1192 <= _1037;
        91:
            _1192 <= _1044;
        92:
            _1192 <= _1055;
        93:
            _1192 <= _1062;
        94:
            _1192 <= _1082;
        95:
            _1192 <= _1093;
        96:
            _1192 <= _1095;
        97:
            _1192 <= _1102;
        98:
            _1192 <= _1109;
        99:
            _1192 <= _1116;
        100:
            _1192 <= _1123;
        101:
            _1192 <= cfg_inj_ctrl;
        102:
            _1192 <= cfg_inj_time;
        103:
            _1192 <= cfg_smp_pre;
        104:
            _1192 <= _1128;
        105:
            _1192 <= _1130;
        106:
            _1192 <= _1132;
        107:
            _1192 <= _210;
        108:
            _1192 <= _1137;
        109:
            _1192 <= _1141;
        110:
            _1192 <= _1146;
        111:
            _1192 <= _1155;
        112:
            _1192 <= _1163;
        113:
            _1192 <= _1170;
        114:
            _1192 <= _1177;
        115:
            _1192 <= _1184;
        116:
            _1192 <= _1191;
        default:
            _1192 <= _632;
        endcase
    end
    assign _1193 = _635 ? _1192 : host_miso_shift;
    assign _1194 = _448 ? _1193 : host_miso_shift;
    assign _627 = 5'b01001;
    assign _628 = host_bit_count < _627;
    assign _629 = ~ _628;
    assign _625 = ~ host_cs_n_s2;
    assign _623 = ~ host_sck_s2;
    assign _624 = _623 & host_sck_prev;
    assign _626 = _624 & _625;
    assign _630 = _626 & _629;
    assign _1198 = _630 ? _1197 : _1194;
    assign _1199 = host_cs_n_s2 ? host_miso_shift : _1198;
    assign _15 = _1199;
    always @(posedge _271) begin
        if (_269)
            host_miso_shift <= _632;
        else
            host_miso_shift <= _15;
    end
    assign _8667 = host_miso_shift[15:15];
    assign _8666 = cfg_ctrl[0:0];
    assign _8664 = t0_rx_level == _503;
    assign _8665 = ~ _8664;
    assign _8662 = t0_tx_level == _495;
    assign _8660 = cfg_ctrl[1:1];
    assign _8658 = t1_rx_level == _503;
    assign _8659 = ~ _8658;
    assign _8656 = t1_tx_level == _495;
    assign _8633 = _482[9:0];
    assign _8630 = 10'b0000000001;
    assign _8631 = buf_ptr + _8630;
    assign _1206 = 7'b1101011;
    assign _1207 = _637 == _1206;
    assign _1203 = _636[7:7];
    assign _1204 = ~ _1203;
    assign _1205 = _1202 & _1204;
    assign _1208 = _1205 & _1207;
    assign _16 = _1208;
    assign _8628 = _16 & _8594;
    always @* begin
        case (_2124)
        0:
            _8618 <= _2142;
        1:
            _8618 <= _6902;
        2:
            _8618 <= _5655;
        default:
            _8618 <= _4920;
        endcase
    end
    assign _8619 = ~ _8618;
    assign _8614 = _2124 == _354;
    assign _8615 = _6897 & _8614;
    assign _8616 = ~ _8615;
    assign _8593 = 2'b00;
    assign _8594 = _1067 == _8593;
    assign _8591 = _460 == _1206;
    assign _8589 = _454 & _458;
    assign _8592 = _8589 & _8591;
    assign _8595 = _8592 & _8594;
    assign _8567 = { _8593,
                     _7322 };
    assign _727 = ~ _726;
    assign _8561 = _1470 & _1466;
    assign _8559 = ~ _726;
    assign _8557 = ~ _1424;
    assign _8555 = _1252 == _495;
    assign _8518 = 4'b0001;
    assign _8519 = t0_delay_left - _8518;
    assign _8513 = _8511[3:2];
    assign _8514 = { _8593,
                     _8513 };
    assign _8510 = 4'b0111;
    assign _8509 = 4'b1111;
    assign _8508 = _2356[0:0];
    assign _8511 = _8508 ? _8510 : _8509;
    assign _8507 = _2356[1:1];
    assign _8515 = _8507 ? _8514 : _8511;
    assign _8516 = _2768 & _8515;
    assign _1467 = _1466 & _726;
    assign _726 = t0_rx_level == _495;
    assign _1432 = ~ _1424;
    assign _1431 = _1252 == _495;
    assign _1433 = _1431 & _1432;
    assign _1434 = _1433 & _726;
    assign _1423 = _1252 == _495;
    assign _1425 = _1423 & _1424;
    assign _1428 = _1425 & _1427;
    assign _1420 = ~ _1419;
    assign _1407 = ~ _1406;
    assign _8501 = 16'b1111111111111111;
    assign _8491 = _250[5:0];
    assign _1216 = _482[7:0];
    assign _1210 = 7'b1000001;
    assign _1211 = _460 == _1210;
    assign _1209 = _454 & _458;
    assign _1212 = _1209 & _1211;
    assign _1215 = _1212 & _1214;
    assign _1217 = _1215 ? _1216 : cfg_t0_start;
    assign _17 = _1217;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_start <= _286;
        else
            cfg_t0_start <= _17;
    end
    assign _1485 = cfg_t0_start[7:6];
    assign _1479 = _250[1:0];
    assign _1477 = 2'b11;
    assign _1478 = _1476 == _1477;
    assign _1480 = _1478 ? _1479 : t0_page;
    assign _1475 = _1252 == _491;
    assign _1481 = _1475 ? _1480 : t0_page;
    assign _1482 = _1470 ? _1481 : t0_page;
    assign _1483 = _1247 ? t0_page : _1482;
    assign _1484 = _1241 ? t0_page : _1483;
    assign _1486 = _1235 ? _1485 : _1484;
    assign _18 = _1486;
    assign _19 = _18;
    always @(posedge _271) begin
        if (_269)
            t0_page <= _8593;
        else
            t0_page <= _19;
    end
    assign _8492 = { t0_page,
                     _8491 };
    assign _1492 = _482[7:0];
    assign _1488 = 7'b1000110;
    assign _1489 = _460 == _1488;
    assign _1487 = _454 & _458;
    assign _1490 = _1487 & _1489;
    assign _1491 = _1490 & _1214;
    assign _1493 = _1491 ? _1492 : cfg_t0_timeout_vector;
    assign _20 = _1493;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_timeout_vector <= _286;
        else
            cfg_t0_timeout_vector <= _20;
    end
    assign _8490 = _1252 == _503;
    assign _8493 = _8490 ? _8492 : cfg_t0_timeout_vector;
    assign _8488 = t0_pc + _517;
    assign _1501 = 16'b0000000000000001;
    assign _1502 = _1416 - _1501;
    assign _1503 = _1500 ? _1502 : t0_wait_count;
    assign _1504 = _1247 ? t0_wait_count : _1503;
    assign _1505 = _1241 ? t0_wait_count : _1504;
    assign _1507 = _1235 ? _632 : _1505;
    assign _21 = _1507;
    assign _22 = _21;
    always @(posedge _271) begin
        if (_269)
            t0_wait_count <= _632;
        else
            t0_wait_count <= _22;
    end
    assign _1509 = 7'b1001011;
    assign _1510 = _460 == _1509;
    assign _1508 = _454 & _458;
    assign _1511 = _1508 & _1510;
    assign _1512 = _1511 & _1214;
    assign _1513 = _1512 ? _482 : cfg_t0_timeout;
    assign _23 = _1513;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_timeout <= _632;
        else
            cfg_t0_timeout <= _23;
    end
    assign _1514 = 1'b1;
    assign _1499 = ~ _1418;
    assign _1496 = ~ _1406;
    assign _1495 = _1252 == _501;
    assign _1497 = _1495 & _1496;
    assign _1498 = _1497 & _1409;
    assign _1500 = _1498 & _1499;
    assign _1515 = _1500 ? _1514 : t0_waiting;
    assign _1517 = _1470 ? _1196 : _1515;
    assign _1518 = _1247 ? t0_waiting : _1517;
    assign _1519 = _1241 ? t0_waiting : _1518;
    assign _1521 = _1235 ? _1196 : _1519;
    assign _24 = _1521;
    assign _25 = _24;
    always @(posedge _271) begin
        if (_269)
            t0_waiting <= _1196;
        else
            t0_waiting <= _25;
    end
    assign _1416 = t0_waiting ? t0_wait_count : cfg_t0_timeout;
    assign _1418 = _1416 == _632;
    assign _1409 = _250[4:4];
    assign _1419 = _1409 & _1418;
    assign _1405 = _250[8:8];
    assign _1403 = _1395[7:7];
    assign _1402 = _1395[6:6];
    assign _1401 = _1395[5:5];
    assign _1400 = _1395[4:4];
    assign _1399 = _1395[3:3];
    assign _1398 = _1395[2:2];
    assign _1397 = _1395[1:1];
    assign _1396 = _1395[0:0];
    assign _1255 = _250[7:5];
    always @* begin
        case (_1255)
        0:
            _1404 <= _1396;
        1:
            _1404 <= _1397;
        2:
            _1404 <= _1398;
        3:
            _1404 <= _1399;
        4:
            _1404 <= _1400;
        5:
            _1404 <= _1401;
        6:
            _1404 <= _1402;
        default:
            _1404 <= _1403;
        endcase
    end
    assign _1406 = _1404 == _1405;
    assign _8483 = ~ _1406;
    assign _8482 = _1252 == _501;
    assign _8484 = _8482 & _8483;
    assign _8485 = _8484 & _1419;
    assign _8478 = t0_isr_count < cfg_t0_threshold;
    assign _8477 = t0_osr_count < cfg_t0_threshold;
    assign _8475 = t0_x == t0_y;
    assign _8476 = ~ _8475;
    assign _8472 = t0_y == _632;
    assign _8473 = ~ _8472;
    assign _8474 = ~ _8473;
    assign _8457 = t0_x - _1501;
    assign _8455 = _8421 == _499;
    assign _8458 = _8455 ? _8457 : t0_x;
    assign _8451 = _8416 == _354;
    assign _8452 = _8451 ? _1651 : t0_x;
    assign _8446 = _1551 == _503;
    assign _8447 = _8446 ? _2260 : t0_x;
    assign _8448 = _1557 ? _8447 : t0_x;
    assign _8442 = _1476 == _354;
    assign _8443 = _8442 ? _2388 : t0_x;
    assign _8402 = ~ _8398;
    assign _8401 = _8396 | _8398;
    assign _8400 = _8396 & _8398;
    assign _8397 = _250[4:4];
    assign _8398 = _8397 ? t0_y : t0_x;
    assign _8425 = t0_y - _1501;
    assign _8423 = _8421 == _495;
    assign _8426 = _8423 ? _8425 : t0_y;
    assign _8416 = _250[8:7];
    assign _8418 = _8416 == _357;
    assign _8419 = _8418 ? _1651 : t0_y;
    assign _2252 = cfg_t0_shift[4:4];
    assign _2253 = { _2252,
                     _2252 };
    assign _2254 = { _2253,
                     _2253 };
    assign _2255 = { _2254,
                     _2254 };
    assign _2256 = { _2255,
                     _2255 };
    assign _2257 = { _2256,
                     _2256 };
    assign _1581 = 32'b00000000000000000000000000000000;
    assign _1523 = 7'b1100011;
    assign _1524 = _460 == _1523;
    assign _1522 = _454 & _458;
    assign _1525 = _1522 & _1524;
    assign _1526 = _1525 & _1214;
    assign _1527 = _1526 ? _482 : cfg_t0_crc_init_lo;
    assign _26 = _1527;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_crc_init_lo <= _632;
        else
            cfg_t0_crc_init_lo <= _26;
    end
    assign _1529 = 7'b1100100;
    assign _1530 = _460 == _1529;
    assign _1528 = _454 & _458;
    assign _1531 = _1528 & _1530;
    assign _1532 = _1531 & _1214;
    assign _1533 = _1532 ? _482 : cfg_t0_crc_init_hi;
    assign _27 = _1533;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_crc_init_hi <= _632;
        else
            cfg_t0_crc_init_hi <= _27;
    end
    assign _1812 = { cfg_t0_crc_init_hi,
                     cfg_t0_crc_init_lo };
    assign _1809 = t0_crc[31:16];
    assign _1810 = { _632,
                     _1809 };
    assign _1811 = _1561 ? _1810 : _1806;
    assign _1813 = _1559 ? _1812 : _1811;
    assign _1814 = _1557 ? _1813 : _1806;
    assign _1807 = _1252 == _493;
    assign _1815 = _1807 ? _1814 : _1806;
    assign _1795 = _1775[15:15];
    assign _1794 = _1775[14:14];
    assign _1793 = _1775[13:13];
    assign _1792 = _1775[12:12];
    assign _1791 = _1775[11:11];
    assign _1790 = _1775[10:10];
    assign _1789 = _1775[9:9];
    assign _1788 = _1775[8:8];
    assign _1787 = _1775[7:7];
    assign _1786 = _1775[6:6];
    assign _1785 = _1775[5:5];
    assign _1784 = _1775[4:4];
    assign _1783 = _1775[3:3];
    assign _1782 = _1775[2:2];
    assign _1781 = _1775[1:1];
    assign _1780 = _1775[0:0];
    assign _1777 = 5'b00001;
    assign _1778 = _1460 - _1777;
    assign _1779 = _1778[3:0];
    always @* begin
        case (_1779)
        0:
            _1796 <= _1780;
        1:
            _1796 <= _1781;
        2:
            _1796 <= _1782;
        3:
            _1796 <= _1783;
        4:
            _1796 <= _1784;
        5:
            _1796 <= _1785;
        6:
            _1796 <= _1786;
        7:
            _1796 <= _1787;
        8:
            _1796 <= _1788;
        9:
            _1796 <= _1789;
        10:
            _1796 <= _1790;
        11:
            _1796 <= _1791;
        12:
            _1796 <= _1792;
        13:
            _1796 <= _1793;
        14:
            _1796 <= _1794;
        default:
            _1796 <= _1795;
        endcase
    end
    assign _1774 = _1773 & _1619;
    assign _1775 = _1573 ? _1774 : _1651;
    assign _1776 = _1775[0:0];
    assign _1590 = _1573 ? _1589 : _1588;
    assign _1797 = _1590 ? _1796 : _1776;
    assign _1587 = t0_crc[0:0];
    assign _1798 = _1587 ^ _1797;
    assign _1799 = { _1798,
                     _1798 };
    assign _1800 = { _1799,
                     _1799 };
    assign _1801 = { _1800,
                     _1800 };
    assign _1802 = { _1801,
                     _1801 };
    assign _1803 = { _1802,
                     _1802 };
    assign _1535 = 7'b1100001;
    assign _1536 = _460 == _1535;
    assign _1534 = _454 & _458;
    assign _1537 = _1534 & _1536;
    assign _1538 = _1537 & _1214;
    assign _1539 = _1538 ? _482 : cfg_t0_crc_poly_lo;
    assign _28 = _1539;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_crc_poly_lo <= _632;
        else
            cfg_t0_crc_poly_lo <= _28;
    end
    assign _1541 = 7'b1100010;
    assign _1542 = _460 == _1541;
    assign _1540 = _454 & _458;
    assign _1543 = _1540 & _1542;
    assign _1544 = _1543 & _1214;
    assign _1545 = _1544 ? _482 : cfg_t0_crc_poly_hi;
    assign _29 = _1545;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_crc_poly_hi <= _632;
        else
            cfg_t0_crc_poly_hi <= _29;
    end
    assign _1586 = { cfg_t0_crc_poly_hi,
                     cfg_t0_crc_poly_lo };
    assign _1804 = _1586 & _1803;
    assign _1584 = t0_crc[31:1];
    assign _1585 = { _1196,
                     _1584 };
    assign _1805 = _1585 ^ _1804;
    assign _1577 = _1252 == _499;
    assign _1575 = _1252 == _497;
    assign _1573 = cfg_t0_shift[5:5];
    assign _1578 = _1573 ? _1577 : _1575;
    assign _1561 = _1554 == _491;
    assign _1562 = _1561 ? gnd : t0_crc_run;
    assign _1559 = _1551 == _491;
    assign _1564 = _1559 ? _1514 : _1562;
    assign _1565 = _1557 ? _1564 : t0_crc_run;
    assign _1550 = _1252 == _493;
    assign _1566 = _1550 ? _1565 : t0_crc_run;
    assign _1567 = _1470 ? _1566 : t0_crc_run;
    assign _1568 = _1247 ? t0_crc_run : _1567;
    assign _1569 = _1241 ? t0_crc_run : _1568;
    assign _1571 = _1235 ? _1514 : _1569;
    assign _30 = _1571;
    assign _31 = _30;
    always @(posedge _271) begin
        if (_269)
            t0_crc_run <= _1196;
        else
            t0_crc_run <= _31;
    end
    assign _1572 = _1470 & t0_crc_run;
    assign _1579 = _1572 & _1578;
    assign _1806 = _1579 ? _1805 : t0_crc;
    assign _1816 = _1470 ? _1815 : _1806;
    assign _1817 = _1247 ? t0_crc : _1816;
    assign _1818 = _1241 ? t0_crc : _1817;
    assign _1819 = _1235 ? _1812 : _1818;
    assign _32 = _1819;
    assign _33 = _32;
    always @(posedge _271) begin
        if (_269)
            t0_crc <= _1581;
        else
            t0_crc <= _33;
    end
    assign _2258 = t0_crc ^ _2257;
    assign _2259 = _2258[15:0];
    assign _1392 = _1315[0:0];
    assign _1390 = _1385 == _489;
    assign _1391 = _1256 & _1390;
    assign _1393 = _1391 ? smp_strobe : _1392;
    assign _1385 = _1257 + _1258;
    assign _1387 = _1385 == _503;
    assign _1388 = _1256 & _1387;
    assign _1394 = _1388 ? smp_data : _1393;
    assign _1382 = _1315[1:1];
    assign _1380 = _1375 == _503;
    assign _1381 = _1256 & _1380;
    assign _1383 = _1381 ? smp_strobe : _1382;
    assign _1375 = _1257 + _1258;
    assign _1377 = _1375 == _501;
    assign _1378 = _1256 & _1377;
    assign _1384 = _1378 ? smp_data : _1383;
    assign _1372 = _1315[2:2];
    assign _1370 = _1365 == _501;
    assign _1371 = _1256 & _1370;
    assign _1373 = _1371 ? smp_strobe : _1372;
    assign _1365 = _1257 + _1258;
    assign _1367 = _1365 == _499;
    assign _1368 = _1256 & _1367;
    assign _1374 = _1368 ? smp_data : _1373;
    assign _1362 = _1315[3:3];
    assign _1360 = _1355 == _499;
    assign _1361 = _1256 & _1360;
    assign _1363 = _1361 ? smp_strobe : _1362;
    assign _1355 = _1257 + _1258;
    assign _1357 = _1355 == _497;
    assign _1358 = _1256 & _1357;
    assign _1364 = _1358 ? smp_data : _1363;
    assign _1352 = _1315[4:4];
    assign _1350 = _1345 == _497;
    assign _1351 = _1256 & _1350;
    assign _1353 = _1351 ? smp_strobe : _1352;
    assign _1345 = _1257 + _1258;
    assign _1347 = _1345 == _495;
    assign _1348 = _1256 & _1347;
    assign _1354 = _1348 ? smp_data : _1353;
    assign _1342 = _1315[5:5];
    assign _1340 = _1335 == _495;
    assign _1341 = _1256 & _1340;
    assign _1343 = _1341 ? smp_strobe : _1342;
    assign _1335 = _1257 + _1258;
    assign _1337 = _1335 == _493;
    assign _1338 = _1256 & _1337;
    assign _1344 = _1338 ? smp_data : _1343;
    assign _1332 = _1315[6:6];
    assign _1330 = _1325 == _493;
    assign _1331 = _1256 & _1330;
    assign _1333 = _1331 ? smp_strobe : _1332;
    assign _1325 = _1257 + _1258;
    assign _1327 = _1325 == _491;
    assign _1328 = _1256 & _1327;
    assign _1334 = _1328 ? smp_data : _1333;
    assign _1984 = _1983 ? _1977 : smp_data;
    assign _1977 = _1976 ? _1923 : smp_data;
    assign _1978 = _1973 ? _1942 : _1977;
    assign _1985 = _1824 ? _1984 : _1978;
    assign _1986 = _1256 ? _1985 : _1196;
    assign _34 = _1986;
    always @(posedge _271) begin
        if (_269)
            smp_data <= _1196;
        else
            smp_data <= _34;
    end
    assign _2073 = _1983 ? _1976 : smp_strobe;
    assign _1971 = ~ _1970;
    assign _1972 = _1969 | _1971;
    assign _1973 = _1950 & _1972;
    assign _1970 = cfg_smp_ctrl[5:5];
    assign _1974 = ~ _1970;
    assign _2010 = _1983 ? _1969 : smp_synced;
    assign _2006 = _1999 == cfg_smp_sync;
    assign _2007 = _1950 & _2006;
    assign _1991 = _482[7:0];
    assign _1988 = 7'b1101110;
    assign _1989 = _460 == _1988;
    assign _1987 = _454 & _458;
    assign _1990 = _1987 & _1989;
    assign _1992 = _1990 ? _1991 : cfg_smp_sync;
    assign _35 = _1992;
    always @(posedge _271) begin
        if (_269)
            cfg_smp_sync <= _286;
        else
            cfg_smp_sync <= _35;
    end
    assign _2002 = _1983 ? _1997 : smp_history;
    assign _1998 = _1997[7:1];
    assign _1999 = { _1942,
                     _1998 };
    assign _1996 = _1960 ? _1965 : smp_history;
    assign _1997 = _1886 ? _1996 : _286;
    assign _1947 = ~ _1946;
    assign _1940 = _1938 == _1939;
    assign _1913 = _1911 == _503;
    assign _1914 = ~ _1913;
    assign _1915 = _1910 & _1914;
    assign _1941 = _1915 & _1940;
    assign _1948 = _1941 & _1947;
    assign _1949 = ~ _1948;
    assign _1950 = _1910 & _1949;
    assign _2000 = _1950 ? _1999 : _1997;
    assign _2001 = _1901 ? _2000 : _286;
    assign _2003 = _1824 ? _2002 : _2001;
    assign _2004 = _1256 ? _2003 : _286;
    assign _36 = _2004;
    always @(posedge _271) begin
        if (_269)
            smp_history <= _286;
        else
            smp_history <= _36;
    end
    assign _1964 = smp_history[7:1];
    assign _1965 = { _1923,
                     _1964 };
    assign _1966 = _1965 == cfg_smp_sync;
    assign _1967 = _1960 & _1966;
    assign _1968 = smp_synced | _1967;
    assign _1969 = _1886 & _1968;
    assign _2008 = _1969 | _2007;
    assign _2009 = _1901 & _2008;
    assign _2011 = _1824 ? _2010 : _2009;
    assign _2012 = _1256 ? _2011 : _1196;
    assign _37 = _2012;
    always @(posedge _271) begin
        if (_269)
            smp_synced <= _1196;
        else
            smp_synced <= _37;
    end
    assign _1975 = smp_synced | _1974;
    assign _1957 = ~ _1928;
    assign _2030 = _1983 ? _1938 : smp_run;
    assign _2025 = _1938 + _8518;
    assign _1939 = { gnd,
                     _1911 };
    assign _2022 = _1939 < _1938;
    assign _2023 = ~ _2022;
    assign _2026 = _2023 ? _2025 : _1938;
    assign _1945 = _1942 ^ _1944;
    assign _1946 = ~ _1945;
    assign _2027 = _1946 ? _2026 : _8518;
    assign _1934 = smp_run + _8518;
    assign _1930 = { gnd,
                     _1911 };
    assign _1931 = _1930 < smp_run;
    assign _1932 = ~ _1931;
    assign _1935 = _1932 ? _1934 : smp_run;
    assign _2016 = _1983 ? _1944 : smp_slevel;
    assign _1942 = smp_mid ^ _1922;
    assign _1943 = _1918 ? _1923 : smp_slevel;
    assign _1944 = _1886 & _1943;
    assign _2014 = _1910 ? _1942 : _1944;
    assign _2015 = _1901 & _2014;
    assign _2017 = _1824 ? _2016 : _2015;
    assign _2018 = _1256 ? _2017 : _1196;
    assign _38 = _2018;
    always @(posedge _271) begin
        if (_269)
            smp_slevel <= _1196;
        else
            smp_slevel <= _38;
    end
    assign _1922 = cfg_smp_ctrl[4:4];
    assign _1923 = _1848 ^ _1922;
    assign _1927 = _1923 ^ smp_slevel;
    assign _1928 = ~ _1927;
    assign _1936 = _1928 ? _1935 : _8518;
    assign _1937 = _1918 ? _1936 : smp_run;
    assign _1938 = _1886 ? _1937 : _1156;
    assign _1909 = _1907 == _1908;
    assign _1910 = _1901 & _1909;
    assign _2028 = _1910 ? _2027 : _1938;
    assign _2029 = _1901 ? _2028 : _1156;
    assign _2031 = _1824 ? _2030 : _2029;
    assign _2032 = _1256 ? _2031 : _1156;
    assign _39 = _2032;
    always @(posedge _271) begin
        if (_269)
            smp_run <= _1156;
        else
            smp_run <= _39;
    end
    assign _1955 = smp_run == _1930;
    assign _1911 = cfg_smp_pre[15:13];
    assign _1952 = _1911 == _503;
    assign _1953 = ~ _1952;
    assign _1954 = _1918 & _1953;
    assign _1956 = _1954 & _1955;
    assign _1958 = _1956 & _1957;
    assign _1959 = ~ _1958;
    assign _1908 = cfg_smp_time[9:5];
    assign _1917 = _1879 == _1908;
    assign _1885 = _1863 ? _1873 : smp_carrier;
    assign _1855 = 5'b00000;
    assign _2055 = _1983 ? _1879 : smp_phase;
    assign _1904 = _1879 + _1777;
    assign _1905 = _1884 ? _1879 : _1904;
    assign _1857 = cfg_smp_time[4:0];
    assign _1876 = smp_phase + _1777;
    assign _1877 = _1863 ? smp_phase : _1876;
    assign _1871 = smp_missed < _1865;
    assign _1872 = _1867 | _1871;
    assign _2045 = _1983 ? _1886 : smp_carrier;
    assign _1893 = smp_missed + _501;
    assign _2041 = _1983 ? _1896 : smp_missed;
    assign _2037 = _1896 + _501;
    assign _2034 = ~ _1889;
    assign _2035 = _1899 & _2034;
    assign _2038 = _2035 ? _2037 : _1896;
    assign _2040 = _1882 ? _503 : _2038;
    assign _2042 = _1824 ? _2041 : _2040;
    assign _2043 = _1256 ? _2042 : _503;
    assign _40 = _2043;
    always @(posedge _271) begin
        if (_269)
            smp_missed <= _503;
        else
            smp_missed <= _40;
    end
    assign _1867 = _1865 == _489;
    assign _1890 = ~ _1867;
    assign _1891 = _1873 & _1890;
    assign _1894 = _1891 ? _1893 : smp_missed;
    assign _1896 = _1860 ? _503 : _1894;
    assign _1897 = _1896 < _1865;
    assign _1865 = cfg_smp_ctrl[8:6];
    assign _1889 = _1865 == _489;
    assign _1898 = _1889 | _1897;
    assign _1887 = _1884 & _1886;
    assign _1899 = _1887 & _1898;
    assign _1883 = _1879 < _1861;
    assign _1884 = ~ _1883;
    assign _1900 = _1884 ? _1899 : _1886;
    assign _1901 = _1882 | _1900;
    assign _2046 = _1824 ? _2045 : _1901;
    assign _2047 = _1256 ? _2046 : _1196;
    assign _41 = _2047;
    always @(posedge _271) begin
        if (_269)
            smp_carrier <= _1196;
        else
            smp_carrier <= _41;
    end
    assign _2052 = _482[14:0];
    assign _2049 = 7'b1101101;
    assign _2050 = _460 == _2049;
    assign _2048 = _454 & _458;
    assign _2051 = _2048 & _2050;
    assign _2053 = _2051 ? _2052 : cfg_smp_time;
    assign _42 = _2053;
    always @(posedge _271) begin
        if (_269)
            cfg_smp_time <= _1094;
        else
            cfg_smp_time <= _42;
    end
    assign _1861 = cfg_smp_time[14:10];
    assign _1862 = smp_phase < _1861;
    assign _1863 = ~ _1862;
    assign _1864 = _1863 & smp_carrier;
    assign _1873 = _1864 & _1872;
    assign _1874 = _1860 | _1873;
    assign _1879 = _1874 ? _1855 : _1877;
    assign _1880 = _1879 < _1857;
    assign _1881 = ~ _1880;
    assign _1849 = smp_mid ^ _1848;
    assign _1882 = _1849 & _1881;
    assign _1902 = _1882 | _1899;
    assign _1907 = _1902 ? _1855 : _1905;
    assign _2056 = _1824 ? _2055 : _1907;
    assign _2057 = _1256 ? _2056 : _1855;
    assign _43 = _2057;
    always @(posedge _271) begin
        if (_269)
            smp_phase <= _1855;
        else
            smp_phase <= _43;
    end
    assign _1858 = smp_phase < _1857;
    assign _1859 = ~ _1858;
    assign _2061 = smp_pre + _8630;
    assign _2062 = _2061 < _1821;
    assign _2063 = ~ _2062;
    assign _2065 = _2063 ? _1088 : _2061;
    assign _2066 = _1824 ? _2065 : _1088;
    assign _2067 = _1256 ? _2066 : _1088;
    assign _44 = _2067;
    always @(posedge _271) begin
        if (_269)
            smp_pre <= _1088;
        else
            smp_pre <= _44;
    end
    assign _1983 = smp_pre == _1088;
    assign _2069 = _1983 ? _1848 : smp_last;
    assign _1832 = _240[7:7];
    assign _1831 = _240[6:6];
    assign _1830 = _240[5:5];
    assign _1829 = _240[4:4];
    assign _1828 = _240[3:3];
    assign _1827 = _240[2:2];
    assign _1826 = _240[1:1];
    assign _1825 = _240[0:0];
    always @* begin
        case (_1257)
        0:
            _1833 <= _1825;
        1:
            _1833 <= _1826;
        2:
            _1833 <= _1827;
        3:
            _1833 <= _1828;
        4:
            _1833 <= _1829;
        5:
            _1833 <= _1830;
        6:
            _1833 <= _1831;
        default:
            _1833 <= _1832;
        endcase
    end
    always @(negedge _271) begin
        if (_269)
            smp_fall <= _1196;
        else
            smp_fall <= _1833;
    end
    always @(posedge _271) begin
        if (_269)
            smp_mid <= _1196;
        else
            smp_mid <= smp_fall;
    end
    assign _2070 = _1824 ? _2069 : smp_mid;
    assign _2071 = _1256 ? _2070 : _1196;
    assign _45 = _2071;
    always @(posedge _271) begin
        if (_269)
            smp_last <= _1196;
        else
            smp_last <= _45;
    end
    assign _1847 = pins_sync2[7:7];
    assign _1846 = pins_sync2[6:6];
    assign _1845 = pins_sync2[5:5];
    assign _1844 = pins_sync2[4:4];
    assign _1843 = pins_sync2[3:3];
    assign _1842 = pins_sync2[2:2];
    assign _1841 = pins_sync2[1:1];
    assign _1840 = pins_sync2[0:0];
    always @* begin
        case (_1257)
        0:
            _1848 <= _1840;
        1:
            _1848 <= _1841;
        2:
            _1848 <= _1842;
        3:
            _1848 <= _1843;
        4:
            _1848 <= _1844;
        5:
            _1848 <= _1845;
        6:
            _1848 <= _1846;
        default:
            _1848 <= _1847;
        endcase
    end
    assign _1853 = _1848 ^ smp_last;
    assign _1860 = _1853 & _1859;
    assign _1886 = _1860 | _1885;
    assign _1918 = _1886 & _1917;
    assign _1960 = _1918 & _1959;
    assign _1976 = _1960 & _1975;
    assign _2072 = _1976 | _1973;
    assign _1821 = cfg_smp_pre[9:0];
    assign _1823 = _1821 == _1088;
    assign _1824 = ~ _1823;
    assign _2074 = _1824 ? _2073 : _2072;
    assign _2075 = _1256 & _2074;
    assign _46 = _2075;
    always @(posedge _271) begin
        if (_269)
            smp_strobe <= _1196;
        else
            smp_strobe <= _46;
    end
    assign _1313 = _1312 & _1311;
    assign _1312 = pin_out[0:0];
    assign _1311 = _1275[0:0];
    assign _1310 = cfg_pin_modes[1:0];
    always @* begin
        case (_1310)
        0:
            _1314 <= _1311;
        1:
            _1314 <= _1312;
        2:
            _1314 <= _1313;
        default:
            _1314 <= _1311;
        endcase
    end
    assign _1308 = _1307 & _1306;
    assign _1307 = pin_out[1:1];
    assign _1306 = _1275[1:1];
    assign _1305 = cfg_pin_modes[3:2];
    always @* begin
        case (_1305)
        0:
            _1309 <= _1306;
        1:
            _1309 <= _1307;
        2:
            _1309 <= _1308;
        default:
            _1309 <= _1306;
        endcase
    end
    assign _1303 = _1302 & _1301;
    assign _1302 = pin_out[2:2];
    assign _1301 = _1275[2:2];
    assign _1300 = cfg_pin_modes[5:4];
    always @* begin
        case (_1300)
        0:
            _1304 <= _1301;
        1:
            _1304 <= _1302;
        2:
            _1304 <= _1303;
        default:
            _1304 <= _1301;
        endcase
    end
    assign _1298 = _1297 & _1296;
    assign _1297 = pin_out[3:3];
    assign _1296 = _1275[3:3];
    assign _1295 = cfg_pin_modes[7:6];
    always @* begin
        case (_1295)
        0:
            _1299 <= _1296;
        1:
            _1299 <= _1297;
        2:
            _1299 <= _1298;
        default:
            _1299 <= _1296;
        endcase
    end
    assign _1293 = _1292 & _1291;
    assign _1292 = pin_out[4:4];
    assign _1291 = _1275[4:4];
    assign _1290 = cfg_pin_modes[9:8];
    always @* begin
        case (_1290)
        0:
            _1294 <= _1291;
        1:
            _1294 <= _1292;
        2:
            _1294 <= _1293;
        default:
            _1294 <= _1291;
        endcase
    end
    assign _1288 = _1287 & _1286;
    assign _1287 = pin_out[5:5];
    assign _1286 = _1275[5:5];
    assign _1285 = cfg_pin_modes[11:10];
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
    assign _1282 = pin_out[6:6];
    assign _1281 = _1275[6:6];
    assign _1280 = cfg_pin_modes[13:12];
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
    assign _8348 = _8221[7:7];
    assign _8347 = _8221[6:6];
    assign _8346 = _8221[5:5];
    assign _8345 = _8221[4:4];
    assign _8344 = _8221[3:3];
    assign _8343 = _8221[2:2];
    assign _8342 = _8221[1:1];
    assign _8341 = _8221[0:0];
    always @* begin
        case (_8335)
        0:
            _8349 <= _8341;
        1:
            _8349 <= _8342;
        2:
            _8349 <= _8343;
        3:
            _8349 <= _8344;
        4:
            _8349 <= _8345;
        5:
            _8349 <= _8346;
        6:
            _8349 <= _8347;
        default:
            _8349 <= _8348;
        endcase
    end
    assign _8340 = _8202[0:0];
    assign _8338 = { _8593,
                     _7762 };
    assign _8335 = _503 - _7799;
    assign _8336 = { gnd,
                     _8335 };
    assign _8339 = _8336 < _8338;
    assign _8350 = _8339 ? _8349 : _8340;
    assign _8331 = _8221[7:7];
    assign _8330 = _8221[6:6];
    assign _8329 = _8221[5:5];
    assign _8328 = _8221[4:4];
    assign _8327 = _8221[3:3];
    assign _8326 = _8221[2:2];
    assign _8325 = _8221[1:1];
    assign _8324 = _8221[0:0];
    always @* begin
        case (_8318)
        0:
            _8332 <= _8324;
        1:
            _8332 <= _8325;
        2:
            _8332 <= _8326;
        3:
            _8332 <= _8327;
        4:
            _8332 <= _8328;
        5:
            _8332 <= _8329;
        6:
            _8332 <= _8330;
        default:
            _8332 <= _8331;
        endcase
    end
    assign _8323 = _8202[1:1];
    assign _8321 = { _8593,
                     _7762 };
    assign _8318 = _501 - _7799;
    assign _8319 = { gnd,
                     _8318 };
    assign _8322 = _8319 < _8321;
    assign _8333 = _8322 ? _8332 : _8323;
    assign _8314 = _8221[7:7];
    assign _8313 = _8221[6:6];
    assign _8312 = _8221[5:5];
    assign _8311 = _8221[4:4];
    assign _8310 = _8221[3:3];
    assign _8309 = _8221[2:2];
    assign _8308 = _8221[1:1];
    assign _8307 = _8221[0:0];
    always @* begin
        case (_8301)
        0:
            _8315 <= _8307;
        1:
            _8315 <= _8308;
        2:
            _8315 <= _8309;
        3:
            _8315 <= _8310;
        4:
            _8315 <= _8311;
        5:
            _8315 <= _8312;
        6:
            _8315 <= _8313;
        default:
            _8315 <= _8314;
        endcase
    end
    assign _8306 = _8202[2:2];
    assign _8304 = { _8593,
                     _7762 };
    assign _8301 = _499 - _7799;
    assign _8302 = { gnd,
                     _8301 };
    assign _8305 = _8302 < _8304;
    assign _8316 = _8305 ? _8315 : _8306;
    assign _8297 = _8221[7:7];
    assign _8296 = _8221[6:6];
    assign _8295 = _8221[5:5];
    assign _8294 = _8221[4:4];
    assign _8293 = _8221[3:3];
    assign _8292 = _8221[2:2];
    assign _8291 = _8221[1:1];
    assign _8290 = _8221[0:0];
    always @* begin
        case (_8284)
        0:
            _8298 <= _8290;
        1:
            _8298 <= _8291;
        2:
            _8298 <= _8292;
        3:
            _8298 <= _8293;
        4:
            _8298 <= _8294;
        5:
            _8298 <= _8295;
        6:
            _8298 <= _8296;
        default:
            _8298 <= _8297;
        endcase
    end
    assign _8289 = _8202[3:3];
    assign _8287 = { _8593,
                     _7762 };
    assign _8284 = _497 - _7799;
    assign _8285 = { gnd,
                     _8284 };
    assign _8288 = _8285 < _8287;
    assign _8299 = _8288 ? _8298 : _8289;
    assign _8280 = _8221[7:7];
    assign _8279 = _8221[6:6];
    assign _8278 = _8221[5:5];
    assign _8277 = _8221[4:4];
    assign _8276 = _8221[3:3];
    assign _8275 = _8221[2:2];
    assign _8274 = _8221[1:1];
    assign _8273 = _8221[0:0];
    always @* begin
        case (_8267)
        0:
            _8281 <= _8273;
        1:
            _8281 <= _8274;
        2:
            _8281 <= _8275;
        3:
            _8281 <= _8276;
        4:
            _8281 <= _8277;
        5:
            _8281 <= _8278;
        6:
            _8281 <= _8279;
        default:
            _8281 <= _8280;
        endcase
    end
    assign _8272 = _8202[4:4];
    assign _8270 = { _8593,
                     _7762 };
    assign _8267 = _495 - _7799;
    assign _8268 = { gnd,
                     _8267 };
    assign _8271 = _8268 < _8270;
    assign _8282 = _8271 ? _8281 : _8272;
    assign _8263 = _8221[7:7];
    assign _8262 = _8221[6:6];
    assign _8261 = _8221[5:5];
    assign _8260 = _8221[4:4];
    assign _8259 = _8221[3:3];
    assign _8258 = _8221[2:2];
    assign _8257 = _8221[1:1];
    assign _8256 = _8221[0:0];
    always @* begin
        case (_8250)
        0:
            _8264 <= _8256;
        1:
            _8264 <= _8257;
        2:
            _8264 <= _8258;
        3:
            _8264 <= _8259;
        4:
            _8264 <= _8260;
        5:
            _8264 <= _8261;
        6:
            _8264 <= _8262;
        default:
            _8264 <= _8263;
        endcase
    end
    assign _8255 = _8202[5:5];
    assign _8253 = { _8593,
                     _7762 };
    assign _8250 = _493 - _7799;
    assign _8251 = { gnd,
                     _8250 };
    assign _8254 = _8251 < _8253;
    assign _8265 = _8254 ? _8264 : _8255;
    assign _8246 = _8221[7:7];
    assign _8245 = _8221[6:6];
    assign _8244 = _8221[5:5];
    assign _8243 = _8221[4:4];
    assign _8242 = _8221[3:3];
    assign _8241 = _8221[2:2];
    assign _8240 = _8221[1:1];
    assign _8239 = _8221[0:0];
    always @* begin
        case (_8233)
        0:
            _8247 <= _8239;
        1:
            _8247 <= _8240;
        2:
            _8247 <= _8241;
        3:
            _8247 <= _8242;
        4:
            _8247 <= _8243;
        5:
            _8247 <= _8244;
        6:
            _8247 <= _8245;
        default:
            _8247 <= _8246;
        endcase
    end
    assign _8238 = _8202[6:6];
    assign _8236 = { _8593,
                     _7762 };
    assign _8233 = _491 - _7799;
    assign _8234 = { gnd,
                     _8233 };
    assign _8237 = _8234 < _8236;
    assign _8248 = _8237 ? _8247 : _8238;
    assign _8229 = _8221[7:7];
    assign _8228 = _8221[6:6];
    assign _8227 = _8221[5:5];
    assign _8226 = _8221[4:4];
    assign _8225 = _8221[3:3];
    assign _8224 = _8221[2:2];
    assign _8223 = _8221[1:1];
    assign _8216 = _8214[3:2];
    assign _8217 = { _8593,
                     _8216 };
    assign _8212 = _7761[3:1];
    assign _8213 = { _1196,
                     _8212 };
    assign _8210 = _8207[0:0];
    assign _8214 = _8210 ? _8213 : _7761;
    assign _8209 = _8207[1:1];
    assign _8218 = _8209 ? _8217 : _8214;
    assign _8206 = { gnd,
                     _7762 };
    assign _8207 = _495 - _8206;
    assign _8208 = _8207[2:2];
    assign _8220 = _8208 ? _1156 : _8218;
    assign _8221 = { _1156,
                     _8220 };
    assign _8222 = _8221[0:0];
    always @* begin
        case (_7800)
        0:
            _8230 <= _8222;
        1:
            _8230 <= _8223;
        2:
            _8230 <= _8224;
        3:
            _8230 <= _8225;
        4:
            _8230 <= _8226;
        5:
            _8230 <= _8227;
        6:
            _8230 <= _8228;
        default:
            _8230 <= _8229;
        endcase
    end
    assign _8198 = _4734[7:7];
    assign _8197 = _4734[6:6];
    assign _8196 = _4734[5:5];
    assign _8195 = _4734[4:4];
    assign _8194 = _4734[3:3];
    assign _8193 = _4734[2:2];
    assign _8192 = _4734[1:1];
    assign _8191 = _4734[0:0];
    always @* begin
        case (_8187)
        0:
            _8199 <= _8191;
        1:
            _8199 <= _8192;
        2:
            _8199 <= _8193;
        3:
            _8199 <= _8194;
        4:
            _8199 <= _8195;
        5:
            _8199 <= _8196;
        6:
            _8199 <= _8197;
        default:
            _8199 <= _8198;
        endcase
    end
    assign _8190 = _66[0:0];
    assign _8187 = _503 - _7950;
    assign _8188 = { _8593,
                     _8187 };
    assign _8189 = _8188 < _4543;
    assign _8200 = _8189 ? _8199 : _8190;
    assign _8182 = _4734[7:7];
    assign _8181 = _4734[6:6];
    assign _8180 = _4734[5:5];
    assign _8179 = _4734[4:4];
    assign _8178 = _4734[3:3];
    assign _8177 = _4734[2:2];
    assign _8176 = _4734[1:1];
    assign _8175 = _4734[0:0];
    always @* begin
        case (_8171)
        0:
            _8183 <= _8175;
        1:
            _8183 <= _8176;
        2:
            _8183 <= _8177;
        3:
            _8183 <= _8178;
        4:
            _8183 <= _8179;
        5:
            _8183 <= _8180;
        6:
            _8183 <= _8181;
        default:
            _8183 <= _8182;
        endcase
    end
    assign _8174 = _66[1:1];
    assign _8171 = _501 - _7950;
    assign _8172 = { _8593,
                     _8171 };
    assign _8173 = _8172 < _4543;
    assign _8184 = _8173 ? _8183 : _8174;
    assign _8166 = _4734[7:7];
    assign _8165 = _4734[6:6];
    assign _8164 = _4734[5:5];
    assign _8163 = _4734[4:4];
    assign _8162 = _4734[3:3];
    assign _8161 = _4734[2:2];
    assign _8160 = _4734[1:1];
    assign _8159 = _4734[0:0];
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
    assign _8158 = _66[2:2];
    assign _8155 = _499 - _7950;
    assign _8156 = { _8593,
                     _8155 };
    assign _8157 = _8156 < _4543;
    assign _8168 = _8157 ? _8167 : _8158;
    assign _8150 = _4734[7:7];
    assign _8149 = _4734[6:6];
    assign _8148 = _4734[5:5];
    assign _8147 = _4734[4:4];
    assign _8146 = _4734[3:3];
    assign _8145 = _4734[2:2];
    assign _8144 = _4734[1:1];
    assign _8143 = _4734[0:0];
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
    assign _8142 = _66[3:3];
    assign _8139 = _497 - _7950;
    assign _8140 = { _8593,
                     _8139 };
    assign _8141 = _8140 < _4543;
    assign _8152 = _8141 ? _8151 : _8142;
    assign _8134 = _4734[7:7];
    assign _8133 = _4734[6:6];
    assign _8132 = _4734[5:5];
    assign _8131 = _4734[4:4];
    assign _8130 = _4734[3:3];
    assign _8129 = _4734[2:2];
    assign _8128 = _4734[1:1];
    assign _8127 = _4734[0:0];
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
    assign _8126 = _66[4:4];
    assign _8123 = _495 - _7950;
    assign _8124 = { _8593,
                     _8123 };
    assign _8125 = _8124 < _4543;
    assign _8136 = _8125 ? _8135 : _8126;
    assign _8118 = _4734[7:7];
    assign _8117 = _4734[6:6];
    assign _8116 = _4734[5:5];
    assign _8115 = _4734[4:4];
    assign _8114 = _4734[3:3];
    assign _8113 = _4734[2:2];
    assign _8112 = _4734[1:1];
    assign _8111 = _4734[0:0];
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
    assign _8110 = _66[5:5];
    assign _8107 = _493 - _7950;
    assign _8108 = { _8593,
                     _8107 };
    assign _8109 = _8108 < _4543;
    assign _8120 = _8109 ? _8119 : _8110;
    assign _8102 = _4734[7:7];
    assign _8101 = _4734[6:6];
    assign _8100 = _4734[5:5];
    assign _8099 = _4734[4:4];
    assign _8098 = _4734[3:3];
    assign _8097 = _4734[2:2];
    assign _8096 = _4734[1:1];
    assign _8095 = _4734[0:0];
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
    assign _8094 = _66[6:6];
    assign _8091 = _491 - _7950;
    assign _8092 = { _8593,
                     _8091 };
    assign _8093 = _8092 < _4543;
    assign _8104 = _8093 ? _8103 : _8094;
    assign _8086 = _4734[7:7];
    assign _8085 = _4734[6:6];
    assign _8084 = _4734[5:5];
    assign _8083 = _4734[4:4];
    assign _8082 = _4734[3:3];
    assign _8081 = _4734[2:2];
    assign _8080 = _4734[1:1];
    assign _8079 = _4734[0:0];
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
    assign _8078 = _66[7:7];
    assign _8075 = _489 - _7950;
    assign _8076 = { _8593,
                     _8075 };
    assign _8077 = _8076 < _4543;
    assign _8088 = _8077 ? _8087 : _8078;
    assign _8201 = { _8088,
                     _8104,
                     _8120,
                     _8136,
                     _8152,
                     _8168,
                     _8184,
                     _8200 };
    assign _8068 = _7498[7:7];
    assign _8067 = _7498[6:6];
    assign _8066 = _7498[5:5];
    assign _8065 = _7498[4:4];
    assign _8064 = _7498[3:3];
    assign _8063 = _7498[2:2];
    assign _8062 = _7498[1:1];
    assign _8061 = _7498[0:0];
    always @* begin
        case (_8057)
        0:
            _8069 <= _8061;
        1:
            _8069 <= _8062;
        2:
            _8069 <= _8063;
        3:
            _8069 <= _8064;
        4:
            _8069 <= _8065;
        5:
            _8069 <= _8066;
        6:
            _8069 <= _8067;
        default:
            _8069 <= _8068;
        endcase
    end
    assign _8060 = _66[0:0];
    assign _8057 = _503 - _7950;
    assign _8058 = { gnd,
                     _8057 };
    assign _8059 = _8058 < _7953;
    assign _8070 = _8059 ? _8069 : _8060;
    assign _8053 = _7498[7:7];
    assign _8052 = _7498[6:6];
    assign _8051 = _7498[5:5];
    assign _8050 = _7498[4:4];
    assign _8049 = _7498[3:3];
    assign _8048 = _7498[2:2];
    assign _8047 = _7498[1:1];
    assign _8046 = _7498[0:0];
    always @* begin
        case (_8042)
        0:
            _8054 <= _8046;
        1:
            _8054 <= _8047;
        2:
            _8054 <= _8048;
        3:
            _8054 <= _8049;
        4:
            _8054 <= _8050;
        5:
            _8054 <= _8051;
        6:
            _8054 <= _8052;
        default:
            _8054 <= _8053;
        endcase
    end
    assign _8045 = _66[1:1];
    assign _8042 = _501 - _7950;
    assign _8043 = { gnd,
                     _8042 };
    assign _8044 = _8043 < _7953;
    assign _8055 = _8044 ? _8054 : _8045;
    assign _8038 = _7498[7:7];
    assign _8037 = _7498[6:6];
    assign _8036 = _7498[5:5];
    assign _8035 = _7498[4:4];
    assign _8034 = _7498[3:3];
    assign _8033 = _7498[2:2];
    assign _8032 = _7498[1:1];
    assign _8031 = _7498[0:0];
    always @* begin
        case (_8027)
        0:
            _8039 <= _8031;
        1:
            _8039 <= _8032;
        2:
            _8039 <= _8033;
        3:
            _8039 <= _8034;
        4:
            _8039 <= _8035;
        5:
            _8039 <= _8036;
        6:
            _8039 <= _8037;
        default:
            _8039 <= _8038;
        endcase
    end
    assign _8030 = _66[2:2];
    assign _8027 = _499 - _7950;
    assign _8028 = { gnd,
                     _8027 };
    assign _8029 = _8028 < _7953;
    assign _8040 = _8029 ? _8039 : _8030;
    assign _8023 = _7498[7:7];
    assign _8022 = _7498[6:6];
    assign _8021 = _7498[5:5];
    assign _8020 = _7498[4:4];
    assign _8019 = _7498[3:3];
    assign _8018 = _7498[2:2];
    assign _8017 = _7498[1:1];
    assign _8016 = _7498[0:0];
    always @* begin
        case (_8012)
        0:
            _8024 <= _8016;
        1:
            _8024 <= _8017;
        2:
            _8024 <= _8018;
        3:
            _8024 <= _8019;
        4:
            _8024 <= _8020;
        5:
            _8024 <= _8021;
        6:
            _8024 <= _8022;
        default:
            _8024 <= _8023;
        endcase
    end
    assign _8015 = _66[3:3];
    assign _8012 = _497 - _7950;
    assign _8013 = { gnd,
                     _8012 };
    assign _8014 = _8013 < _7953;
    assign _8025 = _8014 ? _8024 : _8015;
    assign _8008 = _7498[7:7];
    assign _8007 = _7498[6:6];
    assign _8006 = _7498[5:5];
    assign _8005 = _7498[4:4];
    assign _8004 = _7498[3:3];
    assign _8003 = _7498[2:2];
    assign _8002 = _7498[1:1];
    assign _8001 = _7498[0:0];
    always @* begin
        case (_7997)
        0:
            _8009 <= _8001;
        1:
            _8009 <= _8002;
        2:
            _8009 <= _8003;
        3:
            _8009 <= _8004;
        4:
            _8009 <= _8005;
        5:
            _8009 <= _8006;
        6:
            _8009 <= _8007;
        default:
            _8009 <= _8008;
        endcase
    end
    assign _8000 = _66[4:4];
    assign _7997 = _495 - _7950;
    assign _7998 = { gnd,
                     _7997 };
    assign _7999 = _7998 < _7953;
    assign _8010 = _7999 ? _8009 : _8000;
    assign _7993 = _7498[7:7];
    assign _7992 = _7498[6:6];
    assign _7991 = _7498[5:5];
    assign _7990 = _7498[4:4];
    assign _7989 = _7498[3:3];
    assign _7988 = _7498[2:2];
    assign _7987 = _7498[1:1];
    assign _7986 = _7498[0:0];
    always @* begin
        case (_7982)
        0:
            _7994 <= _7986;
        1:
            _7994 <= _7987;
        2:
            _7994 <= _7988;
        3:
            _7994 <= _7989;
        4:
            _7994 <= _7990;
        5:
            _7994 <= _7991;
        6:
            _7994 <= _7992;
        default:
            _7994 <= _7993;
        endcase
    end
    assign _7985 = _66[5:5];
    assign _7982 = _493 - _7950;
    assign _7983 = { gnd,
                     _7982 };
    assign _7984 = _7983 < _7953;
    assign _7995 = _7984 ? _7994 : _7985;
    assign _7978 = _7498[7:7];
    assign _7977 = _7498[6:6];
    assign _7976 = _7498[5:5];
    assign _7975 = _7498[4:4];
    assign _7974 = _7498[3:3];
    assign _7973 = _7498[2:2];
    assign _7972 = _7498[1:1];
    assign _7971 = _7498[0:0];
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
    assign _7970 = _66[6:6];
    assign _7967 = _491 - _7950;
    assign _7968 = { gnd,
                     _7967 };
    assign _7969 = _7968 < _7953;
    assign _7980 = _7969 ? _7979 : _7970;
    assign _7963 = _7498[7:7];
    assign _7962 = _7498[6:6];
    assign _7961 = _7498[5:5];
    assign _7960 = _7498[4:4];
    assign _7959 = _7498[3:3];
    assign _7958 = _7498[2:2];
    assign _7957 = _7498[1:1];
    assign _7956 = _7498[0:0];
    always @* begin
        case (_7951)
        0:
            _7964 <= _7956;
        1:
            _7964 <= _7957;
        2:
            _7964 <= _7958;
        3:
            _7964 <= _7959;
        4:
            _7964 <= _7960;
        5:
            _7964 <= _7961;
        6:
            _7964 <= _7962;
        default:
            _7964 <= _7963;
        endcase
    end
    assign _7955 = _66[7:7];
    assign _7953 = cfg_t3_out_cfg[7:4];
    assign _881 = 8'b00010000;
    assign _2083 = _482[7:0];
    assign _2077 = 7'b1010010;
    assign _2078 = _460 == _2077;
    assign _2076 = _454 & _458;
    assign _2079 = _2076 & _2078;
    assign _2082 = _2079 & _2081;
    assign _2084 = _2082 ? _2083 : cfg_t3_out_cfg;
    assign _47 = _2084;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_out_cfg <= _881;
        else
            cfg_t3_out_cfg <= _47;
    end
    assign _7950 = cfg_t3_out_cfg[2:0];
    assign _7951 = _489 - _7950;
    assign _7952 = { gnd,
                     _7951 };
    assign _7954 = _7952 < _7953;
    assign _7965 = _7954 ? _7964 : _7955;
    assign _8071 = { _7965,
                     _7980,
                     _7995,
                     _8010,
                     _8025,
                     _8040,
                     _8055,
                     _8070 };
    assign _7944 = _7662[7:7];
    assign _7943 = _7662[6:6];
    assign _7942 = _7662[5:5];
    assign _7941 = _7662[4:4];
    assign _7940 = _7662[3:3];
    assign _7939 = _7662[2:2];
    assign _7938 = _7662[1:1];
    assign _7937 = _7662[0:0];
    always @* begin
        case (_7933)
        0:
            _7945 <= _7937;
        1:
            _7945 <= _7938;
        2:
            _7945 <= _7939;
        3:
            _7945 <= _7940;
        4:
            _7945 <= _7941;
        5:
            _7945 <= _7942;
        6:
            _7945 <= _7943;
        default:
            _7945 <= _7944;
        endcase
    end
    assign _7936 = _66[0:0];
    assign _7933 = _503 - _7826;
    assign _7934 = { gnd,
                     _7933 };
    assign _7935 = _7934 < _7829;
    assign _7946 = _7935 ? _7945 : _7936;
    assign _7929 = _7662[7:7];
    assign _7928 = _7662[6:6];
    assign _7927 = _7662[5:5];
    assign _7926 = _7662[4:4];
    assign _7925 = _7662[3:3];
    assign _7924 = _7662[2:2];
    assign _7923 = _7662[1:1];
    assign _7922 = _7662[0:0];
    always @* begin
        case (_7918)
        0:
            _7930 <= _7922;
        1:
            _7930 <= _7923;
        2:
            _7930 <= _7924;
        3:
            _7930 <= _7925;
        4:
            _7930 <= _7926;
        5:
            _7930 <= _7927;
        6:
            _7930 <= _7928;
        default:
            _7930 <= _7929;
        endcase
    end
    assign _7921 = _66[1:1];
    assign _7918 = _501 - _7826;
    assign _7919 = { gnd,
                     _7918 };
    assign _7920 = _7919 < _7829;
    assign _7931 = _7920 ? _7930 : _7921;
    assign _7914 = _7662[7:7];
    assign _7913 = _7662[6:6];
    assign _7912 = _7662[5:5];
    assign _7911 = _7662[4:4];
    assign _7910 = _7662[3:3];
    assign _7909 = _7662[2:2];
    assign _7908 = _7662[1:1];
    assign _7907 = _7662[0:0];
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
    assign _7906 = _66[2:2];
    assign _7903 = _499 - _7826;
    assign _7904 = { gnd,
                     _7903 };
    assign _7905 = _7904 < _7829;
    assign _7916 = _7905 ? _7915 : _7906;
    assign _7899 = _7662[7:7];
    assign _7898 = _7662[6:6];
    assign _7897 = _7662[5:5];
    assign _7896 = _7662[4:4];
    assign _7895 = _7662[3:3];
    assign _7894 = _7662[2:2];
    assign _7893 = _7662[1:1];
    assign _7892 = _7662[0:0];
    always @* begin
        case (_7888)
        0:
            _7900 <= _7892;
        1:
            _7900 <= _7893;
        2:
            _7900 <= _7894;
        3:
            _7900 <= _7895;
        4:
            _7900 <= _7896;
        5:
            _7900 <= _7897;
        6:
            _7900 <= _7898;
        default:
            _7900 <= _7899;
        endcase
    end
    assign _7891 = _66[3:3];
    assign _7888 = _497 - _7826;
    assign _7889 = { gnd,
                     _7888 };
    assign _7890 = _7889 < _7829;
    assign _7901 = _7890 ? _7900 : _7891;
    assign _7884 = _7662[7:7];
    assign _7883 = _7662[6:6];
    assign _7882 = _7662[5:5];
    assign _7881 = _7662[4:4];
    assign _7880 = _7662[3:3];
    assign _7879 = _7662[2:2];
    assign _7878 = _7662[1:1];
    assign _7877 = _7662[0:0];
    always @* begin
        case (_7873)
        0:
            _7885 <= _7877;
        1:
            _7885 <= _7878;
        2:
            _7885 <= _7879;
        3:
            _7885 <= _7880;
        4:
            _7885 <= _7881;
        5:
            _7885 <= _7882;
        6:
            _7885 <= _7883;
        default:
            _7885 <= _7884;
        endcase
    end
    assign _7876 = _66[4:4];
    assign _7873 = _495 - _7826;
    assign _7874 = { gnd,
                     _7873 };
    assign _7875 = _7874 < _7829;
    assign _7886 = _7875 ? _7885 : _7876;
    assign _7869 = _7662[7:7];
    assign _7868 = _7662[6:6];
    assign _7867 = _7662[5:5];
    assign _7866 = _7662[4:4];
    assign _7865 = _7662[3:3];
    assign _7864 = _7662[2:2];
    assign _7863 = _7662[1:1];
    assign _7862 = _7662[0:0];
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
    assign _7861 = _66[5:5];
    assign _7858 = _493 - _7826;
    assign _7859 = { gnd,
                     _7858 };
    assign _7860 = _7859 < _7829;
    assign _7871 = _7860 ? _7870 : _7861;
    assign _7854 = _7662[7:7];
    assign _7853 = _7662[6:6];
    assign _7852 = _7662[5:5];
    assign _7851 = _7662[4:4];
    assign _7850 = _7662[3:3];
    assign _7849 = _7662[2:2];
    assign _7848 = _7662[1:1];
    assign _7847 = _7662[0:0];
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
    assign _7846 = _66[6:6];
    assign _7843 = _491 - _7826;
    assign _7844 = { gnd,
                     _7843 };
    assign _7845 = _7844 < _7829;
    assign _7856 = _7845 ? _7855 : _7846;
    assign _7839 = _7662[7:7];
    assign _7838 = _7662[6:6];
    assign _7837 = _7662[5:5];
    assign _7836 = _7662[4:4];
    assign _7835 = _7662[3:3];
    assign _7834 = _7662[2:2];
    assign _7833 = _7662[1:1];
    assign _7832 = _7662[0:0];
    always @* begin
        case (_7827)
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
    assign _7831 = _66[7:7];
    assign _7829 = cfg_t3_set_cfg[7:4];
    assign _2090 = _482[7:0];
    assign _2086 = 7'b1010011;
    assign _2087 = _460 == _2086;
    assign _2085 = _454 & _458;
    assign _2088 = _2085 & _2087;
    assign _2089 = _2088 & _2081;
    assign _2091 = _2089 ? _2090 : cfg_t3_set_cfg;
    assign _48 = _2091;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_set_cfg <= _881;
        else
            cfg_t3_set_cfg <= _48;
    end
    assign _7826 = cfg_t3_set_cfg[2:0];
    assign _7827 = _489 - _7826;
    assign _7828 = { gnd,
                     _7827 };
    assign _7830 = _7828 < _7829;
    assign _7841 = _7830 ? _7840 : _7831;
    assign _7947 = { _7841,
                     _7856,
                     _7871,
                     _7886,
                     _7901,
                     _7916,
                     _7931,
                     _7946 };
    assign _4428 = _4301[7:7];
    assign _4427 = _4301[6:6];
    assign _4426 = _4301[5:5];
    assign _4425 = _4301[4:4];
    assign _4424 = _4301[3:3];
    assign _4423 = _4301[2:2];
    assign _4422 = _4301[1:1];
    assign _4421 = _4301[0:0];
    always @* begin
        case (_4415)
        0:
            _4429 <= _4421;
        1:
            _4429 <= _4422;
        2:
            _4429 <= _4423;
        3:
            _4429 <= _4424;
        4:
            _4429 <= _4425;
        5:
            _4429 <= _4426;
        6:
            _4429 <= _4427;
        default:
            _4429 <= _4428;
        endcase
    end
    assign _4420 = _4281[0:0];
    assign _4418 = { _8593,
                     _3701 };
    assign _4415 = _503 - _3697;
    assign _4416 = { gnd,
                     _4415 };
    assign _4419 = _4416 < _4418;
    assign _4430 = _4419 ? _4429 : _4420;
    assign _4411 = _4301[7:7];
    assign _4410 = _4301[6:6];
    assign _4409 = _4301[5:5];
    assign _4408 = _4301[4:4];
    assign _4407 = _4301[3:3];
    assign _4406 = _4301[2:2];
    assign _4405 = _4301[1:1];
    assign _4404 = _4301[0:0];
    always @* begin
        case (_4398)
        0:
            _4412 <= _4404;
        1:
            _4412 <= _4405;
        2:
            _4412 <= _4406;
        3:
            _4412 <= _4407;
        4:
            _4412 <= _4408;
        5:
            _4412 <= _4409;
        6:
            _4412 <= _4410;
        default:
            _4412 <= _4411;
        endcase
    end
    assign _4403 = _4281[1:1];
    assign _4401 = { _8593,
                     _3701 };
    assign _4398 = _501 - _3697;
    assign _4399 = { gnd,
                     _4398 };
    assign _4402 = _4399 < _4401;
    assign _4413 = _4402 ? _4412 : _4403;
    assign _4394 = _4301[7:7];
    assign _4393 = _4301[6:6];
    assign _4392 = _4301[5:5];
    assign _4391 = _4301[4:4];
    assign _4390 = _4301[3:3];
    assign _4389 = _4301[2:2];
    assign _4388 = _4301[1:1];
    assign _4387 = _4301[0:0];
    always @* begin
        case (_4381)
        0:
            _4395 <= _4387;
        1:
            _4395 <= _4388;
        2:
            _4395 <= _4389;
        3:
            _4395 <= _4390;
        4:
            _4395 <= _4391;
        5:
            _4395 <= _4392;
        6:
            _4395 <= _4393;
        default:
            _4395 <= _4394;
        endcase
    end
    assign _4386 = _4281[2:2];
    assign _4384 = { _8593,
                     _3701 };
    assign _4381 = _499 - _3697;
    assign _4382 = { gnd,
                     _4381 };
    assign _4385 = _4382 < _4384;
    assign _4396 = _4385 ? _4395 : _4386;
    assign _4377 = _4301[7:7];
    assign _4376 = _4301[6:6];
    assign _4375 = _4301[5:5];
    assign _4374 = _4301[4:4];
    assign _4373 = _4301[3:3];
    assign _4372 = _4301[2:2];
    assign _4371 = _4301[1:1];
    assign _4370 = _4301[0:0];
    always @* begin
        case (_4364)
        0:
            _4378 <= _4370;
        1:
            _4378 <= _4371;
        2:
            _4378 <= _4372;
        3:
            _4378 <= _4373;
        4:
            _4378 <= _4374;
        5:
            _4378 <= _4375;
        6:
            _4378 <= _4376;
        default:
            _4378 <= _4377;
        endcase
    end
    assign _4369 = _4281[3:3];
    assign _4367 = { _8593,
                     _3701 };
    assign _4364 = _497 - _3697;
    assign _4365 = { gnd,
                     _4364 };
    assign _4368 = _4365 < _4367;
    assign _4379 = _4368 ? _4378 : _4369;
    assign _4360 = _4301[7:7];
    assign _4359 = _4301[6:6];
    assign _4358 = _4301[5:5];
    assign _4357 = _4301[4:4];
    assign _4356 = _4301[3:3];
    assign _4355 = _4301[2:2];
    assign _4354 = _4301[1:1];
    assign _4353 = _4301[0:0];
    always @* begin
        case (_4347)
        0:
            _4361 <= _4353;
        1:
            _4361 <= _4354;
        2:
            _4361 <= _4355;
        3:
            _4361 <= _4356;
        4:
            _4361 <= _4357;
        5:
            _4361 <= _4358;
        6:
            _4361 <= _4359;
        default:
            _4361 <= _4360;
        endcase
    end
    assign _4352 = _4281[4:4];
    assign _4350 = { _8593,
                     _3701 };
    assign _4347 = _495 - _3697;
    assign _4348 = { gnd,
                     _4347 };
    assign _4351 = _4348 < _4350;
    assign _4362 = _4351 ? _4361 : _4352;
    assign _4343 = _4301[7:7];
    assign _4342 = _4301[6:6];
    assign _4341 = _4301[5:5];
    assign _4340 = _4301[4:4];
    assign _4339 = _4301[3:3];
    assign _4338 = _4301[2:2];
    assign _4337 = _4301[1:1];
    assign _4336 = _4301[0:0];
    always @* begin
        case (_4330)
        0:
            _4344 <= _4336;
        1:
            _4344 <= _4337;
        2:
            _4344 <= _4338;
        3:
            _4344 <= _4339;
        4:
            _4344 <= _4340;
        5:
            _4344 <= _4341;
        6:
            _4344 <= _4342;
        default:
            _4344 <= _4343;
        endcase
    end
    assign _4335 = _4281[5:5];
    assign _4333 = { _8593,
                     _3701 };
    assign _4330 = _493 - _3697;
    assign _4331 = { gnd,
                     _4330 };
    assign _4334 = _4331 < _4333;
    assign _4345 = _4334 ? _4344 : _4335;
    assign _4326 = _4301[7:7];
    assign _4325 = _4301[6:6];
    assign _4324 = _4301[5:5];
    assign _4323 = _4301[4:4];
    assign _4322 = _4301[3:3];
    assign _4321 = _4301[2:2];
    assign _4320 = _4301[1:1];
    assign _4319 = _4301[0:0];
    always @* begin
        case (_4313)
        0:
            _4327 <= _4319;
        1:
            _4327 <= _4320;
        2:
            _4327 <= _4321;
        3:
            _4327 <= _4322;
        4:
            _4327 <= _4323;
        5:
            _4327 <= _4324;
        6:
            _4327 <= _4325;
        default:
            _4327 <= _4326;
        endcase
    end
    assign _4318 = _4281[6:6];
    assign _4316 = { _8593,
                     _3701 };
    assign _4313 = _491 - _3697;
    assign _4314 = { gnd,
                     _4313 };
    assign _4317 = _4314 < _4316;
    assign _4328 = _4317 ? _4327 : _4318;
    assign _4309 = _4301[7:7];
    assign _4308 = _4301[6:6];
    assign _4307 = _4301[5:5];
    assign _4306 = _4301[4:4];
    assign _4305 = _4301[3:3];
    assign _4304 = _4301[2:2];
    assign _4303 = _4301[1:1];
    assign _4296 = _4294[3:2];
    assign _4297 = { _8593,
                     _4296 };
    assign _4292 = _4290[3:1];
    assign _4293 = { _1196,
                     _4292 };
    assign _4289 = _4286[0:0];
    assign _4294 = _4289 ? _4293 : _4290;
    assign _4288 = _4286[1:1];
    assign _4298 = _4288 ? _4297 : _4294;
    assign _4285 = { gnd,
                     _3701 };
    assign _4286 = _495 - _4285;
    assign _4287 = _4286[2:2];
    assign _4300 = _4287 ? _1156 : _4298;
    assign _4301 = { _1156,
                     _4300 };
    assign _4302 = _4301[0:0];
    always @* begin
        case (_3698)
        0:
            _4310 <= _4302;
        1:
            _4310 <= _4303;
        2:
            _4310 <= _4304;
        3:
            _4310 <= _4305;
        4:
            _4310 <= _4306;
        5:
            _4310 <= _4307;
        6:
            _4310 <= _4308;
        default:
            _4310 <= _4309;
        endcase
    end
    assign _4277 = _4157[7:7];
    assign _4276 = _4157[6:6];
    assign _4275 = _4157[5:5];
    assign _4274 = _4157[4:4];
    assign _4273 = _4157[3:3];
    assign _4272 = _4157[2:2];
    assign _4271 = _4157[1:1];
    assign _4270 = _4157[0:0];
    always @* begin
        case (_4266)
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
    assign _4269 = _65[0:0];
    assign _4266 = _503 - _3943;
    assign _4267 = { _8593,
                     _4266 };
    assign _4268 = _4267 < _3776;
    assign _4279 = _4268 ? _4278 : _4269;
    assign _4261 = _4157[7:7];
    assign _4260 = _4157[6:6];
    assign _4259 = _4157[5:5];
    assign _4258 = _4157[4:4];
    assign _4257 = _4157[3:3];
    assign _4256 = _4157[2:2];
    assign _4255 = _4157[1:1];
    assign _4254 = _4157[0:0];
    always @* begin
        case (_4250)
        0:
            _4262 <= _4254;
        1:
            _4262 <= _4255;
        2:
            _4262 <= _4256;
        3:
            _4262 <= _4257;
        4:
            _4262 <= _4258;
        5:
            _4262 <= _4259;
        6:
            _4262 <= _4260;
        default:
            _4262 <= _4261;
        endcase
    end
    assign _4253 = _65[1:1];
    assign _4250 = _501 - _3943;
    assign _4251 = { _8593,
                     _4250 };
    assign _4252 = _4251 < _3776;
    assign _4263 = _4252 ? _4262 : _4253;
    assign _4245 = _4157[7:7];
    assign _4244 = _4157[6:6];
    assign _4243 = _4157[5:5];
    assign _4242 = _4157[4:4];
    assign _4241 = _4157[3:3];
    assign _4240 = _4157[2:2];
    assign _4239 = _4157[1:1];
    assign _4238 = _4157[0:0];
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
    assign _4237 = _65[2:2];
    assign _4234 = _499 - _3943;
    assign _4235 = { _8593,
                     _4234 };
    assign _4236 = _4235 < _3776;
    assign _4247 = _4236 ? _4246 : _4237;
    assign _4229 = _4157[7:7];
    assign _4228 = _4157[6:6];
    assign _4227 = _4157[5:5];
    assign _4226 = _4157[4:4];
    assign _4225 = _4157[3:3];
    assign _4224 = _4157[2:2];
    assign _4223 = _4157[1:1];
    assign _4222 = _4157[0:0];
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
    assign _4221 = _65[3:3];
    assign _4218 = _497 - _3943;
    assign _4219 = { _8593,
                     _4218 };
    assign _4220 = _4219 < _3776;
    assign _4231 = _4220 ? _4230 : _4221;
    assign _4213 = _4157[7:7];
    assign _4212 = _4157[6:6];
    assign _4211 = _4157[5:5];
    assign _4210 = _4157[4:4];
    assign _4209 = _4157[3:3];
    assign _4208 = _4157[2:2];
    assign _4207 = _4157[1:1];
    assign _4206 = _4157[0:0];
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
    assign _4205 = _65[4:4];
    assign _4202 = _495 - _3943;
    assign _4203 = { _8593,
                     _4202 };
    assign _4204 = _4203 < _3776;
    assign _4215 = _4204 ? _4214 : _4205;
    assign _4197 = _4157[7:7];
    assign _4196 = _4157[6:6];
    assign _4195 = _4157[5:5];
    assign _4194 = _4157[4:4];
    assign _4193 = _4157[3:3];
    assign _4192 = _4157[2:2];
    assign _4191 = _4157[1:1];
    assign _4190 = _4157[0:0];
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
    assign _4189 = _65[5:5];
    assign _4186 = _493 - _3943;
    assign _4187 = { _8593,
                     _4186 };
    assign _4188 = _4187 < _3776;
    assign _4199 = _4188 ? _4198 : _4189;
    assign _4181 = _4157[7:7];
    assign _4180 = _4157[6:6];
    assign _4179 = _4157[5:5];
    assign _4178 = _4157[4:4];
    assign _4177 = _4157[3:3];
    assign _4176 = _4157[2:2];
    assign _4175 = _4157[1:1];
    assign _4174 = _4157[0:0];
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
    assign _4173 = _65[6:6];
    assign _4170 = _491 - _3943;
    assign _4171 = { _8593,
                     _4170 };
    assign _4172 = _4171 < _3776;
    assign _4183 = _4172 ? _4182 : _4173;
    assign _4165 = _4157[7:7];
    assign _4164 = _4157[6:6];
    assign _4163 = _4157[5:5];
    assign _4162 = _4157[4:4];
    assign _4161 = _4157[3:3];
    assign _4160 = _4157[2:2];
    assign _4159 = _4157[1:1];
    assign _4158 = _4157[0:0];
    always @* begin
        case (_4095)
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
    assign _4098 = _65[7:7];
    assign _4095 = _489 - _3943;
    assign _4096 = { _8593,
                     _4095 };
    assign _4097 = _4096 < _3776;
    assign _4167 = _4097 ? _4166 : _4098;
    assign _4280 = { _4167,
                     _4183,
                     _4199,
                     _4215,
                     _4231,
                     _4247,
                     _4263,
                     _4279 };
    assign _4088 = _3975[7:7];
    assign _4087 = _3975[6:6];
    assign _4086 = _3975[5:5];
    assign _4085 = _3975[4:4];
    assign _4084 = _3975[3:3];
    assign _4083 = _3975[2:2];
    assign _4082 = _3975[1:1];
    assign _4081 = _3975[0:0];
    always @* begin
        case (_4077)
        0:
            _4089 <= _4081;
        1:
            _4089 <= _4082;
        2:
            _4089 <= _4083;
        3:
            _4089 <= _4084;
        4:
            _4089 <= _4085;
        5:
            _4089 <= _4086;
        6:
            _4089 <= _4087;
        default:
            _4089 <= _4088;
        endcase
    end
    assign _4080 = _65[0:0];
    assign _4077 = _503 - _3943;
    assign _4078 = { gnd,
                     _4077 };
    assign _4079 = _4078 < _3946;
    assign _4090 = _4079 ? _4089 : _4080;
    assign _4073 = _3975[7:7];
    assign _4072 = _3975[6:6];
    assign _4071 = _3975[5:5];
    assign _4070 = _3975[4:4];
    assign _4069 = _3975[3:3];
    assign _4068 = _3975[2:2];
    assign _4067 = _3975[1:1];
    assign _4066 = _3975[0:0];
    always @* begin
        case (_4062)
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
    assign _4065 = _65[1:1];
    assign _4062 = _501 - _3943;
    assign _4063 = { gnd,
                     _4062 };
    assign _4064 = _4063 < _3946;
    assign _4075 = _4064 ? _4074 : _4065;
    assign _4058 = _3975[7:7];
    assign _4057 = _3975[6:6];
    assign _4056 = _3975[5:5];
    assign _4055 = _3975[4:4];
    assign _4054 = _3975[3:3];
    assign _4053 = _3975[2:2];
    assign _4052 = _3975[1:1];
    assign _4051 = _3975[0:0];
    always @* begin
        case (_4047)
        0:
            _4059 <= _4051;
        1:
            _4059 <= _4052;
        2:
            _4059 <= _4053;
        3:
            _4059 <= _4054;
        4:
            _4059 <= _4055;
        5:
            _4059 <= _4056;
        6:
            _4059 <= _4057;
        default:
            _4059 <= _4058;
        endcase
    end
    assign _4050 = _65[2:2];
    assign _4047 = _499 - _3943;
    assign _4048 = { gnd,
                     _4047 };
    assign _4049 = _4048 < _3946;
    assign _4060 = _4049 ? _4059 : _4050;
    assign _4043 = _3975[7:7];
    assign _4042 = _3975[6:6];
    assign _4041 = _3975[5:5];
    assign _4040 = _3975[4:4];
    assign _4039 = _3975[3:3];
    assign _4038 = _3975[2:2];
    assign _4037 = _3975[1:1];
    assign _4036 = _3975[0:0];
    always @* begin
        case (_4032)
        0:
            _4044 <= _4036;
        1:
            _4044 <= _4037;
        2:
            _4044 <= _4038;
        3:
            _4044 <= _4039;
        4:
            _4044 <= _4040;
        5:
            _4044 <= _4041;
        6:
            _4044 <= _4042;
        default:
            _4044 <= _4043;
        endcase
    end
    assign _4035 = _65[3:3];
    assign _4032 = _497 - _3943;
    assign _4033 = { gnd,
                     _4032 };
    assign _4034 = _4033 < _3946;
    assign _4045 = _4034 ? _4044 : _4035;
    assign _4028 = _3975[7:7];
    assign _4027 = _3975[6:6];
    assign _4026 = _3975[5:5];
    assign _4025 = _3975[4:4];
    assign _4024 = _3975[3:3];
    assign _4023 = _3975[2:2];
    assign _4022 = _3975[1:1];
    assign _4021 = _3975[0:0];
    always @* begin
        case (_4017)
        0:
            _4029 <= _4021;
        1:
            _4029 <= _4022;
        2:
            _4029 <= _4023;
        3:
            _4029 <= _4024;
        4:
            _4029 <= _4025;
        5:
            _4029 <= _4026;
        6:
            _4029 <= _4027;
        default:
            _4029 <= _4028;
        endcase
    end
    assign _4020 = _65[4:4];
    assign _4017 = _495 - _3943;
    assign _4018 = { gnd,
                     _4017 };
    assign _4019 = _4018 < _3946;
    assign _4030 = _4019 ? _4029 : _4020;
    assign _4013 = _3975[7:7];
    assign _4012 = _3975[6:6];
    assign _4011 = _3975[5:5];
    assign _4010 = _3975[4:4];
    assign _4009 = _3975[3:3];
    assign _4008 = _3975[2:2];
    assign _4007 = _3975[1:1];
    assign _4006 = _3975[0:0];
    always @* begin
        case (_4002)
        0:
            _4014 <= _4006;
        1:
            _4014 <= _4007;
        2:
            _4014 <= _4008;
        3:
            _4014 <= _4009;
        4:
            _4014 <= _4010;
        5:
            _4014 <= _4011;
        6:
            _4014 <= _4012;
        default:
            _4014 <= _4013;
        endcase
    end
    assign _4005 = _65[5:5];
    assign _4002 = _493 - _3943;
    assign _4003 = { gnd,
                     _4002 };
    assign _4004 = _4003 < _3946;
    assign _4015 = _4004 ? _4014 : _4005;
    assign _3998 = _3975[7:7];
    assign _3997 = _3975[6:6];
    assign _3996 = _3975[5:5];
    assign _3995 = _3975[4:4];
    assign _3994 = _3975[3:3];
    assign _3993 = _3975[2:2];
    assign _3992 = _3975[1:1];
    assign _3991 = _3975[0:0];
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
    assign _3990 = _65[6:6];
    assign _3987 = _491 - _3943;
    assign _3988 = { gnd,
                     _3987 };
    assign _3989 = _3988 < _3946;
    assign _4000 = _3989 ? _3999 : _3990;
    assign _3983 = _3975[7:7];
    assign _3982 = _3975[6:6];
    assign _3981 = _3975[5:5];
    assign _3980 = _3975[4:4];
    assign _3979 = _3975[3:3];
    assign _3978 = _3975[2:2];
    assign _3977 = _3975[1:1];
    assign _3976 = _3975[0:0];
    always @* begin
        case (_3944)
        0:
            _3984 <= _3976;
        1:
            _3984 <= _3977;
        2:
            _3984 <= _3978;
        3:
            _3984 <= _3979;
        4:
            _3984 <= _3980;
        5:
            _3984 <= _3981;
        6:
            _3984 <= _3982;
        default:
            _3984 <= _3983;
        endcase
    end
    assign _3948 = _65[7:7];
    assign _3946 = cfg_t2_out_cfg[7:4];
    assign _2099 = _482[7:0];
    assign _2093 = 7'b1000010;
    assign _2094 = _460 == _2093;
    assign _2092 = _454 & _458;
    assign _2095 = _2092 & _2094;
    assign _2098 = _2095 & _2097;
    assign _2100 = _2098 ? _2099 : cfg_t2_out_cfg;
    assign _49 = _2100;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_out_cfg <= _881;
        else
            cfg_t2_out_cfg <= _49;
    end
    assign _3943 = cfg_t2_out_cfg[2:0];
    assign _3944 = _489 - _3943;
    assign _3945 = { gnd,
                     _3944 };
    assign _3947 = _3945 < _3946;
    assign _3985 = _3947 ? _3984 : _3948;
    assign _4091 = { _3985,
                     _4000,
                     _4015,
                     _4030,
                     _4045,
                     _4060,
                     _4075,
                     _4090 };
    assign _3937 = _3824[7:7];
    assign _3936 = _3824[6:6];
    assign _3935 = _3824[5:5];
    assign _3934 = _3824[4:4];
    assign _3933 = _3824[3:3];
    assign _3932 = _3824[2:2];
    assign _3931 = _3824[1:1];
    assign _3930 = _3824[0:0];
    always @* begin
        case (_3926)
        0:
            _3938 <= _3930;
        1:
            _3938 <= _3931;
        2:
            _3938 <= _3932;
        3:
            _3938 <= _3933;
        4:
            _3938 <= _3934;
        5:
            _3938 <= _3935;
        6:
            _3938 <= _3936;
        default:
            _3938 <= _3937;
        endcase
    end
    assign _3929 = _65[0:0];
    assign _3926 = _503 - _3816;
    assign _3927 = { gnd,
                     _3926 };
    assign _3928 = _3927 < _3819;
    assign _3939 = _3928 ? _3938 : _3929;
    assign _3922 = _3824[7:7];
    assign _3921 = _3824[6:6];
    assign _3920 = _3824[5:5];
    assign _3919 = _3824[4:4];
    assign _3918 = _3824[3:3];
    assign _3917 = _3824[2:2];
    assign _3916 = _3824[1:1];
    assign _3915 = _3824[0:0];
    always @* begin
        case (_3911)
        0:
            _3923 <= _3915;
        1:
            _3923 <= _3916;
        2:
            _3923 <= _3917;
        3:
            _3923 <= _3918;
        4:
            _3923 <= _3919;
        5:
            _3923 <= _3920;
        6:
            _3923 <= _3921;
        default:
            _3923 <= _3922;
        endcase
    end
    assign _3914 = _65[1:1];
    assign _3911 = _501 - _3816;
    assign _3912 = { gnd,
                     _3911 };
    assign _3913 = _3912 < _3819;
    assign _3924 = _3913 ? _3923 : _3914;
    assign _3907 = _3824[7:7];
    assign _3906 = _3824[6:6];
    assign _3905 = _3824[5:5];
    assign _3904 = _3824[4:4];
    assign _3903 = _3824[3:3];
    assign _3902 = _3824[2:2];
    assign _3901 = _3824[1:1];
    assign _3900 = _3824[0:0];
    always @* begin
        case (_3896)
        0:
            _3908 <= _3900;
        1:
            _3908 <= _3901;
        2:
            _3908 <= _3902;
        3:
            _3908 <= _3903;
        4:
            _3908 <= _3904;
        5:
            _3908 <= _3905;
        6:
            _3908 <= _3906;
        default:
            _3908 <= _3907;
        endcase
    end
    assign _3899 = _65[2:2];
    assign _3896 = _499 - _3816;
    assign _3897 = { gnd,
                     _3896 };
    assign _3898 = _3897 < _3819;
    assign _3909 = _3898 ? _3908 : _3899;
    assign _3892 = _3824[7:7];
    assign _3891 = _3824[6:6];
    assign _3890 = _3824[5:5];
    assign _3889 = _3824[4:4];
    assign _3888 = _3824[3:3];
    assign _3887 = _3824[2:2];
    assign _3886 = _3824[1:1];
    assign _3885 = _3824[0:0];
    always @* begin
        case (_3881)
        0:
            _3893 <= _3885;
        1:
            _3893 <= _3886;
        2:
            _3893 <= _3887;
        3:
            _3893 <= _3888;
        4:
            _3893 <= _3889;
        5:
            _3893 <= _3890;
        6:
            _3893 <= _3891;
        default:
            _3893 <= _3892;
        endcase
    end
    assign _3884 = _65[3:3];
    assign _3881 = _497 - _3816;
    assign _3882 = { gnd,
                     _3881 };
    assign _3883 = _3882 < _3819;
    assign _3894 = _3883 ? _3893 : _3884;
    assign _3877 = _3824[7:7];
    assign _3876 = _3824[6:6];
    assign _3875 = _3824[5:5];
    assign _3874 = _3824[4:4];
    assign _3873 = _3824[3:3];
    assign _3872 = _3824[2:2];
    assign _3871 = _3824[1:1];
    assign _3870 = _3824[0:0];
    always @* begin
        case (_3866)
        0:
            _3878 <= _3870;
        1:
            _3878 <= _3871;
        2:
            _3878 <= _3872;
        3:
            _3878 <= _3873;
        4:
            _3878 <= _3874;
        5:
            _3878 <= _3875;
        6:
            _3878 <= _3876;
        default:
            _3878 <= _3877;
        endcase
    end
    assign _3869 = _65[4:4];
    assign _3866 = _495 - _3816;
    assign _3867 = { gnd,
                     _3866 };
    assign _3868 = _3867 < _3819;
    assign _3879 = _3868 ? _3878 : _3869;
    assign _3862 = _3824[7:7];
    assign _3861 = _3824[6:6];
    assign _3860 = _3824[5:5];
    assign _3859 = _3824[4:4];
    assign _3858 = _3824[3:3];
    assign _3857 = _3824[2:2];
    assign _3856 = _3824[1:1];
    assign _3855 = _3824[0:0];
    always @* begin
        case (_3851)
        0:
            _3863 <= _3855;
        1:
            _3863 <= _3856;
        2:
            _3863 <= _3857;
        3:
            _3863 <= _3858;
        4:
            _3863 <= _3859;
        5:
            _3863 <= _3860;
        6:
            _3863 <= _3861;
        default:
            _3863 <= _3862;
        endcase
    end
    assign _3854 = _65[5:5];
    assign _3851 = _493 - _3816;
    assign _3852 = { gnd,
                     _3851 };
    assign _3853 = _3852 < _3819;
    assign _3864 = _3853 ? _3863 : _3854;
    assign _3847 = _3824[7:7];
    assign _3846 = _3824[6:6];
    assign _3845 = _3824[5:5];
    assign _3844 = _3824[4:4];
    assign _3843 = _3824[3:3];
    assign _3842 = _3824[2:2];
    assign _3841 = _3824[1:1];
    assign _3840 = _3824[0:0];
    always @* begin
        case (_3836)
        0:
            _3848 <= _3840;
        1:
            _3848 <= _3841;
        2:
            _3848 <= _3842;
        3:
            _3848 <= _3843;
        4:
            _3848 <= _3844;
        5:
            _3848 <= _3845;
        6:
            _3848 <= _3846;
        default:
            _3848 <= _3847;
        endcase
    end
    assign _3839 = _65[6:6];
    assign _3836 = _491 - _3816;
    assign _3837 = { gnd,
                     _3836 };
    assign _3838 = _3837 < _3819;
    assign _3849 = _3838 ? _3848 : _3839;
    assign _3832 = _3824[7:7];
    assign _3831 = _3824[6:6];
    assign _3830 = _3824[5:5];
    assign _3829 = _3824[4:4];
    assign _3828 = _3824[3:3];
    assign _3827 = _3824[2:2];
    assign _3826 = _3824[1:1];
    assign _3825 = _3824[0:0];
    always @* begin
        case (_3817)
        0:
            _3833 <= _3825;
        1:
            _3833 <= _3826;
        2:
            _3833 <= _3827;
        3:
            _3833 <= _3828;
        4:
            _3833 <= _3829;
        5:
            _3833 <= _3830;
        6:
            _3833 <= _3831;
        default:
            _3833 <= _3832;
        endcase
    end
    assign _3821 = _65[7:7];
    assign _3819 = cfg_t2_set_cfg[7:4];
    assign _2106 = _482[7:0];
    assign _2102 = 7'b1000011;
    assign _2103 = _460 == _2102;
    assign _2101 = _454 & _458;
    assign _2104 = _2101 & _2103;
    assign _2105 = _2104 & _2097;
    assign _2107 = _2105 ? _2106 : cfg_t2_set_cfg;
    assign _50 = _2107;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_set_cfg <= _881;
        else
            cfg_t2_set_cfg <= _50;
    end
    assign _3816 = cfg_t2_set_cfg[2:0];
    assign _3817 = _489 - _3816;
    assign _3818 = { gnd,
                     _3817 };
    assign _3820 = _3818 < _3819;
    assign _3834 = _3820 ? _3833 : _3821;
    assign _3940 = { _3834,
                     _3849,
                     _3864,
                     _3879,
                     _3894,
                     _3909,
                     _3924,
                     _3939 };
    assign _3667 = _3540[7:7];
    assign _3666 = _3540[6:6];
    assign _3665 = _3540[5:5];
    assign _3664 = _3540[4:4];
    assign _3663 = _3540[3:3];
    assign _3662 = _3540[2:2];
    assign _3661 = _3540[1:1];
    assign _3660 = _3540[0:0];
    always @* begin
        case (_3654)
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
    assign _3659 = _3520[0:0];
    assign _3657 = { _8593,
                     _2940 };
    assign _3654 = _503 - _2936;
    assign _3655 = { gnd,
                     _3654 };
    assign _3658 = _3655 < _3657;
    assign _3669 = _3658 ? _3668 : _3659;
    assign _3650 = _3540[7:7];
    assign _3649 = _3540[6:6];
    assign _3648 = _3540[5:5];
    assign _3647 = _3540[4:4];
    assign _3646 = _3540[3:3];
    assign _3645 = _3540[2:2];
    assign _3644 = _3540[1:1];
    assign _3643 = _3540[0:0];
    always @* begin
        case (_3637)
        0:
            _3651 <= _3643;
        1:
            _3651 <= _3644;
        2:
            _3651 <= _3645;
        3:
            _3651 <= _3646;
        4:
            _3651 <= _3647;
        5:
            _3651 <= _3648;
        6:
            _3651 <= _3649;
        default:
            _3651 <= _3650;
        endcase
    end
    assign _3642 = _3520[1:1];
    assign _3640 = { _8593,
                     _2940 };
    assign _3637 = _501 - _2936;
    assign _3638 = { gnd,
                     _3637 };
    assign _3641 = _3638 < _3640;
    assign _3652 = _3641 ? _3651 : _3642;
    assign _3633 = _3540[7:7];
    assign _3632 = _3540[6:6];
    assign _3631 = _3540[5:5];
    assign _3630 = _3540[4:4];
    assign _3629 = _3540[3:3];
    assign _3628 = _3540[2:2];
    assign _3627 = _3540[1:1];
    assign _3626 = _3540[0:0];
    always @* begin
        case (_3620)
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
    assign _3625 = _3520[2:2];
    assign _3623 = { _8593,
                     _2940 };
    assign _3620 = _499 - _2936;
    assign _3621 = { gnd,
                     _3620 };
    assign _3624 = _3621 < _3623;
    assign _3635 = _3624 ? _3634 : _3625;
    assign _3616 = _3540[7:7];
    assign _3615 = _3540[6:6];
    assign _3614 = _3540[5:5];
    assign _3613 = _3540[4:4];
    assign _3612 = _3540[3:3];
    assign _3611 = _3540[2:2];
    assign _3610 = _3540[1:1];
    assign _3609 = _3540[0:0];
    always @* begin
        case (_3603)
        0:
            _3617 <= _3609;
        1:
            _3617 <= _3610;
        2:
            _3617 <= _3611;
        3:
            _3617 <= _3612;
        4:
            _3617 <= _3613;
        5:
            _3617 <= _3614;
        6:
            _3617 <= _3615;
        default:
            _3617 <= _3616;
        endcase
    end
    assign _3608 = _3520[3:3];
    assign _3606 = { _8593,
                     _2940 };
    assign _3603 = _497 - _2936;
    assign _3604 = { gnd,
                     _3603 };
    assign _3607 = _3604 < _3606;
    assign _3618 = _3607 ? _3617 : _3608;
    assign _3599 = _3540[7:7];
    assign _3598 = _3540[6:6];
    assign _3597 = _3540[5:5];
    assign _3596 = _3540[4:4];
    assign _3595 = _3540[3:3];
    assign _3594 = _3540[2:2];
    assign _3593 = _3540[1:1];
    assign _3592 = _3540[0:0];
    always @* begin
        case (_3586)
        0:
            _3600 <= _3592;
        1:
            _3600 <= _3593;
        2:
            _3600 <= _3594;
        3:
            _3600 <= _3595;
        4:
            _3600 <= _3596;
        5:
            _3600 <= _3597;
        6:
            _3600 <= _3598;
        default:
            _3600 <= _3599;
        endcase
    end
    assign _3591 = _3520[4:4];
    assign _3589 = { _8593,
                     _2940 };
    assign _3586 = _495 - _2936;
    assign _3587 = { gnd,
                     _3586 };
    assign _3590 = _3587 < _3589;
    assign _3601 = _3590 ? _3600 : _3591;
    assign _3582 = _3540[7:7];
    assign _3581 = _3540[6:6];
    assign _3580 = _3540[5:5];
    assign _3579 = _3540[4:4];
    assign _3578 = _3540[3:3];
    assign _3577 = _3540[2:2];
    assign _3576 = _3540[1:1];
    assign _3575 = _3540[0:0];
    always @* begin
        case (_3569)
        0:
            _3583 <= _3575;
        1:
            _3583 <= _3576;
        2:
            _3583 <= _3577;
        3:
            _3583 <= _3578;
        4:
            _3583 <= _3579;
        5:
            _3583 <= _3580;
        6:
            _3583 <= _3581;
        default:
            _3583 <= _3582;
        endcase
    end
    assign _3574 = _3520[5:5];
    assign _3572 = { _8593,
                     _2940 };
    assign _3569 = _493 - _2936;
    assign _3570 = { gnd,
                     _3569 };
    assign _3573 = _3570 < _3572;
    assign _3584 = _3573 ? _3583 : _3574;
    assign _3565 = _3540[7:7];
    assign _3564 = _3540[6:6];
    assign _3563 = _3540[5:5];
    assign _3562 = _3540[4:4];
    assign _3561 = _3540[3:3];
    assign _3560 = _3540[2:2];
    assign _3559 = _3540[1:1];
    assign _3558 = _3540[0:0];
    always @* begin
        case (_3552)
        0:
            _3566 <= _3558;
        1:
            _3566 <= _3559;
        2:
            _3566 <= _3560;
        3:
            _3566 <= _3561;
        4:
            _3566 <= _3562;
        5:
            _3566 <= _3563;
        6:
            _3566 <= _3564;
        default:
            _3566 <= _3565;
        endcase
    end
    assign _3557 = _3520[6:6];
    assign _3555 = { _8593,
                     _2940 };
    assign _3552 = _491 - _2936;
    assign _3553 = { gnd,
                     _3552 };
    assign _3556 = _3553 < _3555;
    assign _3567 = _3556 ? _3566 : _3557;
    assign _3548 = _3540[7:7];
    assign _3547 = _3540[6:6];
    assign _3546 = _3540[5:5];
    assign _3545 = _3540[4:4];
    assign _3544 = _3540[3:3];
    assign _3543 = _3540[2:2];
    assign _3542 = _3540[1:1];
    assign _3535 = _3533[3:2];
    assign _3536 = { _8593,
                     _3535 };
    assign _3531 = _3529[3:1];
    assign _3532 = { _1196,
                     _3531 };
    assign _3528 = _3525[0:0];
    assign _3533 = _3528 ? _3532 : _3529;
    assign _3527 = _3525[1:1];
    assign _3537 = _3527 ? _3536 : _3533;
    assign _3524 = { gnd,
                     _2940 };
    assign _3525 = _495 - _3524;
    assign _3526 = _3525[2:2];
    assign _3539 = _3526 ? _1156 : _3537;
    assign _3540 = { _1156,
                     _3539 };
    assign _3541 = _3540[0:0];
    always @* begin
        case (_2937)
        0:
            _3549 <= _3541;
        1:
            _3549 <= _3542;
        2:
            _3549 <= _3543;
        3:
            _3549 <= _3544;
        4:
            _3549 <= _3545;
        5:
            _3549 <= _3546;
        6:
            _3549 <= _3547;
        default:
            _3549 <= _3548;
        endcase
    end
    assign _3516 = _3396[7:7];
    assign _3515 = _3396[6:6];
    assign _3514 = _3396[5:5];
    assign _3513 = _3396[4:4];
    assign _3512 = _3396[3:3];
    assign _3511 = _3396[2:2];
    assign _3510 = _3396[1:1];
    assign _3509 = _3396[0:0];
    always @* begin
        case (_3505)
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
    assign _3508 = _64[0:0];
    assign _3505 = _503 - _3182;
    assign _3506 = { _8593,
                     _3505 };
    assign _3507 = _3506 < _3015;
    assign _3518 = _3507 ? _3517 : _3508;
    assign _3500 = _3396[7:7];
    assign _3499 = _3396[6:6];
    assign _3498 = _3396[5:5];
    assign _3497 = _3396[4:4];
    assign _3496 = _3396[3:3];
    assign _3495 = _3396[2:2];
    assign _3494 = _3396[1:1];
    assign _3493 = _3396[0:0];
    always @* begin
        case (_3489)
        0:
            _3501 <= _3493;
        1:
            _3501 <= _3494;
        2:
            _3501 <= _3495;
        3:
            _3501 <= _3496;
        4:
            _3501 <= _3497;
        5:
            _3501 <= _3498;
        6:
            _3501 <= _3499;
        default:
            _3501 <= _3500;
        endcase
    end
    assign _3492 = _64[1:1];
    assign _3489 = _501 - _3182;
    assign _3490 = { _8593,
                     _3489 };
    assign _3491 = _3490 < _3015;
    assign _3502 = _3491 ? _3501 : _3492;
    assign _3484 = _3396[7:7];
    assign _3483 = _3396[6:6];
    assign _3482 = _3396[5:5];
    assign _3481 = _3396[4:4];
    assign _3480 = _3396[3:3];
    assign _3479 = _3396[2:2];
    assign _3478 = _3396[1:1];
    assign _3477 = _3396[0:0];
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
    assign _3476 = _64[2:2];
    assign _3473 = _499 - _3182;
    assign _3474 = { _8593,
                     _3473 };
    assign _3475 = _3474 < _3015;
    assign _3486 = _3475 ? _3485 : _3476;
    assign _3468 = _3396[7:7];
    assign _3467 = _3396[6:6];
    assign _3466 = _3396[5:5];
    assign _3465 = _3396[4:4];
    assign _3464 = _3396[3:3];
    assign _3463 = _3396[2:2];
    assign _3462 = _3396[1:1];
    assign _3461 = _3396[0:0];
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
    assign _3460 = _64[3:3];
    assign _3457 = _497 - _3182;
    assign _3458 = { _8593,
                     _3457 };
    assign _3459 = _3458 < _3015;
    assign _3470 = _3459 ? _3469 : _3460;
    assign _3452 = _3396[7:7];
    assign _3451 = _3396[6:6];
    assign _3450 = _3396[5:5];
    assign _3449 = _3396[4:4];
    assign _3448 = _3396[3:3];
    assign _3447 = _3396[2:2];
    assign _3446 = _3396[1:1];
    assign _3445 = _3396[0:0];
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
    assign _3444 = _64[4:4];
    assign _3441 = _495 - _3182;
    assign _3442 = { _8593,
                     _3441 };
    assign _3443 = _3442 < _3015;
    assign _3454 = _3443 ? _3453 : _3444;
    assign _3436 = _3396[7:7];
    assign _3435 = _3396[6:6];
    assign _3434 = _3396[5:5];
    assign _3433 = _3396[4:4];
    assign _3432 = _3396[3:3];
    assign _3431 = _3396[2:2];
    assign _3430 = _3396[1:1];
    assign _3429 = _3396[0:0];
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
    assign _3428 = _64[5:5];
    assign _3425 = _493 - _3182;
    assign _3426 = { _8593,
                     _3425 };
    assign _3427 = _3426 < _3015;
    assign _3438 = _3427 ? _3437 : _3428;
    assign _3420 = _3396[7:7];
    assign _3419 = _3396[6:6];
    assign _3418 = _3396[5:5];
    assign _3417 = _3396[4:4];
    assign _3416 = _3396[3:3];
    assign _3415 = _3396[2:2];
    assign _3414 = _3396[1:1];
    assign _3413 = _3396[0:0];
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
    assign _3412 = _64[6:6];
    assign _3409 = _491 - _3182;
    assign _3410 = { _8593,
                     _3409 };
    assign _3411 = _3410 < _3015;
    assign _3422 = _3411 ? _3421 : _3412;
    assign _3404 = _3396[7:7];
    assign _3403 = _3396[6:6];
    assign _3402 = _3396[5:5];
    assign _3401 = _3396[4:4];
    assign _3400 = _3396[3:3];
    assign _3399 = _3396[2:2];
    assign _3398 = _3396[1:1];
    assign _3397 = _3396[0:0];
    always @* begin
        case (_3334)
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
    assign _3337 = _64[7:7];
    assign _3334 = _489 - _3182;
    assign _3335 = { _8593,
                     _3334 };
    assign _3336 = _3335 < _3015;
    assign _3406 = _3336 ? _3405 : _3337;
    assign _3519 = { _3406,
                     _3422,
                     _3438,
                     _3454,
                     _3470,
                     _3486,
                     _3502,
                     _3518 };
    assign _3327 = _3214[7:7];
    assign _3326 = _3214[6:6];
    assign _3325 = _3214[5:5];
    assign _3324 = _3214[4:4];
    assign _3323 = _3214[3:3];
    assign _3322 = _3214[2:2];
    assign _3321 = _3214[1:1];
    assign _3320 = _3214[0:0];
    always @* begin
        case (_3316)
        0:
            _3328 <= _3320;
        1:
            _3328 <= _3321;
        2:
            _3328 <= _3322;
        3:
            _3328 <= _3323;
        4:
            _3328 <= _3324;
        5:
            _3328 <= _3325;
        6:
            _3328 <= _3326;
        default:
            _3328 <= _3327;
        endcase
    end
    assign _3319 = _64[0:0];
    assign _3316 = _503 - _3182;
    assign _3317 = { gnd,
                     _3316 };
    assign _3318 = _3317 < _3185;
    assign _3329 = _3318 ? _3328 : _3319;
    assign _3312 = _3214[7:7];
    assign _3311 = _3214[6:6];
    assign _3310 = _3214[5:5];
    assign _3309 = _3214[4:4];
    assign _3308 = _3214[3:3];
    assign _3307 = _3214[2:2];
    assign _3306 = _3214[1:1];
    assign _3305 = _3214[0:0];
    always @* begin
        case (_3301)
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
    assign _3304 = _64[1:1];
    assign _3301 = _501 - _3182;
    assign _3302 = { gnd,
                     _3301 };
    assign _3303 = _3302 < _3185;
    assign _3314 = _3303 ? _3313 : _3304;
    assign _3297 = _3214[7:7];
    assign _3296 = _3214[6:6];
    assign _3295 = _3214[5:5];
    assign _3294 = _3214[4:4];
    assign _3293 = _3214[3:3];
    assign _3292 = _3214[2:2];
    assign _3291 = _3214[1:1];
    assign _3290 = _3214[0:0];
    always @* begin
        case (_3286)
        0:
            _3298 <= _3290;
        1:
            _3298 <= _3291;
        2:
            _3298 <= _3292;
        3:
            _3298 <= _3293;
        4:
            _3298 <= _3294;
        5:
            _3298 <= _3295;
        6:
            _3298 <= _3296;
        default:
            _3298 <= _3297;
        endcase
    end
    assign _3289 = _64[2:2];
    assign _3286 = _499 - _3182;
    assign _3287 = { gnd,
                     _3286 };
    assign _3288 = _3287 < _3185;
    assign _3299 = _3288 ? _3298 : _3289;
    assign _3282 = _3214[7:7];
    assign _3281 = _3214[6:6];
    assign _3280 = _3214[5:5];
    assign _3279 = _3214[4:4];
    assign _3278 = _3214[3:3];
    assign _3277 = _3214[2:2];
    assign _3276 = _3214[1:1];
    assign _3275 = _3214[0:0];
    always @* begin
        case (_3271)
        0:
            _3283 <= _3275;
        1:
            _3283 <= _3276;
        2:
            _3283 <= _3277;
        3:
            _3283 <= _3278;
        4:
            _3283 <= _3279;
        5:
            _3283 <= _3280;
        6:
            _3283 <= _3281;
        default:
            _3283 <= _3282;
        endcase
    end
    assign _3274 = _64[3:3];
    assign _3271 = _497 - _3182;
    assign _3272 = { gnd,
                     _3271 };
    assign _3273 = _3272 < _3185;
    assign _3284 = _3273 ? _3283 : _3274;
    assign _3267 = _3214[7:7];
    assign _3266 = _3214[6:6];
    assign _3265 = _3214[5:5];
    assign _3264 = _3214[4:4];
    assign _3263 = _3214[3:3];
    assign _3262 = _3214[2:2];
    assign _3261 = _3214[1:1];
    assign _3260 = _3214[0:0];
    always @* begin
        case (_3256)
        0:
            _3268 <= _3260;
        1:
            _3268 <= _3261;
        2:
            _3268 <= _3262;
        3:
            _3268 <= _3263;
        4:
            _3268 <= _3264;
        5:
            _3268 <= _3265;
        6:
            _3268 <= _3266;
        default:
            _3268 <= _3267;
        endcase
    end
    assign _3259 = _64[4:4];
    assign _3256 = _495 - _3182;
    assign _3257 = { gnd,
                     _3256 };
    assign _3258 = _3257 < _3185;
    assign _3269 = _3258 ? _3268 : _3259;
    assign _3252 = _3214[7:7];
    assign _3251 = _3214[6:6];
    assign _3250 = _3214[5:5];
    assign _3249 = _3214[4:4];
    assign _3248 = _3214[3:3];
    assign _3247 = _3214[2:2];
    assign _3246 = _3214[1:1];
    assign _3245 = _3214[0:0];
    always @* begin
        case (_3241)
        0:
            _3253 <= _3245;
        1:
            _3253 <= _3246;
        2:
            _3253 <= _3247;
        3:
            _3253 <= _3248;
        4:
            _3253 <= _3249;
        5:
            _3253 <= _3250;
        6:
            _3253 <= _3251;
        default:
            _3253 <= _3252;
        endcase
    end
    assign _3244 = _64[5:5];
    assign _3241 = _493 - _3182;
    assign _3242 = { gnd,
                     _3241 };
    assign _3243 = _3242 < _3185;
    assign _3254 = _3243 ? _3253 : _3244;
    assign _3237 = _3214[7:7];
    assign _3236 = _3214[6:6];
    assign _3235 = _3214[5:5];
    assign _3234 = _3214[4:4];
    assign _3233 = _3214[3:3];
    assign _3232 = _3214[2:2];
    assign _3231 = _3214[1:1];
    assign _3230 = _3214[0:0];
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
    assign _3229 = _64[6:6];
    assign _3226 = _491 - _3182;
    assign _3227 = { gnd,
                     _3226 };
    assign _3228 = _3227 < _3185;
    assign _3239 = _3228 ? _3238 : _3229;
    assign _3222 = _3214[7:7];
    assign _3221 = _3214[6:6];
    assign _3220 = _3214[5:5];
    assign _3219 = _3214[4:4];
    assign _3218 = _3214[3:3];
    assign _3217 = _3214[2:2];
    assign _3216 = _3214[1:1];
    assign _3215 = _3214[0:0];
    always @* begin
        case (_3183)
        0:
            _3223 <= _3215;
        1:
            _3223 <= _3216;
        2:
            _3223 <= _3217;
        3:
            _3223 <= _3218;
        4:
            _3223 <= _3219;
        5:
            _3223 <= _3220;
        6:
            _3223 <= _3221;
        default:
            _3223 <= _3222;
        endcase
    end
    assign _3187 = _64[7:7];
    assign _3185 = cfg_t1_out_cfg[7:4];
    assign _2115 = _482[7:0];
    assign _2110 = _460 == _2077;
    assign _2108 = _454 & _458;
    assign _2111 = _2108 & _2110;
    assign _2114 = _2111 & _2113;
    assign _2116 = _2114 ? _2115 : cfg_t1_out_cfg;
    assign _51 = _2116;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_out_cfg <= _881;
        else
            cfg_t1_out_cfg <= _51;
    end
    assign _3182 = cfg_t1_out_cfg[2:0];
    assign _3183 = _489 - _3182;
    assign _3184 = { gnd,
                     _3183 };
    assign _3186 = _3184 < _3185;
    assign _3224 = _3186 ? _3223 : _3187;
    assign _3330 = { _3224,
                     _3239,
                     _3254,
                     _3269,
                     _3284,
                     _3299,
                     _3314,
                     _3329 };
    assign _3176 = _3063[7:7];
    assign _3175 = _3063[6:6];
    assign _3174 = _3063[5:5];
    assign _3173 = _3063[4:4];
    assign _3172 = _3063[3:3];
    assign _3171 = _3063[2:2];
    assign _3170 = _3063[1:1];
    assign _3169 = _3063[0:0];
    always @* begin
        case (_3165)
        0:
            _3177 <= _3169;
        1:
            _3177 <= _3170;
        2:
            _3177 <= _3171;
        3:
            _3177 <= _3172;
        4:
            _3177 <= _3173;
        5:
            _3177 <= _3174;
        6:
            _3177 <= _3175;
        default:
            _3177 <= _3176;
        endcase
    end
    assign _3168 = _64[0:0];
    assign _3165 = _503 - _3055;
    assign _3166 = { gnd,
                     _3165 };
    assign _3167 = _3166 < _3058;
    assign _3178 = _3167 ? _3177 : _3168;
    assign _3161 = _3063[7:7];
    assign _3160 = _3063[6:6];
    assign _3159 = _3063[5:5];
    assign _3158 = _3063[4:4];
    assign _3157 = _3063[3:3];
    assign _3156 = _3063[2:2];
    assign _3155 = _3063[1:1];
    assign _3154 = _3063[0:0];
    always @* begin
        case (_3150)
        0:
            _3162 <= _3154;
        1:
            _3162 <= _3155;
        2:
            _3162 <= _3156;
        3:
            _3162 <= _3157;
        4:
            _3162 <= _3158;
        5:
            _3162 <= _3159;
        6:
            _3162 <= _3160;
        default:
            _3162 <= _3161;
        endcase
    end
    assign _3153 = _64[1:1];
    assign _3150 = _501 - _3055;
    assign _3151 = { gnd,
                     _3150 };
    assign _3152 = _3151 < _3058;
    assign _3163 = _3152 ? _3162 : _3153;
    assign _3146 = _3063[7:7];
    assign _3145 = _3063[6:6];
    assign _3144 = _3063[5:5];
    assign _3143 = _3063[4:4];
    assign _3142 = _3063[3:3];
    assign _3141 = _3063[2:2];
    assign _3140 = _3063[1:1];
    assign _3139 = _3063[0:0];
    always @* begin
        case (_3135)
        0:
            _3147 <= _3139;
        1:
            _3147 <= _3140;
        2:
            _3147 <= _3141;
        3:
            _3147 <= _3142;
        4:
            _3147 <= _3143;
        5:
            _3147 <= _3144;
        6:
            _3147 <= _3145;
        default:
            _3147 <= _3146;
        endcase
    end
    assign _3138 = _64[2:2];
    assign _3135 = _499 - _3055;
    assign _3136 = { gnd,
                     _3135 };
    assign _3137 = _3136 < _3058;
    assign _3148 = _3137 ? _3147 : _3138;
    assign _3131 = _3063[7:7];
    assign _3130 = _3063[6:6];
    assign _3129 = _3063[5:5];
    assign _3128 = _3063[4:4];
    assign _3127 = _3063[3:3];
    assign _3126 = _3063[2:2];
    assign _3125 = _3063[1:1];
    assign _3124 = _3063[0:0];
    always @* begin
        case (_3120)
        0:
            _3132 <= _3124;
        1:
            _3132 <= _3125;
        2:
            _3132 <= _3126;
        3:
            _3132 <= _3127;
        4:
            _3132 <= _3128;
        5:
            _3132 <= _3129;
        6:
            _3132 <= _3130;
        default:
            _3132 <= _3131;
        endcase
    end
    assign _3123 = _64[3:3];
    assign _3120 = _497 - _3055;
    assign _3121 = { gnd,
                     _3120 };
    assign _3122 = _3121 < _3058;
    assign _3133 = _3122 ? _3132 : _3123;
    assign _3116 = _3063[7:7];
    assign _3115 = _3063[6:6];
    assign _3114 = _3063[5:5];
    assign _3113 = _3063[4:4];
    assign _3112 = _3063[3:3];
    assign _3111 = _3063[2:2];
    assign _3110 = _3063[1:1];
    assign _3109 = _3063[0:0];
    always @* begin
        case (_3105)
        0:
            _3117 <= _3109;
        1:
            _3117 <= _3110;
        2:
            _3117 <= _3111;
        3:
            _3117 <= _3112;
        4:
            _3117 <= _3113;
        5:
            _3117 <= _3114;
        6:
            _3117 <= _3115;
        default:
            _3117 <= _3116;
        endcase
    end
    assign _3108 = _64[4:4];
    assign _3105 = _495 - _3055;
    assign _3106 = { gnd,
                     _3105 };
    assign _3107 = _3106 < _3058;
    assign _3118 = _3107 ? _3117 : _3108;
    assign _3101 = _3063[7:7];
    assign _3100 = _3063[6:6];
    assign _3099 = _3063[5:5];
    assign _3098 = _3063[4:4];
    assign _3097 = _3063[3:3];
    assign _3096 = _3063[2:2];
    assign _3095 = _3063[1:1];
    assign _3094 = _3063[0:0];
    always @* begin
        case (_3090)
        0:
            _3102 <= _3094;
        1:
            _3102 <= _3095;
        2:
            _3102 <= _3096;
        3:
            _3102 <= _3097;
        4:
            _3102 <= _3098;
        5:
            _3102 <= _3099;
        6:
            _3102 <= _3100;
        default:
            _3102 <= _3101;
        endcase
    end
    assign _3093 = _64[5:5];
    assign _3090 = _493 - _3055;
    assign _3091 = { gnd,
                     _3090 };
    assign _3092 = _3091 < _3058;
    assign _3103 = _3092 ? _3102 : _3093;
    assign _3086 = _3063[7:7];
    assign _3085 = _3063[6:6];
    assign _3084 = _3063[5:5];
    assign _3083 = _3063[4:4];
    assign _3082 = _3063[3:3];
    assign _3081 = _3063[2:2];
    assign _3080 = _3063[1:1];
    assign _3079 = _3063[0:0];
    always @* begin
        case (_3075)
        0:
            _3087 <= _3079;
        1:
            _3087 <= _3080;
        2:
            _3087 <= _3081;
        3:
            _3087 <= _3082;
        4:
            _3087 <= _3083;
        5:
            _3087 <= _3084;
        6:
            _3087 <= _3085;
        default:
            _3087 <= _3086;
        endcase
    end
    assign _3078 = _64[6:6];
    assign _3075 = _491 - _3055;
    assign _3076 = { gnd,
                     _3075 };
    assign _3077 = _3076 < _3058;
    assign _3088 = _3077 ? _3087 : _3078;
    assign _3071 = _3063[7:7];
    assign _3070 = _3063[6:6];
    assign _3069 = _3063[5:5];
    assign _3068 = _3063[4:4];
    assign _3067 = _3063[3:3];
    assign _3066 = _3063[2:2];
    assign _3065 = _3063[1:1];
    assign _3064 = _3063[0:0];
    always @* begin
        case (_3056)
        0:
            _3072 <= _3064;
        1:
            _3072 <= _3065;
        2:
            _3072 <= _3066;
        3:
            _3072 <= _3067;
        4:
            _3072 <= _3068;
        5:
            _3072 <= _3069;
        6:
            _3072 <= _3070;
        default:
            _3072 <= _3071;
        endcase
    end
    assign _3060 = _64[7:7];
    assign _3058 = cfg_t1_set_cfg[7:4];
    assign _2122 = _482[7:0];
    assign _2119 = _460 == _2086;
    assign _2117 = _454 & _458;
    assign _2120 = _2117 & _2119;
    assign _2121 = _2120 & _2113;
    assign _2123 = _2121 ? _2122 : cfg_t1_set_cfg;
    assign _52 = _2123;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_set_cfg <= _881;
        else
            cfg_t1_set_cfg <= _52;
    end
    assign _3055 = cfg_t1_set_cfg[2:0];
    assign _3056 = _489 - _3055;
    assign _3057 = { gnd,
                     _3056 };
    assign _3059 = _3057 < _3058;
    assign _3073 = _3059 ? _3072 : _3060;
    assign _3179 = { _3073,
                     _3088,
                     _3103,
                     _3118,
                     _3133,
                     _3148,
                     _3163,
                     _3178 };
    assign _2906 = _2779[7:7];
    assign _2905 = _2779[6:6];
    assign _2904 = _2779[5:5];
    assign _2903 = _2779[4:4];
    assign _2902 = _2779[3:3];
    assign _2901 = _2779[2:2];
    assign _2900 = _2779[1:1];
    assign _2899 = _2779[0:0];
    always @* begin
        case (_2893)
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
    assign _2898 = _2759[0:0];
    assign _2896 = { _8593,
                     _2356 };
    assign _2893 = _503 - _2352;
    assign _2894 = { gnd,
                     _2893 };
    assign _2897 = _2894 < _2896;
    assign _2908 = _2897 ? _2907 : _2898;
    assign _2889 = _2779[7:7];
    assign _2888 = _2779[6:6];
    assign _2887 = _2779[5:5];
    assign _2886 = _2779[4:4];
    assign _2885 = _2779[3:3];
    assign _2884 = _2779[2:2];
    assign _2883 = _2779[1:1];
    assign _2882 = _2779[0:0];
    always @* begin
        case (_2876)
        0:
            _2890 <= _2882;
        1:
            _2890 <= _2883;
        2:
            _2890 <= _2884;
        3:
            _2890 <= _2885;
        4:
            _2890 <= _2886;
        5:
            _2890 <= _2887;
        6:
            _2890 <= _2888;
        default:
            _2890 <= _2889;
        endcase
    end
    assign _2881 = _2759[1:1];
    assign _2879 = { _8593,
                     _2356 };
    assign _2876 = _501 - _2352;
    assign _2877 = { gnd,
                     _2876 };
    assign _2880 = _2877 < _2879;
    assign _2891 = _2880 ? _2890 : _2881;
    assign _2872 = _2779[7:7];
    assign _2871 = _2779[6:6];
    assign _2870 = _2779[5:5];
    assign _2869 = _2779[4:4];
    assign _2868 = _2779[3:3];
    assign _2867 = _2779[2:2];
    assign _2866 = _2779[1:1];
    assign _2865 = _2779[0:0];
    always @* begin
        case (_2859)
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
    assign _2864 = _2759[2:2];
    assign _2862 = { _8593,
                     _2356 };
    assign _2859 = _499 - _2352;
    assign _2860 = { gnd,
                     _2859 };
    assign _2863 = _2860 < _2862;
    assign _2874 = _2863 ? _2873 : _2864;
    assign _2855 = _2779[7:7];
    assign _2854 = _2779[6:6];
    assign _2853 = _2779[5:5];
    assign _2852 = _2779[4:4];
    assign _2851 = _2779[3:3];
    assign _2850 = _2779[2:2];
    assign _2849 = _2779[1:1];
    assign _2848 = _2779[0:0];
    always @* begin
        case (_2842)
        0:
            _2856 <= _2848;
        1:
            _2856 <= _2849;
        2:
            _2856 <= _2850;
        3:
            _2856 <= _2851;
        4:
            _2856 <= _2852;
        5:
            _2856 <= _2853;
        6:
            _2856 <= _2854;
        default:
            _2856 <= _2855;
        endcase
    end
    assign _2847 = _2759[3:3];
    assign _2845 = { _8593,
                     _2356 };
    assign _2842 = _497 - _2352;
    assign _2843 = { gnd,
                     _2842 };
    assign _2846 = _2843 < _2845;
    assign _2857 = _2846 ? _2856 : _2847;
    assign _2838 = _2779[7:7];
    assign _2837 = _2779[6:6];
    assign _2836 = _2779[5:5];
    assign _2835 = _2779[4:4];
    assign _2834 = _2779[3:3];
    assign _2833 = _2779[2:2];
    assign _2832 = _2779[1:1];
    assign _2831 = _2779[0:0];
    always @* begin
        case (_2825)
        0:
            _2839 <= _2831;
        1:
            _2839 <= _2832;
        2:
            _2839 <= _2833;
        3:
            _2839 <= _2834;
        4:
            _2839 <= _2835;
        5:
            _2839 <= _2836;
        6:
            _2839 <= _2837;
        default:
            _2839 <= _2838;
        endcase
    end
    assign _2830 = _2759[4:4];
    assign _2828 = { _8593,
                     _2356 };
    assign _2825 = _495 - _2352;
    assign _2826 = { gnd,
                     _2825 };
    assign _2829 = _2826 < _2828;
    assign _2840 = _2829 ? _2839 : _2830;
    assign _2821 = _2779[7:7];
    assign _2820 = _2779[6:6];
    assign _2819 = _2779[5:5];
    assign _2818 = _2779[4:4];
    assign _2817 = _2779[3:3];
    assign _2816 = _2779[2:2];
    assign _2815 = _2779[1:1];
    assign _2814 = _2779[0:0];
    always @* begin
        case (_2808)
        0:
            _2822 <= _2814;
        1:
            _2822 <= _2815;
        2:
            _2822 <= _2816;
        3:
            _2822 <= _2817;
        4:
            _2822 <= _2818;
        5:
            _2822 <= _2819;
        6:
            _2822 <= _2820;
        default:
            _2822 <= _2821;
        endcase
    end
    assign _2813 = _2759[5:5];
    assign _2811 = { _8593,
                     _2356 };
    assign _2808 = _493 - _2352;
    assign _2809 = { gnd,
                     _2808 };
    assign _2812 = _2809 < _2811;
    assign _2823 = _2812 ? _2822 : _2813;
    assign _2804 = _2779[7:7];
    assign _2803 = _2779[6:6];
    assign _2802 = _2779[5:5];
    assign _2801 = _2779[4:4];
    assign _2800 = _2779[3:3];
    assign _2799 = _2779[2:2];
    assign _2798 = _2779[1:1];
    assign _2797 = _2779[0:0];
    always @* begin
        case (_2791)
        0:
            _2805 <= _2797;
        1:
            _2805 <= _2798;
        2:
            _2805 <= _2799;
        3:
            _2805 <= _2800;
        4:
            _2805 <= _2801;
        5:
            _2805 <= _2802;
        6:
            _2805 <= _2803;
        default:
            _2805 <= _2804;
        endcase
    end
    assign _2796 = _2759[6:6];
    assign _2794 = { _8593,
                     _2356 };
    assign _2791 = _491 - _2352;
    assign _2792 = { gnd,
                     _2791 };
    assign _2795 = _2792 < _2794;
    assign _2806 = _2795 ? _2805 : _2796;
    assign _2787 = _2779[7:7];
    assign _2786 = _2779[6:6];
    assign _2785 = _2779[5:5];
    assign _2784 = _2779[4:4];
    assign _2783 = _2779[3:3];
    assign _2782 = _2779[2:2];
    assign _2781 = _2779[1:1];
    assign _2774 = _2772[3:2];
    assign _2775 = { _8593,
                     _2774 };
    assign _2770 = _2768[3:1];
    assign _2771 = { _1196,
                     _2770 };
    assign _2768 = _250[12:9];
    assign _2767 = _2764[0:0];
    assign _2772 = _2767 ? _2771 : _2768;
    assign _2766 = _2764[1:1];
    assign _2776 = _2766 ? _2775 : _2772;
    assign _2763 = { gnd,
                     _2356 };
    assign _2764 = _495 - _2763;
    assign _2765 = _2764[2:2];
    assign _2778 = _2765 ? _1156 : _2776;
    assign _2779 = { _1156,
                     _2778 };
    assign _2780 = _2779[0:0];
    always @* begin
        case (_2353)
        0:
            _2788 <= _2780;
        1:
            _2788 <= _2781;
        2:
            _2788 <= _2782;
        3:
            _2788 <= _2783;
        4:
            _2788 <= _2784;
        5:
            _2788 <= _2785;
        6:
            _2788 <= _2786;
        default:
            _2788 <= _2787;
        endcase
    end
    assign _2755 = _1651[7:7];
    assign _2754 = _1651[6:6];
    assign _2753 = _1651[5:5];
    assign _2752 = _1651[4:4];
    assign _2751 = _1651[3:3];
    assign _2750 = _1651[2:2];
    assign _2749 = _1651[1:1];
    assign _2748 = _1651[0:0];
    always @* begin
        case (_2744)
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
    assign _2747 = pin_out[0:0];
    assign _2744 = _503 - _2507;
    assign _2745 = { _8593,
                     _2744 };
    assign _2746 = _2745 < _1460;
    assign _2757 = _2746 ? _2756 : _2747;
    assign _2739 = _1651[7:7];
    assign _2738 = _1651[6:6];
    assign _2737 = _1651[5:5];
    assign _2736 = _1651[4:4];
    assign _2735 = _1651[3:3];
    assign _2734 = _1651[2:2];
    assign _2733 = _1651[1:1];
    assign _2732 = _1651[0:0];
    always @* begin
        case (_2728)
        0:
            _2740 <= _2732;
        1:
            _2740 <= _2733;
        2:
            _2740 <= _2734;
        3:
            _2740 <= _2735;
        4:
            _2740 <= _2736;
        5:
            _2740 <= _2737;
        6:
            _2740 <= _2738;
        default:
            _2740 <= _2739;
        endcase
    end
    assign _2731 = pin_out[1:1];
    assign _2728 = _501 - _2507;
    assign _2729 = { _8593,
                     _2728 };
    assign _2730 = _2729 < _1460;
    assign _2741 = _2730 ? _2740 : _2731;
    assign _2723 = _1651[7:7];
    assign _2722 = _1651[6:6];
    assign _2721 = _1651[5:5];
    assign _2720 = _1651[4:4];
    assign _2719 = _1651[3:3];
    assign _2718 = _1651[2:2];
    assign _2717 = _1651[1:1];
    assign _2716 = _1651[0:0];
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
    assign _2715 = pin_out[2:2];
    assign _2712 = _499 - _2507;
    assign _2713 = { _8593,
                     _2712 };
    assign _2714 = _2713 < _1460;
    assign _2725 = _2714 ? _2724 : _2715;
    assign _2707 = _1651[7:7];
    assign _2706 = _1651[6:6];
    assign _2705 = _1651[5:5];
    assign _2704 = _1651[4:4];
    assign _2703 = _1651[3:3];
    assign _2702 = _1651[2:2];
    assign _2701 = _1651[1:1];
    assign _2700 = _1651[0:0];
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
    assign _2699 = pin_out[3:3];
    assign _2696 = _497 - _2507;
    assign _2697 = { _8593,
                     _2696 };
    assign _2698 = _2697 < _1460;
    assign _2709 = _2698 ? _2708 : _2699;
    assign _2691 = _1651[7:7];
    assign _2690 = _1651[6:6];
    assign _2689 = _1651[5:5];
    assign _2688 = _1651[4:4];
    assign _2687 = _1651[3:3];
    assign _2686 = _1651[2:2];
    assign _2685 = _1651[1:1];
    assign _2684 = _1651[0:0];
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
    assign _2683 = pin_out[4:4];
    assign _2680 = _495 - _2507;
    assign _2681 = { _8593,
                     _2680 };
    assign _2682 = _2681 < _1460;
    assign _2693 = _2682 ? _2692 : _2683;
    assign _2675 = _1651[7:7];
    assign _2674 = _1651[6:6];
    assign _2673 = _1651[5:5];
    assign _2672 = _1651[4:4];
    assign _2671 = _1651[3:3];
    assign _2670 = _1651[2:2];
    assign _2669 = _1651[1:1];
    assign _2668 = _1651[0:0];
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
    assign _2667 = pin_out[5:5];
    assign _2664 = _493 - _2507;
    assign _2665 = { _8593,
                     _2664 };
    assign _2666 = _2665 < _1460;
    assign _2677 = _2666 ? _2676 : _2667;
    assign _2659 = _1651[7:7];
    assign _2658 = _1651[6:6];
    assign _2657 = _1651[5:5];
    assign _2656 = _1651[4:4];
    assign _2655 = _1651[3:3];
    assign _2654 = _1651[2:2];
    assign _2653 = _1651[1:1];
    assign _2652 = _1651[0:0];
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
    assign _2651 = pin_out[6:6];
    assign _2648 = _491 - _2507;
    assign _2649 = { _8593,
                     _2648 };
    assign _2650 = _2649 < _1460;
    assign _2661 = _2650 ? _2660 : _2651;
    assign _2643 = _1651[7:7];
    assign _2642 = _1651[6:6];
    assign _2641 = _1651[5:5];
    assign _2640 = _1651[4:4];
    assign _2639 = _1651[3:3];
    assign _2638 = _1651[2:2];
    assign _2637 = _1651[1:1];
    assign _1647 = _1645[31:16];
    assign _1648 = { _632,
                     _1647 };
    assign _1643 = _1641[31:8];
    assign _1644 = { _286,
                     _1643 };
    assign _1639 = _1637[31:4];
    assign _1640 = { _1156,
                     _1639 };
    assign _1635 = _1633[31:2];
    assign _1636 = { _8593,
                     _1635 };
    assign _1631 = _1629[31:1];
    assign _1632 = { _1196,
                     _1631 };
    assign _1629 = { _632,
                     t0_osr };
    assign _1627 = _1622[0:0];
    assign _1633 = _1627 ? _1632 : _1629;
    assign _1626 = _1622[1:1];
    assign _1637 = _1626 ? _1636 : _1633;
    assign _1625 = _1622[2:2];
    assign _1641 = _1625 ? _1640 : _1637;
    assign _1624 = _1622[3:3];
    assign _1645 = _1624 ? _1644 : _1641;
    assign _1621 = 5'b10000;
    assign _1622 = _1621 - _1460;
    assign _1623 = _1622[4:4];
    assign _1649 = _1623 ? _1648 : _1645;
    assign _1650 = _1649[15:0];
    assign _2317 = _2316[15:0];
    assign _2319 = { _2317,
                     _632 };
    assign _2313 = _2312[23:0];
    assign _2315 = { _2313,
                     _286 };
    assign _2309 = _2308[27:0];
    assign _2311 = { _2309,
                     _1156 };
    assign _2305 = _2304[29:0];
    assign _2307 = { _2305,
                     _8593 };
    assign _2301 = _2300[30:0];
    assign _2303 = { _2301,
                     _1196 };
    assign _2300 = { _632,
                     t0_osr };
    assign _2298 = _1460[0:0];
    assign _2304 = _2298 ? _2303 : _2300;
    assign _2297 = _1460[1:1];
    assign _2308 = _2297 ? _2307 : _2304;
    assign _2296 = _1460[2:2];
    assign _2312 = _2296 ? _2311 : _2308;
    assign _2295 = _1460[3:3];
    assign _2316 = _2295 ? _2315 : _2312;
    assign _2294 = _1460[4:4];
    assign _2320 = _2294 ? _2319 : _2316;
    assign _2321 = _2320[15:0];
    assign _2290 = _2288[31:16];
    assign _2291 = { _632,
                     _2290 };
    assign _2286 = _2284[31:8];
    assign _2287 = { _286,
                     _2286 };
    assign _2282 = _2280[31:4];
    assign _2283 = { _1156,
                     _2282 };
    assign _2278 = _2276[31:2];
    assign _2279 = { _8593,
                     _2278 };
    assign _2274 = _2272[31:1];
    assign _2275 = { _1196,
                     _2274 };
    assign _2272 = { _632,
                     t0_osr };
    assign _2270 = _1460[0:0];
    assign _2276 = _2270 ? _2275 : _2272;
    assign _2269 = _1460[1:1];
    assign _2280 = _2269 ? _2279 : _2276;
    assign _2268 = _1460[2:2];
    assign _2284 = _2268 ? _2283 : _2280;
    assign _2267 = _1460[3:3];
    assign _2288 = _2267 ? _2287 : _2284;
    assign _2266 = _1460[4:4];
    assign _2292 = _2266 ? _2291 : _2288;
    assign _2293 = _2292[15:0];
    assign _2322 = _1588 ? _2321 : _2293;
    assign _2323 = _2181 ? _2240 : _2322;
    assign _2264 = _1424 ? _2240 : _2241;
    assign _2245 = _1551 == _495;
    assign _2261 = _2245 ? _2260 : _2241;
    assign _2262 = _1557 ? _2261 : _2241;
    assign _2244 = _1252 == _493;
    assign _2263 = _2244 ? _2262 : _2241;
    assign _2243 = _1252 == _495;
    assign _2265 = _2243 ? _2264 : _2263;
    assign _2242 = _1252 == _497;
    assign _2324 = _2242 ? _2323 : _2265;
    assign _2237 = t0_tx_wr == _1477;
    assign _2238 = _2144 & _2237;
    always @(posedge _271) begin
        if (_269)
            t0_tx_mem_3 <= _632;
        else
            if (_2238)
                t0_tx_mem_3 <= _2215;
    end
    assign _2231 = t0_tx_wr == _357;
    assign _2232 = _2144 & _2231;
    always @(posedge _271) begin
        if (_269)
            t0_tx_mem_2 <= _632;
        else
            if (_2232)
                t0_tx_mem_2 <= _2215;
    end
    assign _2225 = t0_tx_wr == _354;
    assign _2226 = _2144 & _2225;
    always @(posedge _271) begin
        if (_269)
            t0_tx_mem_1 <= _632;
        else
            if (_2226)
                t0_tx_mem_1 <= _2215;
    end
    assign _2149 = t0_tx_wr + _354;
    assign _2150 = _2144 ? _2149 : t0_tx_wr;
    assign _53 = _2150;
    always @(posedge _271) begin
        if (_269)
            t0_tx_wr <= _8593;
        else
            t0_tx_wr <= _53;
    end
    assign _2219 = t0_tx_wr == _8593;
    assign _2220 = _2144 & _2219;
    assign _2215 = _2127 ? _210 : _482;
    always @(posedge _271) begin
        if (_269)
            t0_tx_mem_0 <= _632;
        else
            if (_2220)
                t0_tx_mem_0 <= _2215;
    end
    assign _2157 = t0_tx_rd + _354;
    assign _2158 = _2152 ? _2157 : t0_tx_rd;
    assign _54 = _2158;
    always @(posedge _271) begin
        if (_269)
            t0_tx_rd <= _8593;
        else
            t0_tx_rd <= _54;
    end
    always @* begin
        case (t0_tx_rd)
        0:
            _2240 <= t0_tx_mem_0;
        1:
            _2240 <= t0_tx_mem_1;
        2:
            _2240 <= t0_tx_mem_2;
        default:
            _2240 <= t0_tx_mem_3;
        endcase
    end
    assign _2151 = ~ _1427;
    assign _2163 = ~ _1427;
    assign _2160 = _1252 == _495;
    assign _2161 = _1251 & _2160;
    assign _2162 = _2161 & _1424;
    assign _2164 = _2162 & _2163;
    assign _2182 = _2164 | _2181;
    assign _2185 = _2182 | _2184;
    assign _55 = _2185;
    assign _2152 = _55 & _2151;
    assign _2190 = { _8593,
                     _2152 };
    assign _2142 = t0_tx_level == _495;
    assign _2143 = ~ _2142;
    assign _2136 = _2124 == _8593;
    assign _2134 = _1067 == _354;
    assign _2137 = _2134 & _2136;
    assign _2138 = ~ _2137;
    assign _2129 = 7'b1001000;
    assign _2130 = _460 == _2129;
    assign _2128 = _454 & _458;
    assign _2131 = _2128 & _2130;
    assign _2132 = _2131 & _1214;
    assign _2139 = _2132 & _2138;
    assign _2126 = _2124 == _8593;
    assign _2127 = _263 & _2126;
    assign _2140 = _2127 | _2139;
    assign _2144 = _2140 & _2143;
    assign _2187 = { _8593,
                     _2144 };
    assign _2188 = t0_tx_level + _2187;
    assign _2191 = _2188 - _2190;
    assign _56 = _2191;
    always @(posedge _271) begin
        if (_269)
            t0_tx_level <= _503;
        else
            t0_tx_level <= _56;
    end
    assign _1427 = t0_tx_level == _503;
    assign _2180 = ~ _1427;
    assign _2174 = _2172[4:0];
    assign _2171 = { gnd,
                     _1460 };
    assign _2170 = { gnd,
                     t0_osr_count };
    assign _2172 = _2170 + _2171;
    assign _2169 = 6'b010000;
    assign _2173 = _2169 < _2172;
    assign _2176 = _2173 ? _1621 : _2174;
    assign _2177 = _2176 < cfg_t0_threshold;
    assign _2178 = ~ _2177;
    assign _2166 = _1252 == _497;
    assign _2167 = _1470 & _2166;
    assign _2168 = _2167 & _1438;
    assign _2179 = _2168 & _2178;
    assign _2181 = _2179 & _2180;
    assign _2209 = _2181 ? _1855 : _2176;
    assign _2206 = _1424 ? _1855 : _2193;
    assign _2200 = _1551 == _495;
    assign _2202 = _2200 ? _1855 : _2193;
    assign _2203 = _1557 ? _2202 : _2193;
    assign _2198 = _1252 == _493;
    assign _2204 = _2198 ? _2203 : _2193;
    assign _2197 = _1252 == _495;
    assign _2207 = _2197 ? _2206 : _2204;
    assign _2195 = _1252 == _497;
    assign _2210 = _2195 ? _2209 : _2207;
    assign _2193 = _2184 ? _1855 : t0_osr_count;
    assign _2211 = _1470 ? _2210 : _2193;
    assign _2212 = _1247 ? t0_osr_count : _2211;
    assign _2213 = _1241 ? t0_osr_count : _2212;
    assign _2214 = _1235 ? cfg_t0_threshold : _2213;
    assign _57 = _2214;
    assign _58 = _57;
    always @(posedge _271) begin
        if (_269)
            t0_osr_count <= _1855;
        else
            t0_osr_count <= _58;
    end
    assign _1443 = t0_osr_count < cfg_t0_threshold;
    assign _1444 = ~ _1443;
    assign _1438 = cfg_t0_shift[2:2];
    assign _1437 = _1252 == _497;
    assign _1439 = _1437 & _1438;
    assign _1445 = _1439 & _1444;
    assign _2183 = _1251 & _1445;
    assign _2184 = _2183 & _2180;
    assign _2241 = _2184 ? _2240 : t0_osr;
    assign _2325 = _1470 ? _2324 : _2241;
    assign _2326 = _1247 ? t0_osr : _2325;
    assign _2327 = _1241 ? t0_osr : _2326;
    assign _2329 = _1235 ? _632 : _2327;
    assign _59 = _2329;
    assign _60 = _59;
    always @(posedge _271) begin
        if (_269)
            t0_osr <= _632;
        else
            t0_osr <= _60;
    end
    assign _1620 = t0_osr & _1619;
    assign _1588 = cfg_t0_shift[0:0];
    assign _1651 = _1588 ? _1650 : _1620;
    assign _2636 = _1651[0:0];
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
    assign _2635 = pin_out[7:7];
    assign _2632 = _489 - _2507;
    assign _2633 = { _8593,
                     _2632 };
    assign _2634 = _2633 < _1460;
    assign _2645 = _2634 ? _2644 : _2635;
    assign _2758 = { _2645,
                     _2661,
                     _2677,
                     _2693,
                     _2709,
                     _2725,
                     _2741,
                     _2757 };
    assign _2625 = _2260[7:7];
    assign _2624 = _2260[6:6];
    assign _2623 = _2260[5:5];
    assign _2622 = _2260[4:4];
    assign _2621 = _2260[3:3];
    assign _2620 = _2260[2:2];
    assign _2619 = _2260[1:1];
    assign _2618 = _2260[0:0];
    always @* begin
        case (_2614)
        0:
            _2626 <= _2618;
        1:
            _2626 <= _2619;
        2:
            _2626 <= _2620;
        3:
            _2626 <= _2621;
        4:
            _2626 <= _2622;
        5:
            _2626 <= _2623;
        6:
            _2626 <= _2624;
        default:
            _2626 <= _2625;
        endcase
    end
    assign _2617 = pin_out[0:0];
    assign _2614 = _503 - _2507;
    assign _2615 = { gnd,
                     _2614 };
    assign _2616 = _2615 < _2510;
    assign _2627 = _2616 ? _2626 : _2617;
    assign _2610 = _2260[7:7];
    assign _2609 = _2260[6:6];
    assign _2608 = _2260[5:5];
    assign _2607 = _2260[4:4];
    assign _2606 = _2260[3:3];
    assign _2605 = _2260[2:2];
    assign _2604 = _2260[1:1];
    assign _2603 = _2260[0:0];
    always @* begin
        case (_2599)
        0:
            _2611 <= _2603;
        1:
            _2611 <= _2604;
        2:
            _2611 <= _2605;
        3:
            _2611 <= _2606;
        4:
            _2611 <= _2607;
        5:
            _2611 <= _2608;
        6:
            _2611 <= _2609;
        default:
            _2611 <= _2610;
        endcase
    end
    assign _2602 = pin_out[1:1];
    assign _2599 = _501 - _2507;
    assign _2600 = { gnd,
                     _2599 };
    assign _2601 = _2600 < _2510;
    assign _2612 = _2601 ? _2611 : _2602;
    assign _2595 = _2260[7:7];
    assign _2594 = _2260[6:6];
    assign _2593 = _2260[5:5];
    assign _2592 = _2260[4:4];
    assign _2591 = _2260[3:3];
    assign _2590 = _2260[2:2];
    assign _2589 = _2260[1:1];
    assign _2588 = _2260[0:0];
    always @* begin
        case (_2584)
        0:
            _2596 <= _2588;
        1:
            _2596 <= _2589;
        2:
            _2596 <= _2590;
        3:
            _2596 <= _2591;
        4:
            _2596 <= _2592;
        5:
            _2596 <= _2593;
        6:
            _2596 <= _2594;
        default:
            _2596 <= _2595;
        endcase
    end
    assign _2587 = pin_out[2:2];
    assign _2584 = _499 - _2507;
    assign _2585 = { gnd,
                     _2584 };
    assign _2586 = _2585 < _2510;
    assign _2597 = _2586 ? _2596 : _2587;
    assign _2580 = _2260[7:7];
    assign _2579 = _2260[6:6];
    assign _2578 = _2260[5:5];
    assign _2577 = _2260[4:4];
    assign _2576 = _2260[3:3];
    assign _2575 = _2260[2:2];
    assign _2574 = _2260[1:1];
    assign _2573 = _2260[0:0];
    always @* begin
        case (_2569)
        0:
            _2581 <= _2573;
        1:
            _2581 <= _2574;
        2:
            _2581 <= _2575;
        3:
            _2581 <= _2576;
        4:
            _2581 <= _2577;
        5:
            _2581 <= _2578;
        6:
            _2581 <= _2579;
        default:
            _2581 <= _2580;
        endcase
    end
    assign _2572 = pin_out[3:3];
    assign _2569 = _497 - _2507;
    assign _2570 = { gnd,
                     _2569 };
    assign _2571 = _2570 < _2510;
    assign _2582 = _2571 ? _2581 : _2572;
    assign _2565 = _2260[7:7];
    assign _2564 = _2260[6:6];
    assign _2563 = _2260[5:5];
    assign _2562 = _2260[4:4];
    assign _2561 = _2260[3:3];
    assign _2560 = _2260[2:2];
    assign _2559 = _2260[1:1];
    assign _2558 = _2260[0:0];
    always @* begin
        case (_2554)
        0:
            _2566 <= _2558;
        1:
            _2566 <= _2559;
        2:
            _2566 <= _2560;
        3:
            _2566 <= _2561;
        4:
            _2566 <= _2562;
        5:
            _2566 <= _2563;
        6:
            _2566 <= _2564;
        default:
            _2566 <= _2565;
        endcase
    end
    assign _2557 = pin_out[4:4];
    assign _2554 = _495 - _2507;
    assign _2555 = { gnd,
                     _2554 };
    assign _2556 = _2555 < _2510;
    assign _2567 = _2556 ? _2566 : _2557;
    assign _2550 = _2260[7:7];
    assign _2549 = _2260[6:6];
    assign _2548 = _2260[5:5];
    assign _2547 = _2260[4:4];
    assign _2546 = _2260[3:3];
    assign _2545 = _2260[2:2];
    assign _2544 = _2260[1:1];
    assign _2543 = _2260[0:0];
    always @* begin
        case (_2539)
        0:
            _2551 <= _2543;
        1:
            _2551 <= _2544;
        2:
            _2551 <= _2545;
        3:
            _2551 <= _2546;
        4:
            _2551 <= _2547;
        5:
            _2551 <= _2548;
        6:
            _2551 <= _2549;
        default:
            _2551 <= _2550;
        endcase
    end
    assign _2542 = pin_out[5:5];
    assign _2539 = _493 - _2507;
    assign _2540 = { gnd,
                     _2539 };
    assign _2541 = _2540 < _2510;
    assign _2552 = _2541 ? _2551 : _2542;
    assign _2535 = _2260[7:7];
    assign _2534 = _2260[6:6];
    assign _2533 = _2260[5:5];
    assign _2532 = _2260[4:4];
    assign _2531 = _2260[3:3];
    assign _2530 = _2260[2:2];
    assign _2529 = _2260[1:1];
    assign _2528 = _2260[0:0];
    always @* begin
        case (_2524)
        0:
            _2536 <= _2528;
        1:
            _2536 <= _2529;
        2:
            _2536 <= _2530;
        3:
            _2536 <= _2531;
        4:
            _2536 <= _2532;
        5:
            _2536 <= _2533;
        6:
            _2536 <= _2534;
        default:
            _2536 <= _2535;
        endcase
    end
    assign _2527 = pin_out[6:6];
    assign _2524 = _491 - _2507;
    assign _2525 = { gnd,
                     _2524 };
    assign _2526 = _2525 < _2510;
    assign _2537 = _2526 ? _2536 : _2527;
    assign _2520 = _2260[7:7];
    assign _2519 = _2260[6:6];
    assign _2518 = _2260[5:5];
    assign _2517 = _2260[4:4];
    assign _2516 = _2260[3:3];
    assign _2515 = _2260[2:2];
    assign _2514 = _2260[1:1];
    assign _2513 = _2260[0:0];
    always @* begin
        case (_2508)
        0:
            _2521 <= _2513;
        1:
            _2521 <= _2514;
        2:
            _2521 <= _2515;
        3:
            _2521 <= _2516;
        4:
            _2521 <= _2517;
        5:
            _2521 <= _2518;
        6:
            _2521 <= _2519;
        default:
            _2521 <= _2520;
        endcase
    end
    assign _2512 = pin_out[7:7];
    assign _2510 = cfg_t0_out_cfg[7:4];
    assign _2335 = _482[7:0];
    assign _2332 = _460 == _2093;
    assign _2330 = _454 & _458;
    assign _2333 = _2330 & _2332;
    assign _2334 = _2333 & _1214;
    assign _2336 = _2334 ? _2335 : cfg_t0_out_cfg;
    assign _61 = _2336;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_out_cfg <= _881;
        else
            cfg_t0_out_cfg <= _61;
    end
    assign _2507 = cfg_t0_out_cfg[2:0];
    assign _2508 = _489 - _2507;
    assign _2509 = { gnd,
                     _2508 };
    assign _2511 = _2509 < _2510;
    assign _2522 = _2511 ? _2521 : _2512;
    assign _2628 = { _2522,
                     _2537,
                     _2552,
                     _2567,
                     _2582,
                     _2597,
                     _2612,
                     _2627 };
    assign _2501 = _2388[7:7];
    assign _2500 = _2388[6:6];
    assign _2499 = _2388[5:5];
    assign _2498 = _2388[4:4];
    assign _2497 = _2388[3:3];
    assign _2496 = _2388[2:2];
    assign _2495 = _2388[1:1];
    assign _2494 = _2388[0:0];
    always @* begin
        case (_2490)
        0:
            _2502 <= _2494;
        1:
            _2502 <= _2495;
        2:
            _2502 <= _2496;
        3:
            _2502 <= _2497;
        4:
            _2502 <= _2498;
        5:
            _2502 <= _2499;
        6:
            _2502 <= _2500;
        default:
            _2502 <= _2501;
        endcase
    end
    assign _2493 = pin_out[0:0];
    assign _2490 = _503 - _2380;
    assign _2491 = { gnd,
                     _2490 };
    assign _2492 = _2491 < _2383;
    assign _2503 = _2492 ? _2502 : _2493;
    assign _2486 = _2388[7:7];
    assign _2485 = _2388[6:6];
    assign _2484 = _2388[5:5];
    assign _2483 = _2388[4:4];
    assign _2482 = _2388[3:3];
    assign _2481 = _2388[2:2];
    assign _2480 = _2388[1:1];
    assign _2479 = _2388[0:0];
    always @* begin
        case (_2475)
        0:
            _2487 <= _2479;
        1:
            _2487 <= _2480;
        2:
            _2487 <= _2481;
        3:
            _2487 <= _2482;
        4:
            _2487 <= _2483;
        5:
            _2487 <= _2484;
        6:
            _2487 <= _2485;
        default:
            _2487 <= _2486;
        endcase
    end
    assign _2478 = pin_out[1:1];
    assign _2475 = _501 - _2380;
    assign _2476 = { gnd,
                     _2475 };
    assign _2477 = _2476 < _2383;
    assign _2488 = _2477 ? _2487 : _2478;
    assign _2471 = _2388[7:7];
    assign _2470 = _2388[6:6];
    assign _2469 = _2388[5:5];
    assign _2468 = _2388[4:4];
    assign _2467 = _2388[3:3];
    assign _2466 = _2388[2:2];
    assign _2465 = _2388[1:1];
    assign _2464 = _2388[0:0];
    always @* begin
        case (_2460)
        0:
            _2472 <= _2464;
        1:
            _2472 <= _2465;
        2:
            _2472 <= _2466;
        3:
            _2472 <= _2467;
        4:
            _2472 <= _2468;
        5:
            _2472 <= _2469;
        6:
            _2472 <= _2470;
        default:
            _2472 <= _2471;
        endcase
    end
    assign _2463 = pin_out[2:2];
    assign _2460 = _499 - _2380;
    assign _2461 = { gnd,
                     _2460 };
    assign _2462 = _2461 < _2383;
    assign _2473 = _2462 ? _2472 : _2463;
    assign _2456 = _2388[7:7];
    assign _2455 = _2388[6:6];
    assign _2454 = _2388[5:5];
    assign _2453 = _2388[4:4];
    assign _2452 = _2388[3:3];
    assign _2451 = _2388[2:2];
    assign _2450 = _2388[1:1];
    assign _2449 = _2388[0:0];
    always @* begin
        case (_2445)
        0:
            _2457 <= _2449;
        1:
            _2457 <= _2450;
        2:
            _2457 <= _2451;
        3:
            _2457 <= _2452;
        4:
            _2457 <= _2453;
        5:
            _2457 <= _2454;
        6:
            _2457 <= _2455;
        default:
            _2457 <= _2456;
        endcase
    end
    assign _2448 = pin_out[3:3];
    assign _2445 = _497 - _2380;
    assign _2446 = { gnd,
                     _2445 };
    assign _2447 = _2446 < _2383;
    assign _2458 = _2447 ? _2457 : _2448;
    assign _2441 = _2388[7:7];
    assign _2440 = _2388[6:6];
    assign _2439 = _2388[5:5];
    assign _2438 = _2388[4:4];
    assign _2437 = _2388[3:3];
    assign _2436 = _2388[2:2];
    assign _2435 = _2388[1:1];
    assign _2434 = _2388[0:0];
    always @* begin
        case (_2430)
        0:
            _2442 <= _2434;
        1:
            _2442 <= _2435;
        2:
            _2442 <= _2436;
        3:
            _2442 <= _2437;
        4:
            _2442 <= _2438;
        5:
            _2442 <= _2439;
        6:
            _2442 <= _2440;
        default:
            _2442 <= _2441;
        endcase
    end
    assign _2433 = pin_out[4:4];
    assign _2430 = _495 - _2380;
    assign _2431 = { gnd,
                     _2430 };
    assign _2432 = _2431 < _2383;
    assign _2443 = _2432 ? _2442 : _2433;
    assign _2426 = _2388[7:7];
    assign _2425 = _2388[6:6];
    assign _2424 = _2388[5:5];
    assign _2423 = _2388[4:4];
    assign _2422 = _2388[3:3];
    assign _2421 = _2388[2:2];
    assign _2420 = _2388[1:1];
    assign _2419 = _2388[0:0];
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
    assign _2418 = pin_out[5:5];
    assign _2415 = _493 - _2380;
    assign _2416 = { gnd,
                     _2415 };
    assign _2417 = _2416 < _2383;
    assign _2428 = _2417 ? _2427 : _2418;
    assign _2411 = _2388[7:7];
    assign _2410 = _2388[6:6];
    assign _2409 = _2388[5:5];
    assign _2408 = _2388[4:4];
    assign _2407 = _2388[3:3];
    assign _2406 = _2388[2:2];
    assign _2405 = _2388[1:1];
    assign _2404 = _2388[0:0];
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
    assign _2403 = pin_out[6:6];
    assign _2400 = _491 - _2380;
    assign _2401 = { gnd,
                     _2400 };
    assign _2402 = _2401 < _2383;
    assign _2413 = _2402 ? _2412 : _2403;
    assign _2396 = _2388[7:7];
    assign _2395 = _2388[6:6];
    assign _2394 = _2388[5:5];
    assign _2393 = _2388[4:4];
    assign _2392 = _2388[3:3];
    assign _2391 = _2388[2:2];
    assign _2390 = _2388[1:1];
    assign _2389 = _2388[0:0];
    always @* begin
        case (_2381)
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
    assign _2385 = pin_out[7:7];
    assign _2383 = cfg_t0_set_cfg[7:4];
    assign _2342 = _482[7:0];
    assign _2339 = _460 == _2102;
    assign _2337 = _454 & _458;
    assign _2340 = _2337 & _2339;
    assign _2341 = _2340 & _1214;
    assign _2343 = _2341 ? _2342 : cfg_t0_set_cfg;
    assign _62 = _2343;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_set_cfg <= _881;
        else
            cfg_t0_set_cfg <= _62;
    end
    assign _2380 = cfg_t0_set_cfg[2:0];
    assign _2381 = _489 - _2380;
    assign _2382 = { gnd,
                     _2381 };
    assign _2384 = _2382 < _2383;
    assign _2398 = _2384 ? _2397 : _2385;
    assign _2504 = { _2398,
                     _2413,
                     _2428,
                     _2443,
                     _2458,
                     _2473,
                     _2488,
                     _2503 };
    assign _2377 = _1476 == _8593;
    assign _2374 = _1252 == _491;
    assign _2375 = _1470 & _2374;
    assign _2378 = _2375 & _2377;
    assign _2505 = _2378 ? _2504 : pin_out;
    assign _2370 = _1551 == _499;
    assign _2371 = _1557 & _2370;
    assign _2367 = _1252 == _493;
    assign _2368 = _1470 & _2367;
    assign _2372 = _2368 & _2371;
    assign _2629 = _2372 ? _2628 : _2505;
    assign _2362 = _250[8:7];
    assign _2364 = _2362 == _8593;
    assign _2360 = _1252 == _497;
    assign _2361 = _1470 & _2360;
    assign _2365 = _2361 & _2364;
    assign _2759 = _2365 ? _2758 : _2629;
    assign _2760 = _2759[7:7];
    assign _2356 = cfg_t0_sideset[5:4];
    assign _2357 = { _8593,
                     _2356 };
    assign _2349 = _482[5:0];
    assign _2345 = 7'b1001100;
    assign _2346 = _460 == _2345;
    assign _2344 = _454 & _458;
    assign _2347 = _2344 & _2346;
    assign _2348 = _2347 & _1214;
    assign _2350 = _2348 ? _2349 : cfg_t0_sideset;
    assign _63 = _2350;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_sideset <= _1131;
        else
            cfg_t0_sideset <= _63;
    end
    assign _2352 = cfg_t0_sideset[2:0];
    assign _2353 = _489 - _2352;
    assign _2354 = { gnd,
                     _2353 };
    assign _2358 = _2354 < _2357;
    assign _2789 = _2358 ? _2788 : _2760;
    assign _2909 = { _2789,
                     _2806,
                     _2823,
                     _2840,
                     _2857,
                     _2874,
                     _2891,
                     _2908 };
    assign _2910 = _1247 ? pin_out : _2909;
    assign _2911 = _1241 ? pin_out : _2910;
    assign _2912 = _1235 ? pin_out : _2911;
    assign _64 = _2912;
    assign _3052 = _3050 == _8593;
    assign _3048 = _2947 == _491;
    assign _3049 = _3025 & _3048;
    assign _3053 = _3049 & _3052;
    assign _3180 = _3053 ? _3179 : _64;
    assign _3044 = _3036 == _499;
    assign _3045 = _3042 & _3044;
    assign _3034 = _2947 == _493;
    assign _3035 = _3025 & _3034;
    assign _3046 = _3035 & _3045;
    assign _3331 = _3046 ? _3330 : _3180;
    assign _3029 = _196[8:7];
    assign _3031 = _3029 == _8593;
    assign _3027 = _2947 == _497;
    assign _3028 = _3025 & _3027;
    assign _3032 = _3028 & _3031;
    assign _3520 = _3032 ? _3519 : _3331;
    assign _3521 = _3520[7:7];
    assign _2941 = { _8593,
                     _2940 };
    assign _2936 = cfg_t1_sideset[2:0];
    assign _2937 = _489 - _2936;
    assign _2938 = { gnd,
                     _2937 };
    assign _2942 = _2938 < _2941;
    assign _3550 = _2942 ? _3549 : _3521;
    assign _3670 = { _3550,
                     _3567,
                     _3584,
                     _3601,
                     _3618,
                     _3635,
                     _3652,
                     _3669 };
    assign _3671 = _2934 ? _64 : _3670;
    assign _3672 = _2928 ? _64 : _3671;
    assign _3673 = _2922 ? _64 : _3672;
    assign _65 = _3673;
    assign _3813 = _3811 == _8593;
    assign _3809 = _3708 == _491;
    assign _3810 = _3786 & _3809;
    assign _3814 = _3810 & _3813;
    assign _3941 = _3814 ? _3940 : _65;
    assign _3805 = _3797 == _499;
    assign _3806 = _3803 & _3805;
    assign _3795 = _3708 == _493;
    assign _3796 = _3786 & _3795;
    assign _3807 = _3796 & _3806;
    assign _4092 = _3807 ? _4091 : _3941;
    assign _3790 = _133[8:7];
    assign _3792 = _3790 == _8593;
    assign _3788 = _3708 == _497;
    assign _3789 = _3786 & _3788;
    assign _3793 = _3789 & _3792;
    assign _4281 = _3793 ? _4280 : _4092;
    assign _4282 = _4281[7:7];
    assign _3702 = { _8593,
                     _3701 };
    assign _3697 = cfg_t2_sideset[2:0];
    assign _3698 = _489 - _3697;
    assign _3699 = { gnd,
                     _3698 };
    assign _3703 = _3699 < _3702;
    assign _4311 = _3703 ? _4310 : _4282;
    assign _4431 = { _4311,
                     _4328,
                     _4345,
                     _4362,
                     _4379,
                     _4396,
                     _4413,
                     _4430 };
    assign _4432 = _3695 ? _65 : _4431;
    assign _4433 = _3689 ? _65 : _4432;
    assign _4434 = _3683 ? _65 : _4433;
    assign _66 = _4434;
    assign _7823 = _4559 == _8593;
    assign _7820 = _4475 == _491;
    assign _7821 = _4553 & _7820;
    assign _7824 = _7821 & _7823;
    assign _7948 = _7824 ? _7947 : _66;
    assign _7816 = _4634 == _499;
    assign _7817 = _4640 & _7816;
    assign _7813 = _4475 == _493;
    assign _7814 = _4553 & _7813;
    assign _7818 = _7814 & _7817;
    assign _8072 = _7818 ? _8071 : _7948;
    assign _7808 = _231[8:7];
    assign _7810 = _7808 == _8593;
    assign _7806 = _4475 == _497;
    assign _7807 = _4553 & _7806;
    assign _7811 = _7807 & _7810;
    assign _8202 = _7811 ? _8201 : _8072;
    assign _8203 = _8202[7:7];
    assign _7803 = { _8593,
                     _7762 };
    assign _7799 = cfg_t3_sideset[2:0];
    assign _7800 = _489 - _7799;
    assign _7801 = { gnd,
                     _7800 };
    assign _7804 = _7801 < _7803;
    assign _8231 = _7804 ? _8230 : _8203;
    assign _8351 = { _8231,
                     _8248,
                     _8265,
                     _8282,
                     _8299,
                     _8316,
                     _8333,
                     _8350 };
    assign _7775 = t3_delay_left - _8518;
    assign _7769 = _7767[3:2];
    assign _7770 = { _8593,
                     _7769 };
    assign _7764 = _7762[0:0];
    assign _7767 = _7764 ? _8510 : _8509;
    assign _4440 = _482[5:0];
    assign _4436 = 7'b1011100;
    assign _4437 = _460 == _4436;
    assign _4435 = _454 & _458;
    assign _4438 = _4435 & _4437;
    assign _4439 = _4438 & _2081;
    assign _4441 = _4439 ? _4440 : cfg_t3_sideset;
    assign _67 = _4441;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_sideset <= _1131;
        else
            cfg_t3_sideset <= _67;
    end
    assign _7762 = cfg_t3_sideset[5:4];
    assign _7763 = _7762[1:1];
    assign _7771 = _7763 ? _7770 : _7767;
    assign _7761 = _231[12:9];
    assign _7772 = _7761 & _7771;
    assign _4550 = _4549 & _990;
    assign _4515 = ~ _4507;
    assign _4514 = _4475 == _495;
    assign _4516 = _4514 & _4515;
    assign _4517 = _4516 & _990;
    assign _4506 = _4475 == _495;
    assign _4508 = _4506 & _4507;
    assign _4511 = _4508 & _4510;
    assign _4503 = ~ _4502;
    assign _4490 = ~ _4489;
    assign _7745 = _231[5:0];
    assign _4447 = _482[7:0];
    assign _4443 = 7'b1010001;
    assign _4444 = _460 == _4443;
    assign _4442 = _454 & _458;
    assign _4445 = _4442 & _4444;
    assign _4446 = _4445 & _2081;
    assign _4448 = _4446 ? _4447 : cfg_t3_start;
    assign _68 = _4448;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_start <= _286;
        else
            cfg_t3_start <= _68;
    end
    assign _4568 = cfg_t3_start[7:6];
    assign _4562 = _231[1:0];
    assign _4561 = _4559 == _1477;
    assign _4563 = _4561 ? _4562 : t3_page;
    assign _4558 = _4475 == _491;
    assign _4564 = _4558 ? _4563 : t3_page;
    assign _4565 = _4553 ? _4564 : t3_page;
    assign _4566 = _4470 ? t3_page : _4565;
    assign _4567 = _4464 ? t3_page : _4566;
    assign _4569 = _4458 ? _4568 : _4567;
    assign _69 = _4569;
    assign _70 = _69;
    always @(posedge _271) begin
        if (_269)
            t3_page <= _8593;
        else
            t3_page <= _70;
    end
    assign _7746 = { t3_page,
                     _7745 };
    assign _4575 = _482[7:0];
    assign _4571 = 7'b1010110;
    assign _4572 = _460 == _4571;
    assign _4570 = _454 & _458;
    assign _4573 = _4570 & _4572;
    assign _4574 = _4573 & _2081;
    assign _4576 = _4574 ? _4575 : cfg_t3_timeout_vector;
    assign _71 = _4576;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_timeout_vector <= _286;
        else
            cfg_t3_timeout_vector <= _71;
    end
    assign _7744 = _4475 == _503;
    assign _7747 = _7744 ? _7746 : cfg_t3_timeout_vector;
    assign _7742 = t3_pc + _517;
    assign _4585 = _4499 - _1501;
    assign _4586 = _4583 ? _4585 : t3_wait_count;
    assign _4587 = _4470 ? t3_wait_count : _4586;
    assign _4588 = _4464 ? t3_wait_count : _4587;
    assign _4590 = _4458 ? _632 : _4588;
    assign _72 = _4590;
    assign _73 = _72;
    always @(posedge _271) begin
        if (_269)
            t3_wait_count <= _632;
        else
            t3_wait_count <= _73;
    end
    assign _4592 = 7'b1011011;
    assign _4593 = _460 == _4592;
    assign _4591 = _454 & _458;
    assign _4594 = _4591 & _4593;
    assign _4595 = _4594 & _2081;
    assign _4596 = _4595 ? _482 : cfg_t3_timeout;
    assign _74 = _4596;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_timeout <= _632;
        else
            cfg_t3_timeout <= _74;
    end
    assign _4582 = ~ _4501;
    assign _4579 = ~ _4489;
    assign _4578 = _4475 == _501;
    assign _4580 = _4578 & _4579;
    assign _4581 = _4580 & _4492;
    assign _4583 = _4581 & _4582;
    assign _4598 = _4583 ? _1514 : t3_waiting;
    assign _4600 = _4553 ? _1196 : _4598;
    assign _4601 = _4470 ? t3_waiting : _4600;
    assign _4602 = _4464 ? t3_waiting : _4601;
    assign _4604 = _4458 ? _1196 : _4602;
    assign _75 = _4604;
    assign _76 = _75;
    always @(posedge _271) begin
        if (_269)
            t3_waiting <= _1196;
        else
            t3_waiting <= _76;
    end
    assign _4499 = t3_waiting ? t3_wait_count : cfg_t3_timeout;
    assign _4501 = _4499 == _632;
    assign _4492 = _231[4:4];
    assign _4502 = _4492 & _4501;
    assign _4488 = _231[8:8];
    assign _4486 = _1395[7:7];
    assign _4485 = _1395[6:6];
    assign _4484 = _1395[5:5];
    assign _4483 = _1395[4:4];
    assign _4482 = _1395[3:3];
    assign _4481 = _1395[2:2];
    assign _4480 = _1395[1:1];
    assign _4479 = _1395[0:0];
    assign _4478 = _231[7:5];
    always @* begin
        case (_4478)
        0:
            _4487 <= _4479;
        1:
            _4487 <= _4480;
        2:
            _4487 <= _4481;
        3:
            _4487 <= _4482;
        4:
            _4487 <= _4483;
        5:
            _4487 <= _4484;
        6:
            _4487 <= _4485;
        default:
            _4487 <= _4486;
        endcase
    end
    assign _4489 = _4487 == _4488;
    assign _7737 = ~ _4489;
    assign _7736 = _4475 == _501;
    assign _7738 = _7736 & _7737;
    assign _7739 = _7738 & _4502;
    assign _7732 = t3_isr_count < cfg_t3_threshold;
    assign _7731 = t3_osr_count < cfg_t3_threshold;
    assign _7729 = t3_x == t3_y;
    assign _7730 = ~ _7729;
    assign _7726 = t3_y == _632;
    assign _7727 = ~ _7726;
    assign _7728 = ~ _7727;
    assign _7711 = t3_x - _1501;
    assign _7709 = _7675 == _499;
    assign _7712 = _7709 ? _7711 : t3_x;
    assign _7705 = _7670 == _354;
    assign _7706 = _7705 ? _4734 : t3_x;
    assign _7700 = _4634 == _503;
    assign _7701 = _7700 ? _7498 : t3_x;
    assign _7702 = _4640 ? _7701 : t3_x;
    assign _7696 = _4559 == _354;
    assign _7697 = _7696 ? _7662 : t3_x;
    assign _7653 = ~ _7649;
    assign _7652 = _7647 | _7649;
    assign _7651 = _7647 & _7649;
    assign _7648 = _231[4:4];
    assign _7649 = _7648 ? t3_y : t3_x;
    assign _7679 = t3_y - _1501;
    assign _7677 = _7675 == _495;
    assign _7680 = _7677 ? _7679 : t3_y;
    assign _7670 = _231[8:7];
    assign _7672 = _7670 == _357;
    assign _7673 = _7672 ? _4734 : t3_y;
    assign _7490 = cfg_t3_shift[4:4];
    assign _7491 = { _7490,
                     _7490 };
    assign _7492 = { _7491,
                     _7491 };
    assign _7493 = { _7492,
                     _7492 };
    assign _7494 = { _7493,
                     _7493 };
    assign _7495 = { _7494,
                     _7494 };
    assign _4606 = 7'b1110011;
    assign _4607 = _460 == _4606;
    assign _4605 = _454 & _458;
    assign _4608 = _4605 & _4607;
    assign _4609 = _4608 & _2081;
    assign _4610 = _4609 ? _482 : cfg_t3_crc_init_lo;
    assign _77 = _4610;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_crc_init_lo <= _632;
        else
            cfg_t3_crc_init_lo <= _77;
    end
    assign _4612 = 7'b1110100;
    assign _4613 = _460 == _4612;
    assign _4611 = _454 & _458;
    assign _4614 = _4611 & _4613;
    assign _4615 = _4614 & _2081;
    assign _4616 = _4615 ? _482 : cfg_t3_crc_init_hi;
    assign _78 = _4616;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_crc_init_hi <= _632;
        else
            cfg_t3_crc_init_hi <= _78;
    end
    assign _4895 = { cfg_t3_crc_init_hi,
                     cfg_t3_crc_init_lo };
    assign _4892 = t3_crc[31:16];
    assign _4893 = { _632,
                     _4892 };
    assign _4894 = _4644 ? _4893 : _4889;
    assign _4896 = _4642 ? _4895 : _4894;
    assign _4897 = _4640 ? _4896 : _4889;
    assign _4890 = _4475 == _493;
    assign _4898 = _4890 ? _4897 : _4889;
    assign _4878 = _4858[15:15];
    assign _4877 = _4858[14:14];
    assign _4876 = _4858[13:13];
    assign _4875 = _4858[12:12];
    assign _4874 = _4858[11:11];
    assign _4873 = _4858[10:10];
    assign _4872 = _4858[9:9];
    assign _4871 = _4858[8:8];
    assign _4870 = _4858[7:7];
    assign _4869 = _4858[6:6];
    assign _4868 = _4858[5:5];
    assign _4867 = _4858[4:4];
    assign _4866 = _4858[3:3];
    assign _4865 = _4858[2:2];
    assign _4864 = _4858[1:1];
    assign _4863 = _4858[0:0];
    assign _4861 = _4543 - _1777;
    assign _4862 = _4861[3:0];
    always @* begin
        case (_4862)
        0:
            _4879 <= _4863;
        1:
            _4879 <= _4864;
        2:
            _4879 <= _4865;
        3:
            _4879 <= _4866;
        4:
            _4879 <= _4867;
        5:
            _4879 <= _4868;
        6:
            _4879 <= _4869;
        7:
            _4879 <= _4870;
        8:
            _4879 <= _4871;
        9:
            _4879 <= _4872;
        10:
            _4879 <= _4873;
        11:
            _4879 <= _4874;
        12:
            _4879 <= _4875;
        13:
            _4879 <= _4876;
        14:
            _4879 <= _4877;
        default:
            _4879 <= _4878;
        endcase
    end
    assign _4857 = _4856 & _4702;
    assign _4730 = _4728[31:16];
    assign _4731 = { _632,
                     _4730 };
    assign _4726 = _4724[31:8];
    assign _4727 = { _286,
                     _4726 };
    assign _4722 = _4720[31:4];
    assign _4723 = { _1156,
                     _4722 };
    assign _4718 = _4716[31:2];
    assign _4719 = { _8593,
                     _4718 };
    assign _4714 = _4712[31:1];
    assign _4715 = { _1196,
                     _4714 };
    assign _4712 = { _632,
                     t3_osr };
    assign _4710 = _4705[0:0];
    assign _4716 = _4710 ? _4715 : _4712;
    assign _4709 = _4705[1:1];
    assign _4720 = _4709 ? _4719 : _4716;
    assign _4708 = _4705[2:2];
    assign _4724 = _4708 ? _4723 : _4720;
    assign _4707 = _4705[3:3];
    assign _4728 = _4707 ? _4727 : _4724;
    assign _4705 = _1621 - _4543;
    assign _4706 = _4705[4:4];
    assign _4732 = _4706 ? _4731 : _4728;
    assign _4733 = _4732[15:0];
    assign _4703 = t3_osr & _4702;
    assign _4734 = _4671 ? _4733 : _4703;
    assign _4858 = _4656 ? _4857 : _4734;
    assign _4859 = _4858[0:0];
    assign _4673 = _4656 ? _4672 : _4671;
    assign _4880 = _4673 ? _4879 : _4859;
    assign _4670 = t3_crc[0:0];
    assign _4881 = _4670 ^ _4880;
    assign _4882 = { _4881,
                     _4881 };
    assign _4883 = { _4882,
                     _4882 };
    assign _4884 = { _4883,
                     _4883 };
    assign _4885 = { _4884,
                     _4884 };
    assign _4886 = { _4885,
                     _4885 };
    assign _4618 = 7'b1110001;
    assign _4619 = _460 == _4618;
    assign _4617 = _454 & _458;
    assign _4620 = _4617 & _4619;
    assign _4621 = _4620 & _2081;
    assign _4622 = _4621 ? _482 : cfg_t3_crc_poly_lo;
    assign _79 = _4622;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_crc_poly_lo <= _632;
        else
            cfg_t3_crc_poly_lo <= _79;
    end
    assign _4624 = 7'b1110010;
    assign _4625 = _460 == _4624;
    assign _4623 = _454 & _458;
    assign _4626 = _4623 & _4625;
    assign _4627 = _4626 & _2081;
    assign _4628 = _4627 ? _482 : cfg_t3_crc_poly_hi;
    assign _80 = _4628;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_crc_poly_hi <= _632;
        else
            cfg_t3_crc_poly_hi <= _80;
    end
    assign _4669 = { cfg_t3_crc_poly_hi,
                     cfg_t3_crc_poly_lo };
    assign _4887 = _4669 & _4886;
    assign _4667 = t3_crc[31:1];
    assign _4668 = { _1196,
                     _4667 };
    assign _4888 = _4668 ^ _4887;
    assign _4660 = _4475 == _499;
    assign _4658 = _4475 == _497;
    assign _4656 = cfg_t3_shift[5:5];
    assign _4661 = _4656 ? _4660 : _4658;
    assign _4644 = _4637 == _491;
    assign _4645 = _4644 ? gnd : t3_crc_run;
    assign _4642 = _4634 == _491;
    assign _4647 = _4642 ? _1514 : _4645;
    assign _4648 = _4640 ? _4647 : t3_crc_run;
    assign _4633 = _4475 == _493;
    assign _4649 = _4633 ? _4648 : t3_crc_run;
    assign _4650 = _4553 ? _4649 : t3_crc_run;
    assign _4651 = _4470 ? t3_crc_run : _4650;
    assign _4652 = _4464 ? t3_crc_run : _4651;
    assign _4654 = _4458 ? _1514 : _4652;
    assign _81 = _4654;
    assign _82 = _81;
    always @(posedge _271) begin
        if (_269)
            t3_crc_run <= _1196;
        else
            t3_crc_run <= _82;
    end
    assign _4655 = _4553 & t3_crc_run;
    assign _4662 = _4655 & _4661;
    assign _4889 = _4662 ? _4888 : t3_crc;
    assign _4899 = _4553 ? _4898 : _4889;
    assign _4900 = _4470 ? t3_crc : _4899;
    assign _4901 = _4464 ? t3_crc : _4900;
    assign _4902 = _4458 ? _4895 : _4901;
    assign _83 = _4902;
    assign _84 = _83;
    always @(posedge _271) begin
        if (_269)
            t3_crc <= _1581;
        else
            t3_crc <= _84;
    end
    assign _7496 = t3_crc ^ _7495;
    assign _7497 = _7496[15:0];
    assign _7555 = _7554[15:0];
    assign _7557 = { _7555,
                     _632 };
    assign _7551 = _7550[23:0];
    assign _7553 = { _7551,
                     _286 };
    assign _7547 = _7546[27:0];
    assign _7549 = { _7547,
                     _1156 };
    assign _7543 = _7542[29:0];
    assign _7545 = { _7543,
                     _8593 };
    assign _7539 = _7538[30:0];
    assign _7541 = { _7539,
                     _1196 };
    assign _7538 = { _632,
                     t3_osr };
    assign _7536 = _4543[0:0];
    assign _7542 = _7536 ? _7541 : _7538;
    assign _7535 = _4543[1:1];
    assign _7546 = _7535 ? _7545 : _7542;
    assign _7534 = _4543[2:2];
    assign _7550 = _7534 ? _7549 : _7546;
    assign _7533 = _4543[3:3];
    assign _7554 = _7533 ? _7553 : _7550;
    assign _7532 = _4543[4:4];
    assign _7558 = _7532 ? _7557 : _7554;
    assign _7559 = _7558[15:0];
    assign _7528 = _7526[31:16];
    assign _7529 = { _632,
                     _7528 };
    assign _7524 = _7522[31:8];
    assign _7525 = { _286,
                     _7524 };
    assign _7520 = _7518[31:4];
    assign _7521 = { _1156,
                     _7520 };
    assign _7516 = _7514[31:2];
    assign _7517 = { _8593,
                     _7516 };
    assign _7512 = _7510[31:1];
    assign _7513 = { _1196,
                     _7512 };
    assign _7510 = { _632,
                     t3_osr };
    assign _7508 = _4543[0:0];
    assign _7514 = _7508 ? _7513 : _7510;
    assign _7507 = _4543[1:1];
    assign _7518 = _7507 ? _7517 : _7514;
    assign _7506 = _4543[2:2];
    assign _7522 = _7506 ? _7521 : _7518;
    assign _7505 = _4543[3:3];
    assign _7526 = _7505 ? _7525 : _7522;
    assign _7504 = _4543[4:4];
    assign _7530 = _7504 ? _7529 : _7526;
    assign _7531 = _7530[15:0];
    assign _4671 = cfg_t3_shift[0:0];
    assign _7560 = _4671 ? _7559 : _7531;
    assign _7561 = _7422 ? _7481 : _7560;
    assign _7502 = _4507 ? _7481 : _7482;
    assign _7486 = _4634 == _495;
    assign _7499 = _7486 ? _7498 : _7482;
    assign _7500 = _4640 ? _7499 : _7482;
    assign _7485 = _4475 == _493;
    assign _7501 = _7485 ? _7500 : _7482;
    assign _7484 = _4475 == _495;
    assign _7503 = _7484 ? _7502 : _7501;
    assign _7483 = _4475 == _497;
    assign _7562 = _7483 ? _7561 : _7503;
    assign _7478 = t3_tx_wr == _1477;
    assign _7479 = _4922 & _7478;
    always @(posedge _271) begin
        if (_269)
            t3_tx_mem_3 <= _632;
        else
            if (_7479)
                t3_tx_mem_3 <= _7456;
    end
    assign _7472 = t3_tx_wr == _357;
    assign _7473 = _4922 & _7472;
    always @(posedge _271) begin
        if (_269)
            t3_tx_mem_2 <= _632;
        else
            if (_7473)
                t3_tx_mem_2 <= _7456;
    end
    assign _7466 = t3_tx_wr == _354;
    assign _7467 = _4922 & _7466;
    always @(posedge _271) begin
        if (_269)
            t3_tx_mem_1 <= _632;
        else
            if (_7467)
                t3_tx_mem_1 <= _7456;
    end
    assign _4927 = t3_tx_wr + _354;
    assign _4928 = _4922 ? _4927 : t3_tx_wr;
    assign _85 = _4928;
    always @(posedge _271) begin
        if (_269)
            t3_tx_wr <= _8593;
        else
            t3_tx_wr <= _85;
    end
    assign _7460 = t3_tx_wr == _8593;
    assign _7461 = _4922 & _7460;
    assign _1015 = t3_rx_wr == _1477;
    assign _1016 = _992 & _1015;
    always @(posedge _271) begin
        if (_269)
            t3_rx_mem_3 <= _632;
        else
            if (_1016)
                t3_rx_mem_3 <= _87;
    end
    assign _1009 = t3_rx_wr == _357;
    assign _1010 = _992 & _1009;
    always @(posedge _271) begin
        if (_269)
            t3_rx_mem_2 <= _632;
        else
            if (_1010)
                t3_rx_mem_2 <= _87;
    end
    assign _1003 = t3_rx_wr == _354;
    assign _1004 = _992 & _1003;
    always @(posedge _271) begin
        if (_269)
            t3_rx_mem_1 <= _632;
        else
            if (_1004)
                t3_rx_mem_1 <= _87;
    end
    assign _4930 = t3_rx_wr + _354;
    assign _4931 = _992 ? _4930 : t3_rx_wr;
    assign _86 = _4931;
    always @(posedge _271) begin
        if (_269)
            t3_rx_wr <= _8593;
        else
            t3_rx_wr <= _86;
    end
    assign _997 = t3_rx_wr == _8593;
    assign _998 = _992 & _997;
    assign _5111 = _5110[15:0];
    assign _5113 = { _5111,
                     _632 };
    assign _5107 = _5106[23:0];
    assign _5109 = { _5107,
                     _286 };
    assign _5103 = _5102[27:0];
    assign _5105 = { _5103,
                     _1156 };
    assign _5099 = _5098[29:0];
    assign _5101 = { _5099,
                     _8593 };
    assign _5097 = 32'b11111111111111111111111111111110;
    assign _5096 = 32'b11111111111111111111111111111111;
    assign _5095 = _5003[0:0];
    assign _5098 = _5095 ? _5097 : _5096;
    assign _5094 = _5003[1:1];
    assign _5102 = _5094 ? _5101 : _5098;
    assign _5093 = _5003[2:2];
    assign _5106 = _5093 ? _5105 : _5102;
    assign _5092 = _5003[3:3];
    assign _5110 = _5092 ? _5109 : _5106;
    assign _5091 = _5003[4:4];
    assign _5114 = _5091 ? _5113 : _5110;
    assign _5115 = _5114[15:0];
    assign _5116 = ~ _5115;
    assign _5117 = _5068 & _5116;
    assign _5087 = _5085[31:16];
    assign _5088 = { _632,
                     _5087 };
    assign _5083 = _5081[31:8];
    assign _5084 = { _286,
                     _5083 };
    assign _5079 = _5077[31:4];
    assign _5080 = { _1156,
                     _5079 };
    assign _5075 = _5073[31:2];
    assign _5076 = { _8593,
                     _5075 };
    assign _5071 = _5069[31:1];
    assign _5072 = { _1196,
                     _5071 };
    assign _5069 = { _632,
                     _5068 };
    assign _5009 = _5004[0:0];
    assign _5073 = _5009 ? _5072 : _5069;
    assign _5008 = _5004[1:1];
    assign _5077 = _5008 ? _5076 : _5073;
    assign _5007 = _5004[2:2];
    assign _5081 = _5007 ? _5080 : _5077;
    assign _5006 = _5004[3:3];
    assign _5085 = _5006 ? _5084 : _5081;
    assign _5004 = _1621 - _5003;
    assign _5005 = _5004[4:4];
    assign _5089 = _5005 ? _5088 : _5085;
    assign _5090 = _5089[15:0];
    assign _5118 = _4672 ? _5117 : _5090;
    assign _4987 = _4986[15:0];
    assign _4989 = { _4987,
                     _632 };
    assign _4983 = _4982[23:0];
    assign _4985 = { _4983,
                     _286 };
    assign _4979 = _4978[27:0];
    assign _4981 = { _4979,
                     _1156 };
    assign _4975 = _4974[29:0];
    assign _4977 = { _4975,
                     _8593 };
    assign _4971 = t3_isr_count[0:0];
    assign _4974 = _4971 ? _5097 : _5096;
    assign _4970 = t3_isr_count[1:1];
    assign _4978 = _4970 ? _4977 : _4974;
    assign _4969 = t3_isr_count[2:2];
    assign _4982 = _4969 ? _4981 : _4978;
    assign _4968 = t3_isr_count[3:3];
    assign _4986 = _4968 ? _4985 : _4982;
    assign _4967 = t3_isr_count[4:4];
    assign _4990 = _4967 ? _4989 : _4986;
    assign _4991 = _4990[15:0];
    assign _4992 = ~ _4991;
    assign _4993 = t3_isr & _4992;
    assign _4963 = _4961[31:16];
    assign _4964 = { _632,
                     _4963 };
    assign _4959 = _4957[31:8];
    assign _4960 = { _286,
                     _4959 };
    assign _4955 = _4953[31:4];
    assign _4956 = { _1156,
                     _4955 };
    assign _4951 = _4949[31:2];
    assign _4952 = { _8593,
                     _4951 };
    assign _4947 = _4945[31:1];
    assign _4948 = { _1196,
                     _4947 };
    assign _4945 = { _632,
                     t3_isr };
    assign _4940 = _4935[0:0];
    assign _4949 = _4940 ? _4948 : _4945;
    assign _4939 = _4935[1:1];
    assign _4953 = _4939 ? _4952 : _4949;
    assign _4938 = _4935[2:2];
    assign _4957 = _4938 ? _4956 : _4953;
    assign _4937 = _4935[3:3];
    assign _4961 = _4937 ? _4960 : _4957;
    assign _4935 = _1621 - t3_isr_count;
    assign _4936 = _4935[4:4];
    assign _4965 = _4936 ? _4964 : _4961;
    assign _4966 = _4965[15:0];
    assign _4994 = _4672 ? _4993 : _4966;
    assign _4933 = _4475 == _499;
    assign _5119 = _4933 ? _5118 : _4994;
    assign _87 = _5119;
    always @(posedge _271) begin
        if (_269)
            t3_rx_mem_0 <= _632;
        else
            if (_998)
                t3_rx_mem_0 <= _87;
    end
    assign _5164 = t3_rx_rd + _354;
    assign _5145 = t3_rx_level == _503;
    assign _5146 = ~ _5145;
    assign _5141 = _2124 == _1477;
    assign _5142 = _260 & _5141;
    assign _5136 = _2124 == _1477;
    assign _5134 = _1067 == _357;
    assign _5137 = _5134 & _5136;
    assign _5138 = ~ _5137;
    assign _5148 = { _8593,
                     _5147 };
    assign _991 = ~ _990;
    assign _5127 = _4553 & _4549;
    assign _990 = t3_rx_level == _495;
    assign _5125 = ~ _990;
    assign _5123 = ~ _4507;
    assign _5121 = _4475 == _495;
    assign _5122 = _4474 & _5121;
    assign _5124 = _5122 & _5123;
    assign _5126 = _5124 & _5125;
    assign _5128 = _5126 | _5127;
    assign _88 = _5128;
    assign _992 = _88 & _991;
    assign _5130 = { _8593,
                     _992 };
    assign _5131 = t3_rx_level + _5130;
    assign _5149 = _5131 - _5148;
    assign _89 = _5149;
    always @(posedge _271) begin
        if (_269)
            t3_rx_level <= _503;
        else
            t3_rx_level <= _89;
    end
    assign _5160 = t3_rx_level == _503;
    assign _5161 = ~ _5160;
    assign _5157 = cfg_pair == _1514;
    assign _5153 = 7'b1011001;
    assign _5154 = _637 == _5153;
    assign _5150 = _636[7:7];
    assign _5151 = ~ _5150;
    assign _5152 = _1202 & _5151;
    assign _5155 = _5152 & _5154;
    assign _5158 = _5155 & _5157;
    assign _5162 = _5158 & _5161;
    assign _90 = _5162;
    assign _5139 = _90 & _5138;
    assign _5143 = _5139 | _5142;
    assign _5147 = _5143 & _5146;
    assign _5165 = _5147 ? _5164 : t3_rx_rd;
    assign _91 = _5165;
    always @(posedge _271) begin
        if (_269)
            t3_rx_rd <= _8593;
        else
            t3_rx_rd <= _91;
    end
    always @* begin
        case (t3_rx_rd)
        0:
            _1018 <= t3_rx_mem_0;
        1:
            _1018 <= t3_rx_mem_1;
        2:
            _1018 <= t3_rx_mem_2;
        default:
            _1018 <= t3_rx_mem_3;
        endcase
    end
    assign _794 = t2_rx_wr == _1477;
    assign _795 = _771 & _794;
    always @(posedge _271) begin
        if (_269)
            t2_rx_mem_3 <= _632;
        else
            if (_795)
                t2_rx_mem_3 <= _93;
    end
    assign _788 = t2_rx_wr == _357;
    assign _789 = _771 & _788;
    always @(posedge _271) begin
        if (_269)
            t2_rx_mem_2 <= _632;
        else
            if (_789)
                t2_rx_mem_2 <= _93;
    end
    assign _782 = t2_rx_wr == _354;
    assign _783 = _771 & _782;
    always @(posedge _271) begin
        if (_269)
            t2_rx_mem_1 <= _632;
        else
            if (_783)
                t2_rx_mem_1 <= _93;
    end
    assign _5167 = t2_rx_wr + _354;
    assign _5168 = _771 ? _5167 : t2_rx_wr;
    assign _92 = _5168;
    always @(posedge _271) begin
        if (_269)
            t2_rx_wr <= _8593;
        else
            t2_rx_wr <= _92;
    end
    assign _776 = t2_rx_wr == _8593;
    assign _777 = _771 & _776;
    assign _5462 = _5461[15:0];
    assign _5464 = { _5462,
                     _632 };
    assign _5458 = _5457[23:0];
    assign _5460 = { _5458,
                     _286 };
    assign _5454 = _5453[27:0];
    assign _5456 = { _5454,
                     _1156 };
    assign _5450 = _5449[29:0];
    assign _5452 = { _5450,
                     _8593 };
    assign _5446 = _5238[0:0];
    assign _5449 = _5446 ? _5097 : _5096;
    assign _5445 = _5238[1:1];
    assign _5453 = _5445 ? _5452 : _5449;
    assign _5444 = _5238[2:2];
    assign _5457 = _5444 ? _5456 : _5453;
    assign _5443 = _5238[3:3];
    assign _5461 = _5443 ? _5460 : _5457;
    assign _5442 = _5238[4:4];
    assign _5465 = _5442 ? _5464 : _5461;
    assign _5466 = _5465[15:0];
    assign _5467 = ~ _5466;
    assign _5468 = _5419 & _5467;
    assign _5438 = _5436[31:16];
    assign _5439 = { _632,
                     _5438 };
    assign _5434 = _5432[31:8];
    assign _5435 = { _286,
                     _5434 };
    assign _5430 = _5428[31:4];
    assign _5431 = { _1156,
                     _5430 };
    assign _5426 = _5424[31:2];
    assign _5427 = { _8593,
                     _5426 };
    assign _5422 = _5420[31:1];
    assign _5423 = { _1196,
                     _5422 };
    assign _5420 = { _632,
                     _5419 };
    assign _5244 = _5239[0:0];
    assign _5424 = _5244 ? _5423 : _5420;
    assign _5243 = _5239[1:1];
    assign _5428 = _5243 ? _5427 : _5424;
    assign _5242 = _5239[2:2];
    assign _5432 = _5242 ? _5431 : _5428;
    assign _5241 = _5239[3:3];
    assign _5436 = _5241 ? _5435 : _5432;
    assign _5239 = _1621 - _5238;
    assign _5240 = _5239[4:4];
    assign _5440 = _5240 ? _5439 : _5436;
    assign _5441 = _5440[15:0];
    assign _5469 = _5171 ? _5468 : _5441;
    assign _5222 = _5221[15:0];
    assign _5224 = { _5222,
                     _632 };
    assign _5218 = _5217[23:0];
    assign _5220 = { _5218,
                     _286 };
    assign _5214 = _5213[27:0];
    assign _5216 = { _5214,
                     _1156 };
    assign _5210 = _5209[29:0];
    assign _5212 = { _5210,
                     _8593 };
    assign _5206 = t2_isr_count[0:0];
    assign _5209 = _5206 ? _5097 : _5096;
    assign _5205 = t2_isr_count[1:1];
    assign _5213 = _5205 ? _5212 : _5209;
    assign _5204 = t2_isr_count[2:2];
    assign _5217 = _5204 ? _5216 : _5213;
    assign _5203 = t2_isr_count[3:3];
    assign _5221 = _5203 ? _5220 : _5217;
    assign _5202 = t2_isr_count[4:4];
    assign _5225 = _5202 ? _5224 : _5221;
    assign _5226 = _5225[15:0];
    assign _5227 = ~ _5226;
    assign _5228 = t2_isr & _5227;
    assign _5198 = _5196[31:16];
    assign _5199 = { _632,
                     _5198 };
    assign _5194 = _5192[31:8];
    assign _5195 = { _286,
                     _5194 };
    assign _5190 = _5188[31:4];
    assign _5191 = { _1156,
                     _5190 };
    assign _5186 = _5184[31:2];
    assign _5187 = { _8593,
                     _5186 };
    assign _5182 = _5180[31:1];
    assign _5183 = { _1196,
                     _5182 };
    assign _5180 = { _632,
                     t2_isr };
    assign _5178 = _5173[0:0];
    assign _5184 = _5178 ? _5183 : _5180;
    assign _5177 = _5173[1:1];
    assign _5188 = _5177 ? _5187 : _5184;
    assign _5176 = _5173[2:2];
    assign _5192 = _5176 ? _5191 : _5188;
    assign _5175 = _5173[3:3];
    assign _5196 = _5175 ? _5195 : _5192;
    assign _5173 = _1621 - t2_isr_count;
    assign _5174 = _5173[4:4];
    assign _5200 = _5174 ? _5199 : _5196;
    assign _5201 = _5200[15:0];
    assign _5229 = _5171 ? _5228 : _5201;
    assign _5170 = _3708 == _499;
    assign _5470 = _5170 ? _5469 : _5229;
    assign _93 = _5470;
    always @(posedge _271) begin
        if (_269)
            t2_rx_mem_0 <= _632;
        else
            if (_777)
                t2_rx_mem_0 <= _93;
    end
    assign _6100 = t2_rx_rd + _354;
    assign _6081 = t2_rx_level == _503;
    assign _6082 = ~ _6081;
    assign _6077 = _2124 == _357;
    assign _6078 = _260 & _6077;
    assign _6072 = _2124 == _357;
    assign _6070 = _1067 == _357;
    assign _6073 = _6070 & _6072;
    assign _6074 = ~ _6073;
    assign _6084 = { _8593,
                     _6083 };
    assign _770 = ~ _769;
    assign _6063 = _3786 & _3782;
    assign _6061 = ~ _769;
    assign _6059 = ~ _3740;
    assign _6057 = _3708 == _495;
    assign _6033 = t2_delay_left - _8518;
    assign _6027 = _6025[3:2];
    assign _6028 = { _8593,
                     _6027 };
    assign _6022 = _3701[0:0];
    assign _6025 = _6022 ? _8510 : _8509;
    assign _5476 = _482[5:0];
    assign _5473 = _460 == _2345;
    assign _5471 = _454 & _458;
    assign _5474 = _5471 & _5473;
    assign _5475 = _5474 & _2097;
    assign _5477 = _5475 ? _5476 : cfg_t2_sideset;
    assign _94 = _5477;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_sideset <= _1131;
        else
            cfg_t2_sideset <= _94;
    end
    assign _3701 = cfg_t2_sideset[5:4];
    assign _6021 = _3701[1:1];
    assign _6029 = _6021 ? _6028 : _6025;
    assign _4290 = _133[12:9];
    assign _6030 = _4290 & _6029;
    assign _3783 = _3782 & _769;
    assign _769 = t2_rx_level == _495;
    assign _3748 = ~ _3740;
    assign _3747 = _3708 == _495;
    assign _3749 = _3747 & _3748;
    assign _3750 = _3749 & _769;
    assign _3739 = _3708 == _495;
    assign _3741 = _3739 & _3740;
    assign _3744 = _3741 & _3743;
    assign _3736 = ~ _3735;
    assign _3723 = ~ _3722;
    assign _6002 = _133[5:0];
    assign _5483 = _482[7:0];
    assign _5480 = _460 == _1210;
    assign _5478 = _454 & _458;
    assign _5481 = _5478 & _5480;
    assign _5482 = _5481 & _2097;
    assign _5484 = _5482 ? _5483 : cfg_t2_start;
    assign _95 = _5484;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_start <= _286;
        else
            cfg_t2_start <= _95;
    end
    assign _5498 = cfg_t2_start[7:6];
    assign _5492 = _133[1:0];
    assign _5491 = _3811 == _1477;
    assign _5493 = _5491 ? _5492 : t2_page;
    assign _5489 = _3708 == _491;
    assign _5494 = _5489 ? _5493 : t2_page;
    assign _5495 = _3786 ? _5494 : t2_page;
    assign _5496 = _3695 ? t2_page : _5495;
    assign _5497 = _3689 ? t2_page : _5496;
    assign _5499 = _3683 ? _5498 : _5497;
    assign _96 = _5499;
    assign _97 = _96;
    always @(posedge _271) begin
        if (_269)
            t2_page <= _8593;
        else
            t2_page <= _97;
    end
    assign _6003 = { t2_page,
                     _6002 };
    assign _5505 = _482[7:0];
    assign _5502 = _460 == _1488;
    assign _5500 = _454 & _458;
    assign _5503 = _5500 & _5502;
    assign _5504 = _5503 & _2097;
    assign _5506 = _5504 ? _5505 : cfg_t2_timeout_vector;
    assign _98 = _5506;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_timeout_vector <= _286;
        else
            cfg_t2_timeout_vector <= _98;
    end
    assign _6001 = _3708 == _503;
    assign _6004 = _6001 ? _6003 : cfg_t2_timeout_vector;
    assign _5999 = t2_pc + _517;
    assign _5515 = _3732 - _1501;
    assign _5516 = _5513 ? _5515 : t2_wait_count;
    assign _5517 = _3695 ? t2_wait_count : _5516;
    assign _5518 = _3689 ? t2_wait_count : _5517;
    assign _5520 = _3683 ? _632 : _5518;
    assign _99 = _5520;
    assign _100 = _99;
    always @(posedge _271) begin
        if (_269)
            t2_wait_count <= _632;
        else
            t2_wait_count <= _100;
    end
    assign _5523 = _460 == _1509;
    assign _5521 = _454 & _458;
    assign _5524 = _5521 & _5523;
    assign _5525 = _5524 & _2097;
    assign _5526 = _5525 ? _482 : cfg_t2_timeout;
    assign _101 = _5526;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_timeout <= _632;
        else
            cfg_t2_timeout <= _101;
    end
    assign _5512 = ~ _3734;
    assign _5509 = ~ _3722;
    assign _5508 = _3708 == _501;
    assign _5510 = _5508 & _5509;
    assign _5511 = _5510 & _3725;
    assign _5513 = _5511 & _5512;
    assign _5528 = _5513 ? _1514 : t2_waiting;
    assign _5530 = _3786 ? _1196 : _5528;
    assign _5531 = _3695 ? t2_waiting : _5530;
    assign _5532 = _3689 ? t2_waiting : _5531;
    assign _5534 = _3683 ? _1196 : _5532;
    assign _102 = _5534;
    assign _103 = _102;
    always @(posedge _271) begin
        if (_269)
            t2_waiting <= _1196;
        else
            t2_waiting <= _103;
    end
    assign _3732 = t2_waiting ? t2_wait_count : cfg_t2_timeout;
    assign _3734 = _3732 == _632;
    assign _3725 = _133[4:4];
    assign _3735 = _3725 & _3734;
    assign _3721 = _133[8:8];
    assign _3719 = _1395[7:7];
    assign _3718 = _1395[6:6];
    assign _3717 = _1395[5:5];
    assign _3716 = _1395[4:4];
    assign _3715 = _1395[3:3];
    assign _3714 = _1395[2:2];
    assign _3713 = _1395[1:1];
    assign _3712 = _1395[0:0];
    assign _3711 = _133[7:5];
    always @* begin
        case (_3711)
        0:
            _3720 <= _3712;
        1:
            _3720 <= _3713;
        2:
            _3720 <= _3714;
        3:
            _3720 <= _3715;
        4:
            _3720 <= _3716;
        5:
            _3720 <= _3717;
        6:
            _3720 <= _3718;
        default:
            _3720 <= _3719;
        endcase
    end
    assign _3722 = _3720 == _3721;
    assign _5994 = ~ _3722;
    assign _5993 = _3708 == _501;
    assign _5995 = _5993 & _5994;
    assign _5996 = _5995 & _3735;
    assign _5989 = t2_isr_count < cfg_t2_threshold;
    assign _5988 = t2_osr_count < cfg_t2_threshold;
    assign _5986 = t2_x == t2_y;
    assign _5987 = ~ _5986;
    assign _5983 = t2_y == _632;
    assign _5984 = ~ _5983;
    assign _5985 = ~ _5984;
    assign _5968 = t2_x - _1501;
    assign _5966 = _5932 == _499;
    assign _5969 = _5966 ? _5968 : t2_x;
    assign _5962 = _5927 == _354;
    assign _5963 = _5962 ? _4157 : t2_x;
    assign _5957 = _3797 == _503;
    assign _5958 = _5957 ? _3975 : t2_x;
    assign _5959 = _3803 ? _5958 : t2_x;
    assign _5953 = _3811 == _354;
    assign _5954 = _5953 ? _3824 : t2_x;
    assign _5913 = ~ _5909;
    assign _5912 = _5907 | _5909;
    assign _5911 = _5907 & _5909;
    assign _5908 = _133[4:4];
    assign _5909 = _5908 ? t2_y : t2_x;
    assign _5936 = t2_y - _1501;
    assign _5934 = _5932 == _495;
    assign _5937 = _5934 ? _5936 : t2_y;
    assign _5927 = _133[8:7];
    assign _5929 = _5927 == _357;
    assign _5930 = _5929 ? _4157 : t2_y;
    assign _3967 = cfg_t2_shift[4:4];
    assign _3968 = { _3967,
                     _3967 };
    assign _3969 = { _3968,
                     _3968 };
    assign _3970 = { _3969,
                     _3969 };
    assign _3971 = { _3970,
                     _3970 };
    assign _3972 = { _3971,
                     _3971 };
    assign _5537 = _460 == _1523;
    assign _5535 = _454 & _458;
    assign _5538 = _5535 & _5537;
    assign _5539 = _5538 & _2097;
    assign _5540 = _5539 ? _482 : cfg_t2_crc_init_lo;
    assign _104 = _5540;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_crc_init_lo <= _632;
        else
            cfg_t2_crc_init_lo <= _104;
    end
    assign _5543 = _460 == _1529;
    assign _5541 = _454 & _458;
    assign _5544 = _5541 & _5543;
    assign _5545 = _5544 & _2097;
    assign _5546 = _5545 ? _482 : cfg_t2_crc_init_hi;
    assign _105 = _5546;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_crc_init_hi <= _632;
        else
            cfg_t2_crc_init_hi <= _105;
    end
    assign _5630 = { cfg_t2_crc_init_hi,
                     cfg_t2_crc_init_lo };
    assign _5627 = t2_crc[31:16];
    assign _5628 = { _632,
                     _5627 };
    assign _5629 = _5567 ? _5628 : _5624;
    assign _5631 = _5565 ? _5630 : _5629;
    assign _5632 = _3803 ? _5631 : _5624;
    assign _5625 = _3708 == _493;
    assign _5633 = _5625 ? _5632 : _5624;
    assign _5613 = _5593[15:15];
    assign _5612 = _5593[14:14];
    assign _5611 = _5593[13:13];
    assign _5610 = _5593[12:12];
    assign _5609 = _5593[11:11];
    assign _5608 = _5593[10:10];
    assign _5607 = _5593[9:9];
    assign _5606 = _5593[8:8];
    assign _5605 = _5593[7:7];
    assign _5604 = _5593[6:6];
    assign _5603 = _5593[5:5];
    assign _5602 = _5593[4:4];
    assign _5601 = _5593[3:3];
    assign _5600 = _5593[2:2];
    assign _5599 = _5593[1:1];
    assign _5598 = _5593[0:0];
    assign _5596 = _3776 - _1777;
    assign _5597 = _5596[3:0];
    always @* begin
        case (_5597)
        0:
            _5614 <= _5598;
        1:
            _5614 <= _5599;
        2:
            _5614 <= _5600;
        3:
            _5614 <= _5601;
        4:
            _5614 <= _5602;
        5:
            _5614 <= _5603;
        6:
            _5614 <= _5604;
        7:
            _5614 <= _5605;
        8:
            _5614 <= _5606;
        9:
            _5614 <= _5607;
        10:
            _5614 <= _5608;
        11:
            _5614 <= _5609;
        12:
            _5614 <= _5610;
        13:
            _5614 <= _5611;
        14:
            _5614 <= _5612;
        default:
            _5614 <= _5613;
        endcase
    end
    assign _5592 = _5366 & _4125;
    assign _4153 = _4151[31:16];
    assign _4154 = { _632,
                     _4153 };
    assign _4149 = _4147[31:8];
    assign _4150 = { _286,
                     _4149 };
    assign _4145 = _4143[31:4];
    assign _4146 = { _1156,
                     _4145 };
    assign _4141 = _4139[31:2];
    assign _4142 = { _8593,
                     _4141 };
    assign _4137 = _4135[31:1];
    assign _4138 = { _1196,
                     _4137 };
    assign _4135 = { _632,
                     t2_osr };
    assign _4133 = _4128[0:0];
    assign _4139 = _4133 ? _4138 : _4135;
    assign _4132 = _4128[1:1];
    assign _4143 = _4132 ? _4142 : _4139;
    assign _4131 = _4128[2:2];
    assign _4147 = _4131 ? _4146 : _4143;
    assign _4130 = _4128[3:3];
    assign _4151 = _4130 ? _4150 : _4147;
    assign _4128 = _1621 - _3776;
    assign _4129 = _4128[4:4];
    assign _4155 = _4129 ? _4154 : _4151;
    assign _4156 = _4155[15:0];
    assign _4126 = t2_osr & _4125;
    assign _4157 = _4099 ? _4156 : _4126;
    assign _5593 = _5579 ? _5592 : _4157;
    assign _5594 = _5593[0:0];
    assign _5591 = _5579 ? _5171 : _4099;
    assign _5615 = _5591 ? _5614 : _5594;
    assign _5590 = t2_crc[0:0];
    assign _5616 = _5590 ^ _5615;
    assign _5617 = { _5616,
                     _5616 };
    assign _5618 = { _5617,
                     _5617 };
    assign _5619 = { _5618,
                     _5618 };
    assign _5620 = { _5619,
                     _5619 };
    assign _5621 = { _5620,
                     _5620 };
    assign _5549 = _460 == _1535;
    assign _5547 = _454 & _458;
    assign _5550 = _5547 & _5549;
    assign _5551 = _5550 & _2097;
    assign _5552 = _5551 ? _482 : cfg_t2_crc_poly_lo;
    assign _106 = _5552;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_crc_poly_lo <= _632;
        else
            cfg_t2_crc_poly_lo <= _106;
    end
    assign _5555 = _460 == _1541;
    assign _5553 = _454 & _458;
    assign _5556 = _5553 & _5555;
    assign _5557 = _5556 & _2097;
    assign _5558 = _5557 ? _482 : cfg_t2_crc_poly_hi;
    assign _107 = _5558;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_crc_poly_hi <= _632;
        else
            cfg_t2_crc_poly_hi <= _107;
    end
    assign _5589 = { cfg_t2_crc_poly_hi,
                     cfg_t2_crc_poly_lo };
    assign _5622 = _5589 & _5621;
    assign _5587 = t2_crc[31:1];
    assign _5588 = { _1196,
                     _5587 };
    assign _5623 = _5588 ^ _5622;
    assign _5583 = _3708 == _499;
    assign _5581 = _3708 == _497;
    assign _5579 = cfg_t2_shift[5:5];
    assign _5584 = _5579 ? _5583 : _5581;
    assign _5567 = _3800 == _491;
    assign _5568 = _5567 ? gnd : t2_crc_run;
    assign _5565 = _3797 == _491;
    assign _5570 = _5565 ? _1514 : _5568;
    assign _5571 = _3803 ? _5570 : t2_crc_run;
    assign _5563 = _3708 == _493;
    assign _5572 = _5563 ? _5571 : t2_crc_run;
    assign _5573 = _3786 ? _5572 : t2_crc_run;
    assign _5574 = _3695 ? t2_crc_run : _5573;
    assign _5575 = _3689 ? t2_crc_run : _5574;
    assign _5577 = _3683 ? _1514 : _5575;
    assign _108 = _5577;
    assign _109 = _108;
    always @(posedge _271) begin
        if (_269)
            t2_crc_run <= _1196;
        else
            t2_crc_run <= _109;
    end
    assign _5578 = _3786 & t2_crc_run;
    assign _5585 = _5578 & _5584;
    assign _5624 = _5585 ? _5623 : t2_crc;
    assign _5634 = _3786 ? _5633 : _5624;
    assign _5635 = _3695 ? t2_crc : _5634;
    assign _5636 = _3689 ? t2_crc : _5635;
    assign _5637 = _3683 ? _5630 : _5636;
    assign _110 = _5637;
    assign _111 = _110;
    always @(posedge _271) begin
        if (_269)
            t2_crc <= _1581;
        else
            t2_crc <= _111;
    end
    assign _3973 = t2_crc ^ _3972;
    assign _3974 = _3973[15:0];
    assign _5815 = _5814[15:0];
    assign _5817 = { _5815,
                     _632 };
    assign _5811 = _5810[23:0];
    assign _5813 = { _5811,
                     _286 };
    assign _5807 = _5806[27:0];
    assign _5809 = { _5807,
                     _1156 };
    assign _5803 = _5802[29:0];
    assign _5805 = { _5803,
                     _8593 };
    assign _5799 = _5798[30:0];
    assign _5801 = { _5799,
                     _1196 };
    assign _5798 = { _632,
                     t2_osr };
    assign _5796 = _3776[0:0];
    assign _5802 = _5796 ? _5801 : _5798;
    assign _5795 = _3776[1:1];
    assign _5806 = _5795 ? _5805 : _5802;
    assign _5794 = _3776[2:2];
    assign _5810 = _5794 ? _5809 : _5806;
    assign _5793 = _3776[3:3];
    assign _5814 = _5793 ? _5813 : _5810;
    assign _5792 = _3776[4:4];
    assign _5818 = _5792 ? _5817 : _5814;
    assign _5819 = _5818[15:0];
    assign _5788 = _5786[31:16];
    assign _5789 = { _632,
                     _5788 };
    assign _5784 = _5782[31:8];
    assign _5785 = { _286,
                     _5784 };
    assign _5780 = _5778[31:4];
    assign _5781 = { _1156,
                     _5780 };
    assign _5776 = _5774[31:2];
    assign _5777 = { _8593,
                     _5776 };
    assign _5772 = _5770[31:1];
    assign _5773 = { _1196,
                     _5772 };
    assign _5770 = { _632,
                     t2_osr };
    assign _5768 = _3776[0:0];
    assign _5774 = _5768 ? _5773 : _5770;
    assign _5767 = _3776[1:1];
    assign _5778 = _5767 ? _5777 : _5774;
    assign _5766 = _3776[2:2];
    assign _5782 = _5766 ? _5781 : _5778;
    assign _5765 = _3776[3:3];
    assign _5786 = _5765 ? _5785 : _5782;
    assign _5764 = _3776[4:4];
    assign _5790 = _5764 ? _5789 : _5786;
    assign _5791 = _5790[15:0];
    assign _4099 = cfg_t2_shift[0:0];
    assign _5820 = _4099 ? _5819 : _5791;
    assign _5821 = _5694 ? _5753 : _5820;
    assign _5762 = _3740 ? _5753 : _5754;
    assign _5758 = _3797 == _495;
    assign _5759 = _5758 ? _3975 : _5754;
    assign _5760 = _3803 ? _5759 : _5754;
    assign _5757 = _3708 == _493;
    assign _5761 = _5757 ? _5760 : _5754;
    assign _5756 = _3708 == _495;
    assign _5763 = _5756 ? _5762 : _5761;
    assign _5755 = _3708 == _497;
    assign _5822 = _5755 ? _5821 : _5763;
    assign _5750 = t2_tx_wr == _1477;
    assign _5751 = _5657 & _5750;
    always @(posedge _271) begin
        if (_269)
            t2_tx_mem_3 <= _632;
        else
            if (_5751)
                t2_tx_mem_3 <= _5728;
    end
    assign _5744 = t2_tx_wr == _357;
    assign _5745 = _5657 & _5744;
    always @(posedge _271) begin
        if (_269)
            t2_tx_mem_2 <= _632;
        else
            if (_5745)
                t2_tx_mem_2 <= _5728;
    end
    assign _5738 = t2_tx_wr == _354;
    assign _5739 = _5657 & _5738;
    always @(posedge _271) begin
        if (_269)
            t2_tx_mem_1 <= _632;
        else
            if (_5739)
                t2_tx_mem_1 <= _5728;
    end
    assign _5662 = t2_tx_wr + _354;
    assign _5663 = _5657 ? _5662 : t2_tx_wr;
    assign _112 = _5663;
    always @(posedge _271) begin
        if (_269)
            t2_tx_wr <= _8593;
        else
            t2_tx_wr <= _112;
    end
    assign _5732 = t2_tx_wr == _8593;
    assign _5733 = _5657 & _5732;
    assign _5728 = _5640 ? _210 : _482;
    always @(posedge _271) begin
        if (_269)
            t2_tx_mem_0 <= _632;
        else
            if (_5733)
                t2_tx_mem_0 <= _5728;
    end
    assign _5670 = t2_tx_rd + _354;
    assign _5671 = _5665 ? _5670 : t2_tx_rd;
    assign _113 = _5671;
    always @(posedge _271) begin
        if (_269)
            t2_tx_rd <= _8593;
        else
            t2_tx_rd <= _113;
    end
    always @* begin
        case (t2_tx_rd)
        0:
            _5753 <= t2_tx_mem_0;
        1:
            _5753 <= t2_tx_mem_1;
        2:
            _5753 <= t2_tx_mem_2;
        default:
            _5753 <= t2_tx_mem_3;
        endcase
    end
    assign _5664 = ~ _3743;
    assign _5676 = ~ _3743;
    assign _5673 = _3708 == _495;
    assign _5674 = _3707 & _5673;
    assign _5675 = _5674 & _3740;
    assign _5677 = _5675 & _5676;
    assign _5695 = _5677 | _5694;
    assign _5698 = _5695 | _5697;
    assign _114 = _5698;
    assign _5665 = _114 & _5664;
    assign _5703 = { _8593,
                     _5665 };
    assign _5655 = t2_tx_level == _495;
    assign _5656 = ~ _5655;
    assign _5649 = _2124 == _357;
    assign _5647 = _1067 == _354;
    assign _5650 = _5647 & _5649;
    assign _5651 = ~ _5650;
    assign _5643 = _460 == _2129;
    assign _5641 = _454 & _458;
    assign _5644 = _5641 & _5643;
    assign _5645 = _5644 & _2097;
    assign _5652 = _5645 & _5651;
    assign _5639 = _2124 == _357;
    assign _5640 = _263 & _5639;
    assign _5653 = _5640 | _5652;
    assign _5657 = _5653 & _5656;
    assign _5700 = { _8593,
                     _5657 };
    assign _5701 = t2_tx_level + _5700;
    assign _5704 = _5701 - _5703;
    assign _115 = _5704;
    always @(posedge _271) begin
        if (_269)
            t2_tx_level <= _503;
        else
            t2_tx_level <= _115;
    end
    assign _3743 = t2_tx_level == _503;
    assign _5693 = ~ _3743;
    assign _5687 = _5685[4:0];
    assign _5684 = { gnd,
                     _3776 };
    assign _5683 = { gnd,
                     t2_osr_count };
    assign _5685 = _5683 + _5684;
    assign _5686 = _2169 < _5685;
    assign _5689 = _5686 ? _1621 : _5687;
    assign _5690 = _5689 < cfg_t2_threshold;
    assign _5691 = ~ _5690;
    assign _5679 = _3708 == _497;
    assign _5680 = _3786 & _5679;
    assign _5681 = _5680 & _3754;
    assign _5692 = _5681 & _5691;
    assign _5694 = _5692 & _5693;
    assign _5722 = _5694 ? _1855 : _5689;
    assign _5719 = _3740 ? _1855 : _5706;
    assign _5713 = _3797 == _495;
    assign _5715 = _5713 ? _1855 : _5706;
    assign _5716 = _3803 ? _5715 : _5706;
    assign _5711 = _3708 == _493;
    assign _5717 = _5711 ? _5716 : _5706;
    assign _5710 = _3708 == _495;
    assign _5720 = _5710 ? _5719 : _5717;
    assign _5708 = _3708 == _497;
    assign _5723 = _5708 ? _5722 : _5720;
    assign _5706 = _5697 ? _1855 : t2_osr_count;
    assign _5724 = _3786 ? _5723 : _5706;
    assign _5725 = _3695 ? t2_osr_count : _5724;
    assign _5726 = _3689 ? t2_osr_count : _5725;
    assign _5727 = _3683 ? cfg_t2_threshold : _5726;
    assign _116 = _5727;
    assign _117 = _116;
    always @(posedge _271) begin
        if (_269)
            t2_osr_count <= _1855;
        else
            t2_osr_count <= _117;
    end
    assign _3759 = t2_osr_count < cfg_t2_threshold;
    assign _3760 = ~ _3759;
    assign _3754 = cfg_t2_shift[2:2];
    assign _3753 = _3708 == _497;
    assign _3755 = _3753 & _3754;
    assign _3761 = _3755 & _3760;
    assign _5696 = _3707 & _3761;
    assign _5697 = _5696 & _5693;
    assign _5754 = _5697 ? _5753 : t2_osr;
    assign _5823 = _3786 ? _5822 : _5754;
    assign _5824 = _3695 ? t2_osr : _5823;
    assign _5825 = _3689 ? t2_osr : _5824;
    assign _5827 = _3683 ? _632 : _5825;
    assign _118 = _5827;
    assign _119 = _118;
    always @(posedge _271) begin
        if (_269)
            t2_osr <= _632;
        else
            t2_osr <= _119;
    end
    assign _4120 = _4119[15:0];
    assign _4122 = { _4120,
                     _632 };
    assign _4116 = _4115[23:0];
    assign _4118 = { _4116,
                     _286 };
    assign _4112 = _4111[27:0];
    assign _4114 = { _4112,
                     _1156 };
    assign _4108 = _4107[29:0];
    assign _4110 = { _4108,
                     _8593 };
    assign _4104 = _3776[0:0];
    assign _4107 = _4104 ? _5097 : _5096;
    assign _4103 = _3776[1:1];
    assign _4111 = _4103 ? _4110 : _4107;
    assign _4102 = _3776[2:2];
    assign _4115 = _4102 ? _4114 : _4111;
    assign _4101 = _3776[3:3];
    assign _4119 = _4101 ? _4118 : _4115;
    assign _4100 = _3776[4:4];
    assign _4123 = _4100 ? _4122 : _4119;
    assign _4124 = _4123[15:0];
    assign _4125 = ~ _4124;
    assign _5417 = _5366 & _4125;
    assign _5412 = _5411[15:0];
    assign _5414 = { _5412,
                     _632 };
    assign _5408 = _5407[23:0];
    assign _5410 = { _5408,
                     _286 };
    assign _5404 = _5403[27:0];
    assign _5406 = { _5404,
                     _1156 };
    assign _5400 = _5399[29:0];
    assign _5402 = { _5400,
                     _8593 };
    assign _5396 = _5395[30:0];
    assign _5398 = { _5396,
                     _1196 };
    assign _5395 = { _632,
                     t2_isr };
    assign _5393 = _3776[0:0];
    assign _5399 = _5393 ? _5398 : _5395;
    assign _5392 = _3776[1:1];
    assign _5403 = _5392 ? _5402 : _5399;
    assign _5391 = _3776[2:2];
    assign _5407 = _5391 ? _5406 : _5403;
    assign _5390 = _3776[3:3];
    assign _5411 = _5390 ? _5410 : _5407;
    assign _5389 = _3776[4:4];
    assign _5415 = _5389 ? _5414 : _5411;
    assign _5416 = _5415[15:0];
    assign _5418 = _5416 | _5417;
    assign _5385 = _5383[31:16];
    assign _5386 = { _632,
                     _5385 };
    assign _5381 = _5379[31:8];
    assign _5382 = { _286,
                     _5381 };
    assign _5377 = _5375[31:4];
    assign _5378 = { _1156,
                     _5377 };
    assign _5373 = _5371[31:2];
    assign _5374 = { _8593,
                     _5373 };
    assign _5369 = _5367[31:1];
    assign _5370 = { _1196,
                     _5369 };
    assign _5361 = _1855 < _3776;
    assign _5358 = _1395[7:7];
    assign _5357 = _1395[6:6];
    assign _5356 = _1395[5:5];
    assign _5355 = _1395[4:4];
    assign _5354 = _1395[3:3];
    assign _5353 = _1395[2:2];
    assign _5352 = _1395[1:1];
    assign _5351 = _1395[0:0];
    always @* begin
        case (cfg_t2_in_base)
        0:
            _5359 <= _5351;
        1:
            _5359 <= _5352;
        2:
            _5359 <= _5353;
        3:
            _5359 <= _5354;
        4:
            _5359 <= _5355;
        5:
            _5359 <= _5356;
        6:
            _5359 <= _5357;
        default:
            _5359 <= _5358;
        endcase
    end
    assign _5362 = _5359 & _5361;
    assign _5349 = _1777 < _3776;
    assign _5346 = _1395[7:7];
    assign _5345 = _1395[6:6];
    assign _5344 = _1395[5:5];
    assign _5343 = _1395[4:4];
    assign _5342 = _1395[3:3];
    assign _5341 = _1395[2:2];
    assign _5340 = _1395[1:1];
    assign _5339 = _1395[0:0];
    assign _5338 = cfg_t2_in_base + _501;
    always @* begin
        case (_5338)
        0:
            _5347 <= _5339;
        1:
            _5347 <= _5340;
        2:
            _5347 <= _5341;
        3:
            _5347 <= _5342;
        4:
            _5347 <= _5343;
        5:
            _5347 <= _5344;
        6:
            _5347 <= _5345;
        default:
            _5347 <= _5346;
        endcase
    end
    assign _5350 = _5347 & _5349;
    assign _5334 = 5'b00010;
    assign _5335 = _5334 < _3776;
    assign _5332 = _1395[7:7];
    assign _5331 = _1395[6:6];
    assign _5330 = _1395[5:5];
    assign _5329 = _1395[4:4];
    assign _5328 = _1395[3:3];
    assign _5327 = _1395[2:2];
    assign _5326 = _1395[1:1];
    assign _5325 = _1395[0:0];
    assign _5324 = cfg_t2_in_base + _499;
    always @* begin
        case (_5324)
        0:
            _5333 <= _5325;
        1:
            _5333 <= _5326;
        2:
            _5333 <= _5327;
        3:
            _5333 <= _5328;
        4:
            _5333 <= _5329;
        5:
            _5333 <= _5330;
        6:
            _5333 <= _5331;
        default:
            _5333 <= _5332;
        endcase
    end
    assign _5336 = _5333 & _5335;
    assign _5320 = 5'b00011;
    assign _5321 = _5320 < _3776;
    assign _5318 = _1395[7:7];
    assign _5317 = _1395[6:6];
    assign _5316 = _1395[5:5];
    assign _5315 = _1395[4:4];
    assign _5314 = _1395[3:3];
    assign _5313 = _1395[2:2];
    assign _5312 = _1395[1:1];
    assign _5311 = _1395[0:0];
    assign _5310 = cfg_t2_in_base + _497;
    always @* begin
        case (_5310)
        0:
            _5319 <= _5311;
        1:
            _5319 <= _5312;
        2:
            _5319 <= _5313;
        3:
            _5319 <= _5314;
        4:
            _5319 <= _5315;
        5:
            _5319 <= _5316;
        6:
            _5319 <= _5317;
        default:
            _5319 <= _5318;
        endcase
    end
    assign _5322 = _5319 & _5321;
    assign _5306 = 5'b00100;
    assign _5307 = _5306 < _3776;
    assign _5304 = _1395[7:7];
    assign _5303 = _1395[6:6];
    assign _5302 = _1395[5:5];
    assign _5301 = _1395[4:4];
    assign _5300 = _1395[3:3];
    assign _5299 = _1395[2:2];
    assign _5298 = _1395[1:1];
    assign _5297 = _1395[0:0];
    assign _5296 = cfg_t2_in_base + _495;
    always @* begin
        case (_5296)
        0:
            _5305 <= _5297;
        1:
            _5305 <= _5298;
        2:
            _5305 <= _5299;
        3:
            _5305 <= _5300;
        4:
            _5305 <= _5301;
        5:
            _5305 <= _5302;
        6:
            _5305 <= _5303;
        default:
            _5305 <= _5304;
        endcase
    end
    assign _5308 = _5305 & _5307;
    assign _5292 = 5'b00101;
    assign _5293 = _5292 < _3776;
    assign _5290 = _1395[7:7];
    assign _5289 = _1395[6:6];
    assign _5288 = _1395[5:5];
    assign _5287 = _1395[4:4];
    assign _5286 = _1395[3:3];
    assign _5285 = _1395[2:2];
    assign _5284 = _1395[1:1];
    assign _5283 = _1395[0:0];
    assign _5282 = cfg_t2_in_base + _493;
    always @* begin
        case (_5282)
        0:
            _5291 <= _5283;
        1:
            _5291 <= _5284;
        2:
            _5291 <= _5285;
        3:
            _5291 <= _5286;
        4:
            _5291 <= _5287;
        5:
            _5291 <= _5288;
        6:
            _5291 <= _5289;
        default:
            _5291 <= _5290;
        endcase
    end
    assign _5294 = _5291 & _5293;
    assign _5278 = 5'b00110;
    assign _5279 = _5278 < _3776;
    assign _5276 = _1395[7:7];
    assign _5275 = _1395[6:6];
    assign _5274 = _1395[5:5];
    assign _5273 = _1395[4:4];
    assign _5272 = _1395[3:3];
    assign _5271 = _1395[2:2];
    assign _5270 = _1395[1:1];
    assign _5269 = _1395[0:0];
    assign _5268 = cfg_t2_in_base + _491;
    always @* begin
        case (_5268)
        0:
            _5277 <= _5269;
        1:
            _5277 <= _5270;
        2:
            _5277 <= _5271;
        3:
            _5277 <= _5272;
        4:
            _5277 <= _5273;
        5:
            _5277 <= _5274;
        6:
            _5277 <= _5275;
        default:
            _5277 <= _5276;
        endcase
    end
    assign _5280 = _5277 & _5279;
    assign _5264 = 5'b00111;
    assign _5265 = _5264 < _3776;
    assign _5262 = _1395[7:7];
    assign _5261 = _1395[6:6];
    assign _5260 = _1395[5:5];
    assign _5259 = _1395[4:4];
    assign _5258 = _1395[3:3];
    assign _5257 = _1395[2:2];
    assign _5256 = _1395[1:1];
    assign _5255 = _1395[0:0];
    assign _5833 = _482[2:0];
    assign _5829 = 7'b1000100;
    assign _5830 = _460 == _5829;
    assign _5828 = _454 & _458;
    assign _5831 = _5828 & _5830;
    assign _5832 = _5831 & _2097;
    assign _5834 = _5832 ? _5833 : cfg_t2_in_base;
    assign _120 = _5834;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_in_base <= _503;
        else
            cfg_t2_in_base <= _120;
    end
    assign _5254 = cfg_t2_in_base + _489;
    always @* begin
        case (_5254)
        0:
            _5263 <= _5255;
        1:
            _5263 <= _5256;
        2:
            _5263 <= _5257;
        3:
            _5263 <= _5258;
        4:
            _5263 <= _5259;
        5:
            _5263 <= _5260;
        6:
            _5263 <= _5261;
        default:
            _5263 <= _5262;
        endcase
    end
    assign _5266 = _5263 & _5265;
    assign _5363 = { _5266,
                     _5280,
                     _5294,
                     _5308,
                     _5322,
                     _5336,
                     _5350,
                     _5362 };
    assign _5364 = { _286,
                     _5363 };
    assign _5251 = _133[8:7];
    always @* begin
        case (_5251)
        0:
            _5366 <= _5364;
        1:
            _5366 <= t2_x;
        2:
            _5366 <= t2_y;
        default:
            _5366 <= _632;
        endcase
    end
    assign _5367 = { _5366,
                     t2_isr };
    assign _5250 = _3776[0:0];
    assign _5371 = _5250 ? _5370 : _5367;
    assign _5249 = _3776[1:1];
    assign _5375 = _5249 ? _5374 : _5371;
    assign _5248 = _3776[2:2];
    assign _5379 = _5248 ? _5378 : _5375;
    assign _5247 = _3776[3:3];
    assign _5383 = _5247 ? _5382 : _5379;
    assign _5246 = _3776[4:4];
    assign _5387 = _5246 ? _5386 : _5383;
    assign _5388 = _5387[15:0];
    assign _5171 = cfg_t2_shift[1:1];
    assign _5419 = _5171 ? _5418 : _5388;
    assign _698 = 5'b01000;
    assign _5840 = _482[4:0];
    assign _5836 = 7'b1000101;
    assign _5837 = _460 == _5836;
    assign _5835 = _454 & _458;
    assign _5838 = _5835 & _5837;
    assign _5839 = _5838 & _2097;
    assign _5841 = _5839 ? _5840 : cfg_t2_threshold;
    assign _121 = _5841;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_threshold <= _698;
        else
            cfg_t2_threshold <= _121;
    end
    assign _3779 = { gnd,
                     cfg_t2_threshold };
    assign _3777 = { gnd,
                     _3776 };
    assign _5236 = _5234[4:0];
    assign _3774 = { gnd,
                     _3771 };
    assign _3771 = _133[3:0];
    assign _3773 = _3771 == _1156;
    assign _3776 = _3773 ? _1621 : _3774;
    assign _5233 = { gnd,
                     _3776 };
    assign _5232 = { gnd,
                     t2_isr_count };
    assign _5234 = _5232 + _5233;
    assign _5235 = _2169 < _5234;
    assign _5238 = _5235 ? _1621 : _5236;
    assign _5856 = _3782 ? _1855 : _5238;
    assign _5853 = _3740 ? t2_isr_count : _1855;
    assign _5847 = _3797 == _497;
    assign _5849 = _5847 ? _1855 : t2_isr_count;
    assign _5850 = _3803 ? _5849 : t2_isr_count;
    assign _5845 = _3708 == _493;
    assign _5851 = _5845 ? _5850 : t2_isr_count;
    assign _5844 = _3708 == _495;
    assign _5854 = _5844 ? _5853 : _5851;
    assign _5843 = _3708 == _499;
    assign _5857 = _5843 ? _5856 : _5854;
    assign _5858 = _3786 ? _5857 : t2_isr_count;
    assign _5859 = _3695 ? t2_isr_count : _5858;
    assign _5860 = _3689 ? t2_isr_count : _5859;
    assign _5862 = _3683 ? _1855 : _5860;
    assign _122 = _5862;
    assign _123 = _122;
    always @(posedge _271) begin
        if (_269)
            t2_isr_count <= _1855;
        else
            t2_isr_count <= _123;
    end
    assign _3770 = { gnd,
                     t2_isr_count };
    assign _3778 = _3770 + _3777;
    assign _3780 = _3778 < _3779;
    assign _3781 = ~ _3780;
    assign _5868 = _482[5:0];
    assign _5864 = 7'b1001111;
    assign _5865 = _460 == _5864;
    assign _5863 = _454 & _458;
    assign _5866 = _5863 & _5865;
    assign _5867 = _5866 & _2097;
    assign _5869 = _5867 ? _5868 : cfg_t2_shift;
    assign _124 = _5869;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_shift <= _1131;
        else
            cfg_t2_shift <= _124;
    end
    assign _3765 = cfg_t2_shift[3:3];
    assign _3764 = _3708 == _499;
    assign _3766 = _3764 & _3765;
    assign _3782 = _3766 & _3781;
    assign _5881 = _3782 ? _632 : _5419;
    assign _3740 = _133[8:8];
    assign _5878 = _3740 ? t2_isr : _632;
    assign _5873 = _3797 == _497;
    assign _5874 = _5873 ? _3975 : t2_isr;
    assign _5875 = _3803 ? _5874 : t2_isr;
    assign _5872 = _3708 == _493;
    assign _5876 = _5872 ? _5875 : t2_isr;
    assign _5871 = _3708 == _495;
    assign _5879 = _5871 ? _5878 : _5876;
    assign _5870 = _3708 == _499;
    assign _5882 = _5870 ? _5881 : _5879;
    assign _5883 = _3786 ? _5882 : t2_isr;
    assign _5884 = _3695 ? t2_isr : _5883;
    assign _5885 = _3689 ? t2_isr : _5884;
    assign _5887 = _3683 ? _632 : _5885;
    assign _125 = _5887;
    assign _126 = _125;
    always @(posedge _271) begin
        if (_269)
            t2_isr <= _632;
        else
            t2_isr <= _126;
    end
    assign _3956 = { _286,
                     _1395 };
    always @* begin
        case (_3800)
        0:
            _3975 <= t2_x;
        1:
            _3975 <= t2_y;
        2:
            _3975 <= _3956;
        3:
            _3975 <= t2_isr;
        4:
            _3975 <= t2_osr;
        5:
            _3975 <= _632;
        default:
            _3975 <= _3974;
        endcase
    end
    assign _5923 = _3797 == _501;
    assign _5924 = _5923 ? _3975 : t2_y;
    assign _3800 = _133[5:3];
    assign _3802 = _3800 < _489;
    assign _3797 = _133[8:6];
    assign _3799 = _3797 < _489;
    assign _3803 = _3799 & _3802;
    assign _5925 = _3803 ? _5924 : t2_y;
    assign _3823 = _133[4:0];
    assign _3824 = { _912,
                     _3823 };
    assign _3811 = _133[8:7];
    assign _5919 = _3811 == _357;
    assign _5920 = _5919 ? _3824 : t2_y;
    assign _5915 = _5903 ? _5914 : t2_y;
    assign _5916 = _5902 ? _5915 : t2_y;
    assign _5894 = _3708 == _489;
    assign _5917 = _5894 ? _5916 : t2_y;
    assign _5892 = _3708 == _491;
    assign _5921 = _5892 ? _5920 : _5917;
    assign _5891 = _3708 == _493;
    assign _5926 = _5891 ? _5925 : _5921;
    assign _5890 = _3708 == _497;
    assign _5931 = _5890 ? _5930 : _5926;
    assign _5889 = _3708 == _503;
    assign _5938 = _5889 ? _5937 : _5931;
    assign _5939 = _3786 ? _5938 : t2_y;
    assign _5940 = _3695 ? t2_y : _5939;
    assign _5941 = _3689 ? t2_y : _5940;
    assign _5943 = _3683 ? _632 : _5941;
    assign _127 = _5943;
    assign _128 = _127;
    always @(posedge _271) begin
        if (_269)
            t2_y <= _632;
        else
            t2_y <= _128;
    end
    assign _5907 = _5903 ? t2_y : t2_x;
    assign _5910 = _5907 ^ _5909;
    assign _5905 = _5895 - _501;
    assign _5906 = _5905[1:0];
    always @* begin
        case (_5906)
        0:
            _5914 <= _5910;
        1:
            _5914 <= _5911;
        2:
            _5914 <= _5912;
        default:
            _5914 <= _5913;
        endcase
    end
    assign _5903 = _133[5:5];
    assign _5949 = _5903 ? t2_x : _5914;
    assign _5900 = _495 < _5895;
    assign _5901 = ~ _5900;
    assign _5895 = _133[8:6];
    assign _5897 = _5895 < _501;
    assign _5898 = ~ _5897;
    assign _5902 = _5898 & _5901;
    assign _5950 = _5902 ? _5949 : t2_x;
    assign _5948 = _3708 == _489;
    assign _5951 = _5948 ? _5950 : t2_x;
    assign _5947 = _3708 == _491;
    assign _5955 = _5947 ? _5954 : _5951;
    assign _5946 = _3708 == _493;
    assign _5960 = _5946 ? _5959 : _5955;
    assign _5945 = _3708 == _497;
    assign _5964 = _5945 ? _5963 : _5960;
    assign _5944 = _3708 == _503;
    assign _5970 = _5944 ? _5969 : _5964;
    assign _5971 = _3786 ? _5970 : t2_x;
    assign _5972 = _3695 ? t2_x : _5971;
    assign _5973 = _3689 ? t2_x : _5972;
    assign _5975 = _3683 ? _632 : _5973;
    assign _129 = _5975;
    assign _130 = _129;
    always @(posedge _271) begin
        if (_269)
            t2_x <= _632;
        else
            t2_x <= _130;
    end
    assign _5979 = t2_x == _632;
    assign _5980 = ~ _5979;
    assign _5981 = ~ _5980;
    assign _5932 = _133[8:6];
    always @* begin
        case (_5932)
        0:
            _5990 <= vdd;
        1:
            _5990 <= _5981;
        2:
            _5990 <= _5980;
        3:
            _5990 <= _5985;
        4:
            _5990 <= _5984;
        5:
            _5990 <= _5987;
        6:
            _5990 <= _5988;
        default:
            _5990 <= _5989;
        endcase
    end
    assign _5977 = _3708 == _503;
    assign _5991 = _5977 & _5990;
    assign _5997 = _5991 | _5996;
    assign _6005 = _5997 ? _6004 : _5999;
    always @(posedge _271) begin
        if (_269)
            t2_pc <= _286;
        else
            t2_pc <= _132;
    end
    assign _6006 = _3786 ? _6005 : t2_pc;
    assign _6007 = _3695 ? t2_pc : _6006;
    assign _6008 = _3689 ? t2_pc : _6007;
    assign _6009 = _3683 ? cfg_t2_start : _6008;
    assign _131 = _6009;
    assign _132 = _131;
    assign _6014 = _3677 ? _6013 : _132;
    assign _6010 = ~ _3677;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram2
        ( .A_CLK(_271),
          .A_MEN(vdd),
          .A_WEN(_3677),
          .A_REN(_6010),
          .A_ADDR(_6014),
          .A_DIN(_482),
          .A_DLY(vdd),
          .A_BM(_8501),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_286),
          .A_BIST_DIN(_632),
          .A_BIST_BM(_632),
          .A_DOUT(_6020[15:0]) );
    assign _133 = _6020;
    assign _3708 = _133[15:13];
    assign _3710 = _3708 == _501;
    assign _3724 = _3710 & _3723;
    assign _3737 = _3724 & _3736;
    assign _3745 = _3737 | _3744;
    assign _3751 = _3745 | _3750;
    assign _3762 = _3751 | _3761;
    assign _3784 = _3762 | _3783;
    assign _3785 = ~ _3784;
    assign _3786 = _3707 & _3785;
    assign _6031 = _3786 ? _6030 : t2_delay_left;
    assign _3694 = t2_delay_left == _1156;
    assign _3695 = ~ _3694;
    assign _6034 = _3695 ? _6033 : _6031;
    assign _3689 = ~ _3688;
    assign _6035 = _3689 ? t2_delay_left : _6034;
    assign _3683 = ~ _3682;
    assign _6037 = _3683 ? _1156 : _6035;
    assign _134 = _6037;
    assign _135 = _134;
    always @(posedge _271) begin
        if (_269)
            t2_delay_left <= _1156;
        else
            t2_delay_left <= _135;
    end
    assign _3706 = t2_delay_left == _1156;
    assign _6050 = cfg_t2_clkdiv - _1501;
    assign _2097 = cfg_pair == _1514;
    assign _6039 = 7'b1001101;
    assign _6040 = _460 == _6039;
    assign _6038 = _454 & _458;
    assign _6041 = _6038 & _6040;
    assign _6042 = _6041 & _2097;
    assign _6043 = _6042 ? _482 : cfg_t2_clkdiv;
    assign _136 = _6043;
    always @(posedge _271) begin
        if (_269)
            cfg_t2_clkdiv <= _632;
        else
            cfg_t2_clkdiv <= _136;
    end
    assign _6048 = cfg_t2_clkdiv == _632;
    assign _6052 = _6048 ? _632 : _6050;
    assign _6046 = t2_div_count - _1501;
    assign _6053 = _3688 ? _6052 : _6046;
    assign _6044 = ~ _3682;
    assign _6055 = _6044 ? _632 : _6053;
    assign _137 = _6055;
    always @(posedge _271) begin
        if (_269)
            t2_div_count <= _632;
        else
            t2_div_count <= _137;
    end
    assign _3688 = t2_div_count == _632;
    assign _3676 = ~ _3674;
    assign _3675 = _1226[2:2];
    assign _3677 = _3675 & _3676;
    always @(posedge _271) begin
        if (_269)
            t2_loaded <= _1196;
        else
            t2_loaded <= _3677;
    end
    assign _3681 = ~ t2_loaded;
    assign _3674 = cfg_ctrl[3:3];
    assign _3682 = _3674 & _3681;
    assign _3704 = _3682 & _3688;
    assign _3707 = _3704 & _3706;
    assign _6058 = _3707 & _6057;
    assign _6060 = _6058 & _6059;
    assign _6062 = _6060 & _6061;
    assign _6064 = _6062 | _6063;
    assign _138 = _6064;
    assign _771 = _138 & _770;
    assign _6066 = { _8593,
                     _771 };
    assign _6067 = t2_rx_level + _6066;
    assign _6085 = _6067 - _6084;
    assign _139 = _6085;
    always @(posedge _271) begin
        if (_269)
            t2_rx_level <= _503;
        else
            t2_rx_level <= _139;
    end
    assign _6096 = t2_rx_level == _503;
    assign _6097 = ~ _6096;
    assign _6093 = cfg_pair == _1514;
    assign _6089 = 7'b1001001;
    assign _6090 = _637 == _6089;
    assign _6086 = _636[7:7];
    assign _6087 = ~ _6086;
    assign _6088 = _1202 & _6087;
    assign _6091 = _6088 & _6090;
    assign _6094 = _6091 & _6093;
    assign _6098 = _6094 & _6097;
    assign _140 = _6098;
    assign _6075 = _140 & _6074;
    assign _6079 = _6075 | _6078;
    assign _6083 = _6079 & _6082;
    assign _6101 = _6083 ? _6100 : t2_rx_rd;
    assign _141 = _6101;
    always @(posedge _271) begin
        if (_269)
            t2_rx_rd <= _8593;
        else
            t2_rx_rd <= _141;
    end
    always @* begin
        case (t2_rx_rd)
        0:
            _797 <= t2_rx_mem_0;
        1:
            _797 <= t2_rx_mem_1;
        2:
            _797 <= t2_rx_mem_2;
        default:
            _797 <= t2_rx_mem_3;
        endcase
    end
    assign _972 = t1_rx_wr == _1477;
    assign _973 = _949 & _972;
    always @(posedge _271) begin
        if (_269)
            t1_rx_mem_3 <= _632;
        else
            if (_973)
                t1_rx_mem_3 <= _143;
    end
    assign _966 = t1_rx_wr == _357;
    assign _967 = _949 & _966;
    always @(posedge _271) begin
        if (_269)
            t1_rx_mem_2 <= _632;
        else
            if (_967)
                t1_rx_mem_2 <= _143;
    end
    assign _960 = t1_rx_wr == _354;
    assign _961 = _949 & _960;
    always @(posedge _271) begin
        if (_269)
            t1_rx_mem_1 <= _632;
        else
            if (_961)
                t1_rx_mem_1 <= _143;
    end
    assign _6103 = t1_rx_wr + _354;
    assign _6104 = _949 ? _6103 : t1_rx_wr;
    assign _142 = _6104;
    always @(posedge _271) begin
        if (_269)
            t1_rx_wr <= _8593;
        else
            t1_rx_wr <= _142;
    end
    assign _954 = t1_rx_wr == _8593;
    assign _955 = _949 & _954;
    assign _6398 = _6397[15:0];
    assign _6400 = { _6398,
                     _632 };
    assign _6394 = _6393[23:0];
    assign _6396 = { _6394,
                     _286 };
    assign _6390 = _6389[27:0];
    assign _6392 = { _6390,
                     _1156 };
    assign _6386 = _6385[29:0];
    assign _6388 = { _6386,
                     _8593 };
    assign _6382 = _6174[0:0];
    assign _6385 = _6382 ? _5097 : _5096;
    assign _6381 = _6174[1:1];
    assign _6389 = _6381 ? _6388 : _6385;
    assign _6380 = _6174[2:2];
    assign _6393 = _6380 ? _6392 : _6389;
    assign _6379 = _6174[3:3];
    assign _6397 = _6379 ? _6396 : _6393;
    assign _6378 = _6174[4:4];
    assign _6401 = _6378 ? _6400 : _6397;
    assign _6402 = _6401[15:0];
    assign _6403 = ~ _6402;
    assign _6404 = _6355 & _6403;
    assign _6374 = _6372[31:16];
    assign _6375 = { _632,
                     _6374 };
    assign _6370 = _6368[31:8];
    assign _6371 = { _286,
                     _6370 };
    assign _6366 = _6364[31:4];
    assign _6367 = { _1156,
                     _6366 };
    assign _6362 = _6360[31:2];
    assign _6363 = { _8593,
                     _6362 };
    assign _6358 = _6356[31:1];
    assign _6359 = { _1196,
                     _6358 };
    assign _6356 = { _632,
                     _6355 };
    assign _6180 = _6175[0:0];
    assign _6360 = _6180 ? _6359 : _6356;
    assign _6179 = _6175[1:1];
    assign _6364 = _6179 ? _6363 : _6360;
    assign _6178 = _6175[2:2];
    assign _6368 = _6178 ? _6367 : _6364;
    assign _6177 = _6175[3:3];
    assign _6372 = _6177 ? _6371 : _6368;
    assign _6175 = _1621 - _6174;
    assign _6176 = _6175[4:4];
    assign _6376 = _6176 ? _6375 : _6372;
    assign _6377 = _6376[15:0];
    assign _6405 = _6107 ? _6404 : _6377;
    assign _6158 = _6157[15:0];
    assign _6160 = { _6158,
                     _632 };
    assign _6154 = _6153[23:0];
    assign _6156 = { _6154,
                     _286 };
    assign _6150 = _6149[27:0];
    assign _6152 = { _6150,
                     _1156 };
    assign _6146 = _6145[29:0];
    assign _6148 = { _6146,
                     _8593 };
    assign _6142 = t1_isr_count[0:0];
    assign _6145 = _6142 ? _5097 : _5096;
    assign _6141 = t1_isr_count[1:1];
    assign _6149 = _6141 ? _6148 : _6145;
    assign _6140 = t1_isr_count[2:2];
    assign _6153 = _6140 ? _6152 : _6149;
    assign _6139 = t1_isr_count[3:3];
    assign _6157 = _6139 ? _6156 : _6153;
    assign _6138 = t1_isr_count[4:4];
    assign _6161 = _6138 ? _6160 : _6157;
    assign _6162 = _6161[15:0];
    assign _6163 = ~ _6162;
    assign _6164 = t1_isr & _6163;
    assign _6134 = _6132[31:16];
    assign _6135 = { _632,
                     _6134 };
    assign _6130 = _6128[31:8];
    assign _6131 = { _286,
                     _6130 };
    assign _6126 = _6124[31:4];
    assign _6127 = { _1156,
                     _6126 };
    assign _6122 = _6120[31:2];
    assign _6123 = { _8593,
                     _6122 };
    assign _6118 = _6116[31:1];
    assign _6119 = { _1196,
                     _6118 };
    assign _6116 = { _632,
                     t1_isr };
    assign _6114 = _6109[0:0];
    assign _6120 = _6114 ? _6119 : _6116;
    assign _6113 = _6109[1:1];
    assign _6124 = _6113 ? _6123 : _6120;
    assign _6112 = _6109[2:2];
    assign _6128 = _6112 ? _6127 : _6124;
    assign _6111 = _6109[3:3];
    assign _6132 = _6111 ? _6131 : _6128;
    assign _6109 = _1621 - t1_isr_count;
    assign _6110 = _6109[4:4];
    assign _6136 = _6110 ? _6135 : _6132;
    assign _6137 = _6136[15:0];
    assign _6165 = _6107 ? _6164 : _6137;
    assign _6106 = _2947 == _499;
    assign _6406 = _6106 ? _6405 : _6165;
    assign _143 = _6406;
    always @(posedge _271) begin
        if (_269)
            t1_rx_mem_0 <= _632;
        else
            if (_955)
                t1_rx_mem_0 <= _143;
    end
    assign _6423 = t1_rx_rd + _354;
    assign _6424 = _6421 ? _6423 : t1_rx_rd;
    assign _144 = _6424;
    always @(posedge _271) begin
        if (_269)
            t1_rx_rd <= _8593;
        else
            t1_rx_rd <= _144;
    end
    always @* begin
        case (t1_rx_rd)
        0:
            _975 <= t1_rx_mem_0;
        1:
            _975 <= t1_rx_mem_1;
        2:
            _975 <= t1_rx_mem_2;
        default:
            _975 <= t1_rx_mem_3;
        endcase
    end
    assign _751 = t0_rx_wr == _1477;
    assign _752 = _728 & _751;
    always @(posedge _271) begin
        if (_269)
            t0_rx_mem_3 <= _632;
        else
            if (_752)
                t0_rx_mem_3 <= _153;
    end
    assign _745 = t0_rx_wr == _357;
    assign _746 = _728 & _745;
    always @(posedge _271) begin
        if (_269)
            t0_rx_mem_2 <= _632;
        else
            if (_746)
                t0_rx_mem_2 <= _153;
    end
    assign _739 = t0_rx_wr == _354;
    assign _740 = _728 & _739;
    always @(posedge _271) begin
        if (_269)
            t0_rx_mem_1 <= _632;
        else
            if (_740)
                t0_rx_mem_1 <= _153;
    end
    assign _6426 = t0_rx_wr + _354;
    assign _6427 = _728 ? _6426 : t0_rx_wr;
    assign _145 = _6427;
    always @(posedge _271) begin
        if (_269)
            t0_rx_wr <= _8593;
        else
            t0_rx_wr <= _145;
    end
    assign _733 = t0_rx_wr == _8593;
    assign _734 = _728 & _733;
    assign _6664 = _6663[15:0];
    assign _6666 = { _6664,
                     _632 };
    assign _6660 = _6659[23:0];
    assign _6662 = { _6660,
                     _286 };
    assign _6656 = _6655[27:0];
    assign _6658 = { _6656,
                     _1156 };
    assign _6652 = _6651[29:0];
    assign _6654 = { _6652,
                     _8593 };
    assign _6648 = _6538[0:0];
    assign _6651 = _6648 ? _5097 : _5096;
    assign _6647 = _6538[1:1];
    assign _6655 = _6647 ? _6654 : _6651;
    assign _6646 = _6538[2:2];
    assign _6659 = _6646 ? _6658 : _6655;
    assign _6645 = _6538[3:3];
    assign _6663 = _6645 ? _6662 : _6659;
    assign _6644 = _6538[4:4];
    assign _6667 = _6644 ? _6666 : _6663;
    assign _6668 = _6667[15:0];
    assign _6669 = ~ _6668;
    assign _6670 = _6504 & _6669;
    assign _6640 = _6638[31:16];
    assign _6641 = { _632,
                     _6640 };
    assign _6636 = _6634[31:8];
    assign _6637 = { _286,
                     _6636 };
    assign _6632 = _6630[31:4];
    assign _6633 = { _1156,
                     _6632 };
    assign _6628 = _6626[31:2];
    assign _6629 = { _8593,
                     _6628 };
    assign _6624 = _6622[31:1];
    assign _6625 = { _1196,
                     _6624 };
    assign _6622 = { _632,
                     _6504 };
    assign _6620 = _6615[0:0];
    assign _6626 = _6620 ? _6625 : _6622;
    assign _6619 = _6615[1:1];
    assign _6630 = _6619 ? _6629 : _6626;
    assign _6618 = _6615[2:2];
    assign _6634 = _6618 ? _6633 : _6630;
    assign _6617 = _6615[3:3];
    assign _6638 = _6617 ? _6637 : _6634;
    assign _6615 = _1621 - _6538;
    assign _6616 = _6615[4:4];
    assign _6642 = _6616 ? _6641 : _6638;
    assign _6643 = _6642[15:0];
    assign _6671 = _1589 ? _6670 : _6643;
    assign _6606 = _6605[15:0];
    assign _6608 = { _6606,
                     _632 };
    assign _6602 = _6601[23:0];
    assign _6604 = { _6602,
                     _286 };
    assign _6598 = _6597[27:0];
    assign _6600 = { _6598,
                     _1156 };
    assign _6594 = _6593[29:0];
    assign _6596 = { _6594,
                     _8593 };
    assign _6590 = t0_isr_count[0:0];
    assign _6593 = _6590 ? _5097 : _5096;
    assign _6589 = t0_isr_count[1:1];
    assign _6597 = _6589 ? _6596 : _6593;
    assign _6588 = t0_isr_count[2:2];
    assign _6601 = _6588 ? _6600 : _6597;
    assign _6587 = t0_isr_count[3:3];
    assign _6605 = _6587 ? _6604 : _6601;
    assign _6586 = t0_isr_count[4:4];
    assign _6609 = _6586 ? _6608 : _6605;
    assign _6610 = _6609[15:0];
    assign _6611 = ~ _6610;
    assign _6612 = t0_isr & _6611;
    assign _6582 = _6580[31:16];
    assign _6583 = { _632,
                     _6582 };
    assign _6578 = _6576[31:8];
    assign _6579 = { _286,
                     _6578 };
    assign _6574 = _6572[31:4];
    assign _6575 = { _1156,
                     _6574 };
    assign _6570 = _6568[31:2];
    assign _6571 = { _8593,
                     _6570 };
    assign _6566 = _6564[31:1];
    assign _6567 = { _1196,
                     _6566 };
    assign _1614 = _1613[15:0];
    assign _1616 = { _1614,
                     _632 };
    assign _1610 = _1609[23:0];
    assign _1612 = { _1610,
                     _286 };
    assign _1606 = _1605[27:0];
    assign _1608 = { _1606,
                     _1156 };
    assign _1602 = _1601[29:0];
    assign _1604 = { _1602,
                     _8593 };
    assign _1598 = _1460[0:0];
    assign _1601 = _1598 ? _5097 : _5096;
    assign _1597 = _1460[1:1];
    assign _1605 = _1597 ? _1604 : _1601;
    assign _1596 = _1460[2:2];
    assign _1609 = _1596 ? _1608 : _1605;
    assign _1595 = _1460[3:3];
    assign _1613 = _1595 ? _1612 : _1609;
    assign _1594 = _1460[4:4];
    assign _1617 = _1594 ? _1616 : _1613;
    assign _1618 = _1617[15:0];
    assign _1619 = ~ _1618;
    assign _6502 = _1773 & _1619;
    assign _6497 = _6496[15:0];
    assign _6499 = { _6497,
                     _632 };
    assign _6493 = _6492[23:0];
    assign _6495 = { _6493,
                     _286 };
    assign _6489 = _6488[27:0];
    assign _6491 = { _6489,
                     _1156 };
    assign _6485 = _6484[29:0];
    assign _6487 = { _6485,
                     _8593 };
    assign _6481 = _6480[30:0];
    assign _6483 = { _6481,
                     _1196 };
    assign _6480 = { _632,
                     t0_isr };
    assign _6478 = _1460[0:0];
    assign _6484 = _6478 ? _6483 : _6480;
    assign _6477 = _1460[1:1];
    assign _6488 = _6477 ? _6487 : _6484;
    assign _6476 = _1460[2:2];
    assign _6492 = _6476 ? _6491 : _6488;
    assign _6475 = _1460[3:3];
    assign _6496 = _6475 ? _6495 : _6492;
    assign _6474 = _1460[4:4];
    assign _6500 = _6474 ? _6499 : _6496;
    assign _6501 = _6500[15:0];
    assign _6503 = _6501 | _6502;
    assign _6470 = _6468[31:16];
    assign _6471 = { _632,
                     _6470 };
    assign _6466 = _6464[31:8];
    assign _6467 = { _286,
                     _6466 };
    assign _6462 = _6460[31:4];
    assign _6463 = { _1156,
                     _6462 };
    assign _6458 = _6456[31:2];
    assign _6459 = { _8593,
                     _6458 };
    assign _6454 = _6452[31:1];
    assign _6455 = { _1196,
                     _6454 };
    assign _1762 = _1855 < _1460;
    assign _1759 = _1395[7:7];
    assign _1758 = _1395[6:6];
    assign _1757 = _1395[5:5];
    assign _1756 = _1395[4:4];
    assign _1755 = _1395[3:3];
    assign _1754 = _1395[2:2];
    assign _1753 = _1395[1:1];
    assign _1752 = _1395[0:0];
    always @* begin
        case (cfg_t0_in_base)
        0:
            _1760 <= _1752;
        1:
            _1760 <= _1753;
        2:
            _1760 <= _1754;
        3:
            _1760 <= _1755;
        4:
            _1760 <= _1756;
        5:
            _1760 <= _1757;
        6:
            _1760 <= _1758;
        default:
            _1760 <= _1759;
        endcase
    end
    assign _1763 = _1760 & _1762;
    assign _1750 = _1777 < _1460;
    assign _1747 = _1395[7:7];
    assign _1746 = _1395[6:6];
    assign _1745 = _1395[5:5];
    assign _1744 = _1395[4:4];
    assign _1743 = _1395[3:3];
    assign _1742 = _1395[2:2];
    assign _1741 = _1395[1:1];
    assign _1740 = _1395[0:0];
    assign _1739 = cfg_t0_in_base + _501;
    always @* begin
        case (_1739)
        0:
            _1748 <= _1740;
        1:
            _1748 <= _1741;
        2:
            _1748 <= _1742;
        3:
            _1748 <= _1743;
        4:
            _1748 <= _1744;
        5:
            _1748 <= _1745;
        6:
            _1748 <= _1746;
        default:
            _1748 <= _1747;
        endcase
    end
    assign _1751 = _1748 & _1750;
    assign _1736 = _5334 < _1460;
    assign _1733 = _1395[7:7];
    assign _1732 = _1395[6:6];
    assign _1731 = _1395[5:5];
    assign _1730 = _1395[4:4];
    assign _1729 = _1395[3:3];
    assign _1728 = _1395[2:2];
    assign _1727 = _1395[1:1];
    assign _1726 = _1395[0:0];
    assign _1725 = cfg_t0_in_base + _499;
    always @* begin
        case (_1725)
        0:
            _1734 <= _1726;
        1:
            _1734 <= _1727;
        2:
            _1734 <= _1728;
        3:
            _1734 <= _1729;
        4:
            _1734 <= _1730;
        5:
            _1734 <= _1731;
        6:
            _1734 <= _1732;
        default:
            _1734 <= _1733;
        endcase
    end
    assign _1737 = _1734 & _1736;
    assign _1722 = _5320 < _1460;
    assign _1719 = _1395[7:7];
    assign _1718 = _1395[6:6];
    assign _1717 = _1395[5:5];
    assign _1716 = _1395[4:4];
    assign _1715 = _1395[3:3];
    assign _1714 = _1395[2:2];
    assign _1713 = _1395[1:1];
    assign _1712 = _1395[0:0];
    assign _1711 = cfg_t0_in_base + _497;
    always @* begin
        case (_1711)
        0:
            _1720 <= _1712;
        1:
            _1720 <= _1713;
        2:
            _1720 <= _1714;
        3:
            _1720 <= _1715;
        4:
            _1720 <= _1716;
        5:
            _1720 <= _1717;
        6:
            _1720 <= _1718;
        default:
            _1720 <= _1719;
        endcase
    end
    assign _1723 = _1720 & _1722;
    assign _1708 = _5306 < _1460;
    assign _1705 = _1395[7:7];
    assign _1704 = _1395[6:6];
    assign _1703 = _1395[5:5];
    assign _1702 = _1395[4:4];
    assign _1701 = _1395[3:3];
    assign _1700 = _1395[2:2];
    assign _1699 = _1395[1:1];
    assign _1698 = _1395[0:0];
    assign _1697 = cfg_t0_in_base + _495;
    always @* begin
        case (_1697)
        0:
            _1706 <= _1698;
        1:
            _1706 <= _1699;
        2:
            _1706 <= _1700;
        3:
            _1706 <= _1701;
        4:
            _1706 <= _1702;
        5:
            _1706 <= _1703;
        6:
            _1706 <= _1704;
        default:
            _1706 <= _1705;
        endcase
    end
    assign _1709 = _1706 & _1708;
    assign _1694 = _5292 < _1460;
    assign _1691 = _1395[7:7];
    assign _1690 = _1395[6:6];
    assign _1689 = _1395[5:5];
    assign _1688 = _1395[4:4];
    assign _1687 = _1395[3:3];
    assign _1686 = _1395[2:2];
    assign _1685 = _1395[1:1];
    assign _1684 = _1395[0:0];
    assign _1683 = cfg_t0_in_base + _493;
    always @* begin
        case (_1683)
        0:
            _1692 <= _1684;
        1:
            _1692 <= _1685;
        2:
            _1692 <= _1686;
        3:
            _1692 <= _1687;
        4:
            _1692 <= _1688;
        5:
            _1692 <= _1689;
        6:
            _1692 <= _1690;
        default:
            _1692 <= _1691;
        endcase
    end
    assign _1695 = _1692 & _1694;
    assign _1680 = _5278 < _1460;
    assign _1677 = _1395[7:7];
    assign _1676 = _1395[6:6];
    assign _1675 = _1395[5:5];
    assign _1674 = _1395[4:4];
    assign _1673 = _1395[3:3];
    assign _1672 = _1395[2:2];
    assign _1671 = _1395[1:1];
    assign _1670 = _1395[0:0];
    assign _1669 = cfg_t0_in_base + _491;
    always @* begin
        case (_1669)
        0:
            _1678 <= _1670;
        1:
            _1678 <= _1671;
        2:
            _1678 <= _1672;
        3:
            _1678 <= _1673;
        4:
            _1678 <= _1674;
        5:
            _1678 <= _1675;
        6:
            _1678 <= _1676;
        default:
            _1678 <= _1677;
        endcase
    end
    assign _1681 = _1678 & _1680;
    assign _1666 = _5264 < _1460;
    assign _1663 = _1395[7:7];
    assign _1662 = _1395[6:6];
    assign _1661 = _1395[5:5];
    assign _1660 = _1395[4:4];
    assign _1659 = _1395[3:3];
    assign _1658 = _1395[2:2];
    assign _1657 = _1395[1:1];
    assign _1656 = _1395[0:0];
    assign _6433 = _482[2:0];
    assign _6430 = _460 == _5829;
    assign _6428 = _454 & _458;
    assign _6431 = _6428 & _6430;
    assign _6432 = _6431 & _1214;
    assign _6434 = _6432 ? _6433 : cfg_t0_in_base;
    assign _146 = _6434;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_in_base <= _503;
        else
            cfg_t0_in_base <= _146;
    end
    assign _1655 = cfg_t0_in_base + _489;
    always @* begin
        case (_1655)
        0:
            _1664 <= _1656;
        1:
            _1664 <= _1657;
        2:
            _1664 <= _1658;
        3:
            _1664 <= _1659;
        4:
            _1664 <= _1660;
        5:
            _1664 <= _1661;
        6:
            _1664 <= _1662;
        default:
            _1664 <= _1663;
        endcase
    end
    assign _1667 = _1664 & _1666;
    assign _1764 = { _1667,
                     _1681,
                     _1695,
                     _1709,
                     _1723,
                     _1737,
                     _1751,
                     _1763 };
    assign _1765 = { _286,
                     _1764 };
    assign _1652 = _250[8:7];
    always @* begin
        case (_1652)
        0:
            _1773 <= _1765;
        1:
            _1773 <= t0_x;
        2:
            _1773 <= t0_y;
        default:
            _1773 <= _632;
        endcase
    end
    assign _6452 = { _1773,
                     t0_isr };
    assign _6451 = _1460[0:0];
    assign _6456 = _6451 ? _6455 : _6452;
    assign _6450 = _1460[1:1];
    assign _6460 = _6450 ? _6459 : _6456;
    assign _6449 = _1460[2:2];
    assign _6464 = _6449 ? _6463 : _6460;
    assign _6448 = _1460[3:3];
    assign _6468 = _6448 ? _6467 : _6464;
    assign _6447 = _1460[4:4];
    assign _6472 = _6447 ? _6471 : _6468;
    assign _6473 = _6472[15:0];
    assign _6504 = _1589 ? _6503 : _6473;
    assign _6506 = _1466 ? _632 : _6504;
    assign _6445 = _1424 ? t0_isr : _632;
    assign _6440 = _1551 == _497;
    assign _6441 = _6440 ? _2260 : t0_isr;
    assign _6442 = _1557 ? _6441 : t0_isr;
    assign _6438 = _1252 == _493;
    assign _6443 = _6438 ? _6442 : t0_isr;
    assign _6437 = _1252 == _495;
    assign _6446 = _6437 ? _6445 : _6443;
    assign _6436 = _1252 == _499;
    assign _6507 = _6436 ? _6506 : _6446;
    assign _6508 = _1470 ? _6507 : t0_isr;
    assign _6509 = _1247 ? t0_isr : _6508;
    assign _6510 = _1241 ? t0_isr : _6509;
    assign _6512 = _1235 ? _632 : _6510;
    assign _147 = _6512;
    assign _148 = _147;
    always @(posedge _271) begin
        if (_269)
            t0_isr <= _632;
        else
            t0_isr <= _148;
    end
    assign _6564 = { _632,
                     t0_isr };
    assign _6562 = _6557[0:0];
    assign _6568 = _6562 ? _6567 : _6564;
    assign _6561 = _6557[1:1];
    assign _6572 = _6561 ? _6571 : _6568;
    assign _6560 = _6557[2:2];
    assign _6576 = _6560 ? _6575 : _6572;
    assign _6559 = _6557[3:3];
    assign _6580 = _6559 ? _6579 : _6576;
    assign _6536 = _6534[4:0];
    assign _6533 = { gnd,
                     _1460 };
    assign _6532 = { gnd,
                     t0_isr_count };
    assign _6534 = _6532 + _6533;
    assign _6535 = _2169 < _6534;
    assign _6538 = _6535 ? _1621 : _6536;
    assign _6518 = _482[4:0];
    assign _6515 = _460 == _5836;
    assign _6513 = _454 & _458;
    assign _6516 = _6513 & _6515;
    assign _6517 = _6516 & _1214;
    assign _6519 = _6517 ? _6518 : cfg_t0_threshold;
    assign _149 = _6519;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_threshold <= _698;
        else
            cfg_t0_threshold <= _149;
    end
    assign _1463 = { gnd,
                     cfg_t0_threshold };
    assign _1458 = { gnd,
                     _1455 };
    assign _1455 = _250[3:0];
    assign _1457 = _1455 == _1156;
    assign _1460 = _1457 ? _1621 : _1458;
    assign _1461 = { gnd,
                     _1460 };
    assign _1454 = { gnd,
                     t0_isr_count };
    assign _1462 = _1454 + _1461;
    assign _1464 = _1462 < _1463;
    assign _1465 = ~ _1464;
    assign _1449 = cfg_t0_shift[3:3];
    assign _1448 = _1252 == _499;
    assign _1450 = _1448 & _1449;
    assign _1466 = _1450 & _1465;
    assign _6540 = _1466 ? _1855 : _6538;
    assign _1424 = _250[8:8];
    assign _6529 = _1424 ? t0_isr_count : _1855;
    assign _6523 = _1551 == _497;
    assign _6525 = _6523 ? _1855 : t0_isr_count;
    assign _6526 = _1557 ? _6525 : t0_isr_count;
    assign _6522 = _1252 == _493;
    assign _6527 = _6522 ? _6526 : t0_isr_count;
    assign _6521 = _1252 == _495;
    assign _6530 = _6521 ? _6529 : _6527;
    assign _6520 = _1252 == _499;
    assign _6541 = _6520 ? _6540 : _6530;
    assign _6542 = _1470 ? _6541 : t0_isr_count;
    assign _6543 = _1247 ? t0_isr_count : _6542;
    assign _6544 = _1241 ? t0_isr_count : _6543;
    assign _6546 = _1235 ? _1855 : _6544;
    assign _150 = _6546;
    assign _151 = _150;
    always @(posedge _271) begin
        if (_269)
            t0_isr_count <= _1855;
        else
            t0_isr_count <= _151;
    end
    assign _6557 = _1621 - t0_isr_count;
    assign _6558 = _6557[4:4];
    assign _6584 = _6558 ? _6583 : _6580;
    assign _6585 = _6584[15:0];
    assign _6552 = _482[5:0];
    assign _6549 = _460 == _5864;
    assign _6547 = _454 & _458;
    assign _6550 = _6547 & _6549;
    assign _6551 = _6550 & _1214;
    assign _6553 = _6551 ? _6552 : cfg_t0_shift;
    assign _152 = _6553;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_shift <= _1131;
        else
            cfg_t0_shift <= _152;
    end
    assign _1589 = cfg_t0_shift[1:1];
    assign _6613 = _1589 ? _6612 : _6585;
    assign _6555 = _1252 == _499;
    assign _6672 = _6555 ? _6671 : _6613;
    assign _153 = _6672;
    always @(posedge _271) begin
        if (_269)
            t0_rx_mem_0 <= _632;
        else
            if (_734)
                t0_rx_mem_0 <= _153;
    end
    assign _7324 = t0_rx_rd + _354;
    assign _7321 = ~ _7302;
    assign _7318 = _2124 == _8593;
    assign _7319 = _260 & _7318;
    assign _7314 = ~ _6897;
    assign _7310 = _2124 == _8593;
    assign _7308 = _1067 == _357;
    assign _7311 = _7308 & _7310;
    assign _7312 = ~ _7311;
    assign _6683 = t0_rx_level == _503;
    assign _6684 = ~ _6683;
    assign _6680 = cfg_pair == _1196;
    assign _6677 = _637 == _6089;
    assign _6673 = _636[7:7];
    assign _6674 = ~ _6673;
    assign _6675 = _1202 & _6674;
    assign _6678 = _6675 & _6677;
    assign _6681 = _6678 & _6680;
    assign _6685 = _6681 & _6684;
    assign _154 = _6685;
    assign _7313 = _154 & _7312;
    assign _7315 = _7313 & _7314;
    assign _6911 = ~ _2982;
    assign _7291 = ~ _2982;
    assign _7288 = _2947 == _495;
    assign _7264 = t1_delay_left - _8518;
    assign _7258 = _7256[3:2];
    assign _7259 = { _8593,
                     _7258 };
    assign _7253 = _2940[0:0];
    assign _7256 = _7253 ? _8510 : _8509;
    assign _6691 = _482[5:0];
    assign _6688 = _460 == _4436;
    assign _6686 = _454 & _458;
    assign _6689 = _6686 & _6688;
    assign _6690 = _6689 & _2113;
    assign _6692 = _6690 ? _6691 : cfg_t1_sideset;
    assign _155 = _6692;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_sideset <= _1131;
        else
            cfg_t1_sideset <= _155;
    end
    assign _2940 = cfg_t1_sideset[5:4];
    assign _7252 = _2940[1:1];
    assign _7260 = _7252 ? _7259 : _7256;
    assign _3529 = _196[12:9];
    assign _7261 = _3529 & _7260;
    assign _3022 = _3021 & _947;
    assign _6419 = t1_rx_level == _503;
    assign _6420 = ~ _6419;
    assign _6415 = _2124 == _354;
    assign _6416 = _260 & _6415;
    assign _6410 = _2124 == _354;
    assign _6408 = _1067 == _357;
    assign _6411 = _6408 & _6410;
    assign _6412 = ~ _6411;
    assign _6703 = t1_rx_level == _503;
    assign _6704 = ~ _6703;
    assign _6700 = cfg_pair == _1196;
    assign _637 = _636[6:0];
    assign _6697 = _637 == _5153;
    assign _6693 = _636[7:7];
    assign _6694 = ~ _6693;
    assign _1201 = host_bit_count == _5264;
    assign _1202 = _448 & _1201;
    assign _6695 = _1202 & _6694;
    assign _6698 = _6695 & _6697;
    assign _6701 = _6698 & _6700;
    assign _6705 = _6701 & _6704;
    assign _156 = _6705;
    assign _6413 = _156 & _6412;
    assign _6417 = _6413 | _6416;
    assign _6421 = _6417 & _6420;
    assign _6719 = { _8593,
                     _6421 };
    assign _948 = ~ _947;
    assign _6713 = _3025 & _3021;
    assign _6711 = ~ _947;
    assign _6709 = ~ _2979;
    assign _6707 = _2947 == _495;
    assign _6708 = _2946 & _6707;
    assign _6710 = _6708 & _6709;
    assign _6712 = _6710 & _6711;
    assign _6714 = _6712 | _6713;
    assign _157 = _6714;
    assign _949 = _157 & _948;
    assign _6716 = { _8593,
                     _949 };
    assign _6717 = t1_rx_level + _6716;
    assign _6720 = _6717 - _6719;
    assign _158 = _6720;
    always @(posedge _271) begin
        if (_269)
            t1_rx_level <= _503;
        else
            t1_rx_level <= _158;
    end
    assign _947 = t1_rx_level == _495;
    assign _2987 = ~ _2979;
    assign _2986 = _2947 == _495;
    assign _2988 = _2986 & _2987;
    assign _2989 = _2988 & _947;
    assign _2978 = _2947 == _495;
    assign _2980 = _2978 & _2979;
    assign _2983 = _2980 & _2982;
    assign _2975 = ~ _2974;
    assign _2962 = ~ _2961;
    assign _6012 = _460[5:0];
    assign _6011 = cfg_load[1:0];
    assign _6013 = { _6011,
                     _6012 };
    assign _7236 = _196[5:0];
    assign _6726 = _482[7:0];
    assign _6723 = _460 == _4443;
    assign _6721 = _454 & _458;
    assign _6724 = _6721 & _6723;
    assign _6725 = _6724 & _2113;
    assign _6727 = _6725 ? _6726 : cfg_t1_start;
    assign _159 = _6727;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_start <= _286;
        else
            cfg_t1_start <= _159;
    end
    assign _6741 = cfg_t1_start[7:6];
    assign _6735 = _196[1:0];
    assign _6734 = _3050 == _1477;
    assign _6736 = _6734 ? _6735 : t1_page;
    assign _6732 = _2947 == _491;
    assign _6737 = _6732 ? _6736 : t1_page;
    assign _6738 = _3025 ? _6737 : t1_page;
    assign _6739 = _2934 ? t1_page : _6738;
    assign _6740 = _2928 ? t1_page : _6739;
    assign _6742 = _2922 ? _6741 : _6740;
    assign _160 = _6742;
    assign _161 = _160;
    always @(posedge _271) begin
        if (_269)
            t1_page <= _8593;
        else
            t1_page <= _161;
    end
    assign _7237 = { t1_page,
                     _7236 };
    assign _6748 = _482[7:0];
    assign _6745 = _460 == _4571;
    assign _6743 = _454 & _458;
    assign _6746 = _6743 & _6745;
    assign _6747 = _6746 & _2113;
    assign _6749 = _6747 ? _6748 : cfg_t1_timeout_vector;
    assign _162 = _6749;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_timeout_vector <= _286;
        else
            cfg_t1_timeout_vector <= _162;
    end
    assign _7235 = _2947 == _503;
    assign _7238 = _7235 ? _7237 : cfg_t1_timeout_vector;
    assign _7233 = t1_pc + _517;
    assign _6758 = _2971 - _1501;
    assign _6759 = _6756 ? _6758 : t1_wait_count;
    assign _6760 = _2934 ? t1_wait_count : _6759;
    assign _6761 = _2928 ? t1_wait_count : _6760;
    assign _6763 = _2922 ? _632 : _6761;
    assign _163 = _6763;
    assign _164 = _163;
    always @(posedge _271) begin
        if (_269)
            t1_wait_count <= _632;
        else
            t1_wait_count <= _164;
    end
    assign _6766 = _460 == _4592;
    assign _6764 = _454 & _458;
    assign _6767 = _6764 & _6766;
    assign _6768 = _6767 & _2113;
    assign _6769 = _6768 ? _482 : cfg_t1_timeout;
    assign _165 = _6769;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_timeout <= _632;
        else
            cfg_t1_timeout <= _165;
    end
    assign _6755 = ~ _2973;
    assign _6752 = ~ _2961;
    assign _6751 = _2947 == _501;
    assign _6753 = _6751 & _6752;
    assign _6754 = _6753 & _2964;
    assign _6756 = _6754 & _6755;
    assign _6771 = _6756 ? _1514 : t1_waiting;
    assign _6773 = _3025 ? _1196 : _6771;
    assign _6774 = _2934 ? t1_waiting : _6773;
    assign _6775 = _2928 ? t1_waiting : _6774;
    assign _6777 = _2922 ? _1196 : _6775;
    assign _166 = _6777;
    assign _167 = _166;
    always @(posedge _271) begin
        if (_269)
            t1_waiting <= _1196;
        else
            t1_waiting <= _167;
    end
    assign _2971 = t1_waiting ? t1_wait_count : cfg_t1_timeout;
    assign _2973 = _2971 == _632;
    assign _2964 = _196[4:4];
    assign _2974 = _2964 & _2973;
    assign _2960 = _196[8:8];
    assign _2958 = _1395[7:7];
    assign _2957 = _1395[6:6];
    assign _2956 = _1395[5:5];
    assign _2955 = _1395[4:4];
    assign _2954 = _1395[3:3];
    assign _2953 = _1395[2:2];
    assign _2952 = _1395[1:1];
    assign _2951 = _1395[0:0];
    assign _2950 = _196[7:5];
    always @* begin
        case (_2950)
        0:
            _2959 <= _2951;
        1:
            _2959 <= _2952;
        2:
            _2959 <= _2953;
        3:
            _2959 <= _2954;
        4:
            _2959 <= _2955;
        5:
            _2959 <= _2956;
        6:
            _2959 <= _2957;
        default:
            _2959 <= _2958;
        endcase
    end
    assign _2961 = _2959 == _2960;
    assign _7228 = ~ _2961;
    assign _7227 = _2947 == _501;
    assign _7229 = _7227 & _7228;
    assign _7230 = _7229 & _2974;
    assign _7223 = t1_isr_count < cfg_t1_threshold;
    assign _7222 = t1_osr_count < cfg_t1_threshold;
    assign _7220 = t1_x == t1_y;
    assign _7221 = ~ _7220;
    assign _7217 = t1_y == _632;
    assign _7218 = ~ _7217;
    assign _7219 = ~ _7218;
    assign _7202 = t1_x - _1501;
    assign _7200 = _7166 == _499;
    assign _7203 = _7200 ? _7202 : t1_x;
    assign _7196 = _7161 == _354;
    assign _7197 = _7196 ? _3396 : t1_x;
    assign _7191 = _3036 == _503;
    assign _7192 = _7191 ? _3214 : t1_x;
    assign _7193 = _3042 ? _7192 : t1_x;
    assign _7187 = _3050 == _354;
    assign _7188 = _7187 ? _3063 : t1_x;
    assign _7147 = ~ _7143;
    assign _7146 = _7141 | _7143;
    assign _7145 = _7141 & _7143;
    assign _7142 = _196[4:4];
    assign _7143 = _7142 ? t1_y : t1_x;
    assign _7170 = t1_y - _1501;
    assign _7168 = _7166 == _495;
    assign _7171 = _7168 ? _7170 : t1_y;
    assign _7161 = _196[8:7];
    assign _7163 = _7161 == _357;
    assign _7164 = _7163 ? _3396 : t1_y;
    assign _3206 = cfg_t1_shift[4:4];
    assign _3207 = { _3206,
                     _3206 };
    assign _3208 = { _3207,
                     _3207 };
    assign _3209 = { _3208,
                     _3208 };
    assign _3210 = { _3209,
                     _3209 };
    assign _3211 = { _3210,
                     _3210 };
    assign _6780 = _460 == _4606;
    assign _6778 = _454 & _458;
    assign _6781 = _6778 & _6780;
    assign _6782 = _6781 & _2113;
    assign _6783 = _6782 ? _482 : cfg_t1_crc_init_lo;
    assign _168 = _6783;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_crc_init_lo <= _632;
        else
            cfg_t1_crc_init_lo <= _168;
    end
    assign _6786 = _460 == _4612;
    assign _6784 = _454 & _458;
    assign _6787 = _6784 & _6786;
    assign _6788 = _6787 & _2113;
    assign _6789 = _6788 ? _482 : cfg_t1_crc_init_hi;
    assign _169 = _6789;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_crc_init_hi <= _632;
        else
            cfg_t1_crc_init_hi <= _169;
    end
    assign _6873 = { cfg_t1_crc_init_hi,
                     cfg_t1_crc_init_lo };
    assign _6870 = t1_crc[31:16];
    assign _6871 = { _632,
                     _6870 };
    assign _6872 = _6810 ? _6871 : _6867;
    assign _6874 = _6808 ? _6873 : _6872;
    assign _6875 = _3042 ? _6874 : _6867;
    assign _6868 = _2947 == _493;
    assign _6876 = _6868 ? _6875 : _6867;
    assign _6856 = _6836[15:15];
    assign _6855 = _6836[14:14];
    assign _6854 = _6836[13:13];
    assign _6853 = _6836[12:12];
    assign _6852 = _6836[11:11];
    assign _6851 = _6836[10:10];
    assign _6850 = _6836[9:9];
    assign _6849 = _6836[8:8];
    assign _6848 = _6836[7:7];
    assign _6847 = _6836[6:6];
    assign _6846 = _6836[5:5];
    assign _6845 = _6836[4:4];
    assign _6844 = _6836[3:3];
    assign _6843 = _6836[2:2];
    assign _6842 = _6836[1:1];
    assign _6841 = _6836[0:0];
    assign _6839 = _3015 - _1777;
    assign _6840 = _6839[3:0];
    always @* begin
        case (_6840)
        0:
            _6857 <= _6841;
        1:
            _6857 <= _6842;
        2:
            _6857 <= _6843;
        3:
            _6857 <= _6844;
        4:
            _6857 <= _6845;
        5:
            _6857 <= _6846;
        6:
            _6857 <= _6847;
        7:
            _6857 <= _6848;
        8:
            _6857 <= _6849;
        9:
            _6857 <= _6850;
        10:
            _6857 <= _6851;
        11:
            _6857 <= _6852;
        12:
            _6857 <= _6853;
        13:
            _6857 <= _6854;
        14:
            _6857 <= _6855;
        default:
            _6857 <= _6856;
        endcase
    end
    assign _6835 = _6302 & _3364;
    assign _3392 = _3390[31:16];
    assign _3393 = { _632,
                     _3392 };
    assign _3388 = _3386[31:8];
    assign _3389 = { _286,
                     _3388 };
    assign _3384 = _3382[31:4];
    assign _3385 = { _1156,
                     _3384 };
    assign _3380 = _3378[31:2];
    assign _3381 = { _8593,
                     _3380 };
    assign _3376 = _3374[31:1];
    assign _3377 = { _1196,
                     _3376 };
    assign _3374 = { _632,
                     t1_osr };
    assign _3372 = _3367[0:0];
    assign _3378 = _3372 ? _3377 : _3374;
    assign _3371 = _3367[1:1];
    assign _3382 = _3371 ? _3381 : _3378;
    assign _3370 = _3367[2:2];
    assign _3386 = _3370 ? _3385 : _3382;
    assign _3369 = _3367[3:3];
    assign _3390 = _3369 ? _3389 : _3386;
    assign _3367 = _1621 - _3015;
    assign _3368 = _3367[4:4];
    assign _3394 = _3368 ? _3393 : _3390;
    assign _3395 = _3394[15:0];
    assign _3365 = t1_osr & _3364;
    assign _3396 = _3338 ? _3395 : _3365;
    assign _6836 = _6822 ? _6835 : _3396;
    assign _6837 = _6836[0:0];
    assign _6834 = _6822 ? _6107 : _3338;
    assign _6858 = _6834 ? _6857 : _6837;
    assign _6833 = t1_crc[0:0];
    assign _6859 = _6833 ^ _6858;
    assign _6860 = { _6859,
                     _6859 };
    assign _6861 = { _6860,
                     _6860 };
    assign _6862 = { _6861,
                     _6861 };
    assign _6863 = { _6862,
                     _6862 };
    assign _6864 = { _6863,
                     _6863 };
    assign _6792 = _460 == _4618;
    assign _6790 = _454 & _458;
    assign _6793 = _6790 & _6792;
    assign _6794 = _6793 & _2113;
    assign _6795 = _6794 ? _482 : cfg_t1_crc_poly_lo;
    assign _170 = _6795;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_crc_poly_lo <= _632;
        else
            cfg_t1_crc_poly_lo <= _170;
    end
    assign _6798 = _460 == _4624;
    assign _6796 = _454 & _458;
    assign _6799 = _6796 & _6798;
    assign _6800 = _6799 & _2113;
    assign _6801 = _6800 ? _482 : cfg_t1_crc_poly_hi;
    assign _171 = _6801;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_crc_poly_hi <= _632;
        else
            cfg_t1_crc_poly_hi <= _171;
    end
    assign _6832 = { cfg_t1_crc_poly_hi,
                     cfg_t1_crc_poly_lo };
    assign _6865 = _6832 & _6864;
    assign _6830 = t1_crc[31:1];
    assign _6831 = { _1196,
                     _6830 };
    assign _6866 = _6831 ^ _6865;
    assign _6826 = _2947 == _499;
    assign _6824 = _2947 == _497;
    assign _6822 = cfg_t1_shift[5:5];
    assign _6827 = _6822 ? _6826 : _6824;
    assign _6810 = _3039 == _491;
    assign _6811 = _6810 ? gnd : t1_crc_run;
    assign _6808 = _3036 == _491;
    assign _6813 = _6808 ? _1514 : _6811;
    assign _6814 = _3042 ? _6813 : t1_crc_run;
    assign _6806 = _2947 == _493;
    assign _6815 = _6806 ? _6814 : t1_crc_run;
    assign _6816 = _3025 ? _6815 : t1_crc_run;
    assign _6817 = _2934 ? t1_crc_run : _6816;
    assign _6818 = _2928 ? t1_crc_run : _6817;
    assign _6820 = _2922 ? _1514 : _6818;
    assign _172 = _6820;
    assign _173 = _172;
    always @(posedge _271) begin
        if (_269)
            t1_crc_run <= _1196;
        else
            t1_crc_run <= _173;
    end
    assign _6821 = _3025 & t1_crc_run;
    assign _6828 = _6821 & _6827;
    assign _6867 = _6828 ? _6866 : t1_crc;
    assign _6877 = _3025 ? _6876 : _6867;
    assign _6878 = _2934 ? t1_crc : _6877;
    assign _6879 = _2928 ? t1_crc : _6878;
    assign _6880 = _2922 ? _6873 : _6879;
    assign _174 = _6880;
    assign _175 = _174;
    always @(posedge _271) begin
        if (_269)
            t1_crc <= _1581;
        else
            t1_crc <= _175;
    end
    assign _3212 = t1_crc ^ _3211;
    assign _3213 = _3212[15:0];
    assign _7049 = _7048[15:0];
    assign _7051 = { _7049,
                     _632 };
    assign _7045 = _7044[23:0];
    assign _7047 = { _7045,
                     _286 };
    assign _7041 = _7040[27:0];
    assign _7043 = { _7041,
                     _1156 };
    assign _7037 = _7036[29:0];
    assign _7039 = { _7037,
                     _8593 };
    assign _7033 = _7032[30:0];
    assign _7035 = { _7033,
                     _1196 };
    assign _7032 = { _632,
                     t1_osr };
    assign _7030 = _3015[0:0];
    assign _7036 = _7030 ? _7035 : _7032;
    assign _7029 = _3015[1:1];
    assign _7040 = _7029 ? _7039 : _7036;
    assign _7028 = _3015[2:2];
    assign _7044 = _7028 ? _7043 : _7040;
    assign _7027 = _3015[3:3];
    assign _7048 = _7027 ? _7047 : _7044;
    assign _7026 = _3015[4:4];
    assign _7052 = _7026 ? _7051 : _7048;
    assign _7053 = _7052[15:0];
    assign _7022 = _7020[31:16];
    assign _7023 = { _632,
                     _7022 };
    assign _7018 = _7016[31:8];
    assign _7019 = { _286,
                     _7018 };
    assign _7014 = _7012[31:4];
    assign _7015 = { _1156,
                     _7014 };
    assign _7010 = _7008[31:2];
    assign _7011 = { _8593,
                     _7010 };
    assign _7006 = _7004[31:1];
    assign _7007 = { _1196,
                     _7006 };
    assign _7004 = { _632,
                     t1_osr };
    assign _7002 = _3015[0:0];
    assign _7008 = _7002 ? _7007 : _7004;
    assign _7001 = _3015[1:1];
    assign _7012 = _7001 ? _7011 : _7008;
    assign _7000 = _3015[2:2];
    assign _7016 = _7000 ? _7015 : _7012;
    assign _6999 = _3015[3:3];
    assign _7020 = _6999 ? _7019 : _7016;
    assign _6998 = _3015[4:4];
    assign _7024 = _6998 ? _7023 : _7020;
    assign _7025 = _7024[15:0];
    assign _3338 = cfg_t1_shift[0:0];
    assign _7054 = _3338 ? _7053 : _7025;
    assign _7055 = _6953 ? _6987 : _7054;
    assign _6996 = _2979 ? _6987 : _6988;
    assign _6992 = _3036 == _495;
    assign _6993 = _6992 ? _3214 : _6988;
    assign _6994 = _3042 ? _6993 : _6988;
    assign _6991 = _2947 == _493;
    assign _6995 = _6991 ? _6994 : _6988;
    assign _6990 = _2947 == _495;
    assign _6997 = _6990 ? _6996 : _6995;
    assign _6989 = _2947 == _497;
    assign _7056 = _6989 ? _7055 : _6997;
    assign _6984 = t1_tx_wr == _1477;
    assign _6985 = _6904 & _6984;
    always @(posedge _271) begin
        if (_269)
            t1_tx_mem_3 <= _632;
        else
            if (_6985)
                t1_tx_mem_3 <= _6962;
    end
    assign _6978 = t1_tx_wr == _357;
    assign _6979 = _6904 & _6978;
    always @(posedge _271) begin
        if (_269)
            t1_tx_mem_2 <= _632;
        else
            if (_6979)
                t1_tx_mem_2 <= _6962;
    end
    assign _6972 = t1_tx_wr == _354;
    assign _6973 = _6904 & _6972;
    always @(posedge _271) begin
        if (_269)
            t1_tx_mem_1 <= _632;
        else
            if (_6973)
                t1_tx_mem_1 <= _6962;
    end
    assign _6909 = t1_tx_wr + _354;
    assign _6910 = _6904 ? _6909 : t1_tx_wr;
    assign _176 = _6910;
    always @(posedge _271) begin
        if (_269)
            t1_tx_wr <= _8593;
        else
            t1_tx_wr <= _176;
    end
    assign _6966 = t1_tx_wr == _8593;
    assign _6967 = _6904 & _6966;
    assign _177 = _754;
    assign _6961 = _6883 ? _210 : _482;
    assign _6962 = _203 ? _177 : _6961;
    always @(posedge _271) begin
        if (_269)
            t1_tx_mem_0 <= _632;
        else
            if (_6967)
                t1_tx_mem_0 <= _6962;
    end
    assign _6917 = t1_tx_rd + _354;
    assign _6918 = _6912 ? _6917 : t1_tx_rd;
    assign _178 = _6918;
    always @(posedge _271) begin
        if (_269)
            t1_tx_rd <= _8593;
        else
            t1_tx_rd <= _178;
    end
    always @* begin
        case (t1_tx_rd)
        0:
            _6987 <= t1_tx_mem_0;
        1:
            _6987 <= t1_tx_mem_1;
        2:
            _6987 <= t1_tx_mem_2;
        default:
            _6987 <= t1_tx_mem_3;
        endcase
    end
    assign _2982 = t1_tx_level == _503;
    assign _6920 = ~ _2982;
    assign _6947 = _6945[4:0];
    assign _6944 = { gnd,
                     _3015 };
    assign _6943 = { gnd,
                     t1_osr_count };
    assign _6945 = _6943 + _6944;
    assign _6946 = _2169 < _6945;
    assign _6949 = _6946 ? _1621 : _6947;
    assign _6950 = _6949 < cfg_t1_threshold;
    assign _6951 = ~ _6950;
    assign _6939 = _2947 == _497;
    assign _6940 = _3025 & _6939;
    assign _6941 = _6940 & _2993;
    assign _6952 = _6941 & _6951;
    assign _6953 = _6952 & _6920;
    assign _6955 = _6953 ? _1855 : _6949;
    assign _6936 = _2979 ? _1855 : _6923;
    assign _6930 = _3036 == _495;
    assign _6932 = _6930 ? _1855 : _6923;
    assign _6933 = _3042 ? _6932 : _6923;
    assign _6928 = _2947 == _493;
    assign _6934 = _6928 ? _6933 : _6923;
    assign _6927 = _2947 == _495;
    assign _6937 = _6927 ? _6936 : _6934;
    assign _6925 = _2947 == _497;
    assign _6956 = _6925 ? _6955 : _6937;
    assign _6923 = _6921 ? _1855 : t1_osr_count;
    assign _6957 = _3025 ? _6956 : _6923;
    assign _6958 = _2934 ? t1_osr_count : _6957;
    assign _6959 = _2928 ? t1_osr_count : _6958;
    assign _6960 = _2922 ? cfg_t1_threshold : _6959;
    assign _179 = _6960;
    assign _180 = _179;
    always @(posedge _271) begin
        if (_269)
            t1_osr_count <= _1855;
        else
            t1_osr_count <= _180;
    end
    assign _2998 = t1_osr_count < cfg_t1_threshold;
    assign _2999 = ~ _2998;
    assign _2993 = cfg_t1_shift[2:2];
    assign _2992 = _2947 == _497;
    assign _2994 = _2992 & _2993;
    assign _3000 = _2994 & _2999;
    assign _6919 = _2946 & _3000;
    assign _6921 = _6919 & _6920;
    assign _6988 = _6921 ? _6987 : t1_osr;
    assign _7057 = _3025 ? _7056 : _6988;
    assign _7058 = _2934 ? t1_osr : _7057;
    assign _7059 = _2928 ? t1_osr : _7058;
    assign _7061 = _2922 ? _632 : _7059;
    assign _181 = _7061;
    assign _182 = _181;
    always @(posedge _271) begin
        if (_269)
            t1_osr <= _632;
        else
            t1_osr <= _182;
    end
    assign _3359 = _3358[15:0];
    assign _3361 = { _3359,
                     _632 };
    assign _3355 = _3354[23:0];
    assign _3357 = { _3355,
                     _286 };
    assign _3351 = _3350[27:0];
    assign _3353 = { _3351,
                     _1156 };
    assign _3347 = _3346[29:0];
    assign _3349 = { _3347,
                     _8593 };
    assign _3343 = _3015[0:0];
    assign _3346 = _3343 ? _5097 : _5096;
    assign _3342 = _3015[1:1];
    assign _3350 = _3342 ? _3349 : _3346;
    assign _3341 = _3015[2:2];
    assign _3354 = _3341 ? _3353 : _3350;
    assign _3340 = _3015[3:3];
    assign _3358 = _3340 ? _3357 : _3354;
    assign _3339 = _3015[4:4];
    assign _3362 = _3339 ? _3361 : _3358;
    assign _3363 = _3362[15:0];
    assign _3364 = ~ _3363;
    assign _6353 = _6302 & _3364;
    assign _6348 = _6347[15:0];
    assign _6350 = { _6348,
                     _632 };
    assign _6344 = _6343[23:0];
    assign _6346 = { _6344,
                     _286 };
    assign _6340 = _6339[27:0];
    assign _6342 = { _6340,
                     _1156 };
    assign _6336 = _6335[29:0];
    assign _6338 = { _6336,
                     _8593 };
    assign _6332 = _6331[30:0];
    assign _6334 = { _6332,
                     _1196 };
    assign _6331 = { _632,
                     t1_isr };
    assign _6329 = _3015[0:0];
    assign _6335 = _6329 ? _6334 : _6331;
    assign _6328 = _3015[1:1];
    assign _6339 = _6328 ? _6338 : _6335;
    assign _6327 = _3015[2:2];
    assign _6343 = _6327 ? _6342 : _6339;
    assign _6326 = _3015[3:3];
    assign _6347 = _6326 ? _6346 : _6343;
    assign _6325 = _3015[4:4];
    assign _6351 = _6325 ? _6350 : _6347;
    assign _6352 = _6351[15:0];
    assign _6354 = _6352 | _6353;
    assign _6321 = _6319[31:16];
    assign _6322 = { _632,
                     _6321 };
    assign _6317 = _6315[31:8];
    assign _6318 = { _286,
                     _6317 };
    assign _6313 = _6311[31:4];
    assign _6314 = { _1156,
                     _6313 };
    assign _6309 = _6307[31:2];
    assign _6310 = { _8593,
                     _6309 };
    assign _6305 = _6303[31:1];
    assign _6306 = { _1196,
                     _6305 };
    assign _6297 = _1855 < _3015;
    assign _6294 = _1395[7:7];
    assign _6293 = _1395[6:6];
    assign _6292 = _1395[5:5];
    assign _6291 = _1395[4:4];
    assign _6290 = _1395[3:3];
    assign _6289 = _1395[2:2];
    assign _6288 = _1395[1:1];
    assign _6287 = _1395[0:0];
    always @* begin
        case (cfg_t1_in_base)
        0:
            _6295 <= _6287;
        1:
            _6295 <= _6288;
        2:
            _6295 <= _6289;
        3:
            _6295 <= _6290;
        4:
            _6295 <= _6291;
        5:
            _6295 <= _6292;
        6:
            _6295 <= _6293;
        default:
            _6295 <= _6294;
        endcase
    end
    assign _6298 = _6295 & _6297;
    assign _6285 = _1777 < _3015;
    assign _6282 = _1395[7:7];
    assign _6281 = _1395[6:6];
    assign _6280 = _1395[5:5];
    assign _6279 = _1395[4:4];
    assign _6278 = _1395[3:3];
    assign _6277 = _1395[2:2];
    assign _6276 = _1395[1:1];
    assign _6275 = _1395[0:0];
    assign _6274 = cfg_t1_in_base + _501;
    always @* begin
        case (_6274)
        0:
            _6283 <= _6275;
        1:
            _6283 <= _6276;
        2:
            _6283 <= _6277;
        3:
            _6283 <= _6278;
        4:
            _6283 <= _6279;
        5:
            _6283 <= _6280;
        6:
            _6283 <= _6281;
        default:
            _6283 <= _6282;
        endcase
    end
    assign _6286 = _6283 & _6285;
    assign _6271 = _5334 < _3015;
    assign _6268 = _1395[7:7];
    assign _6267 = _1395[6:6];
    assign _6266 = _1395[5:5];
    assign _6265 = _1395[4:4];
    assign _6264 = _1395[3:3];
    assign _6263 = _1395[2:2];
    assign _6262 = _1395[1:1];
    assign _6261 = _1395[0:0];
    assign _6260 = cfg_t1_in_base + _499;
    always @* begin
        case (_6260)
        0:
            _6269 <= _6261;
        1:
            _6269 <= _6262;
        2:
            _6269 <= _6263;
        3:
            _6269 <= _6264;
        4:
            _6269 <= _6265;
        5:
            _6269 <= _6266;
        6:
            _6269 <= _6267;
        default:
            _6269 <= _6268;
        endcase
    end
    assign _6272 = _6269 & _6271;
    assign _6257 = _5320 < _3015;
    assign _6254 = _1395[7:7];
    assign _6253 = _1395[6:6];
    assign _6252 = _1395[5:5];
    assign _6251 = _1395[4:4];
    assign _6250 = _1395[3:3];
    assign _6249 = _1395[2:2];
    assign _6248 = _1395[1:1];
    assign _6247 = _1395[0:0];
    assign _6246 = cfg_t1_in_base + _497;
    always @* begin
        case (_6246)
        0:
            _6255 <= _6247;
        1:
            _6255 <= _6248;
        2:
            _6255 <= _6249;
        3:
            _6255 <= _6250;
        4:
            _6255 <= _6251;
        5:
            _6255 <= _6252;
        6:
            _6255 <= _6253;
        default:
            _6255 <= _6254;
        endcase
    end
    assign _6258 = _6255 & _6257;
    assign _6243 = _5306 < _3015;
    assign _6240 = _1395[7:7];
    assign _6239 = _1395[6:6];
    assign _6238 = _1395[5:5];
    assign _6237 = _1395[4:4];
    assign _6236 = _1395[3:3];
    assign _6235 = _1395[2:2];
    assign _6234 = _1395[1:1];
    assign _6233 = _1395[0:0];
    assign _6232 = cfg_t1_in_base + _495;
    always @* begin
        case (_6232)
        0:
            _6241 <= _6233;
        1:
            _6241 <= _6234;
        2:
            _6241 <= _6235;
        3:
            _6241 <= _6236;
        4:
            _6241 <= _6237;
        5:
            _6241 <= _6238;
        6:
            _6241 <= _6239;
        default:
            _6241 <= _6240;
        endcase
    end
    assign _6244 = _6241 & _6243;
    assign _6229 = _5292 < _3015;
    assign _6226 = _1395[7:7];
    assign _6225 = _1395[6:6];
    assign _6224 = _1395[5:5];
    assign _6223 = _1395[4:4];
    assign _6222 = _1395[3:3];
    assign _6221 = _1395[2:2];
    assign _6220 = _1395[1:1];
    assign _6219 = _1395[0:0];
    assign _6218 = cfg_t1_in_base + _493;
    always @* begin
        case (_6218)
        0:
            _6227 <= _6219;
        1:
            _6227 <= _6220;
        2:
            _6227 <= _6221;
        3:
            _6227 <= _6222;
        4:
            _6227 <= _6223;
        5:
            _6227 <= _6224;
        6:
            _6227 <= _6225;
        default:
            _6227 <= _6226;
        endcase
    end
    assign _6230 = _6227 & _6229;
    assign _6215 = _5278 < _3015;
    assign _6212 = _1395[7:7];
    assign _6211 = _1395[6:6];
    assign _6210 = _1395[5:5];
    assign _6209 = _1395[4:4];
    assign _6208 = _1395[3:3];
    assign _6207 = _1395[2:2];
    assign _6206 = _1395[1:1];
    assign _6205 = _1395[0:0];
    assign _6204 = cfg_t1_in_base + _491;
    always @* begin
        case (_6204)
        0:
            _6213 <= _6205;
        1:
            _6213 <= _6206;
        2:
            _6213 <= _6207;
        3:
            _6213 <= _6208;
        4:
            _6213 <= _6209;
        5:
            _6213 <= _6210;
        6:
            _6213 <= _6211;
        default:
            _6213 <= _6212;
        endcase
    end
    assign _6216 = _6213 & _6215;
    assign _6201 = _5264 < _3015;
    assign _6198 = _1395[7:7];
    assign _6197 = _1395[6:6];
    assign _6196 = _1395[5:5];
    assign _6195 = _1395[4:4];
    assign _6194 = _1395[3:3];
    assign _6193 = _1395[2:2];
    assign _6192 = _1395[1:1];
    assign _6191 = _1395[0:0];
    assign _7067 = _482[2:0];
    assign _7063 = 7'b1010100;
    assign _7064 = _460 == _7063;
    assign _7062 = _454 & _458;
    assign _7065 = _7062 & _7064;
    assign _7066 = _7065 & _2113;
    assign _7068 = _7066 ? _7067 : cfg_t1_in_base;
    assign _183 = _7068;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_in_base <= _503;
        else
            cfg_t1_in_base <= _183;
    end
    assign _6190 = cfg_t1_in_base + _489;
    always @* begin
        case (_6190)
        0:
            _6199 <= _6191;
        1:
            _6199 <= _6192;
        2:
            _6199 <= _6193;
        3:
            _6199 <= _6194;
        4:
            _6199 <= _6195;
        5:
            _6199 <= _6196;
        6:
            _6199 <= _6197;
        default:
            _6199 <= _6198;
        endcase
    end
    assign _6202 = _6199 & _6201;
    assign _6299 = { _6202,
                     _6216,
                     _6230,
                     _6244,
                     _6258,
                     _6272,
                     _6286,
                     _6298 };
    assign _6300 = { _286,
                     _6299 };
    assign _6187 = _196[8:7];
    always @* begin
        case (_6187)
        0:
            _6302 <= _6300;
        1:
            _6302 <= t1_x;
        2:
            _6302 <= t1_y;
        default:
            _6302 <= _632;
        endcase
    end
    assign _6303 = { _6302,
                     t1_isr };
    assign _6186 = _3015[0:0];
    assign _6307 = _6186 ? _6306 : _6303;
    assign _6185 = _3015[1:1];
    assign _6311 = _6185 ? _6310 : _6307;
    assign _6184 = _3015[2:2];
    assign _6315 = _6184 ? _6314 : _6311;
    assign _6183 = _3015[3:3];
    assign _6319 = _6183 ? _6318 : _6315;
    assign _6182 = _3015[4:4];
    assign _6323 = _6182 ? _6322 : _6319;
    assign _6324 = _6323[15:0];
    assign _6107 = cfg_t1_shift[1:1];
    assign _6355 = _6107 ? _6354 : _6324;
    assign _7074 = _482[4:0];
    assign _7070 = 7'b1010101;
    assign _7071 = _460 == _7070;
    assign _7069 = _454 & _458;
    assign _7072 = _7069 & _7071;
    assign _7073 = _7072 & _2113;
    assign _7075 = _7073 ? _7074 : cfg_t1_threshold;
    assign _184 = _7075;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_threshold <= _698;
        else
            cfg_t1_threshold <= _184;
    end
    assign _3018 = { gnd,
                     cfg_t1_threshold };
    assign _3016 = { gnd,
                     _3015 };
    assign _6172 = _6170[4:0];
    assign _3013 = { gnd,
                     _3010 };
    assign _3010 = _196[3:0];
    assign _3012 = _3010 == _1156;
    assign _3015 = _3012 ? _1621 : _3013;
    assign _6169 = { gnd,
                     _3015 };
    assign _6168 = { gnd,
                     t1_isr_count };
    assign _6170 = _6168 + _6169;
    assign _6171 = _2169 < _6170;
    assign _6174 = _6171 ? _1621 : _6172;
    assign _7090 = _3021 ? _1855 : _6174;
    assign _7087 = _2979 ? t1_isr_count : _1855;
    assign _7081 = _3036 == _497;
    assign _7083 = _7081 ? _1855 : t1_isr_count;
    assign _7084 = _3042 ? _7083 : t1_isr_count;
    assign _7079 = _2947 == _493;
    assign _7085 = _7079 ? _7084 : t1_isr_count;
    assign _7078 = _2947 == _495;
    assign _7088 = _7078 ? _7087 : _7085;
    assign _7077 = _2947 == _499;
    assign _7091 = _7077 ? _7090 : _7088;
    assign _7092 = _3025 ? _7091 : t1_isr_count;
    assign _7093 = _2934 ? t1_isr_count : _7092;
    assign _7094 = _2928 ? t1_isr_count : _7093;
    assign _7096 = _2922 ? _1855 : _7094;
    assign _185 = _7096;
    assign _186 = _185;
    always @(posedge _271) begin
        if (_269)
            t1_isr_count <= _1855;
        else
            t1_isr_count <= _186;
    end
    assign _3009 = { gnd,
                     t1_isr_count };
    assign _3017 = _3009 + _3016;
    assign _3019 = _3017 < _3018;
    assign _3020 = ~ _3019;
    assign _7102 = _482[5:0];
    assign _7098 = 7'b1011111;
    assign _7099 = _460 == _7098;
    assign _7097 = _454 & _458;
    assign _7100 = _7097 & _7099;
    assign _7101 = _7100 & _2113;
    assign _7103 = _7101 ? _7102 : cfg_t1_shift;
    assign _187 = _7103;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_shift <= _1131;
        else
            cfg_t1_shift <= _187;
    end
    assign _3004 = cfg_t1_shift[3:3];
    assign _3003 = _2947 == _499;
    assign _3005 = _3003 & _3004;
    assign _3021 = _3005 & _3020;
    assign _7115 = _3021 ? _632 : _6355;
    assign _2979 = _196[8:8];
    assign _7112 = _2979 ? t1_isr : _632;
    assign _7107 = _3036 == _497;
    assign _7108 = _7107 ? _3214 : t1_isr;
    assign _7109 = _3042 ? _7108 : t1_isr;
    assign _7106 = _2947 == _493;
    assign _7110 = _7106 ? _7109 : t1_isr;
    assign _7105 = _2947 == _495;
    assign _7113 = _7105 ? _7112 : _7110;
    assign _7104 = _2947 == _499;
    assign _7116 = _7104 ? _7115 : _7113;
    assign _7117 = _3025 ? _7116 : t1_isr;
    assign _7118 = _2934 ? t1_isr : _7117;
    assign _7119 = _2928 ? t1_isr : _7118;
    assign _7121 = _2922 ? _632 : _7119;
    assign _188 = _7121;
    assign _189 = _188;
    always @(posedge _271) begin
        if (_269)
            t1_isr <= _632;
        else
            t1_isr <= _189;
    end
    assign _3195 = { _286,
                     _1395 };
    always @* begin
        case (_3039)
        0:
            _3214 <= t1_x;
        1:
            _3214 <= t1_y;
        2:
            _3214 <= _3195;
        3:
            _3214 <= t1_isr;
        4:
            _3214 <= t1_osr;
        5:
            _3214 <= _632;
        default:
            _3214 <= _3213;
        endcase
    end
    assign _7157 = _3036 == _501;
    assign _7158 = _7157 ? _3214 : t1_y;
    assign _3039 = _196[5:3];
    assign _3041 = _3039 < _489;
    assign _3036 = _196[8:6];
    assign _3038 = _3036 < _489;
    assign _3042 = _3038 & _3041;
    assign _7159 = _3042 ? _7158 : t1_y;
    assign _3062 = _196[4:0];
    assign _3063 = { _912,
                     _3062 };
    assign _3050 = _196[8:7];
    assign _7153 = _3050 == _357;
    assign _7154 = _7153 ? _3063 : t1_y;
    assign _7149 = _7137 ? _7148 : t1_y;
    assign _7150 = _7136 ? _7149 : t1_y;
    assign _7128 = _2947 == _489;
    assign _7151 = _7128 ? _7150 : t1_y;
    assign _7126 = _2947 == _491;
    assign _7155 = _7126 ? _7154 : _7151;
    assign _7125 = _2947 == _493;
    assign _7160 = _7125 ? _7159 : _7155;
    assign _7124 = _2947 == _497;
    assign _7165 = _7124 ? _7164 : _7160;
    assign _7123 = _2947 == _503;
    assign _7172 = _7123 ? _7171 : _7165;
    assign _7173 = _3025 ? _7172 : t1_y;
    assign _7174 = _2934 ? t1_y : _7173;
    assign _7175 = _2928 ? t1_y : _7174;
    assign _7177 = _2922 ? _632 : _7175;
    assign _190 = _7177;
    assign _191 = _190;
    always @(posedge _271) begin
        if (_269)
            t1_y <= _632;
        else
            t1_y <= _191;
    end
    assign _7141 = _7137 ? t1_y : t1_x;
    assign _7144 = _7141 ^ _7143;
    assign _7139 = _7129 - _501;
    assign _7140 = _7139[1:0];
    always @* begin
        case (_7140)
        0:
            _7148 <= _7144;
        1:
            _7148 <= _7145;
        2:
            _7148 <= _7146;
        default:
            _7148 <= _7147;
        endcase
    end
    assign _7137 = _196[5:5];
    assign _7183 = _7137 ? t1_x : _7148;
    assign _7134 = _495 < _7129;
    assign _7135 = ~ _7134;
    assign _7129 = _196[8:6];
    assign _7131 = _7129 < _501;
    assign _7132 = ~ _7131;
    assign _7136 = _7132 & _7135;
    assign _7184 = _7136 ? _7183 : t1_x;
    assign _7182 = _2947 == _489;
    assign _7185 = _7182 ? _7184 : t1_x;
    assign _7181 = _2947 == _491;
    assign _7189 = _7181 ? _7188 : _7185;
    assign _7180 = _2947 == _493;
    assign _7194 = _7180 ? _7193 : _7189;
    assign _7179 = _2947 == _497;
    assign _7198 = _7179 ? _7197 : _7194;
    assign _7178 = _2947 == _503;
    assign _7204 = _7178 ? _7203 : _7198;
    assign _7205 = _3025 ? _7204 : t1_x;
    assign _7206 = _2934 ? t1_x : _7205;
    assign _7207 = _2928 ? t1_x : _7206;
    assign _7209 = _2922 ? _632 : _7207;
    assign _192 = _7209;
    assign _193 = _192;
    always @(posedge _271) begin
        if (_269)
            t1_x <= _632;
        else
            t1_x <= _193;
    end
    assign _7213 = t1_x == _632;
    assign _7214 = ~ _7213;
    assign _7215 = ~ _7214;
    assign _7166 = _196[8:6];
    always @* begin
        case (_7166)
        0:
            _7224 <= vdd;
        1:
            _7224 <= _7215;
        2:
            _7224 <= _7214;
        3:
            _7224 <= _7219;
        4:
            _7224 <= _7218;
        5:
            _7224 <= _7221;
        6:
            _7224 <= _7222;
        default:
            _7224 <= _7223;
        endcase
    end
    assign _7211 = _2947 == _503;
    assign _7225 = _7211 & _7224;
    assign _7231 = _7225 | _7230;
    assign _7239 = _7231 ? _7238 : _7233;
    always @(posedge _271) begin
        if (_269)
            t1_pc <= _286;
        else
            t1_pc <= _195;
    end
    assign _7240 = _3025 ? _7239 : t1_pc;
    assign _7241 = _2934 ? t1_pc : _7240;
    assign _7242 = _2928 ? t1_pc : _7241;
    assign _7243 = _2922 ? cfg_t1_start : _7242;
    assign _194 = _7243;
    assign _195 = _194;
    assign _7245 = _2916 ? _6013 : _195;
    assign _7244 = ~ _2916;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram1
        ( .A_CLK(_271),
          .A_MEN(vdd),
          .A_WEN(_2916),
          .A_REN(_7244),
          .A_ADDR(_7245),
          .A_DIN(_482),
          .A_DLY(vdd),
          .A_BM(_8501),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_286),
          .A_BIST_DIN(_632),
          .A_BIST_BM(_632),
          .A_DOUT(_7251[15:0]) );
    assign _196 = _7251;
    assign _2947 = _196[15:13];
    assign _2949 = _2947 == _501;
    assign _2963 = _2949 & _2962;
    assign _2976 = _2963 & _2975;
    assign _2984 = _2976 | _2983;
    assign _2990 = _2984 | _2989;
    assign _3001 = _2990 | _3000;
    assign _3023 = _3001 | _3022;
    assign _3024 = ~ _3023;
    assign _3025 = _2946 & _3024;
    assign _7262 = _3025 ? _7261 : t1_delay_left;
    assign _2933 = t1_delay_left == _1156;
    assign _2934 = ~ _2933;
    assign _7265 = _2934 ? _7264 : _7262;
    assign _2928 = ~ _2927;
    assign _7266 = _2928 ? t1_delay_left : _7265;
    assign _2922 = ~ _2921;
    assign _7268 = _2922 ? _1156 : _7266;
    assign _197 = _7268;
    assign _198 = _197;
    always @(posedge _271) begin
        if (_269)
            t1_delay_left <= _1156;
        else
            t1_delay_left <= _198;
    end
    assign _2945 = t1_delay_left == _1156;
    assign _7281 = cfg_t1_clkdiv - _1501;
    assign _7270 = 7'b1011101;
    assign _7271 = _460 == _7270;
    assign _7269 = _454 & _458;
    assign _7272 = _7269 & _7271;
    assign _7273 = _7272 & _2113;
    assign _7274 = _7273 ? _482 : cfg_t1_clkdiv;
    assign _199 = _7274;
    always @(posedge _271) begin
        if (_269)
            cfg_t1_clkdiv <= _632;
        else
            cfg_t1_clkdiv <= _199;
    end
    assign _7279 = cfg_t1_clkdiv == _632;
    assign _7283 = _7279 ? _632 : _7281;
    assign _7277 = t1_div_count - _1501;
    assign _7284 = _2927 ? _7283 : _7277;
    assign _7275 = ~ _2921;
    assign _7286 = _7275 ? _632 : _7284;
    assign _200 = _7286;
    always @(posedge _271) begin
        if (_269)
            t1_div_count <= _632;
        else
            t1_div_count <= _200;
    end
    assign _2927 = t1_div_count == _632;
    assign _2915 = ~ _2913;
    assign _2914 = _1226[1:1];
    assign _2916 = _2914 & _2915;
    always @(posedge _271) begin
        if (_269)
            t1_loaded <= _1196;
        else
            t1_loaded <= _2916;
    end
    assign _2920 = ~ t1_loaded;
    assign _2913 = cfg_ctrl[1:1];
    assign _2921 = _2913 & _2920;
    assign _2943 = _2921 & _2927;
    assign _2946 = _2943 & _2945;
    assign _7289 = _2946 & _7288;
    assign _7290 = _7289 & _2979;
    assign _7292 = _7290 & _7291;
    assign _7293 = _7292 | _6953;
    assign _7294 = _7293 | _6921;
    assign _201 = _7294;
    assign _6912 = _201 & _6911;
    assign _7299 = { _8593,
                     _6912 };
    assign _6903 = ~ _6902;
    assign _6898 = ~ _6897;
    assign _6893 = _2124 == _354;
    assign _6891 = _1067 == _354;
    assign _6894 = _6891 & _6893;
    assign _6895 = ~ _6894;
    assign _2113 = cfg_pair == _1196;
    assign _6886 = 7'b1011000;
    assign _6887 = _460 == _6886;
    assign _6885 = _454 & _458;
    assign _6888 = _6885 & _6887;
    assign _6889 = _6888 & _2113;
    assign _6896 = _6889 & _6895;
    assign _6899 = _6896 & _6898;
    assign _6882 = _2124 == _354;
    assign _6883 = _263 & _6882;
    assign _6884 = _203 | _6883;
    assign _6900 = _6884 | _6899;
    assign _6904 = _6900 & _6903;
    assign _7296 = { _8593,
                     _6904 };
    assign _7297 = t1_tx_level + _7296;
    assign _7300 = _7297 - _7299;
    assign _202 = _7300;
    always @(posedge _271) begin
        if (_269)
            t1_tx_level <= _503;
        else
            t1_tx_level <= _202;
    end
    assign _6902 = t1_tx_level == _495;
    assign _7305 = ~ _6902;
    assign _7303 = ~ _7302;
    assign _7304 = _6897 & _7303;
    assign _7306 = _7304 & _7305;
    assign _203 = _7306;
    assign _7316 = _203 | _7315;
    assign _7320 = _7316 | _7319;
    assign _7322 = _7320 & _7321;
    assign _7325 = _7322 ? _7324 : t0_rx_rd;
    assign _204 = _7325;
    always @(posedge _271) begin
        if (_269)
            t0_rx_rd <= _8593;
        else
            t0_rx_rd <= _204;
    end
    always @* begin
        case (t0_rx_rd)
        0:
            _754 <= t0_rx_mem_0;
        1:
            _754 <= t0_rx_mem_1;
        2:
            _754 <= t0_rx_mem_2;
        default:
            _754 <= t0_rx_mem_3;
        endcase
    end
    always @* begin
        case (_2124)
        0:
            _7384 <= _754;
        1:
            _7384 <= _975;
        2:
            _7384 <= _797;
        default:
            _7384 <= _1018;
        endcase
    end
    assign _7382 = { cap_delta,
                     _1315 };
    assign _7364 = cap_delta + _517;
    assign _7362 = _7328 & cap_triggered;
    assign _7365 = _7362 ? _7364 : cap_delta;
    assign _7367 = _7361 ? _286 : _7365;
    assign _7368 = _1069 ? _7367 : _286;
    assign _205 = _7368;
    always @(posedge _271) begin
        if (_269)
            cap_delta <= _286;
        else
            cap_delta <= _205;
    end
    assign _7358 = cap_delta == _287;
    assign _7349 = cfg_cap_ctrl[7:0];
    assign _7370 = _7361 ? _1315 : cap_prev;
    assign _7371 = _1069 ? _7370 : _286;
    assign _206 = _7371;
    always @(posedge _271) begin
        if (_269)
            cap_prev <= _286;
        else
            cap_prev <= _206;
    end
    assign _7348 = _1315 ^ cap_prev;
    assign _7350 = _7348 & _7349;
    assign _7352 = _7350 == _286;
    assign _7353 = ~ _7352;
    assign _7359 = _7353 | _7358;
    assign _7342 = cfg_cap_ctrl[11:11];
    assign _7340 = _1315[7:7];
    assign _7339 = _1315[6:6];
    assign _7338 = _1315[5:5];
    assign _7337 = _1315[4:4];
    assign _7336 = _1315[3:3];
    assign _7335 = _1315[2:2];
    assign _7334 = _1315[1:1];
    assign _7333 = _1315[0:0];
    assign _7332 = cfg_cap_ctrl[10:8];
    always @* begin
        case (_7332)
        0:
            _7341 <= _7333;
        1:
            _7341 <= _7334;
        2:
            _7341 <= _7335;
        3:
            _7341 <= _7336;
        4:
            _7341 <= _7337;
        5:
            _7341 <= _7338;
        6:
            _7341 <= _7339;
        default:
            _7341 <= _7340;
        endcase
    end
    assign _7343 = _7341 == _7342;
    assign _7376 = _482[12:0];
    assign _7373 = 7'b1010111;
    assign _7374 = _460 == _7373;
    assign _7372 = _454 & _458;
    assign _7375 = _7372 & _7374;
    assign _7377 = _7375 ? _7376 : cfg_cap_ctrl;
    assign _207 = _7377;
    always @(posedge _271) begin
        if (_269)
            cfg_cap_ctrl <= _901;
        else
            cfg_cap_ctrl <= _207;
    end
    assign _7330 = cfg_cap_ctrl[12:12];
    assign _7331 = ~ _7330;
    assign _7344 = _7331 | _7343;
    assign _7378 = cap_triggered | _7361;
    assign _7379 = _1069 & _7378;
    assign _208 = _7379;
    always @(posedge _271) begin
        if (_269)
            cap_triggered <= _1196;
        else
            cap_triggered <= _208;
    end
    assign _7360 = cap_triggered ? _7359 : _7344;
    assign _7327 = buf_ptr == cfg_buf_end;
    assign _7328 = ~ _7327;
    assign _7329 = _1069 & _7328;
    assign _7361 = _7329 & _7360;
    assign _7383 = _7361 ? _7382 : _482;
    assign _7385 = _260 ? _7384 : _7383;
    assign _7381 = _261 ? buf_ptr : _264;
    assign _7380 = ~ _261;
    RM_IHPSG13_1P_1024x16_c2_bm_bist
        sram_buf
        ( .A_CLK(_271),
          .A_MEN(vdd),
          .A_WEN(_261),
          .A_REN(_7380),
          .A_ADDR(_7381),
          .A_DIN(_7385),
          .A_DLY(vdd),
          .A_BM(_8501),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_1088),
          .A_BIST_DIN(_632),
          .A_BIST_BM(_632),
          .A_DOUT(_7391[15:0]) );
    assign _209 = _7391;
    assign _210 = _209;
    assign _7456 = _4905 ? _210 : _482;
    always @(posedge _271) begin
        if (_269)
            t3_tx_mem_0 <= _632;
        else
            if (_7461)
                t3_tx_mem_0 <= _7456;
    end
    assign _7398 = t3_tx_rd + _354;
    assign _7399 = _7393 ? _7398 : t3_tx_rd;
    assign _211 = _7399;
    always @(posedge _271) begin
        if (_269)
            t3_tx_rd <= _8593;
        else
            t3_tx_rd <= _211;
    end
    always @* begin
        case (t3_tx_rd)
        0:
            _7481 <= t3_tx_mem_0;
        1:
            _7481 <= t3_tx_mem_1;
        2:
            _7481 <= t3_tx_mem_2;
        default:
            _7481 <= t3_tx_mem_3;
        endcase
    end
    assign _7392 = ~ _4510;
    assign _7404 = ~ _4510;
    assign _7401 = _4475 == _495;
    assign _7402 = _4474 & _7401;
    assign _7403 = _7402 & _4507;
    assign _7405 = _7403 & _7404;
    assign _7423 = _7405 | _7422;
    assign _7426 = _7423 | _7425;
    assign _212 = _7426;
    assign _7393 = _212 & _7392;
    assign _7431 = { _8593,
                     _7393 };
    assign _4920 = t3_tx_level == _495;
    assign _4921 = ~ _4920;
    assign _4914 = _2124 == _1477;
    assign _4912 = _1067 == _354;
    assign _4915 = _4912 & _4914;
    assign _4916 = ~ _4915;
    assign _4908 = _460 == _6886;
    assign _4906 = _454 & _458;
    assign _4909 = _4906 & _4908;
    assign _4910 = _4909 & _2081;
    assign _4917 = _4910 & _4916;
    assign _4904 = _2124 == _1477;
    assign _4905 = _263 & _4904;
    assign _4918 = _4905 | _4917;
    assign _4922 = _4918 & _4921;
    assign _7428 = { _8593,
                     _4922 };
    assign _7429 = t3_tx_level + _7428;
    assign _7432 = _7429 - _7431;
    assign _213 = _7432;
    always @(posedge _271) begin
        if (_269)
            t3_tx_level <= _503;
        else
            t3_tx_level <= _213;
    end
    assign _4510 = t3_tx_level == _503;
    assign _7421 = ~ _4510;
    assign _7415 = _7413[4:0];
    assign _7412 = { gnd,
                     _4543 };
    assign _7411 = { gnd,
                     t3_osr_count };
    assign _7413 = _7411 + _7412;
    assign _7414 = _2169 < _7413;
    assign _7417 = _7414 ? _1621 : _7415;
    assign _7418 = _7417 < cfg_t3_threshold;
    assign _7419 = ~ _7418;
    assign _7407 = _4475 == _497;
    assign _7408 = _4553 & _7407;
    assign _7409 = _7408 & _4521;
    assign _7420 = _7409 & _7419;
    assign _7422 = _7420 & _7421;
    assign _7450 = _7422 ? _1855 : _7417;
    assign _7447 = _4507 ? _1855 : _7434;
    assign _7441 = _4634 == _495;
    assign _7443 = _7441 ? _1855 : _7434;
    assign _7444 = _4640 ? _7443 : _7434;
    assign _7439 = _4475 == _493;
    assign _7445 = _7439 ? _7444 : _7434;
    assign _7438 = _4475 == _495;
    assign _7448 = _7438 ? _7447 : _7445;
    assign _7436 = _4475 == _497;
    assign _7451 = _7436 ? _7450 : _7448;
    assign _7434 = _7425 ? _1855 : t3_osr_count;
    assign _7452 = _4553 ? _7451 : _7434;
    assign _7453 = _4470 ? t3_osr_count : _7452;
    assign _7454 = _4464 ? t3_osr_count : _7453;
    assign _7455 = _4458 ? cfg_t3_threshold : _7454;
    assign _214 = _7455;
    assign _215 = _214;
    always @(posedge _271) begin
        if (_269)
            t3_osr_count <= _1855;
        else
            t3_osr_count <= _215;
    end
    assign _4526 = t3_osr_count < cfg_t3_threshold;
    assign _4527 = ~ _4526;
    assign _4521 = cfg_t3_shift[2:2];
    assign _4520 = _4475 == _497;
    assign _4522 = _4520 & _4521;
    assign _4528 = _4522 & _4527;
    assign _7424 = _4474 & _4528;
    assign _7425 = _7424 & _7421;
    assign _7482 = _7425 ? _7481 : t3_osr;
    assign _7563 = _4553 ? _7562 : _7482;
    assign _7564 = _4470 ? t3_osr : _7563;
    assign _7565 = _4464 ? t3_osr : _7564;
    assign _7567 = _4458 ? _632 : _7565;
    assign _216 = _7567;
    assign _217 = _216;
    always @(posedge _271) begin
        if (_269)
            t3_osr <= _632;
        else
            t3_osr <= _217;
    end
    assign _4697 = _4696[15:0];
    assign _4699 = { _4697,
                     _632 };
    assign _4693 = _4692[23:0];
    assign _4695 = { _4693,
                     _286 };
    assign _4689 = _4688[27:0];
    assign _4691 = { _4689,
                     _1156 };
    assign _4685 = _4684[29:0];
    assign _4687 = { _4685,
                     _8593 };
    assign _4681 = _4543[0:0];
    assign _4684 = _4681 ? _5097 : _5096;
    assign _4680 = _4543[1:1];
    assign _4688 = _4680 ? _4687 : _4684;
    assign _4679 = _4543[2:2];
    assign _4692 = _4679 ? _4691 : _4688;
    assign _4678 = _4543[3:3];
    assign _4696 = _4678 ? _4695 : _4692;
    assign _4677 = _4543[4:4];
    assign _4700 = _4677 ? _4699 : _4696;
    assign _4701 = _4700[15:0];
    assign _4702 = ~ _4701;
    assign _5066 = _4856 & _4702;
    assign _5061 = _5060[15:0];
    assign _5063 = { _5061,
                     _632 };
    assign _5057 = _5056[23:0];
    assign _5059 = { _5057,
                     _286 };
    assign _5053 = _5052[27:0];
    assign _5055 = { _5053,
                     _1156 };
    assign _5049 = _5048[29:0];
    assign _5051 = { _5049,
                     _8593 };
    assign _5045 = _5044[30:0];
    assign _5047 = { _5045,
                     _1196 };
    assign _5044 = { _632,
                     t3_isr };
    assign _5042 = _4543[0:0];
    assign _5048 = _5042 ? _5047 : _5044;
    assign _5041 = _4543[1:1];
    assign _5052 = _5041 ? _5051 : _5048;
    assign _5040 = _4543[2:2];
    assign _5056 = _5040 ? _5055 : _5052;
    assign _5039 = _4543[3:3];
    assign _5060 = _5039 ? _5059 : _5056;
    assign _5038 = _4543[4:4];
    assign _5064 = _5038 ? _5063 : _5060;
    assign _5065 = _5064[15:0];
    assign _5067 = _5065 | _5066;
    assign _5034 = _5032[31:16];
    assign _5035 = { _632,
                     _5034 };
    assign _5030 = _5028[31:8];
    assign _5031 = { _286,
                     _5030 };
    assign _5026 = _5024[31:4];
    assign _5027 = { _1156,
                     _5026 };
    assign _5022 = _5020[31:2];
    assign _5023 = { _8593,
                     _5022 };
    assign _5018 = _5016[31:1];
    assign _5019 = { _1196,
                     _5018 };
    assign _4845 = _1855 < _4543;
    assign _4842 = _1395[7:7];
    assign _4841 = _1395[6:6];
    assign _4840 = _1395[5:5];
    assign _4839 = _1395[4:4];
    assign _4838 = _1395[3:3];
    assign _4837 = _1395[2:2];
    assign _4836 = _1395[1:1];
    assign _4835 = _1395[0:0];
    always @* begin
        case (cfg_t3_in_base)
        0:
            _4843 <= _4835;
        1:
            _4843 <= _4836;
        2:
            _4843 <= _4837;
        3:
            _4843 <= _4838;
        4:
            _4843 <= _4839;
        5:
            _4843 <= _4840;
        6:
            _4843 <= _4841;
        default:
            _4843 <= _4842;
        endcase
    end
    assign _4846 = _4843 & _4845;
    assign _4833 = _1777 < _4543;
    assign _4830 = _1395[7:7];
    assign _4829 = _1395[6:6];
    assign _4828 = _1395[5:5];
    assign _4827 = _1395[4:4];
    assign _4826 = _1395[3:3];
    assign _4825 = _1395[2:2];
    assign _4824 = _1395[1:1];
    assign _4823 = _1395[0:0];
    assign _4822 = cfg_t3_in_base + _501;
    always @* begin
        case (_4822)
        0:
            _4831 <= _4823;
        1:
            _4831 <= _4824;
        2:
            _4831 <= _4825;
        3:
            _4831 <= _4826;
        4:
            _4831 <= _4827;
        5:
            _4831 <= _4828;
        6:
            _4831 <= _4829;
        default:
            _4831 <= _4830;
        endcase
    end
    assign _4834 = _4831 & _4833;
    assign _4819 = _5334 < _4543;
    assign _4816 = _1395[7:7];
    assign _4815 = _1395[6:6];
    assign _4814 = _1395[5:5];
    assign _4813 = _1395[4:4];
    assign _4812 = _1395[3:3];
    assign _4811 = _1395[2:2];
    assign _4810 = _1395[1:1];
    assign _4809 = _1395[0:0];
    assign _4808 = cfg_t3_in_base + _499;
    always @* begin
        case (_4808)
        0:
            _4817 <= _4809;
        1:
            _4817 <= _4810;
        2:
            _4817 <= _4811;
        3:
            _4817 <= _4812;
        4:
            _4817 <= _4813;
        5:
            _4817 <= _4814;
        6:
            _4817 <= _4815;
        default:
            _4817 <= _4816;
        endcase
    end
    assign _4820 = _4817 & _4819;
    assign _4805 = _5320 < _4543;
    assign _4802 = _1395[7:7];
    assign _4801 = _1395[6:6];
    assign _4800 = _1395[5:5];
    assign _4799 = _1395[4:4];
    assign _4798 = _1395[3:3];
    assign _4797 = _1395[2:2];
    assign _4796 = _1395[1:1];
    assign _4795 = _1395[0:0];
    assign _4794 = cfg_t3_in_base + _497;
    always @* begin
        case (_4794)
        0:
            _4803 <= _4795;
        1:
            _4803 <= _4796;
        2:
            _4803 <= _4797;
        3:
            _4803 <= _4798;
        4:
            _4803 <= _4799;
        5:
            _4803 <= _4800;
        6:
            _4803 <= _4801;
        default:
            _4803 <= _4802;
        endcase
    end
    assign _4806 = _4803 & _4805;
    assign _4791 = _5306 < _4543;
    assign _4788 = _1395[7:7];
    assign _4787 = _1395[6:6];
    assign _4786 = _1395[5:5];
    assign _4785 = _1395[4:4];
    assign _4784 = _1395[3:3];
    assign _4783 = _1395[2:2];
    assign _4782 = _1395[1:1];
    assign _4781 = _1395[0:0];
    assign _4780 = cfg_t3_in_base + _495;
    always @* begin
        case (_4780)
        0:
            _4789 <= _4781;
        1:
            _4789 <= _4782;
        2:
            _4789 <= _4783;
        3:
            _4789 <= _4784;
        4:
            _4789 <= _4785;
        5:
            _4789 <= _4786;
        6:
            _4789 <= _4787;
        default:
            _4789 <= _4788;
        endcase
    end
    assign _4792 = _4789 & _4791;
    assign _4777 = _5292 < _4543;
    assign _4774 = _1395[7:7];
    assign _4773 = _1395[6:6];
    assign _4772 = _1395[5:5];
    assign _4771 = _1395[4:4];
    assign _4770 = _1395[3:3];
    assign _4769 = _1395[2:2];
    assign _4768 = _1395[1:1];
    assign _4767 = _1395[0:0];
    assign _4766 = cfg_t3_in_base + _493;
    always @* begin
        case (_4766)
        0:
            _4775 <= _4767;
        1:
            _4775 <= _4768;
        2:
            _4775 <= _4769;
        3:
            _4775 <= _4770;
        4:
            _4775 <= _4771;
        5:
            _4775 <= _4772;
        6:
            _4775 <= _4773;
        default:
            _4775 <= _4774;
        endcase
    end
    assign _4778 = _4775 & _4777;
    assign _4763 = _5278 < _4543;
    assign _4760 = _1395[7:7];
    assign _4759 = _1395[6:6];
    assign _4758 = _1395[5:5];
    assign _4757 = _1395[4:4];
    assign _4756 = _1395[3:3];
    assign _4755 = _1395[2:2];
    assign _4754 = _1395[1:1];
    assign _4753 = _1395[0:0];
    assign _4752 = cfg_t3_in_base + _491;
    always @* begin
        case (_4752)
        0:
            _4761 <= _4753;
        1:
            _4761 <= _4754;
        2:
            _4761 <= _4755;
        3:
            _4761 <= _4756;
        4:
            _4761 <= _4757;
        5:
            _4761 <= _4758;
        6:
            _4761 <= _4759;
        default:
            _4761 <= _4760;
        endcase
    end
    assign _4764 = _4761 & _4763;
    assign _4749 = _5264 < _4543;
    assign _4746 = _1395[7:7];
    assign _4745 = _1395[6:6];
    assign _4744 = _1395[5:5];
    assign _4743 = _1395[4:4];
    assign _4742 = _1395[3:3];
    assign _4741 = _1395[2:2];
    assign _4740 = _1395[1:1];
    assign _4739 = _1395[0:0];
    assign _7573 = _482[2:0];
    assign _7570 = _460 == _7063;
    assign _7568 = _454 & _458;
    assign _7571 = _7568 & _7570;
    assign _7572 = _7571 & _2081;
    assign _7574 = _7572 ? _7573 : cfg_t3_in_base;
    assign _218 = _7574;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_in_base <= _503;
        else
            cfg_t3_in_base <= _218;
    end
    assign _4738 = cfg_t3_in_base + _489;
    always @* begin
        case (_4738)
        0:
            _4747 <= _4739;
        1:
            _4747 <= _4740;
        2:
            _4747 <= _4741;
        3:
            _4747 <= _4742;
        4:
            _4747 <= _4743;
        5:
            _4747 <= _4744;
        6:
            _4747 <= _4745;
        default:
            _4747 <= _4746;
        endcase
    end
    assign _4750 = _4747 & _4749;
    assign _4847 = { _4750,
                     _4764,
                     _4778,
                     _4792,
                     _4806,
                     _4820,
                     _4834,
                     _4846 };
    assign _4848 = { _286,
                     _4847 };
    assign _4735 = _231[8:7];
    always @* begin
        case (_4735)
        0:
            _4856 <= _4848;
        1:
            _4856 <= t3_x;
        2:
            _4856 <= t3_y;
        default:
            _4856 <= _632;
        endcase
    end
    assign _5016 = { _4856,
                     t3_isr };
    assign _5015 = _4543[0:0];
    assign _5020 = _5015 ? _5019 : _5016;
    assign _5014 = _4543[1:1];
    assign _5024 = _5014 ? _5023 : _5020;
    assign _5013 = _4543[2:2];
    assign _5028 = _5013 ? _5027 : _5024;
    assign _5012 = _4543[3:3];
    assign _5032 = _5012 ? _5031 : _5028;
    assign _5011 = _4543[4:4];
    assign _5036 = _5011 ? _5035 : _5032;
    assign _5037 = _5036[15:0];
    assign _4672 = cfg_t3_shift[1:1];
    assign _5068 = _4672 ? _5067 : _5037;
    assign _7580 = _482[4:0];
    assign _7577 = _460 == _7070;
    assign _7575 = _454 & _458;
    assign _7578 = _7575 & _7577;
    assign _7579 = _7578 & _2081;
    assign _7581 = _7579 ? _7580 : cfg_t3_threshold;
    assign _219 = _7581;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_threshold <= _698;
        else
            cfg_t3_threshold <= _219;
    end
    assign _4546 = { gnd,
                     cfg_t3_threshold };
    assign _4544 = { gnd,
                     _4543 };
    assign _5001 = _4999[4:0];
    assign _4541 = { gnd,
                     _4538 };
    assign _4538 = _231[3:0];
    assign _4540 = _4538 == _1156;
    assign _4543 = _4540 ? _1621 : _4541;
    assign _4998 = { gnd,
                     _4543 };
    assign _4997 = { gnd,
                     t3_isr_count };
    assign _4999 = _4997 + _4998;
    assign _5000 = _2169 < _4999;
    assign _5003 = _5000 ? _1621 : _5001;
    assign _7596 = _4549 ? _1855 : _5003;
    assign _7593 = _4507 ? t3_isr_count : _1855;
    assign _7587 = _4634 == _497;
    assign _7589 = _7587 ? _1855 : t3_isr_count;
    assign _7590 = _4640 ? _7589 : t3_isr_count;
    assign _7585 = _4475 == _493;
    assign _7591 = _7585 ? _7590 : t3_isr_count;
    assign _7584 = _4475 == _495;
    assign _7594 = _7584 ? _7593 : _7591;
    assign _7583 = _4475 == _499;
    assign _7597 = _7583 ? _7596 : _7594;
    assign _7598 = _4553 ? _7597 : t3_isr_count;
    assign _7599 = _4470 ? t3_isr_count : _7598;
    assign _7600 = _4464 ? t3_isr_count : _7599;
    assign _7602 = _4458 ? _1855 : _7600;
    assign _220 = _7602;
    assign _221 = _220;
    always @(posedge _271) begin
        if (_269)
            t3_isr_count <= _1855;
        else
            t3_isr_count <= _221;
    end
    assign _4537 = { gnd,
                     t3_isr_count };
    assign _4545 = _4537 + _4544;
    assign _4547 = _4545 < _4546;
    assign _4548 = ~ _4547;
    assign _7608 = _482[5:0];
    assign _7605 = _460 == _7098;
    assign _7603 = _454 & _458;
    assign _7606 = _7603 & _7605;
    assign _7607 = _7606 & _2081;
    assign _7609 = _7607 ? _7608 : cfg_t3_shift;
    assign _222 = _7609;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_shift <= _1131;
        else
            cfg_t3_shift <= _222;
    end
    assign _4532 = cfg_t3_shift[3:3];
    assign _4531 = _4475 == _499;
    assign _4533 = _4531 & _4532;
    assign _4549 = _4533 & _4548;
    assign _7621 = _4549 ? _632 : _5068;
    assign _4507 = _231[8:8];
    assign _7618 = _4507 ? t3_isr : _632;
    assign _7613 = _4634 == _497;
    assign _7614 = _7613 ? _7498 : t3_isr;
    assign _7615 = _4640 ? _7614 : t3_isr;
    assign _7612 = _4475 == _493;
    assign _7616 = _7612 ? _7615 : t3_isr;
    assign _7611 = _4475 == _495;
    assign _7619 = _7611 ? _7618 : _7616;
    assign _7610 = _4475 == _499;
    assign _7622 = _7610 ? _7621 : _7619;
    assign _7623 = _4553 ? _7622 : t3_isr;
    assign _7624 = _4470 ? t3_isr : _7623;
    assign _7625 = _4464 ? t3_isr : _7624;
    assign _7627 = _4458 ? _632 : _7625;
    assign _223 = _7627;
    assign _224 = _223;
    always @(posedge _271) begin
        if (_269)
            t3_isr <= _632;
        else
            t3_isr <= _224;
    end
    assign _7488 = { _286,
                     _1395 };
    always @* begin
        case (_4637)
        0:
            _7498 <= t3_x;
        1:
            _7498 <= t3_y;
        2:
            _7498 <= _7488;
        3:
            _7498 <= t3_isr;
        4:
            _7498 <= t3_osr;
        5:
            _7498 <= _632;
        default:
            _7498 <= _7497;
        endcase
    end
    assign _7666 = _4634 == _501;
    assign _7667 = _7666 ? _7498 : t3_y;
    assign _4637 = _231[5:3];
    assign _4639 = _4637 < _489;
    assign _4634 = _231[8:6];
    assign _4636 = _4634 < _489;
    assign _4640 = _4636 & _4639;
    assign _7668 = _4640 ? _7667 : t3_y;
    assign _7661 = _231[4:0];
    assign _7662 = { _912,
                     _7661 };
    assign _4559 = _231[8:7];
    assign _7659 = _4559 == _357;
    assign _7663 = _7659 ? _7662 : t3_y;
    assign _7655 = _7643 ? _7654 : t3_y;
    assign _7656 = _7642 ? _7655 : t3_y;
    assign _7634 = _4475 == _489;
    assign _7657 = _7634 ? _7656 : t3_y;
    assign _7632 = _4475 == _491;
    assign _7664 = _7632 ? _7663 : _7657;
    assign _7631 = _4475 == _493;
    assign _7669 = _7631 ? _7668 : _7664;
    assign _7630 = _4475 == _497;
    assign _7674 = _7630 ? _7673 : _7669;
    assign _7629 = _4475 == _503;
    assign _7681 = _7629 ? _7680 : _7674;
    assign _7682 = _4553 ? _7681 : t3_y;
    assign _7683 = _4470 ? t3_y : _7682;
    assign _7684 = _4464 ? t3_y : _7683;
    assign _7686 = _4458 ? _632 : _7684;
    assign _225 = _7686;
    assign _226 = _225;
    always @(posedge _271) begin
        if (_269)
            t3_y <= _632;
        else
            t3_y <= _226;
    end
    assign _7647 = _7643 ? t3_y : t3_x;
    assign _7650 = _7647 ^ _7649;
    assign _7645 = _7635 - _501;
    assign _7646 = _7645[1:0];
    always @* begin
        case (_7646)
        0:
            _7654 <= _7650;
        1:
            _7654 <= _7651;
        2:
            _7654 <= _7652;
        default:
            _7654 <= _7653;
        endcase
    end
    assign _7643 = _231[5:5];
    assign _7692 = _7643 ? t3_x : _7654;
    assign _7640 = _495 < _7635;
    assign _7641 = ~ _7640;
    assign _7635 = _231[8:6];
    assign _7637 = _7635 < _501;
    assign _7638 = ~ _7637;
    assign _7642 = _7638 & _7641;
    assign _7693 = _7642 ? _7692 : t3_x;
    assign _7691 = _4475 == _489;
    assign _7694 = _7691 ? _7693 : t3_x;
    assign _7690 = _4475 == _491;
    assign _7698 = _7690 ? _7697 : _7694;
    assign _7689 = _4475 == _493;
    assign _7703 = _7689 ? _7702 : _7698;
    assign _7688 = _4475 == _497;
    assign _7707 = _7688 ? _7706 : _7703;
    assign _7687 = _4475 == _503;
    assign _7713 = _7687 ? _7712 : _7707;
    assign _7714 = _4553 ? _7713 : t3_x;
    assign _7715 = _4470 ? t3_x : _7714;
    assign _7716 = _4464 ? t3_x : _7715;
    assign _7718 = _4458 ? _632 : _7716;
    assign _227 = _7718;
    assign _228 = _227;
    always @(posedge _271) begin
        if (_269)
            t3_x <= _632;
        else
            t3_x <= _228;
    end
    assign _7722 = t3_x == _632;
    assign _7723 = ~ _7722;
    assign _7724 = ~ _7723;
    assign _7675 = _231[8:6];
    always @* begin
        case (_7675)
        0:
            _7733 <= vdd;
        1:
            _7733 <= _7724;
        2:
            _7733 <= _7723;
        3:
            _7733 <= _7728;
        4:
            _7733 <= _7727;
        5:
            _7733 <= _7730;
        6:
            _7733 <= _7731;
        default:
            _7733 <= _7732;
        endcase
    end
    assign _7720 = _4475 == _503;
    assign _7734 = _7720 & _7733;
    assign _7740 = _7734 | _7739;
    assign _7748 = _7740 ? _7747 : _7742;
    always @(posedge _271) begin
        if (_269)
            t3_pc <= _286;
        else
            t3_pc <= _230;
    end
    assign _7749 = _4553 ? _7748 : t3_pc;
    assign _7750 = _4470 ? t3_pc : _7749;
    assign _7751 = _4464 ? t3_pc : _7750;
    assign _7752 = _4458 ? cfg_t3_start : _7751;
    assign _229 = _7752;
    assign _230 = _229;
    assign _7754 = _4452 ? _6013 : _230;
    assign _7753 = ~ _4452;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram3
        ( .A_CLK(_271),
          .A_MEN(vdd),
          .A_WEN(_4452),
          .A_REN(_7753),
          .A_ADDR(_7754),
          .A_DIN(_482),
          .A_DLY(vdd),
          .A_BM(_8501),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_286),
          .A_BIST_DIN(_632),
          .A_BIST_BM(_632),
          .A_DOUT(_7760[15:0]) );
    assign _231 = _7760;
    assign _4475 = _231[15:13];
    assign _4477 = _4475 == _501;
    assign _4491 = _4477 & _4490;
    assign _4504 = _4491 & _4503;
    assign _4512 = _4504 | _4511;
    assign _4518 = _4512 | _4517;
    assign _4529 = _4518 | _4528;
    assign _4551 = _4529 | _4550;
    assign _4552 = ~ _4551;
    assign _4473 = t3_delay_left == _1156;
    assign _4471 = _4457 & _4463;
    assign _4474 = _4471 & _4473;
    assign _4553 = _4474 & _4552;
    assign _7773 = _4553 ? _7772 : t3_delay_left;
    assign _7776 = _4470 ? _7775 : _7773;
    assign _7777 = _4464 ? t3_delay_left : _7776;
    assign _7779 = _4458 ? _1156 : _7777;
    assign _232 = _7779;
    assign _233 = _232;
    always @(posedge _271) begin
        if (_269)
            t3_delay_left <= _1156;
        else
            t3_delay_left <= _233;
    end
    assign _4469 = t3_delay_left == _1156;
    assign _4470 = ~ _4469;
    assign _8352 = _4470 ? _66 : _8351;
    assign _7792 = cfg_t3_clkdiv - _1501;
    assign _2081 = cfg_pair == _1514;
    assign _7782 = _460 == _7270;
    assign _7780 = _454 & _458;
    assign _7783 = _7780 & _7782;
    assign _7784 = _7783 & _2081;
    assign _7785 = _7784 ? _482 : cfg_t3_clkdiv;
    assign _234 = _7785;
    always @(posedge _271) begin
        if (_269)
            cfg_t3_clkdiv <= _632;
        else
            cfg_t3_clkdiv <= _234;
    end
    assign _7790 = cfg_t3_clkdiv == _632;
    assign _7794 = _7790 ? _632 : _7792;
    assign _7788 = t3_div_count - _1501;
    assign _7795 = _4463 ? _7794 : _7788;
    assign _7786 = ~ _4457;
    assign _7797 = _7786 ? _632 : _7795;
    assign _235 = _7797;
    always @(posedge _271) begin
        if (_269)
            t3_div_count <= _632;
        else
            t3_div_count <= _235;
    end
    assign _4463 = t3_div_count == _632;
    assign _4464 = ~ _4463;
    assign _8353 = _4464 ? _66 : _8352;
    assign _4451 = ~ _4449;
    assign _4450 = _1226[3:3];
    assign _4452 = _4450 & _4451;
    always @(posedge _271) begin
        if (_269)
            t3_loaded <= _1196;
        else
            t3_loaded <= _4452;
    end
    assign _4456 = ~ t3_loaded;
    assign _4449 = cfg_ctrl[4:4];
    assign _4457 = _4449 & _4456;
    assign _4458 = ~ _4457;
    assign _8354 = _4458 ? _66 : _8353;
    assign _236 = _8354;
    assign _237 = _236;
    always @(posedge _271) begin
        if (_269)
            pin_out <= _287;
        else
            pin_out <= _237;
    end
    assign _1277 = pin_out[7:7];
    assign _1273 = ~ cfg_sync_bypass;
    always @(posedge _271) begin
        if (_269)
            pins_sync1 <= _287;
        else
            pins_sync1 <= _240;
    end
    always @(posedge _271) begin
        if (_269)
            pins_sync2 <= _287;
        else
            pins_sync2 <= pins_sync1;
    end
    assign _1274 = pins_sync2 & _1273;
    assign _8359 = _482[7:0];
    assign _8356 = 7'b1001110;
    assign _8357 = _460 == _8356;
    assign _8355 = _454 & _458;
    assign _8358 = _8355 & _8357;
    assign _8360 = _8358 ? _8359 : cfg_sync_bypass;
    assign _238 = _8360;
    always @(posedge _271) begin
        if (_269)
            cfg_sync_bypass <= _286;
        else
            cfg_sync_bypass <= _238;
    end
    assign _240 = uio_in;
    assign _1267 = _240 & cfg_sync_bypass;
    assign _1275 = _1267 | _1274;
    assign _1276 = _1275[7:7];
    assign _8362 = 7'b1000111;
    assign _8363 = _460 == _8362;
    assign _8361 = _454 & _458;
    assign _8364 = _8361 & _8363;
    assign _8365 = _8364 ? _482 : cfg_pin_modes;
    assign _241 = _8365;
    always @(posedge _271) begin
        if (_269)
            cfg_pin_modes <= _632;
        else
            cfg_pin_modes <= _241;
    end
    assign _1266 = cfg_pin_modes[15:14];
    always @* begin
        case (_1266)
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
    assign _1315 = { _1279,
                     _1284,
                     _1289,
                     _1294,
                     _1299,
                     _1304,
                     _1309,
                     _1314 };
    assign _1316 = _1315[7:7];
    assign _1264 = _1259 == _491;
    assign _1265 = _1256 & _1264;
    assign _1320 = _1265 ? smp_strobe : _1316;
    assign _8367 = 7'b1100111;
    assign _8368 = _460 == _8367;
    assign _8366 = _454 & _458;
    assign _8369 = _8366 & _8368;
    assign _8370 = _8369 ? _482 : cfg_smp_pre;
    assign _242 = _8370;
    always @(posedge _271) begin
        if (_269)
            cfg_smp_pre <= _632;
        else
            cfg_smp_pre <= _242;
    end
    assign _1258 = cfg_smp_pre[12:10];
    assign _1257 = cfg_smp_ctrl[3:1];
    assign _1259 = _1257 + _1258;
    assign _1261 = _1259 == _489;
    assign _8375 = _482[8:0];
    assign _8372 = 7'b1101100;
    assign _8373 = _460 == _8372;
    assign _8371 = _454 & _458;
    assign _8374 = _8371 & _8373;
    assign _8376 = _8374 ? _8375 : cfg_smp_ctrl;
    assign _243 = _8376;
    always @(posedge _271) begin
        if (_269)
            cfg_smp_ctrl <= _535;
        else
            cfg_smp_ctrl <= _243;
    end
    assign _1256 = cfg_smp_ctrl[0:0];
    assign _1262 = _1256 & _1261;
    assign _1324 = _1262 ? smp_data : _1320;
    assign _1395 = { _1324,
                     _1334,
                     _1344,
                     _1354,
                     _1364,
                     _1374,
                     _1384,
                     _1394 };
    assign _2247 = { _286,
                     _1395 };
    always @* begin
        case (_1554)
        0:
            _2260 <= t0_x;
        1:
            _2260 <= t0_y;
        2:
            _2260 <= _2247;
        3:
            _2260 <= t0_isr;
        4:
            _2260 <= t0_osr;
        5:
            _2260 <= _632;
        default:
            _2260 <= _2259;
        endcase
    end
    assign _8412 = _1551 == _501;
    assign _8413 = _8412 ? _2260 : t0_y;
    assign _1554 = _250[5:3];
    assign _1556 = _1554 < _489;
    assign _1551 = _250[8:6];
    assign _1553 = _1551 < _489;
    assign _1557 = _1553 & _1556;
    assign _8414 = _1557 ? _8413 : t0_y;
    assign _2387 = _250[4:0];
    assign _2388 = { _912,
                     _2387 };
    assign _1476 = _250[8:7];
    assign _8408 = _1476 == _357;
    assign _8409 = _8408 ? _2388 : t0_y;
    assign _8404 = _8392 ? _8403 : t0_y;
    assign _8405 = _8391 ? _8404 : t0_y;
    assign _8383 = _1252 == _489;
    assign _8406 = _8383 ? _8405 : t0_y;
    assign _8381 = _1252 == _491;
    assign _8410 = _8381 ? _8409 : _8406;
    assign _8380 = _1252 == _493;
    assign _8415 = _8380 ? _8414 : _8410;
    assign _8379 = _1252 == _497;
    assign _8420 = _8379 ? _8419 : _8415;
    assign _8378 = _1252 == _503;
    assign _8427 = _8378 ? _8426 : _8420;
    assign _8428 = _1470 ? _8427 : t0_y;
    assign _8429 = _1247 ? t0_y : _8428;
    assign _8430 = _1241 ? t0_y : _8429;
    assign _8432 = _1235 ? _632 : _8430;
    assign _244 = _8432;
    assign _245 = _244;
    always @(posedge _271) begin
        if (_269)
            t0_y <= _632;
        else
            t0_y <= _245;
    end
    assign _8396 = _8392 ? t0_y : t0_x;
    assign _8399 = _8396 ^ _8398;
    assign _8394 = _8384 - _501;
    assign _8395 = _8394[1:0];
    always @* begin
        case (_8395)
        0:
            _8403 <= _8399;
        1:
            _8403 <= _8400;
        2:
            _8403 <= _8401;
        default:
            _8403 <= _8402;
        endcase
    end
    assign _8392 = _250[5:5];
    assign _8438 = _8392 ? t0_x : _8403;
    assign _8389 = _495 < _8384;
    assign _8390 = ~ _8389;
    assign _8384 = _250[8:6];
    assign _8386 = _8384 < _501;
    assign _8387 = ~ _8386;
    assign _8391 = _8387 & _8390;
    assign _8439 = _8391 ? _8438 : t0_x;
    assign _8437 = _1252 == _489;
    assign _8440 = _8437 ? _8439 : t0_x;
    assign _8436 = _1252 == _491;
    assign _8444 = _8436 ? _8443 : _8440;
    assign _8435 = _1252 == _493;
    assign _8449 = _8435 ? _8448 : _8444;
    assign _8434 = _1252 == _497;
    assign _8453 = _8434 ? _8452 : _8449;
    assign _8433 = _1252 == _503;
    assign _8459 = _8433 ? _8458 : _8453;
    assign _8460 = _1470 ? _8459 : t0_x;
    assign _8461 = _1247 ? t0_x : _8460;
    assign _8462 = _1241 ? t0_x : _8461;
    assign _8464 = _1235 ? _632 : _8462;
    assign _246 = _8464;
    assign _247 = _246;
    always @(posedge _271) begin
        if (_269)
            t0_x <= _632;
        else
            t0_x <= _247;
    end
    assign _8468 = t0_x == _632;
    assign _8469 = ~ _8468;
    assign _8470 = ~ _8469;
    assign _8421 = _250[8:6];
    always @* begin
        case (_8421)
        0:
            _8479 <= vdd;
        1:
            _8479 <= _8470;
        2:
            _8479 <= _8469;
        3:
            _8479 <= _8474;
        4:
            _8479 <= _8473;
        5:
            _8479 <= _8476;
        6:
            _8479 <= _8477;
        default:
            _8479 <= _8478;
        endcase
    end
    assign _8466 = _1252 == _503;
    assign _8480 = _8466 & _8479;
    assign _8486 = _8480 | _8485;
    assign _8494 = _8486 ? _8493 : _8488;
    always @(posedge _271) begin
        if (_269)
            t0_pc <= _286;
        else
            t0_pc <= _249;
    end
    assign _8495 = _1470 ? _8494 : t0_pc;
    assign _8496 = _1247 ? t0_pc : _8495;
    assign _8497 = _1241 ? t0_pc : _8496;
    assign _8498 = _1235 ? cfg_t0_start : _8497;
    assign _248 = _8498;
    assign _249 = _248;
    assign _8500 = _1229 ? _6013 : _249;
    assign _8499 = ~ _1229;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram0
        ( .A_CLK(_271),
          .A_MEN(vdd),
          .A_WEN(_1229),
          .A_REN(_8499),
          .A_ADDR(_8500),
          .A_DIN(_482),
          .A_DLY(vdd),
          .A_BM(_8501),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_286),
          .A_BIST_DIN(_632),
          .A_BIST_BM(_632),
          .A_DOUT(_8506[15:0]) );
    assign _250 = _8506;
    assign _1252 = _250[15:13];
    assign _1254 = _1252 == _501;
    assign _1408 = _1254 & _1407;
    assign _1421 = _1408 & _1420;
    assign _1429 = _1421 | _1428;
    assign _1435 = _1429 | _1434;
    assign _1446 = _1435 | _1445;
    assign _1468 = _1446 | _1467;
    assign _1469 = ~ _1468;
    assign _1470 = _1251 & _1469;
    assign _8517 = _1470 ? _8516 : t0_delay_left;
    assign _1246 = t0_delay_left == _1156;
    assign _1247 = ~ _1246;
    assign _8520 = _1247 ? _8519 : _8517;
    assign _1241 = ~ _1240;
    assign _8521 = _1241 ? t0_delay_left : _8520;
    assign _1235 = ~ _1234;
    assign _8523 = _1235 ? _1156 : _8521;
    assign _251 = _8523;
    assign _252 = _251;
    always @(posedge _271) begin
        if (_269)
            t0_delay_left <= _1156;
        else
            t0_delay_left <= _252;
    end
    assign _1250 = t0_delay_left == _1156;
    assign _8542 = cfg_t0_clkdiv - _1501;
    assign _8528 = _482[0:0];
    assign _8525 = 7'b1100000;
    assign _8526 = _460 == _8525;
    assign _8524 = _454 & _458;
    assign _8527 = _8524 & _8526;
    assign _8529 = _8527 ? _8528 : cfg_pair;
    assign _253 = _8529;
    always @(posedge _271) begin
        if (_269)
            cfg_pair <= _1196;
        else
            cfg_pair <= _253;
    end
    assign _1214 = cfg_pair == _1196;
    assign _8532 = _460 == _6039;
    assign _8530 = _454 & _458;
    assign _8533 = _8530 & _8532;
    assign _8534 = _8533 & _1214;
    assign _8535 = _8534 ? _482 : cfg_t0_clkdiv;
    assign _254 = _8535;
    always @(posedge _271) begin
        if (_269)
            cfg_t0_clkdiv <= _632;
        else
            cfg_t0_clkdiv <= _254;
    end
    assign _8540 = cfg_t0_clkdiv == _632;
    assign _8544 = _8540 ? _632 : _8542;
    assign _8538 = t0_div_count - _1501;
    assign _8545 = _1240 ? _8544 : _8538;
    assign _8536 = ~ _1234;
    assign _8547 = _8536 ? _632 : _8545;
    assign _255 = _8547;
    always @(posedge _271) begin
        if (_269)
            t0_div_count <= _632;
        else
            t0_div_count <= _255;
    end
    assign _1240 = t0_div_count == _632;
    assign _1228 = ~ _1218;
    assign _860 = 8'b00110000;
    assign _8552 = _482[7:0];
    assign _8549 = 7'b1010000;
    assign _8550 = _460 == _8549;
    assign _8548 = _454 & _458;
    assign _8551 = _8548 & _8550;
    assign _8553 = _8551 ? _8552 : cfg_load;
    assign _256 = _8553;
    always @(posedge _271) begin
        if (_269)
            cfg_load <= _860;
        else
            cfg_load <= _256;
    end
    assign _1225 = cfg_load[7:4];
    assign _1220 = 7'b1000000;
    assign _1221 = _460 < _1220;
    assign _1219 = _454 & _458;
    assign _1222 = _1219 & _1221;
    assign _1223 = { _1222,
                     _1222 };
    assign _1224 = { _1223,
                     _1223 };
    assign _1226 = _1224 & _1225;
    assign _1227 = _1226[0:0];
    assign _1229 = _1227 & _1228;
    always @(posedge _271) begin
        if (_269)
            t0_loaded <= _1196;
        else
            t0_loaded <= _1229;
    end
    assign _1233 = ~ t0_loaded;
    assign _1218 = cfg_ctrl[0:0];
    assign _1234 = _1218 & _1233;
    assign _1248 = _1234 & _1240;
    assign _1251 = _1248 & _1250;
    assign _8556 = _1251 & _8555;
    assign _8558 = _8556 & _8557;
    assign _8560 = _8558 & _8559;
    assign _8562 = _8560 | _8561;
    assign _257 = _8562;
    assign _728 = _257 & _727;
    assign _8564 = { _8593,
                     _728 };
    assign _8565 = t0_rx_level + _8564;
    assign _8568 = _8565 - _8567;
    assign _258 = _8568;
    always @(posedge _271) begin
        if (_269)
            t0_rx_level <= _503;
        else
            t0_rx_level <= _258;
    end
    assign _7302 = t0_rx_level == _503;
    always @* begin
        case (_2124)
        0:
            _8585 <= _7302;
        1:
            _8585 <= _6419;
        2:
            _8585 <= _6081;
        default:
            _8585 <= _5145;
        endcase
    end
    assign _8586 = ~ _8585;
    assign _2124 = cfg_buf_ctrl[3:2];
    assign _8581 = _2124 == _8593;
    assign _8573 = _482[4:0];
    assign _8571 = _460 == _1220;
    assign _8569 = _454 & _458;
    assign _8572 = _8569 & _8571;
    assign _8574 = _8572 ? _8573 : cfg_ctrl;
    assign _259 = _8574;
    always @(posedge _271) begin
        if (_269)
            cfg_ctrl <= _1855;
        else
            cfg_ctrl <= _259;
    end
    assign _6897 = cfg_ctrl[2:2];
    assign _8582 = _6897 & _8581;
    assign _8583 = ~ _8582;
    assign _8577 = buf_ptr == cfg_buf_end;
    assign _8578 = ~ _8577;
    assign _8576 = _1067 == _357;
    assign _8579 = _8576 & _8578;
    assign _8584 = _8579 & _8583;
    assign _8587 = _8584 & _8586;
    assign _260 = _8587;
    assign _8588 = _260 | _7361;
    assign _8596 = _8588 | _8595;
    assign _261 = _8596;
    always @(posedge _271) begin
        if (_269)
            buf_wrote <= _1196;
        else
            buf_wrote <= _261;
    end
    assign _8611 = ~ buf_wrote;
    assign _8601 = _482[9:0];
    assign _8598 = 7'b1101010;
    assign _8599 = _460 == _8598;
    assign _8597 = _454 & _458;
    assign _8600 = _8597 & _8599;
    assign _8602 = _8600 ? _8601 : cfg_buf_end;
    assign _262 = _8602;
    always @(posedge _271) begin
        if (_269)
            cfg_buf_end <= _1088;
        else
            cfg_buf_end <= _262;
    end
    assign _8605 = buf_ptr == cfg_buf_end;
    assign _8606 = ~ _8605;
    assign _8604 = _1067 == _354;
    assign _8607 = _8604 & _8606;
    assign _8612 = _8607 & _8611;
    assign _8617 = _8612 & _8616;
    assign _8620 = _8617 & _8619;
    assign _263 = _8620;
    assign _8625 = _263 | _260;
    assign _8626 = _8625 | _7361;
    assign _8627 = _8626 | _8595;
    assign _8629 = _8627 | _8628;
    assign _8632 = _8629 ? _8631 : buf_ptr;
    assign _8622 = 7'b1101001;
    assign _8623 = _460 == _8622;
    assign _8621 = _454 & _458;
    assign _8624 = _8621 & _8623;
    assign _8634 = _8624 ? _8633 : _8632;
    assign _264 = _8634;
    always @(posedge _271) begin
        if (_269)
            buf_ptr <= _1088;
        else
            buf_ptr <= _264;
    end
    assign _1076 = buf_ptr == cfg_buf_end;
    assign _482 = _481[15:0];
    assign _8653 = _482[3:0];
    assign _8650 = 7'b1101000;
    assign _460 = host_cmd[6:0];
    assign _8651 = _460 == _8650;
    assign _476 = _273[2:2];
    always @(posedge _271) begin
        if (_269)
            host_mosi_s1 <= gnd;
        else
            host_mosi_s1 <= _476;
    end
    always @(posedge _271) begin
        if (_269)
            host_mosi_s2 <= gnd;
        else
            host_mosi_s2 <= host_mosi_s1;
    end
    assign _474 = 23'b00000000000000000000000;
    assign _8635 = _481[22:0];
    assign _8636 = _448 ? _8635 : host_shift_in;
    assign _8637 = host_cs_n_s2 ? host_shift_in : _8636;
    assign _265 = _8637;
    always @(posedge _271) begin
        if (_269)
            host_shift_in <= _474;
        else
            host_shift_in <= _265;
    end
    assign _481 = { host_shift_in,
                    host_mosi_s2 };
    assign _636 = _481[7:0];
    assign _635 = host_bit_count == _5264;
    assign _8638 = _635 ? _636 : host_cmd;
    assign _8639 = _448 ? _8638 : host_cmd;
    assign _8640 = host_cs_n_s2 ? host_cmd : _8639;
    assign _266 = _8640;
    always @(posedge _271) begin
        if (_269)
            host_cmd <= _286;
        else
            host_cmd <= _266;
    end
    assign _458 = host_cmd[7:7];
    assign _452 = 5'b10111;
    assign _8644 = host_bit_count + _1777;
    assign _8641 = 5'b11000;
    assign _8642 = host_bit_count < _8641;
    assign _8645 = _8642 ? _8644 : host_bit_count;
    assign _8646 = _448 ? _8645 : host_bit_count;
    assign _8648 = host_cs_n_s2 ? _1855 : _8646;
    assign _267 = _8648;
    always @(posedge _271) begin
        if (_269)
            host_bit_count <= _1855;
        else
            host_bit_count <= _267;
    end
    assign _453 = host_bit_count == _452;
    assign _442 = _273[1:1];
    always @(posedge _271) begin
        if (_269)
            host_cs_n_s1 <= vdd;
        else
            host_cs_n_s1 <= _442;
    end
    always @(posedge _271) begin
        if (_269)
            host_cs_n_s2 <= vdd;
        else
            host_cs_n_s2 <= host_cs_n_s1;
    end
    assign _447 = ~ host_cs_n_s2;
    always @(posedge _271) begin
        if (_269)
            host_sck_prev <= _1196;
        else
            host_sck_prev <= host_sck_s2;
    end
    assign _440 = ~ host_sck_prev;
    assign vdd = 1'b1;
    assign gnd = 1'b0;
    assign _269 = clear;
    assign _271 = clock;
    assign _273 = ui_in;
    assign _431 = _273[0:0];
    always @(posedge _271) begin
        if (_269)
            host_sck_s1 <= gnd;
        else
            host_sck_s1 <= _431;
    end
    always @(posedge _271) begin
        if (_269)
            host_sck_s2 <= gnd;
        else
            host_sck_s2 <= host_sck_s1;
    end
    assign _441 = host_sck_s2 & _440;
    assign _448 = _441 & _447;
    assign _454 = _448 & _453;
    assign _8649 = _454 & _458;
    assign _8652 = _8649 & _8651;
    assign _8654 = _8652 ? _8653 : cfg_buf_ctrl;
    assign _274 = _8654;
    always @(posedge _271) begin
        if (_269)
            cfg_buf_ctrl <= _1156;
        else
            cfg_buf_ctrl <= _274;
    end
    assign _1067 = cfg_buf_ctrl[1:0];
    assign _1069 = _1067 == _1477;
    assign _1077 = _1069 & _1076;
    assign _8668 = { _1077,
                     _8656,
                     _8659,
                     _8660,
                     _8662,
                     _8665,
                     _8666,
                     _8667 };
    assign uo_out = _8668;
    assign uio_out = _404;
    assign uio_oe = _363;

endmodule
