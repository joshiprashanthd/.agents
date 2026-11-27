# skills

My personal collection of Claude Code skills.

## Install

Copy or link the skill folders you want into `~/.claude/skills/`:

```sh
ln -s "$PWD"/pt ~/.claude/skills/pt
```

## Skills

| Prefix | Source | Skills |
| ------ | ------ | ------ |
| `mp-` | [mattpocock/skills](https://github.com/mattpocock/skills) | `mp-agent-writing`, `mp-code-review`, `mp-teach`, `mp-wait-what` |
| `cvm-` | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | `cvm-commit`, `cvm-explore`, `cvm-review` |
| `pt-` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) | `pt`, `pt-audit`, `pt-debt`, `pt-gain`, `pt-help`, `pt-review` |
| `pj-` | Mine | `pj-fpt` — explore a codebase with read-only subagents, then teach it from first principles |
| none | Mine | `couchbase-cli` — script Couchbase Server setup and data loading |

The prefix keeps skill names unique across sources.

## Update

`update.sh` re-fetches the upstream skills. It needs an authenticated `gh`.
It keeps the local folder name as the skill `name:`.

```sh
./update.sh
```
