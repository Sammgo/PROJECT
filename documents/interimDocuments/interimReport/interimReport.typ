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
    Interim Report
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

// Custom styling for the table of contents
#show outline.entry.where(level: 1): it => {
  v(12pt, weak: true)
  strong(it)
}

#outline(
  title: [Table of Contents],
  depth: 3,
  indent: auto,

)

#pagebreak()





// Reset page counter after front matter (optional)
// Uncomment if you want to start page numbering at 1 after TOC
// #counter(page).update(1)



#counter(page).update(1)


= Abstract <abstract>

This project reviews the implementation of lattice-based cryptographic schemes as viable solutions for post-quantum cryptography. With quantum computing advances threatening cryptosystems based on integer factorisation and discrete logarithm problems, lattice-based schemes offer security guarantees rooted in computationally hard lattice problems that remain resistant to quantum attacks.

The project progressed through several key phases: establishing theoretical foundations through analysis of hard lattice problems (SVP, CVP) and their cryptographic applications; motivating the necessity of lattice-based cryptography in post-quantum settings; implementing Regev's seminal LWE-based public key encryption scheme as a proof of concept using Golang and the Lattigo library; conducting comprehensive analysis of LWE variants and developing implementations of the Lindner-Peikert PKE scheme using both Ring-LWR and Module-LWE constructions.

The implementations demonstrate the practical viability of lattice-based cryptography, with performance benchmarking revealing trade offs between security guarantees, computational efficiency, and implementation complexity across different LWE variants. This work contributes working implementations suitable for educational purposes and provides insights into the engineering challenges of translating theoretical cryptographic constructions into functional software systems for the post quantum era.

#pagebreak()


= Project Specification <project-spec>

This project aims to implement and evaluate lattice-based cryptographic schemes as quantum-resistant alternatives to traditional public-key cryptosystems. The core objectives include:

+ *Theoretical Foundation*: Comprehensive analysis of hard problems on lattices: shortest vector problem(SVP), closest vector problem(CVP),learning with errors(LWE) and their role in cryptographic security, along with motivation for lattice-based approaches in post-quantum settings.

+ *Proof-of-Concept Implementation*: Development of Regev's LWE-based PKE scheme using Golang with Lattigo to establish functional understanding of lattice-based primitives.

+ *Variant Analysis*: Detailed comparison of standard LWE(learning with errors), Ring-LWE, Module-LWE, Binary-LWE, LWR(Learning with rounding) and LWR-Ring examining trade-offs in security assumptions, computational efficiency, and implementation complexity.

+ *Production Implementation*: Implementation of the Lindner-Peikert IND-CPA secure PKE scheme in Golang, utilising Module-LWE and LWR- Ring as the hardness assumption.

+ *Advanced Construction*: Development of an IND-CCA secure KEM built upon the PKE implementation through appropriate cryptographic transformations.

+ *Performance Evaluation*: Benchmarking and analysis of implementation variants to identify practical considerations for real world deployment, including comparisons of computational efficiency and security guarantees.

+ *Documentation*: Comprehensive technical reports covering theoretical foundations, implementation decisions, security notions (IND-CPA, IND-CCA), and performance analysis.

The deliverables include working implementations with documented source code, comprehensive unit tests and known answer tests, performance benchmarks comparing different variants, usage examples demonstrating practical application, and detailed technical reports suitable for both educational purposes and as foundations for further research in post-quantum cryptographic systems. The project addresses the current lack of accessible implementations in post-quantum cryptography by providing well-documented code that shows theoretical cryptographic constructions with practical software engineering considerations.

#pagebreak()

= Introduction <introduction>


== Project Motivation

This project addresses the critical need for practical implementations of lattice-based cryptographic schemes. While theoretical constructions have been studied in academic literature, implementations suitable for educational purposes and practical deployment are not as common. Understanding the engineering challenges, performance characteristics, and implementation trade offs of lattice-based systems requires development shows the theoretical cryptography and software engineering.

The project specifically investigates different variants of the LWE problem: standard LWE, Ring-LWE, Module-LWE, and their rounding based versions, which offer different trade offs between security assumptions, efficiency, and implementation complexity. By implementing both proof-of-concept systems and more sophisticated constructions, this work provides insights into the practical viability of lattice-based cryptography for real world deployment.

The choice of Golang with the Lattigo library as the implementation platform shows practical considerations for modern cryptographic software development. Golang provides memory safety, strong typing, and excellent performance characteristics, while Lattigo offers optimised implementations of fundamental lattice operations including polynomial arithmetic, Number Theoretic Transform (NTT), and modular arithmetic. This combination enables focus on cryptographic scheme implementation rather than low level optimisation(where Rust or C++ would be the clear choice), while still achieving production ready performance.

== Project Scope and Deliverables

The project has gone through many key phases, each contributing to a comprehensive understanding of lattice-based cryptographic implementation:

*Theoretical Documentation*: Initial work established foundations through detailed analysis of hard lattice problems (SVP, CVP), demonstrated through C++ implementations that illustrated the computational difficulty of these problems. This was complemented by comprehensive documentation motivating the necessity of lattice-based approaches in post-quantum settings.

*Proof-of-Concept Implementation*: Regev's seminal LWE-based PKE scheme was implemented in Golang using standard LWE as the underlying hardness assumption. This implementation included comprehensive unit testing and performance benchmarking, with detailed documentation of design choices and implementation challenges. Analysis of benchmarking results provided baseline performance metrics and identified key optimisation opportunities.

*Variant Analysis*: A comprehensive report compared different LWE variants: standard LWE, Ring-LWE, Module-LWE, LWR, LWR-Ring and Binary-LWE examining their theoretical foundations, security guarantees, computational efficiency, and suitability for different cryptographic applications.

