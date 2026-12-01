# Used by `just play 7`, which casts in the workspace you have SELECTED.
# Select the matching one first:  terraform workspace select dev
# (For prod: terraform workspace select prod && terraform apply -var-file=prod.tfvars)
environment         = "dev"
domes               = 1
oxygen_reserve_days = 7
