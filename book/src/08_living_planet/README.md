# 🌋 Chapter 8 — The Living Planet

> *"For seven chapters you wrote files and rolled dice. Tonight the domes light up. Something answers when you call it, remembers what you told it, and dies if you stop feeding it. The planet is alive — and so is your infrastructure."*

Until now every resource lived in your own folder: files, random names, timers. Real infrastructure is different: it lives **behind an API**, somebody else's machine owns it, it has names that must be unique, ports that can collide, data that must survive. In this chapter the API is your local **Docker daemon**, and the provider is `kreuzwerker/docker`. Everything you learn transfers one-to-one to AWS, Azure or GCP: a provider block that says *where*, images and machines, networks, disks, secrets, health, and the outputs that tell people where to find it all.

| Quest | Topic |
|---|---|
| 8.0 | [The Docking Port — third-party providers & the provider block](00_docking_port.md) |
| 8.1 | [The Greenhouse — `docker_image` & `docker_container`](01_greenhouse.md) |
| 8.2 | [The Heartbeat — command, restart & healthchecks](02_heartbeat.md) |
| 8.3 | [The Whispering Mesh — networks & names](03_whispering_mesh.md) |
| 8.4 | [The Deep Archive — volumes & data that survives replacement](04_deep_archive.md) |
| 8.5 | [The Sealed Vault — passwords & sensitive values](05_sealed_vault.md) |
| 8.6 | [The Last Resort — `terraform_data` & provisioners](06_last_resort.md) |
| 8.7 | [Signposts to the Outposts — modules & URLs from computed values](07_outposts.md) |
| 🏗️ | [Project: The Colony Stack](08_project_colony_stack.md) |

## Before you start

```bash
docker version          # the daemon must be running ("Server:" section)
docker run --rm busybox:1.37 echo ok    # and you must be allowed to talk to it
```

The quests pull four small images (`nginx:alpine`, `redis:alpine`, `busybox:1.37`, `postgres:16-alpine`) the first time. After that everything runs offline in seconds.

<div class="pitfall">

⚠️ **Names and ports are global.** Two containers can't share a name, two published ports can't share a host port — not even when they come from different folders. Every object in this chapter is called `tfmars-…`. If you `terraform apply` a quest yourself to look around, run `terraform destroy` before `just quest`, or the Gatekeepers trip over your container: *"Conflict. The container name "/tfmars-…" is already in use"*. And `docker ps -a | grep tfmars` shows you what is still alive.

</div>
