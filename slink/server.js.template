// Keep ORIGIN for the PHP API's canonical share URLs, but clear it in this
// Node process: the adapter now reads ORIGIN directly. Use the trusted
// Umbrel proxy's protocol and the request's Host, with CSRF checks intact.
// Bypass the upstream launcher that forces the PHP origin onto requests.
delete process.env.ORIGIN;
await import('./index.js');