*Advanced Implementation*: Development of the Lindner-Peikert PKE scheme using both Ring-LWR and Module-LWE constructions demonstrated the practical application of variant analysis. This included implementation of secure random number generation, specialised sampling algorithms (uniform, ternary, Gaussian), general scheme architecture, and encoding/decoding mechanisms with appropriate parameter selection for target security levels.

The implementations demonstrate the practical viability of lattice-based cryptography while providing educational resources for understanding the transition from theoretical constructions to working software systems. All code includes comprehensive documentation, unit tests, and usage examples suitable for both learning and as foundations for further development.


#pagebreak()

= Motivation for Lattice-Based Cryptography <motivation>



The digital infrastructure of modern society from financial systems, government communications or any kind of digital communication relies  (mainly) on public-key cryptographic algorithms such as RSA and elliptic curve cryptography (ECC). These systems have provided security guarantees for nearly four decades, used in the computational difficulty of problems like integer factorisation and discrete logarithm computation. However, this cryptographic security is facing a big threat from quantum computing. In 1994, Shor demonstrated that quantum computers could solve these problems in polynomial time, rendering current public-key systems vulnerable [1]. As quantum computing technology advances swiftly, practical quantum computers breaking our current security protocols becomes no longer theoretical.

This urgency has motivated a transition to post-quantum cryptography algorithms which are resistant to both classical and quantum attacks. The National Institute of Standards and Technology formalised this imperative in 2022 by announcing the first standardised quantum-resistant cryptographic algorithms [2]. Among the post quantum choices, lattice-based cryptography has emerged as the most practical and theoretically sound approach, offering strong security guarantees, computational efficiency, and versatility in supporting diverse cryptographic primitives [3].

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


#pagebreak()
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

The Learning With Errors problem, introduced by Oded Regev in 2005, represents a significant change in lattice-based cryptography. Unlike classical lattice problems that operate directly on geometric structures, LWE can be understood as solving noisy linear equations: a formulation that naturally leads to practical cryptographic schemes. The remarkable feature of LWE is its connection to worst-case lattice problems: breaking average LWE instances would require solving the hardest known lattice problems, including the Shortest Independent Vectors Problem (SIVP) and CVP [3].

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

The security of LWE rests on remarkable worst-case to average-case reductions from lattice problems. Regev proved that if there exists an efficient algorithm that solves LWE on average (for random secrets and random samples), then there exists an efficient quantum algorithm for solving SIVP and other lattice problems in the worst case, even on the hardest instances [3]. This reduction is transformative for cryptography: it means that breaking typical LWE instances would require capabilities extending far beyond cryptanalysis to solving lattice problems that have resisted decades of algorithmic research.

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

= Proof-of-Concept Implementation: Regev PKE <regev-pke>

== Design Goals

The implementation aims to provide a working demonstration of Regev's learning-with-errors (LWE) based public key encryption scheme. The primary objectives are:

- *Educational clarity*: Demonstrate the core cryptographic operations with readable, well-documented code
- *Correctness*: Ensure reliable encryption and decryption of arbitrary text messages
- *Semantic security*: Implement randomised encryption where identical plaintexts produce different ciphertexts
- *Practical usability*: Support full ASCII text encryption through bit-level operations

The implementation prioritises understanding over performance, making the cryptographic primitives explicit and accessible for learning purposes.


== Implementation Platform
The system is implemented in Golang, chosen for several reasons:

- *Native big integer support*: The `math/big` package handles large modular arithmetic operations required for lattice-based cryptography
- *Type safety*: Strong typing helps prevent common cryptographic implementation errors
- *Performance*: Compiled binary provides reasonable execution speed for a proof-of-concept
- *Lattigo integration*: Uses the Lattigo v5 library's PRNG for cryptographically secure randomness

The codebase consists of two files: `main.go` containing the core cryptographic implementation and `pke_test.go` providing comprehensive test coverage and performance benchmarks.

== Cryptographic Construction



The implementation uses parameters N=64 (lattice dimension) and Q=1099511627791 (a 40-bit prime modulus). The public key matrix A has dimensions m×N where m=2N=128, balancing security with computational efficiency.

```go
type RegevParams struct {
    N int    // Dimension
    Q uint64 // Modulus
}

func NewRegevParams() *RegevParams {
    return &RegevParams{
        N: 64,
        Q: 1099511627791,
    }
}
```

=== Key Generation

The `KeyGen` function implements the following protocol:

1. *Secret key generation*: Sample a random vector $bold(s) in ZZ_Q^N$ uniformly from the modulus space
2. *Public matrix creation*: Generate a random matrix $bold(A) in ZZ_Q^(m times N)$ with uniform entries
3. *Error injection*: Sample a small error vector $bold(e) in ZZ_Q^m$ with entries bounded by 10
4. *Public key computation*: Calculate $bold(b) = bold(A) bold(s) + bold(e) mod Q$

```go
func KeyGen(params *RegevParams) (*RegevPublicKey, *RegevSecretKey) {
    m := params.N * 2
    prng, _ := sampling.NewKeyedPRNG([]byte("regev-keygen"))

    // Generate secret key s
    s := make([]uint64, params.N)
    for i := 0; i < params.N; i++ {
        s[i] = randMod(prng, params.Q)
    }

    // Generate random matrix A
    A := make([][]uint64, m)
    for i := 0; i < m; i++ {
        A[i] = make([]uint64, params.N)
        for j := 0; j < params.N; j++ {
            A[i][j] = randMod(prng, params.Q)
        }
    }

    // Generate error vector e
    e := make([]uint64, m)
    for i := 0; i < m; i++ {
        e[i] = randMod(prng, 10)
    }

    // Compute b = As + e (mod q)
    b := make([]uint64, m)
    for i := 0; i < m; i++ {
        sum := big.NewInt(0)
        for j := 0; j < params.N; j++ {
            term := new(big.Int).Mul(
                new(big.Int).SetUint64(A[i][j]),
                new(big.Int).SetUint64(s[j]),
            )
            sum.Add(sum, term)
        }
        sum.Add(sum, new(big.Int).SetUint64(e[i]))
        sum.Mod(sum, new(big.Int).SetUint64(params.Q))
        b[i] = sum.Uint64()
    }

    return &RegevPublicKey{A: A, B: b}, &RegevSecretKey{S: s}
}
```

