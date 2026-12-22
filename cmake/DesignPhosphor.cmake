# SPDX-FileCopyrightText: 2026 Phosphor Works Team
# SPDX-License-Identifier: LGPL-2.1-or-later
#
# Adds the components that the phosphor libraries ship to the storybook, so that the user can
# compare them with the components of this repository.
#
# Only the storybook uses this file. The library (qml/) must not depend on a phosphor library,
# because the phosphor libraries will depend on the library.
#
# The libraries come from the two commits that cmake/DesignDependencies.cmake pins: one of
# phosphor-libs and one of phosphor-shell-libs. That file tells how to build a local checkout in
# place of a pin, for example to show a branch that is not merged.

include("${CMAKE_CURRENT_LIST_DIR}/DesignDependencies.cmake")

design_fetch_dependency(phosphor-libs)
design_fetch_dependency(phosphor-shell-libs)

# The install rules of the phosphor libraries are for a system install of phosphor. This build
# installs none of their files.
macro(install)
    if(NOT PHOSPHOR_DESIGN_INSIDE_PHOSPHOR)
        _install(${ARGN})
    endif()
endmacro()

# Adds libraries of one repository in the given sequence. A library that calls find_package() for
# a different library uses the target in this build only if that target exists. Thus the sequence
# is the dependency sequence.
function(design_add_phosphor_libs repository)
    # The test suites of the phosphor libraries are not part of this build.
    set(BUILD_TESTING OFF)
    set(PHOSPHOR_DESIGN_INSIDE_PHOSPHOR ON)
    set(tree "${${repository}_SOURCE_DIR}")
    foreach(lib IN LISTS ARGN)
        if(NOT EXISTS "${tree}/libs/${lib}/CMakeLists.txt")
            message(FATAL_ERROR
                "${tree} has no ${lib}. This ${repository} tree is older than the commit that "
                "cmake/DesignDependencies.cmake pins.")
        endif()
        add_subdirectory("${tree}/libs/${lib}" "${CMAKE_BINARY_DIR}/phosphor/${lib}" EXCLUDE_FROM_ALL)
    endforeach()
endfunction()

# The pins of the archives that some phosphor libraries download. Include the module at the top
# scope, because its list is a directory variable. It loads no second CPM: DesignDependencies.cmake
# loaded one.
if(NOT EXISTS "${phosphor-libs_SOURCE_DIR}/cmake/PhosphorDependencies.cmake")
    message(FATAL_ERROR
        "${phosphor-libs_SOURCE_DIR}/cmake/PhosphorDependencies.cmake not found. This phosphor-libs tree is "
        "older than the commit that cmake/DesignDependencies.cmake pins.")
endif()
include("${phosphor-libs_SOURCE_DIR}/cmake/PhosphorDependencies.cmake")

# phosphor-wayland compiles generated Wayland protocol sources, and these are C. Without the C
# language, CMake ignores them with no message, and the link fails.
enable_language(C)

set(QT_SILENCE_MISSING_DEPENDENCY_TARGET_WARNING ON)
find_package(Qt6 ${PHOSPHOR_DESIGN_QT_MIN} REQUIRED COMPONENTS ShaderTools QuickShapes Svg DBus WaylandClient)

# Phosphor.Widgets needs Phosphor.Theme, org.phosphor.animation and the window identity of
# phosphor-identity. phosphor-paths comes first, because the storybook calls it in main(). The
# animation library needs the six libraries after it. phosphor-dbus and phosphor-protocol supply
# the D-Bus types that phosphor-shell-dashboard links.
design_add_phosphor_libs(phosphor-libs
    phosphor-paths
    phosphor-fsloader
    phosphor-registry
    phosphor-shaders
    phosphor-rendering
    phosphor-wayland
    phosphor-layer
    phosphor-animation
    phosphor-identity
    phosphor-audio
    phosphor-dbus
    phosphor-protocol
)
# The phosphor-shell-libs libraries install their QML packages with a helper of the repository root,
# which this build does not add.
if(NOT EXISTS "${phosphor-shell-libs_SOURCE_DIR}/cmake/PhosphorShellLibsQml.cmake")
    message(FATAL_ERROR
        "${phosphor-shell-libs_SOURCE_DIR}/cmake/PhosphorShellLibsQml.cmake not found. This phosphor-shell-libs tree "
        "is older than the commit that cmake/DesignDependencies.cmake pins.")
endif()
include("${phosphor-shell-libs_SOURCE_DIR}/cmake/PhosphorShellLibsQml.cmake")
# Sequence matches the dependency order: theme and widgets first, notifications before bar
# (bar depends on Phosphor.Notifications), then the remaining shell UI modules.
design_add_phosphor_libs(phosphor-shell-libs
    phosphor-theme
    phosphor-shell-widgets
    phosphor-shell-osd
    phosphor-shell-notifications
    phosphor-shell-control-center
    phosphor-shell-launcher
    phosphor-shell-bar
    phosphor-shell-power
    phosphor-shell-dashboard
    phosphor-shell-picker
    phosphor-shell-polkit
    phosphor-shell-lock
)

