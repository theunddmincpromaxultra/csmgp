cmake_minimum_required(VERSION 3.21)
project(CS2Manager VERSION 0.2.4 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

find_package(Qt6 6.2 REQUIRED COMPONENTS
    Core
    Gui
    Qml
    Quick
    QuickControls2
    Svg
    Multimedia
)

set(CXX_SOURCES
    src/main.cpp
    src/GameController.cpp
    src/TeamModel.cpp
    src/SaveSlotModel.cpp
    src/RosterModel.cpp
    src/FreeAgentsModel.cpp
)

set(CXX_HEADERS
    src/GameController.h
    src/TeamModel.h
    src/SaveSlotModel.h
    src/RosterModel.h
    src/FreeAgentsModel.h
)

# Windows-specific app-icon resource: bundles the .ico file into the .exe
# so Explorer / taskbar / Alt-Tab show the proper icon.  Not used on Linux.
set(WINDOWS_RC_FILE "")
if(WIN32)
    set(WINDOWS_RC_FILE resources/app.rc)
endif()

qt_add_executable(CS2Manager WIN32 MACOSX_BUNDLE
    ${CXX_SOURCES}
    ${CXX_HEADERS}
    resources/cs2.qrc
    ${WINDOWS_RC_FILE}
)

target_include_directories(CS2Manager PRIVATE src)

target_link_libraries(CS2Manager PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Svg
    Qt6::Multimedia
)

set_target_properties(CS2Manager PROPERTIES
    OUTPUT_NAME "cs2-manager"
)

if(WIN32)
    set_target_properties(CS2Manager PROPERTIES
        WIN32_EXECUTABLE ON
    )
endif()

install(TARGETS CS2Manager
    BUNDLE  DESTINATION .
    RUNTIME DESTINATION bin
)

# Copy the audio folder next to the .exe after every build so the game can
# play music without having those large WAV files embedded in the resource
# system (embedding 100 MB into qrc_cs2.cpp blows up MSVC with C1060).
set(AUDIO_SRC_DIR "${CMAKE_SOURCE_DIR}/resources/audio")
if(EXISTS "${AUDIO_SRC_DIR}")
    add_custom_command(
        TARGET CS2Manager POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E copy_directory
            "${AUDIO_SRC_DIR}"
            "$<TARGET_FILE_DIR:CS2Manager>/audio"
        COMMENT "Copying audio tracks next to CS2Manager.exe"
    )
endif()
