<p align="center">
  <img src="icon/LiquidTimer-1024.png" width="148" alt="LiquidTimer アイコン">
</p>

<h1 align="center">LiquidTimer</h1>

<p align="center">
  常に最前面に浮かぶ、半透明「リキッド・ペブル」な macOS 用タイマー。<br>
  暖かいオレンジ→ピンクのグラデーションで、どんな背景でも美しく。
</p>

## 必要環境

- macOS 13 (Ventura) 以降
- Command Line Tools for Xcode（Xcode 本体は不要）

未インストールの場合は `xcode-select --install` を実行してください。

## ビルド

```
./build.sh
```

`build/LiquidTimer.app` が生成されます。Apple Silicon / Intel 両対応のユニバーサルバイナリです。

## 起動

```
open build/LiquidTimer.app
```

`/Applications` に置く場合:

```
cp -r build/LiquidTimer.app /Applications/
```

未署名アプリのため、別の Mac で初めて開くときは Gatekeeper にブロックされます。右クリック →「開く」で許可するか、`xattr -cr LiquidTimer.app` でクオランティン属性を外してください。
