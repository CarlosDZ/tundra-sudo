MAKEFLAGS += --no-builtin-rules
.SUFFIXES:

CC = gcc
VERSION = $(shell grep '^version=' metapkg | cut -d= -f2)

PREFIX ?= /usr
SYSCONFDIR ?= /etc
DESTDIR ?=

CFLAGS ?= -O2 -g

TUNDRA_INC = -Iinclude -I.
TUNDRA_HARDEN = -fPIE -fvisibility=hidden -fstack-protector-strong \
                -fstack-clash-protection -fcf-protection
TUNDRA_LDHARDEN = -pie -Wl,-z,relro -Wl,-z,now -Wl,-z,noexecstack
TUNDRA_LIBS = -lpam -lpthread

TUNDRA_CONF_DEFS = -D_PATH_SUDO_CONF=\"$(SYSCONFDIR)/sudo.conf\"
TUNDRA_SUDOERS_DEFS = -DLIBDIR=\"$(PREFIX)/lib\" \
                      -DLOCALEDIR=\"$(PREFIX)/share/locale\" \
                      -D_PATH_SUDOERS=\"$(SYSCONFDIR)/sudoers\" \
                      -DSUDOERS_UID=0 -DSUDOERS_GID=0 -DSUDOERS_MODE=0440

BUILD = build
OBJ = $(BUILD)/obj
TEST_BUILD = $(BUILD)/test
TEST_OBJ = $(TEST_BUILD)/obj
UNIT_FLAGS = -g -fsanitize=address,undefined -fno-omit-frame-pointer
FUZZ_BUILD = $(BUILD)/fuzz
FUZZ_OBJ = $(FUZZ_BUILD)/obj
FUZZ_CC = clang
FUZZ_TIME = 60
FUZZ_FLAGS = -g -O1 -fno-omit-frame-pointer \
             -fsanitize=fuzzer-no-link,address,undefined

UTIL_SRCS = $(addprefix lib/util/,basename.c digest.c event.c fatal.c \
            key_val.c gethostname.c gettime.c getgrouplist.c gidlist.c \
            hexchar.c json.c lbuf.c locking.c logfac.c login_max.c logpri.c \
            mkdir_parents.c mmap_alloc.c multiarch.c parseln.c progname.c \
            rcstr.c regex.c roundup.c secure_path.c setgroups.c strsplit.c \
            strtobool.c strtoid.c strtomode.c strtonum.c sudo_conf.c \
            sudo_debug.c sudo_dso.c term.c ttyname_dev.c ttysize.c uuid.c \
            event_poll.c freezero.c pw_dup.c mktemp.c sha2.c sig2str.c \
            str2sig.c)
EVENTLOG_SRCS = $(addprefix lib/eventlog/,eventlog.c eventlog_conf.c \
                eventlog_free.c logwrap.c parse_json.c)
IOLOG_SRCS = $(addprefix lib/iolog/,iolog_close.c iolog_conf.c \
             iolog_filter.c iolog_json.c iolog_legacy.c iolog_loginfo.c \
             iolog_mkdirs.c iolog_mkdtemp.c iolog_mkpath.c iolog_nextid.c \
             iolog_open.c iolog_openat.c iolog_path.c iolog_swapids.c \
             iolog_util.c iolog_write.c)
PARSE_SRCS = $(addprefix plugins/sudoers/,alias.c b64_decode.c canon_path.c \
             defaults.c digestname.c exptilde.c filedigest.c gentime.c gram.c \
             match.c match_addr.c match_command.c match_digest.c \
             parser_warnx.c pwutil.c pwutil_impl.c redblack.c resolve_cmnd.c \
             strlist.c sudoers_debug.c timeout.c timestr.c toke.c toke_util.c)
