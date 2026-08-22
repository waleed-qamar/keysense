cmake_minimum_required(VERSION 3.10)

project(keysense_win32_library VERSION 0.0.1 LANGUAGES CXX)

add_library(keysense_win32 SHARED
  "keysense.cpp"
)

set_target_properties(keysense_win32 PROPERTIES
  PUBLIC_HEADER keysense_api.h
  OUTPUT_NAME "keysense_win32"
  CXX_STANDARD 17
  CXX_STANDARD_REQUIRED ON
)

target_compile_definitions(keysense_win32 PUBLIC DART_SHARED_LIB)

if (WIN32)
  # wtsapi32: session lock/unlock/logoff notifications
  # powrprof: suspend/resume notifications
  target_link_libraries(keysense_win32 PRIVATE wtsapi32 powrprof)
  target_compile_definitions(keysense_win32 PRIVATE
    UNICODE _UNICODE WIN32_LEAN_AND_MEAN NOMINMAX)
endif()
