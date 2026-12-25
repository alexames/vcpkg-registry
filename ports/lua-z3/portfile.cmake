vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO alexames/lua-z3
  REF a59173349c2d6ed42284475e2509a27bf7d92621
  SHA512 ae6ef10e6f2762b3a8926edf9c6d3961524fd28ea6a60013c9a469b88cb5d2d3db3dcae6df0dbd496550603c6bfbfd135e086ac4c2c44d973a46e4c96b47c89a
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
