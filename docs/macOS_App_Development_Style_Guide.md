# macOS アプリ開発スタイル・プロジェクト標準化レポート
**〜 DepthStereo / SplatStereo プロジェクトにみる設計思想・UI/UX・ドキュメント・Web・リリース体系の考察 〜**

---

## 1. エグゼクティブ・サマリー：このプロジェクトの本質的スタイル

本プロジェクト（[DepthStereo](../README.md) および前身の [SplatStereo / SHARP](DepthStereo_構想および技術設計レポート.md)）は、単なる機能実装にとどまらず、**「Apple Silicon ネイティブの極限のパフォーマンス」「科学・人間工学に裏打ちされたプロフェッショナル UI/UX」「オンデバイス AI のクリーンな運用（BYOM & ゼロ常駐メモリ）」「アプリ・ドキュメント・Web サイトの完全三位一体リリース」** という極めて完成度の高い開発スタイルを確立しています。

今後、新規の macOS アプリケーションを開発するにあたり継承すべき「7つのコア・フィロソフィー」は以下の通りです。

```mermaid
flowchart TD
    Core["macOS App Development DNA<br>(DepthStereo Standard)"]
    
    Core --> P1["1. Dark-First & セマンティックカラー UI<br>(SwiftUI + AppKit ハイブリッド)"]
    Core --> P2["2. Zero-Friction 体験<br>(ダイレクトドロップ & スマート初期表示)"]
    Core --> P3["3. BYOM & 100% メモリ自動返却<br>(Hugging Face オンデマンド取得)"]
    Core --> P4["4. 科学・物理テレメトリーの可視化<br>(感覚値ではなく数理・人間工学指標)"]
    Core --> P5["5. OS ネイティブ統合の徹底<br>(独自拡張子 + Finder サムネイル + Quick Look)"]
    Core --> P6["6. ドキュメント駆動 & 知財・ライセンス透明性<br>(技術調査 → 設計書 → 日英ヘルプ同期)"]
    Core --> P7["7. Web・OTA・DMG のワンストップ同期<br>(update.json による自己完結エコシステム)"]
```

---

## 2. UI / UX デザインシステムと実装標準

### 2.1 ウィンドウ・アピアランス設計（Dark-First Studio UI）
クリエイティブツールとして映像や写真の視認性を最大化するため、システム設定に左右されない **強制ダークモード（Dark Aqua）** と **タイトルバー非表示（`.hiddenTitleBar`）** を基本としています。

- **ダークモードの強制固定**: [`AppDelegate.applicationDidFinishLaunching`](../SHARP/SHARPApp.swift) にて `NSApp.appearance = NSAppearance(named: .darkAqua)` を指定し、SwiftUI 側でも `.preferredColorScheme(.dark)` を全ウィンドウに適用。ファイルダイアログやシステムシートまで含めて一貫した暗室（デジタル・ラボ）体験を提供します。
- **タブバーの無効化とウィンドウ状態の非復元**: `NSWindow.allowsAutomaticWindowTabbing = false` および `NSQuitAlwaysKeepsWindows = false` により、意図しないマルチタブ化やクラッシュ後の不整合なウィンドウ復元を排除（[`SHARPApp.swift`](../SHARP/SHARPApp.swift)）。
- **4ウィンドウ構成の標準化**:
  1. **メインウィンドウ (`id: "main"`)**: 最小サイズ `1024×680`、標準 `1200×800`（[`SHARPApp.swift`](../SHARP/SHARPApp.swift)）。
  2. **ヘルプウィンドウ (`id: "help"`)**: [`HelpView`](../SHARP/HelpView.swift) でバンドル内の HTML（`help_ja.html` / `help_en.html`）を `WKWebView` にてオフライン表示。
  3. **アバウトウィンドウ (`id: "about"`)**: [`AboutView`](../SHARP/SHARPApp.swift) による専用デザインのプレミアム・モーダル風ウィンドウ（グラデーション背景、発光ボーダー、アイコンシャドウ、モノスペースのバージョン表記）。
  4. **設定ウィンドウ (`Settings`)**: [`AppSettingsView`](../SHARP/SHARPApp.swift) による「一般」＋「AI モデル管理」の2タブ構成（`⌘,`）。

### 2.2 機能別セマンティック・カラーコーディング
複雑なパラメータ群を直感的に識別できるよう、[`Color` 拡張](../SHARP/ContentView.swift) によって**「機能カテゴリ ＝ 固有のテーマカラー」**という視覚的ルールを徹底しています。

| カラー定数 | 色相・トーン | 割り当て機能・セクション | ショートカット |
| :--- | :--- | :--- | :--- |
| `palestineGreen` / `brightTeal` | エメラルドグリーン (`#007A3D` / `#10B981`) | ブランド基調色、AI 稼働ステータス、安全帯インジケーター、書き出し (`⌘4`) | `⌘4` |
| `darkBlue` / `brightBlue` | サファイア〜アイスブルー | グローバル表示設定・ビューアー制御・アスペクト比 | `⌘1` |
| `keyframePurple` / `brightPurple` | アメジストパープル | カメラ構図・立体感（デプスカーブ・輪郭保護・ピボット） | `⌘2` |
| `motionPink` / `brightPink` | モーションピンク | モーション・軌道スイング・手ブレエフェクト | `⌘3` |
| `palestineRed` / `brightGold` | クリムゾンレッド (`#CE1126`) | 警告・エラー・視差超過アラート・画像キャプチャ強調 | — |

> [!TIP]
> **今後の継承ポイント**: ツールバーのセクション移動ボタン（[`ContentView.swift`](../SHARP/ContentView.swift)）と、右インスペクター内の各セクションヘッダー・スライダーの `.tint()`・カスタムグリッドボタンの選択グラデーション（[`InspectorGridButton`](../SHARP/ContentView.swift)）の色を完全一致させることで、ユーザーは文字を読まずとも「今どの階層のパラメータを触っているか」を空間的に把握できます。

### 2.3 マイクロインタラクションと独自 UI コンポーネント群
標準の SwiftUI コントロールをそのまま並べるのではなく、プロツールとしての操作密度と心地よさを両立する再利用可能なカスタムコンポーネント群を構築しています。

1. **スライダー ＋ 個別リセットボタン ＋ 直接数値入力の「3点セット」**:
   - すべての主要パラメータにおいて、`スライダー` の右上に [`ResetButton`](../SHARP/ContentView.swift)（デフォルト値から変更されている時のみ青く点灯し、ワンクリックで初期値へ復帰）と、`NumericInput`（Enter で確定＆フォーカス自動解除、Esc でキャンセル）をセットで配置（例：[`DepthToneCurveSectionView`](../SHARP/DepthInspectorView.swift)）。
