---
name: self-hosted-s3-media
description: "Use when provisioning S3-compatible media storage on a VPS."
version: 1.0.0
author: Hermes Agent
license: MIT
metadata:
  hermes:
    tags: [s3, minio, rustfs, storage, devops]
    related_skills: [good-time-agency-site-ops]
---

# Self-hosted S3-compatible media storage

## When to Use

An app backend needs an S3-compatible upload bucket on a VPS you control, and no hosted S3-compatible endpoint is reachable or configured. Covers: choosing the server, systemd install, public media host, bucket policy, backend wiring, and end-to-end verification.

Stand up S3-compatible object storage for an app backend on a VPS it controls, and wire the app + public media host to it.

## Decision point

- If a hosted S3-compatible endpoint is already reachable, wire to it instead — self-hosting is the fallback.
- Do NOT plan around MinIO community builds: `dl.min.io` returns 410 Gone for every community release, and Docker Hub denies `minio/minio` pulls. Spend zero turns retrying — go straight to RustFS, the actively maintained drop-in replacement (same S3 API, same `uploads/` key layout, MinIO-compatible health endpoints).

## Procedure

1. **Prepare storage + credentials.** Pick a data dir (check `df` first — VPS disks fill silently). Generate credentials with `openssl rand -hex 24`, write them to root-only files next to the data dir (`chmod 600`). Never print, echo, or commit credential values.
2. **Install RustFS.** Download the release zip from GitHub (`rustfs-linux-x86_64-gnu-vX.Y.Z.zip`), unzip, `install -m 755` the binary, verify `--version`.
3. **Create the systemd unit** with `EnvironmentFile=` holding `RUSTFS_ACCESS_KEY`, `RUSTFS_SECRET_KEY`, `RUSTFS_ADDRESS`, `RUSTFS_CONSOLE_ADDRESS`, `RUSTFS_VOLUMES`:
   ```
   ExecStart=/usr/local/bin/rustfs server --address ${RUSTFS_ADDRESS} ${RUSTFS_VOLUMES}
   ```
   Volumes are POSITIONAL — there is no `--volumes` flag (see pitfalls). Restart the unit and confirm `systemctl is-active` plus a health probe.
4. **Bind the API to 127.0.0.1 only.** Never expose the storage port directly; add a reverse-proxy host on its own subdomain with auto-TLS (Caddy: back up the shared Caddyfile first, append only your own block, `caddy validate --config ... --adapter caddyfile` BEFORE reload, then reload). Hostname-from-IP services (e.g. sslip.io) need no DNS registration.
5. **Create the bucket and public-read policy** with boto3 against the local endpoint (boto3 is present on most VPS images; `aws` CLI usually is not): `create_bucket`, then a policy allowing `s3:GetObject` to `*` on `arn:aws:s3:::bucket/*`. Public GET is what media URLs in HTML need.
6. **Wire the app**: set its env (bucket, endpoint `http://localhost:9000`, `S3_PUBLIC_URL=https://<media-host>`, access/secret keys) by scripting the edit against the unit's env file — parse, replace, never echo. Restart the app service.
7. **Verify end to end before reporting**: health on both `http://127.0.0.1:9000/.../health/live` and the public host; `put_object` a throwaway key, anonymous `GET` it over the public host (expect 200 + correct content-type), then delete it.
8. **Backfill existing rows**: upload the real assets into the same key prefix the app uses (`uploads/`), converting to webp with `cwebp -q 80 -short` if that matches the app's upload pipeline, then update the DB URLs and re-check each public URL plus a page render.

## Pitfalls

- **RustFS CLI syntax**: `rustfs server --address <addr> <volumes>...`. Passing `--volumes` fails with `unexpected argument '--volumes' found` and the unit crash-loops; read the FATAL line from `journalctl -u` before guessing again.
- **sed prefix-replacement leaves the old flag behind**: replacing only the start of an `ExecStart=` line keeps stale arguments — rewrite the whole line, then `systemctl daemon-reload`.
- **Anonymous 403 on media URLs** = missing bucket policy, in that order check: object key, then policy. The app's URL builder just concatenates `{public_url}/{bucket}/{key}`.
- **Fresh TLS host lags the Caddy reload by seconds** — retry a bounded loop (~6×10s) before calling the host broken.
- **Credential hygiene**: scripts that need the keys read the env/store files and parse them in-process; surfacing a credentials file's contents into chat or logs is a leak.
- The app's own upload code path (auth-gated HTTP handler) can only be fully exercised by a human clicking upload in the admin UI — verify the storage tier yourself and state that last-mile gap plainly rather than claiming a live admin upload you didn't perform.
