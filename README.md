# Instructions 

## How to run the sample C++ code.

- Find correct directory

        cd product
        cd SPPCodeDemo


- Compile with 

        g++ -o svp_cvp_demo svp_cvp_demo.cpp -std=c++11

- Run with 

        ./svp_cvp_demo


## How to run Golang PKEProofOfConcept code 

- Find right directory 

        cd product
        cd PkeProofOfConcept


- Install dependencies 

        go mod init PKEProofOfConcept
        go mod tidy


- Run with 

      go run main.go



## How to run Golang PKEProofOfConcept unit tests code 

- Find right directory

        cd product
        cd PkeProofOfConcept

- Run with

      go test -v

## How to run Golang PKEProofOfConcept benchmarking code 

- Find right directory

        cd product
        cd PkeProofOfConcept


- Run with

       go test -bench .

## How to run the Linder Peikert PKE code.

- Find correct directory

        cd product
        cd ImplimentationOfLinderPeikertPKE


-  Install dependencies with

         go mod init main
         go mod tidy

- Run with

        go run main.go

## How to run Golang Lindner Peikert unit tests code

- Find right directory

        cd product
        cd ImplimentationOfLindnerPeikertPKE

- Run with

      go test -v


## How to run the practical example:

    go test -v -run TestExample

## run benchmarks

    go test -bench=.





