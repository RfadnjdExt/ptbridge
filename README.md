# ptbridge

Local MCP server that turns a running Cisco Packet Tracer 9.0.1 session into tools: build topology, set addressing, cable devices, drive CLIs, read state, manage notes and files.

## Crates

| crate | role |
|---|---|
| `ptmp` | session wire codec |
| `ptmcp` | the MCP server, 69 tools over stdio JSON-RPC |

## Build

```
cargo build --release
cargo clippy --release
```

The server binary is `target/release/ptmcp.exe`. Release profile: `lto = true`, `codegen-units = 1`, `panic = "abort"`.

## Run

1. From the repository root, run `.\start-server.ps1` or double-click
   `start-server.cmd`. It opens Packet Tracer bare (no `.pkt` needed) without
   taking focus, waits for the IPC listener on port 39000, then starts the
   server. To run the binary directly instead, start Packet Tracer yourself.
2. Register the server as a local MCP entry pointing at `target/release/ptmcp.exe`.
3. Restart the client so the tool list reloads.

## Tools (69)

Topology: `list_types`, `get_version`, `list_devices`, `get_device`, `add_device`, `remove_device`, `rename_device`, `move_device`, `arrange_devices`, `clear_workspace`

Ports and addressing: `list_ports`, `port_config`, `set_port_ip`, `set_port_power`

Modules: `add_module`, `list_modules`, `remove_module`

Cabling: `list_links`, `get_link_count`, `auto_connect`, `create_link`, `delete_link`

CLI: `enter_command`, `cli_type`, `cli_output`, `cli_prompt`, `skip_boot`, `wait_for_prompt`, `pc_command`

Bulk configuration: `prepare_console`, `send_config`, `save_config`, `get_running_config`, `probe_serial_role`

Waiting: `wait_until`

Discovery and diagnostics: `find_tools`, `dialog_status`, `choose_dialog`, `dismiss_dialog`, `env_info`, `instances`, `select_instance`, `list_error_codes`, `batch`

Notes and files: `paint_area`, `add_note`, `list_notes`, `change_note`, `remove_note`, `file_status`, `file_save`, `file_save_as`, `file_open`

### Typical build order

1. `list_types` to check the DeviceType enum and verified model strings.
2. `env_info` once if you need to know where Documents is (no more guessing `C:\Users\Public\Documents`).
3. `add_device` for the router, switches, hosts. `exact: true` (default) moves, reads back, and re-requests with the drift cancelled until the point lands, so `x_actual`/`y_actual` equal the request and `exact` says whether PT's grid allowed it.
4. `arrange_devices` once the devices exist to lay them out as a grid/row/column at exact spacing - the answer to PT's coordinate snap.
5. `create_link` when you need exact ports, `auto_connect` when you do not. Both report `live` honestly; a serial link reports `dce_side`/`dte_side` and gets `clock rate` on the DCE side automatically.
6. `set_port_ip` per port with the default `bring_up: true` - it addresses the port *and* brings it up (`no shutdown` on routers/switches, power on host NICs), then samples `link_up`/`protocol_up` until they settle. A fresh router's initial configuration dialog is answered automatically. No separate `set_port_power` trip.
7. `prepare_console` on every fresh router/switch: answers the initial configuration dialog, skips boot, enables, sets `terminal length 0`. Not mandatory before every command - the console tools reset residue themselves.
8. `send_config` for the whole configuration block in one call - `configure terminal` through `end` as lines, in fast mode (default) one wait for the block instead of one per line.
9. `wait_until` for anything that settles over time: `port_up`, `link_live`, `prompt`, `output`, `ping`, `quiet`, `device_count`, `link_count`. `stable_polls > 1` is what makes STP/RIP convergence a fact instead of a snapshot.
10. `save_config` (or `send_config` with `save: true`) to write startup-config, `get_running_config` to read it back structured. `confirmed` is a read-back comparison, not a marker guess.
11. `list_links`, `port_config`, `pc_command` to verify.
12. `file_save_as` to save - a bare filename lands in Documents.

## Behavior notes

