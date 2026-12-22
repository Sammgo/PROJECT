#set document(title: "Regev PKE Implementation: Design Choices", author: "")
#set page(numbering: "1", margin: 1.5cm)
#set text(font: "New Computer Modern", size: 11pt)
#set par(justify: true)

#align(center)[
  #text(size: 20pt, weight: "bold")[
    Regev Public Key Encryption
  ]
  #v(0.5em)
  #text(size: 16pt)[
    Implementation Design Choices
  ]
  #v(1em)
  #text(size: 12pt, style: "italic")[
    A Proof of Concept in Go
  ]
]

#v(2em)
#pagebreak()
= Abstract
#v(2em)
This document breaks down the design decisions made in implementing Regev's lattice-based Public Key Encryption (PKE) scheme as a proof-of-concept in Go. The implementation prioritises clarity and correctness over performance, making it suitable for educational purposes and cryptographic demonstration.

= Langauge Choice Decision

== Programming Language: Go

*Rationale:*
- Strong standard library with built in support for large integer arithmetic: math/big
- Very good lattice-based cryptography support with Lattigo.
- Clear, readable syntax suitable for educational implementations
- Built in testing framework (`testing` package)
- Good performance characteristics for cryptographic operations



== Cryptographic Library: Lattigo v5 - (`sampling.PRNG`)



*Rationale:*
- Lattigo provides cryptographically secure pseudo-random number generation
- Avoids reimplementing secure randomness from scratch
- Minimises dependencies only uses `utils/sampling` subpackage
- Lattigo is a well maintained, peer-reviewed lattice cryptography library - recommended by my supervisor
- Using `NewKeyedPRNG` allows deterministic testing with seeded values


= Cryptographic Parameter Selection

== Dimension (N = 64)



*Rationale:*
- Provides sufficient security for a proof-of-concept
- Small enough to maintain fast execution for testing
- Generates manageable key sizes (secret key: 64 elements)
- Public key matrix dimensions: 128×64 (m = 2N)

 *This is NOT production-secure. A real implementation would typically use N ≥ 512.*

== Modulus (Q = 1099511627791)


*Rationale:*
- Large enough to prevent modular arithmetic attacks
- Prime modulus simplifies mathematical operations
- Fits comfortably in `uint64` (max: 2^64 - 1)
- Provides Q/2 ≈ 549,755,813,895 as encoding space
- Prevents overflow in intermediate calculations with `math/big`

*Being prime ensures all non-zero elements have multiplicative inverses mod Q.*

== Error Distribution (Uniform [0, 10))


*Rationale:*
- Simplifies implementation (avoids Gaussian sampling complexity)
- Sufficient for proof-of-concept security
- Errors are much smaller than Q/4, ensuring correct decryption
- Makes debugging easier with predictable error magnitudes

*Real implementations use discrete Gaussian distributions for proven security guarantees.*

== Matrix Dimensions (m = 2N = 128)



*Rationale:*
- Standard ratio in Regev PKE constructions
- Balances security and key size
- Provides 128 LWE samples for the public key
- Each row of A contributes one equation to the LWE problem

= Implementation Architecture

== Data Structure Design



*Separate structs for parameters, keys, and ciphertexts*

```go
type RegevParams struct {
    N int
    Q uint64
}

type RegevPublicKey struct {
    A [][]uint64
    B []uint64
}

type RegevSecretKey struct {
    S []uint64
}

type RegevCiphertext struct {
    C1 []uint64
    C2 uint64
}
```

*Rationale:*
- Clear separation of structures
- Prevents mixing keys and ciphertexts
- Easy to serialise/deserialise for future extensions


== Arithmetic Implementation

*Use of `math/big` for Modular Arithmetic*



*Rationale:*
- Prevents overflow in `uint64` operations
- Accurate modular arithmetic for large values
- Critical for cryptographic correctness


*Slower than native uint64 operations, but correctness is important.*

*Modular Reduction Strategy*


```go
sum.Mod(sum, new(big.Int).SetUint64(params.Q))
```

*Rationale:*
- Clear modular reduction after each iteration
- Prevents value overflow
- Matches mathematical specification exactly
- Clear audit trail for cryptographic verification


= Cryptographic Algorithm Decisions

== Key Generation

=== Secret Key Distribution

*Uniform random over [0, Q)*

*Rationale:*
- Simpler than binary secrets
- Provides larger keyspace
- Standard in Regev's original scheme
- Compatible with LWE hardness assumptions

=== Public Key Construction

*Formula: b = As + e (mod Q)*

*Implementation Choice: Matrix-vector multiplication with explicit loop structure*

*Rationale:*
- Clear, auditable computation
- Each element computed independently for clarity

=== Deterministic PRNG Seeding

*Choice: `NewKeyedPRNG([]byte("regev-keygen"))`*

