# Propositional and predicate logic, step by step <!-- lp:title -->

Small results chosen to exercise the common proof moves: introducing
hypotheses, case analysis, intermediate claims, witnesses and term proofs. <!-- lp:intro -->

## Theorem 1 (`imp_trans`) <!-- lp:d1 -->

Implication is transitive. <!-- lp:d1.doc -->

**Statement.** Let $p\,q\,r : \mathrm{Prop}$. Then $(p \to q) \to (q \to r) \to p \to r$. <!-- lp:d1.stmt -->

**Proof.** <!-- lp:d1.proof -->

- Assume $p \to q$ (`hpq`), $q \to r$ (`hqr`) and $p$ (`hp`). It remains to show $r$. <!-- lp:s1 -->
- Apply `hqr`. It remains to show $q$. <!-- lp:s2 -->
- Apply `hpq`. It remains to show $p$. <!-- lp:s3 -->
- This is exactly `hp`. <!-- lp:s4 -->

∎ <!-- lp:d1.qed -->

## Theorem 2 (`or_swap`) <!-- lp:d2 -->

Disjunction is commutative. <!-- lp:d2.doc -->

**Statement.** Let $p\,q : \mathrm{Prop}$. Assume $p \lor q$ (`h`). Then $q \lor p$. <!-- lp:d2.stmt -->

**Proof.** <!-- lp:d2.proof -->

- Consider the cases of `h`. <!-- lp:s5 -->
  - **Case** `inl`. Here $p$ (`hp`). We must show $q \lor p$. <!-- lp:s6 -->
    - We prove the right alternative. It remains to show $p$. <!-- lp:s7 -->
    - This is exactly `hp`. <!-- lp:s8 -->
  - **Case** `inr`. Here $q$ (`hq`). We must show $q \lor p$. <!-- lp:s9 -->
    - We prove the left alternative. It remains to show $q$. <!-- lp:s10 -->
    - This is exactly `hq`. <!-- lp:s11 -->

∎ <!-- lp:d2.qed -->

## Theorem 3 (`absurd_elim`) <!-- lp:d3 -->

From a contradiction, anything follows. <!-- lp:d3.doc -->

**Statement.** Let $p\,q : \mathrm{Prop}$. Assume $p$ (`hp`) and $\neg{}p$ (`hnp`). Then $q$. <!-- lp:d3.stmt -->

**Proof.** <!-- lp:d3.proof -->

- It suffices to derive a contradiction (`exfalso`). <!-- lp:s12 -->
- This is exactly `hnp hp`. <!-- lp:s13 -->

∎ <!-- lp:d3.qed -->

## Theorem 4 (`and_imp_elim`) <!-- lp:d4 -->

Modus ponens under a conjunction, via an intermediate claim. <!-- lp:d4.doc -->

**Statement.** Let $p\,q\,r : \mathrm{Prop}$. Assume $p \land (p \to q) \land (q \to r)$ (`h`). Then $r$. <!-- lp:d4.stmt -->

**Proof.** <!-- lp:d4.proof -->

- Decompose `h`. We now have $p$ (`hp`), $p \to q$ (`hpq`) and $q \to r$ (`hqr`). <!-- lp:s14 -->
- We claim $q$ (`hq`), by `hpq hp`. <!-- lp:s15 -->
- We claim $r$ (`hr`): <!-- lp:s16 -->
  - Apply `hqr`. It remains to show $q$. <!-- lp:s17 -->
  - This is exactly `hq`. <!-- lp:s18 -->
- This is exactly `hr`. <!-- lp:s19 -->

∎ <!-- lp:d4.qed -->

## Theorem 5 (`forall_to_exists`) <!-- lp:d5 -->

A universal statement gives an existential one over the naturals. <!-- lp:d5.doc -->

**Statement.** Let $P : \mathbb{N} \to \mathrm{Prop}$. Assume $\forall (n : \mathbb{N}), P\,n$ (`h`). Then $\exists n, P\,n$. <!-- lp:d5.stmt -->

**Proof.** <!-- lp:d5.proof -->

- Take the witness $0$. It remains to show $P\,0$. <!-- lp:s20 -->
- This is exactly `h 0`. <!-- lp:s21 -->

∎ <!-- lp:d5.qed -->

## Theorem 6 (`and_swap_term`) <!-- lp:d6 -->

The same fact as `and_swap`, written as a proof term. <!-- lp:d6.doc -->

**Statement.** Let $p\,q : \mathrm{Prop}$. Assume $p \land q$ (`h`). Then $q \land p$. <!-- lp:d6.stmt -->

**Proof.** <!-- lp:d6.proof -->

- The proof is the term `⟨h.2, h.1⟩`. <!-- lp:d6.term -->

∎ <!-- lp:d6.qed -->

## Theorem 7 (`two_mul_eq`) <!-- lp:d7 -->

Doubling is the same as adding a number to itself. <!-- lp:d7.doc -->

