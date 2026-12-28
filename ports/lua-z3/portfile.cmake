vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO alexames/lua-z3
  REF 87329552b7a00e1ce7b5036f1cd89842eb7fe726
  SHA512 4d9d958a7113b29e7fe4571baba2c2bb42c1bf733ef6e5a5720d66801570bc6c3063d6db8a90e298315f63c5f6997ab3d936a9cc7f42a0fb6a3ea635de2aee11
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
