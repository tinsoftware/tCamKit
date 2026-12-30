// tCamKit web – chuẩn PoE (IEEE 802.3af / at / bt) và cỡ switch, không phụ thuộc DOM
// [tên, công suất tối đa ở switch (W), tới thiết bị (W)]
export const POE = [['802.3af (PoE)', 15.4, 12.95], ['802.3at (PoE+)', 30, 25.5], ['802.3bt type 3', 60, 51], ['802.3bt type 4', 90, 71.3]];
/** chuẩn thấp nhất cấp đủ `w` W cho thiết bị – null nếu vượt 71,3 W */
export const classFor = (w) => POE.find((p) => w <= p[2]) || null;
export const SWITCH_PORTS = [4, 5, 8, 10, 16, 24, 48];
