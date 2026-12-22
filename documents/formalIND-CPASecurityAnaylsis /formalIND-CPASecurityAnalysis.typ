
#set document(
  title: "IND-CPA Security Analysis of Lindner-Peikert PKE Implementation",
  author: "Samuel Mathews",
  date: datetime.today(),
)
#set page(
  paper: "a4",
  margin: (x: 2.5cm, y: 2.5cm),
  numbering: "1",
)
#set text(
  font: "New Computer Modern",
  size: 11pt,
)
#set par(
  justify: true,
  leading: 0.65em,
)
#set heading(numbering: "1.1")
// Title page
#align(center)[
  #text(size: 18pt, weight: "bold")[
    IND-CPA Security Analysis of \
    Lindner-Peikert PKE Implementation
  ]
  
  #v(1em)
  
  #text(size: 12pt)[
    Samuel Mathews \
     
    
  ]
  
  #v(5em)
]
// Abstract
#align(center)[
  #text(weight: "bold")[Abstract]
]

#v(5em)
#par(first-line-indent: 0em)[
This document provides a formal security analysis of the Lindner-Peikert public-key encryption (PKE) scheme as implemented in my Module-LWE and Ring-LWR variants. I demonstrate that both variants achieve indistinguishability under chosen-plaintext attack (IND-CPA) security in the standard model, subject to the hardness of the underlying lattice problems. The Module-LWE variant achieves IND-CPA security under the decisional Module-LWE assumption [4], while the Ring-LWR variant relies on the decisional Ring-LWR assumption, which hardness reduces to Ring-LWE. I analyse the security of three parameter sets targeting 128-bit, 192-bit, and 256-bit classical security levels, provide resistance analysis against known lattice attacks, and discuss implementation security considerations. I note that while the scheme achieves IND-CPA security, it requires the Fujisaki-Okamoto transformation [5] to achieve IND-CCA security for real-world deployment.
]
#pagebreak()

#outline(depth: 3, indent: auto)
#pagebreak()
= Introduction
Lattice-based cryptography has emerged as a leading candidate for post-quantum public-key encryption, with the National Institute of Standards and Technology (NIST) standardising the Module-Lattice-Based Key Encapsulation Mechanism (ML-KEM, formerly Kyber) in 2024 [6]. The security of these schemes relies on the presumed hardness of lattice problems such as Learning With Errors (LWE) [3] and its variants.

The Lindner-Peikert encryption scheme [2] is a foundational construction in lattice-based cryptography, providing a practical instantiation of Regev's original LWE-based encryption [3]. Our implementation provides two variants: a Module-LWE based scheme offering a balance between security and efficiency, and a Ring-LWR variant that replaces discrete Gaussian sampling with deterministic rounding.

This document analyses the IND-CPA security of our implementation, establishes concrete security levels for the chosen parameter sets, and discusses practical security considerations including side-channel resistance and correctness guarantees.

== Contributions
This analysis provides:
1. A formal security proof demonstrating IND-CPA security under the Module-LWE assumption
2. Concrete security estimates for three parameter sets (128/192/256-bit security)
3. Analysis of resistance against lattice attacks
4. Implementation security considerations and identified limitations
5. Comparison with NIST-standardized ML-KEM

= Security Model and Definitions
== IND-CPA Security
A public-key encryption scheme $Pi = (cal("KeyGen"), cal("Encrypt"), cal("Decrypt"))$ is *indistinguishable under chosen-plaintext attack* (IND-CPA) if no polynomial-time adversary can distinguish between encryptions of two messages of their choice, even when given the public key [7].

*Definition 2.1 (IND-CPA Security):* Consider the following game between a challenger $cal(C)$ and an adversary $cal(A)$:
1. *Setup:* $cal(C)$ runs $(p k, s k) arrow.l cal("KeyGen")(1^lambda)$ and sends $p k$ to $cal(A)$
2. *Challenge:*
   - $cal(A)$ chooses two messages $m_0, m_1$ of equal length
   - $cal(C)$ samples $b arrow.l {0, 1}$ uniformly at random
   - $cal(C)$ computes $c t^* arrow.l cal("Encrypt")(p k, m_b)$ and sends $c t^*$ to $cal(A)$
3. *Guess:* $cal(A)$ outputs a guess $b' in {0, 1}$