2. **カスタム Shape による直感的アイコン描画**:
   - SF Symbols だけでは表現できない専門概念（赤青アナグリフメガネ [`AnaglyphGlassesView`](../SHARP/ContentView.swift)、斜め45°偏光スリット入りメガネ [`PolarizedGlassesView`](../SHARP/ContentView.swift)、アスペクト比の実寸矩形 [`InspectorGridButton`](../SHARP/ContentView.swift)）を SwiftUI の `Path` と `GeometryReader` でベクター描画。
3. **HUD ゲージ型コントローラー**:
   - 単なる数値スライダーではなく、カメラ・被写体ゾーン・背景の位置関係を視覚化した [`SwingPivotDepthGaugeView`](../SHARP/ContentView.swift) のような断面 HUD と「手前・中央・奥」のクイックプリセットボタンを組み合わせる設計。
4. **すりガラス製カスタムツールチップ (`CustomTooltipModifier`)**:
   - 標準 `.help()` の遅延や位置被りを解消するため、[`NSVisualEffectView(.hudWindow)`](../SHARP/ContentView.swift) を用いた 0.2秒高速表示・ショートカットキー併記の専用ツールチップを実装。
5. **アクセシビリティ配慮（UI 大文字モード）**:
   - [`AppSettings.useLargeTextMode`](../SHARP/AppSettings.swift) とカスタム ViewModifier（[`AppSemanticFontModifier`](../SHARP/AppSettings.swift) / [`Font.appSystem`](../SHARP/AppSettings.swift)）により、ワンクリックでアプリ全体のフォントサイズを `1.2倍` にスケーリングする老眼・高解像度モニター配慮設計。
6. **プレミアム・ランディングビュー（初期起動画面）**:
   - ファイル未読み込み時は無機質な空白にせず、発光するアプリアイコンと4ステップのインタラクティブ・ガイドボタン（[`GuideItemButton`](../SHARP/ContentView.swift)）を配置し、クリックすると磨りガラスのポップオーバーから直接ファイル選択アクションを起動できるオンボーディング UX。

### 2.4 キーボードショートカットとメニュー設計
- **修飾キーなし単キーショートカット**: プレビュー操作の即時性を高めるため、テキスト入力フォーカス時を除き `Space`（再生/停止）、`F`（フルスクリーン）、`T`（タイムライン開閉）、`S`（ステレオモード順次切替）、`X`（左右眼スワップ）を単キーで割り当て（[`SHARPApp.swift`](../SHARP/SHARPApp.swift)）。
- **メニューと状態モデルの完全リアクティブ同期**: [`MenuModel`](../SHARP/SHARPApp.swift) が `AppSettings.shared` の `@Published` プロパティを Combine で購読し、動画書き出し中やモデル推論中は競合する全メニュー項目を `.disabled(...)` で厳密にロック。

### 2.5 ツールパレット（サイドバー・インスペクター）の幅固定とレイアウト乱れ防止仕様（Anti-Jitter Inspector Architecture）

macOS アプリ開発において、**「スライダー操作中やつまみのドラッグ時、あるいは条件付き UI（Picker やテキストフィールド等）の出現時に、右側のツールパレット（インスペクター）の幅が勝手に拡大縮小し、マウスカーソルがつまみから外れて操作不能になる」** という不具合は最も頻発しやすい重大な UI 欠陥です。

この現象を防ぎ、プロ用スタジオツールとしての絶対的な安定性を担保するため、以下の「4層幅固定ルール（Quadruple Width-Locking Rule）」およびスライダー同期仕様をプロジェクト標準仕様として義務付けます。

#### 1. 不良発生のメカニズム（なぜ幅がブレるのか）
1. **SwiftUI のデフォルト中央揃え (`alignment: .center`)**:
   - `sidebarView().frame(width: inspectorWidth)` と記述した場合、SwiftUI の `.frame()` はデフォルトで `.center` 配置となります。
   - 内部ビューの計算幅（intrinsic content width）がコンテンツの変化や再評価で 1px でも小さくなると、親の固定幅（例: 400pt）の中央に再配置され、**左右両側に均等な隙間が生じて全体が左右にガタガタ動く（左右ブレ）** 現象が発生します。
2. **macOS `ScrollView` とスクロールバーのインセット干渉**:
   - macOS の `ScrollView` は、外付けマウス接続時やシステム環境設定「スクロールバーの表示: 常に表示」の環境下において、`scrollerStyle = .legacy` で動作します。
   - スクロールバーが表示されると、コンテンツ領域（viewport）が約 15〜16pt 縮小（インセット）され、マウスが離れると元に戻ります。
   - スライダーのドラッグ中、マウスの移動検知によってスクロールバーが出現・消失を高速に繰り返すと、スライダートラックの幅が伸縮し、**つまみ（Thumb）の物理ピクセル座標が瞬時にジャンプしてドラッグが外れる** という致命的な操作障害を引き起こします。
3. **条件分岐（`if condition`）による動的要素挿入・消失**:
   - スライダー操作値（例: `distance > 0.02`）で下部のボタンや Picker を動的に `if` 文で追加・削除すると、操作途中でコンテンツの全高が急激に伸縮します。
   - これによりスクロール可否判定が切り替わり、スクロールバーの出現／非出現が誘発されて幅ブレが連鎖します。
4. **HStack 内のレイアウト優先度（`layoutPriority`）欠落**:
   - メインビュー（`detailView`）が `.frame(maxWidth: .infinity)` の場合、サイドバーに高い `layoutPriority` を与えていないと、ウィンドウ幅やメインビューのコンテンツ変動時にサイドバー幅が圧迫されて縮小することがあります。

#### 2. 厳守すべき「4層幅固定ルール（Quadruple Width-Locking Rule）」
すべてのシリーズ App では、以下の4つの階層すべてにおいて幅とアライメントを明示的にロックしなければなりません。

```mermaid
flowchart TD
    L1["Layer 1: 最外周 HStack 配置<br>sidebarView.frame(width: inspectorWidth, alignment: .topLeading)<br>.layoutPriority(2).clipped()"]
    --> L2["Layer 2: サイドバーのルートコンテナ<br>VStack(alignment: .leading).frame(width: width, alignment: .topLeading).clipped()"]
    --> L3["Layer 3: スクロール領域 & 内部コンテンツ<br>ScrollView([.vertical], showsIndicators: false)<br>.scrollIndicators(.never).frame(width: width, alignment: .topLeading)<br>+ 内部 VStack.frame(width: contentWidth, alignment: .leading)<br>+ ScrollViewAntiJitterConfigurator (NSScrollView制御)"]
    --> L4["Layer 4: 各セクションカード・UIブロック<br>SidebarZone / DisclosureGroup / カスタム枠<br>.frame(maxWidth: .infinity, alignment: .leading)<br>+ 動的要素は if 文ではなく disabled+opacity で静的確保"]
```