# Phosphor.Components lives beside Phosphor.Design in the phosphor-components tree and contains
# only QML and JavaScript files. Three of its types import org.phosphor.animation, so its stories
# load only in the phosphor build. Its directory has no checked-in qmldir because its own CMake
# builds a static QML module that links PhosphorDesignQml. Building that target here would compile
# Phosphor.Design into resources, disable live reload, and load DesktopAppearance. Prepare a
# source-backed import directory with symlinks and a generated qmldir instead.
set(_design_components_qml_src "${PHOSPHOR_DESIGN_COMPONENTS_DIR}/libs/phosphor-components/qml/Phosphor/Components")
if(NOT IS_DIRECTORY "${_design_components_qml_src}")
    message(FATAL_ERROR
        "${PHOSPHOR_DESIGN_COMPONENTS_DIR} has no Phosphor.Components module. This phosphor-components tree "
        "is older than the commit that cmake/DesignDependencies.cmake pins.")
endif()
if(EXISTS "${_design_components_qml_src}/qmldir")
    set(PHOSPHOR_DESIGN_COMPONENTS_QML_IMPORT_DIR "${PHOSPHOR_DESIGN_COMPONENTS_DIR}/libs/phosphor-components/qml")
else()
    set(PHOSPHOR_DESIGN_COMPONENTS_QML_IMPORT_DIR "${CMAKE_BINARY_DIR}/qml-imports")
    set(_design_components_stage "${PHOSPHOR_DESIGN_COMPONENTS_QML_IMPORT_DIR}/Phosphor/Components")
    file(MAKE_DIRECTORY "${_design_components_stage}")
    file(GLOB _design_components_stale "${_design_components_stage}/*.qml" "${_design_components_stage}/*.js")
    if(_design_components_stale)
        file(REMOVE ${_design_components_stale})
    endif()
    file(GLOB _design_components_files CONFIGURE_DEPENDS
        "${_design_components_qml_src}/*.qml"
        "${_design_components_qml_src}/*.js"
    )
    list(SORT _design_components_files)
    set(_design_components_qmldir "module Phosphor.Components\n")
    foreach(_design_src_file IN LISTS _design_components_files)
        get_filename_component(_design_file_name "${_design_src_file}" NAME)
        get_filename_component(_design_type_name "${_design_src_file}" NAME_WE)
        file(CREATE_LINK "${_design_src_file}" "${_design_components_stage}/${_design_file_name}" SYMBOLIC)
        if(_design_file_name MATCHES "\\.qml$" AND _design_type_name MATCHES "^[A-Z]")
            file(STRINGS "${_design_src_file}" _design_singleton_line
                REGEX "^[ \t]*pragma[ \t]+Singleton([ \t;]|$)"
                LIMIT_COUNT 1
            )
            if(_design_singleton_line)
                string(APPEND _design_components_qmldir "singleton ${_design_type_name} 1.0 ${_design_file_name}\n")
            else()
                string(APPEND _design_components_qmldir "${_design_type_name} 1.0 ${_design_file_name}\n")
            endif()
        elseif(_design_file_name MATCHES "\\.js$" AND _design_type_name MATCHES "^[A-Z]")
            file(STRINGS "${_design_src_file}" _design_js_library_line
                REGEX "^[ \t]*\\.pragma[ \t]+library([ \t;]|$)"
                LIMIT_COUNT 1
            )
            if(_design_js_library_line)
                string(APPEND _design_components_qmldir "${_design_type_name} 1.0 ${_design_file_name}\n")
            endif()
        endif()
    endforeach()
    file(WRITE "${_design_components_stage}/qmldir" "${_design_components_qmldir}")
endif()

function(design_link_phosphor target)
    target_link_libraries(${target} PRIVATE
        PhosphorPaths::PhosphorPaths
        PhosphorShellWidgets::PhosphorShellWidgetsQml
        PhosphorShellWidgetsQmlplugin
        PhosphorThemeQml
        PhosphorThemeQmlplugin
        PhosphorAnimation::PhosphorAnimationQml
        PhosphorAnimationQmlplugin
        PhosphorShellOsd::PhosphorShellOsdQml
        PhosphorShellOsdQmlplugin
        PhosphorShellNotifications::PhosphorShellNotificationsQml
        PhosphorShellNotificationsQmlplugin
        PhosphorShellControlCenter::PhosphorShellControlCenterQml
        PhosphorShellControlCenterQmlplugin
        PhosphorShellLauncher::PhosphorShellLauncherQml
        PhosphorShellLauncherQmlplugin
        PhosphorShellBar::PhosphorShellBarQml
        PhosphorShellBarQmlplugin
        PhosphorShellPower::PhosphorShellPowerQml
        PhosphorShellPowerQmlplugin
        PhosphorShellDashboard::PhosphorShellDashboardQml
        PhosphorShellDashboardQmlplugin
        PhosphorShellPicker::PhosphorShellPickerQml
        PhosphorShellPickerQmlplugin
        PhosphorShellPolkit::PhosphorShellPolkitQml
        PhosphorShellPolkitQmlplugin
        PhosphorShellLock::PhosphorShellLockQml
        PhosphorShellLockQmlplugin
    )
    target_compile_definitions(${target} PRIVATE
        STORYBOOK_HAVE_PHOSPHOR
        STORYBOOK_COMPONENTS_QML_IMPORT_DIR="${PHOSPHOR_DESIGN_COMPONENTS_QML_IMPORT_DIR}"
    )
endfunction()