**Statement.** Let $n : \mathbb{N}$. Then $2 \cdot n = n + n$. <!-- lp:d7.stmt -->

**Proof.** <!-- lp:d7.proof -->

- This follows by linear arithmetic over the integers and natural numbers (`omega`). <!-- lp:s22 -->

∎ <!-- lp:d7.qed -->

## Example 8 (`example`) <!-- lp:d8 -->

**Statement.** Let $a\,b : \mathbb{N}$. Assume $a \le b$ (`h`). Then $a < b + 1$. <!-- lp:d8.stmt -->

**Proof.** <!-- lp:d8.proof -->

- This follows by linear arithmetic over the integers and natural numbers (`omega`). <!-- lp:s23 -->

∎ <!-- lp:d8.qed -->

<!-- leanpaper-map: eNp9VU1v3DYQ/Suse7Eb26FISpSMpkCBokAPLQK0xwU2Q2roVauvFbV2jCT/vUNKWq9jrQ+LJd8bkm/eDKkvFzVCe3HHLt7f/LBpf2Qfh67vfDVWXQs1g7Zk/YBlZWFEVnf3lb1mfsSemaf4v2k37d8N1DUb0B/q0TO76zy2bOwYfsbBVh7ZuENmu6bpWtqs6xxrugf0d6xqx6ErD7Zq7zft7qnvKNCjv2YWaBWQgCdf0ZTicGhIRRBha6gaAh+rsUVP4VFkCJg297eb9uZ90PX+5ob90fR1EE/psMqzcYA2JPeAtywE0YHdgA2rmn4bOXbZsz0b2F004or+CdgcRFIItr9aRpf7ZTQcsWMYLf5A9mxaNiXIdv2e7fYD/QcM+r5+CvOTSb8PE/wMdoxRk/bfKv/vobWL9uDgYYTX4rth6x+hn6Qvwi93NIyahMiD9Du2X2b9s8LgtGe74OYuzL+S5po0sA+/hCljQ3W/G6fhs74pjjLaH+NqdC/D9ksavw9dw4DkkxlAnRTyuaaiPY07KjxzXV13j/5lSmD8YSi3WFfN92n1Ia8waMNoc+AcbD+ld8wKPzuofXdiKgU/G/snNZ1nfdciFfzQljhM+ha3r9lDBaRwpfG+k9mW29A6zzqH1QLoV10UsZMuCgmcNE5nRqjaQGvMd/11aJHr2DQBKUJgLNcOHjBUYc4+dlr/TAwvd/2u+U5LdRwPi0m/kjPUaoOnZ8BT22GD7cjuCQo3jsIruv/tWBFNRjK60UO86C2Mh4Hcf+mU6wirt2O3jQvpnn0kbX/BuFhwYlqwh3NGZfjI2qsFkDNwWuW4Ez9RHyaT/H9IiocGmQsEePYpFCvck0/0dgzVSOIDDPOTFAr9urghfhvflrOXS7+4XDperqBort2toLrdJlPdjje7O5g6NH94khahQUxZBhRYe2hM8LNj1eixdi+VjY/dtjnUW9yzy3ayMUgQ7Cey5wP93p3a1DV4D+Fk8oheQ2SXwMyyKmYCUXummLmKs5+Jf8eSV1tcXLMLU3f2P08fjC8XYzXWGD4dWSlMmnJjE2VDTHz2AqG1yXIHQiXOBKJMAorScKuUKHJnJ/S27GxgbKITrYtM2qKYGT82Y6ByUGmaCQ2glkWxcGsb+niMLAuRCceTNM8iKuI+UkgsaEXGy4jKKJRbLbJCgBRRqFcBFWh0gpBwzOV85h7L1RTEOrokxm2RZ7LUWoh0ZpbEJC8yCwBWSJip84mlAVXoQJkMnVIqollAncipBpqTgTyiOqCF5MidzDOup8TytcR8EdA0L9C4lHxIptiER9gYqVCrwrkZjvZqSNIELJe5drPuc+bIdXQxR4NItLWAtnQzs5jDSyBY2bQUOFNvVD0WwWktM545YfhU9iQeD0lhFSCkRZbOO52Tq9bRRa7TXGEJKDDhM7PIRRQJ6ExmiSpm6g250zmpktR8MkU7y02nhgGhhclAQTLBschlZrO0cMblHCZYrzZ1kq+VyCexzmAADZQoZLkkcM6KdB1drChclkuZyNSinpmjFVorbo1M3dzx6RtWiNhomQIyznCjpiVexEbLLPWlyrRLDJ93Oic3W0cXuTnKtFAylaVNZmaRmzosLYLMhZUzdVYuceGTEB8sultGyKzgppipc9r0OrpoS3hqoHBKqELMzKLNuQxFrrBIQc7UG1bGS1AYroyDMuHz5dRndeXr6PF05YykKiepmO3P3zpdrp6er57+7dv/qZGMxw== -->