- **Layer 1: 親レベルの配置（外側）**
  - メインウィンドウの `HStack` で Divider の隣に配置する際、必ず **`alignment: .topLeading`**、**`.layoutPriority(2)`**、**`.clipped()`** を明示します。
  ```swift
  let inspectorWidth: CGFloat = settings.useLargeTextMode ? 450 : 400

  HStack(spacing: 0) {
      detailView
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .layoutPriority(1)

      Divider().opacity(0.25)

      sidebarView(width: inspectorWidth)
          .frame(width: inspectorWidth, alignment: .topLeading)
          .layoutPriority(2)
          .clipped()
          .background(Color(nsColor: .windowBackgroundColor))
  }
  ```

- **Layer 2: サイドバーのルートコンテナ**
  - `sidebarView(width: CGFloat)` 自身のルート `VStack` にも `width` と `alignment: .topLeading`、および `.clipped()` を指定し、親領域から絶対に浮かせないようにします。
  ```swift
  @ViewBuilder
  private func sidebarView(width: CGFloat) -> some View {
      VStack(alignment: .leading, spacing: 0) {
          sidebarBranding
              .padding(.top, 8)
              .padding(.horizontal, 12)
              .padding(.bottom, 8)
              .frame(width: width, alignment: .leading)
          Divider().opacity(0.15)
          ...
      }
      .frame(width: width, alignment: .topLeading)
      .clipped()
  }
  ```

- **Layer 3: スクロールバー予約幅（16pt）を控除した完全固定幅コンテンツコンテナ（Anti-Jitter Architecture）**
  - `ScrollView` には `ScrollView([.vertical], showsIndicators: false)` と `.scrollIndicators(.never)`、および `.frame(width: width, alignment: .topLeading)` を**直接**設定します。
  - **重要（外付けマウス接続時・ドラッグ操作時の強制インセット排除）**:
    macOS ではマウス接続時やドラッグ操作時、システムデフォルトで `NSScrollView` がスクロールバーのために右側に約 16pt のガター（余白）を動的に割り当てます。このときコンテンツ幅が `maxWidth: .infinity` やパディング不足だと、viewport の縮小に引きずられてコンテンツ全体が 16pt 縮み、スライダーのつまみ座標がジャンプするという致命的挙動（ジッター）が発生します。
  - **根本解決策**:
    1. **完全固定幅コンテンツコンテナ（`contentWidth`）**:
       スクロールバーが出現して viewport が縮小しても、内部の全要素が絶対にクリップされないよう、コンテンツ有効幅を `contentWidth = width - (sidePadding * 2)`（例: 400 - 24 = 376pt）として固定します。
       ```swift
       let sidePadding: CGFloat = 12
       let contentWidth = width - (sidePadding * 2) // 400 - 24 = 376pt（完全左右対称固定幅）
       ```
    2. **フレームとパディングの厳密な順序**:
       コンテンツの `VStack` を `.frame(width: contentWidth, alignment: .topLeading)` で固定した上で、外側に `.padding(.horizontal, sidePadding)` を付与します。
       不自然な非対称右パディング（例: 40ptの余白）は設けず、左右均等な対称パディング（各12pt）とし、スクロールバーの出現・消滅にコンテンツ幅が1ピクセルも左右されない構造にします。
    3. **NSScrollView のインセット完全排除 & スクロールバー無効化コンフィギュレーター**:
       [`ScrollViewAntiJitterConfigurator`](../SHARP/ContentView.swift)（`NSViewRepresentable`）を適用し、背後の `NSScrollView` に対して `scrollerStyle = .overlay`、`autohidesScrollers = true`、`hasVerticalScroller = false`（スクロールバー自体の出没を根絶しガター予約を物理的に0化）、`hasHorizontalScroller = false`、`automaticallyAdjustsContentInsets = false`、`contentInsets = NSEdgeInsetsZero`、`scrollerInsets = NSEdgeInsetsZero` を設定して Cocoa からの自動インセット付与やビューポート伸縮を完全に排除します。
  ```swift
  // NSScrollView の完全オーバーレイ＆インセット排除コンフィギュレーター
  struct ScrollViewAntiJitterConfigurator: NSViewRepresentable {
      func makeNSView(context: Context) -> ConfiguratorView { ConfiguratorView() }
      func updateNSView(_ nsView: ConfiguratorView, context: Context) { nsView.applyConfiguration() }
      
      class ConfiguratorView: NSView {
          override func viewDidMoveToWindow() {
              super.viewDidMoveToWindow()
              DispatchQueue.main.async { [weak self] in self?.applyConfiguration() }
          }
          override func viewDidMoveToSuperview() {
              super.viewDidMoveToSuperview()
              DispatchQueue.main.async { [weak self] in self?.applyConfiguration() }
          }
          func applyConfiguration() {
              guard let sv = findParentScrollView() else { return }
              sv.scrollerStyle = .overlay
              sv.autohidesScrollers = true
              sv.hasVerticalScroller = false // スクロールバーの出現による幅変動を根絶（ホイール/トラックパッド操作は完全維持）
              sv.hasHorizontalScroller = false
              sv.verticalScroller?.scrollerStyle = .overlay
              sv.horizontalScroller?.scrollerStyle = .overlay
              sv.automaticallyAdjustsContentInsets = false
              sv.contentInsets = NSEdgeInsetsZero
              sv.scrollerInsets = NSEdgeInsetsZero
          }
          private func findParentScrollView() -> NSScrollView? {
              if let sv = self.enclosingScrollView { return sv }
              var curr: NSView? = self.superview
              while let c = curr {
                  if let sv = c as? NSScrollView { return sv }
                  if let sv = c.enclosingScrollView { return sv }
                  for sub in c.subviews { if let sv = sub as? NSScrollView { return sv } }
                  curr = c.superview
              }
              return nil
          }
      }
  }

  // 完全防壁の適用コード
  @ViewBuilder
  private func sidebarView(width: CGFloat) -> some View {
      let sidePadding: CGFloat = 12
      let contentWidth = width - (sidePadding * 2) // 400 - 24 = 376pt（完全左右対称固定幅）

      VStack(alignment: .leading, spacing: 0) {
          sidebarBranding
              .padding(.top, 8)
              .padding(.horizontal, sidePadding)
              .padding(.bottom, 8)
              .frame(width: width, alignment: .leading)
          
          Divider().opacity(0.15)
          
          ScrollViewReader { proxy in
              ScrollView([.vertical], showsIndicators: false) {
                  VStack(alignment: .leading, spacing: 12) {
                      // 各種設定セクション
                      Spacer()
                  }
                  .frame(width: contentWidth, alignment: .topLeading)
                  .padding(.bottom, 10)
                  .background(ScrollViewAntiJitterConfigurator())
              }
              .scrollIndicators(.never)
              .frame(width: contentWidth, alignment: .topLeading)
              .clipped()
              .onChange(of: scrollTarget) { _, target in ... }
          }
          .frame(width: contentWidth, alignment: .topLeading)
          .padding(.horizontal, sidePadding)
      }
      .frame(width: width, alignment: .topLeading)
      .clipped()
  }
  ```

