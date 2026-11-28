# OpenBot VPS Kit

A small, reusable, SSH-first helper kit for deploying the **official Nightly Labs OpenBot self-hosted Linux server** on a VPS.

- Repository name: `openbot-vps-kit`
- Deployment: official Linux installer + systemd
- OS detection: automatic; unsupported systems fail safely
- No Docker, Nginx, public dashboard, custom account service, or local LLM runtime
- AI provider/API configuration is completed later in the OpenBot client

> **Important:** This kit is an independent set of helper scripts. It is not affiliated with or endorsed by Nightly Labs. OpenBot has its own license and terms. This repository's license applies only to the helper scripts and documentation here.

## What it does

1. Checks the VPS OS, architecture, systemd, disk, memory, and basic tools.
2. Downloads the official OpenBot server installer from the upstream repository.
3. Runs that installer with the selected server name and optional virtual display size.
4. Provides small wrappers for login, status, logs, restart, update, backup, and uninstall.
5. Keeps backups outside the Git repository and restricts their permissions.

The upstream installer handles OpenBot's own dependencies, service user, systemd unit, AppArmor setup where supported, and application files. This kit deliberately does not reimplement those steps.

## Supported platform policy

The current upstream self-hosted-server documentation lists:

- Ubuntu 24.04 LTS, x86_64 or arm64, with systemd.
- Ubuntu 26.04, x86_64 or arm64, with systemd.

The upstream documentation says the full systemd installation has been tested on Ubuntu 24.04. Ubuntu 26.04 has some validation, but the full native systemd installation is not confirmed there. This kit warns and asks for confirmation on Ubuntu 26.04.

Other distributions may work in the future, but this kit intentionally stops rather than guessing. "Flexible OS detection" means it detects the OS and architecture and chooses a safe supported path; it does **not** mean it blindly installs on every Linux distribution.

## Requirements

- A VPS with a public internet connection.
- SSH access with sudo privileges.
- systemd.
- Ubuntu 24.04 or 26.04 (see support note above).
- x86_64/amd64 or arm64/aarch64.
- Enough disk and RAM for the OpenBot workload and agents you intend to run.

No GPU is required when the language model is accessed through an external provider API. Agent tools, browsers, and concurrent tasks still consume CPU, RAM, and disk.

## Quick start

Connect to the VPS:

```bash
ssh YOUR_USER@YOUR_SERVER_IP
```

Install Git if it is not already present:

```bash
sudo apt-get update
sudo apt-get install -y git
```

Clone your public GitHub repository (replace the placeholder):

```bash
git clone https://github.com/YOUR_GITHUB_USERNAME/openbot-vps-kit.git
cd openbot-vps-kit
```

Make the scripts executable and run the read-only preflight:

```bash
chmod +x scripts/*.sh
./scripts/preflight.sh
```

Install OpenBot (the script requests sudo when needed):

```bash
sudo ./scripts/install-openbot.sh
```

Optional server name (6–32 characters according to upstream docs):

```bash
sudo ./scripts/install-openbot.sh --name "My OpenBot VPS"
```

Optional virtual display size:

```bash
sudo ./scripts/install-openbot.sh --name "My OpenBot VPS" --display-size 1600x900
```

On Ubuntu 26.04, the installer displays an additional confirmation because upstream's full native systemd installation is not yet confirmed there. To approve it non-interactively, set `OPENBOT_KIT_ALLOW_UNTESTED_OS=1` for that command.

After installation, sign in:

```bash
sudo ./scripts/login.sh
```

The official CLI sends a one-time code to your OpenBot account email. Complete the login prompt in the SSH terminal. After successful sign-in, the server should appear in your OpenBot account's server list. Then open the OpenBot client and connect to the server.

## Day-to-day commands

Run these from the cloned repository:

```bash
sudo ./scripts/status.sh
sudo ./scripts/logs.sh
sudo ./scripts/logs.sh --follow
sudo ./scripts/restart.sh
sudo ./scripts/update.sh
sudo ./scripts/backup.sh
```

