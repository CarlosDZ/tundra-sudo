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
                      -D_PATH_CVTSUDOERS_CONF=\"$(SYSCONFDIR)/cvtsudoers.conf\" \
                      -DSUDOERS_UID=0 -DSUDOERS_GID=0 -DSUDOERS_MODE=0440

BUILD = build
OBJ = $(BUILD)/obj
TEST_BUILD = $(BUILD)/test
TEST_OBJ = $(TEST_BUILD)/obj
UNIT_FLAGS = -g -fsanitize=address,undefined -fno-omit-frame-pointer

UTIL_SRCS = $(addprefix lib/util/,basename.c digest.c event.c fatal.c \
            key_val.c gethostname.c gettime.c getgrouplist.c gidlist.c \
            hexchar.c json.c lbuf.c locking.c logfac.c login_max.c logpri.c \
            mkdir_parents.c mmap_alloc.c multiarch.c parseln.c progname.c \
            rcstr.c regex.c roundup.c secure_path.c setgroups.c strsplit.c \
            strtobool.c strtoid.c strtomode.c strtonum.c sudo_conf.c \
            sudo_debug.c sudo_dso.c term.c ttyname_dev.c ttysize.c uuid.c \
            event_poll.c arc4random.c arc4random_uniform.c getentropy.c \
            freezero.c pw_dup.c closefrom.c mktemp.c sha2.c sig2str.c \
            str2sig.c)
EVENTLOG_SRCS = $(addprefix lib/eventlog/,eventlog.c eventlog_conf.c \
                eventlog_free.c logwrap.c parse_json.c)
IOLOG_SRCS = $(addprefix lib/iolog/,host_port.c hostcheck.c \
             iolog_clearerr.c iolog_close.c iolog_conf.c iolog_eof.c \
             iolog_filter.c iolog_flush.c iolog_gets.c iolog_json.c \
             iolog_legacy.c iolog_loginfo.c iolog_mkdirs.c iolog_mkdtemp.c \
             iolog_mkpath.c iolog_nextid.c iolog_open.c iolog_openat.c \
             iolog_path.c iolog_read.c iolog_seek.c iolog_swapids.c \
             iolog_timing.c iolog_util.c iolog_write.c)
PROTOBUF_SRCS = lib/protobuf-c/protobuf-c.c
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
               locale.c log_client.c logging.c lookup.c policy.c prompt.c \
               serialize_list.c set_perms.c sethost.c starttime.c \
               strlcpy_unesc.c strvec_join.c sudo_nss.c sudoers.c \
               sudoers_cb.c sudoers_ctx_free.c timestamp.c unesc_str.c)
SUDO_SRCS = $(addprefix src/,conversation.c copy_file.c edit_open.c \
            env_hooks.c exec.c exec_common.c exec_intercept.c exec_iolog.c \
            exec_monitor.c exec_nopty.c exec_preload.c exec_ptrace.c \
            exec_pty.c get_pty.c hooks.c limits.c load_plugins.c net_ifs.c \
            parse_args.c preserve_fds.c signal.c sudo.c sudo_edit.c \
            suspend_parent.c tgetpass.c ttyname.c utmp.c preload.c)
VISUDO_SRCS = $(addprefix plugins/sudoers/,check_aliases.c editor.c \
              find_path.c gc.c goodpath.c locale.c sethost.c stubs.c \
              sudo_printf.c sudoers_ctx_free.c visudo.c visudo_cb.c)

LIBS_OF = $(1)/libsudoers.a $(1)/libparsesudoers.a $(1)/libiolog.a \
          $(1)/libeventlog.a $(1)/libprotobuf.a $(1)/libsudo_util.a

all: $(BUILD)/sudo $(BUILD)/visudo

$(OBJ)/%.o: %.c Makefile config.h pathnames.h
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) $(TUNDRA_HARDEN) $(TUNDRA_INC) -I$(<D) \
		$(DIR_DEFS) -MMD -MP -c $< -o $@

$(TEST_OBJ)/%.o: %.c Makefile config.h pathnames.h
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) $(UNIT_FLAGS) $(TUNDRA_HARDEN) $(TUNDRA_INC) \
		-I$(<D) $(DIR_DEFS) -MMD -MP -c $< -o $@

$(OBJ)/lib/util/%.o $(TEST_OBJ)/lib/util/%.o: DIR_DEFS = -Ilib/util \
	$(TUNDRA_CONF_DEFS) -DDEFAULT_TEXT_DOMAIN=\"sudo\"