- **Layer 4: 各セクションカード・折りたたみグループ（`SidebarZone`）の設計規範**
  - **重要（安易な `maxWidth: .infinity` の禁止）**: `SidebarZone`（または `DisclosureGroup`）自体やその `content` に安易に `.frame(maxWidth: .infinity)` を付与しては**いけません**。`ScrollView` 内でスライダー操作時の無効化イベントが親ヘッダーに伝播し、パレット全体の右端が 4px 呼吸するリグレッションを招きます。
  - `SidebarZone` は DepthStereo / SplatStereo の標準通り、シンプルな内部パディング（`padding(.horizontal, 10)` 等）のみにとどめ、内部の `LazyVGrid` に横幅を確定させます。
  - スライダー操作によって現れる派生 UI（例: 演出スタイル切替ボタン）は、`if condition` による動的追加を**禁止**します。
  - 常に配置した上で、条件を満たさない場合は `.disabled(true)` と `.opacity(0.35)` 等で非活性化し、**パレットの縦の高さがスライダー操作中に急変することを完全に防止**します。
  ```swift
  // NG: スライダー操作中に要素が急に出現・消失し、全高が急変してスクロールバー有無が切り替わる
  if settings.panoramaDistance > 0.02 {
      Picker("スタイル", selection: $settings.panoramaProjection) { ... }
  }

  // OK: 常に領域を確保し、条件に応じて disabled + opacity で制御する（高さ・幅が不変）
  LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
      InspectorGridButton(titleKey: "トンネル (内面)", ...)
          .disabled(settings.panoramaDistance <= 0.02)
          .opacity(settings.panoramaDistance <= 0.02 ? 0.35 : 1.0)
      InspectorGridButton(titleKey: "リトルプラネット (凸面)", ...)
          .disabled(settings.panoramaDistance <= 0.02)
          .opacity(settings.panoramaDistance <= 0.02 ? 0.35 : 1.0)
  }
  ```

#### 2.1.3 【重要ケーススタディ】スライダー操作時のツールパレット伸縮・ジッター障害の真因と再発防止の4大鉄則（14時間の調査・根絶記録）

PanorStereo の開発において、スライダー（FOV やカメラ距離）を操作した際にツールパレット（サイドバー）のタブバーやボタン、あるいはパレット全体が 1〜17px 左右にガタガタと伸縮する不具合が発生し、完全根絶までに約14時間を要しました。このような手戻りを今後2度と繰り返さないため、ピクセル解析で判明した全メカニズムと再発防止ルールをここに永久記録します。

```
【実測された Picker の横幅と左右座標の呼吸現象（動画解析データ）】
Frame 0: Picker [1528..1905] (横幅: 378px)
Frame 1: Picker [1545..1906] (横幅: 362px)  ← 16px 縮小・左端が 17px 右へシフト
Frame 2: Picker [1540..1904] (横幅: 365px)
Frame 4: Picker [1537..1906] (横幅: 370px)  ← 再び拡大
Frame 7: Picker [1538..1904] (横幅: 367px)
```

##### ■ ピクセル解析で判明した4大真因
1. **Segmented Picker（`NSSegmentedControl`）の固有幅の脆弱性**:
   SwiftUI の `Picker(...).pickerStyle(.segmented)` は、親から厳格な確定幅が与えられない場合、各セグメントのテキスト長とパディングの合計（Intrinsic Content Width）で描画されます。スライダーのドラッグ中、値の更新や `ResetButton` の状態変化（有効/無効）によってレイアウトパスが毎フレーム走り、Picker の幅計算が 362px 〜 378px の間で激しくブレていました。
2. **他セクション（アスペクト比・立体視）が不動だった理由との対比**:
   アスペクト比や立体視方式、キーフレーム設定セクションはスライダー操作時も 1px も動いていませんでした。その理由は、すべて **`LazyVGrid(columns: [GridItem(.flexible()), ...])`** を持っていたためです。`LazyVGrid` は親の幅を端から端まで 100% 確実に押し広げて固定する「最強の幅アンカー」として機能していました。パノラマ設定セクションだけが `Picker` と `Slider` と `HStack` だけで組まれており、グリッドアンカーが存在しなかったことがブレの根源でした。
3. **安易な `maxWidth: .infinity` によるパレット全体の呼吸現象（リグレッション）**:
   親コンテナ（`SidebarZone` や `DisclosureGroup`）に `.frame(maxWidth: .infinity, alignment: .leading)` を付与したところ、`ScrollView` 内の幅未拘束のレイアウト計算と衝突。スライダー操作時の子要素の無効化が親の `DisclosureGroup` 全体に伝播し、`SidebarZone` の青いヘッダーバーや他のセクションボタンの右端までもが 364px ⇄ 360px（4px）で伸び縮みする「パレット全体の呼吸」を引き起こしました。
4. **UI部品（`ResetButton` 等）のバウンディングボックスの呼吸**:
   アイコン＋パディングのみで幅・高さが明示されていないボタンは、ステート変化（有効／無効、色変化）で微妙なサブピクセルのバウンディングボックス変動を生んでいました。

##### ■ 再発防止の「4大鉄則（Golden Rules）」
1. **【鉄則1】Segmented Picker の単独配置を禁止し、`LazyVGrid` + `InspectorGridButton` に完全統一する**:
   ユーザーの着眼点「パノラマセクションのUIデザインも他のセクションと同じにしてみればいいのでは？」が完全な正解です。選択肢（360°全天球 / 平面展開図 / 自動判定、トンネル / リトルプラネット等）は、すべて `LazyVGrid(columns: [GridItem(.flexible()), ...])` + `InspectorGridButton` のカード型グリッドに統一します。`LazyVGrid` がセクション幅を 100% 物理的に固定するため、スライダーを操作しても 1 ピクセルのブレも生じず、シリーズ全体のUIデザインも美しく統一されます。
