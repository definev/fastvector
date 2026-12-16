cmake_minimum_required(VERSION 3.18)
project(fastlottie_surface_jni LANGUAGES C)

add_library(fastlottie_surface_jni SHARED fastlottie_surface_jni.c)
find_library(android-lib android)
target_link_libraries(fastlottie_surface_jni ${android-lib})
