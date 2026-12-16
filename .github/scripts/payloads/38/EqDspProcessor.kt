package com.github.avbox.osc.ui

import android.util.Log
import androidx.media3.common.C
import androidx.media3.common.audio.AudioProcessor.AudioFormat
import androidx.media3.common.audio.BaseAudioProcessor
import androidx.media3.common.util.UnstableApi
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.exp
import kotlin.math.log10
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.sin
import kotlin.math.sqrt
import kotlin.math.tanh

// [38dsp4] DSP 处理器 v4：移植到 BaseAudioProcessor（与生产实例 Tempus 的 ParametricEqAudioProcessor 同构）。
// 只重写 onConfigure/queueInput：queueInput 相对读消费输入、replaceOutputBuffer 取输出、写满后 flip；
// getOutput/flush/isEnded/isActive 全部由基类状态机托管。旁路判断在 queueInput 内部（永远 active）。
// flush 不清滤波状态（gapless 教训），仅格式变化时重建；自愈保留：NaN 消毒/看门狗/超时熔断/异常闩锁。
// [38dsp15] v15（第一批）：拓宽 0.62→0.55、MBC 比例上抬 + 上抬方向（封顶 +6dB）、瞬态 +6dB 且移至 MBC 之后、高频 Q 收窄至 1.2、新增激励器/等响度两级。
// [38dsp18] v18（第三批）：新增自动增益 AGC 级 + 调试快照（每级输出峰值/闩锁原因，仅上报不改行为）。
// [38dsp19] v19（第四批）：新增混响级（Freeverb 式 8 梳状 + 4 全通/声道，固定房间参数，一开关）。
@UnstableApi
class EqDspProcessor : BaseAudioProcessor() {

    @Volatile
    var dspEnabled: Boolean = false

    // [38dsp5] 立体声拓宽（M/S 矩阵）：默认关，页面开关经 Manager 下发；width 单次乘（生产实例同式）
    @Volatile
    var stereoWide: Boolean = false

    // [38dsp6] 联动式宽度 w（Tone.js StereoWidener 同式）：Mid x2(1-w)、Side x2w，总能量守恒
    @Volatile
    var wideW: Float = 0.55f

    // [38dsp7] 多段压缩（两段式，低频独立压缩）：默认关；200Hz 分频，低频段包络压缩，中高频直通
    @Volatile
    var mbcEnabled: Boolean = false

    // [38dsp8] 四段分频（减法级联，参数表=深空流光耳机预设：分界 100/2500/8000）
    private val xoA1 = Biquad()
    private val xoA2 = Biquad()
    private val xoB1 = Biquad()
    private val xoB2 = Biquad()
    private val xoC1 = Biquad()
    private val xoC2 = Biquad()
    private val bandSamples = Array(2) { FloatArray(4) }
    private val mbcEnv = FloatArray(4)
    private val mbcAtkCoef = FloatArray(4) { 0.5f }
    private val mbcRelCoef = FloatArray(4) { 0.01f }

    // [38dsp8] 四段压缩参数（阈值 dB / 比例 / 攻 ms / 放 ms，膝宽统一 6dB）
    private val mbcThrDb = doubleArrayOf(-16.0, -15.0, -14.0, -13.0)
    private val mbcRatio = doubleArrayOf(2.5, 2.0, 1.8, 1.5)
    private val mbcRatioUp = doubleArrayOf(1.5, 1.4, 1.3, 1.2) // [38dsp15] 上抬比例（下压的镜像，单向封顶 +6dB）
    private val mbcAtkMs = doubleArrayOf(40.0, 12.0, 8.0, 5.0)
    private val mbcRelMs = doubleArrayOf(300.0, 180.0, 120.0, 80.0)

    // [38dsp9] 瞬态增强（参数=深空流光包：打击带 1500-4000Hz、boost 上限 +6dB [38dsp15]、快包络 攻2ms/放25ms）：默认关
    @Volatile
    var transEnabled: Boolean = false

    private val trLpA1 = Biquad()
    private val trLpA2 = Biquad()
    private val trLpB1 = Biquad()
    private val trLpB2 = Biquad()
    private val trBand = FloatArray(2)
    private var trEnvF = 0f
    private var trEnvS = 0f
    private var trAtkCoef = 0.5f
    private var trRelCoef = 0.05f
    private var trSlowCoef = 0.005f

    // [38dsp21] 低频起振（低频带 LP150 两级级联 + 双包络差分 boost 上限 +6dB，绝对门限 -46dB）：默认关
    @Volatile
    var punchEnabled: Boolean = false

    private val puLp1 = Biquad()
    private val puLp2 = Biquad()
    private val puBand = FloatArray(2)
    private var puEnvF = 0f
    private var puEnvS = 0f
    private var puAtkCoef = 0.5f
    private var puRelCoef = 0.05f
    private var puSlowCoef = 0.005f

    // [38dsp22] 低频处理器（动态谐波 + 泥区避让 + 起振门控，三件套量全跟滑块走；0=关）：默认关
    @Volatile
    var lfprocAmount: Float = 0f

    private val lfLp1 = Biquad()
    private val lfLp2 = Biquad()
    private val lfBpH1 = Biquad()
    private val lfBpH2 = Biquad()
    private val lfBpL1 = Biquad()
    private val lfBpL2 = Biquad()
    private val lfMudH1 = Biquad()
    private val lfMudH2 = Biquad()
    private val lfMudL1 = Biquad()
    private val lfMudL2 = Biquad()
    private val lfBand = FloatArray(2)
    private val lfMud = FloatArray(2)
    private var lfEnvF = 0f
    private var lfEnvS = 0f
    private var lfAtkCoef = 0.5f
    private var lfRelCoef = 0.05f
    private var lfSlowCoef = 0.005f

    // [38dsp10] Sub 谐波合成（参数=深空流光包：分频 90Hz、合成增益 +4dB、mix 0.30）：默认关
    @Volatile
    var subEnabled: Boolean = false

    private val subLp1 = Biquad()
    private val subLp2 = Biquad()
    private val subBpH1 = Biquad()
    private val subBpH2 = Biquad()
    private val subBpL1 = Biquad()
    private val subBpL2 = Biquad()

    // [38dsp11] 耳机 Crossfeed（bs2b/Meier 式：700Hz 一极低通串馈 + 0.28ms 延迟，串馈量 -6dB）：默认关
    @Volatile
    var cfEnabled: Boolean = false

    private var cfLpFromL = 0f
    private var cfLpFromR = 0f
    private var cfCoef = 0.08f
    private var cfDelay = 13
    private val cfBufL = FloatArray(256)
    private val cfBufR = FloatArray(256)
    private var cfIdx = 0

    // [38dsp15] 激励器（4–8kHz 减法带通 → tanh 谐波 → 0.30 混回）：默认关
    @Volatile
    var excEnabled: Boolean = false

    private val exLpA1 = Biquad()
    private val exLpA2 = Biquad()
    private val exLpB1 = Biquad()
    private val exLpB2 = Biquad()

    // [38dsp15] 等响度补偿（音量越小补得越多，满音量归零；音量由 Manager 下发 loudVolume）
    @Volatile
    var loudEnabled: Boolean = false

