#set page(
  paper: "a4",
  margin: (x: 2.5cm, y: 2.5cm),
)

#set text(
  font: "New Computer Modern",
  size: 11pt,
)

#set par(
  justify: true,
  leading: 0.65em,
)

#set heading(numbering: "1.")

#align(center)[
  #text(size: 18pt, weight: "bold")[
    LWE Variant Comparison Report
  ]

  #v(1em)


]

#v(2em)

= Abstract

This report examines variants of the Learning with Errors (LWE) problem used in post-quantum cryptography: standard LWE, Ring-LWE, Module-LWE, Binary-LWE, Learning with Rounding (LWR), and Ring-LWR. Each variant offers different advantages between security, efficiency, and implementation complexity. I will analyse their mathematical foundations, security assumptions, and practical applications.
= Introduction

Lattice-based cryptography is one of the leading options for post-quantum security. The Learning with Errors problem, introduced by Regev in 2005 [1] provides a solid foundation for building cryptographic schemes that resist quantum attacks. However, the original LWE suffers from impractically large key sizes and slow operations, which is the motivation for this comparision report.

Understanding these variants is vital for working in post-quantum cryptography. This report compares six major LWE variants, examining how they balance security guarantees against practical performance requirements.

= Standard Learning with Errors (LWE)

== Problem Definition

The LWE problem asks us to distinguish between two types of samples. Given pairs $(bold(a), b)$ where $bold(a)$ is a random vector in $ZZ_q^n$ and $b$ is either:
- $b = angle.l bold(a), bold(s) angle.r + e mod q$ (LWE sample), or
- completely random (uniform sample)

Here $bold(s)$ is a secret vector and $e$ is a small error from a distribution like discrete Gaussian. The search version asks to recover $bold(s)$ given multiple LWE samples.

== Security Foundation

Regev proved that solving LWE is at least as hard as solving worst-case lattice problems like the Shortest Vector Problem (SVP) [1]. This means if you can break LWE efficiently, you can solve hard lattice problems. This worst-case to average-case reduction is what makes LWE attractive from a security perspective.

== Characteristics

The main advantage of standard LWE is its strong security foundation with no reliance on algebraic structure that could be exploited. However, it comes with drawbacks. Public keys require $O(n^2)$ storage, which translates to roughly 1 MB for 128-bit security. The matrix operations are computationally expensive, making standard LWE impractical for most real-world applications.

Despite these limitations, standard LWE remains important as the basis option and serves as the theoretical foundation for all other variants.

= Ring Learning with Errors (Ring-LWE)

== Problem Definition

Ring-LWE restricts the problem to polynomial rings, typically $R = ZZ[x] / f(x)$ where $f(x)$ is a cyclotomic polynomial of degree $n$. Could look like $(a, b = a dot.circle s + e)$ where $a, s, e$ are polynomials in $R_q = R slash q R$, and $dot.circle$ represents polynomial multiplication modulo $f(x)$.

== Security and Efficiency

Lyubashevsky, Peikert, and Regev showed that Ring-LWE has worst-case to average-case reductions from ideal lattice problems [2]. While ideal lattices are more structured than general lattices, research haven't found attacks that exploit this structure effectively.

The advantage of Ring-LWE is efficiency. Key sizes drop from megabytes to just a few kilobytes, and operations become much faster thanks to the Number Theoretic Transform (NTT), which enables $O(n log n)$ polynomial multiplication.

== Practical Considerations

Ring-LWE is well deployed in real systems. It forms the basis for many NIST post-quantum candidates and is used in homomorphic encryption schemes. The main concern is whether ideal lattice problems might be easier than general lattice problems, though no evidence of this has occured yet.


= Module Learning with Errors (Module-LWE)

== Problem Definition

Module-LWE generalises both LWE and Ring-LWE by working with modules over polynomial rings. For a polynomial ring $R$ and module rank $d$, samples are $(bold(a), b = angle.l bold(a), bold(s) angle.r + e)$ where $bold(a), bold(s) in R_q^d$ and $e in R_q$.

When $d = 1$, this is Ring-LWE. When $d = n$ and $R = ZZ$, this is standard LWE. In between, we get a flexible middle ground.

== The Goldilocks Solution

Module-LWE provides what many consider the best advantage to disadvantage ratio. Langlois and Stehlé showed it has security reductions from module lattice problems [3], which are more structured than general lattices but less restrictive than ideal lattices.

The key advantage is flexibility. By adjusting the module rank $d$, you can tune the security-efficiency trade-off. Want more security? Increase $d$. Need better performance? Decrease $d$. This flexibility is why NIST selected Module-LWE schemes for standardisation.

