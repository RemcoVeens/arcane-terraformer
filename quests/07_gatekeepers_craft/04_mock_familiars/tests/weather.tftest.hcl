# 🛡️ Your Gatekeepers for Quest 7.4 — you write them.
#
# The Oracle wants at least 5 runs, a mock_provider, an override_resource and
# an override_data (or mock_data) somewhere in this file.

# TODO 1: mock_provider "local" — a fake local provider: no files are read or
#         written. Give its local_file DATA source a default content of
#         "clear\n" (a mock_data block with defaults).


# TODO 2: run "a_mild_morning" — the thermometer says -20 °C
#         (override_resource on random_integer.temperature) → "ALL CLEAR".
#         Tip: in a `command = plan` run, an override is only visible with
#         override_during = plan. Or use command = apply: with mocks, nothing real
#         is created anyway.


# TODO 3: run "a_storm_comes" — the forecast says "storm\n" (override_data) → "SEAL THE DOMES".


# TODO 4: two runs on either side of the -80 °C edge.


# TODO 5: run "a_cold_storm" — which order wins when both happen?
