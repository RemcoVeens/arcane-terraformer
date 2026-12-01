# 🛡️ Your Gatekeepers for Quest 7.5 — you write them.
#
# The Oracle wants at least 4 runs: some that test modules/airlock on its own
# (a `module { source = ... }` block inside the run), and at least one that
# tests the root ritual with module.north replaced by override_module.

# TODO 1: run "the_sigil_alone" — test the module directly (command = apply:
#         the code is random). Give it gate = "east" and a crew with a
#         duplicate name. Assert the code's length and the exact badges list.


# TODO 2: run "a_bad_gate_name" — the module refuses a gate name with capitals.


# TODO 3: run "the_roster" — the ROOT ritual (no module block), with
#         override_module on module.north giving fixed outputs. Assert the
#         exact roster text, newlines and all.


# TODO 4: one more run of your choice — what else could break?