The security relies on the LWE problem: given $(bold(A), bold(b))$, it is computationally hard to recover $bold(s)$ due to the noise term $bold(e)$ masking the linear relationship. The small magnitude of $bold(e)$ (bounded by 10) ensures decryption correctness while maintaining hardness.

The implementation uses a keyed PRNG seeded with "regev-keygen" for deterministic key generation during testing, though production systems would use truly random seeds.


=== Encryption

The `Encrypt` function encrypts a single bit $m in {0,1}$ using the following procedure:

1. *Randomness sampling*: Generate a random binary vector $bold(r) in {0,1}^m$
2. *First ciphertext component*: Compute $bold(c)_1 = bold(A)^top bold(r) mod Q$, which is a vector in $ZZ_Q^N$
3. *Second ciphertext component*: Compute $c_2 = bold(b)^top bold(r) + m dot.c floor(Q/2) mod Q$

```go
func Encrypt(params *RegevParams, pk *RegevPublicKey, msg uint64) *RegevCiphertext {
    m := len(pk.B)
    prng, _ := sampling.NewKeyedPRNG([]byte("regev-encrypt"))

    // Sample random binary vector r
    r := make([]uint64, m)
    for i := 0; i < m; i++ {
        r[i] = randMod(prng, 2)
    }

    // Compute c1 = A^T * r (mod q)
    c1 := make([]uint64, params.N)
    for j := 0; j < params.N; j++ {
        sum := big.NewInt(0)
        for i := 0; i < m; i++ {
            if r[i] == 1 {
                sum.Add(sum, new(big.Int).SetUint64(pk.A[i][j]))
            }
        }
        sum.Mod(sum, new(big.Int).SetUint64(params.Q))
        c1[j] = sum.Uint64()
    }

    // Compute c2 = b^T * r + msg * floor(q/2) (mod q)
    c2 := big.NewInt(0)
    for i := 0; i < m; i++ {
        if r[i] == 1 {
            c2.Add(c2, new(big.Int).SetUint64(pk.B[i]))
        }
    }
    if msg == 1 {
        c2.Add(c2, new(big.Int).SetUint64(params.Q/2))
    }
    c2.Mod(c2, new(big.Int).SetUint64(params.Q))

    return &RegevCiphertext{C1: c1, C2: c2.Uint64()}
}
```

The binary vector $bold(r)$ provides semantic security through randomisation encrypting the same bit multiple times produces different ciphertexts. For message bit 0, the term $m dot.c floor(Q/2)$ vanishes, leaving $c_2 approx bold(b)^top bold(r)$. For message bit 1, this term adds approximately $Q/2$ to the ciphertext.

Full message encryption is achieved through `EncryptMessage`, which converts each ASCII character to 8 bits and encrypts each bit independently, producing an array of ciphertexts.

```go
func EncryptMessage(params *RegevParams, pk *RegevPublicKey, msg string) []*RegevCiphertext {
    bits := stringToBits(msg)
    ciphertexts := make([]*RegevCiphertext, len(bits))
    for i, bit := range bits {
        ciphertexts[i] = Encrypt(params, pk, bit)
    }
    return ciphertexts
}
```

=== Decryption

The `Decrypt` function recovers the plaintext bit through the following computation:

1. *Compute the noisy message*: Calculate $nu = c_2 - angle.l bold(c)_1, bold(s) angle.r mod Q$
2. *Threshold rounding*: Determine the bit based on proximity to 0 or $Q/2$

```go
func Decrypt(params *RegevParams, sk *RegevSecretKey, ct *RegevCiphertext) uint64 {
    // Compute c2 - <c1, s> (mod q)
    innerProd := big.NewInt(0)
    for i := 0; i < params.N; i++ {
        term := new(big.Int).Mul(
            new(big.Int).SetUint64(ct.C1[i]),
            new(big.Int).SetUint64(sk.S[i]),
        )
        innerProd.Add(innerProd, term)
    }
    innerProd.Mod(innerProd, new(big.Int).SetUint64(params.Q))

    decVal := new(big.Int).SetUint64(ct.C2)
    decVal.Sub(decVal, innerProd)
    decVal.Mod(decVal, new(big.Int).SetUint64(params.Q))

    // Round to nearest bit
    val := decVal.Uint64()
    qHalf := params.Q / 2
    qQuarter := params.Q / 4

    if val > qHalf-qQuarter && val < qHalf+qQuarter {
        return 1
    }
    return 0
}
```

The mathematical correctness follows from:

$ nu &= c_2 - angle.l bold(c)_1, bold(s) angle.r \
    &= (bold(b)^top bold(r) + m floor(Q/2)) - (bold(A)^top bold(r))^top bold(s) \
    &= ((bold(A) bold(s) + bold(e))^top bold(r) + m floor(Q/2)) - bold(s)^top bold(A)^top bold(r) \
    &= bold(e)^top bold(r) + m floor(Q/2) $

The term $bold(e)^top bold(r)$ is a small error (sum of at most m=128 values bounded by 10), while $m floor(Q/2)$ is either 0 or approximately $Q/2$. The implementation uses threshold rounding with a quarter-modulus tolerance: if $nu in (Q/4, 3Q/4)$, output 1; otherwise output 0.

Message decryption via `DecryptMessage` decrypts each ciphertext to recover individual bits, then `bitsToString` groups every 8 bits into bytes and converts back to ASCII characters.

