# The EveryScreen plugin protocol layer (src/everyscreen), the everyscreen-sim test
# harness (tools/sim) and the build settings every target shares.

# Windows 10 1809 or later: ConPTY and other newer APIs are declared.
add_library(everyscreen_options INTERFACE)
target_compile_features(everyscreen_options INTERFACE cxx_std_20)
target_compile_definitions(everyscreen_options INTERFACE
    WIN32_LEAN_AND_MEAN NOMINMAX UNICODE _UNICODE
    _WIN32_WINNT=0x0A00 WINVER=0x0A00 NTDDI_VERSION=0x0A000006)
if(MSVC)
    target_compile_options(everyscreen_options INTERFACE /W4 /permissive- /utf-8 /EHsc /Zc:__cplusplus)
else()
    target_compile_options(everyscreen_options INTERFACE -Wall -Wextra -Wno-missing-field-initializers)
    # One self-contained exe: no MinGW runtime DLLs to ship.
    target_link_options(everyscreen_options INTERFACE -static -static-libgcc -static-libstdc++)
endif()

set(EVERYSCREEN_COMMON_DIR ${CMAKE_CURRENT_LIST_DIR}/..)

add_library(everyscreen STATIC
    ${EVERYSCREEN_COMMON_DIR}/src/everyscreen/address.cpp
    ${EVERYSCREEN_COMMON_DIR}/src/everyscreen/display.cpp
    ${EVERYSCREEN_COMMON_DIR}/src/everyscreen/log.cpp
    ${EVERYSCREEN_COMMON_DIR}/src/everyscreen/plugin.cpp
    ${EVERYSCREEN_COMMON_DIR}/src/everyscreen/protocol.cpp
    ${EVERYSCREEN_COMMON_DIR}/src/everyscreen/text.cpp)
target_include_directories(everyscreen PUBLIC
    ${EVERYSCREEN_COMMON_DIR}/src
    ${EVERYSCREEN_COMMON_DIR}/third_party)
target_link_libraries(everyscreen PUBLIC everyscreen_options)

add_library(everyscreen_sim STATIC ${EVERYSCREEN_COMMON_DIR}/tools/sim/sim.cpp)
target_include_directories(everyscreen_sim PUBLIC
    ${EVERYSCREEN_COMMON_DIR}/tools/sim
    ${EVERYSCREEN_COMMON_DIR}/third_party)
target_link_libraries(everyscreen_sim PUBLIC everyscreen_options)

add_executable(everyscreen-sim ${EVERYSCREEN_COMMON_DIR}/tools/sim/main.cpp)
target_link_libraries(everyscreen-sim PRIVATE everyscreen_sim)

# A plugin executable: built for the GUI subsystem, so starting it never
# opens a console window; its redirected standard handles work as usual.
function(everyscreen_plugin_executable target)
    add_executable(${target} ${ARGN})
    target_link_libraries(${target} PRIVATE everyscreen)
    if(MSVC)
        target_link_options(${target} PRIVATE /SUBSYSTEM:WINDOWS /ENTRY:mainCRTStartup)
    else()
        target_link_options(${target} PRIVATE -mwindows)
    endif()
endfunction()

# A test program using tests/check.h, registered with ctest under a label:
# "unit" tests run anywhere, "e2e" tests need the servers ci/e2e.sh starts.
function(everyscreen_test target label)
    add_executable(${target} ${ARGN})
    target_include_directories(${target} PRIVATE ${EVERYSCREEN_COMMON_DIR}/tests)
    add_test(NAME ${target} COMMAND ${target})
    set_tests_properties(${target} PROPERTIES LABELS ${label})
endfunction()
