#set document(
  title: "Implementing Lattice-Based Cryptography",
  author: "Samuel Mathews",
)

#set text(
  font: "New Computer Modern Math",
  size: 11pt,
)

#set par(
  justify: true,
  leading: 0.65em,
)

#set heading(numbering: "1.1")

// Cover Page
#align(center)[
  #v(2cm)



  #v(1cm)

  #text(size: 16pt, weight: "bold")[
    Final Year Project \
    Final Report
  ]

  #v(2cm)

  #text(size: 18pt, weight: "bold")[
    Implementing Lattice-Based Cryptography
  ]

  #v(1cm)

  #text(size: 14pt)[Samuel Mathews]

  #v(2cm)

  #text(size: 11pt)[

    BSc (Hons) in Computer Science(Information Security)
  ]

  #v(2cm)

  #text(size: 11pt)[
    Supervisor: Rachel Player \
    \
    Department of Computer Science \
    Royal Holloway, University of London
  ]
]

#pagebreak()

// table of contents
#show outline.entry.where(level: 1): it => {
  v(12pt, weak: true)
  strong(it)
}

#outline(
  title: [Table of Contents],
  depth: 3,
  indent: auto,

)


#v(70em)

// Declaration Page
#pagebreak()
#align(center)[
  #v(1cm)
  #text(size: 16pt, weight: "bold")[Declaration]
  #v(1cm)
]

#text[
  This report has been prepared on the basis of my own work. Where other published and unpublished source materials have been used, these have been acknowledged.
]

#v(0.5cm)

#text(size: 9pt, style: "italic")[
  Note: Word count excludes the Professional Issues section, appendix, code snippets and tables.
]

#v(1.5cm)

#grid(
  columns: (auto, 1fr),
  row-gutter: 1.5em,
  column-gutter: 1em,
  [*Word Count:*], [17,854],
  [*Student Name:*], [Samuel Mathews],
  [*Date of Submission:*], [15/04/2026],
  [*Signature:*], [#text(style: "italic", size: 13pt)[smathews]],
)





#counter(page).update(1)

#pagebreak()
= Abstract <abstract>

This project implements and evaluates lattice-based cryptographic schemes as post-quantum alternatives to classical public-key cryptosystems. With quantum computing advances threatening systems built on integer factorisation and discrete logarithm problems, lattice-based cryptography offers security guarantees grounded in computationally hard lattice problems that remain resistant to quantum attacks.

The project progressed through several phases. First, a theoretical foundation was established through analysis of the Shortest Vector Problem (SVP), Closest Vector Problem (CVP), and Learning With Errors (LWE), motivating their role in post-quantum security. A detailed comparative analysis of LWE variants: standard LWE, Ring-LWE, Module-LWE, Binary-LWE, LWR, and Ring-LWR, examined trade-offs in security assumptions, computational efficiency, and implementation complexity.

Two IND-CPA secure public-key encryption schemes were implemented in Golang using the Lattigo v5 library: a Module-LWE instantiation of the Lindner-Peikert construction, and a Ring-LWR variant that replaces discrete Gaussian sampling with deterministic rounding. Both schemes were extended to an IND-CCA secure Key Encapsulation Mechanism through the Fujisaki-Okamoto transformation, with full security proofs provided for each layer. Comprehensive testing covered unit tests, known-answer tests, correctness probability analysis across three security parameter sets (128-bit, 192-bit, 256-bit), and concurrent correctness verification.

The implementations demonstrate the practical viability of lattice-based cryptography, with performance benchmarking revealing clear trade-offs between security guarantees, computational efficiency, and implementation complexity across the Module-LWE and Ring-LWR variants. The resulting codebase serves as a documented, tested reference bridging theoretical lattice cryptographic constructions and practical software engineering in the post-quantum era.

#pagebreak()


= Project Specification <project-spec>

This project aims to implement and evaluate lattice-based cryptographic schemes as quantum-resistant alternatives to traditional public-key cryptosystems [1]. The core objectives are:

+ *Theoretical Foundation*: Comprehensive analysis of hard problems on lattices: the Shortest Vector Problem (SVP), Closest Vector Problem (CVP), and Learning With Errors (LWE) [5]  and their role in cryptographic security, alongside motivation for lattice-based approaches in the post-quantum setting [2].

+ *Variant Analysis*: Detailed comparison of standard LWE, Ring-LWE [10], Module-LWE [11], Binary-LWE [12], LWR [13], and Ring-LWR [14], examining trade-offs in security assumptions, computational efficiency, and implementation complexity.

+ *PKE Implementation*: Implementation of two IND-CPA secure public-key encryption schemes in Golang using the Lindner-Peikert construction [26]: a Module-LWE instantiation using the Lattigo v5 library for polynomial ring arithmetic, and a Ring-LWR variant that replaces discrete Gaussian error sampling with deterministic rounding.

+ *IND-CCA KEM*: Extension of both PKE schemes to an IND-CCA secure Key Encapsulation Mechanism via the Fujisaki-Okamoto transformation [15][16], including constant-time ciphertext comparison, deterministic re-encryption, and implicit rejection.

+ *Security Analysis*: Formal IND-CPA security proofs for both scheme variants under the decisional Module-LWE and Ring-LWR assumptions, with concrete security estimates and attack resistance analysis for three parameter sets targeting 128-bit, 192-bit, and 256-bit security.

+ *Performance Evaluation*: Benchmarking of all KEM and PKE operations using Go's `testing` framework, with analysis of the Module-LWE versus Ring-LWR trade-off and comparison against the NIST-standardised ML-KEM (FIPS 203) [27].

+ *Testing and Documentation*: A comprehensive test suite covering unit tests, boundary conditions, known-answer vectors, noise distribution, decryption correctness probability, concurrency, and full KEM integration at all three security levels. Accompanying technical documentation covers theoretical foundations, implementation decisions, and security notions.

The deliverables include working, documented source code across five Golang source files (`main.go`, `fo.go`, `kem.go`, and corresponding test files), security proofs and parameter justifications, performance benchmarks, and a technical report suitable for educational purposes and as a foundation for further research in post-quantum cryptographic systems.

#pagebreak()

= Introduction <introduction>

The security of modern digital infrastructure: spanning financial systems, government communications, healthcare networks, and electronic commerce  depend almost entirely on public-key cryptographic systems whose foundations date back nearly five decades. These systems, principally RSA and elliptic curve cryptography (ECC), derive their security from the computational hardness of integer factorisation and the discrete logarithm problem. For classical computers, these problems are believed to be intractable. However, Peter Shor's 1994 demonstration that a quantum computer could solve both problems in polynomial time established that the long-term security of these systems is not guaranteed [1].

Quantum computing hardware has advanced significantly in a short spam of time. While current devices remain in the noisy intermediate-scale quantum (NISQ) era, the trajectory of development has motivated governments, standards bodies, and the broader cryptographic community to act in anticipation of a cryptographically relevant quantum computer. The National Institute of Standards and Technology (NIST) formalised this urgency by initiating a post-quantum cryptography standardisation process in 2016, culminating in 2022 with the announcement of the first standardised quantum-resistant algorithms: three of the four of which are based on lattice problems [2].

Among the candidate families for post-quantum cryptography, lattice-based schemes have emerged as the leading approach. They offer strong worst-case to average-case security reductions, practical computational efficiency through polynomial ring arithmetic and the Number Theoretic Transform, and the flexibility to support a wide range of cryptographic primitives, from basic encryption and key encapsulation to fully homomorphic encryption and identity-based encryption, within a unified mathematical framework.

Despite these advantages, lattice-based cryptography presents significant engineering challenges. Translating theoretical constructions into correct, secure, and efficient software systems requires careful attention to parameter selection, noise management, polynomial arithmetic implementation, and the layering of security properties from IND-CPA encryption up to IND-CCA key encapsulation. Accessible, well-documented implementations that showcase these challenges remain limited.

This project addresses that gap. It implements two lattice-based public-key encryption schemes, a Module-LWE instantiation of the Lindner-Peikert construction and a Ring-LWR variant in Golang. Making use of the Lattigo v5 library, then extends both to an IND-CCA secure Key Encapsulation Mechanism via the Fujisaki-Okamoto transformation. The project provides formal security analysis for each layer, benchmarking results across three NIST-aligned security parameter sets, and a comprehensive test suite covering correctness, known-answer vectors, noise behaviour, and concurrency.

The report is structured as follows. @motivation establishes the post-quantum threat landscape and motivates the choice of lattice-based cryptography. @hard-problems introduces the mathematical foundations: SVP, CVP, and LWE. @lwe-analysis provides a comparative analysis of LWE variants. @fujisaki-okamoto covers the Fujisaki-Okamoto transformation used to achieve IND-CCA security. @lindner-peikert describes the full implementation in detail. @ind-cpa-analysis presents the formal IND-CPA security proof and concrete security analysis. @performance-evaluation reports benchmarking results and compares them with the NIST ML-KEM standard.




= Motivation for Lattice-Based Cryptography <motivation>



The digital infrastructure of modern society from financial systems, government communications or any kind of digital communication relies  (mainly) on public-key cryptographic algorithms such as RSA and elliptic curve cryptography (ECC). These systems have provided security guarantees for nearly four decades, used in the computational difficulty of problems like integer factorisation and discrete logarithm computation. However, this cryptographic security is facing a big threat from quantum computing. In 1994, Shor demonstrated that quantum computers could solve these problems in polynomial time, rendering current public-key systems vulnerable [1]. As quantum computing technology advances swiftly, practical quantum computers breaking our current security protocols becomes no longer theoretical.

This urgency has motivated a transition to post-quantum cryptography algorithms which are resistant to both classical and quantum attacks. The National Institute of Standards and Technology formalised this imperative in 2022 by announcing the first standardised quantum-resistant cryptographic algorithms [2]. Among the post quantum choices, lattice-based cryptography has emerged as the most practical and theoretically sound approach, offering strong security guarantees, computational efficiency, and versatility in supporting diverse cryptographic primitives [3].

Researching lattice-based cryptography has given me a commitment to researching the mathematical foundations of post-quantum security. Deepening my understanding of the Learning With Errors (LWE) problem and the Shortest Vector Problem has provided a technical foundation for investigating new cryptographic primitives. This project has been a primary motivator because it highlights the challenges involved in building systems that can withstand quantum-specific attacks. As the field moves toward new standards, I plan to apply these skills to contribute to the ongoing development and cryptanalysis of schemes that will define the future of digital security.

== The Quantum Threat

The emergence of quantum computing represents an interesting shift in computational capability of which poses a threat to the cryptographic foundations of digital security. Traditional public-key cryptographic systems, which have protected sensitive communications and transactions for decades, rely on the computational hardness of problems such as integer factorisation and discrete logarithm computation. However, the development of quantum computers introduces a new threat model in which these problems become irrelevant through quantum algorithms, rendering current cryptographic defenses irrelevent.

=== Quantum Computing Development

Quantum computing exploits the principles of quantum mechanics superposition, entanglement, and interference to perform computations fundamentally differently from classical computers. While quantum computers are still in early stages of development, significant progress has been made in a swift amount of time. Technology companies and research institutions have invested heavily in quantum computing research, resulting in powerful quantum processing power.

Current quantum computers remain in the noisy intermediate-scale quantum (NISQ) era, characterised by devices with 50-1000 qubits but limited error correction capabilities [1]. However, experts project that quantum computers with sufficient power to break current cryptographic systems could emerge within the next decade[2]. With how quickly technology had advanced in recent years, I would wager it could be far sooner than these estimates.

=== Vulnerability of Current Cryptography

In 1994, Peter Shor developed a polynomial-time quantum algorithm capable of solving both the integer factorisation problem and the discrete logarithm problem [1]. This result revealed that the mathematical foundations at the base of RSA, elliptic curve cryptography (ECC) are vulnerable to quantum attacks. Shor's algorithm can efficiently break 2048-bit RSA encryption or 256-bit elliptic curves on a sufficiently powerful quantum computer, whereas classical algorithms would require, theoretically, millions of years to complete the same task.

The implications are clear. Public-key cryptography is imperative for critical infrastructure including financial systems, healthcare networks, government communications, and E-commerce platforms. Digital signatures, key establishment protocols, and authenticated communications all rely on the hardness of factorisation and discrete logarithm problems. A quantum computer capable of running Shor's algorithm at scale would compromise the confidentiality and authenticity guarantees upon which modern security architectures depend.

=== Harvest now, Decrypt now

The concept of "Harvest Now, Decrypt Later" is a critical concern in the post-quantum era. This threat describes an attack scenario where an adversary records (or "harvests") large amounts of sensitive, currently encrypted data that is protected by today's public-key cryptosystems[7]. While these systems are considered secure against classical computers, they will be rendered insecure by a sufficiently powerful quantum, which could efficiently break the underlying mathematical problems (like factoring and discrete logarithms) [2]. (like RSA or Elliptic Curve Cryptography).

The "decrypt later" part of the threat involves storing this harvested data and waiting until a reasonable quantum computer is available, which is estimated to be  any time within the next decade to then decrypt the archived data [7], [8]. This poses a significant risk to information requiring long-term confidentiality, such as government secrets, medical records, or intellectual property.


=== Timeline and Risk Assessment

The timeline for practical quantum computers capable of breaking cryptographic systems remains uncertain, with estimates ranging from less than a decade to several decades depending on technological progress and unforeseen breakthroughs. However, this uncertainty itself shows a significant risk factor. Cryptographic systems deployed today may remain in use for 20-30 years or longer, especially in critical infrastructure environments where legacy systems are required. So, even if quantum computers capable of breaking current encryption do not emerge for 15 years, sensitive data encrypted today with current methods could be decrypted.

In response to this threat, organisations, standardisation bodies, and governments have recognised the urgency of transitioning to post quantum cryptographic algorithms. The National Institute of Standards and Technology (NIST) formalised this imperative in 2022 by announcing the first standardised quantum-resistant cryptographic algorithms [2].

== Why Lattice-Based Cryptography?

Amongst the various post-quantum cryptographic choices evaluated by standardisation bodies, lattice-based cryptography stands out as the most practical and theoretically sound approach. Lattice problems, which involve finding short vectors in high dimensional lattices, appear to resist both classical and quantum attacks [1]. Unlike problems such as integer factorisation or discrete logarithms, which are vulnerable to Shor's algorithm, lattice problems do not admit known polynomial-time quantum algorithms, providing a strong foundational basis for long-term security [2]. The mathematical structure of lattices enables the construction of cryptographic primitives, including encryption, digital signatures, key establishment, and more advanced schemes such as fully homomorphic encryption, all within a theoretical framework. This section examines the key motivations for adopting lattice-based cryptography as the foundation for post-quantum security.

=== Quantum Resistance

The primary advantage of lattice-based cryptography is its resistance to quantum attacks. Shor's algorithm, which breaks RSA and elliptic curve cryptography in polynomial time on a quantum computer, relies on the ability to solve the order finding problem [1]. Lattice problems, by contrast, do not display this vulnerability.

The hardness of problems such as the Shortest Vector Problem (SVP) and the Learning With Errors (LWE) problem appears to persist even with the aid of quantum computers, with no known quantum algorithms offering exponential speedup [2]. This quantum resistant solution provides confidence that lattice-based cryptographic systems will remain secure even as quantum computing technology grows.

=== Theoretical Foundations

Lattice-based cryptography is built upon well established mathematical foundations rooted in lattice theory and computational complexity theory. The hardness of lattice problems has been heavily studied by the cryptographic community, with formal proofs of security reduction from worst-case lattice problems to average-case instances in cryptographic constructions [5].

This theoretical scrutiny has provided formal security guarantees that distinguish lattice-based schemes from other post quantum proposals. The Learning With Errors (LWE) problem, introduced by Regev, has become an important factor of lattice-based cryptography, offering a clean mathematical framework that connects to other hard problems in lattice theory [3]. The theoretical complexity of lattice-based foundations is shown by the many choice of schemes that can be built upon them, from basic encryption and digital signatures to advanced constructions such as attribute-based encryption and functional encryption.

=== Computational Efficiency

Beyond security considerations, lattice-based cryptography offers significant practical advantages in terms of computational efficiency and implementation flexibility. Lattice-based schemes are fundamentally simpler than many classical public-key systems in their computational requirements, relying primarily on matrix and vector operations and polynomial arithmetic rather than complex number theoretic computations [4].

This simplicity translates to efficient implementations across diverse computing platforms, from embedded systems and IoT devices with limited computational resources to high performance servers managing critical infrastructure [2]. Key generation, encryption, and signature operations in lattice-based systems are typically polynomial-time operations with manageable constant factors, making them practical for real-world deployment.


== Versatility and Advanced Primitives

One of the most compelling motivations for adopting lattice-based cryptography is its versatility in supporting a wide range of cryptographic primitives. Unlike some post quantum alternatives that excel in specific applications but struggle to provide comprehensive cryptographic functionality, lattice-based constructions enable the implementation of practically all essential cryptographic operations within a unified mathematical framework. This versatility not only simplifies the cryptographic system but also reduces the attack surface by minimising the need for multiple incompatible cryptographic approaches.



== Standardisation

The transition from theoretical constructions to deployed security systems requires rigorous standardisation, practical implementation guidance, and careful deployment planning. Lattice-based cryptography has progressed further through this pipeline than alternative post-quantum approaches, with standardised algorithms, reference implementations, and growing deployment experience.

=== NIST Post-Quantum Cryptography Process

The National Institute of Standards and Technology initiated its Post Quantum Cryptography Standardisation Process in 2016, recognising the urgent need for quantum resistant cryptographic standards before large scale quantum computers emerge [2]. This process represented a comprehensive evaluation of post quantum cryptographic algorithms, involving the cryptographic community in an effort to identify, analyse, and standardise quantum resistant alternatives.

In July 2022, NIST announced its first standardised post quantum cryptographic algorithms, with three of the four selected algorithms based on lattice problems [2]. CRYSTALS-Kyber was designated as the primary algorithm for general encryption and key establishment, whilst CRYSTALS-Dilithium was selected as the primary digital signature scheme. FALCON was chosen as an alternative signature scheme for applications requiring smaller signatures. This representation of lattice-based approaches validates the cryptographic community's confidence in their security.




== Lattice-Based vs. Alternative Post-Quantum Approaches

While lattice-based cryptography has emerged as the leading post-quantum approach, it is not alone in terms of quantum-resistant alternatives. The NIST post quantum standardisation process evaluated submissions across many different cryptographic families lattice-based, code-based, hash-based schemes are some notable motions [8]. Each iteration offers distinct advantages in different mathematical disciplines, however lattice-based implementations is the primarily in the final standardisation results, with three of four initially selected algorithms being lattice-based [2].

Code-based cryptography, shown by the McEliece cryptosystem, represents one of the oldest post quantum approaches, proposed in 1978 [8]. These systems derive security from the hardness of decoding random linear codes, a problem that remains difficult even for quantum computers. Code-based encryption schemes offer strong security guarantees with minimal computational requirements for encryption and decryption operations. However, they suffer from extremely large key sizes. At 128-bit security levels, McEliece requires public keys exceeding 8 million bits, compared to approximately 12,000 bits for equivalent lattice-based schemes [9]. This substantial overhead makes code-based systems impractical for bandwidth constrained environments and resource limited devices.

Hash-based signature schemes offers quite conservative security foundations, relying solely on the security of cryptographic hash functions rather than unproven mathematical hardness assumptions [8]. Schemes such as SPHINCS+, selected by NIST as a standardised signature algorithm, provide quantum resistance with minimal computational requirements for signing and verification. The primary advantage of hash-based signatures is their well understood security model. Unlike lattice, code, or other schemes, hash-based signatures require no assumptions about the hardness of specific mathematical problems beyond the security of the hash function. However, hash-based schemes face significant limitations. They are signature-only constructions, providing no mechanism for encryption or key establishment, requiring complementary cryptographic systems for complete security solutions [9].

Lattice-based cryptography distinguishes itself through versatility and balanced characteristics. Unlike code-based schemes restricted to encryption or hash-based schemes limited to signatures, lattice constructions efficiently implements its cryptographic primitives within its mathematical disapline. Lattice-based schemes achieve moderate key sizes, signatures, and ciphertexts far smaller than code-based alternatives whilst significantly more compact than stateless hash-based signatures. The computational efficiency of lattice operations enables practical performance across diverse platforms [9]. Most significantly, lattice-based systems have undergone rigorous cryptanalytic scrutiny from the community for over two decades without suffering any fundamental breaks that have compromised other approaches.
#pagebreak()
= Hard Problems on Lattices <hard-problems>

== Introduction to Lattice Theory

A lattice is a mathematical structure that can be understood as a regular, infinite arrangement of points in n-dimensional space. More formally, a lattice $cal(L)$ is defined by a set of linearly independent basis vectors ${bold(b)_1, bold(b)_2, ..., bold(b)_n}$ in $RR^n$. The lattice consists of all integer linear combinations of these basis vectors [5]:

