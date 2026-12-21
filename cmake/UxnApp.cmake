find_package(Python3 3.11 REQUIRED COMPONENTS Interpreter)
find_program(UXN_CC NAMES xtensa-esp32s3-elf-gcc REQUIRED)
get_filename_component(UXN_REPO "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
if(NOT SOLAROS_FIRMWARE_PROJECT_DIR)
    set(SOLAROS_FIRMWARE_PROJECT_DIR "${UXN_REPO}/../solar_os")
endif()

# The component builder requires each manifest's inputs to live within
# its directory. Stage each manifest with the shared runner source.
set(component "${CMAKE_CURRENT_BINARY_DIR}/component")
set(output "${CMAKE_CURRENT_BINARY_DIR}/artifact")
set(artifact "${PROJECT_NAME}.app.elf")
configure_file(module.toml "${component}/module.toml" COPYONLY)
add_custom_target(elf ALL
    COMMAND "${CMAKE_COMMAND}" -E copy_directory "${UXN_REPO}/src" "${component}/src"
    COMMAND "${Python3_EXECUTABLE}"
        "${SOLAROS_FIRMWARE_PROJECT_DIR}/scripts/build_native_component.py"
        --manifest "${component}/module.toml" --target esp32s3 --mode external
        --cc "${UXN_CC}" --output "${output}"
    COMMAND "${CMAKE_COMMAND}" -E copy_if_different
        "${output}/${artifact}" "${CMAKE_CURRENT_BINARY_DIR}/${artifact}"
    BYPRODUCTS "${CMAKE_CURRENT_BINARY_DIR}/${artifact}"
    VERBATIM)
