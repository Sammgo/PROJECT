# Term 1

# Week 1: 29/09/2025 - 03/10/2025:
 
## Monday(29/09/2025):
 
- Looked at resources on FYP project description. 
- Looked into LWE and what it means in terms of Lattice-based cryptography.
- Produced a template for my project plan in Typst.
## Tuesday(30/09/2025):

-  Looked indepth at the sources: 


    https://dl.acm.org/doi/10.1145/1060590.1060603
    https://www.maths.ox.ac.uk/system/files/attachments/sage-introduction.pdf 
  

- considering what my deliverables will be for this term and also final deliverables 


## Wednesday (01/10/2025):

- Looked at the following source to deepen my understanding of Lattice-based Cryptography:     


     https://www.redhat.com/en/blog/post-quantum-cryptography-lattice-based-cryptography

- Started to write the absract for the project report.

## Thursday (02/10/2025):

- Added another 2 paragraphs to my abstract. Abstract is almost done now but still needs some more detail and to be checked for grammatical errors 


## Friday (03/10/2025):

- Completed the Abstract
- finished the timeline for project plan
- added risks and mitigations
- added Final deliverables page 
- added acronyms and glossary page 

# Week 2: 06/10/2025-10/10/2025:

## Tuesday (07/10/2025):

- finalised Project report draft. Removed unnecessary  content such as term 2 timeline. 

## Wednesday (08/10/2025):

- Attended meeeting with Supervisor where we discussed my project plan.

- Altered the project plan to be in line with my supervisors advice

## Thursday (09/10/2025):

- Submitted project report 
- Merged project plan stuff to main
- fixed git merge issues
- created template for hard lattice probelems report
- started to look indepth at CVP and SVP
- wrote some very basic C++ code to demonstarte SVP and CVP. Nothing concrete, no lattice libaries
- Wrote a significant part of the abstarct for hardness problems 

## Friday: (10/10/2025):

- Added Introduction and Background  content on the hard problems report. Including mathmatical notation.


# Week 3: (13/10/2025 - 17/10/2025):

## Monday : (13/10/2025):

- Started on chapters for SVP annd CVP. Mostly done, still need to check through and make sure the mathmatics is sound.

## Tuesday : (14/10/2025):

- started on LWE and SIVP chapters. pretty much complete.

## Friday (17/10/2025) :

- Made fantatsic progress on hard probelms report, finalised LWE varients, relationships betwwen methods and cryptohgraphic impliemntations.
- Completed conclusion and created index/context page. Still need to Read through.
- created typst template and filled out abstract for motivation paper
- readme.md updated with C++ instructions and final PDF for Hrad problems paper added

# Week 4: (20/10/2025- 24/10/2025) :

## Monday (20/10/2025):

- Started on Motivation Paper real content. 
- Finished introduction
- Finished "The quantum threat" section
- Finished section "Why lattice based cryptography"

## Tuesday (21/10/2025):

- Finished section 4 and subsections of motivations paper. (Versatility and Advanced Primitives)
- Finished section 5 and subsections of motivations paper. (Standardisation and Practical Deployment)

## Wednesday (22/10/2025) :

- Finished section 6, Comparison to post quantum alternatives other than lattice based

## Thursday (23/10/2025) :

- Finished Future challenges section 
- Finished Conclusion
- Paper Finished but still requires a good read through.

## Friday (24/10/2025) :

- Read through and corrected typos of motivation paper.
- Finalised and uploaded final PDF for motivation paper.

# Week 5: (27/10/2025- 31/10/2025) :

## Monday: (27/10/2025):

- Starting to read Lattigo Documentation and sources for golang, relevant for implementing Regev PKE proof of concept:

         https://pkg.go.dev/github.com/ldsec/lattigo/v2
         https://github.com/tuneinsight/lattigo
         https://tuneinsight.com/en/homomorphic-encryption-open-source/

## Tuesday (28/10/2025):

- Spent almost whole day Working on the PKE in lattigo with go. Pretty much complete. needs some fine tuning.


## Thursday: (30/10/2025):

- Merged PKE implementation to main
- Produced unit tests for the PKE proof of concept
- Merged the tests with main
- updated the readme with further instructions

# week 6 (03/11/25-07/11/25):

## Tuesday (04/11/25): 