$ cal(L)(bold(b)_1, ..., bold(b)_n) = {sum_(i=1)^n z_i bold(b)_i : z_i in ZZ} $

where $ZZ$ represents the set of integers. The basis vectors can be arranged into a matrix $bold(B) = [bold(b)_1 | bold(b)_2 | ... | bold(b)_n]$, known as the basis matrix. Using this notation, any lattice point can be expressed as $bold(B) bold(z)$ where $bold(z)$ is a vector of integers.

An important property of lattices is that a single lattice can be represented by infinitely many different bases. While the lattice points themselves remain fixed, the choice of basis vectors can vary. This non-uniqueness of basis representation is central to the security of lattice-based cryptography, as finding a "good" basis (one with short, nearly orthogonal vectors) from a "bad" basis (with long, skewed vectors) is very difficult.

The dimension of a lattice is determined by the number of basis vectors, and most cryptographic applications work with lattices in high dimensions, typically ranging from several hundred to several thousand dimensions. In these high-dimensional spaces, geometric intuition from two or three dimensions often fails, and computational problems that seem straightforward become exponentially much more difficult [5].

Two fundamental quantities associated with lattices are important for understanding their hardness properties. The minimum distance $lambda_1(cal(L))$ is the length of the shortest non-zero vector in the lattice. The successive minima $lambda_i(cal(L))$ generalise this concept, where $lambda_i$ is the smallest radius such that the sphere of that radius centred at the origin contains at least $i$ linearly independent lattice vectors.


== The Shortest Vector Problem (SVP)

The Shortest Vector Problem is one of the most fundamental computational problems in lattice-based cryptography. It asks a simple question: given a lattice basis, find the shortest non-zero vector in the lattice. Despite its straightforward nature, SVP is believed to be computationally hard, and this hardness forms the security foundation for numerous cryptographic schemes.

=== Problem Definition

Given a lattice basis $bold(B) = {bold(b)_1, bold(b)_2, ..., bold(b)_n}$ in $RR^n$, the Shortest Vector Problem asks to find a non-zero lattice vector $bold(v) in cal(L)(bold(B))$ that minimises the Euclidean norm $||bold(v)||$. Formally:

*SVP*: Find $bold(v) = sum_(i=1)^n z_i bold(b)_i$ where $z_i in ZZ$ (not all zero) such that $||bold(v)|| = lambda_1(cal(L))$

where $lambda_1(cal(L))$ denotes the length of the shortest non-zero vector in the lattice.

To illustrate SVP, consider a simple two-dimensional example. Given basis vectors $bold(b)_1 = (6, 2)$ and $bold(b)_2 = (3, 7)$, we can generate lattice points by taking integer linear combinations. The following C++ code demonstrates this concept:
#pagebreak()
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

Running this code finds that the shortest vector is (-3, 5) with length 5.83, obtained through the combination $-1 dot bold(b)_1 + 1 dot bold(b)_2$. Notice that this shortest vector is significantly shorter than the basis vectors themselves (which have lengths 6.32 and 7.62), demonstrating that the shortest lattice vector often requires clever combinations of basis vectors rather than simply being one of the basis vectors.

=== Computational Complexity

The Shortest Vector Problem is computationally hard. In 1981, van Emde Boas proved that SVP is NP-hard under randomised reductions when the solution must be exact [5]. For approximate versions of SVP, where we seek a vector within some factor $gamma$ of the shortest vector, the hardness depends on the approximation factor. Ajtai showed in 1998 that SVP is NP-hard to approximate within factors slightly larger than 1, establishing that even finding near-optimal solutions is difficult [5]. The best known classical algorithms for solving exact SVP have exponential running time in the lattice dimension $n$.

In typical cryptographic applications, lattice dimensions range from 512 to over 1024. At these dimensions, even quantum algorithms offer only slight improvements over classical approaches. Grover's algorithm provides at most a quadratic speedup, reducing the exponent but not eliminating the exponential barrier. This resistance to quantum attacks distinguishes SVP from problems like integer factorisation.

The hardness of SVP in high dimensions stems from the geometric complexity of lattices. As dimension increases, the number of lattice vectors grows exponentially, and the relationships between vectors become increasingly difficult to analyse. Finding the shortest vector requires searching through an enormous space of possible combinations, with no known efficient shortcuts.

=== Cryptographic Applications

The hardness of SVP plays a direct role in the security of several cryptographic constructions. The most known application is the GGH cryptosystem, proposed by Goldreich, Goldwasser, and Halevi in 1997. In GGH encryption, the public key is a "bad" basis (with long, nearly parallel vectors) while the private key is a "good" basis (with short, nearly orthogonal vectors) for the same lattice [4]. The security of GGH relies on the difficulty of finding short vectors given only the bad basis. An attacker attempting to decrypt without the private key must essentially solve SVP or a related problem.

SVP hardness provides the foundation for worst-case to average-case reductions in lattice cryptography. Many modern schemes, particularly those based on Learning With Errors, derive security from the guarantee that solving random instances would require solving the hardest SVP instances. This connection, formalised through theoretical reductions, means that breaking typical cryptographic instances would imply efficient algorithms for SVP, something widely believed to be impossible [3]. SVP also appears in cryptanalysis contexts, where many attacks on lattice-based schemes ultimately reduce to solving SVP or approximations thereof. The security parameters of deployed systems are chosen based on the known complexity of SVP-solving algorithms, with dimension and modulus selected to ensure that even powerful adversaries cannot feasibly find short vectors.

== The Closest Vector Problem (CVP)

The Closest Vector Problem represents another fundamental computational challenge in lattice theory. While SVP asks for the shortest vector in a lattice, CVP asks which lattice point is closest to an arbitrary target point that may not lie in the lattice. This seemingly small difference makes CVP at least as hard as SVP and central to many cryptographic applications.

=== Problem Definition

Given a lattice basis $bold(B) = {bold(b)_1, bold(b)_2, ..., bold(b)_n}$ in $RR^n$ and a target vector $bold(t) in RR^n$ (not necessarily in the lattice), the Closest Vector Problem asks to find the lattice vector $bold(v) in cal(L)(bold(B))$ that minimises the distance to $bold(t)$. Formally:

*CVP*: Find $bold(v) = sum_i z_i bold(b)_i$ where $z_i in ZZ$ such that $||bold(t) - bold(v)||$ is minimised

The solution to CVP is the lattice point closest to the target in Euclidean distance. To illustrate, consider a two-dimensional lattice with basis $bold(b)_1 = (4, 0)$ and $bold(b)_2 = (2, 5)$, and target point $bold(t) = (7, 8)$. By systematically checking integer combinations of the basis vectors, we can find that the closest lattice point is $(8, 10)$, obtained through $1 dot bold(b)_1 + 2 dot bold(b)_2$, which lies at distance 2.24 from the target. This demonstrates that even when a target point falls between lattice points, we can identify the nearest lattice vector through systematic search, though this becomes exponentially harder in high dimensions.

=== Computational Complexity

The Closest Vector Problem is at least as hard as SVP and is believed to be even more difficult. CVP is NP-hard in its exact form, and this hardness extends to approximate versions with relatively small approximation factors [5]. The relationship between CVP and SVP is fundamental: CVP can be reduced to SVP, showing that any algorithm solving SVP efficiently could also solve CVP efficiently.

The best known algorithms for exact CVP have time complexity similar to or worse than those for SVP, typically exponential in the lattice dimension. For cryptographically relevant dimensions ($n >= 512$), solving CVP exactly is computationally infeasible with current and foreseeable technology. Even approximate CVP, where we seek a lattice point within some factor of the closest point, remains hard for moderate approximation factors.

Quantum computers do not significantly change the complexity landscape for CVP. While quantum algorithms provide some speedup, they do not break the exponential barrier that makes CVP hard in high dimensions. This quantum resistance is crucial for post-quantum cryptography. The hardness of CVP in high dimensions arises from the geometric structure of lattices. The fundamental domain, the region of space closer to the origin than to any other lattice point becomes exponentially complex as dimension increases. Finding which lattice point is closest to an arbitrary target requires navigating this complex geometry, a task that grows exponentially harder with dimension.

=== Cryptographic Applications

CVP plays a direct role in several cryptographic schemes and attack scenarios. In the NTRU cryptosystem, one of the early practical lattice-based encryption schemes, decryption essentially involves solving a CVP instance. The legitimate recipient, who possesses the private key (a good lattice basis), can efficiently find the closest lattice point. However, an attacker without this key faces the full hardness of CVP [4].

CVP hardness is also important to bounded distance decoding, a problem that appears in code-based and lattice-based cryptography. Given a received noisy codeword, bounded distance decoding asks to find the nearest codeword, which is precisely a CVP instance. The Learning With Errors problem, which is used for many modern lattice schemes including NIST standardised algorithms, can be viewed as a "noisy" version of CVP [3].

In cryptanalysis, CVP appears when attempting to break lattice-based schemes. Many attack strategies reduce to solving CVP instances, and the security of deployed systems depends on CVP remaining computationally hard. Security parameters are chosen to ensure that CVP instances arising from attacks are beyond the reach of known algorithms. The relationship between CVP and other lattice problems provides additional security guarantees. Since CVP is at least as hard as SVP, schemes whose security reduces to CVP benefit from the extensive study of SVP hardness.

== Learning With Errors (LWE)

The Learning With Errors problem, introduced by Oded Regev in 2005, represents a significant change in lattice-based cryptography. Unlike classical lattice problems that operate directly on geometric structures, LWE can be understood as solving noisy linear equations: a formulation that naturally leads to practical cryptographic schemes. The remarkable feature of LWE is its connection to worst-case lattice problems: breaking average LWE instances would require solving the hardest known lattice problems such as  CVP [3].

=== Problem Definition

The Learning With Errors problem asks whether we can recover a secret vector $bold(s)$ from noisy linear equations. Given a secret vector $bold(s) in ZZ_q^n$ (where $ZZ_q$ denotes integers modulo $q$), the LWE problem provides access to samples of the form:

$ (bold(a)_i, b_i = angle.l bold(a)_i, bold(s) angle.r + e_i mod q) $

where $bold(a)_i in ZZ_q^n$ is chosen uniformly at random, $e_i in ZZ_q$ is a small error term drawn from an error distribution (typically a discrete Gaussian), and $angle.l dot, dot angle.r$ denotes the inner product.

Formally, we distinguish two versions of LWE:

*Search-LWE*: Given $m$ samples $(bold(a)_i, b_i)$, recover the secret vector $bold(s)$.

*Decision-LWE*: Given $m$ samples, distinguish whether they follow the LWE distribution (with some fixed secret $bold(s)$ and small errors) or are uniformly random pairs from $ZZ_q^n times ZZ_q$.

These two versions are polynomially equivalent: an efficient algorithm for one problem can be converted to an efficient algorithm for the other with only minimal overhead [3].

The error distribution is crucial to LWE's security. Typically, errors are drawn from a discrete Gaussian distribution with parameter $alpha dot q$, where $alpha$ is a noise rate parameter that controls the magnitude of errors relative to the modulus $q$. If errors are too small, the problem becomes easy (simply round $angle.l bold(a)_i, bold(s) angle.r$ to the nearest integer). If errors are too large, the samples become indistinguishable from random, making the problem information-theoretically impossible. The cryptographically interesting regime lies in between, where errors are large enough to hide the secret but small enough that information remains.

=== Hardness and Reductions

The security of LWE rests on remarkable worst-case to average-case reductions from lattice problems. Regev proved that if there exists an efficient algorithm that solves LWE on average (for random secrets and random samples), then there exists an efficient quantum algorithm for solving lattice problems in the worst case, even on the hardest instances [3]. This reduction is transformative for cryptography: it means that breaking typical LWE instances would require capabilities extending far beyond cryptanalysis to solving lattice problems that have resisted decades of algorithmic research.

The reduction works roughly as follows: Given a hard lattice problem instance , the reduction transforms it into many LWE instances. If an attacker could solve these LWE instances efficiently, the reduction would use those solutions to solve the original hard lattice problem. Since we believe the lattice problem is intractable, we conclude that LWE must also be hard. This reasoning provides strong confidence in LWE-based cryptography.


=== Cryptographic Significance

LWE has become the foundation for a rich variety of cryptographic constructions, providing functionality far beyond traditional public-key encryption. Its natural algebraic structure and strong security guarantees make it an exceptionally versatile building block for modern cryptographic schemes.

The most direct application of LWE is public-key encryption. In a basic LWE-based encryption scheme, the public key consists of LWE samples (with the private key being the secret vector $bold(s)$), and encryption involves combining these samples with a message. The security relies on the decision-LWE assumption: without knowledge of $bold(s)$, ciphertexts are computationally indistinguishable from random. Numerous practical encryption schemes build on this foundation, with optimisations for efficiency and additional properties.

Beyond encryption, LWE enables several advanced cryptographic primitives that are difficult or impossible to construct from traditional assumptions:

*Fully Homomorphic Encryption (FHE)*: LWE-based schemes allow arbitrary computations on encrypted data without decryption. This breakthrough, first achieved by Gentry in 2009, revolutionised possibilities for secure cloud computing and privacy-preserving data analysis [6].

*Identity-Based Encryption (IBE)*: LWE enables IBE schemes where any string (such as an email address) can serve as a public key, eliminating complex certificate infrastructure.

*Attribute-Based Encryption (ABE)*: LWE supports encryption schemes where access is controlled by logical predicates over attributes, enabling fine-grained access control.

LWE's versatility stems from its algebraic properties. The problem naturally supports homomorphic operations: given LWE samples encrypting values $m_1$ and $m_2$, we can efficiently compute a sample encrypting $m_1 + m_2$. This additive homomorphism, combined with careful noise management techniques, enables the construction of sophisticated cryptographic protocols.




#pagebreak()

= Analysis of LWE Variants <lwe-analysis>

== The Learning With Errors Problem

The LWE problem asks us to distinguish between two types of samples. Given pairs ($bold(a)$, $b$) where $bold(a)$ is a random vector in $ZZ_q^n$ and $b$ is either:
- $b = angle.l bold(a), bold(s) angle.r + e mod q$ (LWE sample), or
- completely random (uniform sample)

Here $bold(s)$ is a secret vector and $e$ is a small error from a distribution like discrete Gaussian. The search version asks to recover $bold(s)$ given multiple LWE samples.


== Ring-LWE

=== Definition and Structure

Ring-LWE restricts the problem to polynomial rings, typically $R = (ZZ[x])/(f(x))$ where $f(x)$ is a cyclotomic polynomial of degree $n$. Could look like ($a$, $b = a circle.stroked.tiny s + e$) where $a$, $s$, $e$ are polynomials in $R_q = R\/q R$, and $circle.stroked.tiny$ represents polynomial multiplication modulo $f(x)$.

=== Efficiency Advantages

Lyubashevsky, Peikert, and Regev showed that Ring-LWE has worst-case to average-case reductions from ideal lattice problems [10]. While ideal lattices are more structured than general lattices, research haven't found attacks that exploit this structure effectively.

The advantage of Ring-LWE is efficiency. Key sizes drop from megabytes to just a few kilobytes, and operations become much faster thanks to the Number Theoretic Transform (NTT), which enables $O(n log n)$ polynomial multiplication.

=== Security Considerations

Ring-LWE is well deployed in real systems. It forms the basis for many NIST post-quantum candidates and is used in homomorphic encryption schemes. The main concern is whether ideal lattice problems might be easier than general lattice problems, though no evidence of this has occured yet.

== Module-LWE

=== Bridging Standard and Ring-LWE

Module-LWE generalises both LWE and Ring-LWE by working with modules over polynomial rings. For a polynomial ring $R$ and module rank $d$, samples are ($bold(a)$, $b = angle.l bold(a), bold(s) angle.r + e$) where $bold(a)$, $bold(s) in R_q^d$ and $e in R_q$.

When $d = 1$, this is Ring-LWE. When $d = n$ and $R = ZZ$, this is standard LWE. In between, we get a flexible middle ground.

=== Flexibility and Trade-offs

Module-LWE provides what many consider the best advantage to disadvantage ratio. Langlois and Stehlé showed it has security reductions from module lattice problems [11], which are more structured than general lattices but less restrictive than ideal lattices.

The key advantage is flexibility. By adjusting the module rank $d$, you can tune the security-efficiency trade-off. Want more security? Increase $d$. Need better performance? Decrease $d$. This flexibility is why NIST selected Module-LWE schemes for standardisation.

Module-LWE is one of the NIST-selected algorithms CRYSTALS-Kyber (key encapsulation) and CRYSTALS-Dilithium (digital signatures). This reflects the cryptographic community's confidence that Module-LWE has the right balance for practical post-quantum cryptography.

== Binary LWE

Binary-LWE restricts the secret to binary vectors: $bold(s) in {0, 1}^n$. This variant emerged from practical needs in fully homomorphic encryption, where small secrets help control noise during operations.

Micciancio proved that Binary-LWE is at least as hard as standard LWE [12], though the reduction requires more samples. Later work by Brakerski et al showed hardness under classical reductions.

The downside is that binary secrets make the problem easier to attack using methods which combine lattice reduction with meet-in-the-middle techniques. This means you need larger parameters to achieve the same security level as standard LWE.

Binary-LWE is useful in homomorphic encryption libraries like HElib and Microsoft SEAL, where the smaller secret representation reduces ciphertext expansion and simplifies certain operations.

== Learning with Rounding (LWR)

Learning with Rounding (LWR) was introduced by Banerjee, Peikert, and Rosen as a deterministic variant of LWE [13]. Instead of adding random error, LWR uses rounding to create pseudorandomness. Samples take the form ($bold(a)$, $b$) where $bold(a) in ZZ_q^n$ and $b$ is computed by rounding the inner product $angle.l bold(a), bold(s) angle.r$ from modulus $q$ down to a smaller modulus $p$. The rounding operation replaces the explicit error term with deterministic noise.

Banerjee et al. proved that LWR is pseudorandom assuming the hardness of LWE [13]. The reduction shows that if you can distinguish LWR samples from random, you can solve LWE.

The main advantage is that no error sampling is needed, avoiding complexity and potential side-channel vulnerabilities of discrete Gaussian sampling. However, LWR requires larger moduli than LWE for comparable security since the rounding operation provides less noise than sampled errors. The deterministic nature means smaller ciphertext sizes but requires more careful parameter selection.

LWR appears in several post-quantum schemes where its deterministic nature is valuable. It's used in the Saber key encapsulation mechanism, which was a NIST finalist. The absence of error sampling makes implementations simpler and potentially more resistant to timing attacks, which is attractive for embedded systems and constrained devices.

== Ring Learning with Rounding (Ring-LWR)

=== Deterministic Alternative to LWE

Ring-LWR combines the structural efficiency of Ring-LWE with the deterministic approach of LWR. Samples take the form ($a$, $b$) where $a$ is a polynomial in $R_q = (ZZ[x])/(f(x))$ and $b$ is computed by rounding the polynomial product $a circle.stroked.tiny s$ from modulus $q$ down to modulus $p$. This combines the compact representation of ring-based problems with the deterministic noise of rounding.

=== Implementation Simplifications

Alwen et al. extended the LWR hardness results to the ring setting [14], showing reductions from Ring-LWE. Ring-LWR achieves the small key sizes and fast NTT-based operations of Ring-LWE while getting rid of error sampling overhead. However, it has both the ideal lattice structure concerns of Ring-LWE and the larger modulus requirements of LWR. The combination makes it suitable for resource constrained environments where both bandwidth and computational power are limited.

The Saber key encapsulation mechanism uses Module-LWR, a generalisation of Ring-LWR, and was selected as a NIST alternate candidate. Its performance characteristics and implementation simplicity made it competitive with other schemes.

== Comparative Analysis


=== Security Comparison

#figure(
  table(
    columns: 4,
    align: left,
    [*Variant*], [*Security Basis*], [*Reduction Type*], [*Structure Risk*],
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

=== Efficiency Comparison

#figure(
  table(
    columns: 4,
    align: left,
    [*Variant*], [*Key Size*], [*Computation*], [*Error Sampling*],
    [LWE], [1 MB], [Slow], [Required],
    [Ring-LWE], [1 KB], [Fast], [Required],
    [Module-LWE], [2-4 KB], [Fast], [Required],
    [Binary-LWE], [1 MB], [Slow], [Not needed],
    [LWR], [1 MB], [Slow], [Not needed],
    [Ring-LWR], [1 KB], [Fast], [Not needed],
  ),
  caption: [Efficiency characteristics across LWE variants for 128-bit security]
)

Ring-based variants show efficiency advantages with key sizes reduced by three orders of magnitude compared to standard LWE. The elimination of error sampling in rounding-based variants (LWR and Ring-LWR) simplifies implementation and reduces side-channel vulnerabilities, though this comes at the cost of requiring larger modulus for equivalent security.

