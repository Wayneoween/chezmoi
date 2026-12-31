# dotfiles

My personal dotfiles, managed with [chezmoi](https://chezmoi.io). Works on macOS (Homebrew + Brewfile) and Linux (mise). Covers zsh, git, tmux, nvim, and a stack of CLI tooling.

## Bootstrap a new machine

You need an SSH key that can clone the repo, plus internet access. chezmoi and everything else pulls itself in.

```sh
sh -c "$(curl -fsSL get.chezmoi.io)" -- init --apply https://github.com/Wayneoween/chezmoi.git
```

That clones into `~/.local/share/chezmoi`, applies the files, then runs the `run_once_` scripts: Homebrew + `brew bundle` on macOS, mise on Linux, and SSH `known_hosts` for GitHub and GitLab.

## Push it to another host

Once one machine is set up, `~/.zsh/install.sh` carries the setup elsewhere. The target needs internet access.

```sh
# install onto a remote SSH host you can reach
~/.zsh/install.sh <ssh-host> --env server

# or run it directly on the target machine
~/.zsh/install.sh local --env workstation

# replace an existing chezmoi setup before installation
~/.zsh/install.sh <ssh-host> --env server --purge
```

The environment can be `workstation`, `devserver`, or `server`. If you omit it, chezmoi prompts for a value.

The `--purge` option removes the existing chezmoi configuration, state, and source repository. It keeps the managed dotfiles and chezmoi binary.

The remote path scp's the script over, installs chezmoi there, applies the repo, and sets `pull.rebase true`.

## Adding skills

Agent skills live in `~/.agents/skills`. Most belong to `npx skills`. See
[the public skill list](dot_agents/skill_list.md) for install and update commands.
The lockfile stays local. Only vendor public skills here. Add each one to both
allowlists so Git tracks the source and chezmoi installs it.

```
# .gitignore
!dot_agents/skills/<name>/
# .chezmoiignore
!.agents/skills/<name>
```

### Updating Cloudflare's security-audit

The repo includes [security-audit](https://github.com/cloudflare/security-audit-skill)
and its MIT license. The pinned commit is in
[`UPSTREAM`](dot_agents/skills/security-audit/UPSTREAM). From the repo root, run

```sh
./scripts/update-security-audit.sh
git status --short --untracked-files=all -- dot_agents/skills/security-audit
git diff -- dot_agents/skills/security-audit
```

The script fetches `main` by default. Pass a full commit SHA to select a revision.
It requires Git, Bash and rsync, and only updates the source directory. Review
the changes before your next apply, which can auto-commit and push. The two
validator scripts use chezmoi's `executable_` prefix in the source tree.

## EurKey (optional)

If you want my keyboard layout, grab [EurKey](https://eurkey.steffen.bruentjen.eu/) v1.3 Beta.
