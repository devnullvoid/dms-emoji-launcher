const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { test } = require('node:test');

const repo = path.join(__dirname, '..');

test('localized CLDR keywords load per language and extend search', () => {
    const fixture = fs.mkdtempSync(path.join(os.tmpdir(), 'dms-emoji-locale-'));
    try {
        for (const file of ['EmojiLauncher.qml', 'catalog.js', 'defaultData.js'])
            fs.copyFileSync(path.join(repo, file), path.join(fixture, file));
        fs.cpSync(path.join(repo, 'locales'), path.join(fixture, 'locales'), {recursive: true});
        fs.copyFileSync(path.join(__dirname, 'localized-shell.qml'), path.join(fixture, 'shell.qml'));
        fs.mkdirSync(path.join(fixture, 'Services'));
        fs.writeFileSync(path.join(fixture, 'Services/qmldir'), 'module qs.Services\nsingleton ToastService 1.0 ToastService.qml\n');
        fs.writeFileSync(path.join(fixture, 'Services/ToastService.qml'), 'pragma Singleton\nimport QtQuick\nQtObject { function showInfo(message) {} }\n');
        const result = spawnSync('qs', ['-p', path.join(fixture, 'shell.qml')], {
            encoding: 'utf8', timeout: 120000,
            env: {...process.env, QT_QPA_PLATFORM: 'offscreen', DMS_EMOJI_TEST_RESULT: path.join(fixture, 'result.txt')},
        });
        assert.ifError(result.error);
        assert.equal(result.status, 0, result.stdout + result.stderr);
        assert.equal(fs.readFileSync(path.join(fixture, 'result.txt'), 'utf8'), 'passed');
    } finally {
        fs.rmSync(fixture, {recursive: true});
    }
});

test('every locale file is valid and keyed by catalog characters', () => {
    const catalog = fs.readFileSync(path.join(repo, 'data/emojis.txt'), 'utf8') + fs.readFileSync(path.join(repo, 'data/math.txt'), 'utf8');
    const characters = new Set(catalog.split('\n').map(line => line.split(' ')[0]).filter(Boolean));
    const files = fs.readdirSync(path.join(repo, 'locales')).filter(name => name.endsWith('.json'));
    assert.ok(files.length >= 13);
    for (const file of files) {
        const data = JSON.parse(fs.readFileSync(path.join(repo, 'locales', file), 'utf8'));
        const keys = Object.keys(data);
        assert.ok(keys.length > 3000, file);
        for (const key of keys) {
            assert.ok(characters.has(key), file + ': ' + key);
            const [name, ...keywords] = data[key];
            assert.ok(typeof name === 'string' && name.length > 0, file + ': ' + key);
            assert.ok(keywords.every(k => typeof k === 'string' && k === k.toLowerCase()), file + ': ' + key);
        }
    }
});
