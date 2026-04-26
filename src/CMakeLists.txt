set(PROJECT_LIB_TARGET ${PROJECT_NAME}_core)

add_library(${PROJECT_LIB_TARGET})

function(collect_sources_from_dir out_var dir_path)
    file(GLOB DIR_SOURCES CONFIGURE_DEPENDS
        ${dir_path}/*.cpp
        ${dir_path}/*.cc
        ${dir_path}/*.cxx
        ${dir_path}/*.cu
    )
    set(${out_var} ${${out_var}} ${DIR_SOURCES} PARENT_SCOPE)
endfunction()

set(PROJECT_SOURCE_FILES)

collect_sources_from_dir(PROJECT_SOURCE_FILES ${CMAKE_CURRENT_SOURCE_DIR}/common)
collect_sources_from_dir(PROJECT_SOURCE_FILES ${CMAKE_CURRENT_SOURCE_DIR}/matmul)


target_sources(${PROJECT_LIB_TARGET}
    PRIVATE
        ${PROJECT_SOURCE_FILES}
)

target_include_directories(${PROJECT_LIB_TARGET}
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/../include>
        $<INSTALL_INTERFACE:include>
)

target_link_libraries(${PROJECT_LIB_TARGET}
    PUBLIC
        CUDA::cudart
)

target_compile_features(${PROJECT_LIB_TARGET}
    PUBLIC
        cxx_std_17
        cuda_std_17
)

if(ENABLE_WARNINGS)
    target_compile_options(${PROJECT_LIB_TARGET}
        PRIVATE
            $<$<COMPILE_LANGUAGE:CXX>:-Wall -Wextra -Wpedantic>
            $<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=-Wall,-Wextra,-Wpedantic>
    )
endif()

set_target_properties(${PROJECT_LIB_TARGET} PROPERTIES
    OUTPUT_NAME ${PROJECT_NAME}
    CUDA_SEPARABLE_COMPILATION ON
    POSITION_INDEPENDENT_CODE ON
    CUDA_ARCHITECTURES "${CMAKE_CUDA_ARCHITECTURES}"
)

add_library(${PROJECT_NAME}::core ALIAS ${PROJECT_LIB_TARGET})

if(ENABLE_INSTALL)
    install(
        TARGETS ${PROJECT_LIB_TARGET}
        EXPORT ${PROJECT_NAME}Targets
        ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
        LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
        RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    )
endif()