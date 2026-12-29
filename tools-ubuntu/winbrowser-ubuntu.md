<a href="../README.md">Back to README</a>

# Open Links from WSL in the Windows Browser

## The Problem

Tools such as marimo, JupyterLab, and Python's `webbrowser` module try to open a page in your default browser. WSL 2 Ubuntu has no desktop session, so the usual Linux launchers (`xdg-open`, `gio`) often fail or can't find a browser.

Many command-line tools check the `BROWSER` environment variable first. The script below, `winbrowser`, hands URLs and local files to the default Windows application, and `BROWSER` points to it.

## Install the Script

1. Create the script in `~/.local/bin`, which is already on your `PATH` in this setup:

    ```bash
    mkdir -p ~/.local/bin
    nano ~/.local/bin/winbrowser
    ```

    Paste the following and save:

    ```bash
    #!/usr/bin/env bash
    # Open URLs and local files with the default Windows browser/app from WSL.
    set -euo pipefail
    shopt -s extglob

    open_on_windows() {
        # url.dll hands the target to Windows' default handler without cmd.exe
        # parsing, so URLs with & ? % survive intact (explorer.exe mangles them).
        rundll32.exe url.dll,FileProtocolHandler "$1"
    }

    for arg in "$@"; do
        case "$arg" in
            file:*)
                path="${arg#file:}"
                path="/${path##+(/)}"
                path="$(printf '%b' "${path//%/\\x}")"   # URL-decode, e.g. %20 -> space
                open_on_windows "$(wslpath -w "$path")"
                ;;
            *://*)
                open_on_windows "$arg"
                ;;
            *)
                if [[ -e "$arg" ]]; then
                    open_on_windows "$(wslpath -w "$arg")"
                else
                    open_on_windows "http://$arg"   # e.g. localhost:8888/lab
                fi
                ;;
        esac
    done
    ```

2. Make it executable:

    ```bash
    chmod +x ~/.local/bin/winbrowser
    ```

3. Set `BROWSER` in `.profile`. Follow [Recipe 1: Inserting a new export](../additional-info/profile-vs-bashrc-wsl2.md#recipe-1-inserting-a-new-export) in the `.profile` vs `.bashrc` guide, using `BROWSER=winbrowser` as the marker and these two lines as the export to add:

    ```bash
    # Open links in the default Windows browser instead of gio (WSL2 has no desktop portal)
    export BROWSER=winbrowser
    ```

## How It Works

- URLs are passed to `rundll32.exe url.dll,FileProtocolHandler`, which opens them with the Windows default handler. No `cmd.exe` is involved, so characters like `&`, `?`, and `%` survive intact.
- `file:` URLs are decoded (`%20` becomes a space) and converted to a Windows path with `wslpath`.
- Existing local files are converted the same way and open in their default Windows application.
- Anything else, such as `localhost:8888/lab`, is treated as an `http://` address.

## Verify

Open a new WSL terminal and run:

```bash
winbrowser "https://github.com/search?q=wsl&type=repositories"
python3 -m webbrowser "https://docs.python.org"
```

Both pages should open in your default Windows browser.

<a href="../README.md">Back to README</a>
