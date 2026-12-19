--------------------- MODULE ForgeReviewPolicy ---------------------
EXTENDS FiniteSets, ForgeReviewPolicyFixture

CONSTANTS Architects, Engineers, Tasks, Outputs, TaskOutputs, Prerequisites

NoWorker == "no worker"
ASSUME /\ IsFiniteSet(Architects) /\ IsFiniteSet(Engineers)
       /\ IsFiniteSet(Tasks) /\ IsFiniteSet(Outputs)
       /\ NoWorker \notin (Architects \cup Engineers)
       /\ TaskOutputs \in [Tasks -> SUBSET Outputs]
       /\ Prerequisites \in [Tasks -> SUBSET Tasks]
       /\ \A t \in Tasks :
             /\ t \notin Prerequisites[t]
             /\ \A p \in Prerequisites[t] : Prerequisites[p] \subseteq Prerequisites[t]

ArchitectureKinds == {"findings", "plan"}
Integration == "integration-review"
BuildPhases == {"implementation", Integration, "complete"}
Phases == {"uninvoked", "intent"} \cup ArchitectureKinds \cup BuildPhases
ReviewStages == ArchitectureKinds \cup {Integration}
ReviewOutcomes == {"review", "approved", "escalate"}

VARIABLES phase, blocked, reviewOutcome, architecture, work, integrationReviewer
vars == <<phase, blocked, reviewOutcome, architecture, work, integrationReviewer>>
Control == <<phase, blocked, reviewOutcome>>
ImplementationState == <<work, integrationReviewer>>
WorkerState == <<architecture, ImplementationState>>

NewDraft(a) == [author |-> a, reviewer |-> NoWorker]
WorkItem(s, e) == [status |-> s, owner |-> e]
WithStatus(status) == {t \in Tasks : work[t].status = status}
Active == WithStatus("active")
Finished == WithStatus("done")
AllDone == Finished = Tasks
ImplementationDone == phase = "implementation" /\ AllDone
DependenciesMet(t) == Prerequisites[t] \subseteq Finished
Implementers == {work[t].owner : t \in Tasks} \ {NoWorker}
Awaiting(stage) == reviewOutcome[stage] = "review"
InReview(stage) == phase = stage /\ Awaiting(stage)
Apart(t, e, other) == e # work[other].owner /\ TaskOutputs[t] \cap TaskOutputs[other] = {}

