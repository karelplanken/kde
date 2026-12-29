<a href="../README.md">Back to README</a>

# Git on Windows

## General Notes and Considerations

I prefer to work with Git using SSH Key-Pair for authentication, so you'll find how to set that up here. Since these instructions concern configuring Git on Windows I assume you're on Windows using PowerShell. Windows and WSL 2 each get their own passphrase-protected key pair, so a private key never leaves the environment it was created in. The key for WSL is set up in <a href="./git-config-ubuntu.md">Git on WSL Ubuntu</a>.

Note: Git is a distributed version control system. It allows you to track changes in your code, collaborate with others, and manage different versions of your project, all on your local machine or across multiple systems.

GitHub, on the other hand, is a web-based platform that hosts Git repositories online. It provides collaboration tools, issue tracking, pull requests, and more.

In short:

- Git is the tool.
- GitHub is a service that works with Git.

You can use Git without GitHub, but you can't use GitHub effectively without Git.

# Install Git on Windows

When installing Git, particularly if you're not familiar with it, just accept all defaults except:

- Check: "Add a Git Bash Profile for Windows Terminal"
- Default text editor: choose Notepad or VS Code

Many settings can be changed later and the default values for the install avoid introducing complexity that could make it harder to wrap your mind around how git works. You can download the installer from the official [Git](https://git-scm.com/downloads) download site. Or from within a PowerShell terminal run:

```powershell
winget search -e --id Git.Git --source winget
```

If you get a hit then run:

```powershell
winget install -e --id Git.Git -e --source winget
```

Verify that Git is installed by checking its version:

```powershell
git --version
```

If you installed it from within the PowerShell terminal make sure to restart it before you check the version of Git.

## Configure Git on Windows

### Name and Email

Instruct Git to use your name and email on your system globally by setting your name:

```shell
git config --global user.name "Your Name"
```

and your email:

```shell
git config --global user.email "youremail@domain.com"
```

### Main vs Master

Since GitHub defaults to main instead of master, it is good practice to set the default branch name for Git to main. To check if this is already the case use:

```powershell
git config --global init.defaultBranch
```

If this does not return `main`, or when it doesn't return anything then set it:

```powershell
git config --global init.defaultBranch main
```

Verify it with the command given above.

### Setting up SSH Key Authentication for Git Repos

1. Make sure OpenSSH is installed by inspecting the list in `Settings`→`System`→`Optional features` or:

    ```shell
    Get-CimInstance win32_service |
        Where-Object { $_.Name -like 'ssh-agent' } |
        Select-Object PathName
    ```

    If OpenSSH Client is not installed, then install it by adding OpenSSH Client via `System`→`Optional features`→`Add a feature`.

2. Check that the [SSH configuration file](
    https://superuser.com/questions/1537763/location-of-openssh-configuration-file-on-windows
    ) exists:

    ```powershell
    Test-Path "$HOME\.ssh\config"
    ```

    If the above command returns `False`, then create the configuration file:

    ```powershell
    New-Item -Path $HOME\.ssh\config -ItemType File -Force
    ```

3. Generate the SSH key pair:

    ```powershell
    ssh-keygen -t ed25519 -C "windows-dev-machine" -f "$HOME\.ssh\github"
    ```

    in which:

    - `-t`: Specifies the type of key to create.
    - `-C`: Comment used to identify the SSH key.
    - `-f`: Filename to save the SSH key to.

    Enter a strong passphrase when prompted. The passphrase encrypts the private key on disk, so a copied key file is useless without it. With `ssh-agent` (step 6) you don't have to type it for every Git command.

    Keep the private key in `$HOME\.ssh`. Don't store it in a synced folder such as OneDrive: that puts copies of the key in the cloud and on every device that syncs the folder.

4. Copy the output of:

    ```powershell
    Get-Content "$HOME\.ssh\github.pub"
    ```

    and paste it in the appropriate field when creating a new SSH key in your GitHub account under `Settings`→`SSH and GPG keys`. Use a descriptive title like "Windows Dev Machine" to help identify it later. To verify that the local key is the same as the one on GitHub, compare the SHA256 fingerprint shown there to:

    ```powershell
    ssh-keygen -lf "$HOME\.ssh\github.pub"
    ```

    in which:

    - `-l`: Displays the fingerprint of the specified public key file.
    - `-f`: Specifies the filename of the public key.

5. Add the following to `"$HOME\.ssh\config"`:

    ```text
    Host github
        HostName github.com
        IdentityFile ~/.ssh/github
        IdentitiesOnly yes
    ```

    `IdentitiesOnly yes` makes SSH offer only this key to GitHub, also when the agent holds other keys.

6. Let `ssh-agent` remember the passphrase. The service is disabled by default on Windows, so enable and start it in an elevated PowerShell terminal:

    ```powershell
    Set-Service ssh-agent -StartupType Automatic
    Start-Service ssh-agent
    ```

    Then add the key in a normal (non-elevated) terminal and enter the passphrase once:

    ```powershell
    ssh-add "$HOME\.ssh\github"
    ```

    Git for Windows may use its own bundled SSH client, which can't reach the Windows `ssh-agent` service. Point Git to the OpenSSH client that ships with Windows:

    ```powershell
    git config --global core.sshCommand "C:/Windows/System32/OpenSSH/ssh.exe"
    ```

7. Test the SSH connection to GitHub:

    ```shell
    ssh -T git@github
    ```

8. Normally to clone a repo using SSH we do something like:

    ```powershell
    git clone git@github.com:<username>/repo.git
    ```

    Since `"$HOME\.ssh\config"` contains an alias for the host name with the location of the identity file to associate it with the host, we can substitute @github.com: with @github:

    ```powershell
    git clone git@github:<username>/repo.git
    ```

<a href="../README.md">Back to README</a>