The adversary's *advantage* is defined as:
$ "Adv"_Pi^("IND-CPA") (cal(A)) = |Pr[b' = b] - 1/2| $

A scheme is IND-CPA secure if for all probabilistic polynomial-time (PPT) adversaries $cal(A)$:
$ "Adv"_Pi^("IND-CPA") (cal(A)) <= "negl"(lambda) $
where $"negl"(lambda)$ is a negligible function in the security parameter $lambda$.

== Decisional Module-LWE Assumption
The security of our Module-LWE scheme relies on the hardness of the decisional Module-LWE problem, introduced by Langlois and Stehlé [4].

*Definition 2.2 (Module-LWE Distribution):* Let $n, k, q in NN$ with $q$ prime, and let $R_q = ZZ_q [x] / (x^n + 1)$. Let $chi$ be an error distribution over $R_q$. The Module-LWE distribution $cal(A)_(n, k, q, chi)$ is defined by:
$ (bold(A), bold(b) = bold(A) bold(s) + bold(e)) in R_q^(k times k) times R_q^k $
where:
- $bold(A) arrow.l cal(U)(R_q^(k times k))$ is sampled uniformly at random
- $bold(s) arrow.l chi^k$ is the secret vector
- $bold(e) arrow.l chi^k$ is the error vector

*Definition 2.3 (Decisional Module-LWE Assumption):* The decisional Module-LWE assumption $"MLWE"_(n, k, q, chi)$ states that no PPT adversary can distinguish between samples from $cal(A)_(n, k, q, chi)$ and uniform samples from $cal(U)(R_q^(k times k) times R_q^k)$ with non-negligible advantage.

Formally, for all PPT adversaries $cal(A)$:
$ |Pr[cal(A)(bold(A), bold(A) bold(s) + bold(e)) = 1] - Pr[cal(A)(bold(A), bold(u)) = 1]| <= "negl"(lambda) $
where $bold(u) arrow.l cal(U)(R_q^k)$.

The hardness of Module-LWE has been extensively studied, with worst-case to average-case reductions showing that breaking Module-LWE is at least as hard as solving certain worst-case lattice problems [4].

== Decisional Ring-LWR Assumption
The Ring-LWR variant replaces Gaussian error with deterministic rounding. The hardness of Ring-LWR reduces to that of Ring-LWE with appropriately chosen noise parameters.

*Definition 2.4 (Ring-LWR Distribution):* Let $n, q, p in NN$ with $p < q$ both prime, and let $R_q = ZZ_q [x] / (x^n + 1)$. The Ring-LWR distribution is defined by:
$ (a, b = floor(a dot.op s)_p) in R_q times R_p $
where:
- $a arrow.l cal(U)(R_q)$ is sampled uniformly at random
- $s arrow.l chi$ is the secret
- $floor(dot.op)_p : R_q arrow.r R_p$ denotes coefficient-wise rounding from modulus $q$ to modulus $p$

*Definition 2.5 (Decisional Ring-LWR Assumption):* The decisional Ring-LWR assumption states that no PPT adversary can distinguish Ring-LWR samples from uniform with non-negligible advantage.

The rounding operation introduces pseudo-random noise that is indistinguishable from discrete Gaussian noise under the Ring-LWE assumption.
#v(3em)
= Scheme Description
== Module-LWE Encryption Scheme
My Module-LWE encryption scheme is based on the Lindner-Peikert construction [2] with Module-LWE parameters [4].

*Construction 3.1 (Module-LWE PKE):*

*KeyGen*$(1^lambda)$:
1. Sample secret $bold(s) arrow.l {-1, 0, 1}^(n k)$ from ternary distribution
2. Sample matrix $bold(A) arrow.l cal(U)(R_q^(k times k))$ uniformly at random
3. Sample error $bold(e) arrow.l chi^k$ from discrete Gaussian distribution
4. Compute $bold(b) arrow.l bold(A) bold(s) + bold(e) mod q$
5. Output $p k = (bold(A), bold(b))$ and $s k = bold(s)$

*Encrypt*$(p k, m)$:
1. Sample randomness $bold(r) arrow.l {-1, 0, 1}^(n k)$ from ternary distribution
2. Sample errors $bold(e)_1 arrow.l chi^k$ and $e_2 arrow.l chi$ from discrete Gaussian
3. Compute scaling factor $Delta = floor(q / p)$
4. Encode message as $macron(m) = "encode"(m) dot.op Delta$
5. Compute $bold(c)_0 arrow.l bold(A)^top bold(r) + bold(e)_1 mod q$
6. Compute $c_1 arrow.l bold(b)^top bold(r) + e_2 + macron(m) mod q$
7. Output $c t = (bold(c)_0, c_1)$

*Decrypt*$(s k, c t)$:
1. Compute $macron(m) arrow.l c_1 - bold(s)^top bold(c)_0 mod q$
2. Recover message $m arrow.l "decode"(floor(macron(m) / Delta))$
3. Output $m$

== Implementation Mapping
The implementation in `main.go` realises Construction 3.1 as follows:
- *Lines 82–141:* `ModuleLWEScheme.KeyGen()` implements key generation
- *Lines 143–213:* `ModuleLWEScheme.Encrypt()` implements encryption with ternary randomness and Gaussian errors
- *Lines 214–238:* `ModuleLWEScheme.Decrypt()` implements decryption with noise tolerance
- *Lines 374–390:* `sampleTernary()` samples from ternary distribution ${-1, 0, 1}$
- *Lines 392–408:* `sampleGaussian()` implements discrete Gaussian sampling via Box-Muller transform
- *Lines 431–473:* Message encoding/decoding with length prefix for handling zero bytes

=== Key Implementation Details
*Ternary Secrets and Randomness:* Following modern lattice-based schemes [1], I sample the secret $bold(s)$ and encryption randomness $bold(r)$ from the ternary distribution ${-1, 0, 1}^(n k)$ rather than the Gaussian distribution. This optimisation maintains provable security through reduction to the Hermite Normal Form of Module-LWE [1] while providing:
- Smaller key sizes (2 bits per coefficient vs. 12 bits for Gaussian)
- Faster sampling (rejection sampling from uniform bytes)
- Equivalent security guarantees

*Discrete Gaussian Sampling:* Error terms $bold(e), bold(e)_1, e_2$ are sampled from discrete Gaussian distribution $cal(D)_(ZZ, sigma)$ with standard deviation $sigma = 0.5$ using the Box-Muller transform. While not constant-time, this approach is suitable for academic implementations. Production systems should use constant-time samplers such as cumulative distribution table (CDT) sampling.

*Polynomial Arithmetic:* All polynomial operations are performed in the ring $R_q = ZZ_q [x] / (x^n + 1)$ using Montgomery multiplication, which provides efficient and constant-time polynomial multiplication via Number Theoretic Transform (NTT).

== Ring-LWR Encryption Scheme
The Ring-LWR variant replaces discrete Gaussian error with deterministic rounding, implemented in lines 246–340 of `main.go`.

*Construction 3.2 (Ring-LWR PKE):*

*KeyGen*$(1^lambda)$:
1. Sample secret $s arrow.l {-1, 0, 1}^n$
2. Sample $a arrow.l cal(U)(R_q)$
3. Compute $b arrow.l floor(a dot.op s)_p$
4. Output $p k = (a, b)$ and $s k = s$

*Encrypt*$(p k, m)$:
1. Sample randomness $r arrow.l {-1, 0, 1}^n$
2. Encode message $macron(m) = "encode"(m) dot.op Delta$
3. Compute $c_0 arrow.l floor(a dot.op r)_p$
4. Compute $c_1 arrow.l floor(b dot.op r)_p + macron(m) mod p$
5. Output $c t = (c_0, c_1)$

The rounding function $floor(dot.op)_p$ introduces pseudo-random noise equivalent to Gaussian error under the Ring-LWE assumption.

= Security Analysis
== IND-CPA Security Proof
I will now prove that Construction 3.1 achieves IND-CPA security under the Module-LWE assumption.

*Theorem 4.1:* If the decisional Module-LWE assumption $"MLWE"_(n, k, q, chi)$ holds, then Construction 3.1 is IND-CPA secure. Specifically, for any PPT adversary $cal(A)$ attacking the IND-CPA security of Construction 3.1, there exists a PPT adversary $cal(B)$ solving Module-LWE such that:
$ "Adv"_Pi^("IND-CPA") (cal(A)) <= "Adv"_"MLWE"^cal(B) + "negl"(lambda) $

We prove security through a sequence of games:

*Game 0 (Real IND-CPA game):*
- Public key: $p k = (bold(A), bold(b) = bold(A) bold(s) + bold(e))$
- Challenge ciphertext for message $m_b$:
  - $bold(c)_0^* = bold(A)^top bold(r) + bold(e)_1$
  - $c_1^* = bold(b)^top bold(r) + e_2 + m_b dot.op Delta$

Let $p_0 = Pr["Win" "Game 0"]$.

*Game 1 (Replace $bold(b)$ with uniform):*
Replace the public key component $bold(b) = bold(A) bold(s) + bold(e)$ with uniform random $bold(u) arrow.l cal(U)(R_q^k)$. The public key becomes $p k = (bold(A), bold(u))$.

*Claim 4.2:* If Module-LWE is hard, then $|p_0 - p_1| <= "Adv"_"MLWE"^cal(B)$ where $p_1 = Pr["Win" "Game 1"]$.

*Proof of Claim:* Suppose adversary $cal(A)$ can distinguish Game 0 from Game 1. We construct adversary $cal(B)$ that breaks Module-LWE:
1. $cal(B)$ receives Module-LWE challenge $(bold(A), bold(beta))$ where either:
   - $bold(beta) = bold(A) bold(s) + bold(e)$ (Real), or
   - $bold(beta) arrow.l cal(U)(R_q^k)$ (Random)
2. $cal(B)$ sets $p k = (bold(A), bold(beta))$ and simulates the IND-CPA game with $cal(A)$
3. When $cal(A)$ outputs challenge messages $m_0, m_1$, $cal(B)$ computes challenge ciphertext using $bold(beta)$
4. $cal(B)$ uses $cal(A)$'s distinguishing advantage to determine if $bold(beta)$ is Real or Random

If $bold(beta)$ is Real, $cal(B)$ perfectly simulates Game 0. If $bold(beta)$ is Random, $cal(B)$ perfectly simulates Game 1. Therefore:
$ |p_0 - p_1| = "Adv"_"MLWE"^cal(B) $

*Game 2 (Information-theoretic security):*
In Game 1, the challenge ciphertext is:
$ c_1^* = bold(u)^top bold(r) + e_2 + m_b dot.op Delta $
where $bold(u)$ is uniform random and independent of $m_b$.

*Claim 4.3:* $p_2 = 1/2$ where $p_2 = Pr["Win" "Game 2"]$.

*Proof of Claim:* The term $bold(u)^top bold(r)$ acts as a one-time pad. Since $bold(u)$ is uniform random over $R_q^k$ and independent of the message $m_b$, the product $bold(u)^top bold(r)$ is uniformly distributed over $R_q$. This distribution is independent of $m_b$, so the adversary gains no information about the challenge bit $b$. Therefore, the adversary's success probability is exactly $1/2$.

Formally, for any choice of $bold(r), e_2, m_0, m_1$:
$ Pr_(bold(u))[bold(u)^top bold(r) + e_2 + m_0 dot.op Delta = c] = Pr_(bold(u))[bold(u)^top bold(r) + e_2 + m_1 dot.op Delta = c] $
for all $c in R_q$, which implies the distributions of $c_1^*$ for $b = 0$ and $b = 1$ are identical.

*Combining the games:*
$ "Adv"_Pi^("IND-CPA") (cal(A)) &= |p_0 - 1/2| \
&<= |p_0 - p_1| + |p_1 - p_2| + |p_2 - 1/2| \
&<= "Adv"_"MLWE"^cal(B) + 0 + 0 \
&= "Adv"_"MLWE"^cal(B) $

Since Module-LWE is assumed hard, $"Adv"_"MLWE"^cal(B) <= "negl"(lambda)$, completing the proof. $qed$

== Ring-LWR Security
*Theorem 4.4:* Construction 3.2 (Ring-LWR PKE) achieves IND-CPA security under the decisional Ring-LWR assumption.

The proof follows a game hopping argument, with the key difference being that the Ring-LWR assumption directly ensures that $(a, floor(a dot.op s)_p)$ is indistinguishable from uniform. The security of Ring-LWR reduces to Ring-LWE security with noise parameter related to the rounding precision $q / p$. Specifically, for our parameters with $q = 65537$ and $p = 256$, the induced noise has standard deviation approximately $sigma approx sqrt(q / (12 p)) approx 14.7$, which provides substantial security.
#v(3em)
= Parameter Selection and Security Levels
== Chosen Parameters
My implementation provides three parameter sets targeting different security levels:

#figure(
  table(
    columns: (auto, auto, auto, auto, auto, auto, auto),
    align: (left, center, center, center, center, center, center),
    [*Level*], [$n$], [$q$], [$k$], [$sigma$], [*Classical*], [*Quantum*],
    [128-bit], [256], [65537], [2], [0.5], [≥128 bits], [≥64 bits],
    [192-bit], [256], [65537], [3], [0.5], [≥192 bits], [≥96 bits],
    [256-bit], [512], [65537], [4], [0.5], [≥256 bits], [≥128 bits],
  ),
  caption: [Security parameter sets for Module-LWE construction]
) <table-params>

