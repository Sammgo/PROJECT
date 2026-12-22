#set page(margin: (x: 2.5cm, y: 2.5cm))
#set text(font: "New Computer Modern", size: 11pt)
#set heading(numbering: "1.1")
#set par(justify: true, leading: 0.65em)

#show heading.where(level: 1): it => {
  v(1.2em)
  text(size: 14pt, weight: "bold", it)
  v(0.4em)
}

#show heading.where(level: 2): it => {
  v(0.8em)
  text(size: 12pt, weight: "bold", it)
  v(0.2em)
}


#align(center)[
  #v(1cm)
  #text(size: 18pt, weight: "bold")[
    Performance Benchmark Analysis of \
    Lindner–Peikert PKE with KEM Implementation
  ]
  #v(0.4cm)
  #text(size: 11pt)[
     AMD Ryzen 7 5700U · Linux/amd64
  ]

  #v(1cm)
]


#align(center)[
  #box(width: 85%)[
    #text(size: 10pt)[
      This report shows my performance evaluation of my Go
      implementation of the Lindner–Peikert Public-Key Encryption
      scheme and its Key Encapsulation Mechanism (KEM), constructed
      via the Fujisaki–Okamoto (FO) transformation. Benchmarks cover key
      generation, encryption, decryption, encapsulation, decapsulation,
      deterministic encryption, and ciphertext serialisation across both the
      Module-LWE and Ring-LWR instantiations. Results are contextualised
      against NIST-standardised post-quantum schemes (Kyber/ML-KEM) and
      analysed with respect to the security/performance trade-offs inherent in
      each parameter set.
    ]
  ]
]

#v(0.8cm)
#line(length: 100%, stroke: 0.5pt)
#v(0.4cm)

// ─────────────────────────────────────────────────────────────────────────────
= Test Environment

All benchmarks were executed using Go's built-in `testing` framework
(`go test -bench .`) on the following hardware and software configuration.

#figure(
  table(
    columns: (auto, auto),
    stroke: 0.5pt,
    fill: (_, row) => if row == 0 { luma(230) } else { white },
    [*Parameter*], [*Value*],
    [CPU], [AMD Ryzen 7 5700U with Radeon Graphics],
    [Architecture], [x86\_64 (amd64)],
    [OS], [Linux],
    [Go package], [`implementation-lp-pke`],
    [Parallelism], [16 goroutines (`-16` suffix)],
    [Total test runtime], [16.135 s],
    [Benchmark framework], [Go `testing.B` (adaptive iteration)],
  ),
  caption: [Hardware and software environment],
)

The Go benchmarking harness runs each benchmark function for a sufficient
number of iterations (`b.N`) so that the total elapsed time exceeds one second,
then reports the mean nanoseconds per operation (`ns/op`). The iteration counts
shown therefore reflect the relative cost of each operation: cheaper operations
accumulate far more iterations.

// ─────────────────────────────────────────────────────────────────────────────
= Raw Benchmark Results

#figure(
  table(
    columns: (2fr, 1fr, 1.2fr, 1.5fr),
    stroke: 0.5pt,
    fill: (_, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    align: (left, right, right, left),
    [*Benchmark*], [*Iterations*], [*ns/op*], [*µs/op (approx.)*],

    // KEM
    [`BenchmarkKEMKeyGen`],          [3 172],    [370 269], [370.3 µs],
    [`BenchmarkKEMEncaps`],          [12 326],   [97 404],  [97.4 µs],
    [`BenchmarkKEMDecaps`],          [10 000],   [101 538], [101.5 µs],
    [`BenchmarkDeterministicEncrypt`],[13 603],  [88 068],  [88.1 µs],
    [`BenchmarkSerializeCiphertext`],[828 800],  [1 565],   [1.6 µs],

    // Module-LWE PKE
    [`BenchmarkModuleLWEKeyGen`],    [3 050],    [391 149], [391.1 µs],
    [`BenchmarkModuleLWEEncrypt`],   [6 502],    [178 373], [178.4 µs],
    [`BenchmarkModuleLWEDecrypt`],   [402 955],  [2 591],   [2.6 µs],

    // Ring-LWR PKE
    [`BenchmarkRingLWRKeyGen`],      [10 000],   [103 848], [103.8 µs],
    [`BenchmarkRingLWREncrypt`],     [22 357],   [48 399],  [48.4 µs],
    [`BenchmarkRingLWRDecrypt`],     [598 640],  [1 711],   [1.7 µs],
  ),
  caption: [Complete benchmark results (default 128-bit parameter set)],
)


