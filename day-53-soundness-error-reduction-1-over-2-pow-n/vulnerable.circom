pragma circom 2.1.6;

template VulnerableMultiRoundVerifier(n) {
    signal input prover_responses[n];
    signal input verifier_challenges[n];
    signal round_acc[n];

    // Round 0 checked
    verifier_challenges[0] * (1 - verifier_challenges[0]) === 0;
    prover_responses[0] === verifier_challenges[0];
    round_acc[0] <== 1;


    // VULNERABILITY: Loop assigns signals (<--) without enforcing constraints (===)
    // Rounds 1 to n-1 are truncated/unconstrained!
    for (var i = 1; i < n; i++) {
        verifier_challenges[i] * (1 - verifier_challenges[i]) === 0;
        round_acc[i] <-- (prover_responses[i] == verifier_challenges[i]) ? 1 : 0;

    }

   // Only Round 0 accumulator is bound to final check!
   round_acc[0] === 1;


}

component main {public [verifier_challenges]} = VulnerableMultiRoundVerifier(4);