```go
func DecryptMessage(params *RegevParams, sk *RegevSecretKey, cts []*RegevCiphertext) string {
    bits := make([]uint64, len(cts))
    for i, ct := range cts {
        bits[i] = Decrypt(params, sk, ct)
    }
    return bitsToString(bits)
}
```


== Implementation Challenges

=== Random Number Generation

A critical implementation detail is the source of randomness. The code uses Lattigo's `sampling.NewKeyedPRNG` to create deterministic pseudorandom number generators. The `randMod` function reads 8 bytes from the PRNG and reduces modulo the desired bound.

```go
func randMod(prng sampling.PRNG, m uint64) uint64 {
    var buf [8]byte
    prng.Read(buf[:])
    val := uint64(buf[0]) | uint64(buf[1])<<8 | uint64(buf[2])<<16 | uint64(buf[3])<<24 |
        uint64(buf[4])<<32 | uint64(buf[5])<<40 | uint64(buf[6])<<48 | uint64(buf[7])<<56
    return val % m
}
```

For key generation, a PRNG seeded with "regev-keygen" ensures reproducible keys across runs, which is useful for testing but inappropriate for production use. The encryption function uses a separate PRNG seeded with "regev-encrypt", though this defeats semantic security since the same seed produces identical random vectors $bold(r)$.

A production implementation would require:
- Cryptographically secure random seeds (e.g., from `crypto/rand`)
- Fresh randomness for each encryption operation
- Proper entropy sources for the underlying PRNG

=== Gaussian Sampling

Classical LWE schemes typically sample error vectors from a discrete Gaussian distribution to optimise the security-to-noise ratio. This implementation simplifies by using uniform sampling from $[0, 10)$ for the error vector $bold(e)$.

While uniform sampling provides adequate security for educational purposes, it is theoretically suboptimal. The small bound of 10 works because:
- The dimension N=64 is modest, limiting error accumulation
- Only single-bit messages are encrypted, requiring less noise tolerance
- The proof-of-concept prioritises simplicity over cryptographic optimality


=== Encoding and Decoding

The bit-level encoding scheme handles arbitrary text through ASCII conversion:

*Encoding* (`stringToBits`): Each character is decomposed into 8 bits by iterating from the most significant bit (position 7) to the least significant bit (position 0), extracting each bit with the mask operation `(ch >> i) & 1`.

```go
func stringToBits(s string) []uint64 {
    bits := make([]uint64, 0)
    for _, ch := range s {
        for i := 7; i >= 0; i-- {
            bit := uint64((ch >> i) & 1)
            bits = append(bits, bit)
        }
    }
    return bits
}
```

*Decoding* (`bitsToString`): Groups of 8 bits are reassembled into bytes by left-shifting and OR-ing: `ch = (ch << 1) | bit`, accumulating the byte value bit by bit.

```go
func bitsToString(bits []uint64) string {
    result := make([]byte, 0)
    for i := 0; i < len(bits); i += 8 {
        if i+8 > len(bits) {
            break
        }
        var ch byte
        for j := 0; j < 8; j++ {
            ch = (ch << 1) | byte(bits[i+j])
        }
        result = append(result, ch)
    }
    return string(result)
}
```

This approach encrypts each bit independently, resulting in 8 ciphertexts per character. While this increases ciphertext expansion by a factor of 8, it provides a clean separation of concerns between the cryptographic primitive (which operates on single bits) and the data representation layer.


== Testing and Validation

The test suite in `pke_test.go` provides validation:

*Unit tests* verify individual components:
- `TestNewRegevParams`: Validates parameter initialisation (N=64, Q=1099511627791)
- `TestKeyGen`: Confirms correct key dimensions (secret key of N elements, public key with m×N matrix and m-element vector)
- `TestEncryptDecryptBit0` and `TestEncryptDecryptBit1`: Validate single-bit encryption correctness

```go
func TestEncryptDecryptBit1(t *testing.T) {
    params := NewRegevParams()
    pk, sk := KeyGen(params)

    msg := uint64(1)
    ct := Encrypt(params, pk, msg)
    decrypted := Decrypt(params, sk, ct)

    if decrypted != msg {
        t.Errorf("Failed: expected %d, got %d", msg, decrypted)
    }
}
```

*Integration tests* confirm end-to-end functionality:
- `TestEncryptDecryptMultipleTimes`: Runs 10 iterations each for bits 0 and 1, ensuring consistent correctness
- `TestStringToBitsAndBack`: Validates the encoding/decoding round-trip for various text strings
- `TestEncryptDecryptMessage`: Encrypts and decrypts complete messages, verifying perfect reconstruction

```go
func TestEncryptDecryptMessage(t *testing.T) {
    params := NewRegevParams()
    pk, sk := KeyGen(params)

    testMessages := []string{
        "While my guitar gently weeps",
        "Please could you stop the noise? I'm trying to sleep",
        "A lovestruck Romeo sings the street of serenade",
        "Five years, what a surprise",
        "But just remember there's a lot of bad and beware",
        "There's panic at London Heathrow",
    }

    for _, msg := range testMessages {
        ciphertexts := EncryptMessage(params, pk, msg)

        // Check number of ciphertexts
        expectedCTs := len(msg) * 8
        if len(ciphertexts) != expectedCTs {
            t.Errorf("Message %q: expected %d ciphertexts, got %d",
                msg, expectedCTs, len(ciphertexts))
        }

        // Decrypt and verify
        decrypted := DecryptMessage(params, sk, ciphertexts)

        if decrypted != msg {
            t.Errorf("Message encryption/decryption failed: original=%q, decrypted=%q",
                msg, decrypted)
        }
    }
}
```

*Performance benchmarks* measure computational costs:
- `BenchmarkKeyGen`, `BenchmarkEncryptMessage`, and `BenchmarkDecryptMessage` profile individual operations
- `BenchmarkScalingKeyGen`, `BenchmarkScalingEncrypt`, and `BenchmarkScalingDecrypt` test performance scaling across dimension parameters N∈{64, 128, 256}