- **A modal PT dialog blocks everything.** While a sheet like "Overwrite File?" is open, PT does not service its IPC listener and tools die with socket errors (`os error 10060`) that read like a network fault. Those errors are reclassified to `[blocked_by_dialog]` with the dialog title. The loop is `dialog_status` → `choose_dialog`:
  - `dialog_status` lists PT's windows, says which one is holding the app, and returns `choices` / `choices_source` - the buttons it could enumerate, else standard Win32 control ids, else a table keyed on the title ("Overwrite File?" → `no, yes, cancel`), else an assumed `yes/no/cancel`.
  - `choose_dialog` takes the answer you mean: `yes`, `no`, `cancel`, `ok`, `retry`, `ignore`, `save` (= yes), `discard` (= no). It resolves that to `WM_COMMAND` with the standard control id (`IDYES 6`, `IDNO 7`, `IDCANCEL 2`, `IDOK 1`, `IDRETRY 4`, `IDIGNORE 5`), then the Alt-mnemonic (`Alt+Y`/`Alt+N`/`Alt+C`), then a child-button `BM_CLICK`; each attempt is verified by re-checking the blocker, and the reply names the mechanism that actually closed the sheet. A sheet that survives all three is an error carrying the tried list - never a silent success.
  - `dismiss_dialog` stays as the raw keystroke path (`click` with a label, `enter`, `escape`, `close`) for when the answer is not in the table. Qt exposes no child button HWNDs, so on a Qt sheet the mnemonic/ENTER path is what works.
