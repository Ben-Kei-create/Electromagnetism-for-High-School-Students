import Foundation

// ─────────────────────────────────────────────
// 直流回路 問題集（10問）
// 基礎→標準→応用→国立大レベル
// ─────────────────────────────────────────────

let dcCircuitProblems: [Problem] = [

    // ── 問題1: オームの法則の基本 ─────────────────
    Problem(
        id: "dc_001",
        title: "オームの法則の基本",
        question: """
        起電力 12 V の電池（内部抵抗なし）に、抵抗 R = 4 Ω を接続した。
        ① 回路に流れる電流 I を求めよ。
        ② 抵抗で消費される電力 P を求めよ。
        """,
        topicId: "dc_circuit",
        difficulty: .basic,
        circuitType: .singleResistor,
        solutionSteps: [
            SolutionStep(
                id: "dc_001_s1",
                stepNumber: 1,
                title: "オームの法則を適用する",
                formula: "I = V / R",
                explanation: "電圧（V）を抵抗（R）で割ると電流（I）が求まる。これがオームの法則の核心だ。",
                insight: "「電圧」は電気を押す力、「抵抗」はその力に逆らう障害物。電流はその比で決まる。直感的に、電圧が高いほど・抵抗が小さいほど電流は大きくなる。"
            ),
            SolutionStep(
                id: "dc_001_s2",
                stepNumber: 2,
                title: "数値を代入して電流を計算",
                formula: "I = 12 / 4 = 3 [A]",
                explanation: "V = 12 V、R = 4 Ω を代入する。",
                insight: nil
            ),
            SolutionStep(
                id: "dc_001_s3",
                stepNumber: 3,
                title: "電力を求める",
                formula: "P = V × I = 12 × 3 = 36 [W]",
                explanation: "電力 P は電圧と電流の積。単位はワット（W）。",
                insight: "P = VI = I²R = V²/R の3つの形はどれも同じことを表している。Rが既知ならどれでも使えるが、「わかっている量」に応じて一番計算しやすい式を選ぼう。"
            ),
        ],
        answer: "① I = 3 A　② P = 36 W",
        hints: [
            "V = IR という関係式から I を求める。",
            "電力は P = VI。"
        ]
    ),

    // ── 問題2: 直列回路の電圧分配 ─────────────────
    Problem(
        id: "dc_002",
        title: "直列回路 ─ 電圧の分配",
        question: """
        起電力 9 V の電池に R₁ = 3 Ω、R₂ = 6 Ω を直列に接続した。
        ① 回路を流れる電流 I を求めよ。
        ② R₁、R₂ それぞれにかかる電圧を求めよ。
        ③ R₁ と R₂ の接続点の電位を、電池のマイナス側を 0 V として求めよ。
        """,
        topicId: "dc_circuit",
        difficulty: .basic,
        circuitType: .seriesTwoResistors,
        solutionSteps: [
            SolutionStep(
                id: "dc_002_s1",
                stepNumber: 1,
                title: "合成抵抗を求める",
                formula: "R合 = R₁ + R₂ = 3 + 6 = 9 [Ω]",
                explanation: "直列回路では抵抗をそのまま足し算するだけ。",
                insight: "なぜ足し算？　直列では電流が同じ経路を通るため、障害物（抵抗）が積み重なっていくイメージ。"
            ),
            SolutionStep(
                id: "dc_002_s2",
                stepNumber: 2,
                title: "電流を求める",
                formula: "I = V / R合 = 9 / 9 = 1 [A]",
                explanation: "直列回路では回路全体で電流は同じ値。",
                insight: "直列回路の電流は「一本道」。どこを測っても同じ電流が流れている。"
            ),
            SolutionStep(
                id: "dc_002_s3",
                stepNumber: 3,
                title: "各抵抗の電圧降下を求める",
                formula: "V₁ = IR₁ = 1 × 3 = 3 [V]\nV₂ = IR₂ = 1 × 6 = 6 [V]",
                explanation: "各抵抗にオームの法則を適用。確認: V₁ + V₂ = 3 + 6 = 9 V ✓",
                insight: "電圧は抵抗の比で分配される（分圧の法則）。R₂ が R₁ の2倍だから、電圧も2倍。この関係を使いこなせると計算がとても速くなる。"
            ),
            SolutionStep(
                id: "dc_002_s4",
                stepNumber: 4,
                title: "接続点の電位を求める",
                formula: "接続点の電位 = V₂ = 6 [V]",
                explanation: "電池マイナス側を 0 V とすると、R₂の両端は 0 V（下側）と 6 V（上側）。接続点は 6 V。",
                insight: "電位は「電池の＋端子から出発して回路を一周すると、抵抗を通るたびに電位が下がる」イメージ。等電位カラーで確認しよう！"
            ),
        ],
        answer: "① I = 1 A　② V₁ = 3 V、V₂ = 6 V　③ 接続点の電位 = 6 V",
        hints: [
            "直列の合成抵抗は単純な足し算。",
            "直列回路では電流は全て同じ。",
            "電圧は抵抗に比例して分配される（分圧則）。"
        ]
    ),

    // ── 問題3: 並列回路の電流分配 ─────────────────
    Problem(
        id: "dc_003",
        title: "並列回路 ─ 電流の分配",
        question: """
        起電力 12 V の電池に R₁ = 4 Ω と R₂ = 6 Ω を並列に接続した。
        ① R₁、R₂ それぞれに流れる電流を求めよ。
        ② 電池から流れ出る全電流を求めよ。
        ③ 並列合成抵抗を求めよ。
        """,
        topicId: "dc_circuit",
        difficulty: .basic,
        circuitType: .parallelTwoResistors,
        solutionSteps: [
            SolutionStep(
                id: "dc_003_s1",
                stepNumber: 1,
                title: "並列では電圧が等しい",
                formula: "V₁ = V₂ = 12 [V]",
                explanation: "並列接続では、すべての枝に同じ電圧がかかる。これが並列の最大の特徴。",
                insight: "なぜ並列では電圧が同じ？　並列の両端は同じ2点で接続されているから、どの枝の電位差も等しくなる。等電位カラーを見ると一目瞭然！"
            ),
            SolutionStep(
                id: "dc_003_s2",
                stepNumber: 2,
                title: "各枝の電流を求める",
                formula: "I₁ = V/R₁ = 12/4 = 3 [A]\nI₂ = V/R₂ = 12/6 = 2 [A]",
                explanation: "それぞれの抵抗にオームの法則を適用する。",
                insight: "並列では電流は抵抗に反比例して分配される（分流の法則）。R₁ のほうが小さいから、より多くの電流が流れる。"
            ),
            SolutionStep(
                id: "dc_003_s3",
                stepNumber: 3,
                title: "全電流を求める",
                formula: "I = I₁ + I₂ = 3 + 2 = 5 [A]",
                explanation: "キルヒホッフの電流則（KCL）: 分岐点に流れ込む電流の和 = 流れ出る電流の和。",
                insight: nil
            ),
            SolutionStep(
                id: "dc_003_s4",
                stepNumber: 4,
                title: "合成抵抗を確認する",
                formula: "1/R合 = 1/R₁ + 1/R₂ = 1/4 + 1/6 = 5/12\n→ R合 = 12/5 = 2.4 [Ω]",
                explanation: "確認: I = V/R合 = 12/2.4 = 5 A ✓",
                insight: "並列の合成抵抗は必ず各枝の抵抗より小さくなる。電流の逃げ道が増えるから、全体として抵抗が小さくなるのは直感的にも正しい。"
            ),
        ],
        answer: "① I₁ = 3 A、I₂ = 2 A　② I = 5 A　③ R合 = 2.4 Ω",
        hints: [
            "並列回路では電圧は全枝で等しい。",
            "全電流は各枝の電流の和。",
            "1/R合 = 1/R₁ + 1/R₂"
        ]
    ),

    // ── 問題4: 直並列混合回路 ─────────────────────
    Problem(
        id: "dc_004",
        title: "直並列混合回路",
        question: """
        R₁ = 2 Ω に、R₂ = 6 Ω と R₃ = 6 Ω の並列を直列につないだ回路に、
        起電力 10 V の電池を接続した。
        ① 合成抵抗を求めよ。
        ② 回路全体の電流 I を求めよ。
        ③ R₂、R₃ それぞれの電流を求めよ。
        """,
        topicId: "dc_circuit",
        difficulty: .basic,
        circuitType: .mixedResistors,
        solutionSteps: [
            SolutionStep(
                id: "dc_004_s1",
                stepNumber: 1,
                title: "並列部分（R₂||R₃）の合成抵抗を求める",
                formula: "R₂₃ = R₂R₃/(R₂+R₃) = 6×6/(6+6) = 36/12 = 3 [Ω]",
                explanation: "まず並列部分を先に処理してまとめる。同じ値の2抵抗の並列は半分になる。",
                insight: "「まず内側（並列）から、外側（直列）へ」が合成抵抗の鉄則。この順序で計算すれば複雑な回路も解ける。"
            ),
            SolutionStep(
                id: "dc_004_s2",
                stepNumber: 2,
                title: "全体の合成抵抗を求める",
                formula: "R合 = R₁ + R₂₃ = 2 + 3 = 5 [Ω]",
                explanation: "R₁ と R₂₃ は直列なので足す。",
                insight: nil
            ),
            SolutionStep(
                id: "dc_004_s3",
                stepNumber: 3,
                title: "全電流を求める",
                formula: "I = E/R合 = 10/5 = 2 [A]",
                explanation: "この電流が R₁ を流れ、並列部分でも同じ 2 A が流れ込む。",
                insight: nil
            ),
            SolutionStep(
                id: "dc_004_s4",
                stepNumber: 4,
                title: "並列部分の電圧と各電流",
                formula: "V₂₃ = I × R₂₃ = 2 × 3 = 6 [V]\nI₂ = I₃ = 6/6 = 1 [A]",
                explanation: "並列部分の電圧は同じ。R₂=R₃ なので電流も等分される。",
                insight: "確認: I₂ + I₃ = 1 + 1 = 2 A = 全電流 ✓。電流の分岐・合流はKCLで必ず確認できる。"
            ),
        ],
        answer: "① R合 = 5 Ω　② I = 2 A　③ I₂ = I₃ = 1 A",
        hints: [
            "まず並列部分（R₂とR₃）の合成抵抗を求める。",
            "並列合成後、R₁と直列なので足す。",
            "並列部分の電圧は I × R₂₃。"
        ]
    ),

    // ── 問題5: 内部抵抗と端子電圧 ─────────────────
    Problem(
        id: "dc_005",
        title: "内部抵抗と端子電圧",
        question: """
        起電力 E = 6 V、内部抵抗 r = 1 Ω の電池に、外部抵抗 R = 5 Ω を接続した。
        ① 回路に流れる電流 I を求めよ。
        ② 電池の端子電圧 V を求めよ。
        ③ 端子電圧が起電力より低くなる理由を説明せよ。
        """,
        topicId: "dc_circuit",
        difficulty: .standard,
        circuitType: .withInternalResistance,
        solutionSteps: [
            SolutionStep(
                id: "dc_005_s1",
                stepNumber: 1,
                title: "回路全体にキルヒホッフの電圧則（KVL）を適用",
                formula: "E = I(R + r)",
                explanation: "電池の起電力は、外部抵抗と内部抵抗の両方での電圧降下の合計に等しい。",
                insight: "内部抵抗とは、電池の内部にある抵抗成分のこと。実際の電池は理想的な起電力源ではなく、必ず内部抵抗を持っている。電流が流れると、内部でも電圧が消費される。"
            ),
            SolutionStep(
                id: "dc_005_s2",
                stepNumber: 2,
                title: "電流を求める",
                formula: "I = E/(R + r) = 6/(5 + 1) = 1 [A]",
                explanation: "全抵抗（外部＋内部）で起電力を割る。",
                insight: nil
            ),
            SolutionStep(
                id: "dc_005_s3",
                stepNumber: 3,
                title: "端子電圧を求める",
                formula: "V = E − rI = 6 − 1×1 = 5 [V]\n（または V = IR = 1×5 = 5 [V] でも同じ）",
                explanation: "端子電圧は起電力から内部抵抗での電圧降下を引いた値。",
                insight: "端子電圧が起電力より低い理由: 電流が流れると、内部抵抗 r で rI だけ電圧が消費される。電流が大きいほど「電圧のロス」が大きくなる。使い古した電池の電圧が下がるのはこのため（内部抵抗が増大するから）。"
            ),
        ],
        answer: "① I = 1 A　② V = 5 V　③ 内部抵抗での電圧降下（rI）分だけ低くなる",
        hints: [
            "全体の抵抗は R + r（外部＋内部）。",
            "端子電圧 = E − rI、または = IR（外部抵抗のみ）。"
        ]
    ),

    // ── 問題6: 等電位点と電位分布 ─────────────────
    Problem(
        id: "dc_006",
        title: "直列3抵抗の電位分布",
        question: """
        起電力 12 V の電池に R₁ = R₂ = R₃ = 4 Ω を直列に接続した。
        電池のマイナス端子を電位 0 V とする。
        ① 回路に流れる電流を求めよ。
        ② 各点 A（R₁とR₂の間）、B（R₂とR₃の間）の電位を求めよ。
        ③ 等電位カラーで回路のどの部分が同電位か確認せよ。
        """,
        topicId: "dc_circuit",
        difficulty: .standard,
        circuitType: .seriesThreeResistors,
        solutionSteps: [
            SolutionStep(
                id: "dc_006_s1",
                stepNumber: 1,
                title: "合成抵抗と電流",
                formula: "R合 = 4+4+4 = 12 Ω\nI = 12/12 = 1 [A]",
                explanation: "全て等しい抵抗の直列なので計算は簡単。",
                insight: nil
            ),
            SolutionStep(
                id: "dc_006_s2",
                stepNumber: 2,
                title: "各抵抗での電圧降下",
                formula: "ΔV₁ = IR₁ = 4 V\nΔV₂ = IR₂ = 4 V\nΔV₃ = IR₃ = 4 V",
                explanation: "等しい抵抗なので電圧も等分される。",
                insight: nil
            ),
            SolutionStep(
                id: "dc_006_s3",
                stepNumber: 3,
                title: "各点の電位を求める",
                formula: "電池＋側（R₃の上）: 12 V\nB点（R₃とR₂の間）: 12 − 4 = 8 V\nA点（R₂とR₁の間）: 8 − 4 = 4 V\n電池－側: 0 V",
                explanation: "回路を電池の＋側からたどって、抵抗を通るたびに 4 V ずつ電位が下がる。",
                insight: "これが「電位」の本質。高いところから低いところへ下り坂のように電位が下がっていく。等電位カラーを ON にして確認しよう。電位の異なる点をつなぐ部分が抵抗（エネルギーを消費する場所）だ。"
            ),
        ],
        answer: "① I = 1 A　② A点: 4 V、B点: 8 V",
        hints: [
            "各抵抗の電圧降下は IR。",
            "＋側から出発して抵抗ごとに電位を引いていく。"
        ]
    ),

    // ── 問題7: キルヒホッフの法則（2ループ）─────────
    Problem(
        id: "dc_007",
        title: "キルヒホッフの法則（2ループ）",
        question: """
        右の回路において、E₁ = 12 V、E₂ = 6 V、
        R₁ = 2 Ω、R₂ = 4 Ω、R₃ = 3 Ω とする。
        キルヒホッフの法則を用いて、各部の電流 I₁、I₂、I₃ を求めよ。
        （電流の向きは図の通りと仮定して計算すること）
        """,
        topicId: "dc_circuit",
        difficulty: .standard,
        circuitType: .kirchhoffTwoLoop,
        solutionSteps: [
            SolutionStep(
                id: "dc_007_s1",
                stepNumber: 1,
                title: "KCL（電流則）を立てる",
                formula: "分岐点での法則: I₁ = I₂ + I₃",
                explanation: "分岐点に流れ込む電流 = 流れ出る電流。電荷は蓄積されない。",
                insight: "KCL は電荷の保存則。電気は「溜まる」ことなく、必ずどこかに流れ出ていく。"
            ),
            SolutionStep(
                id: "dc_007_s2",
                stepNumber: 2,
                title: "KVL（電圧則）をループ1に適用",
                formula: "左ループ（時計回り）:\nE₁ − I₁R₁ − I₂R₂ = 0\n12 − 2I₁ − 4I₂ = 0  … ①",
                explanation: "ループを一周したとき、電圧の上昇（電池）と降下（抵抗）の合計はゼロ。",
                insight: "KVL はエネルギーの保存則。ループを一周して元の点に戻ると、電位は必ず元の値に戻る。"
            ),
            SolutionStep(
                id: "dc_007_s3",
                stepNumber: 3,
                title: "KVL をループ2に適用",
                formula: "右ループ（時計回り）:\nI₂R₂ − E₂ − I₃R₃ = 0\n4I₂ − 6 − 3I₃ = 0  … ②",
                explanation: "第2のループでも同様に方程式を立てる。",
                insight: nil
            ),
            SolutionStep(
                id: "dc_007_s4",
                stepNumber: 4,
                title: "連立方程式を解く",
                formula: "I₁ = I₂ + I₃ を①②に代入して解く:\nI₂ = 2 A、I₃ = 2/3 A\nI₁ = I₂ + I₃ = 8/3 ≈ 2.67 [A]",
                explanation: "3つの未知数に対して3つの方程式（KCL×1、KVL×2）を立てれば解ける。",
                insight: "キルヒホッフの法則は「どんな複雑な回路でも必ず解ける」最強のツール。ループの数だけKVLの式が立てられる。"
            ),
        ],
        answer: "I₁ ≈ 2.67 A、I₂ = 2 A、I₃ ≈ 0.67 A",
        hints: [
            "分岐点でKCLを立てる（流入 = 流出）。",
            "各ループでKVLを立てる（電圧の総和 = 0）。",
            "未知数の数だけ方程式が必要。"
        ]
    ),

    // ── 問題8: 2電池直列（内部抵抗あり）─────────────
    Problem(
        id: "dc_008",
        title: "2電池直列（内部抵抗あり）",
        question: """
        起電力 E = 3 V、内部抵抗 r = 0.5 Ω の電池を2個、
        同じ向きに直列接続し、外部抵抗 R = 5 Ω につないだ。
        ① 全体の起電力と内部抵抗を求めよ。
        ② 電流 I を求めよ。
        ③ 1個の電池の端子電圧を求めよ。
        """,
        topicId: "dc_circuit",
        difficulty: .standard,
        circuitType: .twoBatteriesSeries,
        solutionSteps: [
            SolutionStep(
                id: "dc_008_s1",
                stepNumber: 1,
                title: "直列電池の合成",
                formula: "E合 = E₁ + E₂ = 3 + 3 = 6 [V]\nr合 = r₁ + r₂ = 0.5 + 0.5 = 1 [Ω]",
                explanation: "同じ向きの電池を直列にすると、起電力も内部抵抗もそのまま加算される。",
                insight: "乾電池を直列につなぐと電圧が上がる（懐中電灯などの原理）。ただし内部抵抗も増えるので注意。"
            ),
            SolutionStep(
                id: "dc_008_s2",
                stepNumber: 2,
                title: "電流を求める",
                formula: "I = E合/(R + r合) = 6/(5 + 1) = 1 [A]",
                explanation: "全起電力を全抵抗（外部＋内部の合計）で割る。",
                insight: nil
            ),
            SolutionStep(
                id: "dc_008_s3",
                stepNumber: 3,
                title: "1個の電池の端子電圧",
                formula: "V = E − rI = 3 − 0.5×1 = 2.5 [V]",
                explanation: "各電池について、端子電圧 = 起電力 − 内部抵抗での電圧降下。",
                insight: nil
            ),
        ],
        answer: "① E合 = 6 V、r合 = 1 Ω　② I = 1 A　③ V = 2.5 V",
        hints: [
            "直列電池: 起電力・内部抵抗ともに加算。",
            "端子電圧 = E − rI。"
        ]
    ),

    // ── 問題9: ホイートストンブリッジ ─────────────────
    Problem(
        id: "dc_009",
        title: "ホイートストンブリッジの平衡条件",
        question: """
        4つの抵抗 R₁ = 4 Ω、R₂ = 2 Ω、R₃ = 6 Ω、R₄ = 3 Ω を
        ブリッジ回路に組んだ。検流計に電流は流れるか？
        また、平衡条件（検流計の電流が 0 になる条件）を導け。
        """,
        topicId: "dc_circuit",
        difficulty: .advanced,
        circuitType: .bridgeCircuit,
        solutionSteps: [
            SolutionStep(
                id: "dc_009_s1",
                stepNumber: 1,
                title: "ブリッジ回路の構造を理解する",
                formula: nil,
                explanation: "電池を上下に置き、4つの抵抗を菱形に配置。中央の検流計（G）が2点間の電位差を測定する。",
                insight: "ブリッジ回路では、中央の2点が同電位（電位差ゼロ）になると検流計に電流が流れない。これを「平衡状態」という。"
            ),
            SolutionStep(
                id: "dc_009_s2",
                stepNumber: 2,
                title: "平衡条件を導く",
                formula: "平衡条件: R₁/R₂ = R₃/R₄\n（または R₁R₄ = R₂R₃）",
                explanation: "左腕の分圧比と右腕の分圧比が等しいとき、中央の2点が同電位になる。",
                insight: "なぜこの式？　左腕の中点の電位 = E × R₂/(R₁+R₂)、右腕の中点 = E × R₄/(R₃+R₄)。この2つが等しいとき平衡 → 整理すると R₁/R₂ = R₃/R₄。"
            ),
            SolutionStep(
                id: "dc_009_s3",
                stepNumber: 3,
                title: "数値を確認する",
                formula: "R₁/R₂ = 4/2 = 2\nR₃/R₄ = 6/3 = 2\n→ 2 = 2 ✓ → 平衡している",
                explanation: "両辺が等しいので、検流計には電流が流れない（0 A）。",
                insight: "ホイートストンブリッジは未知抵抗の精密測定に使われる。R₁、R₂、R₃ が既知で R₄ が未知のとき、平衡条件から R₄ = R₃R₂/R₁ で正確に測定できる。"
            ),
        ],
        answer: "検流計の電流 = 0（平衡状態）。平衡条件: R₁/R₂ = R₃/R₄",
        hints: [
            "平衡条件は R₁/R₂ = R₃/R₄。",
            "左腕・右腕それぞれの分圧比を比較する。"
        ]
    ),

    // ── 問題10: 複合回路（国立大レベル）─────────────
    Problem(
        id: "dc_010",
        title: "複合回路の総合問題（国立大レベル）",
        question: """
        起電力 E = 12 V、内部抵抗 r = 1 Ω の電池に、
        R₁ = 3 Ω と（R₂ = 4 Ω・R₃ = 12 Ω の並列）を直列に接続した。
        ① 並列部分の合成抵抗、全合成抵抗を求めよ。
        ② 全電流、各抵抗に流れる電流を求めよ。
        ③ 電池の端子電圧を求めよ。
        ④ R₂ での消費電力を求めよ。
        """,
        topicId: "dc_circuit",
        difficulty: .university,
        circuitType: .mixedResistors,
        solutionSteps: [
            SolutionStep(
                id: "dc_010_s1",
                stepNumber: 1,
                title: "並列合成抵抗",
                formula: "R₂₃ = R₂R₃/(R₂+R₃) = 4×12/(4+12) = 48/16 = 3 [Ω]",
                explanation: "並列部分を先に処理する。",
                insight: nil
            ),
            SolutionStep(
                id: "dc_010_s2",
                stepNumber: 2,
                title: "全合成抵抗",
                formula: "R合 = r + R₁ + R₂₃ = 1 + 3 + 3 = 7 [Ω]",
                explanation: "内部抵抗も忘れずに加える。国立大レベルではこのケアレスミスが頻出。",
                insight: "内部抵抗を忘れると全て間違いになる。問題文に「内部抵抗 r」とあれば必ず含める。"
            ),
            SolutionStep(
                id: "dc_010_s3",
                stepNumber: 3,
                title: "全電流と各電流",
                formula: "I = E/R合 = 12/7 ≈ 1.71 [A]\nV₂₃ = I × R₂₃ = 12/7 × 3 = 36/7 V\nI₂ = V₂₃/R₂ = (36/7)/4 = 9/7 ≈ 1.29 [A]\nI₃ = V₂₃/R₃ = (36/7)/12 = 3/7 ≈ 0.43 [A]",
                explanation: "並列部分の電圧を求めてから、各枝の電流を求める。",
                insight: "確認: I₂ + I₃ = 9/7 + 3/7 = 12/7 = I ✓"
            ),
            SolutionStep(
                id: "dc_010_s4",
                stepNumber: 4,
                title: "端子電圧と電力",
                formula: "端子電圧 = E − rI = 12 − 1×(12/7) = 72/7 ≈ 10.3 [V]\nP₂ = I₂²R₂ = (9/7)² × 4 = 324/49 × 4 ≈ 26.4 [W]",
                explanation: "端子電圧は外部回路全体の電圧降下と等しい（確認: V = I×(R₁+R₂₃) = 12/7×6 = 72/7 ✓）。",
                insight: "国立大の問題では、分数のまま計算を進めて最後に近似値を出す習慣をつけよう。途中で四捨五入すると誤差が積み重なる。"
            ),
        ],
        answer: "① R₂₃ = 3 Ω、R合 = 7 Ω　② I = 12/7 A、I₂ = 9/7 A、I₃ = 3/7 A　③ 72/7 ≈ 10.3 V　④ P₂ = 324/49 × 4 ≈ 26.4 W",
        hints: [
            "並列→直列の順で合成抵抗を求める。",
            "内部抵抗 r を忘れずに。",
            "並列部分の電圧 = I × R₂₃。",
            "電力は P = I²R または P = V²/R。"
        ]
    ),
]
