# Targets ships CMake helpers and tools, with no headers or debug variant.
set(VCPKG_POLICY_EMPTY_INCLUDE_FOLDER enabled)

vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO alexames/targets
  REF 80a7c0e92aa080601ca0e90d75d0cfaccdc0403e
  SHA512 3c5919700b2282e2fd85e426515fe0c00beafb7a06ca698a54474dc445510a5b5af32c9a4cf0c434b350e8ee0499f3cb3753db863c6de5a979a6ff74987bc0a5
  HEAD_REF main
)

vcpkg_cmake_configure(
  SOURCE_PATH "${SOURCE_PATH}"
  OPTIONS
    -DTARGETS_BUILD_EXAMPLES=OFF
    -DTARGETS_BUILD_TESTS=OFF
)
vcpkg_cmake_install()
vcpkg_cmake_config_fixup()

file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug")

file(
  INSTALL "${SOURCE_PATH}/LICENSE"
  DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}"
  RENAME copyright)