CurrentReviewStages == (ReviewStages \cap {phase}) \cup
    (IF phase = "implementation" /\ integrationReviewer # NoWorker THEN {Integration} ELSE {})

BlockContext == phase # "uninvoked" /\ CurrentReviewStages = {}
Terminal == blocked \/ phase = "complete" \/
    (\E stage \in ReviewStages : reviewOutcome[stage] = "escalate")

Init ==
    /\ phase = "uninvoked"
    /\ blocked = FALSE
    /\ reviewOutcome = [stage \in ReviewStages |-> "review"]
    /\ architecture = [k \in ArchitectureKinds |-> NewDraft(NoWorker)]
    /\ work = [t \in Tasks |-> WorkItem("pending", NoWorker)]
    /\ integrationReviewer = NoWorker

Move(from, to) ==
    /\ phase = from /\ phase' = to
    /\ UNCHANGED <<blocked, reviewOutcome, WorkerState>>

InvokeForge == Move("uninvoked", "intent")
ClarifyIntent == Move("intent", "findings")

SubmitArchitecture(k, author) ==
    LET draft == architecture[k] IN
    /\ InReview(k)
    /\ draft.author = NoWorker \/ (draft.reviewer # NoWorker /\ author = draft.author)
    /\ architecture' = [architecture EXCEPT ![k] = NewDraft(author)]
    /\ UNCHANGED <<Control, ImplementationState>>

ReviewArchitecture(k) ==
    LET draft == architecture[k] IN
    /\ draft.author # NoWorker /\ draft.reviewer = NoWorker
    /\ \E r \in Architects \ {draft.author} : architecture' = [architecture EXCEPT ![k].reviewer = r]
    /\ UNCHANGED ImplementationState

SetTaskStatus(affected, status) ==
    work' = [t \in Tasks |-> IF t \in affected THEN WorkItem(status, work[t].owner) ELSE work[t]]

ReviewIntegration(outcome) ==
    /\ integrationReviewer' \in Engineers \ Implementers
    /\ IF outcome = "approved" THEN UNCHANGED work
       ELSE \E affected \in (SUBSET Tasks) \ {{}} : SetTaskStatus(affected, "redo")
    /\ UNCHANGED architecture

SetOutcome(s, outcome) == reviewOutcome' = [reviewOutcome EXCEPT ![s] = outcome]

Review(s, outcome) ==
    /\ outcome \in ReviewOutcomes \ {"escalate"}
    /\ InReview(s) /\ SetOutcome(s, outcome)
    /\ phase' = IF outcome = "approved"
                THEN CASE s = "findings" -> "plan" [] s = "plan" -> "implementation"
                       [] OTHER -> "complete"
                ELSE IF s = Integration THEN "implementation" ELSE phase
    /\ IF s = Integration THEN ReviewIntegration(outcome) ELSE ReviewArchitecture(s)
    /\ UNCHANGED blocked

TaskStep(t) ==
    LET item == work[t]
    IN /\ phase = "implementation"
       /\ \/ /\ DependenciesMet(t)
             /\ \E e \in Engineers :
                  /\ item.status = "pending" \/ (item.status = "redo" /\ e = item.owner)
                  /\ \A other \in Active : Apart(t, e, other)
                  /\ work' = [work EXCEPT ![t] = WorkItem("active", e)]
          \/ /\ t \in Active /\ item.owner \in Engineers /\ SetTaskStatus({t}, "done")
          \/ /\ item.status \in {"pending", "redo", "active"} /\ SetTaskStatus({t}, "blocked")
       /\ UNCHANGED <<Control, architecture, integrationReviewer>>

RequestIntegrationReview ==
    /\ ImplementationDone /\ Awaiting(Integration)
    /\ phase' = Integration /\ integrationReviewer' = NoWorker
    /\ UNCHANGED <<blocked, reviewOutcome, architecture, work>>

Block ==
    /\ BlockContext
    /\ blocked' = TRUE
    /\ UNCHANGED <<phase, reviewOutcome, WorkerState>>

EscalateReview(stage) ==
    /\ stage \in CurrentReviewStages /\ Awaiting(stage)
    /\ SetOutcome(stage, "escalate")
    /\ UNCHANGED <<phase, blocked, WorkerState>>

Next ==
    /\ ~Terminal
    /\ \/ InvokeForge
       \/ ClarifyIntent
       \/ \E k \in ArchitectureKinds, a \in Architects : SubmitArchitecture(k, a)
       \/ \E s \in ReviewStages, o \in ReviewOutcomes \ {"escalate"} : Review(s, o)
       \/ \E t \in Tasks : TaskStep(t)
       \/ RequestIntegrationReview
       \/ \E stage \in ReviewStages : EscalateReview(stage)
       \/ Block

Spec == Init /\ [][Next]_vars

TypeOK ==
    /\ phase \in Phases
    /\ blocked \in BOOLEAN
    /\ reviewOutcome \in [ReviewStages -> ReviewOutcomes]
    /\ architecture \in [ArchitectureKinds ->
          [author : Architects \cup {NoWorker},
           reviewer : Architects \cup {NoWorker}]]
    /\ work \in [Tasks ->
          [status : {"pending", "active", "done", "redo", "blocked"},
           owner : Engineers \cup {NoWorker}]]
    /\ integrationReviewer \in Engineers \cup {NoWorker}

IndependentReview ==
    /\ \A k \in ArchitectureKinds :
          LET artifact == architecture[k] IN
              /\ reviewOutcome[k] = "approved" => artifact.reviewer # NoWorker
              /\ artifact.reviewer # NoWorker =>
                   /\ artifact.author \in Architects
                   /\ artifact.reviewer # artifact.author
    /\ integrationReviewer \notin Implementers
    /\ reviewOutcome[Integration] = "approved" => integrationReviewer # NoWorker

Progression ==
    /\ blocked => BlockContext
    /\ (reviewOutcome["findings"] = "approved") <=> (phase \in ({"plan"} \cup BuildPhases))
    /\ (reviewOutcome["plan"] = "approved") <=> (phase \in BuildPhases)
    /\ (reviewOutcome[Integration] = "approved") <=> (phase = "complete")
    /\ phase \in {"uninvoked", "intent"} => architecture["findings"].author = NoWorker
    /\ phase \in {"uninvoked", "intent", "findings"} =>
         architecture["plan"].author = NoWorker
    /\ phase \notin BuildPhases => (WithStatus("pending") = Tasks /\ integrationReviewer = NoWorker)
    /\ phase \in {Integration, "complete"} => AllDone

ReviewCanEscalate == ~Terminal => \A s \in CurrentReviewStages : ENABLED EscalateReview(s)

ExclusiveOwnership ==
    /\ \A t \in WithStatus("pending") : work[t].owner = NoWorker
    /\ \A t \in (Active \cup Finished \cup WithStatus("redo")) : work[t].owner \in Engineers
    /\ \A t \in Active :
         /\ DependenciesMet(t)
         /\ \A other \in Active \ {t} : Apart(t, work[t].owner, other)

ChangesTo(old, new, value) == old # value /\ new = value

Resubmission ==
    /\ \A k \in ArchitectureKinds :
         LET old == architecture[k]
             new == architecture'[k]
         IN /\ old.author # NoWorker => new.author = old.author
            /\ old # new =>
                 /\ InReview(k)
                 /\ IF new.reviewer = NoWorker
                    THEN (old.author = NoWorker \/ old.reviewer # NoWorker) /\ new.author # NoWorker
                    ELSE old.author # NoWorker /\ old.reviewer = NoWorker
            /\ ChangesTo(reviewOutcome[k], reviewOutcome'[k], "approved") =>
                 /\ old.reviewer = NoWorker /\ old.author # NoWorker /\ new.reviewer # NoWorker
    /\ \A t \in Tasks :
         LET old == work[t]
             new == work'[t]
         IN /\ old.owner # NoWorker => new.owner = old.owner
            /\ ChangesTo(old.status, new.status, "active") => old.status \in {"pending", "redo"}
            /\ ChangesTo(old.status, new.status, "done") => t \in Active
            /\ ChangesTo(old.status, new.status, "redo") => (phase = Integration /\ t \in Finished)
    /\ ChangesTo(phase, phase', Integration) => ImplementationDone
    /\ ChangesTo(phase, phase', "complete") =>
         (phase = Integration /\ reviewOutcome'[Integration] = "approved")

ResubmissionSafety == [][Resubmission]_vars

EscalationInterrupt ==
    \A stage \in ReviewStages :
        ChangesTo(reviewOutcome[stage], reviewOutcome'[stage], "escalate") =>
            /\ stage \in CurrentReviewStages /\ Awaiting(stage)
            /\ UNCHANGED <<phase, blocked, WorkerState>>
            /\ \A other \in ReviewStages \ {stage} : reviewOutcome'[other] = reviewOutcome[other]

EscalationSafety == [][EscalationInterrupt]_vars
TerminalStability == [][~Terminal]_vars
====================================================================
