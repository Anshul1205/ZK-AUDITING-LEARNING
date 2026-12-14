# Day 54: Defining Public Inputs, Private Inputs (Witness), and Statement Parameters

## 1. Overview & Core Theory

In Zero-Knowledge arithmetic circuits (R1CS / Plonkish), every wire holds an element from a prime finite field ($\mathbb{F}_r$). The full circuit wire vector $z \in \mathbb{F}_r^m$ is strictly partitioned into three functional classes:

$$z = (1, \; x_1, \dots, x_l, \; w_1, \dots, w_k, \; s_1, \dots, s_{m-l-k-1})$$

- **Public Inputs / Statement ($x \in \mathbb{F}_r^l$):** Parameters known to both Prover and Verifier, baked directly into pairing checks or Fiat-Shamir transcripts. In Circom, all `signal input` declarations are **private by default** unless explicitly exposed in `component main {public [...]}`, while `signal output` declarations are **public by default**.
- **Private Witness ($w \in \mathbb{F}_r^k$):** Secret auxiliary inputs known exclusively to the Prover and blinded inside elliptic curve commitments.
- **Intermediate Signals ($s \in \mathbb{F}_r^{m-l-k-1}$):** Internal wires decomposing high-degree arithmetic into degree-2 quadratic gates, hidden from the Verifier.

---

## 2. The Mathematical Relation $\mathcal{R}(x, w) = 1$

An arithmetic circuit $C$ defines a declarative NP-relation $\mathcal{R}$ over $\mathbb{F}_r$:

$$\mathcal{R} = \{ (x, w) \in \mathbb{F}_r^l \times \mathbb{F}_r^k \;:\; C(x, w) = 1 \}$$

$$x \in L_{\mathcal{R}} \iff \exists w \in \mathbb{F}_r^k \text{ such that } \mathcal{R}(x, w) = 1$$

In Rank-1 Constraint Systems (R1CS), $\mathcal{R}(x, w) = 1$ holds if and only if the Hadamard product across matrices $(A, B, C)$ is satisfied:

$$(A \cdot z) \circ (B \cdot z) = C \cdot z \pmod{r}$$

---

## 3. Signal Exposure Hazards & Resource Asymmetry

| Dimension | Failure / Load Profile | Cryptographic & On-Chain Impact |
| :--- | :--- | :--- |
| **Over-Exposure** | Placing secret witness $w$ in $x$ | Leaks raw secrets in cleartext calldata (`pubSignals`), breaking Zero-Knowledge |
| **Under-Exposure** | Omitting context (`recipient`, `chainId`, `fee`) from $x$ | Detaches proof from execution context, enabling mempool front-running & replay |
| **Prover Load ($\mathcal{P}$)** | $O(N)$ memory ($32N$ bytes on BN254), $O(N \log N)$ compute | Materializes full witness vector $z$ and computes FFTs / MSMs |
| **Verifier Load ($\mathcal{V}$)** | $0$ witness bytes, $O(|x|)$ `ecMul` + $O(1)$ pairing | Each public input adds ~6,000 gas (`ecMul`), requiring hash compression ($x = \text{Hash}(x_1 \parallel \dots \parallel x_l)$) |

---

## 4. Auditor Exploit Vectors & Vulnerability Checklist

- **Public Input Aliasing ($x' = x + r$):** Because Solidity `uint256` ($2^{256}$) exceeds the BN254 scalar prime $r$, recording raw nullifiers in EVM storage before enforcing canonical field bounds allows attackers to replay valid proofs using $x' = x + r$ ($x' \neq x$ in storage, yet $x' \equiv x \pmod{r}$ in circuit). Always enforce `require(pubSignals[i] < r)` at contract entry.
- **Unconstrained Private Witness ($w$):** In Circom, `<--` only populates witness values without generating R1CS constraints. Every private witness and intermediate signal assignment must be algebraically locked with `===` constraints.
- **Unconstrained Public Inputs & Index Mismatch:** Listing a signal in `{public [...]}` without using it in an R1CS constraint leaves it unbound on-chain. Smart contracts must also match Circom's exact flattened `[outputs..., public_inputs...]` ordering and assert equality against external transaction arguments (`recipient`, `fee`, `chainId`).

---

## 5. Notebook Lock

- **Core Concept:** Arithmetic circuits partition wires into public statement inputs ($x$), private witness inputs ($w$), and intermediate signals ($s$) satisfying $\mathcal{R}(x, w) = 1$, achieving succinct verification ($O(|x|)$) despite heavy prover witness load ($O(N)$).
- **Hacker's Takeaway:** Attackers exploit circuits when critical context variables are omitted from $x$, when private witness assignments (`<--`) lack algebraic constraints (`===`), or when verifier contracts fail to enforce canonical field bounds ($x_i < r$) allowing $x + r$ aliasing double-spends.
- **The Fix:** Explicitly expose all transaction-binding context parameters in `{public [...]}`, constrain every witness assignment with `===`, compress large public arrays via collision-resistant hashes, and enforce `pubSignals[i] < r` at the entry of every verifier smart contract.

## 6. Handwritten Notes Below
<img width="1119" height="1600" alt="Image 01" src="https://github.com/user-attachments/assets/e947957f-3c2b-4b00-8240-07cde0aff7b2" />
<img width="953" height="1361" alt="Image 02" src="https://github.com/user-attachments/assets/3da7285c-066a-43cd-8700-a7e09341ab1f" />
<img width="1120" height="1600" alt="Image 03" src="https://github.com/user-attachments/assets/414f967d-3807-47b0-98fc-6d8d7bc1d566" />
<img width="1121" height="1600" alt="Image 04" src="https://github.com/user-attachments/assets/c1b0d4a5-6654-4485-acf7-4f9141866524" />





