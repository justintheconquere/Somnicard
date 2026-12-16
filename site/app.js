'use strict';
// Metadata is generated only after APK signature, archive and hash validation.
(async () => {
  const status = document.querySelector('#release-state');
  try {
    const response = await fetch('release.json', {cache: 'no-store'});
    if (!response.ok) throw new Error('metadata unavailable');
    const r = await response.json();
    if (r.published !== true || !/^somnicard-[\d.]+(?:-release)?\.apk$/.test(r.file) || !/^[a-f0-9]{64}$/.test(r.sha256) || !Number.isSafeInteger(r.bytes) || r.bytes <= 0) throw new Error('release not verified');
    const link = document.querySelector('#apk');
    link.href = r.file; link.hidden = false;
    document.querySelector('#release-label').textContent = `Somnicard ${r.version} · ${(r.bytes / 1048576).toFixed(1)} MB`;
    document.querySelector('#release-details').textContent = `Published ${r.date}. Installer ${r.bytes.toLocaleString()} bytes. Signing certificate SHA-256: ${r.certificateSha256}`;
    document.querySelector('#sha').textContent = `File SHA-256: ${r.sha256}`;
    const checksum = document.querySelector('#checksum'); checksum.href = `${r.file}.sha256`; checksum.hidden = false;
    document.querySelector('#migration').textContent = r.migration;
    document.querySelector('#validation').textContent = r.validation;
    status.textContent = '';
  } catch (_) {
    document.querySelector('#release-label').textContent = 'Release build is being prepared';
    status.textContent = 'Downloads are not open yet, or version info cannot be read right now. Refresh this page later.';
  }
})();