- **Console completion is prompt-based, not silence-based.** `enter_command`/`cli_type` wait for the prompt to come back as the last non-syslog line and stay there for two consecutive polls. Progress is measured on buffer *content*, not length: a capped console buffer keeps its length while the text inside shifts.
- **The IOS pager is handled, in the buffer tail.** `--More--` lives in the raw buffer, not on the prompt line (that line is filtered for log noise, so the old check could never fire and a long `show` stalled until timeout). `tail_has_pager` inspects the last non-empty buffer line and presses space up to 400 times. Because PT's buffer is capped, the command result is also read from a `tail` snapshot (last 200 lines) rather than only from the delta, so a header that scrolled off the cap (the `DCE V.35` line in `show controllers`) is still found.
- **Syslog is recognised by shape, not by `%`.** A line only counts as a log line when it matches `%FACILITY-SEVERITY-MNEMONIC:`. That keeps `%LINK-5-CHANGED` / `%OSPF-5-ADJCHG` out of the way (they land *after* the prompt and used to stall the detector), while `% Invalid input detected at '^' marker.` stays in `output_clean` and flips the call to failure.
- **`ok` is evidence, not optimism.** `enter_command` / `send_config` per-line `ok` requires all three: the prompt came back inside `wait_ms`, the console echoed the command, and no IOS error marker was seen. `errors[]` names the offending lines (`% Invalid input`, `% Incomplete command`, `Unknown command`, `% Ambiguous`, `% Destination unreachable`, `% denied`), `status`/`status_text` classify it (`ok`, `ambiguous`, `invalid`, `incomplete`, `unreachable`, `denied`). `pending_input` appears when the command never reached a prompt at all.
- **Console residue is cleared automatically.** A timed-out command can leave half-typed input or a pending question behind; the next command then lands inside it and IOS answers "Unknown command" - which is why a retyped `write memory` used to succeed by hand. `console_recover` (ENTER flush → `end` if in a sub-mode → `skipBoot` if the console is closed) now runs inside `save_config`, `send_config` (`auto_recover: true`, default) and `set_port_ip`'s bring-up, so `prepare_console` is not something you have to guess at.
- **`save_config` proves the write.** It resets the console, runs `write memory`, answers a `Destination filename [startup-config]?` prompt if one appears, then reads `show startup-config` back and compares every interface/ip/route/`network` line against `show running-config`. `confirmed: true` means the key lines are actually in NVRAM; `confirmed: false` is retried once after another reset. There is no "maybe saved": `attempts`, `attempt_log` (per attempt: `marker_seen`, `write_timed_out`, `startup_lines`, `key_lines_matched`/`key_lines_total`, `verified`, raw `output`), and `startup_config_missing` say exactly what happened.
- **`send_config` has two speeds and neither lies.** `mode: "fast"` (default) types the whole block back-to-back, waits **once** for the prompt, then attributes every IOS error to the command that produced it - IOS echoes each command before answering, so the error belongs to the nearest preceding echo (`attributed_by: "nearest preceding echo"`). A 40-line config costs one wait instead of 40. `mode: "safe"` waits on every line for maximum evidence. Each line keeps its own `ok`/`echoed`/`status`/`errors`/`output`, `elapsed_ms`/`timed_out`/`syslog` describe the block, `on_error: "continue"` keeps going, `save: true` writes memory at the end when nothing failed, and a stalled block triggers a console reset (`auto_recover`). The block must be echoed back before the prompt counts as the end of the run - otherwise an old prompt line (buffer still catching up after a long command) ends the wait with an empty delta and every line reads "not echoed". A line that was never echoed is reported `ok: false` - no echo, no evidence. Fast mode also drives the pager, so a `show` with `--More--` inside the block does not stall it. One bad command can still stall the block (IOS DNS resolution on an unknown word): that surfaces as `timed_out: true` with the failing line marked, and `mode: "safe"` localises it. **A dirty console is diagnosed, not guessed at:** fast mode reports `console_before`/`console_after` and a `console_checks` object (`nothing_reached_the_console`, `console_steps`, `buffer_tail`, `retried`, `pages`). If not one line was echoed - the only case where nothing can have been applied - the console is reset and the block is re-sent once (`retried: true`); a partial block is never resend silently.
- **`wait_until` waits for a state, not a duration.** Conditions: `prompt` (device + optional pattern), `output` (device + `pattern`/`patterns`, all must appear), `port_up`, `link_live` (one or two device/port pairs), `ping` (device + `target`), `quiet` (no console output for `stable_ms`), `device_count` / `link_count` (+ `count`). `stable_polls: 2` requires the condition to hold twice in a row - that is what turns "STP converged" or "RIP route appeared" into a fact instead of a mid-flight sample. Returns `matched`, `polls`, `elapsed_ms`, `timed_out`, and the last `evidence` observed. A typo in `condition` is rejected as `[invalid_arg]` before any PT session is opened.
- **`get_running_config` returns data.** It recovers the console, runs `enable` when the prompt is `>` (at user exec `show running-config` answers `% Invalid input detected at '^' marker.` - that reply used to be parsed as an almost-empty config), tries `terminal length 0`, reads from the buffer tail after the command's own echo (so a rejected `terminal length 0` is never parsed as configuration), strips the echo line and the trailing prompt, and returns `sections` (header + body), `interfaces`, `status` and `prompt`. When `status` is not `ok` the reply says the console was not at a usable prompt instead of returning junk.
- **Tool names are bare snake_case** (`add_device`), but the host's namespace is not your problem. MCP clients expose tools as `mcp__<server>__<tool>` and rename the server between restarts (`mcp__ptbridge-9b41f261__file_status` → `mcp__ptbridge__file_status`). Resolution matches the **tail** of whatever arrives, guarded by a separator and longest-first, so `mcp__x__file_status`, `ptbridge__file_status`, `ptbridge-9b41f261:file_status` and `/mcp__srv__file_status` all land on `file_status` and `create_link` is never mistaken for a shorter name it ends with. The name index is built from the tool schema itself. Every alias in `find_tools` resolves the same way. When the input was not already bare, the reply carries `_meta.name_requested` / `name_resolved` / `name_resolution` (`prefixed`, `alias`), so a rewritten prefix is visible instead of looking like a refusal. `batch` resolves each `ops[].tool` the same way.
- **Discovery does not depend on the client's search, and does not need a second call.** `find_tools` scores every tool against name, description and a keyword table (English and Indonesian: "tambah perangkat", "simpan konfigurasi", "tunggu sampai konvergen", "tata letak"), and each match carries `params` - a compact signature built from that tool's own `inputSchema` (`device*:string` = required, `bring_up:boolean=true` = optional with default, `mode:string|2` = enum of 2). Deferred tool loading only exposes schemas after a load, so `params` answers "which arguments" in the same reply as "which tool". `also_related` adds the tools normally used with the matches (`send_config` brings `prepare_console`, `save_config`, `enter_command`, `get_running_config`, `wait_until`), so nothing needs a second search. No query returns the complete index (69 tools, every parameter); `limit` caps the matches, `detail: "full"` attaches the raw `inputSchema`. Natural guesses also resolve server-side: `create_device`, `write_memory`, `copy_run_start`, `set_ip`, `wait_for_condition`, `search_tools`, `layout`, `tata_letak` map onto the real tools instead of returning "unknown tool".
- **`set_port_ip` brings the port up and says whether it worked.** `bring_up: true` is the default: routers/switches get `no shutdown` through the CLI, host NICs get powered on (the same call as `set_port_power`). `ok: true` requires both halves to be real - `no shutdown` accepted (echoed, no IOS error) **and** `link_up` - so a fresh router that swallowed the command can no longer report success while the interface stays in shutdown. `bring_up.console_steps` records the recovery path (`initial configuration dialog: answered no`, `enable`, `configure terminal`, `interface ...`, `no shutdown`). `link_up`/`protocol_up` are sampled until they settle (`settle_ms`, default 2000) and reported with `settled_ms`; `protocol_up` is deliberately not part of `ok` because the line protocol also depends on the far end and on a serial clock - when it is down the `hint` names the actual cause (missing cable, far end not configured, missing clock rate) instead of pretending. `bring_up: false` restores address-only behaviour.
- **A fresh router's configuration dialog is answered for you.** Typed commands are swallowed at `Would you like to enter the initial configuration dialog? [yes/no]`, which is why a `no shutdown` could vanish without any error line. `console_recover` now answers `no`, presses RETURN on `Press RETURN to get started!`, then flushes and leaves sub-modes; it runs inside `send_config`, `save_config`, `set_port_ip`'s bring-up, `probe_serial_role` and `create_link`'s serial probe. The question is detected from the **tail line only** - the console buffer is cumulative, so an old `[yes/no]` higher up the transcript must not trigger it again.
- **`auto_connect` vs `create_link`**: `auto_connect` picks the first suitable free ports and brings the link up; `create_link` pins the exact ports you name. Neither can bring an interface up that IOS has in `shutdown` - `create_link` reports `port_up` per side and says so instead of blaming `connect_type`.
- **Serial links get the clock on the right side, and the report says which side that is, and how it knows.** `create_link` defaults to cable type 8106 when either port is a serial one, asks IOS (`show controllers <port>`) on both ends, and returns `serial.dce_side` / `serial.dte_side` / `serial.role_source` / `serial.roles[].evidence`. `clock rate <bps>` (`auto_clock: true`, default `clock_rate: 64000`) is applied on the DCE side only, so the DTE never answers `% clock rate applies only to DCE interfaces`. Three things keep that honest:
  - **The cable-attach race.** PT finishes wiring the second end a beat after `createLink` returns; until then `show controllers` prints `No serial cable attached` and no role. That is why one end used to read `unknown` on a working link: a cable-less answer is now retried (up to 3 attempts, `poll_ms` apart) before it is believed.
  - **The clock-rate fallback.** If `show controllers` still reports no role, only the DCE accepts `clock rate` - so the probe answers it: accepted = DCE (the clock is then already set, `clock_rate.set_by` says so), refused as DCE-only = DTE. `role_source` says `show controllers` or `show controllers + clock rate probe`.
  - **The console is left visible.** `serial.consoles_after` reports each probed console's prompt, `at_prompt`, `privileged`, `translating` and `asking_a_question`, so a console left somewhere odd is reported by the call that typed into it instead of surfacing two calls later.
  When neither source identifies a DCE the reply carries a note instead of a guess.
