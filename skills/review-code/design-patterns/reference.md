---
name: review-code-design-patterns
description: Use when reviewing code design involving object collaboration, design patterns, or choices among implementation alternatives.
---

# Review Code Design Patterns

Assess design intent and evidenced consequences in context, not pattern counts or conformity to textbook shapes. A familiar pattern can be appropriate, flawed in its implementation, or unnecessary; its presence or absence alone is not a finding.

## Review approach

1. Identify the responsibilities, collaborations, current requirements, constraints, and existing design choices. Recognize language-native forms such as functions and closures as well as objects and classes.
2. Assess existing designs against their intent: examine behavior, lifecycle, ownership, and failure boundaries where relevant. Prioritize evidenced correctness and safety consequences over lower-impact design concerns.
3. For each potential finding, identify specific evidence and its consequence. Distinguish observed facts from assumptions: check whether a path is reachable and a behavior is required before asserting a defect. If material evidence is missing, investigate where possible; otherwise state the uncertainty rather than inventing reachability, requirements, or current impact.
4. Recommend a pattern only when a demonstrated need supports it. Compare it with a proportionate simpler alternative, explaining the relevant benefits, costs, and uncertainty. Consider existing facilities and current requirements before suggesting extensibility. Other patterns may be useful when evidence warrants them; no catalog is a checklist of required patterns.
5. Report selectively under the review's existing impact, confidence, and verdict policy. Coordinate with the [principles material](../principles/reference.md): report the same substantive issue once, with its evidence and consequence, rather than duplicating it under principle and pattern labels. Do not manufacture findings for sound designs.

## Recognition reference

Use the intent and collaboration, not names or implementation shape, to recognize these options:

### Creational

- **Factory Method:** a creator delegates a product-creation step to an overriding implementation.
- **Abstract Factory:** a factory creates related products from a compatible family.
- **Builder:** constructs a complex result incrementally, separating construction choices from the result.
- **Prototype:** creates an object by copying an existing configured instance.
- **Singleton:** controls construction and access to a single instance.

### Structural

- **Adapter:** translates an existing interface into the interface a client expects.
- **Bridge:** separates an abstraction from its implementation so each can vary independently.
- **Composite:** treats individual objects and recursive groups uniformly.
- **Decorator:** wraps an object with the same interface to add behavior.
- **Facade:** presents a simpler entry point to a subsystem.
- **Flyweight:** shares immutable intrinsic state across many contexts with separate external state.
- **Proxy:** stands in for another object to control access to it.

### Behavioral

- **Chain of Responsibility:** passes a request among handlers that can handle it or forward it.
- **Command:** represents a request as a value with executable behavior, enabling queuing, history, or reversal when supported.
- **Iterator:** traverses a collection through an interface without exposing its representation.
- **Mediator:** coordinates interactions between participants without direct participant-to-participant dependencies.
- **Memento:** captures state for later restoration without exposing its internal representation to the caretaker.
- **Observer:** notifies registered dependents of changes.
- **State:** delegates behavior to a current state that can change as the context transitions.
- **Strategy:** selects interchangeable behavior for a task independently of its caller.
- **Template Method:** fixes an algorithm's structure while allowing selected steps to vary.
- **Visitor:** adds operations over element types through dispatch to corresponding visitor operations.
