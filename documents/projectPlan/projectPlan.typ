#set page(
  paper: "a4",
  margin: (left: 2.5cm, right: 2.5cm, top: 2.5cm, bottom: 2.5cm),
  numbering: "1",
)

#set text(
  size: 11pt,
  lang: "en"
)

#set heading(numbering: "1.")

#set par(
  justify: true,
  leading: 0.65em,
)


#let title-style = text.with(size: 18pt, weight: "bold")
#let subtitle-style = text.with(size: 14pt, weight: "bold")
#let section-style = text.with(size: 13pt, weight: "bold")
#let emphasis-style = text.with(weight: "bold")


#align(center)[
  #v(3cm)

  #title-style[
    Implementing Lattice-based Cryptography
  ]

  #v(1.5cm)

  #subtitle-style[
    Project Plan
  ]

  #v(2.5cm)

  #text(size: 12pt)[
    Samuel Mathews \
    IY3821 - Individual Project in Information Security \
    Supervised By: Rachel Player
  ]

  #v(1cm)

  #text(size: 11pt)[
    Department of Computer Science \
    Royal Holloway, Univsersity Of London
  ]



  #line(length: 60%, stroke: 1pt)
]

#pagebreak()


#show heading.where(level: 1): it => [
  #set text(size: 16pt, weight: "bold")
  #block(
    width: 100%,
    stroke: (bottom: 2pt),
    inset: (bottom: 8pt),
    [#it]
  )
]

#show heading.where(level: 2): it => [
  #set text(size: 14pt, weight: "bold")
  #block(
    inset: (top: 12pt, bottom: 6pt),
    [#it]
  )
]

= Abstract

#v(0.5cm)
This project investigates the implementation of lattice-based cryptographic schemes, which represent genuine options for post-quantum cryptography.
As quantum computing advances threaten traditional cryptosystems based on integer factorisation and discrete logarithm problems, lattice-based schemes offer security guarantees rooted in computationally hard lattice problems that remain resistant to quantum attacks [3].
The project focuses on implementing public key encryption (PKE) schemes and key encapsulation mechanisms (KEMs) based on the Learning with Errors (LWE) problem and its variants [1].
#v(0.5cm)
Lattice-based cryptography derives its security from mathematical problems involving lattices, which are discrete subgroups of Euclidean space defined by integer linear combinations of basis vectors [3].
The fundamental hardness assumptions for these schemes include problems such as the Shortest Vector Problem (SVP) and the Closest Vector Problem (CVP), which require finding the shortest non zero vector in a lattice or the lattice point nearest to a given target point. [3].
The Learning with Errors problem, introduced by Regev, adds noise into linear equations over lattices, creating a challenging computational problem that forms the foundation for building secure cryptographic primitives [1].
Unlike traditional public key cryptosystems such as RSA and elliptic curve cryptography, lattice-based schemes possess no known vulnerabilities to quantum algorithms, making them a legitimate choice for securing communications to combat the likes of quantum computing [3].
#v(0.5cm)
This project will progress through clear phases, starting with a theoretical foundation exploring lattice hardness assumptions and their cryptographic applications.
Initial work will involve implementing Regev's seminal LWE-based PKE scheme [1] using Python and Sage mathematical software [2] to establish proof of concept functionality.
The core deliverable is an implementation in C++ or another suitable langauge of the Lindner-Peikert IND-CPA secure PKE scheme, utilising either standard LWE, Ring-LWE, or Module-LWE as the underlying hardness assumption.
This implementation will serve as the beginning  for building an IND-CCA secure KEM through appropriate transformations.
The accompanying technical reports will provide comprehensive analysis of LWE variants [1], justification for the chosen hardness assumption, and detailed explanations of security notions including indistinguishability under chosen-plaintext and chosen ciphertext attacks.
Through this implementation focused approach, the project aims to connect theoretical cryptographic constructions with practical software engineering considerations, contributing working implementations suitable for educational purposes and further research in post quantum cryptographic systems.
#v(0.5cm)
This project will aim to evaluate the viability of lattice-based schemes by implementing and comparing different LWE variants, addressing the current lack of accessible implementations in post quantum cryptography[3].
Through development progressing from Regev's foundational PKE scheme[1] to a C++ or another suitable langauge implementation, the project will analyse the trade offs between standard LWE, Ring-LWE, and Module-LWE in terms of security guarantees, computational efficiency, and implementation complexity[1],[3].
This work will provide performance benchmarks, identify key implementation challenges, and deliver documented code suitable for both educational purposes and as a foundation for further research in post quantum cryptographic systems[2].



#pagebreak()

= Timeline



== Term 1

#emphasis-style[Week 1:]
- Project initialisation and review setup. Establish development environment (Python, Sage, C++, Golang). Begin to  review lattice-based cryptography fundamentals and resources.
- Create Project plan