- Started on documentation on PKE proof of concept code

    - Created headings and .typ Document 
    - wrote abstract
    - wrote language choice section
    - wrote parameter selection section
    - wrote architecture design section

## Wednesday (05/11/25):

- Finished documentation on PKE proof of concept code

    - completed cryptographic algorithm decision 
    - completed message encoding  design 
    - completed code quality decisions 
    - completed performance considerations 
    - completed security considerations

- Merged the documentationofPKEEsignChoices to main

## Thursday (06/11/25):

- Refactored documentation pdf and corrospoding typ files into their own directroy
- refactored CPP code into its own direcetory
- updated readme instructions to coalign with the refactoring
- fixed refactor error and put file in correct directory
- merged refactoring into main

# Week 7: (10/11/25-14/11/25):

## Tuesday: (11/11/25):

- completed benchmarking of PKE code i wrote 
- Updated readme with instrcutions for benchmarking tests as well as fixed dependacy explanation
- Merged to main

## Wednesday: (12/11/25):

- Completed anaylsis report of my benchmarking results
- Sections on:

    - Introduction
    - Benchmaerk enviroment
    - Benchmark results
    - Detailed analysis
    - Conclusion 

- .typ and .pdf files added
- Merged to main

## Thursday: (13/11/25):

- Started report on comparison of LWE variants 
- Conducted research into different LWE variants including these sources:

        [1] O. Regev, "On lattices, learning with errors, random linear codes, and cryptography," in _Proc. 37th Annu. ACM Symp. Theory Comput._, Baltimore, MD, USA, May 2005, pp. 84–93.

        [2] V. Lyubashevsky, C. Peikert, and O. Regev, "On ideal lattices and learning with errors over rings," in _Advances in Cryptology – EUROCRYPT 2010_, H. Gilbert, Ed. Berlin, Germany: Springer, 2010, pp. 1–23.

        [3] A. Langlois and D. Stehlé, "Worst-case to average-case reductions for module lattices," _Des. Codes Cryptogr._, vol. 75, no. 3, pp. 565–599, Jun. 2015.

        [4] D. Micciancio, "On the hardness of learning with errors with binary secrets," _Theory Comput._, vol. 14, no. 1, pp. 1–17, 2018.

        [5] A. Banerjee, C. Peikert, and A. Rosen, "Pseudorandom functions and lattices," in _Advances in Cryptology – EUROCRYPT 2012_, D. Pointcheval and T. Johansson, Eds. Berlin, Germany: Springer, 2012, pp. 719–737.

- Started on document itself

    - Covered standard LWE, Ring LWE, Module LWE
    - as well as introduction and abstract 

## Friday: (14/11/25):

- Finished 3 further sections, 2 of which consisted of a lot of research (LWR and ring-LWR)

- Source used available here:

        J. Alwen, S. Krenn, K. Pietrzak, and D. Wichs, "Learning with rounding, revisited: New reduction, properties and applications," in _Advances in Cryptology – CRYPTO 2013_, R. Canetti and J. A. Garay, Eds. Berlin, Germany: Springer, 2013, pp. 57–74.

- Sections completed were:

    - Binary LWE
    - Learning with Rounding (LWR)
    - Ring Learning with rounding (Ring-LWR)

# Week 8: (17/11/25-21/11/25):

## Monday: (17/11/25):

- Wrote text and created tables for comparative analysis for LWE varients

## Tuesday: (18/11/25):

- Finished LWE comparison report 
  
  -  Wrote conclusion 
  - checked the document was all okay.
  - Merged branch with main

## Thursday (20/11/25):

- Started on Lidner Peikert PKE implimentation 

    - created breach for implimentation 
    - create directory for implimentation 
    - started on the implimentation code:

        - Wrote basic arhcitecture and data structures for implimentation
        - completed functions for module LWE:
          
          - data structure
          - ken generation
          - Encrypt
          - decrypt
          - get paramaters


## Friday: (21/11/25):

- Continued on Lidner Peikert PKE implimentation

    - Wrote functions for random key generation 
    - wrote functions for architecture and sampling algorithms for ring LWR


# Week 9: (24/11/25-28/11/25):

## Monday(24/11/25):

- Added functions for endcoding/decoding 
- added fucntiosn for default param and factory fucntions 
- added main control flow with the main fucntion 
- debugged code in order for the decryption to work 
- updated readme instructions for latest code
- Merged with main

## Tuesday( 25/11/25):

