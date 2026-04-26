include(CMakeParseArguments)

# docstring: Sets up common project options and warnings for a CMake project.
# Usage:
#   my_project_setup_options(
#       PROJECT_NAME <name>           # Required: The name of the project (used for target naming)
#       ENABLE_WARNINGS <ON|OFF>     # Optional: Enable common warnings
#   )

function(my_project_setup_options)
    set(options)
    set(oneValueArgs PROJECT_NAME ENABLE_WARNINGS)
    set(multiValueArgs)
    cmake_parse_arguments(MYPROJ "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

    if(NOT MYPROJ_PROJECT_NAME)
        message(FATAL_ERROR "my_project_setup_options: PROJECT_NAME is required")
    endif()

    add_library(${MYPROJ_PROJECT_NAME}_project_options INTERFACE)
    add_library(${MYPROJ_PROJECT_NAME}::project_options ALIAS ${MYPROJ_PROJECT_NAME}_project_options)

    target_compile_features(${MYPROJ_PROJECT_NAME}_project_options
        INTERFACE
            cxx_std_17
            cuda_std_17
    )

    add_library(${MYPROJ_PROJECT_NAME}_project_warnings INTERFACE)
    add_library(${MYPROJ_PROJECT_NAME}::project_warnings ALIAS ${MYPROJ_PROJECT_NAME}_project_warnings)

    if(MYPROJ_ENABLE_WARNINGS)
        target_compile_options(${MYPROJ_PROJECT_NAME}_project_warnings
            INTERFACE
                $<$<COMPILE_LANGUAGE:CXX>:-Wall -Wextra -Wpedantic>
                $<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=-Wall,-Wextra,-Wpedantic>
        )
    endif()
endfunction()

# Usage:
#   my_project_add_auto_examples(
#       PROJECT_NAME <name>           # Required: The name of the project (used for target naming)
#       SOURCE_DIR <dir>              # Required: Directory containing example source files
#       LINK_LIB <lib>                # Required: Library to link against (e.g., the main project library)
#   ) 
function(my_project_add_auto_examples)
    set(options)
    set(oneValueArgs PROJECT_NAME SOURCE_DIR LINK_LIB)
    set(multiValueArgs)
    cmake_parse_arguments(MYEX "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

    if(NOT MYEX_PROJECT_NAME OR NOT MYEX_SOURCE_DIR OR NOT MYEX_LINK_LIB)
        message(FATAL_ERROR "my_project_add_auto_examples requires PROJECT_NAME, SOURCE_DIR, LINK_LIB")
    endif()

    file(GLOB EXAMPLE_SOURCE_FILES CONFIGURE_DEPENDS
        ${MYEX_SOURCE_DIR}/*.cpp
        ${MYEX_SOURCE_DIR}/*.cc
        ${MYEX_SOURCE_DIR}/*.cxx
        ${MYEX_SOURCE_DIR}/*.cu
    )

    if(NOT EXAMPLE_SOURCE_FILES)
        message(STATUS "No example source files found in ${MYEX_SOURCE_DIR}")
        return()
    endif()

    foreach(example_file IN LISTS EXAMPLE_SOURCE_FILES)
        get_filename_component(example_name ${example_file} NAME_WE)
        set(example_target ${MYEX_PROJECT_NAME}_example_${example_name})

        add_executable(${example_target} ${example_file})

        target_link_libraries(${example_target}
            PRIVATE
                ${MYEX_LINK_LIB}
        )

        target_include_directories(${example_target}
            PRIVATE
                ${CMAKE_SOURCE_DIR}/include
        )

        set_target_properties(${example_target} PROPERTIES
            CUDA_SEPARABLE_COMPILATION ON
            CUDA_ARCHITECTURES "${CMAKE_CUDA_ARCHITECTURES}"
        )
    endforeach()
endfunction()

# Usage:
#   my_project_add_auto_tests(
#       PROJECT_NAME <name>           # Required: The name of the project (used for target naming)
#       SOURCE_DIR <dir>              # Required: Directory containing test source files
#       LINK_LIB <lib>                # Required: Library to link against (e.g., the main project library)
#   )
function(my_project_add_auto_tests)
    set(options)
    set(oneValueArgs PROJECT_NAME SOURCE_DIR LINK_LIB)
    set(multiValueArgs)
    cmake_parse_arguments(MYTST "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

    if(NOT MYTST_PROJECT_NAME OR NOT MYTST_SOURCE_DIR OR NOT MYTST_LINK_LIB)
        message(FATAL_ERROR "my_project_add_auto_tests requires PROJECT_NAME, SOURCE_DIR, LINK_LIB")
    endif()

    file(GLOB TEST_SOURCE_FILES CONFIGURE_DEPENDS
        ${MYTST_SOURCE_DIR}/*.cpp
        ${MYTST_SOURCE_DIR}/*.cc
        ${MYTST_SOURCE_DIR}/*.cxx
        ${MYTST_SOURCE_DIR}/*.cu
    )

    if(NOT TEST_SOURCE_FILES)
        message(STATUS "No test source files found in ${MYTST_SOURCE_DIR}")
        return()
    endif()

    include(GoogleTest)

    foreach(test_file IN LISTS TEST_SOURCE_FILES)
        get_filename_component(test_name ${test_file} NAME_WE)
        set(test_target ${MYTST_PROJECT_NAME}_test_${test_name})

        add_executable(${test_target} ${test_file})

        target_link_libraries(${test_target}
            PRIVATE
                ${MYTST_LINK_LIB}
                GTest::gtest_main
        )

        target_include_directories(${test_target}
            PRIVATE
                ${CMAKE_SOURCE_DIR}/include
        )

        set_target_properties(${test_target} PROPERTIES
            CUDA_SEPARABLE_COMPILATION ON
            CUDA_ARCHITECTURES "${CMAKE_CUDA_ARCHITECTURES}"
        )

        gtest_discover_tests(${test_target})
    endforeach()
endfunction()