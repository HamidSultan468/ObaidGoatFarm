# Backup & Restore (Phase 10) and Backup Destinations (Feature 2)

**Status:** the encrypted backup, verify and restore (Phase 10) are built and verified live. Backup destinations (Feature 2, 2026-12-10) are built; see section 7 for exactly what ran against real services and what did not.

## 1. The backup file (unchanged)

- Code: `backend/src/modules/backup/`. Every record the workspace owns plus its documents, as gzip'd JSON, encrypted with AES-256-GCM using a key derived (HKDF) from `ENCRYPTION_KEY`. Password hashes, MFA secrets, sessions and notifications are never included.
- Extension `.tsmbak`, magic `TSMB`. **Nothing about the format changed in Feature 2.** A destination only ever receives the already-encrypted file, so a cloud provider, a NAS or a USB stick never sees readable data.
- Manual and automatic backups. Automatic: daily at 02:00, keeping the newest N (default 7, owner-adjustable). Manual backups are kept until deleted.
- Verification before restore (and on demand): tamper check, checksum, format version, all references, every journal entry balances.
- Restore always creates a **new** workspace with new ids, in one transaction; the original workspace is never touched. Allowed for the owner of the source workspace only.
- A backup can only be restored on a server with the same `ENCRYPTION_KEY`. Keep the key safe and backed up separately.

## 2. Two layers of storage

1. **Primary copy (always on).** `BackupBlobStore` (renamed from `BackupStorageProvider` to free the name) with `LocalDiskBackupProvider` under `STORAGE_DIR/backups`. This is the copy the server restores from and serves downloads from. Injection token `BACKUP_STORAGE_PROVIDER`.
2. **Destinations (optional, any number).** Extra encrypted copies in another place. Per workspace, each with its own settings, status and an on/off switch ("Pause copies"). After every backup (manual or scheduled) the server uploads the file to every active destination. A failed destination never fails the backup: the failure is recorded and shown ("Copied to 2 of 3 places").

On the device the same idea exists for the phone or PC itself: copy the latest backup to a chosen folder (SD card, USB OTG, a Windows folder) or hand it to the system "save to" picker.

## 3. The pluggable provider interface

Same shape on the server (`backend/src/modules/backup/destinations/provider.types.ts`) and in the app (`app/lib/core/backup/storage/backup_storage_provider.dart`):

| Method | Purpose |
|---|---|
| `validateConfig` | field-by-field check before anything is saved or sent |
| `testConnection` | real probe: write, read back, delete a tiny file; returns the account label |
| `uploadBackup` | put the `.tsmbak`; returns a reference (path / id / key) |
| `listBackups` | only files that look like backups, newest first |
| `downloadBackup` | the bytes, for restore |
| `restoreBackup` | download, then verify checksum and structure; a file that fails is refused |
| `deleteBackup` | remove one copy |

`BackupProviderRegistry` holds the providers; a new provider is one class plus one line in `createDefaultRegistry`. Provider descriptors (id, label, kind, field list with `secret` flags, `available` + reason) drive the app's form, so a new field needs no app change.

## 4. Supported destinations

| Id | What | Sign-in | Notes |
|---|---|---|---|
| `GOOGLE_DRIVE` | Google Drive | OAuth (PKCE) | scope `drive.file` only (the app sees only files it made); folder "CHAWLI SMART FARMS Backups"; resumable upload |
| `DROPBOX` | Dropbox | OAuth (PKCE, offline) | single upload up to 100 MB, session upload in 32 MB chunks above; folder `/CHAWLI SMART FARMS Backups` |
| `ONEDRIVE` | Microsoft OneDrive | OAuth (Microsoft Graph) | `Files.ReadWrite.AppFolder`; simple upload up to 4 MB, upload session above; personal or work accounts (tenant setting) |
| `S3` | Amazon S3, Cloudflare R2, any S3-compatible | access key + secret | AWS SigV4 (checked against the published AWS test vector); path-style for a custom endpoint |
| `WEBDAV` | NAS or server over WebDAV (Nextcloud, Synology, ...) | user + password | MKCOL / PUT / PROPFIND / GET / DELETE |
| `FTP` | FTP and FTPS | user + password | built-in client (no dependency); passive mode; the data connection always goes to the host the owner typed |
| `SFTP` | SFTP | user + password or key | needs the optional `ssh2` package (not installed by default); host key pinned on first use |
| `SMB` | Windows network share (`\\server\share`) | the server's own Windows session | only on a Windows server; host must be in `BACKUP_SMB_HOSTS` |
| `LOCAL_FOLDER` | a folder on the server (external disk, USB, mapped drive) | none | must be inside `BACKUP_LOCAL_ROOTS`; write/read/delete verified |

A type whose server-side credentials are not configured is shown in the list but disabled, with the reason ("The server administrator has not set up this sign-in yet").

## 5. Security (summary; full list in SECURITY.md)

