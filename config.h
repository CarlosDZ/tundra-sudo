#ifndef SUDO_CONFIG_H
#define SUDO_CONFIG_H

#define CONFIGURE_ARGS "--prefix=/usr --sbindir=/usr/bin --sysconfdir=/etc --localstatedir=/var --libexecdir=/usr/libexec --enable-static-sudoers --disable-shared-libutil --disable-log-client --disable-log-server --disable-intercept --without-ldap --without-sssd --disable-nls --without-sendmail --without-lecture --with-insults=disabled --disable-python --with-pam --disable-zlib --without-noexec --with-ignore-dot --with-env-editor --enable-shell-sets-home --enable-noargs-shell --with-logfac=auth --disable-root-mailer --without-selinux --without-apparmor --enable-pie --with-rundir=/run/sudo --with-vardir=/var/lib/sudo"

#define EDITOR _PATH_VI

#define ENABLE_SUDO_PLUGIN_API 1

#define ENV_EDITOR 1

#define ENV_RESET 1

#define GETGROUPS_T gid_t

#define HAVE_ASPRINTF 1

#define HAVE_CFMAKERAW 1

#define HAVE_CLOCK_GETTIME 1

#define HAVE_ARC4RANDOM 1

#define HAVE_ARC4RANDOM_BUF 1

#define HAVE_ARC4RANDOM_UNIFORM 1

#define HAVE_CLOSEFROM 1

#define HAVE_CLOSE_RANGE 1

#define HAVE_GETENTROPY 1

#define HAVE_DECL_ERRNO 1

#define HAVE_DECL_GETDELIM 1

#define HAVE_DECL_GETDOMAINNAME 1

#define HAVE_DECL_GETRESUID 1

#define HAVE_DECL_GETUSERSHELL 1

#define HAVE_DECL_H_ERRNO 1

#define HAVE_DECL_INNETGR 1

#define HAVE_DECL_LLONG_MAX 1

#define HAVE_DECL_LLONG_MIN 1

#define HAVE_DECL_NSIG 1

#define HAVE_DECL_PATH_MAX 1

#define HAVE_DECL_SECCOMP_MODE_FILTER 1

#define HAVE_DECL_SETRESUID 1

#define HAVE_DECL_SIZE_MAX 1

#define HAVE_DECL_SSIZE_MAX 1

#define HAVE_DECL_ULLONG_MAX 1

#define HAVE_DIRENT_H 1

#define HAVE_DIRFD 1

#define HAVE_DLFCN_H 1

#define HAVE_DLOPEN 1

#define HAVE_DL_ITERATE_PHDR 1

#define HAVE_DSO_VISIBILITY 1

#define HAVE_DUP3 1

#define HAVE_ENDIAN_H 1

#define HAVE_EXECVPE 1

#define HAVE_EXPLICIT_BZERO 1

#define HAVE_FACCESSAT 1

#define HAVE_FALLTHROUGH_ATTRIBUTE 1

#define HAVE_FCHMODAT 1

#define HAVE_FCHOWNAT 1

#define HAVE_FEXECVE 1

#define HAVE_FMEMOPEN 1

#define HAVE_FNMATCH 1

#define HAVE_FREEIFADDRS 1

#define HAVE_FSEEKO 1

#define HAVE_FSTATAT 1

#define HAVE_FUTIMENS 1

#define HAVE_GETADDRINFO 1

#define HAVE_GETAUXVAL 1

#define HAVE_GETDELIM 1

#define HAVE_GETDOMAINNAME 1

#define HAVE_GETGROUPLIST 1

#define HAVE_GETGROUPS 1

#define HAVE_GETIFADDRS 1

#define HAVE_GETOPT_LONG 1

#define HAVE_GETRESUID 1

#define HAVE_GETUSERSHELL 1

#define HAVE_GETUTXID 1

#define HAVE_GLOB 1

#define HAVE_GMTIME_R 1

#define HAVE_INET_NTOP 1

#define HAVE_INET_PTON 1

