# Enable Wi-Fi 7 for OnePlus 13

OnePlus 13 で Wi-Fi カントリーコード（`JP`）による 802.11be（Wi-Fi 7）制限を回避するため、起動時にカントリーコードを `US` へ強制適用する最小構成の Magisk モジュールです。

## 概要

- 余計なオーバーレイ APK や `WCNSS_qcom_cfg.ini` の上書きを行わず、`service.sh` のみで動作します。
- 端末の起動完了（`sys.boot_completed=1`）から 5 秒後に以下を実行します。
  ```sh
  cmd wifi force-country-code enabled US
  ```

## インストール方法

1. Releases（または本リポジトリ）から `enable-wifi7-op13-v1.0.zip` をダウンロードします。
2. Magisk アプリを開き、「モジュール」→「ストレージからインストール」から ZIP ファイルを選択します。
3. インストール完了後、端末を再起動します。

## 動作確認

再起動・ロック解除から 10 秒ほど待った後、ADB シェル等で以下を実行して確認できます。

```sh
cmd wifi get-country-code
cmd wifi status | grep "Wi-Fi standard"
```

`Wifi Country Code = US` および `Wi-Fi standard: 11be` が表示されれば有効化されています。

## ビルド方法（Windows）

```powershell
powershell -ExecutionPolicy Bypass -File .\build_zip.ps1
```

## 注意事項

カントリーコードを `US` に固定すると、端末側で日本国内向けの電波法制限が外れます。アクセスポイント側のチャンネル設定は、日本国内で屋内利用が認められている帯域・チャンネルのまま運用してください。
