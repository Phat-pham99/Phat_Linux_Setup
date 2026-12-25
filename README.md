<div align="center">

# Phat's Linux Setup

`boot. tweak. break. rebuild. automate.`

My Linux fleet, dotfiles, and repeatable setup scripts.

</div>

```text
$ whoami
A serial distro-hopper with more machines than patience.

$ why-this-repo
Because rebuilding the same setup by hand is a pain in the ass.
```

This repo is where I keep the parts of my Linux environment that should survive
the next reinstall: shell defaults, editor configuration, network tooling, and
small installers that turn a fresh system into *my* system.

## The Fleet

<table>
	<tr>
		<td width="50%" align="center" valign="top">
			<img src="./assets/manjaro-vivobook.jpg" alt="Manjaro Linux with XFCE on an ASUS VivoBook 15" width="100%">
			<br><strong>ASUS VivoBook 15</strong>
			<br><code>Manjaro / XFCE / zsh</code>
		</td>
		<td width="50%" align="center" valign="top">
			<img src="./assets/fedora-thinkpad.jpg" alt="Fedora Linux with KDE Plasma on a ThinkPad X260" width="100%">
			<br><strong>ThinkPad X260</strong>
			<br><code>Fedora / KDE Plasma / bash</code>
		</td>
	</tr>
	<tr>
		<td width="50%" align="center" valign="top">
			<img src="./assets/xubuntu-probook.jpg" alt="Xubuntu with XFCE on an HP ProBook 430 G6" width="100%">
			<br><strong>HP ProBook 430 G6</strong>
			<br><code>Xubuntu / XFCE / bash</code>
		</td>
		<td width="50%" align="center" valign="top">
			<img src="./assets/mx-linux-probook.jpg" alt="MX Linux with XFCE on an HP ProBook 430 G6" width="100%">
			<br><strong>HP ProBook 430 G6, alternate timeline</strong>
			<br><code>MX Linux / XFCE / bash</code>
		</td>
	</tr>
	<tr>
		<td colspan="2" width="50%" align="center" valign="top">
			<img src="./assets/android-termux.jpg" alt="A Linux terminal environment running on a Redmi Android phone" width="50%">
			<br><strong>Redmi, because the pocket computer counts too</strong>
			<br><code>Android / Termux / bash</code>
		</td>
	</tr>
</table>

Different distro, different desktop, same goal: keep the machine useful,
personal, and easy to rebuild.

## The Toolkit

| Script | What it handles |
| --- | --- |
| [`install-zsh.sh`](./install-zsh.sh) | Installs zsh, oh-my-zsh, my plugins, and shell config; then makes zsh the login shell. |
| [`install-micro.sh`](./install-micro.sh) | Installs the micro editor, restores my settings and keybindings, and installs my plugins. |
| [`install-tailscale.sh`](./install-tailscale.sh) | Installs Tailscale, enables `tailscaled`, and connects the machine to my tailnet. |

The installers support `pacman`, `apt`, and `dnf`. They are designed to be
rerun safely, and config files are backed up before a different version is
replaced.

## Bootstrap a Machine

Clone the repo and enter it:

```bash
git clone https://github.com/Phat-pham99/Phat_Linux_Setup.git
cd Phat_Linux_Setup
```

Then run only what the machine needs:

```bash
./install-zsh.sh
./install-micro.sh
./install-tailscale.sh
```

Run the scripts as your normal user. They ask for `sudo` only when packages or
system services need it. Tailscale prints a browser login URL when the machine
is not connected yet.

> [!TIP]
> Read a script before running it. These are my defaults, not universal truth.

## Repo Layout

```text
.
|-- assets/               # The machine gallery
|-- home/                 # Files copied into $HOME
|   |-- .config/micro/    # Editor settings, bindings, and colorscheme
|   |-- .zshenv
|   `-- .zshrc
|-- packages/             # Plugin lists consumed by the installers
|-- install-micro.sh
|-- install-tailscale.sh
`-- install-zsh.sh
```

## House Rules

- One script, one responsibility.
- Back up existing config before replacing it.
- Keep installers safe to rerun.
- Keep credentials and machine secrets out of Git.
- Stay distro-agnostic where it is practical.
- If I have to configure it twice, it probably belongs here.

## License

Released under the [MIT License](./LICENSE).

<div align="center">

<sub>Built after enough reinstalls to finally learn the lesson.</sub>

</div>
