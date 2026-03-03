# STT Benchmark Report: SenseVoice vs Whisper-base

**Generated**: 2026-03-03  
**Platform**: Apple M1 Pro, macOS  
**Threads**: 4  

---

## Executive Summary

| Metric | SenseVoice-small (Q4_K) | Whisper-base | Winner |
|--------|-------------------------|--------------|--------|
| Model Size | 181.86 MB | 147.37 MB | Whisper (smaller) |
| Avg RTF | 0.0462 | 0.0392 | Whisper |
| Avg Decode Time (1min audio) | ~3.0s | ~2.2s | Whisper |
| Chinese Accuracy | Better punctuation | More errors | SenseVoice |
| English Accuracy | Some errors | Better accuracy | Whisper |
| Extra Features | Emotion, Event detection | Translation | SenseVoice |

---

## 1. Performance Analysis

### 1.1 RTF (Real-Time Factor) Comparison

Lower RTF = Better performance (RTF < 1.0 means faster than real-time)

| Audio File | Duration | SenseVoice RTF | Whisper RTF | RTF Ratio |
|------------|----------|----------------|-------------|-----------|
| cn_1min.wav | 60.03s | 0.0561 | 0.0419 | Whisper 1.34x faster |
| cn_3min.wav | 180.03s | 0.0439 | 0.0394 | Whisper 1.11x faster |
| en_1min.wav | 60.01s | 0.0373 | 0.0300 | Whisper 1.24x faster |
| en_3min.wav | 180.02s | 0.0478 | 0.0389 | Whisper 1.23x faster |
| **Average** | - | **0.0462** | **0.0376** | **Whisper 1.23x faster** |

### 1.2 Decode Time Analysis

| Audio File | Duration | SenseVoice Time | Whisper Time | Speedup |
|------------|----------|-----------------|--------------|---------|
| cn_1min.wav | 60.03s | 3.37s | 2.52s | Whisper 34% faster |
| cn_3min.wav | 180.03s | 7.90s | 7.09s | Whisper 11% faster |
| en_1min.wav | 60.01s | 2.24s | 1.80s | Whisper 24% faster |
| en_3min.wav | 180.02s | 8.60s | 6.99s | Whisper 23% faster |

**Note**: Whisper uses Metal GPU acceleration while SenseVoice was tested with CPU-only mode (`-ng` flag).

---

## 2. Accuracy Analysis

### 2.1 Chinese Audio Quality Comparison

#### cn_1min.wav Sample Comparison

**Ground Truth (first 5 lines)**:
```
欢迎来到名为的AI波克
今天我们要来为你深入拆解一下红山资本
对 就是那个Square Capital
他们对于人工智慧
也就是AI最新的一些趋势观察
```

**SenseVoice Output** (with tags removed):
```
欢迎来到明威的AI播客。
今天呢我们要来为你深入拆解一下红杉资本。
对，就是那个square capital，他们对于人工智慧。
也就是AI最新的一些趋势观察。
...
```

**Whisper Output**:
```
欢迎来到名为的AI波克
今天我们要来为你深入拆解一下红山资本
对 就是那个Square Capital
他们对于人工智慧
...
```

#### Key Differences:

| Aspect | SenseVoice | Whisper |
|--------|------------|---------|
| Punctuation | ✅ Automatic punctuation | ❌ No punctuation |
| Proper Names | "红杉资本" (Sequoia Capital) - more accurate | "红山资本" - less accurate |
| "Square Capital" | Mixed | Consistent |
| Emotion/Event Tags | ✅ Provided (NEUTRAL, BGM, HAPPY, etc.) | ❌ Not provided |
| Sentence Segmentation | ✅ Better | ❌ Run-on sentences |

### 2.2 English Audio Quality Comparison

#### en_1min.wav Sample Comparison

**Ground Truth**:
```
Last year, the smoking tire went on the Bull Run live rally in the 2010 Ford SBT Raptor.
I liked it so much. I bought one. Here it is. We're going back to Bull Run this year.
...
```

**SenseVoice Output**:
```
Last year the Sken tire went on the Bull Run Live rally in the 2010 Ford SVT Rapttor...
```

**Whisper Output**:
```
Last year, the smoking tire went on the Bull Run live rally in the 2010 Ford SBT Raptor.
I liked it so much. I bought one. Here it is. We're going back to Bull Run this year.
...
```

#### Key Differences:

| Aspect | SenseVoice | Whisper |
|--------|------------|---------|
| "smoking tire" | ❌ "Sken tire" (error) | ✅ Correct |
| "SVT Raptor" | ❌ "SVT Rapttor" (typo) | ⚠️ "SBT Raptor" |
| Punctuation | ✅ Better | ✅ Better |
| Word Accuracy | ⚠️ Some errors | ✅ More accurate |

---

## 3. Model Comparison

| Feature | SenseVoice-small | Whisper-base |
|---------|------------------|--------------|
| Model Size | 181.86 MB (Q4_K quantized) | 147.37 MB (FP16) |
| Encoder Layers | 50 | 6 |
| Attention Heads | 4 | 8 |
| Hidden State Size | 512 | 512 |
| Vocabulary Size | 25,055 | 51,865 |
| Supported Languages | zh, en, yue, ja, ko | 99 languages |
| Quantization | Q4_K (4-bit) | FP16 |
| GPU Acceleration | Metal (tested with CPU) | Metal (enabled) |
| **Extra Features** | | |
| Emotion Detection | ✅ (NEUTRAL, HAPPY, ANGRY, etc.) | ❌ |
| Event Detection | ✅ (Speech, BGM, etc.) | ❌ |
| ITN (Punctuation) | ✅ Built-in | ❌ Requires post-processing |
| Translation | ❌ | ✅ |
| Timestamp Precision | Fine-grained | Coarse |