*Rationale:*
- Reproducible keys for testing
- Allows test case verification
- Clear seed differentiation ("keygen" vs "encrypt")

*Note: Should use truly random entropy in real deployments.*


== Encryption

=== Randomness Vector (r)

*Binary vector r ∈ {0,1}^m*

*Rationale:*
- Standard in Regev PKE
- Provides semantic security
- Simplifies computation (multiplication by 0 or 1)
- Each encryption produces different ciphertext

=== Message Encoding

*Formula: c₂ = b^T·r + msg·⌊Q/2⌋ (mod Q)*

*Rationale:*
- Encodes bit 0 near 0, bit 1 near Q/2
- Maximum separation in ciphertext space
- Robust to small error accumulation
- Standard binary encoding for Regev PKE




== Decryption

=== Rounding Threshold Strategy

*Threshold-based rounding with Q/4 bands*

```go
qHalf := params.Q / 2
qQuarter := params.Q / 4

if val > qHalf-qQuarter && val < qHalf+qQuarter {
    return 1
}
return 0
```

*Rationale:*
- Creates decision regions: [0, Q/4) → 0, (3Q/4, Q] → 0
- Middle region [Q/4, 3Q/4] → 1
- Provides error tolerance of ± Q/4
- Handles wrap-around of modular arithmetic




= Message Encoding Design

== Bit-level Encryption

*Choice: Encrypt each bit independently*

*Rationale:*
- Regev PKE is bit-encryption by design
- Clear security model (IND-CPA per bit)
- Simpler than packed encoding schemes
- Allows bitwise homomorphic operations (good for future work)

== String to Bits Conversion

=== ASCII Encoding

*8 bits per character, MSB first*

```go
for i := 7; i >= 0; i-- {
    bit := uint64((ch >> i) & 1)
    bits = append(bits, bit)
}
```

*Rationale:*
- Standard ASCII representation
- MSB-first matches human intuition
- Compatible with all printable ASCII
- Easy to verify and debug

=== Character Reconstruction

*Shift-and-OR approach*

```go
ch = (ch << 1) | byte(bits[i+j])
```

*Rationale:*
- Efficient bit assembly
- Matches encoding order
- Clear correspondence to bit sequence

== Test Case Selection

=== Deterministic Testing

*Fixed PRNG seeds*

*Rationale:*
- Reproducible test results
- Enables regression testing
- Simplifies debugging
- CI/CD friendly

== Test Assertions

*Exact equality checks, no approximations*

*Examples:*
- `if decrypted != msg` (exact bit recovery)
- `if recovered != original` (exact string match)

*Rationale:*
- Encryption must be perfect
- No tolerance for bit errors in this scheme
- Clear pass/fail criteria


= Code Quality Decisions

== Error Handling

*Minimal error handling in PoC*

*My Approach:*
- Panics on PRNG creation failure
- Assumes valid inputs
- No nil checks

*Rationale:*
- Simplifies proof-of-concept code
- Focus on cryptographic correctness
- Production code would add comprehensive error handling

== Documentation Style

=== Block Comments

*Algorithm level documentation in main.go header*

* line comment block explains:*
- Setup and parameters
- Key generation process
- Encryption algorithm
- Decryption algorithm
- Message handling
- Program flow

*Rationale:*
- Self-documenting for educational use
- Helps reviewers understand cryptographic flow
- Useful for presentations and teaching

=== Function Comments

*Concise purpose statements*

```go
// Encrypt encrypts a single bit
func Encrypt(params *RegevParams, pk *RegevPublicKey, msg uint64)
```

*Rationale:*
- Go convention (godoc compatible)
- Sufficient for small PoC codebase
- Type signatures provide additional clarity
- Ease of reading

== Naming Conventions

*Choices:*
- Cryptographic variables match paper notation (A, b, s, e, r)
- Functions use CamelCase (Go convention)
- Structs prefixed with "Regev" for namespace clarity

*Rationale:*
- Easy cross reference with paper notation
- Go style
- Clear scope and purpose

= Performance Considerations

== Not Optimised For

- Speed: Uses `math/big` extensively
- Memory: No object pooling or reuse
- Concurrency: Single-threaded operations

== Optimised For

- Correctness: Explicit arithmetic operations
- Readability: Clear algorithm flow
- Maintainability: Simple, linear code paths
- Testability: Deterministic behavior


= Security Considerations

== Proof-of-Concept Limitations

*NOT Suitable For Production:*
1. N=64 is too small (need N ≥ 512)
2. Uniform error distribution (need Gaussian)
3. Deterministic PRNG for encryption
4. No side-channel resistance
5. No key management/rotation


== Educational Security Features

*Demonstrates:*
1. LWE hardness assumption
2. Semantic security through randomness
3. Public key cryptography principles
4. Lattice-based post-quantum concept - PKE













