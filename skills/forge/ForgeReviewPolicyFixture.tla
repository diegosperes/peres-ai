------------------- MODULE ForgeReviewPolicyFixture -------------------
FixtureTasks == {"alpha", "beta", "gamma"}
FixtureTaskOutputs ==
    [t \in FixtureTasks |-> IF t = "alpha" THEN {"alpha-file"} ELSE {"shared-output"}]
FixturePrerequisites ==
    [t \in FixtureTasks |-> IF t = "gamma" THEN {"alpha"} ELSE {}]
=======================================================================