Module-LWE has achieved the strongest endorsement from NIST, with both CRYSTALS-Kyber and CRYSTALS-Dilithium selected for standardisation. This proovs its optimal balance between security assurances and practical performance. Rounding-based variants like Saber (using Module-LWR) remain viable alternatives, particularly for constrained environments where deterministic operations are preferred.

#pagebreak()

= Fujisaki-Okamoto Transformation <fujisaki-okamoto>

== Introduction

The Fujisaki-Okamoto (FO) transformation is a cryptographic technique that converts weakly secure public-key encryption schemes into very secure ones. Originally proposed by Fujisaki and Okamoto in 1999, this transformation has become the primary method for achieving chosen-ciphertext attack (CCA) security in post-quantum cryptographic schemes [15].

The transformation takes a public-key encryption (PKE) scheme with only indistinguishability under chosen-plaintext attack (IND-CPA) security and produces a key encapsulation mechanism (KEM) that achieves indistinguishability under adaptive chosen-ciphertext attack (IND-CCA2) security in the random oracle model [16]. This capability is crucial for post-quantum cryptography, where constructing directly CCA-secure schemes from lattice-based assumptions is much more challenging than achieving CPA security.

== Historical Development

The original FO transformation was introduced in 1999 at CRYPTO by Eiichiro Fujisaki and Tatsuaki Okamoto, who were researchers at NTT laboratories in Japan [17]. In their seminal paper titled "Secure Integration of Asymmetric and Symmetric Encryption Schemes," they described how to combine any one-way (OW-CPA) secure asymmetric encryption scheme with any one-time secure symmetric encryption scheme into a hybrid encryption scheme that achieves IND-CCA security in the random oracle model [15].

An updated and corrected version of their work was published in the Journal of Cryptology in 2013, which fixed several bugs and provided cleaner formal proofs with better security bounds [16]. The 2013 version also removed certain restrictive requirements from the original formulation, such as the need for the symmetric encryption scheme to be deterministic and bijective.

== Core Mechanism

The FO transformation operates through a process called "derandomisation" combined with re-encryption verification. The basic idea is that instead of using fresh random coins for encryption, the transformation derives the randomness from the message itself using a hash function modeled as a random oracle [18].

During decryption, the scheme performs a critical re-encryption step where the decrypted message is re-encrypted to verify whether the correct encryption randomness was used. If the re-encryption matches the original ciphertext, the decryption is accepted; otherwise, it is rejected [19]. This verification mechanism prevents ciphertext malleability attacks, which are the primary concern in achieving CCA security.

== Modern Variant: Hofheinz-Hövelmanns-Kiltz Analysis

In 2017, Hofheinz, Hövelmanns, and Kiltz published "A Modular Analysis of the Fujisaki-Okamoto Transformation," which provided a comprehensive modular framework for understanding and applying FO transformations [18]. This work addressed several limitations of the original analysis, including the need for perfectly correct schemes.

The 2017 analysis is important for lattice-based cryptography because it handles schemes with correctness errors, which are needed for many lattice-based constructions [18]. The modular approach breaks down the transformation into composable components, allowing for different trade-offs between security tightness, efficiency, and the required security level of the PKE scheme.

The construction presented in this work forms the basis for the FO transformation variant adopted in NIST's ML-KEM.

== Application to Lattice-Based Cryptography

The FO transformation has become vital in lattice-based post-quantum cryptography. Most lattice-based schemes in the NIST post-quantum standardisation process, including Kyber and Saber (two of the four finalists in the KEM category), use variants of the FO transformation to achieve CCA security [20].

Constructing efficient CCA-secure KEMs from lattice assumptions typically follows a two-phase approach: first, a passively-secure (IND-CPA) PKE scheme is constructed based on problems like Learning With Errors (LWE) or Ring-LWE, then the FO transformation is applied to obtain an IND-CCA secure KEM [21]. This approach is more practical than attempting to directly construct CCA-secure lattice-based schemes.

== Security in the Quantum Random Oracle Model

A critical consideration for post-quantum cryptography is security against quantum adversaries. The quantum random oracle model (QROM) extends the classical random oracle model by allowing adversaries to query hash functions in quantum superposition, which is necessary to model quantum attackers [18].

Targhi and Unruh were the first to prove that a variant of the FO transformation remains secure in the QROM, establishing that the technique provides genuine post-quantum security guarantees [22].

Recent research continues to improve QROM security proofs for FO-transformed schemes, addressing the handling of decryption failures, which introduce additional complications in lattice-based schemes [23].

== Performance Considerations

While the FO transformation provides strong security guarantees, it introduces significant computational overhead primarily through the re-encryption verification step. For lattice-based schemes like Kyber, this re-encryption can be computationally expensive, especially since lattice-based public keys are large [20].

Recent optimisations have focused on reducing the cost of hashing operations in the FO transformation. Duman et al. demonstrated that including only a small unpredictable portion of the public key (e.g., 32 bytes) in the hash function, rather than the entire key, maintains the same security guarantees while achieving 2-3x speedups in key generation and encapsulation for Kyber, and up to 40% improvement for Saber [20].

== Security Trade-offs and Variants

The FO transformation presents several design choices that create trade-offs between security tightness, efficiency, and the security assumptions on the underlying PKE scheme. The modular analysis framework reveals multiple transformation variants [18]:

- *Tight vs. non-tight reductions*: Some variants achieve tight security reductions with minimal security loss, while others have looser reductions but require weaker assumptions on the underlying PKE.

- *Efficiency trade-offs*: Different variants have varying ciphertext sizes and computational costs, with tighter reductions sometimes requiring larger ciphertexts.

- *Security level requirements*: Some transformations work with only OW-CPA secure schemes, while others require IND-CPA security but offer better efficiency.

The choice of variant depends on the specific requirements of the cryptographic application, balancing between provable security guarantees and practical performance needs.

== Side-Channel Vulnerabilities

While solving security problems related to ciphertext malleability, the re-encryption step in FO-transformed schemes has been shown to introduce side-channel vulnerabilities. Recent research has identified timing attacks and power analysis attacks that exploit the re-encryption verification process [24].

These vulnerabilities have led researchers to investigate alternatives to re-encryption that maintain security while reducing side-channel leakage. Hövelmanns et al. formalised the concept of "computational rigidity" as a sufficient property for achieving CCA security without relying solely on re-encryption [24]. This ongoing research aims to develop more implementation-friendly variants of the FO transformation.

== Handling Decryption Failures

One challenge in applying the FO transformation to lattice-based schemes is the presence of decryption failures: cases where correctly generated ciphertexts fail to decrypt to the original message due to noise in lattice-based cryptography. The original FO analysis required perfect correctness, which lattice-based schemes cannot provide [23].

Modern variants of the FO transformation carefully account for decryption failure probabilities in their security proofs. Hövelmanns et al. developed improved techniques for handling decryption failures in the QROM, showing that security can be maintained as long as the decryption failure rate is small [23]. Their analysis provides tighter bounds by distinguishing between computationally hard and statistically hard tasks related to finding decryption failures.



#pagebreak()


= Lindner-Peikert PKE Implementation <lindner-peikert>

My implementation illustrates  the Lindner-Peikert IND-CPA secure public-key encryption scheme in Golang, extended with a Fujisaki-Okamoto transformation to achieve IND-CCA security via a Key Encapsulation Mechanism (KEM). The codebase is organised across five source files: `main.go`, `fo.go`, `kem.go`, and their corresponding test files, each with a clearly separated responsibility. The Lattigo v5 library provides the underlying polynomial ring arithmetic, giving access to NTT-based multiplication and Montgomery reduction without re-implementing low-level number theory.

== Codebase Architecture

The project follows a layered cryptographic architecture. At the base is the polynomial ring provided by Lattigo. Above that, `main.go` implements two IND-CPA PKE schemes sharing a common interface. `fo.go` wraps either PKE scheme with the Fujisaki-Okamoto transform to provide derandomised encryption and re-encryption verification. `kem.go` builds the KEM on top of the FO layer, exposing the three standard KEM operations. The test files validate each layer independently, with unit tests, known-answer tests, and integration tests for the full KEM stack.

```
┌────────────────────────────────────┐
│          kem.go  (IND-CCA KEM)     │
├────────────────────────────────────┤
│     fo.go  (FO Transform Layer)    │
├──────────────────┬─────────────────┤
│  Module-LWE PKE  │  Ring-LWR PKE   │
│      main.go     │    main.go      │
├──────────────────┴─────────────────┤
│    Lattigo v5  ring.Ring / NTT     │
└────────────────────────────────────┘
```

== `main.go`:  Core PKE Schemes

=== Unified Interface and Data Structures

`main.go` defines the central cryptographic abstractions. The `PKEScheme` interface enforces a common API over both scheme variants:

```go
type PKEScheme interface {
    KeyGen() (*PublicKey, *SecretKey, error)
    Encrypt(pk *PublicKey, msg []byte) (*Ciphertext, error)
    Decrypt(sk *SecretKey, ct *Ciphertext) ([]byte, error)
    GetParameters() Parameters
}
```

The `Parameters` struct centralises all cryptographic parameters in one place, making it straightforward to switch security levels without touching scheme logic:

```go
type Parameters struct {
    N            int     // Ring dimension (power of 2)
    Q            uint64  // Ciphertext modulus
    P            uint64  // Plaintext modulus
    Sigma        float64 // Gaussian error standard deviation
    ModuleRank   int     // Module rank k
    UseRingLWR   bool    // Selects Ring-LWR vs Module-LWE
    RoundingBits int     // Bits truncated per coefficient in LWR
}
```

Keys and ciphertexts are represented as slices of `*ring.Poly` pointers. `PublicKey` holds the matrix $bold(A)$ (as a flat slice of $k^2$ polynomials in row-major order) and the vector $bold(b)$. `SecretKey` holds the secret vector $bold(s)$. `Ciphertext` holds two components `C0` and `C1`, corresponding to the two ciphertext parts of the Lindner-Peikert construction.

=== Parameter Selection and Mathematical Constraints

The default parameter set is:

```go
func DefaultParameters() Parameters {
    return Parameters{
        N:            256,
        Q:            65537,  // 2^16 + 1, Fermat prime
        P:            256,    // Full byte range
        Sigma:        0.5,    // Small noise for testing
        ModuleRank:   2,
        UseRingLWR:   false,
        RoundingBits: 10,
    }
}
```

The choice of $Q = 65537 = 2^(16) + 1$ as a Fermat prime is deliberate. For a radix-2 NTT to exist over $bb(Z)_Q [x] \/ (x^N + 1)$, the ring must contain a primitive $2N$-th root of unity, which requires $Q equiv 1 space (mod 2N)$. Since $65537$ is prime and $65537 - 1 = 65536 = 2^(16)$, it satisfies this condition for all $N$ up to $32768$, covering the entire parameter range of the implementation. This Fermat prime also enables efficient 16-bit hardware arithmetic in practice.

The plaintext modulus $P = 256$ is chosen to map each polynomial coefficient to exactly one byte, maximising data density. The scaling factor $Delta = floor(Q \/ P) = floor(65537 \/ 256) = 256$ places encoded bytes in the high-order bits of each coefficient, providing sufficient noise tolerance during decryption. Security is tuned via the module rank $k$ rather than $N$ alone: rank 2 targets 128-bit classical security, rank 3 targets 192-bit, and rank 4 targets 256-bit. Holding $N$ fixed at 256 (or 512) while varying $k$ preserves NTT performance while increasing the effective lattice dimension.

The noise parameter $sigma = 0.5$ is intentionally small for correctness testing and educational purposes. Production use would require $sigma approx 3.2$ as in ML-KEM (FIPS 203).

=== Module-LWE Scheme

==== Key Generation

The Module-LWE key generation follows Construction 1 from the IND-CPA security analysis. The secret vector $bold(s) in \{-1, 0, 1\}^(k N)$ is sampled from a ternary distribution. Ternary secrets are used in place of a Gaussian distribution following modern practice in schemes such as CRYSTALS-Kyber: ternary sampling is faster, avoids complex floating-point arithmetic, and the resulting Hermite Normal Form of Module-LWE is provably as hard as the standard form with Gaussian secrets. The matrix $bold(A) in R_q^(k times k)$ is sampled uniformly at random, and the error vector $bold(e) in R_q^k$ is drawn from a discrete Gaussian. The public key is then $bold(b) = bold(A) bold(s) + bold(e) mod q$.

The matrix-vector product is implemented with explicit accumulation to avoid unnecessary allocations:
#v(5em)
```go
for i := 0; i < k; i++ {
    accum := newPoly(m.ring)
    m.ring.MulCoeffsMontgomery(*A[i*k+0], *s[0], *accum)
    for j := 1; j < k; j++ {
        tmp := newPoly(m.ring)
        m.ring.MulCoeffsMontgomery(*A[i*k+j], *s[j], *tmp)
        m.ring.Add(*accum, *tmp, *accum)
    }
    m.ring.Add(*accum, *e[i], *b[i])
}
```

`MulCoeffsMontgomery` performs coefficient-wise multiplication in Montgomery representation, keeping operands in the NTT domain throughout to avoid redundant forward and inverse transforms.

==== Encryption

Encryption samples an ephemeral ternary vector $bold(r) in \{-1, 0, 1\}^(k N)$ and two error polynomials $bold(e)_1 in R_q^k$, $e_2 in R_q$. The ciphertext components are:

$ bold(c)_0 = bold(A)^top bold(r) + bold(e)_1 mod q $
$ c_1 = bold(b)^top bold(r) + e_2 + Delta dot m mod q $

The message encoding stores the byte-length of the message in the first coefficient and encodes each message byte in subsequent coefficients, both scaled by $Delta$. This explicit length encoding is used to correctly handle variable-length plaintexts including the empty message, without requiring a terminator.

==== Decryption

Decryption computes:

$ m' = c_1 - bold(s)^top bold(c)_0 mod q $

