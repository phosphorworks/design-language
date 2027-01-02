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

set(PHOSPHOR_DESIGN_DEP_phosphor-components_VERSION "58f134730328bf25e4308ace24780850c5114013")
set(PHOSPHOR_DESIGN_DEP_phosphor-components_URL "${PHOSPHOR_FORGE}/phosphor-components/archive/58f134730328bf25e4308ace24780850c5114013.tar.gz")
set(PHOSPHOR_DESIGN_DEP_phosphor-components_SHA256 "8f9187eaa29539601f68429ed2eca44c5d304516af959865cfcad5a50c8beb9b")

set(PHOSPHOR_DESIGN_DEP_phosphor-libs_VERSION "85bf7c428dbd424fa32dc7ab6123ae662d93b9ae")
set(PHOSPHOR_DESIGN_DEP_phosphor-libs_URL "${PHOSPHOR_FORGE}/phosphor-libs/archive/85bf7c428dbd424fa32dc7ab6123ae662d93b9ae.tar.gz")
set(PHOSPHOR_DESIGN_DEP_phosphor-libs_SHA256 "7594934f61f3f002ea8ee2f7402eee2cf1ae92fecbc95cc5db189463da43af32")

set(PHOSPHOR_DESIGN_DEP_phosphor-shell-libs_VERSION "f619871297f029a4386614b7555958c2fc418ffd")
set(PHOSPHOR_DESIGN_DEP_phosphor-shell-libs_URL "${PHOSPHOR_FORGE}/phosphor-shell-libs/archive/f619871297f029a4386614b7555958c2fc418ffd.tar.gz")
set(PHOSPHOR_DESIGN_DEP_phosphor-shell-libs_SHA256 "28fc1470c06cb5f5adef645400938cec1f60167485887954fc6e7449ed94b73f")

# CPM.cmake, the same release that phosphor-libs pins. Thus the module of phosphor-libs uses this
# copy.
set(PHOSPHOR_DESIGN_CPM_VERSION "0.43.2")
set(PHOSPHOR_DESIGN_CPM_SHA256 "49a3bef91ceb65bb66d57255e12d1ffd22abc2f6408fa9fe4534c544a2f232aa")

get_filename_component(_PHOSPHOR_DESIGN_DEPS_ROOT "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)

# _design_download_file(<url> <file> <sha256> <hint> <limit>...): <url> as <file>.
# The download goes to a .part file, which gets the real name only after its
# hash is correct. It makes three tries, because a network fault is often short.
# A wrong hash or an HTTP error such as 404 gets no second try. The message of a
# failed download ends with <hint>. The function file(DOWNLOAD) gets <limit>,
# which is the time limit.
function(_design_download_file url file sha256 hint)
    foreach(try RANGE 1 3)
        file(DOWNLOAD "${url}" "${file}.part" ${ARGN} STATUS status LOG log)
        list(GET status 0 code)
        if(code EQUAL 0 OR try EQUAL 3
           OR (code EQUAL 22 AND NOT log MATCHES "returned error: (403|408|429|5[0-9][0-9])"))
            break()
        endif()
        message(STATUS "Could not download ${url} (${status}). Trying again in 5 seconds")
        execute_process(COMMAND "${CMAKE_COMMAND}" -E sleep 5)
    endforeach()
    if(NOT code EQUAL 0)
        file(REMOVE "${file}.part")
        list(GET status 1 why)
        message(FATAL_ERROR "Could not download ${url}: ${why}. ${hint}")
    endif()
    file(SHA256 "${file}.part" have)
    if(NOT have STREQUAL sha256)
        file(REMOVE "${file}.part")
        message(FATAL_ERROR "${url} does not match its pin:\n  expected ${sha256}\n  got      ${have}")
    endif()
    file(RENAME "${file}.part" "${file}")
endfunction()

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
        _design_download_file(
            "https://github.com/cpm-cmake/CPM.cmake/releases/download/v${PHOSPHOR_DESIGN_CPM_VERSION}/CPM.cmake"
            "${_design_cpm_file}" "${PHOSPHOR_DESIGN_CPM_SHA256}"
            "Configure with network access once."
            TIMEOUT 60)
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
