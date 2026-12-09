# Code Smells and Refactoring Catalog

A local, attributed inventory of the 23 code smells and 66 refactoring techniques published in the Refactoring Guru catalog, with one-line summaries and links to each source page. It exists so review work can name and look up smells and techniques without web access.

**Source:** <https://refactoring.guru/refactoring/catalog>, with its index pages <https://refactoring.guru/refactoring/smells> and <https://refactoring.guru/refactoring/techniques>. Retrieved 2026-12-08. Version: n/a.

Names and category assignments are taken from the catalog's main body. One conflict exists: the catalog and smells main body list **Incomplete Library Class** under **Couplers**, while site navigation and the detail-page breadcrumb place it under **Other Smells**. This file follows the main body (Couplers).

## Attribution and usage

The summaries below are original paraphrases, not quotations or reproductions of article text. The source site's content is copyrighted; see the content usage policy at <https://refactoring.guru/content-usage-policy>. That policy requires that quoted text not form a substantial part of any article and limits use to at most 10 illustrations in total. This catalog reproduces no illustrations. The user asserts that the author authorized full use of the catalog; that assertion is recorded here as the user's claim and is not independently verified in this file.

## Code smells — 23

### Bloaters (5)

| Name | What it signals | Source |
| --- | --- | --- |
| Long Method | A method has grown excessively long. | <https://refactoring.guru/smells/long-method> |
| Large Class | A class has accumulated many fields, methods, or lines. | <https://refactoring.guru/smells/large-class> |
| Primitive Obsession | Primitive values and constants stand in for richer domain concepts. | <https://refactoring.guru/smells/primitive-obsession> |
| Long Parameter List | A method takes an unwieldy number of parameters. | <https://refactoring.guru/smells/long-parameter-list> |
| Data Clumps | The same groups of related variables recur in different places. | <https://refactoring.guru/smells/data-clumps> |

### Object-Orientation Abusers (4)

| Name | What it signals | Source |
| --- | --- | --- |
| Alternative Classes with Different Interfaces | Classes provide equivalent functions through differently named methods. | <https://refactoring.guru/smells/alternative-classes-with-different-interfaces> |
| Refused Bequest | A subclass needs only part of what it inherits. | <https://refactoring.guru/smells/refused-bequest> |
| Switch Statements | Complex switch or conditional sequences select behavior. | <https://refactoring.guru/smells/switch-statements> |
| Temporary Field | A field is populated and needed only under particular circumstances. | <https://refactoring.guru/smells/temporary-field> |

### Change Preventers (3)

| Name | What it signals | Source |
| --- | --- | --- |
| Divergent Change | Different kinds of change repeatedly affect unrelated methods of one class. | <https://refactoring.guru/smells/divergent-change> |
| Parallel Inheritance Hierarchies | Adding a subclass in one hierarchy requires a corresponding subclass in another. | <https://refactoring.guru/smells/parallel-inheritance-hierarchies> |
| Shotgun Surgery | One modification requires small changes across many classes. | <https://refactoring.guru/smells/shotgun-surgery> |

### Dispensables (6)

| Name | What it signals | Source |
| --- | --- | --- |
| Comments | Explanatory comments can mask code whose intent is unclear. | <https://refactoring.guru/smells/comments> |
| Duplicate Code | Similar fragments repeat the same work. | <https://refactoring.guru/smells/duplicate-code> |
| Data Class | A class mainly exposes stored data while other classes operate on it. | <https://refactoring.guru/smells/data-class> |
| Dead Code | Code elements remain although they are no longer used. | <https://refactoring.guru/smells/dead-code> |
| Lazy Class | A class contributes too little to justify its maintenance. | <https://refactoring.guru/smells/lazy-class> |
| Speculative Generality | Unused abstractions or parameters anticipate needs that have not materialized. | <https://refactoring.guru/smells/speculative-generality> |

### Couplers (5)

| Name | What it signals | Source |
| --- | --- | --- |
| Feature Envy | A method relies more on another object's data than its own. | <https://refactoring.guru/smells/feature-envy> |
| Inappropriate Intimacy | A class uses another class's internal fields or methods. | <https://refactoring.guru/smells/inappropriate-intimacy> |
| Incomplete Library Class | A library lacks needed functionality and may not be directly modifiable. | <https://refactoring.guru/smells/incomplete-library-class> |
| Message Chains | A client navigates a series of object calls and depends on their relationships. | <https://refactoring.guru/smells/message-chains> |
| Middle Man | A class chiefly forwards work to another class. | <https://refactoring.guru/smells/middle-man> |

## Refactoring techniques — 66

### Composing Methods (9)

