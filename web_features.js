/**
 * DroidRecomp — Advanced Ecosystem Features Module (v3.0.0)
 * - PWA Service Worker Registration
 * - Hardware / Handheld Compatibility Engine & WebGL GPU Auto-Detector
 * - Chunked IntersectionObserver Virtual Grid Renderer
 * - Live GitHub Releases .apk Asset Resolver & Changelog Viewer
 * - Tools Hub: Streaming ROM Hash Verifier (CRC32 + SHA-1), N64 (.v64/.n64 -> .z64) Byte-Swapper,
 *   Smart Turnip GPU Driver Matcher, Selective Obtainium Pack Builder, Library Backup/Restore
 * - Full Gamepad / Controller Spatial Focus Navigation & Controller Legend HUD
 */
(function () {
  'use strict';

  // 1. Register Offline PWA Service Worker
  if ('serviceWorker' in navigator && (location.protocol === 'https:' || location.hostname === 'localhost')) {
    window.addEventListener('load', () => {
      navigator.serviceWorker.register('./sw.js').catch(() => {});
    });
  }

  // 2. Precompute CRC32 Lookup Table for fast streaming ROM checksums
  const CRC32_TABLE = new Uint32Array(256);
  for (let i = 0; i < 256; i++) {
    let c = i;
    for (let k = 0; k < 8; k++) {
      c = (c & 1) ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);
    }
    CRC32_TABLE[i] = c >>> 0;
  }

  function computeCrc32(bytes) {
    let crc = 0xFFFFFFFF;
    for (let i = 0; i < bytes.length; i++) {
      crc = CRC32_TABLE[(crc ^ bytes[i]) & 0xFF] ^ (crc >>> 8);
    }
    return ((crc ^ 0xFFFFFFFF) >>> 0).toString(16).padStart(8, '0');
  }

  function esc(str) {
    return String(str || '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  // 3. Hardware / Handheld Device Profiles & Auto WebGL GPU Detection
  const DEVICE_PROFILES = [
    { id: 'auto', nameEn: 'Auto-Detect Device GPU', nameAr: 'كشف تلقائي لمعالج الرسوميات', vendor: 'auto', ramGb: 8, adrenoGen: 7 },
    { id: 'sd8elite', nameEn: 'Snapdragon 8 Elite (Adreno 830 • 12-16GB)', nameAr: 'Snapdragon 8 Elite (Adreno 830 • 12-16GB)', vendor: 'adreno', ramGb: 16, adrenoGen: 8 },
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
        color: '#f59e0b',
        bg: 'rgba(245, 158, 11, 0.14)',
        label: isAr ? '⚠️ يُفضل معالج Snapdragon Adreno' : '⚠️ Adreno + Turnip Recommended'
      };
    }
    if (isHeavy && prof.ramGb < 8) {
      return {
        tier: 'heavy',
        color: '#ef4444',
        bg: 'rgba(239, 68, 68, 0.14)',
        label: isAr ? '🔴 يتطلب ذاكرة 8GB+ RAM' : '🔴 8GB+ RAM Required'
      };
    }
    if (needsTurnip && prof.vendor === 'adreno') {
      return {
        tier: 'turnip',
        color: '#10b981',
        bg: 'rgba(16, 185, 129, 0.15)',
        label: isAr ? '🟢 مثالي على جهازك (مع تعريف Turnip)' : '🟢 Optimal on Your Device (with Turnip)'
      };
    }
    if (isAlpha) {
      return {
        tier: 'alpha',
        color: '#38bdf8',
        bg: 'rgba(56, 189, 248, 0.14)',
        label: isAr ? '🔵 متوافق • إصدار قيد التطوير' : '🔵 Compatible • Experimental Build'
      };
    }
    return {
      tier: 'optimal',
      color: '#10b981',
      bg: 'rgba(16, 185, 129, 0.15)',
      label: isAr ? '🟢 أداء مثالي على جهازك (60+ FPS)' : '🟢 Optimal on Your Device (60+ FPS)'
    };
  }

  // 4. Chunked Virtual Grid Renderer (IntersectionObserver)
  let gridObserver = null;
  function mountChunkedGrid(gridEl, sentinelEl, items, renderCardFn) {
    if (gridObserver) {
      gridObserver.disconnect();
      gridObserver = null;
    }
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
        const htmlChunk = items.slice(cursor, nextEnd).map(g => renderCardFn(g)).join('');
        gridEl.insertAdjacentHTML('beforeend', htmlChunk);
        cursor = nextEnd;
        if (cursor >= items.length) {
          sentinelEl.style.display = 'none';
          gridObserver.disconnect();
        }
      }
    }, { rootMargin: '500px' });
    gridObserver.observe(sentinelEl);
  }

  // 5. Live GitHub Release .apk Asset Resolver & Changelog Viewer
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
      box.innerHTML = `<div style="font-size:0.82rem;color:var(--muted);padding:10px 0;">⏳ ${isAr ? 'جاري فحص أحدث إصدار APK مباشرة من GitHub...' : 'Checking live GitHub release assets & changelog...'}</div>`;
      try {
        const res = await fetch(`https://api.github.com/repos/${game.repo}/releases/latest`);
        if (res.ok) {
          rel = await res.json();
          try { sessionStorage.setItem(cacheKey, JSON.stringify(rel)); } catch (_) {}
        } else {
          box.innerHTML = '';
          return;
        }
      } catch (_) {
        box.innerHTML = '';
        return;
      }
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
          <strong style="color:var(--cyan);font-size:0.92rem;">⚡ ${isAr ? 'أحدث إصدار مباشر على GitHub:' : 'Verified Live GitHub Release:'} ${esc(rel.tag_name || rel.name || game.version)}</strong>
          ${pubDate ? `<span style="font-size:0.76rem;color:var(--muted);">${esc(pubDate)}</span>` : ''}
        </div>
        ${bestApk ? `
          <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;background:rgba(16,185,129,0.1);border:1px solid rgba(16,185,129,0.3);padding:10px 12px;border-radius:10px;margin-bottom:10px;">
            <div>
              <div style="font-weight:700;font-size:0.85rem;color:var(--frost);word-break:break-all;">📦 ${esc(bestApk.name)}</div>
              <div style="font-size:0.75rem;color:var(--muted);">${(bestApk.size / (1024 * 1024)).toFixed(2)} MB • ${(bestApk.download_count || 0).toLocaleString()} ${isAr ? 'تنزيل' : 'downloads'}</div>
            </div>
            <a class="btn btn-primary" href="${esc(bestApk.browser_download_url)}" target="_blank" rel="noopener" style="padding:7px 14px;font-size:0.8rem;">
              ${isAr ? 'تنزيل ملف APK مباشرة' : 'Direct .APK Asset'}
            </a>
          </div>
        ` : ''}
        ${notesShort ? `
          <details style="font-size:0.8rem;color:var(--muted);margin-top:6px;">
            <summary style="cursor:pointer;color:var(--frost);font-weight:600;">📋 ${isAr ? 'سجل التغييرات (Changelog)' : 'Release Notes & Changelog'}</summary>
            <pre style="white-space:pre-wrap;font-family:inherit;margin-top:8px;padding:10px;background:rgba(0,0,0,0.22);border-radius:8px;line-height:1.45;">${esc(notesShort)}</pre>
          </details>
        ` : ''}
      </div>
    `;
  }

  // 6. Enhanced ROM Verifier + N64 (.v64 / .n64 -> .z64) Byte-Swapper
  let lastN64RomFile = null;

  async function verifyRomWithDatabase(file, gameId, outputElId, isAr) {
    if (!file) return;
    const out = document.getElementById(outputElId || (gameId ? 'modal-rom-output' : 'tool-rom-output'));
    if (!out) return;

    out.style.display = 'block';
    out.style.color = 'var(--muted)';
    out.innerHTML = `⏳ ${isAr ? 'جاري فحص الملف محلياً' : 'Analyzing locally'} <strong>${esc(file.name)}</strong> (${(file.size / (1024 * 1024)).toFixed(2)} MB)...`;

    try {
      const buffer = await file.arrayBuffer();
      const bytes = new Uint8Array(buffer);
      const crcHex = computeCrc32(bytes);
      const shaBuf = await crypto.subtle.digest('SHA-1', buffer);
      const shaHex = Array.from(new Uint8Array(shaBuf)).map(b => b.toString(16).padStart(2, '0')).join('');

      const db = window.DROIDRECOMP_HASHES || { n64_magic: {}, known_dumps: [] };
      let magicHtml = '';
      if (bytes.length >= 4) {
        const magic = Array.from(bytes.slice(0, 4)).map(b => b.toString(16).padStart(2, '0')).join('').toLowerCase();
        if (db.n64_magic && db.n64_magic[magic]) {
          const mInfo = db.n64_magic[magic];
          lastN64RomFile = file;
          magicHtml = `
            <div style="margin-top:8px;padding:8px 10px;border-radius:8px;background:${mInfo.valid ? 'rgba(16,185,129,0.14)' : 'rgba(245,158,11,0.16)'};color:${mInfo.valid ? '#10b981' : '#f59e0b'};">
              <strong>N64 Header (${magic.toUpperCase()}):</strong> ${esc(mInfo.format)} — ${esc(mInfo.note)}
              ${!mInfo.valid ? `<div style="margin-top:6px;"><button type="button" class="btn btn-primary" style="padding:5px 12px;font-size:0.78rem;" onclick="window.DroidRecompFeatures.convertLastN64ToZ64()">⚡ ${isAr ? 'تحويل فوري إلى صيغة .z64 الصحيحة' : 'Convert to Native .z64 Now'}</button></div>` : ''}
            </div>
          `;
        }
      }

      const match = (db.known_dumps || []).find(d => d.sha1.toLowerCase() === shaHex.toLowerCase());
      const matchHtml = match
        ? `<div style="margin-top:8px;padding:8px 10px;border-radius:8px;background:rgba(16,185,129,0.18);color:#10b981;font-weight:700;">✅ ${isAr ? 'تطابق مؤكد 100% مع النسخة الأصلية:' : '100% Verified Known-Good Retail Dump:'} ${esc(match.title)} (${esc(match.system)})</div>`
        : `<div style="margin-top:8px;color:var(--success);">✓ ${isAr ? 'تم حساب البصمة محلياً بنجاح (بدون رفع أي ملفات). قارنها بمتطلبات البورت.' : 'Checksums calculated 100% locally in browser (zero upload).'}</div>`;

      out.innerHTML = `
        <div style="padding:12px;background:rgba(0,0,0,0.25);border:1px solid var(--line);border-radius:10px;">
          <div style="color:var(--frost);margin-bottom:4px;">📄 <strong>${esc(file.name)}</strong> (${bytes.length.toLocaleString()} bytes)</div>
          <div style="color:var(--cyan);word-break:break-all;">SHA-1: <strong>${shaHex}</strong></div>
          <div style="color:var(--frost);">CRC32: <strong>${crcHex.toUpperCase()}</strong></div>
          ${magicHtml}
          ${matchHtml}
        </div>
      `;
    } catch (err) {
      out.style.color = 'var(--danger)';
      out.textContent = `Error: ${err.message}`;
    }
  }

  async function convertN64RomToZ64(file, isAr) {
    const targetFile = file || lastN64RomFile;
    if (!targetFile) return;
    const out = document.getElementById('n64-swap-output') || document.getElementById('tool-rom-output') || document.getElementById('modal-rom-output');
    if (out) {
      out.style.display = 'block';
      out.innerHTML = `⏳ ${isAr ? 'جاري تحويل ترتيب البايتات إلى .z64...' : 'Converting ROM byte-order to native Big-Endian .z64...'}`;
    }

    const buf = await targetFile.arrayBuffer();
    const src = new Uint8Array(buf);
    if (src.length < 4) return;

    const magic = Array.from(src.slice(0, 4)).map(b => b.toString(16).padStart(2, '0')).join('').toLowerCase();
    const dst = new Uint8Array(src.length);

    if (magic === '80371240') {
      dst.set(src);
    } else if (magic === '37804012') {
      // .v64 (16-bit byte-swapped) -> swap adjacent pairs
      for (let i = 0; i < src.length; i += 2) {
        dst[i] = src[i + 1] ?? 0;
        dst[i + 1] = src[i];
      }
    } else if (magic === '40123780') {
      // .n64 (32-bit little-endian) -> reverse every 4-byte word
      for (let i = 0; i < src.length; i += 4) {
        dst[i] = src[i + 3] ?? 0;
        dst[i + 1] = src[i + 2] ?? 0;
        dst[i + 2] = src[i + 1] ?? 0;
        dst[i + 3] = src[i];
      }
    } else {
      if (out) {
        out.innerHTML = `<div style="color:#f59e0b;padding:10px;">⚠️ ${isAr ? 'لم يتم التعرف على ترويسة ملف N64 قياسية (الترويسة:' : 'Unrecognized N64 ROM header ('} <code>${magic}</code>).</div>`;
      }
      return;
    }

    const shaBuf = await crypto.subtle.digest('SHA-1', dst.buffer);
    const shaHex = Array.from(new Uint8Array(shaBuf)).map(b => b.toString(16).padStart(2, '0')).join('');
    const baseName = targetFile.name.replace(/\.(v64|n64|z64|rom)$/i, '');
    const outName = `${baseName}.z64`;

    const blob = new Blob([dst], { type: 'application/octet-stream' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = outName;
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 5000);

    const db = window.DROIDRECOMP_HASHES || { known_dumps: [] };
    const matched = (db.known_dumps || []).find(d => d.sha1.toLowerCase() === shaHex.toLowerCase());

    if (out) {
      out.innerHTML = `
        <div style="padding:12px;background:rgba(16,185,129,0.14);border:1px solid rgba(16,185,129,0.35);border-radius:10px;color:var(--frost);">
          <div style="color:#10b981;font-weight:800;margin-bottom:4px;">✅ ${isAr ? 'تم التحويل والتنزيل بنجاح:' : 'Converted & Downloaded:'} ${esc(outName)}</div>
          <div style="font-size:0.8rem;font-family:monospace;word-break:break-all;">New .z64 SHA-1: ${shaHex}</div>
          ${matched ? `<div style="margin-top:6px;color:#10b981;font-weight:700;">🎯 Matches Retail Dump: ${esc(matched.title)}</div>` : ''}
        </div>
      `;
    }
  }

  // 7. Tools Hub View (#tools)
  function renderToolsHub(container, lang, catalogData, emulatorsData) {
    const isAr = (lang === 'ar');
    const activeProf = getActiveProfile();
    const savedProfileId = localStorage.getItem('droidrecomp_hw_profile') || 'auto';

    container.innerHTML = `
      <div style="margin-bottom:26px;">
        <span class="badge-android">${isAr ? 'مجموعة أدوات البورتات وإعادة البناء' : '100% Client-Side • Zero Upload'}</span>
        <h1 style="font-family:var(--font-display);font-size:2.1rem;font-weight:900;margin-top:8px;margin-bottom:6px;">
          ${isAr ? 'مركز الأدوات الذكية وفحص الملفات' : 'ROM Tools, .z64 Converter & Driver Hub'}
        </h1>
        <p style="color:var(--muted);font-size:0.96rem;max-width:760px;">
          ${isAr ? 'جميع الأدوات تعمل محلياً بالكامل داخل متصفحك أو هاتفك بدون رفع أي ملفات: فحص بصمة ملفات ROM، تحويل صيغ N64 إلى .z64، مطابقة تعريفات Turnip، والنسخ الاحتياطي للمكتبة.' : 'All utilities run 100% locally on your device with zero uploads: verify retail ROM checksums, convert byte-swapped N64 ROMs to native .z64, match Mesa Turnip drivers to your Adreno GPU, and back up your library.'}
        </p>
      </div>

      <div class="tools-grid">
        <!-- TOOL 1: ROM HASH VERIFIER -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">🔍</span>
            <div>
              <h3>${isAr ? 'فاحص بصمة ملفات الألعاب (SHA-1 & CRC32)' : 'Retail ROM & ISO Hash Verifier'}</h3>
              <p>${isAr ? 'تحقق من تطابق ملف اللعبة الأصلي (.z64, .iso, .sfc, .mpq) مع النسخة المطلوبة.' : 'Verify .z64, .iso, .chd, .sfc, or .mpq dumps against known-good SHA-1 & CRC32 signatures.'}</p>
            </div>
          </div>
          <input type="file" id="tool-rom-input" style="display:none;" onchange="window.DroidRecompFeatures.verifyRomWithDatabase(this.files[0], null, 'tool-rom-output', ${isAr})">
          <div class="rom-drop-zone" onclick="document.getElementById('tool-rom-input').click()">
            <div style="font-weight:700;color:var(--cyan);margin-bottom:4px;">📂 ${isAr ? 'اختر ملف ROM أو ISO للفحص المحلي' : 'Select ROM / Disc Image to Verify Locally'}</div>
            <div style="font-size:0.78rem;color:var(--muted);">${isAr ? 'لا يغادر الملف جهازك أبداً' : 'Processed locally in WebCrypto RAM — never uploaded'}</div>
          </div>
          <div id="tool-rom-output" style="margin-top:12px;font-size:0.82rem;display:none;"></div>
        </section>

        <!-- TOOL 2: N64 BYTE-SWAPPER (.v64 / .n64 -> .z64) -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">🔄</span>
            <div>
              <h3>${isAr ? 'محول صيغ Nintendo 64 الفوري (.v64/.n64 ← .z64)' : 'N64 ROM Byte-Swapper (.v64 / .n64 → .z64)'}</h3>
              <p>${isAr ? 'تتطلب مشاريع إعادة بناء N64 صيغة Big-Endian (.z64). حوّل ملفاتك بضغطة واحدة.' : 'N64 static recompilations require native Big-Endian (.z64) ROMs. Convert .v64 or .n64 dumps in 1 click.'}</p>
            </div>
          </div>
          <input type="file" id="n64-swap-input" accept=".z64,.v64,.n64,.rom" style="display:none;" onchange="window.DroidRecompFeatures.convertN64RomToZ64(this.files[0], ${isAr})">
          <button type="button" class="btn btn-primary btn-full" onclick="document.getElementById('n64-swap-input').click()">
            ⚡ ${isAr ? 'اختر ملف N64 لتحويله وتنزيله بصيغة .z64' : 'Select .v64 / .n64 ROM & Download .z64'}
          </button>
          <div id="n64-swap-output" style="margin-top:12px;font-size:0.82rem;display:none;"></div>
        </section>

        <!-- TOOL 3: DEVICE PROFILE & SMART TURNIP GPU DRIVER MATCHER -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">⚡</span>
            <div>
              <h3>${isAr ? 'مطابق تعريفات Mesa Turnip وفحص التوافق' : 'Device GPU Profile & Turnip Driver Matcher'}</h3>
              <p>${isAr ? 'حدد معالج هاتفك أو جهازك المحمول للحصول على توصيات التوافق وتعريف Turnip الأنسب.' : 'Set your handheld/phone SoC to personalize compatibility badges and get the right Mesa Turnip driver.'}</p>
            </div>
          </div>
          <label style="display:block;font-size:0.78rem;color:var(--muted);margin-bottom:6px;">
            ${isAr ? 'المعالج المكتشف تلقائياً:' : 'Detected WebGL Renderer:'} <strong style="color:var(--frost);">${esc(activeProf.gpuRaw || detectedGpuString || 'Standard Browser GPU')}</strong>
          </label>
          <select class="filter-select" style="width:100%;margin-bottom:12px;" onchange="window.DroidRecompFeatures.setDeviceProfile(this.value)">
            ${DEVICE_PROFILES.map(p => `<option value="${p.id}" ${savedProfileId === p.id ? 'selected' : ''}>${esc(isAr ? p.nameAr : p.nameEn)}</option>`).join('')}
          </select>
          <div id="turnip-rec-box" class="turnip-rec-box">
            ${renderTurnipRecommendation(getActiveProfile(), isAr)}
          </div>
        </section>

        <!-- TOOL 4: SELECTIVE OBTAINIUM PACK & LIBRARY BACKUP -->
        <section class="tool-card">
          <div class="tool-card-head">
            <span class="tool-icon">📦</span>
            <div>
              <h3>${isAr ? 'مُنشئ حزم Obtainium والنسخ الاحتياطي للمكتبة' : 'Obtainium Pack Builder & Library Backup'}</h3>
              <p>${isAr ? 'صدّر ألعابك المحفوظة والمثبتة إلى Obtainium للتحديث التلقائي، أو احفظ نسخة احتياطية لمكتبتك.' : 'Export your bookmarked/installed ports to Obtainium for auto-updates, or back up & restore your library JSON.'}</p>
            </div>
          </div>
          <div style="display:flex;flex-direction:column;gap:10px;">
            <button type="button" class="btn btn-primary btn-full" onclick="window.DroidRecompFeatures.exportSelectiveObtainium('saved')">
              📥 ${isAr ? 'تصدير ألعابي المحفوظة والمثبتة إلى Obtainium' : 'Export My Saved & Installed Games to Obtainium'}
            </button>
            <button type="button" class="btn btn-secondary btn-full" onclick="window.DroidRecompFeatures.exportSelectiveObtainium('emulators')">
              🕹️ ${isAr ? 'تصدير جميع المحاكيات وتعريفات Turnip إلى Obtainium' : 'Export All GitHub Emulators & Turnip Drivers'}
            </button>
            <div style="display:flex;gap:10px;flex-wrap:wrap;">
              <button type="button" class="btn btn-secondary" style="flex:1;" onclick="window.DroidRecompFeatures.exportLibraryBackup()">
                💾 ${isAr ? 'تصدير نسخة احتياطية (.json)' : 'Backup Library (.json)'}
              </button>
              <input type="file" id="lib-restore-input" accept=".json" style="display:none;" onchange="window.DroidRecompFeatures.importLibraryBackup(this.files[0])">
              <button type="button" class="btn btn-secondary" style="flex:1;" onclick="document.getElementById('lib-restore-input').click()">
                📂 ${isAr ? 'استعادة نسخة احتياطية' : 'Restore Backup'}
              </button>
            </div>
          </div>
        </section>
      </div>
    `;
  }

  function renderTurnipRecommendation(prof, isAr) {
    if (prof.vendor !== 'adreno') {
      return `
        <div style="color:#f59e0b;font-weight:700;margin-bottom:4px;">ℹ️ ${isAr ? 'تعريفات Turnip مخصصة لمعالجات Qualcomm Adreno فقط' : 'Mesa Turnip is strictly for Qualcomm Adreno GPUs'}</div>
        <div style="font-size:0.8rem;color:var(--muted);">${isAr ? 'معالجات Mali و Xclipse تستخدم تعريف النظام المدمج مباشرة.' : 'Mali & Xclipse GPUs use system Vulkan drivers (or Winlator Vortek/Bionic wrappers).'}</div>
      `;
    }
    if (prof.adrenoGen >= 8) {
      return `
        <div style="color:#10b981;font-weight:700;margin-bottom:4px;">🔥 ${isAr ? 'موصى به لـ Adreno 8xx (8 Elite): Mesa 26.0 Automated CI' : 'Recommended for Adreno 8xx (8 Elite): Mesa 26.0 CI'}</div>
        <div style="font-size:0.8rem;color:var(--muted);margin-bottom:8px;">${isAr ? 'استخدم أحدث بناء من StevenMXZ / Banner لدعم معمارية A8xx.' : 'Use bleeding-edge Mesa 26.0 builds by StevenMXZ & Qualcomm v840+ drivers.'}</div>
        <a class="btn btn-secondary" style="padding:6px 12px;font-size:0.78rem;" href="https://github.com/StevenMXZ/Adreno-Tools-Drivers/releases" target="_blank" rel="noopener">Download Mesa 26.0 CI (.zip)</a>
      `;
    }
    return `
      <div style="color:#10b981;font-weight:700;margin-bottom:4px;">⚡ ${isAr ? 'موصى به لـ Adreno 6xx / 7xx: Kimchi & StevenMXZ Turnip' : 'Recommended for Adreno 6xx / 7xx: Kimchi R19+ / Mesa 26.0'}</div>
      <div style="font-size:0.8rem;color:var(--muted);margin-bottom:8px;">${isAr ? 'أفضل ثبات وأداء لبورتات Switch و Xbox 360 و NetherSX2 و Winlator.' : 'Gold-standard stability for Switch, Xbox 360 recomps, NetherSX2, Azahar & Winlator.'}</div>
      <div style="display:flex;gap:8px;flex-wrap:wrap;">
        <a class="btn btn-secondary" style="padding:6px 12px;font-size:0.78rem;" href="https://github.com/K11MCH1/AdrenoToolsDrivers/releases" target="_blank" rel="noopener">Kimchi Releases</a>
        <a class="btn btn-secondary" style="padding:6px 12px;font-size:0.78rem;" href="https://github.com/StevenMXZ/Adreno-Tools-Drivers/releases" target="_blank" rel="noopener">Mesa 26.0 CI</a>
      </div>
    `;
  }

  function exportSelectiveObtainium(mode) {
    const cat = (window.RECOMP_CATALOG && window.RECOMP_CATALOG.apps) || [];
    const emus = (window.DROIDRECOMP_EMULATORS && window.DROIDRECOMP_EMULATORS.emulators) || [];
    const saved = JSON.parse(localStorage.getItem('droidrecomp_saved') || '[]');
    const installed = JSON.parse(localStorage.getItem('droidrecomp_installed') || '[]');
    let apps = [];

    if (mode === 'emulators') {
      apps = emus
        .filter(e => e.repo_url && e.repo_url.includes('github.com/'))
        .map(e => ({
          id: (window.DROIDRECOMP_PACKAGES && window.DROIDRECOMP_PACKAGES.emulators[e.id]?.[0]) || `com.emu.${e.id}`,
          url: e.repo_url,
          author: e.developer || 'Developer',
          name: e.name,
          preferredApkIndex: 0
        }));
    } else {
      const unionIds = new Set([...saved, ...installed]);
      const chosen = cat.filter(g => unionIds.has(g.id) && g.repo_url && g.repo_url.includes('github.com/'));
      const sourceList = chosen.length > 0 ? chosen : cat.filter(g => g.repo_url && g.repo_url.includes('github.com/')).slice(0, 50);
      apps = sourceList.map(g => ({
        id: (window.DROIDRECOMP_PACKAGES && window.DROIDRECOMP_PACKAGES.games[g.id]?.[0]) || `com.recomp.${g.id.replace(/-/g, '.')}`,
        url: g.repo_url,
        author: g.author || 'Community',
        name: g.name,
        preferredApkIndex: 0
      }));
    }

    const blob = new Blob([JSON.stringify({ apps }, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = mode === 'emulators' ? 'DroidRecomp_Emulators_Obtainium.json' : 'DroidRecomp_MyLibrary_Obtainium.json';
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 4000);
  }

  function exportLibraryBackup() {
    const payload = {
      exportedAt: new Date().toISOString(),
      version: '3.0.0',
      savedGames: JSON.parse(localStorage.getItem('droidrecomp_saved') || '[]'),
      installedGames: JSON.parse(localStorage.getItem('droidrecomp_installed') || '[]'),
      customGames: JSON.parse(localStorage.getItem('droidrecomp_custom_games') || '[]'),
      hwProfile: localStorage.getItem('droidrecomp_hw_profile') || 'auto'
    };
    const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `DroidRecomp_Backup_${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 4000);
  }

  async function importLibraryBackup(file) {
    if (!file) return;
    try {
      const txt = await file.text();
      const data = JSON.parse(txt);
      if (Array.isArray(data.savedGames)) localStorage.setItem('droidrecomp_saved', JSON.stringify(data.savedGames));
      if (Array.isArray(data.installedGames)) localStorage.setItem('droidrecomp_installed', JSON.stringify(data.installedGames));
      if (Array.isArray(data.customGames)) localStorage.setItem('droidrecomp_custom_games', JSON.stringify(data.customGames));
      if (data.hwProfile) localStorage.setItem('droidrecomp_hw_profile', data.hwProfile);
      location.reload();
    } catch (e) {
      alert('Invalid backup JSON file: ' + e.message);
    }
  }

  function shareGameLink(gameId, gameName) {
    const url = `${location.origin}${location.pathname}#game/${gameId}`;
    if (navigator.share) {
      navigator.share({ title: `${gameName} — DroidRecomp`, url }).catch(() => {});
    } else if (navigator.clipboard) {
      navigator.clipboard.writeText(url).then(() => {
        if (window.DroidRecomp && window.DroidRecomp.toast) {
          window.DroidRecomp.toast('🔗 Direct game link copied to clipboard!');
        }
      });
    }
  }

  // 8. Full Gamepad / Controller Spatial Navigation Engine (Odin / Retroid / Xbox / DualSense)
  const NAV_ROUTES = ['discover', 'all', 'emulators', 'top', 'handheld', 'tools', 'how', 'library'];
  let gpIndex = 0;
  let lastGpStep = 0;
  let prevButtons = [];

  function getFocusableCards() {
    const modal = document.getElementById('game-modal');
    if (modal && modal.classList.contains('open')) {
      return Array.from(modal.querySelectorAll('a.btn, button.btn, button.modal-tab, button.modal-close')).filter(el => el.offsetParent !== null);
    }
    return Array.from(document.querySelectorAll('.game-card, .poster-card, .emu-card, .tool-card button, .tool-card a.btn')).filter(el => el.offsetParent !== null);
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
    if (!connected) {
      hud.hidden = true;
      return;
    }
    hud.hidden = false;
    const isAr = (localStorage.getItem('droidrecomp_lang') === 'ar');
    hud.innerHTML = `
      <span class="gp-chip">🎮 ${esc((gpId || 'Controller').split('(')[0].trim().slice(0, 22))}</span>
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

      const now = performance.now();
      const b = gp.buttons.map(btn => Boolean(btn && btn.pressed));
      const justPressed = (i) => b[i] && !prevButtons[i];

      const axX = gp.axes[0] || 0;
      const axY = gp.axes[1] || 0;
      const up = b[12] || axY < -0.55;
      const down = b[13] || axY > 0.55;
      const left = b[14] || axX < -0.55;
      const right = b[15] || axX > 0.55;

      if (now - lastGpStep > 175 && (up || down || left || right)) {
        const items = getFocusableCards();
        if (items.length) {
          const step = right ? 1 : (left ? -1 : (down ? 3 : -3));
          highlightGamepadTarget(items, gpIndex + step);
        }
        lastGpStep = now;
      }

      // A button (0): click focused element
      if (justPressed(0)) {
        const focused = document.querySelector('.gp-focused') || getFocusableCards()[0];
        if (focused) focused.click();
      }
      // B button (1): close modal or search
      if (justPressed(1) && window.DroidRecomp) {
        window.DroidRecomp.closeModal();
        const sm = document.getElementById('search-modal');
        if (sm && sm.classList.contains('open')) document.getElementById('search-close')?.click();
      }
      // Y button (3): open search
      if (justPressed(3)) {
        document.getElementById('search-open')?.click();
      }
      // L1 (4) / R1 (5): switch main navigation tabs
      if (justPressed(4) || justPressed(5)) {
        const curHash = location.hash.replace('#', '') || 'discover';
        const curIdx = Math.max(0, NAV_ROUTES.indexOf(curHash));
        const nextIdx = (curIdx + (justPressed(5) ? 1 : -1) + NAV_ROUTES.length) % NAV_ROUTES.length;
        location.hash = NAV_ROUTES[nextIdx];
      }

      prevButtons = b;
    }
    requestAnimationFrame(pollGamepad);
  }
  requestAnimationFrame(pollGamepad);

  // Public API exposed to app.js & HTML handlers
  window.DroidRecompFeatures = {
    DEVICE_PROFILES,
    getActiveProfile,
    setDeviceProfile: function (id) {
      localStorage.setItem('droidrecomp_hw_profile', id);
      const rec = document.getElementById('turnip-rec-box');
      if (rec) rec.innerHTML = renderTurnipRecommendation(getActiveProfile(), localStorage.getItem('droidrecomp_lang') === 'ar');
      if (window.DroidRecomp && location.hash === '#all') window.DroidRecomp.setOrigin(window.DroidRecomp.getActiveOrigin ? window.DroidRecomp.getActiveOrigin() : 'all');
    },
    computeCompatibility,
    mountChunkedGrid,
    loadLiveRelease,
    verifyRomWithDatabase,
    convertN64RomToZ64,
    convertLastN64ToZ64: function () {
      convertN64RomToZ64(lastN64RomFile, localStorage.getItem('droidrecomp_lang') === 'ar');
    },
    renderToolsHub,
    exportSelectiveObtainium,
    exportLibraryBackup,
    importLibraryBackup,
    shareGameLink
  };
})();
