const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');

const storage = process.env.STORAGE_DIRECTORY || '/maps';
const origin = new URL(process.env.WA_PUBLIC_URL).origin;
const office = path.join(storage, 'office');
const marker = path.join(storage, '.workadventure-starter-origin');
const maps = ['office.wam', 'conference.wam'];
const collections = ['/collections/FurnitureCollection.json', '/collections/OfficeCollection.json'];

function atomicWrite(file, text) {
    const temp = file + '.tmp-' + process.pid;
    fs.writeFileSync(temp, text);
    fs.renameSync(temp, file);
}

// WorkAdventure's editor uses each collection URL as an absolute base for images.
// Only update references to the original built-in collections after a hostname change.
function updateCollections(directory, previousOrigin) {
    for (const mapName of maps) {
        const file = path.join(directory, mapName);
        if (!fs.existsSync(file)) continue;
        const wam = JSON.parse(fs.readFileSync(file, 'utf8'));
        let changed = false;
        for (const collection of wam.entityCollections || []) {
            const suffix = collections.find(route => collection.url === previousOrigin + route);
            if (suffix) {
                collection.url = origin + suffix;
                changed = true;
            }
        }
        if (changed) atomicWrite(file, JSON.stringify(wam, null, 2) + '\n');
    }
}

if (fs.existsSync(marker)) {
    const previousOrigin = fs.readFileSync(marker, 'utf8').trim();
    if (previousOrigin !== origin) {
        updateCollections(office, previousOrigin);
        atomicWrite(marker, origin + '\n');
    }
} else {
    if (!fs.existsSync(office)) {
        const staging = fs.mkdtempSync(path.join(storage, '.starter-'));
        try {
            execFileSync('tar', ['-xzf', path.join(__dirname, 'starter-maps.tar.gz'), '-C', staging]);
            updateCollections(staging, '');
            fs.chmodSync(staging, 0o755);
            fs.renameSync(staging, office);
        } finally {
            fs.rmSync(staging, { recursive: true, force: true });
        }
    }
    atomicWrite(marker, origin + '\n');
}

const entitiesFolder = path.join(storage, 'assets', 'entities');
const emptyCollection = { version: '1.0', collection: [], collectionName: 'custom entities', tags: [] };
fs.mkdirSync(entitiesFolder, { recursive: true });
try {
    fs.writeFileSync(path.join(entitiesFolder, 'entities.json'), JSON.stringify(emptyCollection), { flag: 'wx' });
} catch (error) {
    if (error.code !== 'EEXIST') throw error;
}
