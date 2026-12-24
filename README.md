# task2pkg
# ROS 2 忘れ物チェックシステム

## 概要

ROS 2を用いて、外出前に必要な持ち物が揃っているかを確認するシステムです。

持ち物の名前と所持状態をサービスによって登録し、登録された情報をもとに忘れ物がないかを確認します。

本システムでは、ROS 2のService通信を使用しています。

## 動作環境

- Ubuntu 24.04 LTS


## インストール方法

### 1. ROS 2 Jazzyのインストール

Ubuntu 24.04にROS 2 Jazzyをインストールします。

### 2. リポジトリのクローン

```bash
git clone https://github.com/toraya33/task2pkg.git
```

リポジトリに移動します。

```bash
cd task2pkg
```

### 3. ROS 2の環境設定

```bash
source /opt/ros/jazzy/setup.bash
```

### 4. パッケージのビルド

```bash
colcon build --symlink-install
```

### 5. 環境の読み込み

```bash
source install/setup.bash
```

### 1. サーバーの起動

ターミナル1で以下を実行します。

```bash
source /opt/ros/jazzy/setup.bash
cd ~/task2pkg
source install/setup.bash

ros2 run task2pkg check_server
```

### 2. クライアントの起動

別のターミナル2で以下を実行します。

```bash
source /opt/ros/jazzy/setup.bash
cd ~/task2pkg
source install/setup.bash

ros2 run task2pkg check_client
```

## 各ノードの機能

| ノード名 | 機能 |
|---|---|
| `check_server` | 持ち物の名前と所持状態を管理し、登録・確認要求に応答する |
| `check_client` | サーバーにサービス要求を送り、持ち物の登録や忘れ物の確認を行う |

## ROS 2通信インターフェース

本システムでは、トピック通信ではなくサービス通信を使用しています。

### サービス一覧

| サービス名 | メッセージ型 | 機能 |
|---|---|---|
| `/set_belonging` | `belongings_interfaces/srv/SetBelonging` | 持ち物の名前と所持状態を登録する |
| `/check_belongings` | `belongings_interfaces/srv/CheckBelongings` | 持ち物の所持状態を確認する |

### SetBelonging.srv

持ち物の名前と所持状態をサーバーに送信します。

```text
string name
bool is_present
---
bool success
string message
```

- `name`：持ち物の名前
- `is_present`：持ち物を所持しているか
- `success`：登録処理の成功・失敗
- `message`：処理結果のメッセージ

### CheckBelongings.srv

持ち物の確認要求をサーバーに送信します。

```text
bool include_all
---
bool all_ready
string[] item_names
bool[] present
string[] missing_items
```

- `include_all`：所持している持ち物も含めて一覧を取得するか
- `all_ready`：すべての持ち物が揃っているか
- `item_names`：持ち物の一覧
- `present`：各持ち物の所持状態
- `missing_items`：不足している持ち物の一覧

## テスト方法

リポジトリ内のテストスクリプトを実行します。

```bash
bash test/test.bash
```

サーバーの起動、サービスの利用可能状態、持ち物の登録、忘れ物の確認などをテストします。

## ライセンス

- このソフトウェアパッケージは、3条項BSDライセンスの下、再頒布および使用が許可されます。
- © 2026 Toranosuke Hijiya
