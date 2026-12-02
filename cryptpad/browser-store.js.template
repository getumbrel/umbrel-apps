// SPDX-License-Identifier: AGPL-3.0-or-later
// Browser adapter for the SharedWorker, Worker and in-page stores in CryptPad's own bundle.
define(['/common/common-util.js', '/common/umbrel-store-settings.js'], function (Util, settings) {
    'use strict';

    function connectWorker(worker, shared, config) {
        return new Promise(function (resolve, reject) {
            const port = shared ? worker.port : worker;
            const ready = shared ? 'SW_READY' : 'WW_READY';
            const msgEv = Util.mkEvent();
            const pending = [];
            let attached = false;

            function close() {
                if (shared) {
                    port.postMessage('CLOSE');
                    port.close();
                } else {
                    worker.terminate();
                }
            }

            function failed() {
                clearTimeout(timer);
                port.onmessage = null;
                worker.onerror = null;
                close();
                reject(new Error('CryptPad worker did not start'));
            }
            const timer = setTimeout(failed, 15000);
            worker.onerror = failed;
            port.onmessage = function (event) {
                if (event.data === ready) {
                    clearTimeout(timer);
                    worker.onerror = null;
                    if (shared) window.addEventListener('pagehide', function (e) {
                        if (!e.persisted) close();
                    });
                    resolve({msgEv, postMsg});
                } else if (attached) {
                    msgEv.fire(event);
                } else {
                    // The bundle can send its initial RPC handshake before the caller attaches.
                    pending.push(event);
                }
            };
            function postMsg(message) {
                port.postMessage(message);
                if (!attached) {
                    attached = true;
                    pending.splice(0).forEach(event => msgEv.fire(event));
                }
            }
            try {
                port.postMessage(JSON.parse(JSON.stringify({type: 'INIT', cfg: config})));
            } catch {
                failed();
            }
        });
    }

    async function connectInPage(bundle, config) {
        const {store} = await new Promise((resolve, reject) => require([bundle], resolve, reject));
        const msgEv = Util.mkEvent();
        store.onMessage(data => {
            if (data !== 'STORE_READY') msgEv.fire({data, origin: ''});
        });
        store.init(config);
        return {msgEv, postMsg: data => setTimeout(() => store.query(data), 0)};
    }

    return async function ({noWorker, noSharedWorker, AppConfig, ApiConfig, Messages, Broadcast}) {
        const config = {AppConfig, ApiConfig, Messages, Broadcast};
        const bundle = localStorage.CryptPad_noMin === '1' ? '/common/worker.bundle.js?' : '/common/worker.bundle.min.js?';
        const url = bundle + (ApiConfig.requireConf?.urlArgs || '');
        if (!settings.useTabForDrive && !noWorker) {
            for (const shared of [true, false]) {
                const WorkerType = shared ? window.SharedWorker : window.Worker;
                if (!WorkerType || (shared && noSharedWorker)) continue;
                try {
                    return await connectWorker(new WorkerType(url), shared, config);
                } catch {
                    console.warn('CryptPad could not start the ' + (shared ? 'shared' : 'dedicated') + ' worker.');
                }
            }
        }
        return connectInPage(bundle, config);
    };
});
