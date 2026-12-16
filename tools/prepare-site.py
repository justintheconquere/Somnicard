"""Create a static download page from a verified APK, without JS or a build dependency.
Does not upload. Run only after device acceptance, with an honest validation summary.
"""
from pathlib import Path
import argparse
import datetime
import hashlib
import html
import json
import re
import shutil

ROOT = Path(__file__).resolve().parent.parent


def main():
    p = argparse.ArgumentParser()
    p.add_argument('apk', type=Path)
    p.add_argument('--validation', required=True)
    args = p.parse_args()
    apk = args.apk.resolve()
    receipt = json.loads(apk.with_suffix('.verified.json').read_text(encoding='utf-8'))
    assert receipt['sha256'] == hashlib.sha256(apk.read_bytes()).hexdigest()
    assert receipt['bytes'] == apk.stat().st_size and receipt['debuggable'] is False
    independent = receipt['package'] == 'com.somnicard.game'
    migration = ('The release and the earlier beta install side by side; the old version is not removed. Export a backup in the old version and import it in the release to migrate hands, favorites, notes, training, and lesson progress. Device settings must be set again.'
        if independent else 'This version can install over an earlier beta with the same signature and keeps local records. Exporting a backup before updating is still recommended; do not uninstall the old version.')
    meta = {**receipt, 'published': True, 'file': apk.name,
        'date': datetime.date.today().isoformat(), 'migration': migration, 'validation': args.validation}
    dest = ROOT / '.local/site-release'
    dest.mkdir(parents=True, exist_ok=True)
    shutil.copytree(ROOT / 'site/images', dest / 'images', dirs_exist_ok=True)
    shutil.copyfile(ROOT / 'site/style.css', dest / 'style.css')
    content = (ROOT / 'site/index.html').read_text(encoding='utf-8')
    content = content.replace('  <script src="app.js" defer></script>\n', '')
    def text(tag, identity, value):
        nonlocal content
        content, count = re.subn(f'(<{tag}\\b[^>]*\\bid="{identity}"[^>]*>).*?(</{tag}>)',
            lambda m: m[1] + html.escape(value) + m[2], content, count=1, flags=re.S)
        assert count == 1, identity
    text('p', 'release-label', f'Somnicard {meta["version"]} · {meta["bytes"] / 1048576:.1f} MB')
    text('p', 'release-state', '')
    text('li', 'migration', migration)
    text('p', 'release-details', f'Published {meta["date"]}. Installer {meta["bytes"]:,} bytes. Signing certificate SHA-256: {meta["certificateSha256"]}')
    text('p', 'sha', 'File SHA-256: ' + meta['sha256'])
    text('p', 'validation', args.validation)
    content = content.replace('id="apk" class="button primary" hidden download', f'id="apk" class="button primary" href="{apk.name}" download')
    content = content.replace('id="checksum" hidden', f'id="checksum" href="{apk.name}.sha256"')
    assert 'Release build is being prepared' not in content and '<script' not in content
    (dest / 'index.html').write_text(content, encoding='utf-8')
    (dest / 'release.json').write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding='utf-8')
    shutil.copyfile(apk, dest / apk.name)
    shutil.copyfile(apk.with_name(apk.name + '.sha256'), dest / (apk.name + '.sha256'))
    print('STATIC_SITE_PREPARED', dest)


if __name__ == '__main__': main()
