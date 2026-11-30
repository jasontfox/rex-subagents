# Rex Subagents

An active-agent status pane for a coordinating Rex terminal. The viewer shows
each agent's name, an animated Braille spinner, and an indented activity line.
Rows disappear when agents finish.

## Installation

Requires Rex and Python 3.8 or newer with the standard-library `curses` module
on a Unix-like host. No Python packages or compile step are required.

```sh
make install
```

This installs `rex-subagents` in `~/.local/bin`. Set `PREFIX` or `BINDIR` to use
another location. Use `DESTDIR` to stage a package.

Add the `agents` target to also install hooks and instructions for detected
coding agents.

```sh
make install agents
```

The pane defaults to Catppuccin Mocha. To use a Ghostty theme file, install
with its path.

```sh
make install GHOSTTY_THEME="/path/to/Ghostty theme"
```

The theme must define `background` and `foreground`. Palette entries `5` and
`6` optionally color the heading and spinner. Use six-digit hex RGB values
such as `#aabbcc` or `aabbcc`. The installer saves the colors alongside the
executable, so you can move the original theme after installation.

Close and reopen Minions to apply a new theme. Plain `make install` restores
Catppuccin Mocha. `make install-hooks` preserves the selected theme.

## Manual tracking

Open the panel from the coordinating Rex terminal and use a short name as
the agent key.

```sh
rex-subagents show
rex-subagents set reviewer working "Reviewing the design"
rex-subagents set reviewer done
```

`working` adds or updates a row. `idle`, `done`, `failed`, and `interrupted`
remove it. Run `rex-subagents clear` to reset the list before a batch or
clear stale rows. Use `show --below <rexpad-block-id>` to open the viewer
under rexpad. Repeating `show` reuses the viewer. Press `q` to close it.

## Optional lifecycle hooks

Install the executable and configure subagent lifecycle hooks for each
supported CLI found on `PATH` (`claude`, `codex`, and `copilot`).

```sh
make install-hooks
```

Both installers use these user configuration paths.

| CLI | Default directory | Directory override | Hooks | Instructions |
| --- | --- | --- | --- | --- |
| Claude Code | `~/.claude` | `CLAUDE_CONFIG_DIR` | `settings.json` | `CLAUDE.md` |
| Codex | `~/.codex` | `CODEX_HOME` or `CODEX_CONFIG_DIR` | `hooks.json` | `AGENTS.md` |
| GitHub Copilot CLI | `~/.copilot` | `COPILOT_HOME` | `hooks/rex-subagents.json` | `copilot-instructions.md` |

`CODEX_CONFIG_DIR` explicitly selects Codex and takes precedence over
`CODEX_HOME`. The installers preserve existing settings and skip previously
installed hooks for the same executable.

Start or restart your CLI in the coordinating Rex pane. Review and trust new
Codex hooks with `/hooks`. The hooks use the inherited `REX_BLOCK` to update
the pane and only track agents in Rex.

Copilot can send a start event without an agent ID. Minions gives that row a
temporary ID and matches it by session and agent name when it stops. When
several same-name subagents run concurrently without start IDs, the oldest
matching row is removed first. Track Copilot's `general-purpose` agent
manually, since it does not emit these lifecycle events.
[Copilot hook events](https://docs.github.com/en/copilot/reference/hooks-reference#subagentstart)

To add a friendly name or task summary to a hook-managed row, capture the
Minions pane using the block ID printed by `show`. Use the eight-character
ID on the agent's row for `label` and save it for subsequent updates. Use
the coding agent's own task identifier for coordination.
Labeling a finished agent leaves the list unchanged.

```sh
rex capture -b "$minions_pane_id" --trim
rex-subagents label "$short_id" reviewer "Reviewing the design"
rex-subagents label "$short_id" reviewer "Checking edge cases"
```

Use the full agent ID for `set ... interrupted`. If a subagent is interrupted
and no stop hook fires, the coordinating agent can remove the row with that
command. Manual and hook-managed agents can share the same panel.

## Optional agent instructions

Run this from the Rex Subagents source directory to add the Minions workflow
to the user instruction file for each detected CLI.

```sh
make install-instructions
```

To install for one project, pass its root directory. The workflow goes in
the project's `AGENTS.md`. For Claude Code, the installer also adds an
import to `CLAUDE.md` when needed. If Codex has a nonempty
`AGENTS.override.md` at the target, the installer adds the workflow there
too. Use `PROJECT_DIR=.` to target the Rex Subagents repository itself.

```sh
make install-instructions PROJECT_DIR="/path/to/project"
```

The command creates instruction files as needed and preserves existing
instructions. It updates the opening paragraph from the prior Codex-only
installer so the workflow applies to any supported CLI. Instructions can be
installed independently of the executable and lifecycle hooks.