    @Volatile
    var loudVolume: Float = 1f

    private var appliedLoudVolume: Float = 1f
    private val loudLs = Biquad()
    private val loudHs = Biquad()

    // [38dsp18] 自动增益 AGC：峰值跟随，目标 -1.5dBFS，增益范围 ±12dB，慢放防抽动
    @Volatile
    var agEnabled: Boolean = false

    private var agPeak: Float = 0f
    private var agGain: Float = 1f

    // [38dsp19] 混响（Freeverb 式结构：8 梳状 + 4 全通/声道；右声道延迟 +23 样本拉开声场）
    @Volatile
    var revEnabled: Boolean = false

    private val revCombBase = intArrayOf(1116, 1188, 1277, 1356, 1422, 1491, 1557, 1617)
    private val revApBase = intArrayOf(556, 441, 341, 225)
    private val revCombBuf = Array(2) { Array(8) { FloatArray(8192) } }
    private val revCombIdx = Array(2) { IntArray(8) }
    private val revCombDamp = Array(2) { FloatArray(8) }
    private val revCombLen = Array(2) { IntArray(8) }
    private val revApBuf = Array(2) { Array(4) { FloatArray(4096) } }
    private val revApIdx = Array(2) { IntArray(4) }
    private val revApLen = Array(2) { IntArray(4) }

    // [38dsp20] 去齿音（5–8kHz 检测带通 → 联动包络 → 阈值 -24dB、4:1 宽带压制）：默认关
    @Volatile
    var deessEnabled: Boolean = false

    private val deHp = Biquad()
    private val deLp = Biquad()
    private var deEnv: Float = 0f
    private var deAtkCoef: Float = 0.5f
    private var deRelCoef: Float = 0.05f

    // [38dsp20] 延时对齐（每声道独立延迟线 0–10ms，采样率换算，上限 2048 采样）：默认关
    @Volatile
    var taEnabled: Boolean = false

    @Volatile
    var taLeftMs: Float = 0f

    @Volatile
    var taRightMs: Float = 0f

    private val taBuf = Array(2) { FloatArray(2048) }
    private val taIdx = IntArray(2)
    private var taLenL: Int = 0
    private var taLenR: Int = 0
    private var appliedTaL: Float = -1f
    private var appliedTaR: Float = -1f

    @Volatile
    var isFailed: Boolean = false
        private set

    // [38dsp18] 调试快照变量：每 buffer 峰值 + 旁路原因（仅上报不改行为）
    @Volatile
    var latchReason: String = ""
    @Volatile
    var dbgBypassReason: String = "处理中"
    @Volatile
    var dbgChannels: Int = 2
    @Volatile
    var dbgEncName: String = "PCM16"
    @Volatile
    var dbgSr: Int = 0
    @Volatile
    var dbgInPeak: Float = 0f
    @Volatile
    var dbgPeqPeak: Float = 0f
    @Volatile
    var dbgSubPeak: Float = 0f
    @Volatile
    var dbgExcPeak: Float = 0f
    @Volatile
    var dbgMbcPeak: Float = 0f
    @Volatile
    var dbgTransPeak: Float = 0f
    @Volatile
    var dbgPunchPeak: Float = 0f
    @Volatile
    var dbgLfprocPeak: Float = 0f
    @Volatile
    var dbgWidePeak: Float = 0f
    @Volatile
    var dbgCrossPeak: Float = 0f
    @Volatile
    var dbgLoudPeak: Float = 0f
    @Volatile
    var dbgAgPeak: Float = 0f
    @Volatile
    var dbgRevPeak: Float = 0f
    @Volatile
    var dbgDeessPeak: Float = 0f
    @Volatile
    var dbgTaPeak: Float = 0f
    @Volatile
    var dbgOutPeak: Float = 0f

    @Volatile
    private var gainsDb: FloatArray = FloatArray(6)

    @Volatile
    private var configVersion: Int = 0
    private var appliedVersion: Int = -1
    private var builtFormat: AudioFormat = AudioFormat.NOT_SET

    private val filters = Array(7) { Biquad() }
    private var limiterGain: Float = 1f
    private var releaseCoef: Float = 0.001f
    private val attackCoef: Float = 0.5f
    private val frameSamples = FloatArray(2)

    private var silentStrikes: Int = 0
    private var slowStrikes: Int = 0
    private var dbgCount: Int = 0

    fun setGains(sub: Float, low: Float, mid: Float, clarity: Float, high: Float, amb: Float) {
        val ng = floatArrayOf(sub, low, mid, clarity, high, amb)
        if (!ng.contentEquals(gainsDb)) {
            gainsDb = ng
            configVersion++
        }
    }

    override fun onConfigure(inputAudioFormat: AudioFormat): AudioFormat {
        val enc = inputAudioFormat.encoding
        Log.d("DSP_DEBUG", "onConfigure sr=${inputAudioFormat.sampleRate} ch=${inputAudioFormat.channelCount} enc=$enc")
        if (enc != C.ENCODING_PCM_16BIT && enc != C.ENCODING_PCM_FLOAT) {
            return AudioFormat.NOT_SET
        }
        return inputAudioFormat
    }

    override fun onFlush() {
        // gapless 时 media3 频繁 flush：格式没变就保留滤波状态与系数，只在格式变化时重建
        if (inputAudioFormat != builtFormat) {
            builtFormat = inputAudioFormat
            appliedVersion = -1
            resetState()
            val sr = inputAudioFormat.sampleRate
            releaseCoef = if (sr > 0) (1.0 - exp(-1.0 / (0.15 * sr))).toFloat() else 0.001f
        }
    }

    override fun onReset() {
        builtFormat = AudioFormat.NOT_SET
        appliedVersion = -1
        resetState()
    }

