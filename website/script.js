document.addEventListener('DOMContentLoaded', () => {
    // Translation Data
    const translations = {
        'ja': {
            'meta-desc': 'PanorStereo - 単眼360°全天球パノラマ写真から創る高精度AI全方位立体視 & 空間ビデオ制作スタジオ',
            'title': 'PanorStereo | 360° 全天球パノラマ AI 立体視 & 空間ビデオ制作スタジオ',
            'mac-exclusive': ' PanorStereo は macOS 専用アプリケーションです。',
            'nav-features': '機能',
            'nav-tech': 'テクノロジー',
            'nav-download': 'ダウンロード',
            'btn-get-beta': '無料ダウンロード',
            'hero-title': '<span>全天球を超え、</span><br><span>空間を再構築する。</span>',
            'hero-version': 'v0.3.3 (2026.11.21)',
            'dev-status-badge': '開発初期・現在開発中',
            'hero-subtitle': 'PanorStereo は、単眼360°全天球パノラマ写真から先端AIが高精度な全方位深度を自動解析し、Gururin方式ビューアー・ODS立体視・空間ビデオを生成する macOS 専用アプリケーションです。',
            'about-desc': 'PanorStereo は、最先端のパノラマ深度推定AI技術（DAP 360° / MoGe-2 / Depth Anything 3 & V2 / Apple Depth Pro）を活用し、元パノラマ写真の解像度とディテールを100%無劣化で保ったまま高品質な全方位立体視（ODS）と空間ビデオを制作・鑑賞することに特化した、macOS専用のクリエイティブスタジオです。',
            'btn-try-free': '今すぐ無料ダウンロード',
            'btn-view-features': '機能を見る',
            'story-badge': 'Development Story',
            'story-title': '書割の背後に広がる虚無を塗りつぶす作業について【じじネタ】',
            'story-description': '一枚の平面写真から立体映像を合成する最新技術は、被写体の裏側に生じる「空白の穴」や輪郭の滲みを埋めるために、涙ぐましいほどの数理的隠蔽工作を繰り返している。見てもいない裏側をもっともらしく捏造する技術の進化と、私たちが生きる社会の書割性について。',
            'story-btn-text': '開発エッセイを読む (note)',
            'feat-header-title': '研ぎ澄まされた機能',
            'feat-header-subtitle': 'AI とグラフィックス技術の結晶が、クリエイティビティを加速させます。',
            'feat-1-title': '単眼パノラマから全方位3D空間へ',
            'feat-1-desc': 'DAP (Depth Any Panoramas 360° 1536×768) により、全天球写真の境界接合部も破綻なくシームレスに解析。元写真の解像度を1ピクセルも損なうことなく高精細な立体空間を立ち上げます。',
            'feat-2-title': 'ODS 全方位立体視 & Gururin ビューアー',
            'feat-2-desc': '視線追従 Omnidirectional Stereo (ODS) 幾何学と、直感的に360°見回せるGururin方式ビューアーを完全統合。Side-by-Side、アナグリフ、空間ビデオ出力に対応。',
            'feat-3-title': 'リトルプラネット & 4-DOF カメラワーク',
            'feat-3-desc': '視軸傾き（Roll）・水平垂直パン・FOV 1°〜175°・カメラ距離（Distance）を操り、惑星を俯瞰するリトルプラネットから内部トンネル演出までシネマティックに生成。',
            'feat-4-title': '統合プロジェクト形式 .pstereo',
            'feat-4-desc': '全方位深度マップ、カメラワーク、視差調整、表示パラメータを非破壊プロジェクト「.pstereo」に完全保存。macOS Finder のカスタムサムネイルおよび Quick Look プレビューに対応。',
            'tech-header-title': 'Powered by State-of-the-Art Tech',
            'tech-header-subtitle': 'DAP 360°、Apple Depth Pro、Metal レンダリング技術を核とし、Apple Silicon に最適化された至高のパフォーマンス。',
            'about-sharp-content': `<p>PanorStereo は、全天球パノラマ専用の最先端深度推定モデル「<a href="https://github.com/carlwh/Depth-Any-Panoramas" target="_blank" class="tech-link">DAP (Depth Any Panoramas)</a>」をはじめ、Apple ML Research の「<a href="https://apple.github.io/ml-depth-pro/" target="_blank" class="tech-link">Apple Depth Pro</a>」や MoGe-2、Depth Anything シリーズに対応しています。Apple Silicon の Metal シェーダーによる球面レイトレーシングと ODS（Omnidirectional Stereo）幾何学演算を駆使し、60fps+ の滑らかなリアルタイム立体視レンダリングを実現します。<br><span style="font-size: 0.9rem; color: #f8fafc; display: block; margin-top: 10px;">※本アプリは推論完了と同時にモデルメモリを100%自動解放する安心設計を採用しており、大解像度パノラマの作業時も Mac を常に軽快に保ちます。</span></p>`,
            'upd-header-title': '更新履歴',
            'upd-header-subtitle': '安定性とパフォーマンスの向上のため、進化し続けます。',
            'upd-033-1': '【PanorStereo 0.3.3 アップデート】次世代「Apple Depth Pro 2 (Core ML)」深度エンジンの新搭載：動画一貫性と実寸深度を両立する Small (超高速・約51MB)、Base (バランス・約188MB)、Large (超高精細・約891MB) の3モデルを新サポート。',
            'upd-033-2': '2%〜98%パーセンタイル外れ値除去による深度正規化の最適化と、インスペクターパレットおよび環境設定画面の深度モデル選択UI拡張。',
            'upd-032-1': '【PanorStereo 0.3.2 アップデート】パノラマ「カメラ引き距離（Distance）」の調整範囲を 0〜1212 に拡張（0=球中心 / 500=球面 / 606=Gururin標準 / 1212=最大引き）：球面内側〜球中心へのズームインからリトルプラネットまで連続制御に対応。',
            'upd-032-2': 'Metal シェーダー（DepthMeshRenderer）の距離正規化計算を全範囲で統一修正し、低値域でも破綻なく滑らかなレンダリングを実現。',
            'upd-031-1': '【PanorStereo 0.3.1 アップデート】360° 全天球 ERP 動画書き出しの立体視方式対応（SBS / Half-SBS / LR・RL / 偏光 / アナグリフ / 2D / Depth 出力）。',
            'upd-031-2': 'パノラマ立体視プレビューの視差スケーリング改善（fovStereoScale 導入 & 32ステップ・レイマーチング高精度化）。',
            'upd-031-3': '動画出力モードの初期設定を「構図切り出し」に最適化し、構図切り出し動画書き出しにおける Depth モード出力に対応。',
            'upd-030-1': '【PanorStereo 0.3.0 アップデート】パノラマ動画スタイル（360°水平回転・360°垂直回転・360°ロール・スイング等）の完全修復：全天球パノラマ用Yaw/Pitch角度と3Dカメラベクトルの完全同期を実現。',
            'upd-030-2': 'パノラマモードにおける回転アニメーションや手ブレ・揺れ演出が確実に再生・書き出しされるよう内部補間ロジックを修復。',
            'upd-030-3': 'StereoStudioCore 共通パッケージ統合による基盤の刷新（Spatial Photo・Portrait HEIC・動画エクスポーター・人間工学計算・About/Help UIの共通化）。',
            'upd-030-4': 'Core ML モデル共有探索の自動化、RGB+D PNG 直接インポート（*_rgbd.png）、スタジオ設定コピー／ペースト（⌘⌥C / ⌘⌥V）に対応。',
            'upd-020-1': '【PanorStereo 0.2.0 アップデート】StereoStudioCore 共通パッケージ統合による基盤の刷新（Spatial Photo・Portrait HEIC・動画エクスポーター・人間工学計算・About/Help UIの共通化）。',
            'upd-020-2': 'Core ML モデル共有探索の自動化（PanorStereo / DepthStereo / SplatStereo 間でダウンロード済みモデルを再ダウンロード不要で自動共有）。',
            'upd-020-3': 'RGB+D PNG（*_rgbd.png）直接インポートに対応：カラーと16-bit深度を自動分離し、AI再推論なしで即座に立体視編集を開始可能。',
            'upd-020-4': 'シリーズ横断の「スタジオ設定コピー／ペースト（⌘⌥C / ⌘⌥V）」を搭載し、3アプリ間で視差・深度・色調設定をシームレスに連携。',
            'upd-010-1': '【PanorStereo 0.1.0 アップデート】Gururin 方式パノラマ映像演出システム（見回し・視軸傾きRoll・FOV 1°〜175°超望遠〜超広角フルレンジ・正面リセット）の本格統合。',
            'upd-010-2': 'カメラ引き距離（Distance）による「リトルプラネット（3D惑星）」および「トンネルビュー」表現と球面レイトレーシングの実装。',
            'upd-010-3': 'パノラマ専用 360° 回転モーションプリセット（水平・垂直・ロール回転）＆球面Slerp視点補間。',
            'upd-010-4': 'インスペクターUIの体系的刷新（5タブ構成＆スコープ設計）および「全KF適用」一括反映機能の搭載。',
            'upd-001-1': '【PanorStereo 0.0.1 初期プレビュー公開】360° 全天球パノラマ（Equirectangular）専用 3D ステレオ変換エンジンの誕生。',
            'upd-001-2': 'DAP (Depth Any Panoramas 360° 1536x768) 全方位メトリック深度推定エンジンの新規統合。',
            'upd-001-3': 'Gururin 方式 360° 全天球パノラマ・ビューアー（マウス視点パン、FOV調整、視点リセット）および ODS 立体視プレビュー。',
            'dl-title': '体験を、今すぐ。',
            'dl-subtitle': 'PanorStereo v0.3.3 がリリースされました。',
            'btn-download': 'PanorStereo をダウンロード',
            'dl-support': 'Supported on macOS 14.0+ (Apple Silicon Required)',
            'dev-notice-box': '<strong>【開発初期・開発中のソフトウェアに関するご注意】</strong><p>PanorStereo は現在開発中であり、特に開発初期段階（v0.3系）にあります。ダウンロードしてご利用いただくユーザーには、アプリの仕様向上およびデバッグ作業にお付き合いいただく形となります。動作の不安定さや予期せぬ不具合、今後の仕様変更の可能性がありますので、あらかじめご了承のうえお試しください。</p>',
            'foot-doc': 'オンラインマニュアル',
            'foot-privacy': 'プライバシーポリシー',
            'foot-credits': '謝辞',
            'foot-instagram': 'Instagram',
            'disclaimer-title': '免責事項 / 開発状況・ライセンスに関するご注意',
            'disclaimer-content': '本アプリケーション（PanorStereo）は、現在開発中（開発初期段階）の実験的な個人開発プロジェクトであり、いかなる商業的活動も行っておらず、将来的な商用化も意図していません。ダウンロードしてご利用いただくユーザーには、アプリの仕様向上およびデバッグ作業にお付き合いいただく形となりますため、動作の不安定さや不具合、今後の仕様変更の可能性をあらかじめご了承ください。本アプリで使用される AI 技術（DAP、Apple Depth Pro、Depth Anything V2 等）およびそのモデルファイルは、各提供元の研究・実験目的ライセンスに準拠しています。アプリ内にモデルのバイナリや重みデータ（Weights）は同梱されておらず、ユーザー自身でダウンロードしてご利用いただく「Bring Your Own Model (BYOM)」方式を採用しています。',
            'lang-toggle': 'English'
        },        'en': {
            'meta-desc': 'PanorStereo - High-Fidelity 360° Equirectangular AI Stereoscopic & Spatial Video Studio',
            'title': 'PanorStereo | 360° Panoramic AI Stereoscopic Studio',
            'mac-exclusive': ' PanorStereo is exclusively designed for macOS.',
            'nav-features': 'Features',
            'nav-tech': 'Technology',
            'nav-download': 'Download',
            'btn-get-beta': 'Free Download',
            'hero-title': '<span>Beyond the Sphere,</span><br><span>Panoramas Reconstructed in 3D.</span>',
            'hero-version': 'v0.3.3 (2026.11.21)',
            'dev-status-badge': 'Early Development',
            'hero-subtitle': 'PanorStereo transforms monocular 360° equirectangular panoramas into immersive stereoscopic 3D scenes using advanced AI omnidirectional depth estimation.',
            'about-desc': 'PanorStereo harnesses cutting-edge AI depth models (DAP 360°, MoGe-2, Depth Anything 3 & V2, Apple Depth Pro) to craft pristine stereoscopic 3D while preserving 100% of original panorama resolution.',
            'btn-try-free': 'Download for Free',
            'btn-view-features': 'Explore Features',
            'story-badge': 'Development Story',
            'story-title': 'On the Task of Filling in the Void Behind the Scenery [Current Events]',
            'story-description': 'Cutting-edge techniques for synthesizing 3D stereoscopic imagery from a single 2D photo perform meticulous mathematical maneuvers to fill disoccluded voids and edge halos. An authentic essay on the evolution of hallucinating unseen perspectives and the theatrical scenery of our modern society.',
            'story-btn-text': 'Read Essay (note)',
            'feat-header-title': 'Refined Features',
            'feat-header-subtitle': 'Where AI depth meets native Metal graphics performance.',
            'feat-1-title': 'Monocular Panorama to Omnidirectional 3D',
            'feat-1-desc': 'DAP (Depth Any Panoramas 360° 1536×768) achieves seamless omnidirectional metric depth estimation with zero boundary artifacts, preserving 100% of original image resolution.',
            'feat-2-title': 'ODS Omnidirectional Stereo & Gururin Viewer',
            'feat-2-desc': 'Fully integrates ray-traced Omnidirectional Stereo (ODS) and intuitive Gururin-style 360° navigation. Supports Side-by-Side, Anaglyph, and Spatial Video export.',
            'feat-3-title': 'Little Planet & 4-DOF Camera Motion',
            'feat-3-desc': 'Master Roll tilt, Pan/Tilt, ultra-wide FOV (1° to 175°), and Distance to render stunning Little Planet globes or interior tunnel perspectives.',
            'feat-4-title': 'Unified .pstereo Project Format',
            'feat-4-desc': 'Non-destructively preserves omnidirectional depth maps, camera paths, and stereo calibration in native .pstereo format with Finder thumbnails and Quick Look.',
            'tech-header-title': 'Powered by State-of-the-Art Tech',
            'tech-header-subtitle': 'Powered by DAP 360°, Apple Depth Pro, and hardware-accelerated Metal rendering on Apple Silicon.',
            'about-sharp-content': `<p>PanorStereo harnesses cutting-edge panorama depth estimation including <a href="https://github.com/carlwh/Depth-Any-Panoramas" target="_blank" class="tech-link">DAP (Depth Any Panoramas)</a>, Apple ML Research's <a href="https://apple.github.io/ml-depth-pro/" target="_blank" class="tech-link">Apple Depth Pro</a>, MoGe-2, and Depth Anything. Powered by native Metal raytracing and ODS geometry on Apple Silicon, it delivers buttery-smooth 60fps+ stereoscopic 3D rendering.<br><span style="font-size: 0.9rem; color: #f8fafc; display: block; margin-top: 10px;">*Inference automatically returns 100% of memory to macOS upon completion, keeping your Mac fast and responsive.</span></p>`,
            'upd-header-title': 'Changelog',
            'upd-header-subtitle': 'Continuous evolution for peak stability and performance.',
            'upd-033-1': '[PanorStereo 0.3.3 Update] Next-Gen Apple Depth Pro 2 (Core ML) Depth Engines: Added support for Small (~51MB ultra-fast), Base (~188MB balanced), and Large (~891MB ultra-sharp) models combining temporal video consistency with metric depth.',
            'upd-033-2': 'Robust 2%-98% percentile disparity normalization and expanded depth engine selection UI in Depth Visualization Inspector and App Settings.',
            'upd-032-1': '[PanorStereo 0.3.2 Update] Expanded Panoramic Camera Distance range to 0–1212 (0=Sphere Center / 500=Surface / 606=Gururin Standard / 1212=Max Pullback) for seamless zoom-in from inside the sphere to Little Planet.',
            'upd-032-2': 'Unified Metal shader (DepthMeshRenderer) distance normalization across the full 0–1212 range for smooth, artifact-free rendering near and inside the sphere center.',
            'upd-031-1': '[PanorStereo 0.3.1 Update] 360° Equirectangular ERP Video Export with Inspector Stereo Modes (SBS, Half-SBS, LR/RL, Interlaced, Anaglyph, 2D, and Depth).',
            'upd-031-2': 'Panoramic stereo preview parallax scaling optimization with fovStereoScale compensation and 32-step raymarching precision.',
            'upd-031-3': 'Defaulted video export mode to Framing Crop on launch and added Depth pass video export support in Framing Crop mode.',
            'upd-030-1': '[PanorStereo 0.3.0 Update] Flawless Panoramic Motion Presets: Fully restored and synchronized spherical Yaw/Pitch coordinates with 3D camera vectors for 360° Horizontal Orbit, 360° Vertical Flip, and 360° Roll.',
            'upd-030-2': 'Resolved keyframe animation freezing in panoramic projection mode, ensuring all rotations, swings, and camera shake dynamics play smoothly.',
            'upd-030-3': 'Integrated StereoStudioCore shared framework (unified Spatial Photo, Portrait Depth HEIC, stereo video exporters, and ergonomic math).',
            'upd-030-4': 'Automated cross-series Core ML model locator, direct RGB+D PNG (*_rgbd.png) import, and cross-series Studio Clipboard (⌘⌥C / ⌘⌥V).',
            'upd-020-1': '[PanorStereo 0.2.0 Update] Integrated StereoStudioCore shared framework (unified Spatial Photo, Portrait Depth HEIC, stereo video exporters, ergonomic math, and About/Help UI).',
            'upd-020-2': 'Automatic cross-series Core ML model sharing across PanorStereo, DepthStereo, and SplatStereo with zero redundant downloads.',
            'upd-020-3': 'Direct RGB+D PNG (*_rgbd.png) import: automatically splits side-by-side color and 16-bit depth without re-running AI inference.',
            'upd-020-4': 'Cross-Series Studio Preset Copy/Paste (⌘⌥C / ⌘⌥V) to transfer stereo parallax, depth, and color settings seamlessly across apps.',
            'upd-010-1': '[PanorStereo 0.1.0 Update] Gururin-style panoramic cinematography tools (Yaw, Pitch, view-axis Roll, extended FOV 1° to 175°, and Front Horizon Reset).',
            'upd-010-2': 'Camera Distance control enabling exterior Little Planet (3D Globe) and interior Tunnel View projections with analytic ray-sphere intersection.',
            'upd-010-3': 'Dedicated 360° continuous rotation motion presets (Horizontal, Vertical, Barrel Roll) and spherical Slerp interpolation.',
            'upd-010-4': 'Re-architected 5-tab studio inspector UI with one-click "Apply to All Keyframes" batch unification.',
            'upd-001-1': '[PanorStereo 0.0.1 Initial Early Preview] First preview release of the dedicated 360° Equirectangular panoramic stereoscopic 3D studio.',
            'upd-001-2': 'Integrated DAP (Depth Any Panoramas 360° 1536x768) omnidirectional metric depth estimation engine.',
            'upd-001-3': 'Gururin-style 360° viewer (drag-to-look, FOV zoom, horizon reset) and real-time ODS stereo preview.',
            'dl-title': 'Experience it, Right Now.',
            'dl-subtitle': 'PanorStereo v0.3.3 has been released.',
            'btn-download': 'Download PanorStereo',
            'dl-support': 'Supported on macOS 14.0+ (Apple Silicon Required)',
            'dev-notice-box': '<strong>[Early Development Notice]</strong><p>PanorStereo is currently under active development and is in an early stage of development (v0.3.x). Users who download and use this application will be participating in improving its specifications and debugging. Please expect potential instability, bugs, and breaking changes as development progresses.</p>',
            'foot-doc': 'Online Manual',
            'foot-privacy': 'Privacy Policy',
            'foot-credits': 'Acknowledgments',
            'foot-instagram': 'Instagram',
            'disclaimer-title': 'Disclaimer, Development Status & Licensing Note',
            'disclaimer-content': 'PanorStereo is a personal, experimental project currently in an early stage of development. It is strictly non-commercial and is not intended for any commercial activities. Users who download and use this application will be participating in ongoing specification improvements and debugging; please expect potential bugs, instability, or specification changes. The AI technologies (DAP, Apple Depth Pro, Depth Anything V2, etc.) and pre-trained models used for depth estimation are subject to their respective research and experimental licenses. Model files are not bundled with this application; it utilizes a Bring Your Own Model (BYOM) framework where users download and install models individually under their own responsibility.',
            'lang-toggle': '日本語'
        }
    };

    const urlLang = new URLSearchParams(window.location.search).get('lang');
    let currentLang = (urlLang === 'ja' || urlLang === 'en')
        ? urlLang
        : (localStorage.getItem('preferred-lang') || 'ja');

    const updateContent = (lang) => {
        document.querySelectorAll('[data-i18n]').forEach(element => {
            const key = element.getAttribute('data-i18n');
            if (translations[lang][key]) {
                if (element.tagName === 'META') {
                    element.setAttribute('content', translations[lang][key]);
                } else {
                    element.innerHTML = translations[lang][key];
                }

                // Handle version badge
                if (key === 'hero-version') {
                    const versionText = translations[lang][key];
                    const dateMatch = versionText.match(/(\d{4})\.(\d{2})\.(\d{2})/);
                    if (dateMatch) {
                        const [_, year, month, day] = dateMatch;
                        const today = new Date();
                        // Use local date for comparison
                        const isToday = today.getFullYear() === parseInt(year) && 
                                        (today.getMonth() + 1) === parseInt(month) && 
                                        today.getDate() === parseInt(day);
                        
                        if (isToday) {
                            const badgeText = lang === 'ja' ? '本日更新！' : 'Updated Today!';
                            element.innerHTML = `${versionText} <span class="new-update-badge">${badgeText}</span>`;
                        }
                    }
                }
            }
        });
        
        // Update documentation link based on language
        document.querySelectorAll('[data-i18n="foot-doc"]').forEach(link => {
            link.href = lang === 'ja' ? 'docs.html' : 'docs_en.html';
        });

        // Update story note link based on language
        document.querySelectorAll('.btn-story').forEach(link => {
            link.href = lang === 'ja' 
                ? 'https://note.com/haeckel/n/nb026906c1fec' 
                : 'https://note.com/haeckel/n/nb026906c1fec?hl=en';
        });
        
        const langToggle = document.getElementById('lang-toggle');
        if (langToggle) {
            langToggle.textContent = translations[lang]['lang-toggle'];
        }
        
        document.documentElement.lang = lang;
        localStorage.setItem('preferred-lang', lang);
    };

    const langToggleBtn = document.getElementById('lang-toggle');
    if (langToggleBtn) {
        langToggleBtn.addEventListener('click', () => {
            currentLang = currentLang === 'ja' ? 'en' : 'ja';
            updateContent(currentLang);
        });
    }

    // Initialize content
    updateContent(currentLang);

    // Reveal elements on scroll
    const revealElements = document.querySelectorAll('.reveal');
    
    const revealOnScroll = () => {
        const windowHeight = window.innerHeight;
        const revealPoint = 150;
        
        revealElements.forEach(element => {
            const revealTop = element.getBoundingClientRect().top;
            
            if (revealTop < windowHeight - revealPoint) {
                element.classList.add('active');
            }
        });
    };
    
    window.addEventListener('scroll', revealOnScroll);
    revealOnScroll();
    
    // Smooth scrolling
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
        anchor.addEventListener('click', function (e) {
            e.preventDefault();
            const targetId = this.getAttribute('href');
            if (targetId === '#') return;
            const targetElement = document.querySelector(targetId);
            if (targetElement) {
                window.scrollTo({
                    top: targetElement.offsetTop - 80,
                    behavior: 'smooth'
                });
            }
        });
    });

    // =========================================================================
    // Spatial Spherical Wireframe Background (Canvas)
    // =========================================================================
    const initSpatialCanvas = () => {
        const canvas = document.getElementById('spatial-canvas');
        if (!canvas) return;
        const ctx = canvas.getContext('2d');
        if (!ctx) return;

        let width = 0;
        let height = 0;
        let dpr = 1;
        let isVisible = true;

        const resize = () => {
            dpr = Math.min(window.devicePixelRatio || 1, 2);
            width = canvas.parentElement.offsetWidth || window.innerWidth;
            height = canvas.parentElement.offsetHeight || window.innerHeight;
            canvas.width = width * dpr;
            canvas.height = height * dpr;
            ctx.scale(dpr, dpr);
        };

        window.addEventListener('resize', resize);
        resize();

        // Pause animation when hero is off-screen to preserve battery/GPU
        const heroSection = document.querySelector('.hero');
        if (heroSection && 'IntersectionObserver' in window) {
            const observer = new IntersectionObserver((entries) => {
                isVisible = entries[0].isIntersecting;
            }, { threshold: 0.05 });
            observer.observe(heroSection);
        }

        const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        let rotY = 0;
        let targetTiltX = 0;
        let targetTiltY = 0;
        let currentTiltX = 0;
        let currentTiltY = 0;

        if (!reducedMotion) {
            window.addEventListener('mousemove', (e) => {
                const nx = (e.clientX / window.innerWidth) * 2 - 1;
                const ny = (e.clientY / window.innerHeight) * 2 - 1;
                targetTiltX = -ny * 0.18; // Pitch tilt
                targetTiltY = nx * 0.25;  // Yaw tilt
            }, { passive: true });
        }

        // Geometry definition
        const parallels = [-60, -45, -30, -15, 0, 15, 30, 45, 60];
        const meridiansCount = 14;

        const render = () => {
            if (!isVisible) {
                requestAnimationFrame(render);
                return;
            }

            ctx.clearRect(0, 0, width, height);

            // Center of sphere (shifted slightly right on wide screens)
            const cx = width > 1024 ? width * 0.62 : width * 0.5;
            const cy = height * 0.52;
            const radius = Math.min(width, height) * (width > 1024 ? 0.44 : 0.40);
            const cameraDist = radius * 2.8;

            rotY += 0.0012;
            currentTiltX += (targetTiltX - currentTiltX) * 0.04;
            currentTiltY += (targetTiltY - currentTiltY) * 0.04;

            const totalYaw = rotY + currentTiltY;
            const totalPitch = 0.22 + currentTiltX; // natural downward angle

            const cosY = Math.cos(totalYaw);
            const sinY = Math.sin(totalYaw);
            const cosX = Math.cos(totalPitch);
            const sinX = Math.sin(totalPitch);

            const project = (x, y, z) => {
                // Rotate around Y
                const x1 = x * cosY + z * sinY;
                const z1 = -x * sinY + z * cosY;
                // Rotate around X
                const y1 = y * cosX - z1 * sinX;
                const z2 = y * sinX + z1 * cosX;

                const proj = cameraDist / (cameraDist - z2);
                return {
                    x: cx + x1 * proj,
                    y: cy - y1 * proj,
                    z: z2,
                    visible: z2 > -radius * 0.95
                };
            };

            // 1. Draw Parallels (Latitude lines)
            parallels.forEach(latDeg => {
                const latRad = (latDeg * Math.PI) / 180;
                const rLat = radius * Math.cos(latRad);
                const y = radius * Math.sin(latRad);
                const steps = 60;
                const isEquator = latDeg === 0;

                ctx.beginPath();
                let started = false;

                for (let i = 0; i <= steps; i++) {
                    const lonRad = (i / steps) * Math.PI * 2;
                    const x = rLat * Math.sin(lonRad);
                    const z = rLat * Math.cos(lonRad);
                    const p = project(x, y, z);

                    if (!started) {
                        ctx.moveTo(p.x, p.y);
                        started = true;
                    } else {
                        ctx.lineTo(p.x, p.y);
                    }
                }

                if (isEquator) {
                    ctx.strokeStyle = 'rgba(255, 255, 255, 0.65)';
                    ctx.lineWidth = 1.6;
                } else {
                    ctx.strokeStyle = 'rgba(255, 255, 255, 0.18)';
                    ctx.lineWidth = 0.9;
                }
                ctx.stroke();
            });

            // 2. Draw Meridians (Longitude lines)
            for (let m = 0; m < meridiansCount; m++) {
                const lonRad = (m / meridiansCount) * Math.PI * 2;
                const steps = 44;
                const isPrime = m === 0;

                ctx.beginPath();
                let started = false;

                for (let i = 0; i <= steps; i++) {
                    const latRad = -Math.PI / 2 + (i / steps) * Math.PI;
                    const rLat = radius * Math.cos(latRad);
                    const y = radius * Math.sin(latRad);
                    const x = rLat * Math.sin(lonRad);
                    const z = rLat * Math.cos(lonRad);
                    const p = project(x, y, z);

                    if (!started) {
                        ctx.moveTo(p.x, p.y);
                        started = true;
                    } else {
                        ctx.lineTo(p.x, p.y);
                    }
                }

                if (isPrime) {
                    ctx.strokeStyle = 'rgba(255, 255, 255, 0.75)';
                    ctx.lineWidth = 1.6;
                } else {
                    ctx.strokeStyle = 'rgba(255, 255, 255, 0.16)';
                    ctx.lineWidth = 0.85;
                }
                ctx.stroke();
            }

            if (!reducedMotion) {
                requestAnimationFrame(render);
            }
        };

        if (reducedMotion) {
            render();
        } else {
            requestAnimationFrame(render);
        }
    };

    // =========================================================================
    // Hero 3D Studio Window Interactive Parallax
    // =========================================================================
    const initHeroParallax = () => {
        const showcase = document.getElementById('hero-showcase');
        const stage = document.getElementById('layer-stage');
        if (!showcase || !stage) return;

        if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
            stage.style.transform = 'rotateY(-14.00deg) rotateX(8.00deg)';
            return;
        }

        let targetRotX = 8;
        let targetRotY = -14;
        let curRotX = 8;
        let curRotY = -14;

        showcase.addEventListener('mousemove', (e) => {
            const rect = showcase.getBoundingClientRect();
            const nx = ((e.clientX - rect.left) / rect.width) * 2 - 1;
            const ny = ((e.clientY - rect.top) / rect.height) * 2 - 1;

            targetRotY = -14 + nx * 10; // -24deg ~ -4deg
            targetRotX = 8 - ny * 8;    // 0deg ~ 16deg
        });

        showcase.addEventListener('mouseleave', () => {
            targetRotX = 8;
            targetRotY = -14;
        });

        const updateParallax = () => {
            curRotX += (targetRotX - curRotX) * 0.08;
            curRotY += (targetRotY - curRotY) * 0.08;

            stage.style.transform = `rotateY(${curRotY.toFixed(2)}deg) rotateX(${curRotX.toFixed(2)}deg)`;
            requestAnimationFrame(updateParallax);
        };

        requestAnimationFrame(updateParallax);
    };

    // Run canvas and parallax
    initSpatialCanvas();
    initHeroParallax();

    console.log('PanorStereo Studio visual experience initialized.');
});