SUDOERS_SRCS = plugins/sudoers/auth/sudo_auth.c plugins/sudoers/auth/pam.c \
               $(addprefix plugins/sudoers/,audit.c boottime.c check.c \
               check_util.c display.c editor.c env.c sudoers_hooks.c \
               env_pattern.c file.c find_path.c fmtsudoers.c gc.c goodpath.c \
               group_plugin.c interfaces.c iolog.c iolog_path_escapes.c \
               locale.c logging.c lookup.c policy.c prompt.c \
               serialize_list.c set_perms.c sethost.c starttime.c \
               strlcpy_unesc.c strvec_join.c sudo_nss.c sudoers.c \
               sudoers_cb.c sudoers_ctx_free.c timestamp.c unesc_str.c)
SUDO_SRCS = $(addprefix src/,conversation.c copy_file.c edit_open.c \
            env_hooks.c exec.c exec_common.c exec_iolog.c exec_monitor.c \
            exec_nointercept.c exec_nopty.c exec_pty.c get_pty.c hooks.c \
            limits.c load_plugins.c net_ifs.c \
            parse_args.c preserve_fds.c signal.c sudo.c sudo_edit.c \
            suspend_parent.c tgetpass.c ttyname.c utmp.c preload.c)
VISUDO_SRCS = $(addprefix plugins/sudoers/,check_aliases.c editor.c \
              find_path.c gc.c goodpath.c locale.c sethost.c stubs.c \
              sudo_printf.c sudoers_ctx_free.c visudo.c visudo_cb.c)

LIBS_OF = $(1)/libsudoers.a $(1)/libparsesudoers.a $(1)/libiolog.a \
          $(1)/libeventlog.a $(1)/libsudo_util.a

all: $(BUILD)/sudo $(BUILD)/visudo

$(OBJ)/%.o: %.c Makefile config.h pathnames.h
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) $(TUNDRA_HARDEN) $(TUNDRA_INC) -I$(<D) \
		$(DIR_DEFS) -MMD -MP -c $< -o $@

$(TEST_OBJ)/%.o: %.c Makefile config.h pathnames.h
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) $(UNIT_FLAGS) $(TUNDRA_HARDEN) $(TUNDRA_INC) \
		-I$(<D) $(DIR_DEFS) -MMD -MP -c $< -o $@

$(FUZZ_OBJ)/%.o: %.c Makefile config.h pathnames.h
	@mkdir -p $(@D)
	$(FUZZ_CC) $(CPPFLAGS) $(FUZZ_FLAGS) $(TUNDRA_INC) -I$(<D) $(DIR_DEFS) \
		-MMD -MP -c $< -o $@

OBJ_DIRS = $(OBJ) $(TEST_OBJ) $(FUZZ_OBJ)
$(OBJ_DIRS:%=%/lib/util/%.o): DIR_DEFS = -Ilib/util $(TUNDRA_CONF_DEFS) \
	-DDEFAULT_TEXT_DOMAIN=\"sudo\"
$(OBJ_DIRS:%=%/lib/eventlog/%.o): DIR_DEFS = -Ilib/eventlog
$(OBJ_DIRS:%=%/lib/iolog/%.o): DIR_DEFS = -Ilib/iolog
$(OBJ_DIRS:%=%/src/%.o): DIR_DEFS = -Isrc $(TUNDRA_CONF_DEFS) \
	-DLOCALEDIR=\"$(PREFIX)/share/locale\"
$(OBJ_DIRS:%=%/plugins/sudoers/%.o): DIR_DEFS = -Iplugins/sudoers \
	$(TUNDRA_SUDOERS_DEFS)

define archive
$(1)/$(2): $(patsubst %.c,$(1)/obj/%.o,$(3))
	$$(AR) rcsD $$@.new $$^
	mv $$@.new $$@
endef

ARCHIVES = libsudo_util.a:UTIL libeventlog.a:EVENTLOG libiolog.a:IOLOG \
           libparsesudoers.a:PARSE libsudoers.a:SUDOERS
$(foreach d,$(BUILD) $(TEST_BUILD) $(FUZZ_BUILD) $(BUILD)/sys,$(foreach a,$(ARCHIVES),$(eval $(call \
	archive,$(d),$(word 1,$(subst :, ,$(a))),$($(word 2,$(subst :, ,$(a)))_SRCS)))))

