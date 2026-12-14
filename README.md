# tundra-sudo

sudo for Tundra OS: a fork of sudo 1.9.17p2 cut down to what one person's
laptop needs. The sudoers policy is built into the binary, authentication goes
through PAM, and it builds only for Linux with glibc. The commands and their
options are those of sudo, minus the ones listed below.

## Usage

```
sudo command               # as root
sudo -u user command       # as another user
sudo -i                    # a login shell as root
sudoedit /etc/hosts        # edit a file of root with your own editor
sudo visudo                # edit /etc/sudoers, checked before it is saved
sudo -l                    # what you may run
sudo -k                    # forget the password now
```

The manual is in the tomes of `data/tomes/`, read with tundra-tome:
`tome sudo`, `tome sudoedit`, `tome visudo` and `tome sudoers`. The man pages
of sudo are not installed: they tell of what this fork took out.

## What is not here

| Part | What happens if it is used |
|------|----------------------------|
| `-R`/`--chroot`, `--host` and `-h host` | Invalid option; `-h` is only the help |
| SELinux, AppArmor and Solaris privileges (`-r`, `-t`, `ROLE=`, `TYPE=`, `APPARMOR_PROFILE=`, `PRIVS=`) | Invalid option, or a syntax error in `sudoers` |
| Session recording (`LOG_INPUT:`, `LOG_OUTPUT:`, `Defaults log_output`, `iolog_*`), `sudoreplay` | Syntax error, or an unknown `Defaults` entry |
| Remote logs (`sudo_logsrvd`, `sudo_sendlog`, `Defaults log_servers`) | Unknown `Defaults` entry |
| Intercept and `NOEXEC` (`INTERCEPT:`, `NOEXEC:`, `Defaults intercept`, `noexec`, `log_subcmds`) | Syntax error, or an unknown `Defaults` entry |
| Plugins: `Plugin` lines in `sudo.conf`, `Defaults group_plugin`, non-Unix groups (`%:group`) | The line is ignored, an unknown `Defaults` entry, or `non-Unix groups are not supported` |
| Netgroups (`+group`) | `netgroups are not supported` |
| Mail on failed attempts (`MAIL:`, `Defaults mail*`) | Syntax error, or an unknown `Defaults` entry |
| The lecture and the insults | Unknown `Defaults` entry |
| LDAP, SSSD and `cvtsudoers` | Not built |
| Authentication other than PAM | Not built |
| Translations | Messages in English |

`visudo` refuses to save a `sudoers` with any of them.

The code of the session recording is still built in, but nothing loads it and
no setting turns it on. Taking it out would touch the core of the policy in
some forty places, and the security fixes of sudo would no longer apply there
as they are.

## Configuration

`/etc/sudoers` of Tundra:

```
Defaults use_pty
Defaults timestamp_type=tty
Defaults timestamp_timeout=60
Defaults secure_path="/usr/local/bin:/usr/bin"

root ALL=(ALL:ALL) ALL
%wheel ALL=(ALL:ALL) ALL

@includedir /etc/sudoers.d
```

The members of `wheel` give their password once per terminal, and it holds
for an hour there; another terminal asks again. Rules of your own go in
`/etc/sudoers.d`. PAM uses `/etc/pam.d/sudo`, which includes `system-auth`.
`visudo` and `sudoedit` take the editor from `SUDO_EDITOR`, `VISUAL` or
`EDITOR`, and else `/usr/bin/vi`.

## The code

The code that comes from sudo keeps its format and its comments, so that the
security fixes of sudo still apply to it: from a checkout of sudo,
`git format-patch -1 <commit>` and then `git am -3` here. The parser is
generated: after a change to `plugins/sudoers/gram.y`, `toke.l` or
`def_data.in`, `make regen` runs bison, flex and `mkdefaults` again. `make`
never does it by itself.

There is no `configure`: `config.h` and `pathnames.h` are fixed for Tundra.
`arc4random`, `getentropy` and `closefrom` are those of glibc.

## Build and install

Requires PAM and a C compiler; `make regen` also needs bison, flex and awk.

```
make
make install DESTDIR=...
```

`sudo` is installed setuid root, `sudoedit` as a link to it.

## Tests

`make check-unit` builds and runs the regression tests of sudo with ASan and
UBSan, and runs the fuzzers once over their seeds. `make check` opens each
tome with `../tundra-tome/tome` when it is there, or with `TOME`, and adds, as
root, a build of sudo that reads its `sudoers` and keeps its timestamps under
`/var/tmp/tundra-sudo-test`, with a PAM service of its own: the password, the
hour per terminal, `sudoedit`, `visudo` and the options that are gone. It needs
`setpriv`, `script` and a `/var/tmp` that allows setuid.

`make fuzz` builds the fuzzers of the policy, of `sudoers` and of `sudo.conf`
with clang and libFuzzer, and runs each for `FUZZ_TIME` seconds (60 by default)
without network. Their corpus grows in `build/fuzz/corpus`, and what breaks
them is kept in `build/fuzz/artifacts`.

## License

ISC, as sudo: see `LICENSE.md`.