- Started on Interim documentation 

    - Presentation created and uploaded to gitlab in both pptx and pdf form.

    - Created Retrospective report

        - Includes sections on:
          
                Introduction
                Adhearence to project Plan  
                Achivements of Milestones 
                Detailed Analysis of Term 1 Deliverables
                Technology Stack Deviation
                Conclsuion 


## Friday (28/11/25) :

- Added Interim report document 

    - Wrote structure of the document 
    - Added references used throughout previous documents 
    - Wrote abstract of interim report

## Saturday (29/11/25) :


- Worked on Interim report 

    - added sections pn:

        - Project specification 
        - Project Introduction 

## Sunday (30/11/25) :

- Fixed spelling mistakes in presentation folder
- fixed spelling mistakes in presentation itself 
- fixed formatting within presentation 
- added "clicking" effect

- Worked on Interim report 

  - Completed the Regev PKE section

    - design goals added
    - Implementation platform added
    - Param added and explained 
    - added key gen
    - added encryptiona ndd encryption sections of report
    - implementation challenges added
    - testing and validation explained 
    - benchmarking methodology added 
    - performance added 
    - added size analysis 
    - added trade off analysis


# Week 10: (01/12/25- 05/12/25) :

## Monday (01/12/25):

- Worked on Interim documents

    - Presentation 
  
        - Fixed all formatting, spelling errors and mistakes in presentation. Final version added to repositry 
      
    - Interim Report 

        - added and completed sections for Lindner Peikert section of report including Architecture, paramater selections, LWR- Ring, Module LWE and code quality



## Tuesday (02/12/25): 

- Worked on Interim documents

    - Interim Report

        - Added backgrounds sections from past reports written.
        - Condensed them a bit and deleted non-essential Information 

        - reports added include:

            - Motivation of Lattice-based cryptography 
            - Hard problems of lattices 
            - LWE variant comparison


## Wednesday & Thursday (03/12/25 + 04/12/25):

- Completed Conclsuion and all other sections of interim report 
- Worked on trimming down on Interim Report to make a clearer narrative 
- Recorded and uplaoded Code demo

        https://youtu.be/jLPRPEpMFG4

## Friday (05/12/25):

- Further condensed interim report and finalised changes 
- Altered presentation colour scheme to be more pleasent
- added PDF format to repository
- Merged interim documentation to main
- Added Term 1 analysis in diary 

# Term 1 Analysis

## Overview and Project Trajectory

Term 1 followed a three-phase structure: foundational research (Weeks 1-4), practical implementation (Weeks 5-7), and comparative analysis with advanced implementation (Weeks 8-10). The work followed to my original plan well, though a few changes did occur.

## Adherence to Plan and Key Deviations

Every task and milestone was completed earlier than anticipated which allowed me to have a greater buffer time.

The biggest change was my implementation language choice. I changed from the planned Python approach to Go with Lattigo in Week 5. This decision required additional learning time but proved beneficial for performance and exposed me to production-quality cryptographic libraries. The C++ demonstrations in Week 3 were too simple and didn't use proper lattice libraries.

## Critical Reflections on Methodology

### Research Phase Strengths and Weaknesses
My sequential approach (complete theory, then implement) was safe but delayed practical insights that could have made  theoretical understanding easier. The motivation paper and hard problems report provided grounding, but earlier prototyping would have revealed gaps in my understanding sooner. The  Regev implementation in Week 5 immediately exposed concepts I thought I understood but had not really understood well enough,  particularly around parameter selection.

### Implementation Insights

The Lindner-Peikert implementation (Weeks 8-9) showed me the complexity of real-world cryptographic engineering. Debugging the decryption functionality consumed significantly more time than initial implementation, highlighting my consistent underestimation of debugging time for cryptographic code.

## Learning Outcomes

The most valuable learning occurred at the theory and practice cross over. Implementing LWE schemes showed the gap between security proofs and concrete parameter selection. I developed understanding of:

- Memory management and optimisation in cryptographic contexts
- The relationship between security parameters and correctness through practical debugging
- Trade offs between key size, computation time, and security that don't appear in theoretical papers


## Process Evaluation

**What Worked:**
- Weekly milestones maintained momentum and focus
- Documentation concurrent with implementation prevented knowledge loss
- Incremental complexity (Regev → Lindner-Peikert) was very effective
- Git workflow and systematic merging maintained code quality