and then decodes each coefficient by rounding: $m_i = floor((m'_i + Delta \/ 2) \/ Delta) mod P$. Correctness holds when the accumulated noise term $bold(e)^top bold(r) + e_2 - bold(s)^top bold(e)_1$ is bounded in $ell_infinity$ norm by $Delta \/ 2 = 128$. For the 128-bit parameter set with $sigma = 0.5$, $k = 2$, $N = 256$, the worst-case noise bound is approximately 129.5, slightly exceeding this threshold and giving an empirically measured failure rate near 1%. This is acceptable for the educational purpose of the implementation; raising $Q$ to $2^(17)$ or lowering $sigma$ to 0.3 would eliminate failures entirely in a production context.

=== Ring-LWR Scheme

The `RingLWRScheme` replaces Gaussian error sampling with deterministic rounding, eliminating a significant source of implementation complexity and potential side-channel leakage from floating-point Gaussian samplers.

==== Key Generation

The secret $s in \{-1, 0, 1\}^N$ and a uniform random polynomial $a in R_q$ are generated. The public key component is:

$ b = floor(a dot s)_p $

where $floor(dot)_p$ denotes rounding from modulus $q$ to modulus $p$ by removing the least significant bits. With `RoundingBits = 10`, each coefficient is quantised to the nearest multiple of $2^(10) = 1024$, introducing deterministic pseudo-noise. The `roundPoly` function implements this:

```go
func (r *RingLWRScheme) roundPoly(poly *ring.Poly, bits int) {
    divisor := uint64(1 << bits)
    coeffs := poly.Coeffs[0]
    for i := range coeffs {
        coeffs[i] = (coeffs[i] + (divisor / 2)) / divisor
        coeffs[i] = coeffs[i] * divisor
    }
}
```

==== Encryption and Decryption

Encryption samples $r in \{-1, 0, 1\}^N$ and computes $c_0 = floor(a dot r)_p$ and $c_1 = floor(b dot r)_p + Delta dot m mod p$. Decryption computes $m' = c_1 - s dot c_0$ and decodes as in the Module-LWE case. The absence of error sampling means no Box-Muller transform, no floating-point arithmetic, and no rejection-sampling loop in the encryption path. Both schemes share the same message encoding and decoding logic, which in `RingLWRScheme` is delegated to the equivalent `ModuleLWEScheme` methods to avoid code duplication.

=== Sampling Utilities

The discrete Gaussian sampler uses the Box-Muller transform to convert pairs of uniform random bytes from `crypto/rand` into normally distributed samples:

$ z_0 = sigma sqrt(-2 ln u_1) cos(2 pi u_2), quad z_1 = sigma sqrt(-2 ln u_1) sin(2 pi u_2) $

Each call to `sampleGaussian` fills a full polynomial by generating $N \/ 2$ pairs, processing two coefficients per Box-Muller call. The `randomFloatPair` helper reads 16 bytes from `crypto/rand` and converts them to uniform floats in $(0, 1)$, with a guard against exact zero inputs to avoid $log(0)$. Ternary sampling reads one byte from `crypto/rand` and reduces modulo 3, mapping 0 to the zero coefficient, 1 to 1, and 2 to $Q - 1$ (representing $-1 mod Q$).

=== `main()` Demonstration

The `main` function provides a self-contained smoke test that exercises both schemes end-to-end with the message `"Please could you stop the noise? I'm Trying to get some rest"`, printing the original and decrypted strings to standard output. This serves as immediate visual confirmation of correctness when the binary is run directly.

== `fo.go`: Fujisaki-Okamoto Transform

`fo.go` implements the cryptographic glue that converts the IND-CPA PKE schemes in `main.go` into an IND-CCA secure KEM. It provides three hash oracles, a deterministic byte stream (the `CoinStream`), derandomised encryption, constant-time ciphertext comparison, and serialisation functions.

=== Hash Oracles with Domain Separation

Three SHA-256-based hash functions provide the random oracles required by the FO transform:

$ G(m) = "SHA-256"(0"x"01 || m) $
$ H("ct") = "SHA-256"(0"x"02 || "serialise"("ct")) $
$ K("sk", "ct") = "SHA-256"(0"x"03 || "serialise"("sk") || "serialise"("ct")) $

The single-byte tags $0"x"01$, $0"x"02$, $0"x"03$ enforce domain separation: no input to one oracle can collide with an input to another, even if the underlying message bytes are identical. This is verified directly in the test suite (`TestHashOracleDomainSeparation`). $G$ derives the deterministic coin seed from a plaintext, $H$ derives the shared secret from a ciphertext, and $K$ derives the implicit-rejection output from the secret key and ciphertext, providing an adversarially indistinguishable pseudorandom value for failed decapsulations.

=== `CoinStream`: Deterministic Byte Stream

The `CoinStream` is a SHA-256 counter-mode stream cipher that expands a 32-byte seed into an unlimited deterministic byte sequence:

$ "CoinStream"("seed", i) = "SHA-256"("seed" || "BigEndian32"(i)) $

```go
func (cs *CoinStream) Read(p []byte) (int, error) {
    written := 0
    for written < len(p) {
        if cs.pos >= 32 {
            h := sha256.New()
            h.Write(cs.seed[:])
            cBytes := [4]byte{ /* counter in big-endian */ }
            h.Write(cBytes[:])
            copy(cs.buf[:], h.Sum(nil))
            cs.counter++
            cs.pos = 0
        }
        n := copy(p[written:], cs.buf[cs.pos:])
        cs.pos += n
        written += n
    }
    return written, nil
}
```

A position pointer tracks the current read offset within the 32-byte buffer, advancing to a new block only when the current block is exhausted. This design means `CoinStream` produces an identical byte stream regardless of the granularity of individual `Read` calls, a property verified by `TestCoinStreamCrossesBlockBoundary`.

=== Deterministic Sampling over `CoinStream`

Two functions sample cryptographic values from a `CoinStream` rather than from `crypto/rand`.

`sampleTernaryCoin` draws one byte and reduces modulo 3, using rejection sampling to eliminate the bias introduced by the fact that $256 mod 3 = 1$. Only byte value $0"x"F F$ is rejected, making the expected number of draws per coefficient very close to 1.

`sampleGaussianCoin` reads 16 bytes from the stream: 8 for $u_1$ and 8 for $u_2$, converts them to floats in $(0, 1)$, and applies the Box-Muller transform. The same formula is used as in the randomised `sampleGaussian` in `main.go`, ensuring that derandomised encryption produces exactly the same distribution of ciphertexts as randomised encryption (conditioned on the same seed), which is the key correctness property for the FO re-encryption check.

=== `DeterministicEncrypt`

`DeterministicEncrypt` is the core operation enabling the FO transform. It takes a public key, a message, and a 32-byte seed (derived from $G(m)$), and produces a ciphertext that is fully determined by these three inputs:

```go
func (fo *FOTransform) DeterministicEncrypt(
    pk *PublicKey, msg []byte, seed [32]byte) (*Ciphertext, error) {
    switch s := fo.pke.(type) {
    case *ModuleLWEScheme:
        return deterministicEncryptModuleLWE(s, pk, msg, seed)
    case *RingLWRScheme:
        return deterministicEncryptRingLWR(s, pk, msg, seed)
    default:
        return fo.pke.Encrypt(pk, msg)
    }
}
```

A type switch dispatches to a scheme-specific implementation that mirrors the original `Encrypt` function exactly, replacing every call to `crypto/rand` with an equivalent draw from `NewCoinStream(seed)`. The result is that two calls to `DeterministicEncrypt(pk, msg, G(m))` with the same arguments will always produce identical ciphertexts, a property that `TestDeterministicEncryptReproducibility` verifies directly.

=== Serialisation

`SerializeCiphertext` and `SerializeSecretKey` produce canonical little-endian byte representations of their inputs for use as hash inputs. The layout for a ciphertext is a 4-byte little-endian count of `len(C0)`, a 4-byte count of `len(C1)`, then for each polynomial in `C0` and `C1` in order, $N$ coefficients each encoded as a little-endian 64-bit integer (8 bytes). Secret key serialisation follows the same pattern with a single 4-byte count followed by the coefficients of each polynomial in $bold(s)$. Both functions are deterministic and verified to produce identical output on repeated calls to the same object (`TestSerializeCiphertextDeterministic`, `TestSerializeSecretKeyDeterministic`).

=== `CiphertextEqual`: Constant-Time Comparison

The re-encryption check in decapsulation must not leak whether the comparison succeeded, as that timing difference is precisely the oracle the FO transform is designed to prevent. The comparison is implemented by serialising both ciphertexts to bytes and using `crypto/subtle.ConstantTimeCompare`:

```go
func CiphertextEqual(ct1, ct2 *Ciphertext) bool {
    b1 := SerializeCiphertext(ct1)
    b2 := SerializeCiphertext(ct2)
    return subtle.ConstantTimeCompare(b1, b2) == 1
}
```

== `kem.go`: IND-CCA Key Encapsulation Mechanism

`kem.go` assembles the KEM from the FO layer. The design follows the standard $"FO"^(not)$ construction: encapsulation picks a random message, derives deterministic coins, encrypts deterministically, and outputs the hash of the ciphertext as the shared secret; decapsulation decrypts, re-encrypts, compares, and either accepts or implicitly rejects.

=== Data Types

Three KEM-specific types are defined. `KEMEncapsulationKey` wraps a `*PublicKey` and represents the public half of the KEM keypair. `KEMDecapsulationKey` wraps a `*SecretKey` together with its serialised form `SKBytes`, which is cached at generation time to avoid repeated serialisation during decapsulation:

```go
type KEMDecapsulationKey struct {
    PKE     *SecretKey
    SKBytes []byte // SerializeSecretKey(PKE), cached at generation
}
```

`KEMCiphertext` wraps the inner `*Ciphertext` alongside its serialised bytes `Bytes`, again cached at encapsulation time so that `SerializeCiphertext` is called once per ciphertext rather than once during encapsulation and again during the hash derivation.

=== Key Generation

`KEMKeyGen` delegates entirely to the underlying PKE scheme's `KeyGen`, then caches the serialised secret key:

```go
func (kem *KEM) KEMKeyGen() (
    *KEMEncapsulationKey, *KEMDecapsulationKey, error) {
    pk, sk, err := kem.fo.GetPKE().KeyGen()
    ek := &KEMEncapsulationKey{PKE: pk}
    dk := &KEMDecapsulationKey{
        PKE:     sk,
        SKBytes: SerializeSecretKey(sk),
    }
    return ek, dk, nil
}
```

=== Encapsulation

```go
func (kem *KEM) KEMEncaps(ek *KEMEncapsulationKey) (
    [SharedSecretSize]byte, *KEMCiphertext, error) {
    m := make([]byte, SharedSecretSize)
    rand.Read(m)
    seed := HashG(m)
    ct, _ := kem.fo.DeterministicEncrypt(ek.PKE, m, seed)
    ctBytes := SerializeCiphertext(ct)
    ss := HashH(ctBytes)
    return ss, &KEMCiphertext{Inner: ct, Bytes: ctBytes}, nil
}
```

A uniform 32-byte random message $m$ is drawn from `crypto/rand`. The seed $G(m)$ is computed and passed to `DeterministicEncrypt`, so the ciphertext is fully determined by $m$ and the public key. The shared secret is $H("serialise"("ct"))$, derived from the ciphertext rather than from $m$ directly; this ensures that the shared secret is bound to the actual transmitted ciphertext, not to the internal random message.

=== Decapsulation

```go
func (kem *KEM) KEMDecaps(ek *KEMEncapsulationKey,
    dk *KEMDecapsulationKey,
    kemCT *KEMCiphertext) [SharedSecretSize]byte {
    ct := kemCT.Inner
    mPrime, err := kem.fo.GetPKE().Decrypt(dk.PKE, ct)
    if err != nil {
        return HashK(dk.SKBytes, kemCT.Bytes)
    }
    seedPrime := HashG(mPrime)
    ctPrime, err := kem.fo.DeterministicEncrypt(ek.PKE, mPrime, seedPrime)
    if err != nil {
        return HashK(dk.SKBytes, kemCT.Bytes)
    }
    if CiphertextEqual(ct, ctPrime) {
        return HashH(kemCT.Bytes)
    }
    return HashK(dk.SKBytes, kemCT.Bytes)
}
```

The decapsulation logic closely mirrors the formal $"FO"^(not)$ construction. After decryption, $m'$ is re-encrypted deterministically using $G(m')$ to produce $"ct"'$. The original ciphertext $"ct"$ and the re-encrypted $"ct"'$ are then compared in constant time. On match, the shared secret $H("ct")$ is returned, the same value produced by encapsulation. On mismatch (indicating a tampered or invalid ciphertext), the implicit-rejection output $K("sk", "ct")$ is returned instead. This value is pseudorandom from the adversary's perspective since the adversary does not know the secret key; crucially it is a different value from $H("ct")$, but the adversary cannot distinguish the two branches without the ability to tell whether decryption succeeded, which is exactly what the constant-time comparison prevents.

=== IND-CCA Security Argument

The KEM achieves IND-CCA security under the following argument. In the IND-CCA game, an adversary may query a decapsulation oracle on arbitrary ciphertexts except the challenge. For any such query on a valid ciphertext $"ct"$ (produced by a prior honest encapsulation), the re-encryption check will succeed with overwhelming probability, and the oracle returns $H("ct")$. For a maliciously formed ciphertext, the check fails and the oracle returns $K("sk", "ct")$, which reveals no information about the secret key or the plaintext. The adversary therefore learns nothing from decapsulation queries that it could not compute from the public key alone. The formal reduction goes through the IND-CPA security of the underlying PKE scheme and the random oracle model for $G$, $H$, and $K$.

== Test Suite

The test suite is organised across three test files, each targeting a distinct layer of the system.

=== `main_test.go`: PKE Unit Tests and Benchmarks

`main_test.go` provides foundational tests for both PKE schemes. `TestModuleLWEBasic` and `TestRingLWRBasic` verify the basic encrypt-decrypt round-trip. `TestMultipleMessages` exercises a range of message sizes and contents across both schemes. `TestDifferentKeysProduceDifferentCiphertexts` and `TestCrossSchemeDecryptionFails` check that ciphertexts are scheme- and key-specific. The file also contains Go benchmark functions (`BenchmarkModuleLWEKeyGen`, `BenchmarkModuleLWEEncrypt`, `BenchmarkModuleLWEDecrypt`, and their Ring-LWR equivalents) which can be run with `go test -bench=.` to obtain performance measurements.

=== `main_known-answer_test.go`: Security Levels and Correctness

This file provides the most comprehensive coverage of the PKE layer. Three security parameter constructors: `SecurityParameters128()`, `SecurityParameters192()`, `SecurityParameters256()`, define the full range of supported configurations:

#figure(
  table(
    columns: 5,
    align: left,
    [*Level*], [$N$], [$Q$], [$k$], [$sigma$],
    [128-bit], [256], [65537], [2], [0.5],
    [192-bit], [256], [65537], [3], [0.5],
    [256-bit], [512], [65537], [4], [0.5],
  ),
  caption: [Security parameter sets defined in `main_known-answer_test.go`]
)

`testSecurityParameterSet` is a shared helper that runs five sub-tests for each parameter set: scheme creation, key generation with structure verification (checking that $|bold(A)| = k^2$, $|bold(b)| = k$, $|bold(s)| = k$), encryption and decryption of four distinct messages including the empty message, randomness verification (two encryptions of the same message must produce different ciphertexts), and encryption of a moderate-sized message ($N \/ 4$ bytes).

`TestDecryptionCorrectnessProbability` runs 100 encrypt-decrypt cycles and asserts a failure rate below 1%, providing empirical confirmation of the correctness analysis. `TestBoundaryConditions` exercises edge cases: the empty message, single bytes $0"x"00$ and $0"x"F F$, all-zeros and all-ones blocks, alternating patterns, and 32- and 64-byte payloads. `TestNoiseDistribution` samples 100 Gaussian polynomials and checks that the per-coefficient mean is close to zero, and separately verifies that ternary polynomials contain only valid coefficients $\{0, 1, Q-1\}$. `TestConcurrentEncryption` spawns 10 goroutines each performing 10 encrypt-decrypt cycles concurrently, checking for data races and thread safety. `TestParameterValidation` checks that all documented parameter configurations initialise correctly. The known-answer test vectors in `TestKnownAnswerVectors` verify that the scheme produces correct decryptions for fixed seeds and messages, with ciphertext hashes logged for reproducibility cross-checking.

=== `fo_test.go`: FO Transform and KEM Integration

`fo_test.go` tests every component of `fo.go` and `kem.go` in isolation and combination.

*CoinStream tests:* `TestCoinStreamDeterminism` verifies that two streams with the same seed produce identical 1024-byte sequences. `TestCoinStreamDifferentSeeds` confirms that distinct seeds produce distinct streams. `TestCoinStreamCrossesBlockBoundary` reads exactly 32 bytes and then one more byte in two separate calls, then reads 33 bytes in a single call from a fresh stream, asserting byte-for-byte identity.

*Serialisation tests:* `TestSerializeCiphertextDeterministic` and `TestSerializeSecretKeyDeterministic` call serialisation twice on the same object and assert equality. `TestSerializeDifferentCiphertexts` confirms that encryptions of two different messages serialise differently.

*Hash oracle tests:* `TestHashOracleDomainSeparation` applies all three oracles to the same payload and asserts pairwise inequality of outputs. `TestHashGDeterministic` confirms idempotence.

*Deterministic encryption tests:* `TestDeterministicEncryptReproducibility` is the central FO property test, it calls `DeterministicEncrypt` twice with the same key, message, and seed and asserts `CiphertextEqual`. `TestDeterministicEncryptDifferentMessages` verifies that different messages produce different ciphertexts. `TestDeterministicEncryptDecryptRoundTrip` exercises four messages including the empty message and a binary payload, confirming correct decryption of deterministically encrypted ciphertexts.

*FO re-encryption tests:* `TestFOReencryptionAccept` encrypts a message deterministically, decrypts it, re-derives the seed from the recovered plaintext, re-encrypts, and asserts ciphertext equality on the accept path. `TestFOImplicitRejectionOnTamperedCiphertext` flips coefficient 5 of `C1[0]` by adding 1337 modulo $Q$ and verifies that the re-encryption check fails. It additionally confirms that the accept and reject shared secrets are distinct. `TestFOImplicitRejectionOnTamperedC0` performs the same tampering on `C0[0]`.

*KEM integration tests:* `TestKEMRoundTrip` is the primary end-to-end test: encapsulate, decapsulate, assert equality. `TestKEMRoundTripMultiple` runs 20 round-trips and asserts zero failures. `TestKEMDecapsCrossKey` encapsulates to keypair A and decapsulates with keypair B, asserting that the shared secrets differ. `TestKEMImplicitRejectionDistinctOutputs` deep-copies a valid ciphertext, applies two different single-coefficient perturbations, decapsulates both, and asserts that the two rejection outputs differ — confirming that the implicit-rejection function $K("sk", "ct")$ is injective over ciphertexts. `TestKEMWith128BitParams`, `TestKEMWith192BitParams`, and `TestKEMWith256BitParams` run full round-trips at all three security levels.

*Benchmarks:* `BenchmarkKEMKeyGen`, `BenchmarkKEMEncaps`, `BenchmarkKEMDecaps`, `BenchmarkDeterministicEncrypt`, and `BenchmarkSerializeCiphertext` provide performance measurements for all KEM operations and the serialisation path.

=== `example_usage_test.go`: Usage Examples

Five example tests demonstrate practical usage patterns. `TestExample1_BasicKEM` shows the minimal Alice-and-Bob KEM setup at 128-bit security. `TestExample2_HybridEncryption` builds a complete hybrid encryption system: the KEM establishes a 32-byte shared secret, which is used as an AES-GCM key to encrypt an arbitrary-length plaintext, demonstrating the intended real-world usage pattern where the KEM handles key establishment and a symmetric cipher handles bulk data. `TestExample3_TamperedCiphertext` demonstrates implicit rejection: a ciphertext is tampered, decapsulated, and the resulting shared secret differs from the honest one, with accompanying commentary explaining that Bob cannot detect the tampering, which is a security feature rather than a flaw. `TestExample4_WrongKey` encapsulates to Alice's key and decapsulates with Eve's key, confirming that cross-key decapsulation produces a different pseudorandom shared secret without revealing to Eve that her key was wrong. `TestExample5_SecurityLevels` exercises all three security parameter sets in one test, confirming correct round-trips at 128-bit, 192-bit, and 256-bit security.

== Implementation Summary

The implementation delivers a complete, tested, and documented lattice-based cryptographic stack across the core Golang source files. Starting from the Lattigo polynomial ring, it builds two IND-CPA PKE schemes (Module-LWE and Ring-LWR), applies the Fujisaki-Okamoto transform to achieve IND-CCA security, and exposes the result as a standard KEM interface. The test suite covers unit behaviour, boundary conditions, known-answer vectors, noise distribution, concurrency, all three security parameter sets, the full range of FO properties, and practical usage examples. The codebase is structured to serve both as an educational reference, with inline comments explaining the mathematical relationship between code and construction, and as a foundation for further research into lattice-based cryptographic engineering.



#pagebreak()

= IND-CPA Security Analysis <ind-cpa-analysis>

== Introduction

My Lindner-Peikert encryption scheme [26] is a foundational construction in lattice-based cryptography, providing a practical instantiation of Regev's original LWE-based encryption [3]. The two variants implemented in this project are: a Module-LWE based scheme offering a balance between security and efficiency, and a Ring-LWR variant that replaces discrete Gaussian sampling with deterministic rounding.

This chapter analyses the IND-CPA security of the implementation, establishes concrete security levels for the chosen parameter sets, and discusses practical security considerations including side-channel resistance and correctness guarantees.

=== Contributions

This analysis provides:

+ A formal security proof demonstrating IND-CPA security under the Module-LWE assumption.
+ Concrete security estimates for three parameter sets (128/192/256-bit security).
+ Analysis of resistance against lattice attacks.
+ Implementation security considerations and identified limitations.
+ Comparison with NIST-standardised ML-KEM [25].

== Security Model and Definitions

=== IND-CPA Security

A public-key encryption scheme $Pi = (cal("KeyGen"), cal("Encrypt"), cal("Decrypt"))$ is *indistinguishable under chosen-plaintext attack* (IND-CPA) if no polynomial-time adversary can distinguish between encryptions of two messages of their choice, even when given the public key [28].

*Definition 8.1 (IND-CPA Security):* Consider the following game between a challenger $cal(C)$ and an adversary $cal(A)$:

+ *Setup:* $cal(C)$ runs $(p k, s k) arrow.l cal("KeyGen")(1^lambda)$ and sends $p k$ to $cal(A)$.
+ *Challenge:* $cal(A)$ chooses two messages $m_0, m_1$ of equal length; $cal(C)$ samples $b arrow.l {0, 1}$ uniformly at random; $cal(C)$ computes $c t^* arrow.l cal("Encrypt")(p k, m_b)$ and sends $c t^*$ to $cal(A)$.
+ *Guess:* $cal(A)$ outputs a guess $b' in {0, 1}$.

