my_project_add_auto_examples(
    PROJECT_NAME ${PROJECT_NAME}
    SOURCE_DIR ${CMAKE_CURRENT_SOURCE_DIR}
    LINK_LIB ${PROJECT_NAME}::core
)