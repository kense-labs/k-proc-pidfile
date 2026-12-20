---- MODULE Contract ----
\* sync: 689435a87c8d154c6527218982c4e11ee0b9135b
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@689435a
\* anchor accepted: verification/model.k:5@689435a
\* anchor post: verification/model.k:5@689435a
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {3,4,5,8,13,14,15}
Observed == {3,4,5,8,13,14,15}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@689435a
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
