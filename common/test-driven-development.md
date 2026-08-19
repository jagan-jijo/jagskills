---
name: test-driven-development
description: "Use when implementing any feature or bugfix, before writing implementation code. Enforces RED-GREEN-REFACTOR cycle."
---

# Test-Driven Development (TDD)

## Overview

Write the test first. Watch it fail. Write minimal code to pass. Refactor.

**Core principle:** If you didn't watch the test fail, you don't know if it tests the right thing.

## The Iron Law

```
NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST
```

Write code before the test? Delete it. Start over.

## Framework Pattern (EDIT for your project)

This project uses **pytest** with these conventions:
- Class-based test organization: `class Test{ModuleName}:`
- Async tests: `@pytest.mark.asyncio` + `pytest-asyncio`
- Parametrized tests: `@pytest.mark.parametrize`
- Fixtures use: `@pytest.fixture` or `@pytest_asyncio.fixture`
- Mock external APIs: `@patch()` from `unittest.mock`
- Database mocking: `MagicMock()` or test fixtures

## RED - Write Failing Test

```python
class TestFeatureExtraction:
    def test_extract_ip_from_text(self):
        data = {"description": "Connection from 192.168.1.1"}
        result, error = extractor.extract(data)
        assert error is None
        assert any(i["type"] == "ip" and i["value"] == "192.168.1.1" for i in result)
```

## Verify RED - Watch It Fail

```bash
pytest tests/test_feature.py::TestFeatureExtraction::test_extract_ip_from_text -v
```

Expected: FAIL — either `extractor` not defined or function not yet implemented.

## GREEN - Write Minimal Code

```python
class Extractor:
    def extract(self, data):
        import re
        ip_pattern = r'\b(?:\d{1,3}\.){3}\d{1,3}\b'
        matches = re.findall(ip_pattern, data.get("description", ""))
        return [{"type": "ip", "value": m} for m in matches], None
```

## Verify GREEN

```bash
pytest tests/test_feature.py::TestFeatureExtraction::test_extract_ip_from_text -v
```

Expected: PASS

## REFACTOR - Clean Up

Extract shared logic, improve names, remove duplication. Keep tests green.

## Repeat

Next failing test for next feature/behavior.

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "Too simple to test" | Simple code breaks. Test takes 30 seconds. |
| "I'll test after" | Tests passing immediately prove nothing. |
| "Tests after achieve same goals" | Tests-after = "what does this do?" Tests-first = "what should this do?" |
| "Deleting X hours is wasteful" | Sunk cost fallacy. Keeping unverified code is technical debt. |
| "TDD will slow me down" | TDD is faster than debugging. |

## Red Flags - STOP and Start Over

- Code written before test
- Test passes immediately (didn't watch it fail first)
- "Keep as reference" or "adapt existing code"
- "I'll write tests later"
- Mocking everything instead of testing real behavior