#emphasis-style[Week 2:]
- Start to look into into lattice theory and hardness assumptions. Study Shortest Vector Problem (SVP), Closest Vector Problem (CVP), and their cryptographic implications. Begin drafting report on hard problems on lattices.
- Finish and submit Project plan
#emphasis-style[Week 3-4:]
- Complete study of LWE and its variants (Ring-LWE, Module-LWE).
- Finalise and submit first report describing hard lattice problems.
- Begin studying Regev's LWE-based PKE scheme in detail.
- Draft report motivating the use of lattice-based cryptography in post-quantum settings.

#emphasis-style[Week 5-6:]
- Complete and submit report on motivations for lattice-based cryptography.
- Begin proof of concept implementation of Regev's PKE scheme using Python and Sage.
- Implement core lattice operations (basis generation, sampling, noise addition).
- Develop key generation, encryption, and decryption functions.

#emphasis-style[Week 7:]
- Complete Regev PKE proof-of-concept implementation. Conduct thorough testing with various parameter sets. Document implementation choices and challenges encountered.

#emphasis-style[Week 8-9:]
- Analyse performance characteristics of Regev implementation.
- Make decision on which variant of LWE to use for implementation and which language to use.
- Draft initial sections of LWE variants comparison report.
- Design  implementation of Lindner-Peikert PKE.

#emphasis-style[Week 10-11:]
 - Begin implementation of core components. Implement secure random number generation and sampling algorithms.
 - Complete term with working foundation for main implementation.
- Allow time to go back and verify what I have done this term- buffer time.

#pagebreak()

= Risks and Mitigations

#let risk-table(likelihood, impact) = {
  let risk-level = likelihood * impact
  let severity = if risk-level <= 4 {
    ("Low", rgb("#4ade80"))
  } else if risk-level <= 8 {
    ("Medium", rgb("#fbbf24"))
  } else {
    ("High", rgb("#f87171"))
  }

  table(
    columns: (1fr, 1fr, 1fr, 1fr),
    inset: 8pt,
    stroke: 0.5pt + luma(200),
    fill: (x, y) => if y == 0 { luma(245) },
    align: center,
    [*Likelihood*], [*Impact*], [*Risk Level*], [*Severity*],
    [#likelihood], [#impact], [#risk-level],
    text(fill: severity.at(1), weight: "bold")[#severity.at(0)]
  )
}

== Poor Estimation of Tasks

Realistic time management is crucial if a project is to succeed within a given timeframe, otherwise tasks can overrun and the overall progress can be upheld. With respect to my project, I will ensure that I divide all tasks into appropriate sub tasks and research these tasks to better understand how long they can be expected to take. I have allocated buffer time at the end of Term 1 (Weeks 10-11) specifically for finalisation and addressing any delays.

#risk-table(2, 4)

== Uneven Balance Between Reports and Implementation

The implementation is just as important as the reports and one can hinder the other. Becoming caught up on the implementation could mean that the reports lag behind and vice versa. To mitigate this risk, I will distribute report writing throughout the project timeline rather than concentrating it at the end. Early reports (hard problems on lattices, motivations for lattice-based cryptography) are scheduled for completion in Term 1 Weeks 3-6, before the bulk of implementation work begins. I will allow buffer weeks at the end of each term to wrap up aspects of the reports whilst maintaining steady progress on implementation.

#risk-table(2, 3)

== Implementation Complexity and Mathematical Foundation

With cryptographic implementations, it is possible to produce code that appears functional but contains subtle errors or security flaws due to insufficient understanding of the mathematical principles. This wastes time and risks producing implementations which do not achieve the required security guarantees. In this project, I will combat this by dedicating Term 1 time to theoretical foundations before implementation begins, producing written reports to demonstrate understanding, and implementing tests from published papers to verify correctness against known results. I will also maintain regular contact with my supervisor to identify conceptual or implementation difficulties early.

#risk-table(3, 4)


#v(3.5cm)
== Technology and Library Limitations

As the project requires proficiency in C++, Sage, golang and various mathematical libraries, unfamiliarity with these tools could slow development significantly. In order to ensure that this does not slow me down or hinder the project in producing usable implementations, I will begin with Python/Sage implementation where rapid prototyping is easier before moving to C++. Should performance issues with chosen tools emerge, I will consult my superviser on what to do.

#risk-table(2, 4)

== Scope Creep

Experimenting with cryptographic implementations can lead to pursuing additional features beyond core requirements, such as implementing multiple LWE variants or additional security notions. It is possible for development to become unfocused without realising it and then trying to add features before completing fundamental deliverables. This wastes valuable time and risks producing incomplete work that does not meet the primary objectives. In this project, I will maintain strict adherence to my timeline with clearly defined completion criteria for each phase. I have clearly prioritised deliverables: IND-CPA PKE is essential, IND-CCA KEM is secondary, and additional features are optional. I will discuss any proposed scope changes with my supervisor before implementation and use version control with clear milestones to track progress against requirements.

#risk-table(1, 3)

== Testing and Verification Inadequacy

It can be the case that certain functions or implementations are not tested thoroughly from the beginning, especially with cryptographic code where subtle errors may not be immediately apparent. If my project contains poorly tested code, I risk ending up with implementations that fail edge cases or contain security vulnerabilities. To ensure this is very unlikely to happen, I will implement unit tests with development rather than afterward. I will create comprehensive tests, including known answer tests, randomized testing, and parameter boundary testing. I have allocated specific weeks for thorough testing and will perform cross validation between my Python/Sage, C++, Golang implementations to verify correctness.

#risk-table(2, 3)




#pagebreak()

= Expected Outcomes

#grid(
  columns: (50%, 50%),
  gutter: 1cm,

  [
    == Term 1 Deliverables

    #list(
      [Report on hard problems on lattices (SVP, CVP) - Weeks 3-4],
      [Report on motivations for lattice-based cryptography in post-quantum settings - Weeks 5-6],
      [Python/Sage proof-of-concept implementation of Regev's PKE scheme - Weeks 5-7],
      [Report comparing LWE variants (Standard LWE, Ring-LWE, Module-LWE) with justified selection for implementation - Weeks 8-9],
      [Foundation of implementation with core components (random number generation, sampling algorithms) - Weeks 8-11],
      [Performance analysis and testing documentation for Regev implementation - Week 7]
    )
  ],

  [
    == Term 2 Deliverables

    #list(
      [Complete implementation of Lindner-Peikert IND-CPA secure PKE scheme],
      [IND-CCA secure KEM built upon the PKE implementation],
      [Report on security notions (IND-CPA, IND-CCA) with detailed explanations],
      [Documented, tested codebase with comprehensive unit tests and known answer tests],
      [Usage examples and performance benchmarks comparing implementation variants],
      [Comparative analysis of implementation trade-offs in terms of security, efficiency, and complexity]
    )
  ]
)



