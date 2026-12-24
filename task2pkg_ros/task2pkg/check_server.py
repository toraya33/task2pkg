# SPDX-FileCopyrightText: 2026 Toranosuke Hijiya
# SPDX-License-Identifier: BSD-3-Clause

import rclpy
from rclpy.node import Node

from belongings_interfaces.srv import SetBelonging
from belongings_interfaces.srv import CheckBelongings


class BelongingsServer(Node):

    def __init__(self):
        super().__init__('belongings_server')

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
        # 既存の持ち物登録処理
        return response

    def check_callback(self, request, response):
        # 既存の持ち物確認処理
        return response


def main(args=None):

    rclpy.init(args=args)

    node = BelongingsServer()

    rclpy.spin(node)

    node.destroy_node()
    rclpy.shutdown()


if __name__ == '__main__':
    main()