    override fun queueInput(inputBuffer: ByteBuffer) {
        val remaining = inputBuffer.remaining()
        if (remaining == 0) return
        dbgCount++
        if (dbgCount <= 30 || dbgCount % 500 == 0) {
            Log.d("DSP_DEBUG", "in#$dbgCount size=$remaining enc=${inputAudioFormat.encoding} ch=${inputAudioFormat.channelCount} dsp=$dspEnabled failed=$isFailed")
        }
        val output = replaceOutputBuffer(remaining)
        output.order(ByteOrder.nativeOrder())
        val enc = inputAudioFormat.encoding
        val channels = inputAudioFormat.channelCount
        // [38dsp12] 各级独立生效：十四级全关才旁路 [38dsp15][38dsp18][38dsp19][38dsp20][38dsp21][38dsp22]；主开关只管 PEQ 本身（runChain 内门控）
        val anyStageOn = dspEnabled || subEnabled || transEnabled || mbcEnabled || stereoWide || cfEnabled || excEnabled || loudEnabled || agEnabled || revEnabled || deessEnabled || taEnabled || punchEnabled || lfprocAmount > 0f
        val bypass = isFailed || !anyStageOn || channels != 2 ||
            (enc != C.ENCODING_PCM_16BIT && enc != C.ENCODING_PCM_FLOAT)
        dbgBypassReason = when { // [38dsp18]
            isFailed -> "已闩锁（${latchReason}）"
            !anyStageOn -> "全关"
            channels != 2 -> "单声道"
            enc != C.ENCODING_PCM_16BIT && enc != C.ENCODING_PCM_FLOAT -> "非PCM"
            else -> "处理中"
        }
        dbgChannels = channels
        dbgEncName = when (enc) { C.ENCODING_PCM_16BIT -> "PCM16"; C.ENCODING_PCM_FLOAT -> "PCM浮点"; else -> "其他" }
        dbgSr = inputAudioFormat.sampleRate
        if (bypass) {
            output.put(inputBuffer)
            output.flip()
            return
        }
        try {
            dbgInPeak = 0f // [38dsp18]
            dbgPeqPeak = 0f
            dbgSubPeak = 0f
            dbgExcPeak = 0f
            dbgMbcPeak = 0f
            dbgLfprocPeak = 0f // [38dsp22]
            dbgPunchPeak = 0f // [38dsp21]
            dbgTransPeak = 0f
            dbgWidePeak = 0f
            dbgCrossPeak = 0f
            dbgLoudPeak = 0f
            dbgAgPeak = 0f
            dbgRevPeak = 0f // [38dsp19]
            dbgDeessPeak = 0f // [38dsp20]
            dbgTaPeak = 0f // [38dsp20]
            dbgOutPeak = 0f
            if (appliedVersion != configVersion) {
                updateCoefficients()
                appliedVersion = configVersion
            }
            if (loudVolume != appliedLoudVolume) {
                updateLoudnessCoefficients()
            }
            if (taLeftMs != appliedTaL || taRightMs != appliedTaR) { // [38dsp20] 延时参数变了：重算采样数并清延迟线（防跳变咔哒声）
                val srTa = inputAudioFormat.sampleRate
                taLenL = if (srTa > 0) (taLeftMs * srTa / 1000f).toInt().coerceIn(0, 2047) else 0
                taLenR = if (srTa > 0) (taRightMs * srTa / 1000f).toInt().coerceIn(0, 2047) else 0
                taBuf[0].fill(0f)
                taBuf[1].fill(0f)
                taIdx[0] = 0
                taIdx[1] = 0
                appliedTaL = taLeftMs
                appliedTaR = taRightMs
            }
            var inputPeak = 0f
            var outputPeak = 0f
            val t0 = System.nanoTime()
            if (enc == C.ENCODING_PCM_16BIT) {
                while (inputBuffer.remaining() >= 4) {
                    for (ch in 0 until 2) {
                        val s = inputBuffer.getShort().toFloat() / 32768f
                        val aIn = abs(s)
                        if (aIn > inputPeak) inputPeak = aIn
                        frameSamples[ch] = runChain(ch, s)
                    }
                    dbgPeqPeak = maxOf(dbgPeqPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (subEnabled) subFrame() // [38dsp10]
                    dbgSubPeak = maxOf(dbgSubPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (excEnabled) excFrame() // [38dsp15]
                    dbgExcPeak = maxOf(dbgExcPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (deessEnabled) deessFrame() // [38dsp20]
                    dbgDeessPeak = maxOf(dbgDeessPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp20]
                    if (mbcEnabled) mbcFrame() // [38dsp7]
                    dbgMbcPeak = maxOf(dbgMbcPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (lfprocAmount > 0f) lfprocFrame() // [38dsp22]
                    dbgLfprocPeak = maxOf(dbgLfprocPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp22]
                    if (punchEnabled) punchFrame() // [38dsp21]
                    dbgPunchPeak = maxOf(dbgPunchPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp21]
                    if (transEnabled) transFrame() // [38dsp9]
                    dbgTransPeak = maxOf(dbgTransPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (stereoWide) widenFrame() // [38dsp5]
                    dbgWidePeak = maxOf(dbgWidePeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (cfEnabled) crossFrame() // [38dsp11]
                    dbgCrossPeak = maxOf(dbgCrossPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (loudEnabled) loudFrame() // [38dsp15]
                    dbgLoudPeak = maxOf(dbgLoudPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (agEnabled) agFrame() // [38dsp18]
                    dbgAgPeak = maxOf(dbgAgPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (revEnabled) revFrame() // [38dsp19]
                    dbgRevPeak = maxOf(dbgRevPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp19]
                    if (taEnabled) taFrame() // [38dsp20]
                    dbgTaPeak = maxOf(dbgTaPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp20]
                    val gain = frameGain()
                    for (ch in 0 until 2) {
                        var y = frameSamples[ch] * gain
                        if (y > 0.999f) y = 0.999f else if (y < -0.999f) y = -0.999f
                        val aOut = abs(y)
                        if (aOut > outputPeak) outputPeak = aOut
                        val v = (y * 32767f).toInt().coerceIn(-32768, 32767)
                        output.putShort(v.toShort())
                    }
                }
            } else {
                while (inputBuffer.remaining() >= 8) {
                    for (ch in 0 until 2) {
                        val s = inputBuffer.getFloat()
                        val aIn = abs(s)
                        if (aIn > inputPeak) inputPeak = aIn
                        frameSamples[ch] = runChain(ch, s)
                    }
                    dbgPeqPeak = maxOf(dbgPeqPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (subEnabled) subFrame() // [38dsp10]
                    dbgSubPeak = maxOf(dbgSubPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (excEnabled) excFrame() // [38dsp15]
                    dbgExcPeak = maxOf(dbgExcPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (deessEnabled) deessFrame() // [38dsp20]
                    dbgDeessPeak = maxOf(dbgDeessPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp20]
                    if (mbcEnabled) mbcFrame() // [38dsp7]
                    dbgMbcPeak = maxOf(dbgMbcPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (lfprocAmount > 0f) lfprocFrame() // [38dsp22]
                    dbgLfprocPeak = maxOf(dbgLfprocPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp22]
                    if (punchEnabled) punchFrame() // [38dsp21]
                    dbgPunchPeak = maxOf(dbgPunchPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp21]
                    if (transEnabled) transFrame() // [38dsp9]
                    dbgTransPeak = maxOf(dbgTransPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (stereoWide) widenFrame() // [38dsp5]
                    dbgWidePeak = maxOf(dbgWidePeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (cfEnabled) crossFrame() // [38dsp11]
                    dbgCrossPeak = maxOf(dbgCrossPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (loudEnabled) loudFrame() // [38dsp15]
                    dbgLoudPeak = maxOf(dbgLoudPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (agEnabled) agFrame() // [38dsp18]
                    dbgAgPeak = maxOf(dbgAgPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp18]
                    if (revEnabled) revFrame() // [38dsp19]
                    dbgRevPeak = maxOf(dbgRevPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp19]
                    if (taEnabled) taFrame() // [38dsp20]
                    dbgTaPeak = maxOf(dbgTaPeak, abs(frameSamples[0]), abs(frameSamples[1])) // [38dsp20]
                    val gain = frameGain()
                    for (ch in 0 until 2) {
                        var y = frameSamples[ch] * gain
                        if (y > 0.999f) y = 0.999f else if (y < -0.999f) y = -0.999f
                        val aOut = abs(y)
                        if (aOut > outputPeak) outputPeak = aOut
                        output.putFloat(y)
                    }
                }
            }
            // 不满一帧的尾字节原样拷贝，保证输出字节数与输入严格相等
            while (inputBuffer.hasRemaining()) {
                output.put(inputBuffer.get())
            }
            output.flip()
            // 输出看门狗：输入有声而输出全零，连续 2 次闩锁（此后走上方透传分支）
            if (inputPeak > 0.02f && outputPeak == 0f) {
                silentStrikes++
                Log.d("DSP_DEBUG", "WATCHDOG strike=$silentStrikes inPeak=$inputPeak")
                if (silentStrikes >= 2) {
                    isFailed = true
                    latchReason = "看门狗（输出全零）" // [38dsp18]
                    Log.d("DSP_DEBUG", "LATCHED isFailed (watchdog)")
                }
            } else {
                silentStrikes = 0
            }
            // 超时熔断：处理慢于该 buffer 自身时长，连续 5 次闩锁 // [38dsp23] 切歌边界抖动 2 连击即闩锁已证太严（17:08 一键+切歌+24-bit 实锤），5 连击仍能快速兜底真过载
            val frames = remaining / (if (enc == C.ENCODING_PCM_16BIT) 4 else 8)
            val sr = inputAudioFormat.sampleRate
            val budgetNs = if (sr > 0 && frames > 0) frames * 1_000_000_000L / sr else 20_000_000L
            if (System.nanoTime() - t0 > budgetNs) {
                slowStrikes++
                Log.d("DSP_DEBUG", "SLOW strike=$slowStrikes")
                if (slowStrikes >= 5) { // [38dsp23]
                    isFailed = true
                    latchReason = "超时熔断" // [38dsp18]
                    Log.d("DSP_DEBUG", "LATCHED isFailed (slow)")
                }
            } else {
                slowStrikes = 0
            }
            dbgInPeak = inputPeak // [38dsp18]
            dbgOutPeak = outputPeak
        } catch (e: Exception) {
            isFailed = true
            latchReason = "异常" // [38dsp18]
            Log.d("DSP_DEBUG", "LATCHED isFailed (exception)", e)
            // 已消费的输入无法回退：把剩余输入原样补齐输出，保证字节数守恒、链不断流
            try {
                while (inputBuffer.hasRemaining()) {
                    output.put(inputBuffer.get())
                }
                output.flip()
            } catch (_: Exception) {
            }
        }
    }

    private fun resetState() {
        // [38dsp23] 切歌/格式变化清闩锁：闩锁跟实例走、切歌不恢复是旧 bug；新流一律重给机会（单首内保护仍在：慢 5 连击/零输出 2 连击/异常仍会闩）
        isFailed = false
        latchReason = ""
        slowStrikes = 0
        silentStrikes = 0
        for (f in filters) f.reset()
        xoA1.reset() // [38dsp8]
        xoA2.reset() // [38dsp8]
        xoB1.reset() // [38dsp8]
        xoB2.reset() // [38dsp8]
        xoC1.reset() // [38dsp8]
        xoC2.reset() // [38dsp8]
        mbcEnv.fill(0f) // [38dsp8]
        trLpA1.reset() // [38dsp9]
        trLpA2.reset() // [38dsp9]
        trLpB1.reset() // [38dsp9]
        trLpB2.reset() // [38dsp9]
        trEnvF = 0f // [38dsp9]
        trEnvS = 0f // [38dsp9]
        puLp1.reset() // [38dsp21]
        puLp2.reset() // [38dsp21]
        puEnvF = 0f // [38dsp21]
        puEnvS = 0f // [38dsp21]
        lfLp1.reset() // [38dsp22]
        lfLp2.reset() // [38dsp22]
        lfBpH1.reset() // [38dsp22]
        lfBpH2.reset() // [38dsp22]
        lfBpL1.reset() // [38dsp22]
        lfBpL2.reset() // [38dsp22]
        lfMudH1.reset() // [38dsp22]
        lfMudH2.reset() // [38dsp22]
        lfMudL1.reset() // [38dsp22]
        lfMudL2.reset() // [38dsp22]
        lfEnvF = 0f // [38dsp22]
        lfEnvS = 0f // [38dsp22]
        subLp1.reset() // [38dsp10]
        subLp2.reset() // [38dsp10]
        subBpH1.reset() // [38dsp10]
        subBpH2.reset() // [38dsp10]
        subBpL1.reset() // [38dsp10]
        subBpL2.reset() // [38dsp10]
        cfLpFromL = 0f // [38dsp11]
        cfLpFromR = 0f // [38dsp11]
        cfBufL.fill(0f) // [38dsp11]
        cfBufR.fill(0f) // [38dsp11]
        cfIdx = 0 // [38dsp11]
        exLpA1.reset() // [38dsp15]
        exLpA2.reset() // [38dsp15]
        exLpB1.reset() // [38dsp15]
        exLpB2.reset() // [38dsp15]
        loudLs.reset() // [38dsp15]
        loudHs.reset() // [38dsp15]
        agPeak = 0f // [38dsp18]
        agGain = 1f // [38dsp18]
        val revSr = if (inputAudioFormat.sampleRate > 0) inputAudioFormat.sampleRate else 44100 // [38dsp19]
        for (ch in 0 until 2) {
            for (i in 0 until 8) {
                revCombLen[ch][i] = ((revCombBase[i] + if (ch == 1) 23 else 0) * revSr / 44100).coerceIn(1, 8192)
                revCombBuf[ch][i].fill(0f)
                revCombIdx[ch][i] = 0
                revCombDamp[ch][i] = 0f
            }
            for (i in 0 until 4) {
                revApLen[ch][i] = ((revApBase[i] + if (ch == 1) 23 else 0) * revSr / 44100).coerceIn(1, 4096)
                revApBuf[ch][i].fill(0f)
                revApIdx[ch][i] = 0
            }
        }
        deHp.reset() // [38dsp20]
        deLp.reset() // [38dsp20]
        deEnv = 0f // [38dsp20]
        taBuf[0].fill(0f) // [38dsp20]
        taBuf[1].fill(0f) // [38dsp20]
        taIdx[0] = 0 // [38dsp20]
        taIdx[1] = 0 // [38dsp20]
        appliedTaL = -1f // [38dsp20] 格式变了：下 buffer 重算延时采样数
        appliedTaR = -1f // [38dsp20]
        limiterGain = 1f
    }

    private fun runChain(ch: Int, x: Float): Float {
        if (!dspEnabled) return x // [38dsp12] 主开关关 = PEQ 直通，其余级照常工作
        var y = x
        for (f in filters) {
            y = f.process(ch, y)
            if (!y.isFinite()) {
                f.reset()
                y = x
            }
        }
        return y
    }

    // [38dsp10] Sub 谐波合成一帧：LP(90) 取超低频 -> tanh 整形造谐波 -> 带通(100-300)取谐波带 -> 按 +6.7dB x 0.30 混回 [38dsp16]
    private fun subFrame() {
        for (ch in 0 until 2) {
            val y = frameSamples[ch]
            val sub = subLp2.process(ch, subLp1.process(ch, y))
            val harm = tanh(2.0 * sub.toDouble()).toFloat()
            val lp300 = subBpH2.process(ch, subBpH1.process(ch, harm))
            val lp100 = subBpL2.process(ch, subBpL1.process(ch, harm))
            frameSamples[ch] = y + (lp300 - lp100) * 0.65f // [38dsp16] 混合比上抬（原 0.475，约 +2.7dB）
        }
    }

    // [38dsp11] Crossfeed 一帧：对侧声道经一极低通 + 延迟后以 -6dB 混入（声道联动，帧级处理）
    private fun crossFrame() {
        val l = frameSamples[0]
        val r = frameSamples[1]
        cfLpFromL += (l - cfLpFromL) * cfCoef
        cfLpFromR += (r - cfLpFromR) * cfCoef
        cfBufL[cfIdx] = cfLpFromL
        cfBufR[cfIdx] = cfLpFromR
        val di = (cfIdx - cfDelay + 256) % 256
        val crossIntoL = cfBufR[di]
        val crossIntoR = cfBufL[di]
        cfIdx = (cfIdx + 1) % 256
        frameSamples[0] = l + crossIntoL * 0.5f
        frameSamples[1] = r + crossIntoR * 0.5f
    }

    // [38dsp9] 瞬态增强一帧：打击带 = LP(4000) - LP(1500)（减法带通）；快包络超出慢速电平参考的部分即瞬态，限幅 +6dB [38dsp15]
    private fun transFrame() {
        var peak = 0f
        for (ch in 0 until 2) {
            val y = frameSamples[ch]
            val lo = trLpA2.process(ch, trLpA1.process(ch, y))
            val hi = trLpB2.process(ch, trLpB1.process(ch, y))
            val band = hi - lo
            trBand[ch] = band
            val a = abs(band)
            if (a > peak) peak = a
        }
        trEnvF = if (peak > trEnvF) {
            trEnvF + (peak - trEnvF) * trAtkCoef
        } else {
            trEnvF + (peak - trEnvF) * trRelCoef
        }
        trEnvS += (trEnvF - trEnvS) * trSlowCoef
        val over = trEnvF - trEnvS
        if (over > 0.001f) {
            val t = min(1f, over / (trEnvS + 0.05f))
            val extra = t * 0.995f // +6dB 上限的线性余量 [38dsp15]
            for (ch in 0 until 2) {
                frameSamples[ch] += trBand[ch] * extra
            }
        }
    }

    // [38dsp21] 低频起振一帧：低频带 = LP(150) 两级级联（150Hz 以下就是身体本身，不做减法带通）；快包络超出慢速参考的部分即低频起振，限幅 +6dB；快包络低于 -46dB 绝对门限时不动作（击打间不轰隆）
    private fun punchFrame() {
        var peak = 0f
        for (ch in 0 until 2) {
            val y = frameSamples[ch]
            val band = puLp2.process(ch, puLp1.process(ch, y))
            puBand[ch] = band
            val a = abs(band)
            if (a > peak) peak = a
        }
        puEnvF = if (peak > puEnvF) {
            puEnvF + (peak - puEnvF) * puAtkCoef
        } else {
            puEnvF + (peak - puEnvF) * puRelCoef
        }
        puEnvS += (puEnvF - puEnvS) * puSlowCoef
        val over = puEnvF - puEnvS
        if (over > 0.001f && puEnvF > 0.005f) {
            val t = min(1f, over / (puEnvS + 0.05f))
            val extra = t * 0.995f // +6dB 上限的线性余量
            for (ch in 0 until 2) {
                frameSamples[ch] += puBand[ch] * extra
            }
        }
    }

    // [38dsp22] 低频处理一帧：低频带 = LP(150) 两级级联；泥区避让先行（减法带通 LP(500)-LP(200) 抽泥区，低频能量越大压得越深，上限 3dB x 量），再加动态谐波（tanh 谐波经 LP(300)-LP(100) 带通，混比 = 量 x 上抬因子，小声多补、大声保底 0.5）与起振门控（双包络差分，单级上限 +6dB x 量，绝对门限 -46dB）；与低频起振同开会叠加
    private fun lfprocFrame() {
        var peak = 0f
        for (ch in 0 until 2) {
            val y = frameSamples[ch]
            val band = lfLp2.process(ch, lfLp1.process(ch, y))
            lfBand[ch] = band
            val lp500 = lfMudH2.process(ch, lfMudH1.process(ch, y))
            val lp200 = lfMudL2.process(ch, lfMudL1.process(ch, y))
            lfMud[ch] = lp500 - lp200
            val a = abs(band)
            if (a > peak) peak = a
        }
        lfEnvF = if (peak > lfEnvF) {
            lfEnvF + (peak - lfEnvF) * lfAtkCoef
        } else {
            lfEnvF + (peak - lfEnvF) * lfRelCoef
        }
        lfEnvS += (lfEnvF - lfEnvS) * lfSlowCoef
        val amt = lfprocAmount
        val duckDb = 3f * amt * min(1f, lfEnvF / 0.1f)
        for (ch in 0 until 2) {
            frameSamples[ch] -= lfMud[ch] * 0.0973f * duckDb // 3dB 衰减的线性系数（1-10^(-3/20)约 0.292，按 duckDb/3 线性缩放）
        }
        val up = 0.5f + 0.5f * (1f - min(1f, lfEnvS * 2f))
        for (ch in 0 until 2) {
            val harm = tanh(2.0 * lfBand[ch].toDouble()).toFloat()
            val lp300 = lfBpH2.process(ch, lfBpH1.process(ch, harm))
            val lp100 = lfBpL2.process(ch, lfBpL1.process(ch, harm))
            frameSamples[ch] += (lp300 - lp100) * 0.65f * amt * up
        }
        val over = lfEnvF - lfEnvS
        if (over > 0.001f && lfEnvF > 0.005f) {
            val t = min(1f, over / (lfEnvS + 0.05f))
            val extra = t * 0.995f * amt
            for (ch in 0 until 2) {
                frameSamples[ch] += lfBand[ch] * extra
            }
        }
    }

    // [38dsp8] 四段多段压缩一帧：减法分频级联（四段和恒等于原信号，增益全 1 时完全透明），逐段声道联动包络
    private fun mbcFrame() {
        for (ch in 0 until 2) {
            val y = frameSamples[ch]
            val low = xoA2.process(ch, xoA1.process(ch, y))
            val rest1 = y - low
            val mid = xoB2.process(ch, xoB1.process(ch, rest1))
            val rest2 = rest1 - mid
            val pres = xoC2.process(ch, xoC1.process(ch, rest2))
            val air = rest2 - pres
            bandSamples[ch][0] = low
            bandSamples[ch][1] = mid
            bandSamples[ch][2] = pres
            bandSamples[ch][3] = air
        }
        val g = FloatArray(4)
        for (band in 0 until 4) {
            var peak = 0f
            for (ch in 0 until 2) {
                val a = abs(bandSamples[ch][band])
                if (a > peak) peak = a
            }
            mbcEnv[band] = if (peak > mbcEnv[band]) {
                mbcEnv[band] + (peak - mbcEnv[band]) * mbcAtkCoef[band]
            } else {
                mbcEnv[band] + (peak - mbcEnv[band]) * mbcRelCoef[band]
            }
            g[band] = mbcGain(mbcEnv[band], mbcThrDb[band], mbcRatio[band], mbcRatioUp[band])
        }
        for (ch in 0 until 2) {
            var out = 0f
            for (band in 0 until 4) out += bandSamples[ch][band] * g[band]
            frameSamples[ch] = out
        }
    }

    // [38dsp8] 软膝增益计算机（参数化阈值/比例，膝宽 6dB）
    // [38dsp15] 上抬：下压的镜像（阈值以下按比例抬升，单向封顶 +6dB 防底噪炸起；膝区与下压共用 6dB 软膝）
    private fun mbcGain(env: Float, thrDb: Double, ratio: Double, ratioUp: Double): Float {
        if (env <= 0.0001f) return 1f
        val levelDb = 20.0 * log10(env.toDouble())
        val over = levelDb - thrDb
        val knee = 6.0
        val gr = when {
            over <= -knee / 2 -> 0.0
            over >= knee / 2 -> (1.0 - 1.0 / ratio) * over
            else -> (1.0 - 1.0 / ratio) * (over + knee / 2) * (over + knee / 2) / (2.0 * knee)
        }
        val upRaw = when {
            over >= knee / 2 -> 0.0
            over <= -knee / 2 -> (1.0 - 1.0 / ratioUp) * (-over)
            else -> (1.0 - 1.0 / ratioUp) * (over - knee / 2) * (over - knee / 2) / (2.0 * knee)
        }
        val up = min(upRaw, 6.0)
        return 10.0.pow((up - gr) / 20.0).toFloat()
    }

    // [38dsp6] M/S 联动拓宽：(l+r)*0.5*2(1-w)=(l+r)(1-w)，(l-r)*0.5*2w=(l-r)*w；插在限幅之前
    private fun widenFrame() {
        val mid = (frameSamples[0] + frameSamples[1]) * (1f - wideW)
        val side = (frameSamples[0] - frameSamples[1]) * wideW
        frameSamples[0] = mid + side
        frameSamples[1] = mid - side
    }

    // [38dsp15] 激励器一帧：激励带 = LP(8000) - LP(4000)（减法带通）；tanh 整形造谐波 → 0.30 混回
    private fun excFrame() {
        for (ch in 0 until 2) {
            val y = frameSamples[ch]
            val lo = exLpA2.process(ch, exLpA1.process(ch, y))
            val hi = exLpB2.process(ch, exLpB1.process(ch, y))
            val band = hi - lo
            val harm = tanh(2.0 * band.toDouble()).toFloat()
            frameSamples[ch] = y + harm * 0.30f
        }
    }

    // [38dsp20] 去齿音一帧：左右混单声道检测 → HP5000 + LP8000 带通 → 联动包络 → 阈值 -24dB、4:1 宽带压制（阈值以下增益恒 1，完全不碰）
    private fun deessFrame() {
        val det = (frameSamples[0] + frameSamples[1]) * 0.5f
        val band = deLp.process(0, deHp.process(0, det))
        val aBand = abs(band)
        deEnv = if (aBand > deEnv) deEnv + (aBand - deEnv) * deAtkCoef else deEnv + (aBand - deEnv) * deRelCoef
        var gain = 1f
        if (deEnv > 0.001f) {
            val envDb = (20 * log10(deEnv.toDouble())).toFloat()
            if (envDb > -24f) {
                gain = 10.0.pow(-((envDb + 24f) * 0.75f) / 20.0).toFloat()
            }
        }
        frameSamples[0] *= gain
        frameSamples[1] *= gain
    }

    // [38dsp15] 等响度一帧：低频 shelf 100Hz + 高频 shelf 8000Hz，增益见 updateLoudnessCoefficients
    private fun loudFrame() {
        for (ch in 0 until 2) {
            var y = frameSamples[ch]
            y = loudLs.process(ch, y)
            y = loudHs.process(ch, y)
            frameSamples[ch] = y
        }
    }

    // [38dsp18] 自动增益 AGC 一帧：峰值跟随，攻瞬时、放约 5s，增益再平滑防抽动
    private fun agFrame() {
        var peak = 0f
        for (ch in 0 until 2) {
            val a = abs(frameSamples[ch])
            if (a > peak) peak = a
        }
        if (peak > agPeak) agPeak = peak else agPeak += (peak - agPeak) * 0.0000045f
        val want = if (agPeak > 0.001f) (0.8414f / agPeak).coerceIn(0.25f, 4f) else 4f
        agGain += (want - agGain) * 0.001f
        for (ch in 0 until 2) frameSamples[ch] *= agGain
    }

    // [38dsp19] 混响一帧：8 梳状并联（反馈 0.80 + 阻尼 0.40 一极低通）→ 4 全通串联（反馈 0.50），湿声 0.30 混回
    private fun revFrame() {
        for (ch in 0 until 2) {
            val x = frameSamples[ch]
            var combSum = 0f
            for (i in 0 until 8) {
                val buf = revCombBuf[ch][i]
                val len = revCombLen[ch][i].coerceAtLeast(1)
                val idx = revCombIdx[ch][i]
                val out = buf[idx]
                val damp = out * 0.6f + revCombDamp[ch][i] * 0.4f
                revCombDamp[ch][i] = damp
                buf[idx] = x + damp * 0.80f
                revCombIdx[ch][i] = if (idx + 1 >= len) 0 else idx + 1
                combSum += out
            }
            var ap = combSum * 0.125f
            for (i in 0 until 4) {
                val buf = revApBuf[ch][i]
                val len = revApLen[ch][i].coerceAtLeast(1)
                val idx = revApIdx[ch][i]
                val bufOut = buf[idx]
                val y = -0.5f * ap + bufOut
                buf[idx] = ap + 0.5f * bufOut
                revApIdx[ch][i] = if (idx + 1 >= len) 0 else idx + 1
                ap = y
            }
            frameSamples[ch] = x + ap * 0.30f
        }
    }

    // [38dsp20] 延时对齐一帧：每声道独立环形延迟线（写后读，0ms = 直通），长度由 queueInput 按采样率换算
    private fun taFrame() {
        for (ch in 0 until 2) {
            val buf = taBuf[ch]
            val idx = taIdx[ch]
            buf[idx] = frameSamples[ch]
            val len = if (ch == 0) taLenL else taLenR
            frameSamples[ch] = buf[(idx - len + 2048) % 2048]
            taIdx[ch] = if (idx + 1 >= 2048) 0 else idx + 1
        }
    }

    // [38dsp18] 调试快照（均表示上一 buffer 的值；旁路时峰值冻结，以 reason 为准）
    data class StagePeak(val name: String, val on: Boolean, val peak: Float)
    data class DspDebug(val bypassed: Boolean, val reason: String, val channels: Int, val encName: String, val sr: Int, val inPeak: Float, val outPeak: Float, val stages: List<StagePeak>)
    fun debugSnapshot(): DspDebug {
        return DspDebug(
            dbgBypassReason != "处理中", dbgBypassReason, dbgChannels, dbgEncName, dbgSr, dbgInPeak, dbgOutPeak,
            listOf(
                StagePeak("PEQ", dspEnabled, dbgPeqPeak),
                StagePeak("Sub", subEnabled, dbgSubPeak),
                StagePeak("激励器", excEnabled, dbgExcPeak),
                StagePeak("去齿音", deessEnabled, dbgDeessPeak),
                StagePeak("MBC", mbcEnabled, dbgMbcPeak),
                StagePeak("低频处理", lfprocAmount > 0f, dbgLfprocPeak),
                StagePeak("低频起振", punchEnabled, dbgPunchPeak),
                StagePeak("瞬态", transEnabled, dbgTransPeak),
                StagePeak("拓宽", stereoWide, dbgWidePeak),
                StagePeak("Crossfeed", cfEnabled, dbgCrossPeak),
                StagePeak("等响度", loudEnabled, dbgLoudPeak),
                StagePeak("自动增益", agEnabled, dbgAgPeak),
                StagePeak("混响", revEnabled, dbgRevPeak),
                StagePeak("延时对齐", taEnabled, dbgTaPeak)
            )
        )
    }

    // [38dsp15] 等响度系数：低频 (1-音量)×8dB、高频 (1-音量)×4dB；满音量归零（0dB shelf = 直通）
    private fun updateLoudnessCoefficients() {
        val sr = inputAudioFormat.sampleRate.toDouble()
        if (sr <= 0) return
        val bassG = (1.0 - loudVolume.toDouble()) * 8.0
        val trebG = (1.0 - loudVolume.toDouble()) * 4.0
        setLowshelf(loudLs, 100.0, bassG, sr)
        setHighshelf(loudHs, 8000.0, trebG, sr)
        appliedLoudVolume = loudVolume
    }

    // [38dsp15] RBJ 高频 shelf（与 setLowshelf 同 S=1 式）
    private fun setHighshelf(f: Biquad, freq: Double, gainDb: Double, sr: Double) {
        val fq = min(freq, sr * 0.45)
        val a = 10.0.pow(gainDb / 40.0)
        val w = 2.0 * PI * fq / sr
        val c = cos(w)
        val alpha = sin(w) / 2.0 * sqrt(2.0)
        val sqA = sqrt(a)
        val b0 = a * ((a + 1) + (a - 1) * c + 2 * sqA * alpha)
        val b1 = -2 * a * ((a - 1) + (a + 1) * c)
        val b2 = a * ((a + 1) + (a - 1) * c - 2 * sqA * alpha)
        val a0 = (a + 1) - (a - 1) * c + 2 * sqA * alpha
        val a1 = 2.0 * ((a - 1) - (a + 1) * c) // [38dsp17] a1 符号修正（原 + 号致 0dB 不直通、低频砍 9.5dB）
        val a2 = (a + 1) - (a - 1) * c - 2 * sqA * alpha
        f.set((b0 / a0).toFloat(), (b1 / a0).toFloat(), (b2 / a0).toFloat(), (a1 / a0).toFloat(), (a2 / a0).toFloat())
    }

    private fun frameGain(): Float {
        val threshold = 0.8414f
        var peak = 0f
        for (ch in 0 until 2) {
            val a = abs(frameSamples[ch])
            if (a > peak) peak = a
        }
        val target = if (peak > threshold) threshold / peak else 1f
        limiterGain = if (target < limiterGain) {
            limiterGain + (target - limiterGain) * attackCoef
        } else {
            limiterGain + (1f - limiterGain) * releaseCoef
        }
        return limiterGain
    }

    private fun updateCoefficients() {
        val sr = inputAudioFormat.sampleRate.toDouble()
        setHighpass(filters[0], 30.0, 0.7071, sr)
        val g = gainsDb
        setLowshelf(filters[1], 60.0, g[0].toDouble(), sr)
        setPeaking(filters[2], 230.0, 0.9, g[1].toDouble(), sr)
        setPeaking(filters[3], 910.0, 0.9, g[2].toDouble(), sr)
        setPeaking(filters[4], 3000.0, 1.1, g[3].toDouble(), sr)
        setPeaking(filters[5], 14000.0, 1.2, g[4].toDouble(), sr)
        setPeaking(filters[6], 16000.0, 1.2, g[5].toDouble(), sr)
        // [38dsp8] 三组分频低通（100/2500/8000，各两级 Butterworth 级联）+ 逐段包络时间常数
        setLowpass(xoA1, 100.0, 0.7071, sr)
        setLowpass(xoA2, 100.0, 0.7071, sr)
        setLowpass(xoB1, 2500.0, 0.7071, sr)
        setLowpass(xoB2, 2500.0, 0.7071, sr)
        setLowpass(xoC1, 8000.0, 0.7071, sr)
        setLowpass(xoC2, 8000.0, 0.7071, sr)
        for (band in 0 until 4) {
            mbcAtkCoef[band] = (1.0 - exp(-1.0 / (mbcAtkMs[band] / 1000.0 * sr))).toFloat()
            mbcRelCoef[band] = (1.0 - exp(-1.0 / (mbcRelMs[band] / 1000.0 * sr))).toFloat()
        }
        // [38dsp9] 瞬态带通分频（1500/4000 各两级 Butterworth LP）+ 包络时间常数（快 攻2ms/放25ms，慢参考 200ms）
        setLowpass(trLpA1, 1500.0, 0.7071, sr)
        setLowpass(trLpA2, 1500.0, 0.7071, sr)
        setLowpass(trLpB1, 4000.0, 0.7071, sr)
        setLowpass(trLpB2, 4000.0, 0.7071, sr)
        trAtkCoef = (1.0 - exp(-1.0 / (0.002 * sr))).toFloat()
        trRelCoef = (1.0 - exp(-1.0 / (0.025 * sr))).toFloat()
        trSlowCoef = (1.0 - exp(-1.0 / (0.200 * sr))).toFloat()
        // [38dsp21] 低频起振低频带 LP(150) 两级级联 + 包络时间常数（快 攻2ms/放25ms，慢参考 200ms，与瞬态同档）
        setLowpass(puLp1, 150.0, 0.7071, sr)
        setLowpass(puLp2, 150.0, 0.7071, sr)
        puAtkCoef = (1.0 - exp(-1.0 / (0.002 * sr))).toFloat()
        puRelCoef = (1.0 - exp(-1.0 / (0.025 * sr))).toFloat()
        puSlowCoef = (1.0 - exp(-1.0 / (0.200 * sr))).toFloat()
        // [38dsp22] 低频处理器分频（低频带 LP(150)、谐波带通 LP(300)/LP(100)、泥区带通 LP(500)/LP(200)，各两级）+ 包络时间常数（快 攻2ms/放25ms，慢参考 200ms，与低频起振同档）
        setLowpass(lfLp1, 150.0, 0.7071, sr)
        setLowpass(lfLp2, 150.0, 0.7071, sr)
        setLowpass(lfBpH1, 300.0, 0.7071, sr)
        setLowpass(lfBpH2, 300.0, 0.7071, sr)
        setLowpass(lfBpL1, 100.0, 0.7071, sr)
        setLowpass(lfBpL2, 100.0, 0.7071, sr)
        setLowpass(lfMudH1, 500.0, 0.7071, sr)
        setLowpass(lfMudH2, 500.0, 0.7071, sr)
        setLowpass(lfMudL1, 200.0, 0.7071, sr)
        setLowpass(lfMudL2, 200.0, 0.7071, sr)
        lfAtkCoef = (1.0 - exp(-1.0 / (0.002 * sr))).toFloat()
        lfRelCoef = (1.0 - exp(-1.0 / (0.025 * sr))).toFloat()
        lfSlowCoef = (1.0 - exp(-1.0 / (0.200 * sr))).toFloat()
        // [38dsp10] Sub 提取 LP(90) + 谐波带通 LP(300)/LP(100)（各两级 Butterworth）
        setLowpass(subLp1, 90.0, 0.7071, sr)
        setLowpass(subLp2, 90.0, 0.7071, sr)
        setLowpass(subBpH1, 300.0, 0.7071, sr)
        setLowpass(subBpH2, 300.0, 0.7071, sr)
        setLowpass(subBpL1, 100.0, 0.7071, sr)
        setLowpass(subBpL2, 100.0, 0.7071, sr)
        // [38dsp11] Crossfeed 一极低通 700Hz 系数 + 延迟采样数（0.28ms，随采样率换算，上限 250）
        cfCoef = (1.0 - exp(-2.0 * PI * 700.0 / sr)).toFloat()
        cfDelay = min(250, (0.00028 * sr).toInt())
        // [38dsp15] 激励器带通分频（4000/8000 各两级 Butterworth LP）+ 等响度初始系数
        setLowpass(exLpA1, 4000.0, 0.7071, sr)
        setLowpass(exLpA2, 4000.0, 0.7071, sr)
        setLowpass(exLpB1, 8000.0, 0.7071, sr)
        setLowpass(exLpB2, 8000.0, 0.7071, sr)
        // [38dsp20] 去齿音检测带通（HP5000 + LP8000）+ 包络时间常数（攻 5ms / 放 50ms）
        if (sr > 0) {
            setHighpass(deHp, 5000.0, 0.7071, sr)
            setLowpass(deLp, 8000.0, 0.7071, sr)
            deAtkCoef = (1.0 - exp(-1.0 / (0.005 * sr))).toFloat()
            deRelCoef = (1.0 - exp(-1.0 / (0.050 * sr))).toFloat()
        }
        updateLoudnessCoefficients()
    }

    private fun setPeaking(f: Biquad, freq: Double, q: Double, gainDb: Double, sr: Double) {
        val fq = min(freq, sr * 0.45)
        val a = 10.0.pow(gainDb / 40.0)
        val w = 2.0 * PI * fq / sr
        val alpha = sin(w) / (2.0 * q)
        val c = cos(w)
        val b0 = 1.0 + alpha * a
        val b1 = -2.0 * c
        val b2 = 1.0 - alpha * a
        val a0 = 1.0 + alpha / a
        val a1 = -2.0 * c
        val a2 = 1.0 - alpha / a
        f.set((b0 / a0).toFloat(), (b1 / a0).toFloat(), (b2 / a0).toFloat(), (a1 / a0).toFloat(), (a2 / a0).toFloat())
    }

    private fun setLowshelf(f: Biquad, freq: Double, gainDb: Double, sr: Double) {
        val fq = min(freq, sr * 0.45)
        val a = 10.0.pow(gainDb / 40.0)
        val w = 2.0 * PI * fq / sr
        val c = cos(w)
        val alpha = sin(w) / 2.0 * sqrt(2.0)
        val sqA = sqrt(a)
        val b0 = a * ((a + 1) - (a - 1) * c + 2 * sqA * alpha)
        val b1 = 2 * a * ((a - 1) - (a + 1) * c)
        val b2 = a * ((a + 1) - (a - 1) * c - 2 * sqA * alpha)
        val a0 = (a + 1) + (a - 1) * c + 2 * sqA * alpha
        val a1 = -2.0 * ((a - 1) + (a + 1) * c)
        val a2 = (a + 1) + (a - 1) * c - 2 * sqA * alpha
        f.set((b0 / a0).toFloat(), (b1 / a0).toFloat(), (b2 / a0).toFloat(), (a1 / a0).toFloat(), (a2 / a0).toFloat())
    }

    // [38dsp7] RBJ 低通（分频用）
    private fun setLowpass(f: Biquad, freq: Double, q: Double, sr: Double) {
        val fq = min(freq, sr * 0.45)
        val w = 2.0 * PI * fq / sr
        val c = cos(w)
        val alpha = sin(w) / (2.0 * q)
        val b0 = (1.0 - c) / 2.0
        val b1 = 1.0 - c
        val b2 = (1.0 - c) / 2.0
        val a0 = 1.0 + alpha
        val a1 = -2.0 * c
        val a2 = 1.0 - alpha
        f.set((b0 / a0).toFloat(), (b1 / a0).toFloat(), (b2 / a0).toFloat(), (a1 / a0).toFloat(), (a2 / a0).toFloat())
    }

    private fun setHighpass(f: Biquad, freq: Double, q: Double, sr: Double) {
        val fq = min(freq, sr * 0.45)
        val w = 2.0 * PI * fq / sr
        val c = cos(w)
        val alpha = sin(w) / (2.0 * q)
        val b0 = (1.0 + c) / 2.0
        val b1 = -(1.0 + c)
        val b2 = (1.0 + c) / 2.0
        val a0 = 1.0 + alpha
        val a1 = -2.0 * c
        val a2 = 1.0 - alpha
        f.set((b0 / a0).toFloat(), (b1 / a0).toFloat(), (b2 / a0).toFloat(), (a1 / a0).toFloat(), (a2 / a0).toFloat())
    }

    private class Biquad {
        private var b0 = 1f
        private var b1 = 0f
        private var b2 = 0f
        private var a1 = 0f
        private var a2 = 0f
        private val x1 = FloatArray(8)
        private val x2 = FloatArray(8)
        private val y1 = FloatArray(8)
        private val y2 = FloatArray(8)

        fun set(nb0: Float, nb1: Float, nb2: Float, na1: Float, na2: Float) {
            b0 = nb0; b1 = nb1; b2 = nb2; a1 = na1; a2 = na2
        }

        fun process(ch: Int, x: Float): Float {
            val y = b0 * x + b1 * x1[ch] + b2 * x2[ch] - a1 * y1[ch] - a2 * y2[ch]
            x2[ch] = x1[ch]; x1[ch] = x
            y2[ch] = y1[ch]; y1[ch] = y
            return y
        }

        fun reset() {
            x1.fill(0f); x2.fill(0f); y1.fill(0f); y2.fill(0f)
        }
    }
}