- Destination settings, passwords, keys and OAuth tokens are stored as one AES-256-GCM blob (`configEncrypted`). The API returns only non-secret settings and the **names** of secrets that are set. Internal keys (`accessToken`, `refreshToken`, `expiresAt`, `folderId`, `hostKeyFingerprint`) can never be set from the outside.
- OAuth: authorization code with PKCE (S256). The `state` is an encrypted, 10-minute token carrying workspace, user, destination and the PKCE verifier (no server session needed). The callback page is plain HTML with `Content-Security-Policy: default-src 'none'` and `no-store`. A revoked or expired refresh token becomes "Sign in again", never a raw error.
- SSRF guard (`NetworkPolicy`): loopback, link-local (including the 169.254 cloud-metadata address), unspecified and multicast addresses are always refused. Private LAN addresses (needed for a NAS) are refused unless `BACKUP_ALLOW_PRIVATE_HOSTS=true`. Custom endpoints never follow redirects.
- Path rules: only bare file names reach a provider; S3 prefix and Dropbox folder are checked; local folders must be inside `BACKUP_LOCAL_ROOTS`; SMB hosts inside `BACKUP_SMB_HOSTS`.
- Roles: OWNER and ADMIN may list, test, browse and upload. **Only the OWNER** may add, change, pause or disconnect a destination, start a sign-in, or restore.
- Errors are mapped, never raw: bad settings 400, sign-in problem 409, missing file 404, destination down 502, anything else 503 "The backup destination could not be reached".

## 6. Manual steps the owner must do (cannot be done from code)

Set these in `backend/.env` (names are listed in `.env.example`; never commit values).

1. `BACKUP_OAUTH_REDIRECT_BASE` = the public https address of this server. The redirect URI to register at each provider below is `<BACKUP_OAUTH_REDIRECT_BASE>/backup-oauth/callback`.
2. **Google Drive:** Google Cloud Console, new project, enable "Google Drive API", configure the OAuth consent screen, create an OAuth client of type "Web application", add the redirect URI, scope `drive.file`. Put the values in `GOOGLE_OAUTH_CLIENT_ID` and `GOOGLE_OAUTH_CLIENT_SECRET`. Until the consent screen is verified, only listed test users can sign in.
3. **Dropbox:** Dropbox App Console, new app with "App folder" access, permissions `files.content.write`, `files.content.read`, `account_info.read`, add the redirect URI. Values: `DROPBOX_APP_KEY`, `DROPBOX_APP_SECRET`.
4. **OneDrive:** Azure Portal, App registrations, new registration (web), add the redirect URI, create a client secret, permissions `Files.ReadWrite.AppFolder` and `offline_access`. Values: `MICROSOFT_OAUTH_CLIENT_ID`, `MICROSOFT_OAUTH_CLIENT_SECRET`, optionally `MICROSOFT_OAUTH_TENANT` (default `common`).
5. **S3 / R2 / WebDAV / FTP:** nothing in `.env`; the owner types the endpoint and keys in the app. Create a key that can only touch one bucket.
6. **SFTP:** run `npm install ssh2` in `backend/`, then rebuild. Until then SFTP reports "not installed" cleanly.
7. **NAS or other private addresses:** set `BACKUP_ALLOW_PRIVATE_HOSTS=true`. **Local folders:** set `BACKUP_LOCAL_ROOTS` to the allowed parent folders. **Windows shares:** set `BACKUP_SMB_HOSTS`.
8. The Android and iOS apps need no extra setup: sign-in opens the system browser and the **server** finishes it. The older note in DECISIONS.md D082 that an Android OAuth client with the app's SHA-1 is needed does not apply to this design (it uses a web client on the server).

## 7. What was and was not verified

- **Verified by automated tests:** every provider against mocked HTTP (Google, Dropbox, OneDrive, S3, WebDAV); FTP against an in-process FTP server; SFTP against a fake `ssh2`; the local folder against the real disk; AWS SigV4 against AWS's published vector; SSRF rules; OAuth state tamper and expiry; the destination service (roles, secret redaction, token refresh persistence, per-destination failure isolation); the Flutter provider layer and the settings section (states, roles, Urdu, 360 dp).
- **Verified live against the running server (33 checks, `backend/scripts/e2e/backup-destinations.e2e.mjs`):** the API contract and roles, a real copy to and restore from a server folder, a tampered copy rejected, the SSRF refusal, no secret ever in a response, clean 4xx for sign-in and SFTP-missing cases.
- **Not verified (needs the owner's accounts or hardware):** a real Google Drive, Dropbox or OneDrive sign-in and upload; a real S3 or R2 bucket; a real WebDAV or NAS; FTPS (TLS) against a real server; SFTP (package not installed here); SMB; USB OTG / SD card on a physical phone.

## 8. Operational notes

- On-server backups protect against mistakes and bad data, not against losing the server. A destination is how a copy leaves the machine.
- Deleting a backup in the app also deletes its copies at the destinations (best effort: a copy that cannot be removed is written to the server log and left in place; the app does not show it, so check the destination by hand if it matters).
- Restoring from a destination downloads the file through the server, verifies it, and creates a new workspace exactly like a restore from a stored backup.
