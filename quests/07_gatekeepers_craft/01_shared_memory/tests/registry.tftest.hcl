# 🛡️ Your Gatekeepers for Quest 7.1 — you write them.
#
# All runs in this file share ONE state, in order: what "found" creates,
# "grow" sees and changes. The Oracle wants at least 3 runs, and at least one
# assert that compares with an earlier run's output (run.<name>.<output>).

# TODO 1: run "found" — a colony of 3 settlers (command = apply: the name is
#         only known after the random_pet is created).
#         Assert: the name has two words, and the registry content is exactly
#         "Colony <name>: 3 settlers\n".


# TODO 2: run "grow" — the same colony now has 12 settlers.
#         Assert the name is still the one "found" gave it (run.found.name),
#         and the registry content.


# TODO 3: run "the_last_one" — everyone left but one. "1 settler", singular.
