---
description: Read when you write, plan or review a test.
---

# Testing

An example with the two rules that the test file generator points to. Your testing standard says more than this.

<a name="cases"></a>
## One test for each result that a caller can tell apart

Test one value that a rule accepts and one that it refuses. For a limit, test the value on each side of it. A third value on the same side proves nothing new.

<a name="one-owner"></a>
## Each rule is tested once, in the test file of the class that decides it

A model's validation is tested in the model's test file. The controller's test only shows what the visitor gets when the model refuses.