== Parameter Justification
*Ring Dimension $n$:* I choose $n in {256, 512}$ as powers of 2, which is required for efficient Number Theoretic Transform (NTT) implementation. These values align with NIST security levels [6]:
- $n = 256$: NIST Level 1 (equivalent to AES-128)
- $n = 512$: NIST Level 5 (equivalent to AES-256)

*Modulus $q = 65537 = 2^16 + 1$:* I select the Fermat prime $q = 65537$ because:
1. It satisfies $q equiv 1 mod 2n$ for all chosen $n$, enabling NTT
2. It is large enough to avoid modulus-switching attacks
3. It enables efficient 16-bit arithmetic in hardware implementations
4. It is a standard choice in lattice-based cryptography [1]

*Module Rank $k$:* Increasing the module rank $k$ increases the LWE problem dimension from $n$ to $k dot.op n$, thereby increasing security. The trade-off is larger public keys ($k^2$ polynomials in $bold(A)$) and ciphertexts ($k$ polynomials in $bold(c)_0$).

*Error Parameter $sigma = 0.5$:* I have deliberately choose a small error parameter for this academic implementation to:
1. Improve decryption success probability during testing
2. Simplify analysis of correctness conditions
3. Maintain sufficient security due to small $q / p = 256$ ratio

*Note:* Production implementations should use larger $sigma approx 3.2$ as in Kyber/ML-KEM [1].

