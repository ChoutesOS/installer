# SPDX-License-Identifier: GPL-3.0-or-later
# C++ QML plugin for org.choutes.setup: NDJSON bridge to /usr/libexec/choutes-installer-daemon.
find_package(Qt6 6.8 REQUIRED COMPONENTS Core Qml)

add_library(choutessetupbridge_core STATIC
    installerdaemonbridge.h
    installerdaemonbridge.cpp
)
set_target_properties(choutessetupbridge_core PROPERTIES POSITION_INDEPENDENT_CODE ON)
target_link_libraries(choutessetupbridge_core PUBLIC Qt6::Core)
target_include_directories(choutessetupbridge_core PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")

add_library(choutessetupplugin MODULE plugin.cpp)
set_target_properties(choutessetupplugin PROPERTIES
    OUTPUT_NAME "choutessetupplugin"
    PREFIX "lib"
)
target_link_libraries(choutessetupplugin PRIVATE choutessetupbridge_core Qt6::Core Qt6::Qml)

# Staged under a fixed path inside stage/ so packaging/choutes-paths maps it
# into usr/lib/qt6/qml/org/choutes/setup/libchoutessetupplugin.so.
install(TARGETS choutessetupplugin
    LIBRARY DESTINATION lib/choutes-setup-plugin
)

if(BUILD_TESTING)
    find_package(Qt6 6.8 REQUIRED COMPONENTS Test)
    add_executable(tst_installer_bridge tst_installer_bridge.cpp)
    target_link_libraries(tst_installer_bridge PRIVATE choutessetupbridge_core Qt6::Core Qt6::Test)
    target_compile_definitions(tst_installer_bridge PRIVATE
        CHOUTES_RELEASE_DAEMON_PATH="${CMAKE_SOURCE_DIR}/backend/target/release/choutes-installer-daemon"
    )
    add_test(NAME installer-daemon-bridge COMMAND tst_installer_bridge)
endif()
