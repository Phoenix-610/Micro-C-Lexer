# 🔍 Micro C Lexical Analyzer

## 📋 Project Overview
This project implements two versions of a lexical analyzer (lexer) for a subset of the Micro C programming language:
1. 🔄 Iterative Lexer
2. ⚡ Non-Iterative Lexer

## 🛠️ Prerequisites
- Flex (Lex) compiler
- GCC compiler
- Make utility

## 📁 Project Structure
- `it_220101103.l`: 🔄 Iterative lexer source code
- `nit_220101103.l`: ⚡ Non-iterative lexer source code
- `Makefile`: ⚙️ Build and run instructions
- `220101103_test.mc`: 🧪 Test input file

### 🚀 How to run in Terminal
- make
- make run

## 🎯 Makefile Targets

### 🔨 Build Targets
- `all`: Builds both iterative and non-iterative lexers
- `a6it`: Builds the iterative lexer
- `a6nit`: Builds the non-iterative lexer

### ▶️ Execution Target
- `run`: Runs both lexers with the test input file

### 🧹 Cleanup Target
- `clean`: Removes generated files and executables

## 💻 How to Use

### 🏗️ Building the Lexers
```bash
# Build both lexers
make

# Or build individually
make a6it   # Build iterative lexer
make a6nit  # Build non-iterative lexer
```

### 📝 Makefile Explanation

The Makefile provides several convenient targets:

- `all`: 🔧 Builds both lexers
- `a6it`: 🔄 Builds the iterative lexer
  - Uses Flex to generate C code from the lexer specification
  - Compiles the generated C code into an executable
- `a6nit`: ⚡ Builds the non-iterative lexer (similar to `a6it`)
- `run`: 🏃‍♂️ Runs both lexers with the test input file
- `clean`: 🗑️ Removes all generated files

### ⚙️ Compilation Process
1. 📄 Flex (`flex`) converts `.l` files to C source code
2. 🔨 GCC compiles the generated C code
3. 🎉 Resulting executables can process input files