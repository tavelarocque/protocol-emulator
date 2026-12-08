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

    wire _236;
    wire _237;
    wire [1:0] _234;
    wire [1:0] _233;
    wire _235;
    wire _238;
    wire [1:0] _231;
    wire [1:0] _230;
    wire _232;
    wire _239;
    wire _226;
    wire _227;
    wire [1:0] _223;
    wire _225;
    wire _228;
    wire [1:0] _220;
    wire _222;
    wire _229;
    wire _216;
    wire _217;
    wire [1:0] _213;
    wire _215;
    wire _218;
    wire [1:0] _210;
    wire _212;
    wire _219;
    wire _206;
    wire _207;
    wire [1:0] _203;
    wire _205;
    wire _208;
    wire [1:0] _200;
    wire _202;
    wire _209;
    wire _196;
    wire _197;
    wire [1:0] _193;
    wire _195;
    wire _198;
    wire [1:0] _190;
    wire _192;
    wire _199;
    wire _186;
    wire _187;
    wire [1:0] _183;
    wire _185;
    wire _188;
    wire [1:0] _180;
    wire _182;
    wire _189;
    wire _176;
    wire _177;
    wire [1:0] _173;
    wire _175;
    wire _178;
    wire [1:0] _170;
    wire _172;
    wire _179;
    wire _166;
    wire _167;
    wire [1:0] _160;
    wire _162;
    wire _168;
    wire [1:0] _157;
    wire _159;
    wire _169;
    wire [7:0] _240;
    wire _279;
    wire [1:0] _276;
    wire _278;
    wire _280;
    wire _274;
    wire [1:0] _271;
    wire _273;
    wire _275;
    wire _269;
    wire [1:0] _266;
    wire _268;
    wire _270;
    wire _264;
    wire [1:0] _261;
    wire _263;
    wire _265;
    wire _259;
    wire [1:0] _256;
    wire _258;
    wire _260;
    wire _254;
    wire [1:0] _251;
    wire _253;
    wire _255;
    wire _249;
    wire [1:0] _246;
    wire _248;
    wire _250;
    wire _244;
    wire [1:0] _241;
    wire _243;
    wire _245;
    wire [7:0] _281;
    wire [15:0] _312;
    wire _606;
    wire [14:0] _605;
    wire [15:0] _607;
    wire [1:0] _588;
    wire [13:0] _581;
    wire [15:0] _589;
    wire [7:0] _576;
    wire [15:0] _580;
    wire [15:0] _575;
    wire [6:0] _567;
    wire [15:0] _571;
    wire [5:0] _562;
    wire [15:0] _566;
    wire [15:0] _561;
    wire [12:0] _552;
    wire [15:0] _556;
    wire [9:0] _532;
    wire [15:0] _536;
    wire [15:0] _528;
    wire _516;
    wire [15:0] _520;
    wire [2:0] _473;
    wire _474;
    wire _475;
    wire [15:0] _512;
    wire [15:0] _469;
    wire [10:0] _460;
    wire [15:0] _464;
    wire [15:0] _459;
    wire [15:0] _454;
    wire [15:0] _449;
    wire [15:0] _444;
    wire [15:0] _439;
    wire [15:0] _434;
    wire [15:0] _429;
    wire [15:0] _421;
    wire _409;
    wire [15:0] _413;
    wire _367;
    wire _368;
    wire [15:0] _405;
    wire [15:0] _362;
    wire [15:0] _357;
    wire [15:0] _352;
    wire [15:0] _347;
    wire [15:0] _342;
    wire [15:0] _337;
    wire [15:0] _332;
    reg [15:0] _602;
    wire [15:0] _603;
    wire [15:0] _604;
    wire [4:0] _303;
    wire _304;
    wire _305;
    wire _298;
    wire _293;
    wire _297;
    wire _299;
    wire _306;
    wire [15:0] _608;
    wire [15:0] _609;
    wire [15:0] _3;
    reg [15:0] host_miso_shift;
    wire _4557;
    wire _4556;
    wire _4554;
    wire _4555;
    wire [2:0] _4551;
    wire _4552;
    wire _4550;
    wire _4548;
    wire _4549;
    wire [1:0] _4542;
    wire [2:0] _4543;
    wire _2712;
    wire _2707;
    wire _2701;
    wire _2702;
    wire _2700;
    wire _2703;
    wire _2704;
    wire [6:0] _2696;
    wire _2697;
    wire _2695;
    wire _2698;
    wire _2705;
    wire _2708;
    wire _4537;
    wire [2:0] _4513;
    wire _377;
    wire _4507;
    wire _4505;
    wire _4503;
    wire _4501;
    wire [3:0] _655;
    wire [3:0] _4471;
    wire [3:0] _4472;
    wire [1:0] _4466;
    wire [3:0] _4467;
    wire [3:0] _4463;
    wire [3:0] _4462;
    wire _4461;
    wire [3:0] _4464;
    wire _4460;
    wire [3:0] _4468;
    wire [3:0] _4469;
    wire _864;
    wire _376;
    wire _829;
    wire _828;
    wire _830;
    wire _831;
    wire _820;
    wire _822;
    wire _825;
    wire _817;
    wire _804;
    wire [2:0] _659;
    wire [15:0] _4454;
    wire [5:0] _4444;
    wire [7:0] _623;
    wire [6:0] _619;
    wire _620;
    wire _617;
    wire _621;
    wire [7:0] _624;
    wire [7:0] _4;
    reg [7:0] cfg_t0_start;
    wire [1:0] _882;
    wire [1:0] _876;
    wire [1:0] _874;
    wire _875;
    wire [1:0] _877;
    wire _872;
    wire [1:0] _878;
    wire [1:0] _879;
    wire [1:0] _880;
    wire [1:0] _881;
    wire [1:0] _883;
    wire [1:0] _5;
    wire [1:0] _6;
    reg [1:0] t0_page;
    wire [7:0] _4445;
    wire [7:0] _888;
    wire [6:0] _885;
    wire _886;
    wire _884;
    wire _887;
    wire [7:0] _889;
    wire [7:0] _7;
    reg [7:0] cfg_t0_timeout_vector;
    wire _4443;
    wire [7:0] _4446;
    wire [7:0] _4440;
    wire [7:0] _4441;
    wire [15:0] _897;
    wire [15:0] _898;
    wire [15:0] _899;
    wire [15:0] _900;
    wire [15:0] _901;
    wire [15:0] _903;
    wire [15:0] _8;
    wire [15:0] _9;
    reg [15:0] t0_wait_count;
    wire [6:0] _905;
    wire _906;
    wire _904;
    wire _907;
    wire [15:0] _908;
    wire [15:0] _10;
    reg [15:0] cfg_t0_timeout;
    wire _895;
    wire _892;
    wire _891;
    wire _893;
    wire _894;
    wire _896;
    wire _910;
    wire _912;
    wire _913;
    wire _914;
    wire _916;
    wire _11;
    wire _12;
    reg t0_waiting;
    wire [15:0] _813;
    wire _815;
    wire _806;
    wire _816;
    wire _802;
    wire _800;
    wire _799;
    wire _798;
    wire _797;
    wire _796;
    wire _795;
    wire _794;
    wire _793;
    wire [2:0] _661;
    reg _801;
    wire _803;
    wire _4436;
    wire _4435;
    wire _4437;
    wire _4438;
    wire _4431;
    wire _4430;
    wire _4428;
    wire _4429;
    wire _4425;
    wire _4426;
    wire _4427;
    wire [15:0] _4410;
    wire [2:0] _4407;
    wire _4408;
    wire [15:0] _4411;
    wire _4404;
    wire [15:0] _4405;
    wire _4399;
    wire [15:0] _4400;
    wire [15:0] _4401;
    wire _4395;
    wire [15:0] _4396;
    wire [15:0] _4355;
    wire [15:0] _4354;
    wire [15:0] _4353;
    wire [15:0] _4352;
    wire [3:0] _4348;
    wire [11:0] _4347;
    wire [15:0] _4349;
    wire [1:0] _4345;
    reg [15:0] _4346;
    wire _4344;
    wire [15:0] _4350;
    wire [15:0] _4351;
    wire [15:0] _4378;
    wire _4376;
    wire [15:0] _4379;
    wire [1:0] _4369;
    wire _4371;
    wire [15:0] _4372;
    wire _1557;
    wire [1:0] _1558;
    wire [3:0] _1559;
    wire [7:0] _1560;
    wire [15:0] _1561;
    wire [31:0] _1562;
    wire [31:0] _972;
    wire [6:0] _918;
    wire _919;
    wire _917;
    wire _920;
    wire [15:0] _921;
    wire [15:0] _13;
    reg [15:0] cfg_t0_crc_init_lo;
    wire [6:0] _923;
    wire _924;
    wire _922;
    wire _925;
    wire [15:0] _926;
    wire [15:0] _14;
    reg [15:0] cfg_t0_crc_init_hi;
    wire [31:0] _1203;
    wire [15:0] _1200;
    wire [31:0] _1201;
    wire [31:0] _1202;
    wire [31:0] _1204;
    wire [31:0] _1205;
    wire _1198;
    wire [31:0] _1206;
    wire _1186;
    wire _1185;
    wire _1184;
    wire _1183;
    wire _1182;
    wire _1181;
    wire _1180;
    wire _1179;
    wire _1178;
    wire _1177;
    wire _1176;
    wire _1175;
    wire _1174;
    wire _1173;
    wire _1172;
    wire _1171;
    wire [4:0] _1168;
    wire [4:0] _1169;
    wire [3:0] _1170;
    reg _1187;
    wire [15:0] _1165;
    wire [15:0] _1166;
    wire _1167;
    wire _981;
    wire _1188;
    wire _978;
    wire _1189;
    wire [1:0] _1190;
    wire [3:0] _1191;
    wire [7:0] _1192;
    wire [15:0] _1193;
    wire [31:0] _1194;
    wire [6:0] _928;
    wire _929;
    wire _927;
    wire _930;
    wire [15:0] _931;
    wire [15:0] _15;
    reg [15:0] cfg_t0_crc_poly_lo;
    wire [6:0] _933;
    wire _934;
    wire _932;
    wire _935;
    wire [15:0] _936;
    wire [15:0] _16;
    reg [15:0] cfg_t0_crc_poly_hi;
    wire [31:0] _977;
    wire [31:0] _1195;
    wire [30:0] _975;
    wire [31:0] _976;
    wire [31:0] _1196;
    wire _968;
    wire [2:0] _965;
    wire _966;
    wire _964;
    wire _969;
    wire [2:0] _951;
    wire _952;
    wire _953;
    wire _950;
    wire _955;
    wire _956;
    wire _941;
    wire _957;
    wire _958;
    wire _959;
    wire _960;
    wire _962;
    wire _17;
    wire _18;
    reg t0_crc_run;
    wire _963;
    wire _970;
    wire [31:0] _1197;
    wire [31:0] _1207;
    wire [31:0] _1208;
    wire [31:0] _1209;
    wire [31:0] _1210;
    wire [31:0] _19;
    wire [31:0] _20;
    reg [31:0] t0_crc;
    wire [31:0] _1563;
    wire [15:0] _1564;
    wire _788;
    wire _787;
    wire _786;
    wire [1:0] _785;
    reg _789;
    wire [2:0] _782;
    wire _783;
    wire _784;
    wire _790;
    wire [2:0] _778;
    wire _780;
    wire _781;
    wire _791;
    wire _774;
    wire _773;
    wire _772;
    wire [1:0] _771;
    reg _775;
    wire _769;
    wire _770;
    wire _776;
    wire [2:0] _764;
    wire _766;
    wire _767;
    wire _777;
    wire _760;
    wire _759;
    wire _758;
    wire [1:0] _757;
    reg _761;
    wire _755;
    wire _756;
    wire _762;
    wire [2:0] _750;
    wire _752;
    wire _753;
    wire _763;
    wire _746;
    wire _745;
    wire _744;
    wire [1:0] _743;
    reg _747;
    wire _741;
    wire _742;
    wire _748;
    wire [2:0] _736;
    wire _738;
    wire _739;
    wire _749;
    wire _732;
    wire _731;
    wire _730;
    wire [1:0] _729;
    reg _733;
    wire _727;
    wire _728;
    wire _734;
    wire [2:0] _722;
    wire _724;
    wire _725;
    wire _735;
    wire _718;
    wire _717;
    wire _716;
    wire [1:0] _715;
    reg _719;
    wire _713;
    wire _714;
    wire _720;
    wire [2:0] _709;
    wire [2:0] _708;
    wire _710;
    wire _711;
    wire _721;
    wire _704;
    wire _703;
    wire _702;
    wire [1:0] _701;
    reg _705;
    wire _699;
    wire _700;
    wire _706;
    wire [2:0] _694;
    wire _696;
    wire _697;
    wire _707;
    wire _1375;
    wire _1368;
    wire _1369;
    wire _1376;
    wire _1377;
    wire _21;
    reg smp_data;
    wire _1464;
    wire _1362;
    wire _1363;
    wire _1364;
    wire _1361;
    wire _1365;
    wire _1401;
    wire _1397;
    wire _1398;
    wire [7:0] _1382;
    wire [6:0] _1379;
    wire _1380;
    wire _1378;
    wire _1381;
    wire [7:0] _1383;
    wire [7:0] _22;
    reg [7:0] cfg_smp_sync;
    wire [7:0] _1393;
    wire [6:0] _1389;
    wire [7:0] _1390;
    wire [7:0] _1387;
    wire [7:0] _1388;
    wire _1338;
    wire _1331;
    wire _1304;
    wire _1305;
    wire _1306;
    wire _1332;
    wire _1339;
    wire _1340;
    wire _1341;
    wire [7:0] _1391;
    wire [7:0] _1392;
    wire [7:0] _1394;
    wire [7:0] _1395;
    wire [7:0] _23;
    reg [7:0] smp_history;
    wire [6:0] _1355;
    wire [7:0] _1356;
    wire _1357;
    wire _1358;
    wire _1359;
    wire _1360;
    wire _1399;
    wire _1400;
    wire _1402;
    wire _1403;
    wire _24;
    reg smp_synced;
    wire _1366;
    wire _1348;
    wire [3:0] _1421;
    wire [3:0] _1416;
    wire [3:0] _1330;
    wire _1413;
    wire _1414;
    wire [3:0] _1417;
    wire _1336;
    wire _1337;
    wire [3:0] _1418;
    wire [3:0] _1325;
    wire [3:0] _1321;
    wire _1322;
    wire _1323;
    wire [3:0] _1326;
    wire _1407;
    wire _1333;
    wire _1334;
    wire _1335;
    wire _1405;
    wire _1406;
    wire _1408;
    wire _1409;
    wire _25;
    reg smp_slevel;
    wire _1313;
    wire _1314;
    wire _1318;
    wire _1319;
    wire [3:0] _1327;
    wire [3:0] _1328;
    wire [3:0] _1329;
    wire _1300;
    wire _1301;
    wire [3:0] _1419;
    wire [3:0] _1420;
    wire [3:0] _1422;
    wire [3:0] _1423;
    wire [3:0] _26;
    reg [3:0] smp_run;
    wire _1346;
    wire [2:0] _1302;
    wire _1343;
    wire _1344;
    wire _1345;
    wire _1347;
    wire _1349;
    wire _1350;
    wire [4:0] _1299;
    wire _1308;
    wire _1276;
    wire [4:0] _1246;
    wire [4:0] _1446;
    wire [4:0] _1295;
    wire [4:0] _1296;
    wire [4:0] _1248;
    wire [4:0] _1267;
    wire [4:0] _1268;
    wire _1262;
    wire _1263;
    wire _1436;
    wire [2:0] _1284;
    wire [2:0] _1432;
    wire [2:0] _1428;
    wire _1425;
    wire _1426;
    wire [2:0] _1429;
    wire [2:0] _1431;
    wire [2:0] _1433;
    wire [2:0] _1434;
    wire [2:0] _27;
    reg [2:0] smp_missed;
    wire _1258;
    wire _1281;
    wire _1282;
    wire [2:0] _1285;
    wire [2:0] _1287;
    wire _1288;
    wire [2:0] _1256;
    wire _1280;
    wire _1289;
    wire _1278;
    wire _1290;
    wire _1274;
    wire _1275;
    wire _1291;
    wire _1292;
    wire _1437;
    wire _1438;
    wire _28;
    reg smp_carrier;
    wire [14:0] _573;
    wire [14:0] _1443;
    wire [6:0] _1440;
    wire _1441;
    wire _1439;
    wire _1442;
    wire [14:0] _1444;
    wire [14:0] _29;
    reg [14:0] cfg_smp_time;
    wire [4:0] _1252;
    wire _1253;
    wire _1254;
    wire _1255;
    wire _1264;
    wire _1265;
    wire [4:0] _1270;
    wire _1271;
    wire _1272;
    wire _1240;
    wire _1273;
    wire _1293;
    wire [4:0] _1298;
    wire [4:0] _1447;
    wire [4:0] _1448;
    wire [4:0] _30;
    reg [4:0] smp_phase;
    wire _1249;
    wire _1250;
    wire [9:0] _1451;
    wire [9:0] _1452;
    wire _1453;
    wire _1454;
    wire [9:0] _1456;
    wire [9:0] _1457;
    wire [9:0] _1458;
    wire [9:0] _31;
    reg [9:0] smp_pre;
    wire _1374;
    wire _1460;
    wire _1223;
    wire _1222;
    wire _1221;
    wire _1220;
    wire _1219;
    wire _1218;
    wire _1217;
    wire _1216;
    reg _1224;
    reg smp_fall;
    reg smp_mid;
    wire _1461;
    wire _1462;
    wire _32;
    reg smp_last;
    wire _1238;
    wire _1237;
    wire _1236;
    wire _1235;
    wire _1234;
    wire _1233;
    wire _1232;
    wire _1231;
    reg _1239;
    wire _1244;
    wire _1251;
    wire _1277;
    wire _1309;
    wire _1351;
    wire _1367;
    wire _1463;
    wire [9:0] _1212;
    wire _1214;
    wire _1215;
    wire _1465;
    wire _1466;
    wire _33;
    reg smp_strobe;
    wire _684;
    wire [7:0] _164;
    wire _4299;
    wire _4298;
    wire _4297;
    wire _4296;
    wire _4295;
    wire _4294;
    wire _4293;
    wire _4292;
    reg _4300;
    wire _4291;
    wire [3:0] _4289;
    wire [2:0] _4286;
    wire [3:0] _4287;
    wire _4290;
    wire _4301;
    wire _4282;
    wire _4281;
    wire _4280;
    wire _4279;
    wire _4278;
    wire _4277;
    wire _4276;
    wire _4275;
    reg _4283;
    wire _4274;
    wire [3:0] _4272;
    wire [2:0] _4269;
    wire [3:0] _4270;
    wire _4273;
    wire _4284;
    wire _4265;
    wire _4264;
    wire _4263;
    wire _4262;
    wire _4261;
    wire _4260;
    wire _4259;
    wire _4258;
    reg _4266;
    wire _4257;
    wire [3:0] _4255;
    wire [2:0] _4252;
    wire [3:0] _4253;
    wire _4256;
    wire _4267;
    wire _4248;
    wire _4247;
    wire _4246;
    wire _4245;
    wire _4244;
    wire _4243;
    wire _4242;
    wire _4241;
    reg _4249;
    wire _4240;
    wire [3:0] _4238;
    wire [2:0] _4235;
    wire [3:0] _4236;
    wire _4239;
    wire _4250;
    wire _4231;
    wire _4230;
    wire _4229;
    wire _4228;
    wire _4227;
    wire _4226;
    wire _4225;
    wire _4224;
    reg _4232;
    wire _4223;
    wire [3:0] _4221;
    wire [2:0] _4218;
    wire [3:0] _4219;
    wire _4222;
    wire _4233;
    wire _4214;
    wire _4213;
    wire _4212;
    wire _4211;
    wire _4210;
    wire _4209;
    wire _4208;
    wire _4207;
    reg _4215;
    wire _4206;
    wire [3:0] _4204;
    wire [2:0] _4201;
    wire [3:0] _4202;
    wire _4205;
    wire _4216;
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
    wire [3:0] _4187;
    wire [2:0] _4184;
    wire [3:0] _4185;
    wire _4188;
    wire _4199;
    wire _4180;
    wire _4179;
    wire _4178;
    wire _4177;
    wire _4176;
    wire _4175;
    wire _4174;
    wire [1:0] _4167;
    wire [3:0] _4168;
    wire [2:0] _4163;
    wire [3:0] _4164;
    wire _4161;
    wire [3:0] _4165;
    wire _4160;
    wire [3:0] _4169;
    wire [2:0] _4157;
    wire [2:0] _4158;
    wire _4159;
    wire [3:0] _4171;
    wire [7:0] _4172;
    wire _4173;
    reg _4181;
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
    wire _4125;
    wire [2:0] _4122;
    wire [4:0] _4123;
    wire _4124;
    wire _4135;
    wire _4117;
    wire _4116;
    wire _4115;
    wire _4114;
    wire _4113;
    wire _4112;
    wire _4111;
    wire _4110;
    reg _4118;
    wire _4109;
    wire [2:0] _4106;
    wire [4:0] _4107;
    wire _4108;
    wire _4119;
    wire _4101;
    wire _4100;
    wire _4099;
    wire _4098;
    wire _4097;
    wire _4096;
    wire _4095;
    wire _4094;
    reg _4102;
    wire _4093;
    wire [2:0] _4090;
    wire [4:0] _4091;
    wire _4092;
    wire _4103;
    wire _4085;
    wire _4084;
    wire _4083;
    wire _4082;
    wire _4081;
    wire _4080;
    wire _4079;
    wire _4078;
    reg _4086;
    wire _4077;
    wire [2:0] _4074;
    wire [4:0] _4075;
    wire _4076;
    wire _4087;
    wire _4069;
    wire _4068;
    wire _4067;
    wire _4066;
    wire _4065;
    wire _4064;
    wire _4063;
    wire _4062;
    reg _4070;
    wire _4061;
    wire [2:0] _4058;
    wire [4:0] _4059;
    wire _4060;
    wire _4071;
    wire _4053;
    wire _4052;
    wire _4051;
    wire _4050;
    wire _4049;
    wire _4048;
    wire _4047;
    wire _4046;
    reg _4054;
    wire _4045;
    wire [2:0] _4042;
    wire [4:0] _4043;
    wire _4044;
    wire _4055;
    wire _4037;
    wire _4036;
    wire _4035;
    wire _4034;
    wire _4033;
    wire _4032;
    wire _4031;
    wire _4030;
    reg _4038;
    wire _4029;
    wire [2:0] _4026;
    wire [4:0] _4027;
    wire _4028;
    wire _4039;
    wire [7:0] _4152;
    wire _4019;
    wire _4018;
    wire _4017;
    wire _4016;
    wire _4015;
    wire _4014;
    wire _4013;
    wire _4012;
    reg _4020;
    wire _4011;
    wire [2:0] _4008;
    wire [3:0] _4009;
    wire _4010;
    wire _4021;
    wire _4004;
    wire _4003;
    wire _4002;
    wire _4001;
    wire _4000;
    wire _3999;
    wire _3998;
    wire _3997;
    reg _4005;
    wire _3996;
    wire [2:0] _3993;
    wire [3:0] _3994;
    wire _3995;
    wire _4006;
    wire _3989;
    wire _3988;
    wire _3987;
    wire _3986;
    wire _3985;
    wire _3984;
    wire _3983;
    wire _3982;
    reg _3990;
    wire _3981;
    wire [2:0] _3978;
    wire [3:0] _3979;
    wire _3980;
    wire _3991;
    wire _3974;
    wire _3973;
    wire _3972;
    wire _3971;
    wire _3970;
    wire _3969;
    wire _3968;
    wire _3967;
    reg _3975;
    wire _3966;
    wire [2:0] _3963;
    wire [3:0] _3964;
    wire _3965;
    wire _3976;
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
    wire [3:0] _3949;
    wire _3950;
    wire _3961;
    wire _3944;
    wire _3943;
    wire _3942;
    wire _3941;
    wire _3940;
    wire _3939;
    wire _3938;
    wire _3937;
    reg _3945;
    wire _3936;
    wire [2:0] _3933;
    wire [3:0] _3934;
    wire _3935;
    wire _3946;
    wire _3929;
    wire _3928;
    wire _3927;
    wire _3926;
    wire _3925;
    wire _3924;
    wire _3923;
    wire _3922;
    reg _3930;
    wire _3921;
    wire [2:0] _3918;
    wire [3:0] _3919;
    wire _3920;
    wire _3931;
    wire _3914;
    wire _3913;
    wire _3912;
    wire _3911;
    wire _3910;
    wire _3909;
    wire _3908;
    wire _3907;
    reg _3915;
    wire _3906;
    wire [3:0] _3904;
    wire [7:0] _447;
    wire [7:0] _1471;
    wire [6:0] _1468;
    wire _1469;
    wire _1467;
    wire _1470;
    wire [7:0] _1472;
    wire [7:0] _34;
    reg [7:0] cfg_t1_out_cfg;
    wire [2:0] _3901;
    wire [2:0] _3902;
    wire [3:0] _3903;
    wire _3905;
    wire _3916;
    wire [7:0] _4022;
    wire _3895;
    wire _3894;
    wire _3893;
    wire _3892;
    wire _3891;
    wire _3890;
    wire _3889;
    wire _3888;
    reg _3896;
    wire _3887;
    wire [2:0] _3884;
    wire [3:0] _3885;
    wire _3886;
    wire _3897;
    wire _3880;
    wire _3879;
    wire _3878;
    wire _3877;
    wire _3876;
    wire _3875;
    wire _3874;
    wire _3873;
    reg _3881;
    wire _3872;
    wire [2:0] _3869;
    wire [3:0] _3870;
    wire _3871;
    wire _3882;
    wire _3865;
    wire _3864;
    wire _3863;
    wire _3862;
    wire _3861;
    wire _3860;
    wire _3859;
    wire _3858;
    reg _3866;
    wire _3857;
    wire [2:0] _3854;
    wire [3:0] _3855;
    wire _3856;
    wire _3867;
    wire _3850;
    wire _3849;
    wire _3848;
    wire _3847;
    wire _3846;
    wire _3845;
    wire _3844;
    wire _3843;
    reg _3851;
    wire _3842;
    wire [2:0] _3839;
    wire [3:0] _3840;
    wire _3841;
    wire _3852;
    wire _3835;
    wire _3834;
    wire _3833;
    wire _3832;
    wire _3831;
    wire _3830;
    wire _3829;
    wire _3828;
    reg _3836;
    wire _3827;
    wire [2:0] _3824;
    wire [3:0] _3825;
    wire _3826;
    wire _3837;
    wire _3820;
    wire _3819;
    wire _3818;
    wire _3817;
    wire _3816;
    wire _3815;
    wire _3814;
    wire _3813;
    reg _3821;
    wire _3812;
    wire [2:0] _3809;
    wire [3:0] _3810;
    wire _3811;
    wire _3822;
    wire _3805;
    wire _3804;
    wire _3803;
    wire _3802;
    wire _3801;
    wire _3800;
    wire _3799;
    wire _3798;
    reg _3806;
    wire _3797;
    wire [2:0] _3794;
    wire [3:0] _3795;
    wire _3796;
    wire _3807;
    wire _3790;
    wire _3789;
    wire _3788;
    wire _3787;
    wire _3786;
    wire _3785;
    wire _3784;
    wire _3783;
    reg _3791;
    wire _3782;
    wire [3:0] _3780;
    wire [7:0] _1477;
    wire [6:0] _1474;
    wire _1475;
    wire _1473;
    wire _1476;
    wire [7:0] _1478;
    wire [7:0] _35;
    reg [7:0] cfg_t1_set_cfg;
    wire [2:0] _3777;
    wire [2:0] _3778;
    wire [3:0] _3779;
    wire _3781;
    wire _3792;
    wire [7:0] _3898;
    wire _2224;
    wire _2223;
    wire _2222;
    wire _2221;
    wire _2220;
    wire _2219;
    wire _2218;
    wire _2217;
    reg _2225;
    wire _2216;
    wire [3:0] _2214;
    wire [2:0] _2211;
    wire [3:0] _2212;
    wire _2215;
    wire _2226;
    wire _2207;
    wire _2206;
    wire _2205;
    wire _2204;
    wire _2203;
    wire _2202;
    wire _2201;
    wire _2200;
    reg _2208;
    wire _2199;
    wire [3:0] _2197;
    wire [2:0] _2194;
    wire [3:0] _2195;
    wire _2198;
    wire _2209;
    wire _2190;
    wire _2189;
    wire _2188;
    wire _2187;
    wire _2186;
    wire _2185;
    wire _2184;
    wire _2183;
    reg _2191;
    wire _2182;
    wire [3:0] _2180;
    wire [2:0] _2177;
    wire [3:0] _2178;
    wire _2181;
    wire _2192;
    wire _2173;
    wire _2172;
    wire _2171;
    wire _2170;
    wire _2169;
    wire _2168;
    wire _2167;
    wire _2166;
    reg _2174;
    wire _2165;
    wire [3:0] _2163;
    wire [2:0] _2160;
    wire [3:0] _2161;
    wire _2164;
    wire _2175;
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
    wire [3:0] _2146;
    wire [2:0] _2143;
    wire [3:0] _2144;
    wire _2147;
    wire _2158;
    wire _2139;
    wire _2138;
    wire _2137;
    wire _2136;
    wire _2135;
    wire _2134;
    wire _2133;
    wire _2132;
    reg _2140;
    wire _2131;
    wire [3:0] _2129;
    wire [2:0] _2126;
    wire [3:0] _2127;
    wire _2130;
    wire _2141;
    wire _2122;
    wire _2121;
    wire _2120;
    wire _2119;
    wire _2118;
    wire _2117;
    wire _2116;
    wire _2115;
    reg _2123;
    wire _2114;
    wire [3:0] _2112;
    wire [2:0] _2109;
    wire [3:0] _2110;
    wire _2113;
    wire _2124;
    wire _2105;
    wire _2104;
    wire _2103;
    wire _2102;
    wire _2101;
    wire _2100;
    wire _2099;
    wire [1:0] _2092;
    wire [3:0] _2093;
    wire [2:0] _2088;
    wire [3:0] _2089;
    wire [3:0] _2086;
    wire _2085;
    wire [3:0] _2090;
    wire _2084;
    wire [3:0] _2094;
    wire [2:0] _2081;
    wire [2:0] _2082;
    wire _2083;
    wire [3:0] _2096;
    wire [7:0] _2097;
    wire _2098;
    reg _2106;
    wire _2073;
    wire _2072;
    wire _2071;
    wire _2070;
    wire _2069;
    wire _2068;
    wire _2067;
    wire _2066;
    reg _2074;
    wire _2065;
    wire [2:0] _2062;
    wire [4:0] _2063;
    wire _2064;
    wire _2075;
    wire _2057;
    wire _2056;
    wire _2055;
    wire _2054;
    wire _2053;
    wire _2052;
    wire _2051;
    wire _2050;
    reg _2058;
    wire _2049;
    wire [2:0] _2046;
    wire [4:0] _2047;
    wire _2048;
    wire _2059;
    wire _2041;
    wire _2040;
    wire _2039;
    wire _2038;
    wire _2037;
    wire _2036;
    wire _2035;
    wire _2034;
    reg _2042;
    wire _2033;
    wire [2:0] _2030;
    wire [4:0] _2031;
    wire _2032;
    wire _2043;
    wire _2025;
    wire _2024;
    wire _2023;
    wire _2022;
    wire _2021;
    wire _2020;
    wire _2019;
    wire _2018;
    reg _2026;
    wire _2017;
    wire [2:0] _2014;
    wire [4:0] _2015;
    wire _2016;
    wire _2027;
    wire _2009;
    wire _2008;
    wire _2007;
    wire _2006;
    wire _2005;
    wire _2004;
    wire _2003;
    wire _2002;
    reg _2010;
    wire _2001;
    wire [2:0] _1998;
    wire [4:0] _1999;
    wire _2000;
    wire _2011;
    wire _1993;
    wire _1992;
    wire _1991;
    wire _1990;
    wire _1989;
    wire _1988;
    wire _1987;
    wire _1986;
    reg _1994;
    wire _1985;
    wire [2:0] _1982;
    wire [4:0] _1983;
    wire _1984;
    wire _1995;
    wire _1977;
    wire _1976;
    wire _1975;
    wire _1974;
    wire _1973;
    wire _1972;
    wire _1971;
    wire _1970;
    reg _1978;
    wire _1969;
    wire [2:0] _1966;
    wire [4:0] _1967;
    wire _1968;
    wire _1979;
    wire _1961;
    wire _1960;
    wire _1959;
    wire _1958;
    wire _1957;
    wire _1956;
    wire _1955;
    wire [15:0] _1038;
    wire [31:0] _1039;
    wire [23:0] _1034;
    wire [31:0] _1035;
    wire [27:0] _1030;
    wire [31:0] _1031;
    wire [29:0] _1026;
    wire [31:0] _1027;
    wire [30:0] _1022;
    wire [31:0] _1023;
    wire [31:0] _1020;
    wire _1018;
    wire [31:0] _1024;
    wire _1017;
    wire [31:0] _1028;
    wire _1016;
    wire [31:0] _1032;
    wire _1015;
    wire [31:0] _1036;
    wire [4:0] _1012;
    wire [4:0] _1013;
    wire _1014;
    wire [31:0] _1040;
    wire [15:0] _1041;
    wire [15:0] _1638;
    wire [31:0] _1640;
    wire [23:0] _1634;
    wire [31:0] _1636;
    wire [27:0] _1630;
    wire [31:0] _1632;
    wire [29:0] _1626;
    wire [31:0] _1628;
    wire [30:0] _1622;
    wire [31:0] _1624;
    wire [31:0] _1621;
    wire _1619;
    wire [31:0] _1625;
    wire _1618;
    wire [31:0] _1629;
    wire _1617;
    wire [31:0] _1633;
    wire _1616;
    wire [31:0] _1637;
    wire _1615;
    wire [31:0] _1641;
    wire [15:0] _1642;
    wire [15:0] _1611;
    wire [31:0] _1612;
    wire [23:0] _1607;
    wire [31:0] _1608;
    wire [27:0] _1603;
    wire [31:0] _1604;
    wire [29:0] _1599;
    wire [31:0] _1600;
    wire [30:0] _1595;
    wire [31:0] _1596;
    wire [31:0] _1593;
    wire _1591;
    wire [31:0] _1597;
    wire _1590;
    wire [31:0] _1601;
    wire _1589;
    wire [31:0] _1605;
    wire _1588;
    wire [31:0] _1609;
    wire _1587;
    wire [31:0] _1613;
    wire [15:0] _1614;
    wire [15:0] _1643;
    wire [15:0] _1644;
    wire [15:0] _1569;
    wire _1550;
    wire [15:0] _1566;
    wire [15:0] _1567;
    wire _1548;
    wire [15:0] _1568;
    wire _1547;
    wire [15:0] _1570;
    wire _1545;
    wire [15:0] _1645;
    wire _1539;
    wire _1540;
    reg [15:0] t0_tx_mem_3;
    wire _1533;
    wire _1534;
    reg [15:0] t0_tx_mem_2;
    wire _1527;
    wire _1528;
    reg [15:0] t0_tx_mem_1;
    wire [1:0] _1504;
    wire [1:0] _1505;
    wire [1:0] _36;
    reg [1:0] t0_tx_wr;
    wire _1521;
    wire _1522;
    wire [15:0] _1517;
    reg [15:0] t0_tx_mem_0;
    wire [1:0] _1512;
    wire [1:0] _1513;
    wire [1:0] _37;
    reg [1:0] t0_tx_rd;
    reg [15:0] _1542;
    wire [15:0] _1543;
    wire [15:0] _1646;
    wire [15:0] _1647;
    wire [15:0] _1648;
    wire [15:0] _1650;
    wire [15:0] _38;
    wire [15:0] _39;
    reg [15:0] t0_osr;
    wire [15:0] _1011;
    wire _979;
    wire [15:0] _1042;
    wire _1954;
    reg _1962;
    wire _1953;
    wire [2:0] _1950;
    wire [4:0] _1951;
    wire _1952;
    wire _1963;
    wire [7:0] _2076;
    wire _1943;
    wire _1942;
    wire _1941;
    wire _1940;
    wire _1939;
    wire _1938;
    wire _1937;
    wire _1936;
    reg _1944;
    wire _1935;
    wire [2:0] _1932;
    wire [3:0] _1933;
    wire _1934;
    wire _1945;
    wire _1928;
    wire _1927;
    wire _1926;
    wire _1925;
    wire _1924;
    wire _1923;
    wire _1922;
    wire _1921;
    reg _1929;
    wire _1920;
    wire [2:0] _1917;
    wire [3:0] _1918;
    wire _1919;
    wire _1930;
    wire _1913;
    wire _1912;
    wire _1911;
    wire _1910;
    wire _1909;
    wire _1908;
    wire _1907;
    wire _1906;
    reg _1914;
    wire _1905;
    wire [2:0] _1902;
    wire [3:0] _1903;
    wire _1904;
    wire _1915;
    wire _1898;
    wire _1897;
    wire _1896;
    wire _1895;
    wire _1894;
    wire _1893;
    wire _1892;
    wire _1891;
    reg _1899;
    wire _1890;
    wire [2:0] _1887;
    wire [3:0] _1888;
    wire _1889;
    wire _1900;
    wire _1883;
    wire _1882;
    wire _1881;
    wire _1880;
    wire _1879;
    wire _1878;
    wire _1877;
    wire _1876;
    reg _1884;
    wire _1875;
    wire [2:0] _1872;
    wire [3:0] _1873;
    wire _1874;
    wire _1885;
    wire _1868;
    wire _1867;
    wire _1866;
    wire _1865;
    wire _1864;
    wire _1863;
    wire _1862;
    wire _1861;
    reg _1869;
    wire _1860;
    wire [2:0] _1857;
    wire [3:0] _1858;
    wire _1859;
    wire _1870;
    wire _1853;
    wire _1852;
    wire _1851;
    wire _1850;
    wire _1849;
    wire _1848;
    wire _1847;
    wire _1846;
    reg _1854;
    wire _1845;
    wire [2:0] _1842;
    wire [3:0] _1843;
    wire _1844;
    wire _1855;
    wire _1838;
    wire _1837;
    wire _1836;
    wire _1835;
    wire _1834;
    wire _1833;
    wire _1832;
    wire _1831;
    reg _1839;
    wire _1830;
    wire [3:0] _1828;
    wire [7:0] _1655;
    wire [6:0] _1652;
    wire _1653;
    wire _1651;
    wire _1654;
    wire [7:0] _1656;
    wire [7:0] _40;
    reg [7:0] cfg_t0_out_cfg;
    wire [2:0] _1825;
    wire [2:0] _1826;
    wire [3:0] _1827;
    wire _1829;
    wire _1840;
    wire [7:0] _1946;
    wire _1819;
    wire _1818;
    wire _1817;
    wire _1816;
    wire _1815;
    wire _1814;
    wire _1813;
    wire _1812;
    reg _1820;
    wire _1811;
    wire [2:0] _1808;
    wire [3:0] _1809;
    wire _1810;
    wire _1821;
    wire _1804;
    wire _1803;
    wire _1802;
    wire _1801;
    wire _1800;
    wire _1799;
    wire _1798;
    wire _1797;
    reg _1805;
    wire _1796;
    wire [2:0] _1793;
    wire [3:0] _1794;
    wire _1795;
    wire _1806;
    wire _1789;
    wire _1788;
    wire _1787;
    wire _1786;
    wire _1785;
    wire _1784;
    wire _1783;
    wire _1782;
    reg _1790;
    wire _1781;
    wire [2:0] _1778;
    wire [3:0] _1779;
    wire _1780;
    wire _1791;
    wire _1774;
    wire _1773;
    wire _1772;
    wire _1771;
    wire _1770;
    wire _1769;
    wire _1768;
    wire _1767;
    reg _1775;
    wire _1766;
    wire [2:0] _1763;
    wire [3:0] _1764;
    wire _1765;
    wire _1776;
    wire _1759;
    wire _1758;
    wire _1757;
    wire _1756;
    wire _1755;
    wire _1754;
    wire _1753;
    wire _1752;
    reg _1760;
    wire _1751;
    wire [2:0] _1748;
    wire [3:0] _1749;
    wire _1750;
    wire _1761;
    wire _1744;
    wire _1743;
    wire _1742;
    wire _1741;
    wire _1740;
    wire _1739;
    wire _1738;
    wire _1737;
    reg _1745;
    wire _1736;
    wire [2:0] _1733;
    wire [3:0] _1734;
    wire _1735;
    wire _1746;
    wire _1729;
    wire _1728;
    wire _1727;
    wire _1726;
    wire _1725;
    wire _1724;
    wire _1723;
    wire _1722;
    reg _1730;
    wire _1721;
    wire [2:0] _1718;
    wire [3:0] _1719;
    wire _1720;
    wire _1731;
    wire _1714;
    wire _1713;
    wire _1712;
    wire _1711;
    wire _1710;
    wire _1709;
    wire _1708;
    wire _1707;
    reg _1715;
    wire _1703;
    wire [3:0] _1701;
    wire [7:0] _1661;
    wire [6:0] _1658;
    wire _1659;
    wire _1657;
    wire _1660;
    wire [7:0] _1662;
    wire [7:0] _41;
    reg [7:0] cfg_t0_set_cfg;
    wire [2:0] _1698;
    wire [2:0] _1699;
    wire [3:0] _1700;
    wire _1702;
    wire _1716;
    wire [7:0] _1822;
    wire _1695;
    wire _1692;
    wire _1693;
    wire _1696;
    wire [7:0] _1823;
    wire _1688;
    wire _1689;
    wire _1685;
    wire _1686;
    wire _1690;
    wire [7:0] _1947;
    wire [1:0] _1680;
    wire _1682;
    wire _1678;
    wire _1679;
    wire _1683;
    wire [7:0] _2077;
    wire _2078;
    wire [1:0] _1674;
    wire [3:0] _1675;
    wire [5:0] _1667;
    wire [6:0] _1664;
    wire _1665;
    wire _1663;
    wire _1666;
    wire [5:0] _1668;
    wire [5:0] _42;
    reg [5:0] cfg_t0_sideset;
    wire [2:0] _1670;
    wire [2:0] _1671;
    wire [3:0] _1672;
    wire _1676;
    wire _2107;
    wire [7:0] _2227;
    wire [7:0] _2228;
    wire [7:0] _2229;
    wire [7:0] _2230;
    wire [7:0] _43;
    wire _3774;
    wire _3771;
    wire _3772;
    wire _3775;
    wire [7:0] _3899;
    wire _3767;
    wire _3768;
    wire _3764;
    wire _3765;
    wire _3769;
    wire [7:0] _4023;
    wire [1:0] _3759;
    wire _3761;
    wire _3757;
    wire _3758;
    wire _3762;
    wire [7:0] _4153;
    wire _4154;
    wire [3:0] _3754;
    wire [2:0] _3750;
    wire [2:0] _3751;
    wire [3:0] _3752;
    wire _3755;
    wire _4182;
    wire [7:0] _4302;
    wire [3:0] _3727;
    wire [1:0] _3721;
    wire [3:0] _3722;
    wire _3716;
    wire [3:0] _3719;
    wire [5:0] _2235;
    wire [6:0] _2232;
    wire _2233;
    wire _2231;
    wire _2234;
    wire [5:0] _2236;
    wire [5:0] _44;
    reg [5:0] cfg_t1_sideset;
    wire [1:0] _3714;
    wire _3715;
    wire [3:0] _3723;
    wire [3:0] _3713;
    wire [3:0] _3724;
    wire _2344;
    wire _2309;
    wire _2308;
    wire _2310;
    wire _2311;
    wire _2300;
    wire _2302;
    wire _2305;
    wire _2297;
    wire _2284;
    wire [5:0] _3704;
    wire [1:0] _3703;
    wire [7:0] _3705;
    wire [5:0] _3694;
    wire [7:0] _2241;
    wire [6:0] _2238;
    wire _2239;
    wire _2237;
    wire _2240;
    wire [7:0] _2242;
    wire [7:0] _45;
    reg [7:0] cfg_t1_start;
    wire [1:0] _2362;
    wire [1:0] _2356;
    wire _2355;
    wire [1:0] _2357;
    wire _2352;
    wire [1:0] _2358;
    wire [1:0] _2359;
    wire [1:0] _2360;
    wire [1:0] _2361;
    wire [1:0] _2363;
    wire [1:0] _46;
    wire [1:0] _47;
    reg [1:0] t1_page;
    wire [7:0] _3695;
    wire [7:0] _2368;
    wire [6:0] _2365;
    wire _2366;
    wire _2364;
    wire _2367;
    wire [7:0] _2369;
    wire [7:0] _48;
    reg [7:0] cfg_t1_timeout_vector;
    wire _3693;
    wire [7:0] _3696;
    wire [7:0] _3691;
    wire [15:0] _2378;
    wire [15:0] _2379;
    wire [15:0] _2380;
    wire [15:0] _2381;
    wire [15:0] _2383;
    wire [15:0] _49;
    wire [15:0] _50;
    reg [15:0] t1_wait_count;
    wire [6:0] _2385;
    wire _2386;
    wire _2384;
    wire _2387;
    wire [15:0] _2388;
    wire [15:0] _51;
    reg [15:0] cfg_t1_timeout;
    wire _2375;
    wire _2372;
    wire _2371;
    wire _2373;
    wire _2374;
    wire _2376;
    wire _2390;
    wire _2392;
    wire _2393;
    wire _2394;
    wire _2396;
    wire _52;
    wire _53;
    reg t1_waiting;
    wire [15:0] _2293;
    wire _2295;
    wire _2286;
    wire _2296;
    wire _2282;
    wire _2280;
    wire _2279;
    wire _2278;
    wire _2277;
    wire _2276;
    wire _2275;
    wire _2274;
    wire _2273;
    wire [2:0] _2272;
    reg _2281;
    wire _2283;
    wire _3686;
    wire _3685;
    wire _3687;
    wire _3688;
    wire _3681;
    wire _3680;
    wire _3678;
    wire _3679;
    wire _3675;
    wire _3676;
    wire _3677;
    wire [15:0] _3660;
    wire _3658;
    wire [15:0] _3661;
    wire _3654;
    wire [15:0] _3655;
    wire _3649;
    wire [15:0] _3650;
    wire [15:0] _3651;
    wire _3645;
    wire [15:0] _3646;
    wire [15:0] _3602;
    wire [15:0] _3601;
    wire [15:0] _3600;
    wire [15:0] _3599;
    wire [3:0] _3595;
    wire [15:0] _3596;
    wire [1:0] _3592;
    reg [15:0] _3593;
    wire _3591;
    wire [15:0] _3597;
    wire [15:0] _3598;
    wire [15:0] _3628;
    wire _3626;
    wire [15:0] _3629;
    wire [1:0] _3619;
    wire _3621;
    wire [15:0] _3622;
    wire _3440;
    wire [1:0] _3441;
    wire [3:0] _3442;
    wire [7:0] _3443;
    wire [15:0] _3444;
    wire [31:0] _3445;
    wire [6:0] _2398;
    wire _2399;
    wire _2397;
    wire _2400;
    wire [15:0] _2401;
    wire [15:0] _54;
    reg [15:0] cfg_t1_crc_init_lo;
    wire [6:0] _2403;
    wire _2404;
    wire _2402;
    wire _2405;
    wire [15:0] _2406;
    wire [15:0] _55;
    reg [15:0] cfg_t1_crc_init_hi;
    wire [31:0] _2683;
    wire [15:0] _2680;
    wire [31:0] _2681;
    wire [31:0] _2682;
    wire [31:0] _2684;
    wire [31:0] _2685;
    wire _2678;
    wire [31:0] _2686;
    wire _2666;
    wire _2665;
    wire _2664;
    wire _2663;
    wire _2662;
    wire _2661;
    wire _2660;
    wire _2659;
    wire _2658;
    wire _2657;
    wire _2656;
    wire _2655;
    wire _2654;
    wire _2653;
    wire _2652;
    wire _2651;
    wire [4:0] _2649;
    wire [3:0] _2650;
    reg _2667;
    wire [15:0] _2645;
    wire [15:0] _2518;
    wire [31:0] _2519;
    wire [23:0] _2514;
    wire [31:0] _2515;
    wire [27:0] _2510;
    wire [31:0] _2511;
    wire [29:0] _2506;
    wire [31:0] _2507;
    wire [30:0] _2502;
    wire [31:0] _2503;
    wire [31:0] _2500;
    wire _2498;
    wire [31:0] _2504;
    wire _2497;
    wire [31:0] _2508;
    wire _2496;
    wire [31:0] _2512;
    wire _2495;
    wire [31:0] _2516;
    wire [4:0] _2493;
    wire _2494;
    wire [31:0] _2520;
    wire [15:0] _2521;
    wire [15:0] _2491;
    wire [15:0] _2522;
    wire [15:0] _2646;
    wire _2647;
    wire _2461;
    wire _2668;
    wire _2458;
    wire _2669;
    wire [1:0] _2670;
    wire [3:0] _2671;
    wire [7:0] _2672;
    wire [15:0] _2673;
    wire [31:0] _2674;
    wire [6:0] _2408;
    wire _2409;
    wire _2407;
    wire _2410;
    wire [15:0] _2411;
    wire [15:0] _56;
    reg [15:0] cfg_t1_crc_poly_lo;
    wire [6:0] _2413;
    wire _2414;
    wire _2412;
    wire _2415;
    wire [15:0] _2416;
    wire [15:0] _57;
    reg [15:0] cfg_t1_crc_poly_hi;
    wire [31:0] _2457;
    wire [31:0] _2675;
    wire [30:0] _2455;
    wire [31:0] _2456;
    wire [31:0] _2676;
    wire _2448;
    wire _2446;
    wire _2444;
    wire _2449;
    wire _2432;
    wire _2433;
    wire _2430;
    wire _2435;
    wire _2436;
    wire _2421;
    wire _2437;
    wire _2438;
    wire _2439;
    wire _2440;
    wire _2442;
    wire _58;
    wire _59;
    reg t1_crc_run;
    wire _2443;
    wire _2450;
    wire [31:0] _2677;
    wire [31:0] _2687;
    wire [31:0] _2688;
    wire [31:0] _2689;
    wire [31:0] _2690;
    wire [31:0] _60;
    wire [31:0] _61;
    reg [31:0] t1_crc;
    wire [31:0] _3446;
    wire [15:0] _3447;
    wire [15:0] _3505;
    wire [31:0] _3507;
    wire [23:0] _3501;
    wire [31:0] _3503;
    wire [27:0] _3497;
    wire [31:0] _3499;
    wire [29:0] _3493;
    wire [31:0] _3495;
    wire [30:0] _3489;
    wire [31:0] _3491;
    wire [31:0] _3488;
    wire _3486;
    wire [31:0] _3492;
    wire _3485;
    wire [31:0] _3496;
    wire _3484;
    wire [31:0] _3500;
    wire _3483;
    wire [31:0] _3504;
    wire _3482;
    wire [31:0] _3508;
    wire [15:0] _3509;
    wire [15:0] _3478;
    wire [31:0] _3479;
    wire [23:0] _3474;
    wire [31:0] _3475;
    wire [27:0] _3470;
    wire [31:0] _3471;
    wire [29:0] _3466;
    wire [31:0] _3467;
    wire [30:0] _3462;
    wire [31:0] _3463;
    wire [31:0] _3460;
    wire _3458;
    wire [31:0] _3464;
    wire _3457;
    wire [31:0] _3468;
    wire _3456;
    wire [31:0] _3472;
    wire _3455;
    wire [31:0] _3476;
    wire _3454;
    wire [31:0] _3480;
    wire [15:0] _3481;
    wire _2459;
    wire [15:0] _3510;
    wire [15:0] _3511;
    wire [15:0] _3452;
    wire _3436;
    wire [15:0] _3449;
    wire [15:0] _3450;
    wire _3435;
    wire [15:0] _3451;
    wire _3434;
    wire [15:0] _3453;
    wire _3433;
    wire [15:0] _3512;
    wire _3428;
    wire _3429;
    reg [15:0] t1_tx_mem_3;
    wire _3422;
    wire _3423;
    reg [15:0] t1_tx_mem_2;
    wire _3416;
    wire _3417;
    reg [15:0] t1_tx_mem_1;
    wire [1:0] _2718;
    wire [1:0] _2719;
    wire [1:0] _62;
    reg [1:0] t1_tx_wr;
    wire _3410;
    wire _3411;
    wire [15:0] _63;
    wire _508;
    wire _509;
    reg [15:0] t1_rx_mem_3;
    wire _502;
    wire _503;
    reg [15:0] t1_rx_mem_2;
    wire _496;
    wire _497;
    reg [15:0] t1_rx_mem_1;
    wire [1:0] _2721;
    wire [1:0] _2722;
    wire [1:0] _64;
    reg [1:0] t1_rx_wr;
    wire _490;
    wire _491;
    wire [15:0] _2902;
    wire [31:0] _2904;
    wire [23:0] _2898;
    wire [31:0] _2900;
    wire [27:0] _2894;
    wire [31:0] _2896;
    wire [29:0] _2890;
    wire [31:0] _2892;
    wire [31:0] _2888;
    wire [31:0] _2887;
    wire _2886;
    wire [31:0] _2889;
    wire _2885;
    wire [31:0] _2893;
    wire _2884;
    wire [31:0] _2897;
    wire _2883;
    wire [31:0] _2901;
    wire _2882;
    wire [31:0] _2905;
    wire [15:0] _2906;
    wire [15:0] _2907;
    wire [15:0] _2908;
    wire [15:0] _2878;
    wire [31:0] _2879;
    wire [23:0] _2874;
    wire [31:0] _2875;
    wire [27:0] _2870;
    wire [31:0] _2871;
    wire [29:0] _2866;
    wire [31:0] _2867;
    wire [30:0] _2862;
    wire [31:0] _2863;
    wire [31:0] _2860;
    wire _2800;
    wire [31:0] _2864;
    wire _2799;
    wire [31:0] _2868;
    wire _2798;
    wire [31:0] _2872;
    wire _2797;
    wire [31:0] _2876;
    wire [4:0] _2795;
    wire _2796;
    wire [31:0] _2880;
    wire [15:0] _2881;
    wire [15:0] _2909;
    wire [15:0] _2778;
    wire [31:0] _2780;
    wire [23:0] _2774;
    wire [31:0] _2776;
    wire [27:0] _2770;
    wire [31:0] _2772;
    wire [29:0] _2766;
    wire [31:0] _2768;
    wire _2762;
    wire [31:0] _2765;
    wire _2761;
    wire [31:0] _2769;
    wire _2760;
    wire [31:0] _2773;
    wire _2759;
    wire [31:0] _2777;
    wire _2758;
    wire [31:0] _2781;
    wire [15:0] _2782;
    wire [15:0] _2783;
    wire [15:0] _2784;
    wire [15:0] _2754;
    wire [31:0] _2755;
    wire [23:0] _2750;
    wire [31:0] _2751;
    wire [27:0] _2746;
    wire [31:0] _2747;
    wire [29:0] _2742;
    wire [31:0] _2743;
    wire [30:0] _2738;
    wire [31:0] _2739;
    wire [31:0] _2736;
    wire _2731;
    wire [31:0] _2740;
    wire _2730;
    wire [31:0] _2744;
    wire _2729;
    wire [31:0] _2748;
    wire _2728;
    wire [31:0] _2752;
    wire [4:0] _2726;
    wire _2727;
    wire [31:0] _2756;
    wire [15:0] _2757;
    wire [15:0] _2785;
    wire _2724;
    wire [15:0] _2910;
    wire [15:0] _65;
    reg [15:0] t1_rx_mem_0;
    wire [1:0] _2927;
    wire [1:0] _2928;
    wire [1:0] _66;
    reg [1:0] t1_rx_rd;
    reg [15:0] _511;
    wire _401;
    wire _402;
    reg [15:0] t0_rx_mem_3;
    wire _395;
    wire _396;
    reg [15:0] t0_rx_mem_2;
    wire _389;
    wire _390;
    reg [15:0] t0_rx_mem_1;
    wire [1:0] _2930;
    wire [1:0] _2931;
    wire [1:0] _67;
    reg [1:0] t0_rx_wr;
    wire _383;
    wire _384;
    wire [15:0] _3153;
    wire [31:0] _3155;
    wire [23:0] _3149;
    wire [31:0] _3151;
    wire [27:0] _3145;
    wire [31:0] _3147;
    wire [29:0] _3141;
    wire [31:0] _3143;
    wire _3137;
    wire [31:0] _3140;
    wire _3136;
    wire [31:0] _3144;
    wire _3135;
    wire [31:0] _3148;
    wire _3134;
    wire [31:0] _3152;
    wire _3133;
    wire [31:0] _3156;
    wire [15:0] _3157;
    wire [15:0] _3158;
    wire [15:0] _3159;
    wire [15:0] _3129;
    wire [31:0] _3130;
    wire [23:0] _3125;
    wire [31:0] _3126;
    wire [27:0] _3121;
    wire [31:0] _3122;
    wire [29:0] _3117;
    wire [31:0] _3118;
    wire [30:0] _3113;
    wire [31:0] _3114;
    wire [31:0] _3111;
    wire _3109;
    wire [31:0] _3115;
    wire _3108;
    wire [31:0] _3119;
    wire _3107;
    wire [31:0] _3123;
    wire _3106;
    wire [31:0] _3127;
    wire [4:0] _3104;
    wire _3105;
    wire [31:0] _3131;
    wire [15:0] _3132;
    wire [15:0] _3160;
    wire [15:0] _3095;
    wire [31:0] _3097;
    wire [23:0] _3091;
    wire [31:0] _3093;
    wire [27:0] _3087;
    wire [31:0] _3089;
    wire [29:0] _3083;
    wire [31:0] _3085;
    wire _3079;
    wire [31:0] _3082;
    wire _3078;
    wire [31:0] _3086;
    wire _3077;
    wire [31:0] _3090;
    wire _3076;
    wire [31:0] _3094;
    wire _3075;
    wire [31:0] _3098;
    wire [15:0] _3099;
    wire [15:0] _3100;
    wire [15:0] _3101;
    wire [15:0] _3071;
    wire [31:0] _3072;
    wire [23:0] _3067;
    wire [31:0] _3068;
    wire [27:0] _3063;
    wire [31:0] _3064;
    wire [29:0] _3059;
    wire [31:0] _3060;
    wire [30:0] _3055;
    wire [31:0] _3056;
    wire [15:0] _1005;
    wire [31:0] _1007;
    wire [23:0] _1001;
    wire [31:0] _1003;
    wire [27:0] _997;
    wire [31:0] _999;
    wire [29:0] _993;
    wire [31:0] _995;
    wire _989;
    wire [31:0] _992;
    wire _988;
    wire [31:0] _996;
    wire _987;
    wire [31:0] _1000;
    wire _986;
    wire [31:0] _1004;
    wire _985;
    wire [31:0] _1008;
    wire [15:0] _1009;
    wire [15:0] _1010;
    wire [15:0] _3005;
    wire [15:0] _3000;
    wire [31:0] _3002;
    wire [23:0] _2996;
    wire [31:0] _2998;
    wire [27:0] _2992;
    wire [31:0] _2994;
    wire [29:0] _2988;
    wire [31:0] _2990;
    wire [30:0] _2984;
    wire [31:0] _2986;
    wire [31:0] _2983;
    wire _2981;
    wire [31:0] _2987;
    wire _2980;
    wire [31:0] _2991;
    wire _2979;
    wire [31:0] _2995;
    wire _2978;
    wire [31:0] _2999;
    wire _2977;
    wire [31:0] _3003;
    wire [15:0] _3004;
    wire [15:0] _3006;
    wire [15:0] _2973;
    wire [31:0] _2974;
    wire [23:0] _2969;
    wire [31:0] _2970;
    wire [27:0] _2965;
    wire [31:0] _2966;
    wire [29:0] _2961;
    wire [31:0] _2962;
    wire [30:0] _2957;
    wire [31:0] _2958;
    wire _1153;
    wire _1150;
    wire _1149;
    wire _1148;
    wire _1147;
    wire _1146;
    wire _1145;
    wire _1144;
    wire _1143;
    reg _1151;
    wire _1154;
    wire _1141;
    wire _1138;
    wire _1137;
    wire _1136;
    wire _1135;
    wire _1134;
    wire _1133;
    wire _1132;
    wire _1131;
    wire [2:0] _1130;
    reg _1139;
    wire _1142;
    wire [4:0] _1126;
    wire _1127;
    wire _1124;
    wire _1123;
    wire _1122;
    wire _1121;
    wire _1120;
    wire _1119;
    wire _1118;
    wire _1117;
    wire [2:0] _1116;
    reg _1125;
    wire _1128;
    wire [4:0] _1112;
    wire _1113;
    wire _1110;
    wire _1109;
    wire _1108;
    wire _1107;
    wire _1106;
    wire _1105;
    wire _1104;
    wire _1103;
    wire [2:0] _1102;
    reg _1111;
    wire _1114;
    wire [4:0] _1098;
    wire _1099;
    wire _1096;
    wire _1095;
    wire _1094;
    wire _1093;
    wire _1092;
    wire _1091;
    wire _1090;
    wire _1089;
    wire [2:0] _1088;
    reg _1097;
    wire _1100;
    wire [4:0] _1084;
    wire _1085;
    wire _1082;
    wire _1081;
    wire _1080;
    wire _1079;
    wire _1078;
    wire _1077;
    wire _1076;
    wire _1075;
    wire [2:0] _1074;
    reg _1083;
    wire _1086;
    wire [4:0] _1070;
    wire _1071;
    wire _1068;
    wire _1067;
    wire _1066;
    wire _1065;
    wire _1064;
    wire _1063;
    wire _1062;
    wire _1061;
    wire [2:0] _1060;
    reg _1069;
    wire _1072;
    wire [4:0] _1056;
    wire _1057;
    wire _1054;
    wire _1053;
    wire _1052;
    wire _1051;
    wire _1050;
    wire _1049;
    wire _1048;
    wire _1047;
    wire [2:0] _2936;
    wire [6:0] _2933;
    wire _2934;
    wire _2932;
    wire _2935;
    wire [2:0] _2937;
    wire [2:0] _68;
    reg [2:0] cfg_t0_in_base;
    wire [2:0] _1046;
    reg _1055;
    wire _1058;
    wire [7:0] _1155;
    wire [15:0] _1156;
    wire [1:0] _1043;
    reg [15:0] _1164;
    wire [31:0] _2955;
    wire _2954;
    wire [31:0] _2959;
    wire _2953;
    wire [31:0] _2963;
    wire _2952;
    wire [31:0] _2967;
    wire _2951;
    wire [31:0] _2971;
    wire _2950;
    wire [31:0] _2975;
    wire [15:0] _2976;
    wire [15:0] _3007;
    wire [15:0] _3009;
    wire [15:0] _2948;
    wire _2943;
    wire [15:0] _2944;
    wire [15:0] _2945;
    wire _2941;
    wire [15:0] _2946;
    wire _2940;
    wire [15:0] _2949;
    wire _2939;
    wire [15:0] _3010;
    wire [15:0] _3011;
    wire [15:0] _3012;
    wire [15:0] _3013;
    wire [15:0] _3015;
    wire [15:0] _69;
    wire [15:0] _70;
    reg [15:0] t0_isr;
    wire [31:0] _3053;
    wire _3051;
    wire [31:0] _3057;
    wire _3050;
    wire [31:0] _3061;
    wire _3049;
    wire [31:0] _3065;
    wire _3048;
    wire [31:0] _3069;
    wire [4:0] _3032;
    wire [5:0] _3029;
    wire [5:0] _3028;
    wire [5:0] _3030;
    wire [5:0] _3027;
    wire _3031;
    wire [4:0] _3034;
    wire [5:0] _860;
    wire [5:0] _858;
    wire [5:0] _851;
    wire [5:0] _859;
    wire _861;
    wire _862;
    wire _846;
    wire _845;
    wire _847;
    wire _863;
    wire [4:0] _3036;
    wire [4:0] _3025;
    wire _3019;
    wire [4:0] _3021;
    wire [4:0] _3022;
    wire _3018;
    wire [4:0] _3023;
    wire _3017;
    wire [4:0] _3026;
    wire _3016;
    wire [4:0] _3037;
    wire [4:0] _3038;
    wire [4:0] _3039;
    wire [4:0] _3040;
    wire [4:0] _3042;
    wire [4:0] _71;
    wire [4:0] _72;
    reg [4:0] t0_isr_count;
    wire [4:0] _3046;
    wire _3047;
    wire [31:0] _3073;
    wire [15:0] _3074;
    wire _980;
    wire [15:0] _3102;
    wire _3044;
    wire [15:0] _3161;
    wire [15:0] _73;
    reg [15:0] t0_rx_mem_0;
    wire [1:0] _3194;
    wire _3191;
    wire _3186;
    wire _3187;
    wire _3182;
    wire _3178;
    wire _3176;
    wire _3179;
    wire _3180;
    wire _3172;
    wire _3173;
    wire [6:0] _3168;
    wire _3169;
    wire _3165;
    wire _3166;
    wire _3167;
    wire _3170;
    wire _3174;
    wire _74;
    wire _3181;
    wire _3183;
    wire _3184;
    wire _3188;
    wire _3192;
    wire [1:0] _3195;
    wire [1:0] _75;
    reg [1:0] t0_rx_rd;
    reg [15:0] _404;
    wire [15:0] _3198;
    wire [15:0] _3199;
    wire [9:0] _3197;
    wire _3196;
    wire [15:0] _3205;
    wire [15:0] _76;
    wire [15:0] _77;
    wire _2692;
    wire _2711;
    wire _1506;
    wire [4:0] _1580;
    wire [4:0] _855;
    wire [3:0] _852;
    wire _854;
    wire [4:0] _857;
    wire [5:0] _1577;
    wire [4:0] _3226;
    wire [4:0] _3223;
    wire _3217;
    wire [4:0] _3219;
    wire [4:0] _3220;
    wire _3216;
    wire [4:0] _3221;
    wire _3215;
    wire [4:0] _3224;
    wire _3214;
    wire [4:0] _3227;
    wire _1515;
    wire [4:0] _355;
    wire [4:0] _3210;
    wire [6:0] _3207;
    wire _3208;
    wire _3206;
    wire _3209;
    wire [4:0] _3211;
    wire [4:0] _78;
    reg [4:0] cfg_t0_threshold;
    wire _840;
    wire _841;
    wire _834;
    wire _836;
    wire _842;
    wire _1514;
    wire _1516;
    wire [4:0] _3213;
    wire [4:0] _3228;
    wire [4:0] _3229;
    wire [4:0] _3230;
    wire [4:0] _3231;
    wire [4:0] _79;
    wire [4:0] _80;
    reg [4:0] t0_osr_count;
    wire [5:0] _1576;
    wire [5:0] _1578;
    wire _1579;
    wire [4:0] _1582;
    wire _1583;
    wire _1584;
    wire [5:0] _3236;
    wire [6:0] _3233;
    wire _3234;
    wire _3232;
    wire _3235;
    wire [5:0] _3237;
    wire [5:0] _81;
    reg [5:0] cfg_t0_shift;
    wire _835;
    wire _1572;
    wire _1573;
    wire _1574;
    wire _1585;
    wire _1586;
    wire _824;
    wire _3242;
    wire _821;
    wire _3239;
    wire _3240;
    wire _3241;
    wire _3243;
    wire _3244;
    wire _3245;
    wire _82;
    wire _1507;
    wire [2:0] _3250;
    wire _1498;
    wire _1491;
    wire _1489;
    wire _1492;
    wire _1493;
    wire [6:0] _1484;
    wire _1485;
    wire _1483;
    wire _1486;
    wire _1494;
    wire _1481;
    wire _1482;
    wire _1495;
    wire _1499;
    wire [2:0] _3247;
    wire [2:0] _3248;
    wire [2:0] _3251;
    wire [2:0] _83;
    reg [2:0] t0_tx_level;
    wire _1497;
    wire _3344;
    wire _3345;
    wire _3341;
    wire _3342;
    wire _3262;
    wire _84;
    reg buf_wrote;
    wire _3339;
    wire [9:0] _3323;
    wire [9:0] _3321;
    wire [6:0] _3266;
    wire _3267;
    wire _3263;
    wire _3264;
    wire _3265;
    wire _3268;
    wire _85;
    wire _3318;
    wire _3259;
    wire _3257;
    wire _3260;
    wire _3254;
    wire _3252;
    wire _3255;
    wire _3261;
    wire _2924;
    wire _2919;
    wire _2920;
    wire _2914;
    wire _2912;
    wire _2915;
    wire _2916;
    wire _3276;
    wire _3277;
    wire [6:0] _3272;
    wire [6:0] _326;
    wire _3273;
    wire _3269;
    wire _3270;
    wire _3163;
    wire _3164;
    wire _3271;
    wire _3274;
    wire _3278;
    wire _86;
    wire _2917;
    wire _2921;
    wire _2925;
    wire [2:0] _3292;
    wire _484;
    wire _3286;
    wire _483;
    wire _3284;
    wire _3282;
    wire _3280;
    wire _3281;
    wire _3283;
    wire _3285;
    wire _3287;
    wire _87;
    wire _485;
    wire [2:0] _3289;
    wire [2:0] _3290;
    wire [2:0] _3293;
    wire [2:0] _88;
    reg [2:0] t1_rx_level;
    wire _2923;
    wire _3309;
    wire _3310;
    wire _1479;
    wire _3305;
    wire _3306;
    wire _3307;
    wire [9:0] _3298;
    wire [6:0] _3295;
    wire _3296;
    wire _3294;
    wire _3297;
    wire [9:0] _3299;
    wire [9:0] _89;
    reg [9:0] cfg_buf_end;
    wire _3302;
    wire _3303;
    wire _3301;
    wire _3304;
    wire _3308;
    wire _3311;
    wire _90;
    wire _3316;
    wire _3317;
    wire _3319;
    wire [9:0] _3322;
    wire [6:0] _3313;
    wire _3314;
    wire _3312;
    wire _3315;
    wire [9:0] _3324;
    wire [9:0] _91;
    reg [9:0] buf_ptr;
    wire _3333;
    wire _3334;
    wire [2:0] _3329;
    wire [6:0] _3326;
    wire _3327;
    wire _3325;
    wire _3328;
    wire [2:0] _3330;
    wire [2:0] _92;
    reg [2:0] cfg_buf_ctrl;
    wire [1:0] _1487;
    wire _3332;
    wire _3335;
    wire _3340;
    wire _3343;
    wire _3346;
    wire _93;
    wire _2693;
    wire [15:0] _3405;
    wire [15:0] _3406;
    reg [15:0] t1_tx_mem_0;
    wire [1:0] _3380;
    wire _3374;
    wire _3351;
    wire _3348;
    wire _3349;
    wire _3350;
    wire _3352;
    wire _3370;
    wire _3373;
    wire _94;
    wire _3375;
    wire [1:0] _3381;
    wire [1:0] _95;
    reg [1:0] t1_tx_rd;
    reg [15:0] _3431;
    wire _2304;
    wire _3368;
    wire [4:0] _3362;
    wire [5:0] _3359;
    wire [5:0] _3358;
    wire [5:0] _3360;
    wire _3361;
    wire [4:0] _3364;
    wire _3365;
    wire _3366;
    wire _3354;
    wire _3355;
    wire _3356;
    wire _3367;
    wire _3369;
    wire [4:0] _3399;
    wire [4:0] _3396;
    wire _3390;
    wire [4:0] _3392;
    wire [4:0] _3393;
    wire _3388;
    wire [4:0] _3394;
    wire _3387;
    wire [4:0] _3397;
    wire _3385;
    wire [4:0] _3400;
    wire [4:0] _3383;
    wire [4:0] _3401;
    wire [4:0] _3402;
    wire [4:0] _3403;
    wire [4:0] _3404;
    wire [4:0] _96;
    wire [4:0] _97;
    reg [4:0] t1_osr_count;
    wire _2320;
    wire _2321;
    wire _2315;
    wire _2314;
    wire _2316;
    wire _2322;
    wire _3371;
    wire _3372;
    wire [15:0] _3432;
    wire [15:0] _3513;
    wire [15:0] _3514;
    wire [15:0] _3515;
    wire [15:0] _3517;
    wire [15:0] _98;
    wire [15:0] _99;
    reg [15:0] t1_osr;
    wire [15:0] _2485;
    wire [31:0] _2487;
    wire [23:0] _2481;
    wire [31:0] _2483;
    wire [27:0] _2477;
    wire [31:0] _2479;
    wire [29:0] _2473;
    wire [31:0] _2475;
    wire _2469;
    wire [31:0] _2472;
    wire _2468;
    wire [31:0] _2476;
    wire _2467;
    wire [31:0] _2480;
    wire _2466;
    wire [31:0] _2484;
    wire _2465;
    wire [31:0] _2488;
    wire [15:0] _2489;
    wire [15:0] _2490;
    wire [15:0] _2857;
    wire [15:0] _2852;
    wire [31:0] _2854;
    wire [23:0] _2848;
    wire [31:0] _2850;
    wire [27:0] _2844;
    wire [31:0] _2846;
    wire [29:0] _2840;
    wire [31:0] _2842;
    wire [30:0] _2836;
    wire [31:0] _2838;
    wire [31:0] _2835;
    wire _2833;
    wire [31:0] _2839;
    wire _2832;
    wire [31:0] _2843;
    wire _2831;
    wire [31:0] _2847;
    wire _2830;
    wire [31:0] _2851;
    wire _2829;
    wire [31:0] _2855;
    wire [15:0] _2856;
    wire [15:0] _2858;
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
    wire _2633;
    wire _2630;
    wire _2629;
    wire _2628;
    wire _2627;
    wire _2626;
    wire _2625;
    wire _2624;
    wire _2623;
    reg _2631;
    wire _2634;
    wire _2621;
    wire _2618;
    wire _2617;
    wire _2616;
    wire _2615;
    wire _2614;
    wire _2613;
    wire _2612;
    wire _2611;
    wire [2:0] _2610;
    reg _2619;
    wire _2622;
    wire _2607;
    wire _2604;
    wire _2603;
    wire _2602;
    wire _2601;
    wire _2600;
    wire _2599;
    wire _2598;
    wire _2597;
    wire [2:0] _2596;
    reg _2605;
    wire _2608;
    wire _2593;
    wire _2590;
    wire _2589;
    wire _2588;
    wire _2587;
    wire _2586;
    wire _2585;
    wire _2584;
    wire _2583;
    wire [2:0] _2582;
    reg _2591;
    wire _2594;
    wire _2579;
    wire _2576;
    wire _2575;
    wire _2574;
    wire _2573;
    wire _2572;
    wire _2571;
    wire _2570;
    wire _2569;
    wire [2:0] _2568;
    reg _2577;
    wire _2580;
    wire _2565;
    wire _2562;
    wire _2561;
    wire _2560;
    wire _2559;
    wire _2558;
    wire _2557;
    wire _2556;
    wire _2555;
    wire [2:0] _2554;
    reg _2563;
    wire _2566;
    wire _2551;
    wire _2548;
    wire _2547;
    wire _2546;
    wire _2545;
    wire _2544;
    wire _2543;
    wire _2542;
    wire _2541;
    wire [2:0] _2540;
    reg _2549;
    wire _2552;
    wire _2537;
    wire _2534;
    wire _2533;
    wire _2532;
    wire _2531;
    wire _2530;
    wire _2529;
    wire _2528;
    wire _2527;
    wire [2:0] _3522;
    wire [6:0] _3519;
    wire _3520;
    wire _3518;
    wire _3521;
    wire [2:0] _3523;
    wire [2:0] _100;
    reg [2:0] cfg_t1_in_base;
    wire [2:0] _2526;
    reg _2535;
    wire _2538;
    wire [7:0] _2635;
    wire [15:0] _2636;
    wire [1:0] _2523;
    reg [15:0] _2644;
    wire [31:0] _2807;
    wire _2806;
    wire [31:0] _2811;
    wire _2805;
    wire [31:0] _2815;
    wire _2804;
    wire [31:0] _2819;
    wire _2803;
    wire [31:0] _2823;
    wire _2802;
    wire [31:0] _2827;
    wire [15:0] _2828;
    wire _2460;
    wire [15:0] _2859;
    wire [4:0] _3528;
    wire [6:0] _3525;
    wire _3526;
    wire _3524;
    wire _3527;
    wire [4:0] _3529;
    wire [4:0] _101;
    reg [4:0] cfg_t1_threshold;
    wire [5:0] _2340;
    wire [5:0] _2338;
    wire [4:0] _2792;
    wire [4:0] _2335;
    wire [3:0] _2332;
    wire _2334;
    wire [4:0] _2337;
    wire [5:0] _2789;
    wire [5:0] _2788;
    wire [5:0] _2790;
    wire _2791;
    wire [4:0] _2794;
    wire [4:0] _3544;
    wire [4:0] _3541;
    wire _3535;
    wire [4:0] _3537;
    wire [4:0] _3538;
    wire _3533;
    wire [4:0] _3539;
    wire _3532;
    wire [4:0] _3542;
    wire _3531;
    wire [4:0] _3545;
    wire [4:0] _3546;
    wire [4:0] _3547;
    wire [4:0] _3548;
    wire [4:0] _3550;
    wire [4:0] _102;
    wire [4:0] _103;
    reg [4:0] t1_isr_count;
    wire [5:0] _2331;
    wire [5:0] _2339;
    wire _2341;
    wire _2342;
    wire [5:0] _3555;
    wire [6:0] _3552;
    wire _3553;
    wire _3551;
    wire _3554;
    wire [5:0] _3556;
    wire [5:0] _104;
    reg [5:0] cfg_t1_shift;
    wire _2326;
    wire _2325;
    wire _2327;
    wire _2343;
    wire [15:0] _3568;
    wire _2301;
    wire [15:0] _3565;
    wire _3560;
    wire [15:0] _3561;
    wire [15:0] _3562;
    wire _3559;
    wire [15:0] _3563;
    wire _3558;
    wire [15:0] _3566;
    wire _3557;
    wire [15:0] _3569;
    wire [15:0] _3570;
    wire [15:0] _3571;
    wire [15:0] _3572;
    wire [15:0] _3574;
    wire [15:0] _105;
    wire [15:0] _106;
    reg [15:0] t1_isr;
    wire [15:0] _3438;
    reg [15:0] _3448;
    wire _3615;
    wire [15:0] _3616;
    wire [2:0] _2425;
    wire _2427;
    wire [2:0] _2422;
    wire _2424;
    wire _2428;
    wire [15:0] _3617;
    wire [4:0] _3610;
    wire [15:0] _3611;
    wire [1:0] _2353;
    wire _3608;
    wire [15:0] _3612;
    wire [15:0] _3604;
    wire [15:0] _3605;
    wire _3581;
    wire [15:0] _3606;
    wire _3579;
    wire [15:0] _3613;
    wire _3578;
    wire [15:0] _3618;
    wire _3577;
    wire [15:0] _3623;
    wire _3576;
    wire [15:0] _3630;
    wire [15:0] _3631;
    wire [15:0] _3632;
    wire [15:0] _3633;
    wire [15:0] _3635;
    wire [15:0] _107;
    wire [15:0] _108;
    reg [15:0] t1_y;
    wire [15:0] _3590;
    reg [15:0] _3603;
    wire _3589;
    wire [15:0] _3641;
    wire _3587;
    wire [2:0] _3582;
    wire _3584;
    wire _3585;
    wire _3588;
    wire [15:0] _3642;
    wire _3640;
    wire [15:0] _3643;
    wire _3639;
    wire [15:0] _3647;
    wire _3638;
    wire [15:0] _3652;
    wire _3637;
    wire [15:0] _3656;
    wire _3636;
    wire [15:0] _3662;
    wire [15:0] _3663;
    wire [15:0] _3664;
    wire [15:0] _3665;
    wire [15:0] _3667;
    wire [15:0] _109;
    wire [15:0] _110;
    reg [15:0] t1_x;
    wire _3671;
    wire _3672;
    wire _3673;
    wire [2:0] _3624;
    reg _3682;
    wire _3669;
    wire _3683;
    wire _3689;
    wire [7:0] _3697;
    reg [7:0] t1_pc;
    wire [7:0] _3698;
    wire [7:0] _3699;
    wire [7:0] _3700;
    wire [7:0] _3701;
    wire [7:0] _111;
    wire [7:0] _112;
    wire [7:0] _3706;
    wire _3702;
    wire [15:0] _3712;
    wire [15:0] _113;
    wire [2:0] _2269;
    wire _2271;
    wire _2285;
    wire _2298;
    wire _2306;
    wire _2312;
    wire _2323;
    wire _2345;
    wire _2346;
    wire _2267;
    wire _2265;
    wire _2268;
    wire _2347;
    wire [3:0] _3725;
    wire [3:0] _3728;
    wire [3:0] _3729;
    wire [3:0] _3731;
    wire [3:0] _114;
    wire [3:0] _115;
    reg [3:0] t1_delay_left;
    wire _2263;
    wire _2264;
    wire [7:0] _4303;
    wire [15:0] _3743;
    wire [6:0] _3733;
    wire _3734;
    wire _3732;
    wire _3735;
    wire [15:0] _3736;
    wire [15:0] _116;
    reg [15:0] cfg_t1_clkdiv;
    wire _3741;
    wire [15:0] _3745;
    wire [15:0] _3739;
    wire [15:0] _3746;
    wire _3737;
    wire [15:0] _3748;
    wire [15:0] _117;
    reg [15:0] t1_div_count;
    wire _2257;
    wire _2258;
    wire [7:0] _4304;
    wire _2245;
    wire _2244;
    wire _2246;
    reg t1_loaded;
    wire _2250;
    wire _2243;
    wire _2251;
    wire _2252;
    wire [7:0] _4305;
    wire [7:0] _118;
    wire [7:0] _119;
    reg [7:0] pin_out;
    wire _683;
    wire [7:0] _679;
    reg [7:0] pins_sync1;
    reg [7:0] pins_sync2;
    wire [7:0] _680;
    wire [7:0] _4310;
    wire [6:0] _4307;
    wire _4308;
    wire _4306;
    wire _4309;
    wire [7:0] _4311;
    wire [7:0] _120;
    reg [7:0] cfg_sync_bypass;
    wire [7:0] _122;
    wire [7:0] _673;
    wire [7:0] _681;
    wire _682;
    wire [6:0] _4313;
    wire _4314;
    wire _4312;
    wire _4315;
    wire [15:0] _4316;
    wire [15:0] _123;
    reg [15:0] cfg_pin_modes;
    wire [1:0] _672;
    reg _685;
    wire _670;
    wire _671;
    wire _689;
    wire [6:0] _4318;
    wire _4319;
    wire _4317;
    wire _4320;
    wire [15:0] _4321;
    wire [15:0] _124;
    reg [15:0] cfg_smp_pre;
    wire [2:0] _664;
    wire [2:0] _663;
    wire [2:0] _665;
    wire _667;
    wire [8:0] _569;
    wire [8:0] _4326;
    wire [6:0] _4323;
    wire _4324;
    wire _4322;
    wire _4325;
    wire [8:0] _4327;
    wire [8:0] _125;
    reg [8:0] cfg_smp_ctrl;
    wire _662;
    wire _668;
    wire _693;
    wire [7:0] _792;
    wire [15:0] _1552;
    reg [15:0] _1565;
    wire _4365;
    wire [15:0] _4366;
    wire [2:0] _945;
    wire _947;
    wire [2:0] _942;
    wire _944;
    wire _948;
    wire [15:0] _4367;
    wire [4:0] _1705;
    wire [15:0] _1706;
    wire [1:0] _873;
    wire _4361;
    wire [15:0] _4362;
    wire [15:0] _4357;
    wire [15:0] _4358;
    wire _4334;
    wire [15:0] _4359;
    wire _4332;
    wire [15:0] _4363;
    wire _4331;
    wire [15:0] _4368;
    wire _4330;
    wire [15:0] _4373;
    wire _4329;
    wire [15:0] _4380;
    wire [15:0] _4381;
    wire [15:0] _4382;
    wire [15:0] _4383;
    wire [15:0] _4385;
    wire [15:0] _126;
    wire [15:0] _127;
    reg [15:0] t0_y;
    wire [15:0] _4343;
    reg [15:0] _4356;
    wire _4342;
    wire [15:0] _4391;
    wire _4340;
    wire [2:0] _4335;
    wire _4337;
    wire _4338;
    wire _4341;
    wire [15:0] _4392;
    wire _4390;
    wire [15:0] _4393;
    wire _4389;
    wire [15:0] _4397;
    wire _4388;
    wire [15:0] _4402;
    wire _4387;
    wire [15:0] _4406;
    wire _4386;
    wire [15:0] _4412;
    wire [15:0] _4413;
    wire [15:0] _4414;
    wire [15:0] _4415;
    wire [15:0] _4417;
    wire [15:0] _128;
    wire [15:0] _129;
    reg [15:0] t0_x;
    wire _4421;
    wire _4422;
    wire _4423;
    wire [2:0] _4374;
    reg _4432;
    wire _4419;
    wire _4433;
    wire _4439;
    wire [7:0] _4447;
    reg [7:0] t0_pc;
    wire [7:0] _4448;
    wire [7:0] _4449;
    wire [7:0] _4450;
    wire [7:0] _4451;
    wire [7:0] _130;
    wire [7:0] _131;
    wire [7:0] _4453;
    wire _4452;
    wire [15:0] _4459;
    wire [15:0] _132;
    wire [2:0] _658;
    wire _660;
    wire _805;
    wire _818;
    wire _826;
    wire _832;
    wire _843;
    wire _865;
    wire _866;
    wire _867;
    wire [3:0] _4470;
    wire _652;
    wire _653;
    wire [3:0] _4473;
    wire _647;
    wire [3:0] _4474;
    wire _641;
    wire [3:0] _4476;
    wire [3:0] _133;
    wire [3:0] _134;
    reg [3:0] t0_delay_left;
    wire _656;
    wire [15:0] _4488;
    wire [6:0] _4478;
    wire _4479;
    wire _4477;
    wire _4480;
    wire [15:0] _4481;
    wire [15:0] _135;
    reg [15:0] cfg_t0_clkdiv;
    wire _4486;
    wire [15:0] _4490;
    wire [15:0] _4484;
    wire [15:0] _4491;
    wire _4482;
    wire [15:0] _4493;
    wire [15:0] _136;
    reg [15:0] t0_div_count;
    wire _646;
    wire _634;
    wire [5:0] _437;
    wire [5:0] _4498;
    wire [6:0] _4495;
    wire _4496;
    wire _4494;
    wire _4497;
    wire [5:0] _4499;
    wire [5:0] _137;
    reg [5:0] cfg_load;
    wire [1:0] _631;
    wire [6:0] _627;
    wire _628;
    wire _626;
    wire _629;
    wire [1:0] _630;
    wire [1:0] _632;
    wire _633;
    wire _635;
    reg t0_loaded;
    wire _639;
    wire _625;
    wire _640;
    wire _654;
    wire _657;
    wire _4502;
    wire _4504;
    wire _4506;
    wire _4508;
    wire _138;
    wire _378;
    wire [2:0] _4510;
    wire [2:0] _4511;
    wire [2:0] _4514;
    wire [2:0] _139;
    reg [2:0] t0_rx_level;
    wire _3190;
    wire _4535;
    wire [15:0] _622;
    wire [2:0] _4533;
    wire [6:0] _618;
    wire _4531;
    wire _319;
    reg host_mosi_s1;
    reg host_mosi_s2;
    wire [22:0] _317;
    wire [22:0] _4515;
    wire [22:0] _4516;
    wire [22:0] _4517;
    wire [22:0] _140;
    reg [22:0] host_shift_in;
    wire [23:0] _324;
    wire [7:0] _325;
    wire _315;
    wire [7:0] _4518;
    wire [7:0] _4519;
    wire [7:0] _4520;
    wire [7:0] _141;
    reg [7:0] host_cmd;
    wire _616;
    wire [4:0] _610;
    wire [4:0] _4524;
    wire [4:0] _4521;
    wire _4522;
    wire [4:0] _4525;
    wire [4:0] _4526;
    wire [4:0] _4528;
    wire [4:0] _142;
    reg [4:0] host_bit_count;
    wire _611;
    wire _282;
    reg host_cs_n_s1;
    reg host_cs_n_s2;
    wire _309;
    reg host_sck_prev;
    wire _307;
    wire vdd;
    wire _144;
    wire _146;
    wire [7:0] _148;
    wire _287;
    reg host_sck_s1;
    reg host_sck_s2;
    wire _308;
    wire _310;
    wire _612;
    wire _4529;
    wire _4532;
    wire [2:0] _4534;
    wire [2:0] _149;
    reg [2:0] cfg_ctrl;
    wire _2706;
    wire _4536;
    wire _4538;
    wire _150;
    wire _2694;
    wire _2709;
    wire _2713;
    wire [2:0] _4540;
    wire [2:0] _4541;
    wire [2:0] _4544;
    wire [2:0] _151;
    reg [2:0] t1_tx_level;
    wire _4546;
    wire gnd;
    wire [7:0] _4558;
    assign _236 = pin_out[0:0];
    assign _237 = ~ _236;
    assign _234 = 2'b10;
    assign _233 = cfg_pin_modes[1:0];
    assign _235 = _233 == _234;
    assign _238 = _235 & _237;
    assign _231 = 2'b01;
    assign _230 = cfg_pin_modes[1:0];
    assign _232 = _230 == _231;
    assign _239 = _232 | _238;
    assign _226 = pin_out[1:1];
    assign _227 = ~ _226;
    assign _223 = cfg_pin_modes[3:2];
    assign _225 = _223 == _234;
    assign _228 = _225 & _227;
    assign _220 = cfg_pin_modes[3:2];
    assign _222 = _220 == _231;
    assign _229 = _222 | _228;
    assign _216 = pin_out[2:2];
    assign _217 = ~ _216;
    assign _213 = cfg_pin_modes[5:4];
    assign _215 = _213 == _234;
    assign _218 = _215 & _217;
    assign _210 = cfg_pin_modes[5:4];
    assign _212 = _210 == _231;
    assign _219 = _212 | _218;
    assign _206 = pin_out[3:3];
    assign _207 = ~ _206;
    assign _203 = cfg_pin_modes[7:6];
    assign _205 = _203 == _234;
    assign _208 = _205 & _207;
    assign _200 = cfg_pin_modes[7:6];
    assign _202 = _200 == _231;
    assign _209 = _202 | _208;
    assign _196 = pin_out[4:4];
    assign _197 = ~ _196;
    assign _193 = cfg_pin_modes[9:8];
    assign _195 = _193 == _234;
    assign _198 = _195 & _197;
    assign _190 = cfg_pin_modes[9:8];
    assign _192 = _190 == _231;
    assign _199 = _192 | _198;
    assign _186 = pin_out[5:5];
    assign _187 = ~ _186;
    assign _183 = cfg_pin_modes[11:10];
    assign _185 = _183 == _234;
    assign _188 = _185 & _187;
    assign _180 = cfg_pin_modes[11:10];
    assign _182 = _180 == _231;
    assign _189 = _182 | _188;
    assign _176 = pin_out[6:6];
    assign _177 = ~ _176;
    assign _173 = cfg_pin_modes[13:12];
    assign _175 = _173 == _234;
    assign _178 = _175 & _177;
    assign _170 = cfg_pin_modes[13:12];
    assign _172 = _170 == _231;
    assign _179 = _172 | _178;
    assign _166 = pin_out[7:7];
    assign _167 = ~ _166;
    assign _160 = cfg_pin_modes[15:14];
    assign _162 = _160 == _234;
    assign _168 = _162 & _167;
    assign _157 = cfg_pin_modes[15:14];
    assign _159 = _157 == _231;
    assign _169 = _159 | _168;
    assign _240 = { _169,
                    _179,
                    _189,
                    _199,
                    _209,
                    _219,
                    _229,
                    _239 };
    assign _279 = pin_out[0:0];
    assign _276 = cfg_pin_modes[1:0];
    assign _278 = _276 == _231;
    assign _280 = _278 & _279;
    assign _274 = pin_out[1:1];
    assign _271 = cfg_pin_modes[3:2];
    assign _273 = _271 == _231;
    assign _275 = _273 & _274;
    assign _269 = pin_out[2:2];
    assign _266 = cfg_pin_modes[5:4];
    assign _268 = _266 == _231;
    assign _270 = _268 & _269;
    assign _264 = pin_out[3:3];
    assign _261 = cfg_pin_modes[7:6];
    assign _263 = _261 == _231;
    assign _265 = _263 & _264;
    assign _259 = pin_out[4:4];
    assign _256 = cfg_pin_modes[9:8];
    assign _258 = _256 == _231;
    assign _260 = _258 & _259;
    assign _254 = pin_out[5:5];
    assign _251 = cfg_pin_modes[11:10];
    assign _253 = _251 == _231;
    assign _255 = _253 & _254;
    assign _249 = pin_out[6:6];
    assign _246 = cfg_pin_modes[13:12];
    assign _248 = _246 == _231;
    assign _250 = _248 & _249;
    assign _244 = pin_out[7:7];
    assign _241 = cfg_pin_modes[15:14];
    assign _243 = _241 == _231;
    assign _245 = _243 & _244;
    assign _281 = { _245,
                    _250,
                    _255,
                    _260,
                    _265,
                    _270,
                    _275,
                    _280 };
    assign _312 = 16'b0000000000000000;
    assign _606 = 1'b0;
    assign _605 = host_miso_shift[14:0];
    assign _607 = { _605,
                    _606 };
    assign _588 = { smp_synced,
                    smp_carrier };
    assign _581 = 14'b00000000000000;
    assign _589 = { _581,
                    _588 };
    assign _576 = 8'b00000000;
    assign _580 = { _576,
                    cfg_smp_sync };
    assign _575 = { gnd,
                    cfg_smp_time };
    assign _567 = 7'b0000000;
    assign _571 = { _567,
                    cfg_smp_ctrl };
    assign _562 = 6'b000000;
    assign _566 = { _562,
                    cfg_buf_end };
    assign _561 = { _562,
                    buf_ptr };
    assign _552 = 13'b0000000000000;
    assign _556 = { _552,
                    cfg_buf_ctrl };
    assign _532 = 10'b0000000000;
    assign _536 = { _532,
                    cfg_t1_shift };
    assign _528 = { _532,
                    cfg_t1_sideset };
    assign _516 = cfg_ctrl[1:1];
    assign _520 = { t1_pc,
                    _516,
                    t1_rx_level,
                    gnd,
                    t1_tx_level };
    assign _473 = 3'b000;
    assign _474 = t1_rx_level == _473;
    assign _475 = ~ _474;
    assign _512 = _475 ? _511 : _312;
    assign _469 = { _576,
                    cfg_t1_timeout_vector };
    assign _460 = 11'b00000000000;
    assign _464 = { _460,
                    cfg_t1_threshold };
    assign _459 = { _552,
                    cfg_t1_in_base };
    assign _454 = { _576,
                    cfg_t1_set_cfg };
    assign _449 = { _576,
                    cfg_t1_out_cfg };
    assign _444 = { _576,
                    cfg_t1_start };
    assign _439 = { _532,
                    cfg_load };
    assign _434 = { _532,
                    cfg_t0_shift };
    assign _429 = { _576,
                    cfg_sync_bypass };
    assign _421 = { _532,
                    cfg_t0_sideset };
    assign _409 = cfg_ctrl[0:0];
    assign _413 = { t0_pc,
                    _409,
                    t0_rx_level,
                    gnd,
                    t0_tx_level };
    assign _367 = t0_rx_level == _473;
    assign _368 = ~ _367;
    assign _405 = _368 ? _404 : _312;
    assign _362 = { _576,
                    cfg_t0_timeout_vector };
    assign _357 = { _460,
                    cfg_t0_threshold };
    assign _352 = { _552,
                    cfg_t0_in_base };
    assign _347 = { _576,
                    cfg_t0_set_cfg };
    assign _342 = { _576,
                    cfg_t0_out_cfg };
    assign _337 = { _576,
                    cfg_t0_start };
    assign _332 = { _552,
                    cfg_ctrl };
    always @* begin
        case (_326)
        0:
            _602 <= _312;
        1:
            _602 <= _312;
        2:
            _602 <= _312;
        3:
            _602 <= _312;
        4:
            _602 <= _312;
        5:
            _602 <= _312;
        6:
            _602 <= _312;
        7:
            _602 <= _312;
        8:
            _602 <= _312;
        9:
            _602 <= _312;
        10:
            _602 <= _312;
        11:
            _602 <= _312;
        12:
            _602 <= _312;
        13:
            _602 <= _312;
        14:
            _602 <= _312;
        15:
            _602 <= _312;
        16:
            _602 <= _312;
        17:
            _602 <= _312;
        18:
            _602 <= _312;
        19:
            _602 <= _312;
        20:
            _602 <= _312;
        21:
            _602 <= _312;
        22:
            _602 <= _312;
        23:
            _602 <= _312;
        24:
            _602 <= _312;
        25:
            _602 <= _312;
        26:
            _602 <= _312;
        27:
            _602 <= _312;
        28:
            _602 <= _312;
        29:
            _602 <= _312;
        30:
            _602 <= _312;
        31:
            _602 <= _312;
        32:
            _602 <= _312;
        33:
            _602 <= _312;
        34:
            _602 <= _312;
        35:
            _602 <= _312;
        36:
            _602 <= _312;
        37:
            _602 <= _312;
        38:
            _602 <= _312;
        39:
            _602 <= _312;
        40:
            _602 <= _312;
        41:
            _602 <= _312;
        42:
            _602 <= _312;
        43:
            _602 <= _312;
        44:
            _602 <= _312;
        45:
            _602 <= _312;
        46:
            _602 <= _312;
        47:
            _602 <= _312;
        48:
            _602 <= _312;
        49:
            _602 <= _312;
        50:
            _602 <= _312;
        51:
            _602 <= _312;
        52:
            _602 <= _312;
        53:
            _602 <= _312;
        54:
            _602 <= _312;
        55:
            _602 <= _312;
        56:
            _602 <= _312;
        57:
            _602 <= _312;
        58:
            _602 <= _312;
        59:
            _602 <= _312;
        60:
            _602 <= _312;
        61:
            _602 <= _312;
        62:
            _602 <= _312;
        63:
            _602 <= _312;
        64:
            _602 <= _332;
        65:
            _602 <= _337;
        66:
            _602 <= _342;
        67:
            _602 <= _347;
        68:
            _602 <= _352;
        69:
            _602 <= _357;
        70:
            _602 <= _362;
        71:
            _602 <= cfg_pin_modes;
        72:
            _602 <= _312;
        73:
            _602 <= _405;
        74:
            _602 <= _413;
        75:
            _602 <= cfg_t0_timeout;
        76:
            _602 <= _421;
        77:
            _602 <= cfg_t0_clkdiv;
        78:
            _602 <= _429;
        79:
            _602 <= _434;
        80:
            _602 <= _439;
        81:
            _602 <= _444;
        82:
            _602 <= _449;
        83:
            _602 <= _454;
        84:
            _602 <= _459;
        85:
            _602 <= _464;
        86:
            _602 <= _469;
        87:
            _602 <= _312;
        88:
            _602 <= _312;
        89:
            _602 <= _512;
        90:
            _602 <= _520;
        91:
            _602 <= cfg_t1_timeout;
        92:
            _602 <= _528;
        93:
            _602 <= cfg_t1_clkdiv;
        94:
            _602 <= _312;
        95:
            _602 <= _536;
        96:
            _602 <= _312;
        97:
            _602 <= cfg_t0_crc_poly_lo;
        98:
            _602 <= cfg_t0_crc_poly_hi;
        99:
            _602 <= cfg_t0_crc_init_lo;
        100:
            _602 <= cfg_t0_crc_init_hi;
        101:
            _602 <= _312;
        102:
            _602 <= _312;
        103:
            _602 <= cfg_smp_pre;
        104:
            _602 <= _556;
        105:
            _602 <= _561;
        106:
            _602 <= _566;
        107:
            _602 <= _77;
        108:
            _602 <= _571;
        109:
            _602 <= _575;
        110:
            _602 <= _580;
        111:
            _602 <= _589;
        112:
            _602 <= _312;
        113:
            _602 <= cfg_t1_crc_poly_lo;
        114:
            _602 <= cfg_t1_crc_poly_hi;
        115:
            _602 <= cfg_t1_crc_init_lo;
        116:
            _602 <= cfg_t1_crc_init_hi;
        default:
            _602 <= _312;
        endcase
    end
    assign _603 = _315 ? _602 : host_miso_shift;
    assign _604 = _310 ? _603 : host_miso_shift;
    assign _303 = 5'b01001;
    assign _304 = host_bit_count < _303;
    assign _305 = ~ _304;
    assign _298 = ~ host_cs_n_s2;
    assign _293 = ~ host_sck_s2;
    assign _297 = _293 & host_sck_prev;
    assign _299 = _297 & _298;
    assign _306 = _299 & _305;
    assign _608 = _306 ? _607 : _604;
    assign _609 = host_cs_n_s2 ? host_miso_shift : _608;
    assign _3 = _609;
    always @(posedge _146) begin
        if (_144)
            host_miso_shift <= _312;
        else
            host_miso_shift <= _3;
    end
    assign _4557 = host_miso_shift[15:15];
    assign _4556 = cfg_ctrl[0:0];
    assign _4554 = t0_rx_level == _473;
    assign _4555 = ~ _4554;
    assign _4551 = 3'b100;
    assign _4552 = t0_tx_level == _4551;
    assign _4550 = cfg_ctrl[1:1];
    assign _4548 = t1_rx_level == _473;
    assign _4549 = ~ _4548;
    assign _4542 = 2'b00;
    assign _4543 = { _4542,
                     _3375 };
    assign _2712 = ~ _2711;
    assign _2707 = ~ _2706;
    assign _2701 = 1'b1;
    assign _2702 = _1479 == _2701;
    assign _2700 = _1487 == _231;
    assign _2703 = _2700 & _2702;
    assign _2704 = ~ _2703;
    assign _2696 = 7'b1011000;
    assign _2697 = _618 == _2696;
    assign _2695 = _612 & _616;
    assign _2698 = _2695 & _2697;
    assign _2705 = _2698 & _2704;
    assign _2708 = _2705 & _2707;
    assign _4537 = ~ _2711;
    assign _4513 = { _4542,
                     _3192 };
    assign _377 = ~ _376;
    assign _4507 = _867 & _863;
    assign _4505 = ~ _376;
    assign _4503 = ~ _821;
    assign _4501 = _658 == _4551;
    assign _655 = 4'b0000;
    assign _4471 = 4'b0001;
    assign _4472 = t0_delay_left - _4471;
    assign _4466 = _4464[3:2];
    assign _4467 = { _4542,
                     _4466 };
    assign _4463 = 4'b0111;
    assign _4462 = 4'b1111;
    assign _4461 = _1674[0:0];
    assign _4464 = _4461 ? _4463 : _4462;
    assign _4460 = _1674[1:1];
    assign _4468 = _4460 ? _4467 : _4464;
    assign _4469 = _2086 & _4468;
    assign _864 = _863 & _376;
    assign _376 = t0_rx_level == _4551;
    assign _829 = ~ _821;
    assign _828 = _658 == _4551;
    assign _830 = _828 & _829;
    assign _831 = _830 & _376;
    assign _820 = _658 == _4551;
    assign _822 = _820 & _821;
    assign _825 = _822 & _824;
    assign _817 = ~ _816;
    assign _804 = ~ _803;
    assign _659 = 3'b001;
    assign _4454 = 16'b1111111111111111;
    assign _4444 = _132[5:0];
    assign _623 = _622[7:0];
    assign _619 = 7'b1000001;
    assign _620 = _618 == _619;
    assign _617 = _612 & _616;
    assign _621 = _617 & _620;
    assign _624 = _621 ? _623 : cfg_t0_start;
    assign _4 = _624;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_start <= _576;
        else
            cfg_t0_start <= _4;
    end
    assign _882 = cfg_t0_start[7:6];
    assign _876 = _132[1:0];
    assign _874 = 2'b11;
    assign _875 = _873 == _874;
    assign _877 = _875 ? _876 : t0_page;
    assign _872 = _658 == _951;
    assign _878 = _872 ? _877 : t0_page;
    assign _879 = _867 ? _878 : t0_page;
    assign _880 = _653 ? t0_page : _879;
    assign _881 = _647 ? t0_page : _880;
    assign _883 = _641 ? _882 : _881;
    assign _5 = _883;
    assign _6 = _5;
    always @(posedge _146) begin
        if (_144)
            t0_page <= _4542;
        else
            t0_page <= _6;
    end
    assign _4445 = { t0_page,
                     _4444 };
    assign _888 = _622[7:0];
    assign _885 = 7'b1000110;
    assign _886 = _618 == _885;
    assign _884 = _612 & _616;
    assign _887 = _884 & _886;
    assign _889 = _887 ? _888 : cfg_t0_timeout_vector;
    assign _7 = _889;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_timeout_vector <= _576;
        else
            cfg_t0_timeout_vector <= _7;
    end
    assign _4443 = _658 == _473;
    assign _4446 = _4443 ? _4445 : cfg_t0_timeout_vector;
    assign _4440 = 8'b00000001;
    assign _4441 = t0_pc + _4440;
    assign _897 = 16'b0000000000000001;
    assign _898 = _813 - _897;
    assign _899 = _896 ? _898 : t0_wait_count;
    assign _900 = _653 ? t0_wait_count : _899;
    assign _901 = _647 ? t0_wait_count : _900;
    assign _903 = _641 ? _312 : _901;
    assign _8 = _903;
    assign _9 = _8;
    always @(posedge _146) begin
        if (_144)
            t0_wait_count <= _312;
        else
            t0_wait_count <= _9;
    end
    assign _905 = 7'b1001011;
    assign _906 = _618 == _905;
    assign _904 = _612 & _616;
    assign _907 = _904 & _906;
    assign _908 = _907 ? _622 : cfg_t0_timeout;
    assign _10 = _908;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_timeout <= _312;
        else
            cfg_t0_timeout <= _10;
    end
    assign _895 = ~ _815;
    assign _892 = ~ _803;
    assign _891 = _658 == _659;
    assign _893 = _891 & _892;
    assign _894 = _893 & _806;
    assign _896 = _894 & _895;
    assign _910 = _896 ? _2701 : t0_waiting;
    assign _912 = _867 ? _606 : _910;
    assign _913 = _653 ? t0_waiting : _912;
    assign _914 = _647 ? t0_waiting : _913;
    assign _916 = _641 ? _606 : _914;
    assign _11 = _916;
    assign _12 = _11;
    always @(posedge _146) begin
        if (_144)
            t0_waiting <= _606;
        else
            t0_waiting <= _12;
    end
    assign _813 = t0_waiting ? t0_wait_count : cfg_t0_timeout;
    assign _815 = _813 == _312;
    assign _806 = _132[4:4];
    assign _816 = _806 & _815;
    assign _802 = _132[8:8];
    assign _800 = _792[7:7];
    assign _799 = _792[6:6];
    assign _798 = _792[5:5];
    assign _797 = _792[4:4];
    assign _796 = _792[3:3];
    assign _795 = _792[2:2];
    assign _794 = _792[1:1];
    assign _793 = _792[0:0];
    assign _661 = _132[7:5];
    always @* begin
        case (_661)
        0:
            _801 <= _793;
        1:
            _801 <= _794;
        2:
            _801 <= _795;
        3:
            _801 <= _796;
        4:
            _801 <= _797;
        5:
            _801 <= _798;
        6:
            _801 <= _799;
        default:
            _801 <= _800;
        endcase
    end
    assign _803 = _801 == _802;
    assign _4436 = ~ _803;
    assign _4435 = _658 == _659;
    assign _4437 = _4435 & _4436;
    assign _4438 = _4437 & _816;
    assign _4431 = t0_isr_count < cfg_t0_threshold;
    assign _4430 = t0_osr_count < cfg_t0_threshold;
    assign _4428 = t0_x == t0_y;
    assign _4429 = ~ _4428;
    assign _4425 = t0_y == _312;
    assign _4426 = ~ _4425;
    assign _4427 = ~ _4426;
    assign _4410 = t0_x - _897;
    assign _4407 = 3'b010;
    assign _4408 = _4374 == _4407;
    assign _4411 = _4408 ? _4410 : t0_x;
    assign _4404 = _4369 == _231;
    assign _4405 = _4404 ? _1042 : t0_x;
    assign _4399 = _942 == _473;
    assign _4400 = _4399 ? _1565 : t0_x;
    assign _4401 = _948 ? _4400 : t0_x;
    assign _4395 = _873 == _231;
    assign _4396 = _4395 ? _1706 : t0_x;
    assign _4355 = _4343 | _4350;
    assign _4354 = _4343 & _4350;
    assign _4353 = _4343 ^ _4350;
    assign _4352 = _4343 - _4350;
    assign _4348 = _132[3:0];
    assign _4347 = 12'b000000000000;
    assign _4349 = { _4347,
                     _4348 };
    assign _4345 = _132[3:2];
    always @* begin
        case (_4345)
        0:
            _4346 <= t0_x;
        1:
            _4346 <= t0_y;
        2:
            _4346 <= t0_isr;
        default:
            _4346 <= t0_osr;
        endcase
    end
    assign _4344 = _132[4:4];
    assign _4350 = _4344 ? _4349 : _4346;
    assign _4351 = _4343 + _4350;
    assign _4378 = t0_y - _897;
    assign _4376 = _4374 == _4551;
    assign _4379 = _4376 ? _4378 : t0_y;
    assign _4369 = _132[8:7];
    assign _4371 = _4369 == _234;
    assign _4372 = _4371 ? _1042 : t0_y;
    assign _1557 = cfg_t0_shift[4:4];
    assign _1558 = { _1557,
                     _1557 };
    assign _1559 = { _1558,
                     _1558 };
    assign _1560 = { _1559,
                     _1559 };
    assign _1561 = { _1560,
                     _1560 };
    assign _1562 = { _1561,
                     _1561 };
    assign _972 = 32'b00000000000000000000000000000000;
    assign _918 = 7'b1100011;
    assign _919 = _618 == _918;
    assign _917 = _612 & _616;
    assign _920 = _917 & _919;
    assign _921 = _920 ? _622 : cfg_t0_crc_init_lo;
    assign _13 = _921;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_crc_init_lo <= _312;
        else
            cfg_t0_crc_init_lo <= _13;
    end
    assign _923 = 7'b1100100;
    assign _924 = _618 == _923;
    assign _922 = _612 & _616;
    assign _925 = _922 & _924;
    assign _926 = _925 ? _622 : cfg_t0_crc_init_hi;
    assign _14 = _926;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_crc_init_hi <= _312;
        else
            cfg_t0_crc_init_hi <= _14;
    end
    assign _1203 = { cfg_t0_crc_init_hi,
                     cfg_t0_crc_init_lo };
    assign _1200 = t0_crc[31:16];
    assign _1201 = { _312,
                     _1200 };
    assign _1202 = _952 ? _1201 : _1197;
    assign _1204 = _950 ? _1203 : _1202;
    assign _1205 = _948 ? _1204 : _1197;
    assign _1198 = _658 == _709;
    assign _1206 = _1198 ? _1205 : _1197;
    assign _1186 = _1166[15:15];
    assign _1185 = _1166[14:14];
    assign _1184 = _1166[13:13];
    assign _1183 = _1166[12:12];
    assign _1182 = _1166[11:11];
    assign _1181 = _1166[10:10];
    assign _1180 = _1166[9:9];
    assign _1179 = _1166[8:8];
    assign _1178 = _1166[7:7];
    assign _1177 = _1166[6:6];
    assign _1176 = _1166[5:5];
    assign _1175 = _1166[4:4];
    assign _1174 = _1166[3:3];
    assign _1173 = _1166[2:2];
    assign _1172 = _1166[1:1];
    assign _1171 = _1166[0:0];
    assign _1168 = 5'b00001;
    assign _1169 = _857 - _1168;
    assign _1170 = _1169[3:0];
    always @* begin
        case (_1170)
        0:
            _1187 <= _1171;
        1:
            _1187 <= _1172;
        2:
            _1187 <= _1173;
        3:
            _1187 <= _1174;
        4:
            _1187 <= _1175;
        5:
            _1187 <= _1176;
        6:
            _1187 <= _1177;
        7:
            _1187 <= _1178;
        8:
            _1187 <= _1179;
        9:
            _1187 <= _1180;
        10:
            _1187 <= _1181;
        11:
            _1187 <= _1182;
        12:
            _1187 <= _1183;
        13:
            _1187 <= _1184;
        14:
            _1187 <= _1185;
        default:
            _1187 <= _1186;
        endcase
    end
    assign _1165 = _1164 & _1010;
    assign _1166 = _964 ? _1165 : _1042;
    assign _1167 = _1166[0:0];
    assign _981 = _964 ? _980 : _979;
    assign _1188 = _981 ? _1187 : _1167;
    assign _978 = t0_crc[0:0];
    assign _1189 = _978 ^ _1188;
    assign _1190 = { _1189,
                     _1189 };
    assign _1191 = { _1190,
                     _1190 };
    assign _1192 = { _1191,
                     _1191 };
    assign _1193 = { _1192,
                     _1192 };
    assign _1194 = { _1193,
                     _1193 };
    assign _928 = 7'b1100001;
    assign _929 = _618 == _928;
    assign _927 = _612 & _616;
    assign _930 = _927 & _929;
    assign _931 = _930 ? _622 : cfg_t0_crc_poly_lo;
    assign _15 = _931;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_crc_poly_lo <= _312;
        else
            cfg_t0_crc_poly_lo <= _15;
    end
    assign _933 = 7'b1100010;
    assign _934 = _618 == _933;
    assign _932 = _612 & _616;
    assign _935 = _932 & _934;
    assign _936 = _935 ? _622 : cfg_t0_crc_poly_hi;
    assign _16 = _936;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_crc_poly_hi <= _312;
        else
            cfg_t0_crc_poly_hi <= _16;
    end
    assign _977 = { cfg_t0_crc_poly_hi,
                    cfg_t0_crc_poly_lo };
    assign _1195 = _977 & _1194;
    assign _975 = t0_crc[31:1];
    assign _976 = { _606,
                    _975 };
    assign _1196 = _976 ^ _1195;
    assign _968 = _658 == _4407;
    assign _965 = 3'b011;
    assign _966 = _658 == _965;
    assign _964 = cfg_t0_shift[5:5];
    assign _969 = _964 ? _968 : _966;
    assign _951 = 3'b110;
    assign _952 = _945 == _951;
    assign _953 = _952 ? gnd : t0_crc_run;
    assign _950 = _942 == _951;
    assign _955 = _950 ? _2701 : _953;
    assign _956 = _948 ? _955 : t0_crc_run;
    assign _941 = _658 == _709;
    assign _957 = _941 ? _956 : t0_crc_run;
    assign _958 = _867 ? _957 : t0_crc_run;
    assign _959 = _653 ? t0_crc_run : _958;
    assign _960 = _647 ? t0_crc_run : _959;
    assign _962 = _641 ? _2701 : _960;
    assign _17 = _962;
    assign _18 = _17;
    always @(posedge _146) begin
        if (_144)
            t0_crc_run <= _606;
        else
            t0_crc_run <= _18;
    end
    assign _963 = _867 & t0_crc_run;
    assign _970 = _963 & _969;
    assign _1197 = _970 ? _1196 : t0_crc;
    assign _1207 = _867 ? _1206 : _1197;
    assign _1208 = _653 ? t0_crc : _1207;
    assign _1209 = _647 ? t0_crc : _1208;
    assign _1210 = _641 ? _1203 : _1209;
    assign _19 = _1210;
    assign _20 = _19;
    always @(posedge _146) begin
        if (_144)
            t0_crc <= _972;
        else
            t0_crc <= _20;
    end
    assign _1563 = t0_crc ^ _1562;
    assign _1564 = _1563[15:0];
    assign _788 = _787 & _786;
    assign _787 = pin_out[0:0];
    assign _786 = _681[0:0];
    assign _785 = cfg_pin_modes[1:0];
    always @* begin
        case (_785)
        0:
            _789 <= _786;
        1:
            _789 <= _787;
        2:
            _789 <= _788;
        default:
            _789 <= _786;
        endcase
    end
    assign _782 = 3'b111;
    assign _783 = _778 == _782;
    assign _784 = _662 & _783;
    assign _790 = _784 ? smp_strobe : _789;
    assign _778 = _663 + _664;
    assign _780 = _778 == _473;
    assign _781 = _662 & _780;
    assign _791 = _781 ? smp_data : _790;
    assign _774 = _773 & _772;
    assign _773 = pin_out[1:1];
    assign _772 = _681[1:1];
    assign _771 = cfg_pin_modes[3:2];
    always @* begin
        case (_771)
        0:
            _775 <= _772;
        1:
            _775 <= _773;
        2:
            _775 <= _774;
        default:
            _775 <= _772;
        endcase
    end
    assign _769 = _764 == _473;
    assign _770 = _662 & _769;
    assign _776 = _770 ? smp_strobe : _775;
    assign _764 = _663 + _664;
    assign _766 = _764 == _659;
    assign _767 = _662 & _766;
    assign _777 = _767 ? smp_data : _776;
    assign _760 = _759 & _758;
    assign _759 = pin_out[2:2];
    assign _758 = _681[2:2];
    assign _757 = cfg_pin_modes[5:4];
    always @* begin
        case (_757)
        0:
            _761 <= _758;
        1:
            _761 <= _759;
        2:
            _761 <= _760;
        default:
            _761 <= _758;
        endcase
    end
    assign _755 = _750 == _659;
    assign _756 = _662 & _755;
    assign _762 = _756 ? smp_strobe : _761;
    assign _750 = _663 + _664;
    assign _752 = _750 == _4407;
    assign _753 = _662 & _752;
    assign _763 = _753 ? smp_data : _762;
    assign _746 = _745 & _744;
    assign _745 = pin_out[3:3];
    assign _744 = _681[3:3];
    assign _743 = cfg_pin_modes[7:6];
    always @* begin
        case (_743)
        0:
            _747 <= _744;
        1:
            _747 <= _745;
        2:
            _747 <= _746;
        default:
            _747 <= _744;
        endcase
    end
    assign _741 = _736 == _4407;
    assign _742 = _662 & _741;
    assign _748 = _742 ? smp_strobe : _747;
    assign _736 = _663 + _664;
    assign _738 = _736 == _965;
    assign _739 = _662 & _738;
    assign _749 = _739 ? smp_data : _748;
    assign _732 = _731 & _730;
    assign _731 = pin_out[4:4];
    assign _730 = _681[4:4];
    assign _729 = cfg_pin_modes[9:8];
    always @* begin
        case (_729)
        0:
            _733 <= _730;
        1:
            _733 <= _731;
        2:
            _733 <= _732;
        default:
            _733 <= _730;
        endcase
    end
    assign _727 = _722 == _965;
    assign _728 = _662 & _727;
    assign _734 = _728 ? smp_strobe : _733;
    assign _722 = _663 + _664;
    assign _724 = _722 == _4551;
    assign _725 = _662 & _724;
    assign _735 = _725 ? smp_data : _734;
    assign _718 = _717 & _716;
    assign _717 = pin_out[5:5];
    assign _716 = _681[5:5];
    assign _715 = cfg_pin_modes[11:10];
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
    assign _713 = _708 == _4551;
    assign _714 = _662 & _713;
    assign _720 = _714 ? smp_strobe : _719;
    assign _709 = 3'b101;
    assign _708 = _663 + _664;
    assign _710 = _708 == _709;
    assign _711 = _662 & _710;
    assign _721 = _711 ? smp_data : _720;
    assign _704 = _703 & _702;
    assign _703 = pin_out[6:6];
    assign _702 = _681[6:6];
    assign _701 = cfg_pin_modes[13:12];
    always @* begin
        case (_701)
        0:
            _705 <= _702;
        1:
            _705 <= _703;
        2:
            _705 <= _704;
        default:
            _705 <= _702;
        endcase
    end
    assign _699 = _694 == _709;
    assign _700 = _662 & _699;
    assign _706 = _700 ? smp_strobe : _705;
    assign _694 = _663 + _664;
    assign _696 = _694 == _951;
    assign _697 = _662 & _696;
    assign _707 = _697 ? smp_data : _706;
    assign _1375 = _1374 ? _1368 : smp_data;
    assign _1368 = _1367 ? _1314 : smp_data;
    assign _1369 = _1364 ? _1333 : _1368;
    assign _1376 = _1215 ? _1375 : _1369;
    assign _1377 = _662 ? _1376 : _606;
    assign _21 = _1377;
    always @(posedge _146) begin
        if (_144)
            smp_data <= _606;
        else
            smp_data <= _21;
    end
    assign _1464 = _1374 ? _1367 : smp_strobe;
    assign _1362 = ~ _1361;
    assign _1363 = _1360 | _1362;
    assign _1364 = _1341 & _1363;
    assign _1361 = cfg_smp_ctrl[5:5];
    assign _1365 = ~ _1361;
    assign _1401 = _1374 ? _1360 : smp_synced;
    assign _1397 = _1390 == cfg_smp_sync;
    assign _1398 = _1341 & _1397;
    assign _1382 = _622[7:0];
    assign _1379 = 7'b1101110;
    assign _1380 = _618 == _1379;
    assign _1378 = _612 & _616;
    assign _1381 = _1378 & _1380;
    assign _1383 = _1381 ? _1382 : cfg_smp_sync;
    assign _22 = _1383;
    always @(posedge _146) begin
        if (_144)
            cfg_smp_sync <= _576;
        else
            cfg_smp_sync <= _22;
    end
    assign _1393 = _1374 ? _1388 : smp_history;
    assign _1389 = _1388[7:1];
    assign _1390 = { _1333,
                     _1389 };
    assign _1387 = _1351 ? _1356 : smp_history;
    assign _1388 = _1277 ? _1387 : _576;
    assign _1338 = ~ _1337;
    assign _1331 = _1329 == _1330;
    assign _1304 = _1302 == _473;
    assign _1305 = ~ _1304;
    assign _1306 = _1301 & _1305;
    assign _1332 = _1306 & _1331;
    assign _1339 = _1332 & _1338;
    assign _1340 = ~ _1339;
    assign _1341 = _1301 & _1340;
    assign _1391 = _1341 ? _1390 : _1388;
    assign _1392 = _1292 ? _1391 : _576;
    assign _1394 = _1215 ? _1393 : _1392;
    assign _1395 = _662 ? _1394 : _576;
    assign _23 = _1395;
    always @(posedge _146) begin
        if (_144)
            smp_history <= _576;
        else
            smp_history <= _23;
    end
    assign _1355 = smp_history[7:1];
    assign _1356 = { _1314,
                     _1355 };
    assign _1357 = _1356 == cfg_smp_sync;
    assign _1358 = _1351 & _1357;
    assign _1359 = smp_synced | _1358;
    assign _1360 = _1277 & _1359;
    assign _1399 = _1360 | _1398;
    assign _1400 = _1292 & _1399;
    assign _1402 = _1215 ? _1401 : _1400;
    assign _1403 = _662 ? _1402 : _606;
    assign _24 = _1403;
    always @(posedge _146) begin
        if (_144)
            smp_synced <= _606;
        else
            smp_synced <= _24;
    end
    assign _1366 = smp_synced | _1365;
    assign _1348 = ~ _1319;
    assign _1421 = _1374 ? _1329 : smp_run;
    assign _1416 = _1329 + _4471;
    assign _1330 = { gnd,
                     _1302 };
    assign _1413 = _1330 < _1329;
    assign _1414 = ~ _1413;
    assign _1417 = _1414 ? _1416 : _1329;
    assign _1336 = _1333 ^ _1335;
    assign _1337 = ~ _1336;
    assign _1418 = _1337 ? _1417 : _4471;
    assign _1325 = smp_run + _4471;
    assign _1321 = { gnd,
                     _1302 };
    assign _1322 = _1321 < smp_run;
    assign _1323 = ~ _1322;
    assign _1326 = _1323 ? _1325 : smp_run;
    assign _1407 = _1374 ? _1335 : smp_slevel;
    assign _1333 = smp_mid ^ _1313;
    assign _1334 = _1309 ? _1314 : smp_slevel;
    assign _1335 = _1277 & _1334;
    assign _1405 = _1301 ? _1333 : _1335;
    assign _1406 = _1292 & _1405;
    assign _1408 = _1215 ? _1407 : _1406;
    assign _1409 = _662 ? _1408 : _606;
    assign _25 = _1409;
    always @(posedge _146) begin
        if (_144)
            smp_slevel <= _606;
        else
            smp_slevel <= _25;
    end
    assign _1313 = cfg_smp_ctrl[4:4];
    assign _1314 = _1239 ^ _1313;
    assign _1318 = _1314 ^ smp_slevel;
    assign _1319 = ~ _1318;
    assign _1327 = _1319 ? _1326 : _4471;
    assign _1328 = _1309 ? _1327 : smp_run;
    assign _1329 = _1277 ? _1328 : _655;
    assign _1300 = _1298 == _1299;
    assign _1301 = _1292 & _1300;
    assign _1419 = _1301 ? _1418 : _1329;
    assign _1420 = _1292 ? _1419 : _655;
    assign _1422 = _1215 ? _1421 : _1420;
    assign _1423 = _662 ? _1422 : _655;
    assign _26 = _1423;
    always @(posedge _146) begin
        if (_144)
            smp_run <= _655;
        else
            smp_run <= _26;
    end
    assign _1346 = smp_run == _1321;
    assign _1302 = cfg_smp_pre[15:13];
    assign _1343 = _1302 == _473;
    assign _1344 = ~ _1343;
    assign _1345 = _1309 & _1344;
    assign _1347 = _1345 & _1346;
    assign _1349 = _1347 & _1348;
    assign _1350 = ~ _1349;
    assign _1299 = cfg_smp_time[9:5];
    assign _1308 = _1270 == _1299;
    assign _1276 = _1254 ? _1264 : smp_carrier;
    assign _1246 = 5'b00000;
    assign _1446 = _1374 ? _1270 : smp_phase;
    assign _1295 = _1270 + _1168;
    assign _1296 = _1275 ? _1270 : _1295;
    assign _1248 = cfg_smp_time[4:0];
    assign _1267 = smp_phase + _1168;
    assign _1268 = _1254 ? smp_phase : _1267;
    assign _1262 = smp_missed < _1256;
    assign _1263 = _1258 | _1262;
    assign _1436 = _1374 ? _1277 : smp_carrier;
    assign _1284 = smp_missed + _659;
    assign _1432 = _1374 ? _1287 : smp_missed;
    assign _1428 = _1287 + _659;
    assign _1425 = ~ _1280;
    assign _1426 = _1290 & _1425;
    assign _1429 = _1426 ? _1428 : _1287;
    assign _1431 = _1273 ? _473 : _1429;
    assign _1433 = _1215 ? _1432 : _1431;
    assign _1434 = _662 ? _1433 : _473;
    assign _27 = _1434;
    always @(posedge _146) begin
        if (_144)
            smp_missed <= _473;
        else
            smp_missed <= _27;
    end
    assign _1258 = _1256 == _782;
    assign _1281 = ~ _1258;
    assign _1282 = _1264 & _1281;
    assign _1285 = _1282 ? _1284 : smp_missed;
    assign _1287 = _1251 ? _473 : _1285;
    assign _1288 = _1287 < _1256;
    assign _1256 = cfg_smp_ctrl[8:6];
    assign _1280 = _1256 == _782;
    assign _1289 = _1280 | _1288;
    assign _1278 = _1275 & _1277;
    assign _1290 = _1278 & _1289;
    assign _1274 = _1270 < _1252;
    assign _1275 = ~ _1274;
    assign _1291 = _1275 ? _1290 : _1277;
    assign _1292 = _1273 | _1291;
    assign _1437 = _1215 ? _1436 : _1292;
    assign _1438 = _662 ? _1437 : _606;
    assign _28 = _1438;
    always @(posedge _146) begin
        if (_144)
            smp_carrier <= _606;
        else
            smp_carrier <= _28;
    end
    assign _573 = 15'b000000000000000;
    assign _1443 = _622[14:0];
    assign _1440 = 7'b1101101;
    assign _1441 = _618 == _1440;
    assign _1439 = _612 & _616;
    assign _1442 = _1439 & _1441;
    assign _1444 = _1442 ? _1443 : cfg_smp_time;
    assign _29 = _1444;
    always @(posedge _146) begin
        if (_144)
            cfg_smp_time <= _573;
        else
            cfg_smp_time <= _29;
    end
    assign _1252 = cfg_smp_time[14:10];
    assign _1253 = smp_phase < _1252;
    assign _1254 = ~ _1253;
    assign _1255 = _1254 & smp_carrier;
    assign _1264 = _1255 & _1263;
    assign _1265 = _1251 | _1264;
    assign _1270 = _1265 ? _1246 : _1268;
    assign _1271 = _1270 < _1248;
    assign _1272 = ~ _1271;
    assign _1240 = smp_mid ^ _1239;
    assign _1273 = _1240 & _1272;
    assign _1293 = _1273 | _1290;
    assign _1298 = _1293 ? _1246 : _1296;
    assign _1447 = _1215 ? _1446 : _1298;
    assign _1448 = _662 ? _1447 : _1246;
    assign _30 = _1448;
    always @(posedge _146) begin
        if (_144)
            smp_phase <= _1246;
        else
            smp_phase <= _30;
    end
    assign _1249 = smp_phase < _1248;
    assign _1250 = ~ _1249;
    assign _1451 = 10'b0000000001;
    assign _1452 = smp_pre + _1451;
    assign _1453 = _1452 < _1212;
    assign _1454 = ~ _1453;
    assign _1456 = _1454 ? _532 : _1452;
    assign _1457 = _1215 ? _1456 : _532;
    assign _1458 = _662 ? _1457 : _532;
    assign _31 = _1458;
    always @(posedge _146) begin
        if (_144)
            smp_pre <= _532;
        else
            smp_pre <= _31;
    end
    assign _1374 = smp_pre == _532;
    assign _1460 = _1374 ? _1239 : smp_last;
    assign _1223 = _122[7:7];
    assign _1222 = _122[6:6];
    assign _1221 = _122[5:5];
    assign _1220 = _122[4:4];
    assign _1219 = _122[3:3];
    assign _1218 = _122[2:2];
    assign _1217 = _122[1:1];
    assign _1216 = _122[0:0];
    always @* begin
        case (_663)
        0:
            _1224 <= _1216;
        1:
            _1224 <= _1217;
        2:
            _1224 <= _1218;
        3:
            _1224 <= _1219;
        4:
            _1224 <= _1220;
        5:
            _1224 <= _1221;
        6:
            _1224 <= _1222;
        default:
            _1224 <= _1223;
        endcase
    end
    always @(negedge _146) begin
        if (_144)
            smp_fall <= _606;
        else
            smp_fall <= _1224;
    end
    always @(posedge _146) begin
        if (_144)
            smp_mid <= _606;
        else
            smp_mid <= smp_fall;
    end
    assign _1461 = _1215 ? _1460 : smp_mid;
    assign _1462 = _662 ? _1461 : _606;
    assign _32 = _1462;
    always @(posedge _146) begin
        if (_144)
            smp_last <= _606;
        else
            smp_last <= _32;
    end
    assign _1238 = pins_sync2[7:7];
    assign _1237 = pins_sync2[6:6];
    assign _1236 = pins_sync2[5:5];
    assign _1235 = pins_sync2[4:4];
    assign _1234 = pins_sync2[3:3];
    assign _1233 = pins_sync2[2:2];
    assign _1232 = pins_sync2[1:1];
    assign _1231 = pins_sync2[0:0];
    always @* begin
        case (_663)
        0:
            _1239 <= _1231;
        1:
            _1239 <= _1232;
        2:
            _1239 <= _1233;
        3:
            _1239 <= _1234;
        4:
            _1239 <= _1235;
        5:
            _1239 <= _1236;
        6:
            _1239 <= _1237;
        default:
            _1239 <= _1238;
        endcase
    end
    assign _1244 = _1239 ^ smp_last;
    assign _1251 = _1244 & _1250;
    assign _1277 = _1251 | _1276;
    assign _1309 = _1277 & _1308;
    assign _1351 = _1309 & _1350;
    assign _1367 = _1351 & _1366;
    assign _1463 = _1367 | _1364;
    assign _1212 = cfg_smp_pre[9:0];
    assign _1214 = _1212 == _532;
    assign _1215 = ~ _1214;
    assign _1465 = _1215 ? _1464 : _1463;
    assign _1466 = _662 & _1465;
    assign _33 = _1466;
    always @(posedge _146) begin
        if (_144)
            smp_strobe <= _606;
        else
            smp_strobe <= _33;
    end
    assign _684 = _683 & _682;
    assign _164 = 8'b11111111;
    assign _4299 = _4172[7:7];
    assign _4298 = _4172[6:6];
    assign _4297 = _4172[5:5];
    assign _4296 = _4172[4:4];
    assign _4295 = _4172[3:3];
    assign _4294 = _4172[2:2];
    assign _4293 = _4172[1:1];
    assign _4292 = _4172[0:0];
    always @* begin
        case (_4286)
        0:
            _4300 <= _4292;
        1:
            _4300 <= _4293;
        2:
            _4300 <= _4294;
        3:
            _4300 <= _4295;
        4:
            _4300 <= _4296;
        5:
            _4300 <= _4297;
        6:
            _4300 <= _4298;
        default:
            _4300 <= _4299;
        endcase
    end
    assign _4291 = _4153[0:0];
    assign _4289 = { _4542,
                     _3714 };
    assign _4286 = _473 - _3750;
    assign _4287 = { gnd,
                     _4286 };
    assign _4290 = _4287 < _4289;
    assign _4301 = _4290 ? _4300 : _4291;
    assign _4282 = _4172[7:7];
    assign _4281 = _4172[6:6];
    assign _4280 = _4172[5:5];
    assign _4279 = _4172[4:4];
    assign _4278 = _4172[3:3];
    assign _4277 = _4172[2:2];
    assign _4276 = _4172[1:1];
    assign _4275 = _4172[0:0];
    always @* begin
        case (_4269)
        0:
            _4283 <= _4275;
        1:
            _4283 <= _4276;
        2:
            _4283 <= _4277;
        3:
            _4283 <= _4278;
        4:
            _4283 <= _4279;
        5:
            _4283 <= _4280;
        6:
            _4283 <= _4281;
        default:
            _4283 <= _4282;
        endcase
    end
    assign _4274 = _4153[1:1];
    assign _4272 = { _4542,
                     _3714 };
    assign _4269 = _659 - _3750;
    assign _4270 = { gnd,
                     _4269 };
    assign _4273 = _4270 < _4272;
    assign _4284 = _4273 ? _4283 : _4274;
    assign _4265 = _4172[7:7];
    assign _4264 = _4172[6:6];
    assign _4263 = _4172[5:5];
    assign _4262 = _4172[4:4];
    assign _4261 = _4172[3:3];
    assign _4260 = _4172[2:2];
    assign _4259 = _4172[1:1];
    assign _4258 = _4172[0:0];
    always @* begin
        case (_4252)
        0:
            _4266 <= _4258;
        1:
            _4266 <= _4259;
        2:
            _4266 <= _4260;
        3:
            _4266 <= _4261;
        4:
            _4266 <= _4262;
        5:
            _4266 <= _4263;
        6:
            _4266 <= _4264;
        default:
            _4266 <= _4265;
        endcase
    end
    assign _4257 = _4153[2:2];
    assign _4255 = { _4542,
                     _3714 };
    assign _4252 = _4407 - _3750;
    assign _4253 = { gnd,
                     _4252 };
    assign _4256 = _4253 < _4255;
    assign _4267 = _4256 ? _4266 : _4257;
    assign _4248 = _4172[7:7];
    assign _4247 = _4172[6:6];
    assign _4246 = _4172[5:5];
    assign _4245 = _4172[4:4];
    assign _4244 = _4172[3:3];
    assign _4243 = _4172[2:2];
    assign _4242 = _4172[1:1];
    assign _4241 = _4172[0:0];
    always @* begin
        case (_4235)
        0:
            _4249 <= _4241;
        1:
            _4249 <= _4242;
        2:
            _4249 <= _4243;
        3:
            _4249 <= _4244;
        4:
            _4249 <= _4245;
        5:
            _4249 <= _4246;
        6:
            _4249 <= _4247;
        default:
            _4249 <= _4248;
        endcase
    end
    assign _4240 = _4153[3:3];
    assign _4238 = { _4542,
                     _3714 };
    assign _4235 = _965 - _3750;
    assign _4236 = { gnd,
                     _4235 };
    assign _4239 = _4236 < _4238;
    assign _4250 = _4239 ? _4249 : _4240;
    assign _4231 = _4172[7:7];
    assign _4230 = _4172[6:6];
    assign _4229 = _4172[5:5];
    assign _4228 = _4172[4:4];
    assign _4227 = _4172[3:3];
    assign _4226 = _4172[2:2];
    assign _4225 = _4172[1:1];
    assign _4224 = _4172[0:0];
    always @* begin
        case (_4218)
        0:
            _4232 <= _4224;
        1:
            _4232 <= _4225;
        2:
            _4232 <= _4226;
        3:
            _4232 <= _4227;
        4:
            _4232 <= _4228;
        5:
            _4232 <= _4229;
        6:
            _4232 <= _4230;
        default:
            _4232 <= _4231;
        endcase
    end
    assign _4223 = _4153[4:4];
    assign _4221 = { _4542,
                     _3714 };
    assign _4218 = _4551 - _3750;
    assign _4219 = { gnd,
                     _4218 };
    assign _4222 = _4219 < _4221;
    assign _4233 = _4222 ? _4232 : _4223;
    assign _4214 = _4172[7:7];
    assign _4213 = _4172[6:6];
    assign _4212 = _4172[5:5];
    assign _4211 = _4172[4:4];
    assign _4210 = _4172[3:3];
    assign _4209 = _4172[2:2];
    assign _4208 = _4172[1:1];
    assign _4207 = _4172[0:0];
    always @* begin
        case (_4201)
        0:
            _4215 <= _4207;
        1:
            _4215 <= _4208;
        2:
            _4215 <= _4209;
        3:
            _4215 <= _4210;
        4:
            _4215 <= _4211;
        5:
            _4215 <= _4212;
        6:
            _4215 <= _4213;
        default:
            _4215 <= _4214;
        endcase
    end
    assign _4206 = _4153[5:5];
    assign _4204 = { _4542,
                     _3714 };
    assign _4201 = _709 - _3750;
    assign _4202 = { gnd,
                     _4201 };
    assign _4205 = _4202 < _4204;
    assign _4216 = _4205 ? _4215 : _4206;
    assign _4197 = _4172[7:7];
    assign _4196 = _4172[6:6];
    assign _4195 = _4172[5:5];
    assign _4194 = _4172[4:4];
    assign _4193 = _4172[3:3];
    assign _4192 = _4172[2:2];
    assign _4191 = _4172[1:1];
    assign _4190 = _4172[0:0];
    always @* begin
        case (_4184)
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
    assign _4189 = _4153[6:6];
    assign _4187 = { _4542,
                     _3714 };
    assign _4184 = _951 - _3750;
    assign _4185 = { gnd,
                     _4184 };
    assign _4188 = _4185 < _4187;
    assign _4199 = _4188 ? _4198 : _4189;
    assign _4180 = _4172[7:7];
    assign _4179 = _4172[6:6];
    assign _4178 = _4172[5:5];
    assign _4177 = _4172[4:4];
    assign _4176 = _4172[3:3];
    assign _4175 = _4172[2:2];
    assign _4174 = _4172[1:1];
    assign _4167 = _4165[3:2];
    assign _4168 = { _4542,
                     _4167 };
    assign _4163 = _3713[3:1];
    assign _4164 = { _606,
                     _4163 };
    assign _4161 = _4158[0:0];
    assign _4165 = _4161 ? _4164 : _3713;
    assign _4160 = _4158[1:1];
    assign _4169 = _4160 ? _4168 : _4165;
    assign _4157 = { gnd,
                     _3714 };
    assign _4158 = _4551 - _4157;
    assign _4159 = _4158[2:2];
    assign _4171 = _4159 ? _655 : _4169;
    assign _4172 = { _655,
                     _4171 };
    assign _4173 = _4172[0:0];
    always @* begin
        case (_3751)
        0:
            _4181 <= _4173;
        1:
            _4181 <= _4174;
        2:
            _4181 <= _4175;
        3:
            _4181 <= _4176;
        4:
            _4181 <= _4177;
        5:
            _4181 <= _4178;
        6:
            _4181 <= _4179;
        default:
            _4181 <= _4180;
        endcase
    end
    assign _4149 = _2522[7:7];
    assign _4148 = _2522[6:6];
    assign _4147 = _2522[5:5];
    assign _4146 = _2522[4:4];
    assign _4145 = _2522[3:3];
    assign _4144 = _2522[2:2];
    assign _4143 = _2522[1:1];
    assign _4142 = _2522[0:0];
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
    assign _4141 = _43[0:0];
    assign _4138 = _473 - _3901;
    assign _4139 = { _4542,
                     _4138 };
    assign _4140 = _4139 < _2337;
    assign _4151 = _4140 ? _4150 : _4141;
    assign _4133 = _2522[7:7];
    assign _4132 = _2522[6:6];
    assign _4131 = _2522[5:5];
    assign _4130 = _2522[4:4];
    assign _4129 = _2522[3:3];
    assign _4128 = _2522[2:2];
    assign _4127 = _2522[1:1];
    assign _4126 = _2522[0:0];
    always @* begin
        case (_4122)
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
    assign _4125 = _43[1:1];
    assign _4122 = _659 - _3901;
    assign _4123 = { _4542,
                     _4122 };
    assign _4124 = _4123 < _2337;
    assign _4135 = _4124 ? _4134 : _4125;
    assign _4117 = _2522[7:7];
    assign _4116 = _2522[6:6];
    assign _4115 = _2522[5:5];
    assign _4114 = _2522[4:4];
    assign _4113 = _2522[3:3];
    assign _4112 = _2522[2:2];
    assign _4111 = _2522[1:1];
    assign _4110 = _2522[0:0];
    always @* begin
        case (_4106)
        0:
            _4118 <= _4110;
        1:
            _4118 <= _4111;
        2:
            _4118 <= _4112;
        3:
            _4118 <= _4113;
        4:
            _4118 <= _4114;
        5:
            _4118 <= _4115;
        6:
            _4118 <= _4116;
        default:
            _4118 <= _4117;
        endcase
    end
    assign _4109 = _43[2:2];
    assign _4106 = _4407 - _3901;
    assign _4107 = { _4542,
                     _4106 };
    assign _4108 = _4107 < _2337;
    assign _4119 = _4108 ? _4118 : _4109;
    assign _4101 = _2522[7:7];
    assign _4100 = _2522[6:6];
    assign _4099 = _2522[5:5];
    assign _4098 = _2522[4:4];
    assign _4097 = _2522[3:3];
    assign _4096 = _2522[2:2];
    assign _4095 = _2522[1:1];
    assign _4094 = _2522[0:0];
    always @* begin
        case (_4090)
        0:
            _4102 <= _4094;
        1:
            _4102 <= _4095;
        2:
            _4102 <= _4096;
        3:
            _4102 <= _4097;
        4:
            _4102 <= _4098;
        5:
            _4102 <= _4099;
        6:
            _4102 <= _4100;
        default:
            _4102 <= _4101;
        endcase
    end
    assign _4093 = _43[3:3];
    assign _4090 = _965 - _3901;
    assign _4091 = { _4542,
                     _4090 };
    assign _4092 = _4091 < _2337;
    assign _4103 = _4092 ? _4102 : _4093;
    assign _4085 = _2522[7:7];
    assign _4084 = _2522[6:6];
    assign _4083 = _2522[5:5];
    assign _4082 = _2522[4:4];
    assign _4081 = _2522[3:3];
    assign _4080 = _2522[2:2];
    assign _4079 = _2522[1:1];
    assign _4078 = _2522[0:0];
    always @* begin
        case (_4074)
        0:
            _4086 <= _4078;
        1:
            _4086 <= _4079;
        2:
            _4086 <= _4080;
        3:
            _4086 <= _4081;
        4:
            _4086 <= _4082;
        5:
            _4086 <= _4083;
        6:
            _4086 <= _4084;
        default:
            _4086 <= _4085;
        endcase
    end
    assign _4077 = _43[4:4];
    assign _4074 = _4551 - _3901;
    assign _4075 = { _4542,
                     _4074 };
    assign _4076 = _4075 < _2337;
    assign _4087 = _4076 ? _4086 : _4077;
    assign _4069 = _2522[7:7];
    assign _4068 = _2522[6:6];
    assign _4067 = _2522[5:5];
    assign _4066 = _2522[4:4];
    assign _4065 = _2522[3:3];
    assign _4064 = _2522[2:2];
    assign _4063 = _2522[1:1];
    assign _4062 = _2522[0:0];
    always @* begin
        case (_4058)
        0:
            _4070 <= _4062;
        1:
            _4070 <= _4063;
        2:
            _4070 <= _4064;
        3:
            _4070 <= _4065;
        4:
            _4070 <= _4066;
        5:
            _4070 <= _4067;
        6:
            _4070 <= _4068;
        default:
            _4070 <= _4069;
        endcase
    end
    assign _4061 = _43[5:5];
    assign _4058 = _709 - _3901;
    assign _4059 = { _4542,
                     _4058 };
    assign _4060 = _4059 < _2337;
    assign _4071 = _4060 ? _4070 : _4061;
    assign _4053 = _2522[7:7];
    assign _4052 = _2522[6:6];
    assign _4051 = _2522[5:5];
    assign _4050 = _2522[4:4];
    assign _4049 = _2522[3:3];
    assign _4048 = _2522[2:2];
    assign _4047 = _2522[1:1];
    assign _4046 = _2522[0:0];
    always @* begin
        case (_4042)
        0:
            _4054 <= _4046;
        1:
            _4054 <= _4047;
        2:
            _4054 <= _4048;
        3:
            _4054 <= _4049;
        4:
            _4054 <= _4050;
        5:
            _4054 <= _4051;
        6:
            _4054 <= _4052;
        default:
            _4054 <= _4053;
        endcase
    end
    assign _4045 = _43[6:6];
    assign _4042 = _951 - _3901;
    assign _4043 = { _4542,
                     _4042 };
    assign _4044 = _4043 < _2337;
    assign _4055 = _4044 ? _4054 : _4045;
    assign _4037 = _2522[7:7];
    assign _4036 = _2522[6:6];
    assign _4035 = _2522[5:5];
    assign _4034 = _2522[4:4];
    assign _4033 = _2522[3:3];
    assign _4032 = _2522[2:2];
    assign _4031 = _2522[1:1];
    assign _4030 = _2522[0:0];
    always @* begin
        case (_4026)
        0:
            _4038 <= _4030;
        1:
            _4038 <= _4031;
        2:
            _4038 <= _4032;
        3:
            _4038 <= _4033;
        4:
            _4038 <= _4034;
        5:
            _4038 <= _4035;
        6:
            _4038 <= _4036;
        default:
            _4038 <= _4037;
        endcase
    end
    assign _4029 = _43[7:7];
    assign _4026 = _782 - _3901;
    assign _4027 = { _4542,
                     _4026 };
    assign _4028 = _4027 < _2337;
    assign _4039 = _4028 ? _4038 : _4029;
    assign _4152 = { _4039,
                     _4055,
                     _4071,
                     _4087,
                     _4103,
                     _4119,
                     _4135,
                     _4151 };
    assign _4019 = _3448[7:7];
    assign _4018 = _3448[6:6];
    assign _4017 = _3448[5:5];
    assign _4016 = _3448[4:4];
    assign _4015 = _3448[3:3];
    assign _4014 = _3448[2:2];
    assign _4013 = _3448[1:1];
    assign _4012 = _3448[0:0];
    always @* begin
        case (_4008)
        0:
            _4020 <= _4012;
        1:
            _4020 <= _4013;
        2:
            _4020 <= _4014;
        3:
            _4020 <= _4015;
        4:
            _4020 <= _4016;
        5:
            _4020 <= _4017;
        6:
            _4020 <= _4018;
        default:
            _4020 <= _4019;
        endcase
    end
    assign _4011 = _43[0:0];
    assign _4008 = _473 - _3901;
    assign _4009 = { gnd,
                     _4008 };
    assign _4010 = _4009 < _3904;
    assign _4021 = _4010 ? _4020 : _4011;
    assign _4004 = _3448[7:7];
    assign _4003 = _3448[6:6];
    assign _4002 = _3448[5:5];
    assign _4001 = _3448[4:4];
    assign _4000 = _3448[3:3];
    assign _3999 = _3448[2:2];
    assign _3998 = _3448[1:1];
    assign _3997 = _3448[0:0];
    always @* begin
        case (_3993)
        0:
            _4005 <= _3997;
        1:
            _4005 <= _3998;
        2:
            _4005 <= _3999;
        3:
            _4005 <= _4000;
        4:
            _4005 <= _4001;
        5:
            _4005 <= _4002;
        6:
            _4005 <= _4003;
        default:
            _4005 <= _4004;
        endcase
    end
    assign _3996 = _43[1:1];
    assign _3993 = _659 - _3901;
    assign _3994 = { gnd,
                     _3993 };
    assign _3995 = _3994 < _3904;
    assign _4006 = _3995 ? _4005 : _3996;
    assign _3989 = _3448[7:7];
    assign _3988 = _3448[6:6];
    assign _3987 = _3448[5:5];
    assign _3986 = _3448[4:4];
    assign _3985 = _3448[3:3];
    assign _3984 = _3448[2:2];
    assign _3983 = _3448[1:1];
    assign _3982 = _3448[0:0];
    always @* begin
        case (_3978)
        0:
            _3990 <= _3982;
        1:
            _3990 <= _3983;
        2:
            _3990 <= _3984;
        3:
            _3990 <= _3985;
        4:
            _3990 <= _3986;
        5:
            _3990 <= _3987;
        6:
            _3990 <= _3988;
        default:
            _3990 <= _3989;
        endcase
    end
    assign _3981 = _43[2:2];
    assign _3978 = _4407 - _3901;
    assign _3979 = { gnd,
                     _3978 };
    assign _3980 = _3979 < _3904;
    assign _3991 = _3980 ? _3990 : _3981;
    assign _3974 = _3448[7:7];
    assign _3973 = _3448[6:6];
    assign _3972 = _3448[5:5];
    assign _3971 = _3448[4:4];
    assign _3970 = _3448[3:3];
    assign _3969 = _3448[2:2];
    assign _3968 = _3448[1:1];
    assign _3967 = _3448[0:0];
    always @* begin
        case (_3963)
        0:
            _3975 <= _3967;
        1:
            _3975 <= _3968;
        2:
            _3975 <= _3969;
        3:
            _3975 <= _3970;
        4:
            _3975 <= _3971;
        5:
            _3975 <= _3972;
        6:
            _3975 <= _3973;
        default:
            _3975 <= _3974;
        endcase
    end
    assign _3966 = _43[3:3];
    assign _3963 = _965 - _3901;
    assign _3964 = { gnd,
                     _3963 };
    assign _3965 = _3964 < _3904;
    assign _3976 = _3965 ? _3975 : _3966;
    assign _3959 = _3448[7:7];
    assign _3958 = _3448[6:6];
    assign _3957 = _3448[5:5];
    assign _3956 = _3448[4:4];
    assign _3955 = _3448[3:3];
    assign _3954 = _3448[2:2];
    assign _3953 = _3448[1:1];
    assign _3952 = _3448[0:0];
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
    assign _3951 = _43[4:4];
    assign _3948 = _4551 - _3901;
    assign _3949 = { gnd,
                     _3948 };
    assign _3950 = _3949 < _3904;
    assign _3961 = _3950 ? _3960 : _3951;
    assign _3944 = _3448[7:7];
    assign _3943 = _3448[6:6];
    assign _3942 = _3448[5:5];
    assign _3941 = _3448[4:4];
    assign _3940 = _3448[3:3];
    assign _3939 = _3448[2:2];
    assign _3938 = _3448[1:1];
    assign _3937 = _3448[0:0];
    always @* begin
        case (_3933)
        0:
            _3945 <= _3937;
        1:
            _3945 <= _3938;
        2:
            _3945 <= _3939;
        3:
            _3945 <= _3940;
        4:
            _3945 <= _3941;
        5:
            _3945 <= _3942;
        6:
            _3945 <= _3943;
        default:
            _3945 <= _3944;
        endcase
    end
    assign _3936 = _43[5:5];
    assign _3933 = _709 - _3901;
    assign _3934 = { gnd,
                     _3933 };
    assign _3935 = _3934 < _3904;
    assign _3946 = _3935 ? _3945 : _3936;
    assign _3929 = _3448[7:7];
    assign _3928 = _3448[6:6];
    assign _3927 = _3448[5:5];
    assign _3926 = _3448[4:4];
    assign _3925 = _3448[3:3];
    assign _3924 = _3448[2:2];
    assign _3923 = _3448[1:1];
    assign _3922 = _3448[0:0];
    always @* begin
        case (_3918)
        0:
            _3930 <= _3922;
        1:
            _3930 <= _3923;
        2:
            _3930 <= _3924;
        3:
            _3930 <= _3925;
        4:
            _3930 <= _3926;
        5:
            _3930 <= _3927;
        6:
            _3930 <= _3928;
        default:
            _3930 <= _3929;
        endcase
    end
    assign _3921 = _43[6:6];
    assign _3918 = _951 - _3901;
    assign _3919 = { gnd,
                     _3918 };
    assign _3920 = _3919 < _3904;
    assign _3931 = _3920 ? _3930 : _3921;
    assign _3914 = _3448[7:7];
    assign _3913 = _3448[6:6];
    assign _3912 = _3448[5:5];
    assign _3911 = _3448[4:4];
    assign _3910 = _3448[3:3];
    assign _3909 = _3448[2:2];
    assign _3908 = _3448[1:1];
    assign _3907 = _3448[0:0];
    always @* begin
        case (_3902)
        0:
            _3915 <= _3907;
        1:
            _3915 <= _3908;
        2:
            _3915 <= _3909;
        3:
            _3915 <= _3910;
        4:
            _3915 <= _3911;
        5:
            _3915 <= _3912;
        6:
            _3915 <= _3913;
        default:
            _3915 <= _3914;
        endcase
    end
    assign _3906 = _43[7:7];
    assign _3904 = cfg_t1_out_cfg[7:4];
    assign _447 = 8'b00010000;
    assign _1471 = _622[7:0];
    assign _1468 = 7'b1010010;
    assign _1469 = _618 == _1468;
    assign _1467 = _612 & _616;
    assign _1470 = _1467 & _1469;
    assign _1472 = _1470 ? _1471 : cfg_t1_out_cfg;
    assign _34 = _1472;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_out_cfg <= _447;
        else
            cfg_t1_out_cfg <= _34;
    end
    assign _3901 = cfg_t1_out_cfg[2:0];
    assign _3902 = _782 - _3901;
    assign _3903 = { gnd,
                     _3902 };
    assign _3905 = _3903 < _3904;
    assign _3916 = _3905 ? _3915 : _3906;
    assign _4022 = { _3916,
                     _3931,
                     _3946,
                     _3961,
                     _3976,
                     _3991,
                     _4006,
                     _4021 };
    assign _3895 = _3611[7:7];
    assign _3894 = _3611[6:6];
    assign _3893 = _3611[5:5];
    assign _3892 = _3611[4:4];
    assign _3891 = _3611[3:3];
    assign _3890 = _3611[2:2];
    assign _3889 = _3611[1:1];
    assign _3888 = _3611[0:0];
    always @* begin
        case (_3884)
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
    assign _3887 = _43[0:0];
    assign _3884 = _473 - _3777;
    assign _3885 = { gnd,
                     _3884 };
    assign _3886 = _3885 < _3780;
    assign _3897 = _3886 ? _3896 : _3887;
    assign _3880 = _3611[7:7];
    assign _3879 = _3611[6:6];
    assign _3878 = _3611[5:5];
    assign _3877 = _3611[4:4];
    assign _3876 = _3611[3:3];
    assign _3875 = _3611[2:2];
    assign _3874 = _3611[1:1];
    assign _3873 = _3611[0:0];
    always @* begin
        case (_3869)
        0:
            _3881 <= _3873;
        1:
            _3881 <= _3874;
        2:
            _3881 <= _3875;
        3:
            _3881 <= _3876;
        4:
            _3881 <= _3877;
        5:
            _3881 <= _3878;
        6:
            _3881 <= _3879;
        default:
            _3881 <= _3880;
        endcase
    end
    assign _3872 = _43[1:1];
    assign _3869 = _659 - _3777;
    assign _3870 = { gnd,
                     _3869 };
    assign _3871 = _3870 < _3780;
    assign _3882 = _3871 ? _3881 : _3872;
    assign _3865 = _3611[7:7];
    assign _3864 = _3611[6:6];
    assign _3863 = _3611[5:5];
    assign _3862 = _3611[4:4];
    assign _3861 = _3611[3:3];
    assign _3860 = _3611[2:2];
    assign _3859 = _3611[1:1];
    assign _3858 = _3611[0:0];
    always @* begin
        case (_3854)
        0:
            _3866 <= _3858;
        1:
            _3866 <= _3859;
        2:
            _3866 <= _3860;
        3:
            _3866 <= _3861;
        4:
            _3866 <= _3862;
        5:
            _3866 <= _3863;
        6:
            _3866 <= _3864;
        default:
            _3866 <= _3865;
        endcase
    end
    assign _3857 = _43[2:2];
    assign _3854 = _4407 - _3777;
    assign _3855 = { gnd,
                     _3854 };
    assign _3856 = _3855 < _3780;
    assign _3867 = _3856 ? _3866 : _3857;
    assign _3850 = _3611[7:7];
    assign _3849 = _3611[6:6];
    assign _3848 = _3611[5:5];
    assign _3847 = _3611[4:4];
    assign _3846 = _3611[3:3];
    assign _3845 = _3611[2:2];
    assign _3844 = _3611[1:1];
    assign _3843 = _3611[0:0];
    always @* begin
        case (_3839)
        0:
            _3851 <= _3843;
        1:
            _3851 <= _3844;
        2:
            _3851 <= _3845;
        3:
            _3851 <= _3846;
        4:
            _3851 <= _3847;
        5:
            _3851 <= _3848;
        6:
            _3851 <= _3849;
        default:
            _3851 <= _3850;
        endcase
    end
    assign _3842 = _43[3:3];
    assign _3839 = _965 - _3777;
    assign _3840 = { gnd,
                     _3839 };
    assign _3841 = _3840 < _3780;
    assign _3852 = _3841 ? _3851 : _3842;
    assign _3835 = _3611[7:7];
    assign _3834 = _3611[6:6];
    assign _3833 = _3611[5:5];
    assign _3832 = _3611[4:4];
    assign _3831 = _3611[3:3];
    assign _3830 = _3611[2:2];
    assign _3829 = _3611[1:1];
    assign _3828 = _3611[0:0];
    always @* begin
        case (_3824)
        0:
            _3836 <= _3828;
        1:
            _3836 <= _3829;
        2:
            _3836 <= _3830;
        3:
            _3836 <= _3831;
        4:
            _3836 <= _3832;
        5:
            _3836 <= _3833;
        6:
            _3836 <= _3834;
        default:
            _3836 <= _3835;
        endcase
    end
    assign _3827 = _43[4:4];
    assign _3824 = _4551 - _3777;
    assign _3825 = { gnd,
                     _3824 };
    assign _3826 = _3825 < _3780;
    assign _3837 = _3826 ? _3836 : _3827;
    assign _3820 = _3611[7:7];
    assign _3819 = _3611[6:6];
    assign _3818 = _3611[5:5];
    assign _3817 = _3611[4:4];
    assign _3816 = _3611[3:3];
    assign _3815 = _3611[2:2];
    assign _3814 = _3611[1:1];
    assign _3813 = _3611[0:0];
    always @* begin
        case (_3809)
        0:
            _3821 <= _3813;
        1:
            _3821 <= _3814;
        2:
            _3821 <= _3815;
        3:
            _3821 <= _3816;
        4:
            _3821 <= _3817;
        5:
            _3821 <= _3818;
        6:
            _3821 <= _3819;
        default:
            _3821 <= _3820;
        endcase
    end
    assign _3812 = _43[5:5];
    assign _3809 = _709 - _3777;
    assign _3810 = { gnd,
                     _3809 };
    assign _3811 = _3810 < _3780;
    assign _3822 = _3811 ? _3821 : _3812;
    assign _3805 = _3611[7:7];
    assign _3804 = _3611[6:6];
    assign _3803 = _3611[5:5];
    assign _3802 = _3611[4:4];
    assign _3801 = _3611[3:3];
    assign _3800 = _3611[2:2];
    assign _3799 = _3611[1:1];
    assign _3798 = _3611[0:0];
    always @* begin
        case (_3794)
        0:
            _3806 <= _3798;
        1:
            _3806 <= _3799;
        2:
            _3806 <= _3800;
        3:
            _3806 <= _3801;
        4:
            _3806 <= _3802;
        5:
            _3806 <= _3803;
        6:
            _3806 <= _3804;
        default:
            _3806 <= _3805;
        endcase
    end
    assign _3797 = _43[6:6];
    assign _3794 = _951 - _3777;
    assign _3795 = { gnd,
                     _3794 };
    assign _3796 = _3795 < _3780;
    assign _3807 = _3796 ? _3806 : _3797;
    assign _3790 = _3611[7:7];
    assign _3789 = _3611[6:6];
    assign _3788 = _3611[5:5];
    assign _3787 = _3611[4:4];
    assign _3786 = _3611[3:3];
    assign _3785 = _3611[2:2];
    assign _3784 = _3611[1:1];
    assign _3783 = _3611[0:0];
    always @* begin
        case (_3778)
        0:
            _3791 <= _3783;
        1:
            _3791 <= _3784;
        2:
            _3791 <= _3785;
        3:
            _3791 <= _3786;
        4:
            _3791 <= _3787;
        5:
            _3791 <= _3788;
        6:
            _3791 <= _3789;
        default:
            _3791 <= _3790;
        endcase
    end
    assign _3782 = _43[7:7];
    assign _3780 = cfg_t1_set_cfg[7:4];
    assign _1477 = _622[7:0];
    assign _1474 = 7'b1010011;
    assign _1475 = _618 == _1474;
    assign _1473 = _612 & _616;
    assign _1476 = _1473 & _1475;
    assign _1478 = _1476 ? _1477 : cfg_t1_set_cfg;
    assign _35 = _1478;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_set_cfg <= _447;
        else
            cfg_t1_set_cfg <= _35;
    end
    assign _3777 = cfg_t1_set_cfg[2:0];
    assign _3778 = _782 - _3777;
    assign _3779 = { gnd,
                     _3778 };
    assign _3781 = _3779 < _3780;
    assign _3792 = _3781 ? _3791 : _3782;
    assign _3898 = { _3792,
                     _3807,
                     _3822,
                     _3837,
                     _3852,
                     _3867,
                     _3882,
                     _3897 };
    assign _2224 = _2097[7:7];
    assign _2223 = _2097[6:6];
    assign _2222 = _2097[5:5];
    assign _2221 = _2097[4:4];
    assign _2220 = _2097[3:3];
    assign _2219 = _2097[2:2];
    assign _2218 = _2097[1:1];
    assign _2217 = _2097[0:0];
    always @* begin
        case (_2211)
        0:
            _2225 <= _2217;
        1:
            _2225 <= _2218;
        2:
            _2225 <= _2219;
        3:
            _2225 <= _2220;
        4:
            _2225 <= _2221;
        5:
            _2225 <= _2222;
        6:
            _2225 <= _2223;
        default:
            _2225 <= _2224;
        endcase
    end
    assign _2216 = _2077[0:0];
    assign _2214 = { _4542,
                     _1674 };
    assign _2211 = _473 - _1670;
    assign _2212 = { gnd,
                     _2211 };
    assign _2215 = _2212 < _2214;
    assign _2226 = _2215 ? _2225 : _2216;
    assign _2207 = _2097[7:7];
    assign _2206 = _2097[6:6];
    assign _2205 = _2097[5:5];
    assign _2204 = _2097[4:4];
    assign _2203 = _2097[3:3];
    assign _2202 = _2097[2:2];
    assign _2201 = _2097[1:1];
    assign _2200 = _2097[0:0];
    always @* begin
        case (_2194)
        0:
            _2208 <= _2200;
        1:
            _2208 <= _2201;
        2:
            _2208 <= _2202;
        3:
            _2208 <= _2203;
        4:
            _2208 <= _2204;
        5:
            _2208 <= _2205;
        6:
            _2208 <= _2206;
        default:
            _2208 <= _2207;
        endcase
    end
    assign _2199 = _2077[1:1];
    assign _2197 = { _4542,
                     _1674 };
    assign _2194 = _659 - _1670;
    assign _2195 = { gnd,
                     _2194 };
    assign _2198 = _2195 < _2197;
    assign _2209 = _2198 ? _2208 : _2199;
    assign _2190 = _2097[7:7];
    assign _2189 = _2097[6:6];
    assign _2188 = _2097[5:5];
    assign _2187 = _2097[4:4];
    assign _2186 = _2097[3:3];
    assign _2185 = _2097[2:2];
    assign _2184 = _2097[1:1];
    assign _2183 = _2097[0:0];
    always @* begin
        case (_2177)
        0:
            _2191 <= _2183;
        1:
            _2191 <= _2184;
        2:
            _2191 <= _2185;
        3:
            _2191 <= _2186;
        4:
            _2191 <= _2187;
        5:
            _2191 <= _2188;
        6:
            _2191 <= _2189;
        default:
            _2191 <= _2190;
        endcase
    end
    assign _2182 = _2077[2:2];
    assign _2180 = { _4542,
                     _1674 };
    assign _2177 = _4407 - _1670;
    assign _2178 = { gnd,
                     _2177 };
    assign _2181 = _2178 < _2180;
    assign _2192 = _2181 ? _2191 : _2182;
    assign _2173 = _2097[7:7];
    assign _2172 = _2097[6:6];
    assign _2171 = _2097[5:5];
    assign _2170 = _2097[4:4];
    assign _2169 = _2097[3:3];
    assign _2168 = _2097[2:2];
    assign _2167 = _2097[1:1];
    assign _2166 = _2097[0:0];
    always @* begin
        case (_2160)
        0:
            _2174 <= _2166;
        1:
            _2174 <= _2167;
        2:
            _2174 <= _2168;
        3:
            _2174 <= _2169;
        4:
            _2174 <= _2170;
        5:
            _2174 <= _2171;
        6:
            _2174 <= _2172;
        default:
            _2174 <= _2173;
        endcase
    end
    assign _2165 = _2077[3:3];
    assign _2163 = { _4542,
                     _1674 };
    assign _2160 = _965 - _1670;
    assign _2161 = { gnd,
                     _2160 };
    assign _2164 = _2161 < _2163;
    assign _2175 = _2164 ? _2174 : _2165;
    assign _2156 = _2097[7:7];
    assign _2155 = _2097[6:6];
    assign _2154 = _2097[5:5];
    assign _2153 = _2097[4:4];
    assign _2152 = _2097[3:3];
    assign _2151 = _2097[2:2];
    assign _2150 = _2097[1:1];
    assign _2149 = _2097[0:0];
    always @* begin
        case (_2143)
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
    assign _2148 = _2077[4:4];
    assign _2146 = { _4542,
                     _1674 };
    assign _2143 = _4551 - _1670;
    assign _2144 = { gnd,
                     _2143 };
    assign _2147 = _2144 < _2146;
    assign _2158 = _2147 ? _2157 : _2148;
    assign _2139 = _2097[7:7];
    assign _2138 = _2097[6:6];
    assign _2137 = _2097[5:5];
    assign _2136 = _2097[4:4];
    assign _2135 = _2097[3:3];
    assign _2134 = _2097[2:2];
    assign _2133 = _2097[1:1];
    assign _2132 = _2097[0:0];
    always @* begin
        case (_2126)
        0:
            _2140 <= _2132;
        1:
            _2140 <= _2133;
        2:
            _2140 <= _2134;
        3:
            _2140 <= _2135;
        4:
            _2140 <= _2136;
        5:
            _2140 <= _2137;
        6:
            _2140 <= _2138;
        default:
            _2140 <= _2139;
        endcase
    end
    assign _2131 = _2077[5:5];
    assign _2129 = { _4542,
                     _1674 };
    assign _2126 = _709 - _1670;
    assign _2127 = { gnd,
                     _2126 };
    assign _2130 = _2127 < _2129;
    assign _2141 = _2130 ? _2140 : _2131;
    assign _2122 = _2097[7:7];
    assign _2121 = _2097[6:6];
    assign _2120 = _2097[5:5];
    assign _2119 = _2097[4:4];
    assign _2118 = _2097[3:3];
    assign _2117 = _2097[2:2];
    assign _2116 = _2097[1:1];
    assign _2115 = _2097[0:0];
    always @* begin
        case (_2109)
        0:
            _2123 <= _2115;
        1:
            _2123 <= _2116;
        2:
            _2123 <= _2117;
        3:
            _2123 <= _2118;
        4:
            _2123 <= _2119;
        5:
            _2123 <= _2120;
        6:
            _2123 <= _2121;
        default:
            _2123 <= _2122;
        endcase
    end
    assign _2114 = _2077[6:6];
    assign _2112 = { _4542,
                     _1674 };
    assign _2109 = _951 - _1670;
    assign _2110 = { gnd,
                     _2109 };
    assign _2113 = _2110 < _2112;
    assign _2124 = _2113 ? _2123 : _2114;
    assign _2105 = _2097[7:7];
    assign _2104 = _2097[6:6];
    assign _2103 = _2097[5:5];
    assign _2102 = _2097[4:4];
    assign _2101 = _2097[3:3];
    assign _2100 = _2097[2:2];
    assign _2099 = _2097[1:1];
    assign _2092 = _2090[3:2];
    assign _2093 = { _4542,
                     _2092 };
    assign _2088 = _2086[3:1];
    assign _2089 = { _606,
                     _2088 };
    assign _2086 = _132[12:9];
    assign _2085 = _2082[0:0];
    assign _2090 = _2085 ? _2089 : _2086;
    assign _2084 = _2082[1:1];
    assign _2094 = _2084 ? _2093 : _2090;
    assign _2081 = { gnd,
                     _1674 };
    assign _2082 = _4551 - _2081;
    assign _2083 = _2082[2:2];
    assign _2096 = _2083 ? _655 : _2094;
    assign _2097 = { _655,
                     _2096 };
    assign _2098 = _2097[0:0];
    always @* begin
        case (_1671)
        0:
            _2106 <= _2098;
        1:
            _2106 <= _2099;
        2:
            _2106 <= _2100;
        3:
            _2106 <= _2101;
        4:
            _2106 <= _2102;
        5:
            _2106 <= _2103;
        6:
            _2106 <= _2104;
        default:
            _2106 <= _2105;
        endcase
    end
    assign _2073 = _1042[7:7];
    assign _2072 = _1042[6:6];
    assign _2071 = _1042[5:5];
    assign _2070 = _1042[4:4];
    assign _2069 = _1042[3:3];
    assign _2068 = _1042[2:2];
    assign _2067 = _1042[1:1];
    assign _2066 = _1042[0:0];
    always @* begin
        case (_2062)
        0:
            _2074 <= _2066;
        1:
            _2074 <= _2067;
        2:
            _2074 <= _2068;
        3:
            _2074 <= _2069;
        4:
            _2074 <= _2070;
        5:
            _2074 <= _2071;
        6:
            _2074 <= _2072;
        default:
            _2074 <= _2073;
        endcase
    end
    assign _2065 = pin_out[0:0];
    assign _2062 = _473 - _1825;
    assign _2063 = { _4542,
                     _2062 };
    assign _2064 = _2063 < _857;
    assign _2075 = _2064 ? _2074 : _2065;
    assign _2057 = _1042[7:7];
    assign _2056 = _1042[6:6];
    assign _2055 = _1042[5:5];
    assign _2054 = _1042[4:4];
    assign _2053 = _1042[3:3];
    assign _2052 = _1042[2:2];
    assign _2051 = _1042[1:1];
    assign _2050 = _1042[0:0];
    always @* begin
        case (_2046)
        0:
            _2058 <= _2050;
        1:
            _2058 <= _2051;
        2:
            _2058 <= _2052;
        3:
            _2058 <= _2053;
        4:
            _2058 <= _2054;
        5:
            _2058 <= _2055;
        6:
            _2058 <= _2056;
        default:
            _2058 <= _2057;
        endcase
    end
    assign _2049 = pin_out[1:1];
    assign _2046 = _659 - _1825;
    assign _2047 = { _4542,
                     _2046 };
    assign _2048 = _2047 < _857;
    assign _2059 = _2048 ? _2058 : _2049;
    assign _2041 = _1042[7:7];
    assign _2040 = _1042[6:6];
    assign _2039 = _1042[5:5];
    assign _2038 = _1042[4:4];
    assign _2037 = _1042[3:3];
    assign _2036 = _1042[2:2];
    assign _2035 = _1042[1:1];
    assign _2034 = _1042[0:0];
    always @* begin
        case (_2030)
        0:
            _2042 <= _2034;
        1:
            _2042 <= _2035;
        2:
            _2042 <= _2036;
        3:
            _2042 <= _2037;
        4:
            _2042 <= _2038;
        5:
            _2042 <= _2039;
        6:
            _2042 <= _2040;
        default:
            _2042 <= _2041;
        endcase
    end
    assign _2033 = pin_out[2:2];
    assign _2030 = _4407 - _1825;
    assign _2031 = { _4542,
                     _2030 };
    assign _2032 = _2031 < _857;
    assign _2043 = _2032 ? _2042 : _2033;
    assign _2025 = _1042[7:7];
    assign _2024 = _1042[6:6];
    assign _2023 = _1042[5:5];
    assign _2022 = _1042[4:4];
    assign _2021 = _1042[3:3];
    assign _2020 = _1042[2:2];
    assign _2019 = _1042[1:1];
    assign _2018 = _1042[0:0];
    always @* begin
        case (_2014)
        0:
            _2026 <= _2018;
        1:
            _2026 <= _2019;
        2:
            _2026 <= _2020;
        3:
            _2026 <= _2021;
        4:
            _2026 <= _2022;
        5:
            _2026 <= _2023;
        6:
            _2026 <= _2024;
        default:
            _2026 <= _2025;
        endcase
    end
    assign _2017 = pin_out[3:3];
    assign _2014 = _965 - _1825;
    assign _2015 = { _4542,
                     _2014 };
    assign _2016 = _2015 < _857;
    assign _2027 = _2016 ? _2026 : _2017;
    assign _2009 = _1042[7:7];
    assign _2008 = _1042[6:6];
    assign _2007 = _1042[5:5];
    assign _2006 = _1042[4:4];
    assign _2005 = _1042[3:3];
    assign _2004 = _1042[2:2];
    assign _2003 = _1042[1:1];
    assign _2002 = _1042[0:0];
    always @* begin
        case (_1998)
        0:
            _2010 <= _2002;
        1:
            _2010 <= _2003;
        2:
            _2010 <= _2004;
        3:
            _2010 <= _2005;
        4:
            _2010 <= _2006;
        5:
            _2010 <= _2007;
        6:
            _2010 <= _2008;
        default:
            _2010 <= _2009;
        endcase
    end
    assign _2001 = pin_out[4:4];
    assign _1998 = _4551 - _1825;
    assign _1999 = { _4542,
                     _1998 };
    assign _2000 = _1999 < _857;
    assign _2011 = _2000 ? _2010 : _2001;
    assign _1993 = _1042[7:7];
    assign _1992 = _1042[6:6];
    assign _1991 = _1042[5:5];
    assign _1990 = _1042[4:4];
    assign _1989 = _1042[3:3];
    assign _1988 = _1042[2:2];
    assign _1987 = _1042[1:1];
    assign _1986 = _1042[0:0];
    always @* begin
        case (_1982)
        0:
            _1994 <= _1986;
        1:
            _1994 <= _1987;
        2:
            _1994 <= _1988;
        3:
            _1994 <= _1989;
        4:
            _1994 <= _1990;
        5:
            _1994 <= _1991;
        6:
            _1994 <= _1992;
        default:
            _1994 <= _1993;
        endcase
    end
    assign _1985 = pin_out[5:5];
    assign _1982 = _709 - _1825;
    assign _1983 = { _4542,
                     _1982 };
    assign _1984 = _1983 < _857;
    assign _1995 = _1984 ? _1994 : _1985;
    assign _1977 = _1042[7:7];
    assign _1976 = _1042[6:6];
    assign _1975 = _1042[5:5];
    assign _1974 = _1042[4:4];
    assign _1973 = _1042[3:3];
    assign _1972 = _1042[2:2];
    assign _1971 = _1042[1:1];
    assign _1970 = _1042[0:0];
    always @* begin
        case (_1966)
        0:
            _1978 <= _1970;
        1:
            _1978 <= _1971;
        2:
            _1978 <= _1972;
        3:
            _1978 <= _1973;
        4:
            _1978 <= _1974;
        5:
            _1978 <= _1975;
        6:
            _1978 <= _1976;
        default:
            _1978 <= _1977;
        endcase
    end
    assign _1969 = pin_out[6:6];
    assign _1966 = _951 - _1825;
    assign _1967 = { _4542,
                     _1966 };
    assign _1968 = _1967 < _857;
    assign _1979 = _1968 ? _1978 : _1969;
    assign _1961 = _1042[7:7];
    assign _1960 = _1042[6:6];
    assign _1959 = _1042[5:5];
    assign _1958 = _1042[4:4];
    assign _1957 = _1042[3:3];
    assign _1956 = _1042[2:2];
    assign _1955 = _1042[1:1];
    assign _1038 = _1036[31:16];
    assign _1039 = { _312,
                     _1038 };
    assign _1034 = _1032[31:8];
    assign _1035 = { _576,
                     _1034 };
    assign _1030 = _1028[31:4];
    assign _1031 = { _655,
                     _1030 };
    assign _1026 = _1024[31:2];
    assign _1027 = { _4542,
                     _1026 };
    assign _1022 = _1020[31:1];
    assign _1023 = { _606,
                     _1022 };
    assign _1020 = { _312,
                     t0_osr };
    assign _1018 = _1013[0:0];
    assign _1024 = _1018 ? _1023 : _1020;
    assign _1017 = _1013[1:1];
    assign _1028 = _1017 ? _1027 : _1024;
    assign _1016 = _1013[2:2];
    assign _1032 = _1016 ? _1031 : _1028;
    assign _1015 = _1013[3:3];
    assign _1036 = _1015 ? _1035 : _1032;
    assign _1012 = 5'b10000;
    assign _1013 = _1012 - _857;
    assign _1014 = _1013[4:4];
    assign _1040 = _1014 ? _1039 : _1036;
    assign _1041 = _1040[15:0];
    assign _1638 = _1637[15:0];
    assign _1640 = { _1638,
                     _312 };
    assign _1634 = _1633[23:0];
    assign _1636 = { _1634,
                     _576 };
    assign _1630 = _1629[27:0];
    assign _1632 = { _1630,
                     _655 };
    assign _1626 = _1625[29:0];
    assign _1628 = { _1626,
                     _4542 };
    assign _1622 = _1621[30:0];
    assign _1624 = { _1622,
                     _606 };
    assign _1621 = { _312,
                     t0_osr };
    assign _1619 = _857[0:0];
    assign _1625 = _1619 ? _1624 : _1621;
    assign _1618 = _857[1:1];
    assign _1629 = _1618 ? _1628 : _1625;
    assign _1617 = _857[2:2];
    assign _1633 = _1617 ? _1632 : _1629;
    assign _1616 = _857[3:3];
    assign _1637 = _1616 ? _1636 : _1633;
    assign _1615 = _857[4:4];
    assign _1641 = _1615 ? _1640 : _1637;
    assign _1642 = _1641[15:0];
    assign _1611 = _1609[31:16];
    assign _1612 = { _312,
                     _1611 };
    assign _1607 = _1605[31:8];
    assign _1608 = { _576,
                     _1607 };
    assign _1603 = _1601[31:4];
    assign _1604 = { _655,
                     _1603 };
    assign _1599 = _1597[31:2];
    assign _1600 = { _4542,
                     _1599 };
    assign _1595 = _1593[31:1];
    assign _1596 = { _606,
                     _1595 };
    assign _1593 = { _312,
                     t0_osr };
    assign _1591 = _857[0:0];
    assign _1597 = _1591 ? _1596 : _1593;
    assign _1590 = _857[1:1];
    assign _1601 = _1590 ? _1600 : _1597;
    assign _1589 = _857[2:2];
    assign _1605 = _1589 ? _1604 : _1601;
    assign _1588 = _857[3:3];
    assign _1609 = _1588 ? _1608 : _1605;
    assign _1587 = _857[4:4];
    assign _1613 = _1587 ? _1612 : _1609;
    assign _1614 = _1613[15:0];
    assign _1643 = _979 ? _1642 : _1614;
    assign _1644 = _1586 ? _1542 : _1643;
    assign _1569 = _821 ? _1542 : _1543;
    assign _1550 = _942 == _4551;
    assign _1566 = _1550 ? _1565 : _1543;
    assign _1567 = _948 ? _1566 : _1543;
    assign _1548 = _658 == _709;
    assign _1568 = _1548 ? _1567 : _1543;
    assign _1547 = _658 == _4551;
    assign _1570 = _1547 ? _1569 : _1568;
    assign _1545 = _658 == _965;
    assign _1645 = _1545 ? _1644 : _1570;
    assign _1539 = t0_tx_wr == _874;
    assign _1540 = _1499 & _1539;
    always @(posedge _146) begin
        if (_144)
            t0_tx_mem_3 <= _312;
        else
            if (_1540)
                t0_tx_mem_3 <= _1517;
    end
    assign _1533 = t0_tx_wr == _234;
    assign _1534 = _1499 & _1533;
    always @(posedge _146) begin
        if (_144)
            t0_tx_mem_2 <= _312;
        else
            if (_1534)
                t0_tx_mem_2 <= _1517;
    end
    assign _1527 = t0_tx_wr == _231;
    assign _1528 = _1499 & _1527;
    always @(posedge _146) begin
        if (_144)
            t0_tx_mem_1 <= _312;
        else
            if (_1528)
                t0_tx_mem_1 <= _1517;
    end
    assign _1504 = t0_tx_wr + _231;
    assign _1505 = _1499 ? _1504 : t0_tx_wr;
    assign _36 = _1505;
    always @(posedge _146) begin
        if (_144)
            t0_tx_wr <= _4542;
        else
            t0_tx_wr <= _36;
    end
    assign _1521 = t0_tx_wr == _4542;
    assign _1522 = _1499 & _1521;
    assign _1517 = _1482 ? _77 : _622;
    always @(posedge _146) begin
        if (_144)
            t0_tx_mem_0 <= _312;
        else
            if (_1522)
                t0_tx_mem_0 <= _1517;
    end
    assign _1512 = t0_tx_rd + _231;
    assign _1513 = _1507 ? _1512 : t0_tx_rd;
    assign _37 = _1513;
    always @(posedge _146) begin
        if (_144)
            t0_tx_rd <= _4542;
        else
            t0_tx_rd <= _37;
    end
    always @* begin
        case (t0_tx_rd)
        0:
            _1542 <= t0_tx_mem_0;
        1:
            _1542 <= t0_tx_mem_1;
        2:
            _1542 <= t0_tx_mem_2;
        default:
            _1542 <= t0_tx_mem_3;
        endcase
    end
    assign _1543 = _1516 ? _1542 : t0_osr;
    assign _1646 = _867 ? _1645 : _1543;
    assign _1647 = _653 ? t0_osr : _1646;
    assign _1648 = _647 ? t0_osr : _1647;
    assign _1650 = _641 ? _312 : _1648;
    assign _38 = _1650;
    assign _39 = _38;
    always @(posedge _146) begin
        if (_144)
            t0_osr <= _312;
        else
            t0_osr <= _39;
    end
    assign _1011 = t0_osr & _1010;
    assign _979 = cfg_t0_shift[0:0];
    assign _1042 = _979 ? _1041 : _1011;
    assign _1954 = _1042[0:0];
    always @* begin
        case (_1950)
        0:
            _1962 <= _1954;
        1:
            _1962 <= _1955;
        2:
            _1962 <= _1956;
        3:
            _1962 <= _1957;
        4:
            _1962 <= _1958;
        5:
            _1962 <= _1959;
        6:
            _1962 <= _1960;
        default:
            _1962 <= _1961;
        endcase
    end
    assign _1953 = pin_out[7:7];
    assign _1950 = _782 - _1825;
    assign _1951 = { _4542,
                     _1950 };
    assign _1952 = _1951 < _857;
    assign _1963 = _1952 ? _1962 : _1953;
    assign _2076 = { _1963,
                     _1979,
                     _1995,
                     _2011,
                     _2027,
                     _2043,
                     _2059,
                     _2075 };
    assign _1943 = _1565[7:7];
    assign _1942 = _1565[6:6];
    assign _1941 = _1565[5:5];
    assign _1940 = _1565[4:4];
    assign _1939 = _1565[3:3];
    assign _1938 = _1565[2:2];
    assign _1937 = _1565[1:1];
    assign _1936 = _1565[0:0];
    always @* begin
        case (_1932)
        0:
            _1944 <= _1936;
        1:
            _1944 <= _1937;
        2:
            _1944 <= _1938;
        3:
            _1944 <= _1939;
        4:
            _1944 <= _1940;
        5:
            _1944 <= _1941;
        6:
            _1944 <= _1942;
        default:
            _1944 <= _1943;
        endcase
    end
    assign _1935 = pin_out[0:0];
    assign _1932 = _473 - _1825;
    assign _1933 = { gnd,
                     _1932 };
    assign _1934 = _1933 < _1828;
    assign _1945 = _1934 ? _1944 : _1935;
    assign _1928 = _1565[7:7];
    assign _1927 = _1565[6:6];
    assign _1926 = _1565[5:5];
    assign _1925 = _1565[4:4];
    assign _1924 = _1565[3:3];
    assign _1923 = _1565[2:2];
    assign _1922 = _1565[1:1];
    assign _1921 = _1565[0:0];
    always @* begin
        case (_1917)
        0:
            _1929 <= _1921;
        1:
            _1929 <= _1922;
        2:
            _1929 <= _1923;
        3:
            _1929 <= _1924;
        4:
            _1929 <= _1925;
        5:
            _1929 <= _1926;
        6:
            _1929 <= _1927;
        default:
            _1929 <= _1928;
        endcase
    end
    assign _1920 = pin_out[1:1];
    assign _1917 = _659 - _1825;
    assign _1918 = { gnd,
                     _1917 };
    assign _1919 = _1918 < _1828;
    assign _1930 = _1919 ? _1929 : _1920;
    assign _1913 = _1565[7:7];
    assign _1912 = _1565[6:6];
    assign _1911 = _1565[5:5];
    assign _1910 = _1565[4:4];
    assign _1909 = _1565[3:3];
    assign _1908 = _1565[2:2];
    assign _1907 = _1565[1:1];
    assign _1906 = _1565[0:0];
    always @* begin
        case (_1902)
        0:
            _1914 <= _1906;
        1:
            _1914 <= _1907;
        2:
            _1914 <= _1908;
        3:
            _1914 <= _1909;
        4:
            _1914 <= _1910;
        5:
            _1914 <= _1911;
        6:
            _1914 <= _1912;
        default:
            _1914 <= _1913;
        endcase
    end
    assign _1905 = pin_out[2:2];
    assign _1902 = _4407 - _1825;
    assign _1903 = { gnd,
                     _1902 };
    assign _1904 = _1903 < _1828;
    assign _1915 = _1904 ? _1914 : _1905;
    assign _1898 = _1565[7:7];
    assign _1897 = _1565[6:6];
    assign _1896 = _1565[5:5];
    assign _1895 = _1565[4:4];
    assign _1894 = _1565[3:3];
    assign _1893 = _1565[2:2];
    assign _1892 = _1565[1:1];
    assign _1891 = _1565[0:0];
    always @* begin
        case (_1887)
        0:
            _1899 <= _1891;
        1:
            _1899 <= _1892;
        2:
            _1899 <= _1893;
        3:
            _1899 <= _1894;
        4:
            _1899 <= _1895;
        5:
            _1899 <= _1896;
        6:
            _1899 <= _1897;
        default:
            _1899 <= _1898;
        endcase
    end
    assign _1890 = pin_out[3:3];
    assign _1887 = _965 - _1825;
    assign _1888 = { gnd,
                     _1887 };
    assign _1889 = _1888 < _1828;
    assign _1900 = _1889 ? _1899 : _1890;
    assign _1883 = _1565[7:7];
    assign _1882 = _1565[6:6];
    assign _1881 = _1565[5:5];
    assign _1880 = _1565[4:4];
    assign _1879 = _1565[3:3];
    assign _1878 = _1565[2:2];
    assign _1877 = _1565[1:1];
    assign _1876 = _1565[0:0];
    always @* begin
        case (_1872)
        0:
            _1884 <= _1876;
        1:
            _1884 <= _1877;
        2:
            _1884 <= _1878;
        3:
            _1884 <= _1879;
        4:
            _1884 <= _1880;
        5:
            _1884 <= _1881;
        6:
            _1884 <= _1882;
        default:
            _1884 <= _1883;
        endcase
    end
    assign _1875 = pin_out[4:4];
    assign _1872 = _4551 - _1825;
    assign _1873 = { gnd,
                     _1872 };
    assign _1874 = _1873 < _1828;
    assign _1885 = _1874 ? _1884 : _1875;
    assign _1868 = _1565[7:7];
    assign _1867 = _1565[6:6];
    assign _1866 = _1565[5:5];
    assign _1865 = _1565[4:4];
    assign _1864 = _1565[3:3];
    assign _1863 = _1565[2:2];
    assign _1862 = _1565[1:1];
    assign _1861 = _1565[0:0];
    always @* begin
        case (_1857)
        0:
            _1869 <= _1861;
        1:
            _1869 <= _1862;
        2:
            _1869 <= _1863;
        3:
            _1869 <= _1864;
        4:
            _1869 <= _1865;
        5:
            _1869 <= _1866;
        6:
            _1869 <= _1867;
        default:
            _1869 <= _1868;
        endcase
    end
    assign _1860 = pin_out[5:5];
    assign _1857 = _709 - _1825;
    assign _1858 = { gnd,
                     _1857 };
    assign _1859 = _1858 < _1828;
    assign _1870 = _1859 ? _1869 : _1860;
    assign _1853 = _1565[7:7];
    assign _1852 = _1565[6:6];
    assign _1851 = _1565[5:5];
    assign _1850 = _1565[4:4];
    assign _1849 = _1565[3:3];
    assign _1848 = _1565[2:2];
    assign _1847 = _1565[1:1];
    assign _1846 = _1565[0:0];
    always @* begin
        case (_1842)
        0:
            _1854 <= _1846;
        1:
            _1854 <= _1847;
        2:
            _1854 <= _1848;
        3:
            _1854 <= _1849;
        4:
            _1854 <= _1850;
        5:
            _1854 <= _1851;
        6:
            _1854 <= _1852;
        default:
            _1854 <= _1853;
        endcase
    end
    assign _1845 = pin_out[6:6];
    assign _1842 = _951 - _1825;
    assign _1843 = { gnd,
                     _1842 };
    assign _1844 = _1843 < _1828;
    assign _1855 = _1844 ? _1854 : _1845;
    assign _1838 = _1565[7:7];
    assign _1837 = _1565[6:6];
    assign _1836 = _1565[5:5];
    assign _1835 = _1565[4:4];
    assign _1834 = _1565[3:3];
    assign _1833 = _1565[2:2];
    assign _1832 = _1565[1:1];
    assign _1831 = _1565[0:0];
    always @* begin
        case (_1826)
        0:
            _1839 <= _1831;
        1:
            _1839 <= _1832;
        2:
            _1839 <= _1833;
        3:
            _1839 <= _1834;
        4:
            _1839 <= _1835;
        5:
            _1839 <= _1836;
        6:
            _1839 <= _1837;
        default:
            _1839 <= _1838;
        endcase
    end
    assign _1830 = pin_out[7:7];
    assign _1828 = cfg_t0_out_cfg[7:4];
    assign _1655 = _622[7:0];
    assign _1652 = 7'b1000010;
    assign _1653 = _618 == _1652;
    assign _1651 = _612 & _616;
    assign _1654 = _1651 & _1653;
    assign _1656 = _1654 ? _1655 : cfg_t0_out_cfg;
    assign _40 = _1656;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_out_cfg <= _447;
        else
            cfg_t0_out_cfg <= _40;
    end
    assign _1825 = cfg_t0_out_cfg[2:0];
    assign _1826 = _782 - _1825;
    assign _1827 = { gnd,
                     _1826 };
    assign _1829 = _1827 < _1828;
    assign _1840 = _1829 ? _1839 : _1830;
    assign _1946 = { _1840,
                     _1855,
                     _1870,
                     _1885,
                     _1900,
                     _1915,
                     _1930,
                     _1945 };
    assign _1819 = _1706[7:7];
    assign _1818 = _1706[6:6];
    assign _1817 = _1706[5:5];
    assign _1816 = _1706[4:4];
    assign _1815 = _1706[3:3];
    assign _1814 = _1706[2:2];
    assign _1813 = _1706[1:1];
    assign _1812 = _1706[0:0];
    always @* begin
        case (_1808)
        0:
            _1820 <= _1812;
        1:
            _1820 <= _1813;
        2:
            _1820 <= _1814;
        3:
            _1820 <= _1815;
        4:
            _1820 <= _1816;
        5:
            _1820 <= _1817;
        6:
            _1820 <= _1818;
        default:
            _1820 <= _1819;
        endcase
    end
    assign _1811 = pin_out[0:0];
    assign _1808 = _473 - _1698;
    assign _1809 = { gnd,
                     _1808 };
    assign _1810 = _1809 < _1701;
    assign _1821 = _1810 ? _1820 : _1811;
    assign _1804 = _1706[7:7];
    assign _1803 = _1706[6:6];
    assign _1802 = _1706[5:5];
    assign _1801 = _1706[4:4];
    assign _1800 = _1706[3:3];
    assign _1799 = _1706[2:2];
    assign _1798 = _1706[1:1];
    assign _1797 = _1706[0:0];
    always @* begin
        case (_1793)
        0:
            _1805 <= _1797;
        1:
            _1805 <= _1798;
        2:
            _1805 <= _1799;
        3:
            _1805 <= _1800;
        4:
            _1805 <= _1801;
        5:
            _1805 <= _1802;
        6:
            _1805 <= _1803;
        default:
            _1805 <= _1804;
        endcase
    end
    assign _1796 = pin_out[1:1];
    assign _1793 = _659 - _1698;
    assign _1794 = { gnd,
                     _1793 };
    assign _1795 = _1794 < _1701;
    assign _1806 = _1795 ? _1805 : _1796;
    assign _1789 = _1706[7:7];
    assign _1788 = _1706[6:6];
    assign _1787 = _1706[5:5];
    assign _1786 = _1706[4:4];
    assign _1785 = _1706[3:3];
    assign _1784 = _1706[2:2];
    assign _1783 = _1706[1:1];
    assign _1782 = _1706[0:0];
    always @* begin
        case (_1778)
        0:
            _1790 <= _1782;
        1:
            _1790 <= _1783;
        2:
            _1790 <= _1784;
        3:
            _1790 <= _1785;
        4:
            _1790 <= _1786;
        5:
            _1790 <= _1787;
        6:
            _1790 <= _1788;
        default:
            _1790 <= _1789;
        endcase
    end
    assign _1781 = pin_out[2:2];
    assign _1778 = _4407 - _1698;
    assign _1779 = { gnd,
                     _1778 };
    assign _1780 = _1779 < _1701;
    assign _1791 = _1780 ? _1790 : _1781;
    assign _1774 = _1706[7:7];
    assign _1773 = _1706[6:6];
    assign _1772 = _1706[5:5];
    assign _1771 = _1706[4:4];
    assign _1770 = _1706[3:3];
    assign _1769 = _1706[2:2];
    assign _1768 = _1706[1:1];
    assign _1767 = _1706[0:0];
    always @* begin
        case (_1763)
        0:
            _1775 <= _1767;
        1:
            _1775 <= _1768;
        2:
            _1775 <= _1769;
        3:
            _1775 <= _1770;
        4:
            _1775 <= _1771;
        5:
            _1775 <= _1772;
        6:
            _1775 <= _1773;
        default:
            _1775 <= _1774;
        endcase
    end
    assign _1766 = pin_out[3:3];
    assign _1763 = _965 - _1698;
    assign _1764 = { gnd,
                     _1763 };
    assign _1765 = _1764 < _1701;
    assign _1776 = _1765 ? _1775 : _1766;
    assign _1759 = _1706[7:7];
    assign _1758 = _1706[6:6];
    assign _1757 = _1706[5:5];
    assign _1756 = _1706[4:4];
    assign _1755 = _1706[3:3];
    assign _1754 = _1706[2:2];
    assign _1753 = _1706[1:1];
    assign _1752 = _1706[0:0];
    always @* begin
        case (_1748)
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
    assign _1751 = pin_out[4:4];
    assign _1748 = _4551 - _1698;
    assign _1749 = { gnd,
                     _1748 };
    assign _1750 = _1749 < _1701;
    assign _1761 = _1750 ? _1760 : _1751;
    assign _1744 = _1706[7:7];
    assign _1743 = _1706[6:6];
    assign _1742 = _1706[5:5];
    assign _1741 = _1706[4:4];
    assign _1740 = _1706[3:3];
    assign _1739 = _1706[2:2];
    assign _1738 = _1706[1:1];
    assign _1737 = _1706[0:0];
    always @* begin
        case (_1733)
        0:
            _1745 <= _1737;
        1:
            _1745 <= _1738;
        2:
            _1745 <= _1739;
        3:
            _1745 <= _1740;
        4:
            _1745 <= _1741;
        5:
            _1745 <= _1742;
        6:
            _1745 <= _1743;
        default:
            _1745 <= _1744;
        endcase
    end
    assign _1736 = pin_out[5:5];
    assign _1733 = _709 - _1698;
    assign _1734 = { gnd,
                     _1733 };
    assign _1735 = _1734 < _1701;
    assign _1746 = _1735 ? _1745 : _1736;
    assign _1729 = _1706[7:7];
    assign _1728 = _1706[6:6];
    assign _1727 = _1706[5:5];
    assign _1726 = _1706[4:4];
    assign _1725 = _1706[3:3];
    assign _1724 = _1706[2:2];
    assign _1723 = _1706[1:1];
    assign _1722 = _1706[0:0];
    always @* begin
        case (_1718)
        0:
            _1730 <= _1722;
        1:
            _1730 <= _1723;
        2:
            _1730 <= _1724;
        3:
            _1730 <= _1725;
        4:
            _1730 <= _1726;
        5:
            _1730 <= _1727;
        6:
            _1730 <= _1728;
        default:
            _1730 <= _1729;
        endcase
    end
    assign _1721 = pin_out[6:6];
    assign _1718 = _951 - _1698;
    assign _1719 = { gnd,
                     _1718 };
    assign _1720 = _1719 < _1701;
    assign _1731 = _1720 ? _1730 : _1721;
    assign _1714 = _1706[7:7];
    assign _1713 = _1706[6:6];
    assign _1712 = _1706[5:5];
    assign _1711 = _1706[4:4];
    assign _1710 = _1706[3:3];
    assign _1709 = _1706[2:2];
    assign _1708 = _1706[1:1];
    assign _1707 = _1706[0:0];
    always @* begin
        case (_1699)
        0:
            _1715 <= _1707;
        1:
            _1715 <= _1708;
        2:
            _1715 <= _1709;
        3:
            _1715 <= _1710;
        4:
            _1715 <= _1711;
        5:
            _1715 <= _1712;
        6:
            _1715 <= _1713;
        default:
            _1715 <= _1714;
        endcase
    end
    assign _1703 = pin_out[7:7];
    assign _1701 = cfg_t0_set_cfg[7:4];
    assign _1661 = _622[7:0];
    assign _1658 = 7'b1000011;
    assign _1659 = _618 == _1658;
    assign _1657 = _612 & _616;
    assign _1660 = _1657 & _1659;
    assign _1662 = _1660 ? _1661 : cfg_t0_set_cfg;
    assign _41 = _1662;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_set_cfg <= _447;
        else
            cfg_t0_set_cfg <= _41;
    end
    assign _1698 = cfg_t0_set_cfg[2:0];
    assign _1699 = _782 - _1698;
    assign _1700 = { gnd,
                     _1699 };
    assign _1702 = _1700 < _1701;
    assign _1716 = _1702 ? _1715 : _1703;
    assign _1822 = { _1716,
                     _1731,
                     _1746,
                     _1761,
                     _1776,
                     _1791,
                     _1806,
                     _1821 };
    assign _1695 = _873 == _4542;
    assign _1692 = _658 == _951;
    assign _1693 = _867 & _1692;
    assign _1696 = _1693 & _1695;
    assign _1823 = _1696 ? _1822 : pin_out;
    assign _1688 = _942 == _4407;
    assign _1689 = _948 & _1688;
    assign _1685 = _658 == _709;
    assign _1686 = _867 & _1685;
    assign _1690 = _1686 & _1689;
    assign _1947 = _1690 ? _1946 : _1823;
    assign _1680 = _132[8:7];
    assign _1682 = _1680 == _4542;
    assign _1678 = _658 == _965;
    assign _1679 = _867 & _1678;
    assign _1683 = _1679 & _1682;
    assign _2077 = _1683 ? _2076 : _1947;
    assign _2078 = _2077[7:7];
    assign _1674 = cfg_t0_sideset[5:4];
    assign _1675 = { _4542,
                     _1674 };
    assign _1667 = _622[5:0];
    assign _1664 = 7'b1001100;
    assign _1665 = _618 == _1664;
    assign _1663 = _612 & _616;
    assign _1666 = _1663 & _1665;
    assign _1668 = _1666 ? _1667 : cfg_t0_sideset;
    assign _42 = _1668;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_sideset <= _562;
        else
            cfg_t0_sideset <= _42;
    end
    assign _1670 = cfg_t0_sideset[2:0];
    assign _1671 = _782 - _1670;
    assign _1672 = { gnd,
                     _1671 };
    assign _1676 = _1672 < _1675;
    assign _2107 = _1676 ? _2106 : _2078;
    assign _2227 = { _2107,
                     _2124,
                     _2141,
                     _2158,
                     _2175,
                     _2192,
                     _2209,
                     _2226 };
    assign _2228 = _653 ? pin_out : _2227;
    assign _2229 = _647 ? pin_out : _2228;
    assign _2230 = _641 ? pin_out : _2229;
    assign _43 = _2230;
    assign _3774 = _2353 == _4542;
    assign _3771 = _2269 == _951;
    assign _3772 = _2347 & _3771;
    assign _3775 = _3772 & _3774;
    assign _3899 = _3775 ? _3898 : _43;
    assign _3767 = _2422 == _4407;
    assign _3768 = _2428 & _3767;
    assign _3764 = _2269 == _709;
    assign _3765 = _2347 & _3764;
    assign _3769 = _3765 & _3768;
    assign _4023 = _3769 ? _4022 : _3899;
    assign _3759 = _113[8:7];
    assign _3761 = _3759 == _4542;
    assign _3757 = _2269 == _965;
    assign _3758 = _2347 & _3757;
    assign _3762 = _3758 & _3761;
    assign _4153 = _3762 ? _4152 : _4023;
    assign _4154 = _4153[7:7];
    assign _3754 = { _4542,
                     _3714 };
    assign _3750 = cfg_t1_sideset[2:0];
    assign _3751 = _782 - _3750;
    assign _3752 = { gnd,
                     _3751 };
    assign _3755 = _3752 < _3754;
    assign _4182 = _3755 ? _4181 : _4154;
    assign _4302 = { _4182,
                     _4199,
                     _4216,
                     _4233,
                     _4250,
                     _4267,
                     _4284,
                     _4301 };
    assign _3727 = t1_delay_left - _4471;
    assign _3721 = _3719[3:2];
    assign _3722 = { _4542,
                     _3721 };
    assign _3716 = _3714[0:0];
    assign _3719 = _3716 ? _4463 : _4462;
    assign _2235 = _622[5:0];
    assign _2232 = 7'b1011100;
    assign _2233 = _618 == _2232;
    assign _2231 = _612 & _616;
    assign _2234 = _2231 & _2233;
    assign _2236 = _2234 ? _2235 : cfg_t1_sideset;
    assign _44 = _2236;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_sideset <= _562;
        else
            cfg_t1_sideset <= _44;
    end
    assign _3714 = cfg_t1_sideset[5:4];
    assign _3715 = _3714[1:1];
    assign _3723 = _3715 ? _3722 : _3719;
    assign _3713 = _113[12:9];
    assign _3724 = _3713 & _3723;
    assign _2344 = _2343 & _483;
    assign _2309 = ~ _2301;
    assign _2308 = _2269 == _4551;
    assign _2310 = _2308 & _2309;
    assign _2311 = _2310 & _483;
    assign _2300 = _2269 == _4551;
    assign _2302 = _2300 & _2301;
    assign _2305 = _2302 & _2304;
    assign _2297 = ~ _2296;
    assign _2284 = ~ _2283;
    assign _3704 = _618[5:0];
    assign _3703 = cfg_load[1:0];
    assign _3705 = { _3703,
                     _3704 };
    assign _3694 = _113[5:0];
    assign _2241 = _622[7:0];
    assign _2238 = 7'b1010001;
    assign _2239 = _618 == _2238;
    assign _2237 = _612 & _616;
    assign _2240 = _2237 & _2239;
    assign _2242 = _2240 ? _2241 : cfg_t1_start;
    assign _45 = _2242;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_start <= _576;
        else
            cfg_t1_start <= _45;
    end
    assign _2362 = cfg_t1_start[7:6];
    assign _2356 = _113[1:0];
    assign _2355 = _2353 == _874;
    assign _2357 = _2355 ? _2356 : t1_page;
    assign _2352 = _2269 == _951;
    assign _2358 = _2352 ? _2357 : t1_page;
    assign _2359 = _2347 ? _2358 : t1_page;
    assign _2360 = _2264 ? t1_page : _2359;
    assign _2361 = _2258 ? t1_page : _2360;
    assign _2363 = _2252 ? _2362 : _2361;
    assign _46 = _2363;
    assign _47 = _46;
    always @(posedge _146) begin
        if (_144)
            t1_page <= _4542;
        else
            t1_page <= _47;
    end
    assign _3695 = { t1_page,
                     _3694 };
    assign _2368 = _622[7:0];
    assign _2365 = 7'b1010110;
    assign _2366 = _618 == _2365;
    assign _2364 = _612 & _616;
    assign _2367 = _2364 & _2366;
    assign _2369 = _2367 ? _2368 : cfg_t1_timeout_vector;
    assign _48 = _2369;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_timeout_vector <= _576;
        else
            cfg_t1_timeout_vector <= _48;
    end
    assign _3693 = _2269 == _473;
    assign _3696 = _3693 ? _3695 : cfg_t1_timeout_vector;
    assign _3691 = t1_pc + _4440;
    assign _2378 = _2293 - _897;
    assign _2379 = _2376 ? _2378 : t1_wait_count;
    assign _2380 = _2264 ? t1_wait_count : _2379;
    assign _2381 = _2258 ? t1_wait_count : _2380;
    assign _2383 = _2252 ? _312 : _2381;
    assign _49 = _2383;
    assign _50 = _49;
    always @(posedge _146) begin
        if (_144)
            t1_wait_count <= _312;
        else
            t1_wait_count <= _50;
    end
    assign _2385 = 7'b1011011;
    assign _2386 = _618 == _2385;
    assign _2384 = _612 & _616;
    assign _2387 = _2384 & _2386;
    assign _2388 = _2387 ? _622 : cfg_t1_timeout;
    assign _51 = _2388;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_timeout <= _312;
        else
            cfg_t1_timeout <= _51;
    end
    assign _2375 = ~ _2295;
    assign _2372 = ~ _2283;
    assign _2371 = _2269 == _659;
    assign _2373 = _2371 & _2372;
    assign _2374 = _2373 & _2286;
    assign _2376 = _2374 & _2375;
    assign _2390 = _2376 ? _2701 : t1_waiting;
    assign _2392 = _2347 ? _606 : _2390;
    assign _2393 = _2264 ? t1_waiting : _2392;
    assign _2394 = _2258 ? t1_waiting : _2393;
    assign _2396 = _2252 ? _606 : _2394;
    assign _52 = _2396;
    assign _53 = _52;
    always @(posedge _146) begin
        if (_144)
            t1_waiting <= _606;
        else
            t1_waiting <= _53;
    end
    assign _2293 = t1_waiting ? t1_wait_count : cfg_t1_timeout;
    assign _2295 = _2293 == _312;
    assign _2286 = _113[4:4];
    assign _2296 = _2286 & _2295;
    assign _2282 = _113[8:8];
    assign _2280 = _792[7:7];
    assign _2279 = _792[6:6];
    assign _2278 = _792[5:5];
    assign _2277 = _792[4:4];
    assign _2276 = _792[3:3];
    assign _2275 = _792[2:2];
    assign _2274 = _792[1:1];
    assign _2273 = _792[0:0];
    assign _2272 = _113[7:5];
    always @* begin
        case (_2272)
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
    assign _2283 = _2281 == _2282;
    assign _3686 = ~ _2283;
    assign _3685 = _2269 == _659;
    assign _3687 = _3685 & _3686;
    assign _3688 = _3687 & _2296;
    assign _3681 = t1_isr_count < cfg_t1_threshold;
    assign _3680 = t1_osr_count < cfg_t1_threshold;
    assign _3678 = t1_x == t1_y;
    assign _3679 = ~ _3678;
    assign _3675 = t1_y == _312;
    assign _3676 = ~ _3675;
    assign _3677 = ~ _3676;
    assign _3660 = t1_x - _897;
    assign _3658 = _3624 == _4407;
    assign _3661 = _3658 ? _3660 : t1_x;
    assign _3654 = _3619 == _231;
    assign _3655 = _3654 ? _2522 : t1_x;
    assign _3649 = _2422 == _473;
    assign _3650 = _3649 ? _3448 : t1_x;
    assign _3651 = _2428 ? _3650 : t1_x;
    assign _3645 = _2353 == _231;
    assign _3646 = _3645 ? _3611 : t1_x;
    assign _3602 = _3590 | _3597;
    assign _3601 = _3590 & _3597;
    assign _3600 = _3590 ^ _3597;
    assign _3599 = _3590 - _3597;
    assign _3595 = _113[3:0];
    assign _3596 = { _4347,
                     _3595 };
    assign _3592 = _113[3:2];
    always @* begin
        case (_3592)
        0:
            _3593 <= t1_x;
        1:
            _3593 <= t1_y;
        2:
            _3593 <= t1_isr;
        default:
            _3593 <= t1_osr;
        endcase
    end
    assign _3591 = _113[4:4];
    assign _3597 = _3591 ? _3596 : _3593;
    assign _3598 = _3590 + _3597;
    assign _3628 = t1_y - _897;
    assign _3626 = _3624 == _4551;
    assign _3629 = _3626 ? _3628 : t1_y;
    assign _3619 = _113[8:7];
    assign _3621 = _3619 == _234;
    assign _3622 = _3621 ? _2522 : t1_y;
    assign _3440 = cfg_t1_shift[4:4];
    assign _3441 = { _3440,
                     _3440 };
    assign _3442 = { _3441,
                     _3441 };
    assign _3443 = { _3442,
                     _3442 };
    assign _3444 = { _3443,
                     _3443 };
    assign _3445 = { _3444,
                     _3444 };
    assign _2398 = 7'b1110011;
    assign _2399 = _618 == _2398;
    assign _2397 = _612 & _616;
    assign _2400 = _2397 & _2399;
    assign _2401 = _2400 ? _622 : cfg_t1_crc_init_lo;
    assign _54 = _2401;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_crc_init_lo <= _312;
        else
            cfg_t1_crc_init_lo <= _54;
    end
    assign _2403 = 7'b1110100;
    assign _2404 = _618 == _2403;
    assign _2402 = _612 & _616;
    assign _2405 = _2402 & _2404;
    assign _2406 = _2405 ? _622 : cfg_t1_crc_init_hi;
    assign _55 = _2406;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_crc_init_hi <= _312;
        else
            cfg_t1_crc_init_hi <= _55;
    end
    assign _2683 = { cfg_t1_crc_init_hi,
                     cfg_t1_crc_init_lo };
    assign _2680 = t1_crc[31:16];
    assign _2681 = { _312,
                     _2680 };
    assign _2682 = _2432 ? _2681 : _2677;
    assign _2684 = _2430 ? _2683 : _2682;
    assign _2685 = _2428 ? _2684 : _2677;
    assign _2678 = _2269 == _709;
    assign _2686 = _2678 ? _2685 : _2677;
    assign _2666 = _2646[15:15];
    assign _2665 = _2646[14:14];
    assign _2664 = _2646[13:13];
    assign _2663 = _2646[12:12];
    assign _2662 = _2646[11:11];
    assign _2661 = _2646[10:10];
    assign _2660 = _2646[9:9];
    assign _2659 = _2646[8:8];
    assign _2658 = _2646[7:7];
    assign _2657 = _2646[6:6];
    assign _2656 = _2646[5:5];
    assign _2655 = _2646[4:4];
    assign _2654 = _2646[3:3];
    assign _2653 = _2646[2:2];
    assign _2652 = _2646[1:1];
    assign _2651 = _2646[0:0];
    assign _2649 = _2337 - _1168;
    assign _2650 = _2649[3:0];
    always @* begin
        case (_2650)
        0:
            _2667 <= _2651;
        1:
            _2667 <= _2652;
        2:
            _2667 <= _2653;
        3:
            _2667 <= _2654;
        4:
            _2667 <= _2655;
        5:
            _2667 <= _2656;
        6:
            _2667 <= _2657;
        7:
            _2667 <= _2658;
        8:
            _2667 <= _2659;
        9:
            _2667 <= _2660;
        10:
            _2667 <= _2661;
        11:
            _2667 <= _2662;
        12:
            _2667 <= _2663;
        13:
            _2667 <= _2664;
        14:
            _2667 <= _2665;
        default:
            _2667 <= _2666;
        endcase
    end
    assign _2645 = _2644 & _2490;
    assign _2518 = _2516[31:16];
    assign _2519 = { _312,
                     _2518 };
    assign _2514 = _2512[31:8];
    assign _2515 = { _576,
                     _2514 };
    assign _2510 = _2508[31:4];
    assign _2511 = { _655,
                     _2510 };
    assign _2506 = _2504[31:2];
    assign _2507 = { _4542,
                     _2506 };
    assign _2502 = _2500[31:1];
    assign _2503 = { _606,
                     _2502 };
    assign _2500 = { _312,
                     t1_osr };
    assign _2498 = _2493[0:0];
    assign _2504 = _2498 ? _2503 : _2500;
    assign _2497 = _2493[1:1];
    assign _2508 = _2497 ? _2507 : _2504;
    assign _2496 = _2493[2:2];
    assign _2512 = _2496 ? _2511 : _2508;
    assign _2495 = _2493[3:3];
    assign _2516 = _2495 ? _2515 : _2512;
    assign _2493 = _1012 - _2337;
    assign _2494 = _2493[4:4];
    assign _2520 = _2494 ? _2519 : _2516;
    assign _2521 = _2520[15:0];
    assign _2491 = t1_osr & _2490;
    assign _2522 = _2459 ? _2521 : _2491;
    assign _2646 = _2444 ? _2645 : _2522;
    assign _2647 = _2646[0:0];
    assign _2461 = _2444 ? _2460 : _2459;
    assign _2668 = _2461 ? _2667 : _2647;
    assign _2458 = t1_crc[0:0];
    assign _2669 = _2458 ^ _2668;
    assign _2670 = { _2669,
                     _2669 };
    assign _2671 = { _2670,
                     _2670 };
    assign _2672 = { _2671,
                     _2671 };
    assign _2673 = { _2672,
                     _2672 };
    assign _2674 = { _2673,
                     _2673 };
    assign _2408 = 7'b1110001;
    assign _2409 = _618 == _2408;
    assign _2407 = _612 & _616;
    assign _2410 = _2407 & _2409;
    assign _2411 = _2410 ? _622 : cfg_t1_crc_poly_lo;
    assign _56 = _2411;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_crc_poly_lo <= _312;
        else
            cfg_t1_crc_poly_lo <= _56;
    end
    assign _2413 = 7'b1110010;
    assign _2414 = _618 == _2413;
    assign _2412 = _612 & _616;
    assign _2415 = _2412 & _2414;
    assign _2416 = _2415 ? _622 : cfg_t1_crc_poly_hi;
    assign _57 = _2416;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_crc_poly_hi <= _312;
        else
            cfg_t1_crc_poly_hi <= _57;
    end
    assign _2457 = { cfg_t1_crc_poly_hi,
                     cfg_t1_crc_poly_lo };
    assign _2675 = _2457 & _2674;
    assign _2455 = t1_crc[31:1];
    assign _2456 = { _606,
                     _2455 };
    assign _2676 = _2456 ^ _2675;
    assign _2448 = _2269 == _4407;
    assign _2446 = _2269 == _965;
    assign _2444 = cfg_t1_shift[5:5];
    assign _2449 = _2444 ? _2448 : _2446;
    assign _2432 = _2425 == _951;
    assign _2433 = _2432 ? gnd : t1_crc_run;
    assign _2430 = _2422 == _951;
    assign _2435 = _2430 ? _2701 : _2433;
    assign _2436 = _2428 ? _2435 : t1_crc_run;
    assign _2421 = _2269 == _709;
    assign _2437 = _2421 ? _2436 : t1_crc_run;
    assign _2438 = _2347 ? _2437 : t1_crc_run;
    assign _2439 = _2264 ? t1_crc_run : _2438;
    assign _2440 = _2258 ? t1_crc_run : _2439;
    assign _2442 = _2252 ? _2701 : _2440;
    assign _58 = _2442;
    assign _59 = _58;
    always @(posedge _146) begin
        if (_144)
            t1_crc_run <= _606;
        else
            t1_crc_run <= _59;
    end
    assign _2443 = _2347 & t1_crc_run;
    assign _2450 = _2443 & _2449;
    assign _2677 = _2450 ? _2676 : t1_crc;
    assign _2687 = _2347 ? _2686 : _2677;
    assign _2688 = _2264 ? t1_crc : _2687;
    assign _2689 = _2258 ? t1_crc : _2688;
    assign _2690 = _2252 ? _2683 : _2689;
    assign _60 = _2690;
    assign _61 = _60;
    always @(posedge _146) begin
        if (_144)
            t1_crc <= _972;
        else
            t1_crc <= _61;
    end
    assign _3446 = t1_crc ^ _3445;
    assign _3447 = _3446[15:0];
    assign _3505 = _3504[15:0];
    assign _3507 = { _3505,
                     _312 };
    assign _3501 = _3500[23:0];
    assign _3503 = { _3501,
                     _576 };
    assign _3497 = _3496[27:0];
    assign _3499 = { _3497,
                     _655 };
    assign _3493 = _3492[29:0];
    assign _3495 = { _3493,
                     _4542 };
    assign _3489 = _3488[30:0];
    assign _3491 = { _3489,
                     _606 };
    assign _3488 = { _312,
                     t1_osr };
    assign _3486 = _2337[0:0];
    assign _3492 = _3486 ? _3491 : _3488;
    assign _3485 = _2337[1:1];
    assign _3496 = _3485 ? _3495 : _3492;
    assign _3484 = _2337[2:2];
    assign _3500 = _3484 ? _3499 : _3496;
    assign _3483 = _2337[3:3];
    assign _3504 = _3483 ? _3503 : _3500;
    assign _3482 = _2337[4:4];
    assign _3508 = _3482 ? _3507 : _3504;
    assign _3509 = _3508[15:0];
    assign _3478 = _3476[31:16];
    assign _3479 = { _312,
                     _3478 };
    assign _3474 = _3472[31:8];
    assign _3475 = { _576,
                     _3474 };
    assign _3470 = _3468[31:4];
    assign _3471 = { _655,
                     _3470 };
    assign _3466 = _3464[31:2];
    assign _3467 = { _4542,
                     _3466 };
    assign _3462 = _3460[31:1];
    assign _3463 = { _606,
                     _3462 };
    assign _3460 = { _312,
                     t1_osr };
    assign _3458 = _2337[0:0];
    assign _3464 = _3458 ? _3463 : _3460;
    assign _3457 = _2337[1:1];
    assign _3468 = _3457 ? _3467 : _3464;
    assign _3456 = _2337[2:2];
    assign _3472 = _3456 ? _3471 : _3468;
    assign _3455 = _2337[3:3];
    assign _3476 = _3455 ? _3475 : _3472;
    assign _3454 = _2337[4:4];
    assign _3480 = _3454 ? _3479 : _3476;
    assign _3481 = _3480[15:0];
    assign _2459 = cfg_t1_shift[0:0];
    assign _3510 = _2459 ? _3509 : _3481;
    assign _3511 = _3369 ? _3431 : _3510;
    assign _3452 = _2301 ? _3431 : _3432;
    assign _3436 = _2422 == _4551;
    assign _3449 = _3436 ? _3448 : _3432;
    assign _3450 = _2428 ? _3449 : _3432;
    assign _3435 = _2269 == _709;
    assign _3451 = _3435 ? _3450 : _3432;
    assign _3434 = _2269 == _4551;
    assign _3453 = _3434 ? _3452 : _3451;
    assign _3433 = _2269 == _965;
    assign _3512 = _3433 ? _3511 : _3453;
    assign _3428 = t1_tx_wr == _874;
    assign _3429 = _2713 & _3428;
    always @(posedge _146) begin
        if (_144)
            t1_tx_mem_3 <= _312;
        else
            if (_3429)
                t1_tx_mem_3 <= _3406;
    end
    assign _3422 = t1_tx_wr == _234;
    assign _3423 = _2713 & _3422;
    always @(posedge _146) begin
        if (_144)
            t1_tx_mem_2 <= _312;
        else
            if (_3423)
                t1_tx_mem_2 <= _3406;
    end
    assign _3416 = t1_tx_wr == _231;
    assign _3417 = _2713 & _3416;
    always @(posedge _146) begin
        if (_144)
            t1_tx_mem_1 <= _312;
        else
            if (_3417)
                t1_tx_mem_1 <= _3406;
    end
    assign _2718 = t1_tx_wr + _231;
    assign _2719 = _2713 ? _2718 : t1_tx_wr;
    assign _62 = _2719;
    always @(posedge _146) begin
        if (_144)
            t1_tx_wr <= _4542;
        else
            t1_tx_wr <= _62;
    end
    assign _3410 = t1_tx_wr == _4542;
    assign _3411 = _2713 & _3410;
    assign _63 = _404;
    assign _508 = t1_rx_wr == _874;
    assign _509 = _485 & _508;
    always @(posedge _146) begin
        if (_144)
            t1_rx_mem_3 <= _312;
        else
            if (_509)
                t1_rx_mem_3 <= _65;
    end
    assign _502 = t1_rx_wr == _234;
    assign _503 = _485 & _502;
    always @(posedge _146) begin
        if (_144)
            t1_rx_mem_2 <= _312;
        else
            if (_503)
                t1_rx_mem_2 <= _65;
    end
    assign _496 = t1_rx_wr == _231;
    assign _497 = _485 & _496;
    always @(posedge _146) begin
        if (_144)
            t1_rx_mem_1 <= _312;
        else
            if (_497)
                t1_rx_mem_1 <= _65;
    end
    assign _2721 = t1_rx_wr + _231;
    assign _2722 = _485 ? _2721 : t1_rx_wr;
    assign _64 = _2722;
    always @(posedge _146) begin
        if (_144)
            t1_rx_wr <= _4542;
        else
            t1_rx_wr <= _64;
    end
    assign _490 = t1_rx_wr == _4542;
    assign _491 = _485 & _490;
    assign _2902 = _2901[15:0];
    assign _2904 = { _2902,
                     _312 };
    assign _2898 = _2897[23:0];
    assign _2900 = { _2898,
                     _576 };
    assign _2894 = _2893[27:0];
    assign _2896 = { _2894,
                     _655 };
    assign _2890 = _2889[29:0];
    assign _2892 = { _2890,
                     _4542 };
    assign _2888 = 32'b11111111111111111111111111111110;
    assign _2887 = 32'b11111111111111111111111111111111;
    assign _2886 = _2794[0:0];
    assign _2889 = _2886 ? _2888 : _2887;
    assign _2885 = _2794[1:1];
    assign _2893 = _2885 ? _2892 : _2889;
    assign _2884 = _2794[2:2];
    assign _2897 = _2884 ? _2896 : _2893;
    assign _2883 = _2794[3:3];
    assign _2901 = _2883 ? _2900 : _2897;
    assign _2882 = _2794[4:4];
    assign _2905 = _2882 ? _2904 : _2901;
    assign _2906 = _2905[15:0];
    assign _2907 = ~ _2906;
    assign _2908 = _2859 & _2907;
    assign _2878 = _2876[31:16];
    assign _2879 = { _312,
                     _2878 };
    assign _2874 = _2872[31:8];
    assign _2875 = { _576,
                     _2874 };
    assign _2870 = _2868[31:4];
    assign _2871 = { _655,
                     _2870 };
    assign _2866 = _2864[31:2];
    assign _2867 = { _4542,
                     _2866 };
    assign _2862 = _2860[31:1];
    assign _2863 = { _606,
                     _2862 };
    assign _2860 = { _312,
                     _2859 };
    assign _2800 = _2795[0:0];
    assign _2864 = _2800 ? _2863 : _2860;
    assign _2799 = _2795[1:1];
    assign _2868 = _2799 ? _2867 : _2864;
    assign _2798 = _2795[2:2];
    assign _2872 = _2798 ? _2871 : _2868;
    assign _2797 = _2795[3:3];
    assign _2876 = _2797 ? _2875 : _2872;
    assign _2795 = _1012 - _2794;
    assign _2796 = _2795[4:4];
    assign _2880 = _2796 ? _2879 : _2876;
    assign _2881 = _2880[15:0];
    assign _2909 = _2460 ? _2908 : _2881;
    assign _2778 = _2777[15:0];
    assign _2780 = { _2778,
                     _312 };
    assign _2774 = _2773[23:0];
    assign _2776 = { _2774,
                     _576 };
    assign _2770 = _2769[27:0];
    assign _2772 = { _2770,
                     _655 };
    assign _2766 = _2765[29:0];
    assign _2768 = { _2766,
                     _4542 };
    assign _2762 = t1_isr_count[0:0];
    assign _2765 = _2762 ? _2888 : _2887;
    assign _2761 = t1_isr_count[1:1];
    assign _2769 = _2761 ? _2768 : _2765;
    assign _2760 = t1_isr_count[2:2];
    assign _2773 = _2760 ? _2772 : _2769;
    assign _2759 = t1_isr_count[3:3];
    assign _2777 = _2759 ? _2776 : _2773;
    assign _2758 = t1_isr_count[4:4];
    assign _2781 = _2758 ? _2780 : _2777;
    assign _2782 = _2781[15:0];
    assign _2783 = ~ _2782;
    assign _2784 = t1_isr & _2783;
    assign _2754 = _2752[31:16];
    assign _2755 = { _312,
                     _2754 };
    assign _2750 = _2748[31:8];
    assign _2751 = { _576,
                     _2750 };
    assign _2746 = _2744[31:4];
    assign _2747 = { _655,
                     _2746 };
    assign _2742 = _2740[31:2];
    assign _2743 = { _4542,
                     _2742 };
    assign _2738 = _2736[31:1];
    assign _2739 = { _606,
                     _2738 };
    assign _2736 = { _312,
                     t1_isr };
    assign _2731 = _2726[0:0];
    assign _2740 = _2731 ? _2739 : _2736;
    assign _2730 = _2726[1:1];
    assign _2744 = _2730 ? _2743 : _2740;
    assign _2729 = _2726[2:2];
    assign _2748 = _2729 ? _2747 : _2744;
    assign _2728 = _2726[3:3];
    assign _2752 = _2728 ? _2751 : _2748;
    assign _2726 = _1012 - t1_isr_count;
    assign _2727 = _2726[4:4];
    assign _2756 = _2727 ? _2755 : _2752;
    assign _2757 = _2756[15:0];
    assign _2785 = _2460 ? _2784 : _2757;
    assign _2724 = _2269 == _4407;
    assign _2910 = _2724 ? _2909 : _2785;
    assign _65 = _2910;
    always @(posedge _146) begin
        if (_144)
            t1_rx_mem_0 <= _312;
        else
            if (_491)
                t1_rx_mem_0 <= _65;
    end
    assign _2927 = t1_rx_rd + _231;
    assign _2928 = _2925 ? _2927 : t1_rx_rd;
    assign _66 = _2928;
    always @(posedge _146) begin
        if (_144)
            t1_rx_rd <= _4542;
        else
            t1_rx_rd <= _66;
    end
    always @* begin
        case (t1_rx_rd)
        0:
            _511 <= t1_rx_mem_0;
        1:
            _511 <= t1_rx_mem_1;
        2:
            _511 <= t1_rx_mem_2;
        default:
            _511 <= t1_rx_mem_3;
        endcase
    end
    assign _401 = t0_rx_wr == _874;
    assign _402 = _378 & _401;
    always @(posedge _146) begin
        if (_144)
            t0_rx_mem_3 <= _312;
        else
            if (_402)
                t0_rx_mem_3 <= _73;
    end
    assign _395 = t0_rx_wr == _234;
    assign _396 = _378 & _395;
    always @(posedge _146) begin
        if (_144)
            t0_rx_mem_2 <= _312;
        else
            if (_396)
                t0_rx_mem_2 <= _73;
    end
    assign _389 = t0_rx_wr == _231;
    assign _390 = _378 & _389;
    always @(posedge _146) begin
        if (_144)
            t0_rx_mem_1 <= _312;
        else
            if (_390)
                t0_rx_mem_1 <= _73;
    end
    assign _2930 = t0_rx_wr + _231;
    assign _2931 = _378 ? _2930 : t0_rx_wr;
    assign _67 = _2931;
    always @(posedge _146) begin
        if (_144)
            t0_rx_wr <= _4542;
        else
            t0_rx_wr <= _67;
    end
    assign _383 = t0_rx_wr == _4542;
    assign _384 = _378 & _383;
    assign _3153 = _3152[15:0];
    assign _3155 = { _3153,
                     _312 };
    assign _3149 = _3148[23:0];
    assign _3151 = { _3149,
                     _576 };
    assign _3145 = _3144[27:0];
    assign _3147 = { _3145,
                     _655 };
    assign _3141 = _3140[29:0];
    assign _3143 = { _3141,
                     _4542 };
    assign _3137 = _3034[0:0];
    assign _3140 = _3137 ? _2888 : _2887;
    assign _3136 = _3034[1:1];
    assign _3144 = _3136 ? _3143 : _3140;
    assign _3135 = _3034[2:2];
    assign _3148 = _3135 ? _3147 : _3144;
    assign _3134 = _3034[3:3];
    assign _3152 = _3134 ? _3151 : _3148;
    assign _3133 = _3034[4:4];
    assign _3156 = _3133 ? _3155 : _3152;
    assign _3157 = _3156[15:0];
    assign _3158 = ~ _3157;
    assign _3159 = _3007 & _3158;
    assign _3129 = _3127[31:16];
    assign _3130 = { _312,
                     _3129 };
    assign _3125 = _3123[31:8];
    assign _3126 = { _576,
                     _3125 };
    assign _3121 = _3119[31:4];
    assign _3122 = { _655,
                     _3121 };
    assign _3117 = _3115[31:2];
    assign _3118 = { _4542,
                     _3117 };
    assign _3113 = _3111[31:1];
    assign _3114 = { _606,
                     _3113 };
    assign _3111 = { _312,
                     _3007 };
    assign _3109 = _3104[0:0];
    assign _3115 = _3109 ? _3114 : _3111;
    assign _3108 = _3104[1:1];
    assign _3119 = _3108 ? _3118 : _3115;
    assign _3107 = _3104[2:2];
    assign _3123 = _3107 ? _3122 : _3119;
    assign _3106 = _3104[3:3];
    assign _3127 = _3106 ? _3126 : _3123;
    assign _3104 = _1012 - _3034;
    assign _3105 = _3104[4:4];
    assign _3131 = _3105 ? _3130 : _3127;
    assign _3132 = _3131[15:0];
    assign _3160 = _980 ? _3159 : _3132;
    assign _3095 = _3094[15:0];
    assign _3097 = { _3095,
                     _312 };
    assign _3091 = _3090[23:0];
    assign _3093 = { _3091,
                     _576 };
    assign _3087 = _3086[27:0];
    assign _3089 = { _3087,
                     _655 };
    assign _3083 = _3082[29:0];
    assign _3085 = { _3083,
                     _4542 };
    assign _3079 = t0_isr_count[0:0];
    assign _3082 = _3079 ? _2888 : _2887;
    assign _3078 = t0_isr_count[1:1];
    assign _3086 = _3078 ? _3085 : _3082;
    assign _3077 = t0_isr_count[2:2];
    assign _3090 = _3077 ? _3089 : _3086;
    assign _3076 = t0_isr_count[3:3];
    assign _3094 = _3076 ? _3093 : _3090;
    assign _3075 = t0_isr_count[4:4];
    assign _3098 = _3075 ? _3097 : _3094;
    assign _3099 = _3098[15:0];
    assign _3100 = ~ _3099;
    assign _3101 = t0_isr & _3100;
    assign _3071 = _3069[31:16];
    assign _3072 = { _312,
                     _3071 };
    assign _3067 = _3065[31:8];
    assign _3068 = { _576,
                     _3067 };
    assign _3063 = _3061[31:4];
    assign _3064 = { _655,
                     _3063 };
    assign _3059 = _3057[31:2];
    assign _3060 = { _4542,
                     _3059 };
    assign _3055 = _3053[31:1];
    assign _3056 = { _606,
                     _3055 };
    assign _1005 = _1004[15:0];
    assign _1007 = { _1005,
                     _312 };
    assign _1001 = _1000[23:0];
    assign _1003 = { _1001,
                     _576 };
    assign _997 = _996[27:0];
    assign _999 = { _997,
                    _655 };
    assign _993 = _992[29:0];
    assign _995 = { _993,
                    _4542 };
    assign _989 = _857[0:0];
    assign _992 = _989 ? _2888 : _2887;
    assign _988 = _857[1:1];
    assign _996 = _988 ? _995 : _992;
    assign _987 = _857[2:2];
    assign _1000 = _987 ? _999 : _996;
    assign _986 = _857[3:3];
    assign _1004 = _986 ? _1003 : _1000;
    assign _985 = _857[4:4];
    assign _1008 = _985 ? _1007 : _1004;
    assign _1009 = _1008[15:0];
    assign _1010 = ~ _1009;
    assign _3005 = _1164 & _1010;
    assign _3000 = _2999[15:0];
    assign _3002 = { _3000,
                     _312 };
    assign _2996 = _2995[23:0];
    assign _2998 = { _2996,
                     _576 };
    assign _2992 = _2991[27:0];
    assign _2994 = { _2992,
                     _655 };
    assign _2988 = _2987[29:0];
    assign _2990 = { _2988,
                     _4542 };
    assign _2984 = _2983[30:0];
    assign _2986 = { _2984,
                     _606 };
    assign _2983 = { _312,
                     t0_isr };
    assign _2981 = _857[0:0];
    assign _2987 = _2981 ? _2986 : _2983;
    assign _2980 = _857[1:1];
    assign _2991 = _2980 ? _2990 : _2987;
    assign _2979 = _857[2:2];
    assign _2995 = _2979 ? _2994 : _2991;
    assign _2978 = _857[3:3];
    assign _2999 = _2978 ? _2998 : _2995;
    assign _2977 = _857[4:4];
    assign _3003 = _2977 ? _3002 : _2999;
    assign _3004 = _3003[15:0];
    assign _3006 = _3004 | _3005;
    assign _2973 = _2971[31:16];
    assign _2974 = { _312,
                     _2973 };
    assign _2969 = _2967[31:8];
    assign _2970 = { _576,
                     _2969 };
    assign _2965 = _2963[31:4];
    assign _2966 = { _655,
                     _2965 };
    assign _2961 = _2959[31:2];
    assign _2962 = { _4542,
                     _2961 };
    assign _2957 = _2955[31:1];
    assign _2958 = { _606,
                     _2957 };
    assign _1153 = _1246 < _857;
    assign _1150 = _792[7:7];
    assign _1149 = _792[6:6];
    assign _1148 = _792[5:5];
    assign _1147 = _792[4:4];
    assign _1146 = _792[3:3];
    assign _1145 = _792[2:2];
    assign _1144 = _792[1:1];
    assign _1143 = _792[0:0];
    always @* begin
        case (cfg_t0_in_base)
        0:
            _1151 <= _1143;
        1:
            _1151 <= _1144;
        2:
            _1151 <= _1145;
        3:
            _1151 <= _1146;
        4:
            _1151 <= _1147;
        5:
            _1151 <= _1148;
        6:
            _1151 <= _1149;
        default:
            _1151 <= _1150;
        endcase
    end
    assign _1154 = _1151 & _1153;
    assign _1141 = _1168 < _857;
    assign _1138 = _792[7:7];
    assign _1137 = _792[6:6];
    assign _1136 = _792[5:5];
    assign _1135 = _792[4:4];
    assign _1134 = _792[3:3];
    assign _1133 = _792[2:2];
    assign _1132 = _792[1:1];
    assign _1131 = _792[0:0];
    assign _1130 = cfg_t0_in_base + _659;
    always @* begin
        case (_1130)
        0:
            _1139 <= _1131;
        1:
            _1139 <= _1132;
        2:
            _1139 <= _1133;
        3:
            _1139 <= _1134;
        4:
            _1139 <= _1135;
        5:
            _1139 <= _1136;
        6:
            _1139 <= _1137;
        default:
            _1139 <= _1138;
        endcase
    end
    assign _1142 = _1139 & _1141;
    assign _1126 = 5'b00010;
    assign _1127 = _1126 < _857;
    assign _1124 = _792[7:7];
    assign _1123 = _792[6:6];
    assign _1122 = _792[5:5];
    assign _1121 = _792[4:4];
    assign _1120 = _792[3:3];
    assign _1119 = _792[2:2];
    assign _1118 = _792[1:1];
    assign _1117 = _792[0:0];
    assign _1116 = cfg_t0_in_base + _4407;
    always @* begin
        case (_1116)
        0:
            _1125 <= _1117;
        1:
            _1125 <= _1118;
        2:
            _1125 <= _1119;
        3:
            _1125 <= _1120;
        4:
            _1125 <= _1121;
        5:
            _1125 <= _1122;
        6:
            _1125 <= _1123;
        default:
            _1125 <= _1124;
        endcase
    end
    assign _1128 = _1125 & _1127;
    assign _1112 = 5'b00011;
    assign _1113 = _1112 < _857;
    assign _1110 = _792[7:7];
    assign _1109 = _792[6:6];
    assign _1108 = _792[5:5];
    assign _1107 = _792[4:4];
    assign _1106 = _792[3:3];
    assign _1105 = _792[2:2];
    assign _1104 = _792[1:1];
    assign _1103 = _792[0:0];
    assign _1102 = cfg_t0_in_base + _965;
    always @* begin
        case (_1102)
        0:
            _1111 <= _1103;
        1:
            _1111 <= _1104;
        2:
            _1111 <= _1105;
        3:
            _1111 <= _1106;
        4:
            _1111 <= _1107;
        5:
            _1111 <= _1108;
        6:
            _1111 <= _1109;
        default:
            _1111 <= _1110;
        endcase
    end
    assign _1114 = _1111 & _1113;
    assign _1098 = 5'b00100;
    assign _1099 = _1098 < _857;
    assign _1096 = _792[7:7];
    assign _1095 = _792[6:6];
    assign _1094 = _792[5:5];
    assign _1093 = _792[4:4];
    assign _1092 = _792[3:3];
    assign _1091 = _792[2:2];
    assign _1090 = _792[1:1];
    assign _1089 = _792[0:0];
    assign _1088 = cfg_t0_in_base + _4551;
    always @* begin
        case (_1088)
        0:
            _1097 <= _1089;
        1:
            _1097 <= _1090;
        2:
            _1097 <= _1091;
        3:
            _1097 <= _1092;
        4:
            _1097 <= _1093;
        5:
            _1097 <= _1094;
        6:
            _1097 <= _1095;
        default:
            _1097 <= _1096;
        endcase
    end
    assign _1100 = _1097 & _1099;
    assign _1084 = 5'b00101;
    assign _1085 = _1084 < _857;
    assign _1082 = _792[7:7];
    assign _1081 = _792[6:6];
    assign _1080 = _792[5:5];
    assign _1079 = _792[4:4];
    assign _1078 = _792[3:3];
    assign _1077 = _792[2:2];
    assign _1076 = _792[1:1];
    assign _1075 = _792[0:0];
    assign _1074 = cfg_t0_in_base + _709;
    always @* begin
        case (_1074)
        0:
            _1083 <= _1075;
        1:
            _1083 <= _1076;
        2:
            _1083 <= _1077;
        3:
            _1083 <= _1078;
        4:
            _1083 <= _1079;
        5:
            _1083 <= _1080;
        6:
            _1083 <= _1081;
        default:
            _1083 <= _1082;
        endcase
    end
    assign _1086 = _1083 & _1085;
    assign _1070 = 5'b00110;
    assign _1071 = _1070 < _857;
    assign _1068 = _792[7:7];
    assign _1067 = _792[6:6];
    assign _1066 = _792[5:5];
    assign _1065 = _792[4:4];
    assign _1064 = _792[3:3];
    assign _1063 = _792[2:2];
    assign _1062 = _792[1:1];
    assign _1061 = _792[0:0];
    assign _1060 = cfg_t0_in_base + _951;
    always @* begin
        case (_1060)
        0:
            _1069 <= _1061;
        1:
            _1069 <= _1062;
        2:
            _1069 <= _1063;
        3:
            _1069 <= _1064;
        4:
            _1069 <= _1065;
        5:
            _1069 <= _1066;
        6:
            _1069 <= _1067;
        default:
            _1069 <= _1068;
        endcase
    end
    assign _1072 = _1069 & _1071;
    assign _1056 = 5'b00111;
    assign _1057 = _1056 < _857;
    assign _1054 = _792[7:7];
    assign _1053 = _792[6:6];
    assign _1052 = _792[5:5];
    assign _1051 = _792[4:4];
    assign _1050 = _792[3:3];
    assign _1049 = _792[2:2];
    assign _1048 = _792[1:1];
    assign _1047 = _792[0:0];
    assign _2936 = _622[2:0];
    assign _2933 = 7'b1000100;
    assign _2934 = _618 == _2933;
    assign _2932 = _612 & _616;
    assign _2935 = _2932 & _2934;
    assign _2937 = _2935 ? _2936 : cfg_t0_in_base;
    assign _68 = _2937;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_in_base <= _473;
        else
            cfg_t0_in_base <= _68;
    end
    assign _1046 = cfg_t0_in_base + _782;
    always @* begin
        case (_1046)
        0:
            _1055 <= _1047;
        1:
            _1055 <= _1048;
        2:
            _1055 <= _1049;
        3:
            _1055 <= _1050;
        4:
            _1055 <= _1051;
        5:
            _1055 <= _1052;
        6:
            _1055 <= _1053;
        default:
            _1055 <= _1054;
        endcase
    end
    assign _1058 = _1055 & _1057;
    assign _1155 = { _1058,
                     _1072,
                     _1086,
                     _1100,
                     _1114,
                     _1128,
                     _1142,
                     _1154 };
    assign _1156 = { _576,
                     _1155 };
    assign _1043 = _132[8:7];
    always @* begin
        case (_1043)
        0:
            _1164 <= _1156;
        1:
            _1164 <= t0_x;
        2:
            _1164 <= t0_y;
        default:
            _1164 <= _312;
        endcase
    end
    assign _2955 = { _1164,
                     t0_isr };
    assign _2954 = _857[0:0];
    assign _2959 = _2954 ? _2958 : _2955;
    assign _2953 = _857[1:1];
    assign _2963 = _2953 ? _2962 : _2959;
    assign _2952 = _857[2:2];
    assign _2967 = _2952 ? _2966 : _2963;
    assign _2951 = _857[3:3];
    assign _2971 = _2951 ? _2970 : _2967;
    assign _2950 = _857[4:4];
    assign _2975 = _2950 ? _2974 : _2971;
    assign _2976 = _2975[15:0];
    assign _3007 = _980 ? _3006 : _2976;
    assign _3009 = _863 ? _312 : _3007;
    assign _2948 = _821 ? t0_isr : _312;
    assign _2943 = _942 == _965;
    assign _2944 = _2943 ? _1565 : t0_isr;
    assign _2945 = _948 ? _2944 : t0_isr;
    assign _2941 = _658 == _709;
    assign _2946 = _2941 ? _2945 : t0_isr;
    assign _2940 = _658 == _4551;
    assign _2949 = _2940 ? _2948 : _2946;
    assign _2939 = _658 == _4407;
    assign _3010 = _2939 ? _3009 : _2949;
    assign _3011 = _867 ? _3010 : t0_isr;
    assign _3012 = _653 ? t0_isr : _3011;
    assign _3013 = _647 ? t0_isr : _3012;
    assign _3015 = _641 ? _312 : _3013;
    assign _69 = _3015;
    assign _70 = _69;
    always @(posedge _146) begin
        if (_144)
            t0_isr <= _312;
        else
            t0_isr <= _70;
    end
    assign _3053 = { _312,
                     t0_isr };
    assign _3051 = _3046[0:0];
    assign _3057 = _3051 ? _3056 : _3053;
    assign _3050 = _3046[1:1];
    assign _3061 = _3050 ? _3060 : _3057;
    assign _3049 = _3046[2:2];
    assign _3065 = _3049 ? _3064 : _3061;
    assign _3048 = _3046[3:3];
    assign _3069 = _3048 ? _3068 : _3065;
    assign _3032 = _3030[4:0];
    assign _3029 = { gnd,
                     _857 };
    assign _3028 = { gnd,
                     t0_isr_count };
    assign _3030 = _3028 + _3029;
    assign _3027 = 6'b010000;
    assign _3031 = _3027 < _3030;
    assign _3034 = _3031 ? _1012 : _3032;
    assign _860 = { gnd,
                    cfg_t0_threshold };
    assign _858 = { gnd,
                    _857 };
    assign _851 = { gnd,
                    t0_isr_count };
    assign _859 = _851 + _858;
    assign _861 = _859 < _860;
    assign _862 = ~ _861;
    assign _846 = cfg_t0_shift[3:3];
    assign _845 = _658 == _4407;
    assign _847 = _845 & _846;
    assign _863 = _847 & _862;
    assign _3036 = _863 ? _1246 : _3034;
    assign _3025 = _821 ? t0_isr_count : _1246;
    assign _3019 = _942 == _965;
    assign _3021 = _3019 ? _1246 : t0_isr_count;
    assign _3022 = _948 ? _3021 : t0_isr_count;
    assign _3018 = _658 == _709;
    assign _3023 = _3018 ? _3022 : t0_isr_count;
    assign _3017 = _658 == _4551;
    assign _3026 = _3017 ? _3025 : _3023;
    assign _3016 = _658 == _4407;
    assign _3037 = _3016 ? _3036 : _3026;
    assign _3038 = _867 ? _3037 : t0_isr_count;
    assign _3039 = _653 ? t0_isr_count : _3038;
    assign _3040 = _647 ? t0_isr_count : _3039;
    assign _3042 = _641 ? _1246 : _3040;
    assign _71 = _3042;
    assign _72 = _71;
    always @(posedge _146) begin
        if (_144)
            t0_isr_count <= _1246;
        else
            t0_isr_count <= _72;
    end
    assign _3046 = _1012 - t0_isr_count;
    assign _3047 = _3046[4:4];
    assign _3073 = _3047 ? _3072 : _3069;
    assign _3074 = _3073[15:0];
    assign _980 = cfg_t0_shift[1:1];
    assign _3102 = _980 ? _3101 : _3074;
    assign _3044 = _658 == _4407;
    assign _3161 = _3044 ? _3160 : _3102;
    assign _73 = _3161;
    always @(posedge _146) begin
        if (_144)
            t0_rx_mem_0 <= _312;
        else
            if (_384)
                t0_rx_mem_0 <= _73;
    end
    assign _3194 = t0_rx_rd + _231;
    assign _3191 = ~ _3190;
    assign _3186 = _1479 == _606;
    assign _3187 = _90 & _3186;
    assign _3182 = ~ _2706;
    assign _3178 = _1479 == _606;
    assign _3176 = _1487 == _234;
    assign _3179 = _3176 & _3178;
    assign _3180 = ~ _3179;
    assign _3172 = t0_rx_level == _473;
    assign _3173 = ~ _3172;
    assign _3168 = 7'b1001001;
    assign _3169 = _326 == _3168;
    assign _3165 = _325[7:7];
    assign _3166 = ~ _3165;
    assign _3167 = _3164 & _3166;
    assign _3170 = _3167 & _3169;
    assign _3174 = _3170 & _3173;
    assign _74 = _3174;
    assign _3181 = _74 & _3180;
    assign _3183 = _3181 & _3182;
    assign _3184 = _150 | _3183;
    assign _3188 = _3184 | _3187;
    assign _3192 = _3188 & _3191;
    assign _3195 = _3192 ? _3194 : t0_rx_rd;
    assign _75 = _3195;
    always @(posedge _146) begin
        if (_144)
            t0_rx_rd <= _4542;
        else
            t0_rx_rd <= _75;
    end
    always @* begin
        case (t0_rx_rd)
        0:
            _404 <= t0_rx_mem_0;
        1:
            _404 <= t0_rx_mem_1;
        2:
            _404 <= t0_rx_mem_2;
        default:
            _404 <= t0_rx_mem_3;
        endcase
    end
    assign _3198 = _1479 ? _511 : _404;
    assign _3199 = _90 ? _3198 : _622;
    assign _3197 = _84 ? buf_ptr : _91;
    assign _3196 = ~ _84;
    RM_IHPSG13_1P_1024x16_c2_bm_bist
        sram_buf
        ( .A_CLK(_146),
          .A_MEN(vdd),
          .A_WEN(_84),
          .A_REN(_3196),
          .A_ADDR(_3197),
          .A_DIN(_3199),
          .A_DLY(vdd),
          .A_BM(_4454),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_532),
          .A_BIST_DIN(_312),
          .A_BIST_BM(_312),
          .A_DOUT(_3205[15:0]) );
    assign _76 = _3205;
    assign _77 = _76;
    assign _2692 = _1479 == _2701;
    assign _2711 = t1_tx_level == _4551;
    assign _1506 = ~ _824;
    assign _1580 = _1578[4:0];
    assign _855 = { gnd,
                    _852 };
    assign _852 = _132[3:0];
    assign _854 = _852 == _655;
    assign _857 = _854 ? _1012 : _855;
    assign _1577 = { gnd,
                     _857 };
    assign _3226 = _1586 ? _1246 : _1582;
    assign _3223 = _821 ? _1246 : _3213;
    assign _3217 = _942 == _4551;
    assign _3219 = _3217 ? _1246 : _3213;
    assign _3220 = _948 ? _3219 : _3213;
    assign _3216 = _658 == _709;
    assign _3221 = _3216 ? _3220 : _3213;
    assign _3215 = _658 == _4551;
    assign _3224 = _3215 ? _3223 : _3221;
    assign _3214 = _658 == _965;
    assign _3227 = _3214 ? _3226 : _3224;
    assign _1515 = ~ _824;
    assign _355 = 5'b01000;
    assign _3210 = _622[4:0];
    assign _3207 = 7'b1000101;
    assign _3208 = _618 == _3207;
    assign _3206 = _612 & _616;
    assign _3209 = _3206 & _3208;
    assign _3211 = _3209 ? _3210 : cfg_t0_threshold;
    assign _78 = _3211;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_threshold <= _355;
        else
            cfg_t0_threshold <= _78;
    end
    assign _840 = t0_osr_count < cfg_t0_threshold;
    assign _841 = ~ _840;
    assign _834 = _658 == _965;
    assign _836 = _834 & _835;
    assign _842 = _836 & _841;
    assign _1514 = _657 & _842;
    assign _1516 = _1514 & _1515;
    assign _3213 = _1516 ? _1246 : t0_osr_count;
    assign _3228 = _867 ? _3227 : _3213;
    assign _3229 = _653 ? t0_osr_count : _3228;
    assign _3230 = _647 ? t0_osr_count : _3229;
    assign _3231 = _641 ? cfg_t0_threshold : _3230;
    assign _79 = _3231;
    assign _80 = _79;
    always @(posedge _146) begin
        if (_144)
            t0_osr_count <= _1246;
        else
            t0_osr_count <= _80;
    end
    assign _1576 = { gnd,
                     t0_osr_count };
    assign _1578 = _1576 + _1577;
    assign _1579 = _3027 < _1578;
    assign _1582 = _1579 ? _1012 : _1580;
    assign _1583 = _1582 < cfg_t0_threshold;
    assign _1584 = ~ _1583;
    assign _3236 = _622[5:0];
    assign _3233 = 7'b1001111;
    assign _3234 = _618 == _3233;
    assign _3232 = _612 & _616;
    assign _3235 = _3232 & _3234;
    assign _3237 = _3235 ? _3236 : cfg_t0_shift;
    assign _81 = _3237;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_shift <= _562;
        else
            cfg_t0_shift <= _81;
    end
    assign _835 = cfg_t0_shift[2:2];
    assign _1572 = _658 == _965;
    assign _1573 = _867 & _1572;
    assign _1574 = _1573 & _835;
    assign _1585 = _1574 & _1584;
    assign _1586 = _1585 & _1515;
    assign _824 = t0_tx_level == _473;
    assign _3242 = ~ _824;
    assign _821 = _132[8:8];
    assign _3239 = _658 == _4551;
    assign _3240 = _657 & _3239;
    assign _3241 = _3240 & _821;
    assign _3243 = _3241 & _3242;
    assign _3244 = _3243 | _1586;
    assign _3245 = _3244 | _1516;
    assign _82 = _3245;
    assign _1507 = _82 & _1506;
    assign _3250 = { _4542,
                     _1507 };
    assign _1498 = ~ _1497;
    assign _1491 = _1479 == _606;
    assign _1489 = _1487 == _231;
    assign _1492 = _1489 & _1491;
    assign _1493 = ~ _1492;
    assign _1484 = 7'b1001000;
    assign _1485 = _618 == _1484;
    assign _1483 = _612 & _616;
    assign _1486 = _1483 & _1485;
    assign _1494 = _1486 & _1493;
    assign _1481 = _1479 == _606;
    assign _1482 = _93 & _1481;
    assign _1495 = _1482 | _1494;
    assign _1499 = _1495 & _1498;
    assign _3247 = { _4542,
                     _1499 };
    assign _3248 = t0_tx_level + _3247;
    assign _3251 = _3248 - _3250;
    assign _83 = _3251;
    always @(posedge _146) begin
        if (_144)
            t0_tx_level <= _473;
        else
            t0_tx_level <= _83;
    end
    assign _1497 = t0_tx_level == _4551;
    assign _3344 = _1479 ? _2711 : _1497;
    assign _3345 = ~ _3344;
    assign _3341 = _2706 & _1479;
    assign _3342 = ~ _3341;
    assign _3262 = _90 | _3261;
    assign _84 = _3262;
    always @(posedge _146) begin
        if (_144)
            buf_wrote <= _606;
        else
            buf_wrote <= _84;
    end
    assign _3339 = ~ buf_wrote;
    assign _3323 = _622[9:0];
    assign _3321 = buf_ptr + _1451;
    assign _3266 = 7'b1101011;
    assign _3267 = _326 == _3266;
    assign _3263 = _325[7:7];
    assign _3264 = ~ _3263;
    assign _3265 = _3164 & _3264;
    assign _3268 = _3265 & _3267;
    assign _85 = _3268;
    assign _3318 = _85 & _3260;
    assign _3259 = _1487 == _874;
    assign _3257 = _1487 == _4542;
    assign _3260 = _3257 | _3259;
    assign _3254 = _618 == _3266;
    assign _3252 = _612 & _616;
    assign _3255 = _3252 & _3254;
    assign _3261 = _3255 & _3260;
    assign _2924 = ~ _2923;
    assign _2919 = _1479 == _2701;
    assign _2920 = _90 & _2919;
    assign _2914 = _1479 == _2701;
    assign _2912 = _1487 == _234;
    assign _2915 = _2912 & _2914;
    assign _2916 = ~ _2915;
    assign _3276 = t1_rx_level == _473;
    assign _3277 = ~ _3276;
    assign _3272 = 7'b1011001;
    assign _326 = _325[6:0];
    assign _3273 = _326 == _3272;
    assign _3269 = _325[7:7];
    assign _3270 = ~ _3269;
    assign _3163 = host_bit_count == _1056;
    assign _3164 = _310 & _3163;
    assign _3271 = _3164 & _3270;
    assign _3274 = _3271 & _3273;
    assign _3278 = _3274 & _3277;
    assign _86 = _3278;
    assign _2917 = _86 & _2916;
    assign _2921 = _2917 | _2920;
    assign _2925 = _2921 & _2924;
    assign _3292 = { _4542,
                     _2925 };
    assign _484 = ~ _483;
    assign _3286 = _2347 & _2343;
    assign _483 = t1_rx_level == _4551;
    assign _3284 = ~ _483;
    assign _3282 = ~ _2301;
    assign _3280 = _2269 == _4551;
    assign _3281 = _2268 & _3280;
    assign _3283 = _3281 & _3282;
    assign _3285 = _3283 & _3284;
    assign _3287 = _3285 | _3286;
    assign _87 = _3287;
    assign _485 = _87 & _484;
    assign _3289 = { _4542,
                     _485 };
    assign _3290 = t1_rx_level + _3289;
    assign _3293 = _3290 - _3292;
    assign _88 = _3293;
    always @(posedge _146) begin
        if (_144)
            t1_rx_level <= _473;
        else
            t1_rx_level <= _88;
    end
    assign _2923 = t1_rx_level == _473;
    assign _3309 = _1479 ? _2923 : _3190;
    assign _3310 = ~ _3309;
    assign _1479 = cfg_buf_ctrl[2:2];
    assign _3305 = ~ _1479;
    assign _3306 = _2706 & _3305;
    assign _3307 = ~ _3306;
    assign _3298 = _622[9:0];
    assign _3295 = 7'b1101010;
    assign _3296 = _618 == _3295;
    assign _3294 = _612 & _616;
    assign _3297 = _3294 & _3296;
    assign _3299 = _3297 ? _3298 : cfg_buf_end;
    assign _89 = _3299;
    always @(posedge _146) begin
        if (_144)
            cfg_buf_end <= _532;
        else
            cfg_buf_end <= _89;
    end
    assign _3302 = buf_ptr == cfg_buf_end;
    assign _3303 = ~ _3302;
    assign _3301 = _1487 == _234;
    assign _3304 = _3301 & _3303;
    assign _3308 = _3304 & _3307;
    assign _3311 = _3308 & _3310;
    assign _90 = _3311;
    assign _3316 = _93 | _90;
    assign _3317 = _3316 | _3261;
    assign _3319 = _3317 | _3318;
    assign _3322 = _3319 ? _3321 : buf_ptr;
    assign _3313 = 7'b1101001;
    assign _3314 = _618 == _3313;
    assign _3312 = _612 & _616;
    assign _3315 = _3312 & _3314;
    assign _3324 = _3315 ? _3323 : _3322;
    assign _91 = _3324;
    always @(posedge _146) begin
        if (_144)
            buf_ptr <= _532;
        else
            buf_ptr <= _91;
    end
    assign _3333 = buf_ptr == cfg_buf_end;
    assign _3334 = ~ _3333;
    assign _3329 = _622[2:0];
    assign _3326 = 7'b1101000;
    assign _3327 = _618 == _3326;
    assign _3325 = _612 & _616;
    assign _3328 = _3325 & _3327;
    assign _3330 = _3328 ? _3329 : cfg_buf_ctrl;
    assign _92 = _3330;
    always @(posedge _146) begin
        if (_144)
            cfg_buf_ctrl <= _473;
        else
            cfg_buf_ctrl <= _92;
    end
    assign _1487 = cfg_buf_ctrl[1:0];
    assign _3332 = _1487 == _231;
    assign _3335 = _3332 & _3334;
    assign _3340 = _3335 & _3339;
    assign _3343 = _3340 & _3342;
    assign _3346 = _3343 & _3345;
    assign _93 = _3346;
    assign _2693 = _93 & _2692;
    assign _3405 = _2693 ? _77 : _622;
    assign _3406 = _150 ? _63 : _3405;
    always @(posedge _146) begin
        if (_144)
            t1_tx_mem_0 <= _312;
        else
            if (_3411)
                t1_tx_mem_0 <= _3406;
    end
    assign _3380 = t1_tx_rd + _231;
    assign _3374 = ~ _2304;
    assign _3351 = ~ _2304;
    assign _3348 = _2269 == _4551;
    assign _3349 = _2268 & _3348;
    assign _3350 = _3349 & _2301;
    assign _3352 = _3350 & _3351;
    assign _3370 = _3352 | _3369;
    assign _3373 = _3370 | _3372;
    assign _94 = _3373;
    assign _3375 = _94 & _3374;
    assign _3381 = _3375 ? _3380 : t1_tx_rd;
    assign _95 = _3381;
    always @(posedge _146) begin
        if (_144)
            t1_tx_rd <= _4542;
        else
            t1_tx_rd <= _95;
    end
    always @* begin
        case (t1_tx_rd)
        0:
            _3431 <= t1_tx_mem_0;
        1:
            _3431 <= t1_tx_mem_1;
        2:
            _3431 <= t1_tx_mem_2;
        default:
            _3431 <= t1_tx_mem_3;
        endcase
    end
    assign _2304 = t1_tx_level == _473;
    assign _3368 = ~ _2304;
    assign _3362 = _3360[4:0];
    assign _3359 = { gnd,
                     _2337 };
    assign _3358 = { gnd,
                     t1_osr_count };
    assign _3360 = _3358 + _3359;
    assign _3361 = _3027 < _3360;
    assign _3364 = _3361 ? _1012 : _3362;
    assign _3365 = _3364 < cfg_t1_threshold;
    assign _3366 = ~ _3365;
    assign _3354 = _2269 == _965;
    assign _3355 = _2347 & _3354;
    assign _3356 = _3355 & _2315;
    assign _3367 = _3356 & _3366;
    assign _3369 = _3367 & _3368;
    assign _3399 = _3369 ? _1246 : _3364;
    assign _3396 = _2301 ? _1246 : _3383;
    assign _3390 = _2422 == _4551;
    assign _3392 = _3390 ? _1246 : _3383;
    assign _3393 = _2428 ? _3392 : _3383;
    assign _3388 = _2269 == _709;
    assign _3394 = _3388 ? _3393 : _3383;
    assign _3387 = _2269 == _4551;
    assign _3397 = _3387 ? _3396 : _3394;
    assign _3385 = _2269 == _965;
    assign _3400 = _3385 ? _3399 : _3397;
    assign _3383 = _3372 ? _1246 : t1_osr_count;
    assign _3401 = _2347 ? _3400 : _3383;
    assign _3402 = _2264 ? t1_osr_count : _3401;
    assign _3403 = _2258 ? t1_osr_count : _3402;
    assign _3404 = _2252 ? cfg_t1_threshold : _3403;
    assign _96 = _3404;
    assign _97 = _96;
    always @(posedge _146) begin
        if (_144)
            t1_osr_count <= _1246;
        else
            t1_osr_count <= _97;
    end
    assign _2320 = t1_osr_count < cfg_t1_threshold;
    assign _2321 = ~ _2320;
    assign _2315 = cfg_t1_shift[2:2];
    assign _2314 = _2269 == _965;
    assign _2316 = _2314 & _2315;
    assign _2322 = _2316 & _2321;
    assign _3371 = _2268 & _2322;
    assign _3372 = _3371 & _3368;
    assign _3432 = _3372 ? _3431 : t1_osr;
    assign _3513 = _2347 ? _3512 : _3432;
    assign _3514 = _2264 ? t1_osr : _3513;
    assign _3515 = _2258 ? t1_osr : _3514;
    assign _3517 = _2252 ? _312 : _3515;
    assign _98 = _3517;
    assign _99 = _98;
    always @(posedge _146) begin
        if (_144)
            t1_osr <= _312;
        else
            t1_osr <= _99;
    end
    assign _2485 = _2484[15:0];
    assign _2487 = { _2485,
                     _312 };
    assign _2481 = _2480[23:0];
    assign _2483 = { _2481,
                     _576 };
    assign _2477 = _2476[27:0];
    assign _2479 = { _2477,
                     _655 };
    assign _2473 = _2472[29:0];
    assign _2475 = { _2473,
                     _4542 };
    assign _2469 = _2337[0:0];
    assign _2472 = _2469 ? _2888 : _2887;
    assign _2468 = _2337[1:1];
    assign _2476 = _2468 ? _2475 : _2472;
    assign _2467 = _2337[2:2];
    assign _2480 = _2467 ? _2479 : _2476;
    assign _2466 = _2337[3:3];
    assign _2484 = _2466 ? _2483 : _2480;
    assign _2465 = _2337[4:4];
    assign _2488 = _2465 ? _2487 : _2484;
    assign _2489 = _2488[15:0];
    assign _2490 = ~ _2489;
    assign _2857 = _2644 & _2490;
    assign _2852 = _2851[15:0];
    assign _2854 = { _2852,
                     _312 };
    assign _2848 = _2847[23:0];
    assign _2850 = { _2848,
                     _576 };
    assign _2844 = _2843[27:0];
    assign _2846 = { _2844,
                     _655 };
    assign _2840 = _2839[29:0];
    assign _2842 = { _2840,
                     _4542 };
    assign _2836 = _2835[30:0];
    assign _2838 = { _2836,
                     _606 };
    assign _2835 = { _312,
                     t1_isr };
    assign _2833 = _2337[0:0];
    assign _2839 = _2833 ? _2838 : _2835;
    assign _2832 = _2337[1:1];
    assign _2843 = _2832 ? _2842 : _2839;
    assign _2831 = _2337[2:2];
    assign _2847 = _2831 ? _2846 : _2843;
    assign _2830 = _2337[3:3];
    assign _2851 = _2830 ? _2850 : _2847;
    assign _2829 = _2337[4:4];
    assign _2855 = _2829 ? _2854 : _2851;
    assign _2856 = _2855[15:0];
    assign _2858 = _2856 | _2857;
    assign _2825 = _2823[31:16];
    assign _2826 = { _312,
                     _2825 };
    assign _2821 = _2819[31:8];
    assign _2822 = { _576,
                     _2821 };
    assign _2817 = _2815[31:4];
    assign _2818 = { _655,
                     _2817 };
    assign _2813 = _2811[31:2];
    assign _2814 = { _4542,
                     _2813 };
    assign _2809 = _2807[31:1];
    assign _2810 = { _606,
                     _2809 };
    assign _2633 = _1246 < _2337;
    assign _2630 = _792[7:7];
    assign _2629 = _792[6:6];
    assign _2628 = _792[5:5];
    assign _2627 = _792[4:4];
    assign _2626 = _792[3:3];
    assign _2625 = _792[2:2];
    assign _2624 = _792[1:1];
    assign _2623 = _792[0:0];
    always @* begin
        case (cfg_t1_in_base)
        0:
            _2631 <= _2623;
        1:
            _2631 <= _2624;
        2:
            _2631 <= _2625;
        3:
            _2631 <= _2626;
        4:
            _2631 <= _2627;
        5:
            _2631 <= _2628;
        6:
            _2631 <= _2629;
        default:
            _2631 <= _2630;
        endcase
    end
    assign _2634 = _2631 & _2633;
    assign _2621 = _1168 < _2337;
    assign _2618 = _792[7:7];
    assign _2617 = _792[6:6];
    assign _2616 = _792[5:5];
    assign _2615 = _792[4:4];
    assign _2614 = _792[3:3];
    assign _2613 = _792[2:2];
    assign _2612 = _792[1:1];
    assign _2611 = _792[0:0];
    assign _2610 = cfg_t1_in_base + _659;
    always @* begin
        case (_2610)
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
    assign _2622 = _2619 & _2621;
    assign _2607 = _1126 < _2337;
    assign _2604 = _792[7:7];
    assign _2603 = _792[6:6];
    assign _2602 = _792[5:5];
    assign _2601 = _792[4:4];
    assign _2600 = _792[3:3];
    assign _2599 = _792[2:2];
    assign _2598 = _792[1:1];
    assign _2597 = _792[0:0];
    assign _2596 = cfg_t1_in_base + _4407;
    always @* begin
        case (_2596)
        0:
            _2605 <= _2597;
        1:
            _2605 <= _2598;
        2:
            _2605 <= _2599;
        3:
            _2605 <= _2600;
        4:
            _2605 <= _2601;
        5:
            _2605 <= _2602;
        6:
            _2605 <= _2603;
        default:
            _2605 <= _2604;
        endcase
    end
    assign _2608 = _2605 & _2607;
    assign _2593 = _1112 < _2337;
    assign _2590 = _792[7:7];
    assign _2589 = _792[6:6];
    assign _2588 = _792[5:5];
    assign _2587 = _792[4:4];
    assign _2586 = _792[3:3];
    assign _2585 = _792[2:2];
    assign _2584 = _792[1:1];
    assign _2583 = _792[0:0];
    assign _2582 = cfg_t1_in_base + _965;
    always @* begin
        case (_2582)
        0:
            _2591 <= _2583;
        1:
            _2591 <= _2584;
        2:
            _2591 <= _2585;
        3:
            _2591 <= _2586;
        4:
            _2591 <= _2587;
        5:
            _2591 <= _2588;
        6:
            _2591 <= _2589;
        default:
            _2591 <= _2590;
        endcase
    end
    assign _2594 = _2591 & _2593;
    assign _2579 = _1098 < _2337;
    assign _2576 = _792[7:7];
    assign _2575 = _792[6:6];
    assign _2574 = _792[5:5];
    assign _2573 = _792[4:4];
    assign _2572 = _792[3:3];
    assign _2571 = _792[2:2];
    assign _2570 = _792[1:1];
    assign _2569 = _792[0:0];
    assign _2568 = cfg_t1_in_base + _4551;
    always @* begin
        case (_2568)
        0:
            _2577 <= _2569;
        1:
            _2577 <= _2570;
        2:
            _2577 <= _2571;
        3:
            _2577 <= _2572;
        4:
            _2577 <= _2573;
        5:
            _2577 <= _2574;
        6:
            _2577 <= _2575;
        default:
            _2577 <= _2576;
        endcase
    end
    assign _2580 = _2577 & _2579;
    assign _2565 = _1084 < _2337;
    assign _2562 = _792[7:7];
    assign _2561 = _792[6:6];
    assign _2560 = _792[5:5];
    assign _2559 = _792[4:4];
    assign _2558 = _792[3:3];
    assign _2557 = _792[2:2];
    assign _2556 = _792[1:1];
    assign _2555 = _792[0:0];
    assign _2554 = cfg_t1_in_base + _709;
    always @* begin
        case (_2554)
        0:
            _2563 <= _2555;
        1:
            _2563 <= _2556;
        2:
            _2563 <= _2557;
        3:
            _2563 <= _2558;
        4:
            _2563 <= _2559;
        5:
            _2563 <= _2560;
        6:
            _2563 <= _2561;
        default:
            _2563 <= _2562;
        endcase
    end
    assign _2566 = _2563 & _2565;
    assign _2551 = _1070 < _2337;
    assign _2548 = _792[7:7];
    assign _2547 = _792[6:6];
    assign _2546 = _792[5:5];
    assign _2545 = _792[4:4];
    assign _2544 = _792[3:3];
    assign _2543 = _792[2:2];
    assign _2542 = _792[1:1];
    assign _2541 = _792[0:0];
    assign _2540 = cfg_t1_in_base + _951;
    always @* begin
        case (_2540)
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
    assign _2552 = _2549 & _2551;
    assign _2537 = _1056 < _2337;
    assign _2534 = _792[7:7];
    assign _2533 = _792[6:6];
    assign _2532 = _792[5:5];
    assign _2531 = _792[4:4];
    assign _2530 = _792[3:3];
    assign _2529 = _792[2:2];
    assign _2528 = _792[1:1];
    assign _2527 = _792[0:0];
    assign _3522 = _622[2:0];
    assign _3519 = 7'b1010100;
    assign _3520 = _618 == _3519;
    assign _3518 = _612 & _616;
    assign _3521 = _3518 & _3520;
    assign _3523 = _3521 ? _3522 : cfg_t1_in_base;
    assign _100 = _3523;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_in_base <= _473;
        else
            cfg_t1_in_base <= _100;
    end
    assign _2526 = cfg_t1_in_base + _782;
    always @* begin
        case (_2526)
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
    assign _2538 = _2535 & _2537;
    assign _2635 = { _2538,
                     _2552,
                     _2566,
                     _2580,
                     _2594,
                     _2608,
                     _2622,
                     _2634 };
    assign _2636 = { _576,
                     _2635 };
    assign _2523 = _113[8:7];
    always @* begin
        case (_2523)
        0:
            _2644 <= _2636;
        1:
            _2644 <= t1_x;
        2:
            _2644 <= t1_y;
        default:
            _2644 <= _312;
        endcase
    end
    assign _2807 = { _2644,
                     t1_isr };
    assign _2806 = _2337[0:0];
    assign _2811 = _2806 ? _2810 : _2807;
    assign _2805 = _2337[1:1];
    assign _2815 = _2805 ? _2814 : _2811;
    assign _2804 = _2337[2:2];
    assign _2819 = _2804 ? _2818 : _2815;
    assign _2803 = _2337[3:3];
    assign _2823 = _2803 ? _2822 : _2819;
    assign _2802 = _2337[4:4];
    assign _2827 = _2802 ? _2826 : _2823;
    assign _2828 = _2827[15:0];
    assign _2460 = cfg_t1_shift[1:1];
    assign _2859 = _2460 ? _2858 : _2828;
    assign _3528 = _622[4:0];
    assign _3525 = 7'b1010101;
    assign _3526 = _618 == _3525;
    assign _3524 = _612 & _616;
    assign _3527 = _3524 & _3526;
    assign _3529 = _3527 ? _3528 : cfg_t1_threshold;
    assign _101 = _3529;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_threshold <= _355;
        else
            cfg_t1_threshold <= _101;
    end
    assign _2340 = { gnd,
                     cfg_t1_threshold };
    assign _2338 = { gnd,
                     _2337 };
    assign _2792 = _2790[4:0];
    assign _2335 = { gnd,
                     _2332 };
    assign _2332 = _113[3:0];
    assign _2334 = _2332 == _655;
    assign _2337 = _2334 ? _1012 : _2335;
    assign _2789 = { gnd,
                     _2337 };
    assign _2788 = { gnd,
                     t1_isr_count };
    assign _2790 = _2788 + _2789;
    assign _2791 = _3027 < _2790;
    assign _2794 = _2791 ? _1012 : _2792;
    assign _3544 = _2343 ? _1246 : _2794;
    assign _3541 = _2301 ? t1_isr_count : _1246;
    assign _3535 = _2422 == _965;
    assign _3537 = _3535 ? _1246 : t1_isr_count;
    assign _3538 = _2428 ? _3537 : t1_isr_count;
    assign _3533 = _2269 == _709;
    assign _3539 = _3533 ? _3538 : t1_isr_count;
    assign _3532 = _2269 == _4551;
    assign _3542 = _3532 ? _3541 : _3539;
    assign _3531 = _2269 == _4407;
    assign _3545 = _3531 ? _3544 : _3542;
    assign _3546 = _2347 ? _3545 : t1_isr_count;
    assign _3547 = _2264 ? t1_isr_count : _3546;
    assign _3548 = _2258 ? t1_isr_count : _3547;
    assign _3550 = _2252 ? _1246 : _3548;
    assign _102 = _3550;
    assign _103 = _102;
    always @(posedge _146) begin
        if (_144)
            t1_isr_count <= _1246;
        else
            t1_isr_count <= _103;
    end
    assign _2331 = { gnd,
                     t1_isr_count };
    assign _2339 = _2331 + _2338;
    assign _2341 = _2339 < _2340;
    assign _2342 = ~ _2341;
    assign _3555 = _622[5:0];
    assign _3552 = 7'b1011111;
    assign _3553 = _618 == _3552;
    assign _3551 = _612 & _616;
    assign _3554 = _3551 & _3553;
    assign _3556 = _3554 ? _3555 : cfg_t1_shift;
    assign _104 = _3556;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_shift <= _562;
        else
            cfg_t1_shift <= _104;
    end
    assign _2326 = cfg_t1_shift[3:3];
    assign _2325 = _2269 == _4407;
    assign _2327 = _2325 & _2326;
    assign _2343 = _2327 & _2342;
    assign _3568 = _2343 ? _312 : _2859;
    assign _2301 = _113[8:8];
    assign _3565 = _2301 ? t1_isr : _312;
    assign _3560 = _2422 == _965;
    assign _3561 = _3560 ? _3448 : t1_isr;
    assign _3562 = _2428 ? _3561 : t1_isr;
    assign _3559 = _2269 == _709;
    assign _3563 = _3559 ? _3562 : t1_isr;
    assign _3558 = _2269 == _4551;
    assign _3566 = _3558 ? _3565 : _3563;
    assign _3557 = _2269 == _4407;
    assign _3569 = _3557 ? _3568 : _3566;
    assign _3570 = _2347 ? _3569 : t1_isr;
    assign _3571 = _2264 ? t1_isr : _3570;
    assign _3572 = _2258 ? t1_isr : _3571;
    assign _3574 = _2252 ? _312 : _3572;
    assign _105 = _3574;
    assign _106 = _105;
    always @(posedge _146) begin
        if (_144)
            t1_isr <= _312;
        else
            t1_isr <= _106;
    end
    assign _3438 = { _576,
                     _792 };
    always @* begin
        case (_2425)
        0:
            _3448 <= t1_x;
        1:
            _3448 <= t1_y;
        2:
            _3448 <= _3438;
        3:
            _3448 <= t1_isr;
        4:
            _3448 <= t1_osr;
        5:
            _3448 <= _312;
        default:
            _3448 <= _3447;
        endcase
    end
    assign _3615 = _2422 == _659;
    assign _3616 = _3615 ? _3448 : t1_y;
    assign _2425 = _113[5:3];
    assign _2427 = _2425 < _782;
    assign _2422 = _113[8:6];
    assign _2424 = _2422 < _782;
    assign _2428 = _2424 & _2427;
    assign _3617 = _2428 ? _3616 : t1_y;
    assign _3610 = _113[4:0];
    assign _3611 = { _460,
                     _3610 };
    assign _2353 = _113[8:7];
    assign _3608 = _2353 == _234;
    assign _3612 = _3608 ? _3611 : t1_y;
    assign _3604 = _3589 ? _3603 : t1_y;
    assign _3605 = _3588 ? _3604 : t1_y;
    assign _3581 = _2269 == _782;
    assign _3606 = _3581 ? _3605 : t1_y;
    assign _3579 = _2269 == _951;
    assign _3613 = _3579 ? _3612 : _3606;
    assign _3578 = _2269 == _709;
    assign _3618 = _3578 ? _3617 : _3613;
    assign _3577 = _2269 == _965;
    assign _3623 = _3577 ? _3622 : _3618;
    assign _3576 = _2269 == _473;
    assign _3630 = _3576 ? _3629 : _3623;
    assign _3631 = _2347 ? _3630 : t1_y;
    assign _3632 = _2264 ? t1_y : _3631;
    assign _3633 = _2258 ? t1_y : _3632;
    assign _3635 = _2252 ? _312 : _3633;
    assign _107 = _3635;
    assign _108 = _107;
    always @(posedge _146) begin
        if (_144)
            t1_y <= _312;
        else
            t1_y <= _108;
    end
    assign _3590 = _3589 ? t1_y : t1_x;
    always @* begin
        case (_3582)
        0:
            _3603 <= _3590;
        1:
            _3603 <= _3598;
        2:
            _3603 <= _3599;
        3:
            _3603 <= _3600;
        4:
            _3603 <= _3601;
        default:
            _3603 <= _3602;
        endcase
    end
    assign _3589 = _113[5:5];
    assign _3641 = _3589 ? t1_x : _3603;
    assign _3587 = _3582 < _951;
    assign _3582 = _113[8:6];
    assign _3584 = _3582 == _473;
    assign _3585 = ~ _3584;
    assign _3588 = _3585 & _3587;
    assign _3642 = _3588 ? _3641 : t1_x;
    assign _3640 = _2269 == _782;
    assign _3643 = _3640 ? _3642 : t1_x;
    assign _3639 = _2269 == _951;
    assign _3647 = _3639 ? _3646 : _3643;
    assign _3638 = _2269 == _709;
    assign _3652 = _3638 ? _3651 : _3647;
    assign _3637 = _2269 == _965;
    assign _3656 = _3637 ? _3655 : _3652;
    assign _3636 = _2269 == _473;
    assign _3662 = _3636 ? _3661 : _3656;
    assign _3663 = _2347 ? _3662 : t1_x;
    assign _3664 = _2264 ? t1_x : _3663;
    assign _3665 = _2258 ? t1_x : _3664;
    assign _3667 = _2252 ? _312 : _3665;
    assign _109 = _3667;
    assign _110 = _109;
    always @(posedge _146) begin
        if (_144)
            t1_x <= _312;
        else
            t1_x <= _110;
    end
    assign _3671 = t1_x == _312;
    assign _3672 = ~ _3671;
    assign _3673 = ~ _3672;
    assign _3624 = _113[8:6];
    always @* begin
        case (_3624)
        0:
            _3682 <= vdd;
        1:
            _3682 <= _3673;
        2:
            _3682 <= _3672;
        3:
            _3682 <= _3677;
        4:
            _3682 <= _3676;
        5:
            _3682 <= _3679;
        6:
            _3682 <= _3680;
        default:
            _3682 <= _3681;
        endcase
    end
    assign _3669 = _2269 == _473;
    assign _3683 = _3669 & _3682;
    assign _3689 = _3683 | _3688;
    assign _3697 = _3689 ? _3696 : _3691;
    always @(posedge _146) begin
        if (_144)
            t1_pc <= _576;
        else
            t1_pc <= _112;
    end
    assign _3698 = _2347 ? _3697 : t1_pc;
    assign _3699 = _2264 ? t1_pc : _3698;
    assign _3700 = _2258 ? t1_pc : _3699;
    assign _3701 = _2252 ? cfg_t1_start : _3700;
    assign _111 = _3701;
    assign _112 = _111;
    assign _3706 = _2246 ? _3705 : _112;
    assign _3702 = ~ _2246;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram1
        ( .A_CLK(_146),
          .A_MEN(vdd),
          .A_WEN(_2246),
          .A_REN(_3702),
          .A_ADDR(_3706),
          .A_DIN(_622),
          .A_DLY(vdd),
          .A_BM(_4454),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_576),
          .A_BIST_DIN(_312),
          .A_BIST_BM(_312),
          .A_DOUT(_3712[15:0]) );
    assign _113 = _3712;
    assign _2269 = _113[15:13];
    assign _2271 = _2269 == _659;
    assign _2285 = _2271 & _2284;
    assign _2298 = _2285 & _2297;
    assign _2306 = _2298 | _2305;
    assign _2312 = _2306 | _2311;
    assign _2323 = _2312 | _2322;
    assign _2345 = _2323 | _2344;
    assign _2346 = ~ _2345;
    assign _2267 = t1_delay_left == _655;
    assign _2265 = _2251 & _2257;
    assign _2268 = _2265 & _2267;
    assign _2347 = _2268 & _2346;
    assign _3725 = _2347 ? _3724 : t1_delay_left;
    assign _3728 = _2264 ? _3727 : _3725;
    assign _3729 = _2258 ? t1_delay_left : _3728;
    assign _3731 = _2252 ? _655 : _3729;
    assign _114 = _3731;
    assign _115 = _114;
    always @(posedge _146) begin
        if (_144)
            t1_delay_left <= _655;
        else
            t1_delay_left <= _115;
    end
    assign _2263 = t1_delay_left == _655;
    assign _2264 = ~ _2263;
    assign _4303 = _2264 ? _43 : _4302;
    assign _3743 = cfg_t1_clkdiv - _897;
    assign _3733 = 7'b1011101;
    assign _3734 = _618 == _3733;
    assign _3732 = _612 & _616;
    assign _3735 = _3732 & _3734;
    assign _3736 = _3735 ? _622 : cfg_t1_clkdiv;
    assign _116 = _3736;
    always @(posedge _146) begin
        if (_144)
            cfg_t1_clkdiv <= _312;
        else
            cfg_t1_clkdiv <= _116;
    end
    assign _3741 = cfg_t1_clkdiv == _312;
    assign _3745 = _3741 ? _312 : _3743;
    assign _3739 = t1_div_count - _897;
    assign _3746 = _2257 ? _3745 : _3739;
    assign _3737 = ~ _2251;
    assign _3748 = _3737 ? _312 : _3746;
    assign _117 = _3748;
    always @(posedge _146) begin
        if (_144)
            t1_div_count <= _312;
        else
            t1_div_count <= _117;
    end
    assign _2257 = t1_div_count == _312;
    assign _2258 = ~ _2257;
    assign _4304 = _2258 ? _43 : _4303;
    assign _2245 = ~ _2243;
    assign _2244 = _632[1:1];
    assign _2246 = _2244 & _2245;
    always @(posedge _146) begin
        if (_144)
            t1_loaded <= _606;
        else
            t1_loaded <= _2246;
    end
    assign _2250 = ~ t1_loaded;
    assign _2243 = cfg_ctrl[1:1];
    assign _2251 = _2243 & _2250;
    assign _2252 = ~ _2251;
    assign _4305 = _2252 ? _43 : _4304;
    assign _118 = _4305;
    assign _119 = _118;
    always @(posedge _146) begin
        if (_144)
            pin_out <= _164;
        else
            pin_out <= _119;
    end
    assign _683 = pin_out[7:7];
    assign _679 = ~ cfg_sync_bypass;
    always @(posedge _146) begin
        if (_144)
            pins_sync1 <= _164;
        else
            pins_sync1 <= _122;
    end
    always @(posedge _146) begin
        if (_144)
            pins_sync2 <= _164;
        else
            pins_sync2 <= pins_sync1;
    end
    assign _680 = pins_sync2 & _679;
    assign _4310 = _622[7:0];
    assign _4307 = 7'b1001110;
    assign _4308 = _618 == _4307;
    assign _4306 = _612 & _616;
    assign _4309 = _4306 & _4308;
    assign _4311 = _4309 ? _4310 : cfg_sync_bypass;
    assign _120 = _4311;
    always @(posedge _146) begin
        if (_144)
            cfg_sync_bypass <= _576;
        else
            cfg_sync_bypass <= _120;
    end
    assign _122 = uio_in;
    assign _673 = _122 & cfg_sync_bypass;
    assign _681 = _673 | _680;
    assign _682 = _681[7:7];
    assign _4313 = 7'b1000111;
    assign _4314 = _618 == _4313;
    assign _4312 = _612 & _616;
    assign _4315 = _4312 & _4314;
    assign _4316 = _4315 ? _622 : cfg_pin_modes;
    assign _123 = _4316;
    always @(posedge _146) begin
        if (_144)
            cfg_pin_modes <= _312;
        else
            cfg_pin_modes <= _123;
    end
    assign _672 = cfg_pin_modes[15:14];
    always @* begin
        case (_672)
        0:
            _685 <= _682;
        1:
            _685 <= _683;
        2:
            _685 <= _684;
        default:
            _685 <= _682;
        endcase
    end
    assign _670 = _665 == _951;
    assign _671 = _662 & _670;
    assign _689 = _671 ? smp_strobe : _685;
    assign _4318 = 7'b1100111;
    assign _4319 = _618 == _4318;
    assign _4317 = _612 & _616;
    assign _4320 = _4317 & _4319;
    assign _4321 = _4320 ? _622 : cfg_smp_pre;
    assign _124 = _4321;
    always @(posedge _146) begin
        if (_144)
            cfg_smp_pre <= _312;
        else
            cfg_smp_pre <= _124;
    end
    assign _664 = cfg_smp_pre[12:10];
    assign _663 = cfg_smp_ctrl[3:1];
    assign _665 = _663 + _664;
    assign _667 = _665 == _782;
    assign _569 = 9'b000000000;
    assign _4326 = _622[8:0];
    assign _4323 = 7'b1101100;
    assign _4324 = _618 == _4323;
    assign _4322 = _612 & _616;
    assign _4325 = _4322 & _4324;
    assign _4327 = _4325 ? _4326 : cfg_smp_ctrl;
    assign _125 = _4327;
    always @(posedge _146) begin
        if (_144)
            cfg_smp_ctrl <= _569;
        else
            cfg_smp_ctrl <= _125;
    end
    assign _662 = cfg_smp_ctrl[0:0];
    assign _668 = _662 & _667;
    assign _693 = _668 ? smp_data : _689;
    assign _792 = { _693,
                    _707,
                    _721,
                    _735,
                    _749,
                    _763,
                    _777,
                    _791 };
    assign _1552 = { _576,
                     _792 };
    always @* begin
        case (_945)
        0:
            _1565 <= t0_x;
        1:
            _1565 <= t0_y;
        2:
            _1565 <= _1552;
        3:
            _1565 <= t0_isr;
        4:
            _1565 <= t0_osr;
        5:
            _1565 <= _312;
        default:
            _1565 <= _1564;
        endcase
    end
    assign _4365 = _942 == _659;
    assign _4366 = _4365 ? _1565 : t0_y;
    assign _945 = _132[5:3];
    assign _947 = _945 < _782;
    assign _942 = _132[8:6];
    assign _944 = _942 < _782;
    assign _948 = _944 & _947;
    assign _4367 = _948 ? _4366 : t0_y;
    assign _1705 = _132[4:0];
    assign _1706 = { _460,
                     _1705 };
    assign _873 = _132[8:7];
    assign _4361 = _873 == _234;
    assign _4362 = _4361 ? _1706 : t0_y;
    assign _4357 = _4342 ? _4356 : t0_y;
    assign _4358 = _4341 ? _4357 : t0_y;
    assign _4334 = _658 == _782;
    assign _4359 = _4334 ? _4358 : t0_y;
    assign _4332 = _658 == _951;
    assign _4363 = _4332 ? _4362 : _4359;
    assign _4331 = _658 == _709;
    assign _4368 = _4331 ? _4367 : _4363;
    assign _4330 = _658 == _965;
    assign _4373 = _4330 ? _4372 : _4368;
    assign _4329 = _658 == _473;
    assign _4380 = _4329 ? _4379 : _4373;
    assign _4381 = _867 ? _4380 : t0_y;
    assign _4382 = _653 ? t0_y : _4381;
    assign _4383 = _647 ? t0_y : _4382;
    assign _4385 = _641 ? _312 : _4383;
    assign _126 = _4385;
    assign _127 = _126;
    always @(posedge _146) begin
        if (_144)
            t0_y <= _312;
        else
            t0_y <= _127;
    end
    assign _4343 = _4342 ? t0_y : t0_x;
    always @* begin
        case (_4335)
        0:
            _4356 <= _4343;
        1:
            _4356 <= _4351;
        2:
            _4356 <= _4352;
        3:
            _4356 <= _4353;
        4:
            _4356 <= _4354;
        default:
            _4356 <= _4355;
        endcase
    end
    assign _4342 = _132[5:5];
    assign _4391 = _4342 ? t0_x : _4356;
    assign _4340 = _4335 < _951;
    assign _4335 = _132[8:6];
    assign _4337 = _4335 == _473;
    assign _4338 = ~ _4337;
    assign _4341 = _4338 & _4340;
    assign _4392 = _4341 ? _4391 : t0_x;
    assign _4390 = _658 == _782;
    assign _4393 = _4390 ? _4392 : t0_x;
    assign _4389 = _658 == _951;
    assign _4397 = _4389 ? _4396 : _4393;
    assign _4388 = _658 == _709;
    assign _4402 = _4388 ? _4401 : _4397;
    assign _4387 = _658 == _965;
    assign _4406 = _4387 ? _4405 : _4402;
    assign _4386 = _658 == _473;
    assign _4412 = _4386 ? _4411 : _4406;
    assign _4413 = _867 ? _4412 : t0_x;
    assign _4414 = _653 ? t0_x : _4413;
    assign _4415 = _647 ? t0_x : _4414;
    assign _4417 = _641 ? _312 : _4415;
    assign _128 = _4417;
    assign _129 = _128;
    always @(posedge _146) begin
        if (_144)
            t0_x <= _312;
        else
            t0_x <= _129;
    end
    assign _4421 = t0_x == _312;
    assign _4422 = ~ _4421;
    assign _4423 = ~ _4422;
    assign _4374 = _132[8:6];
    always @* begin
        case (_4374)
        0:
            _4432 <= vdd;
        1:
            _4432 <= _4423;
        2:
            _4432 <= _4422;
        3:
            _4432 <= _4427;
        4:
            _4432 <= _4426;
        5:
            _4432 <= _4429;
        6:
            _4432 <= _4430;
        default:
            _4432 <= _4431;
        endcase
    end
    assign _4419 = _658 == _473;
    assign _4433 = _4419 & _4432;
    assign _4439 = _4433 | _4438;
    assign _4447 = _4439 ? _4446 : _4441;
    always @(posedge _146) begin
        if (_144)
            t0_pc <= _576;
        else
            t0_pc <= _131;
    end
    assign _4448 = _867 ? _4447 : t0_pc;
    assign _4449 = _653 ? t0_pc : _4448;
    assign _4450 = _647 ? t0_pc : _4449;
    assign _4451 = _641 ? cfg_t0_start : _4450;
    assign _130 = _4451;
    assign _131 = _130;
    assign _4453 = _635 ? _3705 : _131;
    assign _4452 = ~ _635;
    RM_IHPSG13_1P_256x16_c2_bm_bist
        sram0
        ( .A_CLK(_146),
          .A_MEN(vdd),
          .A_WEN(_635),
          .A_REN(_4452),
          .A_ADDR(_4453),
          .A_DIN(_622),
          .A_DLY(vdd),
          .A_BM(_4454),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(_576),
          .A_BIST_DIN(_312),
          .A_BIST_BM(_312),
          .A_DOUT(_4459[15:0]) );
    assign _132 = _4459;
    assign _658 = _132[15:13];
    assign _660 = _658 == _659;
    assign _805 = _660 & _804;
    assign _818 = _805 & _817;
    assign _826 = _818 | _825;
    assign _832 = _826 | _831;
    assign _843 = _832 | _842;
    assign _865 = _843 | _864;
    assign _866 = ~ _865;
    assign _867 = _657 & _866;
    assign _4470 = _867 ? _4469 : t0_delay_left;
    assign _652 = t0_delay_left == _655;
    assign _653 = ~ _652;
    assign _4473 = _653 ? _4472 : _4470;
    assign _647 = ~ _646;
    assign _4474 = _647 ? t0_delay_left : _4473;
    assign _641 = ~ _640;
    assign _4476 = _641 ? _655 : _4474;
    assign _133 = _4476;
    assign _134 = _133;
    always @(posedge _146) begin
        if (_144)
            t0_delay_left <= _655;
        else
            t0_delay_left <= _134;
    end
    assign _656 = t0_delay_left == _655;
    assign _4488 = cfg_t0_clkdiv - _897;
    assign _4478 = 7'b1001101;
    assign _4479 = _618 == _4478;
    assign _4477 = _612 & _616;
    assign _4480 = _4477 & _4479;
    assign _4481 = _4480 ? _622 : cfg_t0_clkdiv;
    assign _135 = _4481;
    always @(posedge _146) begin
        if (_144)
            cfg_t0_clkdiv <= _312;
        else
            cfg_t0_clkdiv <= _135;
    end
    assign _4486 = cfg_t0_clkdiv == _312;
    assign _4490 = _4486 ? _312 : _4488;
    assign _4484 = t0_div_count - _897;
    assign _4491 = _646 ? _4490 : _4484;
    assign _4482 = ~ _640;
    assign _4493 = _4482 ? _312 : _4491;
    assign _136 = _4493;
    always @(posedge _146) begin
        if (_144)
            t0_div_count <= _312;
        else
            t0_div_count <= _136;
    end
    assign _646 = t0_div_count == _312;
    assign _634 = ~ _625;
    assign _437 = 6'b110000;
    assign _4498 = _622[5:0];
    assign _4495 = 7'b1010000;
    assign _4496 = _618 == _4495;
    assign _4494 = _612 & _616;
    assign _4497 = _4494 & _4496;
    assign _4499 = _4497 ? _4498 : cfg_load;
    assign _137 = _4499;
    always @(posedge _146) begin
        if (_144)
            cfg_load <= _437;
        else
            cfg_load <= _137;
    end
    assign _631 = cfg_load[5:4];
    assign _627 = 7'b1000000;
    assign _628 = _618 < _627;
    assign _626 = _612 & _616;
    assign _629 = _626 & _628;
    assign _630 = { _629,
                    _629 };
    assign _632 = _630 & _631;
    assign _633 = _632[0:0];
    assign _635 = _633 & _634;
    always @(posedge _146) begin
        if (_144)
            t0_loaded <= _606;
        else
            t0_loaded <= _635;
    end
    assign _639 = ~ t0_loaded;
    assign _625 = cfg_ctrl[0:0];
    assign _640 = _625 & _639;
    assign _654 = _640 & _646;
    assign _657 = _654 & _656;
    assign _4502 = _657 & _4501;
    assign _4504 = _4502 & _4503;
    assign _4506 = _4504 & _4505;
    assign _4508 = _4506 | _4507;
    assign _138 = _4508;
    assign _378 = _138 & _377;
    assign _4510 = { _4542,
                     _378 };
    assign _4511 = t0_rx_level + _4510;
    assign _4514 = _4511 - _4513;
    assign _139 = _4514;
    always @(posedge _146) begin
        if (_144)
            t0_rx_level <= _473;
        else
            t0_rx_level <= _139;
    end
    assign _3190 = t0_rx_level == _473;
    assign _4535 = ~ _3190;
    assign _622 = _324[15:0];
    assign _4533 = _622[2:0];
    assign _618 = host_cmd[6:0];
    assign _4531 = _618 == _627;
    assign _319 = _148[2:2];
    always @(posedge _146) begin
        if (_144)
            host_mosi_s1 <= gnd;
        else
            host_mosi_s1 <= _319;
    end
    always @(posedge _146) begin
        if (_144)
            host_mosi_s2 <= gnd;
        else
            host_mosi_s2 <= host_mosi_s1;
    end
    assign _317 = 23'b00000000000000000000000;
    assign _4515 = _324[22:0];
    assign _4516 = _310 ? _4515 : host_shift_in;
    assign _4517 = host_cs_n_s2 ? host_shift_in : _4516;
    assign _140 = _4517;
    always @(posedge _146) begin
        if (_144)
            host_shift_in <= _317;
        else
            host_shift_in <= _140;
    end
    assign _324 = { host_shift_in,
                    host_mosi_s2 };
    assign _325 = _324[7:0];
    assign _315 = host_bit_count == _1056;
    assign _4518 = _315 ? _325 : host_cmd;
    assign _4519 = _310 ? _4518 : host_cmd;
    assign _4520 = host_cs_n_s2 ? host_cmd : _4519;
    assign _141 = _4520;
    always @(posedge _146) begin
        if (_144)
            host_cmd <= _576;
        else
            host_cmd <= _141;
    end
    assign _616 = host_cmd[7:7];
    assign _610 = 5'b10111;
    assign _4524 = host_bit_count + _1168;
    assign _4521 = 5'b11000;
    assign _4522 = host_bit_count < _4521;
    assign _4525 = _4522 ? _4524 : host_bit_count;
    assign _4526 = _310 ? _4525 : host_bit_count;
    assign _4528 = host_cs_n_s2 ? _1246 : _4526;
    assign _142 = _4528;
    always @(posedge _146) begin
        if (_144)
            host_bit_count <= _1246;
        else
            host_bit_count <= _142;
    end
    assign _611 = host_bit_count == _610;
    assign _282 = _148[1:1];
    always @(posedge _146) begin
        if (_144)
            host_cs_n_s1 <= vdd;
        else
            host_cs_n_s1 <= _282;
    end
    always @(posedge _146) begin
        if (_144)
            host_cs_n_s2 <= vdd;
        else
            host_cs_n_s2 <= host_cs_n_s1;
    end
    assign _309 = ~ host_cs_n_s2;
    always @(posedge _146) begin
        if (_144)
            host_sck_prev <= _606;
        else
            host_sck_prev <= host_sck_s2;
    end
    assign _307 = ~ host_sck_prev;
    assign vdd = 1'b1;
    assign _144 = clear;
    assign _146 = clock;
    assign _148 = ui_in;
    assign _287 = _148[0:0];
    always @(posedge _146) begin
        if (_144)
            host_sck_s1 <= gnd;
        else
            host_sck_s1 <= _287;
    end
    always @(posedge _146) begin
        if (_144)
            host_sck_s2 <= gnd;
        else
            host_sck_s2 <= host_sck_s1;
    end
    assign _308 = host_sck_s2 & _307;
    assign _310 = _308 & _309;
    assign _612 = _310 & _611;
    assign _4529 = _612 & _616;
    assign _4532 = _4529 & _4531;
    assign _4534 = _4532 ? _4533 : cfg_ctrl;
    assign _149 = _4534;
    always @(posedge _146) begin
        if (_144)
            cfg_ctrl <= _473;
        else
            cfg_ctrl <= _149;
    end
    assign _2706 = cfg_ctrl[2:2];
    assign _4536 = _2706 & _4535;
    assign _4538 = _4536 & _4537;
    assign _150 = _4538;
    assign _2694 = _150 | _2693;
    assign _2709 = _2694 | _2708;
    assign _2713 = _2709 & _2712;
    assign _4540 = { _4542,
                     _2713 };
    assign _4541 = t1_tx_level + _4540;
    assign _4544 = _4541 - _4543;
    assign _151 = _4544;
    always @(posedge _146) begin
        if (_144)
            t1_tx_level <= _473;
        else
            t1_tx_level <= _151;
    end
    assign _4546 = t1_tx_level == _4551;
    assign gnd = 1'b0;
    assign _4558 = { gnd,
                     _4546,
                     _4549,
                     _4550,
                     _4552,
                     _4555,
                     _4556,
                     _4557 };
    assign uo_out = _4558;
    assign uio_out = _281;
    assign uio_oe = _240;

endmodule
