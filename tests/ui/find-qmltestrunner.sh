# Sourced, not run. Sets QMLTESTRUNNER, or exits 77 (ctest's skip code,
# which tools/choutes-tests honours as a named skip with the last line as the
# reason).
#
# The installer's own package build has to find the runner without the ui
# repository checked out.
#
# The runner is in /usr/lib/qt6/bin, which is NOT on PATH, and a
# qmltestrunner on PATH may be a Qt 5 wrapper that cannot run at all. Hence:
# the Qt 6 directories FIRST, PATH last, and every candidate is PROVED to
# work -- `-help` exits 0 on the real runner and 1 on a wrapper. Existing
# and being executable is not the same as working.
CHOUTES_QT_BIN_DIRS_DEFAULT="/usr/lib/qt6/bin /usr/lib/x86_64-linux-gnu/qt6/bin
/usr/lib/aarch64-linux-gnu/qt6/bin /usr/lib64/qt6/bin /usr/local/lib/qt6/bin"

choutes_qmltestrunner_works() {
    [ -x "$1" ] || return 1
    QT_QPA_PLATFORM=offscreen "$1" -help >/dev/null 2>&1
}

choutes_find_qmltestrunner() {
    if [ -n "${QMLTESTRUNNER:-}" ]; then
        choutes_qmltestrunner_works "$QMLTESTRUNNER" && return 0
        QMLTESTRUNNER=
    fi
    for _d in ${CHOUTES_QT_BIN_DIRS-$CHOUTES_QT_BIN_DIRS_DEFAULT}; do
        if choutes_qmltestrunner_works "$_d/qmltestrunner"; then
            QMLTESTRUNNER=$_d/qmltestrunner; return 0
        fi
    done
    if command -v qmake6 >/dev/null 2>&1; then
        for _q in QT_INSTALL_LIBEXECS QT_INSTALL_BINS; do
            _d=$(qmake6 -query "$_q" 2>/dev/null) || _d=
            if [ -n "$_d" ] && choutes_qmltestrunner_works "$_d/qmltestrunner"; then
                QMLTESTRUNNER=$_d/qmltestrunner; return 0
            fi
        done
    fi
    _d=$(command -v qmltestrunner 2>/dev/null) || _d=
    if [ -n "$_d" ] && choutes_qmltestrunner_works "$_d"; then
        QMLTESTRUNNER=$_d; return 0
    fi
    echo "no working qmltestrunner (looked in the Qt 6 bin directories, at"
    echo "what qmake6 reports, and on PATH; a candidate must answer -help)"
    exit 77
}