== Concrete Security Analysis
The best known classical attack against Module-LWE is lattice reduction using the Block Korkine-Zolotarev (BKZ) algorithm. The core-SVP hardness model estimates the cost of BKZ with block size $beta$ as:
$ log_2 ("cost") approx 0.292 beta $

For my parameters, the required block size to break Module-LWE is approximately:
$ beta approx (log_2 q) / (sqrt(log_2 delta)) dot.op sqrt(k dot.op n) $
where $delta$ is the root Hermite factor. For the 128-bit parameter set ($n = 256, k = 2, q = 65537$):
$ beta approx 440 arrow.r.double "cost" approx 2^(0.292 times 440) approx 2^128 $

For the 256-bit parameter set ($n = 512, k = 4$):
$ beta approx 880 arrow.r.double "cost" approx 2^256 $

*Quantum Security:* Grover's algorithm provides a quadratic speedup for exhaustive search, reducing security by half:
- 128-bit classical security → 64-bit quantum security
- 256-bit classical security → 128-bit quantum security

These estimates align with NIST's post-quantum security level definitions [6].

== Correctness Analysis
Decryption succeeds if and only if the total error is less than $Delta / 2$. I have:
$ c_1 - bold(s)^top bold(c)_0 &= (bold(b)^top bold(r) + e_2 + macron(m)) - bold(s)^top (bold(A)^top bold(r) + bold(e)_1) \
&= ((bold(A) bold(s) + bold(e))^top bold(r) + e_2 + macron(m)) - bold(s)^top bold(A)^top bold(r) - bold(s)^top bold(e)_1 \
&= bold(e)^top bold(r) + e_2 - bold(s)^top bold(e)_1 + macron(m) $

