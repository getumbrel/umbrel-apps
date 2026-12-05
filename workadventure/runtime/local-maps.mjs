// v1.35.2 maps a WAM to the internal store, but fetches its adjacent TMJ from
// the public address. Keep local map reads inside the app's private network.
import { mapFetcher } from "/usr/src/libs/map-editor/src/MapFetcher.ts";

const publicStorage = new URL(process.env.PUBLIC_MAP_STORAGE_URL);
const prefix = publicStorage.pathname;
const fetchFile = mapFetcher.fetchFile.bind(mapFetcher);
mapFetcher.fetchFile = (url, allowLocal, persistLocal, internalUrl, stripPrefix) => {
    const target = new URL(url);
    if (!internalUrl && target.origin === publicStorage.origin && target.pathname.startsWith(prefix + "/")) {
        return fetchFile(url, allowLocal, persistLocal, process.env.INTERNAL_MAP_STORAGE_URL, prefix);
    }
    return fetchFile(url, allowLocal, persistLocal, internalUrl, stripPrefix);
};