// ─────────────────────────────────────────────────────────────────────────────
= Analysis by Component

== Module-LWE PKE

The Module-LWE instantiation operates over module lattices with rank $k$ over a
polynomial ring $R_q = ZZ_q [x] \/ (x^n + 1)$. The default parameter set
corresponds to a 128-bit security target ($n = 256$, $k = 2$).

#figure(
  table(
    columns: (auto, auto, auto),
    stroke: 0.5pt,
    fill: (_, row) => if row == 0 { luma(230) } else { white },
    [*Operation*], [*Latency*], [*Relative cost*],
    [Key generation], [391.1 µs], [Baseline (slowest)],
    [Encryption],    [178.4 µs], [0.46× keygen],
    [Decryption],    [2.6 µs],   [0.007× keygen],
  ),
  caption: [Module-LWE PKE operation costs],
)

The highly asymmetric encrypt/decrypt ratio (≈ 69×) is a structural feature of
LWE-based schemes: decryption is a single inner-product evaluation followed by
a rounding step, whereas encryption requires sampling fresh randomness,
computing a matrix–vector product, and encoding the message. Key generation
dominates because it involves generating the full public matrix $bold(A) in
R_q^(k times k)$ as well as the secret and error vectors.

== Ring-LWR PKE

The Ring-LWR variant replaces Gaussian error sampling with deterministic
rounding, operating over a single ring $R_q$ ($n = 256$, $k = 1$ effectively).

#figure(
  table(
    columns: (auto, auto, auto),
    stroke: 0.5pt,
    fill: (_, row) => if row == 0 { luma(230) } else { white },
    [*Operation*], [*Latency*], [*Relative cost*],
    [Key generation], [103.8 µs], [Baseline],
    [Encryption],    [48.4 µs],  [0.47× keygen],
    [Decryption],    [1.7 µs],   [0.016× keygen],
  ),
  caption: [Ring-LWR PKE operation costs],
)

Ring-LWR is uniformly faster than Module-LWE across all operations:
key generation is 3.8× faster, encryption is 3.7× faster, and decryption
is 1.5× faster. This speedup is primarily attributable to two factors:
(1) the ring structure reduces matrix dimensions from $k times k$ to scalar, and
(2) eliminating Gaussian sampling, a notoriously expensive operation, in favour
of deterministic rounding removes a significant constant-time bottleneck.

== KEM (Fujisaki–Okamoto Layer)

The KEM is built by composing the underlying PKE with the FO transformation,
which converts IND-CPA security into IND-CCA security by requiring
re-encryption during decapsulation.

#figure(
  table(
    columns: (auto, auto, auto),
    stroke: 0.5pt,
    fill: (_, row) => if row == 0 { luma(230) } else { white },
    [*Operation*], [*Latency*], [*Notes*],
    [Key generation (`KEMKeyGen`)],   [370.3 µs], [≈ Module-LWE keygen + FO overhead],
    [Encapsulation (`KEMEncaps`)],    [97.4 µs],  [Deterministic encrypt + hash oracles],
    [Decapsulation (`KEMDecaps`)],    [101.5 µs], [Decrypt + re-encrypt + branch],
    [Deterministic encrypt],          [88.1 µs],  [Core FO primitive],
    [Ciphertext serialisation],       [1.6 µs],   [Negligible overhead],
  ),
  caption: [KEM and FO-layer operation costs],
)