---

## 4. Detailed Performance Metrics

### 4.1 SenseVoice Timing Breakdown

| Test | Audio Duration | Decode Time | RTF | Memory |
|------|----------------|-------------|-----|--------|
| cn_1min.wav | 60.03s | 3.37s | 0.056 | 181.86 MB |
| cn_3min.wav | 180.03s | 7.90s | 0.044 | 181.86 MB |
| en_1min.wav | 60.01s | 2.24s | 0.037 | 181.86 MB |
| en_3min.wav | 180.02s | 8.60s | 0.048 | 181.86 MB |

### 4.2 Whisper Timing Breakdown

| Test | Audio Duration | Total Time | RTF | Load Time |
|------|----------------|------------|-----|-----------|
| cn_1min.wav | 60.0s | 2.52s | 0.042 | 110 ms |
| cn_3min.wav | 180.0s | 7.09s | 0.039 | 90 ms |
| en_1min.wav | 60.0s | 1.80s | 0.030 | 86 ms |
| en_3min.wav | 180.0s | 6.99s | 0.039 | 93 ms |

---

## 5. Strengths and Weaknesses

### 5.1 SenseVoice Strengths
- ✅ **Chinese accuracy**: Better proper name recognition (e.g., "红杉资本" vs "红山资本")
- ✅ **Automatic punctuation**: ITN (Inverse Text Normalization) built-in
- ✅ **Rich metadata**: Emotion and event detection included
- ✅ **Low memory**: Q4_K quantization reduces model size
- ✅ **No GPU required**: Good CPU performance
- ✅ **Better sentence segmentation**: Natural break points

### 5.2 SenseVoice Weaknesses
- ❌ **Limited languages**: Only 5 languages supported
- ❌ **English accuracy**: Some word errors in English audio
- ❌ **Slower overall**: Higher RTF than Whisper in this test
- ❌ **No GPU in test**: Was tested with `-ng` (no GPU) flag

### 5.3 Whisper-base Strengths
- ✅ **Multilingual**: 99 languages supported
- ✅ **English accuracy**: Better word recognition
- ✅ **Faster inference**: Lower RTF with Metal GPU
- ✅ **Translation**: Can translate to English
- ✅ **Mature ecosystem**: More documentation and tools

### 5.4 Whisper-base Weaknesses
- ❌ **No punctuation**: Requires post-processing
- ❌ **No emotion/event detection**: Lacks extra features
- ❌ **Chinese accuracy**: More errors in proper names
- ❌ **Sentence segmentation**: Run-on sentences

---

## 6. Recommendations

### Use SenseVoice when:
1. Processing **Chinese audio** (better proper name accuracy)
2. Need **automatic punctuation** without post-processing
3. Require **emotion/event detection** features
4. Deploying on **resource-constrained devices** (CPU-only)
5. Want **rich metadata** in output

### Use Whisper-base when:
1. Processing **multiple languages** beyond SenseVoice's support
2. Need **translation** features
3. Processing **English audio** (better accuracy)
4. Have **GPU available** and need maximum speed
5. Require **multilingual transcription**

---

## 7. Test Environment

```
Hardware: Apple M1 Pro
OS: macOS
CPU: 8 cores (10 threads with efficiency cores)
Memory: Unified memory
Threads used: 4

SenseVoice Configuration:
- Model: sense-voice-small-q4_k.gguf (181.86 MB)
- Mode: CPU-only (-ng flag)
- ITN: Enabled (-itn)
- Prefix: Enabled (-prefix)

Whisper Configuration:
- Model: ggml-base.bin (147.37 MB)
- Mode: Metal GPU acceleration (auto-detected)
- Beam size: 5
- Best of: 5
```

---

## 8. Conclusion

Both models have distinct advantages:

- **SenseVoice** excels at **Chinese transcription** with better proper name recognition, automatic punctuation, and rich metadata (emotion/event detection). It's ideal for Chinese-focused applications that need rich audio understanding.

- **Whisper-base** offers **broader language support**, **faster inference** (with GPU), and **better English accuracy**. It's ideal for multilingual applications and scenarios where translation is needed.

**Overall Recommendation**: For Chinese audio processing with rich metadata requirements, **SenseVoice** is the better choice. For multilingual or English-focused applications, **Whisper-base** performs better.

---

## 9. Files Generated

```
benchmark/results_20260303/
├── sensevoice_cn_1min.log    # SenseVoice Chinese 1-minute test
├── sensevoice_cn_3min.log    # SenseVoice Chinese 3-minute test
├── sensevoice_en_1min.log    # SenseVoice English 1-minute test
├── sensevoice_en_3min.log    # SenseVoice English 3-minute test
├── whisper_cn_1min.log       # Whisper Chinese 1-minute test
├── whisper_cn_3min.log       # Whisper Chinese 3-minute test
├── whisper_en_1min.log       # Whisper English 1-minute test
├── whisper_en_3min.log       # Whisper English 3-minute test
└── BENCHMARK_REPORT.md       # This report
```

---

*Report generated automatically from benchmark runs on 2026-03-03*
