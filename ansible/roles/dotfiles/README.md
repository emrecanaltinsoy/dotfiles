Dotfiles
========

Symlinks dotfile directories to home using GNU Stow.

Requirements
------------

- Ansible 2.9 or higher
- GNU Stow installed (via base role)

Role Variables
--------------

None.

Dependencies
------------

- base

Tasks
-----

### Stow Dotfiles

Symlinks the following dotfile directories to the home directory:

- wezterm, bash, git, lazygit, fastfetch, nvim, opencode, pi, starship
- tmux, topgrade, zellij, zsh, herdr, yazi, txs, neofetch

Before linking, `files/stow_with_backup.sh` dry-runs each package with
`stow -n` to find files in `$HOME` that would block the symlink. Those files
are moved to `~/.dotfiles-backup/<timestamp>/` (same relative path), then
stow applies the links. The task prints the conflicting files at the end.

Re-running is safe: already-correct links are left alone, so nothing is backed
up on a second run.

Example Playbook
----------------

```yaml
- hosts: localhost
  roles:
    - dotfiles
```

License
-------

MIT

Author Information
------------------

Emrecan Altinsoy