| Name | What it does | Source |
| --- | --- | --- |
| Extract Method | Move a cohesive code fragment into a new method and call it. | <https://refactoring.guru/extract-method> |
| Inline Method | Replace calls to an unnecessary method with its body. | <https://refactoring.guru/inline-method> |
| Extract Variable | Name intermediate parts of a difficult expression. | <https://refactoring.guru/extract-variable> |
| Inline Temp | Replace references to a simple temporary variable with its expression. | <https://refactoring.guru/inline-temp> |
| Replace Temp with Query | Replace a stored expression result with calls to a query method. | <https://refactoring.guru/replace-temp-with-query> |
| Split Temporary Variable | Use distinct variables for unrelated intermediate values. | <https://refactoring.guru/split-temporary-variable> |
| Remove Assignments to Parameters | Use a local variable instead of reassigning an input parameter. | <https://refactoring.guru/remove-assignments-to-parameters> |
| Replace Method with Method Object | Move a tangled method into an object whose fields hold its working state. | <https://refactoring.guru/replace-method-with-method-object> |
| Substitute Algorithm | Replace a method's existing algorithm with another implementation. | <https://refactoring.guru/substitute-algorithm> |

### Moving Features between Objects (8)

| Name | What it does | Source |
| --- | --- | --- |
| Move Method | Relocate behavior to the class that uses its data most. | <https://refactoring.guru/move-method> |
| Move Field | Relocate a field to the class that uses it more. | <https://refactoring.guru/move-field> |
| Extract Class | Move a distinct responsibility and its data into a new class. | <https://refactoring.guru/extract-class> |
| Inline Class | Move an underused class's features into another class. | <https://refactoring.guru/inline-class> |
| Hide Delegate | Expose a forwarding method so clients need not navigate to a delegate. | <https://refactoring.guru/hide-delegate> |
| Remove Middle Man | Remove excessive forwarding methods and let clients call the delegate. | <https://refactoring.guru/remove-middle-man> |
| Introduce Foreign Method | Add missing utility behavior to a client method that accepts the utility object. | <https://refactoring.guru/introduce-foreign-method> |
| Introduce Local Extension | Add missing utility behavior through a subclass or wrapper. | <https://refactoring.guru/introduce-local-extension> |

### Organizing Data (15)

| Name | What it does | Source |
| --- | --- | --- |
| Change Value to Reference | Replace equivalent value instances with a shared reference object. | <https://refactoring.guru/change-value-to-reference> |
| Change Reference to Value | Turn a small, rarely changed reference object into a value object. | <https://refactoring.guru/change-reference-to-value> |
| Duplicate Observed Data | Separate domain data from presentation while synchronizing their copies. | <https://refactoring.guru/duplicate-observed-data> |
| Self Encapsulate Field | Access a private field through methods within its own class. | <https://refactoring.guru/self-encapsulate-field> |
| Replace Data Value with Object | Put a data value and its associated behavior into a dedicated object. | <https://refactoring.guru/replace-data-value-with-object> |
| Replace Array with Object | Replace an array of differently purposed elements with named object fields. | <https://refactoring.guru/replace-array-with-object> |
| Change Unidirectional Association to Bidirectional | Add a reverse association when both classes need access. | <https://refactoring.guru/change-unidirectional-association-to-bidirectional> |
| Change Bidirectional Association to Unidirectional | Remove an association direction that is not needed. | <https://refactoring.guru/change-bidirectional-association-to-unidirectional> |
| Encapsulate Field | Make a public field private and provide access methods. | <https://refactoring.guru/encapsulate-field> |
| Encapsulate Collection | Return a read-only collection view and control changes through methods. | <https://refactoring.guru/encapsulate-collection> |
| Replace Magic Number with Symbolic Constant | Give a meaningful numeric value a descriptive constant name. | <https://refactoring.guru/replace-magic-number-with-symbolic-constant> |
| Replace Type Code with Class | Represent non-behavioral coded values with instances of a type class. | <https://refactoring.guru/replace-type-code-with-class> |
| Replace Type Code with Subclasses | Represent behavior-selecting type values with subclasses and polymorphism. | <https://refactoring.guru/replace-type-code-with-subclasses> |
| Replace Type Code with State/Strategy | Replace behavior-selecting type codes with interchangeable state or strategy objects. | <https://refactoring.guru/replace-type-code-with-state-strategy> |
| Replace Subclass with Fields | Replace subclasses differing only by constant values with parent fields. | <https://refactoring.guru/replace-subclass-with-fields> |

### Simplifying Conditional Expressions (8)

| Name | What it does | Source |
| --- | --- | --- |
| Consolidate Conditional Expression | Combine conditions that produce the same action. | <https://refactoring.guru/consolidate-conditional-expression> |
| Consolidate Duplicate Conditional Fragments | Move code repeated in every branch outside the conditional. | <https://refactoring.guru/consolidate-duplicate-conditional-fragments> |
| Decompose Conditional | Extract a condition and its branches into clearly named methods. | <https://refactoring.guru/decompose-conditional> |
| Replace Conditional with Polymorphism | Move type-dependent branches into implementations of a shared method. | <https://refactoring.guru/replace-conditional-with-polymorphism> |
| Remove Control Flag | Replace a Boolean control flag with direct flow-control statements. | <https://refactoring.guru/remove-control-flag> |
| Replace Nested Conditional with Guard Clauses | Handle exceptional cases early to flatten the normal path. | <https://refactoring.guru/replace-nested-conditional-with-guard-clauses> |
| Introduce Null Object | Substitute an object with default behavior for repeated null handling. | <https://refactoring.guru/introduce-null-object> |
| Introduce Assertion | Make assumptions required for correct operation explicit with checks. | <https://refactoring.guru/introduce-assertion> |