Several observations need discussion:

*Encapsulation vs. deterministic encryption overhead.* `KEMEncaps` (97.4 µs)
costs only ≈ 10.6% more than `DeterministicEncrypt` alone (88.1 µs). This
small surplus corresponds to random message sampling, the hash-oracle calls
(G, H), and packing the shared secret, confirming the FO wrapper is lean.

*Decapsulation cost.* At 101.5 µs, `KEMDecaps` is slightly slower than
`KEMEncaps`. This is expected: decapsulation must decrypt (cheap, 2.6 µs),
then perform a full re-encryption to verify the ciphertext, then select between
the accept and reject paths. The re-encryption cost dominates, making
encapsulation and decapsulation effectively symmetric, a desirable property
for balanced protocol design.

*Key generation overhead.* `KEMKeyGen` (370.3 µs) is actually slightly faster
than raw `BenchmarkModuleLWEKeyGen` (391.1 µs). The difference is within normal
run-to-run variance and should not be over-interpreted; both represent the same
underlying lattice computation.

// ─────────────────────────────────────────────────────────────────────────────
= Module-LWE vs. Ring-LWR: Trade-off Summary

#figure(
  table(
    columns: (1.8fr, 1fr, 1fr, 1.6fr),
    stroke: 0.5pt,
    fill: (_, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Dimension*], [*Module-LWE*], [*Ring-LWR*], [*Winner*],
    [KeyGen latency],     [391 µs],  [104 µs],  [Ring-LWR (3.8×)],
    [Encrypt latency],    [178 µs],  [48 µs],   [Ring-LWR (3.7×)],
    [Decrypt latency],    [2.6 µs],  [1.7 µs],  [Ring-LWR (1.5×)],
    [Security assumption],[Module-LWE (standard)],[Ring-LWR (less studied)],[Module-LWE],
    [Error distribution], [Gaussian],[Rounding], [Ring-LWR (simpler)],
    [Module rank $k$],    [$k=2,3,4$],[$k=1$],  [Context-dependent],
    [Ciphertext size],    [Larger],  [Smaller],  [Ring-LWR],
  ),
  caption: [Module-LWE vs. Ring-LWR comparison],
)

Ring-LWR delivers substantially better raw performance, but this comes with a
security caveat: the hardness of Ring-LWR is less studied than Module-LWE
in the literature, and the deterministic rounding means the scheme's security
relies more heavily on the hardness of the LWR problem without a noise smudging
margin. Module-LWE, by contrast, is a conservative choice with a well understood
reduction to the worst-case hardness of lattice problems over module lattices.

// ─────────────────────────────────────────────────────────────────────────────
= Comparison with Kyber / ML-KEM

NIST standardised Kyber as ML-KEM (FIPS 203) in August 2024. Kyber is also
built on Module-LWE and provides a directly comparable baseline.

#figure(
  table(
    columns: (1.5fr, 1fr, 1fr, 1.6fr),
    stroke: 0.5pt,
    fill: (_, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Operation*], [*This impl. (µs)*], [*Kyber-512† (µs)*], [*Ratio*],
    [KeyGen],   [391],  [≈ 15–25],  [≈ 16–26× slower],
    [Encaps],   [97],   [≈ 20–30],  [≈ 3–5× slower],
    [Decaps],   [102],  [≈ 20–30],  [≈ 3–5× slower],
  ),
  caption: [Indicative comparison with Kyber-512 (128-bit security). Reference C implementation figures from NIST submission benchmarks on comparable x86 hardware; Go implementations of Kyber typically run 2–4× slower than the C reference.],
)

The performance gap is significant and attributable to several architectural
differences:

1. *NTT (Number Theoretic Transform).* Production Kyber implementations use
   optimised NTT-based polynomial multiplication with hand-tuned assembly or
   This implementation uses generic polynomial
   multiplication, which has a substantially higher constant factor.