$(OBJ)/lib/eventlog/%.o $(TEST_OBJ)/lib/eventlog/%.o: DIR_DEFS = -Ilib/eventlog
$(OBJ)/lib/iolog/%.o $(TEST_OBJ)/lib/iolog/%.o: DIR_DEFS = -Ilib/iolog
$(OBJ)/src/%.o $(TEST_OBJ)/src/%.o: DIR_DEFS = -Isrc $(TUNDRA_CONF_DEFS) \
	-DLOCALEDIR=\"$(PREFIX)/share/locale\"
$(OBJ)/plugins/sudoers/%.o $(TEST_OBJ)/plugins/sudoers/%.o: \
	DIR_DEFS = -Iplugins/sudoers $(TUNDRA_SUDOERS_DEFS)

define archive
$(1)/$(2): $(patsubst %.c,$(1)/obj/%.o,$(3))
	$$(AR) rcsD $$@.new $$^
	mv $$@.new $$@
endef

ARCHIVES = libsudo_util.a:UTIL libeventlog.a:EVENTLOG libiolog.a:IOLOG \
           libprotobuf.a:PROTOBUF libparsesudoers.a:PARSE libsudoers.a:SUDOERS
$(foreach d,$(BUILD) $(TEST_BUILD),$(foreach a,$(ARCHIVES),$(eval $(call \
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

UTIL_TESTS = closefrom/closefrom_test digest/digest_test \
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

IOLOG_TESTS = iolog_filter/check_iolog_filter iolog_mkpath/check_iolog_mkpath \
              iolog_path/check_iolog_path iolog_timing/check_iolog_timing \
              host_port/host_port_test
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
$(eval $(call sudoers_test,check_iolog_plugin,iolog_plugin/check_iolog_plugin, \
	iolog log_client locale pwutil pwutil_impl redblack strlist \
	sudoers_debug unesc_str,$(T)/libiolog.a $(T)/libeventlog.a))

TESTSUDOERS_OBJS = $(patsubst %,$(SO)/%.o,check_util fmtsudoers \
                   fmtsudoers_cvt group_plugin interfaces ldap_util locale \
                   lookup parse_ldif sethost sudo_printf sudoers_ctx_free \
                   testsudoers testsudoers_pwutil tsgetgrpw tsgetusershell) \
                   $(TO)/src/net_ifs.o
CVTSUDOERS_OBJS = $(patsubst %,$(SO)/%.o,b64_encode cvtsudoers \
                  cvtsudoers_csv cvtsudoers_json cvtsudoers_ldif \
                  cvtsudoers_merge cvtsudoers_pwutil fmtsudoers \
                  fmtsudoers_cvt ldap_util locale parse_ldif sethost stubs \
                  sudo_printf sudoers_ctx_free testsudoers_pwutil tsgetgrpw \
                  tsgetusershell)
$(SO)/tsgetusershell.o: lib/util/getusershell.c Makefile config.h pathnames.h
	@mkdir -p $(@D)
	{ printf '#define TESTSUDOERS\n\n'; \
	  sed 's/^sudo_/testsudoers_/' $<; } >$(@D)/tsgetusershell.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $(UNIT_FLAGS) $(TUNDRA_HARDEN) $(TUNDRA_INC) \
		-Iplugins/sudoers $(TUNDRA_SUDOERS_DEFS) -c $(@D)/tsgetusershell.c \
		-o $@

$(eval $(call tprog,$(T)/plugins/sudoers/testsudoers,$(TESTSUDOERS_OBJS) \
	$(T)/libparsesudoers.a $(T)/libsudo_util.a,-lpam -lpthread))
$(eval $(call tprog,$(T)/plugins/sudoers/cvtsudoers,$(CVTSUDOERS_OBJS) \
	$(T)/libparsesudoers.a $(T)/libsudo_util.a,-lpthread))
$(eval $(call tprog,$(T)/plugins/sudoers/visudo,$(VISUDO_SRCS:%.c=$(TO)/%.o) \
	$(T)/libparsesudoers.a $(T)/libsudo_util.a,-lpthread))

$(eval $(call tprog,$(T)/src/check_net_ifs, \
	$(TO)/src/regress/net_ifs/check_net_ifs.o $(TO)/src/net_ifs.o \
	$(T)/libsudo_util.a,-lpthread))
$(eval $(call tprog,$(T)/src/check_ttyname, \
	$(TO)/src/regress/ttyname/check_ttyname.o $(TO)/src/ttyname.o \
	$(T)/libsudo_util.a,-lpthread))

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

check: check-unit

clean:
	rm -rf $(BUILD)

.PHONY: all check check-unit clean regen