Uninstall the OpenBot service and application files:

```bash
sudo ./scripts/uninstall-openbot.sh
```

The uninstall wrapper asks for confirmation. Per upstream behavior, uninstall preserves the service user's home data and the keyring. It does **not** erase user data. Review the upstream removal instructions before manually deleting anything.

## Backups

Backups are written by default to:

```text
/var/backups/openbot-vps-kit/
```

The archive includes the default service user's data directory, the OpenBot hosted keyring directory, and the hosted environment file when present. Archives are created with restrictive permissions (`0600`) because they may contain credentials or encrypted application data.

If you install with a custom service user, pass the same user to the backup script:

```bash
sudo ./scripts/backup.sh --user openbot
```

For a custom user, the expected home path follows the upstream installer's `/var/lib/<user>` convention.

Copy backups off the VPS and store them securely. This kit creates backups; it does not automatically upload them to a cloud provider or implement a restore procedure. Test recovery on a separate machine before relying on a backup.

## Domain and networking

A custom domain is not required for this deployment. The official self-hosted server joins your OpenBot account and is used through the official desktop client, iPhone app, or `https://openbot.run/app`.

Do not point `openbot.mhqfreeman.ir` at this VPS expecting a conventional web dashboard. The standard self-hosted systemd deployment does not provide that kind of public web UI. Do not open random inbound ports or add a reverse proxy unless a documented OpenBot feature specifically requires it.

Keep SSH access restricted and use your VPS provider's firewall/security group sensibly. The official installer manages the application service and its own runtime requirements; this kit does not rewrite your firewall rules.

## External AI provider / Qwen

Do not put provider API keys in this repository, in GitHub, or in shell command arguments.

After the VPS appears in the OpenBot client:

1. Open the server's provider settings.
2. Add the external provider using the provider/API format supported by the current OpenBot client.
3. Enter the provider's exact API base URL, secret key, and exact model identifier in the client-side provider settings.
4. Test a simple request.

Whether an arbitrary OpenAI-compatible endpoint is accepted depends on the provider integration supported by the current OpenBot release. Verify the provider documentation and OpenBot's current Providers documentation. This kit does not inject API credentials into undocumented server-side environment variables.

## Safety notes

- Read scripts before running them, especially any command using `sudo`.
- The install script downloads the official upstream installer at execution time. For a higher-assurance deployment, pin and review a specific upstream commit/release before installing.
- The upstream installer is responsible for validating the OpenBot release artifact. This kit does not replace upstream integrity checks.
- Do not expose the Docker socket, systemd control interfaces, or OpenBot's local control socket.
- Agents may execute tools and access files available to their service account. Use a dedicated VPS and avoid storing unrelated secrets there.
- Never commit `.env` files, API keys, login codes, claims, backup archives, or private SSH keys.

## Repository layout

```text
openbot-vps-kit/
├── .github/workflows/shellcheck.yml
├── scripts/
│   ├── common.sh
│   ├── preflight.sh
│   ├── install-openbot.sh
│   ├── login.sh
│   ├── status.sh
│   ├── logs.sh
│   ├── restart.sh
│   ├── update.sh
│   ├── backup.sh
│   └── uninstall-openbot.sh
├── .gitignore
├── LICENSE
└── README.md
```

## Upstream references

- Repository: https://github.com/nightly-labs/openbot
- Self-hosted server: https://github.com/nightly-labs/openbot/blob/main/docs/self-hosted-server.md
- Main README: https://github.com/nightly-labs/openbot/blob/main/README.md
- Official installer: https://raw.githubusercontent.com/nightly-labs/openbot/main/scripts/install-server.sh

## License

The helper scripts and documentation in this repository are provided under the MIT License. This does not change or grant rights to the OpenBot application, its dependencies, trademarks, or services.
