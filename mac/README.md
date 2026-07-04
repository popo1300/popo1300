# PushToTalk (macOS MVP)

ホットキーを押している間だけオンデバイス音声認識を行い、離した瞬間にカーソル位置へ
確定テキストを挿入するメニューバー常駐アプリです。音声はディスクに保存されず、
`SFSpeechRecognizer` の `requiresOnDeviceRecognition = true` によりネットワーク送信も
行いません。

> **注意**: このコードはLinux上のリモート実行環境で作成されたもので、macOS実機でのビルド・
> 実行・検証は行えていません。下記の手順で実際にmacOS(Ventura/Sonoma, Apple Silicon推奨)
> 上でビルドし、動作確認してください。

## 構成

```
mac/
  Package.swift                  # Swift Package (実行ターゲット)
  Sources/PushToTalk/
    main.swift
    App/AppDelegate.swift
    Core/                        # OS非依存: 状態機械・設定・パイプライン
    Protocols/                   # OS非依存: プロトコル境界(Windows移植の接続点)
    macOS/                       # mac固有実装(CGEventTap/Speech/CGEvent/SwiftUI)
  Resources/
    Info.plist                   # LSUIElement・マイク/音声認識の利用目的説明
    PushToTalk.entitlements       # マイク/音声認識のentitlement(Hardened Runtime用)
  Scripts/build_app.sh           # .app バンドルを組み立てて ad-hoc 署名するスクリプト
```

## ビルド方法

Xcode Command Line Tools がインストールされたmacOSで:

```bash
cd mac
./Scripts/build_app.sh
open build/PushToTalk.app
```

`swift build` だけではInfo.plistを持たない裸の実行ファイルしか生成されず、マイク/音声認識
の許可ダイアログが正しく機能しません。必ず `build_app.sh` で `.app` バンドルを組み立ててから
起動してください。

`Resources/Info.plist` の `CFBundleIdentifier` (`com.example.pushtotalk`) は配布前に
実際のバンドルID(例: `com.yourcompany.pushtotalk`)に変更してください。

## 初回起動時に必要な許可

起動すると以下の許可を求められます。すべて許可した上で、メニューバーのマイクアイコンから
一度アプリを再起動(終了→再度open)すると確実です。

1. **マイク** — 音声取得に必要
2. **音声認識(Speech Recognition)** — `SFSpeechRecognizer` の利用に必要
3. **アクセシビリティ** — カーソル位置へのテキスト挿入(CGEvent)に必要
4. **入力監視(Input Monitoring)** — グローバルホットキー検知(CGEventTap)に必要。
   このパーミッションはOSに公開の状態確認APIが無いため、許可されていない場合は
   ホットキーが反応しないだけで、アプリはクラッシュも通知もしません。反応しない場合は
   システム設定 > プライバシーとセキュリティ > 入力監視 を確認してください。

## MVPの動作

1. デフォルトホットキーは **F19**(システムの既定動作と衝突しないため)。メニューバーの
   「設定...」からF18/F20/Right Command/Right Optionに変更可能。
2. ホットキーを押している間だけマイク入力→オンデバイス認識が有効になり、離すと確定した
   テキストをカーソル位置に挿入します。
3. マイク選択・ログイン時自動起動もメニューバーの「設定...」から変更できます。
4. 認識結果は `TranscriptPipeline` (パススルー、ステージ0件)を経由してから挿入されます。
   将来的な社内辞書・AI整形・外部連携は、ここに `TranscriptPipelineStage` を追加する形で
   拡張してください(コア部分の変更は不要です)。

## 既知の制約 / 未対応(MVP後に対応)

- Caps LockとFnキーのホットキー対応(システムの既定動作との衝突回避が必要なため保留)
- Intel Macでのオンデバイス認識可否の実機検証
- Developer ID署名・公証(現在はad-hoc署名のみ。社内配布時は組織のApple Developer Program
  登録の上で `codesign` を実際の証明書に差し替え、`notarytool` で公証してください)