The adversary's advantage is defined as:
$ "Adv"_Pi^("IND-CPA") (cal(A)) = |Pr[b' = b] - 1/2| $

A scheme is IND-CPA secure if for all probabilistic polynomial-time (PPT) adversaries $cal(A)$:
$ "Adv"_Pi^("IND-CPA") (cal(A)) <= "negl"(lambda) $
where $"negl"(lambda)$ is a negligible function in the security parameter $lambda$.

=== Decisional Module-LWE Assumption

The security of the Module-LWE scheme relies on the hardness of the decisional Module-LWE problem, introduced by Langlois and Stehlé [11].

*Definition 8.2 (Module-LWE Distribution):* Let $n, k, q in NN$ with $q$ prime, and let $R_q = ZZ_q [x] / (x^n + 1)$. Let $chi$ be an error distribution over $R_q$. The Module-LWE distribution $cal(A)_(n, k, q, chi)$ is defined by:
$ (bold(A), bold(b) = bold(A) bold(s) + bold(e)) in R_q^(k times k) times R_q^k $
where $bold(A) arrow.l cal(U)(R_q^(k times k))$ is sampled uniformly at random, $bold(s) arrow.l chi^k$ is the secret vector, and $bold(e) arrow.l chi^k$ is the error vector.

*Definition 8.3 (Decisional Module-LWE Assumption):* The decisional Module-LWE assumption $"MLWE"_(n, k, q, chi)$ states that no PPT adversary can distinguish between samples from $cal(A)_(n, k, q, chi)$ and uniform samples from $cal(U)(R_q^(k times k) times R_q^k)$ with non-negligible advantage. Formally, for all PPT adversaries $cal(A)$:
$ |Pr[cal(A)(bold(A), bold(A) bold(s) + bold(e)) = 1] - Pr[cal(A)(bold(A), bold(u)) = 1]| <= "negl"(lambda) $
where $bold(u) arrow.l cal(U)(R_q^k)$.

The hardness of Module-LWE has been extensively studied, with worst-case to average-case reductions showing that breaking Module-LWE is at least as hard as solving certain worst-case lattice problems [11].

=== Decisional Ring-LWR Assumption

The Ring-LWR variant replaces Gaussian error with deterministic rounding. The hardness of Ring-LWR reduces to that of Ring-LWE with appropriately chosen noise parameters.

*Definition 8.4 (Ring-LWR Distribution):* Let $n, q, p in NN$ with $p < q$ both prime, and let $R_q = ZZ_q [x] / (x^n + 1)$. The Ring-LWR distribution is defined by:
$ (a, b = floor(a dot.op s)_p) in R_q times R_p $
where $a arrow.l cal(U)(R_q)$ is sampled uniformly at random, $s arrow.l chi$ is the secret, and $floor(dot.op)_p : R_q arrow.r R_p$ denotes coefficient-wise rounding from modulus $q$ to modulus $p$.

*Definition 8.5 (Decisional Ring-LWR Assumption):* The decisional Ring-LWR assumption states that no PPT adversary can distinguish Ring-LWR samples from uniform with non-negligible advantage.

The rounding operation introduces pseudo-random noise that is indistinguishable from discrete Gaussian noise under the Ring-LWE assumption.

== Scheme Description

=== Module-LWE Encryption Scheme

The Module-LWE encryption scheme is based on the Lindner-Peikert construction [26] with Module-LWE parameters [11].

*Construction 8.1 (Module-LWE PKE):*

*KeyGen*$(1^lambda)$:

+ Sample secret $bold(s) arrow.l {-1, 0, 1}^(n k)$ from ternary distribution.
+ Sample matrix $bold(A) arrow.l cal(U)(R_q^(k times k))$ uniformly at random.
+ Sample error $bold(e) arrow.l chi^k$ from discrete Gaussian distribution.
+ Compute $bold(b) arrow.l bold(A) bold(s) + bold(e) mod q$.
+ Output $p k = (bold(A), bold(b))$ and $s k = bold(s)$.

*Encrypt*$(p k, m)$:

+ Sample randomness $bold(r) arrow.l {-1, 0, 1}^(n k)$ from ternary distribution.
+ Sample errors $bold(e)_1 arrow.l chi^k$ and $e_2 arrow.l chi$ from discrete Gaussian.
+ Compute scaling factor $Delta = floor(q / p)$.
+ Encode message as $macron(m) = "encode"(m) dot.op Delta$.
+ Compute $bold(c)_0 arrow.l bold(A)^top bold(r) + bold(e)_1 mod q$.
+ Compute $c_1 arrow.l bold(b)^top bold(r) + e_2 + macron(m) mod q$.
+ Output $c t = (bold(c)_0, c_1)$.

*Decrypt*$(s k, c t)$:

+ Compute $macron(m) arrow.l c_1 - bold(s)^top bold(c)_0 mod q$.
+ Recover message $m arrow.l "decode"(floor(macron(m) / Delta))$.
+ Output $m$.

=== Implementation Mapping

The implementation in `main.go` showcases the Construction 8.1 as follows:
- *Lines 82–141:* `ModuleLWEScheme.KeyGen()` implements key generation.
- *Lines 143–213:* `ModuleLWEScheme.Encrypt()` implements encryption with ternary randomness and Gaussian errors.
- *Lines 214–238:* `ModuleLWEScheme.Decrypt()` implements decryption with noise tolerance.
- *Lines 374–390:* `sampleTernary()` samples from ternary distribution ${-1, 0, 1}$.
- *Lines 392–408:* `sampleGaussian()` implements discrete Gaussian sampling via Box-Muller transform.
- *Lines 431–473:* Message encoding/decoding with length prefix for handling zero bytes.

==== Key Implementation Details

*Ternary Secrets and Randomness:* Following modern lattice-based schemes [25], the secret $bold(s)$ and encryption randomness $bold(r)$ are sampled from the ternary distribution ${-1, 0, 1}^(n k)$ rather than the Gaussian distribution. This optimisation maintains provable security through reduction to the Hermite Normal Form of Module-LWE [25] while providing smaller key sizes (2 bits per coefficient vs. 12 bits for Gaussian), faster sampling via rejection sampling from uniform bytes, and equivalent security guarantees.

*Discrete Gaussian Sampling:* Error terms $bold(e), bold(e)_1, e_2$ are sampled from discrete Gaussian distribution $cal(D)_(ZZ, sigma)$ with standard deviation $sigma = 0.5$ using the Box-Muller transform. While not constant-time, this approach is suitable for academic implementations. Production systems should use constant-time samplers such as cumulative distribution table (CDT) sampling.

*Polynomial Arithmetic:* All polynomial operations are performed in the ring $R_q = ZZ_q [x] / (x^n + 1)$ using Montgomery multiplication, which provides efficient and constant-time polynomial multiplication via Number Theoretic Transform (NTT).

=== Ring-LWR Encryption Scheme

The Ring-LWR variant replaces discrete Gaussian error with deterministic rounding, implemented in lines 246–340 of `main.go`.

*Construction 8.2 (Ring-LWR PKE):*

*KeyGen*$(1^lambda)$:

+ Sample secret $s arrow.l {-1, 0, 1}^n$.
+ Sample $a arrow.l cal(U)(R_q)$.
+ Compute $b arrow.l floor(a dot.op s)_p$.
+ Output $p k = (a, b)$ and $s k = s$.

*Encrypt*$(p k, m)$:

+ Sample randomness $r arrow.l {-1, 0, 1}^n$.
+ Encode message $macron(m) = "encode"(m) dot.op Delta$.
+ Compute $c_0 arrow.l floor(a dot.op r)_p$.
+ Compute $c_1 arrow.l floor(b dot.op r)_p + macron(m) mod p$.
+ Output $c t = (c_0, c_1)$.

The rounding function $floor(dot.op)_p$ introduces pseudo-random noise equivalent to Gaussian error under the Ring-LWE assumption.

== Security Analysis

=== IND-CPA Security Proof

*Theorem 8.1:* If the decisional Module-LWE assumption $"MLWE"_(n, k, q, chi)$ holds, then Construction 8.1 is IND-CPA secure. Specifically, for any PPT adversary $cal(A)$ attacking the IND-CPA security of Construction 8.1, there exists a PPT adversary $cal(B)$ solving Module-LWE such that:
$ "Adv"_Pi^("IND-CPA") (cal(A)) <= "Adv"_"MLWE"^cal(B) + "negl"(lambda) $

We prove security through a sequence of games.

*Game 0 (Real IND-CPA game):*
- Public key: $p k = (bold(A), bold(b) = bold(A) bold(s) + bold(e))$
- Challenge ciphertext for message $m_b$: $bold(c)_0^* = bold(A)^top bold(r) + bold(e)_1$; $c_1^* = bold(b)^top bold(r) + e_2 + m_b dot.op Delta$.

Let $p_0 = Pr["Win" "Game 0"]$.

*Game 1 (Replace $bold(b)$ with uniform):*
Replace the public key component $bold(b) = bold(A) bold(s) + bold(e)$ with uniform random $bold(u) arrow.l cal(U)(R_q^k)$. The public key becomes $p k = (bold(A), bold(u))$.

*Claim 8.2:* If Module-LWE is hard, then $|p_0 - p_1| <= "Adv"_"MLWE"^cal(B)$ where $p_1 = Pr["Win" "Game 1"]$.

*Proof of Claim:* Suppose adversary $cal(A)$ can distinguish Game 0 from Game 1. We construct adversary $cal(B)$ that breaks Module-LWE:

+ $cal(B)$ receives Module-LWE challenge $(bold(A), bold(beta))$ where either $bold(beta) = bold(A) bold(s) + bold(e)$ (Real) or $bold(beta) arrow.l cal(U)(R_q^k)$ (Random).
+ $cal(B)$ sets $p k = (bold(A), bold(beta))$ and simulates the IND-CPA game with $cal(A)$.
+ When $cal(A)$ outputs challenge messages $m_0, m_1$, $cal(B)$ computes challenge ciphertext using $bold(beta)$.
+ $cal(B)$ uses $cal(A)$'s distinguishing advantage to determine if $bold(beta)$ is Real or Random.

If $bold(beta)$ is Real, $cal(B)$ perfectly simulates Game 0. If $bold(beta)$ is Random, $cal(B)$ perfectly simulates Game 1. Therefore $|p_0 - p_1| = "Adv"_"MLWE"^cal(B)$.

*Game 2 (Information-theoretic security):*
In Game 1, the challenge ciphertext is:
$ c_1^* = bold(u)^top bold(r) + e_2 + m_b dot.op Delta $
where $bold(u)$ is uniform random and independent of $m_b$.

*Claim 8.3:* $p_2 = 1/2$ where $p_2 = Pr["Win" "Game 2"]$.

*Proof of Claim:* The term $bold(u)^top bold(r)$ acts as a one-time pad. Since $bold(u)$ is uniform random over $R_q^k$ and independent of the message $m_b$, the product $bold(u)^top bold(r)$ is uniformly distributed over $R_q$. This distribution is independent of $m_b$, so the adversary gains no information about the challenge bit $b$. Therefore the adversary's success probability is exactly $1/2$. Formally, for any choice of $bold(r), e_2, m_0, m_1$:
$ Pr_(bold(u))[bold(u)^top bold(r) + e_2 + m_0 dot.op Delta = c] = Pr_(bold(u))[bold(u)^top bold(r) + e_2 + m_1 dot.op Delta = c] $
for all $c in R_q$, which implies the distributions of $c_1^*$ for $b = 0$ and $b = 1$ are identical.

*Combining the games:*
$ "Adv"_Pi^("IND-CPA") (cal(A)) &= |p_0 - 1/2| \
&<= |p_0 - p_1| + |p_1 - p_2| + |p_2 - 1/2| \
&<= "Adv"_"MLWE"^cal(B) + 0 + 0 \
&= "Adv"_"MLWE"^cal(B) $

Since Module-LWE is assumed hard, $"Adv"_"MLWE"^cal(B) <= "negl"(lambda)$, completing the proof. $qed$

=== Ring-LWR Security

*Theorem 8.4:* Construction 8.2 (Ring-LWR PKE) achieves IND-CPA security under the decisional Ring-LWR assumption.

The proof follows a game hopping argument, with the key difference being that the Ring-LWR assumption directly ensures that $(a, floor(a dot.op s)_p)$ is indistinguishable from uniform. The security of Ring-LWR reduces to Ring-LWE security with noise parameter related to the rounding precision $q / p$. Specifically, for our parameters with $q = 65537$ and $p = 256$, the induced noise has standard deviation approximately $sigma approx sqrt(q / (12 p)) approx 14.7$, which provides substantial security.

== Parameter Selection and Security Levels

=== Chosen Parameters

The implementation provides three parameter sets targeting different security levels:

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
)

=== Parameter Justification

*Ring Dimension $n$:* Values $n in {256, 512}$ are powers of 2, required for efficient NTT implementation. These align with NIST security levels [27]: $n = 256$ corresponds to NIST Level 1 (equivalent to AES-128) and $n = 512$ to NIST Level 5 (equivalent to AES-256).

*Modulus $q = 65537 = 2^16 + 1$:* This Fermat prime satisfies $q equiv 1 mod 2n$ for all chosen $n$, enabling NTT. It is large enough to avoid modulus-switching attacks, enables efficient 16-bit arithmetic in hardware, and is a standard choice in lattice-based cryptography [25].

*Module Rank $k$:* Increasing the module rank $k$ increases the LWE problem dimension from $n$ to $k dot.op n$, thereby increasing security. The trade-off is larger public keys ($k^2$ polynomials in $bold(A)$) and ciphertexts ($k$ polynomials in $bold(c)_0$).

*Error Parameter $sigma = 0.5$:* A deliberately small error parameter was chosen for this academic implementation to improve decryption success probability during testing and simplify correctness analysis. Note that production implementations should use larger $sigma approx 3.2$ as in Kyber/ML-KEM [25].

=== Concrete Security Analysis

The best known classical attack against Module-LWE is lattice reduction using the Block Korkine-Zolotarev (BKZ) algorithm. The core-SVP hardness model estimates the cost of BKZ with block size $beta$ as:
$ log_2 ("cost") approx 0.292 beta $

For the implementation parameters, the required block size to break Module-LWE is approximately:
$ beta approx (log_2 q) / (sqrt(log_2 delta)) dot.op sqrt(k dot.op n) $
where $delta$ is the root Hermite factor. For the 128-bit parameter set ($n = 256, k = 2, q = 65537$):
$ beta approx 440 arrow.r.double "cost" approx 2^(0.292 times 440) approx 2^128 $

For the 256-bit parameter set ($n = 512, k = 4$):
$ beta approx 880 arrow.r.double "cost" approx 2^256 $

*Quantum Security:* Grover's algorithm provides a quadratic speedup for exhaustive search, reducing security by half: 128-bit classical security reduces to 64-bit quantum security, and 256-bit classical to 128-bit quantum. These estimates align with NIST's post-quantum security level definitions [27].

=== Correctness Analysis

Decryption succeeds if and only if the total error is less than $Delta / 2$:
$ c_1 - bold(s)^top bold(c)_0 &= (bold(b)^top bold(r) + e_2 + macron(m)) - bold(s)^top (bold(A)^top bold(r) + bold(e)_1) \
&= ((bold(A) bold(s) + bold(e))^top bold(r) + e_2 + macron(m)) - bold(s)^top bold(A)^top bold(r) - bold(s)^top bold(e)_1 \
&= bold(e)^top bold(r) + e_2 - bold(s)^top bold(e)_1 + macron(m) $

The total noise is $bold(e)^top bold(r) + e_2 - bold(s)^top bold(e)_1$. For correct decryption:
$ ||bold(e)^top bold(r) + e_2 - bold(s)^top bold(e)_1||_infinity < Delta / 2 $

Each component contributes: $||bold(e)||_infinity approx k sigma$, $||bold(r)||_infinity = 1$, $||e_2||_infinity approx sigma$, $||bold(s)||_infinity = 1$, and $||bold(e)_1||_infinity approx k sigma$. The worst-case error bound is:
$ ||"error"||_infinity &<= ||bold(e)^top bold(r)||_infinity + ||e_2||_infinity + ||bold(s)^top bold(e)_1||_infinity \
&<= k dot.op n dot.op sigma^2 + sigma + k dot.op sigma \
&<= k dot.op n dot.op sigma^2 + (k + 1) sigma $

For the 128-bit parameter set ($k = 2, n = 256, sigma = 0.5$):
$ ||"error"||_infinity <= 2 dot.op 256 dot.op 0.25 + 3 dot.op 0.5 = 128 + 1.5 = 129.5 $

However, $Delta / 2 = floor(65537 / 256) / 2 = floor(256.09) / 2 = 128$.

*Critical Finding:* The worst-case error bound (129.5) slightly exceeds the decryption threshold (128), meaning decryption failures are possible with current parameters. Empirical testing (`TestDecryptionCorrectnessProbability` in `main_known-answer_test.go`) shows a decryption failure rate of approximately 1% with these parameters. This is acceptable for academic demonstration but unacceptable for production deployment.

*Mitigation Strategies:* Using $q = 2^17$ would give $Delta approx 512$ and $Delta / 2 = 256$, providing ample margin; using $sigma = 0.3$ reduces error to approximately 77.7, well below the threshold; and using $p = 128$ increases $Delta$ to 512, providing more noise tolerance. For production use, $q = 2^17$ or $sigma <= 0.3$ is recommended to achieve negligible failure probability.

== Attack Resistance Analysis

=== Lattice Reduction Attacks

The primary attack against Module-LWE is lattice reduction, which attempts to solve SVP or CVP on the lattice defined by the public key.

==== BKZ Algorithm

The Block Korkine-Zolotarev (BKZ) algorithm with block size $beta$ is the most efficient known classical lattice reduction algorithm. The cost of BKZ is dominated by SVP oracle calls, each costing approximately $2^(0.292 beta)$ operations using sieving algorithms. For $m$ basis vectors, BKZ requires $cal(O)(m^2)$ SVP oracle calls, giving total complexity:
$ "Cost"_"BKZ" (beta) approx m^2 dot.op 2^(0.292 beta) $

For the 128-bit parameter set with $m = k dot.op n = 512$:
$ "Cost"_"BKZ" (440) approx 512^2 dot.op 2^128 approx 2^146 $

This exceeds the 128-bit security target by a comfortable margin.

==== Primal Attack

The primal attack attempts to find a short vector in the $q$-ary lattice:
$ Lambda^bot (bold(A)) = {bold(v) in ZZ^(k n) : bold(A) bold(v) equiv bold(0) mod q} $

If the attacker finds $bold(v)$ with $||bold(v)|| approx ||bold(s)||$, they can distinguish $bold(b) = bold(A) bold(s) + bold(e)$ from random. The Geometric Series Assumption (GSA) estimates the block size needed as:
$ beta approx (n dot.op k) / (log_2 (q / sigma)) $

For these parameters, the more accurate core-SVP model gives $beta approx 440$ as computed above.

==== Dual Attack

The dual attack finds a short vector $bold(v)$ in the dual lattice:
$ Lambda (bold(A)) = {bold(v) in ZZ^(k n) : exists bold(w) in ZZ^(k n) "such that" bold(v) = bold(A)^top bold(w)} $

The attacker computes $angle.l bold(v), bold(b) angle.r = angle.l bold(v), bold(A) bold(s) + bold(e) angle.r = angle.l bold(v), bold(e) angle.r$ and checks if this is small. The dual attack has similar complexity to the primal attack for well-chosen parameters, requiring $beta approx 440$ (128-bit) or $beta approx 880$ (256-bit).

=== Algebraic Attacks

Ring-based schemes over $R_q = ZZ_q [x] / (x^n + 1)$ could potentially be vulnerable to algebraic attacks exploiting the ring structure.

*Subfield Attacks:* Values $n in {256, 512} = {2^8, 2^9}$ are pure powers of 2. The polynomial $x^n + 1$ is irreducible over $QQ$ for these values, and no efficient subfield attacks are known.

*Quantum Attacks:* The best known quantum attack is quantum sieving, reducing security by approximately half in the exponent:
$ "Quantum cost" approx 2^(0.265 beta) $

For $beta = 440$, quantum cost $approx 2^(116.6)$, still providing quantum security beyond 100 bits.

=== Chosen-Plaintext Attacks

The IND-CPA security proof (Theorem 8.1) guarantees that an adversary with access to the public key and an encryption oracle cannot distinguish between encryptions of two chosen messages.

*What IND-CPA protects against:* message recovery from ciphertext alone; distinguishing encryptions of known messages; learning partial information about encrypted messages.

*What IND-CPA does not protect against:*

+ *Ciphertext Malleability:* An adversary can modify a ciphertext to produce a related plaintext. For example, adding $Delta$ to $c_1$ changes the decrypted message by 1.
+ *Chosen-Ciphertext Attacks:* If an adversary has access to a decryption oracle, they can break the scheme by requesting decryption of modified ciphertexts.

*Example CCA Attack:* intercept ciphertext $c t = (bold(c)_0, c_1)$ encrypting unknown message $m$; query decryption oracle with $c t' = (bold(c)_0, c_1 + Delta)$; receive $m' = m + 1$; deduce $m = m' - 1$. This vulnerability is precisely why the Fujisaki-Okamoto transformation [16] is necessary to achieve IND-CCA security, as implemented in `fo.go` and `kem.go`.

== Implementation Security Considerations

=== Cryptographic Hygiene

*Randomness Generation:* The implementation uses Go's `crypto/rand` package, which provides cryptographically secure random number generation on all supported platforms. On Unix systems this reads from `/dev/urandom`; on Windows it uses the CryptGenRandom API.

*Modular Arithmetic:* All polynomial operations are performed modulo $q = 65537$ using unsigned 64-bit integers, ensuring no integer overflows. Montgomery multiplication provides both efficiency and resistance to timing attacks.

*No Branching on Secrets:* The decryption algorithm does not branch on secret-dependent data (no `if` statements depending on secret key coefficients), reducing vulnerability to cache timing attacks.

=== Side-Channel Vulnerabilities

==== Timing Attacks

*Gaussian Sampling:* The Box-Muller implementation uses floating-point arithmetic and trigonometric functions (`sin`, `cos`, `sqrt`, `log`), which have variable execution time depending on input values. This could leak information about the error distribution. For academic purposes this leak is acceptable, as the error distribution is public. For production deployment, constant-time Gaussian samplers should be used, such as Cumulative Distribution Table (CDT) sampling or constant-time rejection sampling.

*Ternary Sampling:* The rejection sampling loop in `sampleTernary()` rejects byte value `0xFF` to avoid bias. The number of rejection iterations is data-dependent, potentially leaking information through timing. The expected number of iterations is $256 / 255 approx 1.004$ per coefficient, with variance very close to 0. Timing variations are negligible and unlikely to be exploitable in practice.

==== Power Analysis Attacks

Power analysis attacks (Simple Power Analysis, Differential Power Analysis) measure power consumption during cryptographic operations to extract secret information. The pure-software implementation does not implement power-analysis countermeasures. An attacker with physical access to the device could potentially extract the secret key through differential power analysis during decryption. Mitigations (not implemented) include masking (randomly split secret key into shares), shuffling (randomise operation order), and noise injection.

==== Cache-Timing Attacks

Polynomial operations access coefficients sequentially in memory, providing natural cache-timing resistance. NTT is only performed on public polynomials ($bold(A)$ during key generation, $bold(c)_0, c_1$ during encryption/decryption), so cache-timing leaks from bit-reversal permutation are not a concern.

=== Known Limitations

The implementation is designed for academic and research purposes and has the following limitations for production deployment:

+ *Small Error Parameter:* $sigma = 0.5$ is significantly smaller than production schemes (Kyber uses $sigma = 3.2$ [25]). This results in a ~1% decryption failure rate and potentially reduced security margins.
+ *No Ciphertext Compression:* Production schemes like Kyber compress ciphertexts by rounding coefficients to fewer bits [25], reducing bandwidth by 30–50%. This implementation stores full-precision coefficients.
+ *Non-Constant-Time Gaussian Sampling:* The Box-Muller transform has data-dependent execution time. Production implementations should use constant-time samplers.
+ *No Protection Against Fault Attacks:* An adversary who can induce computational faults during decryption could extract the secret key. Countermeasures include redundant computation with consistency checks and error-detecting codes.
+ *No IND-CCA Security at the PKE Layer:* The base PKE scheme is only IND-CPA secure. The Fujisaki-Okamoto transformation [16] (implemented separately in `fo.go` and `kem.go`) is required for real-world deployment.

== Comparison with Standards

=== NIST ML-KEM (Kyber)

The NIST Module-Lattice-Based Key Encapsulation Mechanism (ML-KEM) standard [27], based on the Kyber submission [25], uses a similar Module-LWE construction with the following differences:

#figure(
  table(
    columns: (auto, auto, auto),
    align: (left, center, center),
    [*Parameter*], [*This Implementation*], [*ML-KEM (Kyber768)*],
    [Ring dimension $n$], [256 / 512], [256],
    [Modulus $q$], [65537], [3329],
    [Module rank $k$], [2 / 3 / 4], [3],
    [Error parameter $sigma$], [0.5], [~3.2],
    [Compression], [None], [10→4 bits (pk), 11→5 bits (ct)],
    [Security level], [128 / 192 / 256-bit], [192-bit (NIST Level 3)],
    [Ciphertext size], [~4 KB (256-bit)], [1088 bytes],
  ),
  caption: [Comparison with NIST ML-KEM (Kyber768)]
)