- **`probe_serial_role` answers from the real controller output, and falls back to the clock.** The role is matched as a word, so `DCE V.35, clock rate 128000` at the start of a line and `(DCE)` both read; the old `" DCE"` substring test returned `unknown` on a perfectly readable interface. `evidence` is the verbatim line, `clock_rate_required` follows the role, `recovery` lists the console steps taken first, and the scan starts after the last echo of the command, so a stale answer for another port cannot be attributed to this one. When the controller output is inconclusive it probes `clock rate <bps>` instead (`probe_clock: true` default, `clock_rate` default 64000) and reports `role_source`, `clock_probe` evidence and `clock_rate_accepted`; `probe_clock: false` keeps it read-only. `cable_attached` comes from the output itself, and a port with no cable gets `cable_note` saying the role cannot be read from hardware until the link exists. `console_after` reports where the console was left.
- **A link that was just cabled is not a dead link - but a shut port is.** `create_link` polls both ends until they are up on two consecutive samples or `settle_ms` (default 5000) elapses, and reports `settled`, `samples`, `waited_ms`, `live_after_ms`. Waiting cannot raise an interface IOS holds in `shutdown`, so when **both** ends read administratively down for two samples the poll stops early: `settle_skipped: true`, `settle_skipped_because`/`why_not_live` name the two ports and the fix, typically after ~600 ms instead of burning the whole window. `list_links` does the same for links that read down on the first pass (`settle_ms`, default 2000): non-live links are re-read until they come up or the window closes, and the reply says `rechecked` and `settle_waited_ms`. `live: false` is therefore a settled fact, not a snapshot taken mid-flight.
- **Coordinates can be pinned.** PT snaps the logical workspace to its grid (requesting `x: 500, y: 150` used to store `477, 135`). `add_device`/`move_device` now run a corrective loop (`exact: true`, default): move, read back, re-request with the drift cancelled, up to `max_attempts`, tolerance 0.5 units. The reply carries `x_actual`/`y_actual`, `exact`, `attempts[]` (per attempt: request, actual, drift) and a `coord_note` that says plainly whether the point exists on PT's grid. `arrange_devices` uses the same loop to lay out a grid/row/column with exact `spacing_x`/`spacing_y` from an `origin`, and reports `exact_count` plus the per-device attempt log.
- **`file_save_as` resolves paths.** Absolute, relative (against Documents), `~/...`, or `%USERPROFILE%/...` all work; `.pkt` is appended when there is no extension; the reply reports the resolved path and `exists`.
- **Colored zones are a background PNG, not canvas items.** `paint_area` draws rectangles into a PNG and installs it with `setLogicalBackgroundPath`, so the zones sit behind every device and are never selectable or in the way. Coordinates are logical-workspace units with the origin at the canvas top-left - the same units `add_device`/`add_note` take; at 100% zoom 100 units is 100 px. `opacity` (default 0.25) blends the fill toward white and the 2 px border stays full color. `replace: true` (default) paints a fresh set, `replace: false` appends to the zones recorded for the currently open `.pkt` (`previous_areas` in the reply says how many were carried over), `clear: true` removes the background. The PNG must stay under `%LOCALAPPDATA%\ptbridge\areas` for PT to reload it after a save - the last 64 are kept, so older labs keep their zones. `setLogicalBackgroundPath` is global, so a custom background image set outside the bridge is replaced/cleared too. Labels are not drawn into the PNG - use `add_note`.
- **`dirty` is bridge-tracked; the canvas is not.** The flag only knows about MCP calls. A GUI save is inferred from a `.pkt` mtime newer than the last bridge save (`dirty_source`, `disk_mtime_newer`); unsaved GUI edits are invisible - treat `dirty: false` as "no MCP call since the last save". What the GUI *did* to the canvas is read live instead: `file_status` returns `devices` (sorted names), `link_count` and a `fingerprint` (FNV-1a over names + link count, so a rename changes it), compares them against the last observation, and reports `workspace_changed`, `previous`, `added`, `removed`, `link_delta` and a `change_note`. The last observation is persisted in `%LOCALAPPDATA%\ptbridge\workspace.json`, so a topology that vanished between sessions still shows up: an empty canvas with a previous topology gets `workspace_empty: true` plus a `warning` and the previous fingerprint, instead of looking like a normal empty workspace.
- **`prepare_console` reports readiness, not effort.** `ready` is computed from the console as it is *after* the steps: `at_prompt && !asking_a_question && !translating && (!enable || privileged)`. The reply carries `prompt`, `prompt_api`, `prompt_before`, `at_prompt`, `privileged`, `enable_ran`, `terminal_length_ok`, `skip_boot`, `steps` and `recovery_clean`; `ready: false` comes with a `hint` naming what is still wrong (`Router>` after `enable` was requested, a pending dialog question, or a console still resolving a mistyped word). Nothing types while the console is resolving: `wait_console_quiet` holds `console_exec` and `console_recover` until `Translating "..."...domain server` is over, which is how a `no` aimed at a dialog used to end up inside a DNS lookup and swallow every following config line.
- `getPortCount` reports stale numbers after `add_module`. `list_ports` enumerates ports until the first miss instead of trusting the count, so always use it for port names.
- A fresh device boots into the initial configuration dialog and swallows typed commands. `skip_boot` wakes the console and skips boot; `prepare_console` does that plus answering `no`, `enable`, and `terminal length 0`; the console tools named above answer the dialog themselves, so `prepare_console` is a convenience, not a prerequisite.
- `terminal length 0` is per console session and some images reject it in user exec (`% Invalid input`). Nothing relies on it for correctness: the pager is handled by the space-press loop, and `get_running_config` sets it opportunistically.
- On a fresh 2811, `NM-2E2W` fits slot 1 only, slot 0 rejects it. `list_modules` shows installed state per slot, `remove_module` frees a slot and returns the port list so you can see the ports disappear.
- Port names are per model, not per device type: `Router-PT` (PT1000) has `FastEthernet0/0` + `Serial2/0`, a 1941 has `GigabitEthernet0/0` + `Serial0/0/0`. A wrong name comes back as `[not_found] target object not found (bad device/port name?): Port` - run `list_ports` rather than guessing.
- Adding a router spawns a Power Distribution Device companion that `remove_device` takes with the device (tracked pairs only).
- `wait_for_prompt` matches a plain substring against the current last line of console output, for example `#`, `Router0(config)#`, `[yes/no]`. On timeout it returns `matched` false plus the last lines instead of failing. For anything involving device state rather than console text, use `wait_until`.