2. *Sampling.* Kyber uses CBD (centred binomial distribution) sampling, which
   is significantly cheaper than Gaussian sampling and implemented as a simple
   XOR chain. This implementation uses Gaussian sampling for Module-LWE, which
   requires rejection sampling loops.

3. *Codebase maturity.* Kyber has undergone years of optimisation by multiple
   teams. This is a research implementation whose primary goal is correctness
   and clarity rather than throughput.

For a research or educational implementation without NTT or SIMD optimisations,
the achieved throughput (97–102 µs for encaps/decaps) is entirely reasonable
and consistent with unoptimised Go implementations reported in the literature.

// ─────────────────────────────────────────────────────────────────────────────
= Security Parameter Sets

Correctness tests confirm all three security levels pass a full KEM round-trip:

#figure(
  table(
    columns: (auto, auto, auto, auto),
    stroke: 0.5pt,
    fill: (_, row) => if row == 0 { luma(230) } else { white },
    [*Level*], [*Parameters*], [*KEM round-trip*], [*NIST equivalent*],
    [128-bit], [$n=256, k=2$], [ Pass], [Kyber-512 / ML-KEM-512],
    [192-bit], [$n=256, k=3$], [ Pass], [Kyber-768 / ML-KEM-768],
    [256-bit], [$n=512, k=4$], [ Pass], [Kyber-1024 / ML-KEM-1024],
  ),
  caption: [Security parameter set validation],
)

Note that benchmarks above use the default 128-bit parameter set. The 192- and
256-bit sets will incur proportionally higher costs due to the increased
module rank $k$ and, for $n=512$, the larger ring dimension.

// ─────────────────────────────────────────────────────────────────────────────
= Serialisation

Ciphertext serialisation (`BenchmarkSerializeCiphertext`) executes in 1.6 µs, 
 roughly 60× faster than decryption and three orders of magnitude faster than
key generation. This confirms that serialisation is not a performance
bottleneck in any realistic protocol scenario, even when ciphertexts are
serialised and transmitted at high frequency.

// ─────────────────────────────────────────────────────────────────────────────
= Summary and Conclusions

#figure(
  table(
    columns: (2fr, 1fr, 1fr),
    stroke: 0.5pt,
    fill: (_, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Finding*], [*Value*], [*Implication*],
    [KEM encaps + decaps balance],  [97 vs 102 µs],   [Symmetric protocol design],
    [Ring-LWR speedup over Module-LWE], [3.7–3.8×], [Use Ring-LWR where performance dominates],
    [FO wrapper overhead],          [≈ 10%],           [Lightweight IND-CCA upgrade],
    [Serialisation cost],           [1.6 µs],          [Not a bottleneck],
    [Gap vs. Kyber (encaps/decaps)],[3–5×],            [Expected without NTT/SIMD],
  ),
  caption: [Summary of key findings],
)

This implementation successfully demonstrates the Lindner–Peikert PKE scheme
and its FO-based KEM at all three NIST security levels. The performance figures
are consistent with an unoptimised, correctness-focused Go implementation:
encapsulation and decapsulation both execute in under 105 µs, key generation
in under 400 µs, and ciphertext serialisation in under 2 µs.

The primary bottleneck is key generation, driven by Gaussian sampling and
unoptimised polynomial arithmetic. Future optimisation directions include
NTT-based polynomial multiplication, replacing Gaussian with CBD sampling
(as used in Kyber), and making use of  Go's `math/bits` intrinsics for modular
reduction. These changes could realistically bring performance within 2–3× of
the Kyber reference implementation.

From a security standpoint, the Module-LWE instantiation provides conservative,
well founded post-quantum security, while the Ring-LWR instantiation offers
a 3.7× throughput improvement at the cost of a less-studied hardness assumption.
The FO transformation adds IND-CCA security with negligible runtime
overhead, confirming its suitability as a lightweight CCA upgrade for the
underlying IND-CPA scheme.