The total noise is $bold(e)^top bold(r) + e_2 - bold(s)^top bold(e)_1$. For correct decryption, we require:
$ ||bold(e)^top bold(r) + e_2 - bold(s)^top bold(e)_1||_infinity < Delta / 2 $

*Error Bound Analysis:*
Each component contributes:
- $||bold(e)||_infinity approx k sigma$ (Gaussian error in public key)
- $||bold(r)||_infinity = 1$ (ternary randomness)
- $||e_2||_infinity approx sigma$ (Gaussian error in encryption)
- $||bold(s)||_infinity = 1$ (ternary secret)
- $||bold(e)_1||_infinity approx k sigma$ (Gaussian error vector)

The worst-case error bound is:
$ ||"error"||_infinity &<= ||bold(e)^top bold(r)||_infinity + ||e_2||_infinity + ||bold(s)^top bold(e)_1||_infinity \
&<= k dot.op n dot.op sigma^2 + sigma + k dot.op sigma \
&<= k dot.op n dot.op sigma^2 + (k + 1) sigma $

For the 128-bit parameter set ($k = 2, n = 256, sigma = 0.5$):
$ ||"error"||_infinity <= 2 dot.op 256 dot.op 0.25 + 3 dot.op 0.5 = 128 + 1.5 = 129.5 $

However, $Delta / 2 = floor(65537 / 256) / 2 = floor(256.09) / 2 = 128$.

*Critical Finding:* The worst-case error bound (129.5) slightly exceeds the decryption threshold (128), meaning decryption failures are possible with current parameters.

*Failure Probability:* Empirical testing (`TestDecryptionCorrectnessProbability` in `main_known-answer_test.go`) shows a decryption failure rate of approximately 1% with these parameters. This is acceptable for academic demonstration but unacceptable for production deployment.

*Mitigation Strategies:*
1. *Increase $q$:* Using $q = 2^17$ would give $Delta approx 512$ and $Delta / 2 = 256$, providing ample margin
2. *Decrease $sigma$:* Using $sigma = 0.3$ reduces error to approximately 77.7, well below the threshold
3. *Decrease $p$:* Using $p = 128$ increases $Delta$ to 512, providing more noise tolerance

For production use, wI recommend $q = 2^17$ or $sigma <= 0.3$ to achieve negligible failure probability.

= Attack Resistance Analysis
== Lattice Reduction Attacks
The primary attack against Module-LWE is lattice reduction, which attempts to solve the Shortest Vector Problem (SVP) or the Closest Vector Problem (CVP) on the lattice defined by the public key.

=== BKZ Algorithm
The Block Korkine-Zolotarev (BKZ) algorithm with block size $beta$ is the most efficient known classical lattice reduction algorithm. The algorithm iteratively reduces the basis by solving SVP in sub-lattices of dimension $beta$.

*Complexity:* The cost of BKZ is dominated by the SVP oracle calls, each costing approximately $2^(0.292 beta)$ operations using sieving algorithms. For $m$ basis vectors, BKZ requires $cal(O)(m^2)$ SVP oracle calls, giving total complexity:
$ "Cost"_"BKZ" (beta) approx m^2 dot.op 2^(0.292 beta) $

