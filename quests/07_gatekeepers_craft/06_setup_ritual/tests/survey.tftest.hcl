# 🛡️ Your Gatekeepers for Quest 7.6 — you write them.
#
# The Oracle wants at least 4 runs, at least one of which runs the helper
# module (module { source = "./tests/setup" }), and later runs that use its
# output: survey_path = run.<setup run>.path

# TODO 1: run "scout" — runs ./tests/setup with a few sites. Choose them well:
#         a safe site, an unsafe one, one EXACTLY at the radiation limit (5),
#         and make the wettest site of all an unsafe one.


# TODO 2: run "choose" — the root ritual (command = plan is enough: the data
#         source reads the file during the plan), with
#         survey_path = run.scout.path. Assert safe_sites and best_site.


# TODO 3: run "a_strict_council" — the same survey, max_radiation = 0, so no
#         site is safe. What is best_site then?


# TODO 4: one more run of your choice.
