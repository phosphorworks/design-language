# SPDX-FileCopyrightText: 2026 Phosphor Works Team
# SPDX-License-Identifier: LGPL-2.1-or-later
#
# The sources that the storybook uses and that are not in this repository: one commit of
# phosphor-components, one of phosphor-libs and one of phosphor-shell-libs. Each is pinned to its
# archive by commit, URL and SHA-256. This file is the only location of a pin.
#
# phosphor-components has Phosphor.Design and Phosphor.Style, the two modules that the stories show.
# The storybook loads their QML files from that tree and builds nothing of it. The build compiles
# the other two only when PHOSPHOR_DESIGN_WITH_PHOSPHOR is on, for the stories of the components
# that they ship.
#
# CPM.cmake downloads each archive one time into CPM_SOURCE_CACHE. The default is .cache/cpm at the
# root of this repository, and each build directory uses it. A configure needs no network after the
# first download.
#
# To use a local checkout in place of a pin, set -DCPM_phosphor-components_SOURCE=<dir>,
# -DCPM_phosphor-libs_SOURCE=<dir> or -DCPM_phosphor-shell-libs_SOURCE=<dir>. The `components`
# preset sets the first variable to the checkout next to this repository, and the `local` preset
# sets the three.
#
# The storybook is a development tool and has no package. Thus this file has no mode for a build
# from archives that a packager supplies.
#
# To move a pin, change its VERSION, its URL and its SHA256 together. Get the hash from a download
# that you checked. Both the phosphor-libs commit and the phosphor-components commit must agree
# with phosphor-shell-libs: phosphor-shell-libs builds against the phosphor-libs and
# phosphor-components commits in its cmake/PhosphorShellLibsDependencies.cmake. Use those commits
# here so workspace/tools/sync --pins passes.

include_guard(GLOBAL)

# The address that serves the phosphor-works repositories. Each pin of one of
# them names its archive under this address. With -DPHOSPHOR_FORGE=<url>, a
# build fetches from another address that serves the same archives, such as
# the organization under a new name. The pin files of the pinned libraries
# read the same variable. workspace/tools/sync writes the default.
if(NOT PHOSPHOR_FORGE)
    set(PHOSPHOR_FORGE "https://github.com/phosphorworks")
endif()

set(PHOSPHOR_DESIGN_DEPS phosphor-components phosphor-libs phosphor-shell-libs)

set(PHOSPHOR_DESIGN_DEP_phosphor-components_VERSION "aeb341a02b09df6b1542cb95d53cf5dbfd08ba52")
set(PHOSPHOR_DESIGN_DEP_phosphor-components_URL "${PHOSPHOR_FORGE}/phosphor-components/archive/aeb341a02b09df6b1542cb95d53cf5dbfd08ba52.tar.gz")
set(PHOSPHOR_DESIGN_DEP_phosphor-components_SHA256 "e1b28f500fd3896a75dd539da6056d11c40aa5a7e7159fcc56de3839e318383d")

set(PHOSPHOR_DESIGN_DEP_phosphor-libs_VERSION "9f47db628666d3840380017485fc8b3ca40c975e")
set(PHOSPHOR_DESIGN_DEP_phosphor-libs_URL "${PHOSPHOR_FORGE}/phosphor-libs/archive/9f47db628666d3840380017485fc8b3ca40c975e.tar.gz")
set(PHOSPHOR_DESIGN_DEP_phosphor-libs_SHA256 "f08a7e5d4693da103820039e61fe62a9c80cf35c1f0f94a9659e9039d91cf3e5")

set(PHOSPHOR_DESIGN_DEP_phosphor-shell-libs_VERSION "7ba7a433120383c6eeffe3e7d45775344b43c380")
set(PHOSPHOR_DESIGN_DEP_phosphor-shell-libs_URL "${PHOSPHOR_FORGE}/phosphor-shell-libs/archive/7ba7a433120383c6eeffe3e7d45775344b43c380.tar.gz")
set(PHOSPHOR_DESIGN_DEP_phosphor-shell-libs_SHA256 "cce0407cd1d1d12d8a7e936160d50f3aabe7d886dea38d55734424f9dda0d8e4")

