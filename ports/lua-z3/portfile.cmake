vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO alexames/lua-z3
  REF 8bfd722ed47465b5ddbef6181724d081f9f7f028
  SHA512 96d7ba06ac934c96860c6a02d91e196e70d15f060951ca4902349dd50a43a74dc7740181a23652660a56562dc474c3f9198566797aba0786c8712f91962ea4d3
  HEAD_REF main
)

# The library is built for one version of Lua.
set(lua_ports "${FEATURES}")
list(FILTER lua_ports INCLUDE REGEX "^lua(5[1-5]|jit)$")
list(LENGTH lua_ports lua_count)
if(NOT lua_count EQUAL 1)
  message(FATAL_ERROR "lua-z3 needs exactly one version of Lua, but the features"
    " are \"${FEATURES}\". The default is lua55. For another, turn off the"
    " default features: { \"name\": \"lua-z3\", \"default-features\": false,"
    " \"features\": [\"lua54\"] }")
endif()

# It is part of the program, and so uses the program's copy of Lua.
vcpkg_check_linkage(ONLY_STATIC_LIBRARY)

vcpkg_cmake_configure(
  SOURCE_PATH "${SOURCE_PATH}/packaging"
  OPTIONS
    -DLUA_PORT=${lua_ports}
)
vcpkg_cmake_install()
vcpkg_cmake_config_fixup()

file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include" "${CURRENT_PACKAGES_DIR}/debug/share")

file(INSTALL "${CMAKE_CURRENT_LIST_DIR}/usage" DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}")
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE")