#define HAVE_INNETGR 1

#define HAVE_INTTYPES_H 1

#define HAVE_ISBLANK 1

#define HAVE_KILLPG 1

#define HAVE_LINUX_CLOSE_RANGE_H 1

#define HAVE_LINUX_RANDOM_H 1

#define HAVE_LOCALTIME_R 1

#define HAVE_LOCKF 1

#define HAVE_LONG_LONG_INT 1

#define HAVE_MEMRCHR 1

#define HAVE_MKDIRAT 1

#define HAVE_NANOSLEEP 1

#define HAVE_NL_LANGINFO 1

#define HAVE_OPENAT 1

#define HAVE_OPENPTY 1

#define HAVE_PAM 1

#define HAVE_PAM_GETENVLIST 1

#define HAVE_PATHS_H 1

#define HAVE_PIPE2 1

#define HAVE_PPOLL 1

#define HAVE_PREAD 1

#define HAVE_PROCESS_VM_READV 1

#define HAVE_PTHREAD_ATFORK 1

#define HAVE_PTHREAD_H 1

#define HAVE_PTY_H 1

#define HAVE_PWRITE 1

#define HAVE_REALLOCARRAY 1

#define HAVE_REALPATH 1

#define HAVE_RENAMEAT 1

#define HAVE_SECURITY_PAM_APPL_H 1

#define HAVE_SETEUID 1

#define HAVE_SETRESUID 1

#define HAVE_SETREUID 1

#define HAVE_SIGABBREV_NP 1

#define HAVE_SIG_ATOMIC_T 1

#define HAVE_SNPRINTF 1

#define HAVE_SOCKLEN_T 1

#define HAVE_SPAWN_H 1

#define HAVE_STDBOOL_H 1

#define HAVE_STDINT_H 1

#define HAVE_STDIO_H 1

#define HAVE_STDLIB_H 1

#define HAVE_STRINGS_H 1

#define HAVE_STRING_H 1

#define HAVE_STRLCAT 1

#define HAVE_STRLCPY 1

#define HAVE_STRNDUP 1

#define HAVE_STRNLEN 1

#define HAVE_STRSIGNAL 1

#define HAVE_STRTOULL 1

#define HAVE_STRUCT_DIRENT_D_TYPE 1

#define HAVE_STRUCT_IN6_ADDR 1

#define HAVE_STRUCT_UTMP_UT_EXIT 1

#define HAVE_STRUCT_UTMP_UT_EXIT_E_TERMINATION 1

#define HAVE_STRUCT_UTMP_UT_ID 1

#define HAVE_STRUCT_UTMP_UT_PID 1

#define HAVE_STRUCT_UTMP_UT_TV 1

#define HAVE_STRUCT_UTMP_UT_TYPE 1

#define HAVE_ST_MTIM 1

#define HAVE_SYS_PROCFS_H 1

#define HAVE_SYS_SELECT_H 1

#define HAVE_SYS_STATVFS_H 1

#define HAVE_SYS_STAT_H 1

#define HAVE_SYS_SYSCALL_H 1

#define HAVE_SYS_SYSMACROS_H 1

#define HAVE_SYS_TYPES_H 1

#define HAVE_TIMEGM 1

#define HAVE_UNISTD_H 1

#define HAVE_UNLINKAT 1

#define HAVE_UNSETENV 1

#define HAVE_UNSIGNED_LONG_LONG_INT 1

#define HAVE_UTIMENSAT 1

#define HAVE_UTMPX_H 1

#define HAVE_VASPRINTF 1

#define HAVE_VA_COPY 1

#define HAVE_VSNPRINTF 1

#define HAVE_WCHAR_H 1

#define HAVE_WORDEXP 1

#define HAVE_WORDEXP_H 1

#define HAVE__BOOL 1

#define HAVE___BUILTIN_CLZ 1

#define HAVE___BUILTIN_CLZL 1

#define HAVE___FUNC__ 1

#define HAVE___PROGNAME 1

#define INCORRECT_PASSWORD "Sorry, try again."

