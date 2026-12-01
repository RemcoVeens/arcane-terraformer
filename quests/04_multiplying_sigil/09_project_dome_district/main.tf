# 🏗️ Project 4.9 — The Dome District
# 📖 Read: book/src/04_multiplying_sigil/09_project_dome_district.md
#
# Everything from Chapter 4, in one ritual: a whole district of domes raised
# from ONE map. Three files:
#   variables.tf — the district's specification, guarded by wards
#   main.tf      — this file: the domes, their keepers, the shield generator, the map
#   outputs.tf   — what the district echoes back
# The book page has the full specification. The Gatekeepers in tests/ are the
# exact contract. When it passes: `just play 4` to raise the district for real.

# TODO 2: a terraform block — Terraform >= 1.7, providers local (~> 2.5) and random (~> 3.6)


# TODO 3: locals
#   total_capacity — the sum of all dome capacities
#   shielded       — the sorted list of names of the shielded domes


# TODO 4: random_pet "keeper" — one per dome, two words long


# TODO 5: local_file "dome" — one per KEEPER (chain the for_each!)
#   filename = out/domes/<dome name>.txt
#   content  = "<name>: <biome> dome for <capacity> souls, kept by <keeper>.\n"


# TODO 6: local_file "shield_generator" — exists only in storm season, and only
#   when at least one dome is shielded.
#   filename = out/shield-generator.txt
#   content  = "Shielding: <shielded dome names, joined with ", ">\n"


# TODO 7: local_file "district_map" — out/district.json, the jsonencode() of:
#   district         — the district name
#   population       — the population
#   total_capacity   — local.total_capacity
#   domes            — a map: dome name → { biome, capacity, shielded, keeper }
#   shield_generator — the shield generator's filename, or null when there is none
# with a POSTCONDITION: the total_capacity in the map's own content (self) must
# be at least the population. Name both numbers in the error message.


# TODO 8: a check block `elbow_room`: the population should be at most 90% of
#   the total capacity. A crowded district is an omen, not a disaster.
