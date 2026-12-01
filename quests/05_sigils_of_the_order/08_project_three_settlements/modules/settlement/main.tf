# 🔮 The Settlement Sigil — carve it.

# TODO 2a: a terraform block: required_version >= 1.7, and required_providers
#   for local (~> 2.5) and random (~> 3.6). (No provider blocks in a sigil!)


# TODO 2b: random_pet "name" — prefix = the key, length = 2
#   → e.g. "olympus-brave-otter"


# TODO 2c: local_file "habitat" — one per dome (count), written to
#   <out_dir>/<key>/habitat-<N>.txt   with N = 1, 2, 3, … (count.index starts at 0!)
#   content: "🏠 Habitat <N> of <settlement name>\n"


# TODO 2d: local_file "census" — written to <out_dir>/<key>/census.json, with
#   content = the JSON encoding of an object with exactly these attributes:
#     settlement = the key
#     name       = the settlement name (the random pet)
#     population = the population
#     domes      = the number of domes
