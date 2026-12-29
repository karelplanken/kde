# Changelog

## [4.1.0] - 2026-12-29

### Added

- Added a script that automates the Ubuntu setup steps and can safely be run more than once:

    - scripts/setup-ubuntu.sh

- Added a CI workflow that lints the Markdown, checks links, and tests the setup script on a clean Ubuntu machine.
- Added Container Tools (replaces Docker), Material Icon Theme, Rewrap Revived, just, and Even Better TOML to the VS Code extension list.

### Changed

- Moved the `winbrowser` script from tools-ubuntu/winbrowser-ubuntu.md to scripts/winbrowser.
- Rewrote the README acknowledgements.
- Fixed typos, whitespace, and list formatting in all Markdown files.
- Bumped project version from 4.0.0 to 4.1.0 in README and changelog.

### Removed

- Removed additional-info/wsl2-shell-initialization.md, which contradicted additional-info/profile-vs-bashrc-wsl2.md.

## [4.0.0] - 2026-12-29

### Added

- Added a guide on sharing USB devices with WSL using usbipd-win:

    - tools-windows/usbipd-install-windows.md

- Added a guide and script for opening links from WSL in the default Windows browser:

    - tools-ubuntu/winbrowser-ubuntu.md

- Added a section on starting Python projects from python-project-templates to tools-ubuntu/uv-install-ubuntu.md, and a Related Projects section to README.

### Changed

- BREAKING: Windows and WSL now each use their own passphrase-protected SSH key instead of sharing one key through OneDrive. If you followed the earlier setup, create new keys with the updated guides, remove the old key from GitHub, and delete it from OneDrive:

    - git/git-install-config-windows.md
    - git/git-config-ubuntu.md

- Added `ssh-agent` (Windows) and `keychain` (Ubuntu) instructions so the passphrase is only entered once.
- Updated additional-info/user-settings.jsonc and additional-info/machine-settings.jsonc to the settings currently in use.
- Updated tools-windows/vs-code-install-windows.md to refer to python-project-templates for Python tooling.
- Added `UV_NO_MODIFY_PATH` and `BROWSER` to the example in additional-info/profile-vs-bashrc-wsl2.md.
- Bumped project version from 3.2.0 to 4.0.0 in README and changelog.

### Removed

- BREAKING: Removed additional-info/ruff.toml; Ruff is now configured per project through python-project-templates.

## [3.2.0] - 2026-12-19

### Added

- Added a document on `code --wait` returning immediately on WSL for files outside the workspace, and on nano's `Ctrl+K` in the VS Code integrated terminal:

    - additional-info/wsl-vscode-code-wait.md

- Added `"terminal.integrated.allowChords": false` to additional-info/user-settings.jsonc.

### Changed

- Added a remark on VS Code absorbing features that previously required extensions to tools-windows/vs-code-install-windows.md.
- Updated git/git-config-ubuntu.md to set nano as `core.editor` instead of `code --wait`.
- Updated additional-info/profile-vs-bashrc-wsl2.md with a note on `Ctrl+K` in the VS Code integrated terminal.
- Updated README tree and Additional Info list with the new document.
- Bumped project version from 3.1.1 to 3.2.0 in README and changelog.

## [3.1.1] - 2026-12-19

### Added

- Added a troubleshooting document for the Oh My Posh prompt in Windows Terminal (Nerd Font Mono variant, tab title in the Ubuntu profile):

    - windows-terminal/windows-terminal-tab-title-and-font.md

### Changed

- Updated windows-terminal/windows-terminal-config.md to recommend the Nerd Font Mono variant and link to the new document.
- Updated README tree and Additional Info list with the new document.
- Bumped project version from 3.1.0 to 3.1.1 in README and changelog.

### Removed

- Removed .gitignore; local ignore rules now live in .git/info/exclude.

## [3.1.0] - 2026-07-11

### Changed

- Updated Ubuntu setup docs to align with WSL2 login shell behavior:

    - prompt-customization/oh-my-posh-install-ubuntu.md
    - tools-ubuntu/uv-install-ubuntu.md

- Replaced `.profile` export append instructions with anchor-based, idempotent insertion before the `# if running bash` block to preserve required startup ordering.
- Kept `.bashrc` interactive setup snippets as append operations, now with idempotency guards for Oh My Posh and uv/uvx completions.
- Added a new reference document:

    - additional-info/profile-vs-bashrc-wsl2.md

- Updated README navigation to insert the new WSL2 intro section before Ubuntu steps for Oh My Posh, Git, and uv.
- Bumped project version from 3.0.0 to 3.1.0 in README and changelog.

## [3.0.0] - 2026-07-10

### Changed

- BREAKING: Split the Windows Terminal guide into separate check-install and configuration documents.
- Updated README.md to the new 3.0.0 release version and current navigation flow.
- Revised the following documentation files as part of the major refresh:

    - additional-info/user-settings.jsonc
    - git/git-install-config-windows.md
    - powershell/powershell-configure-windows.md
    - powershell/powershell-install-windows.md
    - prompt-customization/oh-my-posh-install-windows.md
    - tools-ubuntu/uv-install-ubuntu.md
    - tools-windows/winget-check-install-windows.md
    - tools-windows/wsl-install-windows.md

- Replaced windows-terminal/windows-terminal-install-and-config.md with:

    - windows-terminal/windows-terminal-check-install.md
    - windows-terminal/windows-terminal-config.md

## [2.0.0] - 2026-02-17

### Changed

- BREAKING: Renamed directories and documentation files from underscore style to hyphen style.
- Updated internal links and references across the project to match the new paths.
- Applied typo and wording fixes across key documentation files.

## [1.1.0] - 2025-07-07

### Changed

- Major revisions of:

    - README.md
    - git-config-ubuntu.md
    - git-install-config-windows.md
    - powershell-configure-windows.md
    - oh-my-posh-install-ubuntu.md
    - uv-install-ubuntu.md
    - wsl-install-windows.md

- Minor revisions of:

    - powershell-install-windows.md
    - oh-my-posh-install-windows.md
    - vs-code-install-windows.md
    - windows-terminal-install-and-config.md

Added:

- CHANGELOG.md
- interactive-matplotlib-plots-ubuntu-wsl.md
- wsl2-shell-initialization.md
- winget-check-install-windows.md

General

- Corrected typos and formatting in all Markdown files
- Improved README structure and added badges

## [1.0.0] - 2025-06-01

### Added

- Initial release with core documentation