$(BUILD)/sudo: $(SUDO_SRCS:%.c=$(OBJ)/%.o) $(call LIBS_OF,$(BUILD))
	$(CC) $(CFLAGS) $(LDFLAGS) $(TUNDRA_LDHARDEN) -o $@ \
		$(SUDO_SRCS:%.c=$(OBJ)/%.o) -Wl,--start-group \
		$(call LIBS_OF,$(BUILD)) -Wl,--end-group $(TUNDRA_LIBS)

$(BUILD)/visudo: $(VISUDO_SRCS:%.c=$(OBJ)/%.o) $(BUILD)/libparsesudoers.a \
		$(BUILD)/libsudo_util.a
	$(CC) $(CFLAGS) $(LDFLAGS) $(TUNDRA_LDHARDEN) -o $@ $^ -lpthread

-include $(shell find $(BUILD) -name '*.d' 2>/dev/null)

T = $(TEST_BUILD)
TO = $(TEST_OBJ)
TLINK = $(CC) $(CFLAGS) $(UNIT_FLAGS) $(LDFLAGS) $(TUNDRA_LDHARDEN) \
        -Wl,--allow-multiple-definition

define tprog
$(1): $(2)
	@mkdir -p $$(@D)
	$$(TLINK) -o $$@ $$^ $(3)
TEST_PROGS += $(1)
endef

TEST_PROGS =

UTIL_TESTS = digest/digest_test \
             getgrouplist/getgrouplist_test hexchar/hexchar_test \
             tailq/hltq_test json/json_test mktemp/mktemp_test \
             multiarch/multiarch_test open_parent_dir/open_parent_dir_test \
             parse_gids/parse_gids_test progname/progname_test \
             regex/regex_test strsplit/strsplit_test strtofoo/strtobool_test \
             strtofoo/strtoid_test strtofoo/strtomode_test \
             strtofoo/strtonum_test uuid/uuid_test sudo_conf/conf_test \
             sudo_parseln/parseln_test
$(foreach t,$(UTIL_TESTS),$(eval $(call tprog,$(T)/lib/util/$(notdir $(t)), \
	$(TO)/lib/util/regress/$(t).o $(T)/libsudo_util.a,-lpthread)))

EL = $(TO)/lib/eventlog
$(eval $(call tprog,$(T)/lib/eventlog/check_wrap, \
	$(EL)/regress/logwrap/check_wrap.o $(EL)/logwrap.o $(T)/libsudo_util.a, \
	-lpthread))
$(eval $(call tprog,$(T)/lib/eventlog/check_parse_json, \
	$(EL)/regress/parse_json/check_parse_json.o $(EL)/parse_json.o \
	$(T)/libsudo_util.a,-lpthread))
$(foreach t,store_json_test store_sudo_test,$(eval $(call tprog, \
	$(T)/lib/eventlog/$(t),$(EL)/regress/eventlog_store/$(t).o \
	$(T)/libeventlog.a $(T)/libsudo_util.a,-lpthread)))

IOLOG_TESTS = iolog_mkpath/check_iolog_mkpath iolog_path/check_iolog_path
$(foreach t,$(IOLOG_TESTS),$(eval $(call tprog,$(T)/lib/iolog/$(notdir $(t)), \
	$(TO)/lib/iolog/regress/$(t).o $(T)/libiolog.a $(T)/libeventlog.a \
	$(T)/libsudo_util.a,-lpthread)))

SO = $(TO)/plugins/sudoers
SR = $(SO)/regress
sudoers_test = $(call tprog,$(T)/plugins/sudoers/$(1),$(SR)/$(strip $(2)).o \
               $(patsubst %,$(SO)/%.o,$(3)) $(4) $(T)/libsudo_util.a,-lpthread)
$(eval $(call sudoers_test,check_addr,parser/check_addr,interfaces \
	match_addr sudoers_debug sudo_printf))
$(eval $(call sudoers_test,check_base64,parser/check_base64,b64_decode \
	b64_encode sudoers_debug))
