# SPIDER CHAT — Web edition plan

## Decision
For a browser-first release, use the official Matrix JavaScript SDK with its Rust/WebAssembly crypto implementation. This is a practical browser-supported E2EE path. It is **not the Signal Protocol**; it uses Matrix's Olm/Megolm cryptographic protocols. If product requirements strictly require Signal Protocol, stop before implementation and budget for a separately maintained, independently audited browser/WASM integration. Do not use the deprecated signalapp/libsignal-protocol-javascript package.

Official references:
- matrix-js-sdk E2EE docs: https://matrix-org.github.io/matrix-js-sdk/
- Matrix Rust crypto WASM: https://github.com/matrix-org/matrix-sdk-crypto-wasm
- matrix-js-sdk source: https://github.com/matrix-org/matrix-js-sdk
- Signal libsignal support notes: https://github.com/signalapp/libsignal

## Proposed web architecture
- Browser UI: SPIDER CHAT web client.
- Client crypto: matrix-js-sdk + Rust crypto WASM, initialized with initRustCrypto().
- Crypto persistence: browser IndexedDB; one active MatrixClient instance per crypto store.
- Homeserver: self-hosted Matrix homeserver under SPIDER GLOBAL control.
- Network: HTTPS/WSS only.
- Server stores encrypted room events for encrypted rooms; it must not receive message plaintext or client private keys.
- Identity verification: device verification and cross-signing; show clear unverified-device warnings.
- Push: generic notifications without message body.
- Attachments: use the SDK's encrypted media flow; never upload plaintext attachments.
- Backups: only encrypted key backup controlled by the user; recovery secrets are never sent as plaintext.

## Build stages
1. Deploy a test Matrix homeserver and configure TLS, domain, registration policy, rate limits and backups.
2. Build a proper frontend project with pinned dependencies and a reproducible build.
3. Implement account login and device registration.
4. Initialize Rust crypto WASM and IndexedDB on the browser client.
5. Implement encrypted direct rooms and device verification.
6. Add encrypted attachments and multi-device support.
7. Add privacy-preserving push and metadata minimization.
8. Security testing and independent audit before public release.

## Browser security requirements
- Serve only over HTTPS; enable a strict Content Security Policy and other security headers.
- Do not put server admin secrets in frontend code.
- Never implement custom cryptographic primitives or hand-roll the Matrix/Signal protocol.
- Do not log message bodies, access tokens, recovery keys or cryptographic material.
- Protect against XSS: a successful XSS attack can steal plaintext from an unlocked browser session. Use strict CSP, safe DOM APIs, dependency pinning and security review.
- Explain that E2EE cannot protect a compromised endpoint, screenshots, recipient exports, or all traffic metadata.

## Current product status
The public GitHub Pages page is still a local UI mockup. It has no real accounts, homeserver connection, E2EE, encrypted file transfer, or secure calling. Do not use it for confidential messages. The web architecture described here is a plan, not a claim that encryption is already active.
