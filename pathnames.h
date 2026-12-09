#ifdef HAVE_PATHS_H
# include <paths.h>
#endif /* HAVE_PATHS_H */

#ifdef HAVE_MAILLOCK_H
# include <maillock.h>
#endif /* HAVE_MAILLOCK_H */

#ifndef _PATH_DEV
# define _PATH_DEV		"/dev/"
#endif

#ifndef _PATH_TTY
# define _PATH_TTY		_PATH_DEV "tty"
#endif

#ifndef _PATH_DEVNULL
# define _PATH_DEVNULL		_PATH_DEV "null"
#endif

#ifndef _PATH_DEFPATH
# define _PATH_DEFPATH		"/usr/bin:/bin"
#endif

#ifndef _PATH_STDPATH
# define _PATH_STDPATH		"/usr/bin:/bin:/usr/sbin:/sbin"
#endif

#if defined(_AIX) || (defined(__linux__) && !defined(HAVE_PAM))
# define _PATH_ENVIRONMENT	"/etc/environment"
#endif

#ifndef _PATH_SUDO_CONF
# define _PATH_SUDO_CONF "/etc/sudo.conf"
#endif

#ifndef _PATH_SUDOERS
# define _PATH_SUDOERS "/etc/sudoers"
#endif

#ifndef _PATH_CVTSUDOERS_CONF
# define _PATH_CVTSUDOERS_CONF "/etc/cvtsudoers.conf"
#endif

#ifndef _PATH_SUDO_LOGSRVD_CONF
# define _PATH_SUDO_LOGSRVD_CONF "/etc/sudo_logsrvd.conf"
#endif

#ifndef _PATH_SUDO_LOGSRVD_PID
# define _PATH_SUDO_LOGSRVD_PID "/run/sudo/sudo_logsrvd.pid"
#endif

#ifndef _PATH_SUDO_TIMEDIR
# define _PATH_SUDO_TIMEDIR "/run/sudo/ts"
#endif

#ifndef _PATH_SUDO_LECTURE_DIR
# define _PATH_SUDO_LECTURE_DIR "/var/lib/sudo/lectured"
#endif

#ifndef _PATH_SUDO_IO_LOGDIR
# define _PATH_SUDO_IO_LOGDIR "/var/log/sudo-io"
#endif

#ifndef _PATH_SUDO_LOGDIR
# define _PATH_SUDO_LOGDIR "/var/log"
#endif

#ifndef _PATH_SUDO_RELAY_DIR
# define _PATH_SUDO_RELAY_DIR "/var/log/sudo_logsrvd"
#endif

#ifndef _PATH_SUDO_LOGFILE
# define _PATH_SUDO_LOGFILE "/var/log/sudo.log"
#endif

#ifndef _PATH_SUDO_ADMIN_FLAG
#endif

#ifndef _PATH_SUDO_SENDMAIL
#endif

#ifndef _PATH_SUDO_INTERCEPT
#endif

#ifndef _PATH_SUDO_NOEXEC
#endif

#ifndef _PATH_SUDO_ASKPASS
# define _PATH_SUDO_ASKPASS NULL
#endif

#ifndef _PATH_SUDO_PLUGIN_DIR
# define _PATH_SUDO_PLUGIN_DIR "/usr/libexec/sudo/"
#endif

#ifndef _PATH_SUDO_DEVSEARCH
# define _PATH_SUDO_DEVSEARCH _PATH_DEV "pts:" _PATH_DEV "vt:" _PATH_DEV "term:" _PATH_DEV "zcons:" _PATH_DEV "pty:" _PATH_DEV "" 
#endif

#ifndef _PATH_SUDOERS_PLUGIN
# define _PATH_SUDOERS_PLUGIN "sudoers.so"
#endif

#ifndef _PATH_ASAN_LIB
#endif

#ifndef _PATH_VI
#endif

#ifndef _PATH_MV
# define _PATH_MV "/usr/bin/mv"
#endif

#ifndef _PATH_BSHELL
# define _PATH_BSHELL "/usr/bin/sh"
#endif

#ifndef _PATH_TMP
# define _PATH_TMP	"/tmp/"
#endif

#ifndef _PATH_VARTMP
# define _PATH_VARTMP	"/var/tmp/"
#endif

#ifndef _PATH_USRTMP
# define _PATH_USRTMP	"/usr/tmp/"
#endif

#ifndef _PATH_MAILDIR
#endif

#ifndef _PATH_UTMP
#endif

#ifndef _PATH_SUDO_SESH
# define _PATH_SUDO_SESH NULL
#endif

#ifndef _PATH_LDAP_CONF
# define _PATH_LDAP_CONF "/etc/ldap.conf"
#endif

#ifndef _PATH_LDAP_SECRET
# define _PATH_LDAP_SECRET "/etc/ldap.secret"
#endif

#ifndef _PATH_SSSD_CONF
# define _PATH_SSSD_CONF "/etc/sssd/sssd.conf"
#endif

#ifndef _PATH_SSSD_LIB
# define _PATH_SSSD_LIB ""LIBDIR""
#endif

#ifndef _PATH_NSSWITCH_CONF
# define _PATH_NSSWITCH_CONF "/etc/nsswitch.conf"
#endif

#ifndef _PATH_NETSVC_CONF
#endif

#ifndef _PATH_ZONEINFO
# define _PATH_ZONEINFO "/usr/share/zoneinfo"
#endif

#ifndef _PATH_SUDO_BSHELL
# if defined(_AIX) && defined(HAVE_PATHS_H)
#  define _PATH_SUDO_BSHELL "/usr/bin/sh"
# else
#  define _PATH_SUDO_BSHELL _PATH_BSHELL
# endif
#endif
