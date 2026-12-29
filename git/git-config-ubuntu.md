<a href="../README.md">Back to README</a>

# Git on WSL Ubuntu

## General Notes and Considerations

These instructions configure Git in WSL 2 Ubuntu as part of my development environment. WSL gets its own passphrase-protected SSH key pair, separate from the one on the Windows side. The private key stays on the Linux file system, where standard file permissions apply, and either key can be revoked on GitHub without affecting the other environment.

You might also want to look at [Get started using Git on Windows Subsystem for Linux](https://learn.microsoft.com/en-us/windows/wsl/tutorials/wsl-git).

## Make Git Updatable on Ubuntu on WSL 2

I was working with Git on Ubuntu on WSL 2 and noticed that my Git version was outdated. To work with the latest Git release, I needed to update it.

### The Problem

Ubuntu on WSL 2 comes with Git pre-installed, but the version is often outdated. So, how do you update Git in WSL 2 Ubuntu?

### The Solution

To ensure Git can be updated with the latest releases, we need to add the Git PPA (Personal Package Archive) to our system.

1. Add the PPA. Add the Git PPA to your system with the following command:
    
    ```bash
    sudo add-apt-repository ppa:git-core/ppa
    ```

    This adds the PPA to your `/etc/apt/sources.list.d/` directory, creating a file like `git-core-ubuntu-ppa-noble.list`. Note: The filename includes the codename of your current Ubuntu release (e.g., noble for Ubuntu 24.04). This is automatically determined by add-apt-repository, so you don't need to worry about specifying it manually. If you upgrade your Ubuntu version in the future (i.e. replace it in WSL do not upgrade it inside WSL!), re-adding the PPA will generate a new file with the updated codename.
    
2. Update the package list. Update your package list to include the new repository:
    
    ```bash
    sudo apt update
    ```

3. Check that Git is already installed:

    ```bash
    git --version
    ```

    If it is installed proceed to step 5.

4. Install Git if it isn't already installed:
    
    ```bash
    sudo apt install git
    ```

    After installing, proceed to the next section on configuring Git.

5. After adding the PPA (step 1) and running `sudo apt update`, Git should now be upgradable. Run `apt list --upgradable` to see if a new version is available. If so, then upgrade Git to the latest version:
	
	```bash
	sudo apt upgrade git
	```

To manage or remove this PPA in the future, use:

```bash
sudo add-apt-repository --remove ppa:git-core/ppa
```

## Configure Git on Ubuntu

### Name and Email

Instruct Git to use your name and email on your system globally by setting your name:

```bash
git config --global user.name "Your Name"
```

and your email:
   
```bash
git config --global user.email "youremail@domain.com"
```

### Main vs Master

Since GitHub defaults to main instead of master, it is good practice to set the default branch name to main. To check this use:

```bash
git config --global init.defaultBranch
```

If this does not return `main` then set it:

```bash
git config --global init.defaultBranch main
```

### Setting up SSH Key Authentication for Git Repos

Hint: Configuring Git in Linux involves editing configuration files. I use nano for this, a simple text editor. From the command line, a configuration file can be edited with nano by running:

```bash
nano file_to_edit
```

Avoid `code --wait` as `core.editor` in WSL: for files outside the open VS Code workspace it returns immediately, so Git (or `gh`) reads back the unchanged text. Use nano as the editor instead (see <a href="../additional-info/wsl-vscode-code-wait.md">code --wait on WSL</a>):

```bash
git config --global core.editor nano
```

Create a key pair for WSL Ubuntu and register it with GitHub:

1. Create `~/.ssh` if it doesn't exist and make sure only you can access it:

    ```bash
    mkdir -p ~/.ssh
    chmod 700 ~/.ssh
    ```

2. Generate the SSH key pair and enter a strong passphrase when prompted:

    ```bash
    ssh-keygen -t ed25519 -C "wsl-ubuntu" -f ~/.ssh/github
    ```

    The passphrase encrypts the private key on disk, so a copied key file is useless without it. See [Enter the Passphrase Once with keychain](#enter-the-passphrase-once-with-keychain) to avoid typing it for every Git command.

3. Print the public key and add it to your GitHub account under `Settings`→`SSH and GPG keys`, with a descriptive title like "WSL Ubuntu":

    ```bash
    cat ~/.ssh/github.pub
    ```

4. Open the SSH configuration file:

    ```bash
    nano ~/.ssh/config
    ```

    Add the following to `~/.ssh/config`:

    ```text
    Host github
        HostName github.com
        IdentityFile ~/.ssh/github
        IdentitiesOnly yes
    ```

    Here, `github` is a custom alias. You can name it anything, but be consistent when using it in git clone commands.

5. Test the SSH connection (GitHub identity) to GitHub:

    ```bash
    ssh -T git@github
    ```

6. Now we can use:

    ```bash
    git clone git@github:<username>/repo.git
    ```

7. To get an overview of the Git configuration use:

    ```bash
    git config --list
    ```

## Enter the Passphrase Once with keychain

[keychain](https://www.funtoo.org/Funtoo:Keychain) starts `ssh-agent` and shares it between all your shells. You enter the passphrase in the first terminal after WSL starts, and not again until WSL shuts down.

1. Install keychain:

    ```bash
    sudo apt install keychain
    ```

2. Load the key from `.bashrc`:

    ```bash
    if ! grep -q 'keychain --eval' ~/.bashrc; then
        echo -e "\n# Load the GitHub SSH key into a shared ssh-agent" >> ~/.bashrc
        echo 'eval "$(keychain --eval --quiet github)"' >> ~/.bashrc
    fi
    ```

    `github` is the filename of the private key in `~/.ssh`.

3. Open a new terminal, enter the passphrase, and verify that the key is loaded:

    ```bash
    ssh-add -l
    ```

That's it! Git is now configured and ready to use in your WSL 2 Ubuntu environment.

<a href="../README.md">Back to README</a>