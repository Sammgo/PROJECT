package main

import (
	"fmt"
	"math/big"

	"github.com/tuneinsight/lattigo/v5/utils/sampling"
)

/*
Regev's Public Key Encryption (PKE) Proof Of Concept.



1. SETUP & PARAMETERS
   - Uses two main parameters: N (dimension) and Q (modulus)
   - N=64: The dimension of the lattice (size of secret key vector)
   - Q=1099511627791: A large prime modulus for all maths operations


2. KEY GENERATION (KeyGen function)
   - Generates a secret key 's': a random vector of N elements (mod Q)
   - Creates a random matrix 'A' of size (m×N) where m=2N
   - Generates a small error vector 'e' with small random values
   - Computes public key 'b = A×s + e (mod Q)'
   - Public key is (A, b), secret key is s
   - The small error 'e' makes it hard to recover 's' from (A, b)

3. ENCRYPTION (Encrypt function)
   - To encrypt a single bit (0 or 1):
     a) Sample a random binary vector 'r'
     b) Compute c1 = A^T × r (mod Q) - this is the first ciphertext component
     c) Compute c2 = b^T × r + msg×⌊Q/2⌋ (mod Q)
        - If msg=0, c2 ≈ b^T × r
        - If msg=1, c2 ≈ b^T × r + Q/2
     d) Return ciphertext (c1, c2)
   - The random 'r' provides semantic security (same message encrypts differently)

4. DECRYPTION (Decrypt function)
   - Compute: c2 - <c1, s> (mod Q)
   - This removes the mask and leaves: msg×⌊Q/2⌋ + small_error
   - If the result is close to 0, the bit was 0
   - If the result is close to Q/2, the bit was 1
   - Uses threshold rounding to determine which bit was encrypted

5. MESSAGE ENCRYPTION
   - stringToBits: Converts each character to 8 bits (ASCII encoding)
   - EncryptMessage: Encrypts each bit independently using Encrypt()
   - Result: Array of ciphertexts, one per bit

6. MESSAGE DECRYPTION
   - DecryptMessage: Decrypts each ciphertext to recover individual bits
   - bitsToString: Groups bits back into bytes and converts to characters
   - Reconstructs the original message

7. MAIN PROGRAM FLOW
   - Sets up parameters (N=64, Q=1099511627791)
   - Generates public/private key pair
   - Tests encryption/decryption on individual bits (0 and 1)
   - Encrypts a full text message bit-by-bit
   - Decrypts and verifies the message matches the original


*/

// RegevParams holds the parameters for Regev's PKE scheme
type RegevParams struct {
	N int    // Dimension
	Q uint64 // Modulus
}

// RegevPublicKey (A, b = As + e)
type RegevPublicKey struct {
	A [][]uint64 // Random matrix A (m x n)
	B []uint64   // b = As + e (m x 1)
}

// RegevSecretKey  s
type RegevSecretKey struct {
	S []uint64 // Secret vector s (n x 1)
}

// RegevCiphertext
type RegevCiphertext struct {
	C1 []uint64 // First part of ciphertext
	C2 uint64   // Second part of ciphertext
}

// NewRegevParams creates default parameters
func NewRegevParams() *RegevParams {
	return &RegevParams{
		N: 64,
		Q: 1099511627791,
	}
}

// randMod returns random uint64 mod m using Lattigo PRNG
func randMod(prng sampling.PRNG, m uint64) uint64 {
	var buf [8]byte
	prng.Read(buf[:])
	val := uint64(buf[0]) | uint64(buf[1])<<8 | uint64(buf[2])<<16 | uint64(buf[3])<<24 |
		uint64(buf[4])<<32 | uint64(buf[5])<<40 | uint64(buf[6])<<48 | uint64(buf[7])<<56
	return val % m
}

// KeyGen generates a public-secret key pair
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

// Encrypt encrypts a single bit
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

// Decrypt decrypts a ciphertext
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

// stringToBits converts a string to a slice of bits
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

// bitsToString converts a slice of bits back to a string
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

// EncryptMessage encrypts a string message
func EncryptMessage(params *RegevParams, pk *RegevPublicKey, msg string) []*RegevCiphertext {
	bits := stringToBits(msg)
	ciphertexts := make([]*RegevCiphertext, len(bits))
	for i, bit := range bits {
		ciphertexts[i] = Encrypt(params, pk, bit)
	}
	return ciphertexts
}

// DecryptMessage decrypts a message from ciphertexts
func DecryptMessage(params *RegevParams, sk *RegevSecretKey, cts []*RegevCiphertext) string {
	bits := make([]uint64, len(cts))
	for i, ct := range cts {
		bits[i] = Decrypt(params, sk, ct)
	}
	return bitsToString(bits)
}

func main() {
	fmt.Println(" Regev PKE")

	fmt.Println()

	params := NewRegevParams()
	fmt.Printf("Parameters: N=%d, Q=%d\n", params.N, params.Q)
	fmt.Println()

	pk, sk := KeyGen(params)
	fmt.Println(" Keys generated")
	fmt.Printf("  - Public key: A (%dx%d matrix), b (%d elements)\n", len(pk.A), params.N, len(pk.B))
	fmt.Printf("  - Secret key: s (%d elements)\n", len(sk.S))
	fmt.Println()

	// Test encrypting bit 0
	fmt.Println("Test 1: Encrypting bit 0")
	msg0 := uint64(0)
	ct0 := Encrypt(params, pk, msg0)
	fmt.Printf("  Ciphertext: c1[0..3]=%v..., c2=%d\n", ct0.C1[:4], ct0.C2)
	dec0 := Decrypt(params, sk, ct0)
	fmt.Printf("  Message: %d → Encrypted → Decrypted: %d ", msg0, dec0)
	if dec0 == msg0 {
		fmt.Println("Success")
	} else {
		fmt.Println("Failure")
	}
	fmt.Println()

	// Test encrypting bit 1
	fmt.Println("Test 2: Encrypting bit 1")
	msg1 := uint64(1)
	ct1 := Encrypt(params, pk, msg1)
	fmt.Printf("  Ciphertext: c1[0..3]=%v..., c2=%d\n", ct1.C1[:4], ct1.C2)
	dec1 := Decrypt(params, sk, ct1)
	fmt.Printf("  Message: %d → Encrypted → Decrypted: %d ", msg1, dec1)
	if dec1 == msg1 {
		fmt.Println("Success")
	} else {
		fmt.Println("Failure")
	}
	fmt.Println()

	// Encrypt a full message
	fmt.Println("Test 3: Encrypting a message")
	message := "While My guitar gently weeps"
	fmt.Printf("  Original message: \"%s\"\n", message)
	fmt.Printf("  Message length: %d characters (%d bits)\n", len(message), len(message)*8)
	fmt.Println()

	ciphertexts := EncryptMessage(params, pk, message)
	fmt.Printf("   Created %d ciphertexts (one per bit)\n", len(ciphertexts))

	// Show first few ciphertexts
	fmt.Println("  Sample ciphertexts (first 3):")
	for i := 0; i < 3 && i < len(ciphertexts); i++ {
		fmt.Printf("    [%d] c1[0..2]=%v..., c2=%d\n",
			i, ciphertexts[i].C1[:3], ciphertexts[i].C2)
	}
	fmt.Println()

	decrypted := DecryptMessage(params, sk, ciphertexts)
	fmt.Printf("  Decrypted message: \"%s\"\n", decrypted)
	fmt.Println()

	if decrypted == message {
		fmt.Println(" Decryption success")
	} else {
		fmt.Println(" Decryption failure")
	}

}
