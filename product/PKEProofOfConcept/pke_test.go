package main

import (
	"fmt"
	"testing"
)

// TestNewRegevParams:  tests parameter creation

func TestNewRegevParams(t *testing.T) {
	params := NewRegevParams()

	if params.N != 64 {
		t.Errorf("Expected N=64, got N=%d", params.N)
	}

	if params.Q != 1099511627791 {
		t.Errorf("Expected Q=1099511627791, got Q=%d", params.Q)
	}
}

// TestKeyGen: tests key generation

func TestKeyGen(t *testing.T) {
	params := NewRegevParams()
	pk, sk := KeyGen(params)

	if len(sk.S) != params.N {
		t.Errorf("Secret key size wrong: expected %d, got %d", params.N, len(sk.S))
	}

	if len(pk.A) != params.N*2 {
		t.Errorf("Public key A size wrong: expected %d, got %d", params.N*2, len(pk.A))
	}

	if len(pk.B) != params.N*2 {
		t.Errorf("Public key B size wrong: expected %d, got %d", params.N*2, len(pk.B))
	}
}

// TestEncryptDecryptBit0: tests encrypting bit 0

func TestEncryptDecryptBit0(t *testing.T) {
	params := NewRegevParams()
	pk, sk := KeyGen(params)

	msg := uint64(0)
	ct := Encrypt(params, pk, msg)
	decrypted := Decrypt(params, sk, ct)

	if decrypted != msg {
		t.Errorf("Failed: expected %d, got %d", msg, decrypted)
	}
}

// TestEncryptDecryptBit1: tests encrypting bit 1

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

// TestEncryptDecryptMultipleTimes:  tests multiple encryptions/decryptions

func TestEncryptDecryptMultipleTimes(t *testing.T) {
	params := NewRegevParams()
	pk, sk := KeyGen(params)

	// Test bit 0 multiple times

	for i := 0; i < 10; i++ {
		msg := uint64(0)
		ct := Encrypt(params, pk, msg)
		decrypted := Decrypt(params, sk, ct)

		if decrypted != msg {
			t.Errorf("Iteration %d: Decryption failed for bit 0: expected %d, got %d", i, msg, decrypted)
		}
	}

	// Test bit 1 multiple times

	for i := 0; i < 10; i++ {
		msg := uint64(1)
		ct := Encrypt(params, pk, msg)
		decrypted := Decrypt(params, sk, ct)

		if decrypted != msg {
			t.Errorf("Iteration %d: Decryption failed for bit 1: expected %d, got %d", i, msg, decrypted)
		}
	}
}

// TestStringToBitsAndBack: tests round-trip conversion

func TestStringToBitsAndBack(t *testing.T) {
	testStrings := []string{
		"Black dog",
		"Sultans of Swing",
		"Karma Police",
		"Disco 2000",
		"Golden Brown",
	}

	for _, original := range testStrings {
		bits := stringToBits(original)
		recovered := bitsToString(bits)

		if recovered != original {
			t.Errorf("Round-trip conversion failed: original=%q, recovered=%q", original, recovered)
		}
	}
}

// TestEncryptDecryptMessage: tests full message encryption/decryption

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
			t.Errorf("Message %q: expected %d ciphertexts, got %d", msg, expectedCTs, len(ciphertexts))
		}

		// Decrypt and verify

		decrypted := DecryptMessage(params, sk, ciphertexts)

		if decrypted != msg {
			t.Errorf("Message encryption/decryption failed: original=%q, decrypted=%q", msg, decrypted)
		}
	}
}

func BenchmarkKeyGen(b *testing.B) {
	params := NewRegevParams()

	// b.N is the number of iterations the benchmark will run
	for i := 0; i < b.N; i++ {
		KeyGen(params)
	}
}

func BenchmarkEncryptMessage(b *testing.B) {

	params := NewRegevParams()
	pk, _ := KeyGen(params)
	message := "While My guitar gently weeps"

	b.ReportAllocs() // see memory usage
	b.ResetTimer()   // Start timing  after setup
	for i := 0; i < b.N; i++ {
		EncryptMessage(params, pk, message)
	}
}

func BenchmarkEncryptDecryptMessage(b *testing.B) {
	params := NewRegevParams()
	pk, sk := KeyGen(params)
	message := "Test message"

	b.ReportAllocs() // see memory usage
	b.ResetTimer()   // Don't count setup time

	for i := 0; i < b.N; i++ {
		ciphertexts := EncryptMessage(params, pk, message)
		_ = DecryptMessage(params, sk, ciphertexts)
	}
}

func BenchmarkDecryptMessage(b *testing.B) {

	params := NewRegevParams()
	pk, sk := KeyGen(params)
	message := "While My guitar gently weeps"
	ciphertexts := EncryptMessage(params, pk, message)

	b.ReportAllocs() // see memory usage
	b.ResetTimer()   // Start timing after setup
	for i := 0; i < b.N; i++ {
		DecryptMessage(params, sk, ciphertexts)
	}
}

// BenchmarkScalingKeyGen tests KeyGen for N=64, 128, 256
func BenchmarkScalingKeyGen(b *testing.B) {
	paramSet := []int{64, 128, 256} // Test these N values

	for _, n := range paramSet {
		benchName := fmt.Sprintf("N=%d", n)

		// Setup the parameters for this specific N
		params := &RegevParams{
			N: n,
			Q: 1099511627791,
		}

		b.Run(benchName, func(b *testing.B) {
			b.ReportAllocs()
			b.ResetTimer() // Start timing for this N
			for i := 0; i < b.N; i++ {
				KeyGen(params)
			}
		})
	}
}

// BenchmarkScalingEncrypt tests EncryptMessage for N=64, 128, 256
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

// BenchmarkScalingDecrypt tests DecryptMessage for N=64, 128, 256
func BenchmarkScalingDecrypt(b *testing.B) {
	paramSet := []int{64, 128, 256} // Test these N values
	message := "While My guitar gently weeps"

	for _, n := range paramSet {
		benchName := fmt.Sprintf("N=%d", n)

		// --- Setup for this N ---
		params := &RegevParams{
			N: n,
			Q: 1099511627791,
		}
		pk, sk := KeyGen(params)
		ciphertexts := EncryptMessage(params, pk, message)

		b.Run(benchName, func(b *testing.B) {
			b.ReportAllocs()
			b.ResetTimer() // Start timing for this N
			for i := 0; i < b.N; i++ {
				DecryptMessage(params, sk, ciphertexts)
			}
		})
	}
}