2. **【鉄則2】`SidebarZone`（`DisclosureGroup`）に `maxWidth: .infinity` を付与してはならない**:
   `DisclosureGroup` 自体やその `content` に不用意に `maxWidth: .infinity` を付けると、`ScrollView` 内でスライダー操作時の再計算が親ヘッダーに伝播してパレット全体が呼吸します。`SidebarZone` は DepthStereo / SplatStereo と同様にシンプルなパディングのみにとどめ、内部の `LazyVGrid` が自然に幅を固定する構造にします。
3. **【鉄則3】操作ボタン（`ResetButton` 等）は明示的な固定サイズ（24x24pt）を義務付ける**:
   ```swift
   struct ResetButton: View {
       let isModified: Bool
       let action: () -> Void
       var body: some View {
           Button(action: action) {
               Image(systemName: "arrow.counterclockwise")
                   .font(.system(size: 12, weight: .bold))
                   .foregroundColor(isModified ? .blue : .secondary.opacity(0.3))
                   .frame(width: 14, height: 14)
                   .padding(4)
                   .background(
                       RoundedRectangle(cornerRadius: 4)
                           .fill(isModified ? Color.blue.opacity(0.1) : Color.clear)
                   )
           }
           .buttonStyle(.plain)
           .frame(width: 24, height: 24) // 必須: 物理サイズ確定
           .disabled(!isModified)
           .help("デフォルト値にリセット")
       }
   }
   ```
4. **【鉄則4】スライダー操作に伴う派生UIの動的出現（`if condition` による高さ変動）を禁止し、`.disabled` + `.opacity` で常駐させる**:
   スライダーのドラッグ中に UI 要素の出現・消失によってパレット全高が変化すると、スクロールバーの有無が切り替わりガターの発生・消滅による重大なジッターを誘発します。派生 UI は常にレイアウトツリーに常駐させ、条件に応じて `.disabled` と `.opacity` で非活性化します。

#### 2.1.4 スライダー操作のリアルタイム同期とドラッグ保護仕様
- **即時双方向バインディング**:
  スライダー値は `Slider(value: ...)` のドラッグ終了時（`onEditingChanged`）だけでなく、`Binding(get:set:)` を使用してドラッグ中もリアルタイムにレンダラーへ反映させます。
- **固定幅数値入力フィールド (`NumericInput`)**:
  スライダーと対になる数値入力テキストフィールドは、文字数（例: `0.0` から `180.0`）によって横幅が変わらないよう、`.frame(width: 58〜64)` 等の固定幅と `.monospacedDigit()` を必ず適用します。
- **ドラッグ中の高さ不変保証**:
  スライダー操作によって連動する子ビューや兄弟ビューの高さが変化しないよう、レイアウトを静的に固定します。

---

## 3. アーキテクチャ・AIモデル管理・メモリ設計

### 3.1 状態管理と非同期通知モデル
- **Single Source of Truth (`AppSettings` & `ViewParams`)**:
  - アプリ全体の永続化設定はシングルトン [`AppSettings.shared`](../SHARP/AppSettings.swift)（`@AppStorage` + `@Published`）に集約。
  - キーフレームとグローバル設定間で共有されるパラメータ群は値型構造体 [`ViewParams`](../SHARP/ContentView.swift) として定義し、状態の取りこぼしや不整合を防止。
- **設定の世代マイグレーション**:
  - デフォルト値をアップデートで変更する際、既存の `UserDefaults` を壊さず一度だけ新デフォルトへ移行するバージョン付きフラグ（例：`didMigrateLightingBalancedDefaults_v8`、[`SHARPApp.swift`](../SHARP/SHARPApp.swift)）を採用。

### 3.2 BYOM（Bring Your Own Model）と Hugging Face オンデマンド管理
巨大化する AI モデルをアプリ本体に同梱せず、**「軽量なアプリバイナリ配布 ＋ ライセンスクリーンなオンデマンド取得 ＋ 推論後100%メモリ解放」** を標準パターンとしています。

```mermaid
sequenceDiagram
    participant User as ユーザー
    participant UI as DepthInspectorView / Settings
    participant DL as ModelDownloader (Hugging Face API)
    participant FS as ~/Library/Application Support/<App>/Models/
    participant Runner as CoreML / Python Runner
    participant Metal as Metal Renderer (GPU)

    User->>UI: 画像をドロップ / エンジン選択
    alt モデル未導入
        UI->>DL: downloadModel(for: engine)
        DL->>DL: Hugging Face Tree API で .mlpackage / .zip 探索 (候補リポジトリ自動フォールバック)
        DL->>FS: ダウンロード & 自動展開・コンパイル
    end
    UI->>Runner: 推論リクエスト (CGImage)
    Runner->>FS: モデルロード
    Runner->>Metal: Float32 Depth / Mesh 生成
    alt メモリ優先モード (デフォルト ON)
        Runner->>Runner: 推論完了直後にモデルを即時アンロード (OSへメモリ100%返却)
    end
```

- **Hugging Face API ツリー自動解析ダウンローダー**:
  - [`DepthAnythingModelDownloader`](../SHARP/ModelDownloader.swift) は `https://huggingface.co/api/models/{repoId}/tree/main?recursive=true` を叩き、リポジトリ内の `.mlpackage` ディレクトリ構造または `.zip` アーカイブを自動判別してバッチ取得。プライマリリポジトリが応答しない場合は `candidateHuggingFaceRepos` へ自動フォールバックする高い堅牢性を持ちます。
- **保存先の一元化と Finder 連携**:
  - 全モデルを `~/Library/Application Support/DepthStereo/Models/` に統一配置し、設定画面に「モデル保存フォルダを Finder で表示」ボタン（[`SHARPApp.swift`](../SHARP/SHARPApp.swift)）を常設してブラックボックス化を回避。
- **ゼロ常駐メモリ哲学 (`releaseAIModelsAfterGeneration`)**:
  - 推論完了直後に Core ML モデルやサブプロセスを即座に破棄し、数GBの VRAM/RAM を OS へ 100% 返却する「メモリ優先モード」をデフォルト有効化（[`AppSettings.swift`](../SHARP/AppSettings.swift)）。連続作業向けに「速度優先（常駐）」へのトグル切替と「今すぐ手動解放」ボタンも併設。

### 3.3 OS ネイティブ統合（独自プロジェクト形式 & Quick Look Extension）
- **JSON ベースの非破壊プロジェクトフォーマット (`.dstereo` / `.ssplat`)**:
  - [`Info.plist`](../SHARP/Info.plist) にて `UTExportedTypeDeclarations`（`com.okano.depthstereo.project`）を定義。すべての Codable プロパティを `decodeIfPresent` + デフォルト値フォールバックで実装し、**過去バージョンのプロジェクトファイルとの100%後方互換性**を保証（[`Bookmark.init(from:)`](../SHARP/ContentView.swift)）。
