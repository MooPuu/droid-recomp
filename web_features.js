/**
 * DroidRecomp — v4.0 Companion Suite & 24+ Ecosystem Features Engine
 * 100% Pure W3C SVG Icons (via window.DroidSvg) • Zero Emojis • Bilingual EN/AR
 */
(function () {
  'use strict';

  const svg = (name, size = 15, cls = '') =>
    (window.DroidSvg && window.DroidSvg.icon) ? window.DroidSvg.icon(name, size, cls) : '';

  function esc(str) {
    return String(str || '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  // 1. Register Offline PWA Service Worker & Capture Install Prompt (Feature #23)
  let deferredPwaPrompt = null;
  window.addEventListener('beforeinstallprompt', (e) => {
    e.preventDefault();
    deferredPwaPrompt = e;
    const btn = document.getElementById('pwa-install-btn');
    if (btn) btn.style.display = 'inline-flex';
  });

  if ('serviceWorker' in navigator && (location.protocol === 'https:' || location.hostname === 'localhost')) {
    window.addEventListener('load', () => {
      navigator.serviceWorker.register('./sw.js').catch(() => {});
    });
  }

  // 2. Pure Client-Side CRC32 + RFC1321 MD5 Calculators (for ROM & BIOS Checksum Verifiers)
  const CRC32_TABLE = new Uint32Array(256);
  for (let i = 0; i < 256; i++) {
    let c = i;
    for (let k = 0; k < 8; k++) c = (c & 1) ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);
    CRC32_TABLE[i] = c >>> 0;
  }

  function computeCrc32(bytes) {
    let crc = 0xFFFFFFFF;
    for (let i = 0; i < bytes.length; i++) crc = CRC32_TABLE[(crc ^ bytes[i]) & 0xFF] ^ (crc >>> 8);
    return ((crc ^ 0xFFFFFFFF) >>> 0).toString(16).padStart(8, '0');
  }

  function computeMd5(bytes) {
    const K = new Uint32Array(64);
    for (let i = 0; i < 64; i++) K[i] = Math.floor(Math.abs(Math.sin(i + 1)) * 4294967296) >>> 0;
    const S = [
      7,12,17,22,7,12,17,22,7,12,17,22,7,12,17,22,
      5,9,14,20,5,9,14,20,5,9,14,20,5,9,14,20,
      4,11,16,23,4,11,16,23,4,11,16,23,4,11,16,23,
      6,10,15,21,6,10,15,21,6,10,15,21,6,10,15,21
    ];
    const origLen = bytes.length;
    const bitLenLo = (origLen * 8) >>> 0;
    const bitLenHi = Math.floor((origLen * 8) / 4294967296) >>> 0;
    const padLen = ((56 - ((origLen + 1) % 64)) + 64) % 64;
    const buf = new Uint8Array(origLen + 1 + padLen + 8);
    buf.set(bytes);
    buf[origLen] = 0x80;
    const dv = new DataView(buf.buffer);
    dv.setUint32(buf.length - 8, bitLenLo, true);
    dv.setUint32(buf.length - 4, bitLenHi, true);

    let a0 = 0x67452301, b0 = 0xefcdab89, c0 = 0x98badcfe, d0 = 0x10325476;
    const M = new Uint32Array(16);
    for (let off = 0; off < buf.length; off += 64) {
      for (let j = 0; j < 16; j++) M[j] = dv.getUint32(off + j * 4, true);
      let A = a0, B = b0, C = c0, D = d0;
      for (let i = 0; i < 64; i++) {
        let F = 0, g = 0;
        if (i < 16) { F = (B & C) | ((~B) & D); g = i; }
        else if (i < 32) { F = (D & B) | ((~D) & C); g = (5 * i + 1) % 16; }
        else if (i < 48) { F = B ^ C ^ D; g = (3 * i + 5) % 16; }
        else { F = C ^ (B | (~D)); g = (7 * i) % 16; }
        const tmp = D;
        D = C;
        C = B;
        const sum = (A + F + K[i] + M[g]) >>> 0;
        const rot = ((sum << S[i]) | (sum >>> (32 - S[i]))) >>> 0;
        B = (B + rot) >>> 0;
        A = tmp;
      }
      a0 = (a0 + A) >>> 0; b0 = (b0 + B) >>> 0; c0 = (c0 + C) >>> 0; d0 = (d0 + D) >>> 0;
    }
    const out = new Uint8Array(16);
    const odv = new DataView(out.buffer);
    odv.setUint32(0, a0, true); odv.setUint32(4, b0, true); odv.setUint32(8, c0, true); odv.setUint32(12, d0, true);
    return Array.from(out).map(b => b.toString(16).padStart(2, '0')).join('');
  }

  // 3. Hardware Profiles, Compatibility Engine & SoC FPS/Resolution Estimator (Features #13, #16)
  const DEVICE_PROFILES = [
    { id: 'auto', nameEn: 'Auto-Detect Device GPU', nameAr: 'كشف تلقائي لمعالج الرسوميات', vendor: 'auto', ramGb: 8, adrenoGen: 7 },
    { id: 'sd8elite', nameEn: 'Snapdragon 8 Elite (Adreno 830 • 16GB)', nameAr: 'Snapdragon 8 Elite (Adreno 830 • 16GB)', vendor: 'adreno', ramGb: 16, adrenoGen: 8 },
    { id: 'odin2', nameEn: 'AYN Odin 2 / SD 8 Gen 2-3 (Adreno 740/750)', nameAr: 'AYN Odin 2 / SD 8 Gen 2-3 (Adreno 740/750)', vendor: 'adreno', ramGb: 12, adrenoGen: 7 },
    { id: 'rp5', nameEn: 'Retroid Pocket 5 / SD 865-888 (Adreno 650/660)', nameAr: 'Retroid Pocket 5 / SD 865-888 (Adreno 650/660)', vendor: 'adreno', ramGb: 8, adrenoGen: 6 },
    { id: 'mali', nameEn: 'MediaTek Dimensity / Tensor (Mali GPU)', nameAr: 'MediaTek Dimensity / Tensor (معالج Mali)', vendor: 'mali', ramGb: 8, adrenoGen: 0 },
    { id: 'xclipse', nameEn: 'Samsung Exynos (AMD Xclipse GPU)', nameAr: 'Samsung Exynos (معالج Xclipse)', vendor: 'xclipse', ramGb: 8, adrenoGen: 0 },
    { id: 'budget', nameEn: 'Budget Handheld / Phone (4-6GB RAM)', nameAr: 'جهاز اقتصادي (4-6GB RAM)', vendor: 'mali', ramGb: 6, adrenoGen: 0 }
  ];

  let detectedGpuString = '';
  try {
    const canvas = document.createElement('canvas');
    const gl = canvas.getContext('webgl') || canvas.getContext('experimental-webgl');
    if (gl) {
      const dbg = gl.getExtension('WEBGL_debug_renderer_info');
      detectedGpuString = dbg ? gl.getParameter(dbg.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER);
    }
  } catch (_) {}

  function getActiveProfile() {
    const saved = localStorage.getItem('droidrecomp_hw_profile') || 'auto';
    const base = DEVICE_PROFILES.find(p => p.id === saved) || DEVICE_PROFILES[0];
    if (base.id !== 'auto') return base;
    const g = (detectedGpuString || '').toLowerCase();
    const mem = navigator.deviceMemory || 8;
    if (g.includes('adreno')) {
      const gen = /8\d\d/.test(g) ? 8 : (/7\d\d/.test(g) ? 7 : 6);
      return { ...base, vendor: 'adreno', ramGb: Math.max(mem, 8), adrenoGen: gen, gpuRaw: detectedGpuString };
    }
    if (g.includes('mali')) return { ...base, vendor: 'mali', ramGb: mem, adrenoGen: 0, gpuRaw: detectedGpuString };
    if (g.includes('xclipse')) return { ...base, vendor: 'xclipse', ramGb: mem, adrenoGen: 0, gpuRaw: detectedGpuString };
    return { ...base, vendor: 'adreno', ramGb: Math.max(mem, 8), adrenoGen: 7, gpuRaw: detectedGpuString || 'Standard Vulkan GPU' };
  }

  function computeCompatibility(game, isAr) {
    const prof = getActiveProfile();
    const heavyOrigins = ['ps3', 'ps4', 'x360', 'switch', 'wiiu'];
    const isHeavy = heavyOrigins.includes(game.origin);
    const needsTurnip = Boolean(game.graphics && game.graphics.turnip_recommended);
    const isAlpha = (game.status === 'Active Alpha' || game.status === 'In Development');

    if (isHeavy && prof.vendor !== 'adreno') {
      return {
        tier: 'warn',
        icon: 'alert',
        color: '#d97706',
        bg: 'rgba(245, 158, 11, 0.14)',
        label: isAr ? 'يُفضل معالج Snapdragon Adreno' : 'Adreno + Turnip Recommended'
      };
    }
    if (isHeavy && prof.ramGb < 8) {
      return {
        tier: 'heavy',
        icon: 'alert',
        color: '#ef4444',
        bg: 'rgba(239, 68, 68, 0.14)',
        label: isAr ? 'يتطلب ذاكرة 8GB+ RAM' : '8GB+ RAM Required'
      };
    }
    if (needsTurnip && prof.vendor === 'adreno') {
      return {
        tier: 'turnip',
        icon: 'check_circle',
        color: '#10b981',
        bg: 'rgba(16, 185, 129, 0.15)',
        label: isAr ? 'مثالي على جهازك (مع تعريف Turnip)' : 'Optimal on Your Device (with Turnip)'
      };
    }
    if (isAlpha) {
      return {
        tier: 'alpha',
        icon: 'info',
        color: '#0284c7',
        bg: 'rgba(56, 189, 248, 0.14)',
        label: isAr ? 'متوافق • إصدار قيد التطوير' : 'Compatible • Experimental Build'
      };
    }
    return {
      tier: 'optimal',
      icon: 'check_circle',
      color: '#10b981',
      bg: 'rgba(16, 185, 129, 0.15)',
      label: isAr ? 'أداء مثالي على جهازك (60+ FPS)' : 'Optimal on Your Device (60+ FPS)'
    };
  }

  function estimatePerformance(game, isAr) {
    const prof = getActiveProfile();
    const heavyOrigins = ['ps3', 'ps4', 'x360', 'switch', 'wiiu'];
    const midOrigins = ['ps2', 'gc', 'wii', '3ds', 'vita', 'xbox'];
    const isHeavy = heavyOrigins.includes(game.origin);
    const isMid = midOrigins.includes(game.origin);

    if (isHeavy) {
      if (prof.vendor === 'adreno' && prof.adrenoGen >= 8) return isAr ? '1080p • 60 FPS مستقر' : '1080p • Locked 60 FPS';
      if (prof.vendor === 'adreno' && prof.adrenoGen >= 7) return isAr ? '720p/1080p • 45–60 FPS' : '720p/1080p • 45–60 FPS';
      return isAr ? '540p/720p • 25–40 FPS' : '540p/720p • 25–40 FPS';
    }
    if (isMid) {
      if (prof.adrenoGen >= 7) return isAr ? '1440p (3x) • 60–120 FPS' : '1440p (3x) • 60–120 FPS';
      return isAr ? '1080p (2x) • 60 FPS' : '1080p (2x) • 60 FPS';
    }
    return prof.adrenoGen >= 7
      ? (isAr ? '1440p/4K • 120 FPS فائق السلاسة' : '1440p/4K • Uncapped 120 FPS')
      : (isAr ? '1080p • 60–120 FPS' : '1080p • 60–120 FPS');
  }

  function estimateUnpackedRomGb(game) {
    const map = {
      n64: 0.06, snes: 0.01, nes: 0.005, gb: 0.004, gbc: 0.008, gba: 0.03,
      nds: 0.18, '3ds': 1.4, psp: 1.1, vita: 2.6, ps1: 0.55, ps2: 3.4,
      gc: 1.35, wii: 3.8, wiiu: 6.5, xbox: 3.6, x360: 6.8, ps3: 9.5,
      ps4: 18.0, switch: 5.8, dreamcast: 0.9, saturn: 0.6, genesis: 0.01,
      arcade: 0.08, pc_classic: 1.6, apple_arcade: 0.9
    };
    return map[game.origin] || 0.8;
  }

  // 4. Personal Library Extensions: History, Backlog, Collections, Ratings, Per-Game Configs (Features #10-#14)
  function getJsonStore(key, fallback) {
    try { return JSON.parse(localStorage.getItem(key) || JSON.stringify(fallback)); }
    catch (_) { return fallback; }
  }
  function setJsonStore(key, val) {
    localStorage.setItem(key, JSON.stringify(val));
  }

  function recordPlayLaunch(gameId) {
    const hist = getJsonStore('dr_play_history', {});
    const prev = hist[gameId] || { count: 0, lastPlayed: 0 };
    hist[gameId] = { count: prev.count + 1, lastPlayed: Date.now() };
    setJsonStore('dr_play_history', hist);
  }

  function getPlayStats(gameId) {
    const hist = getJsonStore('dr_play_history', {});
    return hist[gameId] || { count: 0, lastPlayed: 0 };
  }

  function getRecentPlayedGames(catalogData) {
    const hist = getJsonStore('dr_play_history', {});
    return Object.entries(hist)
      .filter(([, v]) => v && v.lastPlayed > 0)
      .sort((a, b) => b[1].lastPlayed - a[1].lastPlayed)
      .map(([id, v]) => {
        const g = (catalogData || []).find(x => x.id === id);
        return g ? { game: g, count: v.count, lastPlayed: v.lastPlayed } : null;
      })
      .filter(Boolean);
  }

  function getBacklogStatus(gameId) {
    const map = getJsonStore('dr_backlog_map', {});
    return map[gameId] || 'none';
  }

  function setBacklogStatus(gameId, status) {
    const map = getJsonStore('dr_backlog_map', {});
    if (!status || status === 'none') delete map[gameId];
    else map[gameId] = status;
    setJsonStore('dr_backlog_map', map);
    if (window.DroidRecomp && window.DroidRecomp.toast) {
      window.DroidRecomp.toast(`Updated backlog status: ${status}`);
    }
  }

  function getAllBacklogMap() {
    return getJsonStore('dr_backlog_map', {});
  }

  function getUserRating(gameId) {
    const map = getJsonStore('dr_ratings', {});
    return map[gameId] || 0;
  }

  function setUserRating(gameId, stars) {
    const map = getJsonStore('dr_ratings', {});
    map[gameId] = stars;
    setJsonStore('dr_ratings', map);
    const wrap = document.getElementById('modal-star-bar');
    if (wrap) wrap.innerHTML = renderStarButtons(gameId);
  }

  function renderStarButtons(gameId) {
    const cur = getUserRating(gameId);
    return [1, 2, 3, 4, 5].map(n => `
      <button type="button" class="star-btn" onclick="window.DroidRecompFeatures.setUserRating('${esc(gameId)}', ${n})" title="Rate ${n}/5">
        ${svg(n <= cur ? 'star_fill' : 'star', 17)}
      </button>
    `).join('') + (cur ? `<span style="font-size:0.78rem;color:var(--muted);margin-left:6px;">${cur}/5</span>` : '');
  }

  function getCollections() {
    return getJsonStore('dr_collections', {
      'Handheld Favorites': ['zelda-ocarina-of-time-shipwright', 'banjo-kazooie-recomp', 'sonic-3-amp-knuckles'],
      '120FPS Showcase': ['super-mario-64-ghostship', 'crash-team-racing']
    });
  }

  function createCollection(name) {
    const clean = String(name || '').trim();
    if (!clean) return;
    const cols = getCollections();
    if (!cols[clean]) cols[clean] = [];
    setJsonStore('dr_collections', cols);
  }

  function deleteCollection(name) {
    const cols = getCollections();
    delete cols[name];
    setJsonStore('dr_collections', cols);
  }

  function toggleGameInCollection(gameId, colName) {
    const cols = getCollections();
    const arr = cols[colName] || [];
    const idx = arr.indexOf(gameId);
    if (idx >= 0) arr.splice(idx, 1);
    else arr.push(gameId);
    cols[colName] = arr;
    setJsonStore('dr_collections', cols);
    if (window.DroidRecomp && window.DroidRecomp.toast) {
      window.DroidRecomp.toast(`${idx >= 0 ? 'Removed from' : 'Added to'} "${colName}"`);
    }
  }

  function getGameConfigLog(gameId) {
    const logs = getJsonStore('dr_game_configs', {});
    return logs[gameId] || { driver: '', scale: '2x (1080p)', widescreen: true, notes: '' };
  }

  function saveGameConfigLog(gameId) {
    const logs = getJsonStore('dr_game_configs', {});
    logs[gameId] = {
      driver: document.getElementById('cfg-driver')?.value || '',
      scale: document.getElementById('cfg-scale')?.value || '2x (1080p)',
      widescreen: Boolean(document.getElementById('cfg-wide')?.checked),
      notes: document.getElementById('cfg-notes')?.value || ''
    };
    setJsonStore('dr_game_configs', logs);
    if (window.DroidRecomp && window.DroidRecomp.toast) {
      window.DroidRecomp.toast('Saved personal driver & launch profile!');
    }
  }

  // 5. Side-by-Side Game Comparison Matrix & Floating Dock (Feature #4)
  let compareList = getJsonStore('dr_compare_ids', []);

  function toggleCompare(gameId, event) {
    if (event) event.stopPropagation();
    const idx = compareList.indexOf(gameId);
    if (idx >= 0) {
      compareList.splice(idx, 1);
    } else {
      if (compareList.length >= 4) compareList.shift();
      compareList.push(gameId);
    }
    setJsonStore('dr_compare_ids', compareList);
    renderCompareDock();
    if (window.DroidRecomp && window.DroidRecomp.toast) {
      window.DroidRecomp.toast(idx >= 0 ? 'Removed from comparison' : `Added to comparison (${compareList.length}/4)`);
    }
  }

  function clearCompare() {
    compareList = [];
    setJsonStore('dr_compare_ids', []);
    renderCompareDock();
    closeAuxModal();
  }

  function renderCompareDock() {
    const dock = document.getElementById('compare-dock');
    if (!dock) return;
    const cat = (window.DROIDRECOMP_CATALOG && window.DROIDRECOMP_CATALOG.apps) || [];
    const games = compareList.map(id => cat.find(g => g.id === id)).filter(Boolean);
    if (games.length === 0) {
      dock.hidden = true;
      return;
    }
    const isAr = (localStorage.getItem('droidrecomp_lang') === 'ar');
    dock.hidden = false;
    dock.innerHTML = `
      <div class="compare-thumbs">
        ${games.map(g => `<img src="${esc(g.cover)}" alt="${esc(g.name)}" title="${esc(g.name)}">`).join('')}
      </div>
      <div style="font-size:0.82rem;font-weight:700;color:var(--frost);">
        ${games.length}/4 ${isAr ? 'للمقارنة' : 'Selected'}
      </div>
      <button type="button" class="btn btn-primary" style="padding:7px 14px;font-size:0.8rem;" onclick="window.DroidRecompFeatures.openCompareModal()">
        ${svg('compare', 14)} <span>${isAr ? 'مقارنة الآن' : 'Compare Side-by-Side'}</span>
      </button>
      <button type="button" class="icon-btn" onclick="window.DroidRecompFeatures.clearCompare()" title="Clear">
        ${svg('close', 16)}
      </button>
    `;
  }

  function openAuxModal(html) {
    const modal = document.getElementById('aux-modal');
    const body = document.getElementById('aux-modal-content');
    if (!modal || !body) return;
    body.innerHTML = html;
    modal.removeAttribute('hidden');
    modal.classList.add('open');
    modal.style.setProperty('display', 'flex', 'important');
  }

  function closeAuxModal() {
    const modal = document.getElementById('aux-modal');
    if (!modal) return;
    modal.setAttribute('hidden', '');
    modal.classList.remove('open');
    modal.style.setProperty('display', 'none', 'important');
  }

  function openCompareModal() {
    const cat = (window.DROIDRECOMP_CATALOG && window.DROIDRECOMP_CATALOG.apps) || [];
    const games = compareList.map(id => cat.find(g => g.id === id)).filter(Boolean);
    if (!games.length) return;
    const isAr = (localStorage.getItem('droidrecomp_lang') === 'ar');

    openAuxModal(`
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:14px;padding-right:36px;">
        <h2 style="font-family:var(--font-display);font-size:1.5rem;font-weight:900;margin:0;">
          ${svg('compare', 20)} ${isAr ? 'مصفوفة المقارنة التفصيلية للبورتات' : 'Side-by-Side Port Comparison Matrix'}
        </h2>
        <button type="button" class="btn btn-secondary" style="padding:6px 12px;font-size:0.78rem;" onclick="window.DroidRecompFeatures.clearCompare()">
          ${svg('trash', 14)} <span>${isAr ? 'مسح الكل' : 'Clear All'}</span>
        </button>
      </div>
      <div class="compare-table-wrap">
        <table class="compare-table">
          <thead>
            <tr>
              <th>${isAr ? 'المعيار' : 'Specification'}</th>
              ${games.map(g => `
                <td>
                  <div style="display:flex;align-items:center;gap:10px;">
                    <img src="${esc(g.cover)}" alt="" style="width:42px;height:58px;object-fit:cover;border-radius:6px;">
                    <div>
                      <strong style="display:block;color:var(--frost);">${esc(g.name)}</strong>
                      <span style="font-size:0.75rem;color:var(--muted);">${esc(g.version)}</span>
                    </div>
                  </div>
                </td>
              `).join('')}
            </tr>
          </thead>
          <tbody>
            <tr><th>Origin Console</th>${games.map(g => `<td><strong>${esc(g.origin.toUpperCase())}</strong></td>`).join('')}</tr>
            <tr><th>Engine / Framework</th>${games.map(g => `<td>${esc(g.engine || g.type)}</td>`).join('')}</tr>
            <tr><th>Readiness</th>${games.map(g => `<td>${esc(g.status || 'Verified Playable')}</td>`).join('')}</tr>
            <tr><th>APK Download</th>${games.map(g => `<td>${g.download_status === 'source_only' ? '<span class="dl-badge-source">Source Only</span>' : `<span class="dl-badge-ready">${svg('check', 12)} APK Ready${g.apk_size_mb ? ` (${g.apk_size_mb} MB)` : ''}</span>`}</td>`).join('')}</tr>
            <tr><th>Target FPS</th>${games.map(g => `<td>${(g.graphics && g.graphics.fps_target) || 60} FPS</td>`).join('')}</tr>
            <tr><th>Est. on Your Device</th>${games.map(g => `<td style="color:var(--cyan);font-weight:700;">${esc(estimatePerformance(g, isAr))}</td>`).join('')}</tr>
            <tr><th>Mesa Turnip</th>${games.map(g => `<td>${g.graphics && g.graphics.turnip_recommended ? 'Recommended' : 'Standard Driver'}</td>`).join('')}</tr>
            <tr><th>Input Controls</th>${games.map(g => `<td>${g.input && g.input.touch ? 'Touch + Gamepad' : 'Gamepad Only'}</td>`).join('')}</tr>
            <tr><th>Est. Asset Footprint</th>${games.map(g => `<td>~${estimateUnpackedRomGb(g).toFixed(2)} GB</td>`).join('')}</tr>
            <tr><th>Action</th>${games.map(g => `<td><button type="button" class="btn btn-primary" style="padding:6px 12px;font-size:0.78rem;" onclick="window.DroidRecompFeatures.closeAuxModal(); window.DroidRecomp.openModal('${esc(g.id)}')">Open Port</button></td>`).join('')}</tr>
          </tbody>
        </table>
      </div>
    `);
  }

  // 6. Pure SVG QR Code Share Modal (Feature #20)
  function openQrModal(gameId, gameName, customUrl) {
    const shareUrl = customUrl || `https://moopuu.github.io/droid-recomp/#game/${gameId}`;
    const qrMarkup = (window.DroidSvg && window.DroidSvg.qrSvg) ? window.DroidSvg.qrSvg(shareUrl, 196) : '';
    const isAr = (localStorage.getItem('droidrecomp_lang') === 'ar');

    openAuxModal(`
      <div style="text-align:center;padding:12px 8px;">
        <h2 style="font-family:var(--font-display);font-size:1.4rem;font-weight:900;margin-bottom:6px;">
          ${svg('qr', 20)} ${esc(gameName)}
        </h2>
        <p style="color:var(--muted);font-size:0.88rem;margin-bottom:18px;">
          ${isAr ? 'امسح رمز QR بكاميرا هاتفك أو جهازك المحمول لفتح صفحة اللعبة فوراً.' : 'Scan this vector SVG QR code with your Android phone or handheld camera to jump straight to this port.'}
        </p>
        <div style="display:inline-block;padding:14px;background:#ffffff;border-radius:18px;box-shadow:var(--shadow-card);">
          ${qrMarkup}
        </div>
        <div style="margin-top:16px;font-family:monospace;font-size:0.78rem;color:var(--muted);word-break:break-all;">${esc(shareUrl)}</div>
        <div style="margin-top:16px;display:flex;justify-content:center;gap:10px;">
          <button type="button" class="btn btn-primary" onclick="navigator.clipboard?.writeText('${esc(shareUrl)}'); window.DroidRecomp.toast && window.DroidRecomp.toast('Copied direct link!')">
            ${svg('copy', 15)} <span>${isAr ? 'نسخ الرابط' : 'Copy Link'}</span>
          </button>
        </div>
      </div>
    `);
  }

  // 7. Surprise Me — Smart Random Game Roulette (Feature #8)
  function spinRandomGame() {
    const cat = (window.DROIDRECOMP_CATALOG && window.DROIDRECOMP_CATALOG.apps) || [];
    const pool = cat.filter(g => g.download_status !== 'source_only' && (g.status === 'Verified Playable' || g.status === 'Playable'));
    const list = pool.length ? pool : cat;
    if (!list.length) return;
    const chosen = list[Math.floor(Math.random() * list.length)];
    if (window.DroidRecomp && window.DroidRecomp.openModal) {
      window.DroidRecomp.openModal(chosen.id);
      if (window.DroidRecomp.toast) window.DroidRecomp.toast(`Surprise Pick: ${chosen.name}`);
    }
  }

  // 8. Engine & Architecture Explorer View (#engines — Feature #5)
  function renderEnginesView(container, lang, catalogData) {
    const isAr = (lang === 'ar');
    const groups = {};
    (catalogData || []).forEach(g => {
      const eng = g.engine || g.type || 'Native Source Port';
      if (!groups[eng]) groups[eng] = [];
      groups[eng].push(g);
    });
    const sortedEngines = Object.entries(groups).sort((a, b) => b[1].length - a[1].length);

    container.innerHTML = `
      <div style="margin-bottom:26px;">
        <span class="badge-android">${svg('layers', 13)} ${isAr ? 'مستكشف محركات إعادة البناء' : 'Recompilation & Decomp Frameworks'}</span>
        <h1 style="font-family:var(--font-display);font-size:2.1rem;font-weight:900;margin-top:8px;margin-bottom:6px;">
          ${isAr ? 'مستكشف المحركات والمعماريات البرمجية' : 'Engine & Architecture Explorer'}
        </h1>
        <p style="color:var(--muted);font-size:0.95rem;max-width:760px;">
          ${isAr ? 'تصفح جميع البورتات ومشاريع إعادة البناء مصنفة حسب التقنية البرمجية الأساسية (N64Recomp, ReXGlue, Shipwright, OpenGOAL, OpenMW, idTech وغيرها).' : 'Explore all 484 verified Android ports grouped by their underlying static recompilation, decompilation, or clean-room runtime framework.'}
        </p>
      </div>
      <div class="engine-grid">
        ${sortedEngines.map(([eng, list]) => {
          const playableCount = list.filter(x => x.status === 'Verified Playable' || x.status === 'Playable').length;
          const topSamples = list.slice(0, 4);
          return `
            <div class="engine-card" onclick="window.DroidRecompFeatures.filterByEngineModal('${esc(eng)}')">
              <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;">
                <span style="color:var(--cyan);font-weight:800;font-size:1.05rem;">${svg('memory', 17)} ${esc(eng)}</span>
                <span class="badge-android">${list.length} ${isAr ? 'لعبة' : 'ports'}</span>
              </div>
              <div style="font-size:0.8rem;color:var(--muted);margin-bottom:12px;">
                ${playableCount} ${isAr ? 'جاهزة للعب' : 'Playable'} • ${list.filter(x => x.download_status !== 'source_only').length} ${isAr ? 'بملف APK جاهز' : 'APK Ready'}
              </div>
              <div style="display:flex;gap:8px;margin-bottom:12px;">
                ${topSamples.map(s => `<img src="${esc(s.cover)}" alt="${esc(s.name)}" title="${esc(s.name)}" style="width:48px;height:66px;object-fit:cover;border-radius:7px;border:1px solid var(--line);">`).join('')}
              </div>
              <div style="font-size:0.78rem;color:var(--frost);font-weight:700;">
                ${isAr ? 'استعراض جميع ألعاب المحرك' : 'Inspect All Ports in Framework'} ${svg('chevron_right', 14)}
              </div>
            </div>
          `;
        }).join('')}
      </div>
    `;
  }

  function filterByEngineModal(engineName) {
    const cat = (window.DROIDRECOMP_CATALOG && window.DROIDRECOMP_CATALOG.apps) || [];
    const list = cat.filter(g => (g.engine || g.type || 'Native Source Port') === engineName);
    openAuxModal(`
      <h2 style="font-family:var(--font-display);font-size:1.45rem;font-weight:900;margin-bottom:4px;">
        ${svg('memory', 20)} ${esc(engineName)} (${list.length})
      </h2>
      <p style="color:var(--muted);font-size:0.85rem;margin-bottom:16px;">Click any port below to view setup instructions, compatibility, and APK downloads.</p>
      <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:10px;max-height:68vh;overflow-y:auto;padding-right:4px;">
        ${list.map(g => `
          <div class="radar-item" style="padding:10px;" onclick="window.DroidRecompFeatures.closeAuxModal(); window.DroidRecomp.openModal('${esc(g.id)}')">
            <img src="${esc(g.cover)}" alt="" style="width:42px;height:56px;">
            <div style="min-width:0;">
              <div style="font-weight:800;font-size:0.86rem;color:var(--frost);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">${esc(g.name)}</div>
              <div style="font-size:0.73rem;color:var(--muted);">${esc(g.origin.toUpperCase())} • ${esc(g.version)}</div>
            </div>
          </div>
        `).join('')}
      </div>
    `);
  }

  // 9. Release Radar Chronological Timeline View (#radar — Feature #6)
  function renderRadarView(container, lang, catalogData) {
    const isAr = (lang === 'ar');
    const sorted = [...(catalogData || [])]
      .sort((a, b) => (b.updated_at || '').localeCompare(a.updated_at || '') || (b.downloads || 0) - (a.downloads || 0))
      .slice(0, 60);

    container.innerHTML = `
      <div style="margin-bottom:26px;">
        <span class="badge-android">${svg('radar', 13)} ${isAr ? 'رادار الإصدارات المباشر' : 'Live Release Timeline'}</span>
        <h1 style="font-family:var(--font-display);font-size:2.1rem;font-weight:900;margin-top:8px;margin-bottom:6px;">
          ${isAr ? 'رادار التحديثات وأحدث البورتات' : 'Release Radar & Fresh Updates'}
        </h1>
        <p style="color:var(--muted);font-size:0.95rem;">
          ${isAr ? 'أحدث 60 إصداراً وتحديثاً لبورتات ومشاريع إعادة البناء على أندرويد مرتبة زمنياً.' : 'Chronological feed of the 60 most recently updated native Android recompilations and verified APK builds.'}
        </p>
      </div>
      <div class="radar-timeline">
        ${sorted.map(g => `
          <div class="radar-item" onclick="window.DroidRecomp.openModal('${esc(g.id)}')">
            <img src="${esc(g.cover)}" alt="${esc(g.name)}" loading="lazy">
            <div style="flex:1;min-width:0;">
              <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-bottom:4px;">
                <span class="tag tag-origin" style="font-size:0.65rem;">${esc(g.origin.toUpperCase())}</span>
                <span style="font-size:0.75rem;color:var(--cyan);font-weight:800;">${esc(g.version)}</span>
                <span style="font-size:0.75rem;color:var(--muted);">${svg('clock', 12)} ${esc(g.updated_at || '2026')}</span>
                ${g.download_status !== 'source_only'
                  ? `<span class="dl-badge-ready">${svg('download', 11)} APK Ready${g.apk_size_mb ? ` • ${g.apk_size_mb} MB` : ''}</span>`
                  : `<span class="dl-badge-source">Source Repo</span>`}
              </div>
              <h3 style="font-size:1.02rem;font-weight:800;color:var(--frost);margin:0 0 3px 0;">${esc(g.name)}</h3>
              <p style="font-size:0.82rem;color:var(--muted);margin:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">${esc((isAr && g.blurb_ar) ? g.blurb_ar : g.blurb)}</p>
            </div>
            <div>${svg('chevron_right', 18)}</div>
          </div>
        `).join('')}
      </div>
    `;
  }

  // 10. Ecosystem Analytics & Pure SVG Charts Dashboard (#analytics — Feature #7)
  function renderAnalyticsView(container, lang, catalogData, emulatorsData) {
    const isAr = (lang === 'ar');
    const total = catalogData.length || 1;
    const apkReady = catalogData.filter(g => g.download_status !== 'source_only').length;
    const playable = catalogData.filter(g => g.status === 'Verified Playable' || g.status === 'Playable').length;
    const touchReady = catalogData.filter(g => g.input && g.input.touch).length;
    const saved = getJsonStore('droidrecomp_saved', []);
    const installed = getJsonStore('droidrecomp_installed', []);

    const byOrigin = {};
    catalogData.forEach(g => { byOrigin[g.origin] = (byOrigin[g.origin] || 0) + 1; });
    const topOrigins = Object.entries(byOrigin).sort((a, b) => b[1] - a[1]).slice(0, 10);
    const maxOrig = topOrigins[0]?.[1] || 1;

    const pctApk = Math.round((apkReady / total) * 100);
    const pctPlay = Math.round((playable / total) * 100);

    container.innerHTML = `
      <div style="margin-bottom:24px;">
        <span class="badge-android">${svg('chart', 13)} ${isAr ? 'لوحة إحصائيات المنظومة' : 'Live Telemetry & Catalog Breakdown'}</span>
        <h1 style="font-family:var(--font-display);font-size:2.1rem;font-weight:900;margin-top:8px;margin-bottom:6px;">
          ${isAr ? 'إحصائيات المنظومة وتحليل المكتبة' : 'Ecosystem Analytics & Library Insights'}
        </h1>
      </div>

      <div class="stat-kpi-row">
        <div class="stat-kpi-card">
          <div style="color:var(--muted);font-size:0.78rem;">${isAr ? 'إجمالي الألعاب الموثقة' : 'Verified Catalog'}</div>
          <div style="font-size:1.9rem;font-weight:900;color:var(--frost);">${total}</div>
          <div style="font-size:0.75rem;color:var(--success);">${apkReady} APK Ready (${pctApk}%)</div>
        </div>
        <div class="stat-kpi-card">
          <div style="color:var(--muted);font-size:0.78rem;">${isAr ? 'جاهزة للعب بالكامل' : 'Verified Playable'}</div>
          <div style="font-size:1.9rem;font-weight:900;color:var(--cyan);">${playable}</div>
          <div style="font-size:0.75rem;color:var(--muted);">${pctPlay}% ${isAr ? 'من الدليل' : 'of catalog'}</div>
        </div>
        <div class="stat-kpi-card">
          <div style="color:var(--muted);font-size:0.78rem;">${isAr ? 'المحاكيات وتعريفات GPU' : 'Emulators & Drivers'}</div>
          <div style="font-size:1.9rem;font-weight:900;color:var(--frost);">${(emulatorsData || []).length}</div>
          <div style="font-size:0.75rem;color:var(--muted);">100% Pure SVG Icons</div>
        </div>
        <div class="stat-kpi-card">
          <div style="color:var(--muted);font-size:0.78rem;">${isAr ? 'مكتبتك الشخصية' : 'Your Personal Library'}</div>
          <div style="font-size:1.9rem;font-weight:900;color:var(--warning);">${installed.length + saved.length}</div>
          <div style="font-size:0.75rem;color:var(--muted);">${installed.length} Installed • ${saved.length} Saved</div>
        </div>
      </div>

      <div class="analytics-grid">
        <section class="tool-card">
          <h3 style="margin-bottom:14px;font-weight:800;">${svg('grid', 16)} ${isAr ? 'أكثر 10 منصات من حيث عدد البورتات' : 'Top 10 Console & PC Origins (SVG Chart)'}</h3>
          <svg viewBox="0 0 420 ${topOrigins.length * 30 + 10}" width="100%" style="overflow:visible;">
            ${topOrigins.map(([orig, cnt], idx) => {
              const y = idx * 30 + 6;
              const barW = Math.max(12, Math.round((cnt / maxOrig) * 230));
              return `
                <g transform="translate(0, ${y})">
                  <text x="0" y="15" fill="currentColor" font-size="11.5" font-weight="700">${esc(orig.toUpperCase())}</text>
                  <rect x="95" y="3" width="235" height="16" rx="8" fill="rgba(148,163,184,0.16)"/>
                  <rect x="95" y="3" width="${barW}" height="16" rx="8" fill="var(--cyan)"/>
                  <text x="340" y="15" fill="currentColor" font-size="11.5" font-weight="800">${cnt}</text>
                </g>
              `;
            }).join('')}
          </svg>
        </section>

        <section class="tool-card">
          <h3 style="margin-bottom:14px;font-weight:800;">${svg('chart', 16)} ${isAr ? 'نسب التوفر والجاهزية ودعم اللمس' : 'Download & Input Readiness Rings'}</h3>
          <div style="display:flex;justify-content:space-around;align-items:center;flex-wrap:wrap;gap:16px;padding:12px 0;">
            ${renderDonutSvg(pctApk, isAr ? 'APK جاهز' : 'APK Ready', '#10b981')}
            ${renderDonutSvg(pctPlay, isAr ? 'قابل للعب' : 'Playable', '#007AFF')}
            ${renderDonutSvg(Math.round((touchReady / total) * 100), isAr ? 'يدعم اللمس' : 'Touch Ready', '#f59e0b')}
          </div>
        </section>
      </div>
    `;
  }

  function renderDonutSvg(pct, label, strokeColor) {
    const r = 38;
    const circ = (2 * Math.PI * r).toFixed(1);
    const dash = ((pct / 100) * 2 * Math.PI * r).toFixed(1);
    return `
      <div style="text-align:center;">
        <svg viewBox="0 0 100 100" width="108" height="108">
          <circle cx="50" cy="50" r="${r}" fill="none" stroke="rgba(148,163,184,0.2)" stroke-width="9"/>
          <circle cx="50" cy="50" r="${r}" fill="none" stroke="${strokeColor}" stroke-width="9" stroke-linecap="round"
            stroke-dasharray="${dash} ${circ}" transform="rotate(-90 50 50)"/>
          <text x="50" y="55" text-anchor="middle" fill="currentColor" font-size="16" font-weight="900">${pct}%</text>
        </svg>
        <div style="font-size:0.8rem;font-weight:700;color:var(--muted);margin-top:4px;">${esc(label)}</div>
      </div>
    `;
  }

  // 11. Chunked Virtual Grid Renderer
  let gridObserver = null;
  function mountChunkedGrid(gridEl, sentinelEl, items, renderCardFn) {
    if (gridObserver) { gridObserver.disconnect(); gridObserver = null; }
    if (!gridEl) return;
    const CHUNK = 48;
    let cursor = Math.min(CHUNK, items.length);
    gridEl.innerHTML = items.slice(0, cursor).map(g => renderCardFn(g)).join('');
    if (!sentinelEl || cursor >= items.length) {
      if (sentinelEl) sentinelEl.style.display = 'none';
      return;
    }
    sentinelEl.style.display = 'block';
    gridObserver = new IntersectionObserver((entries) => {
      if (entries.some(e => e.isIntersecting) && cursor < items.length) {
        const nextEnd = Math.min(cursor + CHUNK, items.length);
        gridEl.insertAdjacentHTML('beforeend', items.slice(cursor, nextEnd).map(g => renderCardFn(g)).join(''));
        cursor = nextEnd;
        if (cursor >= items.length) {
          sentinelEl.style.display = 'none';
          gridObserver.disconnect();
        }
      }
    }, { rootMargin: '500px' });
    gridObserver.observe(sentinelEl);
  }

  // 12. Live GitHub Release Asset Resolver & Changelog Viewer (Pure SVG Icons)
  async function loadLiveRelease(game, isAr) {
    const box = document.getElementById('live-github-release-box');
    if (!box || !game || !game.repo || !game.repo.includes('/')) return;
    const cacheKey = 'gh_rel_' + game.repo.toLowerCase();
    let rel = null;
    try {
      const cached = sessionStorage.getItem(cacheKey);
      if (cached) rel = JSON.parse(cached);
    } catch (_) {}

    if (!rel) {
      box.innerHTML = `<div style="font-size:0.82rem;color:var(--muted);padding:10px 0;">${svg('sync', 14)} ${isAr ? 'جاري فحص أحدث إصدار APK مباشرة من GitHub...' : 'Checking live GitHub release assets & changelog...'}</div>`;
      try {
        const res = await fetch(`https://api.github.com/repos/${game.repo}/releases/latest`);
        if (res.ok) {
          rel = await res.json();
          try { sessionStorage.setItem(cacheKey, JSON.stringify(rel)); } catch (_) {}
        } else { box.innerHTML = ''; return; }
      } catch (_) { box.innerHTML = ''; return; }
    }

    const assets = Array.isArray(rel.assets) ? rel.assets : [];
    const apkAssets = assets.filter(a => /\.apk$/i.test(a.name));
    const bestApk = apkAssets.find(a => /arm64|v8a|aarch64/i.test(a.name)) || apkAssets[0] || null;
    const pubDate = rel.published_at ? rel.published_at.slice(0, 10) : '';
    const notesRaw = (rel.body || '').trim();
    const notesShort = notesRaw.length > 700 ? notesRaw.slice(0, 700) + '...' : notesRaw;

    box.innerHTML = `
      <div class="live-release-card">
        <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:8px;">
          <strong style="color:var(--cyan);font-size:0.92rem;">${svg('bolt', 15)} ${isAr ? 'أحدث إصدار مباشر على GitHub:' : 'Verified Live GitHub Release:'} ${esc(rel.tag_name || rel.name || game.version)}</strong>
          ${pubDate ? `<span style="font-size:0.76rem;color:var(--muted);">${esc(pubDate)}</span>` : ''}
        </div>
        ${bestApk ? `
          <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;background:rgba(16,185,129,0.1);border:1px solid rgba(16,185,129,0.3);padding:10px 12px;border-radius:10px;margin-bottom:10px;">
            <div>
              <div style="font-weight:700;font-size:0.85rem;color:var(--frost);word-break:break-all;">${svg('package_box', 15)} ${esc(bestApk.name)}</div>
              <div style="font-size:0.75rem;color:var(--muted);">${(bestApk.size / (1024 * 1024)).toFixed(2)} MB • ${(bestApk.download_count || 0).toLocaleString()} ${isAr ? 'تنزيل' : 'downloads'}</div>
            </div>
            <a class="btn btn-primary" href="${esc(bestApk.browser_download_url)}" target="_blank" rel="noopener" style="padding:7px 14px;font-size:0.8rem;">
              ${svg('download', 14)} <span>${isAr ? 'تنزيل APK' : 'Direct .APK'}</span>
            </a>
          </div>
        ` : ''}
        ${notesShort ? `
          <details style="font-size:0.8rem;color:var(--muted);margin-top:6px;">
            <summary style="cursor:pointer;color:var(--frost);font-weight:600;">${svg('file', 14)} ${isAr ? 'سجل التغييرات (Changelog)' : 'Release Notes & Changelog'}</summary>
            <pre style="white-space:pre-wrap;font-family:inherit;margin-top:8px;padding:10px;background:rgba(0,0,0,0.16);border-radius:8px;line-height:1.45;">${esc(notesShort)}</pre>
          </details>
        ` : ''}
      </div>
    `;
  }

  // 13. ROM Verifier + BIOS Verifier + N64 Byte-Swapper + M3U + Config Generator (Features #17, #18, #24)
  let lastN64RomFile = null;

  async function verifyRomWithDatabase(file, gameId, outputElId, isAr) {
    if (!file) return;
    const out = document.getElementById(outputElId || (gameId ? 'modal-rom-output' : 'tool-rom-output'));
    if (!out) return;
    out.style.display = 'block';
    out.innerHTML = `${svg('sync', 14)} ${isAr ? 'جاري فحص الملف محلياً' : 'Analyzing locally'} <strong>${esc(file.name)}</strong>...`;

    try {
      const buffer = await file.arrayBuffer();
      const bytes = new Uint8Array(buffer);
      const crcHex = computeCrc32(bytes);
      const md5Hex = computeMd5(bytes);
      const shaBuf = await crypto.subtle.digest('SHA-1', buffer);
      const shaHex = Array.from(new Uint8Array(shaBuf)).map(b => b.toString(16).padStart(2, '0')).join('');

      const db = window.DROIDRECOMP_HASHES || { n64_magic: {}, known_dumps: [], bios_signatures: [] };
      let magicHtml = '';
      if (bytes.length >= 4) {
        const magic = Array.from(bytes.slice(0, 4)).map(b => b.toString(16).padStart(2, '0')).join('').toLowerCase();
        if (db.n64_magic && db.n64_magic[magic]) {
          const mInfo = db.n64_magic[magic];
          lastN64RomFile = file;
          magicHtml = `
            <div style="margin-top:8px;padding:8px 10px;border-radius:8px;background:${mInfo.valid ? 'rgba(16,185,129,0.14)' : 'rgba(245,158,11,0.16)'};color:${mInfo.valid ? '#10b981' : '#d97706'};">
              <strong>N64 Header (${magic.toUpperCase()}):</strong> ${esc(mInfo.format)} — ${esc(mInfo.note)}
              ${!mInfo.valid ? `<div style="margin-top:6px;"><button type="button" class="btn btn-primary" style="padding:5px 12px;font-size:0.78rem;" onclick="window.DroidRecompFeatures.convertLastN64ToZ64()">${svg('swap', 13)} ${isAr ? 'تحويل فوري إلى صيغة .z64' : 'Convert to Native .z64 Now'}</button></div>` : ''}
            </div>
          `;
        }
      }

      const romMatch = (db.known_dumps || []).find(d => d.sha1.toLowerCase() === shaHex.toLowerCase());
      const biosMatch = (db.bios_signatures || []).find(b => b.md5.toLowerCase() === md5Hex.toLowerCase());
      const matchHtml = romMatch
        ? `<div style="margin-top:8px;padding:8px 10px;border-radius:8px;background:rgba(16,185,129,0.18);color:#10b981;font-weight:700;">${svg('check_circle', 15)} ${isAr ? 'تطابق مؤكد مع النسخة الأصلية:' : 'Verified Known-Good Retail Dump:'} ${esc(romMatch.title)} (${esc(romMatch.system)})</div>`
        : (biosMatch
          ? `<div style="margin-top:8px;padding:8px 10px;border-radius:8px;background:rgba(16,185,129,0.18);color:#10b981;font-weight:700;">${svg('shield', 15)} Verified Emulator BIOS: ${esc(biosMatch.system)} — ${esc(biosMatch.file)} (${esc(biosMatch.region)})</div>`
          : `<div style="margin-top:8px;color:var(--success);">${svg('check', 14)} ${isAr ? 'تم حساب البصمات الثلاث محلياً بنجاح (بدون رفع أي ملفات).' : 'SHA-1, MD5 & CRC32 calculated 100% locally in browser.'}</div>`);

      out.innerHTML = `
        <div style="padding:12px;background:rgba(0,0,0,0.14);border:1px solid var(--line);border-radius:10px;">
          <div style="color:var(--frost);margin-bottom:4px;">${svg('file', 14)} <strong>${esc(file.name)}</strong> (${bytes.length.toLocaleString()} bytes)</div>
          <div style="color:var(--cyan);word-break:break-all;">SHA-1: <strong>${shaHex}</strong></div>
          <div style="color:var(--frost);word-break:break-all;">MD5: <strong>${md5Hex}</strong></div>
          <div style="color:var(--muted);">CRC32: <strong>${crcHex.toUpperCase()}</strong></div>
          ${magicHtml}
          ${matchHtml}
        </div>
      `;
    } catch (err) {
      out.innerHTML = `<span style="color:var(--danger);">Error: ${esc(err.message)}</span>`;
    }
  }

  async function convertN64RomToZ64(file, isAr) {
    const targetFile = file || lastN64RomFile;
    if (!targetFile) return;
    const out = document.getElementById('n64-swap-output') || document.getElementById('tool-rom-output');
    const buf = await targetFile.arrayBuffer();
    const src = new Uint8Array(buf);
    if (src.length < 4) return;
    const magic = Array.from(src.slice(0, 4)).map(b => b.toString(16).padStart(2, '0')).join('').toLowerCase();
    const dst = new Uint8Array(src.length);

    if (magic === '80371240') dst.set(src);
    else if (magic === '37804012') {
      for (let i = 0; i < src.length; i += 2) { dst[i] = src[i + 1] ?? 0; dst[i + 1] = src[i]; }
    } else if (magic === '40123780') {
      for (let i = 0; i < src.length; i += 4) {
        dst[i] = src[i + 3] ?? 0; dst[i + 1] = src[i + 2] ?? 0; dst[i + 2] = src[i + 1] ?? 0; dst[i + 3] = src[i];
      }
    } else {
      if (out) { out.style.display = 'block'; out.innerHTML = `<div style="color:#d97706;">${svg('alert', 14)} Unrecognized N64 header (${magic}).</div>`; }
      return;
    }

    const shaBuf = await crypto.subtle.digest('SHA-1', dst.buffer);
    const shaHex = Array.from(new Uint8Array(shaBuf)).map(b => b.toString(16).padStart(2, '0')).join('');
    const outName = `${targetFile.name.replace(/\.(v64|n64|z64|rom)$/i, '')}.z64`;
    const blob = new Blob([dst], { type: 'application/octet-stream' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = outName; a.click();
    setTimeout(() => URL.revokeObjectURL(url), 4000);

    if (out) {
      out.style.display = 'block';
      out.innerHTML = `<div style="padding:10px;background:rgba(16,185,129,0.14);border:1px solid rgba(16,185,129,0.35);border-radius:10px;">
        <strong style="color:#10b981;">${svg('check_circle', 15)} ${isAr ? 'تم التحويل والتنزيل:' : 'Converted & Downloaded:'} ${esc(outName)}</strong>
        <div style="font-size:0.78rem;font-family:monospace;margin-top:4px;">SHA-1: ${shaHex}</div>
      </div>`;
    }
  }

  function generateM3uPlaylist() {
    const title = (document.getElementById('m3u-title')?.value || 'MultiDisc_Game').trim();
    const lines = (document.getElementById('m3u-lines')?.value || '').split('\n').map(s => s.trim()).filter(Boolean);
    if (!lines.length) return;
    const blob = new Blob([lines.join('\n') + '\n'], { type: 'audio/x-mpegurl' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `${title.replace(/[^a-zA-Z0-9_-]/g, '_')}.m3u`;
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 3000);
  }

  function downloadStarterConfig(presetType) {
    const presets = {
      n64recomp: `[Video]\nAspectRatio = 16:9\nHighFPS = 120\nInternalResolutionScale = 3\nVulkanRenderer = true\n`,
      shipwright: `{\n  "Window": { "Backend": "Vulkan", "FpsTarget": 120 },\n  "Enhancements": { "Widescreen": true, "GyroAim": true, "FastText": true }\n}\n`,
      dxvk: `# High-FPS Android Turnip DXVK Preset\ndxvk.hud = fps,gpuload\ndxvk.numCompilerThreads = 4\ndxvk.enableAsync = true\nd3d9.maxFrameRate = 120\n`
    };
    const fileNames = { n64recomp: 'recomp_config.ini', shipwright: 'shipwright_preset.json', dxvk: 'dxvk.conf' };
    const content = presets[presetType] || presets.n64recomp;
    const blob = new Blob([content], { type: 'text/plain' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = fileNames[presetType] || 'config.ini'; a.click();
    setTimeout(() => URL.revokeObjectURL(url), 3000);
  }

  // 14. Live Refresh Rate (Hz) Benchmark (Feature #22)
  let hzMeasuring = false;
  function measureDisplayRefreshRate() {
    if (hzMeasuring) return;
    const out = document.getElementById('hz-meter-output');
    if (!out) return;
    hzMeasuring = true;
    out.innerHTML = `${svg('sync', 14)} Measuring frame intervals (90 frames)...`;
    const stamps = [];
    function step(ts) {
      stamps.push(ts);
      if (stamps.length < 92) {
        requestAnimationFrame(step);
      } else {
        hzMeasuring = false;
        const deltas = [];
        for (let i = 2; i < stamps.length; i++) deltas.push(stamps[i] - stamps[i - 1]);
        const avgMs = deltas.reduce((a, b) => a + b, 0) / deltas.length;
        const estHz = Math.round(1000 / avgMs);
        const snapped = estHz >= 135 ? 144 : (estHz >= 110 ? 120 : (estHz >= 82 ? 90 : 60));
        const pts = deltas.slice(0, 60).map((d, idx) => `${idx * 4},${Math.min(36, Math.max(4, Math.round(d * 1.4)))}`).join(' ');
        out.innerHTML = `
          <div style="padding:10px;border-radius:10px;background:rgba(16,185,129,0.12);border:1px solid rgba(16,185,129,0.3);">
            <strong style="color:#10b981;font-size:1rem;">${snapped} Hz Display (${avgMs.toFixed(2)} ms/frame)</strong>
            <svg viewBox="0 0 240 40" width="100%" height="40" style="margin-top:6px;display:block;">
              <polyline fill="none" stroke="var(--cyan)" stroke-width="2" points="${pts}"/>
            </svg>
          </div>
        `;
      }
    }
    requestAnimationFrame(step);
  }

  // 15. Expanded Tools Hub View (#tools — All Companion Utilities in 1 Hub!)
  function renderToolsHub(container, lang, catalogData) {
    const isAr = (lang === 'ar');
    const activeProf = getActiveProfile();
    const savedProfileId = localStorage.getItem('droidrecomp_hw_profile') || 'auto';
    const savedIds = getJsonStore('droidrecomp_saved', []);
    const instIds = getJsonStore('droidrecomp_installed', []);
    const mySet = new Set([...savedIds, ...instIds]);
    const myGames = (catalogData || []).filter(g => mySet.has(g.id));
    const totalApkMb = myGames.reduce((acc, g) => acc + (g.apk_size_mb || 38), 0);
    const totalRomGb = myGames.reduce((acc, g) => acc + estimateUnpackedRomGb(g), 0);
    const combinedGb = (totalApkMb / 1024) + totalRomGb;

    container.innerHTML = `
      <div style="margin-bottom:26px;">
        <span class="badge-android">${svg('shield', 13)} ${isAr ? 'مجموعة أدوات البورتات والعتاد • خصوصية 100%' : '100% Client-Side • Zero Uploads • Pure SVG'}</span>
        <h1 style="font-family:var(--font-display);font-size:2.1rem;font-weight:900;margin-top:8px;margin-bottom:6px;">
          ${isAr ? 'مركز الأدوات الشامل وفحص العتاد والملفات' : 'DroidRecomp Companion Tools & Hardware Suite'}
        </h1>
        <p style="color:var(--muted);font-size:0.95rem;max-width:780px;">
          ${isAr ? 'تحقق من بصمات ملفات ROM و BIOS، وحوّل ملفات N64 إلى .z64، واختبر أزرار يد التحكم ومعدل تحديث الشاشة، واحسب مساحة التخزين، وأنشئ قوائم .m3u وإعدادات 120FPS.' : 'Verify retail ROM & emulator BIOS checksums, byte-swap N64 ROMs to .z64, test gamepad sticks/deadzones & display Hz, plan SD card storage, generate .m3u playlists, and export Obtainium packs.'}
        </p>
      </div>

      <div class="tools-grid">
        <!-- 1. ROM & BIOS HASH VERIFIER -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">${svg('search', 20)}</span>
            <div>
              <h3>${isAr ? 'فاحص بصمة ملفات ROM و BIOS (SHA-1 / MD5 / CRC32)' : 'Universal ROM & Emulator BIOS Verifier'}</h3>
              <p>${isAr ? 'يفحص ملفات الألعاب (.z64, .iso) وملفات BIOS لـ 18 جهاز (PS1, PS2, DC, Saturn, NDS, GBA).' : 'Matches retail game dumps AND 18 console BIOS files (scph5501.bin, dc_boot.bin, gba_bios.bin, etc.).'}</p>
            </div>
          </div>
          <input type="file" id="tool-rom-input" style="display:none;" onchange="window.DroidRecompFeatures.verifyRomWithDatabase(this.files[0], null, 'tool-rom-output', ${isAr})">
          <div class="rom-drop-zone" onclick="document.getElementById('tool-rom-input').click()">
            <div style="font-weight:700;color:var(--cyan);margin-bottom:4px;">${svg('folder', 16)} ${isAr ? 'اختر ملف ROM أو ISO أو BIOS للفحص المحلي' : 'Select ROM, ISO, or BIOS File to Verify'}</div>
            <div style="font-size:0.78rem;color:var(--muted);">${isAr ? 'معالجة محلية فورية بدون رفع أي بيانات' : 'Instant local SHA-1 + MD5 + CRC32 calculation'}</div>
          </div>
          <div id="tool-rom-output" style="margin-top:12px;font-size:0.82rem;display:none;"></div>
        </section>

        <!-- 2. N64 BYTE-SWAPPER -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">${svg('swap', 20)}</span>
            <div>
              <h3>${isAr ? 'محول صيغ Nintendo 64 الفوري (.v64/.n64 ← .z64)' : 'N64 ROM Byte-Swapper (.v64 / .n64 → .z64)'}</h3>
              <p>${isAr ? 'تتطلب مشاريع إعادة بناء N64 صيغة Big-Endian (.z64). حوّل ملفاتك بضغطة واحدة.' : 'Converts byte-swapped .v64 or word-swapped .n64 dumps to native Big-Endian .z64 in <1 second.'}</p>
            </div>
          </div>
          <input type="file" id="n64-swap-input" accept=".z64,.v64,.n64,.rom" style="display:none;" onchange="window.DroidRecompFeatures.convertN64RomToZ64(this.files[0], ${isAr})">
          <button type="button" class="btn btn-primary btn-full" onclick="document.getElementById('n64-swap-input').click()">
            ${svg('bolt', 15)} <span>${isAr ? 'اختر ملف N64 لتحويله إلى .z64' : 'Pick .v64 / .n64 ROM & Download .z64'}</span>
          </button>
          <div id="n64-swap-output" style="margin-top:12px;font-size:0.82rem;display:none;"></div>
        </section>

        <!-- 3. GPU & TURNIP DRIVER MATCHER -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">${svg('memory', 20)}</span>
            <div>
              <h3>${isAr ? 'مطابق تعريفات Mesa Turnip وفحص المعالج' : 'Smart GPU & Mesa Turnip Driver Matcher'}</h3>
              <p>${isAr ? 'حدد معالج جهازك لتخصيص شارات التوافق وتقدير معدل الإطارات (FPS).' : 'Personalize compatibility badges & FPS estimates across all 484 ports.'}</p>
            </div>
          </div>
          <label style="display:block;font-size:0.78rem;color:var(--muted);margin-bottom:6px;">
            GPU: <strong style="color:var(--frost);">${esc(activeProf.gpuRaw || detectedGpuString || 'Standard Browser GPU')}</strong>
          </label>
          <select class="filter-select" style="width:100%;margin-bottom:12px;" onchange="window.DroidRecompFeatures.setDeviceProfile(this.value)">
            ${DEVICE_PROFILES.map(p => `<option value="${p.id}" ${savedProfileId === p.id ? 'selected' : ''}>${esc(isAr ? p.nameAr : p.nameEn)}</option>`).join('')}
          </select>
          <div id="turnip-rec-box" class="turnip-rec-box">${renderTurnipRecommendation(getActiveProfile(), isAr)}</div>
        </section>

        <!-- 4. LIVE SVG GAMEPAD HARDWARE TESTER -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">${svg('gamepad', 20)}</span>
            <div>
              <h3>${isAr ? 'فاحص أزرار وعصي التحكم المباشر (Deadzone Tester)' : 'Live SVG Gamepad & Stick Drift Tester'}</h3>
              <p>${isAr ? 'وصّل يد التحكم وحرّك العصي التناظرية والأزرار لفحص الاستجابة ومنطقة الخمول.' : 'Press any button on your Bluetooth or built-in handheld controller to inspect live axes & triggers.'}</p>
            </div>
          </div>
          <div id="live-gp-tester-box" style="text-align:center;padding:8px;border:1px solid var(--line);border-radius:12px;">
            ${renderGamepadSvgDiagram(null)}
          </div>
        </section>

        <!-- 5. SD CARD & STORAGE FOOTPRINT PLANNER -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">${svg('storage', 20)}</span>
            <div>
              <h3>${isAr ? 'حاسبة مساحة التخزين وبطاقة SD' : 'SD Card & Storage Footprint Planner'}</h3>
              <p>${isAr ? 'يحسب إجمالي حجم ملفات APK + الملفات الأصلية لألعاب مكتبتك.' : 'Calculates total APK + unpacked retail ROM/ISO footprint for your Saved & Installed games.'}</p>
            </div>
          </div>
          <div style="font-size:0.86rem;margin-bottom:8px;">
            <strong>${myGames.length}</strong> ${isAr ? 'ألعاب في مكتبتك:' : 'games in library:'}
            <strong style="color:var(--cyan);">${combinedGb.toFixed(2)} GB</strong>
            <span style="color:var(--muted);font-size:0.76rem;">(${(totalApkMb / 1024).toFixed(2)} GB APKs + ~${totalRomGb.toFixed(2)} GB Assets)</span>
          </div>
          <svg viewBox="0 0 300 22" width="100%" height="22">
            <rect x="0" y="4" width="300" height="14" rx="7" fill="rgba(148,163,184,0.2)"/>
            <rect x="0" y="4" width="${Math.min(300, Math.max(8, Math.round((combinedGb / 128) * 300)))}" height="14" rx="7" fill="var(--cyan)"/>
          </svg>
          <div style="font-size:0.75rem;color:var(--muted);display:flex;justify-content:space-between;">
            <span>0 GB</span><span>${Math.round((combinedGb / 128) * 100)}% of 128 GB Card</span><span>128 GB</span>
          </div>
        </section>

        <!-- 6. DISPLAY REFRESH RATE (HZ) BENCHMARK -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">${svg('bolt', 20)}</span>
            <div>
              <h3>${isAr ? 'اختبار معدل تحديث الشاشة (60Hz / 90Hz / 120Hz)' : 'Display Refresh Rate (Hz) & Pacing Tester'}</h3>
              <p>${isAr ? 'تأكد من أن شاشة جهازك تعمل بتردد 120Hz قبل تشغيل البورتات.' : 'Verify whether your screen is actively running at 60Hz, 90Hz, 120Hz, or 144Hz.'}</p>
            </div>
          </div>
          <button type="button" class="btn btn-secondary btn-full" onclick="window.DroidRecompFeatures.measureDisplayRefreshRate()">
            ${svg('radar', 15)} <span>${isAr ? 'بدء قياس تردد الشاشة' : 'Run Live Display Hz Benchmark'}</span>
          </button>
          <div id="hz-meter-output" style="margin-top:10px;font-size:0.82rem;"></div>
        </section>

        <!-- 7. MULTI-DISC .M3U PLAYLIST GENERATOR -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">${svg('disc', 20)}</span>
            <div>
              <h3>${isAr ? 'مُنشئ ملفات .m3u للألعاب متعددة الأقراص' : 'Multi-Disc .m3u Playlist Generator'}</h3>
              <p>${isAr ? 'أنشئ ملف .m3u لتبديل الأقراص بسلاسة في ألعاب PS1 و Saturn و Dreamcast و GameCube.' : 'Create clean .m3u playlist files for multi-disc PS1, Saturn, Dreamcast & GameCube games.'}</p>
            </div>
          </div>
          <input type="text" id="m3u-title" class="custom-form-input" placeholder="Final Fantasy VII (USA)" style="margin-bottom:8px;">
          <textarea id="m3u-lines" class="custom-form-input" rows="3" placeholder="Final Fantasy VII (USA) (Disc 1).chd&#10;Final Fantasy VII (USA) (Disc 2).chd&#10;Final Fantasy VII (USA) (Disc 3).chd" style="margin-bottom:8px;font-family:monospace;font-size:0.78rem;"></textarea>
          <button type="button" class="btn btn-primary btn-full" onclick="window.DroidRecompFeatures.generateM3uPlaylist()">
            ${svg('download', 15)} <span>${isAr ? 'تنزيل ملف .m3u' : 'Generate & Download .m3u'}</span>
          </button>
        </section>

        <!-- 8. HIGH-FPS & WIDESCREEN CONFIG PRESET GENERATOR + BACKUP -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">${svg('sliders', 20)}</span>
            <div>
              <h3>${isAr ? 'مولّد ملفات إعدادات 120FPS وحزم Obtainium' : '120FPS Config Presets, Obtainium & Backup'}</h3>
              <p>${isAr ? 'نزّل ملفات إعدادات جاهزة للشاشات العريضة 16:9 وصدّر مكتبتك.' : 'Download starter 16:9 widescreen / 120FPS configs or export your Obtainium & JSON backups.'}</p>
            </div>
          </div>
          <div style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:10px;">
            <button type="button" class="btn btn-secondary" style="font-size:0.75rem;padding:6px 10px;" onclick="window.DroidRecompFeatures.downloadStarterConfig('n64recomp')">${svg('download', 13)} N64Recomp .ini</button>
            <button type="button" class="btn btn-secondary" style="font-size:0.75rem;padding:6px 10px;" onclick="window.DroidRecompFeatures.downloadStarterConfig('shipwright')">${svg('download', 13)} Shipwright .json</button>
            <button type="button" class="btn btn-secondary" style="font-size:0.75rem;padding:6px 10px;" onclick="window.DroidRecompFeatures.downloadStarterConfig('dxvk')">${svg('download', 13)} Turnip dxvk.conf</button>
          </div>
          <div style="display:flex;gap:8px;flex-wrap:wrap;">
            <button type="button" class="btn btn-primary" style="flex:1;font-size:0.78rem;" onclick="window.DroidRecompFeatures.exportSelectiveObtainium('saved')">${svg('code', 14)} Obtainium Pack</button>
            <button type="button" class="btn btn-secondary" style="flex:1;font-size:0.78rem;" onclick="window.DroidRecompFeatures.exportLibraryBackup()">${svg('download', 14)} Backup .json</button>
            <input type="file" id="lib-restore-input" accept=".json" style="display:none;" onchange="window.DroidRecompFeatures.importLibraryBackup(this.files[0])">
            <button type="button" class="btn btn-secondary" style="font-size:0.78rem;" onclick="document.getElementById('lib-restore-input').click()">${svg('upload', 14)} Restore</button>
          </div>
        </section>
      </div>
    `;
  }

  function renderGamepadSvgDiagram(gp) {
    const lx = gp ? (gp.axes[0] || 0) : 0;
    const ly = gp ? (gp.axes[1] || 0) : 0;
    const rx = gp ? (gp.axes[2] || 0) : 0;
    const ry = gp ? (gp.axes[3] || 0) : 0;
    const b = gp ? gp.buttons.map(x => Boolean(x && x.pressed)) : [];
    const l2 = gp && gp.buttons[6] ? Math.round((gp.buttons[6].value || 0) * 60) : 0;
    const r2 = gp && gp.buttons[7] ? Math.round((gp.buttons[7].value || 0) * 60) : 0;
    return `
      <svg viewBox="0 0 260 120" width="100%" height="115">
        <rect x="25" y="20" width="210" height="84" rx="34" fill="rgba(148,163,184,0.12)" stroke="currentColor" stroke-opacity="0.35" stroke-width="2"/>
        <!-- L2 / R2 Analog Bars -->
        <rect x="45" y="8" width="60" height="6" rx="3" fill="rgba(148,163,184,0.25)"/>
        <rect x="45" y="8" width="${l2}" height="6" rx="3" fill="var(--cyan)"/>
        <rect x="155" y="8" width="60" height="6" rx="3" fill="rgba(148,163,184,0.25)"/>
        <rect x="155" y="8" width="${r2}" height="6" rx="3" fill="var(--cyan)"/>
        <!-- Left Stick -->
        <circle cx="82" cy="62" r="20" fill="none" stroke="currentColor" stroke-opacity="0.3"/>
        <circle cx="${(82 + lx * 14).toFixed(1)}" cy="${(62 + ly * 14).toFixed(1)}" r="7" fill="var(--cyan)"/>
        <!-- Right Stick -->
        <circle cx="152" cy="74" r="18" fill="none" stroke="currentColor" stroke-opacity="0.3"/>
        <circle cx="${(152 + rx * 12).toFixed(1)}" cy="${(74 + ry * 12).toFixed(1)}" r="6.5" fill="var(--cyan)"/>
        <!-- ABXY -->
        <circle cx="198" cy="64" r="5.5" fill="${b[0] ? 'var(--cyan)' : 'rgba(148,163,184,0.35)'}"/>
        <circle cx="210" cy="52" r="5.5" fill="${b[1] ? 'var(--cyan)' : 'rgba(148,163,184,0.35)'}"/>
        <circle cx="186" cy="52" r="5.5" fill="${b[2] ? 'var(--cyan)' : 'rgba(148,163,184,0.35)'}"/>
        <circle cx="198" cy="40" r="5.5" fill="${b[3] ? 'var(--cyan)' : 'rgba(148,163,184,0.35)'}"/>
      </svg>
      <div style="font-size:0.74rem;color:var(--muted);">
        ${gp ? `Connected: <strong>${esc(gp.id.slice(0, 28))}</strong> • L(${lx.toFixed(2)}, ${ly.toFixed(2)}) R(${rx.toFixed(2)}, ${ry.toFixed(2)})` : 'Waiting for controller input (press any gamepad button)...'}
      </div>
    `;
  }

  function renderTurnipRecommendation(prof, isAr) {
    if (prof.vendor !== 'adreno') {
      return `
        <div style="color:#d97706;font-weight:700;margin-bottom:4px;">${svg('info', 14)} ${isAr ? 'تعريفات Turnip مخصصة لمعالجات Qualcomm Adreno فقط' : 'Mesa Turnip is strictly for Qualcomm Adreno GPUs'}</div>
        <div style="font-size:0.8rem;color:var(--muted);">${isAr ? 'معالجات Mali و Xclipse تستخدم تعريف النظام المدمج مباشرة.' : 'Mali & Xclipse GPUs use built-in system Vulkan drivers.'}</div>
      `;
    }
    if (prof.adrenoGen >= 8) {
      return `
        <div style="color:#10b981;font-weight:700;margin-bottom:4px;">${svg('bolt', 14)} ${isAr ? 'موصى به لـ Adreno 8xx: Mesa 26.0 Automated CI' : 'Recommended for Adreno 8xx: Mesa 26.0 CI'}</div>
        <a class="btn btn-secondary" style="padding:6px 12px;font-size:0.78rem;margin-top:6px;" href="https://github.com/StevenMXZ/Adreno-Tools-Drivers/releases" target="_blank" rel="noopener">${svg('download', 13)} Download Mesa 26.0 CI</a>
      `;
    }
    return `
      <div style="color:#10b981;font-weight:700;margin-bottom:4px;">${svg('check_circle', 14)} ${isAr ? 'موصى به لـ Adreno 6xx / 7xx: Kimchi R19+ & Mesa 26.0' : 'Recommended for Adreno 6xx / 7xx: Kimchi R19+ / Mesa 26.0'}</div>
      <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:6px;">
        <a class="btn btn-secondary" style="padding:6px 12px;font-size:0.78rem;" href="https://github.com/K11MCH1/AdrenoToolsDrivers/releases" target="_blank" rel="noopener">Kimchi Releases</a>
        <a class="btn btn-secondary" style="padding:6px 12px;font-size:0.78rem;" href="https://github.com/StevenMXZ/Adreno-Tools-Drivers/releases" target="_blank" rel="noopener">Mesa 26.0 CI</a>
      </div>
    `;
  }

  function exportSelectiveObtainium(mode) {
    const cat = (window.DROIDRECOMP_CATALOG && window.DROIDRECOMP_CATALOG.apps) || [];
    const emus = (window.DROIDRECOMP_EMULATORS && window.DROIDRECOMP_EMULATORS.emulators) || [];
    const saved = getJsonStore('droidrecomp_saved', []);
    const installed = getJsonStore('droidrecomp_installed', []);
    let apps = [];
    if (mode === 'emulators') {
      apps = emus.filter(e => e.repo_url && e.repo_url.includes('github.com/')).map(e => ({
        id: (window.DROIDRECOMP_PACKAGES && window.DROIDRECOMP_PACKAGES.emulators[e.id]?.[0]) || `com.emu.${e.id}`,
        url: e.repo_url, author: e.developer || 'Developer', name: e.name, preferredApkIndex: 0
      }));
    } else {
      const unionIds = new Set([...saved, ...installed]);
      const chosen = cat.filter(g => unionIds.has(g.id) && g.repo_url && g.repo_url.includes('github.com/'));
      const sourceList = chosen.length > 0 ? chosen : cat.filter(g => g.repo_url && g.repo_url.includes('github.com/')).slice(0, 50);
      apps = sourceList.map(g => ({
        id: (window.DROIDRECOMP_PACKAGES && window.DROIDRECOMP_PACKAGES.games[g.id]?.[0]) || `com.recomp.${g.id.replace(/-/g, '.')}`,
        url: g.repo_url, author: g.author || 'Community', name: g.name, preferredApkIndex: 0
      }));
    }
    const blob = new Blob([JSON.stringify({ apps }, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = mode === 'emulators' ? 'DroidRecomp_Emulators_Obtainium.json' : 'DroidRecomp_MyLibrary_Obtainium.json';
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 3000);
  }

  function exportLibraryBackup() {
    const payload = {
      exportedAt: new Date().toISOString(),
      version: '4.0.0',
      savedGames: getJsonStore('droidrecomp_saved', []),
      installedGames: getJsonStore('droidrecomp_installed', []),
      customGames: getJsonStore('droidrecomp_custom_games', []),
      collections: getCollections(),
      backlog: getAllBacklogMap(),
      ratings: getJsonStore('dr_ratings', {}),
      playHistory: getJsonStore('dr_play_history', {}),
      gameConfigs: getJsonStore('dr_game_configs', {}),
      hwProfile: localStorage.getItem('droidrecomp_hw_profile') || 'auto'
    };
    const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = `DroidRecomp_Backup_${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 3000);
  }

  async function importLibraryBackup(file) {
    if (!file) return;
    try {
      const data = JSON.parse(await file.text());
      if (Array.isArray(data.savedGames)) setJsonStore('droidrecomp_saved', data.savedGames);
      if (Array.isArray(data.installedGames)) setJsonStore('droidrecomp_installed', data.installedGames);
      if (Array.isArray(data.customGames)) setJsonStore('droidrecomp_custom_games', data.customGames);
      if (data.collections) setJsonStore('dr_collections', data.collections);
      if (data.backlog) setJsonStore('dr_backlog_map', data.backlog);
      if (data.ratings) setJsonStore('dr_ratings', data.ratings);
      if (data.playHistory) setJsonStore('dr_play_history', data.playHistory);
      if (data.gameConfigs) setJsonStore('dr_game_configs', data.gameConfigs);
      if (data.hwProfile) localStorage.setItem('droidrecomp_hw_profile', data.hwProfile);
      location.reload();
    } catch (e) {
      alert('Invalid backup JSON file: ' + e.message);
    }
  }

  function shareGameLink(gameId, gameName) {
    const url = `${location.origin}${location.pathname}#game/${gameId}`;
    if (navigator.share) navigator.share({ title: `${gameName} — DroidRecomp`, url }).catch(() => {});
    else if (navigator.clipboard) {
      navigator.clipboard.writeText(url).then(() => {
        if (window.DroidRecomp && window.DroidRecomp.toast) window.DroidRecomp.toast('Direct game link copied!');
      });
    }
  }

  // 16. Gamepad Spatial Navigation & Live Tester Loop
  const NAV_ROUTES = ['discover', 'all', 'engines', 'radar', 'analytics', 'emulators', 'tools', 'library'];
  let gpIndex = 0;
  let lastGpStep = 0;
  let prevButtons = [];

  function getFocusableCards() {
    const modal = document.getElementById('game-modal');
    if (modal && modal.classList.contains('open')) {
      return Array.from(modal.querySelectorAll('a.btn, button.btn, button.modal-tab, button.modal-close')).filter(el => el.offsetParent !== null);
    }
    return Array.from(document.querySelectorAll('.game-card, .poster-card, .emulator-card, .engine-card, .radar-item, .tool-card button')).filter(el => el.offsetParent !== null);
  }

  function highlightGamepadTarget(items, idx) {
    document.querySelectorAll('.gp-focused').forEach(el => el.classList.remove('gp-focused'));
    if (!items.length) return;
    gpIndex = ((idx % items.length) + items.length) % items.length;
    const target = items[gpIndex];
    target.classList.add('gp-focused');
    target.scrollIntoView({ block: 'nearest', inline: 'nearest', behavior: 'smooth' });
  }

  function updateGamepadHud(connected, gpId) {
    const hud = document.getElementById('gamepad-hud');
    if (!hud) return;
    if (!connected) { hud.hidden = true; return; }
    hud.hidden = false;
    const isAr = (localStorage.getItem('droidrecomp_lang') === 'ar');
    hud.innerHTML = `
      <span class="gp-chip">${svg('gamepad', 15)} ${esc((gpId || 'Controller').split('(')[0].trim().slice(0, 22))}</span>
      <span><kbd>D-Pad</kbd> ${isAr ? 'تنقل' : 'Navigate'}</span>
      <span><kbd>A</kbd> ${isAr ? 'فتح' : 'Select'}</span>
      <span><kbd>B</kbd> ${isAr ? 'رجوع' : 'Back'}</span>
      <span><kbd>Y</kbd> ${isAr ? 'بحث' : 'Search'}</span>
      <span><kbd>L1/R1</kbd> ${isAr ? 'التبويبات' : 'Tabs'}</span>
    `;
  }

  window.addEventListener('gamepadconnected', (e) => updateGamepadHud(true, e.gamepad.id));
  window.addEventListener('gamepaddisconnected', () => updateGamepadHud(false));

  function pollGamepad() {
    const pads = navigator.getGamepads ? navigator.getGamepads() : [];
    const gp = pads && (pads[0] || pads[1] || pads[2] || pads[3]);
    if (gp) {
      const hud = document.getElementById('gamepad-hud');
      if (hud && hud.hidden) updateGamepadHud(true, gp.id);
      const testerBox = document.getElementById('live-gp-tester-box');
      if (testerBox) testerBox.innerHTML = renderGamepadSvgDiagram(gp);

      const now = performance.now();
      const b = gp.buttons.map(btn => Boolean(btn && btn.pressed));
      const justPressed = (i) => b[i] && !prevButtons[i];
      const axX = gp.axes[0] || 0, axY = gp.axes[1] || 0;
      const up = b[12] || axY < -0.55, down = b[13] || axY > 0.55, left = b[14] || axX < -0.55, right = b[15] || axX > 0.55;

      if (now - lastGpStep > 175 && (up || down || left || right)) {
        const items = getFocusableCards();
        if (items.length) highlightGamepadTarget(items, gpIndex + (right ? 1 : (left ? -1 : (down ? 3 : -3))));
        lastGpStep = now;
      }
      if (justPressed(0)) { const f = document.querySelector('.gp-focused') || getFocusableCards()[0]; if (f) f.click(); }
      if (justPressed(1) && window.DroidRecomp) { closeAuxModal(); window.DroidRecomp.closeModal(); document.getElementById('search-close')?.click(); }
      if (justPressed(3)) document.getElementById('search-open')?.click();
      if (justPressed(4) || justPressed(5)) {
        const curHash = location.hash.replace('#', '') || 'discover';
        const curIdx = Math.max(0, NAV_ROUTES.indexOf(curHash));
        location.hash = NAV_ROUTES[(curIdx + (justPressed(5) ? 1 : -1) + NAV_ROUTES.length) % NAV_ROUTES.length];
      }
      prevButtons = b;
    }
    requestAnimationFrame(pollGamepad);
  }
  requestAnimationFrame(pollGamepad);
  window.addEventListener('DOMContentLoaded', renderCompareDock);

  window.DroidRecompFeatures = {
    DEVICE_PROFILES,
    getActiveProfile,
    setDeviceProfile: function (id) {
      localStorage.setItem('droidrecomp_hw_profile', id);
      const rec = document.getElementById('turnip-rec-box');
      if (rec) rec.innerHTML = renderTurnipRecommendation(getActiveProfile(), localStorage.getItem('droidrecomp_lang') === 'ar');
    },
    computeCompatibility,
    estimatePerformance,
    estimateUnpackedRomGb,
    recordPlayLaunch,
    getPlayStats,
    getRecentPlayedGames,
    getBacklogStatus,
    setBacklogStatus,
    getAllBacklogMap,
    getUserRating,
    setUserRating,
    renderStarButtons,
    getCollections,
    createCollection,
    deleteCollection,
    toggleGameInCollection,
    getGameConfigLog,
    saveGameConfigLog,
    toggleCompare,
    clearCompare,
    renderCompareDock,
    openCompareModal,
    openQrModal,
    closeAuxModal,
    spinRandomGame,
    renderEnginesView,
    filterByEngineModal,
    renderRadarView,
    renderAnalyticsView,
    mountChunkedGrid,
    loadLiveRelease,
    verifyRomWithDatabase,
    convertN64RomToZ64,
    convertLastN64ToZ64: function () { convertN64RomToZ64(lastN64RomFile, localStorage.getItem('droidrecomp_lang') === 'ar'); },
    generateM3uPlaylist,
    downloadStarterConfig,
    measureDisplayRefreshRate,
    renderToolsHub,
    exportSelectiveObtainium,
    exportLibraryBackup,
    importLibraryBackup,
    shareGameLink,
    installPwa: function () { if (deferredPwaPrompt) { deferredPwaPrompt.prompt(); } }
  };
})();