#define IOCTL_REQ_CAST

#define LOGFAC "auth"

#define LOGGING SLOG_SYSLOG

#define LT_OBJDIR ".libs/"

#define MAILSUBJECT "*** SECURITY information for %h ***"

#define MAILTO "root"

#define MAJOR_IN_SYSMACROS 1

#define MAXLOGFILELEN 80

#define NO_LECTURE 1

#define NO_ROOT_MAILER 1

#define PACKAGE_BUGREPORT "https://bugzilla.sudo.ws/"

#define PACKAGE_NAME "sudo"

#define PACKAGE_STRING "sudo 1.9.17p2"

#define PACKAGE_TARNAME "sudo"

#define PACKAGE_URL ""

#define PACKAGE_VERSION "1.9.17p2"

#define PASSPROMPT "Password: "

#define PASSWORD_TIMEOUT 5

#define PRI_FAILURE "alert"

#define PRI_SUCCESS "notice"

#define PUTENV_CONST

#define RUNAS_DEFAULT "root"

#define SEND_MAIL_WHEN_NO_USER 1

#define SHELL_IF_NO_ARGS 1

#define SHELL_SETS_HOME 1

#define SIZEOF_ID_T 4

#define SIZEOF_LONG 8

#define SIZEOF_LONG_LONG 8

#define SIZEOF_OFF_T 8

#define SIZEOF_TIME_T 8

#define SIZEOF_UID_T 4

#define STATIC_SUDOERS_PLUGIN 1

#define STDC_HEADERS 1

#define SUDO_UMASK 0022

#define TIMEOUT 5

#define TIMESTAMP_TYPE tty

#define TRIES_FOR_PASSWORD 3

#ifndef _ALL_SOURCE
# define _ALL_SOURCE 1
#endif
#ifndef _DARWIN_C_SOURCE
# define _DARWIN_C_SOURCE 1
#endif
#ifndef __EXTENSIONS__
# define __EXTENSIONS__ 1
#endif
#ifndef _GNU_SOURCE
# define _GNU_SOURCE 1
#endif
#ifndef _HPUX_ALT_XOPEN_SOCKET_API
# define _HPUX_ALT_XOPEN_SOCKET_API 1
#endif
#ifndef _MINIX
#endif
#ifndef _NETBSD_SOURCE
# define _NETBSD_SOURCE 1
#endif
#ifndef _OPENBSD_SOURCE
# define _OPENBSD_SOURCE 1
#endif
#ifndef _POSIX_SOURCE
#endif
#ifndef _POSIX_1_SOURCE
#endif
#ifndef _POSIX_PTHREAD_SEMANTICS
# define _POSIX_PTHREAD_SEMANTICS 1
#endif
#ifndef __STDC_WANT_IEC_60559_ATTRIBS_EXT__
# define __STDC_WANT_IEC_60559_ATTRIBS_EXT__ 1
#endif
#ifndef __STDC_WANT_IEC_60559_BFP_EXT__
# define __STDC_WANT_IEC_60559_BFP_EXT__ 1
#endif
#ifndef __STDC_WANT_IEC_60559_DFP_EXT__
# define __STDC_WANT_IEC_60559_DFP_EXT__ 1
#endif
#ifndef __STDC_WANT_IEC_60559_EXT__
# define __STDC_WANT_IEC_60559_EXT__ 1
#endif
#ifndef __STDC_WANT_IEC_60559_FUNCS_EXT__
# define __STDC_WANT_IEC_60559_FUNCS_EXT__ 1
#endif
#ifndef __STDC_WANT_IEC_60559_TYPES_EXT__
# define __STDC_WANT_IEC_60559_TYPES_EXT__ 1
#endif
#ifndef __STDC_WANT_LIB_EXT2__
# define __STDC_WANT_LIB_EXT2__ 1
#endif
#ifndef __STDC_WANT_MATH_SPEC_FUNCS__
# define __STDC_WANT_MATH_SPEC_FUNCS__ 1
#endif
#ifndef _TANDEM_SOURCE
# define _TANDEM_SOURCE 1
#endif
#ifndef _XOPEN_SOURCE
#endif

