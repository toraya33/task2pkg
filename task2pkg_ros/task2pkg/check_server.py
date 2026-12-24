# SPDX-FileCopyrightText: 2026 Toranosuke Hijiya
# SPDX-License-Identifier: BSD-3-Clause

import rclpy
from rclpy.node import Node

from belongings_interfaces.srv import SetBelonging
from belongings_interfaces.srv import CheckBelongings


class BelongingsServer(Node):

    def __init__(self):
        super().__init__('belongings_server')

        self.belongings = {}

        self.set_service = self.create_service(
            SetBelonging,
            'set_belonging',
            self.set_callback
        )

        self.check_service = self.create_service(
            CheckBelongings,
            'check_belongings',
            self.check_callback
        )

    def set_callback(self, request, response):

        self.belongings[request.name] = request.is_present

        response.success = True
        response.message = f'{request.name} を登録しました'

        self.get_logger().info(
            f'Set belonging: {request.name}, '
            f'present: {request.is_present}'
        )

        return response

    def check_callback(self, request, response):

        response.missing_items = [
            item for item in request.items
            if not self.belongings.get(item, False)
        ]

        response.present = [
            False for _ in response.missing_items
        ]

        self.get_logger().info(
            f'Missing items: {response.missing_items}'
        )

        return response


def main(args=None):

    rclpy.init(args=args)

    node = BelongingsServer()

    rclpy.spin(node)

    node.destroy_node()
    rclpy.shutdown()


if __name__ == '__main__':
    main()