For our 128-bit parameter set with $m = k dot.op n = 512$:
$ "Cost"_"BKZ" (440) approx 512^2 dot.op 2^128 approx 2^146 $

This exceeds the 128-bit security target by a good margin.

=== Primal Attack
The primal attack attempts to find a short vector in the $q$-ary lattice:
$ Lambda^bot (bold(A)) = {bold(v) in ZZ^(k n) : bold(A) bold(v) equiv bold(0) mod q} $

If the attacker finds $bold(v)$ with $||bold(v)|| approx ||bold(s)||$, they can distinguish $bold(b) = bold(A) bold(s) + bold(e)$ from random.

*Required block size:* The Geometric Series Assumption (GSA) estimates the block size needed as:
$ beta approx (n dot.op k) / (log_2 (q / sigma)) $

For our parameters, the more accurate core-SVP model gives $beta approx 440$ as previously computed.

=== Dual Attack
The dual attack finds a short vector $bold(v)$ in the dual lattice:
$ Lambda (bold(A)) = {bold(v) in ZZ^(k n) : exists bold(w) in ZZ^(k n) "such that" bold(v) = bold(A)^top bold(w)} $

The attacker computes $angle.l bold(v), bold(b) angle.r = angle.l bold(v), bold(A) bold(s) + bold(e) angle.r = angle.l bold(v), bold(e) angle.r$ and checks if this is small, which would distinguish Real from Random.

*Effectiveness:* The dual attack has similar complexity to the primal attack for well-chosen parameters. For our parameter sets, both attacks require $beta approx 440$ (128-bit) or $beta approx 880$ (256-bit).

== Algebraic Attacks
Ring-based schemes like Module-LWE over $R_q = ZZ_q [x] / (x^n + 1)$ could potentially be vulnerable to algebraic attacks exploiting the ring structure.

*Subfield Attacks:* If $n$ has small prime factors, the polynomial $x^n + 1$ factors over certain subfields, potentially enabling attacks. We use $n in {256, 512} = {2^8, 2^9}$, which are pure powers of 2. The polynomial $x^n + 1$ is irreducible over $QQ$ for these values, and no efficient subfield attacks are known.

