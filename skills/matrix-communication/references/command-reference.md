<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: Lufox Digital GmbH -->

# Command Reference

Every script in this skill, with the flags that are not obvious from `--help`.
`SKILL.md` carries only the handful used in almost every session; this is the
full surface.

`ROOM` is a short name (`test`), a room ID (`!abc:server`), an alias
(`#room:server`) or a `https://matrix.to/#/…` link copied from Element
everywhere below. A room without a name — a direct chat, usually — goes by
the name Element shows for it: the other person's display name, or their
user ID (`@jane:server`). A short name, also `#name` without the server, is
looked up among the joined rooms `matrix-e2ee-cli rooms --json` lists (from
the CLI's store, or from the watch daemon while it runs), in the order the
E2EE scripts of version 4 used: alias without server, then a single exact display name (one
exact name wins even when other names contain it), then a single partial
match. `matrix-react.py` and `matrix-redact.py` now follow that order too;
in version 4 they refused an exact name that another room's name contained.
So do `matrix-send.py`, `matrix-read.py`, `matrix-edit.py`,
`matrix-invite.py` and `matrix-power-level.py`: in version 5.0.0 they refused
an exact name of a room without alias when another room's name contained it
(`test` beside `test-archive`), and took the first of several rooms with the
same alias name, which is now refused. `matrix-rooms.py --lookup` keeps the
rule of version 5.0.0 (matrix-e2ee-cli's `rooms --lookup`), and it may return a
single partial match: pass the name itself to a command that writes, which
looks it up with the stricter rule.
A listing that fails, or a room whose members the CLI could not read, stops
the command. Only this lookup of the scripts that take a ROOM stops there:
`matrix-rooms.py --lookup` and `--search` print the warning and still
answer, so their result is no proof that the listing was complete. Without a
matrix-e2ee-cli session a short name stops the command too (run
`matrix-e2ee-setup.py`); on a machine with a matrix-nio device the takeover
runs first and creates the session. Send, edit, react, redact, invite and `power-level --set`
accept only an exact alias or exact name: anyone who
can name a room you are in could otherwise steer a partial match. A name
that matches several rooms, or none, stops the command before anything is
sent. A room ID or full alias goes to matrix-e2ee-cli unchanged, without the
lookup.

**Prepend `set +H &&` whenever an argument contains `!`** — bash history
expansion mangles it otherwise, and the corruption is silent.

## Send

```bash
set +H && PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-send-e2ee.py ROOM "message"
set +H && PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-send-e2ee.py ROOM "text" --mention '@user:server'
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-send-e2ee.py ROOM "message" --no-prefix   # bot commands (!hookshot …) need it when bot_prefix is set; see hookshot-integration.md for encrypted rooms
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-send-e2ee.py ROOM "is deploying" --emote
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-send-e2ee.py ROOM "📦 Release: …" --notice
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-send-e2ee.py ROOM "reply" --thread '$rootEventId'
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-send-e2ee.py ROOM "reply" --reply '$eventId'
set +H && PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-send-e2ee.py --to '@user:server' "message"
```

- `--to @user:server` replaces `ROOM` and sends to the existing direct chat
  with that person. Where `ROOM` finds a direct chat by the name it is shown
  under, `--to` reads the account data `m.direct`, which marks it as direct
  even when it has a name or the person is in other rooms with you. That list
  keeps rooms after a leave, so a room counts only when you are joined and
  the other person is joined or invited. No usable room, or more than one, is
  an error that names the rooms — `--to` never creates a room, and with
  several it does not guess: pass the room ID.

- `--mention` is what notifies. A plain `@name` in the text notifies nobody —
  only `m.mentions` does. `--mention-room` for `@room`.
- `--notice` sends `m.notice`, which other bots do not auto-reply to. Use it for
  unattended automation; mutually exclusive with `--emote`.
- `--plaintext` (also on `matrix-send.py`) sends this one message unencrypted,
  also in an encrypted room; the homeserver and everyone who joins later can
  read it. Only for a bot that cannot decrypt, such as a hookshot bridge
  without encryption (`hookshot-integration.md`). Mutually exclusive with
  `--trust-unverified-devices`.
- `--formatted-body-file FILE` sends your own HTML, for example a collapsible
  `<details>` block, which the Markdown input escapes. The HTML in `FILE` goes
  out unchanged as `formatted_body`, encrypted like every message. `message` is
  then the plain text for notifications and clients without HTML, and is not
  read as Markdown, so write it as a complete short version. `bot_prefix` goes
  before both. `--mention` still notifies but puts no pill into the HTML; write
  `<a href="https://matrix.to/#/@user:server">user</a>` into `FILE` for one. Not
  with `--emote` or `--plaintext`. It needs matrix-e2ee-cli 0.4.2: a
  `matrix-watchd.py` started from an older version refuses the message and asks
  for a daemon restart.
- In an encrypted room the message key goes to verified devices only. If the
  room has unverified devices, the send is refused and lists them. Verify them,
  or pass `--trust-unverified-devices` to share this one message's key with
  them anyway; the flag is not remembered and marks no device verified. The
  same flag exists on `matrix-edit-e2ee.py`. Reactions are sent unencrypted,
  so `matrix-react.py` shares no room key and accepts the flag without effect.
- Every script except `matrix-doctor.py` runs a matrix-e2ee-cli command with
  the skill's E2EE device; none reads a token from the config.

## Read, download, edit, delete, react

```bash
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-read-e2ee.py ROOM --limit 10
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-read-e2ee.py ROOM --limit 20 --json
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-download-e2ee.py ROOM '$eventId' --output ./downloads   # never replaces an existing file
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-edit-e2ee.py ROOM '$eventId' "new text"
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-redact.py ROOM '$eventId' --reason "reason"
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-react.py ROOM '$eventId' "✅"
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-react.py ROOM '$eventId' "▶️" "🤖"   # several in one call, in order
# status swap: set ✅, remove this account's own ▶️/🩹/❌ on that event (looked up, no id needed)
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-react.py ROOM '$eventId' "✅" --replace "▶️" "🩹" "❌"
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-react.py ROOM '$eventId' "▶️" --remove
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-react.py ROOM '$eventId' --list   # own reactions, changes nothing
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-react.py ROOM '$eventId' --list --all-senders [--json]   # every member's reactions
```

`--list --all-senders` prints one line per live reaction of any member:
sender, key and reaction event id, separated by tabs; the count of
annotations this device cannot decrypt goes to stderr as a note. With
`--json` it prints
`{"reactions": [{"sender": "@bob:example.org", "key": "▶️", "event_id": "$r1"}], "undecryptable": 0}`;
the last field, N, counts
the annotations this device cannot decrypt; they may be reactions too, so with
N above 0 any reaction can be missing from the list, empty or not. It needs
matrix-e2ee-cli 0.4.1: a `matrix-watchd.py` started from an older version
ignores the flag, and the command then stops and asks for a daemon restart
instead of listing only your own reactions.

`--limit` counts events of the room, reactions and joins included, so fewer
messages than `N` come back in a complete read too. The read ends at `N` events
or at the start of the history. When it ends earlier, for example after 30
seconds or because a request after the first one failed, it shows the events it
has and prints `warning: read only X of N events, and the history may go on` with
the reason on stderr. The exit status is 0 in this case too, so check stderr.
The missing events are the older ones; run the command again to try for them. If
the first request fails or has no answer after 30 seconds, the read ends with
`error: cannot fetch messages: …` and shows no events.

This needs matrix-e2ee-cli 0.4.3. With a `matrix-watchd.py` started from 0.4.2, a
failed later request ends the read with the same error; with one from an older
version, a read ends at the server's limit (1000 events on Synapse) without a
warning. If a daemon was already running before the upgrade to 0.4.3, restart it
once: `matrix-watchd.py --stop`, then `--start`. `--status` shows no version;
compare its `uptime` with the time of the upgrade.

`--json` output carries `format` and `formatted_body` next to `body` when the
event has them. `body` is only the plain-text fallback and can differ from what
Element shows: a hookshot webhook message without a `text` key has
`Received webhook data:` plus the raw JSON in `body` and the rendered HTML in
`formatted_body` (see `hookshot-integration.md`). Judge how a message renders
from `formatted_body`, never from `body` alone.

`--json` output includes the media URL and info for `m.image` / `m.file` /
`m.video` / `m.audio` events; `matrix-download-e2ee.py` decrypts and saves by
event ID. It refuses to replace an existing file of the same name (pass
`--filename` or another `--output`; `--overwrite` is not supported any more).

## Live awareness

```bash
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-watchd.py --start | --status | --stop
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-watch.py ROOM [--cursor NAME] [--once]
```

The daemon (`matrix-e2ee-cli watch-daemon`) owns the store for its whole run;
the E2EE send, edit, react and redact of the CLI route through it.
`matrix-watch.py` takes a room ID, or the alias or name as written in
`watch_rooms`.

## Rooms and membership

```bash
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-rooms.py
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-rooms.py --search ops
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-rooms.py --lookup "Jane Doe"   # room ID of the direct chat, to read; never feed it to a write
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-resolve.py "#room:server"
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-create-room.py "Room Name" --alias localpart --invite '@user:server'
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-invite.py ROOM '@user:server'
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-power-level.py ROOM --show
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-power-level.py ROOM --set '@user:server' 50
```

They run matrix-e2ee-cli's `rooms`, `resolve`, `create-room`, `invite` and
`power-level` with the same flags and output. Run `--show` before `--set` on
any room you did not create — see `api-reference.md` for what the levels
mean.

## E2EE

```bash
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-e2ee-setup.py --status
(PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && export MATRIX_PASSWORD="pass" && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-e2ee-setup.py)
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-e2ee-verify.py --request DEVICE --timeout 180
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-e2ee-verify.py --listen --timeout 180   # own devices only
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-e2ee-verify.py --list
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-e2ee-cli.py verify --listen --hand-over   # no terminal: see e2ee-guide.md
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-fetch-keys.py ROOM --sync-time 60
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-key-backup.py --import-keys   # prompts; or MATRIX_RECOVERY_KEY / MATRIX_RECOVERY_PASSPHRASE
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-e2ee-cli.py COMMAND [ARGS]   # any other matrix-e2ee-cli command
```

The E2EE scripts run [matrix-e2ee-cli](https://github.com/lufox-digital/matrix-e2ee-cli),
downloaded on first use and checked against the SHA-256 pinned in
`scripts/_lib/cli_release.json` (`MATRIX_E2EE_CLI=/path` uses your own binary).
The first E2EE command on a machine with a matrix-nio store of version 4 or
older takes that device over once (`e2ee-guide.md`, "Moving from matrix-nio").

- Pass the password through `MATRIX_PASSWORD`, never as an argument — special
  characters do not survive the shell.
- `--listen` lets Element initiate; prefer it over `--request` when several
  sessions exist. Use Element Desktop or Android — Element X has an incompatible
  verification flow.
- `--import-keys` is what restores the keys; without it (or `--status`) the
  script refuses.
- `matrix-e2ee-verify.py` needs `--request`, `--listen` or `--list`, and a
  terminal for the first two; an agent uses `verify --hand-over` (e2ee-guide.md).
- `matrix-e2ee-setup.py` keeps an existing session and shows its state;
  `--force` replaces a dead or foreign device with a new one. On a machine
  still on matrix-nio the takeover runs first, so `--force` then replaces the
  device just taken over.
- `matrix-e2ee-setup.py --logout` is refused: `matrix-e2ee-cli.py logout` also
  ends the device on the server.

## Health check

```bash
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-doctor.py --install
PY=$(env -u VIRTUAL_ENV -u CONDA_PREFIX uv python find --system --directory "${CLAUDE_SKILL_DIR}" ">=3.11") && env -u VIRTUAL_ENV -u CONDA_PREFIX uv run --python "$PY" ${CLAUDE_SKILL_DIR}/scripts/matrix-doctor.py --offline
```

`matrix-doctor.py` runs under `uv run` like the other scripts and declares no
dependency. Its `e2ee_cli` row checks the pinned matrix-e2ee-cli binary (or
`MATRIX_E2EE_CLI`); `--install` downloads it. `--offline` skips the homeserver
calls and the download, and the token and E2EE rows then read `not verified`
rather than OK. `e2ee_setup` is required: a missing or rejected session
fails the doctor (exit 1, also with `--json`), because every script needs it;
`--offline` or a pending takeover leaves it unchecked, which fails nothing.

## Script selection

| Operation | E2EE (preferred) | Older options, same command |
|-----------|-----------------|-----------------------------|
| Send | `matrix-send-e2ee.py` | `matrix-send.py` |
| Read | `matrix-read-e2ee.py` | `matrix-read.py` |
| Edit | `matrix-edit-e2ee.py` | `matrix-edit.py` |
| Download | `matrix-download-e2ee.py` | — |
| React | `matrix-react.py` | — |
| Delete | `matrix-redact.py` | — |

`matrix-send.py`, `matrix-read.py` and `matrix-edit.py` run the same matrix-e2ee-cli commands as their `-e2ee` siblings: encrypted in an encrypted room, unencrypted in an unencrypted one. They keep their older options and lack the newer ones (`--to`, `--mention`, `--trust-unverified-devices`, `--formatted-body-file`, `--request-keys`). `matrix-send.py --format text` is refused: the CLI always renders Markdown. `matrix-read.py` prints the messages newest first, in the format of `matrix-read-e2ee.py`.

## Config

`~/.config/matrix/config.json`

| Key | |
|---|---|
| `homeserver` | required |
| `user_id` | required |
| `watch_rooms` | rooms `matrix-watchd.py` logs |
| `bot_prefix` | message prefix |

No script reads `access_token`, `access_token_file` or `MATRIX_ACCESS_TOKEN`:
every script logs in with the matrix-e2ee-cli session (`session.json`), the
device `matrix-e2ee-setup.py` created. `matrix-doctor.py` warns about a
leftover one; remove it. Never put a token from a client you use anywhere the
skill reads. The reason is in `SKILL.md`, and it is the one mistake in this
skill that damages something outside it.
