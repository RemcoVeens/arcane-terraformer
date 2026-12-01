# 🛡️ Your Gatekeepers for Quest 7.0 — this time YOU write them.
#
# The Oracle wants at least 3 run blocks in this file, and it will run them
# against buggy copies of main.tf. Every assert below must hold for the true
# ritual; together they must fail for every bug.

# TODO 1: a file-level `variables` block, giving crew_size = 4 and days = 10
#         for every run in this file.


# TODO 2: run "supplies_for_four" — command = plan.
#         Assert oxygen_kg and water_l for 4 colonists and 10 days.
#         (Work the numbers out by hand from main.tf. Never compute the
#         expected value with the same formula as the ritual — then your test
#         would be wrong in exactly the same way.)


# TODO 3: run "a_full_small_habitat" — command = plan.
#         Override crew_size with a run-level `variables` block, choosing the
#         biggest crew that still fits a "small" habitat. Assert the habitat.


# TODO 4: run "a_large_habitat" — the smallest crew that needs a "large" one.