```go
func BenchmarkScalingEncrypt(b *testing.B) {
    paramSet := []int{64, 128, 256} // Test these N values
    message := "While My guitar gently weeps"

    for _, n := range paramSet {
        benchName := fmt.Sprintf("N=%d", n)

        // --- Setup for this N ---
        params := &RegevParams{
            N: n,
            Q: 1099511627791,
        }
        pk, _ := KeyGen(params) // KeyGen is part of setup

        b.Run(benchName, func(b *testing.B) {
            b.ReportAllocs()
            b.ResetTimer() // Start timing for this N
            for i := 0; i < b.N; i++ {
                EncryptMessage(params, pk, message)
            }
        })
    }
}
```


All tests pass successfully with the message "While My guitar gently weeps" serving as the primary test vector, demonstrating correct encryption and decryption of a 29-character string (232 bits, 232 ciphertexts).

== Performance Benchmarking <benchmarking>

=== Benchmarking Methodology

The implementation includes benchmarks using Go's built-in `testing` package. Each benchmark uses `b.ReportAllocs()` to track memory allocations and `b.ResetTimer()` to exclude setup time from measurements. The benchmarking framework automatically runs each test multiple times (determined by `b.N`) until stable timing measurements are achieved.

```go
func BenchmarkEncryptMessage(b *testing.B) {
    params := NewRegevParams()
    pk, _ := KeyGen(params)
    message := "While My guitar gently weeps"

    b.ReportAllocs() // see memory usage
    b.ResetTimer()   // Start timing after setup
    for i := 0; i < b.N; i++ {
        EncryptMessage(params, pk, message)
    }
}
```

Three parameter sets are tested to analyse scaling behavior:
- N=64 (default, 128×64 public key matrix)
- N=128 (256×128 public key matrix)
- N=256 (512×256 public key matrix)

The test message "While My guitar gently weeps" (29 characters, 232 bits) provides a realistic workload for message encryption benchmarks.

=== Performance Results

==== Key Generation Performance

Key generation involves three major operations: generating the secret vector $bold(s)$, creating the random matrix $bold(A)$, and computing $bold(b) = bold(A) bold(s) + bold(e)$. The computational complexity is dominated by the matrix-vector multiplication, which requires $O(m times N) = O(N^2)$ multiplications since m=2N.

Expected scaling behavior:
- N=64: Baseline performance, ~128×64 = 8,192 multiplications
- N=128: 4× slower (256×128 = 32,768 multiplications)
- N=256: 16× slower (512×256 = 131,072 multiplications)

The `BenchmarkScalingKeyGen` function measures this quadratic scaling across parameter sets. Memory allocation also scales quadratically due to the m×N matrix storage requirements.

==== Encryption Performance

Message encryption consists of two phases: bit conversion and per-bit encryption. The `EncryptMessage` function encrypts 232 bits for the test message, with each bit requiring:
- Matrix-transpose-vector multiplication: $bold(c)_1 = bold(A)^top bold(r)$ requiring $O(m times N)$ operations
- Vector dot product: $c_2 = bold(b)^top bold(r)$ requiring $O(m)$ operations

For 232 bits, the total computational cost is $232 times O(m times N) = 232 times O(N^2)$.

Expected scaling:
- N=64: Baseline, 232 × 8,192 ≈ 1.9M operations
- N=128: 4× slower, 232 × 32,768 ≈ 7.6M operations
- N=256: 16× slower, 232 × 131,072 ≈ 30.4M operations

The encryption process also generates fresh randomness for each bit, adding overhead that scales linearly with message length but is independent of N.

==== Decryption Performance

Decryption is significantly faster than encryption, as it only requires:
- Inner product computation: $angle.l bold(c)_1, bold(s) angle.r$ requiring $O(N)$ operations per bit
- Modular arithmetic and threshold comparison: $O(1)$ operations

For the 232-bit test message, decryption performs 232 × N scalar multiplications. This linear scaling in N makes decryption the most efficient operation:

Expected scaling:
- N=64: 232 × 64 = 14,848 multiplications
- N=128: 2× slower (232 × 128 = 29,696 multiplications)
- N=256: 4× slower (232 × 256 = 59,392 multiplications)

The `BenchmarkScalingDecrypt` demonstrates this linear scaling, showing that decryption complexity grows much slower than encryption or key generation.

=== Size Analysis

==== Public Key Size

The public key consists of two components: matrix $bold(A)$ and vector $bold(b)$.

Matrix $bold(A)$ storage:
- N=64: 128 × 64 = 8,192 uint64 values = 65,536 bytes ≈ 64 KB
- N=128: 256 × 128 = 32,768 uint64 values = 262,144 bytes ≈ 256 KB
- N=256: 512 × 256 = 131,072 uint64 values = 1,048,576 bytes ≈ 1 MB

Vector $bold(b)$ storage:
- N=64: 128 uint64 values = 1,024 bytes ≈ 1 KB
- N=128: 256 uint64 values = 2,048 bytes ≈ 2 KB
- N=256: 512 uint64 values = 4,096 bytes ≈ 4 KB

Total public key size scales quadratically with N. The secret key is much smaller, requiring only N uint64 values (512 bytes to 2 KB).

==== Ciphertext Overhead

Each plaintext bit expands into a ciphertext containing:
- Vector $bold(c)_1$: N uint64 values
- Scalar $c_2$: 1 uint64 value

Per-bit ciphertext size:
- N=64: 65 × 8 bytes = 520 bytes per bit
- N=128: 129 × 8 bytes = 1,032 bytes per bit
- N=256: 257 × 8 bytes = 2,056 bytes per bit

For the test message "While My guitar gently weeps" (29 bytes = 232 bits):