**What Needs Improvement:**

- Testing rigor: unit tests and benchmarking were present but not as deep as i would have liked. Especially for Lindner Peikert code, which has no unit tests yet.



## For next term

Term 1 showed the complexity gap between working implementations and production-ready code. Questions for Term 2 include:

- How do these implementations compare to standardised schemes like CRYSTALS-Kyber?
- What are the practical implications of identified security-performance trade offs?
- How would these schemes behave under side-channel attacks?

This awareness will enable more realistic planning and focused objectives for Term 2, building on my start, I will need to make the Lindner Peikert Scheme secure.

# Term 2:

# week 1/2: 19/01/2026-30/01/2026

## Monday: 26/01/2026

- started writing Unit tests for Lindner Peikert schemes:

  - Completed the following functions:

      - TestDefaultParameters
      - TestParametersValidation
      - TestModuleLWEKeyGen
      - TestModuleLWEEncryptDecrypt
      - TestModuleLWEMultipleEncryptions
      - TestRingLWRKeyGen
      - TestRingLWREncryptDecrypt
      - TestRingLWRMultipleEncryptions
      - TestNewPKEScheme
      - TestSampleTernary
      - TestEncodeDecodeMessage

  - Updated README.md instructions to include new unit test code 


## Tuesday: 27/01/2026

- Completed the unit testing for the LIndner Peikert Scheme as well as basic benchmarking.

    - Completed the follwoing functions:

        - TestRoundPoly
        - TestDifferentModuleRanks
        - TestLongMessage
        - TestNullBytes
        - BenchmarkModuleLWEKeyGen
        - BenchmarkModuleLWEEncrypt
        - BenchmarkModuleLWEDecrypt
        - BenchmarkRingLWRKeyGen
        - BenchmarkRingLWREncrypt
        - BenchmarkRingLWRDecrypt

## Wednesday and Thursday : 28 and 29/01/2026

- Implemented Known answer tests 

    - created functions:

        - SecurityParameters128
        - SecurityParameters192
        - SecurityParameters256
        - NewDeterministicRNG
        - TestKnownAnswerVectors
        - computeCiphertextHash
        - TestSecurityParameters128Bit
        - TestSecurityParameters192Bit
        - TestSecurityParameters256Bit
        - testSecurityParameterSet
        - ciphertextsEqual
        - TestParameterValidation
        - TestDecryptionCorrectnessProbability
        - TestBoundaryConditions
        - TestNoiseDistribution
        - TestConcurrentEncryption


# week 3 (02/02/26):

## Tuesday and Wednesday: 03/02/26 - 04/02/26

- Worked on the Fujisaka Okamoto transformation 

    - Created fo.go
    - added fucntions and explanations on how the transfoprmation will work including:

        -  NewCoinStream(seed [32]byte) *CoinStream
        - (cs *CoinStream) Read(p []byte) (int, error)
        - sampleTernaryCoin(cs *CoinStream, q uint64) uint64
        - sampleGaussianCoin(cs *CoinStream, sigma float64, q uint64) (uint64, uint64)
        - modQsigned(x int64, q uint64) uint64
        - NewFOTransform(pke PKEScheme) *FOTransform
        - (fo *FOTransform) GetPKE() PKEScheme
        - HashG(m []byte) [32]byte
        -  HashH(ctBytes []byte) [32]byte
        -  HashK(skBytes, ctBytes []byte) [32]byte
        - SerializeCiphertext(ct *Ciphertext) []byte 
        - SerializeSecretKey(sk *SecretKey) []byte
        - writePolyCoeffs(buf []byte, offset int, coeffs []uint64) int
        - putU32LE(b []byte, v uint32)
        - putU64LE(b []byte, v uint64) 
        - (fo *FOTransform) DeterministicEncrypt(pk *PublicKey, msg []byte, seed [32]byte) (*Ciphertext, error)
        - deterministicEncryptModuleLWE(m *ModuleLWEScheme, pk *PublicKey, msg []byte, seed [32]byte) (*Ciphertext, error)
        - deterministicEncryptRingLWR(r *RingLWRScheme, pk *PublicKey, msg []byte, seed [32]byte) (*Ciphertext, error)
        - CiphertextEqual(ct1, ct2 *Ciphertext) bool


## Thursday and Friday 05/02/26-06/02/26:

- Created kem.go and added the functions:

  - NewKEM(fo *FOTransform) *KEM
  - (kem *KEM) KEMKeyGen() (*KEMEncapsulationKey, *KEMDecapsulationKey, error)
  - (kem *KEM) KEMEncaps(ek *KEMEncapsulationKey) ([SharedSecretSize]byte, *KEMCiphertext, error)
  - (kem *KEM) KEMDecaps(ek *KEMEncapsulationKey, dk *KEMDecapsulationKey, kemCT *KEMCiphertext) [SharedSecretSize]byte

- Started to donduct tests for the FO addition. Functions added:

    - TestCoinStreamDeterminism
    - TestCoinStreamDifferentSeeds
    - TestCoinStreamCrossesBlockBoundary
    - TestSerializeCiphertextDeterministic
    - TestSerializeSecretKeyDeterministic
    - TestSerializeDifferentCiphertexts
    - TestHashOracleDomainSeparation
    - TestHashGDeterministic
    - TestDeterministicEncryptReproducibility
    - TestDeterministicEncryptDifferentMessages
    - TestDeterministicEncryptDecryptRoundTrip
    - TestFOReencryptionAccept
    - TestFOImplicitRejectionOnTamperedCiphertext
    - TestFOImplicitRejectionOnTamperedC0
    - TestKEMRoundTrip
    - TestKEMRoundTripMultiple
    - TestKEMDecapsCrossKey
    - TestKEMImplicitRejectionDistinctOutputs
    - TestKEMWith128BitParams
    - TestKEMWith192BitParams
    - TestKEMWith256BitParams
    - testKEMWithParams

- Created benchmark tests:

    - BenchmarkKEMKeyGen
    - BenchmarkKEMEncaps
    - BenchmarkKEMDecaps
    - BenchmarkDeterministicEncrypt
    - BenchmarkSerializeCiphertext


# week 4 (09/02/26-13/02/26):

## Thursday - 12/02/26:

- Added example_usage.go

    - Functions  added such as:

        - ExampleBasicKEM
        - ExampleKEMWithSymmetricEncryption
        - ExampleKEMWithTamperedCiphertext
        - ExampleKEMWithWrongKey
        - ExampleMultipleParameterSets
        - runExamples



# Week 5: (16/02/26-20/02/26)

## Wednesday and thursday ( 18/02/26-19/02/26)

- Finalised and finished Example go file and fixed all bugs.

- started documentation for formal IND-CPA Security Analysis 

    - added:

        - Abstract
        - Introduction
        - Security model and definitions 


## Friday: (20/02/26):

- Worked on the formal IND-CPA Security Analysis

    - Added content for:

        - Scheme Description
        - Security Analysis


# Week 6: 23/02/26-27/02/26

## Monday (23/02/26):

- Added to my formal IND-CPA security Analysis:

    - Added security parameters section
    - Added attack resistance section


## Tuesday (24/02/26):

- Added again to my IND-CPA security analysis

    - Added Security consideration section 
    - Added Comparison with standards.

## Wednesday (25/02/26):

- Worked once more on IND-CPA security Anaylysis

    - Wrote conclusion 
    - added reference list 
    - fixed formatting 


# Week 7: 02/03/26-06/03/26:


## Wednesday - Thursday (04/03/26-05/03/26):

- Looked and analysed my code and benchmarking for the F0 transformation across both of my schemes.


## Friday (06/03/26):

- Wrote and produced typst and PDF document for my performance benchamarking analysis report.

    - Sections include:
    
        - An abstract 
        - Test Environment 
        - Raw benchmark results 
        - Analysis by component 
        - Trade off summary 
        - Comparison with Kyber
        - Security Parameter Sets
        - Serialisation
        - Conclusions 

# Week 8: 09/03/26-13/03/26:

## Thursday: (12/03/26):

- Added extra docuementation to some of my files:

    - Main.go 
    - kem.go
    - README.md


- Addressed feedback for my report in my interim report feedback to align well before adding nee content


# Week 9 (16/03/26-20/03/26) - Week 14(13/04/26-17/04/26):

- Spent these five weeks working on all final submission reports.

    - Including:

        - Demo video 
        - Final report 
        - Professional issues 

- Some sections fo the report include:
    
    - Fujisaka Okamoto transformation
    - formal IND-CPA security analysis 
    - performative analysis 

