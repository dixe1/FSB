# Fast Secure Browser

**FSB protect your browsing privacy from other users of the same computer.**

Simple Bash-based tool for Linux that encrypts your browser profile using [gocryptfs](https://github.com/rfjakob/gocryptfs).

It helps protect your browsing data from other people who use the same computer by keeping your browser profile encrypted when you are not using it.

## FSB Protects data like

- Browsing history
- Cookies and website sessions
- Saved passwords
- Bookmarks
- Download history stored in the profile
- Browser extensions and their data
- Browser settings and preferences
- Other personal browser profile data

## How does it work?

BrowserCrypt uses **gocryptfs**, a filesystem encryption tool.

Instead of storing your browser profile in a normal directory, BrowserCrypt stores it in an encrypted directory.

When you launch the program, gocryptfs mounts the encrypted data into a temporary directory. The browser uses that mounted directory as its profile.

After your session ends, the filesystem is unmounted and the data is no longer available in decrypted form through that mount point.

## Attributes

FEB supports the following command-line attributes:

| Attribute | Description |
|---|---|
| `--reinstall` | Reinstalls FEB and recreates the encrypted browser profile. Existing profile data will be deleted. |
| `--wipe` | Deletes all encrypted browser profile data. |
| `--reset-password` | Changes the gocryptfs password. |
| `-passwd` | Alias for `--reset-password`. |

### Usage

```bash
feb --reinstall
feb --wipe
feb --reset-password
feb -passwd
```

## Requirements

- Linux
- Distribution using pacman
- gocryptfs
- jq
- fusermount3
- A supported browser

Optional:
- cowsay

## Usage

Start the browser using:

```bash
./start.sh
```

The program will:

1. Mount the encrypted directory using gocryptfs.
2. Start the browser with the decrypted profile.
3. Wait until you press ENTER.
4. Close the browser process.
5. Unmount the encrypted directory.
6. Remove the temporary mount directory.

Your browser profile remains encrypted when it is unmounted.

## Installation

Clone the repository:

```bash
git clone https://github.com/dixe1/FSB
cd FSB
```

Make the scripts executable:

```bash
chmod +x install.sh start.sh
```

Run the installer:

```bash
./install.sh
```

The installer checks for required dependencies and initializes the encrypted directory.

## Configuration

Edit `config.jsonc`:

```json
{
    "use_cowsay": false,
    "encrypted_folder": "browser-encrypted",
    "decrypted_folder": "browser-profile",
    "browser": "firefox"
}
```

| Option | Description |
|---|---|
| `use_cowsay` | Enables or disables cowsay integration |
| `encrypted_folder` | Location of encrypted browser data |
| `decrypted_folder` | Temporary mount point for decrypted browser data |
| `browser` | Browser executable name |

Paths can be absolute or relative to the project directory.