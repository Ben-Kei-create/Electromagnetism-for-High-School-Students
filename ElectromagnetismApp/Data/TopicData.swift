import SwiftUI

// アプリの全単元定義
let allTopics: [Topic] = [
    Topic(
        id: "static_electricity",
        title: "静電気",
        subtitle: "帯電・電荷・静電誘導",
        iconName: "bolt.fill",
        color: .yellow,
        subtopics: [
            Subtopic(id: "friction", title: "摩擦電気・帯電", description: "物体が摩擦によって電気を帯びる現象"),
            Subtopic(id: "charge", title: "電荷・電気量の保存", description: "電荷の符号と電気量保存則"),
            Subtopic(id: "induction", title: "静電誘導", description: "導体への誘導と箔検電器"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "coulomb",
        title: "クーロンの法則",
        subtitle: "電荷間にはたらく力",
        iconName: "arrow.left.and.right",
        color: .orange,
        subtopics: [
            Subtopic(id: "coulomb_force", title: "引力・斥力", description: "同符号は斥力、異符号は引力"),
            Subtopic(id: "coulomb_law", title: "距離と力の関係", description: "F = kq₁q₂/r²"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "electric_field",
        title: "電場・電界",
        subtitle: "電気力線・一様電場",
        iconName: "arrow.up.right",
        color: Color(red: 0.9, green: 0.5, blue: 0.1),
        subtopics: [
            Subtopic(id: "efield_def", title: "電場の向きと強さ", description: "E = F/q"),
            Subtopic(id: "field_lines", title: "電気力線", description: "密度が電場の強さを表す"),
            Subtopic(id: "uniform_field", title: "一様電場", description: "平行板コンデンサー間の電場"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "electric_potential",
        title: "電位・電位差",
        subtitle: "電気的な位置エネルギー",
        iconName: "chart.line.uptrend.xyaxis",
        color: .green,
        subtopics: [
            Subtopic(id: "potential", title: "電位の定義", description: "基準点からの仕事量"),
            Subtopic(id: "potential_diff", title: "電圧・電位差", description: "V = W/q"),
            Subtopic(id: "efield_potential", title: "電場と電位の関係", description: "E = −ΔV/Δx"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "capacitor",
        title: "コンデンサー",
        subtitle: "静電容量・直並列・エネルギー",
        iconName: "rectangle.split.2x1",
        color: .teal,
        subtopics: [
            Subtopic(id: "capacitance", title: "静電容量", description: "Q = CV"),
            Subtopic(id: "cap_series", title: "直列接続", description: "1/C = 1/C₁ + 1/C₂"),
            Subtopic(id: "cap_parallel", title: "並列接続", description: "C = C₁ + C₂"),
            Subtopic(id: "cap_energy", title: "蓄積エネルギー", description: "U = CV²/2 = Q²/2C"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "dc_circuit",
        title: "直流回路",
        subtitle: "合成抵抗・キルヒホッフ・内部抵抗",
        iconName: "circle.grid.2x2",
        color: .blue,
        subtopics: [
            Subtopic(id: "ohm", title: "オームの法則", description: "V = IR の本質"),
            Subtopic(id: "series_parallel", title: "直列・並列回路", description: "合成抵抗の計算"),
            Subtopic(id: "kirchhoff", title: "キルヒホッフの法則", description: "KCL（電流則）・KVL（電圧則）"),
            Subtopic(id: "emf", title: "起電力・内部抵抗", description: "端子電圧 = E − rI"),
        ],
        problemCount: 10
    ),
    Topic(
        id: "electric_power",
        title: "電力・ジュール熱",
        subtitle: "P = VI, Q = Pt",
        iconName: "flame.fill",
        color: .red,
        subtopics: [
            Subtopic(id: "power", title: "電力", description: "P = VI = I²R = V²/R"),
            Subtopic(id: "joule_heat", title: "ジュール熱", description: "Q = Pt = VIt"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "magnetic_field",
        title: "電流と磁場",
        subtitle: "右ねじの法則・ソレノイド",
        iconName: "arrow.3.trianglepath",
        color: .purple,
        subtopics: [
            Subtopic(id: "straight_current", title: "直線電流の磁場", description: "右ねじの法則"),
            Subtopic(id: "circular_current", title: "円形電流の磁場", description: "円の中心に集まる"),
            Subtopic(id: "solenoid", title: "ソレノイド", description: "内部は一様な磁場"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "magnetic_force",
        title: "磁場中の電流が受ける力",
        subtitle: "フレミング左手・モーター",
        iconName: "hand.raised.fill",
        color: .indigo,
        subtopics: [
            Subtopic(id: "left_hand", title: "フレミング左手の法則", description: "電流・磁場・力の関係"),
            Subtopic(id: "motor", title: "モーターの原理", description: "電気エネルギー→運動エネルギー"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "lorentz",
        title: "ローレンツ力",
        subtitle: "荷電粒子の運動・円運動",
        iconName: "circle.dotted",
        color: .cyan,
        subtopics: [
            Subtopic(id: "lorentz_force", title: "ローレンツ力", description: "F = qvB"),
            Subtopic(id: "circular_motion", title: "円運動", description: "r = mv/qB"),
            Subtopic(id: "velocity_selector", title: "速度選択器", description: "電場と磁場のつり合い"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "electromagnetic_induction",
        title: "電磁誘導",
        subtitle: "ファラデー・レンツ・導体棒",
        iconName: "waveform",
        color: Color(red: 0.4, green: 0.2, blue: 0.8),
        subtopics: [
            Subtopic(id: "faraday", title: "ファラデーの法則", description: "ε = −ΔΦ/Δt"),
            Subtopic(id: "lenz", title: "レンツの法則", description: "磁束変化を打ち消す向きに誘導"),
            Subtopic(id: "rail", title: "導体棒の運動（レール）", description: "運動する棒に生じる起電力"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "self_mutual_induction",
        title: "自己誘導・相互誘導",
        subtitle: "コイル・変圧器",
        iconName: "arrow.2.circlepath",
        color: Color(red: 0.7, green: 0.3, blue: 0.5),
        subtopics: [
            Subtopic(id: "self", title: "自己誘導", description: "L di/dt"),
            Subtopic(id: "mutual", title: "相互誘導・変圧器", description: "V₁/V₂ = N₁/N₂"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "ac_circuit",
        title: "交流",
        subtitle: "実効値・RLC回路・共振",
        iconName: "waveform.path.ecg",
        color: Color(red: 0.1, green: 0.6, blue: 0.5),
        subtopics: [
            Subtopic(id: "ac_basic", title: "交流の基本", description: "実効値・最大値の関係"),
            Subtopic(id: "rlc", title: "RLC直列回路", description: "インピーダンスと位相"),
            Subtopic(id: "resonance", title: "共振", description: "共振周波数 f = 1/(2π√LC)"),
        ],
        problemCount: 0
    ),
    Topic(
        id: "em_wave",
        title: "電磁波",
        subtitle: "光の二重性・光電効果",
        iconName: "rays",
        color: Color(red: 0.8, green: 0.6, blue: 0.1),
        subtopics: [
            Subtopic(id: "em_spectrum", title: "電磁波の種類", description: "電波〜γ線のスペクトル"),
            Subtopic(id: "wave_particle", title: "光の二重性", description: "波でもあり粒子でもある"),
            Subtopic(id: "photoelectric", title: "光電効果", description: "E = hf （光子エネルギー）"),
        ],
        problemCount: 0
    ),
]
