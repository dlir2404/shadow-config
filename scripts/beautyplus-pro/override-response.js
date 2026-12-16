/**
 * BeautyPlus Pro: unlocks the premium items and tops up the points balance.
 *
 * Endpoints:
 *   https://api.mr.pixocial.com/v1/manual_unlock               -> sets a VIP expiry date
 *   https://newbeee-api.beautyplus.com/api/v1/asset/balance    -> sets a large points balance
 * Response: { message, vip_expires_date?, data: { points, balance, next_claim, ... } }
 *
 * Starts from the real response and overrides only the fields below, so ids and other fields stay real.
 * Client-side only. Any unexpected response is passed through unchanged.
 */

const EXPIRES_S = 4102444799; // 2099-12-31T23:59:59Z, in seconds
const POINTS = 999999999;

try {
  const obj = JSON.parse($response.body) || {};
  obj.message = "success";
  if (/\/manual_unlock/.test($request.url)) obj.vip_expires_date = EXPIRES_S;
  const data = obj.data && typeof obj.data === "object" && !Array.isArray(obj.data) ? obj.data : {};
  obj.data = Object.assign(data, { points: POINTS, balance: POINTS, next_claim: 1 });
  $done({ body: JSON.stringify(obj) });
} catch (e) {
  console.log("beautyplus.override-response: left unchanged (" + e + ")");
  $done({});
}
