/**
 * Wink VIP: marks the user as an active Wink member.
 *
 * Endpoint: GET https://api-sub.meitu.com/v2/user/vip_info_by_group.json
 * Response: { meta: { code, msg, ... }, data: { is_vip, use_vip, membership, invalid_time, ... } }
 *
 * The real `data` object is kept and only the VIP fields are overwritten, so fields this
 * script doesn't know about (new or app-specific ones) survive. Client-side only: AI features
 * that the server checks on its own may still ask for VIP.
 *
 * Note: api-sub.meitu.com is shared by other Meitu apps, so they see the same VIP status.
 */

const EXPIRES_MS = "4102444799000"; // 2099-12-31T23:59:59Z
const STARTED_MS = "1786899600000"; // 2026-08-16T17:00:00Z

const VIP_FIELDS = {
  is_vip: true,
  use_vip: true,
  have_valid_contract: true,
  in_trial_period: false,
  trial_period_invalid_time: "",
  limit_type: 0,

  account_type: 1,
  derive_type: 1,
  derive_type_name: "普通会员", // regular member

  sub_type: 2,
  sub_type_name: "续期", // auto-renewing
  active_sub_type: 2,
  active_sub_type_name: "续期",
  active_promotion_status: 2,
  active_promotion_status_list: [2],
  show_renew_flag: true,

  valid_time: STARTED_MS,
  invalid_time: EXPIRES_MS,
  current_order_invalid_time: EXPIRES_MS,
};

function unlock(data) {
  const out = Object.assign({}, data, VIP_FIELDS);
  const membership = data.membership || {};
  out.membership = Object.assign(
    { id: "4", display_name: "Wink会员" },
    membership,
    { level: 1, level_name: "普通会员" }
  );
  return out;
}

let body = $response.body;

try {
  const obj = JSON.parse(body);
  obj.data = unlock(obj.data || {});
  if (obj.meta) obj.meta.code = 0;
  body = JSON.stringify(obj);
} catch (e) {
  console.log("wink.override-response: " + e);
}

$done({ body });
