# SPIDER CHAT — implementation stage 1

## Current status
This repository currently contains a static UI prototype only. No cryptographic protection is implemented. Do not use it for private messages.

## Selected approach
Use the maintained Signal Protocol implementation from the official Signal libsignal project:
- Source: https://github.com/signalapp/libsignal
- Protocol specifications: https://signal.org/docs/

Before integrating, verify the current supported language bindings, package distribution, license, platform support and maintenance status. Do not copy protocol code into this repository or create a home-grown implementation.

## Stage 1 scope
- Choose supported client platforms and the official library binding.
- Generate a distinct cryptographic identity per device.
- Store private key material only in platform-protected local storage.
- Register public identity/pre-key material with a server; never upload private keys.
- Establish authenticated sessions and verify safety numbers / QR codes.
- Encrypt and decrypt one-to-one messages on endpoints.
- Server stores and forwards ciphertext only.
- Add tests for identity changes, replay, tampering, device revocation and session resets.

## Required server API (design only)
- POST /v1/devices — register public device identity and pre-key bundle.
- GET /v1/users/{id}/devices — fetch public device bundles.
- POST /v1/messages — accept opaque ciphertext envelope and routing metadata.
- GET /v1/messages — return pending ciphertext envelopes for the authenticated device.
- DELETE /v1/devices/{id} — revoke a device after authenticated owner request.

All endpoints require authenticated transport, authorization, rate limits and abuse controls. The server must not have access to plaintext or private identity/session keys.

## Key rules
- Never implement cryptographic primitives or a custom handshake.
- Never put private keys, access tokens, service-role keys or production secrets in Git.
- Do not log message contents, plaintext attachments, private keys or recovery secrets.
- Password reset must not silently decrypt old message history.
- Device linking must be an explicit authenticated ceremony and must be visible to the user.
- A compromised endpoint can expose messages; E2EE does not solve malware or unlocked-device risks.

## Release gate
Do not describe SPIDER CHAT as end-to-end encrypted until a real maintained protocol implementation is integrated on every supported client, server plaintext access is technically prevented, interoperability and security tests pass, and an independent review has been completed.
