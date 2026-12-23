# SPDX-FileCopyrightText: 2026 Phosphor Works Team
# SPDX-License-Identifier: LGPL-2.1-or-later

qt_add_executable(phosphor-storybook
    main.cpp
    session.cpp
    session.h
)

# The storybook reads its QML, and the QML of Phosphor.Design and Phosphor.Style, from source files
# and not from resources. Thus a saved file appears without a build.
target_compile_definitions(phosphor-storybook PRIVATE
    STORYBOOK_SOURCE_DIR="${CMAKE_SOURCE_DIR}"
    STORYBOOK_COMPONENTS_DIR="${PHOSPHOR_DESIGN_COMPONENTS_DIR}"
)

target_link_libraries(phosphor-storybook PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
)

# The bundled fonts, and the C++ type that gives them to Metrics. The storybook does not link the
# module, so it compiles them itself, and main.cpp registers the type.
include("${PHOSPHOR_DESIGN_COMPONENTS_DIR}/cmake/PhosphorDesignFonts.cmake")
phosphor_design_add_fonts(phosphor-storybook SOURCES)

if(PHOSPHOR_DESIGN_WITH_PHOSPHOR)
    target_sources(phosphor-storybook PRIVATE
        phosphor_stubs.cpp
        phosphor_stubs.h
    )
    design_link_phosphor(phosphor-storybook)
endif()

# The build compiles no QML. These tests load each story and fail on a QML error or a warning.
if(BUILD_TESTING)
    foreach(scheme dark light system)
        add_test(NAME stories-render-${scheme}
                 COMMAND Python3::Interpreter "${CMAKE_CURRENT_SOURCE_DIR}/tests/render_stories.py"
                         "$<TARGET_FILE:phosphor-storybook>" --set scheme=${scheme})
    endforeach()

    # Each text has a weight of 500 or more. The check is in phosphor-components, beside the type scale.
    # The storybook sets the style Phosphor.Style, which gives a Label and a TextField their weight.
    include("${PHOSPHOR_DESIGN_COMPONENTS_DIR}/libs/phosphor-design/tests/TextWeightTest.cmake")
    phosphor_add_text_weight_test(text-weight STYLED_CONTROLS
        "${CMAKE_CURRENT_SOURCE_DIR}/qml"
        "${CMAKE_CURRENT_SOURCE_DIR}/stories"
        "${CMAKE_CURRENT_SOURCE_DIR}/stories-phosphor")
endif()
