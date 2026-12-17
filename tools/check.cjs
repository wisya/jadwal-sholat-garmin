// Host simulation only. Translate the arithmetic subset of these two Monkey C
// files rather than maintaining a second implementation of the solar equations.
const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const readline = require('node:readline');
const root = __dirname + '/../JadwalSholatGarmin/';
const read = name => fs.readFileSync(root + name, 'utf8');
const storage = new Map();
const context = vm.createContext({Storage: {
    getValue: key => storage.get(key) ?? null,
    setValue: (key, value) => storage.set(key, value)
}});
vm.runInContext('Array.prototype.size = function(){return this.length}; Number.prototype.toNumber = function(){return Math.trunc(this.valueOf())}', context);
function translate(name) {
    const source = read('source/' + name + '.mc');
    const methods = [...source.matchAll(/static function (\w+)\(/g)].map(m => m[1]);
    let code = source.replace(/^import .*;|^\(:glance\)/gm, '').replace(/(\d)d\b/g, '$1')
        .replace(/ as Toybox[.]Lang[.]Array[?]/g, '')
        .replace(/static function /g, 'static ');
    for (const fn of methods) {
        code = code.replace(new RegExp('(?<!static )(?<!\\.)\\b' + fn + '\\(', 'g'), name + '.' + fn + '(');
    }
    return vm.runInContext(code + '\n' + name, context);
}
const calc = translate('PrayerCalculator');
const schedule = translate('Schedule');
const places = new Map();
for (const [, data] of read('resources/strings/cities.xml').matchAll(/<string id="Cities\d+">([^<]+)</g)) {
    for (let p = 0; p < data.length;) {
        const val = (i, j) => Number(data.slice(p + i, p + j));
        const id = val(0,4);
        places.set(id, [(val(4,13)-200000000)/1e7, val(13,23)/1e7, val(23,29)/100, id, val(29,30)*3600]);
        p += 32 + val(30,32);
        assert.ok(p <= data.length);
    }
}
assert.equal(places.size, 522);
const dayOf = date => Date.parse(date + 'T00:00:00Z') / 86400000;
const jakarta = places.get(3191);
for (const date of ['2025-12-31', '2028-02-28', '2028-02-29']) {
    const day = dayOf(date);
    const times = schedule.times(jakarta, day);
    assert.equal(schedule.times(jakarta, day), times);
    assert.equal(schedule.next(jakarta, day, times[0])[0], 1);
    const dawn = calc.calculate(day + 1, jakarta, 0)[0];
    assert.deepEqual([...schedule.next(jakarta, day, 1439)], [0, dawn, 1+dawn]);
    assert.equal(schedule.minuteAt(day*86400 + 86399), 1439);
    assert.equal(schedule.dayAt(day*86400 + 86400), day+1);
}
const base = calc.calculate(20000, jakarta, 0);
storage.set('calcMethod', 3); // Legacy setting and cached international schedule
storage.set('evenDay', [20000, 3, 0, ...jakarta, []]);
assert.deepEqual(schedule.times(jakarta, 20000), base);
for (let offset = -5; offset <= 5; offset++) {
    storage.set('manualOffset', offset);
    const shifted = schedule.times(jakarta, 20000);
    assert.deepEqual(shifted, base.map(t => t + offset));
}
console.log('Passed: 522 city IDs, rollover, leap days, settings, offsets and cache');
async function compare(file) {
    const input = readline.createInterface({input: fs.createReadStream(file)});
    let count = 0, errors = 0;
    for await (const line of input) {
        if (line.startsWith('id,')) continue;
        const cols = line.split(',');
        const place = places.get(Number(cols[0]));
        const result = calc.calculate(dayOf(cols.at(-9)), place, 0);
        const indexes = [-7,-6,-4,-3,-2,-1];
        indexes.forEach((idx, i) => {
            const t = cols.at(idx);
            const minutes = Number(t.slice(0,2))*60 + Number(t.slice(3));
            if (result[i] !== minutes && ++errors < 5) console.log(line, i, result[i]);
            count++;
        });
    }
    console.log({count,errors});
    assert.ok(count > 0);
    assert.equal(errors, 0);
}
if (process.argv[2]) compare(process.argv[2]);