Key differences include: Kyber uses $q = 3329$ (a 12-bit prime) versus $q = 65537$ (16-bit), where the smaller modulus enables tighter compression but requires more careful parameter selection; Kyber uses centered binomial distribution $eta = 2$ (equivalent to $sigma approx 1.58$) versus discrete Gaussian with $sigma = 0.5$, where larger noise provides better security margins; and Kyber aggressively compresses public keys and ciphertexts by rounding coefficients, reducing sizes by ~50%.

=== Suitability for Production

#figure(
  table(
    columns: (auto, auto, auto),
    align: (left, center, center),
    [*Criterion*], [*This Implementation*], [*Production (ML-KEM)*],
    [Security proof], [ (IND-CPA)], [ (IND-CCA)],
    [Parameter security], [ (128/256-bit)], [ (NIST Level 1/3/5)],

    [Side-channel resistance], [Partial], [Extensive],
    [Decryption failures], [~1%], [<$2^(-128)$],
    [Standardisation], [No], [NIST FIPS 203],
    [*Production ready*], [*No*], [*Yes*],
  ),
  caption: [Suitability assessment for production deployment]
)

This implementation is suitable for academic research and education, prototype development and experimentation, and understanding lattice-based cryptography. For real-world deployment, NIST-standardised ML-KEM [27] or other extensively analysed implementations are needed.

== Summary

The Module-LWE variant achieves IND-CPA security under the decisional Module-LWE assumption (Theorem 8.1), with concrete security reduction to well-studied lattice problems [11]. Three parameter sets provide 128-bit, 192-bit, and 256-bit classical security levels, with resistance against known lattice attacks verified through BKZ complexity analysis. The chosen error parameter $sigma = 0.5$ results in approximately 1% decryption failure rate, acceptable for academic purposes but requiring adjustment for production use. The implementation maintains basic cryptographic hygiene (secure randomness, constant-time arithmetic) but lacks advanced side-channel countermeasures required for high-security deployments. Combined with the Fujisaki-Okamoto transformation [16] implemented in `fo.go` and `kem.go`, the complete system achieves IND-CCA security suitable for academic demonstration and research purposes.




= Performance Evaluation <performance-evaluation>

== Test Environment

All benchmarks were executed using Go's built-in `testing` framework
(`go test -bench .`) on the following hardware and software configuration.

#figure(
  table(
    columns: (auto, auto),
    align: left,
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

The Go benchmarking harness runs each benchmark function for a sufficient number of iterations (`b.N`) so that the total elapsed time exceeds one second, then reports the mean nanoseconds per operation (`ns/op`). The iteration counts shown reflect the relative cost of each operation: cheaper operations accumulate far more iterations.

== Raw Benchmark Results

#figure(
  table(
    columns: (2fr, 1fr, 1.2fr, 1.5fr),
    align: (left, right, right, left),
    [*Benchmark*], [*Iterations*], [*ns/op*], [*µs/op (approx.)*],

    // KEM
    [`BenchmarkKEMKeyGen`],           [3 172],    [370 269], [370.3 µs],
    [`BenchmarkKEMEncaps`],           [12 326],   [97 404],  [97.4 µs],
    [`BenchmarkKEMDecaps`],           [10 000],   [101 538], [101.5 µs],
    [`BenchmarkDeterministicEncrypt`],[13 603],   [88 068],  [88.1 µs],
    [`BenchmarkSerializeCiphertext`], [828 800],  [1 565],   [1.6 µs],

    // Module-LWE PKE
    [`BenchmarkModuleLWEKeyGen`],     [3 050],    [391 149], [391.1 µs],
    [`BenchmarkModuleLWEEncrypt`],    [6 502],    [178 373], [178.4 µs],
    [`BenchmarkModuleLWEDecrypt`],    [402 955],  [2 591],   [2.6 µs],

    // Ring-LWR PKE
    [`BenchmarkRingLWRKeyGen`],       [10 000],   [103 848], [103.8 µs],
    [`BenchmarkRingLWREncrypt`],      [22 357],   [48 399],  [48.4 µs],
    [`BenchmarkRingLWRDecrypt`],      [598 640],  [1 711],   [1.7 µs],
  ),
  caption: [Complete benchmark results (default 128-bit parameter set)],
)

== Analysis by Component

=== Module-LWE PKE

The Module-LWE instantiation operates over module lattices with rank $k$ over a polynomial ring $R_q = ZZ_q [x] \/ (x^n + 1)$. The default parameter set corresponds to a 128-bit security target ($n = 256$, $k = 2$).

#figure(
  table(
    columns: (auto, auto, auto),
    align: left,
    [*Operation*], [*Latency*], [*Relative cost*],
    [Key generation], [391.1 µs], [Baseline (slowest)],
    [Encryption],    [178.4 µs], [0.46× keygen],
    [Decryption],    [2.6 µs],   [0.007× keygen],
  ),
  caption: [Module-LWE PKE operation costs],
)

The highly asymmetric encrypt/decrypt ratio (≈ 69×) is a structural feature of LWE-based schemes: decryption is a single inner-product evaluation followed by a rounding step, whereas encryption requires sampling fresh randomness, computing a matrix–vector product, and encoding the message. Key generation dominates because it involves generating the full public matrix $bold(A) in R_q^(k times k)$ as well as the secret and error vectors.

=== Ring-LWR PKE

The Ring-LWR variant replaces Gaussian error sampling with deterministic rounding, operating over a single ring $R_q$ ($n = 256$, $k = 1$ effectively).

#figure(
  table(
    columns: (auto, auto, auto),
    align: left,
    [*Operation*], [*Latency*], [*Relative cost*],
    [Key generation], [103.8 µs], [Baseline],
    [Encryption],    [48.4 µs],  [0.47× keygen],
    [Decryption],    [1.7 µs],   [0.016× keygen],
  ),
  caption: [Ring-LWR PKE operation costs],
)

Ring-LWR is uniformly faster than Module-LWE across all operations: key generation is 3.8× faster, encryption is 3.7× faster, and decryption is 1.5× faster. This speedup is primarily attributable to two factors: (1) the ring structure reduces matrix dimensions from $k times k$ to scalar, and (2) eliminating Gaussian sampling, a notoriously expensive operation, in favour of deterministic rounding removes a significant constant-time bottleneck.

=== KEM (Fujisaki–Okamoto Layer)

The KEM is built by composing the underlying PKE with the FO transformation, which converts IND-CPA security into IND-CCA security by requiring re-encryption during decapsulation.

#figure(
  table(
    columns: (auto, auto, auto),
    align: left,
    [*Operation*], [*Latency*], [*Notes*],
    [Key generation (`KEMKeyGen`)],    [370.3 µs], [≈ Module-LWE keygen + FO overhead],
    [Encapsulation (`KEMEncaps`)],     [97.4 µs],  [Deterministic encrypt + hash oracles],
    [Decapsulation (`KEMDecaps`)],     [101.5 µs], [Decrypt + re-encrypt + branch],
    [Deterministic encrypt],           [88.1 µs],  [Core FO primitive],
    [Ciphertext serialisation],        [1.6 µs],   [Negligible overhead],
  ),
  caption: [KEM and FO-layer operation costs],
)

*Encapsulation vs. deterministic encryption overhead.* `KEMEncaps` (97.4 µs) costs only ≈ 10.6% more than `DeterministicEncrypt` alone (88.1 µs). This small surplus corresponds to random message sampling, the hash-oracle calls ($G$, $H$), and packing the shared secret, confirming the FO wrapper is lean.

*Decapsulation cost.* At 101.5 µs, `KEMDecaps` is slightly slower than `KEMEncaps`. This is expected: decapsulation must decrypt (cheap, 2.6 µs), then perform a full re-encryption to verify the ciphertext, then select between the accept and reject paths. The re-encryption cost dominates, making encapsulation and decapsulation effectively symmetric: a desirable property for balanced protocol design.

*Key generation overhead.* `KEMKeyGen` (370.3 µs) is slightly faster than raw `BenchmarkModuleLWEKeyGen` (391.1 µs). The difference is within normal run-to-run variance and should not be over-interpreted; both represent the same underlying lattice computation.

== Module-LWE vs. Ring-LWR: Trade-off Summary

#figure(
  table(
    columns: (1.8fr, 1fr, 1fr, 1.6fr),
    align: left,
    [*Dimension*], [*Module-LWE*], [*Ring-LWR*], [*Winner*],
    [KeyGen latency],      [391 µs],  [104 µs],  [Ring-LWR (3.8×)],
    [Encrypt latency],     [178 µs],  [48 µs],   [Ring-LWR (3.7×)],
    [Decrypt latency],     [2.6 µs],  [1.7 µs],  [Ring-LWR (1.5×)],
    [Security assumption], [Module-LWE (standard)], [Ring-LWR (less studied)], [Module-LWE],
    [Error distribution],  [Gaussian], [Rounding], [Ring-LWR (simpler)],
    [Module rank $k$],     [$k=2,3,4$], [$k=1$],  [Context-dependent],
    [Ciphertext size],     [Larger],  [Smaller],  [Ring-LWR],
  ),
  caption: [Module-LWE vs. Ring-LWR comparison],
)

Ring-LWR delivers substantially better raw performance, but this comes with a security caveat: the hardness of Ring-LWR is less studied than Module-LWE in the literature, and the deterministic rounding means the scheme's security relies more heavily on the hardness of the LWR problem without a noise smudging margin. Module-LWE, by contrast, is a conservative choice with a well understood reduction to the worst-case hardness of lattice problems over module lattices.

== Comparison with Kyber / ML-KEM

NIST standardised Kyber as ML-KEM (FIPS 203) in August 2024. Kyber is also built on Module-LWE and provides a directly comparable baseline.

#figure(
  table(
    columns: (1.5fr, 1fr, 1fr, 1.6fr),
    align: left,
    [*Operation*], [*This impl. (µs)*], [*Kyber-512† (µs)*], [*Ratio*],
    [KeyGen],  [391],  [≈ 15–25],  [≈ 16–26× slower],
    [Encaps],  [97],   [≈ 20–30],  [≈ 3–5× slower],
    [Decaps],  [102],  [≈ 20–30],  [≈ 3–5× slower],
  ),
  caption: [Indicative comparison with Kyber-512 (128-bit security). Reference C implementation figures from NIST submission benchmarks on comparable x86 hardware; Go implementations of Kyber typically run 2–4× slower than the C reference.],
)

The performance gap is significant and attributable to several architectural differences:

+ *NTT (Number Theoretic Transform).* Production Kyber implementations use optimised NTT-based polynomial multiplication with hand-tuned assembly or SIMD intrinsics. This implementation uses generic polynomial multiplication, which has a substantially higher constant factor.

+ *Sampling.* Kyber uses CBD (centred binomial distribution) sampling, which is significantly cheaper than Gaussian sampling and implemented as a simple XOR chain. This implementation uses Gaussian sampling for Module-LWE, which requires rejection sampling loops.

+ *Codebase maturity.* Kyber has undergone years of optimisation by multiple teams. This is a research implementation whose primary goal is correctness and clarity rather than throughput.

For a research or educational implementation without NTT or SIMD optimisations, the achieved throughput (97–102 µs for encaps/decaps) is entirely reasonable and consistent with unoptimised Go implementations reported in the literature.

== Security Parameter Sets

Correctness tests confirm all three security levels pass a full KEM round-trip:

#figure(
  table(
    columns: (auto, auto, auto, auto),
    align: left,
    [*Level*], [*Parameters*], [*KEM round-trip*], [*NIST equivalent*],
    [128-bit], [$n=256, k=2$], [Pass], [Kyber-512 / ML-KEM-512],
    [192-bit], [$n=256, k=3$], [Pass], [Kyber-768 / ML-KEM-768],
    [256-bit], [$n=512, k=4$], [Pass], [Kyber-1024 / ML-KEM-1024],
  ),
  caption: [Security parameter set validation],
)

Note that benchmarks above use the default 128-bit parameter set. The 192- and 256-bit sets will incur proportionally higher costs due to the increased module rank $k$ and, for $n=512$, the larger ring dimension.

== Serialisation

Ciphertext serialisation (`BenchmarkSerializeCiphertext`) executes in 1.6 µs, roughly 60× faster than decryption and three orders of magnitude faster than key generation. This confirms that serialisation is not a performance bottleneck in any realistic protocol scenario, even when ciphertexts are serialised and transmitted at high frequency.

== Summary

#figure(
  table(
    columns: (2fr, 1fr, 1fr),
    align: left,
    [*Finding*], [*Value*], [*Implication*],
    [KEM encaps + decaps balance],       [97 vs 102 µs], [Symmetric protocol design],
    [Ring-LWR speedup over Module-LWE],  [3.7–3.8×],    [Use Ring-LWR where performance dominates],
    [FO wrapper overhead],               [≈ 10%],        [Lightweight IND-CCA upgrade],
    [Serialisation cost],                [1.6 µs],       [Not a bottleneck],
    [Gap vs. Kyber (encaps/decaps)],     [3–5×],         [Expected without NTT/SIMD],
  ),
  caption: [Summary of key performance findings],
)

This implementation successfully demonstrates the Lindner–Peikert PKE scheme and its FO-based KEM at all three NIST security levels. The performance figures are consistent with an unoptimised, correctness-focused Go implementation: encapsulation and decapsulation both execute in under 105 µs, key generation in under 400 µs, and ciphertext serialisation in under 2 µs.

The primary bottleneck is key generation, driven by Gaussian sampling and unoptimised polynomial arithmetic. Future optimisation directions include NTT-based polynomial multiplication, replacing Gaussian with CBD sampling (as used in Kyber), and making use of Go's `math/bits` intrinsics for modular reduction. These changes could realistically bring performance within 2–3× of the Kyber reference implementation.

From a security standpoint, the Module-LWE instantiation provides conservative, well-founded post-quantum security, while the Ring-LWR instantiation offers a 3.7× throughput improvement at the cost of a less-studied hardness assumption. The FO transformation adds IND-CCA security with negligible runtime overhead, confirming its suitability as a lightweight CCA upgrade for the underlying IND-CPA scheme.

#pagebreak()

= Self-Evaluation <self-evaluation>

== Overview

This section reflects on the quality of work produced across both terms, examining adherence to good software engineering practices, project management, and the overall development process. 

It also considers how the project went in broader terms: what was done well, what was done poorly, what was learned, and where the work could go next.

== Term 1: Research and Foundational Implementation

Term 1 established a strong theoretical grounding and a working proof-of-concept implementation ahead of schedule. The three-phase structure: foundational research (Weeks 1–4), practical implementation (Weeks 5–7), and comparative analysis (Weeks 8–10) was adhered to closely, with most milestones completed earlier than planned. This buffer proved valuable during the more technically demanding phases later in the term.

The early research phase produced three written technical documents: the motivation paper, the hard problems report, and the LWE variant comparison. These were completed concurrently with implementation rather than as a separate phase, which prevented knowledge loss and kept writing grounded in practical context. In retrospect, the sequential approach, completing theory before implementation  was safe but delayed practical insights. Earlier prototyping could have surfaced gaps in theoretical understanding more quickly.

The most significant deviation from the project plan was the decision to replace the initially planned Python implementation with Go and the Lattigo v5 library. This required additional self-directed learning but was the correct engineering decision: Lattigo provides production-quality NTT-based polynomial ring arithmetic, and Go's `crypto/rand` and `crypto/subtle` packages allowed cryptographically appropriate randomness and constant-time operations without relying on third-party dependencies. The Regev proof-of-concept in Week 5 was immediately followed by the more substantial Lindner–Peikert implementation, which demonstrated good incremental development practice, building complexity gradually rather than attempting the full construction in one step.

One identified weakness in Term 1 was insufficient testing rigour for the Lindner–Peikert implementation at the time of writing. Unit tests were present but superficial, and the codebase had no known-answer tests at the end of the term. This was recognised explicitly in the Term 1 diary analysis and corrected systematically at the start of Term 2.

== Term 2: Implementation Quality and Software Engineering

Term 2 demonstrated significantly more mature software engineering practice. The work progressed through systematic construction of a complete cryptographic stack: unit testing, known-answer testing, the Fujisaki–Okamoto transformation, a full KEM construction, formal security analysis, and performance evaluation. Across this work, several aspects of good practice are worth noting.

=== Testing and Verification

The test suite grew to over 40 test and benchmark functions across three test files, each targeting a distinct architectural layer. This layered testing strategy: `main_test.go` for PKE correctness, `main_known-answer_test.go` for security levels and edge cases, and `fo_test.go` for the FO transform and KEM integration  mirrors the layered architecture of the codebase itself and ensured that failures could be isolated to a specific component.

Known-answer tests using deterministic RNG seeding were a strong addition. Rather than relying solely on probabilistic correctness checks, the KAT suite pins expected ciphertext hashes, providing a regression barrier against subtle changes to the encoding or sampling logic. The boundary condition tests (`TestBoundaryConditions`) covering the empty message, null bytes, all-zero and all-ones blocks, and alternating patterns show consideration for edge cases that are commonly overlooked in cryptographic implementations. The concurrent correctness test (`TestConcurrentEncryption`) using 10 goroutines across 10 encrypt–decrypt cycles addressed thread safety explicitly, which is a meaningful concern in a library context.

The decryption correctness probability test (`TestDecryptionCorrectnessProbability`) is notable in that it turns a known limitation of the implementation, the approximately 1% failure rate arising from the small error parameter $sigma = 0.5$  into a formally verified property rather than an undocumented defect. The choice to document and test this boundary rather than hide it.

=== Architecture and Separation of Concerns

The codebase is organised into five source files with clearly separated responsibilities: polynomial ring operations via Lattigo, PKE schemes in `main.go`, FO transform logic in `fo.go`, and KEM operations in `kem.go`. This separation allowed each layer to be tested independently and makes the relationship between the mathematical construction and the code traceable. The `PKEScheme` interface provides a clean abstraction boundary that allows the Module-LWE and Ring-LWR schemes to be substituted without modifying the FO or KEM layers.

=== Cryptographic Engineering

Several implementation decisions demonstrate awareness of cryptographic engineering principles beyond the algorithmic level. Domain separation in the three hash oracles ($G$, $H$, $K$) is enforced by single-byte prefixes and verified by a dedicated test (`TestHashOracleDomainSeparation`). The `CiphertextEqual` function routes through `crypto/subtle.ConstantTimeCompare` rather than a direct byte comparison, correctly treating timing leakage in the re-encryption check as a security property rather than a performance concern. The `CoinStream` counter-mode construction ensures that derandomised encryption produces identical ciphertexts on repeated calls with the same seed regardless of how many bytes are requested per `Read` call, a property that was verified explicitly (`TestCoinStreamCrossesBlockBoundary`). Together these details show that my implementation was developed with an understanding of why each component exists in the FO construction rather than as a mechanical translation from pseudocode.

The `example_usage_test.go` file adds practical value beyond correctness verification. The hybrid encryption example (`TestExample2_HybridEncryption`)  where the KEM shared secret is used as an AES-GCM key for bulk data demonstrates the intended deployment pattern clearly. The tampered ciphertext example (`TestExample3_TamperedCiphertext`) includes commentary explaining that implicit rejection is a security feature rather than a flaw, which reflects a pedagogical aim consistent with the educational purpose of the codebase.

=== Git Workflow and Project Management

Throughout both terms, the Git workflow followed a disciplined branch-and-merge pattern. Each distinct piece of work, implementation, tests, documentation, benchmarking that was developed on its own branch and merged to main on completion. The diary records no significant merge conflicts or rework cycles, suggesting that branches were kept short-lived and scoped to a single coherent change. Documentation was consistently produced concurrently with implementation rather than retrospectively. `README.md` was updated whenever new test commands or dependencies were introduced, and technical documents were uploaded in both source (`.typ`) and compiled (`.pdf`) form. This version-controlled documentation practice means the repository is self-contained.

The project diary maintained throughout both terms is itself evidence of good project management practice. Weekly entries with specific dates and function names provide a granular audit trail that is more useful for retrospective analysis than high-level milestone summaries alone.

== How Did the Project actually Go?

The project delivered every planned milestone and several unplanned ones. Both PKE schemes are implemented, tested, benchmarked, and documented. The Fujisaki-Okamoto transformation is complete. The KEM construction is correct and verified at three security levels. The formal IND-CPA security analysis was written ahead of schedule. Most milestones were reached earlier than planned, and where errors occurred.

What made it work was the incremental structure. Moving from the Regev proof of concept in Week 5 to the Lindner-Peikert implementation in Weeks 8-9, then to the FO transform and KEM in Term 2, meant that each step built directly on the last. No component was written in isolation from the broader construction it belonged to. This kept the codebase coherent and made the formal analysis easier to write because the code already mirrored the mathematical definitions.

== What Was Done Well?

=== Testing culture throughout, not at the end