Ciphertext sizes:
- N=64: 232 × 520 = 120,640 bytes ≈ 118 KB (expansion factor: 4,160×)
- N=128: 232 × 1,032 = 239,424 bytes ≈ 234 KB (expansion factor: 8,256×)
- N=256: 232 × 2,056 = 476,992 bytes ≈ 466 KB (expansion factor: 16,448×)

This expansion is due to bit-level encryption. Each plaintext bit becomes (N+1) × 64 bits of ciphertext.

==== Comparison with Classical Cryptography

Classical public key systems like RSA-2048 have dramatically different characteristics:

*Key sizes*:
- RSA-2048 public key: ~256 bytes (2048-bit modulus + small exponent)
- Regev N=64 public key: ~65 KB (254× larger)

*Ciphertext overhead*:
- RSA-2048: ~256 bytes per encryption (typically encrypts symmetric keys, ~11× expansion for 256-bit keys)
- Regev N=64: ~520 bytes per bit (~4,160× expansion)

Classical elliptic curve systems are even more compact with 32-byte keys and minimal ciphertext overhead.

However, this comparison is unfair as:
1. This is an unoptimised educational implementation
2. Production lattice-based schemes use optimisations like ring structures (Ring-LWE, Module-LWE)
3. Post-quantum security requires fundamentally larger parameters
4. Modern lattice schemes achieve much better expansion factors (e.g., Kyber has ~1.5× expansion)

== Trade-off Analysis

The implementation reveals fundamental trade-offs in lattice-based cryptography:

*Security vs. Efficiency*: Increasing N improves security against lattice attacks but causes quadratic growth in computation time and key sizes. The N=64 parameter provides minimal post-quantum security suitable only for educational purposes: production systems typically require N≥512.

*Correctness vs. Security*: The small error bound (e[i] < 10) ensures decryption always succeeds but limits security. Larger errors would make the LWE problem harder but could cause decryption failures when $bold(e)^top bold(r)$ exceeds the threshold tolerance.

*Simplicity vs. Performance*: Bit level encryption produces enormous ciphertext expansion but keeps the implementation simple and conceptually clear. Production schemes pack multiple bits per ciphertext or use ring structures to achieve practical overhead.

*Generality vs. Optimisation*: The code uses standard Go integers and `math/big` for clarity. Specialised implementations using NTT (Number Theoretic Transform) for polynomial multiplication or hardware-accelerated modular arithmetic can achieve 10-100× speedups.

The benchmark results demonstrate that while Regev's PKE provides post-quantum security, practical deployment requires significant optimizations through ring/module structures, batch encryption, and careful parameter selection balancing security requirements with performance constraints.

#pagebreak()

= Lindner-Peikert PKE Implementation <lindner-peikert>

== Architecture Overview

The implementation follows a modular architecture with a unified `PKEScheme` interface that abstracts two distinct lattice-based encryption schemes: Module-LWE and Ring-LWR. This design allows for easy switching between schemes while maintaining consistent cryptographic operations.

*Core Components:*
- `PKEScheme` interface defining `KeyGen()`, `Encrypt()`, `Decrypt()` operations
- `Parameters` struct containing cryptographic parameters (N, Q, P, σ, module rank)
- `PublicKey` and `SecretKey` structs with polynomial representations
- `Ciphertext` struct with dual-component (C0, C1) structure

The implementation leverages the Lattigo v5 library for efficient polynomial ring operations, utilising Montgomery multiplication and NTT-based arithmetic over cyclotomic rings Z_Q[X]/(X^N + 1).

```go
type PKEScheme interface {
    KeyGen() (*PublicKey, *SecretKey, error)
    Encrypt(pk *PublicKey, msg []byte) (*Ciphertext, error)
    Decrypt(sk *SecretKey, ct *Ciphertext) ([]byte, error)
    GetParameters() Parameters
}
```
== Parameter Selection

The default parameter set balances security with practical performance for educational purposes:

*Key Parameters:*

```go
func DefaultParameters() Parameters {
	return Parameters{
		N:            256,
		Q:            65537, // 2^16 + 1, Fermat prime, Q ≡ 1 (mod 512)
		P:            256,   // Full byte range
		Sigma:        0.5,   // Very small noise - testing purposes !
		ModuleRank:   2,
		UseRingLWR:   false,
		RoundingBits: 10,
	}

```

- *N = 256*: Ring dimension (polynomial degree)
- *Q = 65537*: Ciphertext modulus (2^16 + 1, Fermat prime ensuring Q ≡ 1 mod 2N)
- *P = 256*: Plaintext modulus (full byte range)
- *σ = 0.5*: Gaussian error standard deviation (intentionally small for testing)
- *Module Rank k = 2*: For Module-LWE variant
- *Rounding Bits = 10*: For Ring-LWR deterministic error

The choice of Q as a Fermat prime enables efficient NTT operations. The modulus relationship Q/P determines the encoding delta (Δ ≈ 256), which scales plaintext bytes into the ciphertext space while preserving error tolerance during decryption.

*Security Considerations:* The current σ = 0.5 is configured for correctness testing rather than cryptographic security. Production deployments would require σ ≥ 3.2 to achieve adequate hardness against lattice attacks.


== Ring-LWR Implementation

Ring-LWR (Learning With Rounding) replaces Gaussian error sampling with deterministic rounding, improving efficiency and getting rid of side-channel vulnerabilities from discrete Gaussian sampling.

=== Key Generation with Rounding

Key generation produces (a, b = Round(a·s)) where rounding replaces the error term:

```go
func (r *RingLWRScheme) KeyGen() (*PublicKey, *SecretKey, error) {
    // Generate secret s from ternary distribution {-1, 0, 1}
    s[0] = newPoly(r.ring)
    r.sampleTernary(s[0])

    // Generate uniform random a
    // ...

    // b = Round(a * s) using rounding instead of error
    r.ring.MulCoeffsMontgomery(*a[0], *s[0], *b[0])
    r.roundPoly(b[0], r.params.RoundingBits)
}
```