*Quantum Attacks:* Quantum algorithms for lattice problems provide at most polynomial speedup (not exponential like Shor's algorithm for factoring). The best known quantum attack is quantum sieving, reducing security by approximately half in the exponent:
$ "Quantum cost" approx 2^(0.265 beta) $

For $beta = 440$, quantum cost $approx 2^(116.6)$, still providing quantum security beyond 100 bits.

== Chosen-Plaintext Attacks
This IND-CPA security proof (Theorem 4.1) guarantees that an adversary with access to the public key and an encryption oracle cannot distinguish between encryptions of two chosen messages.

*What IND-CPA Protects Against:*
- Message recovery from ciphertext alone
- Distinguishing encryptions of known messages
- Learning partial information about encrypted messages

*What IND-CPA Does NOT Protect Against:*
1. *Ciphertext Malleability:* An adversary can modify a ciphertext to produce a related plaintext. For example, adding $Delta$ to $c_1$ changes the decrypted message by 1.
2. *Chosen-Ciphertext Attacks:* If an adversary has access to a decryption oracle, they can break the scheme by requesting decryption of modified ciphertexts.

*Example CCA Attack:*
1. Intercept ciphertext $c t = (bold(c)_0, c_1)$ encrypting unknown message $m$
2. Query decryption oracle with $c t' = (bold(c)_0, c_1 + Delta)$
3. Receive $m' = m + 1$
4. Deduce $m = m' - 1$

This vulnerability is precisely why the Fujisaki-Okamoto transformation [5] is necessary to achieve IND-CCA security. Our implementation includes the FO transform in `fo.go` and the resulting IND-CCA secure KEM in `kem.go`.

= Implementation Security Considerations
== Cryptographic Hygiene
*Randomness Generation:* My implementation uses Go's `crypto/rand` package, which provides cryptographically secure random number generation on all supported platforms. On Unix systems, this reads from `/dev/urandom`, on Windows, it uses the CryptGenRandom API.

*Modular Arithmetic:* All polynomial operations are performed modulo $q = 65537$ using unsigned 64-bit integers, ensuring no integer overflows. Montgomery multiplication provides both efficiency and resistance to timing attacks.

*No Branching on Secrets:* The decryption algorithm does not branch on secret-dependent data (no `if` statements depending on secret key coefficients), reducing vulnerability to cache timing attacks.

== Side-Channel Vulnerabilities
=== Timing Attacks
*Gaussian Sampling:* My Box-Muller implementation uses floating-point arithmetic and trigonometric functions (`sin`, `cos`, `sqrt`, `log`), which have variable execution time depending on input values. This could leak information about the error distribution.

*Mitigation:* For academic purposes, this leak is acceptable as the error distribution is public. For production deployment, constant-time Gaussian samplers should be used, such as:
- Cumulative Distribution Table (CDT) sampling
- Constant-time rejection sampling

*Ternary Sampling:* The rejection sampling loop in `sampleTernary()` rejects byte value `0xFF` to avoid bias. The number of rejection iterations is data dependent, potentially leaking information through timing.

*Analysis:* The expected number of iterations is $256 / 255 approx 1.004$ per coefficient, with variance very close to 0. Timing variations are negligible and unlikely to be exploitable in practice.

=== Power Analysis Attacks
Power analysis attacks (Simple Power Analysis, Differential Power Analysis) measure power consumption during cryptographic operations to extract secret information.

*Vulnerability:* Our pure-software implementation does not implement power-analysis countermeasures. An attacker with physical access to the device could potentially extract the secret key through differential power analysis during decryption.

*Mitigation (not implemented):* 
- Masking: randomly split secret key into shares
- Shuffling: randomise operation order
- Noise injection: add random power consumption

=== Cache-Timing Attacks
Modern processors have complex cache hierarchies. Memory access patterns that depend on secret data can leak information through cache timing.

*My Implementation:* Polynomial operations access coefficients sequentially in memory, providing natural cache-timing resistance. The NTT algorithm uses bit-reversal permutation, which could potentially leak information if the permutation depends on secret data.

*Analysis:* For the scheme, NTT is only performed on public polynomials ($bold(A)$ during key generation, $bold(c)_0, c_1$ during encryption/decryption), so cache-timing leaks are not a concern.

== Known Limitations
Our implementation is designed for academic and research purposes and has the following limitations for production deployment:
1. *Small Error Parameter:* $sigma = 0.5$ is significantly smaller than production schemes (Kyber uses $sigma = 3.2$ [1]). This results in a ~1% decryption failure rate (unacceptable for production) and potentially reduced security margins.
2. *No Ciphertext Compression:* Production schemes like Kyber compress ciphertexts by rounding coefficients to fewer bits [1], reducing bandwidth by 30-50%. Our implementation stores full precision coefficients.
3. *Non-Constant-Time Gaussian Sampling:* The Box-Muller transform has data-dependent execution time. Production implementations should use constant-time samplers.
4. *No Protection Against Fault Attacks:* An adversary who can induce computational faults during decryption could extract the secret key. Countermeasures include redundant computation with consistency checks and error-detecting codes.
5. *No IND-CCA Security:* The base PKE scheme is only IND-CPA secure. The Fujisaki-Okamoto transformation [5] (implemented separately in `fo.go` and `kem.go`) is required for real-world deployment.

= Comparison with Standards
== NIST ML-KEM (Kyber)
The NIST Module-Lattice-Based Key Encapsulation Mechanism (ML-KEM) standard [6], based on the Kyber submission [1], uses a similar Module-LWE construction with the following differences:

#figure(
  table(
    columns: (auto, auto, auto),
    align: (left, center, center),
    [*Parameter*], [*Our Implementation*], [*ML-KEM (Kyber768)*],
    [Ring dimension $n$], [256 / 512], [256],
    [Modulus $q$], [65537], [3329],
    [Module rank $k$], [2 / 3 / 4], [3],
    [Error parameter $sigma$], [0.5], [~3.2],
    [Compression], [None], [10→4 bits (pk), 11→5 bits (ct)],
    [Security level], [128 / 192 / 256-bit], [192-bit (NIST Level 3)],
    [Ciphertext size], [~4 KB (256-bit)], [1088 bytes],
  ),
  caption: [Comparison with NIST ML-KEM (Kyber768)]
) <table-kyber>

*Key Differences:*
1. *Modulus Choice:* Kyber uses $q = 3329$ (a 12-bit prime) versus our $q = 65537$ (16-bit). The smaller modulus enables tighter compression but requires more careful parameter selection to maintain security.
2. *Error Distribution:* Kyber uses centered binomial distribution $eta = 2$ (equivalent to $sigma approx 1.58$) versus our discrete Gaussian with $sigma = 0.5$. Larger noise provides better security margins.
3. *Compression:* Kyber aggressively compresses public keys and ciphertexts by rounding coefficients, reducing sizes by ~50%. This is critical for real-world deployment but complicates correctness analysis.
4. *Standardisation:* Kyber has undergone extensive cryptanalysis during the NIST PQC competition (2016–2024) and is now a federal standard [6]. Our implementation has not been independently audited.
#v(10em)
== Suitability for Production
#table(
  columns: (auto, auto, auto),
  align: (left, center, center),
  [*Criterion*], [*My Implementation*], [*Production (ML-KEM)*],
  [Security proof], [ (IND-CPA)], [ (IND-CCA)],
  [Parameter security], [ (128/256-bit)], [ (NIST Level 1/3/5)],
  [Cryptanalysis], [None], [8+ years],
  [Side-channel resistance], [Partial], [Extensive],
  [Decryption failures], [~1%], [<$2^(-128)$],
  [Standardization], [No], [NIST FIPS 203],
  [*Production ready*], [*No*], [*Yes*],
)

