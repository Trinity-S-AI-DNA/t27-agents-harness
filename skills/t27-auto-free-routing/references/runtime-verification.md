# Runtime verification — surfacing AUTO FREE policy in DSH/ORCA

## Config layering (DSH profile)

- Edit `/Users/playra/.dsh/profiles/web/cordis.patch.yml` ONLY. Never edit
  `cordis.yml` (composition-managed root) or the profile-level `cordis.patch.yml`
  (orca-managed hooks) — additions there either do nothing or get refused at boot.
- Add new profiles as their own top-level `- id:` block (e.g. alongside
  `ui-settings-general`), never nested inside an existing block.
- Do NOT validate with `yaml.safe_load`: the patch file contains pre-existing
  `!!js` tags that only a JS-enabled loader accepts. Verify structurally instead —
  grep for the block id, print the line range, confirm the sibling blocks are
  untouched.
- The `@url` tool refuses private/internal addresses (`127.0.0.1`, RFC1918).
  Probe local endpoints with `curl` in the terminal instead.

## Runtime verification ladder

```text
1. config block present (grep + line-range print)
2. compiled JSON manifest valid (python3 -c json.load)
3. process reloaded / listener alive:  lsof -nP -iTCP:<port> -sTCP:LISTEN
4. real request through the route (curl, generous timeout)
5. response model id recorded -> write route-event evidence JSON
6. sha256 of evidence file stated next to the claim
```

A verdict is only as strong as the highest rung actually climbed.

## Port probe pitfalls

- `HTTP 000` from curl means the REQUEST failed, not that the port is dead.
  Before declaring a port dead, check the listener: `lsof -nP -iTCP:<port> -sTCP:LISTEN`.
  A timeout on a loaded proxy is queueing, not absence — retry with a longer
  `--max-time` and print `-w "code=%{http_code} time=%{time_total}s"`.
- To attribute a hang to a guard (e.g. paid-model request hangs), send the SAME
  payload with a known-good model as a control. Same hang for both = saturation;
  different behavior = the guard. Never call a hang a "rejection" without the control.

## T27 ladder (proxy on 127.0.0.1:3131)

- The LaunchAgent plist runs the compiled `ladder-native` binary — the `.mjs`
  source in the same directory is a SIBLING artifact, not necessarily what runs.
  Before citing source as proof, confirm which artifact the plist launches.
- Paid guard is structural: the binary contains no paid model ids at all (verify
  with `strings <binary> | grep -i paid` / model-id grep). The request `model`
  field is ignored — any model id is served by the active free rung.
- Rung walk is observable in the ladder log (`~/.t27os/ladder.log`, `rung=<id>
  status=<code> <ms>` lines): free rungs only; failed rungs log 401/402 and are
  skipped.
- Read the log tail with a time window filter (`t=<epoch>` lines) — the proxy
  serves other clients continuously, so unfiltered tails mix your probe with
  unrelated traffic.

## Evidence files

- One JSON per probe batch in the harness repo `evidence/` dir: run_id, probes
  with per-attempt results, verdict separating PROVEN / NOT_PROVEN, sha256 of
  prior evidence referenced.
- Never claim UI visibility from an agent session behind the auth wall (HTTP 401
  on the web port) — that check belongs to the owner in an authenticated session.
