#!/usr/bin/env bash
# 🗼 The Watchtower's pipeline. It runs in a fresh checkout of this folder
# (no .terraform/, no state) and must exit non-zero as soon as anything is wrong.
#
# TODO 1: make the script stop at the FIRST failing command.
#
# TODO 2: the stages, in this order, each a single terraform command:
#   1. check the formatting (all files, recursively) without changing them
#   2. init, without ever asking a question
#   3. validate
#   4. the fast unit tests only: tests/unit.tftest.hcl
#   5. all the tests
#   6. a plan with the values in ci.tfvars, without ever asking a question
#
# Then remove the two lines below and run ./ci.sh yourself.

echo "The Watchtower is not built yet."
exit 1