== Real World Deployment

Module-LWE is one of the NIST-selected algorithms CRYSTALS-Kyber (key encapsulation) and CRYSTALS-Dilithium (digital signatures). This reflects the cryptographic community's confidence that Module-LWE has the right balance for practical post-quantum cryptography.

= Binary-LWE

== Problem Definition and Motivation

Binary-LWE restricts the secret to binary vectors: $bold(s) in {0,1}^n$. This variant emerged from practical needs in fully homomorphic encryption, where small secrets help control noise during operations.

== Security and advantage/disadvantages

Micciancio proved that Binary-LWE is at least as hard as standard LWE [4], though the reduction requires more samples. Later work by Brakerski et al showed hardness under classical reductions.

The downside is that binary secrets make the problem easier to attack using methods which combine lattice reduction with meet-in-the-middle techniques. This means you need larger parameters to achieve the same security level as standard LWE.

== Applications

Binary-LWE is useful in homomorphic encryption libraries like HElib and Microsoft SEAL, where the smaller secret representation reduces ciphertext expansion and simplifies certain operations.

= Learning with Rounding (LWR)

== Problem Definition

Learning with Rounding (LWR) was introduced by Banerjee, Peikert, and Rosen as a deterministic variant of LWE [5]. Instead of adding random error, LWR uses rounding to create pseudorandomness. Samples take the form $(bold(a), b)$ where $bold(a) in ZZ_q^n$ and $b$ is computed by rounding the inner product $angle.l bold(a), bold(s) angle.r$ from modulus $q$ down to a smaller modulus $p$. The rounding operation replaces the explicit error term with deterministic noise.

== Security and Trade-offs

Banerjee et al. proved that LWR is pseudorandom assuming the hardness of LWE [5]. The reduction shows that if you can distinguish LWR samples from random, you can solve LWE. The main advantage is that no error sampling is needed, avoiding complexity and potential side-channel vulnerabilities of discrete Gaussian sampling. However, LWR requires larger moduli than LWE for comparable security since the rounding operation provides less noise than sampled errors. The deterministic nature means smaller ciphertext sizes but requires more careful parameter selection.

== Practical Applications

LWR appears in several post-quantum schemes where its deterministic nature is valuable. It's used in the Saber key encapsulation mechanism, which was a NIST finalist. The absence of error sampling makes implementations simpler and potentially more resistant to timing attacks, which is attractive for embedded systems and constrained devices.
#pagebreak()
= Ring Learning with Rounding (Ring-LWR)

== Problem Definition

Ring-LWR combines the structural efficiency of Ring-LWE with the deterministic approach of LWR. Samples take the form $(a, b)$ where $a$ is a polynomial in $R_q = ZZ[x] / f(x)$ and $b$ is computed by rounding the polynomial product $a dot.circle s$ from modulus $q$ down to modulus $p$. This combines the compact representation of ring-based problems with the deterministic noise of rounding.

== Security and Trade-offs

Alwen et al. extended the LWR hardness results to the ring setting [6], showing reductions from Ring-LWE. Ring-LWR achieves the small key sizes and fast NTT-based operations of Ring-LWE while getting rid of error sampling overhead. However, it has both the ideal lattice structure concerns of Ring-LWE and the larger modulus requirements of LWR. The combination makes it suitable for resource constrained environments where both bandwidth and computational power are limited.

== Practical Applications

The Saber key encapsulation mechanism uses Module-LWR, a generalisation of Ring-LWR, and was selected as a NIST alternate candidate. Its performance characteristics and implementation simplicity made it competitive with other schemes.


= Comparative Analysis

This section provides a direct comparison of the six LWE variants across key dimensions: security foundations, computational efficiency, and practical deployment characteristics.

== Security Comparison

#figure(
  table(
    columns: (auto, auto, auto, auto),
    align: (left, left, left, left),
    table.header(
      [*Variant*], [*Security Basis*], [*Reduction Type*], [*Structure Risk*]
    ),
    [LWE], [General lattices], [Worst-case to average], [None],
    [Ring-LWE], [Ideal lattices], [Worst-case to average], [Low],
    [Module-LWE], [Module lattices], [Worst-case to average], [Low-Medium],
    [Binary-LWE], [General lattices], [Worst-case to average], [None],
    [LWR], [General lattices (via LWE)], [LWE to LWR], [None],
    [Ring-LWR], [Ideal lattices (via Ring-LWE)], [Ring-LWE to Ring-LWR], [Low],
  ),
  caption: [Security foundations and structural risk assessment for LWE variants]
)