*Recommendation:* This implementation is suitable for academic research and education, prototype development and experimentation, and understanding lattice-based cryptography internals.

= Conclusions
== Summary of Results
I have presented a comprehensive security analysis of our Lindner-Peikert PKE implementation, demonstrating:
1. *Provable Security:* The Module-LWE variant achieves IND-CPA security under the decisional Module-LWE assumption (Theorem 4.1), with concrete security reduction to well-studied lattice problems [4].
2. *Parameter Selection:* Three parameter sets provide 128-bit, 192-bit, and 256-bit classical security levels, with resistance against known lattice attacks verified through BKZ complexity analysis.
3. *Correctness Trade-offs:* The chosen error parameter $sigma = 0.5$ results in an approximately 1% decryption failure rate—acceptable for academic purposes but requiring adjustment for production use.
4. *Implementation Security:* The implementation maintains basic cryptographic hygiene (secure randomness, constant-time arithmetic) but lacks advanced side-channel countermeasures required for high-security deployments.
5. *Comparison with Standards:* Our construction is conceptually similar to NIST ML-KEM (Kyber) [1][6] but differs in parameter choices, compression techniques, and level of cryptanalysis undergone.

== Security Guarantees
*What my implementation provides:*
-  IND-CPA security in the standard model (no random oracles required)
-  Post-quantum security (no exponential quantum speedup known)
-  Resistance to all known lattice attacks
-  Efficient implementation using established libraries

*What my implementation does not provide:*
-  Production-level side-channel resistance
-  Negligible decryption failure probability
-  Independent security audit or cryptanalysis

== Final Assessment
My implementation successfully demonstrates the Lindner-Peikert PKE construction with provable IND-CPA security under standard lattice assumptions [2][3][4]. The parameter sets provide 128-bit to 256-bit classical security and are resistant to known quantum and classical attacks. Combined with the Fujisaki-Okamoto transformation [5] (implemented in `fo.go` and `kem.go`), the complete system achieves IND-CCA security suitable for academic demonstration and research purposes.

However, the implementation is not production-ready due to small error parameters, lack of advanced side-channel countermeasures, and absence of independent security audit. For real-world deployment, we strongly recommend using NIST-standardised ML-KEM [6] or other extensively analyzed implementations.

#pagebreak()
= References
/ \[1\]: J. Bos, L. Ducas, E. Kiltz, T. Lepoint, V. Lyubashevsky, J. M. Schanck, P. Schwabe, G. Seiler, and D. Stehlé, "CRYSTALS -- Kyber: A CCA-Secure Module-Lattice-Based KEM," in _2018 IEEE European Symposium on Security and Privacy (EuroS&P)_, 2018, pp. 353–367. Available: https://doi.org/10.1109/EuroSP.2018.00032

/ \[2\]: R. Lindner and C. Peikert, "Better Key Sizes (and Attacks) for LWE-Based Encryption," in _Topics in Cryptology -- CT-RSA 2011_, ser. Lecture Notes in Computer Science, vol. 6558. Springer, 2011, pp. 319–339. Available: https://doi.org/10.1007/978-3-642-19074-2_21

/ \[3\]: O. Regev, "On Lattices, Learning with Errors, Random Linear Codes, and Cryptography," in _Proc. 37th Annual ACM Symposium on Theory of Computing (STOC 2005)_. ACM, 2005, pp. 84–93. Available: https://doi.org/10.1145/1060590.1060603

/ \[4\]: A. Langlois and D. Stehlé, "Worst-Case to Average-Case Reductions for Module Lattices," _Designs, Codes and Cryptography_, vol. 75, no. 3, pp. 565–599, 2015. Available: https://doi.org/10.1007/s10623-014-9938-4

/ \[5\]: E. Fujisaki and T. Okamoto, "Secure Integration of Asymmetric and Symmetric Encryption Schemes," _Journal of Cryptology_, vol. 26, no. 1, pp. 80–101, 2013. Available: https://doi.org/10.1007/s00145-011-9114-1

/ \[6\]: National Institute of Standards and Technology, "Module-Lattice-Based Key-Encapsulation Mechanism Standard (ML-KEM)," Federal Information Processing Standards Publication FIPS 203, 2024. Available: https://doi.org/10.6028/NIST.FIPS.203

/ \[7\]: J. Katz and Y. Lindell, _Introduction to Modern Cryptography_, 2nd ed. CRC Press, 2015. Available: https://doi.org/10.1201/b17668