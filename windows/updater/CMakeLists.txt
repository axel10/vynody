set(UPDATER "${CMAKE_CURRENT_BINARY_DIR}/VynodyUpdater.exe")
set(UPDATER_SOURCES Updater.cs PortableUpdate.cs)
string(REPLACE "/" "\\" NATIVE_UPDATER "${UPDATER}")
find_program(FRAMEWORK_CSC csc.exe
  PATHS "$ENV{WINDIR}/Microsoft.NET/Framework64/v4.0.30319"
  NO_DEFAULT_PATH)
if(NOT FRAMEWORK_CSC)
  message(FATAL_ERROR "The Windows .NET Framework compiler is required to build VynodyUpdater")
endif()
add_custom_command(OUTPUT "${UPDATER}"
  COMMAND "${CMAKE_COMMAND}" -E env "LIB=" "${FRAMEWORK_CSC}"
    /nologo /target:winexe /platform:x64 /optimize+
    /reference:System.IO.Compression.dll /reference:System.IO.Compression.FileSystem.dll
    "/out:${NATIVE_UPDATER}" ${UPDATER_SOURCES}
  WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
  DEPENDS ${UPDATER_SOURCES}
  VERBATIM)
add_custom_target(vynody_updater ALL DEPENDS "${UPDATER}")
add_dependencies(${BINARY_NAME} vynody_updater)
install(FILES "${UPDATER}" DESTINATION "${CMAKE_INSTALL_PREFIX}" COMPONENT Runtime)

# Record the packaged files so a later ZIP update can retire obsolete DLLs
# and assets without removing unrelated files from a portable installation.
install(CODE "set(root \"${CMAKE_INSTALL_PREFIX}\")" COMPONENT Runtime)
install(CODE [[
  file(GLOB dlls RELATIVE "${root}" "${root}/*.dll")
  file(GLOB_RECURSE assets RELATIVE "${root}" "${root}/data/*")
  list(APPEND assets "data/vynody-files.txt")
  list(REMOVE_DUPLICATES assets)
  list(JOIN dlls "\n" dll_text)
  list(JOIN assets "\n" asset_text)
  file(WRITE "${root}/data/vynody-files.txt" "${dll_text}\n${asset_text}\n")
]] COMPONENT Runtime)