# CPM.cmake, the same release that phosphor-libs pins. Thus the module of phosphor-libs uses this
# copy.
set(PHOSPHOR_DESIGN_CPM_VERSION "0.43.2")
set(PHOSPHOR_DESIGN_CPM_SHA256 "49a3bef91ceb65bb66d57255e12d1ffd22abc2f6408fa9fe4534c544a2f232aa")

get_filename_component(_PHOSPHOR_DESIGN_DEPS_ROOT "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)

# CPM keeps a part of its state in variables of the scope that includes it. Thus this file loads
# CPM here, at the scope that includes this file, and not in a function.
if(NOT COMMAND CPMAddPackage)
    if(NOT DEFINED CPM_SOURCE_CACHE AND NOT DEFINED ENV{CPM_SOURCE_CACHE})
        set(CPM_SOURCE_CACHE "${_PHOSPHOR_DESIGN_DEPS_ROOT}/.cache/cpm" CACHE PATH
            "Where CPM.cmake keeps the packages that it downloads. Each build directory uses it")
    endif()
    if(DEFINED CPM_SOURCE_CACHE)
        set(_design_cpm_file "${CPM_SOURCE_CACHE}/cpm/CPM_${PHOSPHOR_DESIGN_CPM_VERSION}.cmake")
    else()
        set(_design_cpm_file "$ENV{CPM_SOURCE_CACHE}/cpm/CPM_${PHOSPHOR_DESIGN_CPM_VERSION}.cmake")
    endif()
    # Each configure checks the hash, so a damaged copy in the cache does not stay.
    set(_design_cpm_have "")
    if(EXISTS "${_design_cpm_file}")
        file(SHA256 "${_design_cpm_file}" _design_cpm_have)
    endif()
    if(NOT _design_cpm_have STREQUAL PHOSPHOR_DESIGN_CPM_SHA256)
        file(DOWNLOAD
             "https://github.com/cpm-cmake/CPM.cmake/releases/download/v${PHOSPHOR_DESIGN_CPM_VERSION}/CPM.cmake"
             "${_design_cpm_file}"
             EXPECTED_HASH SHA256=${PHOSPHOR_DESIGN_CPM_SHA256}
             STATUS _design_cpm_status)
        list(GET _design_cpm_status 0 _design_cpm_code)
        if(NOT _design_cpm_code EQUAL 0)
            file(REMOVE "${_design_cpm_file}")
            message(FATAL_ERROR
                "Could not download CPM.cmake ${PHOSPHOR_DESIGN_CPM_VERSION}: ${_design_cpm_status}.")
        endif()
    endif()
    include("${_design_cpm_file}")
endif()

# design_fetch_dependency(<name>)
#
# Gets the pinned archive <name> and sets <name>_SOURCE_DIR in the scope of the caller. The caller
# selects what to build from that tree.
function(design_fetch_dependency name)
    if(NOT name IN_LIST PHOSPHOR_DESIGN_DEPS)
        message(FATAL_ERROR "design_fetch_dependency: ${CMAKE_CURRENT_FUNCTION_LIST_FILE} has no pin for '${name}'")
    endif()
    # Use the pinned archive and not an installed package. An installed package gives no source
    # tree, and it is not the pinned code.
    set(CPM_USE_LOCAL_PACKAGES OFF)
    set(CPM_LOCAL_PACKAGES_ONLY OFF)
    CPMAddPackage(NAME ${name} VERSION "${PHOSPHOR_DESIGN_DEP_${name}_VERSION}"
                  URL "${PHOSPHOR_DESIGN_DEP_${name}_URL}"
                  URL_HASH SHA256=${PHOSPHOR_DESIGN_DEP_${name}_SHA256}
                  DOWNLOAD_ONLY YES)
    if(NOT IS_DIRECTORY "${${name}_SOURCE_DIR}/libs")
        message(FATAL_ERROR
            "CPM gave no ${name} tree (${name}_SOURCE_DIR is '${${name}_SOURCE_DIR}'). "
            "Check CPM_${name}_SOURCE and CPM_SOURCE_CACHE.")
    endif()
    set(${name}_SOURCE_DIR "${${name}_SOURCE_DIR}" PARENT_SCOPE)
endfunction()
