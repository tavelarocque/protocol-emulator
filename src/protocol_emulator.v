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

    wire _240;
    wire _241;
    wire [1:0] _238;
    wire [1:0] _237;
    wire _239;
    wire _242;
    wire [1:0] _235;
    wire [1:0] _234;
    wire _236;
    wire _243;
    wire _230;
    wire _231;
    wire [1:0] _227;
    wire _229;
    wire _232;
    wire [1:0] _224;
    wire _226;
    wire _233;
    wire _220;
    wire _221;
    wire [1:0] _217;
    wire _219;
    wire _222;
    wire [1:0] _214;
    wire _216;
    wire _223;
    wire _210;
    wire _211;
    wire [1:0] _207;
    wire _209;
    wire _212;
    wire [1:0] _204;
    wire _206;
    wire _213;
    wire _200;
    wire _201;
    wire [1:0] _197;
    wire _199;
    wire _202;
    wire [1:0] _194;
    wire _196;
    wire _203;
    wire _190;
    wire _191;
    wire [1:0] _187;
    wire _189;
    wire _192;
    wire [1:0] _184;
    wire _186;
    wire _193;
    wire _180;
    wire _181;
    wire [1:0] _177;
    wire _179;
    wire _182;
    wire [1:0] _174;
    wire _176;
    wire _183;
    wire _170;
    wire _171;
    wire [1:0] _164;
    wire _166;
    wire _172;
    wire [1:0] _161;
    wire _163;
    wire _173;
    wire [7:0] _244;
    wire _283;
    wire [1:0] _280;
    wire _282;
    wire _284;
    wire _278;
    wire [1:0] _275;
    wire _277;
    wire _279;
    wire _273;
    wire [1:0] _270;
    wire _272;
    wire _274;
    wire _268;
    wire [1:0] _265;
    wire _267;
    wire _269;
    wire _263;
    wire [1:0] _260;
    wire _262;
    wire _264;
    wire _258;
    wire [1:0] _255;
    wire _257;
    wire _259;
    wire _253;
    wire [1:0] _250;
    wire _252;
    wire _254;
    wire _248;
    wire [1:0] _245;
    wire _247;
    wire _249;
    wire [7:0] _285;
    wire [15:0] _316;
    wire _626;
    wire [14:0] _625;
    wire [15:0] _627;
    wire [1:0] _608;
    wire [13:0] _601;
    wire [15:0] _609;
    wire [7:0] _596;
    wire [15:0] _600;
    wire [15:0] _595;
    wire [6:0] _587;
    wire [15:0] _591;
    wire [5:0] _585;
    wire [15:0] _586;
    wire [15:0] _584;
    wire [12:0] _581;
    wire [15:0] _582;
    wire [9:0] _561;
    wire [15:0] _565;
    wire [1:0] _559;
    wire [15:0] _560;
    wire [15:0] _537;
    wire _525;
    wire [15:0] _529;
    wire [2:0] _482;
    wire _483;
    wire _484;
    wire [15:0] _521;
    wire [15:0] _478;
    wire [15:0] _473;
    wire [10:0] _464;
    wire [15:0] _468;
    wire [15:0] _463;
    wire [15:0] _458;
    wire [15:0] _453;
    wire [15:0] _448;
    wire [15:0] _443;
    wire [15:0] _438;
    wire [15:0] _433;
    wire [15:0] _425;
    wire _413;
    wire [15:0] _417;
    wire _371;
    wire _372;
    wire [15:0] _409;
    wire [15:0] _366;
    wire [15:0] _361;
    wire [15:0] _356;
    wire [15:0] _351;
    wire [15:0] _346;
    wire [15:0] _341;
    wire [15:0] _336;
    reg [15:0] _622;
    wire [15:0] _623;
    wire [15:0] _624;
    wire [4:0] _307;
    wire _308;
    wire _309;
    wire _302;
    wire _297;
    wire _301;
    wire _303;
    wire _310;
    wire [15:0] _628;
    wire [15:0] _629;
    wire [15:0] _3;
    reg [15:0] host_miso_shift;
    wire _4636;
    wire _4635;
    wire _4633;
    wire _4634;
    wire [2:0] _4630;
    wire _4631;
    wire _4629;
    wire _4627;
    wire _4628;
    wire _4625;
    wire [9:0] _4602;
    wire [9:0] _4599;
    wire [9:0] _4600;
    wire [6:0] _636;
    wire _637;
    wire _633;
    wire _634;
    wire _635;
    wire _638;
    wire _4;
    wire _4597;
    wire _4587;
    wire _4588;
    wire _4584;
    wire _4585;
    wire [1:0] _4564;
    wire _4565;
    wire _4562;
    wire _4560;
    wire _4563;
    wire _4566;
    wire [2:0] _4539;
    wire _381;
    wire _4533;
    wire _4531;
    wire _4529;
    wire _4527;
    wire [3:0] _684;
    wire [3:0] _4497;
    wire [3:0] _4498;
    wire [1:0] _4492;
    wire [3:0] _4493;
    wire [3:0] _4489;
    wire [3:0] _4488;
    wire _4487;
    wire [3:0] _4490;
    wire _4486;
    wire [3:0] _4494;
    wire [3:0] _4495;
    wire _902;
    wire _380;
    wire _867;
    wire _866;
    wire _868;
    wire _869;
    wire _858;
    wire _860;
    wire _863;
    wire _855;
    wire _842;
    wire [2:0] _688;
    wire [15:0] _4480;
    wire [5:0] _4470;
    wire [7:0] _652;
    wire [6:0] _648;
    wire _649;
    wire _646;
    wire _650;
    wire [7:0] _653;
    wire [7:0] _5;
    reg [7:0] cfg_t0_start;
    wire [1:0] _920;
    wire [1:0] _914;
    wire [1:0] _912;
    wire _913;
    wire [1:0] _915;
    wire _910;
    wire [1:0] _916;
    wire [1:0] _917;
    wire [1:0] _918;
    wire [1:0] _919;
    wire [1:0] _921;
    wire [1:0] _6;
    wire [1:0] _7;
    reg [1:0] t0_page;
    wire [7:0] _4471;
    wire [7:0] _926;
    wire [6:0] _923;
    wire _924;
    wire _922;
    wire _925;
    wire [7:0] _927;
    wire [7:0] _8;
    reg [7:0] cfg_t0_timeout_vector;
    wire _4469;
    wire [7:0] _4472;
    wire [7:0] _4466;
    wire [7:0] _4467;
    wire [15:0] _935;
    wire [15:0] _936;
    wire [15:0] _937;
    wire [15:0] _938;
    wire [15:0] _939;
    wire [15:0] _941;
    wire [15:0] _9;
    wire [15:0] _10;
    reg [15:0] t0_wait_count;
    wire [6:0] _943;
    wire _944;
    wire _942;
    wire _945;
    wire [15:0] _946;
    wire [15:0] _11;
    reg [15:0] cfg_t0_timeout;
    wire _947;
    wire _933;
    wire _930;
    wire _929;
    wire _931;
    wire _932;
    wire _934;
    wire _948;
    wire _950;
    wire _951;
    wire _952;
    wire _954;
    wire _12;
    wire _13;
    reg t0_waiting;
    wire [15:0] _851;
    wire _853;
    wire _844;
    wire _854;
    wire _840;
    wire _838;
    wire _837;
    wire _836;
    wire _835;
    wire _834;
    wire _833;
    wire _832;
    wire _831;
    wire [2:0] _690;
    reg _839;
    wire _841;
    wire _4462;
    wire _4461;
    wire _4463;
    wire _4464;
    wire _4457;
    wire _4456;
    wire _4454;
    wire _4455;
    wire _4451;
    wire _4452;
    wire _4453;
    wire [15:0] _4436;
    wire [2:0] _4433;
    wire _4434;
    wire [15:0] _4437;
    wire _4430;
    wire [15:0] _4431;
    wire _4425;
    wire [15:0] _4426;
    wire [15:0] _4427;
    wire _4421;
    wire [15:0] _4422;
    wire [15:0] _4381;
    wire [15:0] _4380;
    wire [15:0] _4379;
    wire _4376;
    wire [15:0] _4377;
    wire [15:0] _4404;
    wire _4402;
    wire [15:0] _4405;
    wire [1:0] _4395;
    wire _4397;
    wire [15:0] _4398;
    wire _1644;
    wire [1:0] _1645;
    wire [3:0] _1646;
    wire [7:0] _1647;
    wire [15:0] _1648;
    wire [31:0] _1649;
    wire [31:0] _1010;
    wire [6:0] _956;
    wire _957;
    wire _955;
    wire _958;
    wire [15:0] _959;
    wire [15:0] _14;
    reg [15:0] cfg_t0_crc_init_lo;
    wire [6:0] _961;
    wire _962;
    wire _960;
    wire _963;
    wire [15:0] _964;
    wire [15:0] _15;
    reg [15:0] cfg_t0_crc_init_hi;
    wire [31:0] _1241;
    wire [15:0] _1238;
    wire [31:0] _1239;
    wire [31:0] _1240;
    wire [31:0] _1242;
    wire [31:0] _1243;
    wire _1236;
    wire [31:0] _1244;
    wire _1224;
    wire _1223;
    wire _1222;
    wire _1221;
    wire _1220;
    wire _1219;
    wire _1218;
    wire _1217;
    wire _1216;
    wire _1215;
    wire _1214;
    wire _1213;
    wire _1212;
    wire _1211;
    wire _1210;
    wire _1209;
    wire [4:0] _1206;
    wire [4:0] _1207;
    wire [3:0] _1208;
    reg _1225;
    wire [15:0] _1203;
    wire [15:0] _1204;
    wire _1205;
    wire _1019;
    wire _1226;
    wire _1016;
    wire _1227;
    wire [1:0] _1228;
    wire [3:0] _1229;
    wire [7:0] _1230;
    wire [15:0] _1231;
    wire [31:0] _1232;
    wire [6:0] _966;
    wire _967;
    wire _965;
    wire _968;
    wire [15:0] _969;
    wire [15:0] _16;
    reg [15:0] cfg_t0_crc_poly_lo;
    wire [6:0] _971;
    wire _972;
    wire _970;
    wire _973;
    wire [15:0] _974;
    wire [15:0] _17;
    reg [15:0] cfg_t0_crc_poly_hi;
    wire [31:0] _1015;
    wire [31:0] _1233;
    wire [30:0] _1013;
    wire [31:0] _1014;
    wire [31:0] _1234;
    wire _1006;
    wire [2:0] _1003;
    wire _1004;
    wire _1002;
    wire _1007;
    wire [2:0] _989;
    wire _990;
    wire _991;
    wire _988;
    wire _993;
    wire _994;
    wire _979;
    wire _995;
    wire _996;
    wire _997;
    wire _998;
    wire _1000;
    wire _18;
    wire _19;
    reg t0_crc_run;
    wire _1001;
    wire _1008;
    wire [31:0] _1235;
    wire [31:0] _1245;
    wire [31:0] _1246;
    wire [31:0] _1247;
    wire [31:0] _1248;
    wire [31:0] _20;
    wire [31:0] _21;
    reg [31:0] t0_crc;
    wire [31:0] _1650;
    wire [15:0] _1651;
    wire _827;
    wire [2:0] _824;
    wire _825;
    wire _826;
    wire _828;
    wire [2:0] _820;
    wire _822;
    wire _823;
    wire _829;
    wire _817;
    wire _815;
    wire _816;
    wire _818;
    wire [2:0] _810;
    wire _812;
    wire _813;
    wire _819;
    wire _807;
    wire _805;
    wire _806;
    wire _808;
    wire [2:0] _800;
    wire _802;
    wire _803;
    wire _809;
    wire _797;
    wire _795;
    wire _796;
    wire _798;
    wire [2:0] _790;
    wire _792;
    wire _793;
    wire _799;
    wire _787;
    wire _785;
    wire _786;
    wire _788;
    wire [2:0] _780;
    wire _782;
    wire _783;
    wire _789;
    wire _777;
    wire _775;
    wire _776;
    wire _778;
    wire [2:0] _771;
    wire [2:0] _770;
    wire _772;
    wire _773;
    wire _779;
    wire _767;
    wire _765;
    wire _766;
    wire _768;
    wire [2:0] _760;
    wire _762;
    wire _763;
    wire _769;
    wire _1413;
    wire _1406;
    wire _1407;
    wire _1414;
    wire _1415;
    wire _22;
    reg smp_data;
    wire _1502;
    wire _1400;
    wire _1401;
    wire _1402;
    wire _1399;
    wire _1403;
    wire _1439;
    wire _1435;
    wire _1436;
    wire [7:0] _1420;
    wire [6:0] _1417;
    wire _1418;
    wire _1416;
    wire _1419;
    wire [7:0] _1421;
    wire [7:0] _23;
    reg [7:0] cfg_smp_sync;
    wire [7:0] _1431;
    wire [6:0] _1427;
    wire [7:0] _1428;
    wire [7:0] _1425;
    wire [7:0] _1426;
    wire _1376;
    wire _1369;
    wire _1342;
    wire _1343;
    wire _1344;
    wire _1370;
    wire _1377;
    wire _1378;
    wire _1379;
    wire [7:0] _1429;
    wire [7:0] _1430;
    wire [7:0] _1432;
    wire [7:0] _1433;
    wire [7:0] _24;
    reg [7:0] smp_history;
    wire [6:0] _1393;
    wire [7:0] _1394;
    wire _1395;
    wire _1396;
    wire _1397;
    wire _1398;
    wire _1437;
    wire _1438;
    wire _1440;
    wire _1441;
    wire _25;
    reg smp_synced;
    wire _1404;
    wire _1386;
    wire [3:0] _1459;
    wire [3:0] _1454;
    wire [3:0] _1368;
    wire _1451;
    wire _1452;
    wire [3:0] _1455;
    wire _1374;
    wire _1375;
    wire [3:0] _1456;
    wire [3:0] _1363;
    wire [3:0] _1359;
    wire _1360;
    wire _1361;
    wire [3:0] _1364;
    wire _1445;
    wire _1371;
    wire _1372;
    wire _1373;
    wire _1443;
    wire _1444;
    wire _1446;
    wire _1447;
    wire _26;
    reg smp_slevel;
    wire _1351;
    wire _1352;
    wire _1356;
    wire _1357;
    wire [3:0] _1365;
    wire [3:0] _1366;
    wire [3:0] _1367;
    wire _1338;
    wire _1339;
    wire [3:0] _1457;
    wire [3:0] _1458;
    wire [3:0] _1460;
    wire [3:0] _1461;
    wire [3:0] _27;
    reg [3:0] smp_run;
    wire _1384;
    wire [2:0] _1340;
    wire _1381;
    wire _1382;
    wire _1383;
    wire _1385;
    wire _1387;
    wire _1388;
    wire [4:0] _1337;
    wire _1346;
    wire _1314;
    wire [4:0] _1284;
    wire [4:0] _1484;
    wire [4:0] _1333;
    wire [4:0] _1334;
    wire [4:0] _1286;
    wire [4:0] _1305;
    wire [4:0] _1306;
    wire _1300;
    wire _1301;
    wire _1474;
    wire [2:0] _1322;
    wire [2:0] _1470;
    wire [2:0] _1466;
    wire _1463;
    wire _1464;
    wire [2:0] _1467;
    wire [2:0] _1469;
    wire [2:0] _1471;
    wire [2:0] _1472;
    wire [2:0] _28;
    reg [2:0] smp_missed;
    wire _1296;
    wire _1319;
    wire _1320;
    wire [2:0] _1323;
    wire [2:0] _1325;
    wire _1326;
    wire [2:0] _1294;
    wire _1318;
    wire _1327;
    wire _1316;
    wire _1328;
    wire _1312;
    wire _1313;
    wire _1329;
    wire _1330;
    wire _1475;
    wire _1476;
    wire _29;
    reg smp_carrier;
    wire [14:0] _593;
    wire [14:0] _1481;
    wire [6:0] _1478;
    wire _1479;
    wire _1477;
    wire _1480;
    wire [14:0] _1482;
    wire [14:0] _30;
    reg [14:0] cfg_smp_time;
    wire [4:0] _1290;
    wire _1291;
    wire _1292;
    wire _1293;
    wire _1302;
    wire _1303;
    wire [4:0] _1308;
    wire _1309;
    wire _1310;
    wire _1278;
    wire _1311;
    wire _1331;
    wire [4:0] _1336;
    wire [4:0] _1485;
    wire [4:0] _1486;
    wire [4:0] _31;
    reg [4:0] smp_phase;
    wire _1287;
    wire _1288;
    wire [9:0] _1490;
    wire _1491;
    wire _1492;
    wire [9:0] _1494;
    wire [9:0] _1495;
    wire [9:0] _1496;
    wire [9:0] _32;
    reg [9:0] smp_pre;
    wire _1412;
    wire _1498;
    wire _1261;
    wire _1260;
    wire _1259;
    wire _1258;
    wire _1257;
    wire _1256;
    wire _1255;
    wire _1254;
    reg _1262;
    reg smp_fall;
    reg smp_mid;
    wire _1499;
    wire _1500;
    wire _33;
    reg smp_last;
    wire _1276;
    wire _1275;
    wire _1274;
    wire _1273;
    wire _1272;
    wire _1271;
    wire _1270;
    wire _1269;
    reg _1277;
    wire _1282;
    wire _1289;
    wire _1315;
    wire _1347;
    wire _1389;
    wire _1405;
    wire _1501;
    wire [9:0] _1250;
    wire _1252;
    wire _1253;
    wire _1503;
    wire _1504;
    wire _34;
    reg smp_strobe;
    wire _748;
    wire _747;
    wire _746;
    wire [1:0] _745;
    reg _749;
    wire _743;
    wire _742;
    wire _741;
    wire [1:0] _740;
    reg _744;
    wire _738;
    wire _737;
    wire _736;
    wire [1:0] _735;
    reg _739;
    wire _733;
    wire _732;
    wire _731;
    wire [1:0] _730;
    reg _734;
    wire _728;
    wire _727;
    wire _726;
    wire [1:0] _725;
    reg _729;
    wire _723;
    wire _722;
    wire _721;
    wire [1:0] _720;
    reg _724;
    wire _718;
    wire _717;
    wire _716;
    wire [1:0] _715;
    reg _719;
    wire _713;
    wire [7:0] _168;
    wire _4327;
    wire _4326;
    wire _4325;
    wire _4324;
    wire _4323;
    wire _4322;
    wire _4321;
    wire _4320;
    reg _4328;
    wire _4319;
    wire [3:0] _4317;
    wire [2:0] _4314;
    wire [3:0] _4315;
    wire _4318;
    wire _4329;
    wire _4310;
    wire _4309;
    wire _4308;
    wire _4307;
    wire _4306;
    wire _4305;
    wire _4304;
    wire _4303;
    reg _4311;
    wire _4302;
    wire [3:0] _4300;
    wire [2:0] _4297;
    wire [3:0] _4298;
    wire _4301;
    wire _4312;
    wire _4293;
    wire _4292;
    wire _4291;
    wire _4290;
    wire _4289;
    wire _4288;
    wire _4287;
    wire _4286;
    reg _4294;
    wire _4285;
    wire [3:0] _4283;
    wire [2:0] _4280;
    wire [3:0] _4281;
    wire _4284;
    wire _4295;
    wire _4276;
    wire _4275;
    wire _4274;
    wire _4273;
    wire _4272;
    wire _4271;
    wire _4270;
    wire _4269;
    reg _4277;
    wire _4268;
    wire [3:0] _4266;
    wire [2:0] _4263;
    wire [3:0] _4264;
    wire _4267;
    wire _4278;
    wire _4259;
    wire _4258;
    wire _4257;
    wire _4256;
    wire _4255;
    wire _4254;
    wire _4253;
    wire _4252;
    reg _4260;
    wire _4251;
    wire [3:0] _4249;
    wire [2:0] _4246;
    wire [3:0] _4247;
    wire _4250;
    wire _4261;
    wire _4242;
    wire _4241;
    wire _4240;
    wire _4239;
    wire _4238;
    wire _4237;
    wire _4236;
    wire _4235;
    reg _4243;
    wire _4234;
    wire [3:0] _4232;
    wire [2:0] _4229;
    wire [3:0] _4230;
    wire _4233;
    wire _4244;
    wire _4225;
    wire _4224;
    wire _4223;
    wire _4222;
    wire _4221;
    wire _4220;
    wire _4219;
    wire _4218;
    reg _4226;
    wire _4217;
    wire [3:0] _4215;
    wire [2:0] _4212;
    wire [3:0] _4213;
    wire _4216;
    wire _4227;
    wire _4208;
    wire _4207;
    wire _4206;
    wire _4205;
    wire _4204;
    wire _4203;
    wire _4202;
    wire [1:0] _4195;
    wire [3:0] _4196;
    wire [2:0] _4191;
    wire [3:0] _4192;
    wire _4189;
    wire [3:0] _4193;
    wire _4188;
    wire [3:0] _4197;
    wire [2:0] _4185;
    wire [2:0] _4186;
    wire _4187;
    wire [3:0] _4199;
    wire [7:0] _4200;
    wire _4201;
    reg _4209;
    wire _4177;
    wire _4176;
    wire _4175;
    wire _4174;
    wire _4173;
    wire _4172;
    wire _4171;
    wire _4170;
    reg _4178;
    wire _4169;
    wire [2:0] _4166;
    wire [4:0] _4167;
    wire _4168;
    wire _4179;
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
    wire [2:0] _4150;
    wire [4:0] _4151;
    wire _4152;
    wire _4163;
    wire _4145;
    wire _4144;
    wire _4143;
    wire _4142;
    wire _4141;
    wire _4140;
    wire _4139;
    wire _4138;
    reg _4146;
    wire _4137;
    wire [2:0] _4134;
    wire [4:0] _4135;
    wire _4136;
    wire _4147;
    wire _4129;
    wire _4128;
    wire _4127;
    wire _4126;
    wire _4125;
    wire _4124;
    wire _4123;
    wire _4122;
    reg _4130;
    wire _4121;
    wire [2:0] _4118;
    wire [4:0] _4119;
    wire _4120;
    wire _4131;
    wire _4113;
    wire _4112;
    wire _4111;
    wire _4110;
    wire _4109;
    wire _4108;
    wire _4107;
    wire _4106;
    reg _4114;
    wire _4105;
    wire [2:0] _4102;
    wire [4:0] _4103;
    wire _4104;
    wire _4115;
    wire _4097;
    wire _4096;
    wire _4095;
    wire _4094;
    wire _4093;
    wire _4092;
    wire _4091;
    wire _4090;
    reg _4098;
    wire _4089;
    wire [2:0] _4086;
    wire [4:0] _4087;
    wire _4088;
    wire _4099;
    wire _4081;
    wire _4080;
    wire _4079;
    wire _4078;
    wire _4077;
    wire _4076;
    wire _4075;
    wire _4074;
    reg _4082;
    wire _4073;
    wire [2:0] _4070;
    wire [4:0] _4071;
    wire _4072;
    wire _4083;
    wire _4065;
    wire _4064;
    wire _4063;
    wire _4062;
    wire _4061;
    wire _4060;
    wire _4059;
    wire _4058;
    reg _4066;
    wire _4057;
    wire [2:0] _4054;
    wire [4:0] _4055;
    wire _4056;
    wire _4067;
    wire [7:0] _4180;
    wire _4047;
    wire _4046;
    wire _4045;
    wire _4044;
    wire _4043;
    wire _4042;
    wire _4041;
    wire _4040;
    reg _4048;
    wire _4039;
    wire [2:0] _4036;
    wire [3:0] _4037;
    wire _4038;
    wire _4049;
    wire _4032;
    wire _4031;
    wire _4030;
    wire _4029;
    wire _4028;
    wire _4027;
    wire _4026;
    wire _4025;
    reg _4033;
    wire _4024;
    wire [2:0] _4021;
    wire [3:0] _4022;
    wire _4023;
    wire _4034;
    wire _4017;
    wire _4016;
    wire _4015;
    wire _4014;
    wire _4013;
    wire _4012;
    wire _4011;
    wire _4010;
    reg _4018;
    wire _4009;
    wire [2:0] _4006;
    wire [3:0] _4007;
    wire _4008;
    wire _4019;
    wire _4002;
    wire _4001;
    wire _4000;
    wire _3999;
    wire _3998;
    wire _3997;
    wire _3996;
    wire _3995;
    reg _4003;
    wire _3994;
    wire [2:0] _3991;
    wire [3:0] _3992;
    wire _3993;
    wire _4004;
    wire _3987;
    wire _3986;
    wire _3985;
    wire _3984;
    wire _3983;
    wire _3982;
    wire _3981;
    wire _3980;
    reg _3988;
    wire _3979;
    wire [2:0] _3976;
    wire [3:0] _3977;
    wire _3978;
    wire _3989;
    wire _3972;
    wire _3971;
    wire _3970;
    wire _3969;
    wire _3968;
    wire _3967;
    wire _3966;
    wire _3965;
    reg _3973;
    wire _3964;
    wire [2:0] _3961;
    wire [3:0] _3962;
    wire _3963;
    wire _3974;
    wire _3957;
    wire _3956;
    wire _3955;
    wire _3954;
    wire _3953;
    wire _3952;
    wire _3951;
    wire _3950;
    reg _3958;
    wire _3949;
    wire [2:0] _3946;
    wire [3:0] _3947;
    wire _3948;
    wire _3959;
    wire _3942;
    wire _3941;
    wire _3940;
    wire _3939;
    wire _3938;
    wire _3937;
    wire _3936;
    wire _3935;
    reg _3943;
    wire _3934;
    wire [3:0] _3932;
    wire [7:0] _451;
    wire [7:0] _1509;
    wire [6:0] _1506;
    wire _1507;
    wire _1505;
    wire _1508;
    wire [7:0] _1510;
    wire [7:0] _35;
    reg [7:0] cfg_t1_out_cfg;
    wire [2:0] _3929;
    wire [2:0] _3930;
    wire [3:0] _3931;
    wire _3933;
    wire _3944;
    wire [7:0] _4050;
    wire _3923;
    wire _3922;
    wire _3921;
    wire _3920;
    wire _3919;
    wire _3918;
    wire _3917;
    wire _3916;
    reg _3924;
    wire _3915;
    wire [2:0] _3912;
    wire [3:0] _3913;
    wire _3914;
    wire _3925;
    wire _3908;
    wire _3907;
    wire _3906;
    wire _3905;
    wire _3904;
    wire _3903;
    wire _3902;
    wire _3901;
    reg _3909;
    wire _3900;
    wire [2:0] _3897;
    wire [3:0] _3898;
    wire _3899;
    wire _3910;
    wire _3893;
    wire _3892;
    wire _3891;
    wire _3890;
    wire _3889;
    wire _3888;
    wire _3887;
    wire _3886;
    reg _3894;
    wire _3885;
    wire [2:0] _3882;
    wire [3:0] _3883;
    wire _3884;
    wire _3895;
    wire _3878;
    wire _3877;
    wire _3876;
    wire _3875;
    wire _3874;
    wire _3873;
    wire _3872;
    wire _3871;
    reg _3879;
    wire _3870;
    wire [2:0] _3867;
    wire [3:0] _3868;
    wire _3869;
    wire _3880;
    wire _3863;
    wire _3862;
    wire _3861;
    wire _3860;
    wire _3859;
    wire _3858;
    wire _3857;
    wire _3856;
    reg _3864;
    wire _3855;
    wire [2:0] _3852;
    wire [3:0] _3853;
    wire _3854;
    wire _3865;
    wire _3848;
    wire _3847;
    wire _3846;
    wire _3845;
    wire _3844;
    wire _3843;
    wire _3842;
    wire _3841;
    reg _3849;
    wire _3840;
    wire [2:0] _3837;
    wire [3:0] _3838;
    wire _3839;
    wire _3850;
    wire _3833;
    wire _3832;
    wire _3831;
    wire _3830;
    wire _3829;
    wire _3828;
    wire _3827;
    wire _3826;
    reg _3834;
    wire _3825;
    wire [2:0] _3822;
    wire [3:0] _3823;
    wire _3824;
    wire _3835;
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
    wire [3:0] _3808;
    wire [7:0] _1515;
    wire [6:0] _1512;
    wire _1513;
    wire _1511;
    wire _1514;
    wire [7:0] _1516;
    wire [7:0] _36;
    reg [7:0] cfg_t1_set_cfg;
    wire [2:0] _3805;
    wire [2:0] _3806;
    wire [3:0] _3807;
    wire _3809;
    wire _3820;
    wire [7:0] _3926;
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
    wire [3:0] _2285;
    wire [2:0] _2282;
    wire [3:0] _2283;
    wire _2286;
    wire _2297;
    wire _2278;
    wire _2277;
    wire _2276;
    wire _2275;
    wire _2274;
    wire _2273;
    wire _2272;
    wire _2271;
    reg _2279;
    wire _2270;
    wire [3:0] _2268;
    wire [2:0] _2265;
    wire [3:0] _2266;
    wire _2269;
    wire _2280;
    wire _2261;
    wire _2260;
    wire _2259;
    wire _2258;
    wire _2257;
    wire _2256;
    wire _2255;
    wire _2254;
    reg _2262;
    wire _2253;
    wire [3:0] _2251;
    wire [2:0] _2248;
    wire [3:0] _2249;
    wire _2252;
    wire _2263;
    wire _2244;
    wire _2243;
    wire _2242;
    wire _2241;
    wire _2240;
    wire _2239;
    wire _2238;
    wire _2237;
    reg _2245;
    wire _2236;
    wire [3:0] _2234;
    wire [2:0] _2231;
    wire [3:0] _2232;
    wire _2235;
    wire _2246;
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
    wire [3:0] _2217;
    wire [2:0] _2214;
    wire [3:0] _2215;
    wire _2218;
    wire _2229;
    wire _2210;
    wire _2209;
    wire _2208;
    wire _2207;
    wire _2206;
    wire _2205;
    wire _2204;
    wire _2203;
    reg _2211;
    wire _2202;
    wire [3:0] _2200;
    wire [2:0] _2197;
    wire [3:0] _2198;
    wire _2201;
    wire _2212;
    wire _2193;
    wire _2192;
    wire _2191;
    wire _2190;
    wire _2189;
    wire _2188;
    wire _2187;
    wire _2186;
    reg _2194;
    wire _2185;
    wire [3:0] _2183;
    wire [2:0] _2180;
    wire [3:0] _2181;
    wire _2184;
    wire _2195;
    wire _2176;
    wire _2175;
    wire _2174;
    wire _2173;
    wire _2172;
    wire _2171;
    wire _2170;
    wire [1:0] _2163;
    wire [3:0] _2164;
    wire [2:0] _2159;
    wire [3:0] _2160;
    wire [3:0] _2157;
    wire _2156;
    wire [3:0] _2161;
    wire _2155;
    wire [3:0] _2165;
    wire [2:0] _2152;
    wire [2:0] _2153;
    wire _2154;
    wire [3:0] _2167;
    wire [7:0] _2168;
    wire _2169;
    reg _2177;
    wire _2144;
    wire _2143;
    wire _2142;
    wire _2141;
    wire _2140;
    wire _2139;
    wire _2138;
    wire _2137;
    reg _2145;
    wire _2136;
    wire [2:0] _2133;
    wire [4:0] _2134;
    wire _2135;
    wire _2146;
    wire _2128;
    wire _2127;
    wire _2126;
    wire _2125;
    wire _2124;
    wire _2123;
    wire _2122;
    wire _2121;
    reg _2129;
    wire _2120;
    wire [2:0] _2117;
    wire [4:0] _2118;
    wire _2119;
    wire _2130;
    wire _2112;
    wire _2111;
    wire _2110;
    wire _2109;
    wire _2108;
    wire _2107;
    wire _2106;
    wire _2105;
    reg _2113;
    wire _2104;
    wire [2:0] _2101;
    wire [4:0] _2102;
    wire _2103;
    wire _2114;
    wire _2096;
    wire _2095;
    wire _2094;
    wire _2093;
    wire _2092;
    wire _2091;
    wire _2090;
    wire _2089;
    reg _2097;
    wire _2088;
    wire [2:0] _2085;
    wire [4:0] _2086;
    wire _2087;
    wire _2098;
    wire _2080;
    wire _2079;
    wire _2078;
    wire _2077;
    wire _2076;
    wire _2075;
    wire _2074;
    wire _2073;
    reg _2081;
    wire _2072;
    wire [2:0] _2069;
    wire [4:0] _2070;
    wire _2071;
    wire _2082;
    wire _2064;
    wire _2063;
    wire _2062;
    wire _2061;
    wire _2060;
    wire _2059;
    wire _2058;
    wire _2057;
    reg _2065;
    wire _2056;
    wire [2:0] _2053;
    wire [4:0] _2054;
    wire _2055;
    wire _2066;
    wire _2048;
    wire _2047;
    wire _2046;
    wire _2045;
    wire _2044;
    wire _2043;
    wire _2042;
    wire _2041;
    reg _2049;
    wire _2040;
    wire [2:0] _2037;
    wire [4:0] _2038;
    wire _2039;
    wire _2050;
    wire _2032;
    wire _2031;
    wire _2030;
    wire _2029;
    wire _2028;
    wire _2027;
    wire _2026;
    wire [15:0] _1076;
    wire [31:0] _1077;
    wire [23:0] _1072;
    wire [31:0] _1073;
    wire [27:0] _1068;
    wire [31:0] _1069;
    wire [29:0] _1064;
    wire [31:0] _1065;
    wire [30:0] _1060;
    wire [31:0] _1061;
    wire [31:0] _1058;
    wire _1056;
    wire [31:0] _1062;
    wire _1055;
    wire [31:0] _1066;
    wire _1054;
    wire [31:0] _1070;
    wire _1053;
    wire [31:0] _1074;
    wire [4:0] _1050;
    wire [4:0] _1051;
    wire _1052;
    wire [31:0] _1078;
    wire [15:0] _1079;
    wire [15:0] _1709;
    wire [31:0] _1711;
    wire [23:0] _1705;
    wire [31:0] _1707;
    wire [27:0] _1701;
    wire [31:0] _1703;
    wire [29:0] _1697;
    wire [31:0] _1699;
    wire [30:0] _1693;
    wire [31:0] _1695;
    wire [31:0] _1692;
    wire _1690;
    wire [31:0] _1696;
    wire _1689;
    wire [31:0] _1700;
    wire _1688;
    wire [31:0] _1704;
    wire _1687;
    wire [31:0] _1708;
    wire _1686;
    wire [31:0] _1712;
    wire [15:0] _1713;
    wire [15:0] _1682;
    wire [31:0] _1683;
    wire [23:0] _1678;
    wire [31:0] _1679;
    wire [27:0] _1674;
    wire [31:0] _1675;
    wire [29:0] _1670;
    wire [31:0] _1671;
    wire [30:0] _1666;
    wire [31:0] _1667;
    wire [31:0] _1664;
    wire _1662;
    wire [31:0] _1668;
    wire _1661;
    wire [31:0] _1672;
    wire _1660;
    wire [31:0] _1676;
    wire _1659;
    wire [31:0] _1680;
    wire _1658;
    wire [31:0] _1684;
    wire [15:0] _1685;
    wire [15:0] _1714;
    wire [15:0] _1715;
    wire [15:0] _1656;
    wire _1637;
    wire [15:0] _1653;
    wire [15:0] _1654;
    wire _1636;
    wire [15:0] _1655;
    wire _1635;
    wire [15:0] _1657;
    wire _1634;
    wire [15:0] _1716;
    wire _1629;
    wire _1630;
    reg [15:0] t0_tx_mem_3;
    wire _1623;
    wire _1624;
    reg [15:0] t0_tx_mem_2;
    wire _1617;
    wire _1618;
    reg [15:0] t0_tx_mem_1;
    wire [1:0] _1541;
    wire [1:0] _1542;
    wire [1:0] _37;
    reg [1:0] t0_tx_wr;
    wire _1611;
    wire _1612;
    wire [15:0] _1607;
    reg [15:0] t0_tx_mem_0;
    wire [1:0] _1549;
    wire [1:0] _1550;
    wire [1:0] _38;
    reg [1:0] t0_tx_rd;
    reg [15:0] _1632;
    wire _1543;
    wire _1555;
    wire _1552;
    wire _1553;
    wire _1554;
    wire _1556;
    wire _1574;
    wire _1577;
    wire _39;
    wire _1544;
    wire [2:0] _1582;
    wire _1534;
    wire _1535;
    wire _1528;
    wire _1526;
    wire _1529;
    wire _1530;
    wire [6:0] _1522;
    wire _1523;
    wire _1521;
    wire _1524;
    wire _1531;
    wire _1519;
    wire _1520;
    wire _1532;
    wire _1536;
    wire [2:0] _1579;
    wire [2:0] _1580;
    wire [2:0] _1583;
    wire [2:0] _40;
    reg [2:0] t0_tx_level;
    wire _862;
    wire _1572;
    wire [4:0] _1566;
    wire [5:0] _1563;
    wire [5:0] _1562;
    wire [5:0] _1564;
    wire [5:0] _1561;
    wire _1565;
    wire [4:0] _1568;
    wire _1569;
    wire _1570;
    wire _1558;
    wire _1559;
    wire _1560;
    wire _1571;
    wire _1573;
    wire [4:0] _1601;
    wire [4:0] _1598;
    wire _1592;
    wire [4:0] _1594;
    wire [4:0] _1595;
    wire _1590;
    wire [4:0] _1596;
    wire _1589;
    wire [4:0] _1599;
    wire _1587;
    wire [4:0] _1602;
    wire [4:0] _1585;
    wire [4:0] _1603;
    wire [4:0] _1604;
    wire [4:0] _1605;
    wire [4:0] _1606;
    wire [4:0] _41;
    wire [4:0] _42;
    reg [4:0] t0_osr_count;
    wire _878;
    wire _879;
    wire _873;
    wire _872;
    wire _874;
    wire _880;
    wire _1575;
    wire _1576;
    wire [15:0] _1633;
    wire [15:0] _1717;
    wire [15:0] _1718;
    wire [15:0] _1719;
    wire [15:0] _1721;
    wire [15:0] _43;
    wire [15:0] _44;
    reg [15:0] t0_osr;
    wire [15:0] _1049;
    wire _1017;
    wire [15:0] _1080;
    wire _2025;
    reg _2033;
    wire _2024;
    wire [2:0] _2021;
    wire [4:0] _2022;
    wire _2023;
    wire _2034;
    wire [7:0] _2147;
    wire _2014;
    wire _2013;
    wire _2012;
    wire _2011;
    wire _2010;
    wire _2009;
    wire _2008;
    wire _2007;
    reg _2015;
    wire _2006;
    wire [2:0] _2003;
    wire [3:0] _2004;
    wire _2005;
    wire _2016;
    wire _1999;
    wire _1998;
    wire _1997;
    wire _1996;
    wire _1995;
    wire _1994;
    wire _1993;
    wire _1992;
    reg _2000;
    wire _1991;
    wire [2:0] _1988;
    wire [3:0] _1989;
    wire _1990;
    wire _2001;
    wire _1984;
    wire _1983;
    wire _1982;
    wire _1981;
    wire _1980;
    wire _1979;
    wire _1978;
    wire _1977;
    reg _1985;
    wire _1976;
    wire [2:0] _1973;
    wire [3:0] _1974;
    wire _1975;
    wire _1986;
    wire _1969;
    wire _1968;
    wire _1967;
    wire _1966;
    wire _1965;
    wire _1964;
    wire _1963;
    wire _1962;
    reg _1970;
    wire _1961;
    wire [2:0] _1958;
    wire [3:0] _1959;
    wire _1960;
    wire _1971;
    wire _1954;
    wire _1953;
    wire _1952;
    wire _1951;
    wire _1950;
    wire _1949;
    wire _1948;
    wire _1947;
    reg _1955;
    wire _1946;
    wire [2:0] _1943;
    wire [3:0] _1944;
    wire _1945;
    wire _1956;
    wire _1939;
    wire _1938;
    wire _1937;
    wire _1936;
    wire _1935;
    wire _1934;
    wire _1933;
    wire _1932;
    reg _1940;
    wire _1931;
    wire [2:0] _1928;
    wire [3:0] _1929;
    wire _1930;
    wire _1941;
    wire _1924;
    wire _1923;
    wire _1922;
    wire _1921;
    wire _1920;
    wire _1919;
    wire _1918;
    wire _1917;
    reg _1925;
    wire _1916;
    wire [2:0] _1913;
    wire [3:0] _1914;
    wire _1915;
    wire _1926;
    wire _1909;
    wire _1908;
    wire _1907;
    wire _1906;
    wire _1905;
    wire _1904;
    wire _1903;
    wire _1902;
    reg _1910;
    wire _1901;
    wire [3:0] _1899;
    wire [7:0] _1726;
    wire [6:0] _1723;
    wire _1724;
    wire _1722;
    wire _1725;
    wire [7:0] _1727;
    wire [7:0] _45;
    reg [7:0] cfg_t0_out_cfg;
    wire [2:0] _1896;
    wire [2:0] _1897;
    wire [3:0] _1898;
    wire _1900;
    wire _1911;
    wire [7:0] _2017;
    wire _1890;
    wire _1889;
    wire _1888;
    wire _1887;
    wire _1886;
    wire _1885;
    wire _1884;
    wire _1883;
    reg _1891;
    wire _1882;
    wire [2:0] _1879;
    wire [3:0] _1880;
    wire _1881;
    wire _1892;
    wire _1875;
    wire _1874;
    wire _1873;
    wire _1872;
    wire _1871;
    wire _1870;
    wire _1869;
    wire _1868;
    reg _1876;
    wire _1867;
    wire [2:0] _1864;
    wire [3:0] _1865;
    wire _1866;
    wire _1877;
    wire _1860;
    wire _1859;
    wire _1858;
    wire _1857;
    wire _1856;
    wire _1855;
    wire _1854;
    wire _1853;
    reg _1861;
    wire _1852;
    wire [2:0] _1849;
    wire [3:0] _1850;
    wire _1851;
    wire _1862;
    wire _1845;
    wire _1844;
    wire _1843;
    wire _1842;
    wire _1841;
    wire _1840;
    wire _1839;
    wire _1838;
    reg _1846;
    wire _1837;
    wire [2:0] _1834;
    wire [3:0] _1835;
    wire _1836;
    wire _1847;
    wire _1830;
    wire _1829;
    wire _1828;
    wire _1827;
    wire _1826;
    wire _1825;
    wire _1824;
    wire _1823;
    reg _1831;
    wire _1822;
    wire [2:0] _1819;
    wire [3:0] _1820;
    wire _1821;
    wire _1832;
    wire _1815;
    wire _1814;
    wire _1813;
    wire _1812;
    wire _1811;
    wire _1810;
    wire _1809;
    wire _1808;
    reg _1816;
    wire _1807;
    wire [2:0] _1804;
    wire [3:0] _1805;
    wire _1806;
    wire _1817;
    wire _1800;
    wire _1799;
    wire _1798;
    wire _1797;
    wire _1796;
    wire _1795;
    wire _1794;
    wire _1793;
    reg _1801;
    wire _1792;
    wire [2:0] _1789;
    wire [3:0] _1790;
    wire _1791;
    wire _1802;
    wire _1785;
    wire _1784;
    wire _1783;
    wire _1782;
    wire _1781;
    wire _1780;
    wire _1779;
    wire _1778;
    reg _1786;
    wire _1774;
    wire [3:0] _1772;
    wire [7:0] _1732;
    wire [6:0] _1729;
    wire _1730;
    wire _1728;
    wire _1731;
    wire [7:0] _1733;
    wire [7:0] _46;
    reg [7:0] cfg_t0_set_cfg;
    wire [2:0] _1769;
    wire [2:0] _1770;
    wire [3:0] _1771;
    wire _1773;
    wire _1787;
    wire [7:0] _1893;
    wire _1766;
    wire _1763;
    wire _1764;
    wire _1767;
    wire [7:0] _1894;
    wire _1759;
    wire _1760;
    wire _1756;
    wire _1757;
    wire _1761;
    wire [7:0] _2018;
    wire [1:0] _1751;
    wire _1753;
    wire _1749;
    wire _1750;
    wire _1754;
    wire [7:0] _2148;
    wire _2149;
    wire [1:0] _1745;
    wire [3:0] _1746;
    wire [5:0] _1738;
    wire [6:0] _1735;
    wire _1736;
    wire _1734;
    wire _1737;
    wire [5:0] _1739;
    wire [5:0] _47;
    reg [5:0] cfg_t0_sideset;
    wire [2:0] _1741;
    wire [2:0] _1742;
    wire [3:0] _1743;
    wire _1747;
    wire _2178;
    wire [7:0] _2298;
    wire [7:0] _2299;
    wire [7:0] _2300;
    wire [7:0] _2301;
    wire [7:0] _48;
    wire _3802;
    wire _3799;
    wire _3800;
    wire _3803;
    wire [7:0] _3927;
    wire _3795;
    wire _3796;
    wire _3792;
    wire _3793;
    wire _3797;
    wire [7:0] _4051;
    wire [1:0] _3787;
    wire _3789;
    wire _3785;
    wire _3786;
    wire _3790;
    wire [7:0] _4181;
    wire _4182;
    wire [3:0] _3782;
    wire [2:0] _3778;
    wire [2:0] _3779;
    wire [3:0] _3780;
    wire _3783;
    wire _4210;
    wire [7:0] _4330;
    wire [3:0] _3755;
    wire [1:0] _3749;
    wire [3:0] _3750;
    wire _3744;
    wire [3:0] _3747;
    wire [5:0] _2306;
    wire [6:0] _2303;
    wire _2304;
    wire _2302;
    wire _2305;
    wire [5:0] _2307;
    wire [5:0] _49;
    reg [5:0] cfg_t1_sideset;
    wire [1:0] _3742;
    wire _3743;
    wire [3:0] _3751;
    wire [3:0] _3741;
    wire [3:0] _3752;
    wire _2415;
    wire _2380;
    wire _2379;
    wire _2381;
    wire _2382;
    wire _2371;
    wire _2373;
    wire _2376;
    wire _2368;
    wire _2355;
    wire [5:0] _3732;
    wire [1:0] _3731;
    wire [7:0] _3733;
    wire [5:0] _3722;
    wire [7:0] _2312;
    wire [6:0] _2309;
    wire _2310;
    wire _2308;
    wire _2311;
    wire [7:0] _2313;
    wire [7:0] _50;
    reg [7:0] cfg_t1_start;
    wire [1:0] _2433;
    wire [1:0] _2427;
    wire _2426;
    wire [1:0] _2428;
    wire _2423;
    wire [1:0] _2429;
    wire [1:0] _2430;
    wire [1:0] _2431;
    wire [1:0] _2432;
    wire [1:0] _2434;
    wire [1:0] _51;
    wire [1:0] _52;
    reg [1:0] t1_page;
    wire [7:0] _3723;
    wire [7:0] _2439;
    wire [6:0] _2436;
    wire _2437;
    wire _2435;
    wire _2438;
    wire [7:0] _2440;
    wire [7:0] _53;
    reg [7:0] cfg_t1_timeout_vector;
    wire _3721;
    wire [7:0] _3724;
    wire [7:0] _3719;
    wire [15:0] _2449;
    wire [15:0] _2450;
    wire [15:0] _2451;
    wire [15:0] _2452;
    wire [15:0] _2454;
    wire [15:0] _54;
    wire [15:0] _55;
    reg [15:0] t1_wait_count;
    wire [6:0] _2456;
    wire _2457;
    wire _2455;
    wire _2458;
    wire [15:0] _2459;
    wire [15:0] _56;
    reg [15:0] cfg_t1_timeout;
    wire _2446;
    wire _2443;
    wire _2442;
    wire _2444;
    wire _2445;
    wire _2447;
    wire _2461;
    wire _2463;
    wire _2464;
    wire _2465;
    wire _2467;
    wire _57;
    wire _58;
    reg t1_waiting;
    wire [15:0] _2364;
    wire _2366;
    wire _2357;
    wire _2367;
    wire _2353;
    wire _2351;
    wire _2350;
    wire _2349;
    wire _2348;
    wire _2347;
    wire _2346;
    wire _2345;
    wire _2344;
    wire [2:0] _2343;
    reg _2352;
    wire _2354;
    wire _3714;
    wire _3713;
    wire _3715;
    wire _3716;
    wire _3709;
    wire _3708;
    wire _3706;
    wire _3707;
    wire _3703;
    wire _3704;
    wire _3705;
    wire [15:0] _3688;
    wire _3686;
    wire [15:0] _3689;
    wire _3682;
    wire [15:0] _3683;
    wire _3677;
    wire [15:0] _3678;
    wire [15:0] _3679;
    wire _3673;
    wire [15:0] _3674;
    wire [15:0] _3630;
    wire [15:0] _3629;
    wire [15:0] _3628;
    wire _3625;
    wire [15:0] _3626;
    wire [15:0] _3656;
    wire _3654;
    wire [15:0] _3657;
    wire [1:0] _3647;
    wire _3649;
    wire [15:0] _3650;
    wire _3470;
    wire [1:0] _3471;
    wire [3:0] _3472;
    wire [7:0] _3473;
    wire [15:0] _3474;
    wire [31:0] _3475;
    wire [6:0] _2469;
    wire _2470;
    wire _2468;
    wire _2471;
    wire [15:0] _2472;
    wire [15:0] _59;
    reg [15:0] cfg_t1_crc_init_lo;
    wire [6:0] _2474;
    wire _2475;
    wire _2473;
    wire _2476;
    wire [15:0] _2477;
    wire [15:0] _60;
    reg [15:0] cfg_t1_crc_init_hi;
    wire [31:0] _2754;
    wire [15:0] _2751;
    wire [31:0] _2752;
    wire [31:0] _2753;
    wire [31:0] _2755;
    wire [31:0] _2756;
    wire _2749;
    wire [31:0] _2757;
    wire _2737;
    wire _2736;
    wire _2735;
    wire _2734;
    wire _2733;
    wire _2732;
    wire _2731;
    wire _2730;
    wire _2729;
    wire _2728;
    wire _2727;
    wire _2726;
    wire _2725;
    wire _2724;
    wire _2723;
    wire _2722;
    wire [4:0] _2720;
    wire [3:0] _2721;
    reg _2738;
    wire [15:0] _2716;
    wire [15:0] _2589;
    wire [31:0] _2590;
    wire [23:0] _2585;
    wire [31:0] _2586;
    wire [27:0] _2581;
    wire [31:0] _2582;
    wire [29:0] _2577;
    wire [31:0] _2578;
    wire [30:0] _2573;
    wire [31:0] _2574;
    wire [31:0] _2571;
    wire _2569;
    wire [31:0] _2575;
    wire _2568;
    wire [31:0] _2579;
    wire _2567;
    wire [31:0] _2583;
    wire _2566;
    wire [31:0] _2587;
    wire [4:0] _2564;
    wire _2565;
    wire [31:0] _2591;
    wire [15:0] _2592;
    wire [15:0] _2562;
    wire [15:0] _2593;
    wire [15:0] _2717;
    wire _2718;
    wire _2532;
    wire _2739;
    wire _2529;
    wire _2740;
    wire [1:0] _2741;
    wire [3:0] _2742;
    wire [7:0] _2743;
    wire [15:0] _2744;
    wire [31:0] _2745;
    wire [6:0] _2479;
    wire _2480;
    wire _2478;
    wire _2481;
    wire [15:0] _2482;
    wire [15:0] _61;
    reg [15:0] cfg_t1_crc_poly_lo;
    wire [6:0] _2484;
    wire _2485;
    wire _2483;
    wire _2486;
    wire [15:0] _2487;
    wire [15:0] _62;
    reg [15:0] cfg_t1_crc_poly_hi;
    wire [31:0] _2528;
    wire [31:0] _2746;
    wire [30:0] _2526;
    wire [31:0] _2527;
    wire [31:0] _2747;
    wire _2519;
    wire _2517;
    wire _2515;
    wire _2520;
    wire _2503;
    wire _2504;
    wire _2501;
    wire _2506;
    wire _2507;
    wire _2492;
    wire _2508;
    wire _2509;
    wire _2510;
    wire _2511;
    wire _2513;
    wire _63;
    wire _64;
    reg t1_crc_run;
    wire _2514;
    wire _2521;
    wire [31:0] _2748;
    wire [31:0] _2758;
    wire [31:0] _2759;
    wire [31:0] _2760;
    wire [31:0] _2761;
    wire [31:0] _65;
    wire [31:0] _66;
    reg [31:0] t1_crc;
    wire [31:0] _3476;
    wire [15:0] _3477;
    wire [15:0] _3535;
    wire [31:0] _3537;
    wire [23:0] _3531;
    wire [31:0] _3533;
    wire [27:0] _3527;
    wire [31:0] _3529;
    wire [29:0] _3523;
    wire [31:0] _3525;
    wire [30:0] _3519;
    wire [31:0] _3521;
    wire [31:0] _3518;
    wire _3516;
    wire [31:0] _3522;
    wire _3515;
    wire [31:0] _3526;
    wire _3514;
    wire [31:0] _3530;
    wire _3513;
    wire [31:0] _3534;
    wire _3512;
    wire [31:0] _3538;
    wire [15:0] _3539;
    wire [15:0] _3508;
    wire [31:0] _3509;
    wire [23:0] _3504;
    wire [31:0] _3505;
    wire [27:0] _3500;
    wire [31:0] _3501;
    wire [29:0] _3496;
    wire [31:0] _3497;
    wire [30:0] _3492;
    wire [31:0] _3493;
    wire [31:0] _3490;
    wire _3488;
    wire [31:0] _3494;
    wire _3487;
    wire [31:0] _3498;
    wire _3486;
    wire [31:0] _3502;
    wire _3485;
    wire [31:0] _3506;
    wire _3484;
    wire [31:0] _3510;
    wire [15:0] _3511;
    wire _2530;
    wire [15:0] _3540;
    wire [15:0] _3541;
    wire [15:0] _3482;
    wire _3466;
    wire [15:0] _3479;
    wire [15:0] _3480;
    wire _3465;
    wire [15:0] _3481;
    wire _3464;
    wire [15:0] _3483;
    wire _3463;
    wire [15:0] _3542;
    wire _3458;
    wire _3459;
    reg [15:0] t1_tx_mem_3;
    wire _3452;
    wire _3453;
    reg [15:0] t1_tx_mem_2;
    wire _3446;
    wire _3447;
    reg [15:0] t1_tx_mem_1;
    wire [1:0] _2789;
    wire [1:0] _2790;
    wire [1:0] _67;
    reg [1:0] t1_tx_wr;
    wire _3440;
    wire _3441;
    wire [15:0] _68;
    wire _517;
    wire _518;
    reg [15:0] t1_rx_mem_3;
    wire _511;
    wire _512;
    reg [15:0] t1_rx_mem_2;
    wire _505;
    wire _506;
    reg [15:0] t1_rx_mem_1;
    wire [1:0] _2792;
    wire [1:0] _2793;
    wire [1:0] _69;
    reg [1:0] t1_rx_wr;
    wire _499;
    wire _500;
    wire [15:0] _2973;
    wire [31:0] _2975;
    wire [23:0] _2969;
    wire [31:0] _2971;
    wire [27:0] _2965;
    wire [31:0] _2967;
    wire [29:0] _2961;
    wire [31:0] _2963;
    wire [31:0] _2959;
    wire [31:0] _2958;
    wire _2957;
    wire [31:0] _2960;
    wire _2956;
    wire [31:0] _2964;
    wire _2955;
    wire [31:0] _2968;
    wire _2954;
    wire [31:0] _2972;
    wire _2953;
    wire [31:0] _2976;
    wire [15:0] _2977;
    wire [15:0] _2978;
    wire [15:0] _2979;
    wire [15:0] _2949;
    wire [31:0] _2950;
    wire [23:0] _2945;
    wire [31:0] _2946;
    wire [27:0] _2941;
    wire [31:0] _2942;
    wire [29:0] _2937;
    wire [31:0] _2938;
    wire [30:0] _2933;
    wire [31:0] _2934;
    wire [31:0] _2931;
    wire _2871;
    wire [31:0] _2935;
    wire _2870;
    wire [31:0] _2939;
    wire _2869;
    wire [31:0] _2943;
    wire _2868;
    wire [31:0] _2947;
    wire [4:0] _2866;
    wire _2867;
    wire [31:0] _2951;
    wire [15:0] _2952;
    wire [15:0] _2980;
    wire [15:0] _2849;
    wire [31:0] _2851;
    wire [23:0] _2845;
    wire [31:0] _2847;
    wire [27:0] _2841;
    wire [31:0] _2843;
    wire [29:0] _2837;
    wire [31:0] _2839;
    wire _2833;
    wire [31:0] _2836;
    wire _2832;
    wire [31:0] _2840;
    wire _2831;
    wire [31:0] _2844;
    wire _2830;
    wire [31:0] _2848;
    wire _2829;
    wire [31:0] _2852;
    wire [15:0] _2853;
    wire [15:0] _2854;
    wire [15:0] _2855;
    wire [15:0] _2825;
    wire [31:0] _2826;
    wire [23:0] _2821;
    wire [31:0] _2822;
    wire [27:0] _2817;
    wire [31:0] _2818;
    wire [29:0] _2813;
    wire [31:0] _2814;
    wire [30:0] _2809;
    wire [31:0] _2810;
    wire [31:0] _2807;
    wire _2802;
    wire [31:0] _2811;
    wire _2801;
    wire [31:0] _2815;
    wire _2800;
    wire [31:0] _2819;
    wire _2799;
    wire [31:0] _2823;
    wire [4:0] _2797;
    wire _2798;
    wire [31:0] _2827;
    wire [15:0] _2828;
    wire [15:0] _2856;
    wire _2795;
    wire [15:0] _2981;
    wire [15:0] _70;
    reg [15:0] t1_rx_mem_0;
    wire [1:0] _3023;
    wire _3007;
    wire _3008;
    wire _3003;
    wire _3004;
    wire _2998;
    wire _2996;
    wire _2999;
    wire _3000;
    wire [2:0] _3010;
    wire _493;
    wire _2989;
    wire _492;
    wire _2987;
    wire _2985;
    wire _2983;
    wire _2984;
    wire _2986;
    wire _2988;
    wire _2990;
    wire _71;
    wire _494;
    wire [2:0] _2992;
    wire [2:0] _2993;
    wire [2:0] _3011;
    wire [2:0] _72;
    reg [2:0] t1_rx_level;
    wire _3019;
    wire _3020;
    wire [6:0] _3015;
    wire _3016;
    wire _3012;
    wire _3013;
    wire _3014;
    wire _3017;
    wire _3021;
    wire _73;
    wire _3001;
    wire _3005;
    wire _3009;
    wire [1:0] _3024;
    wire [1:0] _74;
    reg [1:0] t1_rx_rd;
    reg [15:0] _520;
    wire _405;
    wire _406;
    reg [15:0] t0_rx_mem_3;
    wire _399;
    wire _400;
    reg [15:0] t0_rx_mem_2;
    wire _393;
    wire _394;
    reg [15:0] t0_rx_mem_1;
    wire [1:0] _3026;
    wire [1:0] _3027;
    wire [1:0] _75;
    reg [1:0] t0_rx_wr;
    wire _387;
    wire _388;
    wire [15:0] _3261;
    wire [31:0] _3263;
    wire [23:0] _3257;
    wire [31:0] _3259;
    wire [27:0] _3253;
    wire [31:0] _3255;
    wire [29:0] _3249;
    wire [31:0] _3251;
    wire _3245;
    wire [31:0] _3248;
    wire _3244;
    wire [31:0] _3252;
    wire _3243;
    wire [31:0] _3256;
    wire _3242;
    wire [31:0] _3260;
    wire _3241;
    wire [31:0] _3264;
    wire [15:0] _3265;
    wire [15:0] _3266;
    wire [15:0] _3267;
    wire [15:0] _3237;
    wire [31:0] _3238;
    wire [23:0] _3233;
    wire [31:0] _3234;
    wire [27:0] _3229;
    wire [31:0] _3230;
    wire [29:0] _3225;
    wire [31:0] _3226;
    wire [30:0] _3221;
    wire [31:0] _3222;
    wire [31:0] _3219;
    wire _3217;
    wire [31:0] _3223;
    wire _3216;
    wire [31:0] _3227;
    wire _3215;
    wire [31:0] _3231;
    wire _3214;
    wire [31:0] _3235;
    wire [4:0] _3212;
    wire _3213;
    wire [31:0] _3239;
    wire [15:0] _3240;
    wire [15:0] _3268;
    wire [15:0] _3203;
    wire [31:0] _3205;
    wire [23:0] _3199;
    wire [31:0] _3201;
    wire [27:0] _3195;
    wire [31:0] _3197;
    wire [29:0] _3191;
    wire [31:0] _3193;
    wire _3187;
    wire [31:0] _3190;
    wire _3186;
    wire [31:0] _3194;
    wire _3185;
    wire [31:0] _3198;
    wire _3184;
    wire [31:0] _3202;
    wire _3183;
    wire [31:0] _3206;
    wire [15:0] _3207;
    wire [15:0] _3208;
    wire [15:0] _3209;
    wire [15:0] _3179;
    wire [31:0] _3180;
    wire [23:0] _3175;
    wire [31:0] _3176;
    wire [27:0] _3171;
    wire [31:0] _3172;
    wire [29:0] _3167;
    wire [31:0] _3168;
    wire [30:0] _3163;
    wire [31:0] _3164;
    wire [15:0] _1043;
    wire [31:0] _1045;
    wire [23:0] _1039;
    wire [31:0] _1041;
    wire [27:0] _1035;
    wire [31:0] _1037;
    wire [29:0] _1031;
    wire [31:0] _1033;
    wire _1027;
    wire [31:0] _1030;
    wire _1026;
    wire [31:0] _1034;
    wire _1025;
    wire [31:0] _1038;
    wire _1024;
    wire [31:0] _1042;
    wire _1023;
    wire [31:0] _1046;
    wire [15:0] _1047;
    wire [15:0] _1048;
    wire [15:0] _3101;
    wire [15:0] _3096;
    wire [31:0] _3098;
    wire [23:0] _3092;
    wire [31:0] _3094;
    wire [27:0] _3088;
    wire [31:0] _3090;
    wire [29:0] _3084;
    wire [31:0] _3086;
    wire [30:0] _3080;
    wire [31:0] _3082;
    wire [31:0] _3079;
    wire _3077;
    wire [31:0] _3083;
    wire _3076;
    wire [31:0] _3087;
    wire _3075;
    wire [31:0] _3091;
    wire _3074;
    wire [31:0] _3095;
    wire _3073;
    wire [31:0] _3099;
    wire [15:0] _3100;
    wire [15:0] _3102;
    wire [15:0] _3069;
    wire [31:0] _3070;
    wire [23:0] _3065;
    wire [31:0] _3066;
    wire [27:0] _3061;
    wire [31:0] _3062;
    wire [29:0] _3057;
    wire [31:0] _3058;
    wire [30:0] _3053;
    wire [31:0] _3054;
    wire _1191;
    wire _1188;
    wire _1187;
    wire _1186;
    wire _1185;
    wire _1184;
    wire _1183;
    wire _1182;
    wire _1181;
    reg _1189;
    wire _1192;
    wire _1179;
    wire _1176;
    wire _1175;
    wire _1174;
    wire _1173;
    wire _1172;
    wire _1171;
    wire _1170;
    wire _1169;
    wire [2:0] _1168;
    reg _1177;
    wire _1180;
    wire [4:0] _1164;
    wire _1165;
    wire _1162;
    wire _1161;
    wire _1160;
    wire _1159;
    wire _1158;
    wire _1157;
    wire _1156;
    wire _1155;
    wire [2:0] _1154;
    reg _1163;
    wire _1166;
    wire [4:0] _1150;
    wire _1151;
    wire _1148;
    wire _1147;
    wire _1146;
    wire _1145;
    wire _1144;
    wire _1143;
    wire _1142;
    wire _1141;
    wire [2:0] _1140;
    reg _1149;
    wire _1152;
    wire [4:0] _1136;
    wire _1137;
    wire _1134;
    wire _1133;
    wire _1132;
    wire _1131;
    wire _1130;
    wire _1129;
    wire _1128;
    wire _1127;
    wire [2:0] _1126;
    reg _1135;
    wire _1138;
    wire [4:0] _1122;
    wire _1123;
    wire _1120;
    wire _1119;
    wire _1118;
    wire _1117;
    wire _1116;
    wire _1115;
    wire _1114;
    wire _1113;
    wire [2:0] _1112;
    reg _1121;
    wire _1124;
    wire [4:0] _1108;
    wire _1109;
    wire _1106;
    wire _1105;
    wire _1104;
    wire _1103;
    wire _1102;
    wire _1101;
    wire _1100;
    wire _1099;
    wire [2:0] _1098;
    reg _1107;
    wire _1110;
    wire [4:0] _1094;
    wire _1095;
    wire _1092;
    wire _1091;
    wire _1090;
    wire _1089;
    wire _1088;
    wire _1087;
    wire _1086;
    wire _1085;
    wire [2:0] _3032;
    wire [6:0] _3029;
    wire _3030;
    wire _3028;
    wire _3031;
    wire [2:0] _3033;
    wire [2:0] _76;
    reg [2:0] cfg_t0_in_base;
    wire [2:0] _1084;
    reg _1093;
    wire _1096;
    wire [7:0] _1193;
    wire [15:0] _1194;
    wire [1:0] _1081;
    reg [15:0] _1202;
    wire [31:0] _3051;
    wire _3050;
    wire [31:0] _3055;
    wire _3049;
    wire [31:0] _3059;
    wire _3048;
    wire [31:0] _3063;
    wire _3047;
    wire [31:0] _3067;
    wire _3046;
    wire [31:0] _3071;
    wire [15:0] _3072;
    wire [15:0] _3103;
    wire [15:0] _3105;
    wire [15:0] _3044;
    wire _3039;
    wire [15:0] _3040;
    wire [15:0] _3041;
    wire _3037;
    wire [15:0] _3042;
    wire _3036;
    wire [15:0] _3045;
    wire _3035;
    wire [15:0] _3106;
    wire [15:0] _3107;
    wire [15:0] _3108;
    wire [15:0] _3109;
    wire [15:0] _3111;
    wire [15:0] _77;
    wire [15:0] _78;
    reg [15:0] t0_isr;
    wire [31:0] _3161;
    wire _3159;
    wire [31:0] _3165;
    wire _3158;
    wire [31:0] _3169;
    wire _3157;
    wire [31:0] _3173;
    wire _3156;
    wire [31:0] _3177;
    wire [4:0] _3134;
    wire [5:0] _3131;
    wire [5:0] _3130;
    wire [5:0] _3132;
    wire _3133;
    wire [4:0] _3136;
    wire [4:0] _359;
    wire [4:0] _3116;
    wire [6:0] _3113;
    wire _3114;
    wire _3112;
    wire _3115;
    wire [4:0] _3117;
    wire [4:0] _79;
    reg [4:0] cfg_t0_threshold;
    wire [5:0] _898;
    wire [4:0] _893;
    wire [3:0] _890;
    wire _892;
    wire [4:0] _895;
    wire [5:0] _896;
    wire [5:0] _889;
    wire [5:0] _897;
    wire _899;
    wire _900;
    wire _884;
    wire _883;
    wire _885;
    wire _901;
    wire [4:0] _3138;
    wire _859;
    wire [4:0] _3127;
    wire _3121;
    wire [4:0] _3123;
    wire [4:0] _3124;
    wire _3120;
    wire [4:0] _3125;
    wire _3119;
    wire [4:0] _3128;
    wire _3118;
    wire [4:0] _3139;
    wire [4:0] _3140;
    wire [4:0] _3141;
    wire [4:0] _3142;
    wire [4:0] _3144;
    wire [4:0] _80;
    wire [4:0] _81;
    reg [4:0] t0_isr_count;
    wire [4:0] _3154;
    wire _3155;
    wire [31:0] _3181;
    wire [15:0] _3182;
    wire [5:0] _3149;
    wire [6:0] _3146;
    wire _3147;
    wire _3145;
    wire _3148;
    wire [5:0] _3150;
    wire [5:0] _82;
    reg [5:0] cfg_t0_shift;
    wire _1018;
    wire [15:0] _3210;
    wire _3152;
    wire [15:0] _3269;
    wire [15:0] _83;
    reg [15:0] t0_rx_mem_0;
    wire [1:0] _3299;
    wire _3296;
    wire _3291;
    wire _3292;
    wire _3287;
    wire _3283;
    wire _3281;
    wire _3284;
    wire _3285;
    wire _3277;
    wire _3278;
    wire [6:0] _3273;
    wire [6:0] _330;
    wire _3274;
    wire _3270;
    wire _3271;
    wire _631;
    wire _632;
    wire _3272;
    wire _3275;
    wire _3279;
    wire _84;
    wire _3286;
    wire _3288;
    wire _3289;
    wire _3293;
    wire _3297;
    wire [1:0] _3300;
    wire [1:0] _85;
    reg [1:0] t0_rx_rd;
    reg [15:0] _408;
    wire [15:0] _3359;
    wire [15:0] _3357;
    wire [7:0] _3339;
    wire _3337;
    wire [7:0] _3340;
    wire [7:0] _3342;
    wire [7:0] _3343;
    wire [7:0] _86;
    reg [7:0] cap_delta;
    wire _3333;
    wire [7:0] _3324;
    wire [7:0] _3345;
    wire [7:0] _3346;
    wire [7:0] _87;
    reg [7:0] cap_prev;
    wire [7:0] _3323;
    wire [7:0] _3325;
    wire _3327;
    wire _3328;
    wire _3334;
    wire _3317;
    wire _3315;
    wire _3314;
    wire _3313;
    wire _3312;
    wire _3311;
    wire _3310;
    wire _3309;
    wire _3308;
    wire [2:0] _3307;
    reg _3316;
    wire _3318;
    wire [12:0] _3351;
    wire [6:0] _3348;
    wire _3349;
    wire _3347;
    wire _3350;
    wire [12:0] _3352;
    wire [12:0] _88;
    reg [12:0] cfg_cap_ctrl;
    wire _3305;
    wire _3306;
    wire _3319;
    wire _3353;
    wire _3354;
    wire _89;
    reg cap_triggered;
    wire _3335;
    wire _3302;
    wire _3303;
    wire _3304;
    wire _3336;
    wire [15:0] _3358;
    wire [15:0] _3360;
    wire [9:0] _3356;
    wire _3355;
    wire [15:0] _3366;
    wire [15:0] _90;
    wire [15:0] _91;
    wire [15:0] _3435;
    wire [15:0] _3436;
    reg [15:0] t1_tx_mem_0;
    wire [1:0] _3373;
    wire [1:0] _3374;
    wire [1:0] _92;
    reg [1:0] t1_tx_rd;
    reg [15:0] _3461;
    wire _3367;
    wire _3379;
    wire _3376;
    wire _3377;
    wire _3378;
    wire _3380;
    wire _3398;
    wire _3401;
    wire _93;
    wire _3368;
    wire [2:0] _3410;
    wire _2783;
    wire _2778;
    wire _2773;
    wire _2771;
    wire _2774;
    wire _2775;
    wire [6:0] _2767;
    wire _2768;
    wire _2766;
    wire _2769;
    wire _2776;
    wire _2779;
    wire _2763;
    wire _2764;
    wire _2782;
    wire _3404;
    wire _3402;
    wire _3403;
    wire _3405;
    wire _94;
    wire _2765;
    wire _2780;
    wire _2784;
    wire [2:0] _3407;
    wire [2:0] _3408;
    wire [2:0] _3411;
    wire [2:0] _95;
    reg [2:0] t1_tx_level;
    wire _2375;
    wire _3396;
    wire [4:0] _3390;
    wire [5:0] _3387;
    wire [5:0] _3386;
    wire [5:0] _3388;
    wire _3389;
    wire [4:0] _3392;
    wire _3393;
    wire _3394;
    wire _3382;
    wire _3383;
    wire _3384;
    wire _3395;
    wire _3397;
    wire [4:0] _3429;
    wire [4:0] _3426;
    wire _3420;
    wire [4:0] _3422;
    wire [4:0] _3423;
    wire _3418;
    wire [4:0] _3424;
    wire _3417;
    wire [4:0] _3427;
    wire _3415;
    wire [4:0] _3430;
    wire [4:0] _3413;
    wire [4:0] _3431;
    wire [4:0] _3432;
    wire [4:0] _3433;
    wire [4:0] _3434;
    wire [4:0] _96;
    wire [4:0] _97;
    reg [4:0] t1_osr_count;
    wire _2391;
    wire _2392;
    wire _2386;
    wire _2385;
    wire _2387;
    wire _2393;
    wire _3399;
    wire _3400;
    wire [15:0] _3462;
    wire [15:0] _3543;
    wire [15:0] _3544;
    wire [15:0] _3545;
    wire [15:0] _3547;
    wire [15:0] _98;
    wire [15:0] _99;
    reg [15:0] t1_osr;
    wire [15:0] _2556;
    wire [31:0] _2558;
    wire [23:0] _2552;
    wire [31:0] _2554;
    wire [27:0] _2548;
    wire [31:0] _2550;
    wire [29:0] _2544;
    wire [31:0] _2546;
    wire _2540;
    wire [31:0] _2543;
    wire _2539;
    wire [31:0] _2547;
    wire _2538;
    wire [31:0] _2551;
    wire _2537;
    wire [31:0] _2555;
    wire _2536;
    wire [31:0] _2559;
    wire [15:0] _2560;
    wire [15:0] _2561;
    wire [15:0] _2928;
    wire [15:0] _2923;
    wire [31:0] _2925;
    wire [23:0] _2919;
    wire [31:0] _2921;
    wire [27:0] _2915;
    wire [31:0] _2917;
    wire [29:0] _2911;
    wire [31:0] _2913;
    wire [30:0] _2907;
    wire [31:0] _2909;
    wire [31:0] _2906;
    wire _2904;
    wire [31:0] _2910;
    wire _2903;
    wire [31:0] _2914;
    wire _2902;
    wire [31:0] _2918;
    wire _2901;
    wire [31:0] _2922;
    wire _2900;
    wire [31:0] _2926;
    wire [15:0] _2927;
    wire [15:0] _2929;
    wire [15:0] _2896;
    wire [31:0] _2897;
    wire [23:0] _2892;
    wire [31:0] _2893;
    wire [27:0] _2888;
    wire [31:0] _2889;
    wire [29:0] _2884;
    wire [31:0] _2885;
    wire [30:0] _2880;
    wire [31:0] _2881;
    wire _2704;
    wire _2701;
    wire _2700;
    wire _2699;
    wire _2698;
    wire _2697;
    wire _2696;
    wire _2695;
    wire _2694;
    reg _2702;
    wire _2705;
    wire _2692;
    wire _2689;
    wire _2688;
    wire _2687;
    wire _2686;
    wire _2685;
    wire _2684;
    wire _2683;
    wire _2682;
    wire [2:0] _2681;
    reg _2690;
    wire _2693;
    wire _2678;
    wire _2675;
    wire _2674;
    wire _2673;
    wire _2672;
    wire _2671;
    wire _2670;
    wire _2669;
    wire _2668;
    wire [2:0] _2667;
    reg _2676;
    wire _2679;
    wire _2664;
    wire _2661;
    wire _2660;
    wire _2659;
    wire _2658;
    wire _2657;
    wire _2656;
    wire _2655;
    wire _2654;
    wire [2:0] _2653;
    reg _2662;
    wire _2665;
    wire _2650;
    wire _2647;
    wire _2646;
    wire _2645;
    wire _2644;
    wire _2643;
    wire _2642;
    wire _2641;
    wire _2640;
    wire [2:0] _2639;
    reg _2648;
    wire _2651;
    wire _2636;
    wire _2633;
    wire _2632;
    wire _2631;
    wire _2630;
    wire _2629;
    wire _2628;
    wire _2627;
    wire _2626;
    wire [2:0] _2625;
    reg _2634;
    wire _2637;
    wire _2622;
    wire _2619;
    wire _2618;
    wire _2617;
    wire _2616;
    wire _2615;
    wire _2614;
    wire _2613;
    wire _2612;
    wire [2:0] _2611;
    reg _2620;
    wire _2623;
    wire _2608;
    wire _2605;
    wire _2604;
    wire _2603;
    wire _2602;
    wire _2601;
    wire _2600;
    wire _2599;
    wire _2598;
    wire [2:0] _3552;
    wire [6:0] _3549;
    wire _3550;
    wire _3548;
    wire _3551;
    wire [2:0] _3553;
    wire [2:0] _100;
    reg [2:0] cfg_t1_in_base;
    wire [2:0] _2597;
    reg _2606;
    wire _2609;
    wire [7:0] _2706;
    wire [15:0] _2707;
    wire [1:0] _2594;
    reg [15:0] _2715;
    wire [31:0] _2878;
    wire _2877;
    wire [31:0] _2882;
    wire _2876;
    wire [31:0] _2886;
    wire _2875;
    wire [31:0] _2890;
    wire _2874;
    wire [31:0] _2894;
    wire _2873;
    wire [31:0] _2898;
    wire [15:0] _2899;
    wire _2531;
    wire [15:0] _2930;
    wire [4:0] _3558;
    wire [6:0] _3555;
    wire _3556;
    wire _3554;
    wire _3557;
    wire [4:0] _3559;
    wire [4:0] _101;
    reg [4:0] cfg_t1_threshold;
    wire [5:0] _2411;
    wire [5:0] _2409;
    wire [4:0] _2863;
    wire [4:0] _2406;
    wire [3:0] _2403;
    wire _2405;
    wire [4:0] _2408;
    wire [5:0] _2860;
    wire [5:0] _2859;
    wire [5:0] _2861;
    wire _2862;
    wire [4:0] _2865;
    wire [4:0] _3574;
    wire [4:0] _3571;
    wire _3565;
    wire [4:0] _3567;
    wire [4:0] _3568;
    wire _3563;
    wire [4:0] _3569;
    wire _3562;
    wire [4:0] _3572;
    wire _3561;
    wire [4:0] _3575;
    wire [4:0] _3576;
    wire [4:0] _3577;
    wire [4:0] _3578;
    wire [4:0] _3580;
    wire [4:0] _102;
    wire [4:0] _103;
    reg [4:0] t1_isr_count;
    wire [5:0] _2402;
    wire [5:0] _2410;
    wire _2412;
    wire _2413;
    wire [5:0] _3585;
    wire [6:0] _3582;
    wire _3583;
    wire _3581;
    wire _3584;
    wire [5:0] _3586;
    wire [5:0] _104;
    reg [5:0] cfg_t1_shift;
    wire _2397;
    wire _2396;
    wire _2398;
    wire _2414;
    wire [15:0] _3598;
    wire _2372;
    wire [15:0] _3595;
    wire _3590;
    wire [15:0] _3591;
    wire [15:0] _3592;
    wire _3589;
    wire [15:0] _3593;
    wire _3588;
    wire [15:0] _3596;
    wire _3587;
    wire [15:0] _3599;
    wire [15:0] _3600;
    wire [15:0] _3601;
    wire [15:0] _3602;
    wire [15:0] _3604;
    wire [15:0] _105;
    wire [15:0] _106;
    reg [15:0] t1_isr;
    wire [15:0] _3468;
    reg [15:0] _3478;
    wire _3643;
    wire [15:0] _3644;
    wire [2:0] _2496;
    wire _2498;
    wire [2:0] _2493;
    wire _2495;
    wire _2499;
    wire [15:0] _3645;
    wire [4:0] _3638;
    wire [15:0] _3639;
    wire [1:0] _2424;
    wire _3636;
    wire [15:0] _3640;
    wire [15:0] _3632;
    wire [15:0] _3633;
    wire _3611;
    wire [15:0] _3634;
    wire _3609;
    wire [15:0] _3641;
    wire _3608;
    wire [15:0] _3646;
    wire _3607;
    wire [15:0] _3651;
    wire _3606;
    wire [15:0] _3658;
    wire [15:0] _3659;
    wire [15:0] _3660;
    wire [15:0] _3661;
    wire [15:0] _3663;
    wire [15:0] _107;
    wire [15:0] _108;
    reg [15:0] t1_y;
    wire [15:0] _3624;
    wire [15:0] _3627;
    wire [2:0] _3622;
    wire [1:0] _3623;
    reg [15:0] _3631;
    wire _3620;
    wire [15:0] _3669;
    wire _3617;
    wire _3618;
    wire [2:0] _3612;
    wire _3614;
    wire _3615;
    wire _3619;
    wire [15:0] _3670;
    wire _3668;
    wire [15:0] _3671;
    wire _3667;
    wire [15:0] _3675;
    wire _3666;
    wire [15:0] _3680;
    wire _3665;
    wire [15:0] _3684;
    wire _3664;
    wire [15:0] _3690;
    wire [15:0] _3691;
    wire [15:0] _3692;
    wire [15:0] _3693;
    wire [15:0] _3695;
    wire [15:0] _109;
    wire [15:0] _110;
    reg [15:0] t1_x;
    wire _3699;
    wire _3700;
    wire _3701;
    wire [2:0] _3652;
    reg _3710;
    wire _3697;
    wire _3711;
    wire _3717;
    wire [7:0] _3725;
    reg [7:0] t1_pc;
    wire [7:0] _3726;
    wire [7:0] _3727;
    wire [7:0] _3728;
    wire [7:0] _3729;
    wire [7:0] _111;
    wire [7:0] _112;
    wire [7:0] _3734;
    wire _3730;
    wire [15:0] _3740;
    wire [15:0] _113;
    wire [2:0] _2340;
    wire _2342;
    wire _2356;
    wire _2369;
    wire _2377;
    wire _2383;
    wire _2394;
    wire _2416;
    wire _2417;
    wire _2338;
    wire _2336;
    wire _2339;
    wire _2418;
    wire [3:0] _3753;
    wire [3:0] _3756;
    wire [3:0] _3757;
    wire [3:0] _3759;
    wire [3:0] _114;
    wire [3:0] _115;
    reg [3:0] t1_delay_left;
    wire _2334;
    wire _2335;
    wire [7:0] _4331;
    wire [15:0] _3771;
    wire [6:0] _3761;
    wire _3762;
    wire _3760;
    wire _3763;
    wire [15:0] _3764;
    wire [15:0] _116;
    reg [15:0] cfg_t1_clkdiv;
    wire _3769;
    wire [15:0] _3773;
    wire [15:0] _3767;
    wire [15:0] _3774;
    wire _3765;
    wire [15:0] _3776;
    wire [15:0] _117;
    reg [15:0] t1_div_count;
    wire _2328;
    wire _2329;
    wire [7:0] _4332;
    wire _2316;
    wire _2315;
    wire _2317;
    reg t1_loaded;
    wire _2321;
    wire _2314;
    wire _2322;
    wire _2323;
    wire [7:0] _4333;
    wire [7:0] _118;
    wire [7:0] _119;
    reg [7:0] pin_out;
    wire _712;
    wire [7:0] _708;
    reg [7:0] pins_sync1;
    reg [7:0] pins_sync2;
    wire [7:0] _709;
    wire [7:0] _4338;
    wire [6:0] _4335;
    wire _4336;
    wire _4334;
    wire _4337;
    wire [7:0] _4339;
    wire [7:0] _120;
    reg [7:0] cfg_sync_bypass;
    wire [7:0] _122;
    wire [7:0] _702;
    wire [7:0] _710;
    wire _711;
    wire [6:0] _4341;
    wire _4342;
    wire _4340;
    wire _4343;
    wire [15:0] _4344;
    wire [15:0] _123;
    reg [15:0] cfg_pin_modes;
    wire [1:0] _701;
    reg _714;
    wire [7:0] _750;
    wire _751;
    wire _699;
    wire _700;
    wire _755;
    wire [6:0] _4346;
    wire _4347;
    wire _4345;
    wire _4348;
    wire [15:0] _4349;
    wire [15:0] _124;
    reg [15:0] cfg_smp_pre;
    wire [2:0] _693;
    wire [2:0] _692;
    wire [2:0] _694;
    wire _696;
    wire [8:0] _589;
    wire [8:0] _4354;
    wire [6:0] _4351;
    wire _4352;
    wire _4350;
    wire _4353;
    wire [8:0] _4355;
    wire [8:0] _125;
    reg [8:0] cfg_smp_ctrl;
    wire _691;
    wire _697;
    wire _759;
    wire [7:0] _830;
    wire [15:0] _1639;
    reg [15:0] _1652;
    wire _4391;
    wire [15:0] _4392;
    wire [2:0] _983;
    wire _985;
    wire [2:0] _980;
    wire _982;
    wire _986;
    wire [15:0] _4393;
    wire [4:0] _1776;
    wire [15:0] _1777;
    wire [1:0] _911;
    wire _4387;
    wire [15:0] _4388;
    wire [15:0] _4383;
    wire [15:0] _4384;
    wire _4362;
    wire [15:0] _4385;
    wire _4360;
    wire [15:0] _4389;
    wire _4359;
    wire [15:0] _4394;
    wire _4358;
    wire [15:0] _4399;
    wire _4357;
    wire [15:0] _4406;
    wire [15:0] _4407;
    wire [15:0] _4408;
    wire [15:0] _4409;
    wire [15:0] _4411;
    wire [15:0] _126;
    wire [15:0] _127;
    reg [15:0] t0_y;
    wire [15:0] _4375;
    wire [15:0] _4378;
    wire [2:0] _4373;
    wire [1:0] _4374;
    reg [15:0] _4382;
    wire _4371;
    wire [15:0] _4417;
    wire _4368;
    wire _4369;
    wire [2:0] _4363;
    wire _4365;
    wire _4366;
    wire _4370;
    wire [15:0] _4418;
    wire _4416;
    wire [15:0] _4419;
    wire _4415;
    wire [15:0] _4423;
    wire _4414;
    wire [15:0] _4428;
    wire _4413;
    wire [15:0] _4432;
    wire _4412;
    wire [15:0] _4438;
    wire [15:0] _4439;
    wire [15:0] _4440;
    wire [15:0] _4441;
    wire [15:0] _4443;
    wire [15:0] _128;
    wire [15:0] _129;
    reg [15:0] t0_x;
    wire _4447;
    wire _4448;
    wire _4449;
    wire [2:0] _4400;
    reg _4458;
    wire _4445;
    wire _4459;
    wire _4465;
    wire [7:0] _4473;
    reg [7:0] t0_pc;
    wire [7:0] _4474;
    wire [7:0] _4475;
    wire [7:0] _4476;
    wire [7:0] _4477;
    wire [7:0] _130;
    wire [7:0] _131;
    wire [7:0] _4479;
    wire _4478;
    wire [15:0] _4485;
    wire [15:0] _132;
    wire [2:0] _687;
    wire _689;
    wire _843;
    wire _856;
    wire _864;
    wire _870;
    wire _881;
    wire _903;
    wire _904;
    wire _905;
    wire [3:0] _4496;
    wire _681;
    wire _682;
    wire [3:0] _4499;
    wire _676;
    wire [3:0] _4500;
    wire _670;
    wire [3:0] _4502;
    wire [3:0] _133;
    wire [3:0] _134;
    reg [3:0] t0_delay_left;
    wire _685;
    wire [15:0] _4514;
    wire [6:0] _4504;
    wire _4505;
    wire _4503;
    wire _4506;
    wire [15:0] _4507;
    wire [15:0] _135;
    reg [15:0] cfg_t0_clkdiv;
    wire _4512;
    wire [15:0] _4516;
    wire [15:0] _4510;
    wire [15:0] _4517;
    wire _4508;
    wire [15:0] _4519;
    wire [15:0] _136;
    reg [15:0] t0_div_count;
    wire _675;
    wire _663;
    wire [5:0] _441;
    wire [5:0] _4524;
    wire [6:0] _4521;
    wire _4522;
    wire _4520;
    wire _4523;
    wire [5:0] _4525;
    wire [5:0] _137;
    reg [5:0] cfg_load;
    wire [1:0] _660;
    wire [6:0] _656;
    wire _657;
    wire _655;
    wire _658;
    wire [1:0] _659;
    wire [1:0] _661;
    wire _662;
    wire _664;
    reg t0_loaded;
    wire _668;
    wire _654;
    wire _669;
    wire _683;
    wire _686;
    wire _4528;
    wire _4530;
    wire _4532;
    wire _4534;
    wire _138;
    wire _382;
    wire [2:0] _4536;
    wire [2:0] _4537;
    wire [2:0] _4540;
    wire [2:0] _139;
    reg [2:0] t0_rx_level;
    wire _3295;
    wire _4556;
    wire _4557;
    wire _1517;
    wire _4552;
    wire [2:0] _4545;
    wire _4543;
    wire _4541;
    wire _4544;
    wire [2:0] _4546;
    wire [2:0] _140;
    reg [2:0] cfg_ctrl;
    wire _2777;
    wire _4553;
    wire _4554;
    wire _4549;
    wire _4550;
    wire _4548;
    wire _4551;
    wire _4555;
    wire _4558;
    wire _141;
    wire _4559;
    wire _4567;
    wire _142;
    reg buf_wrote;
    wire _4582;
    wire [9:0] _4572;
    wire [6:0] _4569;
    wire _4570;
    wire _4568;
    wire _4571;
    wire [9:0] _4573;
    wire [9:0] _143;
    reg [9:0] cfg_buf_end;
    wire _4576;
    wire _4577;
    wire _4575;
    wire _4578;
    wire _4583;
    wire _4586;
    wire _4589;
    wire _144;
    wire _4594;
    wire _4595;
    wire _4596;
    wire _4598;
    wire [9:0] _4601;
    wire [6:0] _4591;
    wire _4592;
    wire _4590;
    wire _4593;
    wire [9:0] _4603;
    wire [9:0] _145;
    reg [9:0] buf_ptr;
    wire _554;
    wire [15:0] _651;
    wire [2:0] _4622;
    wire [6:0] _4619;
    wire [6:0] _647;
    wire _4620;
    wire _323;
    reg host_mosi_s1;
    reg host_mosi_s2;
    wire [22:0] _321;
    wire [22:0] _4604;
    wire [22:0] _4605;
    wire [22:0] _4606;
    wire [22:0] _146;
    reg [22:0] host_shift_in;
    wire [23:0] _328;
    wire [7:0] _329;
    wire _319;
    wire [7:0] _4607;
    wire [7:0] _4608;
    wire [7:0] _4609;
    wire [7:0] _147;
    reg [7:0] host_cmd;
    wire _645;
    wire [4:0] _639;
    wire [4:0] _4613;
    wire [4:0] _4610;
    wire _4611;
    wire [4:0] _4614;
    wire [4:0] _4615;
    wire [4:0] _4617;
    wire [4:0] _148;
    reg [4:0] host_bit_count;
    wire _640;
    wire _286;
    reg host_cs_n_s1;
    reg host_cs_n_s2;
    wire _313;
    reg host_sck_prev;
    wire _311;
    wire vdd;
    wire gnd;
    wire _150;
    wire _152;
    wire [7:0] _154;
    wire _291;
    reg host_sck_s1;
    reg host_sck_s2;
    wire _312;
    wire _314;
    wire _641;
    wire _4618;
    wire _4621;
    wire [2:0] _4623;
    wire [2:0] _155;
    reg [2:0] cfg_buf_ctrl;
    wire [1:0] _545;
    wire _547;
    wire _555;
    wire [7:0] _4637;
    assign _240 = pin_out[0:0];
    assign _241 = ~ _240;
    assign _238 = 2'b10;
    assign _237 = cfg_pin_modes[1:0];
    assign _239 = _237 == _238;
    assign _242 = _239 & _241;
    assign _235 = 2'b01;
    assign _234 = cfg_pin_modes[1:0];
    assign _236 = _234 == _235;
    assign _243 = _236 | _242;
    assign _230 = pin_out[1:1];
    assign _231 = ~ _230;
    assign _227 = cfg_pin_modes[3:2];
    assign _229 = _227 == _238;
    assign _232 = _229 & _231;
    assign _224 = cfg_pin_modes[3:2];
    assign _226 = _224 == _235;
    assign _233 = _226 | _232;
    assign _220 = pin_out[2:2];
    assign _221 = ~ _220;
    assign _217 = cfg_pin_modes[5:4];
    assign _219 = _217 == _238;
    assign _222 = _219 & _221;
    assign _214 = cfg_pin_modes[5:4];
    assign _216 = _214 == _235;
    assign _223 = _216 | _222;
    assign _210 = pin_out[3:3];
    assign _211 = ~ _210;
    assign _207 = cfg_pin_modes[7:6];
    assign _209 = _207 == _238;
    assign _212 = _209 & _211;
    assign _204 = cfg_pin_modes[7:6];
    assign _206 = _204 == _235;
    assign _213 = _206 | _212;
    assign _200 = pin_out[4:4];
    assign _201 = ~ _200;
    assign _197 = cfg_pin_modes[9:8];
    assign _199 = _197 == _238;
    assign _202 = _199 & _201;
    assign _194 = cfg_pin_modes[9:8];
    assign _196 = _194 == _235;
    assign _203 = _196 | _202;
    assign _190 = pin_out[5:5];
    assign _191 = ~ _190;
    assign _187 = cfg_pin_modes[11:10];
    assign _189 = _187 == _238;
    assign _192 = _189 & _191;
    assign _184 = cfg_pin_modes[11:10];
    assign _186 = _184 == _235;
    assign _193 = _186 | _192;
    assign _180 = pin_out[6:6];
    assign _181 = ~ _180;
    assign _177 = cfg_pin_modes[13:12];
    assign _179 = _177 == _238;
    assign _182 = _179 & _181;
    assign _174 = cfg_pin_modes[13:12];
    assign _176 = _174 == _235;
    assign _183 = _176 | _182;
    assign _170 = pin_out[7:7];
    assign _171 = ~ _170;
    assign _164 = cfg_pin_modes[15:14];
    assign _166 = _164 == _238;
    assign _172 = _166 & _171;
    assign _161 = cfg_pin_modes[15:14];
    assign _163 = _161 == _235;
    assign _173 = _163 | _172;
    assign _244 = { _173,
                    _183,
                    _193,
                    _203,
                    _213,
                    _223,
                    _233,
                    _243 };
    assign _283 = pin_out[0:0];
    assign _280 = cfg_pin_modes[1:0];
    assign _282 = _280 == _235;
    assign _284 = _282 & _283;
    assign _278 = pin_out[1:1];
    assign _275 = cfg_pin_modes[3:2];
    assign _277 = _275 == _235;
    assign _279 = _277 & _278;
    assign _273 = pin_out[2:2];
    assign _270 = cfg_pin_modes[5:4];
    assign _272 = _270 == _235;
    assign _274 = _272 & _273;
    assign _268 = pin_out[3:3];
    assign _265 = cfg_pin_modes[7:6];
    assign _267 = _265 == _235;
    assign _269 = _267 & _268;
    assign _263 = pin_out[4:4];
    assign _260 = cfg_pin_modes[9:8];
    assign _262 = _260 == _235;
    assign _264 = _262 & _263;
    assign _258 = pin_out[5:5];
    assign _255 = cfg_pin_modes[11:10];
    assign _257 = _255 == _235;
    assign _259 = _257 & _258;
    assign _253 = pin_out[6:6];
    assign _250 = cfg_pin_modes[13:12];
    assign _252 = _250 == _235;
    assign _254 = _252 & _253;
    assign _248 = pin_out[7:7];
    assign _245 = cfg_pin_modes[15:14];
    assign _247 = _245 == _235;
    assign _249 = _247 & _248;
    assign _285 = { _249,
                    _254,
                    _259,
                    _264,
                    _269,
                    _274,
                    _279,
                    _284 };
    assign _316 = 16'b0000000000000000;
    assign _626 = 1'b0;
    assign _625 = host_miso_shift[14:0];
    assign _627 = { _625,
                    _626 };
    assign _608 = { smp_synced,
                    smp_carrier };
    assign _601 = 14'b00000000000000;
    assign _609 = { _601,
                    _608 };
    assign _596 = 8'b00000000;
    assign _600 = { _596,
                    cfg_smp_sync };
    assign _595 = { gnd,
                    cfg_smp_time };
    assign _587 = 7'b0000000;
    assign _591 = { _587,
                    cfg_smp_ctrl };
    assign _585 = 6'b000000;
    assign _586 = { _585,
                    cfg_buf_end };
    assign _584 = { _585,
                    buf_ptr };
    assign _581 = 13'b0000000000000;
    assign _582 = { _581,
                    cfg_buf_ctrl };
    assign _561 = 10'b0000000000;
    assign _565 = { _561,
                    cfg_t1_shift };
    assign _559 = { _555,
                    cap_triggered };
    assign _560 = { _601,
                    _559 };
    assign _537 = { _561,
                    cfg_t1_sideset };
    assign _525 = cfg_ctrl[1:1];
    assign _529 = { t1_pc,
                    _525,
                    t1_rx_level,
                    gnd,
                    t1_tx_level };
    assign _482 = 3'b000;
    assign _483 = t1_rx_level == _482;
    assign _484 = ~ _483;
    assign _521 = _484 ? _520 : _316;
    assign _478 = { _482,
                    cfg_cap_ctrl };
    assign _473 = { _596,
                    cfg_t1_timeout_vector };
    assign _464 = 11'b00000000000;
    assign _468 = { _464,
                    cfg_t1_threshold };
    assign _463 = { _581,
                    cfg_t1_in_base };
    assign _458 = { _596,
                    cfg_t1_set_cfg };
    assign _453 = { _596,
                    cfg_t1_out_cfg };
    assign _448 = { _596,
                    cfg_t1_start };
    assign _443 = { _561,
                    cfg_load };
    assign _438 = { _561,
                    cfg_t0_shift };
    assign _433 = { _596,
                    cfg_sync_bypass };
    assign _425 = { _561,
                    cfg_t0_sideset };
    assign _413 = cfg_ctrl[0:0];
    assign _417 = { t0_pc,
                    _413,
                    t0_rx_level,
                    gnd,
                    t0_tx_level };
    assign _371 = t0_rx_level == _482;
    assign _372 = ~ _371;
    assign _409 = _372 ? _408 : _316;
    assign _366 = { _596,
                    cfg_t0_timeout_vector };
    assign _361 = { _464,
                    cfg_t0_threshold };
    assign _356 = { _581,
                    cfg_t0_in_base };
    assign _351 = { _596,
                    cfg_t0_set_cfg };
    assign _346 = { _596,
                    cfg_t0_out_cfg };
    assign _341 = { _596,
                    cfg_t0_start };
    assign _336 = { _581,
                    cfg_ctrl };
    always @* begin
        case (_330)
        0:
            _622 <= _316;
        1:
            _622 <= _316;
        2:
            _622 <= _316;
        3:
            _622 <= _316;
        4:
            _622 <= _316;
        5:
            _622 <= _316;
        6:
            _622 <= _316;
        7:
            _622 <= _316;
        8:
            _622 <= _316;
        9:
            _622 <= _316;
        10:
            _622 <= _316;
        11:
            _622 <= _316;
        12:
            _622 <= _316;
        13:
            _622 <= _316;
        14:
            _622 <= _316;
        15:
            _622 <= _316;
        16:
            _622 <= _316;
        17:
            _622 <= _316;
        18:
            _622 <= _316;
        19:
            _622 <= _316;
        20:
            _622 <= _316;
        21:
            _622 <= _316;
        22:
            _622 <= _316;
        23:
            _622 <= _316;
        24:
            _622 <= _316;
        25:
            _622 <= _316;
        26:
            _622 <= _316;
        27:
            _622 <= _316;
        28:
            _622 <= _316;
        29:
            _622 <= _316;
        30:
            _622 <= _316;
        31:
            _622 <= _316;
        32:
            _622 <= _316;
        33:
            _622 <= _316;
        34:
            _622 <= _316;
        35:
            _622 <= _316;
        36:
            _622 <= _316;
        37:
            _622 <= _316;
        38:
            _622 <= _316;
        39:
            _622 <= _316;
        40:
            _622 <= _316;
        41:
            _622 <= _316;
        42:
            _622 <= _316;
        43:
            _622 <= _316;
        44:
            _622 <= _316;
        45:
            _622 <= _316;
        46:
            _622 <= _316;
        47:
            _622 <= _316;
        48:
            _622 <= _316;
        49:
            _622 <= _316;
        50:
            _622 <= _316;
        51:
            _622 <= _316;
        52:
            _622 <= _316;
        53:
            _622 <= _316;
        54:
            _622 <= _316;
        55:
            _622 <= _316;
        56:
            _622 <= _316;
        57:
            _622 <= _316;
        58:
            _622 <= _316;
        59:
            _622 <= _316;
        60:
            _622 <= _316;
        61:
            _622 <= _316;
        62:
            _622 <= _316;
        63:
            _622 <= _316;
        64:
            _622 <= _336;
        65:
            _622 <= _341;
        66:
            _622 <= _346;
        67:
            _622 <= _351;
        68:
            _622 <= _356;
        69:
            _622 <= _361;
        70:
            _622 <= _366;
        71:
            _622 <= cfg_pin_modes;
        72:
            _622 <= _316;
        73:
            _622 <= _409;
        74:
            _622 <= _417;
        75:
            _622 <= cfg_t0_timeout;
        76:
            _622 <= _425;
        77:
            _622 <= cfg_t0_clkdiv;
        78:
            _622 <= _433;
        79:
            _622 <= _438;
        80:
            _622 <= _443;
        81:
            _622 <= _448;
        82:
            _622 <= _453;
        83:
            _622 <= _458;
        84:
            _622 <= _463;
        85:
            _622 <= _468;
        86:
            _622 <= _473;
        87:
            _622 <= _478;
        88:
            _622 <= _316;
        89:
            _622 <= _521;
        90:
            _622 <= _529;
        91:
            _622 <= cfg_t1_timeout;
        92:
            _622 <= _537;
        93:
            _622 <= cfg_t1_clkdiv;
        94:
            _622 <= _560;
        95:
            _622 <= _565;
        96:
            _622 <= _316;
        97:
            _622 <= cfg_t0_crc_poly_lo;
        98:
            _622 <= cfg_t0_crc_poly_hi;
        99:
            _622 <= cfg_t0_crc_init_lo;
        100:
            _622 <= cfg_t0_crc_init_hi;
        101:
            _622 <= _316;
        102:
            _622 <= _316;
        103:
            _622 <= cfg_smp_pre;
        104:
            _622 <= _582;
        105:
            _622 <= _584;
        106:
            _622 <= _586;
        107:
            _622 <= _91;
        108:
            _622 <= _591;
        109:
            _622 <= _595;
        110:
            _622 <= _600;
        111:
            _622 <= _609;
        112:
            _622 <= _316;
        113:
            _622 <= cfg_t1_crc_poly_lo;
        114:
            _622 <= cfg_t1_crc_poly_hi;
        115:
            _622 <= cfg_t1_crc_init_lo;
        116:
            _622 <= cfg_t1_crc_init_hi;
        default:
            _622 <= _316;
        endcase
    end
    assign _623 = _319 ? _622 : host_miso_shift;
    assign _624 = _314 ? _623 : host_miso_shift;
    assign _307 = 5'b01001;
    assign _308 = host_bit_count < _307;
    assign _309 = ~ _308;
    assign _302 = ~ host_cs_n_s2;
    assign _297 = ~ host_sck_s2;
    assign _301 = _297 & host_sck_prev;
    assign _303 = _301 & _302;
    assign _310 = _303 & _309;
    assign _628 = _310 ? _627 : _624;
    assign _629 = host_cs_n_s2 ? host_miso_shift : _628;
    assign _3 = _629;
    always @(posedge _152) begin
        if (_150)
            host_miso_shift <= _316;
        else
            host_miso_shift <= _3;
    end
    assign _4636 = host_miso_shift[15:15];
    assign _4635 = cfg_ctrl[0:0];
    assign _4633 = t0_rx_level == _482;
    assign _4634 = ~ _4633;
    assign _4630 = 3'b100;
    assign _4631 = t0_tx_level == _4630;
    assign _4629 = cfg_ctrl[1:1];
    assign _4627 = t1_rx_level == _482;
    assign _4628 = ~ _4627;
    assign _4625 = t1_tx_level == _4630;
    assign _4602 = _651[9:0];
    assign _4599 = 10'b0000000001;
    assign _4600 = buf_ptr + _4599;
    assign _636 = 7'b1101011;
    assign _637 = _330 == _636;
    assign _633 = _329[7:7];
    assign _634 = ~ _633;
    assign _635 = _632 & _634;
    assign _638 = _635 & _637;
    assign _4 = _638;
    assign _4597 = _4 & _4565;
    assign _4587 = _1517 ? _2782 : _1534;
    assign _4588 = ~ _4587;
    assign _4584 = _2777 & _1517;
    assign _4585 = ~ _4584;
    assign _4564 = 2'b00;
    assign _4565 = _545 == _4564;
    assign _4562 = _647 == _636;
    assign _4560 = _641 & _645;
    assign _4563 = _4560 & _4562;
    assign _4566 = _4563 & _4565;
    assign _4539 = { _4564,
                     _3297 };
    assign _381 = ~ _380;
    assign _4533 = _905 & _901;
    assign _4531 = ~ _380;
    assign _4529 = ~ _859;
    assign _4527 = _687 == _4630;
    assign _684 = 4'b0000;
    assign _4497 = 4'b0001;
    assign _4498 = t0_delay_left - _4497;
    assign _4492 = _4490[3:2];
    assign _4493 = { _4564,
                     _4492 };
    assign _4489 = 4'b0111;
    assign _4488 = 4'b1111;
    assign _4487 = _1745[0:0];
    assign _4490 = _4487 ? _4489 : _4488;
    assign _4486 = _1745[1:1];
    assign _4494 = _4486 ? _4493 : _4490;
    assign _4495 = _2157 & _4494;
    assign _902 = _901 & _380;
    assign _380 = t0_rx_level == _4630;
    assign _867 = ~ _859;
    assign _866 = _687 == _4630;
    assign _868 = _866 & _867;
    assign _869 = _868 & _380;
    assign _858 = _687 == _4630;
    assign _860 = _858 & _859;
    assign _863 = _860 & _862;
    assign _855 = ~ _854;
    assign _842 = ~ _841;
    assign _688 = 3'b001;
    assign _4480 = 16'b1111111111111111;
    assign _4470 = _132[5:0];
    assign _652 = _651[7:0];
    assign _648 = 7'b1000001;
    assign _649 = _647 == _648;
    assign _646 = _641 & _645;
    assign _650 = _646 & _649;
    assign _653 = _650 ? _652 : cfg_t0_start;
    assign _5 = _653;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_start <= _596;
        else
            cfg_t0_start <= _5;
    end
    assign _920 = cfg_t0_start[7:6];
    assign _914 = _132[1:0];
    assign _912 = 2'b11;
    assign _913 = _911 == _912;
    assign _915 = _913 ? _914 : t0_page;
    assign _910 = _687 == _989;
    assign _916 = _910 ? _915 : t0_page;
    assign _917 = _905 ? _916 : t0_page;
    assign _918 = _682 ? t0_page : _917;
    assign _919 = _676 ? t0_page : _918;
    assign _921 = _670 ? _920 : _919;
    assign _6 = _921;
    assign _7 = _6;
    always @(posedge _152) begin
        if (_150)
            t0_page <= _4564;
        else
            t0_page <= _7;
    end
    assign _4471 = { t0_page,
                     _4470 };
    assign _926 = _651[7:0];
    assign _923 = 7'b1000110;
    assign _924 = _647 == _923;
    assign _922 = _641 & _645;
    assign _925 = _922 & _924;
    assign _927 = _925 ? _926 : cfg_t0_timeout_vector;
    assign _8 = _927;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_timeout_vector <= _596;
        else
            cfg_t0_timeout_vector <= _8;
    end
    assign _4469 = _687 == _482;
    assign _4472 = _4469 ? _4471 : cfg_t0_timeout_vector;
    assign _4466 = 8'b00000001;
    assign _4467 = t0_pc + _4466;
    assign _935 = 16'b0000000000000001;
    assign _936 = _851 - _935;
    assign _937 = _934 ? _936 : t0_wait_count;
    assign _938 = _682 ? t0_wait_count : _937;
    assign _939 = _676 ? t0_wait_count : _938;
    assign _941 = _670 ? _316 : _939;
    assign _9 = _941;
    assign _10 = _9;
    always @(posedge _152) begin
        if (_150)
            t0_wait_count <= _316;
        else
            t0_wait_count <= _10;
    end
    assign _943 = 7'b1001011;
    assign _944 = _647 == _943;
    assign _942 = _641 & _645;
    assign _945 = _942 & _944;
    assign _946 = _945 ? _651 : cfg_t0_timeout;
    assign _11 = _946;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_timeout <= _316;
        else
            cfg_t0_timeout <= _11;
    end
    assign _947 = 1'b1;
    assign _933 = ~ _853;
    assign _930 = ~ _841;
    assign _929 = _687 == _688;
    assign _931 = _929 & _930;
    assign _932 = _931 & _844;
    assign _934 = _932 & _933;
    assign _948 = _934 ? _947 : t0_waiting;
    assign _950 = _905 ? _626 : _948;
    assign _951 = _682 ? t0_waiting : _950;
    assign _952 = _676 ? t0_waiting : _951;
    assign _954 = _670 ? _626 : _952;
    assign _12 = _954;
    assign _13 = _12;
    always @(posedge _152) begin
        if (_150)
            t0_waiting <= _626;
        else
            t0_waiting <= _13;
    end
    assign _851 = t0_waiting ? t0_wait_count : cfg_t0_timeout;
    assign _853 = _851 == _316;
    assign _844 = _132[4:4];
    assign _854 = _844 & _853;
    assign _840 = _132[8:8];
    assign _838 = _830[7:7];
    assign _837 = _830[6:6];
    assign _836 = _830[5:5];
    assign _835 = _830[4:4];
    assign _834 = _830[3:3];
    assign _833 = _830[2:2];
    assign _832 = _830[1:1];
    assign _831 = _830[0:0];
    assign _690 = _132[7:5];
    always @* begin
        case (_690)
        0:
            _839 <= _831;
        1:
            _839 <= _832;
        2:
            _839 <= _833;
        3:
            _839 <= _834;
        4:
            _839 <= _835;
        5:
            _839 <= _836;
        6:
            _839 <= _837;
        default:
            _839 <= _838;
        endcase
    end
    assign _841 = _839 == _840;
    assign _4462 = ~ _841;
    assign _4461 = _687 == _688;
    assign _4463 = _4461 & _4462;
    assign _4464 = _4463 & _854;
    assign _4457 = t0_isr_count < cfg_t0_threshold;
    assign _4456 = t0_osr_count < cfg_t0_threshold;
    assign _4454 = t0_x == t0_y;
    assign _4455 = ~ _4454;
    assign _4451 = t0_y == _316;
    assign _4452 = ~ _4451;
    assign _4453 = ~ _4452;
    assign _4436 = t0_x - _935;
    assign _4433 = 3'b010;
    assign _4434 = _4400 == _4433;
    assign _4437 = _4434 ? _4436 : t0_x;
    assign _4430 = _4395 == _235;
    assign _4431 = _4430 ? _1080 : t0_x;
    assign _4425 = _980 == _482;
    assign _4426 = _4425 ? _1652 : t0_x;
    assign _4427 = _986 ? _4426 : t0_x;
    assign _4421 = _911 == _235;
    assign _4422 = _4421 ? _1777 : t0_x;
    assign _4381 = ~ _4377;
    assign _4380 = _4375 | _4377;
    assign _4379 = _4375 & _4377;
    assign _4376 = _132[4:4];
    assign _4377 = _4376 ? t0_y : t0_x;
    assign _4404 = t0_y - _935;
    assign _4402 = _4400 == _4630;
    assign _4405 = _4402 ? _4404 : t0_y;
    assign _4395 = _132[8:7];
    assign _4397 = _4395 == _238;
    assign _4398 = _4397 ? _1080 : t0_y;
    assign _1644 = cfg_t0_shift[4:4];
    assign _1645 = { _1644,
                     _1644 };
    assign _1646 = { _1645,
                     _1645 };
    assign _1647 = { _1646,
                     _1646 };
    assign _1648 = { _1647,
                     _1647 };
    assign _1649 = { _1648,
                     _1648 };
    assign _1010 = 32'b00000000000000000000000000000000;
    assign _956 = 7'b1100011;
    assign _957 = _647 == _956;
    assign _955 = _641 & _645;
    assign _958 = _955 & _957;
    assign _959 = _958 ? _651 : cfg_t0_crc_init_lo;
    assign _14 = _959;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_crc_init_lo <= _316;
        else
            cfg_t0_crc_init_lo <= _14;
    end
    assign _961 = 7'b1100100;
    assign _962 = _647 == _961;
    assign _960 = _641 & _645;
    assign _963 = _960 & _962;
    assign _964 = _963 ? _651 : cfg_t0_crc_init_hi;
    assign _15 = _964;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_crc_init_hi <= _316;
        else
            cfg_t0_crc_init_hi <= _15;
    end
    assign _1241 = { cfg_t0_crc_init_hi,
                     cfg_t0_crc_init_lo };
    assign _1238 = t0_crc[31:16];
    assign _1239 = { _316,
                     _1238 };
    assign _1240 = _990 ? _1239 : _1235;
    assign _1242 = _988 ? _1241 : _1240;
    assign _1243 = _986 ? _1242 : _1235;
    assign _1236 = _687 == _771;
    assign _1244 = _1236 ? _1243 : _1235;
    assign _1224 = _1204[15:15];
    assign _1223 = _1204[14:14];
    assign _1222 = _1204[13:13];
    assign _1221 = _1204[12:12];
    assign _1220 = _1204[11:11];
    assign _1219 = _1204[10:10];
    assign _1218 = _1204[9:9];
    assign _1217 = _1204[8:8];
    assign _1216 = _1204[7:7];
    assign _1215 = _1204[6:6];
    assign _1214 = _1204[5:5];
    assign _1213 = _1204[4:4];
    assign _1212 = _1204[3:3];
    assign _1211 = _1204[2:2];
    assign _1210 = _1204[1:1];
    assign _1209 = _1204[0:0];
    assign _1206 = 5'b00001;
    assign _1207 = _895 - _1206;
    assign _1208 = _1207[3:0];
    always @* begin
        case (_1208)
        0:
            _1225 <= _1209;
        1:
            _1225 <= _1210;
        2:
            _1225 <= _1211;
        3:
            _1225 <= _1212;
        4:
            _1225 <= _1213;
        5:
            _1225 <= _1214;
        6:
            _1225 <= _1215;
        7:
            _1225 <= _1216;
        8:
            _1225 <= _1217;
        9:
            _1225 <= _1218;
        10:
            _1225 <= _1219;
        11:
            _1225 <= _1220;
        12:
            _1225 <= _1221;
        13:
            _1225 <= _1222;
        14:
            _1225 <= _1223;
        default:
            _1225 <= _1224;
        endcase
    end
    assign _1203 = _1202 & _1048;
    assign _1204 = _1002 ? _1203 : _1080;
    assign _1205 = _1204[0:0];
    assign _1019 = _1002 ? _1018 : _1017;
    assign _1226 = _1019 ? _1225 : _1205;
    assign _1016 = t0_crc[0:0];
    assign _1227 = _1016 ^ _1226;
    assign _1228 = { _1227,
                     _1227 };
    assign _1229 = { _1228,
                     _1228 };
    assign _1230 = { _1229,
                     _1229 };
    assign _1231 = { _1230,
                     _1230 };
    assign _1232 = { _1231,
                     _1231 };
    assign _966 = 7'b1100001;
    assign _967 = _647 == _966;
    assign _965 = _641 & _645;
    assign _968 = _965 & _967;
    assign _969 = _968 ? _651 : cfg_t0_crc_poly_lo;
    assign _16 = _969;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_crc_poly_lo <= _316;
        else
            cfg_t0_crc_poly_lo <= _16;
    end
    assign _971 = 7'b1100010;
    assign _972 = _647 == _971;
    assign _970 = _641 & _645;
    assign _973 = _970 & _972;
    assign _974 = _973 ? _651 : cfg_t0_crc_poly_hi;
    assign _17 = _974;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_crc_poly_hi <= _316;
        else
            cfg_t0_crc_poly_hi <= _17;
    end
    assign _1015 = { cfg_t0_crc_poly_hi,
                     cfg_t0_crc_poly_lo };
    assign _1233 = _1015 & _1232;
    assign _1013 = t0_crc[31:1];
    assign _1014 = { _626,
                     _1013 };
    assign _1234 = _1014 ^ _1233;
    assign _1006 = _687 == _4433;
    assign _1003 = 3'b011;
    assign _1004 = _687 == _1003;
    assign _1002 = cfg_t0_shift[5:5];
    assign _1007 = _1002 ? _1006 : _1004;
    assign _989 = 3'b110;
    assign _990 = _983 == _989;
    assign _991 = _990 ? gnd : t0_crc_run;
    assign _988 = _980 == _989;
    assign _993 = _988 ? _947 : _991;
    assign _994 = _986 ? _993 : t0_crc_run;
    assign _979 = _687 == _771;
    assign _995 = _979 ? _994 : t0_crc_run;
    assign _996 = _905 ? _995 : t0_crc_run;
    assign _997 = _682 ? t0_crc_run : _996;
    assign _998 = _676 ? t0_crc_run : _997;
    assign _1000 = _670 ? _947 : _998;
    assign _18 = _1000;
    assign _19 = _18;
    always @(posedge _152) begin
        if (_150)
            t0_crc_run <= _626;
        else
            t0_crc_run <= _19;
    end
    assign _1001 = _905 & t0_crc_run;
    assign _1008 = _1001 & _1007;
    assign _1235 = _1008 ? _1234 : t0_crc;
    assign _1245 = _905 ? _1244 : _1235;
    assign _1246 = _682 ? t0_crc : _1245;
    assign _1247 = _676 ? t0_crc : _1246;
    assign _1248 = _670 ? _1241 : _1247;
    assign _20 = _1248;
    assign _21 = _20;
    always @(posedge _152) begin
        if (_150)
            t0_crc <= _1010;
        else
            t0_crc <= _21;
    end
    assign _1650 = t0_crc ^ _1649;
    assign _1651 = _1650[15:0];
    assign _827 = _750[0:0];
    assign _824 = 3'b111;
    assign _825 = _820 == _824;
    assign _826 = _691 & _825;
    assign _828 = _826 ? smp_strobe : _827;
    assign _820 = _692 + _693;
    assign _822 = _820 == _482;
    assign _823 = _691 & _822;
    assign _829 = _823 ? smp_data : _828;
    assign _817 = _750[1:1];
    assign _815 = _810 == _482;
    assign _816 = _691 & _815;
    assign _818 = _816 ? smp_strobe : _817;
    assign _810 = _692 + _693;
    assign _812 = _810 == _688;
    assign _813 = _691 & _812;
    assign _819 = _813 ? smp_data : _818;
    assign _807 = _750[2:2];
    assign _805 = _800 == _688;
    assign _806 = _691 & _805;
    assign _808 = _806 ? smp_strobe : _807;
    assign _800 = _692 + _693;
    assign _802 = _800 == _4433;
    assign _803 = _691 & _802;
    assign _809 = _803 ? smp_data : _808;
    assign _797 = _750[3:3];
    assign _795 = _790 == _4433;
    assign _796 = _691 & _795;
    assign _798 = _796 ? smp_strobe : _797;
    assign _790 = _692 + _693;
    assign _792 = _790 == _1003;
    assign _793 = _691 & _792;
    assign _799 = _793 ? smp_data : _798;
    assign _787 = _750[4:4];
    assign _785 = _780 == _1003;
    assign _786 = _691 & _785;
    assign _788 = _786 ? smp_strobe : _787;
    assign _780 = _692 + _693;
    assign _782 = _780 == _4630;
    assign _783 = _691 & _782;
    assign _789 = _783 ? smp_data : _788;
    assign _777 = _750[5:5];
    assign _775 = _770 == _4630;
    assign _776 = _691 & _775;
    assign _778 = _776 ? smp_strobe : _777;
    assign _771 = 3'b101;
    assign _770 = _692 + _693;
    assign _772 = _770 == _771;
    assign _773 = _691 & _772;
    assign _779 = _773 ? smp_data : _778;
    assign _767 = _750[6:6];
    assign _765 = _760 == _771;
    assign _766 = _691 & _765;
    assign _768 = _766 ? smp_strobe : _767;
    assign _760 = _692 + _693;
    assign _762 = _760 == _989;
    assign _763 = _691 & _762;
    assign _769 = _763 ? smp_data : _768;
    assign _1413 = _1412 ? _1406 : smp_data;
    assign _1406 = _1405 ? _1352 : smp_data;
    assign _1407 = _1402 ? _1371 : _1406;
    assign _1414 = _1253 ? _1413 : _1407;
    assign _1415 = _691 ? _1414 : _626;
    assign _22 = _1415;
    always @(posedge _152) begin
        if (_150)
            smp_data <= _626;
        else
            smp_data <= _22;
    end
    assign _1502 = _1412 ? _1405 : smp_strobe;
    assign _1400 = ~ _1399;
    assign _1401 = _1398 | _1400;
    assign _1402 = _1379 & _1401;
    assign _1399 = cfg_smp_ctrl[5:5];
    assign _1403 = ~ _1399;
    assign _1439 = _1412 ? _1398 : smp_synced;
    assign _1435 = _1428 == cfg_smp_sync;
    assign _1436 = _1379 & _1435;
    assign _1420 = _651[7:0];
    assign _1417 = 7'b1101110;
    assign _1418 = _647 == _1417;
    assign _1416 = _641 & _645;
    assign _1419 = _1416 & _1418;
    assign _1421 = _1419 ? _1420 : cfg_smp_sync;
    assign _23 = _1421;
    always @(posedge _152) begin
        if (_150)
            cfg_smp_sync <= _596;
        else
            cfg_smp_sync <= _23;
    end
    assign _1431 = _1412 ? _1426 : smp_history;
    assign _1427 = _1426[7:1];
    assign _1428 = { _1371,
                     _1427 };
    assign _1425 = _1389 ? _1394 : smp_history;
    assign _1426 = _1315 ? _1425 : _596;
    assign _1376 = ~ _1375;
    assign _1369 = _1367 == _1368;
    assign _1342 = _1340 == _482;
    assign _1343 = ~ _1342;
    assign _1344 = _1339 & _1343;
    assign _1370 = _1344 & _1369;
    assign _1377 = _1370 & _1376;
    assign _1378 = ~ _1377;
    assign _1379 = _1339 & _1378;
    assign _1429 = _1379 ? _1428 : _1426;
    assign _1430 = _1330 ? _1429 : _596;
    assign _1432 = _1253 ? _1431 : _1430;
    assign _1433 = _691 ? _1432 : _596;
    assign _24 = _1433;
    always @(posedge _152) begin
        if (_150)
            smp_history <= _596;
        else
            smp_history <= _24;
    end
    assign _1393 = smp_history[7:1];
    assign _1394 = { _1352,
                     _1393 };
    assign _1395 = _1394 == cfg_smp_sync;
    assign _1396 = _1389 & _1395;
    assign _1397 = smp_synced | _1396;
    assign _1398 = _1315 & _1397;
    assign _1437 = _1398 | _1436;
    assign _1438 = _1330 & _1437;
    assign _1440 = _1253 ? _1439 : _1438;
    assign _1441 = _691 ? _1440 : _626;
    assign _25 = _1441;
    always @(posedge _152) begin
        if (_150)
            smp_synced <= _626;
        else
            smp_synced <= _25;
    end
    assign _1404 = smp_synced | _1403;
    assign _1386 = ~ _1357;
    assign _1459 = _1412 ? _1367 : smp_run;
    assign _1454 = _1367 + _4497;
    assign _1368 = { gnd,
                     _1340 };
    assign _1451 = _1368 < _1367;
    assign _1452 = ~ _1451;
    assign _1455 = _1452 ? _1454 : _1367;
    assign _1374 = _1371 ^ _1373;
    assign _1375 = ~ _1374;
    assign _1456 = _1375 ? _1455 : _4497;
    assign _1363 = smp_run + _4497;
    assign _1359 = { gnd,
                     _1340 };
    assign _1360 = _1359 < smp_run;
    assign _1361 = ~ _1360;
    assign _1364 = _1361 ? _1363 : smp_run;
    assign _1445 = _1412 ? _1373 : smp_slevel;
    assign _1371 = smp_mid ^ _1351;
    assign _1372 = _1347 ? _1352 : smp_slevel;
    assign _1373 = _1315 & _1372;
    assign _1443 = _1339 ? _1371 : _1373;
    assign _1444 = _1330 & _1443;
    assign _1446 = _1253 ? _1445 : _1444;
    assign _1447 = _691 ? _1446 : _626;
    assign _26 = _1447;
    always @(posedge _152) begin
        if (_150)
            smp_slevel <= _626;
        else
            smp_slevel <= _26;
    end
    assign _1351 = cfg_smp_ctrl[4:4];
    assign _1352 = _1277 ^ _1351;
    assign _1356 = _1352 ^ smp_slevel;
    assign _1357 = ~ _1356;
    assign _1365 = _1357 ? _1364 : _4497;
    assign _1366 = _1347 ? _1365 : smp_run;
    assign _1367 = _1315 ? _1366 : _684;
    assign _1338 = _1336 == _1337;
    assign _1339 = _1330 & _1338;
    assign _1457 = _1339 ? _1456 : _1367;
    assign _1458 = _1330 ? _1457 : _684;
    assign _1460 = _1253 ? _1459 : _1458;
    assign _1461 = _691 ? _1460 : _684;
    assign _27 = _1461;
    always @(posedge _152) begin
        if (_150)
            smp_run <= _684;
        else
            smp_run <= _27;
    end
    assign _1384 = smp_run == _1359;
    assign _1340 = cfg_smp_pre[15:13];
    assign _1381 = _1340 == _482;
    assign _1382 = ~ _1381;
    assign _1383 = _1347 & _1382;
    assign _1385 = _1383 & _1384;
    assign _1387 = _1385 & _1386;
    assign _1388 = ~ _1387;
    assign _1337 = cfg_smp_time[9:5];
    assign _1346 = _1308 == _1337;
    assign _1314 = _1292 ? _1302 : smp_carrier;
    assign _1284 = 5'b00000;
    assign _1484 = _1412 ? _1308 : smp_phase;
    assign _1333 = _1308 + _1206;
    assign _1334 = _1313 ? _1308 : _1333;
    assign _1286 = cfg_smp_time[4:0];
    assign _1305 = smp_phase + _1206;
    assign _1306 = _1292 ? smp_phase : _1305;
    assign _1300 = smp_missed < _1294;
    assign _1301 = _1296 | _1300;
    assign _1474 = _1412 ? _1315 : smp_carrier;
    assign _1322 = smp_missed + _688;
    assign _1470 = _1412 ? _1325 : smp_missed;
    assign _1466 = _1325 + _688;
    assign _1463 = ~ _1318;
    assign _1464 = _1328 & _1463;
    assign _1467 = _1464 ? _1466 : _1325;
    assign _1469 = _1311 ? _482 : _1467;
    assign _1471 = _1253 ? _1470 : _1469;
    assign _1472 = _691 ? _1471 : _482;
    assign _28 = _1472;
    always @(posedge _152) begin
        if (_150)
            smp_missed <= _482;
        else
            smp_missed <= _28;
    end
    assign _1296 = _1294 == _824;
    assign _1319 = ~ _1296;
    assign _1320 = _1302 & _1319;
    assign _1323 = _1320 ? _1322 : smp_missed;
    assign _1325 = _1289 ? _482 : _1323;
    assign _1326 = _1325 < _1294;
    assign _1294 = cfg_smp_ctrl[8:6];
    assign _1318 = _1294 == _824;
    assign _1327 = _1318 | _1326;
    assign _1316 = _1313 & _1315;
    assign _1328 = _1316 & _1327;
    assign _1312 = _1308 < _1290;
    assign _1313 = ~ _1312;
    assign _1329 = _1313 ? _1328 : _1315;
    assign _1330 = _1311 | _1329;
    assign _1475 = _1253 ? _1474 : _1330;
    assign _1476 = _691 ? _1475 : _626;
    assign _29 = _1476;
    always @(posedge _152) begin
        if (_150)
            smp_carrier <= _626;
        else
            smp_carrier <= _29;
    end
    assign _593 = 15'b000000000000000;
    assign _1481 = _651[14:0];
    assign _1478 = 7'b1101101;
    assign _1479 = _647 == _1478;
    assign _1477 = _641 & _645;
    assign _1480 = _1477 & _1479;
    assign _1482 = _1480 ? _1481 : cfg_smp_time;
    assign _30 = _1482;
    always @(posedge _152) begin
        if (_150)
            cfg_smp_time <= _593;
        else
            cfg_smp_time <= _30;
    end
    assign _1290 = cfg_smp_time[14:10];
    assign _1291 = smp_phase < _1290;
    assign _1292 = ~ _1291;
    assign _1293 = _1292 & smp_carrier;
    assign _1302 = _1293 & _1301;
    assign _1303 = _1289 | _1302;
    assign _1308 = _1303 ? _1284 : _1306;
    assign _1309 = _1308 < _1286;
    assign _1310 = ~ _1309;
    assign _1278 = smp_mid ^ _1277;
    assign _1311 = _1278 & _1310;
    assign _1331 = _1311 | _1328;
    assign _1336 = _1331 ? _1284 : _1334;
    assign _1485 = _1253 ? _1484 : _1336;
    assign _1486 = _691 ? _1485 : _1284;
    assign _31 = _1486;
    always @(posedge _152) begin
        if (_150)
            smp_phase <= _1284;
        else
            smp_phase <= _31;
    end
    assign _1287 = smp_phase < _1286;
    assign _1288 = ~ _1287;
    assign _1490 = smp_pre + _4599;
    assign _1491 = _1490 < _1250;
    assign _1492 = ~ _1491;
    assign _1494 = _1492 ? _561 : _1490;
    assign _1495 = _1253 ? _1494 : _561;
    assign _1496 = _691 ? _1495 : _561;
    assign _32 = _1496;
    always @(posedge _152) begin
        if (_150)
            smp_pre <= _561;
        else
            smp_pre <= _32;
    end
    assign _1412 = smp_pre == _561;
    assign _1498 = _1412 ? _1277 : smp_last;
    assign _1261 = _122[7:7];
    assign _1260 = _122[6:6];
    assign _1259 = _122[5:5];
    assign _1258 = _122[4:4];
    assign _1257 = _122[3:3];
    assign _1256 = _122[2:2];
    assign _1255 = _122[1:1];
    assign _1254 = _122[0:0];
    always @* begin
        case (_692)
        0:
            _1262 <= _1254;
        1:
            _1262 <= _1255;
        2:
            _1262 <= _1256;
        3:
            _1262 <= _1257;
        4:
            _1262 <= _1258;
        5:
            _1262 <= _1259;
        6:
            _1262 <= _1260;
        default:
            _1262 <= _1261;
        endcase
    end
    always @(negedge _152) begin
        if (_150)
            smp_fall <= _626;
        else
            smp_fall <= _1262;
    end
    always @(posedge _152) begin
        if (_150)
            smp_mid <= _626;
        else
            smp_mid <= smp_fall;
    end
    assign _1499 = _1253 ? _1498 : smp_mid;
    assign _1500 = _691 ? _1499 : _626;
    assign _33 = _1500;
    always @(posedge _152) begin
        if (_150)
            smp_last <= _626;
        else
            smp_last <= _33;
    end
    assign _1276 = pins_sync2[7:7];
    assign _1275 = pins_sync2[6:6];
    assign _1274 = pins_sync2[5:5];
    assign _1273 = pins_sync2[4:4];
    assign _1272 = pins_sync2[3:3];
    assign _1271 = pins_sync2[2:2];
    assign _1270 = pins_sync2[1:1];
    assign _1269 = pins_sync2[0:0];
    always @* begin
        case (_692)
        0:
            _1277 <= _1269;
        1:
            _1277 <= _1270;
        2:
            _1277 <= _1271;
        3:
            _1277 <= _1272;
        4:
            _1277 <= _1273;
        5:
            _1277 <= _1274;
        6:
            _1277 <= _1275;
        default:
            _1277 <= _1276;
        endcase
    end
    assign _1282 = _1277 ^ smp_last;
    assign _1289 = _1282 & _1288;
    assign _1315 = _1289 | _1314;
    assign _1347 = _1315 & _1346;
    assign _1389 = _1347 & _1388;
    assign _1405 = _1389 & _1404;
    assign _1501 = _1405 | _1402;
    assign _1250 = cfg_smp_pre[9:0];
    assign _1252 = _1250 == _561;
    assign _1253 = ~ _1252;
    assign _1503 = _1253 ? _1502 : _1501;
    assign _1504 = _691 & _1503;
    assign _34 = _1504;
    always @(posedge _152) begin
        if (_150)
            smp_strobe <= _626;
        else
            smp_strobe <= _34;
    end
    assign _748 = _747 & _746;
    assign _747 = pin_out[0:0];
    assign _746 = _710[0:0];
    assign _745 = cfg_pin_modes[1:0];
    always @* begin
        case (_745)
        0:
            _749 <= _746;
        1:
            _749 <= _747;
        2:
            _749 <= _748;
        default:
            _749 <= _746;
        endcase
    end
    assign _743 = _742 & _741;
    assign _742 = pin_out[1:1];
    assign _741 = _710[1:1];
    assign _740 = cfg_pin_modes[3:2];
    always @* begin
        case (_740)
        0:
            _744 <= _741;
        1:
            _744 <= _742;
        2:
            _744 <= _743;
        default:
            _744 <= _741;
        endcase
    end
    assign _738 = _737 & _736;
    assign _737 = pin_out[2:2];
    assign _736 = _710[2:2];
    assign _735 = cfg_pin_modes[5:4];
    always @* begin
        case (_735)
        0:
            _739 <= _736;
        1:
            _739 <= _737;
        2:
            _739 <= _738;
        default:
            _739 <= _736;
        endcase
    end
    assign _733 = _732 & _731;
    assign _732 = pin_out[3:3];
    assign _731 = _710[3:3];
    assign _730 = cfg_pin_modes[7:6];
    always @* begin
        case (_730)
        0:
            _734 <= _731;
        1:
            _734 <= _732;
        2:
            _734 <= _733;
        default:
            _734 <= _731;
        endcase
    end
    assign _728 = _727 & _726;
    assign _727 = pin_out[4:4];
    assign _726 = _710[4:4];
    assign _725 = cfg_pin_modes[9:8];
    always @* begin
        case (_725)
        0:
            _729 <= _726;
        1:
            _729 <= _727;
        2:
            _729 <= _728;
        default:
            _729 <= _726;
        endcase
    end
    assign _723 = _722 & _721;
    assign _722 = pin_out[5:5];
    assign _721 = _710[5:5];
    assign _720 = cfg_pin_modes[11:10];
    always @* begin
        case (_720)
        0:
            _724 <= _721;
        1:
            _724 <= _722;
        2:
            _724 <= _723;
        default:
            _724 <= _721;
        endcase
    end
    assign _718 = _717 & _716;
    assign _717 = pin_out[6:6];
    assign _716 = _710[6:6];
    assign _715 = cfg_pin_modes[13:12];
    always @* begin
        case (_715)
        0:
            _719 <= _716;
        1:
            _719 <= _717;
        2:
            _719 <= _718;
        default:
            _719 <= _716;
        endcase
    end
    assign _713 = _712 & _711;
    assign _168 = 8'b11111111;
    assign _4327 = _4200[7:7];
    assign _4326 = _4200[6:6];
    assign _4325 = _4200[5:5];
    assign _4324 = _4200[4:4];
    assign _4323 = _4200[3:3];
    assign _4322 = _4200[2:2];
    assign _4321 = _4200[1:1];
    assign _4320 = _4200[0:0];
    always @* begin
        case (_4314)
        0:
            _4328 <= _4320;
        1:
            _4328 <= _4321;
        2:
            _4328 <= _4322;
        3:
            _4328 <= _4323;
        4:
            _4328 <= _4324;
        5:
            _4328 <= _4325;
        6:
            _4328 <= _4326;
        default:
            _4328 <= _4327;
        endcase
    end
    assign _4319 = _4181[0:0];
    assign _4317 = { _4564,
                     _3742 };
    assign _4314 = _482 - _3778;
    assign _4315 = { gnd,
                     _4314 };
    assign _4318 = _4315 < _4317;
    assign _4329 = _4318 ? _4328 : _4319;
    assign _4310 = _4200[7:7];
    assign _4309 = _4200[6:6];
    assign _4308 = _4200[5:5];
    assign _4307 = _4200[4:4];
    assign _4306 = _4200[3:3];
    assign _4305 = _4200[2:2];
    assign _4304 = _4200[1:1];
    assign _4303 = _4200[0:0];
    always @* begin
        case (_4297)
        0:
            _4311 <= _4303;
        1:
            _4311 <= _4304;
        2:
            _4311 <= _4305;
        3:
            _4311 <= _4306;
        4:
            _4311 <= _4307;
        5:
            _4311 <= _4308;
        6:
            _4311 <= _4309;
        default:
            _4311 <= _4310;
        endcase
    end
    assign _4302 = _4181[1:1];
    assign _4300 = { _4564,
                     _3742 };
    assign _4297 = _688 - _3778;
    assign _4298 = { gnd,
                     _4297 };
    assign _4301 = _4298 < _4300;
    assign _4312 = _4301 ? _4311 : _4302;
    assign _4293 = _4200[7:7];
    assign _4292 = _4200[6:6];
    assign _4291 = _4200[5:5];
    assign _4290 = _4200[4:4];
    assign _4289 = _4200[3:3];
    assign _4288 = _4200[2:2];
    assign _4287 = _4200[1:1];
    assign _4286 = _4200[0:0];
    always @* begin
        case (_4280)
        0:
            _4294 <= _4286;
        1:
            _4294 <= _4287;
        2:
            _4294 <= _4288;
        3:
            _4294 <= _4289;
        4:
            _4294 <= _4290;
        5:
            _4294 <= _4291;
        6:
            _4294 <= _4292;
        default:
            _4294 <= _4293;
        endcase
    end
    assign _4285 = _4181[2:2];
    assign _4283 = { _4564,
                     _3742 };
    assign _4280 = _4433 - _3778;
    assign _4281 = { gnd,
                     _4280 };
    assign _4284 = _4281 < _4283;
    assign _4295 = _4284 ? _4294 : _4285;
    assign _4276 = _4200[7:7];
    assign _4275 = _4200[6:6];
    assign _4274 = _4200[5:5];
    assign _4273 = _4200[4:4];
    assign _4272 = _4200[3:3];
    assign _4271 = _4200[2:2];
    assign _4270 = _4200[1:1];
    assign _4269 = _4200[0:0];
    always @* begin
        case (_4263)
        0:
            _4277 <= _4269;
        1:
            _4277 <= _4270;
        2:
            _4277 <= _4271;
        3:
            _4277 <= _4272;
        4:
            _4277 <= _4273;
        5:
            _4277 <= _4274;
        6:
            _4277 <= _4275;
        default:
            _4277 <= _4276;
        endcase
    end
    assign _4268 = _4181[3:3];
    assign _4266 = { _4564,
                     _3742 };
    assign _4263 = _1003 - _3778;
    assign _4264 = { gnd,
                     _4263 };
    assign _4267 = _4264 < _4266;
    assign _4278 = _4267 ? _4277 : _4268;
    assign _4259 = _4200[7:7];
    assign _4258 = _4200[6:6];
    assign _4257 = _4200[5:5];
    assign _4256 = _4200[4:4];
    assign _4255 = _4200[3:3];
    assign _4254 = _4200[2:2];
    assign _4253 = _4200[1:1];
    assign _4252 = _4200[0:0];
    always @* begin
        case (_4246)
        0:
            _4260 <= _4252;
        1:
            _4260 <= _4253;
        2:
            _4260 <= _4254;
        3:
            _4260 <= _4255;
        4:
            _4260 <= _4256;
        5:
            _4260 <= _4257;
        6:
            _4260 <= _4258;
        default:
            _4260 <= _4259;
        endcase
    end
    assign _4251 = _4181[4:4];
    assign _4249 = { _4564,
                     _3742 };
    assign _4246 = _4630 - _3778;
    assign _4247 = { gnd,
                     _4246 };
    assign _4250 = _4247 < _4249;
    assign _4261 = _4250 ? _4260 : _4251;
    assign _4242 = _4200[7:7];
    assign _4241 = _4200[6:6];
    assign _4240 = _4200[5:5];
    assign _4239 = _4200[4:4];
    assign _4238 = _4200[3:3];
    assign _4237 = _4200[2:2];
    assign _4236 = _4200[1:1];
    assign _4235 = _4200[0:0];
    always @* begin
        case (_4229)
        0:
            _4243 <= _4235;
        1:
            _4243 <= _4236;
        2:
            _4243 <= _4237;
        3:
            _4243 <= _4238;
        4:
            _4243 <= _4239;
        5:
            _4243 <= _4240;
        6:
            _4243 <= _4241;
        default:
            _4243 <= _4242;
        endcase
    end
    assign _4234 = _4181[5:5];
    assign _4232 = { _4564,
                     _3742 };
    assign _4229 = _771 - _3778;
    assign _4230 = { gnd,
                     _4229 };
    assign _4233 = _4230 < _4232;
    assign _4244 = _4233 ? _4243 : _4234;
    assign _4225 = _4200[7:7];
    assign _4224 = _4200[6:6];
    assign _4223 = _4200[5:5];
    assign _4222 = _4200[4:4];
    assign _4221 = _4200[3:3];
    assign _4220 = _4200[2:2];
    assign _4219 = _4200[1:1];
    assign _4218 = _4200[0:0];
    always @* begin
        case (_4212)
        0:
            _4226 <= _4218;
        1:
            _4226 <= _4219;
        2:
            _4226 <= _4220;
        3:
            _4226 <= _4221;
        4:
            _4226 <= _4222;
        5:
            _4226 <= _4223;
        6:
            _4226 <= _4224;
        default:
            _4226 <= _4225;
        endcase
    end
    assign _4217 = _4181[6:6];
    assign _4215 = { _4564,
                     _3742 };
    assign _4212 = _989 - _3778;
    assign _4213 = { gnd,
                     _4212 };
    assign _4216 = _4213 < _4215;
    assign _4227 = _4216 ? _4226 : _4217;
    assign _4208 = _4200[7:7];
    assign _4207 = _4200[6:6];
    assign _4206 = _4200[5:5];
    assign _4205 = _4200[4:4];
    assign _4204 = _4200[3:3];
    assign _4203 = _4200[2:2];
    assign _4202 = _4200[1:1];
    assign _4195 = _4193[3:2];
    assign _4196 = { _4564,
                     _4195 };
    assign _4191 = _3741[3:1];
    assign _4192 = { _626,
                     _4191 };
    assign _4189 = _4186[0:0];
    assign _4193 = _4189 ? _4192 : _3741;
    assign _4188 = _4186[1:1];
    assign _4197 = _4188 ? _4196 : _4193;
    assign _4185 = { gnd,
                     _3742 };
    assign _4186 = _4630 - _4185;
    assign _4187 = _4186[2:2];
    assign _4199 = _4187 ? _684 : _4197;
    assign _4200 = { _684,
                     _4199 };
    assign _4201 = _4200[0:0];
    always @* begin
        case (_3779)
        0:
            _4209 <= _4201;
        1:
            _4209 <= _4202;
        2:
            _4209 <= _4203;
        3:
            _4209 <= _4204;
        4:
            _4209 <= _4205;
        5:
            _4209 <= _4206;
        6:
            _4209 <= _4207;
        default:
            _4209 <= _4208;
        endcase
    end
    assign _4177 = _2593[7:7];
    assign _4176 = _2593[6:6];
    assign _4175 = _2593[5:5];
    assign _4174 = _2593[4:4];
    assign _4173 = _2593[3:3];
    assign _4172 = _2593[2:2];
    assign _4171 = _2593[1:1];
    assign _4170 = _2593[0:0];
    always @* begin
        case (_4166)
        0:
            _4178 <= _4170;
        1:
            _4178 <= _4171;
        2:
            _4178 <= _4172;
        3:
            _4178 <= _4173;
        4:
            _4178 <= _4174;
        5:
            _4178 <= _4175;
        6:
            _4178 <= _4176;
        default:
            _4178 <= _4177;
        endcase
    end
    assign _4169 = _48[0:0];
    assign _4166 = _482 - _3929;
    assign _4167 = { _4564,
                     _4166 };
    assign _4168 = _4167 < _2408;
    assign _4179 = _4168 ? _4178 : _4169;
    assign _4161 = _2593[7:7];
    assign _4160 = _2593[6:6];
    assign _4159 = _2593[5:5];
    assign _4158 = _2593[4:4];
    assign _4157 = _2593[3:3];
    assign _4156 = _2593[2:2];
    assign _4155 = _2593[1:1];
    assign _4154 = _2593[0:0];
    always @* begin
        case (_4150)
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
    assign _4153 = _48[1:1];
    assign _4150 = _688 - _3929;
    assign _4151 = { _4564,
                     _4150 };
    assign _4152 = _4151 < _2408;
    assign _4163 = _4152 ? _4162 : _4153;
    assign _4145 = _2593[7:7];
    assign _4144 = _2593[6:6];
    assign _4143 = _2593[5:5];
    assign _4142 = _2593[4:4];
    assign _4141 = _2593[3:3];
    assign _4140 = _2593[2:2];
    assign _4139 = _2593[1:1];
    assign _4138 = _2593[0:0];
    always @* begin
        case (_4134)
        0:
            _4146 <= _4138;
        1:
            _4146 <= _4139;
        2:
            _4146 <= _4140;
        3:
            _4146 <= _4141;
        4:
            _4146 <= _4142;
        5:
            _4146 <= _4143;
        6:
            _4146 <= _4144;
        default:
            _4146 <= _4145;
        endcase
    end
    assign _4137 = _48[2:2];
    assign _4134 = _4433 - _3929;
    assign _4135 = { _4564,
                     _4134 };
    assign _4136 = _4135 < _2408;
    assign _4147 = _4136 ? _4146 : _4137;
    assign _4129 = _2593[7:7];
    assign _4128 = _2593[6:6];
    assign _4127 = _2593[5:5];
    assign _4126 = _2593[4:4];
    assign _4125 = _2593[3:3];
    assign _4124 = _2593[2:2];
    assign _4123 = _2593[1:1];
    assign _4122 = _2593[0:0];
    always @* begin
        case (_4118)
        0:
            _4130 <= _4122;
        1:
            _4130 <= _4123;
        2:
            _4130 <= _4124;
        3:
            _4130 <= _4125;
        4:
            _4130 <= _4126;
        5:
            _4130 <= _4127;
        6:
            _4130 <= _4128;
        default:
            _4130 <= _4129;
        endcase
    end
    assign _4121 = _48[3:3];
    assign _4118 = _1003 - _3929;
    assign _4119 = { _4564,
                     _4118 };
    assign _4120 = _4119 < _2408;
    assign _4131 = _4120 ? _4130 : _4121;
    assign _4113 = _2593[7:7];
    assign _4112 = _2593[6:6];
    assign _4111 = _2593[5:5];
    assign _4110 = _2593[4:4];
    assign _4109 = _2593[3:3];
    assign _4108 = _2593[2:2];
    assign _4107 = _2593[1:1];
    assign _4106 = _2593[0:0];
    always @* begin
        case (_4102)
        0:
            _4114 <= _4106;
        1:
            _4114 <= _4107;
        2:
            _4114 <= _4108;
        3:
            _4114 <= _4109;
        4:
            _4114 <= _4110;
        5:
            _4114 <= _4111;
        6:
            _4114 <= _4112;
        default:
            _4114 <= _4113;
        endcase
    end
    assign _4105 = _48[4:4];
    assign _4102 = _4630 - _3929;
    assign _4103 = { _4564,
                     _4102 };
    assign _4104 = _4103 < _2408;
    assign _4115 = _4104 ? _4114 : _4105;
    assign _4097 = _2593[7:7];
    assign _4096 = _2593[6:6];
    assign _4095 = _2593[5:5];
    assign _4094 = _2593[4:4];
    assign _4093 = _2593[3:3];
    assign _4092 = _2593[2:2];
    assign _4091 = _2593[1:1];
    assign _4090 = _2593[0:0];
    always @* begin
        case (_4086)
        0:
            _4098 <= _4090;
        1:
            _4098 <= _4091;
        2:
            _4098 <= _4092;
        3:
            _4098 <= _4093;
        4:
            _4098 <= _4094;
        5:
            _4098 <= _4095;
        6:
            _4098 <= _4096;
        default:
            _4098 <= _4097;
        endcase
    end
    assign _4089 = _48[5:5];
    assign _4086 = _771 - _3929;
    assign _4087 = { _4564,
                     _4086 };
    assign _4088 = _4087 < _2408;
    assign _4099 = _4088 ? _4098 : _4089;
    assign _4081 = _2593[7:7];
    assign _4080 = _2593[6:6];
    assign _4079 = _2593[5:5];
    assign _4078 = _2593[4:4];
    assign _4077 = _2593[3:3];
    assign _4076 = _2593[2:2];
    assign _4075 = _2593[1:1];
    assign _4074 = _2593[0:0];
    always @* begin
        case (_4070)
        0:
            _4082 <= _4074;
        1:
            _4082 <= _4075;
        2:
            _4082 <= _4076;
        3:
            _4082 <= _4077;
        4:
            _4082 <= _4078;
        5:
            _4082 <= _4079;
        6:
            _4082 <= _4080;
        default:
            _4082 <= _4081;
        endcase
    end
    assign _4073 = _48[6:6];
    assign _4070 = _989 - _3929;
    assign _4071 = { _4564,
                     _4070 };
    assign _4072 = _4071 < _2408;
    assign _4083 = _4072 ? _4082 : _4073;
    assign _4065 = _2593[7:7];
    assign _4064 = _2593[6:6];
    assign _4063 = _2593[5:5];
    assign _4062 = _2593[4:4];
    assign _4061 = _2593[3:3];
    assign _4060 = _2593[2:2];
    assign _4059 = _2593[1:1];
    assign _4058 = _2593[0:0];
    always @* begin
        case (_4054)
        0:
            _4066 <= _4058;
        1:
            _4066 <= _4059;
        2:
            _4066 <= _4060;
        3:
            _4066 <= _4061;
        4:
            _4066 <= _4062;
        5:
            _4066 <= _4063;
        6:
            _4066 <= _4064;
        default:
            _4066 <= _4065;
        endcase
    end
    assign _4057 = _48[7:7];
    assign _4054 = _824 - _3929;
    assign _4055 = { _4564,
                     _4054 };
    assign _4056 = _4055 < _2408;
    assign _4067 = _4056 ? _4066 : _4057;
    assign _4180 = { _4067,
                     _4083,
                     _4099,
                     _4115,
                     _4131,
                     _4147,
                     _4163,
                     _4179 };
    assign _4047 = _3478[7:7];
    assign _4046 = _3478[6:6];
    assign _4045 = _3478[5:5];
    assign _4044 = _3478[4:4];
    assign _4043 = _3478[3:3];
    assign _4042 = _3478[2:2];
    assign _4041 = _3478[1:1];
    assign _4040 = _3478[0:0];
    always @* begin
        case (_4036)
        0:
            _4048 <= _4040;
        1:
            _4048 <= _4041;
        2:
            _4048 <= _4042;
        3:
            _4048 <= _4043;
        4:
            _4048 <= _4044;
        5:
            _4048 <= _4045;
        6:
            _4048 <= _4046;
        default:
            _4048 <= _4047;
        endcase
    end
    assign _4039 = _48[0:0];
    assign _4036 = _482 - _3929;
    assign _4037 = { gnd,
                     _4036 };
    assign _4038 = _4037 < _3932;
    assign _4049 = _4038 ? _4048 : _4039;
    assign _4032 = _3478[7:7];
    assign _4031 = _3478[6:6];
    assign _4030 = _3478[5:5];
    assign _4029 = _3478[4:4];
    assign _4028 = _3478[3:3];
    assign _4027 = _3478[2:2];
    assign _4026 = _3478[1:1];
    assign _4025 = _3478[0:0];
    always @* begin
        case (_4021)
        0:
            _4033 <= _4025;
        1:
            _4033 <= _4026;
        2:
            _4033 <= _4027;
        3:
            _4033 <= _4028;
        4:
            _4033 <= _4029;
        5:
            _4033 <= _4030;
        6:
            _4033 <= _4031;
        default:
            _4033 <= _4032;
        endcase
    end
    assign _4024 = _48[1:1];
    assign _4021 = _688 - _3929;
    assign _4022 = { gnd,
                     _4021 };
    assign _4023 = _4022 < _3932;
    assign _4034 = _4023 ? _4033 : _4024;
    assign _4017 = _3478[7:7];
    assign _4016 = _3478[6:6];
    assign _4015 = _3478[5:5];
    assign _4014 = _3478[4:4];
    assign _4013 = _3478[3:3];
    assign _4012 = _3478[2:2];
    assign _4011 = _3478[1:1];
    assign _4010 = _3478[0:0];
    always @* begin
        case (_4006)
        0:
            _4018 <= _4010;
        1:
            _4018 <= _4011;
        2:
            _4018 <= _4012;
        3:
            _4018 <= _4013;
        4:
            _4018 <= _4014;
        5:
            _4018 <= _4015;
        6:
            _4018 <= _4016;
        default:
            _4018 <= _4017;
        endcase
    end
    assign _4009 = _48[2:2];
    assign _4006 = _4433 - _3929;
    assign _4007 = { gnd,
                     _4006 };
    assign _4008 = _4007 < _3932;
    assign _4019 = _4008 ? _4018 : _4009;
    assign _4002 = _3478[7:7];
    assign _4001 = _3478[6:6];
    assign _4000 = _3478[5:5];
    assign _3999 = _3478[4:4];
    assign _3998 = _3478[3:3];
    assign _3997 = _3478[2:2];
    assign _3996 = _3478[1:1];
    assign _3995 = _3478[0:0];
    always @* begin
        case (_3991)
        0:
            _4003 <= _3995;
        1:
            _4003 <= _3996;
        2:
            _4003 <= _3997;
        3:
            _4003 <= _3998;
        4:
            _4003 <= _3999;
        5:
            _4003 <= _4000;
        6:
            _4003 <= _4001;
        default:
            _4003 <= _4002;
        endcase
    end
    assign _3994 = _48[3:3];
    assign _3991 = _1003 - _3929;
    assign _3992 = { gnd,
                     _3991 };
    assign _3993 = _3992 < _3932;
    assign _4004 = _3993 ? _4003 : _3994;
    assign _3987 = _3478[7:7];
    assign _3986 = _3478[6:6];
    assign _3985 = _3478[5:5];
    assign _3984 = _3478[4:4];
    assign _3983 = _3478[3:3];
    assign _3982 = _3478[2:2];
    assign _3981 = _3478[1:1];
    assign _3980 = _3478[0:0];
    always @* begin
        case (_3976)
        0:
            _3988 <= _3980;
        1:
            _3988 <= _3981;
        2:
            _3988 <= _3982;
        3:
            _3988 <= _3983;
        4:
            _3988 <= _3984;
        5:
            _3988 <= _3985;
        6:
            _3988 <= _3986;
        default:
            _3988 <= _3987;
        endcase
    end
    assign _3979 = _48[4:4];
    assign _3976 = _4630 - _3929;
    assign _3977 = { gnd,
                     _3976 };
    assign _3978 = _3977 < _3932;
    assign _3989 = _3978 ? _3988 : _3979;
    assign _3972 = _3478[7:7];
    assign _3971 = _3478[6:6];
    assign _3970 = _3478[5:5];
    assign _3969 = _3478[4:4];
    assign _3968 = _3478[3:3];
    assign _3967 = _3478[2:2];
    assign _3966 = _3478[1:1];
    assign _3965 = _3478[0:0];
    always @* begin
        case (_3961)
        0:
            _3973 <= _3965;
        1:
            _3973 <= _3966;
        2:
            _3973 <= _3967;
        3:
            _3973 <= _3968;
        4:
            _3973 <= _3969;
        5:
            _3973 <= _3970;
        6:
            _3973 <= _3971;
        default:
            _3973 <= _3972;
        endcase
    end
    assign _3964 = _48[5:5];
    assign _3961 = _771 - _3929;
    assign _3962 = { gnd,
                     _3961 };
    assign _3963 = _3962 < _3932;
    assign _3974 = _3963 ? _3973 : _3964;
    assign _3957 = _3478[7:7];
    assign _3956 = _3478[6:6];
    assign _3955 = _3478[5:5];
    assign _3954 = _3478[4:4];
    assign _3953 = _3478[3:3];
    assign _3952 = _3478[2:2];
    assign _3951 = _3478[1:1];
    assign _3950 = _3478[0:0];
    always @* begin
        case (_3946)
        0:
            _3958 <= _3950;
        1:
            _3958 <= _3951;
        2:
            _3958 <= _3952;
        3:
            _3958 <= _3953;
        4:
            _3958 <= _3954;
        5:
            _3958 <= _3955;
        6:
            _3958 <= _3956;
        default:
            _3958 <= _3957;
        endcase
    end
    assign _3949 = _48[6:6];
    assign _3946 = _989 - _3929;
    assign _3947 = { gnd,
                     _3946 };
    assign _3948 = _3947 < _3932;
    assign _3959 = _3948 ? _3958 : _3949;
    assign _3942 = _3478[7:7];
    assign _3941 = _3478[6:6];
    assign _3940 = _3478[5:5];
    assign _3939 = _3478[4:4];
    assign _3938 = _3478[3:3];
    assign _3937 = _3478[2:2];
    assign _3936 = _3478[1:1];
    assign _3935 = _3478[0:0];
    always @* begin
        case (_3930)
        0:
            _3943 <= _3935;
        1:
            _3943 <= _3936;
        2:
            _3943 <= _3937;
        3:
            _3943 <= _3938;
        4:
            _3943 <= _3939;
        5:
            _3943 <= _3940;
        6:
            _3943 <= _3941;
        default:
            _3943 <= _3942;
        endcase
    end
    assign _3934 = _48[7:7];
    assign _3932 = cfg_t1_out_cfg[7:4];
    assign _451 = 8'b00010000;
    assign _1509 = _651[7:0];
    assign _1506 = 7'b1010010;
    assign _1507 = _647 == _1506;
    assign _1505 = _641 & _645;
    assign _1508 = _1505 & _1507;
    assign _1510 = _1508 ? _1509 : cfg_t1_out_cfg;
    assign _35 = _1510;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_out_cfg <= _451;
        else
            cfg_t1_out_cfg <= _35;
    end
    assign _3929 = cfg_t1_out_cfg[2:0];
    assign _3930 = _824 - _3929;
    assign _3931 = { gnd,
                     _3930 };
    assign _3933 = _3931 < _3932;
    assign _3944 = _3933 ? _3943 : _3934;
    assign _4050 = { _3944,
                     _3959,
                     _3974,
                     _3989,
                     _4004,
                     _4019,
                     _4034,
                     _4049 };
    assign _3923 = _3639[7:7];
    assign _3922 = _3639[6:6];
    assign _3921 = _3639[5:5];
    assign _3920 = _3639[4:4];
    assign _3919 = _3639[3:3];
    assign _3918 = _3639[2:2];
    assign _3917 = _3639[1:1];
    assign _3916 = _3639[0:0];
    always @* begin
        case (_3912)
        0:
            _3924 <= _3916;
        1:
            _3924 <= _3917;
        2:
            _3924 <= _3918;
        3:
            _3924 <= _3919;
        4:
            _3924 <= _3920;
        5:
            _3924 <= _3921;
        6:
            _3924 <= _3922;
        default:
            _3924 <= _3923;
        endcase
    end
    assign _3915 = _48[0:0];
    assign _3912 = _482 - _3805;
    assign _3913 = { gnd,
                     _3912 };
    assign _3914 = _3913 < _3808;
    assign _3925 = _3914 ? _3924 : _3915;
    assign _3908 = _3639[7:7];
    assign _3907 = _3639[6:6];
    assign _3906 = _3639[5:5];
    assign _3905 = _3639[4:4];
    assign _3904 = _3639[3:3];
    assign _3903 = _3639[2:2];
    assign _3902 = _3639[1:1];
    assign _3901 = _3639[0:0];
    always @* begin
        case (_3897)
        0:
            _3909 <= _3901;
        1:
            _3909 <= _3902;
        2:
            _3909 <= _3903;
        3:
            _3909 <= _3904;
        4:
            _3909 <= _3905;
        5:
            _3909 <= _3906;
        6:
            _3909 <= _3907;
        default:
            _3909 <= _3908;
        endcase
    end
    assign _3900 = _48[1:1];
    assign _3897 = _688 - _3805;
    assign _3898 = { gnd,
                     _3897 };
    assign _3899 = _3898 < _3808;
    assign _3910 = _3899 ? _3909 : _3900;
    assign _3893 = _3639[7:7];
    assign _3892 = _3639[6:6];
    assign _3891 = _3639[5:5];
    assign _3890 = _3639[4:4];
    assign _3889 = _3639[3:3];
    assign _3888 = _3639[2:2];
    assign _3887 = _3639[1:1];
    assign _3886 = _3639[0:0];
    always @* begin
        case (_3882)
        0:
            _3894 <= _3886;
        1:
            _3894 <= _3887;
        2:
            _3894 <= _3888;
        3:
            _3894 <= _3889;
        4:
            _3894 <= _3890;
        5:
            _3894 <= _3891;
        6:
            _3894 <= _3892;
        default:
            _3894 <= _3893;
        endcase
    end
    assign _3885 = _48[2:2];
    assign _3882 = _4433 - _3805;
    assign _3883 = { gnd,
                     _3882 };
    assign _3884 = _3883 < _3808;
    assign _3895 = _3884 ? _3894 : _3885;
    assign _3878 = _3639[7:7];
    assign _3877 = _3639[6:6];
    assign _3876 = _3639[5:5];
    assign _3875 = _3639[4:4];
    assign _3874 = _3639[3:3];
    assign _3873 = _3639[2:2];
    assign _3872 = _3639[1:1];
    assign _3871 = _3639[0:0];
    always @* begin
        case (_3867)
        0:
            _3879 <= _3871;
        1:
            _3879 <= _3872;
        2:
            _3879 <= _3873;
        3:
            _3879 <= _3874;
        4:
            _3879 <= _3875;
        5:
            _3879 <= _3876;
        6:
            _3879 <= _3877;
        default:
            _3879 <= _3878;
        endcase
    end
    assign _3870 = _48[3:3];
    assign _3867 = _1003 - _3805;
    assign _3868 = { gnd,
                     _3867 };
    assign _3869 = _3868 < _3808;
    assign _3880 = _3869 ? _3879 : _3870;
    assign _3863 = _3639[7:7];
    assign _3862 = _3639[6:6];
    assign _3861 = _3639[5:5];
    assign _3860 = _3639[4:4];
    assign _3859 = _3639[3:3];
    assign _3858 = _3639[2:2];
    assign _3857 = _3639[1:1];
    assign _3856 = _3639[0:0];
    always @* begin
        case (_3852)
        0:
            _3864 <= _3856;
        1:
            _3864 <= _3857;
        2:
            _3864 <= _3858;
        3:
            _3864 <= _3859;
        4:
            _3864 <= _3860;
        5:
            _3864 <= _3861;
        6:
            _3864 <= _3862;
        default:
            _3864 <= _3863;
        endcase
    end
    assign _3855 = _48[4:4];
    assign _3852 = _4630 - _3805;
    assign _3853 = { gnd,
                     _3852 };
    assign _3854 = _3853 < _3808;
    assign _3865 = _3854 ? _3864 : _3855;
    assign _3848 = _3639[7:7];
    assign _3847 = _3639[6:6];
    assign _3846 = _3639[5:5];
    assign _3845 = _3639[4:4];
    assign _3844 = _3639[3:3];
    assign _3843 = _3639[2:2];
    assign _3842 = _3639[1:1];
    assign _3841 = _3639[0:0];
    always @* begin
        case (_3837)
        0:
            _3849 <= _3841;
        1:
            _3849 <= _3842;
        2:
            _3849 <= _3843;
        3:
            _3849 <= _3844;
        4:
            _3849 <= _3845;
        5:
            _3849 <= _3846;
        6:
            _3849 <= _3847;
        default:
            _3849 <= _3848;
        endcase
    end
    assign _3840 = _48[5:5];
    assign _3837 = _771 - _3805;
    assign _3838 = { gnd,
                     _3837 };
    assign _3839 = _3838 < _3808;
    assign _3850 = _3839 ? _3849 : _3840;
    assign _3833 = _3639[7:7];
    assign _3832 = _3639[6:6];
    assign _3831 = _3639[5:5];
    assign _3830 = _3639[4:4];
    assign _3829 = _3639[3:3];
    assign _3828 = _3639[2:2];
    assign _3827 = _3639[1:1];
    assign _3826 = _3639[0:0];
    always @* begin
        case (_3822)
        0:
            _3834 <= _3826;
        1:
            _3834 <= _3827;
        2:
            _3834 <= _3828;
        3:
            _3834 <= _3829;
        4:
            _3834 <= _3830;
        5:
            _3834 <= _3831;
        6:
            _3834 <= _3832;
        default:
            _3834 <= _3833;
        endcase
    end
    assign _3825 = _48[6:6];
    assign _3822 = _989 - _3805;
    assign _3823 = { gnd,
                     _3822 };
    assign _3824 = _3823 < _3808;
    assign _3835 = _3824 ? _3834 : _3825;
    assign _3818 = _3639[7:7];
    assign _3817 = _3639[6:6];
    assign _3816 = _3639[5:5];
    assign _3815 = _3639[4:4];
    assign _3814 = _3639[3:3];
    assign _3813 = _3639[2:2];
    assign _3812 = _3639[1:1];
    assign _3811 = _3639[0:0];
    always @* begin
        case (_3806)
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
    assign _3810 = _48[7:7];
    assign _3808 = cfg_t1_set_cfg[7:4];
    assign _1515 = _651[7:0];
    assign _1512 = 7'b1010011;
    assign _1513 = _647 == _1512;
    assign _1511 = _641 & _645;
    assign _1514 = _1511 & _1513;
    assign _1516 = _1514 ? _1515 : cfg_t1_set_cfg;
    assign _36 = _1516;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_set_cfg <= _451;
        else
            cfg_t1_set_cfg <= _36;
    end
    assign _3805 = cfg_t1_set_cfg[2:0];
    assign _3806 = _824 - _3805;
    assign _3807 = { gnd,
                     _3806 };
    assign _3809 = _3807 < _3808;
    assign _3820 = _3809 ? _3819 : _3810;
    assign _3926 = { _3820,
                     _3835,
                     _3850,
                     _3865,
                     _3880,
                     _3895,
                     _3910,
                     _3925 };
    assign _2295 = _2168[7:7];
    assign _2294 = _2168[6:6];
    assign _2293 = _2168[5:5];
    assign _2292 = _2168[4:4];
    assign _2291 = _2168[3:3];
    assign _2290 = _2168[2:2];
    assign _2289 = _2168[1:1];
    assign _2288 = _2168[0:0];
    always @* begin
        case (_2282)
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
    assign _2287 = _2148[0:0];
    assign _2285 = { _4564,
                     _1745 };
    assign _2282 = _482 - _1741;
    assign _2283 = { gnd,
                     _2282 };
    assign _2286 = _2283 < _2285;
    assign _2297 = _2286 ? _2296 : _2287;
    assign _2278 = _2168[7:7];
    assign _2277 = _2168[6:6];
    assign _2276 = _2168[5:5];
    assign _2275 = _2168[4:4];
    assign _2274 = _2168[3:3];
    assign _2273 = _2168[2:2];
    assign _2272 = _2168[1:1];
    assign _2271 = _2168[0:0];
    always @* begin
        case (_2265)
        0:
            _2279 <= _2271;
        1:
            _2279 <= _2272;
        2:
            _2279 <= _2273;
        3:
            _2279 <= _2274;
        4:
            _2279 <= _2275;
        5:
            _2279 <= _2276;
        6:
            _2279 <= _2277;
        default:
            _2279 <= _2278;
        endcase
    end
    assign _2270 = _2148[1:1];
    assign _2268 = { _4564,
                     _1745 };
    assign _2265 = _688 - _1741;
    assign _2266 = { gnd,
                     _2265 };
    assign _2269 = _2266 < _2268;
    assign _2280 = _2269 ? _2279 : _2270;
    assign _2261 = _2168[7:7];
    assign _2260 = _2168[6:6];
    assign _2259 = _2168[5:5];
    assign _2258 = _2168[4:4];
    assign _2257 = _2168[3:3];
    assign _2256 = _2168[2:2];
    assign _2255 = _2168[1:1];
    assign _2254 = _2168[0:0];
    always @* begin
        case (_2248)
        0:
            _2262 <= _2254;
        1:
            _2262 <= _2255;
        2:
            _2262 <= _2256;
        3:
            _2262 <= _2257;
        4:
            _2262 <= _2258;
        5:
            _2262 <= _2259;
        6:
            _2262 <= _2260;
        default:
            _2262 <= _2261;
        endcase
    end
    assign _2253 = _2148[2:2];
    assign _2251 = { _4564,
                     _1745 };
    assign _2248 = _4433 - _1741;
    assign _2249 = { gnd,
                     _2248 };
    assign _2252 = _2249 < _2251;
    assign _2263 = _2252 ? _2262 : _2253;
    assign _2244 = _2168[7:7];
    assign _2243 = _2168[6:6];
    assign _2242 = _2168[5:5];
    assign _2241 = _2168[4:4];
    assign _2240 = _2168[3:3];
    assign _2239 = _2168[2:2];
    assign _2238 = _2168[1:1];
    assign _2237 = _2168[0:0];
    always @* begin
        case (_2231)
        0:
            _2245 <= _2237;
        1:
            _2245 <= _2238;
        2:
            _2245 <= _2239;
        3:
            _2245 <= _2240;
        4:
            _2245 <= _2241;
        5:
            _2245 <= _2242;
        6:
            _2245 <= _2243;
        default:
            _2245 <= _2244;
        endcase
    end
    assign _2236 = _2148[3:3];
    assign _2234 = { _4564,
                     _1745 };
    assign _2231 = _1003 - _1741;
    assign _2232 = { gnd,
                     _2231 };
    assign _2235 = _2232 < _2234;
    assign _2246 = _2235 ? _2245 : _2236;
    assign _2227 = _2168[7:7];
    assign _2226 = _2168[6:6];
    assign _2225 = _2168[5:5];
    assign _2224 = _2168[4:4];
    assign _2223 = _2168[3:3];
    assign _2222 = _2168[2:2];
    assign _2221 = _2168[1:1];
    assign _2220 = _2168[0:0];
    always @* begin
        case (_2214)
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
    assign _2219 = _2148[4:4];
    assign _2217 = { _4564,
                     _1745 };
    assign _2214 = _4630 - _1741;
    assign _2215 = { gnd,
                     _2214 };
    assign _2218 = _2215 < _2217;
    assign _2229 = _2218 ? _2228 : _2219;
    assign _2210 = _2168[7:7];
    assign _2209 = _2168[6:6];
    assign _2208 = _2168[5:5];
    assign _2207 = _2168[4:4];
    assign _2206 = _2168[3:3];
    assign _2205 = _2168[2:2];
    assign _2204 = _2168[1:1];
    assign _2203 = _2168[0:0];
    always @* begin
        case (_2197)
        0:
            _2211 <= _2203;
        1:
            _2211 <= _2204;
        2:
            _2211 <= _2205;
        3:
            _2211 <= _2206;
        4:
            _2211 <= _2207;
        5:
            _2211 <= _2208;
        6:
            _2211 <= _2209;
        default:
            _2211 <= _2210;
        endcase
    end
    assign _2202 = _2148[5:5];
    assign _2200 = { _4564,
                     _1745 };
    assign _2197 = _771 - _1741;
    assign _2198 = { gnd,
                     _2197 };
    assign _2201 = _2198 < _2200;
    assign _2212 = _2201 ? _2211 : _2202;
    assign _2193 = _2168[7:7];
    assign _2192 = _2168[6:6];
    assign _2191 = _2168[5:5];
    assign _2190 = _2168[4:4];
    assign _2189 = _2168[3:3];
    assign _2188 = _2168[2:2];
    assign _2187 = _2168[1:1];
    assign _2186 = _2168[0:0];
    always @* begin
        case (_2180)
        0:
            _2194 <= _2186;
        1:
            _2194 <= _2187;
        2:
            _2194 <= _2188;
        3:
            _2194 <= _2189;
        4:
            _2194 <= _2190;
        5:
            _2194 <= _2191;
        6:
            _2194 <= _2192;
        default:
            _2194 <= _2193;
        endcase
    end
    assign _2185 = _2148[6:6];
    assign _2183 = { _4564,
                     _1745 };
    assign _2180 = _989 - _1741;
    assign _2181 = { gnd,
                     _2180 };
    assign _2184 = _2181 < _2183;
    assign _2195 = _2184 ? _2194 : _2185;
    assign _2176 = _2168[7:7];
    assign _2175 = _2168[6:6];
    assign _2174 = _2168[5:5];
    assign _2173 = _2168[4:4];
    assign _2172 = _2168[3:3];
    assign _2171 = _2168[2:2];
    assign _2170 = _2168[1:1];
    assign _2163 = _2161[3:2];
    assign _2164 = { _4564,
                     _2163 };
    assign _2159 = _2157[3:1];
    assign _2160 = { _626,
                     _2159 };
    assign _2157 = _132[12:9];
    assign _2156 = _2153[0:0];
    assign _2161 = _2156 ? _2160 : _2157;
    assign _2155 = _2153[1:1];
    assign _2165 = _2155 ? _2164 : _2161;
    assign _2152 = { gnd,
                     _1745 };
    assign _2153 = _4630 - _2152;
    assign _2154 = _2153[2:2];
    assign _2167 = _2154 ? _684 : _2165;
    assign _2168 = { _684,
                     _2167 };
    assign _2169 = _2168[0:0];
    always @* begin
        case (_1742)
        0:
            _2177 <= _2169;
        1:
            _2177 <= _2170;
        2:
            _2177 <= _2171;
        3:
            _2177 <= _2172;
        4:
            _2177 <= _2173;
        5:
            _2177 <= _2174;
        6:
            _2177 <= _2175;
        default:
            _2177 <= _2176;
        endcase
    end
    assign _2144 = _1080[7:7];
    assign _2143 = _1080[6:6];
    assign _2142 = _1080[5:5];
    assign _2141 = _1080[4:4];
    assign _2140 = _1080[3:3];
    assign _2139 = _1080[2:2];
    assign _2138 = _1080[1:1];
    assign _2137 = _1080[0:0];
    always @* begin
        case (_2133)
        0:
            _2145 <= _2137;
        1:
            _2145 <= _2138;
        2:
            _2145 <= _2139;
        3:
            _2145 <= _2140;
        4:
            _2145 <= _2141;
        5:
            _2145 <= _2142;
        6:
            _2145 <= _2143;
        default:
            _2145 <= _2144;
        endcase
    end
    assign _2136 = pin_out[0:0];
    assign _2133 = _482 - _1896;
    assign _2134 = { _4564,
                     _2133 };
    assign _2135 = _2134 < _895;
    assign _2146 = _2135 ? _2145 : _2136;
    assign _2128 = _1080[7:7];
    assign _2127 = _1080[6:6];
    assign _2126 = _1080[5:5];
    assign _2125 = _1080[4:4];
    assign _2124 = _1080[3:3];
    assign _2123 = _1080[2:2];
    assign _2122 = _1080[1:1];
    assign _2121 = _1080[0:0];
    always @* begin
        case (_2117)
        0:
            _2129 <= _2121;
        1:
            _2129 <= _2122;
        2:
            _2129 <= _2123;
        3:
            _2129 <= _2124;
        4:
            _2129 <= _2125;
        5:
            _2129 <= _2126;
        6:
            _2129 <= _2127;
        default:
            _2129 <= _2128;
        endcase
    end
    assign _2120 = pin_out[1:1];
    assign _2117 = _688 - _1896;
    assign _2118 = { _4564,
                     _2117 };
    assign _2119 = _2118 < _895;
    assign _2130 = _2119 ? _2129 : _2120;
    assign _2112 = _1080[7:7];
    assign _2111 = _1080[6:6];
    assign _2110 = _1080[5:5];
    assign _2109 = _1080[4:4];
    assign _2108 = _1080[3:3];
    assign _2107 = _1080[2:2];
    assign _2106 = _1080[1:1];
    assign _2105 = _1080[0:0];
    always @* begin
        case (_2101)
        0:
            _2113 <= _2105;
        1:
            _2113 <= _2106;
        2:
            _2113 <= _2107;
        3:
            _2113 <= _2108;
        4:
            _2113 <= _2109;
        5:
            _2113 <= _2110;
        6:
            _2113 <= _2111;
        default:
            _2113 <= _2112;
        endcase
    end
    assign _2104 = pin_out[2:2];
    assign _2101 = _4433 - _1896;
    assign _2102 = { _4564,
                     _2101 };
    assign _2103 = _2102 < _895;
    assign _2114 = _2103 ? _2113 : _2104;
    assign _2096 = _1080[7:7];
    assign _2095 = _1080[6:6];
    assign _2094 = _1080[5:5];
    assign _2093 = _1080[4:4];
    assign _2092 = _1080[3:3];
    assign _2091 = _1080[2:2];
    assign _2090 = _1080[1:1];
    assign _2089 = _1080[0:0];
    always @* begin
        case (_2085)
        0:
            _2097 <= _2089;
        1:
            _2097 <= _2090;
        2:
            _2097 <= _2091;
        3:
            _2097 <= _2092;
        4:
            _2097 <= _2093;
        5:
            _2097 <= _2094;
        6:
            _2097 <= _2095;
        default:
            _2097 <= _2096;
        endcase
    end
    assign _2088 = pin_out[3:3];
    assign _2085 = _1003 - _1896;
    assign _2086 = { _4564,
                     _2085 };
    assign _2087 = _2086 < _895;
    assign _2098 = _2087 ? _2097 : _2088;
    assign _2080 = _1080[7:7];
    assign _2079 = _1080[6:6];
    assign _2078 = _1080[5:5];
    assign _2077 = _1080[4:4];
    assign _2076 = _1080[3:3];
    assign _2075 = _1080[2:2];
    assign _2074 = _1080[1:1];
    assign _2073 = _1080[0:0];
    always @* begin
        case (_2069)
        0:
            _2081 <= _2073;
        1:
            _2081 <= _2074;
        2:
            _2081 <= _2075;
        3:
            _2081 <= _2076;
        4:
            _2081 <= _2077;
        5:
            _2081 <= _2078;
        6:
            _2081 <= _2079;
        default:
            _2081 <= _2080;
        endcase
    end
    assign _2072 = pin_out[4:4];
    assign _2069 = _4630 - _1896;
    assign _2070 = { _4564,
                     _2069 };
    assign _2071 = _2070 < _895;
    assign _2082 = _2071 ? _2081 : _2072;
    assign _2064 = _1080[7:7];
    assign _2063 = _1080[6:6];
    assign _2062 = _1080[5:5];
    assign _2061 = _1080[4:4];
    assign _2060 = _1080[3:3];
    assign _2059 = _1080[2:2];
    assign _2058 = _1080[1:1];
    assign _2057 = _1080[0:0];
    always @* begin
        case (_2053)
        0:
            _2065 <= _2057;
        1:
            _2065 <= _2058;
        2:
            _2065 <= _2059;
        3:
            _2065 <= _2060;
        4:
            _2065 <= _2061;
        5:
            _2065 <= _2062;
        6:
            _2065 <= _2063;
        default:
            _2065 <= _2064;
        endcase
    end
    assign _2056 = pin_out[5:5];
    assign _2053 = _771 - _1896;
    assign _2054 = { _4564,
                     _2053 };
    assign _2055 = _2054 < _895;
    assign _2066 = _2055 ? _2065 : _2056;
    assign _2048 = _1080[7:7];
    assign _2047 = _1080[6:6];
    assign _2046 = _1080[5:5];
    assign _2045 = _1080[4:4];
    assign _2044 = _1080[3:3];
    assign _2043 = _1080[2:2];
    assign _2042 = _1080[1:1];
    assign _2041 = _1080[0:0];
    always @* begin
        case (_2037)
        0:
            _2049 <= _2041;
        1:
            _2049 <= _2042;
        2:
            _2049 <= _2043;
        3:
            _2049 <= _2044;
        4:
            _2049 <= _2045;
        5:
            _2049 <= _2046;
        6:
            _2049 <= _2047;
        default:
            _2049 <= _2048;
        endcase
    end
    assign _2040 = pin_out[6:6];
    assign _2037 = _989 - _1896;
    assign _2038 = { _4564,
                     _2037 };
    assign _2039 = _2038 < _895;
    assign _2050 = _2039 ? _2049 : _2040;
    assign _2032 = _1080[7:7];
    assign _2031 = _1080[6:6];
    assign _2030 = _1080[5:5];
    assign _2029 = _1080[4:4];
    assign _2028 = _1080[3:3];
    assign _2027 = _1080[2:2];
    assign _2026 = _1080[1:1];
    assign _1076 = _1074[31:16];
    assign _1077 = { _316,
                     _1076 };
    assign _1072 = _1070[31:8];
    assign _1073 = { _596,
                     _1072 };
    assign _1068 = _1066[31:4];
    assign _1069 = { _684,
                     _1068 };
    assign _1064 = _1062[31:2];
    assign _1065 = { _4564,
                     _1064 };
    assign _1060 = _1058[31:1];
    assign _1061 = { _626,
                     _1060 };
    assign _1058 = { _316,
                     t0_osr };
    assign _1056 = _1051[0:0];
    assign _1062 = _1056 ? _1061 : _1058;
    assign _1055 = _1051[1:1];
    assign _1066 = _1055 ? _1065 : _1062;
    assign _1054 = _1051[2:2];
    assign _1070 = _1054 ? _1069 : _1066;
    assign _1053 = _1051[3:3];
    assign _1074 = _1053 ? _1073 : _1070;
    assign _1050 = 5'b10000;
    assign _1051 = _1050 - _895;
    assign _1052 = _1051[4:4];
    assign _1078 = _1052 ? _1077 : _1074;
    assign _1079 = _1078[15:0];
    assign _1709 = _1708[15:0];
    assign _1711 = { _1709,
                     _316 };
    assign _1705 = _1704[23:0];
    assign _1707 = { _1705,
                     _596 };
    assign _1701 = _1700[27:0];
    assign _1703 = { _1701,
                     _684 };
    assign _1697 = _1696[29:0];
    assign _1699 = { _1697,
                     _4564 };
    assign _1693 = _1692[30:0];
    assign _1695 = { _1693,
                     _626 };
    assign _1692 = { _316,
                     t0_osr };
    assign _1690 = _895[0:0];
    assign _1696 = _1690 ? _1695 : _1692;
    assign _1689 = _895[1:1];
    assign _1700 = _1689 ? _1699 : _1696;
    assign _1688 = _895[2:2];
    assign _1704 = _1688 ? _1703 : _1700;
    assign _1687 = _895[3:3];
    assign _1708 = _1687 ? _1707 : _1704;
    assign _1686 = _895[4:4];
    assign _1712 = _1686 ? _1711 : _1708;
    assign _1713 = _1712[15:0];
    assign _1682 = _1680[31:16];
    assign _1683 = { _316,
                     _1682 };
    assign _1678 = _1676[31:8];
    assign _1679 = { _596,
                     _1678 };
    assign _1674 = _1672[31:4];
    assign _1675 = { _684,
                     _1674 };
    assign _1670 = _1668[31:2];
    assign _1671 = { _4564,
                     _1670 };
    assign _1666 = _1664[31:1];
    assign _1667 = { _626,
                     _1666 };
    assign _1664 = { _316,
                     t0_osr };
    assign _1662 = _895[0:0];
    assign _1668 = _1662 ? _1667 : _1664;
    assign _1661 = _895[1:1];
    assign _1672 = _1661 ? _1671 : _1668;
    assign _1660 = _895[2:2];
    assign _1676 = _1660 ? _1675 : _1672;
    assign _1659 = _895[3:3];
    assign _1680 = _1659 ? _1679 : _1676;
    assign _1658 = _895[4:4];
    assign _1684 = _1658 ? _1683 : _1680;
    assign _1685 = _1684[15:0];
    assign _1714 = _1017 ? _1713 : _1685;
    assign _1715 = _1573 ? _1632 : _1714;
    assign _1656 = _859 ? _1632 : _1633;
    assign _1637 = _980 == _4630;
    assign _1653 = _1637 ? _1652 : _1633;
    assign _1654 = _986 ? _1653 : _1633;
    assign _1636 = _687 == _771;
    assign _1655 = _1636 ? _1654 : _1633;
    assign _1635 = _687 == _4630;
    assign _1657 = _1635 ? _1656 : _1655;
    assign _1634 = _687 == _1003;
    assign _1716 = _1634 ? _1715 : _1657;
    assign _1629 = t0_tx_wr == _912;
    assign _1630 = _1536 & _1629;
    always @(posedge _152) begin
        if (_150)
            t0_tx_mem_3 <= _316;
        else
            if (_1630)
                t0_tx_mem_3 <= _1607;
    end
    assign _1623 = t0_tx_wr == _238;
    assign _1624 = _1536 & _1623;
    always @(posedge _152) begin
        if (_150)
            t0_tx_mem_2 <= _316;
        else
            if (_1624)
                t0_tx_mem_2 <= _1607;
    end
    assign _1617 = t0_tx_wr == _235;
    assign _1618 = _1536 & _1617;
    always @(posedge _152) begin
        if (_150)
            t0_tx_mem_1 <= _316;
        else
            if (_1618)
                t0_tx_mem_1 <= _1607;
    end
    assign _1541 = t0_tx_wr + _235;
    assign _1542 = _1536 ? _1541 : t0_tx_wr;
    assign _37 = _1542;
    always @(posedge _152) begin
        if (_150)
            t0_tx_wr <= _4564;
        else
            t0_tx_wr <= _37;
    end
    assign _1611 = t0_tx_wr == _4564;
    assign _1612 = _1536 & _1611;
    assign _1607 = _1520 ? _91 : _651;
    always @(posedge _152) begin
        if (_150)
            t0_tx_mem_0 <= _316;
        else
            if (_1612)
                t0_tx_mem_0 <= _1607;
    end
    assign _1549 = t0_tx_rd + _235;
    assign _1550 = _1544 ? _1549 : t0_tx_rd;
    assign _38 = _1550;
    always @(posedge _152) begin
        if (_150)
            t0_tx_rd <= _4564;
        else
            t0_tx_rd <= _38;
    end
    always @* begin
        case (t0_tx_rd)
        0:
            _1632 <= t0_tx_mem_0;
        1:
            _1632 <= t0_tx_mem_1;
        2:
            _1632 <= t0_tx_mem_2;
        default:
            _1632 <= t0_tx_mem_3;
        endcase
    end
    assign _1543 = ~ _862;
    assign _1555 = ~ _862;
    assign _1552 = _687 == _4630;
    assign _1553 = _686 & _1552;
    assign _1554 = _1553 & _859;
    assign _1556 = _1554 & _1555;
    assign _1574 = _1556 | _1573;
    assign _1577 = _1574 | _1576;
    assign _39 = _1577;
    assign _1544 = _39 & _1543;
    assign _1582 = { _4564,
                     _1544 };
    assign _1534 = t0_tx_level == _4630;
    assign _1535 = ~ _1534;
    assign _1528 = _1517 == _626;
    assign _1526 = _545 == _235;
    assign _1529 = _1526 & _1528;
    assign _1530 = ~ _1529;
    assign _1522 = 7'b1001000;
    assign _1523 = _647 == _1522;
    assign _1521 = _641 & _645;
    assign _1524 = _1521 & _1523;
    assign _1531 = _1524 & _1530;
    assign _1519 = _1517 == _626;
    assign _1520 = _144 & _1519;
    assign _1532 = _1520 | _1531;
    assign _1536 = _1532 & _1535;
    assign _1579 = { _4564,
                     _1536 };
    assign _1580 = t0_tx_level + _1579;
    assign _1583 = _1580 - _1582;
    assign _40 = _1583;
    always @(posedge _152) begin
        if (_150)
            t0_tx_level <= _482;
        else
            t0_tx_level <= _40;
    end
    assign _862 = t0_tx_level == _482;
    assign _1572 = ~ _862;
    assign _1566 = _1564[4:0];
    assign _1563 = { gnd,
                     _895 };
    assign _1562 = { gnd,
                     t0_osr_count };
    assign _1564 = _1562 + _1563;
    assign _1561 = 6'b010000;
    assign _1565 = _1561 < _1564;
    assign _1568 = _1565 ? _1050 : _1566;
    assign _1569 = _1568 < cfg_t0_threshold;
    assign _1570 = ~ _1569;
    assign _1558 = _687 == _1003;
    assign _1559 = _905 & _1558;
    assign _1560 = _1559 & _873;
    assign _1571 = _1560 & _1570;
    assign _1573 = _1571 & _1572;
    assign _1601 = _1573 ? _1284 : _1568;
    assign _1598 = _859 ? _1284 : _1585;
    assign _1592 = _980 == _4630;
    assign _1594 = _1592 ? _1284 : _1585;
    assign _1595 = _986 ? _1594 : _1585;
    assign _1590 = _687 == _771;
    assign _1596 = _1590 ? _1595 : _1585;
    assign _1589 = _687 == _4630;
    assign _1599 = _1589 ? _1598 : _1596;
    assign _1587 = _687 == _1003;
    assign _1602 = _1587 ? _1601 : _1599;
    assign _1585 = _1576 ? _1284 : t0_osr_count;
    assign _1603 = _905 ? _1602 : _1585;
    assign _1604 = _682 ? t0_osr_count : _1603;
    assign _1605 = _676 ? t0_osr_count : _1604;
    assign _1606 = _670 ? cfg_t0_threshold : _1605;
    assign _41 = _1606;
    assign _42 = _41;
    always @(posedge _152) begin
        if (_150)
            t0_osr_count <= _1284;
        else
            t0_osr_count <= _42;
    end
    assign _878 = t0_osr_count < cfg_t0_threshold;
    assign _879 = ~ _878;
    assign _873 = cfg_t0_shift[2:2];
    assign _872 = _687 == _1003;
    assign _874 = _872 & _873;
    assign _880 = _874 & _879;
    assign _1575 = _686 & _880;
    assign _1576 = _1575 & _1572;
    assign _1633 = _1576 ? _1632 : t0_osr;
    assign _1717 = _905 ? _1716 : _1633;
    assign _1718 = _682 ? t0_osr : _1717;
    assign _1719 = _676 ? t0_osr : _1718;
    assign _1721 = _670 ? _316 : _1719;
    assign _43 = _1721;
    assign _44 = _43;
    always @(posedge _152) begin
        if (_150)
            t0_osr <= _316;
        else
            t0_osr <= _44;
    end
    assign _1049 = t0_osr & _1048;
    assign _1017 = cfg_t0_shift[0:0];
    assign _1080 = _1017 ? _1079 : _1049;
    assign _2025 = _1080[0:0];
    always @* begin
        case (_2021)
        0:
            _2033 <= _2025;
        1:
            _2033 <= _2026;
        2:
            _2033 <= _2027;
        3:
            _2033 <= _2028;
        4:
            _2033 <= _2029;
        5:
            _2033 <= _2030;
        6:
            _2033 <= _2031;
        default:
            _2033 <= _2032;
        endcase
    end
    assign _2024 = pin_out[7:7];
    assign _2021 = _824 - _1896;
    assign _2022 = { _4564,
                     _2021 };
    assign _2023 = _2022 < _895;
    assign _2034 = _2023 ? _2033 : _2024;
    assign _2147 = { _2034,
                     _2050,
                     _2066,
                     _2082,
                     _2098,
                     _2114,
                     _2130,
                     _2146 };
    assign _2014 = _1652[7:7];
    assign _2013 = _1652[6:6];
    assign _2012 = _1652[5:5];
    assign _2011 = _1652[4:4];
    assign _2010 = _1652[3:3];
    assign _2009 = _1652[2:2];
    assign _2008 = _1652[1:1];
    assign _2007 = _1652[0:0];
    always @* begin
        case (_2003)
        0:
            _2015 <= _2007;
        1:
            _2015 <= _2008;
        2:
            _2015 <= _2009;
        3:
            _2015 <= _2010;
        4:
            _2015 <= _2011;
        5:
            _2015 <= _2012;
        6:
            _2015 <= _2013;
        default:
            _2015 <= _2014;
        endcase
    end
    assign _2006 = pin_out[0:0];
    assign _2003 = _482 - _1896;
    assign _2004 = { gnd,
                     _2003 };
    assign _2005 = _2004 < _1899;
    assign _2016 = _2005 ? _2015 : _2006;
    assign _1999 = _1652[7:7];
    assign _1998 = _1652[6:6];
    assign _1997 = _1652[5:5];
    assign _1996 = _1652[4:4];
    assign _1995 = _1652[3:3];
    assign _1994 = _1652[2:2];
    assign _1993 = _1652[1:1];
    assign _1992 = _1652[0:0];
    always @* begin
        case (_1988)
        0:
            _2000 <= _1992;
        1:
            _2000 <= _1993;
        2:
            _2000 <= _1994;
        3:
            _2000 <= _1995;
        4:
            _2000 <= _1996;
        5:
            _2000 <= _1997;
        6:
            _2000 <= _1998;
        default:
            _2000 <= _1999;
        endcase
    end
    assign _1991 = pin_out[1:1];
    assign _1988 = _688 - _1896;
    assign _1989 = { gnd,
                     _1988 };
    assign _1990 = _1989 < _1899;
    assign _2001 = _1990 ? _2000 : _1991;
    assign _1984 = _1652[7:7];
    assign _1983 = _1652[6:6];
    assign _1982 = _1652[5:5];
    assign _1981 = _1652[4:4];
    assign _1980 = _1652[3:3];
    assign _1979 = _1652[2:2];
    assign _1978 = _1652[1:1];
    assign _1977 = _1652[0:0];
    always @* begin
        case (_1973)
        0:
            _1985 <= _1977;
        1:
            _1985 <= _1978;
        2:
            _1985 <= _1979;
        3:
            _1985 <= _1980;
        4:
            _1985 <= _1981;
        5:
            _1985 <= _1982;
        6:
            _1985 <= _1983;
        default:
            _1985 <= _1984;
        endcase
    end
    assign _1976 = pin_out[2:2];
    assign _1973 = _4433 - _1896;
    assign _1974 = { gnd,
                     _1973 };
    assign _1975 = _1974 < _1899;
    assign _1986 = _1975 ? _1985 : _1976;
    assign _1969 = _1652[7:7];
    assign _1968 = _1652[6:6];
    assign _1967 = _1652[5:5];
    assign _1966 = _1652[4:4];
    assign _1965 = _1652[3:3];
    assign _1964 = _1652[2:2];
    assign _1963 = _1652[1:1];
    assign _1962 = _1652[0:0];
    always @* begin
        case (_1958)
        0:
            _1970 <= _1962;
        1:
            _1970 <= _1963;
        2:
            _1970 <= _1964;
        3:
            _1970 <= _1965;
        4:
            _1970 <= _1966;
        5:
            _1970 <= _1967;
        6:
            _1970 <= _1968;
        default:
            _1970 <= _1969;
        endcase
    end
    assign _1961 = pin_out[3:3];
    assign _1958 = _1003 - _1896;
    assign _1959 = { gnd,
                     _1958 };
    assign _1960 = _1959 < _1899;
    assign _1971 = _1960 ? _1970 : _1961;
    assign _1954 = _1652[7:7];
    assign _1953 = _1652[6:6];
    assign _1952 = _1652[5:5];
    assign _1951 = _1652[4:4];
    assign _1950 = _1652[3:3];
    assign _1949 = _1652[2:2];
    assign _1948 = _1652[1:1];
    assign _1947 = _1652[0:0];
    always @* begin
        case (_1943)
        0:
            _1955 <= _1947;
        1:
            _1955 <= _1948;
        2:
            _1955 <= _1949;
        3:
            _1955 <= _1950;
        4:
            _1955 <= _1951;
        5:
            _1955 <= _1952;
        6:
            _1955 <= _1953;
        default:
            _1955 <= _1954;
        endcase
    end
    assign _1946 = pin_out[4:4];
    assign _1943 = _4630 - _1896;
    assign _1944 = { gnd,
                     _1943 };
    assign _1945 = _1944 < _1899;
    assign _1956 = _1945 ? _1955 : _1946;
    assign _1939 = _1652[7:7];
    assign _1938 = _1652[6:6];
    assign _1937 = _1652[5:5];
    assign _1936 = _1652[4:4];
    assign _1935 = _1652[3:3];
    assign _1934 = _1652[2:2];
    assign _1933 = _1652[1:1];
    assign _1932 = _1652[0:0];
    always @* begin
        case (_1928)
        0:
            _1940 <= _1932;
        1:
            _1940 <= _1933;
        2:
            _1940 <= _1934;
        3:
            _1940 <= _1935;
        4:
            _1940 <= _1936;
        5:
            _1940 <= _1937;
        6:
            _1940 <= _1938;
        default:
            _1940 <= _1939;
        endcase
    end
    assign _1931 = pin_out[5:5];
    assign _1928 = _771 - _1896;
    assign _1929 = { gnd,
                     _1928 };
    assign _1930 = _1929 < _1899;
    assign _1941 = _1930 ? _1940 : _1931;
    assign _1924 = _1652[7:7];
    assign _1923 = _1652[6:6];
    assign _1922 = _1652[5:5];
    assign _1921 = _1652[4:4];
    assign _1920 = _1652[3:3];
    assign _1919 = _1652[2:2];
    assign _1918 = _1652[1:1];
    assign _1917 = _1652[0:0];
    always @* begin
        case (_1913)
        0:
            _1925 <= _1917;
        1:
            _1925 <= _1918;
        2:
            _1925 <= _1919;
        3:
            _1925 <= _1920;
        4:
            _1925 <= _1921;
        5:
            _1925 <= _1922;
        6:
            _1925 <= _1923;
        default:
            _1925 <= _1924;
        endcase
    end
    assign _1916 = pin_out[6:6];
    assign _1913 = _989 - _1896;
    assign _1914 = { gnd,
                     _1913 };
    assign _1915 = _1914 < _1899;
    assign _1926 = _1915 ? _1925 : _1916;
    assign _1909 = _1652[7:7];
    assign _1908 = _1652[6:6];
    assign _1907 = _1652[5:5];
    assign _1906 = _1652[4:4];
    assign _1905 = _1652[3:3];
    assign _1904 = _1652[2:2];
    assign _1903 = _1652[1:1];
    assign _1902 = _1652[0:0];
    always @* begin
        case (_1897)
        0:
            _1910 <= _1902;
        1:
            _1910 <= _1903;
        2:
            _1910 <= _1904;
        3:
            _1910 <= _1905;
        4:
            _1910 <= _1906;
        5:
            _1910 <= _1907;
        6:
            _1910 <= _1908;
        default:
            _1910 <= _1909;
        endcase
    end
    assign _1901 = pin_out[7:7];
    assign _1899 = cfg_t0_out_cfg[7:4];
    assign _1726 = _651[7:0];
    assign _1723 = 7'b1000010;
    assign _1724 = _647 == _1723;
    assign _1722 = _641 & _645;
    assign _1725 = _1722 & _1724;
    assign _1727 = _1725 ? _1726 : cfg_t0_out_cfg;
    assign _45 = _1727;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_out_cfg <= _451;
        else
            cfg_t0_out_cfg <= _45;
    end
    assign _1896 = cfg_t0_out_cfg[2:0];
    assign _1897 = _824 - _1896;
    assign _1898 = { gnd,
                     _1897 };
    assign _1900 = _1898 < _1899;
    assign _1911 = _1900 ? _1910 : _1901;
    assign _2017 = { _1911,
                     _1926,
                     _1941,
                     _1956,
                     _1971,
                     _1986,
                     _2001,
                     _2016 };
    assign _1890 = _1777[7:7];
    assign _1889 = _1777[6:6];
    assign _1888 = _1777[5:5];
    assign _1887 = _1777[4:4];
    assign _1886 = _1777[3:3];
    assign _1885 = _1777[2:2];
    assign _1884 = _1777[1:1];
    assign _1883 = _1777[0:0];
    always @* begin
        case (_1879)
        0:
            _1891 <= _1883;
        1:
            _1891 <= _1884;
        2:
            _1891 <= _1885;
        3:
            _1891 <= _1886;
        4:
            _1891 <= _1887;
        5:
            _1891 <= _1888;
        6:
            _1891 <= _1889;
        default:
            _1891 <= _1890;
        endcase
    end
    assign _1882 = pin_out[0:0];
    assign _1879 = _482 - _1769;
    assign _1880 = { gnd,
                     _1879 };
    assign _1881 = _1880 < _1772;
    assign _1892 = _1881 ? _1891 : _1882;
    assign _1875 = _1777[7:7];
    assign _1874 = _1777[6:6];
    assign _1873 = _1777[5:5];
    assign _1872 = _1777[4:4];
    assign _1871 = _1777[3:3];
    assign _1870 = _1777[2:2];
    assign _1869 = _1777[1:1];
    assign _1868 = _1777[0:0];
    always @* begin
        case (_1864)
        0:
            _1876 <= _1868;
        1:
            _1876 <= _1869;
        2:
            _1876 <= _1870;
        3:
            _1876 <= _1871;
        4:
            _1876 <= _1872;
        5:
            _1876 <= _1873;
        6:
            _1876 <= _1874;
        default:
            _1876 <= _1875;
        endcase
    end
    assign _1867 = pin_out[1:1];
    assign _1864 = _688 - _1769;
    assign _1865 = { gnd,
                     _1864 };
    assign _1866 = _1865 < _1772;
    assign _1877 = _1866 ? _1876 : _1867;
    assign _1860 = _1777[7:7];
    assign _1859 = _1777[6:6];
    assign _1858 = _1777[5:5];
    assign _1857 = _1777[4:4];
    assign _1856 = _1777[3:3];
    assign _1855 = _1777[2:2];
    assign _1854 = _1777[1:1];
    assign _1853 = _1777[0:0];
    always @* begin
        case (_1849)
        0:
            _1861 <= _1853;
        1:
            _1861 <= _1854;
        2:
            _1861 <= _1855;
        3:
            _1861 <= _1856;
        4:
            _1861 <= _1857;
        5:
            _1861 <= _1858;
        6:
            _1861 <= _1859;
        default:
            _1861 <= _1860;
        endcase
    end
    assign _1852 = pin_out[2:2];
    assign _1849 = _4433 - _1769;
    assign _1850 = { gnd,
                     _1849 };
    assign _1851 = _1850 < _1772;
    assign _1862 = _1851 ? _1861 : _1852;
    assign _1845 = _1777[7:7];
    assign _1844 = _1777[6:6];
    assign _1843 = _1777[5:5];
    assign _1842 = _1777[4:4];
    assign _1841 = _1777[3:3];
    assign _1840 = _1777[2:2];
    assign _1839 = _1777[1:1];
    assign _1838 = _1777[0:0];
    always @* begin
        case (_1834)
        0:
            _1846 <= _1838;
        1:
            _1846 <= _1839;
        2:
            _1846 <= _1840;
        3:
            _1846 <= _1841;
        4:
            _1846 <= _1842;
        5:
            _1846 <= _1843;
        6:
            _1846 <= _1844;
        default:
            _1846 <= _1845;
        endcase
    end
    assign _1837 = pin_out[3:3];
    assign _1834 = _1003 - _1769;
    assign _1835 = { gnd,
                     _1834 };
    assign _1836 = _1835 < _1772;
    assign _1847 = _1836 ? _1846 : _1837;
    assign _1830 = _1777[7:7];
    assign _1829 = _1777[6:6];
    assign _1828 = _1777[5:5];
    assign _1827 = _1777[4:4];
    assign _1826 = _1777[3:3];
    assign _1825 = _1777[2:2];
    assign _1824 = _1777[1:1];
    assign _1823 = _1777[0:0];
    always @* begin
        case (_1819)
        0:
            _1831 <= _1823;
        1:
            _1831 <= _1824;
        2:
            _1831 <= _1825;
        3:
            _1831 <= _1826;
        4:
            _1831 <= _1827;
        5:
            _1831 <= _1828;
        6:
            _1831 <= _1829;
        default:
            _1831 <= _1830;
        endcase
    end
    assign _1822 = pin_out[4:4];
    assign _1819 = _4630 - _1769;
    assign _1820 = { gnd,
                     _1819 };
    assign _1821 = _1820 < _1772;
    assign _1832 = _1821 ? _1831 : _1822;
    assign _1815 = _1777[7:7];
    assign _1814 = _1777[6:6];
    assign _1813 = _1777[5:5];
    assign _1812 = _1777[4:4];
    assign _1811 = _1777[3:3];
    assign _1810 = _1777[2:2];
    assign _1809 = _1777[1:1];
    assign _1808 = _1777[0:0];
    always @* begin
        case (_1804)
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
    assign _1807 = pin_out[5:5];
    assign _1804 = _771 - _1769;
    assign _1805 = { gnd,
                     _1804 };
    assign _1806 = _1805 < _1772;
    assign _1817 = _1806 ? _1816 : _1807;
    assign _1800 = _1777[7:7];
    assign _1799 = _1777[6:6];
    assign _1798 = _1777[5:5];
    assign _1797 = _1777[4:4];
    assign _1796 = _1777[3:3];
    assign _1795 = _1777[2:2];
    assign _1794 = _1777[1:1];
    assign _1793 = _1777[0:0];
    always @* begin
        case (_1789)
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
    assign _1792 = pin_out[6:6];
    assign _1789 = _989 - _1769;
    assign _1790 = { gnd,
                     _1789 };
    assign _1791 = _1790 < _1772;
    assign _1802 = _1791 ? _1801 : _1792;
    assign _1785 = _1777[7:7];
    assign _1784 = _1777[6:6];
    assign _1783 = _1777[5:5];
    assign _1782 = _1777[4:4];
    assign _1781 = _1777[3:3];
    assign _1780 = _1777[2:2];
    assign _1779 = _1777[1:1];
    assign _1778 = _1777[0:0];
    always @* begin
        case (_1770)
        0:
            _1786 <= _1778;
        1:
            _1786 <= _1779;
        2:
            _1786 <= _1780;
        3:
            _1786 <= _1781;
        4:
            _1786 <= _1782;
        5:
            _1786 <= _1783;
        6:
            _1786 <= _1784;
        default:
            _1786 <= _1785;
        endcase
    end
    assign _1774 = pin_out[7:7];
    assign _1772 = cfg_t0_set_cfg[7:4];
    assign _1732 = _651[7:0];
    assign _1729 = 7'b1000011;
    assign _1730 = _647 == _1729;
    assign _1728 = _641 & _645;
    assign _1731 = _1728 & _1730;
    assign _1733 = _1731 ? _1732 : cfg_t0_set_cfg;
    assign _46 = _1733;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_set_cfg <= _451;
        else
            cfg_t0_set_cfg <= _46;
    end
    assign _1769 = cfg_t0_set_cfg[2:0];
    assign _1770 = _824 - _1769;
    assign _1771 = { gnd,
                     _1770 };
    assign _1773 = _1771 < _1772;
    assign _1787 = _1773 ? _1786 : _1774;
    assign _1893 = { _1787,
                     _1802,
                     _1817,
                     _1832,
                     _1847,
                     _1862,
                     _1877,
                     _1892 };
    assign _1766 = _911 == _4564;
    assign _1763 = _687 == _989;
    assign _1764 = _905 & _1763;
    assign _1767 = _1764 & _1766;
    assign _1894 = _1767 ? _1893 : pin_out;
    assign _1759 = _980 == _4433;
    assign _1760 = _986 & _1759;
    assign _1756 = _687 == _771;
    assign _1757 = _905 & _1756;
    assign _1761 = _1757 & _1760;
    assign _2018 = _1761 ? _2017 : _1894;
    assign _1751 = _132[8:7];
    assign _1753 = _1751 == _4564;
    assign _1749 = _687 == _1003;
    assign _1750 = _905 & _1749;
    assign _1754 = _1750 & _1753;
    assign _2148 = _1754 ? _2147 : _2018;
    assign _2149 = _2148[7:7];
    assign _1745 = cfg_t0_sideset[5:4];
    assign _1746 = { _4564,
                     _1745 };
    assign _1738 = _651[5:0];
    assign _1735 = 7'b1001100;
    assign _1736 = _647 == _1735;
    assign _1734 = _641 & _645;
    assign _1737 = _1734 & _1736;
    assign _1739 = _1737 ? _1738 : cfg_t0_sideset;
    assign _47 = _1739;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_sideset <= _585;
        else
            cfg_t0_sideset <= _47;
    end
    assign _1741 = cfg_t0_sideset[2:0];
    assign _1742 = _824 - _1741;
    assign _1743 = { gnd,
                     _1742 };
    assign _1747 = _1743 < _1746;
    assign _2178 = _1747 ? _2177 : _2149;
    assign _2298 = { _2178,
                     _2195,
                     _2212,
                     _2229,
                     _2246,
                     _2263,
                     _2280,
                     _2297 };
    assign _2299 = _682 ? pin_out : _2298;
    assign _2300 = _676 ? pin_out : _2299;
    assign _2301 = _670 ? pin_out : _2300;
    assign _48 = _2301;
    assign _3802 = _2424 == _4564;
    assign _3799 = _2340 == _989;
    assign _3800 = _2418 & _3799;
    assign _3803 = _3800 & _3802;
    assign _3927 = _3803 ? _3926 : _48;
    assign _3795 = _2493 == _4433;
    assign _3796 = _2499 & _3795;
    assign _3792 = _2340 == _771;
    assign _3793 = _2418 & _3792;
    assign _3797 = _3793 & _3796;
    assign _4051 = _3797 ? _4050 : _3927;
    assign _3787 = _113[8:7];
    assign _3789 = _3787 == _4564;
    assign _3785 = _2340 == _1003;
    assign _3786 = _2418 & _3785;
    assign _3790 = _3786 & _3789;
    assign _4181 = _3790 ? _4180 : _4051;
    assign _4182 = _4181[7:7];
    assign _3782 = { _4564,
                     _3742 };
    assign _3778 = cfg_t1_sideset[2:0];
    assign _3779 = _824 - _3778;
    assign _3780 = { gnd,
                     _3779 };
    assign _3783 = _3780 < _3782;
    assign _4210 = _3783 ? _4209 : _4182;
    assign _4330 = { _4210,
                     _4227,
                     _4244,
                     _4261,
                     _4278,
                     _4295,
                     _4312,
                     _4329 };
    assign _3755 = t1_delay_left - _4497;
    assign _3749 = _3747[3:2];
    assign _3750 = { _4564,
                     _3749 };
    assign _3744 = _3742[0:0];
    assign _3747 = _3744 ? _4489 : _4488;
    assign _2306 = _651[5:0];
    assign _2303 = 7'b1011100;
    assign _2304 = _647 == _2303;
    assign _2302 = _641 & _645;
    assign _2305 = _2302 & _2304;
    assign _2307 = _2305 ? _2306 : cfg_t1_sideset;
    assign _49 = _2307;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_sideset <= _585;
        else
            cfg_t1_sideset <= _49;
    end
    assign _3742 = cfg_t1_sideset[5:4];
    assign _3743 = _3742[1:1];
    assign _3751 = _3743 ? _3750 : _3747;
    assign _3741 = _113[12:9];
    assign _3752 = _3741 & _3751;
    assign _2415 = _2414 & _492;
    assign _2380 = ~ _2372;
    assign _2379 = _2340 == _4630;
    assign _2381 = _2379 & _2380;
    assign _2382 = _2381 & _492;
    assign _2371 = _2340 == _4630;
    assign _2373 = _2371 & _2372;
    assign _2376 = _2373 & _2375;
    assign _2368 = ~ _2367;
    assign _2355 = ~ _2354;
    assign _3732 = _647[5:0];
    assign _3731 = cfg_load[1:0];
    assign _3733 = { _3731,
                     _3732 };
    assign _3722 = _113[5:0];
    assign _2312 = _651[7:0];
    assign _2309 = 7'b1010001;
    assign _2310 = _647 == _2309;
    assign _2308 = _641 & _645;
    assign _2311 = _2308 & _2310;
    assign _2313 = _2311 ? _2312 : cfg_t1_start;
    assign _50 = _2313;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_start <= _596;
        else
            cfg_t1_start <= _50;
    end
    assign _2433 = cfg_t1_start[7:6];
    assign _2427 = _113[1:0];
    assign _2426 = _2424 == _912;
    assign _2428 = _2426 ? _2427 : t1_page;
    assign _2423 = _2340 == _989;
    assign _2429 = _2423 ? _2428 : t1_page;
    assign _2430 = _2418 ? _2429 : t1_page;
    assign _2431 = _2335 ? t1_page : _2430;
    assign _2432 = _2329 ? t1_page : _2431;
    assign _2434 = _2323 ? _2433 : _2432;
    assign _51 = _2434;
    assign _52 = _51;
    always @(posedge _152) begin
        if (_150)
            t1_page <= _4564;
        else
            t1_page <= _52;
    end
    assign _3723 = { t1_page,
                     _3722 };
    assign _2439 = _651[7:0];
    assign _2436 = 7'b1010110;
    assign _2437 = _647 == _2436;
    assign _2435 = _641 & _645;
    assign _2438 = _2435 & _2437;
    assign _2440 = _2438 ? _2439 : cfg_t1_timeout_vector;
    assign _53 = _2440;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_timeout_vector <= _596;
        else
            cfg_t1_timeout_vector <= _53;
    end
    assign _3721 = _2340 == _482;
    assign _3724 = _3721 ? _3723 : cfg_t1_timeout_vector;
    assign _3719 = t1_pc + _4466;
    assign _2449 = _2364 - _935;
    assign _2450 = _2447 ? _2449 : t1_wait_count;
    assign _2451 = _2335 ? t1_wait_count : _2450;
    assign _2452 = _2329 ? t1_wait_count : _2451;
    assign _2454 = _2323 ? _316 : _2452;
    assign _54 = _2454;
    assign _55 = _54;
    always @(posedge _152) begin
        if (_150)
            t1_wait_count <= _316;
        else
            t1_wait_count <= _55;
    end
    assign _2456 = 7'b1011011;
    assign _2457 = _647 == _2456;
    assign _2455 = _641 & _645;
    assign _2458 = _2455 & _2457;
    assign _2459 = _2458 ? _651 : cfg_t1_timeout;
    assign _56 = _2459;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_timeout <= _316;
        else
            cfg_t1_timeout <= _56;
    end
    assign _2446 = ~ _2366;
    assign _2443 = ~ _2354;
    assign _2442 = _2340 == _688;
    assign _2444 = _2442 & _2443;
    assign _2445 = _2444 & _2357;
    assign _2447 = _2445 & _2446;
    assign _2461 = _2447 ? _947 : t1_waiting;
    assign _2463 = _2418 ? _626 : _2461;
    assign _2464 = _2335 ? t1_waiting : _2463;
    assign _2465 = _2329 ? t1_waiting : _2464;
    assign _2467 = _2323 ? _626 : _2465;
    assign _57 = _2467;
    assign _58 = _57;
    always @(posedge _152) begin
        if (_150)
            t1_waiting <= _626;
        else
            t1_waiting <= _58;
    end
    assign _2364 = t1_waiting ? t1_wait_count : cfg_t1_timeout;
    assign _2366 = _2364 == _316;
    assign _2357 = _113[4:4];
    assign _2367 = _2357 & _2366;
    assign _2353 = _113[8:8];
    assign _2351 = _830[7:7];
    assign _2350 = _830[6:6];
    assign _2349 = _830[5:5];
    assign _2348 = _830[4:4];
    assign _2347 = _830[3:3];
    assign _2346 = _830[2:2];
    assign _2345 = _830[1:1];
    assign _2344 = _830[0:0];
    assign _2343 = _113[7:5];
    always @* begin
        case (_2343)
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
    assign _2354 = _2352 == _2353;
    assign _3714 = ~ _2354;
    assign _3713 = _2340 == _688;
    assign _3715 = _3713 & _3714;
    assign _3716 = _3715 & _2367;
    assign _3709 = t1_isr_count < cfg_t1_threshold;
    assign _3708 = t1_osr_count < cfg_t1_threshold;
    assign _3706 = t1_x == t1_y;
    assign _3707 = ~ _3706;
    assign _3703 = t1_y == _316;
    assign _3704 = ~ _3703;
    assign _3705 = ~ _3704;
    assign _3688 = t1_x - _935;
    assign _3686 = _3652 == _4433;
    assign _3689 = _3686 ? _3688 : t1_x;
    assign _3682 = _3647 == _235;
    assign _3683 = _3682 ? _2593 : t1_x;
    assign _3677 = _2493 == _482;
    assign _3678 = _3677 ? _3478 : t1_x;
    assign _3679 = _2499 ? _3678 : t1_x;
    assign _3673 = _2424 == _235;
    assign _3674 = _3673 ? _3639 : t1_x;
    assign _3630 = ~ _3626;
    assign _3629 = _3624 | _3626;
    assign _3628 = _3624 & _3626;
    assign _3625 = _113[4:4];
    assign _3626 = _3625 ? t1_y : t1_x;
    assign _3656 = t1_y - _935;
    assign _3654 = _3652 == _4630;
    assign _3657 = _3654 ? _3656 : t1_y;
    assign _3647 = _113[8:7];
    assign _3649 = _3647 == _238;
    assign _3650 = _3649 ? _2593 : t1_y;
    assign _3470 = cfg_t1_shift[4:4];
    assign _3471 = { _3470,
                     _3470 };
    assign _3472 = { _3471,
                     _3471 };
    assign _3473 = { _3472,
                     _3472 };
    assign _3474 = { _3473,
                     _3473 };
    assign _3475 = { _3474,
                     _3474 };
    assign _2469 = 7'b1110011;
    assign _2470 = _647 == _2469;
    assign _2468 = _641 & _645;
    assign _2471 = _2468 & _2470;
    assign _2472 = _2471 ? _651 : cfg_t1_crc_init_lo;
    assign _59 = _2472;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_crc_init_lo <= _316;
        else
            cfg_t1_crc_init_lo <= _59;
    end
    assign _2474 = 7'b1110100;
    assign _2475 = _647 == _2474;
    assign _2473 = _641 & _645;
    assign _2476 = _2473 & _2475;
    assign _2477 = _2476 ? _651 : cfg_t1_crc_init_hi;
    assign _60 = _2477;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_crc_init_hi <= _316;
        else
            cfg_t1_crc_init_hi <= _60;
    end
    assign _2754 = { cfg_t1_crc_init_hi,
                     cfg_t1_crc_init_lo };
    assign _2751 = t1_crc[31:16];
    assign _2752 = { _316,
                     _2751 };
    assign _2753 = _2503 ? _2752 : _2748;
    assign _2755 = _2501 ? _2754 : _2753;
    assign _2756 = _2499 ? _2755 : _2748;
    assign _2749 = _2340 == _771;
    assign _2757 = _2749 ? _2756 : _2748;
    assign _2737 = _2717[15:15];
    assign _2736 = _2717[14:14];
    assign _2735 = _2717[13:13];
    assign _2734 = _2717[12:12];
    assign _2733 = _2717[11:11];
    assign _2732 = _2717[10:10];
    assign _2731 = _2717[9:9];
    assign _2730 = _2717[8:8];
    assign _2729 = _2717[7:7];
    assign _2728 = _2717[6:6];
    assign _2727 = _2717[5:5];
    assign _2726 = _2717[4:4];
    assign _2725 = _2717[3:3];
    assign _2724 = _2717[2:2];
    assign _2723 = _2717[1:1];
    assign _2722 = _2717[0:0];
    assign _2720 = _2408 - _1206;
    assign _2721 = _2720[3:0];
    always @* begin
        case (_2721)
        0:
            _2738 <= _2722;
        1:
            _2738 <= _2723;
        2:
            _2738 <= _2724;
        3:
            _2738 <= _2725;
        4:
            _2738 <= _2726;
        5:
            _2738 <= _2727;
        6:
            _2738 <= _2728;
        7:
            _2738 <= _2729;
        8:
            _2738 <= _2730;
        9:
            _2738 <= _2731;
        10:
            _2738 <= _2732;
        11:
            _2738 <= _2733;
        12:
            _2738 <= _2734;
        13:
            _2738 <= _2735;
        14:
            _2738 <= _2736;
        default:
            _2738 <= _2737;
        endcase
    end
    assign _2716 = _2715 & _2561;
    assign _2589 = _2587[31:16];
    assign _2590 = { _316,
                     _2589 };
    assign _2585 = _2583[31:8];
    assign _2586 = { _596,
                     _2585 };
    assign _2581 = _2579[31:4];
    assign _2582 = { _684,
                     _2581 };
    assign _2577 = _2575[31:2];
    assign _2578 = { _4564,
                     _2577 };
    assign _2573 = _2571[31:1];
    assign _2574 = { _626,
                     _2573 };
    assign _2571 = { _316,
                     t1_osr };
    assign _2569 = _2564[0:0];
    assign _2575 = _2569 ? _2574 : _2571;
    assign _2568 = _2564[1:1];
    assign _2579 = _2568 ? _2578 : _2575;
    assign _2567 = _2564[2:2];
    assign _2583 = _2567 ? _2582 : _2579;
    assign _2566 = _2564[3:3];
    assign _2587 = _2566 ? _2586 : _2583;
    assign _2564 = _1050 - _2408;
    assign _2565 = _2564[4:4];
    assign _2591 = _2565 ? _2590 : _2587;
    assign _2592 = _2591[15:0];
    assign _2562 = t1_osr & _2561;
    assign _2593 = _2530 ? _2592 : _2562;
    assign _2717 = _2515 ? _2716 : _2593;
    assign _2718 = _2717[0:0];
    assign _2532 = _2515 ? _2531 : _2530;
    assign _2739 = _2532 ? _2738 : _2718;
    assign _2529 = t1_crc[0:0];
    assign _2740 = _2529 ^ _2739;
    assign _2741 = { _2740,
                     _2740 };
    assign _2742 = { _2741,
                     _2741 };
    assign _2743 = { _2742,
                     _2742 };
    assign _2744 = { _2743,
                     _2743 };
    assign _2745 = { _2744,
                     _2744 };
    assign _2479 = 7'b1110001;
    assign _2480 = _647 == _2479;
    assign _2478 = _641 & _645;
    assign _2481 = _2478 & _2480;
    assign _2482 = _2481 ? _651 : cfg_t1_crc_poly_lo;
    assign _61 = _2482;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_crc_poly_lo <= _316;
        else
            cfg_t1_crc_poly_lo <= _61;
    end
    assign _2484 = 7'b1110010;
    assign _2485 = _647 == _2484;
    assign _2483 = _641 & _645;
    assign _2486 = _2483 & _2485;
    assign _2487 = _2486 ? _651 : cfg_t1_crc_poly_hi;
    assign _62 = _2487;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_crc_poly_hi <= _316;
        else
            cfg_t1_crc_poly_hi <= _62;
    end
    assign _2528 = { cfg_t1_crc_poly_hi,
                     cfg_t1_crc_poly_lo };
    assign _2746 = _2528 & _2745;
    assign _2526 = t1_crc[31:1];
    assign _2527 = { _626,
                     _2526 };
    assign _2747 = _2527 ^ _2746;
    assign _2519 = _2340 == _4433;
    assign _2517 = _2340 == _1003;
    assign _2515 = cfg_t1_shift[5:5];
    assign _2520 = _2515 ? _2519 : _2517;
    assign _2503 = _2496 == _989;
    assign _2504 = _2503 ? gnd : t1_crc_run;
    assign _2501 = _2493 == _989;
    assign _2506 = _2501 ? _947 : _2504;
    assign _2507 = _2499 ? _2506 : t1_crc_run;
    assign _2492 = _2340 == _771;
    assign _2508 = _2492 ? _2507 : t1_crc_run;
    assign _2509 = _2418 ? _2508 : t1_crc_run;
    assign _2510 = _2335 ? t1_crc_run : _2509;
    assign _2511 = _2329 ? t1_crc_run : _2510;
    assign _2513 = _2323 ? _947 : _2511;
    assign _63 = _2513;
    assign _64 = _63;
    always @(posedge _152) begin
        if (_150)
            t1_crc_run <= _626;
        else
            t1_crc_run <= _64;
    end
    assign _2514 = _2418 & t1_crc_run;
    assign _2521 = _2514 & _2520;
    assign _2748 = _2521 ? _2747 : t1_crc;
    assign _2758 = _2418 ? _2757 : _2748;
    assign _2759 = _2335 ? t1_crc : _2758;
    assign _2760 = _2329 ? t1_crc : _2759;
    assign _2761 = _2323 ? _2754 : _2760;
    assign _65 = _2761;
    assign _66 = _65;
    always @(posedge _152) begin
        if (_150)
            t1_crc <= _1010;
        else
            t1_crc <= _66;
    end
    assign _3476 = t1_crc ^ _3475;
    assign _3477 = _3476[15:0];
    assign _3535 = _3534[15:0];
    assign _3537 = { _3535,
                     _316 };
    assign _3531 = _3530[23:0];
    assign _3533 = { _3531,
                     _596 };
    assign _3527 = _3526[27:0];
    assign _3529 = { _3527,
                     _684 };
    assign _3523 = _3522[29:0];
    assign _3525 = { _3523,
                     _4564 };
    assign _3519 = _3518[30:0];
    assign _3521 = { _3519,
                     _626 };
    assign _3518 = { _316,
                     t1_osr };
    assign _3516 = _2408[0:0];
    assign _3522 = _3516 ? _3521 : _3518;
    assign _3515 = _2408[1:1];
    assign _3526 = _3515 ? _3525 : _3522;
    assign _3514 = _2408[2:2];
    assign _3530 = _3514 ? _3529 : _3526;
    assign _3513 = _2408[3:3];
    assign _3534 = _3513 ? _3533 : _3530;
    assign _3512 = _2408[4:4];
    assign _3538 = _3512 ? _3537 : _3534;
    assign _3539 = _3538[15:0];
    assign _3508 = _3506[31:16];
    assign _3509 = { _316,
                     _3508 };
    assign _3504 = _3502[31:8];
    assign _3505 = { _596,
                     _3504 };
    assign _3500 = _3498[31:4];
    assign _3501 = { _684,
                     _3500 };
    assign _3496 = _3494[31:2];
    assign _3497 = { _4564,
                     _3496 };
    assign _3492 = _3490[31:1];
    assign _3493 = { _626,
                     _3492 };
    assign _3490 = { _316,
                     t1_osr };
    assign _3488 = _2408[0:0];
    assign _3494 = _3488 ? _3493 : _3490;
    assign _3487 = _2408[1:1];
    assign _3498 = _3487 ? _3497 : _3494;
    assign _3486 = _2408[2:2];
    assign _3502 = _3486 ? _3501 : _3498;
    assign _3485 = _2408[3:3];
    assign _3506 = _3485 ? _3505 : _3502;
    assign _3484 = _2408[4:4];
    assign _3510 = _3484 ? _3509 : _3506;
    assign _3511 = _3510[15:0];
    assign _2530 = cfg_t1_shift[0:0];
    assign _3540 = _2530 ? _3539 : _3511;
    assign _3541 = _3397 ? _3461 : _3540;
    assign _3482 = _2372 ? _3461 : _3462;
    assign _3466 = _2493 == _4630;
    assign _3479 = _3466 ? _3478 : _3462;
    assign _3480 = _2499 ? _3479 : _3462;
    assign _3465 = _2340 == _771;
    assign _3481 = _3465 ? _3480 : _3462;
    assign _3464 = _2340 == _4630;
    assign _3483 = _3464 ? _3482 : _3481;
    assign _3463 = _2340 == _1003;
    assign _3542 = _3463 ? _3541 : _3483;
    assign _3458 = t1_tx_wr == _912;
    assign _3459 = _2784 & _3458;
    always @(posedge _152) begin
        if (_150)
            t1_tx_mem_3 <= _316;
        else
            if (_3459)
                t1_tx_mem_3 <= _3436;
    end
    assign _3452 = t1_tx_wr == _238;
    assign _3453 = _2784 & _3452;
    always @(posedge _152) begin
        if (_150)
            t1_tx_mem_2 <= _316;
        else
            if (_3453)
                t1_tx_mem_2 <= _3436;
    end
    assign _3446 = t1_tx_wr == _235;
    assign _3447 = _2784 & _3446;
    always @(posedge _152) begin
        if (_150)
            t1_tx_mem_1 <= _316;
        else
            if (_3447)
                t1_tx_mem_1 <= _3436;
    end
    assign _2789 = t1_tx_wr + _235;
    assign _2790 = _2784 ? _2789 : t1_tx_wr;
    assign _67 = _2790;
    always @(posedge _152) begin
        if (_150)
            t1_tx_wr <= _4564;
        else
            t1_tx_wr <= _67;
    end
    assign _3440 = t1_tx_wr == _4564;
    assign _3441 = _2784 & _3440;
    assign _68 = _408;
    assign _517 = t1_rx_wr == _912;
    assign _518 = _494 & _517;
    always @(posedge _152) begin
        if (_150)
            t1_rx_mem_3 <= _316;
        else
            if (_518)
                t1_rx_mem_3 <= _70;
    end
    assign _511 = t1_rx_wr == _238;
    assign _512 = _494 & _511;
    always @(posedge _152) begin
        if (_150)
            t1_rx_mem_2 <= _316;
        else
            if (_512)
                t1_rx_mem_2 <= _70;
    end
    assign _505 = t1_rx_wr == _235;
    assign _506 = _494 & _505;
    always @(posedge _152) begin
        if (_150)
            t1_rx_mem_1 <= _316;
        else
            if (_506)
                t1_rx_mem_1 <= _70;
    end
    assign _2792 = t1_rx_wr + _235;
    assign _2793 = _494 ? _2792 : t1_rx_wr;
    assign _69 = _2793;
    always @(posedge _152) begin
        if (_150)
            t1_rx_wr <= _4564;
        else
            t1_rx_wr <= _69;
    end
    assign _499 = t1_rx_wr == _4564;
    assign _500 = _494 & _499;
    assign _2973 = _2972[15:0];
    assign _2975 = { _2973,
                     _316 };
    assign _2969 = _2968[23:0];
    assign _2971 = { _2969,
                     _596 };
    assign _2965 = _2964[27:0];
    assign _2967 = { _2965,
                     _684 };
    assign _2961 = _2960[29:0];
    assign _2963 = { _2961,
                     _4564 };
    assign _2959 = 32'b11111111111111111111111111111110;
    assign _2958 = 32'b11111111111111111111111111111111;
    assign _2957 = _2865[0:0];
    assign _2960 = _2957 ? _2959 : _2958;
    assign _2956 = _2865[1:1];
    assign _2964 = _2956 ? _2963 : _2960;
    assign _2955 = _2865[2:2];
    assign _2968 = _2955 ? _2967 : _2964;
    assign _2954 = _2865[3:3];
    assign _2972 = _2954 ? _2971 : _2968;
    assign _2953 = _2865[4:4];
    assign _2976 = _2953 ? _2975 : _2972;
    assign _2977 = _2976[15:0];
    assign _2978 = ~ _2977;
    assign _2979 = _2930 & _2978;
    assign _2949 = _2947[31:16];
    assign _2950 = { _316,
                     _2949 };
    assign _2945 = _2943[31:8];
    assign _2946 = { _596,
                     _2945 };
    assign _2941 = _2939[31:4];
    assign _2942 = { _684,
                     _2941 };
    assign _2937 = _2935[31:2];
    assign _2938 = { _4564,
                     _2937 };
    assign _2933 = _2931[31:1];
    assign _2934 = { _626,
                     _2933 };
    assign _2931 = { _316,
                     _2930 };
    assign _2871 = _2866[0:0];
    assign _2935 = _2871 ? _2934 : _2931;
    assign _2870 = _2866[1:1];
    assign _2939 = _2870 ? _2938 : _2935;
    assign _2869 = _2866[2:2];
    assign _2943 = _2869 ? _2942 : _2939;
    assign _2868 = _2866[3:3];
    assign _2947 = _2868 ? _2946 : _2943;
    assign _2866 = _1050 - _2865;
    assign _2867 = _2866[4:4];
    assign _2951 = _2867 ? _2950 : _2947;
    assign _2952 = _2951[15:0];
    assign _2980 = _2531 ? _2979 : _2952;
    assign _2849 = _2848[15:0];
    assign _2851 = { _2849,
                     _316 };
    assign _2845 = _2844[23:0];
    assign _2847 = { _2845,
                     _596 };
    assign _2841 = _2840[27:0];
    assign _2843 = { _2841,
                     _684 };
    assign _2837 = _2836[29:0];
    assign _2839 = { _2837,
                     _4564 };
    assign _2833 = t1_isr_count[0:0];
    assign _2836 = _2833 ? _2959 : _2958;
    assign _2832 = t1_isr_count[1:1];
    assign _2840 = _2832 ? _2839 : _2836;
    assign _2831 = t1_isr_count[2:2];
    assign _2844 = _2831 ? _2843 : _2840;
    assign _2830 = t1_isr_count[3:3];
    assign _2848 = _2830 ? _2847 : _2844;
    assign _2829 = t1_isr_count[4:4];
    assign _2852 = _2829 ? _2851 : _2848;
    assign _2853 = _2852[15:0];
    assign _2854 = ~ _2853;
    assign _2855 = t1_isr & _2854;
    assign _2825 = _2823[31:16];
    assign _2826 = { _316,
                     _2825 };
    assign _2821 = _2819[31:8];
    assign _2822 = { _596,
                     _2821 };
    assign _2817 = _2815[31:4];
    assign _2818 = { _684,
                     _2817 };
    assign _2813 = _2811[31:2];
    assign _2814 = { _4564,
                     _2813 };
    assign _2809 = _2807[31:1];
    assign _2810 = { _626,
                     _2809 };
    assign _2807 = { _316,
                     t1_isr };
    assign _2802 = _2797[0:0];
    assign _2811 = _2802 ? _2810 : _2807;
    assign _2801 = _2797[1:1];
    assign _2815 = _2801 ? _2814 : _2811;
    assign _2800 = _2797[2:2];
    assign _2819 = _2800 ? _2818 : _2815;
    assign _2799 = _2797[3:3];
    assign _2823 = _2799 ? _2822 : _2819;
    assign _2797 = _1050 - t1_isr_count;
    assign _2798 = _2797[4:4];
    assign _2827 = _2798 ? _2826 : _2823;
    assign _2828 = _2827[15:0];
    assign _2856 = _2531 ? _2855 : _2828;
    assign _2795 = _2340 == _4433;
    assign _2981 = _2795 ? _2980 : _2856;
    assign _70 = _2981;
    always @(posedge _152) begin
        if (_150)
            t1_rx_mem_0 <= _316;
        else
            if (_500)
                t1_rx_mem_0 <= _70;
    end
    assign _3023 = t1_rx_rd + _235;
    assign _3007 = t1_rx_level == _482;
    assign _3008 = ~ _3007;
    assign _3003 = _1517 == _947;
    assign _3004 = _141 & _3003;
    assign _2998 = _1517 == _947;
    assign _2996 = _545 == _238;
    assign _2999 = _2996 & _2998;
    assign _3000 = ~ _2999;
    assign _3010 = { _4564,
                     _3009 };
    assign _493 = ~ _492;
    assign _2989 = _2418 & _2414;
    assign _492 = t1_rx_level == _4630;
    assign _2987 = ~ _492;
    assign _2985 = ~ _2372;
    assign _2983 = _2340 == _4630;
    assign _2984 = _2339 & _2983;
    assign _2986 = _2984 & _2985;
    assign _2988 = _2986 & _2987;
    assign _2990 = _2988 | _2989;
    assign _71 = _2990;
    assign _494 = _71 & _493;
    assign _2992 = { _4564,
                     _494 };
    assign _2993 = t1_rx_level + _2992;
    assign _3011 = _2993 - _3010;
    assign _72 = _3011;
    always @(posedge _152) begin
        if (_150)
            t1_rx_level <= _482;
        else
            t1_rx_level <= _72;
    end
    assign _3019 = t1_rx_level == _482;
    assign _3020 = ~ _3019;
    assign _3015 = 7'b1011001;
    assign _3016 = _330 == _3015;
    assign _3012 = _329[7:7];
    assign _3013 = ~ _3012;
    assign _3014 = _632 & _3013;
    assign _3017 = _3014 & _3016;
    assign _3021 = _3017 & _3020;
    assign _73 = _3021;
    assign _3001 = _73 & _3000;
    assign _3005 = _3001 | _3004;
    assign _3009 = _3005 & _3008;
    assign _3024 = _3009 ? _3023 : t1_rx_rd;
    assign _74 = _3024;
    always @(posedge _152) begin
        if (_150)
            t1_rx_rd <= _4564;
        else
            t1_rx_rd <= _74;
    end
    always @* begin
        case (t1_rx_rd)
        0:
            _520 <= t1_rx_mem_0;
        1:
            _520 <= t1_rx_mem_1;
        2:
            _520 <= t1_rx_mem_2;
        default:
            _520 <= t1_rx_mem_3;
        endcase
    end
    assign _405 = t0_rx_wr == _912;
    assign _406 = _382 & _405;
    always @(posedge _152) begin
        if (_150)
            t0_rx_mem_3 <= _316;
        else
            if (_406)
                t0_rx_mem_3 <= _83;
    end
    assign _399 = t0_rx_wr == _238;
    assign _400 = _382 & _399;
    always @(posedge _152) begin
        if (_150)
            t0_rx_mem_2 <= _316;
        else
            if (_400)
                t0_rx_mem_2 <= _83;
    end
    assign _393 = t0_rx_wr == _235;
    assign _394 = _382 & _393;
    always @(posedge _152) begin
        if (_150)
            t0_rx_mem_1 <= _316;
        else
            if (_394)
                t0_rx_mem_1 <= _83;
    end
    assign _3026 = t0_rx_wr + _235;
    assign _3027 = _382 ? _3026 : t0_rx_wr;
    assign _75 = _3027;
    always @(posedge _152) begin
        if (_150)
            t0_rx_wr <= _4564;
        else
            t0_rx_wr <= _75;
    end
    assign _387 = t0_rx_wr == _4564;
    assign _388 = _382 & _387;
    assign _3261 = _3260[15:0];
    assign _3263 = { _3261,
                     _316 };
    assign _3257 = _3256[23:0];
    assign _3259 = { _3257,
                     _596 };
    assign _3253 = _3252[27:0];
    assign _3255 = { _3253,
                     _684 };
    assign _3249 = _3248[29:0];
    assign _3251 = { _3249,
                     _4564 };
    assign _3245 = _3136[0:0];
    assign _3248 = _3245 ? _2959 : _2958;
    assign _3244 = _3136[1:1];
    assign _3252 = _3244 ? _3251 : _3248;
    assign _3243 = _3136[2:2];
    assign _3256 = _3243 ? _3255 : _3252;
    assign _3242 = _3136[3:3];
    assign _3260 = _3242 ? _3259 : _3256;
    assign _3241 = _3136[4:4];
    assign _3264 = _3241 ? _3263 : _3260;
    assign _3265 = _3264[15:0];
    assign _3266 = ~ _3265;
    assign _3267 = _3103 & _3266;
    assign _3237 = _3235[31:16];
    assign _3238 = { _316,
                     _3237 };
    assign _3233 = _3231[31:8];
    assign _3234 = { _596,
                     _3233 };
    assign _3229 = _3227[31:4];
    assign _3230 = { _684,
                     _3229 };
    assign _3225 = _3223[31:2];
    assign _3226 = { _4564,
                     _3225 };
    assign _3221 = _3219[31:1];
    assign _3222 = { _626,
                     _3221 };
    assign _3219 = { _316,
                     _3103 };
    assign _3217 = _3212[0:0];
    assign _3223 = _3217 ? _3222 : _3219;
    assign _3216 = _3212[1:1];
    assign _3227 = _3216 ? _3226 : _3223;
    assign _3215 = _3212[2:2];
    assign _3231 = _3215 ? _3230 : _3227;
    assign _3214 = _3212[3:3];
    assign _3235 = _3214 ? _3234 : _3231;
    assign _3212 = _1050 - _3136;
    assign _3213 = _3212[4:4];
    assign _3239 = _3213 ? _3238 : _3235;
    assign _3240 = _3239[15:0];
    assign _3268 = _1018 ? _3267 : _3240;
    assign _3203 = _3202[15:0];
    assign _3205 = { _3203,
                     _316 };
    assign _3199 = _3198[23:0];
    assign _3201 = { _3199,
                     _596 };
    assign _3195 = _3194[27:0];
    assign _3197 = { _3195,
                     _684 };
    assign _3191 = _3190[29:0];
    assign _3193 = { _3191,
                     _4564 };
    assign _3187 = t0_isr_count[0:0];
    assign _3190 = _3187 ? _2959 : _2958;
    assign _3186 = t0_isr_count[1:1];
    assign _3194 = _3186 ? _3193 : _3190;
    assign _3185 = t0_isr_count[2:2];
    assign _3198 = _3185 ? _3197 : _3194;
    assign _3184 = t0_isr_count[3:3];
    assign _3202 = _3184 ? _3201 : _3198;
    assign _3183 = t0_isr_count[4:4];
    assign _3206 = _3183 ? _3205 : _3202;
    assign _3207 = _3206[15:0];
    assign _3208 = ~ _3207;
    assign _3209 = t0_isr & _3208;
    assign _3179 = _3177[31:16];
    assign _3180 = { _316,
                     _3179 };
    assign _3175 = _3173[31:8];
    assign _3176 = { _596,
                     _3175 };
    assign _3171 = _3169[31:4];
    assign _3172 = { _684,
                     _3171 };
    assign _3167 = _3165[31:2];
    assign _3168 = { _4564,
                     _3167 };
    assign _3163 = _3161[31:1];
    assign _3164 = { _626,
                     _3163 };
    assign _1043 = _1042[15:0];
    assign _1045 = { _1043,
                     _316 };
    assign _1039 = _1038[23:0];
    assign _1041 = { _1039,
                     _596 };
    assign _1035 = _1034[27:0];
    assign _1037 = { _1035,
                     _684 };
    assign _1031 = _1030[29:0];
    assign _1033 = { _1031,
                     _4564 };
    assign _1027 = _895[0:0];
    assign _1030 = _1027 ? _2959 : _2958;
    assign _1026 = _895[1:1];
    assign _1034 = _1026 ? _1033 : _1030;
    assign _1025 = _895[2:2];
    assign _1038 = _1025 ? _1037 : _1034;
    assign _1024 = _895[3:3];
    assign _1042 = _1024 ? _1041 : _1038;
    assign _1023 = _895[4:4];
    assign _1046 = _1023 ? _1045 : _1042;
    assign _1047 = _1046[15:0];
    assign _1048 = ~ _1047;
    assign _3101 = _1202 & _1048;
    assign _3096 = _3095[15:0];
    assign _3098 = { _3096,
                     _316 };
    assign _3092 = _3091[23:0];
    assign _3094 = { _3092,
                     _596 };
    assign _3088 = _3087[27:0];
    assign _3090 = { _3088,
                     _684 };
    assign _3084 = _3083[29:0];
    assign _3086 = { _3084,
                     _4564 };
    assign _3080 = _3079[30:0];
    assign _3082 = { _3080,
                     _626 };
    assign _3079 = { _316,
                     t0_isr };
    assign _3077 = _895[0:0];
    assign _3083 = _3077 ? _3082 : _3079;
    assign _3076 = _895[1:1];
    assign _3087 = _3076 ? _3086 : _3083;
    assign _3075 = _895[2:2];
    assign _3091 = _3075 ? _3090 : _3087;
    assign _3074 = _895[3:3];
    assign _3095 = _3074 ? _3094 : _3091;
    assign _3073 = _895[4:4];
    assign _3099 = _3073 ? _3098 : _3095;
    assign _3100 = _3099[15:0];
    assign _3102 = _3100 | _3101;
    assign _3069 = _3067[31:16];
    assign _3070 = { _316,
                     _3069 };
    assign _3065 = _3063[31:8];
    assign _3066 = { _596,
                     _3065 };
    assign _3061 = _3059[31:4];
    assign _3062 = { _684,
                     _3061 };
    assign _3057 = _3055[31:2];
    assign _3058 = { _4564,
                     _3057 };
    assign _3053 = _3051[31:1];
    assign _3054 = { _626,
                     _3053 };
    assign _1191 = _1284 < _895;
    assign _1188 = _830[7:7];
    assign _1187 = _830[6:6];
    assign _1186 = _830[5:5];
    assign _1185 = _830[4:4];
    assign _1184 = _830[3:3];
    assign _1183 = _830[2:2];
    assign _1182 = _830[1:1];
    assign _1181 = _830[0:0];
    always @* begin
        case (cfg_t0_in_base)
        0:
            _1189 <= _1181;
        1:
            _1189 <= _1182;
        2:
            _1189 <= _1183;
        3:
            _1189 <= _1184;
        4:
            _1189 <= _1185;
        5:
            _1189 <= _1186;
        6:
            _1189 <= _1187;
        default:
            _1189 <= _1188;
        endcase
    end
    assign _1192 = _1189 & _1191;
    assign _1179 = _1206 < _895;
    assign _1176 = _830[7:7];
    assign _1175 = _830[6:6];
    assign _1174 = _830[5:5];
    assign _1173 = _830[4:4];
    assign _1172 = _830[3:3];
    assign _1171 = _830[2:2];
    assign _1170 = _830[1:1];
    assign _1169 = _830[0:0];
    assign _1168 = cfg_t0_in_base + _688;
    always @* begin
        case (_1168)
        0:
            _1177 <= _1169;
        1:
            _1177 <= _1170;
        2:
            _1177 <= _1171;
        3:
            _1177 <= _1172;
        4:
            _1177 <= _1173;
        5:
            _1177 <= _1174;
        6:
            _1177 <= _1175;
        default:
            _1177 <= _1176;
        endcase
    end
    assign _1180 = _1177 & _1179;
    assign _1164 = 5'b00010;
    assign _1165 = _1164 < _895;
    assign _1162 = _830[7:7];
    assign _1161 = _830[6:6];
    assign _1160 = _830[5:5];
    assign _1159 = _830[4:4];
    assign _1158 = _830[3:3];
    assign _1157 = _830[2:2];
    assign _1156 = _830[1:1];
    assign _1155 = _830[0:0];
    assign _1154 = cfg_t0_in_base + _4433;
    always @* begin
        case (_1154)
        0:
            _1163 <= _1155;
        1:
            _1163 <= _1156;
        2:
            _1163 <= _1157;
        3:
            _1163 <= _1158;
        4:
            _1163 <= _1159;
        5:
            _1163 <= _1160;
        6:
            _1163 <= _1161;
        default:
            _1163 <= _1162;
        endcase
    end
    assign _1166 = _1163 & _1165;
    assign _1150 = 5'b00011;
    assign _1151 = _1150 < _895;
    assign _1148 = _830[7:7];
    assign _1147 = _830[6:6];
    assign _1146 = _830[5:5];
    assign _1145 = _830[4:4];
    assign _1144 = _830[3:3];
    assign _1143 = _830[2:2];
    assign _1142 = _830[1:1];
    assign _1141 = _830[0:0];
    assign _1140 = cfg_t0_in_base + _1003;
    always @* begin
        case (_1140)
        0:
            _1149 <= _1141;
        1:
            _1149 <= _1142;
        2:
            _1149 <= _1143;
        3:
            _1149 <= _1144;
        4:
            _1149 <= _1145;
        5:
            _1149 <= _1146;
        6:
            _1149 <= _1147;
        default:
            _1149 <= _1148;
        endcase
    end
    assign _1152 = _1149 & _1151;
    assign _1136 = 5'b00100;
    assign _1137 = _1136 < _895;
    assign _1134 = _830[7:7];
    assign _1133 = _830[6:6];
    assign _1132 = _830[5:5];
    assign _1131 = _830[4:4];
    assign _1130 = _830[3:3];
    assign _1129 = _830[2:2];
    assign _1128 = _830[1:1];
    assign _1127 = _830[0:0];
    assign _1126 = cfg_t0_in_base + _4630;
    always @* begin
        case (_1126)
        0:
            _1135 <= _1127;
        1:
            _1135 <= _1128;
        2:
            _1135 <= _1129;
        3:
            _1135 <= _1130;
        4:
            _1135 <= _1131;
        5:
            _1135 <= _1132;
        6:
            _1135 <= _1133;
        default:
            _1135 <= _1134;
        endcase
    end
    assign _1138 = _1135 & _1137;
    assign _1122 = 5'b00101;
    assign _1123 = _1122 < _895;
    assign _1120 = _830[7:7];
    assign _1119 = _830[6:6];
    assign _1118 = _830[5:5];
    assign _1117 = _830[4:4];
    assign _1116 = _830[3:3];
    assign _1115 = _830[2:2];
    assign _1114 = _830[1:1];
    assign _1113 = _830[0:0];
    assign _1112 = cfg_t0_in_base + _771;
    always @* begin
        case (_1112)
        0:
            _1121 <= _1113;
        1:
            _1121 <= _1114;
        2:
            _1121 <= _1115;
        3:
            _1121 <= _1116;
        4:
            _1121 <= _1117;
        5:
            _1121 <= _1118;
        6:
            _1121 <= _1119;
        default:
            _1121 <= _1120;
        endcase
    end
    assign _1124 = _1121 & _1123;
    assign _1108 = 5'b00110;
    assign _1109 = _1108 < _895;
    assign _1106 = _830[7:7];
    assign _1105 = _830[6:6];
    assign _1104 = _830[5:5];
    assign _1103 = _830[4:4];
    assign _1102 = _830[3:3];
    assign _1101 = _830[2:2];
    assign _1100 = _830[1:1];
    assign _1099 = _830[0:0];
    assign _1098 = cfg_t0_in_base + _989;
    always @* begin
        case (_1098)
        0:
            _1107 <= _1099;
        1:
            _1107 <= _1100;
        2:
            _1107 <= _1101;
        3:
            _1107 <= _1102;
        4:
            _1107 <= _1103;
        5:
            _1107 <= _1104;
        6:
            _1107 <= _1105;
        default:
            _1107 <= _1106;
        endcase
    end
    assign _1110 = _1107 & _1109;
    assign _1094 = 5'b00111;
    assign _1095 = _1094 < _895;
    assign _1092 = _830[7:7];
    assign _1091 = _830[6:6];
    assign _1090 = _830[5:5];
    assign _1089 = _830[4:4];
    assign _1088 = _830[3:3];
    assign _1087 = _830[2:2];
    assign _1086 = _830[1:1];
    assign _1085 = _830[0:0];
    assign _3032 = _651[2:0];
    assign _3029 = 7'b1000100;
    assign _3030 = _647 == _3029;
    assign _3028 = _641 & _645;
    assign _3031 = _3028 & _3030;
    assign _3033 = _3031 ? _3032 : cfg_t0_in_base;
    assign _76 = _3033;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_in_base <= _482;
        else
            cfg_t0_in_base <= _76;
    end
    assign _1084 = cfg_t0_in_base + _824;
    always @* begin
        case (_1084)
        0:
            _1093 <= _1085;
        1:
            _1093 <= _1086;
        2:
            _1093 <= _1087;
        3:
            _1093 <= _1088;
        4:
            _1093 <= _1089;
        5:
            _1093 <= _1090;
        6:
            _1093 <= _1091;
        default:
            _1093 <= _1092;
        endcase
    end
    assign _1096 = _1093 & _1095;
    assign _1193 = { _1096,
                     _1110,
                     _1124,
                     _1138,
                     _1152,
                     _1166,
                     _1180,
                     _1192 };
    assign _1194 = { _596,
                     _1193 };
    assign _1081 = _132[8:7];
    always @* begin
        case (_1081)
        0:
            _1202 <= _1194;
        1:
            _1202 <= t0_x;
        2:
            _1202 <= t0_y;
        default:
            _1202 <= _316;
        endcase
    end
    assign _3051 = { _1202,
                     t0_isr };
    assign _3050 = _895[0:0];
    assign _3055 = _3050 ? _3054 : _3051;
    assign _3049 = _895[1:1];
    assign _3059 = _3049 ? _3058 : _3055;
    assign _3048 = _895[2:2];
    assign _3063 = _3048 ? _3062 : _3059;
    assign _3047 = _895[3:3];
    assign _3067 = _3047 ? _3066 : _3063;
    assign _3046 = _895[4:4];
    assign _3071 = _3046 ? _3070 : _3067;
    assign _3072 = _3071[15:0];
    assign _3103 = _1018 ? _3102 : _3072;
    assign _3105 = _901 ? _316 : _3103;
    assign _3044 = _859 ? t0_isr : _316;
    assign _3039 = _980 == _1003;
    assign _3040 = _3039 ? _1652 : t0_isr;
    assign _3041 = _986 ? _3040 : t0_isr;
    assign _3037 = _687 == _771;
    assign _3042 = _3037 ? _3041 : t0_isr;
    assign _3036 = _687 == _4630;
    assign _3045 = _3036 ? _3044 : _3042;
    assign _3035 = _687 == _4433;
    assign _3106 = _3035 ? _3105 : _3045;
    assign _3107 = _905 ? _3106 : t0_isr;
    assign _3108 = _682 ? t0_isr : _3107;
    assign _3109 = _676 ? t0_isr : _3108;
    assign _3111 = _670 ? _316 : _3109;
    assign _77 = _3111;
    assign _78 = _77;
    always @(posedge _152) begin
        if (_150)
            t0_isr <= _316;
        else
            t0_isr <= _78;
    end
    assign _3161 = { _316,
                     t0_isr };
    assign _3159 = _3154[0:0];
    assign _3165 = _3159 ? _3164 : _3161;
    assign _3158 = _3154[1:1];
    assign _3169 = _3158 ? _3168 : _3165;
    assign _3157 = _3154[2:2];
    assign _3173 = _3157 ? _3172 : _3169;
    assign _3156 = _3154[3:3];
    assign _3177 = _3156 ? _3176 : _3173;
    assign _3134 = _3132[4:0];
    assign _3131 = { gnd,
                     _895 };
    assign _3130 = { gnd,
                     t0_isr_count };
    assign _3132 = _3130 + _3131;
    assign _3133 = _1561 < _3132;
    assign _3136 = _3133 ? _1050 : _3134;
    assign _359 = 5'b01000;
    assign _3116 = _651[4:0];
    assign _3113 = 7'b1000101;
    assign _3114 = _647 == _3113;
    assign _3112 = _641 & _645;
    assign _3115 = _3112 & _3114;
    assign _3117 = _3115 ? _3116 : cfg_t0_threshold;
    assign _79 = _3117;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_threshold <= _359;
        else
            cfg_t0_threshold <= _79;
    end
    assign _898 = { gnd,
                    cfg_t0_threshold };
    assign _893 = { gnd,
                    _890 };
    assign _890 = _132[3:0];
    assign _892 = _890 == _684;
    assign _895 = _892 ? _1050 : _893;
    assign _896 = { gnd,
                    _895 };
    assign _889 = { gnd,
                    t0_isr_count };
    assign _897 = _889 + _896;
    assign _899 = _897 < _898;
    assign _900 = ~ _899;
    assign _884 = cfg_t0_shift[3:3];
    assign _883 = _687 == _4433;
    assign _885 = _883 & _884;
    assign _901 = _885 & _900;
    assign _3138 = _901 ? _1284 : _3136;
    assign _859 = _132[8:8];
    assign _3127 = _859 ? t0_isr_count : _1284;
    assign _3121 = _980 == _1003;
    assign _3123 = _3121 ? _1284 : t0_isr_count;
    assign _3124 = _986 ? _3123 : t0_isr_count;
    assign _3120 = _687 == _771;
    assign _3125 = _3120 ? _3124 : t0_isr_count;
    assign _3119 = _687 == _4630;
    assign _3128 = _3119 ? _3127 : _3125;
    assign _3118 = _687 == _4433;
    assign _3139 = _3118 ? _3138 : _3128;
    assign _3140 = _905 ? _3139 : t0_isr_count;
    assign _3141 = _682 ? t0_isr_count : _3140;
    assign _3142 = _676 ? t0_isr_count : _3141;
    assign _3144 = _670 ? _1284 : _3142;
    assign _80 = _3144;
    assign _81 = _80;
    always @(posedge _152) begin
        if (_150)
            t0_isr_count <= _1284;
        else
            t0_isr_count <= _81;
    end
    assign _3154 = _1050 - t0_isr_count;
    assign _3155 = _3154[4:4];
    assign _3181 = _3155 ? _3180 : _3177;
    assign _3182 = _3181[15:0];
    assign _3149 = _651[5:0];
    assign _3146 = 7'b1001111;
    assign _3147 = _647 == _3146;
    assign _3145 = _641 & _645;
    assign _3148 = _3145 & _3147;
    assign _3150 = _3148 ? _3149 : cfg_t0_shift;
    assign _82 = _3150;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_shift <= _585;
        else
            cfg_t0_shift <= _82;
    end
    assign _1018 = cfg_t0_shift[1:1];
    assign _3210 = _1018 ? _3209 : _3182;
    assign _3152 = _687 == _4433;
    assign _3269 = _3152 ? _3268 : _3210;
    assign _83 = _3269;
    always @(posedge _152) begin
        if (_150)
            t0_rx_mem_0 <= _316;
        else
            if (_388)
                t0_rx_mem_0 <= _83;
    end
    assign _3299 = t0_rx_rd + _235;
    assign _3296 = ~ _3295;
    assign _3291 = _1517 == _626;
    assign _3292 = _141 & _3291;
    assign _3287 = ~ _2777;
    assign _3283 = _1517 == _626;
    assign _3281 = _545 == _238;
    assign _3284 = _3281 & _3283;
    assign _3285 = ~ _3284;
    assign _3277 = t0_rx_level == _482;
    assign _3278 = ~ _3277;
    assign _3273 = 7'b1001001;
    assign _330 = _329[6:0];
    assign _3274 = _330 == _3273;
    assign _3270 = _329[7:7];
    assign _3271 = ~ _3270;
    assign _631 = host_bit_count == _1094;
    assign _632 = _314 & _631;
    assign _3272 = _632 & _3271;
    assign _3275 = _3272 & _3274;
    assign _3279 = _3275 & _3278;
    assign _84 = _3279;
    assign _3286 = _84 & _3285;
    assign _3288 = _3286 & _3287;
    assign _3289 = _94 | _3288;
    assign _3293 = _3289 | _3292;
    assign _3297 = _3293 & _3296;
    assign _3300 = _3297 ? _3299 : t0_rx_rd;
    assign _85 = _3300;
    always @(posedge _152) begin
        if (_150)
            t0_rx_rd <= _4564;
        else
            t0_rx_rd <= _85;
    end
    always @* begin
        case (t0_rx_rd)
        0:
            _408 <= t0_rx_mem_0;
        1:
            _408 <= t0_rx_mem_1;
        2:
            _408 <= t0_rx_mem_2;
        default:
            _408 <= t0_rx_mem_3;
        endcase
    end
    assign _3359 = _1517 ? _520 : _408;
    assign _3357 = { cap_delta,
                     _750 };
    assign _3339 = cap_delta + _4466;
    assign _3337 = _3303 & cap_triggered;
    assign _3340 = _3337 ? _3339 : cap_delta;
    assign _3342 = _3336 ? _596 : _3340;
    assign _3343 = _547 ? _3342 : _596;
    assign _86 = _3343;
    always @(posedge _152) begin
        if (_150)
            cap_delta <= _596;
        else
            cap_delta <= _86;
    end
    assign _3333 = cap_delta == _168;
    assign _3324 = cfg_cap_ctrl[7:0];
    assign _3345 = _3336 ? _750 : cap_prev;
    assign _3346 = _547 ? _3345 : _596;
    assign _87 = _3346;
    always @(posedge _152) begin
        if (_150)
            cap_prev <= _596;
        else
            cap_prev <= _87;
    end
    assign _3323 = _750 ^ cap_prev;
    assign _3325 = _3323 & _3324;
    assign _3327 = _3325 == _596;
    assign _3328 = ~ _3327;
    assign _3334 = _3328 | _3333;
    assign _3317 = cfg_cap_ctrl[11:11];
    assign _3315 = _750[7:7];
    assign _3314 = _750[6:6];
    assign _3313 = _750[5:5];
    assign _3312 = _750[4:4];
    assign _3311 = _750[3:3];
    assign _3310 = _750[2:2];
    assign _3309 = _750[1:1];
    assign _3308 = _750[0:0];
    assign _3307 = cfg_cap_ctrl[10:8];
    always @* begin
        case (_3307)
        0:
            _3316 <= _3308;
        1:
            _3316 <= _3309;
        2:
            _3316 <= _3310;
        3:
            _3316 <= _3311;
        4:
            _3316 <= _3312;
        5:
            _3316 <= _3313;
        6:
            _3316 <= _3314;
        default:
            _3316 <= _3315;
        endcase
    end
    assign _3318 = _3316 == _3317;
    assign _3351 = _651[12:0];
    assign _3348 = 7'b1010111;
    assign _3349 = _647 == _3348;
    assign _3347 = _641 & _645;
    assign _3350 = _3347 & _3349;
    assign _3352 = _3350 ? _3351 : cfg_cap_ctrl;
    assign _88 = _3352;
    always @(posedge _152) begin
        if (_150)
            cfg_cap_ctrl <= _581;
        else
            cfg_cap_ctrl <= _88;
    end
    assign _3305 = cfg_cap_ctrl[12:12];
    assign _3306 = ~ _3305;
    assign _3319 = _3306 | _3318;
    assign _3353 = cap_triggered | _3336;
    assign _3354 = _547 & _3353;
    assign _89 = _3354;
    always @(posedge _152) begin
        if (_150)
            cap_triggered <= _626;
        else
            cap_triggered <= _89;
    end
    assign _3335 = cap_triggered ? _3334 : _3319;
    assign _3302 = buf_ptr == cfg_buf_end;
    assign _3303 = ~ _3302;
    assign _3304 = _547 & _3303;
    assign _3336 = _3304 & _3335;
    assign _3358 = _3336 ? _3357 : _651;
    assign _3360 = _141 ? _3359 : _3358;
    assign _3356 = _142 ? buf_ptr : _145;
    assign _3355 = ~ _142;
    RM_IHPSG13_1P_1024x16_c2_bm_bist
        sram_buf
        ( .A_CLK(_152),
          .A_MEN(vdd),
          .A_WEN(_142),
          .A_REN(_3355),
          .A_ADDR(_3356),
          .A_DIN(_3360),
          .A_DLY(vdd),
          .A_BM(_4480),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_561),
          .A_BIST_DIN(_316),
          .A_BIST_BM(_316),
          .A_DOUT(_3366[15:0]) );
    assign _90 = _3366;
    assign _91 = _90;
    assign _3435 = _2764 ? _91 : _651;
    assign _3436 = _94 ? _68 : _3435;
    always @(posedge _152) begin
        if (_150)
            t1_tx_mem_0 <= _316;
        else
            if (_3441)
                t1_tx_mem_0 <= _3436;
    end
    assign _3373 = t1_tx_rd + _235;
    assign _3374 = _3368 ? _3373 : t1_tx_rd;
    assign _92 = _3374;
    always @(posedge _152) begin
        if (_150)
            t1_tx_rd <= _4564;
        else
            t1_tx_rd <= _92;
    end
    always @* begin
        case (t1_tx_rd)
        0:
            _3461 <= t1_tx_mem_0;
        1:
            _3461 <= t1_tx_mem_1;
        2:
            _3461 <= t1_tx_mem_2;
        default:
            _3461 <= t1_tx_mem_3;
        endcase
    end
    assign _3367 = ~ _2375;
    assign _3379 = ~ _2375;
    assign _3376 = _2340 == _4630;
    assign _3377 = _2339 & _3376;
    assign _3378 = _3377 & _2372;
    assign _3380 = _3378 & _3379;
    assign _3398 = _3380 | _3397;
    assign _3401 = _3398 | _3400;
    assign _93 = _3401;
    assign _3368 = _93 & _3367;
    assign _3410 = { _4564,
                     _3368 };
    assign _2783 = ~ _2782;
    assign _2778 = ~ _2777;
    assign _2773 = _1517 == _947;
    assign _2771 = _545 == _235;
    assign _2774 = _2771 & _2773;
    assign _2775 = ~ _2774;
    assign _2767 = 7'b1011000;
    assign _2768 = _647 == _2767;
    assign _2766 = _641 & _645;
    assign _2769 = _2766 & _2768;
    assign _2776 = _2769 & _2775;
    assign _2779 = _2776 & _2778;
    assign _2763 = _1517 == _947;
    assign _2764 = _144 & _2763;
    assign _2782 = t1_tx_level == _4630;
    assign _3404 = ~ _2782;
    assign _3402 = ~ _3295;
    assign _3403 = _2777 & _3402;
    assign _3405 = _3403 & _3404;
    assign _94 = _3405;
    assign _2765 = _94 | _2764;
    assign _2780 = _2765 | _2779;
    assign _2784 = _2780 & _2783;
    assign _3407 = { _4564,
                     _2784 };
    assign _3408 = t1_tx_level + _3407;
    assign _3411 = _3408 - _3410;
    assign _95 = _3411;
    always @(posedge _152) begin
        if (_150)
            t1_tx_level <= _482;
        else
            t1_tx_level <= _95;
    end
    assign _2375 = t1_tx_level == _482;
    assign _3396 = ~ _2375;
    assign _3390 = _3388[4:0];
    assign _3387 = { gnd,
                     _2408 };
    assign _3386 = { gnd,
                     t1_osr_count };
    assign _3388 = _3386 + _3387;
    assign _3389 = _1561 < _3388;
    assign _3392 = _3389 ? _1050 : _3390;
    assign _3393 = _3392 < cfg_t1_threshold;
    assign _3394 = ~ _3393;
    assign _3382 = _2340 == _1003;
    assign _3383 = _2418 & _3382;
    assign _3384 = _3383 & _2386;
    assign _3395 = _3384 & _3394;
    assign _3397 = _3395 & _3396;
    assign _3429 = _3397 ? _1284 : _3392;
    assign _3426 = _2372 ? _1284 : _3413;
    assign _3420 = _2493 == _4630;
    assign _3422 = _3420 ? _1284 : _3413;
    assign _3423 = _2499 ? _3422 : _3413;
    assign _3418 = _2340 == _771;
    assign _3424 = _3418 ? _3423 : _3413;
    assign _3417 = _2340 == _4630;
    assign _3427 = _3417 ? _3426 : _3424;
    assign _3415 = _2340 == _1003;
    assign _3430 = _3415 ? _3429 : _3427;
    assign _3413 = _3400 ? _1284 : t1_osr_count;
    assign _3431 = _2418 ? _3430 : _3413;
    assign _3432 = _2335 ? t1_osr_count : _3431;
    assign _3433 = _2329 ? t1_osr_count : _3432;
    assign _3434 = _2323 ? cfg_t1_threshold : _3433;
    assign _96 = _3434;
    assign _97 = _96;
    always @(posedge _152) begin
        if (_150)
            t1_osr_count <= _1284;
        else
            t1_osr_count <= _97;
    end
    assign _2391 = t1_osr_count < cfg_t1_threshold;
    assign _2392 = ~ _2391;
    assign _2386 = cfg_t1_shift[2:2];
    assign _2385 = _2340 == _1003;
    assign _2387 = _2385 & _2386;
    assign _2393 = _2387 & _2392;
    assign _3399 = _2339 & _2393;
    assign _3400 = _3399 & _3396;
    assign _3462 = _3400 ? _3461 : t1_osr;
    assign _3543 = _2418 ? _3542 : _3462;
    assign _3544 = _2335 ? t1_osr : _3543;
    assign _3545 = _2329 ? t1_osr : _3544;
    assign _3547 = _2323 ? _316 : _3545;
    assign _98 = _3547;
    assign _99 = _98;
    always @(posedge _152) begin
        if (_150)
            t1_osr <= _316;
        else
            t1_osr <= _99;
    end
    assign _2556 = _2555[15:0];
    assign _2558 = { _2556,
                     _316 };
    assign _2552 = _2551[23:0];
    assign _2554 = { _2552,
                     _596 };
    assign _2548 = _2547[27:0];
    assign _2550 = { _2548,
                     _684 };
    assign _2544 = _2543[29:0];
    assign _2546 = { _2544,
                     _4564 };
    assign _2540 = _2408[0:0];
    assign _2543 = _2540 ? _2959 : _2958;
    assign _2539 = _2408[1:1];
    assign _2547 = _2539 ? _2546 : _2543;
    assign _2538 = _2408[2:2];
    assign _2551 = _2538 ? _2550 : _2547;
    assign _2537 = _2408[3:3];
    assign _2555 = _2537 ? _2554 : _2551;
    assign _2536 = _2408[4:4];
    assign _2559 = _2536 ? _2558 : _2555;
    assign _2560 = _2559[15:0];
    assign _2561 = ~ _2560;
    assign _2928 = _2715 & _2561;
    assign _2923 = _2922[15:0];
    assign _2925 = { _2923,
                     _316 };
    assign _2919 = _2918[23:0];
    assign _2921 = { _2919,
                     _596 };
    assign _2915 = _2914[27:0];
    assign _2917 = { _2915,
                     _684 };
    assign _2911 = _2910[29:0];
    assign _2913 = { _2911,
                     _4564 };
    assign _2907 = _2906[30:0];
    assign _2909 = { _2907,
                     _626 };
    assign _2906 = { _316,
                     t1_isr };
    assign _2904 = _2408[0:0];
    assign _2910 = _2904 ? _2909 : _2906;
    assign _2903 = _2408[1:1];
    assign _2914 = _2903 ? _2913 : _2910;
    assign _2902 = _2408[2:2];
    assign _2918 = _2902 ? _2917 : _2914;
    assign _2901 = _2408[3:3];
    assign _2922 = _2901 ? _2921 : _2918;
    assign _2900 = _2408[4:4];
    assign _2926 = _2900 ? _2925 : _2922;
    assign _2927 = _2926[15:0];
    assign _2929 = _2927 | _2928;
    assign _2896 = _2894[31:16];
    assign _2897 = { _316,
                     _2896 };
    assign _2892 = _2890[31:8];
    assign _2893 = { _596,
                     _2892 };
    assign _2888 = _2886[31:4];
    assign _2889 = { _684,
                     _2888 };
    assign _2884 = _2882[31:2];
    assign _2885 = { _4564,
                     _2884 };
    assign _2880 = _2878[31:1];
    assign _2881 = { _626,
                     _2880 };
    assign _2704 = _1284 < _2408;
    assign _2701 = _830[7:7];
    assign _2700 = _830[6:6];
    assign _2699 = _830[5:5];
    assign _2698 = _830[4:4];
    assign _2697 = _830[3:3];
    assign _2696 = _830[2:2];
    assign _2695 = _830[1:1];
    assign _2694 = _830[0:0];
    always @* begin
        case (cfg_t1_in_base)
        0:
            _2702 <= _2694;
        1:
            _2702 <= _2695;
        2:
            _2702 <= _2696;
        3:
            _2702 <= _2697;
        4:
            _2702 <= _2698;
        5:
            _2702 <= _2699;
        6:
            _2702 <= _2700;
        default:
            _2702 <= _2701;
        endcase
    end
    assign _2705 = _2702 & _2704;
    assign _2692 = _1206 < _2408;
    assign _2689 = _830[7:7];
    assign _2688 = _830[6:6];
    assign _2687 = _830[5:5];
    assign _2686 = _830[4:4];
    assign _2685 = _830[3:3];
    assign _2684 = _830[2:2];
    assign _2683 = _830[1:1];
    assign _2682 = _830[0:0];
    assign _2681 = cfg_t1_in_base + _688;
    always @* begin
        case (_2681)
        0:
            _2690 <= _2682;
        1:
            _2690 <= _2683;
        2:
            _2690 <= _2684;
        3:
            _2690 <= _2685;
        4:
            _2690 <= _2686;
        5:
            _2690 <= _2687;
        6:
            _2690 <= _2688;
        default:
            _2690 <= _2689;
        endcase
    end
    assign _2693 = _2690 & _2692;
    assign _2678 = _1164 < _2408;
    assign _2675 = _830[7:7];
    assign _2674 = _830[6:6];
    assign _2673 = _830[5:5];
    assign _2672 = _830[4:4];
    assign _2671 = _830[3:3];
    assign _2670 = _830[2:2];
    assign _2669 = _830[1:1];
    assign _2668 = _830[0:0];
    assign _2667 = cfg_t1_in_base + _4433;
    always @* begin
        case (_2667)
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
    assign _2679 = _2676 & _2678;
    assign _2664 = _1150 < _2408;
    assign _2661 = _830[7:7];
    assign _2660 = _830[6:6];
    assign _2659 = _830[5:5];
    assign _2658 = _830[4:4];
    assign _2657 = _830[3:3];
    assign _2656 = _830[2:2];
    assign _2655 = _830[1:1];
    assign _2654 = _830[0:0];
    assign _2653 = cfg_t1_in_base + _1003;
    always @* begin
        case (_2653)
        0:
            _2662 <= _2654;
        1:
            _2662 <= _2655;
        2:
            _2662 <= _2656;
        3:
            _2662 <= _2657;
        4:
            _2662 <= _2658;
        5:
            _2662 <= _2659;
        6:
            _2662 <= _2660;
        default:
            _2662 <= _2661;
        endcase
    end
    assign _2665 = _2662 & _2664;
    assign _2650 = _1136 < _2408;
    assign _2647 = _830[7:7];
    assign _2646 = _830[6:6];
    assign _2645 = _830[5:5];
    assign _2644 = _830[4:4];
    assign _2643 = _830[3:3];
    assign _2642 = _830[2:2];
    assign _2641 = _830[1:1];
    assign _2640 = _830[0:0];
    assign _2639 = cfg_t1_in_base + _4630;
    always @* begin
        case (_2639)
        0:
            _2648 <= _2640;
        1:
            _2648 <= _2641;
        2:
            _2648 <= _2642;
        3:
            _2648 <= _2643;
        4:
            _2648 <= _2644;
        5:
            _2648 <= _2645;
        6:
            _2648 <= _2646;
        default:
            _2648 <= _2647;
        endcase
    end
    assign _2651 = _2648 & _2650;
    assign _2636 = _1122 < _2408;
    assign _2633 = _830[7:7];
    assign _2632 = _830[6:6];
    assign _2631 = _830[5:5];
    assign _2630 = _830[4:4];
    assign _2629 = _830[3:3];
    assign _2628 = _830[2:2];
    assign _2627 = _830[1:1];
    assign _2626 = _830[0:0];
    assign _2625 = cfg_t1_in_base + _771;
    always @* begin
        case (_2625)
        0:
            _2634 <= _2626;
        1:
            _2634 <= _2627;
        2:
            _2634 <= _2628;
        3:
            _2634 <= _2629;
        4:
            _2634 <= _2630;
        5:
            _2634 <= _2631;
        6:
            _2634 <= _2632;
        default:
            _2634 <= _2633;
        endcase
    end
    assign _2637 = _2634 & _2636;
    assign _2622 = _1108 < _2408;
    assign _2619 = _830[7:7];
    assign _2618 = _830[6:6];
    assign _2617 = _830[5:5];
    assign _2616 = _830[4:4];
    assign _2615 = _830[3:3];
    assign _2614 = _830[2:2];
    assign _2613 = _830[1:1];
    assign _2612 = _830[0:0];
    assign _2611 = cfg_t1_in_base + _989;
    always @* begin
        case (_2611)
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
    assign _2623 = _2620 & _2622;
    assign _2608 = _1094 < _2408;
    assign _2605 = _830[7:7];
    assign _2604 = _830[6:6];
    assign _2603 = _830[5:5];
    assign _2602 = _830[4:4];
    assign _2601 = _830[3:3];
    assign _2600 = _830[2:2];
    assign _2599 = _830[1:1];
    assign _2598 = _830[0:0];
    assign _3552 = _651[2:0];
    assign _3549 = 7'b1010100;
    assign _3550 = _647 == _3549;
    assign _3548 = _641 & _645;
    assign _3551 = _3548 & _3550;
    assign _3553 = _3551 ? _3552 : cfg_t1_in_base;
    assign _100 = _3553;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_in_base <= _482;
        else
            cfg_t1_in_base <= _100;
    end
    assign _2597 = cfg_t1_in_base + _824;
    always @* begin
        case (_2597)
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
    assign _2609 = _2606 & _2608;
    assign _2706 = { _2609,
                     _2623,
                     _2637,
                     _2651,
                     _2665,
                     _2679,
                     _2693,
                     _2705 };
    assign _2707 = { _596,
                     _2706 };
    assign _2594 = _113[8:7];
    always @* begin
        case (_2594)
        0:
            _2715 <= _2707;
        1:
            _2715 <= t1_x;
        2:
            _2715 <= t1_y;
        default:
            _2715 <= _316;
        endcase
    end
    assign _2878 = { _2715,
                     t1_isr };
    assign _2877 = _2408[0:0];
    assign _2882 = _2877 ? _2881 : _2878;
    assign _2876 = _2408[1:1];
    assign _2886 = _2876 ? _2885 : _2882;
    assign _2875 = _2408[2:2];
    assign _2890 = _2875 ? _2889 : _2886;
    assign _2874 = _2408[3:3];
    assign _2894 = _2874 ? _2893 : _2890;
    assign _2873 = _2408[4:4];
    assign _2898 = _2873 ? _2897 : _2894;
    assign _2899 = _2898[15:0];
    assign _2531 = cfg_t1_shift[1:1];
    assign _2930 = _2531 ? _2929 : _2899;
    assign _3558 = _651[4:0];
    assign _3555 = 7'b1010101;
    assign _3556 = _647 == _3555;
    assign _3554 = _641 & _645;
    assign _3557 = _3554 & _3556;
    assign _3559 = _3557 ? _3558 : cfg_t1_threshold;
    assign _101 = _3559;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_threshold <= _359;
        else
            cfg_t1_threshold <= _101;
    end
    assign _2411 = { gnd,
                     cfg_t1_threshold };
    assign _2409 = { gnd,
                     _2408 };
    assign _2863 = _2861[4:0];
    assign _2406 = { gnd,
                     _2403 };
    assign _2403 = _113[3:0];
    assign _2405 = _2403 == _684;
    assign _2408 = _2405 ? _1050 : _2406;
    assign _2860 = { gnd,
                     _2408 };
    assign _2859 = { gnd,
                     t1_isr_count };
    assign _2861 = _2859 + _2860;
    assign _2862 = _1561 < _2861;
    assign _2865 = _2862 ? _1050 : _2863;
    assign _3574 = _2414 ? _1284 : _2865;
    assign _3571 = _2372 ? t1_isr_count : _1284;
    assign _3565 = _2493 == _1003;
    assign _3567 = _3565 ? _1284 : t1_isr_count;
    assign _3568 = _2499 ? _3567 : t1_isr_count;
    assign _3563 = _2340 == _771;
    assign _3569 = _3563 ? _3568 : t1_isr_count;
    assign _3562 = _2340 == _4630;
    assign _3572 = _3562 ? _3571 : _3569;
    assign _3561 = _2340 == _4433;
    assign _3575 = _3561 ? _3574 : _3572;
    assign _3576 = _2418 ? _3575 : t1_isr_count;
    assign _3577 = _2335 ? t1_isr_count : _3576;
    assign _3578 = _2329 ? t1_isr_count : _3577;
    assign _3580 = _2323 ? _1284 : _3578;
    assign _102 = _3580;
    assign _103 = _102;
    always @(posedge _152) begin
        if (_150)
            t1_isr_count <= _1284;
        else
            t1_isr_count <= _103;
    end
    assign _2402 = { gnd,
                     t1_isr_count };
    assign _2410 = _2402 + _2409;
    assign _2412 = _2410 < _2411;
    assign _2413 = ~ _2412;
    assign _3585 = _651[5:0];
    assign _3582 = 7'b1011111;
    assign _3583 = _647 == _3582;
    assign _3581 = _641 & _645;
    assign _3584 = _3581 & _3583;
    assign _3586 = _3584 ? _3585 : cfg_t1_shift;
    assign _104 = _3586;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_shift <= _585;
        else
            cfg_t1_shift <= _104;
    end
    assign _2397 = cfg_t1_shift[3:3];
    assign _2396 = _2340 == _4433;
    assign _2398 = _2396 & _2397;
    assign _2414 = _2398 & _2413;
    assign _3598 = _2414 ? _316 : _2930;
    assign _2372 = _113[8:8];
    assign _3595 = _2372 ? t1_isr : _316;
    assign _3590 = _2493 == _1003;
    assign _3591 = _3590 ? _3478 : t1_isr;
    assign _3592 = _2499 ? _3591 : t1_isr;
    assign _3589 = _2340 == _771;
    assign _3593 = _3589 ? _3592 : t1_isr;
    assign _3588 = _2340 == _4630;
    assign _3596 = _3588 ? _3595 : _3593;
    assign _3587 = _2340 == _4433;
    assign _3599 = _3587 ? _3598 : _3596;
    assign _3600 = _2418 ? _3599 : t1_isr;
    assign _3601 = _2335 ? t1_isr : _3600;
    assign _3602 = _2329 ? t1_isr : _3601;
    assign _3604 = _2323 ? _316 : _3602;
    assign _105 = _3604;
    assign _106 = _105;
    always @(posedge _152) begin
        if (_150)
            t1_isr <= _316;
        else
            t1_isr <= _106;
    end
    assign _3468 = { _596,
                     _830 };
    always @* begin
        case (_2496)
        0:
            _3478 <= t1_x;
        1:
            _3478 <= t1_y;
        2:
            _3478 <= _3468;
        3:
            _3478 <= t1_isr;
        4:
            _3478 <= t1_osr;
        5:
            _3478 <= _316;
        default:
            _3478 <= _3477;
        endcase
    end
    assign _3643 = _2493 == _688;
    assign _3644 = _3643 ? _3478 : t1_y;
    assign _2496 = _113[5:3];
    assign _2498 = _2496 < _824;
    assign _2493 = _113[8:6];
    assign _2495 = _2493 < _824;
    assign _2499 = _2495 & _2498;
    assign _3645 = _2499 ? _3644 : t1_y;
    assign _3638 = _113[4:0];
    assign _3639 = { _464,
                     _3638 };
    assign _2424 = _113[8:7];
    assign _3636 = _2424 == _238;
    assign _3640 = _3636 ? _3639 : t1_y;
    assign _3632 = _3620 ? _3631 : t1_y;
    assign _3633 = _3619 ? _3632 : t1_y;
    assign _3611 = _2340 == _824;
    assign _3634 = _3611 ? _3633 : t1_y;
    assign _3609 = _2340 == _989;
    assign _3641 = _3609 ? _3640 : _3634;
    assign _3608 = _2340 == _771;
    assign _3646 = _3608 ? _3645 : _3641;
    assign _3607 = _2340 == _1003;
    assign _3651 = _3607 ? _3650 : _3646;
    assign _3606 = _2340 == _482;
    assign _3658 = _3606 ? _3657 : _3651;
    assign _3659 = _2418 ? _3658 : t1_y;
    assign _3660 = _2335 ? t1_y : _3659;
    assign _3661 = _2329 ? t1_y : _3660;
    assign _3663 = _2323 ? _316 : _3661;
    assign _107 = _3663;
    assign _108 = _107;
    always @(posedge _152) begin
        if (_150)
            t1_y <= _316;
        else
            t1_y <= _108;
    end
    assign _3624 = _3620 ? t1_y : t1_x;
    assign _3627 = _3624 ^ _3626;
    assign _3622 = _3612 - _688;
    assign _3623 = _3622[1:0];
    always @* begin
        case (_3623)
        0:
            _3631 <= _3627;
        1:
            _3631 <= _3628;
        2:
            _3631 <= _3629;
        default:
            _3631 <= _3630;
        endcase
    end
    assign _3620 = _113[5:5];
    assign _3669 = _3620 ? t1_x : _3631;
    assign _3617 = _4630 < _3612;
    assign _3618 = ~ _3617;
    assign _3612 = _113[8:6];
    assign _3614 = _3612 < _688;
    assign _3615 = ~ _3614;
    assign _3619 = _3615 & _3618;
    assign _3670 = _3619 ? _3669 : t1_x;
    assign _3668 = _2340 == _824;
    assign _3671 = _3668 ? _3670 : t1_x;
    assign _3667 = _2340 == _989;
    assign _3675 = _3667 ? _3674 : _3671;
    assign _3666 = _2340 == _771;
    assign _3680 = _3666 ? _3679 : _3675;
    assign _3665 = _2340 == _1003;
    assign _3684 = _3665 ? _3683 : _3680;
    assign _3664 = _2340 == _482;
    assign _3690 = _3664 ? _3689 : _3684;
    assign _3691 = _2418 ? _3690 : t1_x;
    assign _3692 = _2335 ? t1_x : _3691;
    assign _3693 = _2329 ? t1_x : _3692;
    assign _3695 = _2323 ? _316 : _3693;
    assign _109 = _3695;
    assign _110 = _109;
    always @(posedge _152) begin
        if (_150)
            t1_x <= _316;
        else
            t1_x <= _110;
    end
    assign _3699 = t1_x == _316;
    assign _3700 = ~ _3699;
    assign _3701 = ~ _3700;
    assign _3652 = _113[8:6];
    always @* begin
        case (_3652)
        0:
            _3710 <= vdd;
        1:
            _3710 <= _3701;
        2:
            _3710 <= _3700;
        3:
            _3710 <= _3705;
        4:
            _3710 <= _3704;
        5:
            _3710 <= _3707;
        6:
            _3710 <= _3708;
        default:
            _3710 <= _3709;
        endcase
    end
    assign _3697 = _2340 == _482;
    assign _3711 = _3697 & _3710;
    assign _3717 = _3711 | _3716;
    assign _3725 = _3717 ? _3724 : _3719;
    always @(posedge _152) begin
        if (_150)
            t1_pc <= _596;
        else
            t1_pc <= _112;
    end
    assign _3726 = _2418 ? _3725 : t1_pc;
    assign _3727 = _2335 ? t1_pc : _3726;
    assign _3728 = _2329 ? t1_pc : _3727;
    assign _3729 = _2323 ? cfg_t1_start : _3728;
    assign _111 = _3729;
    assign _112 = _111;
    assign _3734 = _2317 ? _3733 : _112;
    assign _3730 = ~ _2317;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram1
        ( .A_CLK(_152),
          .A_MEN(vdd),
          .A_WEN(_2317),
          .A_REN(_3730),
          .A_ADDR(_3734),
          .A_DIN(_651),
          .A_DLY(vdd),
          .A_BM(_4480),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_596),
          .A_BIST_DIN(_316),
          .A_BIST_BM(_316),
          .A_DOUT(_3740[15:0]) );
    assign _113 = _3740;
    assign _2340 = _113[15:13];
    assign _2342 = _2340 == _688;
    assign _2356 = _2342 & _2355;
    assign _2369 = _2356 & _2368;
    assign _2377 = _2369 | _2376;
    assign _2383 = _2377 | _2382;
    assign _2394 = _2383 | _2393;
    assign _2416 = _2394 | _2415;
    assign _2417 = ~ _2416;
    assign _2338 = t1_delay_left == _684;
    assign _2336 = _2322 & _2328;
    assign _2339 = _2336 & _2338;
    assign _2418 = _2339 & _2417;
    assign _3753 = _2418 ? _3752 : t1_delay_left;
    assign _3756 = _2335 ? _3755 : _3753;
    assign _3757 = _2329 ? t1_delay_left : _3756;
    assign _3759 = _2323 ? _684 : _3757;
    assign _114 = _3759;
    assign _115 = _114;
    always @(posedge _152) begin
        if (_150)
            t1_delay_left <= _684;
        else
            t1_delay_left <= _115;
    end
    assign _2334 = t1_delay_left == _684;
    assign _2335 = ~ _2334;
    assign _4331 = _2335 ? _48 : _4330;
    assign _3771 = cfg_t1_clkdiv - _935;
    assign _3761 = 7'b1011101;
    assign _3762 = _647 == _3761;
    assign _3760 = _641 & _645;
    assign _3763 = _3760 & _3762;
    assign _3764 = _3763 ? _651 : cfg_t1_clkdiv;
    assign _116 = _3764;
    always @(posedge _152) begin
        if (_150)
            cfg_t1_clkdiv <= _316;
        else
            cfg_t1_clkdiv <= _116;
    end
    assign _3769 = cfg_t1_clkdiv == _316;
    assign _3773 = _3769 ? _316 : _3771;
    assign _3767 = t1_div_count - _935;
    assign _3774 = _2328 ? _3773 : _3767;
    assign _3765 = ~ _2322;
    assign _3776 = _3765 ? _316 : _3774;
    assign _117 = _3776;
    always @(posedge _152) begin
        if (_150)
            t1_div_count <= _316;
        else
            t1_div_count <= _117;
    end
    assign _2328 = t1_div_count == _316;
    assign _2329 = ~ _2328;
    assign _4332 = _2329 ? _48 : _4331;
    assign _2316 = ~ _2314;
    assign _2315 = _661[1:1];
    assign _2317 = _2315 & _2316;
    always @(posedge _152) begin
        if (_150)
            t1_loaded <= _626;
        else
            t1_loaded <= _2317;
    end
    assign _2321 = ~ t1_loaded;
    assign _2314 = cfg_ctrl[1:1];
    assign _2322 = _2314 & _2321;
    assign _2323 = ~ _2322;
    assign _4333 = _2323 ? _48 : _4332;
    assign _118 = _4333;
    assign _119 = _118;
    always @(posedge _152) begin
        if (_150)
            pin_out <= _168;
        else
            pin_out <= _119;
    end
    assign _712 = pin_out[7:7];
    assign _708 = ~ cfg_sync_bypass;
    always @(posedge _152) begin
        if (_150)
            pins_sync1 <= _168;
        else
            pins_sync1 <= _122;
    end
    always @(posedge _152) begin
        if (_150)
            pins_sync2 <= _168;
        else
            pins_sync2 <= pins_sync1;
    end
    assign _709 = pins_sync2 & _708;
    assign _4338 = _651[7:0];
    assign _4335 = 7'b1001110;
    assign _4336 = _647 == _4335;
    assign _4334 = _641 & _645;
    assign _4337 = _4334 & _4336;
    assign _4339 = _4337 ? _4338 : cfg_sync_bypass;
    assign _120 = _4339;
    always @(posedge _152) begin
        if (_150)
            cfg_sync_bypass <= _596;
        else
            cfg_sync_bypass <= _120;
    end
    assign _122 = uio_in;
    assign _702 = _122 & cfg_sync_bypass;
    assign _710 = _702 | _709;
    assign _711 = _710[7:7];
    assign _4341 = 7'b1000111;
    assign _4342 = _647 == _4341;
    assign _4340 = _641 & _645;
    assign _4343 = _4340 & _4342;
    assign _4344 = _4343 ? _651 : cfg_pin_modes;
    assign _123 = _4344;
    always @(posedge _152) begin
        if (_150)
            cfg_pin_modes <= _316;
        else
            cfg_pin_modes <= _123;
    end
    assign _701 = cfg_pin_modes[15:14];
    always @* begin
        case (_701)
        0:
            _714 <= _711;
        1:
            _714 <= _712;
        2:
            _714 <= _713;
        default:
            _714 <= _711;
        endcase
    end
    assign _750 = { _714,
                    _719,
                    _724,
                    _729,
                    _734,
                    _739,
                    _744,
                    _749 };
    assign _751 = _750[7:7];
    assign _699 = _694 == _989;
    assign _700 = _691 & _699;
    assign _755 = _700 ? smp_strobe : _751;
    assign _4346 = 7'b1100111;
    assign _4347 = _647 == _4346;
    assign _4345 = _641 & _645;
    assign _4348 = _4345 & _4347;
    assign _4349 = _4348 ? _651 : cfg_smp_pre;
    assign _124 = _4349;
    always @(posedge _152) begin
        if (_150)
            cfg_smp_pre <= _316;
        else
            cfg_smp_pre <= _124;
    end
    assign _693 = cfg_smp_pre[12:10];
    assign _692 = cfg_smp_ctrl[3:1];
    assign _694 = _692 + _693;
    assign _696 = _694 == _824;
    assign _589 = 9'b000000000;
    assign _4354 = _651[8:0];
    assign _4351 = 7'b1101100;
    assign _4352 = _647 == _4351;
    assign _4350 = _641 & _645;
    assign _4353 = _4350 & _4352;
    assign _4355 = _4353 ? _4354 : cfg_smp_ctrl;
    assign _125 = _4355;
    always @(posedge _152) begin
        if (_150)
            cfg_smp_ctrl <= _589;
        else
            cfg_smp_ctrl <= _125;
    end
    assign _691 = cfg_smp_ctrl[0:0];
    assign _697 = _691 & _696;
    assign _759 = _697 ? smp_data : _755;
    assign _830 = { _759,
                    _769,
                    _779,
                    _789,
                    _799,
                    _809,
                    _819,
                    _829 };
    assign _1639 = { _596,
                     _830 };
    always @* begin
        case (_983)
        0:
            _1652 <= t0_x;
        1:
            _1652 <= t0_y;
        2:
            _1652 <= _1639;
        3:
            _1652 <= t0_isr;
        4:
            _1652 <= t0_osr;
        5:
            _1652 <= _316;
        default:
            _1652 <= _1651;
        endcase
    end
    assign _4391 = _980 == _688;
    assign _4392 = _4391 ? _1652 : t0_y;
    assign _983 = _132[5:3];
    assign _985 = _983 < _824;
    assign _980 = _132[8:6];
    assign _982 = _980 < _824;
    assign _986 = _982 & _985;
    assign _4393 = _986 ? _4392 : t0_y;
    assign _1776 = _132[4:0];
    assign _1777 = { _464,
                     _1776 };
    assign _911 = _132[8:7];
    assign _4387 = _911 == _238;
    assign _4388 = _4387 ? _1777 : t0_y;
    assign _4383 = _4371 ? _4382 : t0_y;
    assign _4384 = _4370 ? _4383 : t0_y;
    assign _4362 = _687 == _824;
    assign _4385 = _4362 ? _4384 : t0_y;
    assign _4360 = _687 == _989;
    assign _4389 = _4360 ? _4388 : _4385;
    assign _4359 = _687 == _771;
    assign _4394 = _4359 ? _4393 : _4389;
    assign _4358 = _687 == _1003;
    assign _4399 = _4358 ? _4398 : _4394;
    assign _4357 = _687 == _482;
    assign _4406 = _4357 ? _4405 : _4399;
    assign _4407 = _905 ? _4406 : t0_y;
    assign _4408 = _682 ? t0_y : _4407;
    assign _4409 = _676 ? t0_y : _4408;
    assign _4411 = _670 ? _316 : _4409;
    assign _126 = _4411;
    assign _127 = _126;
    always @(posedge _152) begin
        if (_150)
            t0_y <= _316;
        else
            t0_y <= _127;
    end
    assign _4375 = _4371 ? t0_y : t0_x;
    assign _4378 = _4375 ^ _4377;
    assign _4373 = _4363 - _688;
    assign _4374 = _4373[1:0];
    always @* begin
        case (_4374)
        0:
            _4382 <= _4378;
        1:
            _4382 <= _4379;
        2:
            _4382 <= _4380;
        default:
            _4382 <= _4381;
        endcase
    end
    assign _4371 = _132[5:5];
    assign _4417 = _4371 ? t0_x : _4382;
    assign _4368 = _4630 < _4363;
    assign _4369 = ~ _4368;
    assign _4363 = _132[8:6];
    assign _4365 = _4363 < _688;
    assign _4366 = ~ _4365;
    assign _4370 = _4366 & _4369;
    assign _4418 = _4370 ? _4417 : t0_x;
    assign _4416 = _687 == _824;
    assign _4419 = _4416 ? _4418 : t0_x;
    assign _4415 = _687 == _989;
    assign _4423 = _4415 ? _4422 : _4419;
    assign _4414 = _687 == _771;
    assign _4428 = _4414 ? _4427 : _4423;
    assign _4413 = _687 == _1003;
    assign _4432 = _4413 ? _4431 : _4428;
    assign _4412 = _687 == _482;
    assign _4438 = _4412 ? _4437 : _4432;
    assign _4439 = _905 ? _4438 : t0_x;
    assign _4440 = _682 ? t0_x : _4439;
    assign _4441 = _676 ? t0_x : _4440;
    assign _4443 = _670 ? _316 : _4441;
    assign _128 = _4443;
    assign _129 = _128;
    always @(posedge _152) begin
        if (_150)
            t0_x <= _316;
        else
            t0_x <= _129;
    end
    assign _4447 = t0_x == _316;
    assign _4448 = ~ _4447;
    assign _4449 = ~ _4448;
    assign _4400 = _132[8:6];
    always @* begin
        case (_4400)
        0:
            _4458 <= vdd;
        1:
            _4458 <= _4449;
        2:
            _4458 <= _4448;
        3:
            _4458 <= _4453;
        4:
            _4458 <= _4452;
        5:
            _4458 <= _4455;
        6:
            _4458 <= _4456;
        default:
            _4458 <= _4457;
        endcase
    end
    assign _4445 = _687 == _482;
    assign _4459 = _4445 & _4458;
    assign _4465 = _4459 | _4464;
    assign _4473 = _4465 ? _4472 : _4467;
    always @(posedge _152) begin
        if (_150)
            t0_pc <= _596;
        else
            t0_pc <= _131;
    end
    assign _4474 = _905 ? _4473 : t0_pc;
    assign _4475 = _682 ? t0_pc : _4474;
    assign _4476 = _676 ? t0_pc : _4475;
    assign _4477 = _670 ? cfg_t0_start : _4476;
    assign _130 = _4477;
    assign _131 = _130;
    assign _4479 = _664 ? _3733 : _131;
    assign _4478 = ~ _664;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram0
        ( .A_CLK(_152),
          .A_MEN(vdd),
          .A_WEN(_664),
          .A_REN(_4478),
          .A_ADDR(_4479),
          .A_DIN(_651),
          .A_DLY(vdd),
          .A_BM(_4480),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_596),
          .A_BIST_DIN(_316),
          .A_BIST_BM(_316),
          .A_DOUT(_4485[15:0]) );
    assign _132 = _4485;
    assign _687 = _132[15:13];
    assign _689 = _687 == _688;
    assign _843 = _689 & _842;
    assign _856 = _843 & _855;
    assign _864 = _856 | _863;
    assign _870 = _864 | _869;
    assign _881 = _870 | _880;
    assign _903 = _881 | _902;
    assign _904 = ~ _903;
    assign _905 = _686 & _904;
    assign _4496 = _905 ? _4495 : t0_delay_left;
    assign _681 = t0_delay_left == _684;
    assign _682 = ~ _681;
    assign _4499 = _682 ? _4498 : _4496;
    assign _676 = ~ _675;
    assign _4500 = _676 ? t0_delay_left : _4499;
    assign _670 = ~ _669;
    assign _4502 = _670 ? _684 : _4500;
    assign _133 = _4502;
    assign _134 = _133;
    always @(posedge _152) begin
        if (_150)
            t0_delay_left <= _684;
        else
            t0_delay_left <= _134;
    end
    assign _685 = t0_delay_left == _684;
    assign _4514 = cfg_t0_clkdiv - _935;
    assign _4504 = 7'b1001101;
    assign _4505 = _647 == _4504;
    assign _4503 = _641 & _645;
    assign _4506 = _4503 & _4505;
    assign _4507 = _4506 ? _651 : cfg_t0_clkdiv;
    assign _135 = _4507;
    always @(posedge _152) begin
        if (_150)
            cfg_t0_clkdiv <= _316;
        else
            cfg_t0_clkdiv <= _135;
    end
    assign _4512 = cfg_t0_clkdiv == _316;
    assign _4516 = _4512 ? _316 : _4514;
    assign _4510 = t0_div_count - _935;
    assign _4517 = _675 ? _4516 : _4510;
    assign _4508 = ~ _669;
    assign _4519 = _4508 ? _316 : _4517;
    assign _136 = _4519;
    always @(posedge _152) begin
        if (_150)
            t0_div_count <= _316;
        else
            t0_div_count <= _136;
    end
    assign _675 = t0_div_count == _316;
    assign _663 = ~ _654;
    assign _441 = 6'b110000;
    assign _4524 = _651[5:0];
    assign _4521 = 7'b1010000;
    assign _4522 = _647 == _4521;
    assign _4520 = _641 & _645;
    assign _4523 = _4520 & _4522;
    assign _4525 = _4523 ? _4524 : cfg_load;
    assign _137 = _4525;
    always @(posedge _152) begin
        if (_150)
            cfg_load <= _441;
        else
            cfg_load <= _137;
    end
    assign _660 = cfg_load[5:4];
    assign _656 = 7'b1000000;
    assign _657 = _647 < _656;
    assign _655 = _641 & _645;
    assign _658 = _655 & _657;
    assign _659 = { _658,
                    _658 };
    assign _661 = _659 & _660;
    assign _662 = _661[0:0];
    assign _664 = _662 & _663;
    always @(posedge _152) begin
        if (_150)
            t0_loaded <= _626;
        else
            t0_loaded <= _664;
    end
    assign _668 = ~ t0_loaded;
    assign _654 = cfg_ctrl[0:0];
    assign _669 = _654 & _668;
    assign _683 = _669 & _675;
    assign _686 = _683 & _685;
    assign _4528 = _686 & _4527;
    assign _4530 = _4528 & _4529;
    assign _4532 = _4530 & _4531;
    assign _4534 = _4532 | _4533;
    assign _138 = _4534;
    assign _382 = _138 & _381;
    assign _4536 = { _4564,
                     _382 };
    assign _4537 = t0_rx_level + _4536;
    assign _4540 = _4537 - _4539;
    assign _139 = _4540;
    always @(posedge _152) begin
        if (_150)
            t0_rx_level <= _482;
        else
            t0_rx_level <= _139;
    end
    assign _3295 = t0_rx_level == _482;
    assign _4556 = _1517 ? _3007 : _3295;
    assign _4557 = ~ _4556;
    assign _1517 = cfg_buf_ctrl[2:2];
    assign _4552 = ~ _1517;
    assign _4545 = _651[2:0];
    assign _4543 = _647 == _656;
    assign _4541 = _641 & _645;
    assign _4544 = _4541 & _4543;
    assign _4546 = _4544 ? _4545 : cfg_ctrl;
    assign _140 = _4546;
    always @(posedge _152) begin
        if (_150)
            cfg_ctrl <= _482;
        else
            cfg_ctrl <= _140;
    end
    assign _2777 = cfg_ctrl[2:2];
    assign _4553 = _2777 & _4552;
    assign _4554 = ~ _4553;
    assign _4549 = buf_ptr == cfg_buf_end;
    assign _4550 = ~ _4549;
    assign _4548 = _545 == _238;
    assign _4551 = _4548 & _4550;
    assign _4555 = _4551 & _4554;
    assign _4558 = _4555 & _4557;
    assign _141 = _4558;
    assign _4559 = _141 | _3336;
    assign _4567 = _4559 | _4566;
    assign _142 = _4567;
    always @(posedge _152) begin
        if (_150)
            buf_wrote <= _626;
        else
            buf_wrote <= _142;
    end
    assign _4582 = ~ buf_wrote;
    assign _4572 = _651[9:0];
    assign _4569 = 7'b1101010;
    assign _4570 = _647 == _4569;
    assign _4568 = _641 & _645;
    assign _4571 = _4568 & _4570;
    assign _4573 = _4571 ? _4572 : cfg_buf_end;
    assign _143 = _4573;
    always @(posedge _152) begin
        if (_150)
            cfg_buf_end <= _561;
        else
            cfg_buf_end <= _143;
    end
    assign _4576 = buf_ptr == cfg_buf_end;
    assign _4577 = ~ _4576;
    assign _4575 = _545 == _235;
    assign _4578 = _4575 & _4577;
    assign _4583 = _4578 & _4582;
    assign _4586 = _4583 & _4585;
    assign _4589 = _4586 & _4588;
    assign _144 = _4589;
    assign _4594 = _144 | _141;
    assign _4595 = _4594 | _3336;
    assign _4596 = _4595 | _4566;
    assign _4598 = _4596 | _4597;
    assign _4601 = _4598 ? _4600 : buf_ptr;
    assign _4591 = 7'b1101001;
    assign _4592 = _647 == _4591;
    assign _4590 = _641 & _645;
    assign _4593 = _4590 & _4592;
    assign _4603 = _4593 ? _4602 : _4601;
    assign _145 = _4603;
    always @(posedge _152) begin
        if (_150)
            buf_ptr <= _561;
        else
            buf_ptr <= _145;
    end
    assign _554 = buf_ptr == cfg_buf_end;
    assign _651 = _328[15:0];
    assign _4622 = _651[2:0];
    assign _4619 = 7'b1101000;
    assign _647 = host_cmd[6:0];
    assign _4620 = _647 == _4619;
    assign _323 = _154[2:2];
    always @(posedge _152) begin
        if (_150)
            host_mosi_s1 <= gnd;
        else
            host_mosi_s1 <= _323;
    end
    always @(posedge _152) begin
        if (_150)
            host_mosi_s2 <= gnd;
        else
            host_mosi_s2 <= host_mosi_s1;
    end
    assign _321 = 23'b00000000000000000000000;
    assign _4604 = _328[22:0];
    assign _4605 = _314 ? _4604 : host_shift_in;
    assign _4606 = host_cs_n_s2 ? host_shift_in : _4605;
    assign _146 = _4606;
    always @(posedge _152) begin
        if (_150)
            host_shift_in <= _321;
        else
            host_shift_in <= _146;
    end
    assign _328 = { host_shift_in,
                    host_mosi_s2 };
    assign _329 = _328[7:0];
    assign _319 = host_bit_count == _1094;
    assign _4607 = _319 ? _329 : host_cmd;
    assign _4608 = _314 ? _4607 : host_cmd;
    assign _4609 = host_cs_n_s2 ? host_cmd : _4608;
    assign _147 = _4609;
    always @(posedge _152) begin
        if (_150)
            host_cmd <= _596;
        else
            host_cmd <= _147;
    end
    assign _645 = host_cmd[7:7];
    assign _639 = 5'b10111;
    assign _4613 = host_bit_count + _1206;
    assign _4610 = 5'b11000;
    assign _4611 = host_bit_count < _4610;
    assign _4614 = _4611 ? _4613 : host_bit_count;
    assign _4615 = _314 ? _4614 : host_bit_count;
    assign _4617 = host_cs_n_s2 ? _1284 : _4615;
    assign _148 = _4617;
    always @(posedge _152) begin
        if (_150)
            host_bit_count <= _1284;
        else
            host_bit_count <= _148;
    end
    assign _640 = host_bit_count == _639;
    assign _286 = _154[1:1];
    always @(posedge _152) begin
        if (_150)
            host_cs_n_s1 <= vdd;
        else
            host_cs_n_s1 <= _286;
    end
    always @(posedge _152) begin
        if (_150)
            host_cs_n_s2 <= vdd;
        else
            host_cs_n_s2 <= host_cs_n_s1;
    end
    assign _313 = ~ host_cs_n_s2;
    always @(posedge _152) begin
        if (_150)
            host_sck_prev <= _626;
        else
            host_sck_prev <= host_sck_s2;
    end
    assign _311 = ~ host_sck_prev;
    assign vdd = 1'b1;
    assign gnd = 1'b0;
    assign _150 = clear;
    assign _152 = clock;
    assign _154 = ui_in;
    assign _291 = _154[0:0];
    always @(posedge _152) begin
        if (_150)
            host_sck_s1 <= gnd;
        else
            host_sck_s1 <= _291;
    end
    always @(posedge _152) begin
        if (_150)
            host_sck_s2 <= gnd;
        else
            host_sck_s2 <= host_sck_s1;
    end
    assign _312 = host_sck_s2 & _311;
    assign _314 = _312 & _313;
    assign _641 = _314 & _640;
    assign _4618 = _641 & _645;
    assign _4621 = _4618 & _4620;
    assign _4623 = _4621 ? _4622 : cfg_buf_ctrl;
    assign _155 = _4623;
    always @(posedge _152) begin
        if (_150)
            cfg_buf_ctrl <= _482;
        else
            cfg_buf_ctrl <= _155;
    end
    assign _545 = cfg_buf_ctrl[1:0];
    assign _547 = _545 == _912;
    assign _555 = _547 & _554;
    assign _4637 = { _555,
                     _4625,
                     _4628,
                     _4629,
                     _4631,
                     _4634,
                     _4635,
                     _4636 };
    assign uo_out = _4637;
    assign uio_out = _285;
    assign uio_oe = _244;

endmodule