# Term 2 Diary Analysis

## Overview

Term 2 was a technically ambitious term but had a clear structure: build on a working PKE implementation, harden it with formal security properties, and wrap it into a full KEM construction. The diary shows strong delivery against the plan, with a few noteworthy divergences worth unpacking.
 
---

## Milestone-by-Milestone Assessment

### Weeks 1–2: Unit testing and KATs (planned as pre-term + weeks 1–2)

This was delivered well on schedule and exceeded expectations. The diary logs 11 core unit test functions in week 1, followed by a further 10 functions plus benchmarks in week 2, and then a full known answer test (KAT) suite spanning multiple security parameter sets (128/192/256-bit) across Wednesday and Thursday.

The KAT implementation in particular, generating deterministic RNGs, computing ciphertext hashes, testing concurrent encryption, goes meaningfully beyond the milestone description of simply "implementing comprehensive unit tests." 
 
---

### Weeks 3–5: Fujisaki-Okamoto transformation and KEM construction (planned weeks 3–5)

The FO transformation was completed on schedule, with `fo.go` and `kem.go` created across weeks 3–5. The scope was substantial: the `fo.go` file alone includes coin streams, deterministic encryption for both scheme variants, full serialisation, and three hash oracles. The KEM functions arrived by the end of week 5 alongside a comprehensive test suite of over 20 functions and dedicated benchmarks. This maps closely to the plan's intention of having a working KEM with encapsulation/decapsulation by week 5.


---

### Weeks 5–6: IND-CPA security analysis (planned weeks 9–10)

The formal IND-CPA security analysis began in week 5 (abstract, introduction, security model) and continued through weeks 6 and beyond, ahead of its planned slot in weeks 9–10. The document ultimately includes a full treatment: scheme description, security analysis, parameter sets, attack resistance, comparison with standards, conclusion, and references.

Starting this earlier made space for the later weeks for final submission work.
 
---

### Weeks 7–8: Performance analysis (planned weeks 7–8)

This went as planned. Week 7 covered benchmarking analysis of the FO transformation and both underlying schemes, and week 8 produced a polished Typst/PDF report with nine sections including a comparison against Kyber and analysis of Module-LWE vs Ring-LWR trade-offs. This is the deliverable described in section 4.5 of the plan.
 
---

### Week 8: Documentation (planned weeks 9–10)

Documentation of `main.go`, `kem.go`, and `README.md` arrived slightly ahead of schedule in week 8.
 
---

### Weeks 9–14: Final submission phase (planned week 11 as buffer only)

The plan designated week 11 as a "protected buffer" for final verification only, with the fact that most content would be complete by that point. I spent the five full weeks (9–14) on final submission deliverables: the demo video, the final report, and the professional issues document.


---

## Observations

**Testing culture.** One of the most important aspect seen in my diary is the consistent integration of testing throughout the implementation phases rather than as an afterthought. Every major component (PKE, FO, KEM) was accompanied by its own test suite, benchmarks, and in the case of the PKE, known answer tests. 

**Scope expansion.** Several deliverables grew beyond what my plan described. The KAT suite, the `example_usage.go` file, and the depth of the IND-CPA document all represent scope increases that were handled without disruption to the overall timeline.

**Pacing.** The heaviest implementation weeks were 1–5, with the workload tapering into documentation, analysis, and writing from week 6 onwards. This is a sensible distribution for a project of this kind.
 
---

## Summary

Overall, Term 2 represents a well run term. The core deliverables, a hardened PKE with KATs, a complete FO transformation, a working KEM with full test coverage, a formal security analysis, and a performance benchmarking report  were all produced. The main divergence from the plan was the early start on the security analysis and the absorption of the dedicated testing week into the implementation phases.

| Milestone | Planned | Outcome |
|---|---|---|
| Unit tests + KATs | Pre-term + Wks 1–2 | Completed on time, exceeded scope |
| FO transformation | Wks 3–5 | Completed on time |
| KEM construction + testing | Wks 3–6 | Merged into Wks 3–5, delivered early |
| IND-CPA security analysis | Wks 9–10 | Started week 5, delivered ahead of schedule |
| Performance benchmarking | Wks 7–8 | Completed exactly on time |
| Documentation | Wks 9–10 | Completed week 8, slightly ahead |
| Final submission | Wk 11 buffer | Expanded to Wks 9–14 |
 
  


      