#pagebreak()

= Acronyms

#grid(
  columns: (20%, 80%),
  gutter: 8pt,

  [#emphasis-style[\[PKE\]]:], [Public Key Encryption],
  [#emphasis-style[\[KEM\]]:], [Key Encapsulation Mechanism],
  [#emphasis-style[\[LWE\]]:], [Learning with Errors],
  [#emphasis-style[\[SVP\]]:], [Shortest Vector Problem],
  [#emphasis-style[\[CVP\]]:], [Closest Vector Problem],
  [#emphasis-style[\[IND-CPA\]]:], [Indistinguishably under Chosen-Plaintext Attack],
  [#emphasis-style[\[IND-CCA\]]:], [Indistinguishability under Chosen-Ciphertext Attack],
  [#emphasis-style[\[RSA\]]:], [Rivest-Shamir-Adleman(Cryptosystem)],

)

= Glossary

#grid(
  columns: (25%, 75%),
  gutter: 8pt,

  [#emphasis-style[\[Lattice\]]:], [A discrete subgroup of Euclidean space defined by integer linear combinations of basis vectors, forming a regular grid structure in n-dimensional space],
  [#emphasis-style[\[Post-quantum Cryptography\]]:], [Cryptographic algorithms designed to remain secure against attacks by quantum computers],
  [#emphasis-style[\[Hardness Assumption\]]:], [A computational problem believed to be difficult to solve, which the security of a cryptographic scheme is based],
  [#emphasis-style[\[Ring-LWE\]]:], [Ring Learning with Errors, a variant of LWE that uses polynomial rings to achieve improved efficiency ],
  [#emphasis-style[\[Module-LWE\]]:], [Module Learning with Errors, a generalisation of Ring-LWE that provides a middle ground between standard LWE and Ring-LWE ],
  [#emphasis-style[\[Ciphertext\]]:], [The encrypted form of a plaintext message],
  [#emphasis-style[\[Plaintext\]]:], [The original, unencrypted message or data before encryption is applied],
  [#emphasis-style[\[Cryptographic Primitive\]]:], [A basic cryptographic algorithm used to construct more complex cryptographic protocols and systems],
  [#emphasis-style[\[Parameter Set\]]:], [A collection of numerical values and configuration choices that define the security level and performance characteristics of a cryptographic scheme],
  [#emphasis-style[\[Quantum algorithm\]]:], [An algorithm designed to run on quantum computers, used to solve certain problems greatly faster than classical algorithms],
  [#emphasis-style[\[Noise addition\]]:], [The process of adding small random errors to mathematical operations, which forms the basis of security in LWE-based cryptographic schemes],
  [#emphasis-style[\[Test Vectors\]]:], [Known input-output pairs used to verify the correctness of a cryptographic implementation against published specifications],

)

#pagebreak()

= References

#set par(hanging-indent: 1em)

[1] O. Regev, "On lattices, learning with errors, random linear codes, and cryptography," in Proceedings of the 37th Annual ACM Symposium on Theory of Computing (STOC '05),May 2005, pp. 84-93. [Online]. Available: https://dl.acm.org/doi/pdf/10.1145/1060590.1060603

[2] W. Stein et al., "Sage Mathematics Software (Version 9.0)," The Sage Development Team, 2020. [Online]. Available: https://www.maths.ox.ac.uk/system/files/attachments/sage-introduction.pdf

[3] Red Hat, "Post-quantum cryptography: Lattice-based cryptography," Red Hat Blog, 2023. [Online]. Available: https://www.redhat.com/en/blog/post-quantum-cryptography-lattice-based-cryptography