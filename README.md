# task2pkg

# ROS 2 忘れ物チェックシステム

## 概要

ROS 2を用いて、外出前に必要な持ち物が揃っているかを確認するシステムです。

持ち物の名前と所持状態を登録し、その情報をもとに忘れ物の有無を確認できます。

ROS 2のService通信を利用しており、サーバーとクライアント間で持ち物の登録・確認を行います。

## システム構成

本システムは、以下の2つのROS 2パッケージで構成されています。

| パッケージ | 役割 |
|---|---|
| `belongings_interfaces` | 持ち物の登録・確認に使用する独自サービスインターフェース |
| `task2pkg_ros` | 持ち物を管理するサーバーと、サービスを利用するクライアント |

### 通信構成

- `check_server`：持ち物の情報を管理するサーバーノード
- `check_client`：サーバーに要求を送信するクライアントノード

## 動作環境

- Ubuntu 24.04 LTS
- ROS 2 Jazzy
- Python 3

## インストール方法

### 1. ROS 2 Jazzyのインストール

Ubuntu 24.04 LTSにROS 2 Jazzyをインストールしてください。

### 2. リポジトリのクローン

```bash
$ git clone https://github.com/toraya33/task2pkg.git
```

### 3. リポジトリへの移動

```bash
$ cd task2pkg
```

### 4. ROS 2環境の読み込み

```bash
$ source /opt/ros/jazzy/setup.bash
```

## ビルド方法

以下のコマンドでパッケージをビルドします。

```bash
$ colcon build --symlink-install
```

ビルド完了後、ワークスペースの環境を読み込みます。

```bash
$ source install/setup.bash
```

## 実行方法

サーバーとクライアントをそれぞれ別のターミナルで起動します。

### 1. サーバーノードの起動

ターミナル1で実行します。

```bash
$ source /opt/ros/jazzy/setup.bash
$ cd ~/task2pkg
$ source install/setup.bash

$ ros2 run task2pkg check_server
```

### 2. クライアントノードの起動

ターミナル2で実行します。

```bash
$ source /opt/ros/jazzy/setup.bash
$ cd ~/task2pkg
$ source install/setup.bash

$ ros2 run task2pkg check_client
```

## ROS 2通信インターフェース

本システムでは、ROS 2のService通信を使用しています。

### サービス一覧

| サービス名 | サービス型 | 機能 |
|---|---|---|
| `/set_belonging` | `belongings_interfaces/srv/SetBelonging` | 持ち物の名前と所持状態を登録する |
| `/check_belongings` | `belongings_interfaces/srv/CheckBelongings` | 登録された持ち物の所持状態を確認する |

### SetBelonging.srv

持ち物の名前と所持状態をサーバーに送信します。

```text
string name
bool is_present
---
bool success
string message
```

| 変数 | 説明 |
|---|---|
| `name` | 持ち物の名前 |
| `is_present` | 持ち物を所持しているか |
| `success` | 登録処理の成功・失敗 |
| `message` | 処理結果のメッセージ |

### CheckBelongings.srv

登録された持ち物の確認要求をサーバーに送信します。

```text
bool include_all
---
bool all_ready
string[] item_names
bool[] present
string[] missing_items
```

| 変数 | 説明 |
|---|---|
| `include_all` | 所持している持ち物も含めて一覧を取得するか |
| `all_ready` | すべての持ち物が揃っているか |
| `item_names` | 登録された持ち物の一覧 |
| `present` | 各持ち物の所持状態 |
| `missing_items` | 不足している持ち物の一覧 |

## テスト方法

リポジトリ内のテストスクリプトを実行することで、サーバーの起動やサービス通信、持ち物の登録・確認などをテストできます。

```bash
$ bash test/test.bash
```

## ライセンス

このソフトウェアパッケージは、BSD-3-Clauseライセンスの下で公開されています。

詳細は `LICENSE` ファイルを参照してください。

Copyright (c) 2026 Toranosuke Hijiya
