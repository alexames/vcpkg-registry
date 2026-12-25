vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO alexames/lua-z3
  REF ace343323f7172f977572e0cc7007739100267e4
  SHA512 b4cd9b4f8ff994002d012f2b5e312d0f8ff2f6f4b9382d8c58e4c9c6dfa929096adc48e01a507314db7fb5197b33d9d6aa3ea11359760cb3fc7fc88aacebe313
  HEAD_REF main
)

# vcpkg can remove the host Python from PATH during port builds.
vcpkg_find_acquire_program(PYTHON3)
vcpkg_cmake_configure(
  SOURCE_PATH "${SOURCE_PATH}"
  OPTIONS
    "-DTARGETS_PYTHON=${PYTHON3}"
    -DLUA_VERSION=5.5
    -DLUA_Z3_ENABLE_INSTALL=ON
)

vcpkg_cmake_install()

# lua-z3 is a Lua module, not a CMake library - no config files to fixup
# and Lua loads its DLL by name, so there are no headers or import libraries.
set(VCPKG_POLICY_EMPTY_INCLUDE_FOLDER enabled)
set(VCPKG_POLICY_DLLS_WITHOUT_LIBS enabled)
set(VCPKG_POLICY_DLLS_IN_STATIC_LIBRARY enabled)

# Remove empty directories if they exist
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/share")

vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE")