$(eval $(call sudoers_test,check_digest,parser/check_digest,filedigest \
	digestname sudoers_debug))
$(eval $(call sudoers_test,check_editor,editor/check_editor,gc editor \
	sudoers_debug))
$(eval $(call sudoers_test,check_env_pattern,env_match/check_env_pattern, \
	env_pattern sudoers_debug))
$(eval $(call sudoers_test,check_exptilde,exptilde/check_exptilde,exptilde \
	pwutil pwutil_impl redblack sudoers_debug))
$(eval $(call sudoers_test,check_fill,parser/check_fill,toke_util \
	sudoers_debug))
$(eval $(call sudoers_test,check_gentime,parser/check_gentime,gentime \
	sudoers_debug))
$(eval $(call sudoers_test,check_serialize_list, \
	serialize_list/check_serialize_list,serialize_list sudoers_debug))
$(eval $(call sudoers_test,check_starttime,starttime/check_starttime, \
	starttime sudoers_debug))
$(eval $(call sudoers_test,check_unesc,unescape/check_unesc,strlcpy_unesc \
	strvec_join sudoers_debug unesc_str))

TESTSUDOERS_OBJS = $(patsubst %,$(SO)/%.o,check_util fmtsudoers \
                   fmtsudoers_cvt group_plugin interfaces locale lookup \
                   sethost sudo_printf sudoers_ctx_free testsudoers \
                   testsudoers_pwutil tsgetgrpw tsgetusershell) \
                   $(TO)/src/net_ifs.o
$(SO)/tsgetusershell.o: lib/util/getusershell.c Makefile config.h pathnames.h
	@mkdir -p $(@D)
	{ printf '#define TESTSUDOERS\n\n'; \
	  sed 's/^sudo_/testsudoers_/' $<; } >$(@D)/tsgetusershell.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(UNIT_FLAGS) $(TUNDRA_HARDEN) $(TUNDRA_INC) \
		-Iplugins/sudoers $(TUNDRA_SUDOERS_DEFS) -c $(@D)/tsgetusershell.c \
		-o $@

$(eval $(call tprog,$(T)/plugins/sudoers/testsudoers,$(TESTSUDOERS_OBJS) \
	$(T)/libparsesudoers.a $(T)/libsudo_util.a,-lpam -lpthread))
$(eval $(call tprog,$(T)/plugins/sudoers/visudo,$(VISUDO_SRCS:%.c=$(TO)/%.o) \
	$(T)/libparsesudoers.a $(T)/libsudo_util.a,-lpthread))

$(eval $(call tprog,$(T)/src/check_net_ifs, \
	$(TO)/src/regress/net_ifs/check_net_ifs.o $(TO)/src/net_ifs.o \
	$(T)/libsudo_util.a,-lpthread))
$(eval $(call tprog,$(T)/src/check_ttyname, \
	$(TO)/src/regress/ttyname/check_ttyname.o $(TO)/src/ttyname.o \
	$(T)/libsudo_util.a,-lpthread))

SR_FUZZ = plugins/sudoers/regress/fuzz
FUZZ_SUDO_CONF_SRCS = lib/util/regress/fuzz/fuzz_sudo_conf.c
FUZZ_SUDOERS_SRCS = $(addprefix plugins/sudoers/,check_aliases.c display.c \
                    fmtsudoers.c locale.c lookup.c sudoers_ctx_free.c) \
                    $(SR_FUZZ)/fuzz_stubs.c $(SR_FUZZ)/fuzz_sudoers.c
FUZZ_POLICY_SRCS = $(addprefix plugins/sudoers/,editor.c env.c env_pattern.c \
                   gc.c iolog_path_escapes.c locale.c policy.c sethost.c \
                   serialize_list.c strlcpy_unesc.c strvec_join.c sudoers.c \
                   sudoers_cb.c sudoers_ctx_free.c sudoers_hooks.c) \
                   $(SR_FUZZ)/fuzz_stubs.c $(SR_FUZZ)/fuzz_policy.c
