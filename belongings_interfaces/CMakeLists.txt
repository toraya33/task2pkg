# SPDX-FileCopyrightText: 2026 Toranosuke Hijiya
# SPDX-License-Identifier: BSD-3-Clause

cmake_minimum_required(VERSION 3.8)
project(belongings_interfaces)

find_package(ament_cmake REQUIRED)
find_package(rosidl_default_generators REQUIRED)

rosidl_generate_interfaces(${PROJECT_NAME}
  "srv/SetBelonging.srv"
  "srv/CheckBelongings.srv"
)

ament_export_dependencies(rosidl_default_runtime)

ament_package()
