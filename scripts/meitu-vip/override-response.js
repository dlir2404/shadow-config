/**
 * Meitu (美图秀秀) VIP: marks the user as a VIP member.
 *
 * Endpoints: https://(api|h5).xiuxiu.meitu.com/v<n>/(vip|h<n>/vip|user)/...
 * Response:  { meta: {...}, data: { vip_type, is_valid_user, valid_time, ... } }
 *
 * Merges the VIP fields into `data` and keeps everything else. Only plain-object `data` is touched (lists
 * such as feeds are passed through). Client-side only: server-side AI features may still ask for VIP.
 * Any unexpected response is passed through unchanged.
 */

const EXPIRES_S = 4102444799; // 2099-12-31T23:59:59Z, in seconds

const VIP_FIELDS = {
  vip_type: 1,
  is_valid_user: 1,
  is_expire: 0,
  valid_time: EXPIRES_S,
  in_valid_time: EXPIRES_S,
  home_btn_prompt: "已解锁", // "unlocked"
};

try {
  const obj = JSON.parse($response.body);
  const data = obj && obj.data;
  if (data && typeof data === "object" && !Array.isArray(data)) {
    Object.assign(data, VIP_FIELDS);
    $done({ body: JSON.stringify(obj) });
  } else {
    $done({});
  }
} catch (e) {
  console.log("meitu.override-response: left unchanged (" + e + ")");
  $done({});
}