- **専用 Thumbnail Extension (`DepthStereoThumbnail`)**:
  - [`ThumbnailProvider.swift`](../DepthStereoThumbnail/ThumbnailProvider.swift) にて `QLThumbnailProvider` を実装。保存された先頭キーフレームのサムネイル画像を `CGImageSource` で高速デコードし、右下に CoreGraphics / CoreText で **ブランドカラーの丸バッジ（エメラルドグリーンの「DS」バッジ）** を動的オーバーレイ描画して Finder アイコンおよび Quick Look に表示。
- **エクスポート時のスマート・ファイル名サフィックス自動付与**:
  - 書き出し設定に応じて `_sbs`, `_hsbs`, `_lrrl`, `_spatial`, `_portrait`, `_x` 等の識別サフィックスを出力ファイル名へ自動付加し、クリエイターのファイル管理ミスを防止。

---

## 4. ドキュメント体系と知識管理ワークフロー

本プロジェクトの大きな特徴は、**「実装前に徹底的な学術・数理・技術調査を行い、それを設計書・仕様書・マニュアル・Web・アプリ内ヘルプへと一気通貫で昇華させる」** ドキュメント駆動開発にあります。

### 4.1 `docs/` ディレクトリの4層構造
[`docs/`](./) 内のドキュメントは、明確に以下の4つの役割に分かれています。

| レイヤー | ドキュメント種別 | 実例ファイル | 目的・スタイル |
| :--- | :--- | :--- | :--- |
| **Layer 1: 基礎研究・数理調査** | 学術論文・数理モデル・競合技術の体系的調査レポート | ・`単眼深度推定と3D空間復元技術の調査.pdf`<br>・`DIBR数理モデルとMetal実装調査.pdf`<br>・`立体視における撮影幾何学、視差設計、および生体適合性の体系的分析.pdf`<br>・[Appleの機械学習モデル「ml-sharp」と「ml-depth-pro」に関する技術分析.md](Appleの機械学習モデル「ml-sharp」と「ml-depth-pro」に関する技術分析：Depth%20Map生成と3D空間処理のメカニズム.md) | 感覚的な実装を避け、ベルコヴィッツ方程式やパーシバル快適帯、2層LDI、再投影一貫性などの数理的根拠を固める。 |
| **Layer 2: 構想・実装計画** | アーキテクチャ刷新・機能単位の実装計画書 | ・[DepthStereo_構想および技術設計レポート.md](DepthStereo_構想および技術設計レポート.md)<br>・[2026-06-26_swing_pivot_gui_implementation_plan.md](2026-06-26_swing_pivot_gui_implementation_plan.md)<br>・[gl_vs_metal_comparison_report.md](gl_vs_metal_comparison_report.md) | 既存資産の流用率計算、Mermaid によるモジュール構成図、Phase 1〜3 の段階的ロードマップを定義。 |
| **Layer 3: 製品仕様・マニュアル** | ソフトウェア仕様書・ユーザーマニュアル | ・[specification.md](specification.md)<br>・[manual_ja.md](manual_ja.md)<br>・[レンチキュラー写真用画像の作成ガイド.md](レンチキュラー写真用画像の作成ガイド.md) | 機能仕様、JSON スキーマ定義、UI セクション構成、バージョン別改善履歴を網羅的に記述。 |
| **Layer 4: 対外発信・エッセイ** | note 記事ドラフト・チュートリアル | ・[note_draft_stereo_tutorial.md](note_draft_stereo_tutorial.md) | 技術の裏側にある思想やストーリーを一般クリエイター向けに翻訳し、Web サイト（`#story`）と連携。 |

> [!IMPORTANT]
> **Git 管理における公開・非公開の境界制御 ([`.gitignore`](../.gitignore))**:
> `docs/*.docx` や `docs/note_draft.md`、`docs/*レポート.md` などの執筆中ドラフトや内部検討ドキュメントは `.gitignore` で除外設定しつつ、完成した仕様書やガイド、PDF、公式 README・ライセンス通知のみをリポジトリにクリーンにコミットする運用がなされています。

### 4.2 5大ドキュメントの日英完全同期ルール
機能追加やバージョンアップの際には、以下の5箇所のドキュメントが**単一のリリースコミット内で同時に更新**されます（コミット `8f15eef` 参照）。