FUZZ_LIBS_sudo_conf = libsudo_util.a
FUZZ_LIBS_sudoers = libparsesudoers.a libsudo_util.a
FUZZ_LIBS_policy = libsudoers.a libparsesudoers.a libiolog.a libeventlog.a \
                   libsudo_util.a
FUZZERS = sudo_conf sudoers policy
FUZZ_SRCS_sudo_conf = $(FUZZ_SUDO_CONF_SRCS)
FUZZ_SRCS_sudoers = $(FUZZ_SUDOERS_SRCS)
FUZZ_SRCS_policy = $(FUZZ_POLICY_SRCS)

define tfuzz
$(T)/fuzz/fuzz_$(1): $(FUZZ_SRCS_$(1):%.c=$(TO)/%.o) \
		$(TO)/lib/fuzzstub/fuzzstub.o $(FUZZ_LIBS_$(1):%=$(T)/%)
	@mkdir -p $$(@D)
	$$(TLINK) -o $$@ $(FUZZ_SRCS_$(1):%.c=$(TO)/%.o) \
		$(TO)/lib/fuzzstub/fuzzstub.o -Wl,--start-group \
		$(FUZZ_LIBS_$(1):%=$(T)/%) -Wl,--end-group -lpam -lpthread
TEST_PROGS += $(T)/fuzz/fuzz_$(1)
endef
$(foreach f,$(FUZZERS),$(eval $(call tfuzz,$(f))))

define fuzzer
$(FUZZ_BUILD)/fuzz_$(1): $(FUZZ_SRCS_$(1):%.c=$(FUZZ_OBJ)/%.o) \
		$(FUZZ_LIBS_$(1):%=$(FUZZ_BUILD)/%)
	$$(FUZZ_CC) -g -fsanitize=fuzzer,address,undefined -o $$@ \
		$(FUZZ_SRCS_$(1):%.c=$(FUZZ_OBJ)/%.o) -Wl,--start-group \
		$(FUZZ_LIBS_$(1):%=$(FUZZ_BUILD)/%) -Wl,--end-group -lpam -lpthread
endef
$(foreach f,$(FUZZERS),$(eval $(call fuzzer,$(f))))

fuzz: $(FUZZERS:%=$(FUZZ_BUILD)/fuzz_%)
	sh tests/fuzz.sh $(FUZZ_BUILD) $(FUZZ_TIME)

$(T)/%/regress/harness: %/regress/harness.in
	@mkdir -p $(@D)
	sed -e 's|@abs_srcdir@|$(CURDIR)/$*/regress|' \
	    -e 's|@abs_builddir@|$(CURDIR)/$(T)/$*/regress|' \
	    -e 's|@SHELL@|/bin/sh|' -e 's|@JQ@|:|' $< >$@

TEST_PROGS += $(T)/lib/util/regress/harness \
              $(T)/plugins/sudoers/regress/harness

check-unit: $(TEST_PROGS)
	@env -u LANG -u LANGUAGE LC_ALL=C TEST_BUILD=$(CURDIR)/$(T) \
		sh tests/regress.sh

SUDOERS = plugins/sudoers

regen:
	cd $(SUDOERS) && flex toke.l && { cat prologue; sed \
	    -e 's/^\(#line .*\) "lex\.sudoers\.c"/\1 "toke.c"/' \
	    -e 's:/\* *FALLTHROUGH *\*/:FALLTHROUGH;:' lex.sudoers.c; } \
	    >toke.c && rm -f lex.sudoers.c
	cd $(SUDOERS) && bison -y -d -p sudoers gram.y && { cat prologue; sed \
	    -e 's/^\(#line .*\) "y\.tab\.c"/\1 "gram.c"/' \
	    -e '/^# *include <limits.h>/{N;s/__STDC_VERSION__ && 199901 <= __STDC_VERSION__/HAVE_STDINT_H/;}' \
	    y.tab.c; } >gram.c && sed \
	    -e 's/^\(#line .*\) "y\.tab\.h"/\1 "gram.h"/' y.tab.h >gram.h && \
	    rm -f y.tab.c y.tab.h
	cd $(SUDOERS) && AWK=awk sh mkdefaults -o def_data def_data.in

