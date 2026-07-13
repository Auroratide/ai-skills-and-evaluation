# AI Skills and Evaluation

This is a collection of skills and an approach to evaluate their quality.

Basically, what if you could Test Driven Development claude skills?

## Testing Approach

When we write software, we need to prove the software works. Skills _are software_. Therefore, we need to prove the skills do what they're supposed to do. But how do you do that?

I'm sure thounsands of developers have come up with clever ways to verify skill quality, but to help me learn I tend to like doing things myself.

The approach I took is:

1. Write a skill in the `skills` folder.
2. Create a folder for the skill in the `tests` folder, the contents of which are individual tests.
3. Each test has three things: a Template (the starting state of a microproject), a Prompt (a text prompt that ought to invoke the skill), and a Rubric (the way the output will be graded for quality).

First, run the test _without_ the skill:

```
./test.sh skill-name/test-name --ablate
```

If it fails, then that means the skill will help do something.

Then, run the test _with_ the skill:

```
./test.sh skill-name/test-name
```

Claude checks the output against the rubric and returns whether it passes, thereby proving that the skill provided value.

## Pros and Cons

**Pros**:

- The tests are **repeatable**. You can run it over and over again, starting with the fresh template. This allows you to make tweaks to the skill and observe the effect on the output.
- Docker is used to **isolate** runs of the test. This prevents Claude from accessing any files it shouldn't access, creating artifacts on your system it shouldn't create, or making calls over the internet.
- This also tests **invokability**, that is Claude's ability to discern whether to invoke the tool or not.

**Cons** (or, things to still improve):

- Tests take super long to run. We like to shorten the feedback cycle, but to test a skill we sort of have to let Claude do whatever it wants to do, and that takes time (and tokens).
- Tests are flakey. I mean, sometimes the model just simply decides not to run the skill, or it does and it did it wrong, just not all the time. I haven't figured out a good way around this yet.
- At the moment, the rubric is included in the container. Even though the rubric is not in the workspace, technically the LLM can find it and cheat.
- It's a bit harder to test skills that tell Claude to ask the internet for things, due to the isolation.
- It requires injecting authentication details into the container (NOT image), which might be technically fine but feels a little nasty. Using service account credentials might be the call here.
- A Rubric is not always the best way to judge output. Like, if the output should be more or less deterministic, then a script should be run instead of asking the LLM to judge the result.

The cons are pretty significant in my opinion, but even some evaluation of skills is better than none.

## Skills

Mostly the skills here are toys, but I'll be making them into full-fledged skills over time.

Notably the accessibility one is important to me, as Claude is like mediocre at defaulting to good accessibility practices, and I suspect a skill is enough to steer it toward better code.