1. **[`README.md`](../README.md)**: GitHub 向けの英語プロフェッショナル概要（Shields.io バッジ、コア機能、Tech Stack 表、インストール手順、ドキュメントリンク）。
2. **[`Readme.text`](../Readme.text)**: 日英併記の時系列リリースノート（最新バージョンの変更点を先頭に追記）。
3. **[`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md) & [`website/credits.html`](../website/credits.html)**: 使用している全 OSS・AI モデルのライセンス全文（MIT, Apache 2.0, Apple ML Research License 等）と Core ML 変換者へのクレジット表記。
4. **アプリ同梱オフラインヘルプ ([`SHARP/help_ja.html`](../SHARP/help_ja.html) / [`SHARP/help_en.html`](../SHARP/help_en.html))**: アプリの「ヘルプ」メニューからインターネット接続なしで閲覧できる HTML マニュアル。
5. **Web オンラインマニュアル ([`website/docs.html`](../website/docs.html) / [`website/docs_en.html`](../website/docs_en.html))**: アプリ同梱ヘルプと同じ CSS デザインシステムを共有しつつ、左サイドバー目次（Sticky TOC）とホーム帰還リンクを備えた Web 版ドキュメント。

---

## 5. Web サイト設計とデザインシステム (`website/`)

[`website/`](../website) ディレクトリは、React や Next.js などの複雑なビルドツールに依存しない **Pure HTML5 + CSS Variables + Vanilla JS** で構築されており、メンテナンス性と表示速度が極限まで高められています。

### 5.1 ビジュアル・アイデンティティ（Obsidian & Spatial Emerald）
[`website/styles.css`](../website/styles.css) で定義されているデザイントークンは、アプリのダーク UI と完全に統一されています。

- **配色パレット**:
  - `--bg-dark: #08090C`（深遠なオブシディアンブラック＋微細な SVG フラクタルノイズオーバーレイ）
  - `--bg-glass: rgba(8, 9, 12, 0.88)` + `backdrop-filter: blur(25px)`（すりガラスナビゲーション＆パネル）
  - `--accent-emerald: #10B981` / `--accent-cyan: #06B6D4`（空間・視差を象徴するグラデーション `--gradient-spatial`）
- **タイポグラフィ**:
  - 見出し：`'Outfit', sans-serif`（Weight 700〜900、レタースペーシング `-0.02em`）
  - 本文：`'Inter', 'Noto Sans JP', sans-serif`
  - 和のアクセント：画面右端に固定配置された縦書きキャッチコピー（`.tategaki`：`writing-mode: vertical-rl`、`'Noto Serif JP'`、「空間を、再定義する。」）が独自の美学を演出（[`index.html`](../website/index.html)、[`styles.css`](../website/styles.css)）。
- **アニメーション演出**:
  - アプリアイコンの浮遊アニメーション（`@keyframes heroIconFloat`）とホバー時のシアン発光。
  - スクロール連動のフェードイン（`.reveal` クラスと `revealOnScroll` 関数）。

### 5.2 ランディングページの標準セクション構成 ([`website/index.html`](../website/index.html))
今後の macOS アプリ公式サイトでもそのままテンプレート化できる黄金構成です。

1. **macOS 専用固定トップバナー (`.mac-exclusive-banner`)**: 「 DepthStereo は macOS 専用アプリケーションです。」を最上部に常時表示。
2. **グラスモーフィズム・ナビゲーション (`nav`)**: ロゴ、アンカーリンク（機能・テクノロジー・ダウンロード）、オンラインマニュアルリンク、日英切替トグル（`#lang-toggle`）、無料ダウンロード CTA。
3. **ヒーローセクション (`.hero`)**: 大判アプリアイコン（クリックで `#download` へスクロール）＋ 左ボーダー付きすりガラスパネル（バージョンバッジ、キャッチコピー、メイン CTA）。
4. **プロジェクト概要 & 開発ストーリー (`.about-project` / `.dev-story`)**: アプリの核となる価値提案と、開発背景を綴った note エッセイへの誘導カード。
5. **4大機能ギャラリー (`.feature-gallery`)**: 「AI 生成」「立体視」「カメラワーク」「プロジェクト管理」の4項目を、バッジ＋解説＋スクリーンショット（`feat_*.png`）のカードで視覚的に紹介。
6. **テクノロジーグリッド (`.tech`)**: `CoreML Inference`, `Metal Native`, `AVFoundation`, `SwiftUI Native` の4つの技術ピラーと研究論文へのリンク、および「メモリ100%自動解放」の安心設計アピール。
7. **ダウンロード CTA (`.download`)**: `DepthStereo.dmg` への直接リンクとシステム要件（`macOS 14.0+ / Apple Silicon Required`）。
8. **更新履歴 (`.updates`)**: バージョンタグ・リリース日・変更点リスト。
9. **免責事項・BYOM ライセンス明記 (`.disclaimer`)**: 非商用・実験プロジェクトであること、および AI モデルが BYOM 方式であることの透明な開示。
10. **フッター (`footer`)**: ロゴ、SNS リンク（Instagram）、プライバシーポリシー（[`privacy.html`](../website/privacy.html)：オンデバイス処理・テレメトリ収集なしの明記）、謝辞（[`credits.html`](../website/credits.html)）。

### 5.3 クライアントサイド i18n と動的「本日更新！」バッジ ([`website/script.js`](../website/script.js))
- **`data-i18n` 属性による瞬時日英切替**: HTML 要素に `data-i18n="key"` を付与し、`script.js` 内の `translations` オブジェクト（`ja` / `en`）で `<meta>` タグから本文、マニュアルリンク先（`docs.html` ⇄ `docs_en.html`）まで一括置換。選択言語は `localStorage.getItem('preferred-lang')` に保存。
- **リリース日判定による自動バッジ付与**: `hero-version` 内の日付（`YYYY.MM.DD`）を正規表現でパースし、閲覧者のローカル日付と一致する場合は自動的に **`本日更新！` / `Updated Today!`** バッジを動的に挿入（[`script.js`](../website/script.js)）。
- **キャッシュバスティングの徹底**: バージョンアップ時は `styles.css?v=0.2.1`、`script.js?v=0.2.1`、`share.jpg?v=0.2.1` のようにクエリパラメータを全更新してブラウザ・SNS キャッシュを確実に無効化。

---

## 6. ビルド・パッケージング・OTA アップデート機構

Sparkle 等の外部フレームワークに依存せず、**純正 API と静的 JSON だけで完結する軽量・堅牢な配布＆自動更新エコシステム**を構築しています。

```mermaid
flowchart LR
    subgraph Dev["ローカル開発環境"]
        Xcode["xcodebuild (Release / arm64)"] --> App["DepthStereo.app"]
        App --> DMGScript["build_dmg.sh (create-dmg)"]
        DMGScript --> DMG["website/DepthStereo.dmg"]
        UpdateJSON["website/update.json"]
    end

    subgraph Server["Web サーバー (depthstereo.p-media.jp)"]
        HostedJSON["/update.json"]
        HostedDMG["/DepthStereo.dmg"]
    end

    subgraph Client["ユーザー環境 (DepthStereo.app)"]
        UM["UpdateManager.swift"]
        DLDir["~/Downloads/DepthStereo.dmg"]
        Workspace["NSWorkspace.shared.open()"]
    end

    DMG -->|デプロイ| HostedDMG
    UpdateJSON -->|デプロイ| HostedJSON
    UM -->|1. バージョン確認| HostedJSON
    UM -->|2. アプリ内直接DL| HostedDMG
    UM -->|3. 保存| DLDir
    DLDir -->|4. 自動マウント & アプリ終了| Workspace
```

### 6.1 ワンコマンド DMG ビルドスクリプト ([`build_dmg.sh`](../build_dmg.sh))
1. 古いビルド成果物（`build_derived` および `*.dmg`）をクリーンアップ。
2. `xcodebuild -project DepthStereo.xcodeproj -scheme DepthStereo -configuration Release -arch arm64` で Apple Silicon ネイティブバイナリをビルド。
3. `create-dmg` を用いてウィンドウサイズ（`600×400`）、アプリアイコン座標（`150, 150`）、Applications ドロップリンク座標（`450, 150`）を整えた美しいインストーラ DMG を生成。
4. 生成された DMG をそのまま `website/DepthStereo.dmg` へ自動コピーし、Web デプロイ準備を完了。

### 6.2 アプリ内自己完結型 OTA アップデーター ([`UpdateManager.swift`](../SHARP/UpdateManager.swift))
1. **メタデータ取得**: `https://depthstereo.p-media.jp/update.json`（[`website/update.json`](../website/update.json)）をキャッシュ無視（`.reloadIgnoringLocalAndRemoteCacheData`）で取得し、セマンティックバージョニング比較を実行。
2. **「このバージョンをスキップ」機能**: `UserDefaults`（`DepthStereo_SkippedVersion`）で特定バージョンの通知スキップをサポート。
3. **ブラウザ不要のアプリ内インストーラ起動**:
   - [`UpdateNotificationSheet`](../SHARP/UpdateManager.swift) 上で日英リリースノートを表示し、「今すぐアップデート」を押すと `URLSessionDownloadDelegate` で進捗バー（MB 表示付き）を描画しながら `~/Downloads/DepthStereo.dmg` へ直接ダウンロード。
   - ダウンロード完了と同時に `NSWorkspace.shared.open(destinationURL)` で DMG を自動マウントして Finder で開き、1.2秒後に `NSApplication.shared.terminate(nil)` で自身を安全に終了してドラッグ＆ドロップ上書きを促すシームレスな UX。

---

## 7. 次期 macOS アプリ開発に向けた継承チェックリスト（テンプレート指針）

今後、新しい macOS アプリプロジェクトを立ち上げる際は、以下の構成とワークフローをそのままボイラープレートとして採用することで、DepthStereo と同等の品質・ブランド統一感を最速で実現できます。

### 📁 推奨ディレクトリ構造テンプレート
```text
<ProjectName>/
├── <ProjectName>.xcodeproj/
├── <ProjectName>/                      # メインアプリターゲット
│   ├── <ProjectName>App.swift          # AppDelegate (DarkAqua固定), MenuModel, SettingsView, AboutView
│   ├── ContentView.swift               # メインビュー, ランディング画面, ツールバー, インスペクター, カスタムUI部品
│   ├── AppSettings.swift               # @AppStorage / @Published 一元管理 + フォントスケーリング拡張
│   ├── UpdateManager.swift             # update.json 連携 OTA アップデーター + 通知シート
│   ├── ModelDownloader.swift           # Hugging Face API オンデマンド Core ML ダウンローダー
│   ├── HelpView.swift                  # WKWebView オフラインヘルプビューアー
│   ├── help_ja.html / help_en.html     # アプリ同梱オフラインマニュアル (日英)
│   ├── ja.lproj / en.lproj             # Localizable.strings (日英ローカライズ)
│   └── Info.plist                      # 独自プロジェクト拡張子 (UTExportedTypeDeclarations)
├── <ProjectName>Thumbnail/             # Finder サムネイル & Quick Look 拡張ターゲット
│   └── ThumbnailProvider.swift         # QLThumbnailProvider + ブランド丸バッジ CoreGraphics 描画
├── scripts/
│   └── model_conversion/               # PyTorch -> Core ML (.mlpackage) 変換スクリプト群
├── docs/                               # 4層ドキュメント (基礎調査PDF / 設計書 / 仕様書 / マニュアル)
├── website/                            # 公式サイト & OTA 配信ディレクトリ
│   ├── index.html                      # ランディングページ (data-i18n 対応)
│   ├── styles.css                      # Obsidian & アクセントカラー CSS Variables
│   ├── script.js                       # 日英翻訳辞書 + 本日更新バッジ自動判定
│   ├── docs.html / docs_en.html        # オンラインマニュアル (Sticky サイドバー付き)
│   ├── credits.html / privacy.html     # OSS/AI謝辞 & オンデバイス・プライバシーポリシー
│   ├── update.json                     # OTA アップデート用メタデータ
│   └── assets/                         # アイコン, OGP (share.jpg), 機能紹介画像
├── README.md                           # GitHub 向け英語 README (バッジ・技術スタック付き)
├── Readme.text                         # 日英併記リリースノート履歴
├── THIRD_PARTY_NOTICES.md              # OSS / AI モデルライセンス全文
└── build_dmg.sh                        # Release ビルド + create-dmg + website 配置スクリプト
```

### ✅ リリース時の「10点同期チェックリスト」
新バージョン（`vX.Y.Z`）をリリースする際は、以下の10項目を一括更新してタグ付きコミット（`chore: release <App> vX.Y.Z ...`）を作成します。

1. [ ] `SHARP/Info.plist` および `<Thumbnail>/Info.plist` の `CFBundleShortVersionString` / `CFBundleVersion`
2. [ ] `UpdateManager.swift` のフォールバックバージョン文字列
3. [ ] `ja.lproj/Localizable.strings` および `en.lproj/Localizable.strings` の新規 UI キー追加
4. [ ] `THIRD_PARTY_NOTICES.md` および `website/credits.html`（新規 AI モデルや OSS 追加時）
5. [ ] `SHARP/help_ja.html` および `SHARP/help_en.html`（アプリ内ヘルプの更新）
6. [ ] `website/docs.html` および `website/docs_en.html`（オンラインマニュアルの更新）
7. [ ] `website/index.html`（`?v=X.Y.Z` キャッシュバスター、更新履歴枠の追加）および `website/script.js`（`hero-version` と日英更新履歴テキスト）
8. [ ] `website/update.json`（`latest_version`, `release_date`, 日英 `changelog`）
9. [ ] `README.md`（バージョンバッジ・機能一覧）および `Readme.text`（日英リリースノート追記）
10. [ ] `build_dmg.sh` の `VERSION` を更新して実行し、`website/<App>.dmg` を生成

### ✅ UI/UX 実装・保守時の「アンチ・ジッター（レイアウト乱れ防止）検証チェックリスト」
ツールパレットの伸縮・ブレ不良を根絶するため、UI を新規作成・改修した際は以下を必ず検証します。

1. [ ] **親 HStack のアライメント**: `sidebarView` の配置が `.frame(width: inspectorWidth, alignment: .topLeading)` となっているか（デフォルト `.center` による左右ブレの防止）。
2. [ ] **幅固定とグリッドアンカー**: `sidebarView` のルートコンテナおよび `ScrollView` 内 `VStack` が `contentWidth` で固定され、各セクションの選択コントロールが `LazyVGrid` + `InspectorGridButton` で組まれているか（セグメンテッド Picker の単独配置禁止）。
3. [ ] **SidebarZone への不要制約の排除**: `SidebarZone`（`DisclosureGroup`）自体やその `content` に安易な `.frame(maxWidth: .infinity)` を付与していないか（パレット全体の呼吸現象防止）。
4. [ ] **スクロールバー出現時の安定性**: ウィンドウの高さを伸縮させ、縦スクロールバーが現れたり消えたりしても、サイドバー幅・Divider 位置・左余白が 1px も動かないか。
5. [ ] **スライダー操作中の座標ロック**: スライダーを端から端までドラッグ操作している間、パレットの幅や各ボタン・タブが伸縮せず、マウスカーソルがつまみから外れないか。
6. [ ] **動的 UI 出現時の幅・高さ維持**: 条件付きで出現するコントロールが表示・非表示になっても、周囲の UI の横幅や左右位置、縦の高さが一切動かないか（`if condition` ではなく `.disabled` + `.opacity` の常駐制御）。
7. [ ] **操作ボタンの物理サイズ固定**: `ResetButton` 等の補助ボタンが `.frame(width: 24, height: 24)` 等で物理サイズを確定されているか。