The security comparison reveals that standard LWE and Binary-LWE have the strongest foundations with no exploitable algebraic structure. Ring-based variants introduce ideal lattice structure, which could be exploited, though no practical attacks have been found. Module-LWE represents a middle ground with dynmaic structure through the module rank parameter.

== Efficiency Comparison

#figure(
  table(
    columns: (auto, auto, auto, auto, ),
    align: (left, center, center, center, center),
    table.header(
      [*Variant*], [*Key Size*], [*Computation*], [*Error Sampling*],
    ),
    [LWE], [~1 MB], [Slow], [Required],
    [Ring-LWE], [~1 KB], [Fast], [Required],
    [Module-LWE], [~2-4 KB], [Fast], [Required],
    [Binary-LWE], [~1 MB], [Slow], [Not needed],
    [LWR], [~1 MB], [Slow], [Not needed],
    [Ring-LWR], [~1 KB], [Fast], [Not needed],
  ),
  caption: [Efficiency characteristics across LWE variants for 128-bit security]
)

Ring-based variants show efficiency advantages with key sizes reduced by three orders of magnitude compared to standard LWE. The elimination of error sampling in rounding-based variants (LWR and Ring-LWR) simplifies implementation and reduces side-channel vulnerabilities, though this comes at the cost of requiring larger modulus for equivalent security.



Module-LWE has achieved the strongest endorsement from NIST, with both CRYSTALS-Kyber and CRYSTALS-Dilithium selected for standardisation. This proovs its optimal balance between security assurances and practical performance. Rounding-based variants like Saber (using Module-LWR) remain viable alternatives, particularly for constrained environments where deterministic operations are preferred.
#pagebreak()

= Conclusion

This report has reviewed the six variants of the Learning with Errors problem(LWE), each representing different advantages and disadvantages in their design of post-quantum cryptography. Standard LWE provides the strongest foundation but is impractical for real use due to large key sizes and slow operations. Ring-LWE and Module-LWE address these issues through algebraic structure, with Module-LWE emerging as the preferred choice for standardisation due to its dynamic nature.

The introduction of deterministic variants through rounding shows that cryptographic implementations can go beyond  mathematical structure to operational design. LWR and Ring-LWR get rid of error sampling complexities while maintaining security guarantees, though at the cost of larger modulus. Binary-LWE shows how application specific requirements, particularly in homomorphic encryption, motivate variant development.

The selection of Module-LWE schemes (CRYSTALS-Kyber and CRYSTALS-Dilithium) by NIST represents the cryptographic community's agreement on the optimal balance for general purpose post-quantum cryptography. However, the inclusion of Module-LWR (Saber) as an alternate candidate shows that multiple approaches are viable.

As post-quantum cryptography transitions from research to deployment, understanding these variants becomes essential for engineers. The choice between variants depends on specific application requirements: homomorphic encryption may need Binary-LWE or Ring-LWE, resource constrained devices may prefer Ring-LWR, while general purpose applications may adopt the NIST-standardised Module-LWE schemes.
= References

#set par(first-line-indent: 0em, hanging-indent: 0.5cm)
// References content
#v(1em)

[1] O. Regev, "On lattices, learning with errors, random linear codes, and cryptography," in _Proc. 37th Annu. ACM Symp. Theory Comput._, Baltimore, MD, USA, May 2005, pp. 84–93.

[2] V. Lyubashevsky, C. Peikert, and O. Regev, "On ideal lattices and learning with errors over rings," in _Advances in Cryptology – EUROCRYPT 2010_, H. Gilbert, Ed. Berlin, Germany: Springer, 2010, pp. 1–23.

[3] A. Langlois and D. Stehlé, "Worst-case to average-case reductions for module lattices," _Des. Codes Cryptogr._, vol. 75, no. 3, pp. 565–599, Jun. 2015.

[4] D. Micciancio, "On the hardness of learning with errors with binary secrets," _Theory Comput._, vol. 14, no. 1, pp. 1–17, 2018.

[5] A. Banerjee, C. Peikert, and A. Rosen, "Pseudorandom functions and lattices," in _Advances in Cryptology – EUROCRYPT 2012_, D. Pointcheval and T. Johansson, Eds. Berlin, Germany: Springer, 2012, pp. 719–737.

[6] J. Alwen, S. Krenn, K. Pietrzak, and D. Wichs, "Learning with rounding, revisited: New reduction, properties and applications," in _Advances in Cryptology – CRYPTO 2013_, R. Canetti and J. A. Garay, Eds. Berlin, Germany: Springer, 2013, pp. 57–74.