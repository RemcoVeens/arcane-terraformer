# 🛡️ Your Gatekeepers for Quest 7.2 — you write them.
#
# The Oracle wants at least 6 runs. Use `command = plan` everywhere: every
# guard in this ritual can already speak during the plan.

# TODO 1: file-level variables: dome_name = "red-hope", crew_size = 4.


# TODO 2: run "a_valid_dome" — no failures expected; assert the `dome` output.


# TODO 3: run "a_full_dome" — the BIGGEST allowed crew (with enough tanks!)
#         must be accepted.


# TODO 4: run "an_overfull_dome" — one colonist too many is refused:
#         expect_failures = [var.crew_size]


# TODO 5: run "a_shouting_name" — a name with capitals is refused.


# TODO 6: run "too_few_tanks" — the precondition on terraform_data.dome refuses.


# TODO 7: run "a_thin_shield" — the `radiation` check complains.