SYS_BUILD = $(BUILD)/sys
SYS_OBJ = $(SYS_BUILD)/obj
SYS_ROOT = /var/tmp/tundra-sudo-test

$(SYS_OBJ)/%.o: %.c Makefile config.h pathnames.h
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) $(TUNDRA_HARDEN) $(TUNDRA_INC) -I$(<D) \
		$(DIR_DEFS) -D_PATH_SUDO_TIMEDIR=\"$(SYS_ROOT)/ts\" -MMD -MP \
		-c $< -o $@

$(SYS_OBJ)/%.o: SYSCONFDIR = $(SYS_ROOT)
$(SYS_OBJ)/lib/util/%.o: DIR_DEFS = -Ilib/util $(TUNDRA_CONF_DEFS) \
	-DDEFAULT_TEXT_DOMAIN=\"sudo\"
$(SYS_OBJ)/lib/eventlog/%.o: DIR_DEFS = -Ilib/eventlog
$(SYS_OBJ)/lib/iolog/%.o: DIR_DEFS = -Ilib/iolog
$(SYS_OBJ)/src/%.o: DIR_DEFS = -Isrc $(TUNDRA_CONF_DEFS) \
	-DLOCALEDIR=\"$(PREFIX)/share/locale\"
$(SYS_OBJ)/plugins/sudoers/%.o: DIR_DEFS = -Iplugins/sudoers \
	$(TUNDRA_SUDOERS_DEFS)

$(SYS_BUILD)/sudo: $(SUDO_SRCS:%.c=$(SYS_OBJ)/%.o) $(call LIBS_OF,$(SYS_BUILD))
	$(CC) $(CFLAGS) $(LDFLAGS) $(TUNDRA_LDHARDEN) -o $@ \
		$(SUDO_SRCS:%.c=$(SYS_OBJ)/%.o) -Wl,--start-group \
		$(call LIBS_OF,$(SYS_BUILD)) -Wl,--end-group $(TUNDRA_LIBS)

$(SYS_BUILD)/visudo: $(VISUDO_SRCS:%.c=$(SYS_OBJ)/%.o) \
		$(SYS_BUILD)/libparsesudoers.a $(SYS_BUILD)/libsudo_util.a
	$(CC) $(CFLAGS) $(LDFLAGS) $(TUNDRA_LDHARDEN) -o $@ $^ -lpthread

check: all check-unit $(SYS_BUILD)/sudo $(SYS_BUILD)/visudo
	@sh tests/tomes.sh
	@sh tests/sys/run.sh $(SYS_ROOT)

install: all
	install -Dm4755 $(BUILD)/sudo $(DESTDIR)$(PREFIX)/bin/sudo
	ln -sf sudo $(DESTDIR)$(PREFIX)/bin/sudoedit
	install -Dm755 $(BUILD)/visudo $(DESTDIR)$(PREFIX)/bin/visudo
	install -Dm440 data/sudoers $(DESTDIR)$(SYSCONFDIR)/sudoers
	install -dm750 $(DESTDIR)$(SYSCONFDIR)/sudoers.d
	install -Dm644 data/sudo.pam $(DESTDIR)$(SYSCONFDIR)/pam.d/sudo
	install -Dm644 -t $(DESTDIR)$(PREFIX)/share/tundra/tome data/tomes/*.tome
	install -Dm644 LICENSE.md \
		$(DESTDIR)$(PREFIX)/share/licenses/tundra-sudo/LICENSE.md

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/sudo $(DESTDIR)$(PREFIX)/bin/sudoedit \
		$(DESTDIR)$(PREFIX)/bin/visudo
	rm -f $(patsubst data/tomes/%,$(DESTDIR)$(PREFIX)/share/tundra/tome/%,$(wildcard data/tomes/*.tome))
	rm -rf $(DESTDIR)$(PREFIX)/share/licenses/tundra-sudo

clean:
	rm -rf $(BUILD)

.PHONY: all check check-unit clean regen fuzz install uninstall
