import rclpy
from rclpy.node import Node

from belongings_interfaces.srv import SetBelonging
from belongings_interfaces.srv import CheckBelongings


class BelongingsClient(Node):

    def __init__(self):
        super().__init__('belongings_client')

        # Service Clientの作成
        self.set_client = self.create_client(
            SetBelonging,
            'set_belonging'
        )

        self.check_client = self.create_client(
            CheckBelongings,
            'check_belongings'
        )

        # Serverの起動を待つ
        while not self.set_client.wait_for_service(
            timeout_sec=1.0
        ):
            self.get_logger().info(
                'Waiting for set_belonging...'
            )

        while not self.check_client.wait_for_service(
            timeout_sec=1.0
        ):
            self.get_logger().info(
                'Waiting for check_belongings...'
            )

    # Serviceを呼び出す共通処理
    def call_service(self, client, request):

        future = client.call_async(request)

        rclpy.spin_until_future_complete(
            self,
            future
        )

        if future.result() is None:
            self.get_logger().error(
                'Service call failed'
            )
            return None

        return future.result()

    # 持ち物の状態を変更
    def set_belonging(self, name, is_present):

        request = SetBelonging.Request()

        request.name = name
        request.is_present = is_present

        return self.call_service(
            self.set_client,
            request
        )

    # 忘れ物をチェック
    def check_belongings(self):

        request = CheckBelongings.Request()

        request.include_all = True

        return self.call_service(
            self.check_client,
            request
        )

    # チェック結果を表示
    def show_result(self):

        response = self.check_belongings()

        if response is None:
            return

        print()
        print('========== 忘れ物チェック ==========')

        for name, present in zip(
            response.item_names,
            response.present
        ):

            if present:
                status = '確認済み'
            else:
                status = '未確認'

            print(f'{name:15} [{status}]')

        print('====================================')

        if response.all_ready:

            print('忘れ物はありません！')

        else:

            print('忘れ物があります！')

            print(
                '未確認の持ち物：',
                '、'.join(response.missing_items)
            )

        print()

    # メニュー画面
    def menu(self):

        while rclpy.ok():

            print('========== 忘れ物チェックシステム ==========')
            print('1. 持ち物の確認状態を変更')
            print('2. 忘れ物をチェック')
            print('3. 終了')
            print('============================================')

            choice = input('番号を入力してください：')

            if choice == '1':

                name = input('持ち物の名前：')

                state = input(
                    '持っていますか？ (y/n)：'
                ).lower()

                if state not in ['y', 'n']:
                    print('y または n を入力してください。')
                    continue

                response = self.set_belonging(
                    name,
                    state == 'y'
                )

                if response is not None:
                    print(response.message)

            elif choice == '2':

                self.show_result()

            elif choice == '3':

                print('終了します。')
                break

            else:

                print('正しい番号を入力してください。')


def main(args=None):

    rclpy.init(args=args)

    node = BelongingsClient()

    try:
        node.menu()

    except KeyboardInterrupt:
        pass

    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
