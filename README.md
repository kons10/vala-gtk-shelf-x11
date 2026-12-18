# vala-gtk-shelf-x11

**X11 向けの軽量・モダンな Vala + GTK3 ドック / シェルフアプリケーション**

`libwnck` によるスマートなウィンドウ管理、滑らかなフェードアニメーション、`_NET_WM_STRUT_PARTIAL` による画面領域確保、そして JSON による柔軟なカスタマイズ性を備えたデスクトップシェルフです。

---

## 主な機能

- **ウィンドウ・タスクバー (`libwnck-3.0`)**: 実行中の通常ウィンドウを自動検出してアイコン表示。クリックでアクティブ化 / 最小化を切り替え可能。タイトル変更に合わせてツールチップも自動更新。
- **アニメーションエンジン (`animation.vala`)**: ウィンドウの開閉時に滑らかなフェードアニメーションを適用。4 種類のイージング関数（`linear`, `ease_out_quad`, `ease_out_cubic`, `ease_out_back`）をサポート。
- **X11 Strut 対応 (`x11_utils.vala`)**: `_NET_WM_STRUT` / `_NET_WM_STRUT_PARTIAL` を設定し、他のウィンドウがドックと重なって最大化されないように画面領域を確保。
- **ランチャー連携**: 左側のグリッドボタンから任意のアプリケーションランチャー（既定: `rofi -show drun`）を起動可能。
- **透過 UI & ステータス表示**: RGBA ビジュアルによる角丸の半透明デザインと、右側のステータスエリアにローカル時刻（`HH:MM`）を表示。
- **マルチモニター・解像度変更追従**: プライマリモニターのジオメトリ変化を検知して自動で位置・サイズを再計算。

---

## 依存パッケージ

コンパイルおよび実行には以下のパッケージが必要です。

### Arch Linux 系
```bash
sudo pacman -S vala gtk3 json-glib libwnck3 libx11
```

### Debian / Ubuntu 系
```bash
sudo apt install valac libgtk-3-dev libjson-glib-dev libwnck-3-dev libx11-dev
```

---

## ビルドと実行

```bash
valac \
  --pkg gtk+-3.0 \
  --pkg gdk-x11-3.0 \
  --pkg x11 \
  --pkg json-glib-1.0 \
  --pkg libwnck-3.0 \
  -X -DWNCK_I_KNOW_THIS_IS_UNSTABLE \
  -X -lm \
  main.vala config.vala animation.vala dock_window.vala x11_utils.vala \
  -o vala-gtk-shelf-x11
```

生成されたバイナリを実行します。
```bash
./vala-gtk-shelf-x11
```

> **Note:** X11 環境かつコンポジタ（`picom` など）が動作している環境で透過・角丸が正しく描画されます。

---

## 設定（カスタマイズ）

初回起動時に以下のパスへ既定の設定ファイルが自動生成されます。

```
~/.config/gtk-shelf-x11/config.json
```

### 設定例
```json
{
  "DOCK_HEIGHT": 60,
  "RADIUS_RATIO": 0.5,
  "WIDTH_RATIO": 1.0,
  "CONTROL_RATIO": 0.8,
  "LAUNCHER_CMD": "rofi -show drun",
  "ANIMATION_ENABLED": true,
  "ANIMATION_DURATION": 800,
  "ANIMATION_EASING": "ease_out_back"
}
```

### パラメータ一覧

| キー | 型 | 既定値 | 説明 |
| :--- | :--- | :--- | :--- |
| `DOCK_HEIGHT` | `int` | `60` | ドックの高さ（px）。アイコンサイズや角丸半径の基準にもなります。 |
| `RADIUS_RATIO` | `double` | `0.5` | `DOCK_HEIGHT` に対する上部角丸の比率。 |
| `WIDTH_RATIO` | `double` | `1.0` | プライマリモニター幅に対するドック横幅の比率。 |
| `CONTROL_RATIO` | `double` | `0.8` | コントロール領域の比率設定。 |
| `LAUNCHER_CMD` | `string` | `"rofi -show drun"` | 左側のランチャーボタン押下時に実行するコマンド。 |
| `ANIMATION_ENABLED` | `bool` | `true` | アイコン追加・削除時のアニメーションの有効 / 無効。 |
| `ANIMATION_DURATION` | `int` | `800` | アニメーションの継続時間（ミリ秒）。 |
| `ANIMATION_EASING` | `string` | `"ease_out_back"` | イージング関数（`linear`, `ease_out_quad`, `ease_out_cubic`, `ease_out_back`）。 |

---

## ファイル構成

```text
vala-gtk-shelf-x11/
├── main.vala          # エントリポイント（設定読み込み・Wnckクライアント種別宣言・Gtk.Application起動）
├── dock_window.vala   # ドック本体・タスクバー・ランチャー・時計・CSS描画
├── config.vala        # JSON設定ファイルの読み込みおよび既定値の自動生成
├── animation.vala     # 各種イージング関数を備えた軽量アニメーター
└── x11_utils.vala     # _NET_WM_STRUT / _NET_WM_STRUT_PARTIAL の設定処理
```
