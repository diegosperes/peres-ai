--------------------- MODULE ForgeReviewPolicy ---------------------
EXTENDS Naturals, FiniteSets, TLC


Phases == {"Search", "Plan", "Build"}
Controls == {"start", "review", "complete", "escalated"}
MaxAttempts == 5

VARIABLES phase, control, attempts, accepted, lastEvent
vars == <<phase, control, attempts, accepted, lastEvent>>

Prior(p) ==
    CASE p = "Search" -> {}
      [] p = "Plan"   -> {"Search"}
      [] p = "Build"  -> {"Search", "Plan"}

Init ==
    /\ phase = "Search"
    /\ control = "start"
    /\ attempts = [p \in Phases |-> 0]
    /\ accepted = {}
    /\ lastEvent = "init"

Start ==
    /\ control = "start"
    /\ attempts[phase] < MaxAttempts
    /\ attempts' = [attempts EXCEPT ![phase] = @ + 1]
    /\ control' = "review"
    /\ lastEvent' = "start"
    /\ UNCHANGED <<phase, accepted>>

Accept ==
    /\ control = "review"
    /\ accepted' = accepted \cup {phase}
    /\ IF phase = "Build"
          THEN /\ control' = "complete"
               /\ UNCHANGED phase
          ELSE /\ control' = "start"
               /\ phase' = IF phase = "Search" THEN "Plan" ELSE "Build"
    /\ lastEvent' = "accept"
    /\ UNCHANGED attempts

Fail ==
    /\ control = "review"
    /\ control' = IF attempts[phase] = MaxAttempts
                     THEN "escalated" ELSE "start"
    /\ lastEvent' = "fail"
    /\ UNCHANGED <<phase, attempts, accepted>>

Next == Start \/ Accept \/ Fail

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

TypeOK ==
    /\ phase \in Phases
    /\ control \in Controls
    /\ attempts \in [Phases -> 0..MaxAttempts]
    /\ accepted \subseteq Phases
    /\ lastEvent \in {"init", "start", "accept", "fail"}

AttemptBounds == \A p \in Phases : attempts[p] \in 0..MaxAttempts

Progression ==
    /\ IF control = "complete"
          THEN /\ phase = "Build"
               /\ accepted = Phases
          ELSE accepted = Prior(phase)
    /\ \A p \in Prior(phase) : attempts[p] \in 1..MaxAttempts
    /\ \A p \in (Phases \ (Prior(phase) \cup {phase})) :
           attempts[p] = 0
    /\ control = "review" => attempts[phase] \in 1..MaxAttempts
    /\ control = "start" => attempts[phase] < MaxAttempts

FailureOnlyEscalation ==
    control = "escalated" =>
        /\ lastEvent = "fail"
        /\ attempts[phase] = MaxAttempts

Terminal == control \in {"complete", "escalated"}
NonterminalHasNext == ~Terminal => ENABLED Next
TerminalStability == [][~Terminal]_vars
ConditionalLiveness == <>Terminal

NeverEscalates == control # "escalated"
====================================================================
