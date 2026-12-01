# TODO 1: four variables, each with a description, a precise type and its wards.
#
#   district     — string. Ward: 3–30 characters, lowercase letters, digits and
#                  dashes, starting with a letter.
#
#   domes        — a map (dome name → dome spec). Each spec is an object:
#                    biome    — string
#                    capacity — number
#                    shielded — bool, OPTIONAL, default false
#                  Wards (one validation block each, each with its own message):
#                    • at least one dome
#                    • every biome is one of "alpine", "desert", "forest", "wetland"
#                    • every capacity is a whole number from 1 to 500
#
#   population   — number. Ward: a whole number, 0 or more.
#
#   storm_season — bool, default false. Passing null must still mean false.
