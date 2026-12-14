# Principles General Guidance

- **KISS and YAGNI:** Is the design understandable and justified by present needs? Avoid recommending speculative extensibility.
- **DRY:** Distinguish duplicated knowledge that must change together from similar code serving separate responsibilities. Some duplication is reasonable.
- **SOLID and coupling:** Look for responsibilities and dependencies that make evidenced changes unnecessarily difficult or nonlocal. Direct dependencies can be appropriate; recommend interfaces or abstractions only when evidence supports them.
- **Readability and testability:** Consider whether maintainers can understand the code and practically exercise important behavior, including failures and boundaries.
