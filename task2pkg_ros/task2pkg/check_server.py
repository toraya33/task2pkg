# SPDX-FileCopyrightText: 2026 Toranosuke Hijiya
# SPDX-License-Identifier: BSD-3-Clause

import rclpy
from rclpy.node import Node

from belongings_interfaces.srv import SetBelonging
from belongings_interfaces.srv import CheckBelongings


class BelongingsServer(Node):

    def __init__(self):
        super().__init__('belongings_server')

        self.items = {
            '財布': False,
            'スマートフォン': False,
            '鍵': False,
            '定期券': False,
            'イヤホン': False
        }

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

        self.get_logger().info(
            'Belongings Server Started'
        )
    def set_callback(self, request, response):

        name = request.name

        if name not in self.items:
            response.success = False
            response.message = f'{name} is not registered'
            return response

        self.items[name] = request.is_present

        if request.is_present:
            status = '確認済み'
        else:
            status = '未確認'

        response.success = True
        response.message = f'{name}: {status}'

        self.get_logger().info(response.message)

        return response

def check_callback(self, request, response):

        response.all_ready = all(self.items.values())

        response.missing_items = [
            name for name, present in self.items.items()
            if not present
        ]

        if request.include_all:
            response.item_names = list(self.items.keys())
            response.present = list(self.items.values())
        else:
            response.item_names = list(response.missing_items)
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