The most consistent strength across the project was making sure testing was a top priority. Every major component arrived with its own test suite. The PKE layer has 15 unit tests covering key generation, encrypt-decrypt round-trips across both schemes, module rank variation, long messages, null bytes, and sampling functions. The known-answer test suite adds deterministic RNG seeding, ciphertext hashing, security parameter validation across 128/192/256-bit levels, decryption correctness probability measurement, boundary condition coverage, noise distribution verification, and concurrent correctness testing across 10 goroutines.

The FO and KEM layers are covered by a further 20 test functions in `fo_test.go`, including the critical `TestDeterministicEncryptReproducibility` test that pins the FO re-encryption property, tamper detection tests for both `C0` and `C1`, cross-key rejection, implicit rejection pseudorandomness, and full round-trip tests at all three security parameter sets.

The decision to test `TestDecryptionCorrectnessProbability` explicitly, measuring the approximately 1% failure rate arising from the small noise parameter $sigma = 0.5$, was a good one. It turns a known limitation into a formally verified property rather than leaving it as undocumented behaviour.

=== The `PKEScheme` interface and layered architecture

Defining `PKEScheme` as a Go interface with `KeyGen`, `Encrypt`, `Decrypt`, and `GetParameters` was the single best structural decision in the codebase. It meant that `fo.go` and `kem.go` could be written against the interface rather than against either concrete scheme, and that the Module-LWE and Ring-LWR implementations could be substituted at the `NewPKEScheme` factory level without touching the FO or KEM logic. The five file structure (`main.go`, `fo.go`, `kem.go`, and two test files) reflects this clearly.

=== Cryptographic engineering details

Several implementation decisions go beyond a mechanical translation of pseudocode and reflect genuine understanding of why the components exist:

- *Domain separation* in the three hash oracles ($G$, $H$, $K$) is enforced by distinct tag bytes (`0x01`, `0x02`, `0x03`) and is verified by `TestHashOracleDomainSeparation`.

- *Constant-time comparison* in `CiphertextEqual` routes through `crypto/subtle.ConstantTimeCompare` rather than a direct byte comparison. The FO re-encryption check is precisely the point at which a timing side-channel would be exploitable.

- *Counter-mode coin stream* in `CoinStream` produces a byte stream that is fully determined by the seed regardless of how many bytes are requested per `Read` call, verified by `TestCoinStreamCrossesBlockBoundary`. This is the property the FO transform requires for the re-encryption check to work.

- *Implicit rejection* is not hidden. The tampered ciphertext example in `TestExample3_TamperedCiphertext` includes explicit commentary that it is a security feature rather than a defect, and `TestKEMImplicitRejectionDistinctOutputs` verifies that two differently-tampered ciphertexts produce different rejection outputs.

=== Documentation concurrent with implementation

Every implementation was accompanied by written documentation at roughly the same time. The `README.md` was updated whenever new commands were introduced. Technical documents were uploaded in both `.typ` and `.pdf` form. 

=== The language and library choice

 Lattigo provides production-quality NTT-based polynomial ring arithmetic that would have been impractical to replicate from scratch. Go's `crypto/rand` and `crypto/subtle` packages handled cryptographically appropriate randomness and constant-time operations without third-party dependencies. The benchmarking results were meaningful precisely because the underlying arithmetic was not hand-rolled.

== What Was Done Poorly?


=== The null byte handling is a known limitation

`TestNullBytes` documents that a message containing embedded null bytes (such as `{0x48, 0x65, 0x6C, 0x00, 0x00, 0x6C, 0x6F}`) may not decode fully correctly because the length-prefix encoding scheme uses a scaled first coefficient to recover message length. This is noted in the test with a relaxed assertion ("we should get at least `Hel`"). It is not a correctness failure of the encryption scheme, but it is a limitation of the encoding layer that would need to be addressed before the implementation could handle arbitrary binary data reliably.

=== The `Sigma = 0.5` noise parameter is too small for real security

The default noise parameter was chosen for correctness in testing, not for security. The decryption correctness probability test measures a failure rate below 1% at this value, but a meaningful security argument requires a noise parameter large enough to make the LWE problem hard, which typically implies $sigma$ of order $sqrt(n)$ or larger. This is acknowledged in the code comments but is worth restating: the codebase is an educational reference implementation, not a production system, and the parameters should be understood in that context.

== What Was Learned?

=== The Fujisaki--Okamoto transformation is not just a wrapper

Before implementing `fo.go`, the FO transform was understood as "converts IND-CPA to IND-CCA2 by re-encrypting and checking". After implementing it, my understanding is more precise: the transform requires derandomised encryption (so that re-encryption is deterministic), a coin stream that expands the seed correctly across block boundaries (so that the ciphertext is fully reproducible), constant-time comparison (so that the accept/reject branch is not a side-channel), and implicit rejection (so that the reject branch returns a value that is computationally indistinguishable from the accept branch to an adversary without the secret key). Each of these is a separate requirement, and each has a corresponding test.

=== Go and Lattigo are a productive environment for cryptographic prototyping

The Lattigo library handled polynomial ring arithmetic correctly and efficiently, and Go's standard library provided the cryptographic primitives (SHA-256, AES-GCM, `crypto/rand`, `crypto/subtle`) needed for the rest of the construction without requiring any additional dependencies. The module system made dependency management straightforward. The built-in benchmark framework made performance measurement easy enough.

== Where Next?

=== Closer alignment with NIST standards

CRYSTALS-Kyber (now standardised as ML-KEM under FIPS 203) uses Module-LWE as its underlying hard problem and an FO-style transform for CCA2 security, the same construction as this project. A natural next step would be to align the parameter sets, encoding scheme, and hash oracle definitions with the Kyber specification and measure how the implementations compare on correctness, performance, and ciphertext size. This would bridge the gap between educational reference code and a standards-compliant implementation.

=== Threshold and multi-party extensions

The Module-LWE structure of the PKE scheme is compatible with threshold decryption, where the secret key is split among $t$ parties and decryption requires cooperation from at least $t$ of them. Implementing a two-party threshold variant of the Lindner--Peikert scheme would be a meaningful extension that the existing `PKEScheme` interface could accommodate with relatively few changes to the core logic.

=== Broader library scope

The codebase currently covers two LWE-based PKE schemes and the KEM derived from them. Extending it to include a digital signature scheme, such as Dilithium (now standardised as ML-DSA under FIPS 204), which uses Module-LWE and Module-SIS, would make the repository a more complete reference for the lattice-based cryptography stack and would demonstrate the versatility of the underlying algebraic structure that the motivation paper described.

== Summary

Across both terms, the project demonstrated consistent adherence to good software engineering practice: incremental development with meaningful intermediate deliverables, comprehensive layered testing, disciplined version control and concurrent documentation. The main weaknesses were the initially insufficient test coverage at the end of Term 1 and the slightly over optimistic time allocation for the final submission phase. Both were identified and managed without compromising the final deliverables. My codebase is well-structured, thoroughly tested, and documented to a standard appropriate for its stated purpose as an educational reference for lattice-based cryptographic engineering.










#pagebreak()

= Conclusion <conclusion>

This project set out to implement and evaluate lattice-based cryptographic schemes as practical post-quantum alternatives to classical public-key cryptosystems, and to bridge the gap between theoretical constructions and working software. The work has achieved all of its stated objectives across four areas: theoretical analysis, implementation, security proofing, and performance evaluation.

== Theoretical Contributions

The project established rigorous foundations in lattice theory, covering the Shortest Vector Problem, the Closest Vector Problem, and the Learning With Errors problem. The comparative analysis of LWE variants standard LWE, Ring-LWE, Module-LWE, Binary-LWE, LWR, and Ring-LWR, providing a structured view of the security-efficiency trade-offs that inform parameter choices in deployed systems. This analysis identified Module-LWE as the most practically conservative choice, validated by its selection as the basis for NIST's ML-KEM standard, while Ring-LWR emerged as a compelling alternative where performance is the biggest constraint.

== Implementation

Two IND-CPA secure PKE schemes were implemented in Golang using the Lindner-Peikert construction: a Module-LWE variant using $k times k$ polynomial matrix arithmetic, and a Ring-LWR variant that eliminates discrete Gaussian sampling in favour of deterministic rounding. Both were extended to an IND-CCA secure KEM through the Fujisaki-Okamoto transformation, implementing derandomised encryption via a counter-mode coin stream, constant-time ciphertext comparison using `crypto/subtle`, domain-separated hash oracles, and implicit rejection for tampered or invalid ciphertexts. The codebase is structured in clearly separated layers: polynomial ring, PKE, FO transform, KEM, making the relationship between mathematical construction and software clear.

== Security Analysis

Formal IND-CPA security proofs were provided for both scheme variants using a game-hopping argument, reducing adversarial advantage to the hardness of the decisional Module-LWE and Ring-LWR assumptions respectively. Concrete security estimates using the BKZ complexity model confirmed that the three parameter sets achieve approximately 128-bit, 192-bit, and 256-bit classical security. The known correctness limitation, a decryption failure rate of approximately 1% at the 128-bit parameter set arising from the intentionally small error parameter $sigma = 0.5$ — was identified, analysed, and documented with concrete mitigation strategies. The complete test suite, comprising over 40 tests and benchmarks, confirmed correctness across all security levels, boundary conditions, and concurrent execution.

== Performance Findings

Benchmarking revealed that Ring-LWR achieves 3.7–3.8× faster key generation and encryption than Module-LWE, confirming that the elimination of Gaussian sampling and the reduction in matrix dimensionality from rank $k$ to scalar yield substantial practical benefits. The Fujisaki-Okamoto transformation added about 10% overhead over the underlying deterministic encryption, demonstrating that IND-CCA security can be achieved at minimal cost. KEM encapsulation and decapsulation both executed in under 105 µs at the 128-bit security level, with ciphertext serialisation adding under 2 µs, negligible in any realistic protocol context. Compared with NIST ML-KEM (Kyber), the implementation runs approximately 3–5× slower on encapsulation and decapsulation operations, attributable to the absence of NTT-optimised assembly, SIMD intrinsics, and the cheaper centred binomial distribution sampling used in Kyber, a gap consistent with other unoptimised research-oriented Go implementations.

== Limitations and Future Work

This implementation is designed for educational and research purposes and is not production-ready. The primary limitations are the small error parameter, the absence of ciphertext compression, the non-constant-time Box-Muller Gaussian sampler, and the lack of countermeasures against power analysis and fault attacks. Future work could address these directly: replacing the Gaussian sampler with a constant-time CDT or centred binomial sampler, implementing coefficient compression to reduce ciphertext size by 30–50%, and incorporating NTT assembly optimisations to close the performance gap with ML-KEM. A further direction would be implementing the full $hat("FO")^bot$ transformation as specified in FIPS 203 to achieve strict conformance with the ML-KEM standard.

== Closing Remarks

The emergence of practical quantum computing represents a real and time-sensitive threat to the cryptographic infrastructure upon which modern digital society depends. This project contributes a documented, tested, and formally analysed implementation of lattice-based cryptography that makes the construction of post-quantum schemes accessible for study, experimentation, and further research. The work demonstrates that the theoretical promise of lattice-based cryptography, strong security foundations, practical efficiency, and versatile primitive support translates into implementable, understandable software systems suitable for the post-quantum era.



#pagebreak()



= References <references>

[1] P. W. Shor, "Algorithms for quantum computation: Discrete logarithms and factoring," in Proceedings 35th Annual Symposium on Foundations of Computer Science, IEEE, Nov. 1994, pp. 124-134.

[2] National Institute of Standards and Technology, "NIST Announces First Four Quantum-Resistant Cryptographic Algorithms," NIST News, July 2022. [Online]. Available: https://www.nist.gov/news-events/news/2022/07/nist-announces-first-four-quantum-resistant-cryptographic-algorithms

