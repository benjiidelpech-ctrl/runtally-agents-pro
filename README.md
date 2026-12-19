# RunTally Agents Pro

**Left several Claude Code or Codex agents running? See in one report which ones really used a tool.**

Here is one scan of a sample folder with eight sessions:

| What the logs show | Sessions |
| :--- | ---: |
| The agent never launched | 1 |
| No proof that it did anything | 2 |
| It ran a tool and got a reply | 5 |

So you open three sessions, not eight. The logs are made up, and you can [read them yourself](https://github.com/benjiidelpech-ctrl/runtally-agents/tree/main/claude).

## What Pro adds over the free checker

- A recursive folder audit: up to 2,000 JSONL paths within eight subfolder levels and 600 directories, reading up to 200 supported files and 180 MiB
- One batch view covering all supported parent sessions and nested delegations, with a standalone HTML export and the log line behind every result
- GitHub Actions retry inspection for the latest 10 completed pull_request runs in a repository you name, up to 1,000 job records per run
- Pro VS Code commands for folder audit, HTML export and GitHub retries, plus an optional batch CLI

Your agent logs stay on your machine. The GitHub Actions check uses your own GitHub CLI login and makes read-only API calls.

You need VS Code 1.90 or later on desktop. The command-line tool needs Node.js 22 or later.

## What remains free

The [free checker](https://github.com/benjiidelpech-ctrl/runtally-agents) checks one parent session and its children. Its free CLI writes a local report for up to 20 files and 48 MiB. Pro is for recursive folders, all-parent batch views, on-demand GitHub retry inspection and export automation.

### [Buy RunTally Agents Pro · US$9 once](BUY.md)

No subscription. Single user.

## License and support

One user, perpetual for version 1.0.0, including commercial work. No resale or redistribution. Your reports are yours. See [LICENSE](LICENSE) and the issue tracker linked there.

## Skip it if

- You only want to check one session. The [free checker](https://github.com/benjiidelpech-ctrl/runtally-agents) gives the same result.
- You want to know if the task was done well. A tool reply shows activity, not a finished task.
- You want to watch agents live. This reads saved logs.

---

Not affiliated with Anthropic, OpenAI or GitHub. GitHub gives us total view counts for these pages. We add no tracking of our own.

More small tools: https://runtally-tools.bdelpech.chatgpt.site/?via=cc-agents-pro
