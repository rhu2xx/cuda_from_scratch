#----------------------------------------------------------------
# Generated CMake target import file for configuration "Release".
#----------------------------------------------------------------

# Commands may need to know the format version.
set(CMAKE_IMPORT_FILE_VERSION 1)

# Import target "my_project::my_project_core" for configuration "Release"
set_property(TARGET my_project::my_project_core APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(my_project::my_project_core PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA;CXX"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libmy_project.a"
  )

list(APPEND _IMPORT_CHECK_TARGETS my_project::my_project_core )
list(APPEND _IMPORT_CHECK_FILES_FOR_my_project::my_project_core "${_IMPORT_PREFIX}/lib/libmy_project.a" )

# Commands beyond this point should not need to know the version.
set(CMAKE_IMPORT_FILE_VERSION)