[3] O. Regev, "On lattices, learning with errors, random linear codes, and cryptography," in Proceedings of the 37th Annual ACM Symposium on Theory of Computing (STOC '05), May 2005, pp. 84-93. [Online]. Available: https://dl.acm.org/doi/pdf/10.1145/1060590.1060603

[4] Red Hat, "Post-quantum cryptography: Lattice-based cryptography," Red Hat Blog, 2023. [Online]. Available: https://www.redhat.com/en/blog/post-quantum-cryptography-lattice-based-cryptography

[5] D. Micciancio and O. Regev, "Lattice-based cryptography," in Post-Quantum Cryptography, D. J. Bernstein, J. Buchmann, and E. Dahmen, Eds. Berlin, Heidelberg: Springer, 2009, pp. 147-191.

[6] C. Peikert, "A Decade of Lattice Cryptography," Foundations and Trends in Theoretical Computer Science, vol. 10, no. 4, pp. 283-424, 2016.

[7] D. Stebila and M. Mosca, "Post-quantum Key Exchange for the Internet and the Open Quantum Safe Project," in Selected Areas in Cryptography -- SAC 2016, Springer, 2017, pp. 14-37.

[8] J. Buchmann, E. Dahmen, and M. Schneider, "Post-Quantum Cryptography: State of the Art," in The New Codebreakers: Essays Dedicated to David Kahn on the Occasion of His 85th Birthday, Springer, Berlin, 2016, pp. 88-108.

[9] S. Katsikeas, K. Fysarakis, A. Miaoudakis, A. Van Bemten, I. Askoxylakis, I. Papaefstathiou, and A. Plemenos, "Evaluation and Comparison of Lattice-Based Cryptosystems for a Secure Quantum Computing Era," Electronics, vol. 12, no. 12, pp. 2643, June 2023.

[10] V. Lyubashevsky, C. Peikert, and O. Regev, "On ideal lattices and learning with errors over rings," in Advances in Cryptology -- EUROCRYPT 2010, H. Gilbert, Ed. Berlin, Germany: Springer, 2010, pp. 1-23.

[11] A. Langlois and D. Stehlé, "Worst-case to average-case reductions for module lattices," Des. Codes Cryptogr., vol. 75, no. 3, pp. 565-599, Jun. 2015.

[12] D. Micciancio, "On the hardness of learning with errors with binary secrets," Theory Comput., vol. 14, no. 1, pp. 1-17, 2018.

[13] A. Banerjee, C. Peikert, and A. Rosen, "Pseudorandom functions and lattices," in Advances in Cryptology -- EUROCRYPT 2012, D. Pointcheval and T. Johansson, Eds. Berlin, Germany: Springer, 2012, pp. 719-737.

[14] J. Alwen, S. Krenn, K. Pietrzak, and D. Wichs, "Learning with rounding, revisited: New reduction, properties and applications," in Advances in Cryptology -- CRYPTO 2013, R. Canetti and J. A. Garay, Eds. Berlin, Germany: Springer, 2013, pp. 57-74.

[15] E. Fujisaki and T. Okamoto, "Secure integration of asymmetric and symmetric encryption schemes," in _Proc. CRYPTO'99_, ser. Lecture Notes in Computer Science, vol. 1666. Springer, Heidelberg, 1999, pp. 537--554.

[16] E. Fujisaki and T. Okamoto, "Secure integration of asymmetric and symmetric encryption schemes," _J. Cryptol._, vol. 26, no. 1, pp. 80--101, Jan. 2013.

[17] G. Xu. (2024, Sep.). "The Fujisaki-Okamoto transformation (1): the preliminaries." [Online]. Available: https://xuganyu96.github.io/cryptography/2024/09/20/fujisaki-okamoto.html

[18] D. Hofheinz, K. Hövelmanns, and E. Kiltz, "A modular analysis of the Fujisaki-Okamoto transformation," in _Proc. Theory of Cryptography Conf. (TCC 2017)_, Part I, ser. Lecture Notes in Computer Science, vol. 10677. Springer, Cham, 2017, pp. 341--371.

[19] L. Prokop. (2020, Jun.). "The Fujisaki-Okamoto transform." [Online]. Available: https://lukas-prokop.at/articles/2020-06-19-fo-transform

[20] J. Duman, K. Hövelmanns, E. Kiltz, V. Lyubashevsky, and G. Seiler, "Faster lattice-based KEMs via a generic Fujisaki-Okamoto transform using prefix hashing," in _Proc. ACM SIGSAC Conf. Computer and Communications Security (CCS'21)_. ACM, 2021, pp. 2722--2737.

[21] A. I. Sánchez, A. J. C. Troncoso, and J. M. de Fuentes, "Analysis of the FO transformation in the lattice-based post-quantum algorithms," _Mathematics_, vol. 10, no. 16, art. 2967, Aug. 2022.

[22] E. Targhi and D. Unruh, "Post-quantum security of the Fujisaki-Okamoto and OAEP transforms," in _Proc. Theory of Cryptography (TCC 2016)_, ser. Lecture Notes in Computer Science. Springer, Heidelberg, 2016, pp. 192--216.

[23] K. Hövelmanns, A. Hülsing, and C. Majenz, "Failing gracefully: Decryption failures and the Fujisaki-Okamoto transform," in _Proc. ASIACRYPT 2022_, ser. Lecture Notes in Computer Science, vol. 13794. Springer, Cham, 2022, pp. 414--443.

[24] K. Hövelmanns, A. Hülsing, C. Majenz, and F. Sisinni, "(Un)breakable curses - re-encryption in the Fujisaki-Okamoto transform," in _Proc. EUROCRYPT 2025_, ser. Lecture Notes in Computer Science, vol. 15602. Springer, Cham, 2025, pp. 245--274.

[25] J. Bos, L. Ducas, E. Kiltz, T. Lepoint, V. Lyubashevsky, J. M. Schanck, P. Schwabe, G. Seiler, and D. Stehlé, "CRYSTALS-Kyber: A CCA-Secure Module-Lattice-Based KEM," in _2018 IEEE European Symposium on Security and Privacy (EuroS&P)_, 2018, pp. 353--367. Available: https://doi.org/10.1109/EuroSP.2018.00032

[26] R. Lindner and C. Peikert, "Better Key Sizes (and Attacks) for LWE-Based Encryption," in _Topics in Cryptology -- CT-RSA 2011_, ser. Lecture Notes in Computer Science, vol. 6558. Springer, 2011, pp. 319--339. Available: https://doi.org/10.1007/978-3-642-19074-2_21

[27] National Institute of Standards and Technology, "Module-Lattice-Based Key-Encapsulation Mechanism Standard (ML-KEM)," Federal Information Processing Standards Publication FIPS 203, 2024. Available: https://doi.org/10.6028/NIST.FIPS.203

[28] J. Katz and Y. Lindell, _Introduction to Modern Cryptography_, 2nd ed. CRC Press, 2015. Available: https://doi.org/10.1201/b17668

#pagebreak()


= Appendix: User manual and Project Diary <appendix-diary>


This appendix provides instructions for compiling and running all code produced during this project. Each section corresponds to a distinct component of the codebase and includes the commands required to navigate to the relevant directory, install dependencies where applicable, and execute the program or test suite.

the week-by-week project diary maintained throughout both terms of the project. It records research activities, implementation progress, testing milestones, documentation work, and reflective analysis conducted over the course of the project.

#v(3em)

== Prerequisites

Before running any component, ensure the following tools are installed on your system:


- *Go*: version 1.18 or later. Available at `https://go.dev/dl/`.
- *Git*: for cloning the repository and managing branches.

All commands below assume the working directory is the root of the project repository unless otherwise stated.

#v(2em)


== Lindner--Peikert PKE Implementation (Go)

This component contains a full implementation of the Lindner--Peikert public-key encryption scheme, supporting both Module-LWE and Ring-LWR variants.

=== Navigate to the directory

```bash
cd product
cd ImplimentationOfLindnerPeikertPKE
```

=== Install dependencies

```bash
go mod init main
go mod tidy
```

=== Run the main program

```bash
go run main.go
```

=== Run unit tests

```bash
go test -v
```

=== Run the practical example

The following command runs the dedicated example test, which demonstrates encryption and decryption end-to-end with printed output:

```bash
go test -v -run TestExample
```

=== Run benchmarks

```bash
go test -bench=.
```

#v(2em)

== Fujisaki--Okamoto Transformation and KEM (Go)

The Fujisaki--Okamoto (FO) transformation upgrades the Lindner--Peikert PKE to IND-CCA2 security. The resulting Key Encapsulation Mechanism (KEM) is located within the same directory as the Lindner--Peikert implementation.

=== Navigate to the directory

```bash
cd product
cd ImplimentationOfLindnerPeikertPKE
```

=== Run all KEM tests

```bash
go test -v
```

=== Run KEM benchmarks

```bash
go test -bench=.
```

Individual KEM test functions (e.g.\ `TestKEMRoundTrip`, `TestKEMWith128BitParams`) can be targeted using the `-run` flag:

```bash
go test -v -run TestKEMRoundTrip
```

#v(2em)

== Notes

- All `go mod init` commands need only be run once per directory. If a `go.mod` file already exists, this step can be skipped.
- The `-v` flag in `go test -v` enables verbose output, printing the name and result of each test function.
- The `-bench=.` flag runs all benchmark functions in the package. To target a specific benchmark, replace `.` with the benchmark name, e.g.\ `-bench=BenchmarkKEMEncaps`.
- On Windows, replace `./svp_cvp_demo` with `svp_cvp_demo.exe` after compilation.

== Term 1

=== Week 1: 29/09/2025 – 03/10/2025

*Monday (29/09/2025)*

- Looked at resources on FYP project description.
- Looked into LWE and what it means in terms of lattice-based cryptography.
- Produced a template for the project plan in Typst.

*Tuesday (30/09/2025)*

- Looked in depth at the following sources:
  - `https://dl.acm.org/doi/10.1145/1060590.1060603`
  - `https://www.maths.ox.ac.uk/system/files/attachments/sage-introduction.pdf`
- Considered what deliverables would be produced for this term and final deliverables.

*Wednesday (01/10/2025)*

- Looked at the following source to deepen understanding of lattice-based cryptography:
  - `https://www.redhat.com/en/blog/post-quantum-cryptography-lattice-based-cryptography`
- Started writing the abstract for the project report.

*Thursday (02/10/2025)*

- Added another two paragraphs to the abstract. Abstract is almost complete but still needs some more detail and to be checked for grammatical errors.

*Friday (03/10/2025)*

- Completed the abstract.
- Finished the timeline for the project plan.
- Added risks and mitigations.
- Added final deliverables page.
- Added acronyms and glossary page.

=== Week 2: 06/10/2025 – 10/10/2025

*Tuesday (07/10/2025)*

- Finalised project report draft. Removed unnecessary content such as the Term 2 timeline.

*Wednesday (08/10/2025)*

- Attended meeting with supervisor where the project plan was discussed.
- Altered the project plan to be in line with the supervisor's advice.

*Thursday (09/10/2025)*

- Submitted project report.
- Merged project plan to main branch.
- Fixed git merge issues.
- Created template for hard lattice problems report.
- Started to look in depth at CVP and SVP.
- Wrote some basic C++ code to demonstrate SVP and CVP (no lattice libraries used at this stage).
- Wrote a significant part of the abstract for the hard problems report.

*Friday (10/10/2025)*

- Added introduction and background content to the hard problems report, including mathematical notation.

=== Week 3: 13/10/2025 – 17/10/2025

*Monday (13/10/2025)*

- Started on chapters for SVP and CVP. Mostly complete; still needed to verify the mathematics.

*Tuesday (14/10/2025)*

- Started on LWE and SIVP chapters. Substantially complete.

*Friday (17/10/2025)*

- Made significant progress on the hard problems report; finalised LWE variants, relationships between methods, and cryptographic implications.
- Completed conclusion and created index/contents page.
- Created Typst template and filled out abstract for the motivation paper.
- Updated `README.md` with C++ instructions; added final PDF for hard problems paper.

=== Week 4: 20/10/2025 – 24/10/2025

*Monday (20/10/2025)*

- Started writing motivation paper content.
- Finished introduction.
- Finished "The Quantum Threat" section.
- Finished "Why Lattice-Based Cryptography" section.

*Tuesday (21/10/2025)*

- Finished Section 4 and subsections of the motivation paper (Versatility and Advanced Primitives).
- Finished Section 5 and subsections (Standardisation and Practical Deployment).

*Wednesday (22/10/2025)*

- Finished Section 6: comparison with post-quantum alternatives other than lattice-based schemes.

*Thursday (23/10/2025)*

- Finished future challenges section.
- Finished conclusion.
- Paper finished but required a read-through.

*Friday (24/10/2025)*

- Read through and corrected typos in the motivation paper.
- Finalised and uploaded final PDF for motivation paper.

=== Week 5: 27/10/2025 – 31/10/2025

*Monday (27/10/2025)*

- Started reading Lattigo documentation and sources for Go, relevant to implementing the Regev PKE proof of concept:
  - `https://pkg.go.dev/github.com/ldsec/lattigo/v2`
  - `https://github.com/tuneinsight/lattigo`
  - `https://tuneinsight.com/en/homomorphic-encryption-open-source/`

*Tuesday (28/10/2025)*

- Spent almost the whole day working on the PKE in Lattigo with Go. Substantially complete; needs fine-tuning.

*Thursday (30/10/2025)*

- Merged PKE implementation to main.
- Produced unit tests for the PKE proof of concept.
- Merged the tests with main.
- Updated README with further instructions.

=== Week 6: 03/11/2025 – 07/11/2025

*Tuesday (04/11/2025)*

- Started documentation on the PKE proof of concept code:
  - Created headings and `.typ` document.
  - Wrote abstract.
  - Wrote language choice section.
  - Wrote parameter selection section.
  - Wrote architecture design section.

*Wednesday (05/11/2025)*

- Finished documentation on PKE proof of concept code:
  - Completed cryptographic algorithm decision.
  - Completed message encoding design.
  - Completed code quality decisions.
  - Completed performance considerations.
  - Completed security considerations.
- Merged documentation to main.

*Thursday (06/11/2025)*

- Refactored documentation PDF and corresponding `.typ` files into their own directory.
- Refactored C++ code into its own directory.
- Updated README instructions to align with the refactoring.
- Fixed a refactoring error and placed the file in the correct directory.
- Merged refactoring to main.

=== Week 7: 10/11/2025 – 14/11/2025

*Tuesday (11/11/2025)*

- Completed benchmarking of PKE code.
- Updated README with instructions for benchmarking tests and fixed dependency explanation.
- Merged to main.

*Wednesday (12/11/2025)*

- Completed analysis report of benchmarking results. Sections covered:
  - Introduction
  - Benchmark environment
  - Benchmark results
  - Detailed analysis
  - Conclusion
- `.typ` and `.pdf` files added and merged to main.

*Thursday (13/11/2025)*

- Started report on comparison of LWE variants.
- Conducted research into different LWE variants, consulting sources including Regev (2005), Lyubashevsky, Peikert and Regev (2010), Langlois and Stehlé (2015), Micciancio (2018), and Banerjee, Peikert and Rosen (2012).
- Started on the document itself, covering standard LWE, Ring-LWE, and Module-LWE, as well as the introduction and abstract.

*Friday (14/11/2025)*

- Finished three further sections: Binary-LWE, Learning with Rounding (LWR), and Ring-LWR.
- Consulted Alwen et al. (2013) as an additional source.

=== Week 8: 17/11/2025 – 21/11/2025

*Monday (17/11/2025)*

- Wrote text and created tables for the comparative analysis of LWE variants.

*Tuesday (18/11/2025)*

- Finished LWE comparison report: wrote conclusion, reviewed the document, and merged to main.

*Thursday (20/11/2025)*

- Started on the Lindner–Peikert PKE implementation:
  - Created branch and directory for the implementation.
  - Began writing implementation code: basic architecture and data structures.
  - Completed Module-LWE functions: data structure, key generation, encrypt, decrypt, and get-parameters.

*Friday (21/11/2025)*

- Continued on the Lindner–Peikert PKE implementation:
  - Wrote functions for random key generation.
  - Wrote functions for Ring-LWR architecture and sampling algorithms.

=== Week 9: 24/11/2025 – 28/11/2025

*Monday (24/11/2025)*

- Added functions for encoding and decoding.
- Added functions for default parameters and factory functions.
- Added main control flow.
- Debugged code in order for decryption to work correctly.
- Updated README and merged to main.

*Tuesday (25/11/2025)*

- Started on interim documentation:
  - Presentation created and uploaded in both `.pptx` and `.pdf` form.
  - Created retrospective report with sections covering: Introduction, Adherence to Project Plan, Achievements of Milestones, Detailed Analysis of Term 1 Deliverables, Technology Stack Deviation, and Conclusion.

*Friday (28/11/2025)*

- Added interim report document: structured the document, added references from previous work, and wrote the abstract.

*Saturday (29/11/2025)*

- Worked on interim report, adding sections on Project Specification and Project Introduction.

*Sunday (30/11/2025)*

- Fixed spelling mistakes in presentation.
- Fixed formatting within presentation.
- Added click animation effects.
- Worked on interim report, completing the Regev PKE section: design goals, implementation platform, parameters, key generation, encryption/decryption, implementation challenges, testing and validation, benchmarking methodology, performance, size analysis, and trade-off analysis.

=== Week 10: 01/12/2025 – 05/12/2025

*Monday (01/12/2025)*

- Worked on interim documents:
  - Presentation: fixed all formatting, spelling errors, and mistakes. Final version added to repository.
  - Interim report: added and completed sections for the Lindner–Peikert section, including architecture, parameter selections, Ring-LWR, Module-LWE, and code quality.

*Tuesday (02/12/2025)*

- Worked on interim report:
  - Added background sections from previously written reports.
  - Condensed and removed non-essential information.
  - Reports incorporated include: Motivation for Lattice-Based Cryptography, Hard Problems on Lattices, and the LWE Variant Comparison.

*Wednesday and Thursday (03/12/2025 – 04/12/2025)*

- Completed conclusion and all remaining sections of the interim report.
- Trimmed the interim report for a clearer narrative.
- Recorded and uploaded a code demo: `https://youtu.be/jLPRPEpMFG4`.

*Friday (05/12/2025)*

- Further condensed the interim report and finalised changes.
- Altered presentation colour scheme.
- Added PDF format to repository.
- Merged interim documentation to main.
- Added Term 1 analysis to diary.

#pagebreak()

=== Term 1 Analysis

==== Overview and Project Trajectory

Term 1 followed a three-phase structure: foundational research (Weeks 1–4), practical implementation (Weeks 5–7), and comparative analysis with advanced implementation (Weeks 8–10). The work adhered closely to the original plan, though a few changes did occur.

==== Adherence to Plan and Key Deviations

Every task and milestone was completed earlier than anticipated, which allowed a greater buffer. The biggest change was the implementation language choice: the planned Python approach was replaced with Go and Lattigo in Week 5. This required additional learning time but proved beneficial for performance and provided exposure to a production-quality cryptographic library. The C++ demonstrations in Week 3 were too simple and did not use proper lattice libraries.

==== Critical Reflections on Methodology

The sequential approach (complete theory, then implement) was safe but delayed practical insights that could have made theoretical understanding easier. The motivation paper and hard problems report provided grounding, but earlier prototyping would have revealed gaps sooner. The Regev implementation in Week 5 immediately exposed concepts that had been understood theoretically but not fully, particularly around parameter selection.

The Lindner–Peikert implementation (Weeks 8–9) illustrated the complexity of real-world cryptographic engineering. Debugging the decryption functionality consumed significantly more time than the initial implementation, highlighting a consistent underestimation of debugging time for cryptographic code.

==== Learning Outcomes

The most valuable learning occurred at the intersection of theory and practice. Implementing LWE schemes revealed the gap between security proofs and concrete parameter selection, and developed understanding of: memory management and optimisation in cryptographic contexts; the relationship between security parameters and correctness through practical debugging; and trade-offs between key size, computation time, and security that do not appear in theoretical papers.

==== Process Evaluation

*What worked:*
- Weekly milestones maintained momentum and focus.
- Documentation concurrent with implementation prevented knowledge loss.
- Incremental complexity (Regev → Lindner–Peikert) was very effective.
- Git workflow and systematic merging maintained code quality.

*What needed improvement:*
- Testing rigour: unit tests and benchmarking were present but not as deep as desired, particularly for the Lindner–Peikert code which had no unit tests yet.

#pagebreak()

== Term 2

=== Weeks 1–2: 19/01/2026 – 30/01/2026

*Monday (26/01/2026)*

- Started writing unit tests for the Lindner–Peikert schemes. Functions completed:
  - `TestDefaultParameters`, `TestParametersValidation`, `TestModuleLWEKeyGen`, `TestModuleLWEEncryptDecrypt`, `TestModuleLWEMultipleEncryptions`, `TestRingLWRKeyGen`, `TestRingLWREncryptDecrypt`, `TestRingLWRMultipleEncryptions`, `TestNewPKEScheme`, `TestSampleTernary`, `TestEncodeDecodeMessage`.
- Updated `README.md` instructions to include new unit test code.

*Tuesday (27/01/2026)*

- Completed unit testing for the Lindner–Peikert scheme and basic benchmarking. Functions completed:
  - `TestRoundPoly`, `TestDifferentModuleRanks`, `TestLongMessage`, `TestNullBytes`.
  - `BenchmarkModuleLWEKeyGen`, `BenchmarkModuleLWEEncrypt`, `BenchmarkModuleLWEDecrypt`, `BenchmarkRingLWRKeyGen`, `BenchmarkRingLWREncrypt`, `BenchmarkRingLWRDecrypt`.

*Wednesday and Thursday (28–29/01/2026)*

- Implemented known-answer tests. Functions created:
  - `SecurityParameters128`, `SecurityParameters192`, `SecurityParameters256`, `NewDeterministicRNG`, `TestKnownAnswerVectors`, `computeCiphertextHash`, `TestSecurityParameters128Bit`, `TestSecurityParameters192Bit`, `TestSecurityParameters256Bit`, `testSecurityParameterSet`, `ciphertextsEqual`, `TestParameterValidation`, `TestDecryptionCorrectnessProbability`, `TestBoundaryConditions`, `TestNoiseDistribution`, `TestConcurrentEncryption`.

=== Week 3: 02/02/2026 – 06/02/2026

*Tuesday and Wednesday (03/02/2026 – 04/02/2026)*

- Worked on the Fujisaki–Okamoto transformation; created `fo.go`. Functions added:
  - `NewCoinStream`, `CoinStream.Read`, `sampleTernaryCoin`, `sampleGaussianCoin`, `modQsigned`, `NewFOTransform`, `FOTransform.GetPKE`, `HashG`, `HashH`, `HashK`, `SerializeCiphertext`, `SerializeSecretKey`, `writePolyCoeffs`, `putU32LE`, `putU64LE`, `FOTransform.DeterministicEncrypt`, `deterministicEncryptModuleLWE`, `deterministicEncryptRingLWR`, `CiphertextEqual`.

*Thursday and Friday (05/02/2026 – 06/02/2026)*

- Created `kem.go` with functions: `NewKEM`, `KEM.KEMKeyGen`, `KEM.KEMEncaps`, `KEM.KEMDecaps`.
- Started tests for the FO layer. Functions added:
  - `TestCoinStreamDeterminism`, `TestCoinStreamDifferentSeeds`, `TestCoinStreamCrossesBlockBoundary`, `TestSerializeCiphertextDeterministic`, `TestSerializeSecretKeyDeterministic`, `TestSerializeDifferentCiphertexts`, `TestHashOracleDomainSeparation`, `TestHashGDeterministic`, `TestDeterministicEncryptReproducibility`, `TestDeterministicEncryptDifferentMessages`, `TestDeterministicEncryptDecryptRoundTrip`, `TestFOReencryptionAccept`, `TestFOImplicitRejectionOnTamperedCiphertext`, `TestFOImplicitRejectionOnTamperedC0`, `TestKEMRoundTrip`, `TestKEMRoundTripMultiple`, `TestKEMDecapsCrossKey`, `TestKEMImplicitRejectionDistinctOutputs`, `TestKEMWith128BitParams`, `TestKEMWith192BitParams`, `TestKEMWith256BitParams`, `testKEMWithParams`.
- Created benchmark tests:
  - `BenchmarkKEMKeyGen`, `BenchmarkKEMEncaps`, `BenchmarkKEMDecaps`, `BenchmarkDeterministicEncrypt`, `BenchmarkSerializeCiphertext`.

=== Week 4: 09/02/2026 – 13/02/2026

*Thursday (12/02/2026)*

- Added `example_usage.go` with functions: `ExampleBasicKEM`, `ExampleKEMWithSymmetricEncryption`, `ExampleKEMWithTamperedCiphertext`, `ExampleKEMWithWrongKey`, `ExampleMultipleParameterSets`, `runExamples`.

=== Week 5: 16/02/2026 – 20/02/2026

*Wednesday and Thursday (18–19/02/2026)*

- Finalised `example_usage.go` and fixed all bugs.
- Started documentation for the formal IND-CPA security analysis. Sections added: abstract, introduction, and security model and definitions.

*Friday (20/02/2026)*

- Worked on the formal IND-CPA security analysis. Added content for: scheme description and security analysis.

=== Week 6: 23/02/2026 – 27/02/2026

*Monday (23/02/2026)*

- Added security parameters section and attack resistance section to the IND-CPA security analysis.

*Tuesday (24/02/2026)*

- Added security considerations section and comparison with standards section to the IND-CPA security analysis.

*Wednesday (25/02/2026)*

- Wrote conclusion, added reference list, and fixed formatting in the IND-CPA security analysis document.

=== Week 7: 02/03/2026 – 06/03/2026

*Wednesday and Thursday (04–05/03/2026)*

- Looked at and analysed code and benchmarking results for the FO transformation across both schemes.

*Friday (06/03/2026)*

- Wrote and produced Typst and PDF document for the performance benchmarking analysis report. Sections covered:
  - Abstract, test environment, raw benchmark results, analysis by component, trade-off summary, comparison with Kyber, security parameter sets, serialisation, and conclusions.

=== Week 8: 09/03/2026 – 13/03/2026

*Thursday (12/03/2026)*

- Added extra documentation to `main.go`, `kem.go`, and `README.md`.
- Addressed interim report feedback to ensure alignment before adding new content.

=== Weeks 9–14: 16/03/2026 – 17/04/2026

- Spent these five weeks working on all final submission documents:
  - Demo video
  - Final report
  - Professional issues document
- Final report sections written include: Fujisaki–Okamoto transformation, formal IND-CPA security analysis, and performance evaluation.

#pagebreak()

=== Term 2 Diary Analysis

==== Overview

Term 2 was technically ambitious but had a clear structure: build on a working PKE implementation, harden it with formal security properties, and wrap it into a full KEM construction. The diary records strong delivery against the plan, with a few divergences worth noting.

==== Milestone-by-Milestone Assessment

*Weeks 1–2: Unit testing and known-answer tests*

Delivered on schedule and exceeded expectations. The diary logs 11 core unit test functions in Week 1, followed by a further 10 functions plus benchmarks in Week 2, and a full known-answer test (KAT) suite spanning multiple security parameter sets (128/192/256-bit) across Wednesday and Thursday. The KAT implementation (deterministic RNGs, ciphertext hashes, concurrent encryption testing) goes meaningfully beyond the milestone description.

*Weeks 3–5: Fujisaki–Okamoto transformation and KEM construction*

Completed on schedule. The `fo.go` file alone includes coin streams, deterministic encryption for both scheme variants, full serialisation, and three hash oracles. The KEM functions arrived by the end of Week 5 alongside a test suite of over 20 functions and dedicated benchmarks.

*Weeks 5–6: IND-CPA security analysis (originally planned for Weeks 9–10)*

The formal IND-CPA security analysis began in Week 5 and continued through Week 6, ahead of its planned slot. The document includes a full treatment: scheme description, security analysis, parameter sets, attack resistance, comparison with standards, conclusion, and references. Starting this earlier made space for later submission work.

*Weeks 7–8: Performance analysis*

Completed exactly on schedule. Week 7 covered benchmarking analysis of the FO transformation and both underlying schemes; Week 8 produced a polished PDF report with nine sections including a comparison against Kyber and an analysis of the Module-LWE versus Ring-LWR trade-off.

*Week 8: Documentation*

Documentation of `main.go`, `kem.go`, and `README.md` arrived slightly ahead of the planned Week 9–10 slot.

*Weeks 9–14: Final submission phase*

The plan designated Week 11 as a protected buffer, with most content expected to be complete by that point. In practice, five full weeks (9–14) were spent on final submission deliverables: the demo video, the final report, and the professional issues document.

==== Observations

*Testing culture.* A consistent pattern in the diary is the integration of testing throughout implementation phases rather than as an afterthought. Every major component (PKE, FO, KEM) was accompanied by its own test suite, benchmarks, and — for the PKE — known-answer tests.

*Scope expansion.* Several deliverables grew beyond what the plan described. The KAT suite, the `example_usage.go` file, and the depth of the IND-CPA analysis document all represent scope increases that were handled without disruption to the overall timeline.

*Pacing.* The heaviest implementation weeks were 1–5, with the workload tapering into documentation, analysis, and writing from Week 6 onwards — a sensible distribution for a project of this kind.

==== Summary

#figure(
  table(
    columns: 3,
    align: left,
    [*Milestone*], [*Planned*], [*Outcome*],
    [Unit tests + KATs], [Pre-term + Wks 1–2], [Completed on time; exceeded scope],
    [FO transformation], [Wks 3–5], [Completed on time],
    [KEM construction + testing], [Wks 3–6], [Merged into Wks 3–5; delivered early],
    [IND-CPA security analysis], [Wks 9–10], [Started Wk 5; delivered ahead of schedule],
    [Performance benchmarking], [Wks 7–8], [Completed exactly on time],
    [Documentation], [Wks 9–10], [Completed Wk 8; slightly ahead],
    [Final submission], [Wk 11 buffer], [Expanded to Wks 9–14],
  ),
  caption: [Term 2 milestone delivery summary],
)










