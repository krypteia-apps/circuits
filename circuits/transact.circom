pragma circom 2.1.6;

include "../node_modules/circomlib/circuits/poseidon.circom";
include "../node_modules/circomlib/circuits/bitify.circom";
include "../node_modules/circomlib/circuits/comparators.circom";

// Proves membership of a leaf in a Poseidon Merkle tree.
template MerkleRoot(levels) {
    signal input leaf;
    signal input pathElements[levels];
    signal input pathIndices[levels];
    signal output root;

    signal cur[levels + 1];
    signal left[levels];
    signal right[levels];
    component h[levels];
    cur[0] <== leaf;
    for (var i = 0; i < levels; i++) {
        pathIndices[i] * (1 - pathIndices[i]) === 0;
        left[i] <== cur[i] + pathIndices[i] * (pathElements[i] - cur[i]);
        right[i] <== pathElements[i] + pathIndices[i] * (cur[i] - pathElements[i]);
        h[i] = Poseidon(2);
        h[i].inputs[0] <== left[i];
        h[i].inputs[1] <== right[i];
        cur[i + 1] <== h[i].out;
    }
    root <== cur[levels];
}

// Spend one shielded note: release `publicAmount` and re-shield the change.
// note        = Poseidon(precommit, asset, amount), precommit = Poseidon(nullifier, secret)
// nullifierHash = Poseidon(nullifier)
template Transact(levels) {
    // public
    signal input root;
    signal input aspRoot;
    signal input nullifierHash;
    signal input outCommitment;
    signal input asset;
    signal input publicAmount;
    signal input extDataHash;

    // private
    signal input nullifier;
    signal input secret;
    signal input amount;
    signal input pathElements[levels];
    signal input pathIndices[levels];
    signal input aspPathElements[levels];
    signal input aspPathIndices[levels];
    signal input outNullifier;
    signal input outSecret;
    signal input outAmount;

    component pre = Poseidon(2);
    pre.inputs[0] <== nullifier;
    pre.inputs[1] <== secret;
    component note = Poseidon(3);
    note.inputs[0] <== pre.out;
    note.inputs[1] <== asset;
    note.inputs[2] <== amount;

    component nh = Poseidon(1);
    nh.inputs[0] <== nullifier;
    nh.out === nullifierHash;

    component tree = MerkleRoot(levels);
    tree.leaf <== note.out;
    for (var i = 0; i < levels; i++) {
        tree.pathElements[i] <== pathElements[i];
        tree.pathIndices[i] <== pathIndices[i];
    }
    tree.root === root;

    // Association set: the spent note must be approved by the ASP.
    component asp = MerkleRoot(levels);
    asp.leaf <== note.out;
    for (var i = 0; i < levels; i++) {
        asp.pathElements[i] <== aspPathElements[i];
        asp.pathIndices[i] <== aspPathIndices[i];
    }
    asp.root === aspRoot;

    // Range checks stop field wrap-around.
    component r1 = Num2Bits(248); r1.in <== amount;
    component r2 = Num2Bits(248); r2.in <== outAmount;
    component r3 = Num2Bits(248); r3.in <== publicAmount;
    amount === outAmount + publicAmount;

    component opre = Poseidon(2);
    opre.inputs[0] <== outNullifier;
    opre.inputs[1] <== outSecret;
    component onote = Poseidon(3);
    onote.inputs[0] <== opre.out;
    onote.inputs[1] <== asset;
    onote.inputs[2] <== outAmount;
    onote.out === outCommitment;

    // Bind recipient / relayer / fee / swap params.
    signal extSq;
    extSq <== extDataHash * extDataHash;
}

component main {public [root, aspRoot, nullifierHash, outCommitment, asset, publicAmount, extDataHash]} = Transact(20);
