/**
 * SoundCloud Go+: switches the iOS app to the Go+ plan.
 *
 * Endpoint: GET https://api-mobile.soundcloud.com/configuration/ios
 * Response: { plan: {...}, features: [{ name, enabled, plans }], upsells: {...}, ... }
 *
 * Replaces `plan`, turns on the premium feature flags (the other flags in `features` are kept as they are)
 * and empties `upsells` so the app stops offering an upgrade. Client-side only: whatever the server checks
 * on its own stays locked. Any unexpected response is passed through unchanged.
 */

const PLAN = {
  vendor: "apple",
  id: "high_tier",
  plan_id: "go-plus",
  plan_name: "SoundCloud Go+",
  manageable: true,
  upsells: [],
  plan_upsells: [],
};

// name -> [enabled, plans]
const FEATURES = {
  offline_sync: [true, ["mid_tier", "high_tier"]],
  no_audio_ads: [true, ["mid_tier", "high_tier"]],
  hq_audio: [true, ["high_tier"]],
  system_playlist_in_library: [true, []],
  ads_krux: [false, []], // ad targeting
};

function withFeatures(list) {
  const out = Array.isArray(list) ? list.filter((f) => !(f && f.name in FEATURES)) : [];
  for (const name in FEATURES) {
    const [enabled, plans] = FEATURES[name];
    out.push({ name, enabled, plans });
  }
  return out;
}

try {
  const obj = JSON.parse($response.body);
  obj.plan = PLAN;
  obj.features = withFeatures(obj.features);
  obj.upsells = {};
  $done({ body: JSON.stringify(obj) });
} catch (e) {
  console.log("soundcloud.override-response: left unchanged (" + e + ")");
  $done({});
}