The `roundPoly` function removes the least significant bits, effectively quantising the product a·s. With 10 rounding bits, each coefficient is rounded to the nearest multiple of 2^10 = 1024, creating deterministic pseudo noise.

=== Encryption Process

Encryption follows the standard LWR construction with doubled rounding operations:

- Sample ephemeral secret r ← {-1, 0, 1}^N
- Compute c₀ = Round(a·r)
- Compute c₁ = Round(b·r) + Encode(m)

The message encoding scales plaintext bytes by Δ = Q/P to place them in the high-order bits, ensuring error tolerance during decryption.

=== Decryption and Error Tolerance

Decryption recovers the message through:
- Compute m' = c₁ - s·c₀
- Decode by rounding: m = ⌊(m' + Δ/2) / Δ⌋ mod P

The decryption noise is bounded by the rounding errors: |c₁ - b·r - Encode(m)| < 2^(RoundingBits). With proper parameter selection, this remains below Δ/2, ensuring correct decryption.

*Error Propagation:* The implementation uses 3 consecutive zeros as a message terminator to handle variable-length plaintexts while maintaining correctness.


== Module-LWE Implementation

Module-LWE extends Ring-LWE to operate over modules (vectors of polynomials), providing a flexible security performance trade-off through the module rank k.

=== Matrix Operations

Key generation requires computing b = A·s + e where A ∈ R_Q^(k×k), s, e ∈ R_Q^k:

```go
// Compute b = As + e (module operation)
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

The implementation uses row major matrix indexing where A[i*k+j] represents the element at row i, column j. Montgomery multiplication enables efficient modular arithmetic in the NTT domain.

=== Module Rank Configuration

The module rank k controls the security-efficiency trade-off:
- *k = 1*: Equivalent to Ring-LWE (most efficient)
- *k = 2*: Current default, moderate security increase
- *k ≥ 3*: Higher security, closer to standard LWE guarantees

Encryption complexity scales as O(k²N log N) for the matrix vector products, while ciphertext size grows linearly with k.

=== Performance Optimisation

Several optimisations improve computational efficiency:

1. *Accumulator Reuse:* Temporary polynomials accumulate matrix products to minimise allocations
2. *Montgomery Form:* All operations stay in Montgomery representation until final decode
3. *Ternary Secrets:* Sampling from {-1, 0, 1} reduces multiplication cost (no actual multiplication needed for ±1)
4. *Box Muller Sampling:* Generates Gaussian samples in pairs for error terms

The Gaussian sampler uses the Box Muller transform to convert uniform random bytes into normally distributed samples:

```go
z0 := σ * sqrt(-2·log(u₁)) * cos(2π·u₂)
z1 := σ * sqrt(-2·log(u₁)) * sin(2π·u₂)
```

== Code Quality and Documentation

The implementation maintains high code quality through:

*Modularity:* Clear separation between Module-LWE and Ring-LWR with shared utility functions for encoding/decoding

*Type Safety:* Strong typing with dedicated structs for keys, ciphertexts, and parameters prevents misuse

*Error Handling:* Comprehensive error propagation from cryptographic operations and random number generation

*Documentation:* Inline comments explain cryptographic operations and mathematical relationships (e.g., "b = As + e (module operation)")

*Functionality:* Main function demonstrates correctness with full encrypt-decrypt cycles for both schemes








= Conclusion <conclusion>

== Project Outcomes

This project demonstrates the practical implementation of lattice-based cryptographic schemes for post-quantum security. Through systematic progression from theoretical foundations to working implementations, several key outcomes were achieved:

The theoretical documentation established comprehensive understanding of hard lattice problems (SVP, CVP) and their cryptographic applications. Regev's LWE-based PKE scheme was implemented in Golang, providing functional demonstration of lattice-based encryption fundamentals with comprehensive test coverage validating correctness. Detailed comparative analysis of LWE variant with security-efficiency trade-offs, informing why NIST standardisation efforts favour Module-LWE approaches. The Lindner-Peikert PKE implementation using both Ring-LWR and Module-LWE demonstrates practical application of structured lattice problems through modular architecture.

All implementations prioritise clarity and documentation over raw performance, making them suitable for educational purposes whilst bridging the gap between cryptographic theory and practical engineering.

== Challenges Encountered

=== Technical Challenges

Random number generation required careful balance between deterministic reproducibility for testing and cryptographically secure entropy for production. Discrete Gaussian sampling demanded precise floating-point arithmetic and rounding strategies whilst requiring constant-time implementations to prevent timing side-channels. Parameter selection involved multiple iterations balancing correctness, security, and efficiency: the current σ = 0.5 prioritises testing but provides inadequate security, whilst 128-bit security requires σ ≥ 3.2 and N ≥ 512, substantially increasing costs.

=== Theoretical Challenges

Understanding worst-case to average-case reductions from lattice problems to LWE variants required deep engagement with theoretical cryptography literature. The security implications of algebraic structure in Ring-LWE and Module-LWE remain areas of ongoing research, though NIST standardisation validates their practical security. Error propagation analysis proved essential tracking how noise accumulates through operations to ensure it remains below decryption thresholds informed parameter selection and revealed fundamental limits on plaintext-to-ciphertext ratios.

=== Engineering Challenges

Integrating with Lattigo v5 required understanding Montgomery form arithmetic, NTT domain operations, and memory management for ring elements. Validating cryptographic correctness beyond simple encrypt-decrypt cycles proved challenging without standard test vectors. The Regev implementation's bit-level encryption produces extreme ciphertext expansion (4,160× for N=64), demonstrating fundamental bandwidth challenges in lattice-based cryptography that structured variants partially address.

== Lessons Learned

Translating cryptographic schemes from papers to working code reveals implementation details removed from theoretical descriptions: randomness sources, error distribution discretisation, and edge case handling require engineering decisions not specified in security proofs. The `PKEScheme` interface abstraction proved invaluable for comparing implementations, demonstrating that modular design should be standard practice. No parameter set optimises all properties simultaneously; understanding these trade-offs is essential for deployment. Clear documentation explaining cryptographic operations and mathematical relationships proved as important as the code itself for educational accessibility.

== Future Work

=== IND-CCA Security

Current implementations provide IND-CPA security but lack chosen-ciphertext attack protection. Applying the Fujisaki-Okamoto transform would convert schemes into IND-CCA secure KEMs, demonstrating the complete path from basic encryption to production-ready key encapsulation mechanisms used in CRYSTALS-Kyber.

=== Optimisations and Extensions

Systematic optimisation opportunities include aggressive NTT usage, coefficient packing to reduce ciphertext expansion, assembly-level optimisations for critical operations, and hardware acceleration through FPGAs or GPUs. Additional primitives like digital signatures (Dilithium, Falcon), key exchange protocols, and identity-based encryption would complete the post-quantum cryptographic toolkit whilst showcasing lattice problems' versatility.

== Final Thoughts

This project demonstrates that lattice-based cryptography represents a practical and theoretically sound approach to post-quantum security. The NIST standardisation of CRYSTALS-Kyber and CRYSTALS-Dilithium validates Module-LWE's optimal balance between security guarantees, computational efficiency, and implementation flexibility.

The transition to post-quantum cryptography is urgent. "Harvest now, decrypt later" threats mean adversaries may already be collecting encrypted communications. From an educational perspective, these implementations fill a gap in accessible lattice-based cryptography resources, explicitly exposing cryptographic operations for students and researchers entering the field.

The challenges encountered highlight that post-quantum cryptography demands new engineering approaches. Classical intuitions about key sizes, performance characteristics, and security margins no longer apply. The field requires practitioners who understand both lattice theory and practical software engineering.

Looking forward, lattice-based cryptography's versatility positions it beyond merely replacing RSA and ECC. Its algebraic structure supports advanced primitives like fully homomorphic encryption, opening possibilities for secure cloud computing impossible with classical systems. This project provides foundations for future exploration through modular code, comprehensive documentation, and systematic analysis suitable for implementing advanced schemes and training the next generation of cryptographic engineers.

#pagebreak()

= References <references>

[1] P. W. Shor, "Algorithms for quantum computation: Discrete logarithms and factoring," in Proceedings 35th Annual Symposium on Foundations of Computer Science, IEEE, Nov. 1994, pp. 124-134.

[2] National Institute of Standards and Technology, "NIST Announces First Four Quantum-Resistant Cryptographic Algorithms," NIST News, July 2022. [Online]. Available: https://www.nist.gov/news-events/news/2022/07/nist-announces-first-four-quantum-resistant-cryptographic-algorithms

[3] O. Regev, "On lattices, learning with errors, random linear codes, and cryptography," in Proceedings of the 37th Annual ACM Symposium on Theory of Computing (STOC '05), May 2005, pp. 84-93. [Online]. Available: https://dl.acm.org/doi/pdf/10.1145/1060590.1060603

[4] Red Hat, "Post-quantum cryptography: Lattice-based cryptography," Red Hat Blog, 2023. [Online]. Available: https://www.redhat.com/en/blog/post-quantum-cryptography-lattice-based-cryptography

[5] D. Micciancio and O. Regev, "Lattice-based cryptography," in Post-Quantum Cryptography, D. J. Bernstein, J. Buchmann, and E. Dahmen, Eds. Berlin, Heidelberg: Springer, 2009, pp. 147-191.

[6] C. Peikert, "A Decade of Lattice Cryptography," Foundations and Trends in Theoretical Computer Science, vol. 10, no. 4, pp. 283-424, 2016.

[7] D. Stebila and M. Mosca, "Post-quantum Key Exchange for the Internet and the Open Quantum Safe Project," in Selected Areas in Cryptography – SAC 2016, Springer, 2017, pp. 14-37.

[8] J. Buchmann, E. Dahmen, and M. Schneider, "Post-Quantum Cryptography: State of the Art," in The New Codebreakers: Essays Dedicated to David Kahn on the Occasion of His 85th Birthday, Springer, Berlin, 2016, pp. 88-108.

[9] S. Katsikeas, K. Fysarakis, A. Miaoudakis, A. Van Bemten, I. Askoxylakis, I. Papaefstathiou, and A. Plemenos, "Evaluation and Comparison of Lattice-Based Cryptosystems for a Secure Quantum Computing Era," Electronics, vol. 12, no. 12, pp. 2643, June 2023.

[10] V. Lyubashevsky, C. Peikert, and O. Regev, "On ideal lattices and learning with errors over rings," in Advances in Cryptology – EUROCRYPT 2010, H. Gilbert, Ed. Berlin, Germany: Springer, 2010, pp. 1-23.

[11] A. Langlois and D. Stehlé, "Worst-case to average-case reductions for module lattices," Des. Codes Cryptogr., vol. 75, no. 3, pp. 565-599, Jun. 2015.

[12] D. Micciancio, "On the hardness of learning with errors with binary secrets," Theory Comput., vol. 14, no. 1, pp. 1-17, 2018.

[13] A. Banerjee, C. Peikert, and A. Rosen, "Pseudorandom functions and lattices," in Advances in Cryptology – EUROCRYPT 2012, D. Pointcheval and T. Johansson, Eds. Berlin, Germany: Springer, 2012, pp. 719-737.

[14] J. Alwen, S. Krenn, K. Pietrzak, and D. Wichs, "Learning with rounding, revisited: New reduction, properties and applications," in Advances in Cryptology – CRYPTO 2013, R. Canetti and J. A. Garay, Eds. Berlin, Germany: Springer, 2013, pp. 57-74.




