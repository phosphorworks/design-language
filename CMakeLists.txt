# SPDX-FileCopyrightText: 2026 Phosphor Works Team
# SPDX-License-Identifier: LGPL-2.1-or-later

cmake_minimum_required(VERSION 3.25)

project(PhosphorStorybook VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE RelWithDebInfo CACHE STRING "Build type" FORCE)
endif()

include(GNUInstallDirs)

# The presets set this to ON. The tests render each story and check the text.
option(BUILD_TESTING "Build and register the tests" OFF)
if(BUILD_TESTING)
    enable_testing()
    find_package(Python3 REQUIRED COMPONENTS Interpreter)
    add_test(NAME prose
             COMMAND Python3::Interpreter "${CMAKE_CURRENT_SOURCE_DIR}/.claude/skills/dl-write/check_prose.py" --errors)
endif()

if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    add_compile_options(-Wall -Wextra -Wpedantic -Wno-unused-parameter)
endif()

# The same minimum as the phosphor libraries, so that one checkout builds the two.
set(PHOSPHOR_DESIGN_QT_MIN 6.10)
set(QT_MIN_VERSION "${PHOSPHOR_DESIGN_QT_MIN}.0")

# ── The components ─────────────────────────────────────────────────────────
# Phosphor.Design (tokens and components) and Phosphor.Style (the Qt Quick Controls style) are in
# the phosphor-components repository. This repository is their storybook. The configure gets the
# commit that cmake/DesignDependencies.cmake pins, and the storybook loads the QML files of the two
# modules from that tree. It builds nothing of that tree, so the `standalone` preset needs only Qt.
#
# To change a component and see it at once, use a checkout: the `components` preset and the `local`
# preset load the files of ../phosphor-components.
include(cmake/DesignDependencies.cmake)
design_fetch_dependency(phosphor-components)
set(PHOSPHOR_DESIGN_COMPONENTS_DIR "${phosphor-components_SOURCE_DIR}")
foreach(module Design Style)
    string(TOLOWER "${module}" library)
    if(NOT EXISTS "${PHOSPHOR_DESIGN_COMPONENTS_DIR}/libs/phosphor-${library}/qml/Phosphor/${module}/qmldir")
        message(FATAL_ERROR
            "${PHOSPHOR_DESIGN_COMPONENTS_DIR} has no Phosphor.${module} module. This phosphor-components tree "
            "is older than the commit that cmake/DesignDependencies.cmake pins, or it is a checkout on a "
            "branch without the module.")
    endif()
endforeach()
message(STATUS "Phosphor.Design and Phosphor.Style: ${PHOSPHOR_DESIGN_COMPONENTS_DIR}")

# ── The storybook ──────────────────────────────────────────────────────────
# A development tool. It loads its QML and the QML of the two modules from source files and reloads
# when a file changes, so it does not install.

# Stories for the components that the phosphor libraries ship (Phosphor.Theme, Phosphor.Widgets).
# The first configure downloads the two commits that cmake/DesignDependencies.cmake pins, and the
# build compiles them. The `dev` preset sets this option to ON.
option(PHOSPHOR_DESIGN_WITH_PHOSPHOR
       "Build the stories of the components in phosphor-libs and phosphor-shell-libs, from the pinned commits"
       OFF)

find_package(Qt6 ${PHOSPHOR_DESIGN_QT_MIN} REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2)
qt_standard_project_setup()
add_compile_definitions(QT_NO_CAST_FROM_ASCII QT_NO_KEYWORDS)
if(PHOSPHOR_DESIGN_WITH_PHOSPHOR)
    include(cmake/DesignPhosphor.cmake)
endif()
add_subdirectory(storybook)
