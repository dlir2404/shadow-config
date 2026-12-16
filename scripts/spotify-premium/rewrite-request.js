// Spotify: make artist/album pages behave like the iPad app (full playback, normal track lists).
// Own rewrite of app2smile/rules js/spotify-json.js (same behaviour, no logging).
let url = $request.url;
url = url.replace('.com:443/', '.com/');
url = url.replace('platform=iphone', 'platform=ipad');
$done({ url });
