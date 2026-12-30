// tCamKit web – công thức DORI (IEC 62676-4), không phụ thuộc DOM (kiểm thử bằng node)
export const DORI = [250, 125, 62.5, 25];   // nhận dạng, nhận biết, quan sát, phát hiện (điểm ảnh / mét)
const SENSOR_W = 5.6;                        // mm – cảm biến 1/2,8" (2,8 mm ≈ 90°, 6 mm ≈ 50°)
export const fovOf = (mm) => (2 * Math.atan(SENSOR_W / (2 * mm)) * 180) / Math.PI;
/** khoảng cách xa nhất (m) đạt mật độ `density` với `px` điểm ảnh ngang, góc nhìn ngang `fov` độ */
export const maxDist = (px, fov, density) => px / (density * 2 * Math.tan((fov * Math.PI) / 360));
