#set document(title: "Hard Problems on Lattices", author: "Samuel Mathews")
#set page(
  paper: "a4",
  margin: (x: 1.5cm, y: 2cm),
  numbering: "1",
)

#set text(
  font: "New Computer Modern",
  size: 10pt,
  lang: "en"
)

#set par(
  justify: true,
  leading: 0.65em,
  first-line-indent: 0.5cm
)


#show heading.where(level: 1): it => {
  set text(size: 14pt, weight: "bold")
  set par(first-line-indent: 0cm)
  block(
    above: 1.5em,
    below: 1em,
    {
      context {
        let h = counter(heading)
        text(fill: rgb("#1a1a1a"))[
          #h.display().  #it.body
        ]
      }
      line(length: 100%, stroke: 0.5pt + rgb("#555555"))
    }
  )
}

#show heading.where(level: 2): it => {
  set text(size: 11pt, weight: "bold")
  set par(first-line-indent: 0cm)
  block(
    above: 1.2em,
    below: 0.7em,
    {
      context {
        let h = counter(heading)
        text(fill: rgb("#2a2a2a"))[
          #h.display()  #it.body
        ]
      }
    }
  )
}

#show heading.where(level: 3): it => {
  set text(size: 10pt, weight: "bold", style: "italic")
  set par(first-line-indent: 0cm)
  block(
    above: 1em,
    below: 0.6em,
    {
      context {
        let h = counter(heading)
        text(fill: rgb("#3a3a3a"))[
          #h.display() #h(0.5em) #it.body
        ]
      }
    }
  )
}

// Title page
#align(center)[
  #v(3em)

  #block(text(size: 18pt, weight: "bold", fill: rgb("#1a1a1a"))[
    Hard Problems on Lattices
  ])

  #v(0.5em)

  #block(text(size: 14pt, fill: rgb("#555555"))[
    Foundations of Lattice-Based Cryptography
  ])

  #v(2em)

  #line(length: 60%, stroke: 1pt + rgb("#888888"))

  #v(2em)

  #block(text(size: 11pt)[
    Samuel Mathews \
    #v(0.5em)
    #text(size: 10pt, fill: rgb("#555555"))[Royal Holloway, University of London]
  ])

  #v(8em)
]

// Abstract
#align(center)[
  #block(width: 85%)[
    #text(weight: "bold", size: 12pt)[Abstract]
  ]
]
#v(2em)
#align(center)[
  #block(width: 85%)[
    #v(1em)
    #box(
      width: 100%,
      inset: 1.5em,
      radius: 4pt,
      fill: rgb("#f8f8f8"),
      stroke: 0.5pt + rgb("#dddddd")
    )[
      #set par(first-line-indent: 0cm, justify: false)
      #set align(left)
      #text(size: 9.5pt)[

      Lattice-based cryptography is a leading candidate for approaching post-quantum security, offering mathematical problems believed to be resistant to quantum computational attacks. The security of traditional public-key cryptosystems such as RSA and elliptic curve cryptography relies on number-theoretic problems that are vulnerable to attacks, making them obsolete in the quantum era. In contrast, lattice problems provide a robust foundation built on geometric hardness in high dimensional spaces, with no known efficient quantum algorithms capable of breaking them.

      This paper provides a comprehensive examination of the fundamental hard problems on lattices that underpin modern cryptographic schemes. We explore the classical lattice problems including the Shortest Vector Problem (SVP), the Closest Vector Problem (CVP), and the Shortest Independent Vectors Problem (SIVP), detailing their formal definitions, computational complexity classifications, and direct cryptographic applications. These problems have been extensively studied in computational complexity theory and are known to be NP-hard under various approximation factors, providing a strong foundation for cryptographic security.

      Building upon these classical foundations, we examine the Learning With Errors (LWE) problem and its structured variants, Ring-LWE and Module-LWE, which have become central to practical post-quantum cryptographic schemes. The LWE problem, essentially solving noisy linear equations, benefits from remarkable worst-case to average-case reductions—meaning that breaking average instances would imply solving the hardest known lattice problems. We analyse how Ring-LWE introduces algebraic structure through polynomial rings to achieve greater efficiency, while Module-LWE offers a flexible middle ground balancing security, efficiency, and structural concerns.

      Through this report, I aim to provide a clear understanding of why lattice problems represent a cornerstone of post-quantum cryptography, how their inherent computational hardness translates into practical cryptographic security, and what considerations are necessary when deploying these systems to protect against both classical and quantum adversaries.

      ]
    ]
  ]
]

#pagebreak()



#align(center)[
  #text(size: 16pt, weight: "bold", fill: rgb("#1a1a1a"))[Contents]
  #v(0.5em)
  #line(length: 30%, stroke: 1pt + rgb("#888888"))
]

#v(3em)

#set par(first-line-indent: 0cm, leading: 1.2em)

