# SPIDER CHAT — Security architecture

## Security goal
Build a privacy-first messenger. Do not claim "maximum", "unbreakable", or end-to-end encryption until the implementation has been independently reviewed and tested.

## Required design

1. **End-to-end encryption (E2EE)**
   - Use a maintained, audited implementation of the Signal Protocol for one-to-one messaging.
   - Use a maintained group-messaging protocol/library for group chats; do not invent a protocol.
   - Private identity and session keys are generated and stored on user devices.
   - The server relays ciphertext and never receives message plaintext or private keys.

2. **Key management**
   - Verify device identity and safety numbers / QR codes.
   - Support multiple devices with explicit device linking and revocation.
   - Encrypt local key material using OS-provided secure storage where available.
   - Provide recovery only through a clearly explained, user-controlled encrypted recovery method. No hidden server-side master key.

3. **Files and calls**
   - Encrypt attachments on the sender's device before upload; share decryption keys only inside E2EE messages.
   - Use an audited E2EE calling stack. Do not assume transport encryption alone is end-to-end encryption.

4. **Metadata minimization**
   - Store as little as possible: avoid address books, message content, contact graphs and unnecessary logs.
   - Explain that IP addresses, delivery timing, push notifications and network information can still reveal metadata.
   - Use generic push notifications that do not include message content.

5. **Account and server security**
   - TLS for all network traffic, strict authorization, rate limits, abuse protections and secure session handling.
   - Keep authentication separate from message encryption. Account password reset must not silently grant access to old E2EE messages.
   - Keep secrets out of frontend code and Git.
   - Backups must be encrypted client-side or excluded from plaintext message storage.

6. **Verification and operations**
   - Threat model before implementation.
   - Independent cryptographic and application security review before public launch.
   - Dependency scanning, reproducible builds where practical, vulnerability reporting and incident response plan.
   - Publish clear limitations and a security whitepaper.

## Non-negotiable limitations
- The current SPIDER CHAT page is a UI prototype. It does not provide real accounts, network messaging, E2EE, secure key storage, or secure calls.
- Do not use it for confidential conversations.
- E2EE does not protect a compromised or unlocked endpoint, screenshots, recipient copies, or all traffic metadata.
- Never write custom cryptography or advertise "unhackable".

## Implementation sequence
1. Select and review a maintained Signal Protocol implementation suitable for the target platforms.
2. Build device identity and local key storage.
3. Implement one-to-one encrypted messaging and safety-number verification.
4. Add encrypted attachments.
5. Add group messaging and E2EE calls using reviewed libraries.
6. Minimize metadata and commission independent security audits.
