= Performance Analysis: Regev PKE Implementation

== 1. Introduction
This document analyses the performance of my  proof-of-concept Regev PKE implementation in Go. The analysis is based on benchmark tests conducted using the Go testing framework.


The primary goals are to:
- Measure the execution time (latency) of `KeyGen`, `EncryptMessage`, and `DecryptMessage`.
- Analyse the memory allocation (space complexity) for each operation.
- Evaluate how performance scales as the security parameter $N$ (lattice dimension) increases.

== 2. Benchmark Environment
The benchmarks were executed on the following system:
- *CPU:* AMD Ryzen 7 5700U with Radeon Graphics
- *OS:* Linux - Ubuntu
- *Architecture:* amd64
- *Package:* `PKEProofOfConcept`

== 3. Benchmark Results: Scaling
The most critical data comes from the scaling benchmarks, which show how the implementation performs as the dimension $N$ is doubled.

#table(
  columns: (auto, auto, auto, auto, auto),
  inset: 10pt,
  align: (left, right, right, right, right),
  [*Operation*], [*N*], [*Time (ns/op)*], [*Memory (B/op)*], [*Allocs (allocs/op)*],

  [KeyGen], [64], [1,228,850], [677,690], [33,600],
  [KeyGen], [128], [4,858,855], [2,665,382], [132,717],
  [KeyGen], [256], [19,926,434], [10,573,385], [527,565],

  table.hline(),

  [Encrypt], [64], [34,259,055], [9,011,816], [990,869],
  [Encrypt], [128], [132,679,080], [32,754,120], [3,843,957],
  [Encrypt], [256], [532,870,098], [118,059,024], [14,277,653],

  table.hline(),

  [Decrypt], [64], [1,508,353], [946,273], [44,133],
  [Decrypt], [128], [2,918,564], [1,863,772], [87,141],
  [Decrypt], [256], [5,953,137], [3,698,786], [173,157],
)

#pagebreak()
== 4. Detailed Analysis

=== 4.1. Key Generation (`BenchmarkScalingKeyGen`)

*Raw Benchmark Output:*
```text
BenchmarkScalingKeyGen/N=64-16      926       1228850 ns/op     677690 B/op     33600 allocs/op
BenchmarkScalingKeyGen/N=128-16     244       4858855 ns/op     2665382 B/op    132717 allocs/op
BenchmarkScalingKeyGen/N=256-16      62       19926434 ns/op    10573385 B/op   527565 allocs/op
```

- *Time:*
  - N=64 $->$ 128: $4,858,855 / 1,228,850 approx$ *3.95 *
  - N=128 $->$ 256: $19,926,434 / 4,858,855 approx$ *4.10*

- *Memory:*
  - N=64 $->$ 128: $2,665,382 / 677,690 approx$ *3.93 *
  - N=128 $->$ 256: $10,573,385 / 2,665,382 approx$ *3.97*

*Analysis:* Both time and memory scale by approximately $4 times$ when $N$ is doubled. This is consistent with an $O(N^2)$ complexity, as expected from generating and storing the public matrix $A$ (which has $m times N = 2N times N = 2N^2$ elements).

=== 4.2. Encryption (`BenchmarkScalingEncrypt`)

*Raw Benchmark Output:*
```text
BenchmarkScalingEncrypt/N=64-16      34      34259055 ns/op    9011816 B/op     990869 allocs/op
BenchmarkScalingEncrypt/N=128-16      8      132679080 ns/op   32754120 B/op    3843957 allocs/op
BenchmarkScalingEncrypt/N=256-16      2      532870098 ns/op   118059024 B/op   14277653 allocs/op
```

- *Time:*
  - N=64 $->$ 128: $132,679,080 / 34,259,055 approx$ *3.87 *
  - N=128 $->$ 256: $532,870,098 / 132,679,080 approx$ *4.02 *

- *Memory:*
  - N=64 $->$ 128: $32,754,120 / 9,011,816 approx$ *3.63 *
  - N=128 $->$ 256: $118,059,024 / 32,754,120 approx$ *3.60 *

*Analysis:* Encryption time and memory scales quadratically ($O(N^2)$). This is a significant bottleneck. The $O(N^2)$ complexity comes from the $A^T times r$ computation within the `Encrypt` function (a matrix-vector product), which is executed for every single bit of the message. The number of memory allocations is also extremely high, which suggests inefficiency.

=== 4.3. Decryption (`BenchmarkScalingDecrypt`)

*Raw Benchmark Output:*
```text
BenchmarkScalingDecrypt/N=64-16     786       1508353 ns/op     946273 B/op     44133 allocs/op
BenchmarkScalingDecrypt/N=128-16    404       2918564 ns/op     1863772 B/op    87141 allocs/op
BenchmarkScalingDecrypt/N=256-16    205       5953137 ns/op     3698786 B/op    173157 allocs/op
```

- *Time:*
  - N=64 $->$ 128: $2,918,564 / 1,508,353 approx$ *1.93 *
  - N=128 $->$ 256: $5,953,137 / 2,918,564 approx$ *2.04 *

- *Memory:*
  - N=64 $->$ 128: $1,863,772 / 946,273 approx$ *1.97 *
  - N=128 $->$ 256: $3,698,786 / 1,863,772 approx$ *1.98 *

*Analysis:* Decryption time and memory scale by approximately $2 times$ when $N$ is doubled. This demonstrates a linear $O(N)$ complexity, which is excellent for this use case. The cost is dominated by the $N$-dimensional inner product $angle.l c_1, s angle.r$ for each bit.


== 5. Conclusion
The performance of this Regev PKE is dominated by its quadratic ($O(N^2)$) complexity for key generation and, most importantly, encryption.

- Decryption is highly efficient, scaling linearly ($O(N)$).
- Key Generation and Encryption are slow and memory-intensive, scaling quadratically ($O(N^2)$).

This quadratic scaling makes the scheme impractical for large security parameters. A public key with $N=256$ already requires over 10 MB, and encrypting a short 25-character message takes over 500ms and allocates over 118 MB of memory.

This analysis provides a clear motivation for moving to LWE variants like Ring-LWE, which are designed to solve this problem. R-LWE reduces complexities from $O(N^2)$ to $O(N log N)$ by leveraging polynomial algebraic structures, leading to significantly smaller keys and faster operations.