#let toc_entry(number, title) = {
  block(
    below: 0.8em,
    grid(
      columns: (2.5em, 1fr),
      column-gutter: 0.8em,
      align(left)[#text(weight: "bold", size: 11pt, fill: rgb("#2a2a2a"))[#number]],
      align(left)[#text(size: 11pt)[#title]]
    )
  )
}

#let toc_subentry(number, title) = {
  block(
    below: 0.6em,
    grid(
      columns: (2.5em, 2.5em, 1fr),
      column-gutter: 0.5em,
      [],
      align(left)[#text(size: 10pt, fill: rgb("#555555"))[#number]],
      align(left)[#text(size: 10pt, fill: rgb("#555555"))[#title]]
    )
  )
}

#toc_entry([1], [Introduction])

#v(0.5em)

#toc_entry([2], [Background])
#toc_subentry([2.1], [Lattice Fundamentals])
#toc_subentry([2.2], [Cryptographic Relevance])

#v(0.5em)

#toc_entry([3], [The Shortest Vector Problem (SVP)])
#toc_subentry([3.1], [Problem Definition])
#toc_subentry([3.2], [Computational Complexity])
#toc_subentry([3.3], [Cryptographic Applications])

#v(0.5em)

#toc_entry([4], [The Closest Vector Problem (CVP)])
#toc_subentry([4.1], [Problem Definition])
#toc_subentry([4.2], [Computational Complexity])
#toc_subentry([4.3], [Cryptographic Applications])

#v(0.5em)

#toc_entry([5], [The Shortest Independent Vectors Problem (SIVP)])
#toc_subentry([5.1], [Problem Definition])
#toc_subentry([5.2], [Computational Complexity])
#toc_subentry([5.3], [Cryptographic Applications])

#v(0.5em)

#toc_entry([6], [Learning With Errors (LWE)])
#toc_subentry([6.1], [Problem Definition])
#toc_subentry([6.2], [Hardness and Reductions])
#toc_subentry([6.3], [Cryptographic Significance])

#v(0.5em)

#toc_entry([7], [Variants of LWE])
#toc_subentry([7.1], [Ring-LWE])
#toc_subentry([7.2], [Module-LWE])

#v(0.5em)

#toc_entry([8], [Relationships Between Hard Problems])
#toc_subentry([8.1], [SVP and CVP Relationships])
#toc_subentry([8.2], [Lattice Problems and LWE])

#v(0.5em)

#toc_entry([9], [Cryptographic Implications])
#toc_subentry([9.1], [Post-Quantum Security])
#toc_subentry([9.2], [Practical Constructions])

#v(0.5em)

#toc_entry([10], [Conclusion])

#v(0.5em)

#toc_entry([11], [References])

#pagebreak()



#set heading(numbering: "1.1.1")

= Introduction

The introduction of quantum computing presents a significant threat to the cryptographic infrastructure that is for modern digital security. Shor's algorithm, proposed in 1994, demonstrated that a sufficiently powerful quantum computer could efficiently solve the integer factorisation and discrete logarithm problems that form the foundation of widely deployed cryptosystems such as RSA, Diffie-Hellman, and Elliptic Curve Cryptography (ECC) [1]. While quantum computers capable of breaking these systems do not yet exist, their development is no longer just theoretical speculation but engineering, showing an urgent need for cryptographic alternatives that can withstand quantum attacks.

Lattice-based cryptography has emerged as one of the most promising approaches to achieving post-quantum security. Unlike number theoretic cryptosystems, lattice-based schemes derive their security from the computational hardness of geometric problems in high dimensional vector spaces problems for which no efficient quantum algorithms are known. The mathematical elegance of lattices, combined with their resistance to both classical and quantum attacks, has positioned them as a leading candidate  of the ongoing transition to post-quantum cryptography research and development. This transition was formalised through the National Institute of Standards and Technology (NIST) Post-Quantum Cryptography (PQC) standardisation process, which selected several lattice-based schemes for standardisation, including CRYSTALS-Kyber for key encapsulation and CRYSTALS-Dilithium for digital signatures [2].

The security of lattice-based cryptographic schemes rests fundamentally on the presumed hardness of specific computational problems. These hard problems including the Shortest Vector Problem (SVP), the Closest Vector Problem (CVP), and the Learning With Errors (LWE) problem have been extensively studied in computational complexity theory and cryptography.


= Background

== Lattice Fundamentals

A lattice is a mathematical structure that can be understood as a regular, infinite arrangement of points in n dimensional space. More formally, a lattice $cal(L)$ is defined by a set of linearly independent basis vectors ${bold(b)_1, bold(b)_2, ..., bold(b)_n}$ in $RR^n$. The lattice consists of all integer linear combinations of these basis vectors [4]:

$ cal(L)(bold(b)_1, ..., bold(b)_n) = {sum_(i=1)^n z_i bold(b)_i : z_i in ZZ} $

where $ZZ$ represents the set of integers. The basis vectors can be arranged into a matrix $bold(B) = [bold(b)_1 | bold(b)_2 | ... | bold(b)_n]$, known as the basis matrix. Using this notation, any lattice point can be expressed as $bold(B) bold(z)$ where $bold(z)$ is a vector of integers.

An important property of lattices is that a single lattice can be represented by infinitely many different bases. While the lattice points themselves remain fixed, the choice of basis vectors can vary. This non uniqueness of basis representation is central to the security of lattice-based cryptography, as finding a "good" basis (one with short, nearly orthogonal vectors) from a "bad" basis (with long, skewed vectors) is very difficult.

The dimension of a lattice is determined by the number of basis vectors, and most cryptographic applications work with lattices in high dimensions, typically ranging from several hundred to several thousand dimensions. In these high dimensional spaces, geometric intuition from two or three dimensions often fails, and computational problems that seem straightforward become exponentially much more difficult [5].

Two fundamental quantities associated with lattices are important for understanding their hardness properties. The minimum distance $lambda_1 (cal(L))$ is the length of the shortest non-zero vector in the lattice. The successive minima $lambda_i (cal(L))$ generalise this concept, where $lambda_i$ is the smallest radius such that the sphere of that radius centred at the origin contains at least $i$ linearly independent lattice vectors.

== Cryptographic Relevance

Lattice problems provide a foundation for post-quantum cryptography because they showcase computational hardness that resists both classical and quantum attacks. Unlike the integer factorisation and discrete logarithm problems that allows RSA and ECC to act, no efficient quantum algorithms are known for solving hard lattice problems. This resistance comes from the fundamental geometric nature of lattices in high-dimensional spaces, where the curse of dimensionality works in favour of security [3].

The cryptographic appeal of lattice problems rests on several key properties. First, many lattice problems are hard to solve in the worst case, meaning they have been proven to be NP-hard under various approximation factors. This provides a strong theoretical foundation for security, as breaking the cryptographic scheme would require solving problems that are believed to be intractable even for the most powerful computers [5].


Lattice-based schemes offer practical advantages beyond quantum resistance. They enable efficient implementations with relatively simple operations, support versatile cryptographic primitives including encryption, digital signatures, and advanced constructions like fully homomorphic encryption, and have security proofs based on well studied mathematical problems [4].

The NIST Post-Quantum Cryptography standardisation process has validated the cryptographic relevance of lattice problems by selecting multiple lattice-based schemes for standardisation. CRYSTALS-Kyber, chosen for key encapsulation, and CRYSTALS-Dilithium, selected for digital signatures, both derive their security from structured variants of lattice problems [2]. This standardisation represents a significant milestone in the transition to quantum-resistant cryptography and confirms lattice-based approaches as the leading candidate for securing digital communications in the post-quantum era.

= The Shortest Vector Problem (SVP)

The Shortest Vector Problem is the most fundamental computational problems in lattice-based cryptography. It asks an extraordinarily simple question: given a lattice basis, find the shortest non-zero vector in the lattice. Despite its straightforward nature, SVP is believed to be computationally hard, and this hardness forms the security foundation for numerous cryptographic schemes.

== Problem Definition

Given a lattice basis $bold(B) = {bold(b)_1, bold(b)_2, ..., bold(b)_n}$ in $RR^n$, the Shortest Vector Problem asks to find a non-zero lattice vector $bold(v) in cal(L)(bold(B))$ that minimizes the Euclidean norm $||bold(v)||$. Formally:

*SVP*: Find $bold(v) = sum_(i=1)^n z_i bold(b)_i$ where $z_i in ZZ$ (not all zero) such that $||bold(v)|| = lambda_1 (cal(L))$

where $lambda_1 (cal(L))$ denotes the length of the shortest non-zero vector in the lattice.

To illustrate SVP, consider a simple two-dimensional example. Given basis vectors $bold(b)_1 = (6, 2)$ and $bold(b)_2 = (3, 7)$, we can generate lattice points by taking integer linear combinations. The following C++ code demonstrates this concept:

```cpp
// Generate lattice vector from basis
Vector2D latticePoint(const Vector2D& b1, const Vector2D& b2, int a, int b) {
    return b1 * a + b2 * b;
}

void demonstrateSVP() {
    Vector2D b1(6, 2);
    Vector2D b2(3, 7);

    cout << "Lattice Basis:" << endl;
    cout << "b1 = (6.00, 2.00)" << endl;
    cout << "b2 = (3.00, 7.00)" << endl;

    vector<VectorInfo> vectors;

    // Generate lattice vectors
    for (int a = -3; a <= 3; a++) {
        for (int b = -3; b <= 3; b++) {
            if (a == 0 && b == 0) continue; // Skip zero vector

            Vector2D v = latticePoint(b1, b2, a, b);
            vectors.push_back({v, v.length(), a, b});
        }
    }

    // Sort by length to find shortest
    sort(vectors.begin(), vectors.end());
}
```

Running this code produces:

```
Shortest vectors found:
  -1*b1 + 1*b2 = (-3.00, 5.00), length = 5.83
  1*b1 + -1*b2 = (3.00, -5.00), length = 5.83
  -1*b1 + 0*b2 = (-6.00, -2.00), length = 6.32
  1*b1 + 0*b2 = (6.00, 2.00), length = 6.32
  0*b1 + -1*b2 = (-3.00, -7.00), length = 7.62

Shortest vector: (-3.00, 5.00)
Length: 5.83
```

Notice that the shortest vector (-3, 5) is significantly shorter than the basis vectors themselves. This vector corresponds to the combination $-1 dot.op bold(b)_1 + 1 dot.op bold(b)_2$, demonstrating that the shortest lattice vector often requires clever combinations of basis vectors rather than simply being one of the basis vectors.

== Computational Complexity

The Shortest Vector Problem is computationally hard. In 1981, van Emde Boas proved that SVP is NP-hard under randomised reductions when the solution must be exact [5]. For versions of SVP, where we seek a vector within some factor $gamma$ of the shortest vector, the hardness depends on the approximation factor.

Ajtai showed in 1998 that SVP is NP-hard to approximate within factors slightly larger than 1, establishing that even finding near optimal solutions is difficult [5]. The best known classical algorithms for solving exact SVP have exponential running time in the lattice dimension $n$.

In typical cryptographic applications, lattice dimensions range from 512 to over 1024. At these dimensions, even quantum algorithms offer only slight improvements over classical approaches. Grover's algorithm provides at most a quadratic increase, reducing the exponent but not eliminating the exponential barrier. This resistance to quantum attacks distinguishes SVP from problems like integer factorisation.

The hardness of SVP in high dimensions stems from the geometric complexity of lattices. As dimension increases, the number of lattice vectors grows exponentially, and the relationships between vectors become increasingly difficult to analyse. Finding the shortest vector requires searching through an enormous space of possible combinations, with no known efficient shortcuts.

== Cryptographic Applications

The hardness of SVP plays a direct part in the security of several cryptographic constructions. The most known application is the GGH cryptosystem, proposed by Goldreich, Goldwasser, and Halevi in 1997. In GGH encryption, the public key is a "bad" basis (with long, nearly parallel vectors) while the private key is a "good" basis (with short, nearly orthogonal vectors) for the same lattice [4].

The security of GGH relies on the difficulty of finding short vectors given only the bad basis. An attacker attempting to decrypt without the private key must essentially solve SVP or a related problem. While the original GGH cryptosystem has known weaknesses, it established the principle of basis-based lattice cryptography and inspired more robust modern schemes.

More broadly, SVP hardness provides the foundation for worst-case to average-case reductions in lattice cryptography. Many modern schemes, particularly those based on Learning With Errors, derive security from the guarantee that solving random instances would require solving the hardest SVP instances. This connection, formalised through theoretical reductions, means that breaking typical cryptographic instances would imply efficient algorithms for SVP—something widely believed to be impossible [3].

SVP also appears in cryptanalysis contexts. Many attacks on lattice-based schemes ultimately reduce to solving SVP or approximations thereof. The security parameters of deployed systems are chosen based on the known complexity of SVP-solving algorithms, with dimension and modulus selected to ensure that even powerful adversaries cannot feasibly find short vectors.
#v(8em)
= The Closest Vector Problem (CVP)

The Closest Vector Problem represents another fundamental computational challenge in lattice theory. While SVP asks for the shortest vector in a lattice, CVP asks which lattice point is closest to an arbitrary target point that may not lie in the lattice. This seemingly small difference makes CVP at least as hard as SVP and central to many cryptographic applications.

== Problem Definition

Given a lattice basis **B** = {**b**₁, **b**₂, ..., **bₙ} in ℝⁿ and a target vector **t** ∈ ℝⁿ (not necessarily in the lattice), the Closest Vector Problem asks to find the lattice vector **v** ∈ L(**B**) that minimises the distance to **t**. Formally:

**CVP**: Find **v** = Σᵢ zᵢ**bᵢ** where zᵢ ∈ ℤ such that ‖**t** - **v**‖ is minimised

The solution to CVP is the lattice point closest to the target in Euclidean distance.

To illustrate CVP, consider a two-dimensional lattice with basis **b**₁ = (4, 0) and **b**₂ = (2, 5), and target point **t** = (7, 8). The following C++ code demonstrates finding the closest lattice point:

```cpp
void demonstrateCVP() {
    Vector2D b1(4, 0);
    Vector2D b2(2, 5);
    Vector2D target(7, 8);

    cout << "Lattice Basis:" << endl;
    cout << "b1 = (4.00, 0.00)" << endl;
    cout << "b2 = (2.00, 5.00)" << endl;
    cout << "Target point (not in lattice): (7.00, 8.00)" << endl;

    vector<CandidateInfo> candidates;

    // Try different lattice point combinations
    for (int a = -2; a <= 4; a++) {
        for (int b = -2; b <= 4; b++) {
            Vector2D v = latticePoint(b1, b2, a, b);
            double dist = (target - v).length();
            candidates.push_back({v, dist, a, b});
        }
    }

    // Sort by distance to find closest
    sort(candidates.begin(), candidates.end());
}
```

The output shows:

```
Closest lattice points:
  1*b1 + 2*b2 = (8.00, 10.00), distance = 2.24
  1*b1 + 1*b2 = (6.00, 5.00), distance = 3.16
  0*b1 + 2*b2 = (4.00, 10.00), distance = 3.61
  2*b1 + 1*b2 = (10.00, 5.00), distance = 4.24
  2*b1 + 2*b2 = (12.00, 10.00), distance = 5.39

Closest vector: (8.00, 10.00)
Distance to target: 2.24
```

The closest lattice point is (8, 10), obtained through the combination 1·**b**₁ + 2·**b**₂, which lies at distance 2.24 from the target (7, 8). This demonstrates that even when a target point falls between lattice points, we can identify the nearest lattice vector through systematic search.

== Computational Complexity

The Closest Vector Problem is at least as hard as SVP and is believed to be even more difficult. CVP is NP-hard in its exact form, and this hardness extends to approximate versions with relatively small approximation factors [5]. The relationship between CVP and SVP is fundamental: CVP can be reduced to SVP, showing that any algorithm solving SVP efficiently could also solve CVP efficiently.

The well known algorithms for exact CVP have time complexity similar to or worse than those for SVP, typically exponential in the lattice dimension. For cryptographically relevant dimensions (n ≥ 512), solving CVP exactly is computationally infeasible with current and foreseeable technology. Even approximate CVP, where we seek a lattice point within some factor of the closest point, remains hard for moderate approximation factors.

Quantum computers do not significantly change the complexity landscape for CVP. While quantum algorithms provide some speedup, they do not break the exponential barrier that makes CVP hard in high dimensions. This quantum resistance is crucial for post-quantum cryptography.

The hardness of CVP in high dimensions arises from the geometric structure of lattices. The fundamental domain the region of space closer to the origin than to any other lattice point becomes exponentially complex as dimension increases. Finding which lattice point is closest to an arbitrary target requires navigating this complex geometry, a task that grows exponentially harder with dimension.

== Cryptographic Applications

CVP plays a direct role in several cryptographic schemes and attack scenarios. In the NTRU cryptosystem, one of the early practical lattice-based encryption schemes, decryption essentially involves solving a CVP instance. The legitimate recipient, who possesses the private key (a good lattice basis), can efficiently find the closest lattice point. However, an attacker without this key faces the full hardness of CVP [4].

CVP hardness is also important to bounded distance decoding, a problem that appears in code based and lattice-based cryptography. Given a received noisy codeword, bounded distance decoding asks to find the nearest codeword, which is precisely a CVP instance. The Learning With Errors problem, which is used for  many modern lattice schemes including NIST standardized algorithms, can be viewed as a "noisy" version of CVP [3].

In cryptanalysis, CVP appears when attempting to break lattice-based schemes. Many attack strategies reduce to solving CVP instances, and the security of deployed systems depends on CVP remaining computationally hard. Security parameters are chosen to ensure that CVP instances arising from attacks are beyond the reach of known algorithms.

The relationship between CVP and other lattice problems provides additional security guarantees. Since CVP is at least as hard as SVP, schemes whose security reduces to CVP benefit from the extensive study of SVP hardness. This connection reinforces confidence in lattice-based cryptography's resistance to both classical and quantum attacks.

= The Shortest Independent Vectors Problem (SIVP)

The Shortest Independent Vectors Problem extends the concept of SVP by asking not for a single short vector, but for a set of linearly independent short vectors. While SVP focuses on the minimum distance λ₁(L), SIVP concerns for the higher successive minima, providing a better  understanding of lattice geometry and playing a crucial role in cryptographic security reductions.

== Problem Definition

Given a lattice basis **B** = {**b**₁, **b**₂, ..., **bₙ} in ℝⁿ, the Shortest Independent Vectors Problem asks to find n linearly independent lattice vectors {**v**₁, **v**₂, ..., **vₙ} that minimise the maximum length among them. Formally:

**SIVP**: Find linearly independent vectors **v**₁, **v**₂, ..., **vₙ ∈ L(**B**) such that max₁≤ᵢ≤ₙ ‖**vᵢ**‖ is minimised.

The optimal value for this problem is the n-th successive minimum λₙ(L), which is defined as the smallest radius r such that the ball of radius r centred at the origin contains n linearly independent lattice vectors.

SIVP can be understood as finding a "good" basis for the lattice, where all basis vectors are relatively short. This contrasts with SVP, which only requires finding a single shortest vector. The relationship between successive minima is constrained by Minkowski's theorem, which provides bounds on how these values relate to the lattice determinant.

To illustrate SIVP in two dimensions, consider a lattice with basis **b**₁ = (5, 1) and **b**₂ = (2, 6). We seek two linearly independent vectors that minimize the maximum length. The following Python code demonstrates the key operation:

```python
def are_independent(v1, v2):
    """Check if two 2D vectors are linearly independent"""
    return abs(v1[0] * v2[1] - v1[1] * v2[0]) > 1e-10

# Find best pair of independent vectors
for i in range(len(candidates)):
    for j in range(i+1, len(candidates)):
        if are_independent(candidates[i], candidates[j]):
            max_len = max(candidates[i].length, candidates[j].length)
            # Track pair with minimum maximum length
```

Running this search produces:

```
Lattice Basis:
b1 = [5 1], length = 5.10
b2 = [2 6], length = 6.32

Best linearly independent pair:
  v1 = -1*b1 + 1*b2 = [-3  5], length = 5.83
  v2 = 1*b1 + -1*b2 = [ 3 -5], length = 5.83

Maximum length (λ₂): 5.83
```

This example shows that while the original basis vectors have lengths 5.10 and 6.32, we can find a better basis where both vectors have length 5.83. This improved basis demonstrates the goal of SIVP: finding a set of independent vectors that are all relatively short.

== Computational Complexity

SIVP shares similar computational complexity characteristics with SVP, being NP-hard under appropriate approximation factors. Micciancio proved in 2001 that SIVP is NP-hard to approximate within certain constant factors, establishing its computational intractability [5]. The hardness of SIVP is particularly important because it relates more directly to basis reduction algorithms than SVP does.

The relationship between SIVP and SVP is well understood. Any algorithm that solves SVP within an approximation factor γ can be used to solve SIVP within an approximation factor O(γ√n), where n is the lattice dimension. Conversely, an efficient solution to SIVP would yield efficient solutions to SVP. This equivalence, up to polynomial factors in the dimension, means that both problems are roughly equally hard in cryptographic contexts.

Practical algorithms for SIVP, like those for SVP, have exponential time complexity in the lattice dimension. The best known algorithms rely on lattice basis reduction techniques, particularly variants of the LLL algorithm and stronger methods like BKZ (Block Korkine-Zolotarev). These algorithms attempt to find increasingly good bases by iteratively improving the quality of basis vectors [5].

In cryptographic dimensions, SIVP remains computationally infeasible to solve exactly. Even quantum algorithms do not provide sufficient advantage to break SIVP-based cryptographic schemes. The geometric complexity of high-dimensional lattices ensures that finding n linearly independent short vectors requires exploring an exponentially large search space.

== Cryptographic Applications

SIVP plays a fundamental role in the theoretical foundations of lattice-based cryptography, particularly in security reductions. Many important cryptographic schemes base their security on worst-case assumptions about SIVP rather than SVP. This choice is not redundant: SIVP more naturally captures the difficulty of finding good lattice bases, which is central to many cryptographic constructions.

One of the most significant applications of SIVP appears in the security analysis of the Learning With Errors (LWE) problem. Regev's seminal work showed that solving random instances of LWE is at least as hard as solving worst-case instances of SIVP [3]. This worst-case to average-case reduction provides a strong security guarantee: breaking typical LWE instances would require an algorithm that could solve even the hardest SIVP instances, something believed to be computationally infeasible.

The connection between SIVP and LWE-based cryptography extends to practical schemes. CRYSTALS-Kyber and CRYSTALS-Dilithium, the lattice-based schemes selected by NIST for standardisation, ultimately derive their security from the hardness of lattice problems including SIVP [2]. The security proofs for these schemes rely on reductions that trace back to SIVP hardness, providing confidence in their resistance to both classical and quantum attacks.

SIVP also appears in the analysis of lattice basis reduction algorithms, which are crucial tools in both cryptographic construction and cryptanalysis. Understanding the quality of bases that can be efficiently computed helps cryptographers set appropriate security parameters. The hardness of SIVP ensures that attackers cannot easily find good bases that would enable attacks on lattice-based schemes.



= Learning With Errors (LWE)

The Learning With Errors problem, introduced by Oded Regev in 2005, represents a big shift in lattice-based cryptography. Unlike classical lattice problems that operate directly on geometric structures, LWE can be understood as solving noisy linear equations—a formulation that naturally leads to practical cryptographic schemes. The noteworthy feature of LWE is its connection to worst-case lattice problems: breaking average LWE instances would require solving the hardest known lattice problems, including SIVP and CVP [3].

== Problem Definition

The Learning With Errors problem asks whether we can recover a secret vector **s** from noisy linear equations. Given a secret vector **s** ∈ ℤₑⁿ (where ℤₑ denotes integers modulo q), the LWE problem provides access to samples of the form:

(**aᵢ**, bᵢ = ⟨**aᵢ**, **s**⟩ + eᵢ mod q)

where **aᵢ** ∈ ℤₑⁿ is chosen uniformly at random, eᵢ ∈ ℤₑ is a small error term drawn from an error distribution (typically a discrete Gaussian), and ⟨·,·⟩ denotes the inner product.

Formally, we distinguish two versions of LWE:

**Search-LWE**: Given m samples (**aᵢ**, bᵢ), recover the secret vector **s**.

**Decision-LWE**: Given m samples, distinguish whether they follow the LWE distribution (with some fixed secret **s** and small errors) or are uniformly random pairs from ℤₑⁿ × ℤₑ.

These two versions are polynomially equivalent: an efficient algorithm for one problem can be converted to an efficient algorithm for the other with only minimal overhead [3].

The error distribution is crucial to LWE's security. Typically, errors are drawn from a discrete Gaussian distribution with parameter α · q, where α is a noise rate parameter that controls the magnitude of errors relative to the modulus q. If errors are too small, the problem becomes easy (simply round ⟨**aᵢ**, **s**⟩ to the nearest integer). If errors are too large, the samples become indistinguishable from random, making the problem information theoretically impossible. The cryptographically interesting regime lies in between, where errors are large enough to hide the secret but small enough that information remains.


== Hardness and Reductions

The security of LWE rests on remarkable worst-case to average-case reductions from lattice problems. Regev proved that if there exists an efficient algorithm that solves LWE on average (for random secrets and random samples), then there exists an efficient quantum algorithm for solving SIVP and other lattice problems in the worst case, even on the hardest instances [3]. This reduction is transformative for cryptography: it means that breaking typical LWE instances would require capabilities extending far beyond cryptanalysis to solving lattice problems that have resisted decades of algorithmic research.

The reduction works roughly as follows: Given a hard lattice problem instance (such as SIVP on a specific challenging lattice), the reduction transforms it into many LWE instances. If an attacker could solve these LWE instances efficiently, the reduction would use those solutions to solve the original hard lattice problem. Since we believe the lattice problem is intractable, we conclude that LWE must also be hard. This reasoning provides strong confidence in LWE-based cryptography.

Several important properties make LWE particularly suitable for cryptographic applications:

**Average-case hardness**: Unlike many NP-hard problems where only worst-case instances are provably hard, LWE is hard on average. Random LWE instances are just as hard as the hardest lattice problems, meaning that every cryptographic key benefits from this hardness.

**Parameter flexibility**: LWE's security depends on parameters (dimension n, modulus q, error distribution) that can be adjusted to balance security and efficiency. Larger dimensions and appropriate error rates increase security, while smaller parameters improve performance.

**Resistance to quantum attacks**: The worst-case to average-case reduction holds even when considering quantum algorithms. While Regev's original reduction uses quantum techniques, subsequent work has explored classical reductions, and the fundamental hardness of lattice problems against quantum algorithms remains.

The complexity of solving LWE grows exponentially with dimension n. Best known attacks, including lattice reduction attacks and algebraic techniques, require time exponential in n for cryptographically relevant parameters. Even with quantum computers, no polynomial time algorithm for LWE is known, and strong evidence suggests none exists [5].

== Cryptographic Significance

LWE has become the foundation for a rich variety of cryptographic constructions, providing functionality far beyond traditional public-key encryption. Its natural algebraic structure and strong security guarantees make it an exceptionally versatile building block for modern cryptographic schemes.

The most direct application of LWE is public-key encryption. In a basic LWE-based encryption scheme, the public key consists of LWE samples (with the private key being the secret vector **s**), and encryption involves combining these samples with a message. The security relies on the decision-LWE assumption: without knowledge of **s**, ciphertexts are computationally indistinguishable from random. Numerous practical encryption schemes build on this foundation, with optimisations for efficiency and additional properties.

Beyond encryption, LWE enables several advanced cryptographic primitives that are difficult or impossible to construct from traditional assumptions:

**Fully Homomorphic Encryption (FHE)**: LWE-based schemes allow arbitrary computations on encrypted data without decryption. This breakthrough, first achieved by Gentry in 2009, revolutionized possibilities for secure cloud computing and privacy-preserving data analysis.

**Identity-Based Encryption (IBE)**: LWE enables IBE schemes where any string (such as an email address) can serve as a public key, eliminating complex certificate infrastructure.

**Attribute-Based Encryption (ABE)**: LWE supports encryption schemes where access is controlled by logical predicates over attributes, enabling fine-grained access control.


LWE's versatility stems from its algebraic properties. The problem naturally supports homomorphic operations: given LWE samples encrypting values m₁ and m₂, we can efficiently compute a sample encrypting m₁ + m₂. This additive homomorphism, combined with careful noise management techniques, enables the construction of sophisticated cryptographic protocols.


 LWE remains central to post-quantum cryptography research. Ongoing work explores more efficient variants, tighter security reductions, and new applications. As quantum computers advance from theoretical constructs to physical reality, LWE-based schemes represent one of the most promising paths toward maintaining cryptographic security in the quantum era.

#v(9em)

= Variants of LWE

== Ring-LWE

#v(1.5em)

Ring Learning With Errors (Ring-LWE) introduces algebraic structure to the LWE problem by making use of polynomial rings rather than arbitrary vector spaces. Specifically, Ring-LWE operates over the quotient ring of polynomials modulo q and a polynomial f(x), where f(x) is typically a cyclotomic polynomial such as x^n + 1 with n being a power of 2 [3]. This structural restriction transforms the problem while maintaining security guarantees through reductions to hard lattice problems.

In Ring-LWE, the secret and error terms are polynomials rather than vectors. Consisting of polynomial pairs where multiplication is performed in the ring rather than standard vector operations. The ring structure provides significant practical advantages: a single ring element can represent n coefficients, reducing public key sizes by a factor of n compared to standard LWE.

The security of Ring-LWE relies on the hardness of lattice problems over structured lattices specifically, ideal lattices that respect the ring structure. Lyubashevsky, Peikert, and Regev established worst-case to average-case reductions for Ring-LWE, proving that solving random Ring-LWE instances is as hard as solving worst-case problems on ideal lattices [3]. This provides theoretical confidence comparable to standard LWE, though the additional structure suggests careful analysis.

The efficiency gains from Ring-LWE have made it important to practical post-quantum cryptography. Many deployed schemes, including earlier versions of lattice-based constructions, utilise Ring-LWE for its compact representations and fast operations. However, the added algebraic structure has raised questions about whether it might enable attacks that exploit the ring properties. While no such attacks have successfully broken Ring-LWE with appropriate parameters, the threat is still there [5].

== Module-LWE

#v(1.5em)


Module Learning With Errors (Module-LWE) represents a flexible middle ground between the full generality of standard LWE and the high efficiency of Ring-LWE. Module-LWE makes use of modules, which can be seen as vectors of ring elements. The problem uses a module rank parameter which controls the balance between structure and generality [5].

Module-LWE follows a similar format to standard LWE but with vectors of ring elements instead of simple vectors. When the module rank d equals 1, Module-LWE reduces to Ring-LWE; when the ring dimension is 1, it reduces to standard LWE. This flexibility allows cryptographers to choose between security, efficiency, and structural assumptions.

The primary advantage of Module-LWE is its adaptability. By adjusting both the ring dimension and module rank, cryptographers can achieve desired security levels while maintaining efficiency. This flexibility proved valuable in the NIST standardisation process: both CRYSTALS-Kyber (key encapsulation) and CRYSTALS-Dilithium (digital signatures) are based on Module-LWE, leveraging its balanced properties to achieve strong security with practical performance [2].

Security reductions for Module-LWE establish connections to hard problems on module lattices, which generalise ideal lattices. These reductions provide confidence that Module-LWE inherits computational hardness from underlying lattice problems while offering more flexibility than Ring-LWE. The additional degree of freedom in choosing module rank allows for more conservative choices. If concerns arise about ring structure, cryptographers can increase the rank to reduce reliance on algebraic properties while maintaining acceptable efficiency [5].
#v(3em)

= Relationships Between Hard Problems

== SVP and CVP Relationships
#v(1.5em)


The Shortest Vector Problem and Closest Vector Problem are very well connected through fundamental relationships that display the landscape of lattice hardness. Most directly, CVP can be reduced to SVP: given a CVP instance with a lattice and target vector, we can construct a higher dimensional lattice where solving SVP yields a solution to the original CVP instance. This reduction demonstrates that CVP is at least as hard as SVP any efficient SVP solution would immediately provide an efficient CVP solution [5].

The converse relationship is a little more subtle. While SVP can be reduced to approximate CVP, the reduction requires approximation factors polynomial in the lattice dimension. This suggests that CVP may be fundamentally harder than SVP, supported by complexity evidence and the practical performance of algorithms. Many computational approaches to lattice problems perform better on SVP than on CVP instances of comparable dimension.

Both problems share similar complexity characteristics: they are NP-hard for exact solutions and for approximations with exact factors. The best known algorithms for both problems have exponential running time in the lattice dimension, and this barrier persists even with quantum computers. In cryptographic applications, security parameters are often chosen based on the hardness of CVP rather than SVP, providing a more conservative security margin [4].



== Lattice Problems and LWE
#v(1.5em)
The Learning With Errors problem derives its security from classical lattice problems through sophisticated worst-case to average-case reductions. Regev's foundational work established that any efficient algorithm solving average-case LWE instances would imply efficient quantum algorithms for worst-case SIVP and other lattice problems [3]. This connection  shows the security landscape: rather than relying on the hardness of typical instances (average-case), LWE's security reduces to the hardness of even the most difficult instances (worst-case) of established lattice problems.

The reduction proceeds by showing that a hard lattice problem instance can be encoded into multiple LWE functions. If an adversary could solve these LWE instances efficiently, the reduction would export a solution to the original lattice problem. Since SIVP and CVP are believed computationally intractable even in the worst case, we conclude that LWE must be hard on average. This reasoning provides stronger security guarantees than typical cryptographic assumptions, where worst-case hardness does not generally imply average-case hardness.

Ring-LWE and Module-LWE contain similar security properties through reductions to problems on structured lattices. Module-LWE security reduces to problems on module lattices, which generalise ideal lattices. In each case, the reductions maintain the worst-case to average-case property: breaking random instances would require solving the hardest structured lattice problems [5].

This connection between LWE and classical lattice problems goes beyond theoretical security to practical cryptanalysis. The most effective attacks on LWE-based schemes typically involve lattice reduction algorithms that attempt to solve underlying SVP or CVP instances. The complexity of these algorithms in high dimensions provides confidence in the long term security of properly parameterized LWE-based cryptography.


= Cryptographic Implications

== Post-Quantum Security
#v(1.5em)

The emergence of quantum computing is the greatest threat to current public-key cryptography. Shor's algorithm demonstrates that quantum computers can efficiently solve integer factorisation and discrete logarithm problems, rendering RSA, Diffie-Hellman, and elliptic curve cryptography insecure [1]. In contrast, the hard problems on lattices discussed throughout this report: SVP, CVP, SIVP, and LWE exhibit remarkable resistance to quantum attacks.

The quantum resistance of lattice problems stems from their geometric nature in high-dimensional spaces. While Grover's algorithm provides a quadratic speedup for unstructured search problems, reducing complexity from O(2ⁿ) to O(2ⁿ/²), this improvement does not fundamentally change  the barrier protecting lattice problems. For cryptographic dimensions of 512 or higher, even quantum adversaries face computationally infeasible search spaces [5].

The NIST Post-Quantum Cryptography standardisation process has validated the cryptographic significance of lattice-based approaches by selecting multiple lattice-based schemes for standardisation. CRYSTALS-Kyber, chosen as the primary algorithm for key encapsulation mechanisms, bases its security on Module-LWE. CRYSTALS-Dilithium, selected for digital signatures, similarly relies on the hardness of Module-LWE and related lattice problems [2].

Beyond key encapsulation and digital signatures, lattice problems enable post-quantum secure constructions for advanced primitives. Fully homomorphic encryption, identity-based encryption, and attribute-based encryption all have efficient instantiations based on LWE and its variants. This versatility ensures that the transition to post-quantum cryptography need not sacrifice functionality, lattice-based approaches can provide comprehensive cryptographic solutions across diverse applications.


== Practical Constructions

The theoretical hardness of lattice problems translates into practical cryptographic schemes deployed in real world systems. Understanding how hard problems map to concrete constructions displays both the strengths and design considerations of lattice-based cryptography.



**Digital Signatures**: CRYSTALS-Dilithium employs an approach based on Module-LWE. The signer demonstrates knowledge of a short secret vector that satisfies a Module-LWE relation without revealing the secret itself. The security relies on the hardness of finding short vectors in module lattices; essentially a structured variant of SVP. Dilithium signatures range from 2.4 to 4.6 KB depending on security level, representing an exchange between lattice-based security and classical signature schemes [2].

**Fully Homomorphic Encryption**: LWE's algebraic properties enable computation on encrypted data. Given LWE ciphertexts encrypting m₁ and m₂, homomorphic addition produces a ciphertext encrypting m₁ + m₂. Multiplication is more complex, requiring techniques to manage noise growth, but modern schemes attempt to achieve practical performance for certain applications. The security of these schemes traces back to LWE hardness, providing confidence that privacy guarantees hold even when data is processed remotely [4].

**Advanced Primitives**: Identity based encryption, attribute based encryption and functional encryption allow the flexibility of LWE and related problems. The algebraic structure of lattices, combined with techniques enables sophisticated access control and privacy preserving protocols impossible or inefficient with traditional cryptographic assumptions.

The practical efficiency of these constructions depends heavily on parameter choices and implementation optimisations. Ring-LWE and Module-LWE provide substantial performance improvements over standard LWE through algebraic structure, enabling schemes that or go beyond classical cryptography in speed while offering quantum resistance.







#set par(first-line-indent: 0cm)

= Conclusion

Quantum computing is not just a theory, it poses a real threat to the cryptography we use today. RSA and elliptic curve systems will fall to Shor's algorithm, but lattice problems are a great alternative. The hard problems explored in this paper: SVP, CVP, SIVP, and LWE resist both classical and quantum attacks because they're rooted in the geometry of high dimensional spaces. What makes LWE particularly powerful is its worst-case to average-case reduction: breaking a random instance means you can solve even the hardest lattice problems, something we believe is computationally impossible. The NIST standardisation of Kyber and Dilithium proves these aren't just theoretical ideas but practical systems ready for deployment.

Lattice-based cryptography gives us more than just quantum resistance. It enables fully homomorphic encryption, advanced access control systems, and other primitives that traditional cryptography struggles with. The geometric hardness of lattices appears fundamental rather than algorithmic, meaning there's no clever trick waiting to break them. As quantum computers move from labs to reality, lattice problems provide the foundation we need for digital security.



= References

#set par(first-line-indent: 0cm, hanging-indent: 0.5cm)
#set text(size: 9pt)

[1] P. W. Shor, "Algorithms for quantum computation: Discrete logarithms and factoring," in Proceedings 35th Annual Symposium on Foundations of Computer Science, IEEE, Nov. 1994, pp. 124-134.

[2] National Institute of Standards and Technology, "NIST Announces First Four Quantum-Resistant Cryptographic Algorithms," NIST News, July 2022. [Online]. Available: https://www.nist.gov/news-events/news/2022/07/nist-announces-first-four-quantum-resistant-cryptographic-algorithms

[3] O. Regev, "On lattices, learning with errors, random linear codes, and cryptography," in Proceedings of the 37th Annual ACM Symposium on Theory of Computing (STOC '05), May 2005, pp. 84-93. [Online]. Available: https://dl.acm.org/doi/pdf/10.1145/1060590.1060603

[4] Red Hat, "Post-quantum cryptography: Lattice-based cryptography," Red Hat Blog, 2023. [Online]. Available: https://www.redhat.com/en/blog/post-quantum-cryptography-lattice-based-cryptography

[5] D. Micciancio and O. Regev, "Lattice-based cryptography," in Post-Quantum Cryptography, D. J. Bernstein, J. Buchmann, and E. Dahmen, Eds. Berlin, Heidelberg: Springer, 2009, pp. 147-191.