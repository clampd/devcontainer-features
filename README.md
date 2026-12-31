# Clampd dev container feature

Adds [Clampd](https://github.com/clampd/clampd), a tool-call firewall for AI coding agents, to a dev container: the `clampd` binary (downloaded and checked against its SHA-256) and its hook for Claude Code, installed for the container's user.

```json
{
  "image": "mcr.microsoft.com/devcontainers/base:debian",
  "remoteUser": "vscode",
  "features": {
    "ghcr.io/clampd/devcontainer-features/clampd:1": {}
  }
}
```

| Option | Default | What it does |
|---|---|---|
| `version` | `0.3.20` | The clampd release. Only versions this feature has checksums for. |
| `copilot` | `false` | Also install the hook for the GitHub Copilot CLI. |
| `unattended` | `false` | Profile `mode = "ci"`: calls Clampd would hold for you are blocked. For containers that run agents with nobody watching. |

Install Claude Code (or Copilot) as you normally would; the hook is already in place when it starts. Run the agent as an ordinary user (`remoteUser`), not root. To keep evidence across rebuilds, add a volume at `/home/<user>/.clampd/evidence`.

See the [container guide](https://github.com/clampd/clampd/blob/main/docs/guide/containers.md) for unattended jobs, Kubernetes, and what an agent user can still do.

Tested by `devcontainer features test` on Debian and Ubuntu, `x86_64` and `arm64`.
