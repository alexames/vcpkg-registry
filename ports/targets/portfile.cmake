# Targets ships CMake helpers and tools, with no headers or debug variant.
set(VCPKG_POLICY_EMPTY_INCLUDE_FOLDER enabled)

vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO alexames/targets
  REF 52888e07a7d951f3d1077ff768db08ada69155f0
  SHA512 7cc1bcbc44c2a292a38a5b83d6752baa8a8bcae44b531c39c6f5715945f8d8916142fbb1bf1443e9dc6675c8ac34f16ede249a4d494ca5ead1e64328ffaf8f26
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
