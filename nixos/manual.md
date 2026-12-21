# everything not decalaritve

either their files, or installation is not decalaritve:

- freebuff (distrobox)
- odysseus (distrobox)
- opencode (distrobox)
- open-webui (distrobox)
- mcpo (distrobox)
- mcp-shell (distrobox)
- openclaude (distrobox)
- searxng (docker)
- pattn (distrobox)
- prismlauncher instances
- freetube
- ssh keys
- kdenlive (flatpak)
- voicestudio (distrobox)
- [tscap](https://github.com/francozanardi/tscaps) (docker)
- Syntaxia (docker)
- withoutbg (docker)
- [Sammie-Roto-2](https://github.com/Zarxrax/Sammie-Roto-2) (distrobox):
    run `sed -i 's/\r$//' run_sammie.sh install.sh` to fix possible script errors

i use distrobox containers with setup hooks to manage these.

ai tool usually need a mutable environment to work correctly.

packaging most vpns is too hard and incovenient.

---

note: maybe i'll write a script to do all the file backups automatically