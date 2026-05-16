cmake_minimum_required(VERSION 3.21)
project(CS2Manager VERSION 0.1.0 LANGUAGES CXX)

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

qt_add_executable(CS2Manager WIN32 MACOSX_BUNDLE
    ${CXX_SOURCES}
    ${CXX_HEADERS}
    resources/cs2.qrc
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
