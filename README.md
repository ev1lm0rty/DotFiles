# DotFiles

One portable, [chezmoi](https://chezmoi.io)-managed repo for my shell, editor,
tmux, Neovim, scripts, and AI config — working across **macOS / Linux
(AWS·Ubuntu·WSL) / Termux / Linux desktop**.

- **Per-platform:** one set of templated files adapts to the OS automatically
  (`.chezmoi.os`, Termux detection, Linux-desktop flag).
- **Work vs personal:** a one-time `machineType` prompt gates all work config.
- **Secrets:** work config and personal `me-*` AI skills are **age-encrypted**;
  nothing sensitive or employer-specific is ever in plaintext.

---

## 1. Install on a fresh machine

### Step 1 — (work machines only) put your age key in place
Encrypted files can't be decrypted without it. Copy your backed-up key first:

```sh
mkdir -p ~/.config/chezmoi
cp /path/to/key.txt ~/.config/chezmoi/key.txt
chmod 600 ~/.config/chezmoi/key.txt
```

> Personal machines can skip this — there's nothing encrypted to decrypt.

### Step 2 — run the bootstrap
```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ev1lm0rty/DotFiles/main/install.sh)"
```

This installs chezmoi (if missing) and runs `chezmoi init --apply`.

### Step 3 — answer the prompts (first run only)
- **Machine type** → `personal` or `work`
- **Linux desktop?** (Linux only) → `true` installs awesome/polybar configs
- **Work git email** (work only)

### Step 4 — let it finish, then restart your shell
The `run_once` scripts install packages (Brewfile / apt / pkg), oh-my-zsh, tmux
plugins, and Claude plugins automatically. Then:

```sh
exec zsh
```

### Manual install (instead of the one-liner)
```sh
# install chezmoi
sh -c "$(curl -fsSL https://chezmoi.io/get)" -- -b ~/.local/bin
# init + apply from the repo
~/.local/bin/chezmoi init --apply https://github.com/ev1lm0rty/DotFiles.git
```

> **Using a custom repo location** (like my main Mac, where the repo lives in
> `~/Work/me/_proj/DotFiles`): point chezmoi at it with
> `chezmoi init --source /path/to/DotFiles`. The source path is baked into the
> generated config, so later `chezmoi` commands just work.

---

## 1b. Install on an existing machine (already has configs)

Don't use `--apply` here — review first so you don't clobber local files.

### Step 1 — (work machines only) place your age key
```sh
mkdir -p ~/.config/chezmoi
cp /path/to/key.txt ~/.config/chezmoi/key.txt && chmod 600 ~/.config/chezmoi/key.txt
```

### Step 2 — install chezmoi
```sh
sh -c "$(curl -fsSL https://chezmoi.io/get)" -- -b ~/.local/bin
export PATH="$HOME/.local/bin:$PATH"
```

### Step 3 — init WITHOUT applying
Clones the source and asks the prompts, but does **not** touch `$HOME` yet:
```sh
chezmoi init https://github.com/ev1lm0rty/DotFiles.git
```

### Step 4 — review what would change
```sh
chezmoi diff
```

### Step 5 — reconcile per file
- Accept the repo version → it'll apply in Step 6.
- Keep **your** local version → pull it into the source:
  `chezmoi re-add ~/.zshrc`  (or `chezmoi add ~/.zshrc` for a new file)
- Merge the two interactively:
  `chezmoi merge ~/.zshrc`

### Step 6 — apply, then run the bootstrap scripts
```sh
chezmoi apply            # writes the reconciled files to $HOME
exec zsh
```

> `chezmoi apply` overwrites the target files it manages. Anything you want to
> keep must be captured with `re-add`/`merge` in Step 5 first — there is no
> automatic backup.

---

## 2. Daily usage

| Goal | Command |
|---|---|
| Edit a managed file (opens the source) | `chezmoi edit ~/.zshrc` |
| Preview pending changes | `chezmoi diff` |
| Apply changes to `$HOME` | `chezmoi apply` |
| See what would change, verbose | `chezmoi apply --dry-run --verbose` |
| Jump into the source repo | `chezmoi cd` |
| List everything chezmoi manages | `chezmoi managed` |
| Pull latest from git and apply | `chezmoi update` |
| Health check | `chezmoi doctor` |

**Typical edit loop:**
```sh
chezmoi edit ~/.zshrc      # 1. change the template
chezmoi diff               # 2. review the rendered result
chezmoi apply              # 3. apply
```

**Track a new dotfile:**
```sh
chezmoi add ~/.config/foo/bar.conf          # plain
chezmoi add --encrypt ~/.config/foo/secret  # encrypted (age)
```

---

## 3. Layout

```
DotFiles/                         (chezmoi source dir)
├── dot_zshrc.tmpl                → ~/.zshrc           (lean bootstrap)
├── dot_zshenv.tmpl               → ~/.zshenv          (all-shells env; sources work env)
├── dot_config/zsh/*.zsh.tmpl     → ~/.config/zsh/*.zsh (exports/aliases/functions, per-OS)
├── dot_tmux.conf.tmpl            → ~/.tmux.conf
├── dot_vimrc                     → ~/.vimrc
├── dot_config/nvim/              → ~/.config/nvim/     (LazyVim)
├── dot_config/awesome, polybar   → ~/.config/...       (Linux desktop only)
├── dot_config/work/encrypted_*   → ~/.config/work/*    (ENCRYPTED, work only)
├── dot_local/bin/executable_*    → ~/.local/bin/*      (helper scripts)
├── private_dot_claude/           → ~/.claude/          (public plugin manifest)
├── me-skills.tar.gz.age          → ~/Work/notes/.claude/skills/ (ENCRYPTED, work only)
├── .chezmoiscripts/run_once_*    bootstrap: packages, oh-my-zsh, plugins, skills
├── Brewfile, packages/*.txt      per-OS package manifests
├── install.sh                    one-command bootstrap
└── misc/                         reference only, never deployed
```

Shell config is modular — `.zshrc` sources `~/.config/zsh/` in order:
`10-exports.zsh` → `20-aliases.zsh` → `30-functions.zsh`. Run `help` to view them.

---

## 4. Secrets (age)

Work config and `me-*` skills are encrypted with
[age](https://github.com/FiloSottile/age) (chezmoi's built-in implementation —
no external binary needed).

- Private key: `~/.config/chezmoi/key.txt` — **never committed**.
- **Back it up** (password manager / offline). Lose it and encrypted files are
  unrecoverable.
- Add a new secret: `chezmoi add --encrypt <file>`.
- Inspect a secret without applying: `chezmoi cat <target>`.

---

## 5. Platform behavior

| Variable | Source | Effect |
|---|---|---|
| `machineType` | prompted | `work` enables `~/.config/work/*`, work plugins, `me-*` skills |
| `.chezmoi.os` | auto | `darwin` vs `linux` branches (Homebrew paths, `bat`/`batcat`, etc.) |
| `isTermux` | auto | Android/Termux paths, Alt-arrow tmux keys |
| `isLinuxDesktop` | prompted (Linux) | installs awesome/polybar |

---

## Not managed on purpose

`~/.gitconfig` is **not** managed (it carries a work identity/host). Set it
manually per machine.