#define WITHOUT_PASSWD 1

#ifndef __cplusplus
#endif

#define os_init os_init_common

#define restrict __restrict__
#if defined __SUNPRO_CC && !defined __RESTRICT && !defined __restrict__
# define _Restrict
# define __restrict__
#endif

#ifndef HAVE_SIG_ATOMIC_T
typedef int			sig_atomic_t;
#endif

#ifndef HAVE_SOCKLEN_T
typedef unsigned int		socklen_t;
#endif

#ifndef __GNUC_PREREQ__
# ifdef __GNUC__
#  define __GNUC_PREREQ__(ma, mi) \
	((__GNUC__ > (ma)) || (__GNUC__ == (ma) && __GNUC_MINOR__ >= (mi)))
# else
#  define __GNUC_PREREQ__(ma, mi)	0
# endif
#endif

#if !defined(__attribute__) && !__GNUC_PREREQ__(2, 5)
# define __attribute__(x)
#endif

#ifdef __has_c_attribute
# if __has_c_attribute(__noreturn__)
#  define sudo_noreturn		[[__noreturn__]]
# endif
#endif
#ifndef sudo_noreturn
# if __GNUC_PREREQ__(2, 5)
#  define sudo_noreturn		__attribute__((__noreturn__))
# else
#  define sudo_noreturn
# endif
#endif

#if __GNUC_PREREQ__(2, 96)
# define sudo_malloclike	__attribute__((__malloc__))
#else
# define sudo_malloclike
#endif

#if __GNUC_PREREQ__(3, 3)
# define sudo_attr_nonnull(_a)	__attribute__((__nonnull__ (_a)))
#else
# define sudo_attr_nonnull(_a)
#endif

#if __GNUC_PREREQ__(2, 7)
# define sudo_printflike(_f, _v)	__attribute__((__format__ (__printf__, _f, _v))) sudo_attr_nonnull(_f)
# define sudo_printf0like(_f, _v)	__attribute__((__format__ (__printf__, _f, _v)))
# define sudo_attr_fmt_arg(_f)		__attribute__((__format_arg__ (_f)))
#else
# define sudo_printflike(_f, _v)
# define sudo_printf0like(_f, _v)
# define sudo_attr_fmt_arg(_f)
#endif

#ifdef __has_c_attribute
# if __has_c_attribute(__fallthrough__)
# define FALLTHROUGH		[[__fallthrough__]]
# endif
#endif
#ifndef FALLTHROUGH
# if defined(HAVE_FALLTHROUGH_ATTRIBUTE)
#  define FALLTHROUGH		__attribute__((__fallthrough__))
# else
#  define FALLTHROUGH		do { } while (0)
# endif
#endif

#ifdef HAVE_DSO_VISIBILITY
# if defined(__GNUC__)
#  define sudo_dso_public __attribute__((__visibility__("default")))
# elif defined(__SUNPRO_C)
#  define sudo_dso_public __global
# else
#  define sudo_dso_public __declspec(dllexport)
# endif
#else
# define sudo_dso_public
#endif

#ifdef __svr4__
# define BSD_COMP
#endif

#ifndef _BSD_SOURCE
#endif

#ifndef _OPENBSD_SOURCE
# define _OPENBSD_SOURCE 1
#endif

#ifndef _BSD_TYPES
#endif

#ifndef _LINUX_SOURCE_COMPAT
#endif

#ifndef _DARWIN_UNLIMITED_GETGROUPS
#endif

#ifndef __USE_FIXED_PROTOTYPES__
#endif

#ifndef _XOPEN_SOURCE_EXTENDED
#endif

#ifndef _REENTRANT
#endif

#ifndef __STDC_WANT_LIB_EXT1__
#endif

#if defined(__COVERITY__) && !defined(NO_LEAKS)
# define NO_LEAKS
#endif

#endif /* SUDO_CONFIG_H */
