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

#align(center)[
  #text(size: 16pt, weight: "bold")[
    Research on the Fujisaki-Okamoto Transformation
  ]
  
  #v(0.5em)
  
  #text(size: 12pt)[
    Samuel Mathews
  ]
  

  
  #v(1em)
]

= Introduction

The Fujisaki-Okamoto (FO) transformation is a  cryptographic technique that converts weakly secure public-key encryption schemes into strongly secure ones. Originally proposed by Fujisaki and Okamoto in 1999, this transformation has become the primary method for achieving chosen-ciphertext attack (CCA) security in post-quantum cryptographic schemes [1].

The transformation takes a public-key encryption (PKE) scheme with only indistinguishability under chosen-plaintext attack (IND-CPA) security and produces a key encapsulation mechanism (KEM) that achieves indistinguishability under adaptive chosen-ciphertext attack (IND-CCA2) security in the random oracle model [2]. This capability is crucial for post-quantum cryptography, where constructing directly CCA-secure schemes from lattice-based assumptions is much more challenging than achieving CPA security.

= Historical Development

The original FO transformation was introduced in 1999 at CRYPTO by Eiichiro Fujisaki and Tatsuaki Okamoto, who were researchers at NTT laboratories in Japan [3]. In their seminal paper titled "Secure Integration of Asymmetric and Symmetric Encryption Schemes," they described how to combine any one-way (OW-CPA) secure asymmetric encryption scheme with any one-time secure symmetric encryption scheme into a hybrid encryption scheme that achieves IND-CCA security in the random oracle model [1].

An updated and corrected version of their work was published in the Journal of Cryptology in 2013, which fixed several bugs and provided cleaner formal proofs with better security bounds [2]. The 2013 version also removed certain restrictive requirements from the original formulation, such as the need for the symmetric encryption scheme to be deterministic and bijective.

= Core Mechanism

The FO transformation operates through a process called "derandomisation" combined with re-encryption verification. The basic idea is that instead of using fresh random coins for encryption, the transformation derives the randomness from the message itself using a hash function modeled as a random oracle [4].

During decryption, the scheme performs a critical re-encryption step where the decrypted message is re-encrypted to verify whether the correct encryption randomness was used. If the re-encryption matches the original ciphertext, the decryption is accepted; otherwise, it is rejected [5]. This verification mechanism prevents ciphertext malleability attacks, which are the primary concern in achieving CCA security.

= Modern Variant: Hofheinz-Hövelmanns-Kiltz Analysis

In 2017, Hofheinz, Hövelmanns, and Kiltz published "A Modular Analysis of the Fujisaki-Okamoto Transformation," which provided a comprehensive modular framework for understanding and applying FO transformations [4]. This work addressed several limitations of the original analysis, including the need for perfectly correct schemes.

The 2017 analysis is important for lattice-based cryptography because it handles schemes with correctness errors, which are needed for many lattice-based constructions [4]. The modular approach breaks down the transformation into composable components, allowing for different trade-offs between security tightness, efficiency, and the required security level of the PKE scheme.

The construction presented in this work forms the basis for the FO transformation variant adopted in NIST's ML-KEM.

= Application to Lattice-Based Cryptography

The FO transformation has become vital in lattice-based post-quantum cryptography. Most lattice-based schemes in the NIST post-quantum standardisation process, including Kyber and Saber (two of the four finalists in the KEM category), use variants of the FO transformation to achieve CCA security [7].

Constructing efficient CCA-secure KEMs from lattice assumptions typically follows a two phase approach: first, a passively-secure (IND-CPA) PKE scheme is constructed based on problems like Learning With Errors (LWE) or Ring-LWE, then the FO transformation is applied to obtain an IND-CCA secure KEM [8]. This approach is more practical than attempting to directly construct CCA-secure lattice-based schemes.

= Security in the Quantum Random Oracle Model

A critical consideration for post-quantum cryptography is security against quantum adversaries. The quantum random oracle model (QROM) extends the classical random oracle model by allowing adversaries to query hash functions in quantum superposition, which is necessary to model quantum attackers [4].

Targhi and Unruh were the first to prove that a variant of the FO transformation remains secure in the QROM, establishing that the technique provides genuine post-quantum security guarantees [9]. 

Recent research continues to improve QROM security proofs for FO-transformed schemes, addressing the handling of decryption failures, which introduce additional complications in lattice-based schemes [10].

= Performance Considerations

While the FO transformation provides strong security guarantees, it introduces huge computational overhead primarily through the re-encryption verification step. For lattice-based schemes like Kyber, this re-encryption can be computationally too expensive, especially since lattice-based public keys are large [7].

Recent optimisations have focused on reducing the cost of hashing operations in the FO transformation. Duman et al. demonstrated that including only a small unpredictable portion of the public key (e.g., 32 bytes) in the hash function, rather than the entire key, maintains the same security guarantees while achieving 2-3x speedups in key generation and encapsulation for Kyber, and up to 40% improvement for Saber [7].

= Security Trade-offs and Variants

The FO transformation presents several design choices that create trade-offs between security tightness, efficiency, and the security assumptions on the underlying PKE scheme. The modular analysis framework reveals multiple transformation variants [4]:

- *Tight vs. non-tight reductions*: Some variants achieve tight security reductions with minimal security loss, while others have looser reductions but require weaker assumptions on the underlying PKE.

