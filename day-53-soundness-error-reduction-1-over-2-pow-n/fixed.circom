pragma circom 2.1.6;

template FixedMultiRoundVerifier(n) {
    signal input prover_responses[n];
    signal input verifier_challenges[n];
    signal round_acc[n];

    // Round 0: Enforce binary challenge & response match 
    verifier_challenges[0] * (1 - verifier_challenges[0]) === 0;
    prover_responses[0] === verifier_challenges[0];
    round_acc[0] <== 1;

    // Rounds 1 to n-1: Enforce every single round strictly 
    for (var i = 1; i < n; i++) {
        verifier_challenges[i] * (1 - verifier_challenges[i]) === 0;
        prover_responses[i] === verifier_challenges[i];
        round_acc[i] <== round_acc[i - 1];
    }

    round_acc[n - 1] === 1;
}

component main {public [verifier_challenges]} = FixedMultiRoundVerifier(4);
