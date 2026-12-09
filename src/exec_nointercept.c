#include <config.h>

#include <sys/types.h>

#include <sudo.h>
#include <sudo_exec.h>

void *
intercept_setup(int fd, struct sudo_event_base *evbase,
    const struct command_details *details)
{
    return NULL;
}

void
intercept_cleanup(struct exec_closure *ec)
{
}

bool
exec_ptrace_stopped(pid_t pid, int status, void *intercept)
{
    return true;
}

int
exec_ptrace_seize(pid_t child)
{
    return true;
}

bool
exec_ptrace_intercept_supported(void)
{
    return false;
}

bool
exec_ptrace_subcmds_supported(void)
{
    return false;
}

void
exec_ptrace_fix_flags(struct command_details *details)
{
    CLR(details->flags, CD_USE_PTRACE);
}