### Simplifying Method Calls (14)

| Name | What it does | Source |
| --- | --- | --- |
| Add Parameter | Pass additional data needed by a method. | <https://refactoring.guru/add-parameter> |
| Remove Parameter | Remove an unused method parameter. | <https://refactoring.guru/remove-parameter> |
| Rename Method | Give a method a name that better describes its behavior. | <https://refactoring.guru/rename-method> |
| Separate Query from Modifier | Separate retrieving a value from changing observable state. | <https://refactoring.guru/separate-query-from-modifier> |
| Parameterize Method | Combine similar methods using a parameter for their differences. | <https://refactoring.guru/parameterize-method> |
| Introduce Parameter Object | Replace recurring groups of parameters with an object. | <https://refactoring.guru/introduce-parameter-object> |
| Preserve Whole Object | Pass an object instead of several values obtained from it. | <https://refactoring.guru/preserve-whole-object> |
| Remove Setting Method | Remove a setter when a field should not change after creation. | <https://refactoring.guru/remove-setting-method> |
| Replace Parameter with Explicit Methods | Split parameter-selected behaviors into separately named methods. | <https://refactoring.guru/replace-parameter-with-explicit-methods> |
| Replace Parameter with Method Call | Obtain a value inside the method rather than passing a query result. | <https://refactoring.guru/replace-parameter-with-method-call> |
| Hide Method | Restrict a method's visibility when outside callers do not need it. | <https://refactoring.guru/hide-method> |
| Replace Constructor with Factory Method | Replace constructor calls with a method that controls object creation. | <https://refactoring.guru/replace-constructor-with-factory-method> |
| Replace Error Code with Exception | Signal an error by throwing an exception instead of returning a special code. | <https://refactoring.guru/replace-error-code-with-exception> |
| Replace Exception with Test | Use a condition for a predictable case instead of exception handling. | <https://refactoring.guru/replace-exception-with-test> |

### Dealing with Generalization (12)

| Name | What it does | Source |
| --- | --- | --- |
| Pull Up Field | Move equivalent subclass fields into their superclass. | <https://refactoring.guru/pull-up-field> |
| Pull Up Method | Consolidate similar subclass methods in the superclass. | <https://refactoring.guru/pull-up-method> |
| Pull Up Constructor Body | Move common subclass-constructor code into a superclass constructor. | <https://refactoring.guru/pull-up-constructor-body> |
| Push Down Field | Move a superclass field into the subclasses that need it. | <https://refactoring.guru/push-down-field> |
| Push Down Method | Move superclass behavior into the subclasses that use it. | <https://refactoring.guru/push-down-method> |
| Extract Subclass | Move special-case features into a new subclass. | <https://refactoring.guru/extract-subclass> |
| Extract Superclass | Create a shared superclass for common fields and behavior. | <https://refactoring.guru/extract-superclass> |
| Extract Interface | Isolate shared operations in a separate interface. | <https://refactoring.guru/extract-interface> |
| Collapse Hierarchy | Merge a superclass and subclass that have become nearly identical. | <https://refactoring.guru/collapse-hierarchy> |
| Form Template Method | Put shared algorithm structure in a superclass and varying steps in subclasses. | <https://refactoring.guru/form-template-method> |
| Replace Inheritance with Delegation | Replace unsuitable inheritance with a contained helper and forwarding methods. | <https://refactoring.guru/replace-inheritance-with-delegation> |
| Replace Delegation with Inheritance | Replace delegation to an entire class interface with inheritance. | <https://refactoring.guru/replace-delegation-with-inheritance> |

## Using this catalog in review

- A smell name is a prompt to investigate, never an automatic defect. Require concrete before/after consequences before reporting one.
- Check whether duplication or a shared abstraction reflects shared knowledge or mere coincidence. Do not merge independent policies that only happen to look alike.
- Prefer the smallest behavior-preserving change. Preserve evaluation order, error semantics, and observable behavior. Require tests or characterization before and after where available.
- Choose techniques by context and trade-offs, not by name. Explicitly reject techniques that need machinery the codebase or problem does not justify, such as a hierarchy or extra indirection for a small fixed conditional.
- Adapt object-oriented techniques to the project's own idioms and say when a technique does not translate. Identify when a technique would change behavior.
- Report uncertainty and unverified source claims. Do not assert catalog guarantees that are not established.
- Deduplicate: one finding per underlying problem, not one per label.