- *Efficiency trade-offs*: Different variants have varying ciphertext sizes and computational costs, with tighter reductions sometimes requiring larger ciphertexts.

- *Security level requirements*: Some transformations work with only OW-CPA secure schemes, while others require IND-CPA security but offer better efficiency.

The choice of variant depends on the specific requirements of the cryptographic application, balancing between provable security guarantees and practical performance needs.

= Side-Channel Vulnerabilities

While solving security problems related to ciphertext malleability, the re-encryption step in FO-transformed schemes has been shown to introduce side-channel vulnerabilities. Recent research has identified timing attacks and power analysis attacks that exploit the re-encryption verification process [11].

These vulnerabilities have led researchers to investigate alternatives to re-encryption that maintain security while reducing side-channel leakage. Hövelmanns et al. formalised the concept of "computational rigidity" as a sufficient property for achieving CCA security without relying solely on re-encryption [11]. This ongoing research aims to develop more implementation-friendly variants of the FO transformation.

= Handling Decryption Failures

One challenge in applying the FO transformation to lattice-based schemes is the presence of decryption failures: cases where correctly generated ciphertexts fail to decrypt to the original message due to noise in lattice-based cryptography. The original FO analysis required perfect correctness, which lattice-based schemes cannot provide [10].

Modern variants of the FO transformation carefully account for decryption failure probabilities in their security proofs. Hövelmanns et al. developed improved techniques for handling decryption failures in the QROM, showing that security can be maintained as long as the decryption failure rate is small [10]. Their analysis provides tighter bounds by distinguishing between computationally hard and statistically hard tasks related to finding decryption failures.

= Conclusion

The Fujisaki-Okamoto transformation represents an important technique in modern cryptography, particularly for post-quantum cryptographic schemes. Its ability to generically convert weakly secure encryption schemes into strongly secure KEMs has made it indispensable for practical lattice-based cryptography. The transformation's continued evolution, with improved analyses handling correctness errors, quantum adversaries, and implementation concerns, demonstrates its fundamental importance in bridging the gap between theoretical security and practical deployment of post-quantum cryptosystems.

For implementations of lattice-based KEMs like the Lindner-Peikert PKE scheme, applying an appropriate variant of the FO transformation is essential to achieve the IND-CCA security required for real-world applications. Understanding the trade-offs between different transformation variants allows cryptographic engineers to select the most appropriate construction for their specific security and performance requirements.

#v(2em)

= References

#set par(hanging-indent: 0.5cm)

[1] E. Fujisaki and T. Okamoto, "Secure integration of asymmetric and symmetric encryption schemes," in _Proc. CRYPTO'99_, ser. Lecture Notes in Computer Science, vol. 1666. Springer, Heidelberg, 1999, pp. 537–554.

[2] E. Fujisaki and T. Okamoto, "Secure integration of asymmetric and symmetric encryption schemes," _J. Cryptol._, vol. 26, no. 1, pp. 80–101, Jan. 2013.

[3] G. Xu. (2024, Sep.). "The Fujisaki-Okamoto transformation (1): the preliminaries." [Online]. Available: https://xuganyu96.github.io/cryptography/2024/09/20/fujisaki-okamoto.html

[4] D. Hofheinz, K. Hövelmanns, and E. Kiltz, "A modular analysis of the Fujisaki-Okamoto transformation," in _Proc. Theory of Cryptography Conf. (TCC 2017)_, Part I, ser. Lecture Notes in Computer Science, vol. 10677. Springer, Cham, 2017, pp. 341–371.

[5] L. Prokop. (2020, Jun.). "The Fujisaki-Okamoto transform." [Online]. Available: https://lukas-prokop.at/articles/2020-06-19-fo-transform

[6] National Institute of Standards and Technology, "Post-Quantum Cryptography Standardization," 2024. [Online]. Available: https://csrc.nist.gov/projects/post-quantum-cryptography

[7] J. Duman, K. Hövelmanns, E. Kiltz, V. Lyubashevsky, and G. Seiler, "Faster lattice-based KEMs via a generic Fujisaki-Okamoto transform using prefix hashing," in _Proc. ACM SIGSAC Conf. Computer and Communications Security (CCS'21)_. ACM, 2021, pp. 2722–2737.

[8] A. I. Sánchez, A. J. C. Troncoso, and J. M. de Fuentes, "Analysis of the FO transformation in the lattice-based post-quantum algorithms," _Mathematics_, vol. 10, no. 16, art. 2967, Aug. 2022.

[9] E. Targhi and D. Unruh, "Post-quantum security of the Fujisaki-Okamoto and OAEP transforms," in _Proc. Theory of Cryptography (TCC 2016)_, ser. Lecture Notes in Computer Science. Springer, Heidelberg, 2016, pp. 192–216.

[10] K. Hövelmanns, A. Hülsing, and C. Majenz, "Failing gracefully: Decryption failures and the Fujisaki-Okamoto transform," in _Proc. ASIACRYPT 2022_, ser. Lecture Notes in Computer Science, vol. 13794. Springer, Cham, 2022, pp. 414–443.

[11] K. Hövelmanns, A. Hülsing, C. Majenz, and F. Sisinni, "(Un)breakable curses - re-encryption in the Fujisaki-Okamoto transform," in _Proc. EUROCRYPT 2025_, ser. Lecture Notes in Computer Science, vol. 15602. Springer, Cham, 2025, pp. 245–274.