## Tests

`cargo test -p ptmcp` covers the console contract, not just the happy path:

- `syslog_is_recognised_by_its_facility_shape`
- `ios_errors_are_not_mistaken_for_syslog`
- `invalid_input_flips_status_and_stays_in_the_clean_output` - the `ok: true` regression
- `unknown_command_is_reported_as_invalid`
- `clean_output_is_ok`
- `prompt_detection_ignores_trailing_syslog`
- `startup_config_must_cover_the_running_config` - partial writes fail, complete writes pass
- `fast_mode_attributes_errors_to_the_command_that_caused_them` - the bad line owns the `% Invalid input`, the good lines own none
- `fast_mode_reports_a_command_that_never_reached_the_console` - no echo, no `ok`
- `echo_matching_does_not_confuse_a_suffix_with_a_command` - `end` inside `bend` is not an echo
- `initial_configuration_dialog_is_detected_from_the_tail_only` - cumulative buffer, tail question only
- `pager_marker_is_detected_from_the_tail` - `--More--` on the last buffer line, not behind the prompt
- `serial_role_is_read_from_the_real_controllers_output` - verbatim PT lines: `DCE V.35, clock rate 128000` → DCE, `DTE V.35 ...` → DTE, nothing → `unknown`
- `find_tools_exposes_parameters_without_a_second_call` - required/default markers in `params`, sibling group for `send_config`
- `a_tool_name_resolves_through_whatever_prefix_the_host_invented` - every advertised name resolves through `mcp__srv-1234__`, plus the alias and separator forms, longest-first
- `a_translating_console_is_not_a_ready_console` - `Translating "no"...domain server` above the prompt is still a dirty console
- `the_topology_digest_notices_a_rename` - same devices/links hash equal, a rename or a link differing does not
- plus the three dialog tests (`semantic_answers_map_to_standard_control_ids`, `titles_imply_their_buttons`, `mnemonics_match_their_buttons`).

## Layout

```
ptbridge/
  Cargo.toml          workspace
  Cargo.lock
  ptmp/src/lib.rs
  ptmcp/src/main.rs
  README.md
```
