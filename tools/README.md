# tools/

## The JSON bank is the source of truth; the generator stops writing over it

Decided Sunday Dec 13 2026, after an arithmetic audit of the bank.

`gen_questions.py` emits 30 questions for `turkce-anlam` where the committed bank holds 208. Its
`bank_guard` refuses the write - "committed bank holds 208 questions, the build emits 30 ... The bank
was not written" - and across the four banks the build would delete 178 shipped questions. On top of
that, eight rows in `mat-problemler` (the pool-filling family) are not produced by the generator at
all; they were caught keying a fraction their own arithmetic contradicts, and repaired by hand.

So the bank has been hand-authored past its generator for a while, and the guard is the only thing
standing between the shipped bank and a silent mass deletion. The decision:

- The JSON bank under `assets/questions/` is the source of truth. Content is authored and sourced.
- `gen_questions.py` stays as a bootstrap for a brand-new app that has no shipped questions. Its
  write path is retired for any bank that has been published.
- `bank_guard.py` stays exactly as it is. It is what makes the above safe, not an obstacle to it.

The reason is not only the 186 rows at risk. A generator that mass-produces questions is how the
filler got in, and filler is a defect: twelve contiguous placeholder rows from one template block
shipped across a whole app family before anyone noticed. Content now comes from authored, sourced
items, not from a template that fills a category.

If you are here because you want to regenerate a bank: do not. Add rows to the JSON, or add them to
the generator and prove with `bank_guard` that nothing shipped is lost.
