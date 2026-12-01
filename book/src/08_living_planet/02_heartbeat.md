# ⚔️ 8.2 — The Heartbeat

> *"The healer does not ask whether the patient was born. She asks whether the heart beats. Ask your containers the same question."*

## ⚡ The Concept

### What to run: `command` and `entrypoint`

An image comes with a default program. `command` replaces the image's `CMD` (its default arguments), `entrypoint` replaces its `ENTRYPOINT`. Both are **lists**, one element per word, no shell involved:

```hcl
command = ["redis-server", "--appendonly", "yes"]
```

Need pipes, `&&` or `$VARIABLES`? Ask for a shell explicitly: `["sh", "-c", "echo $COLONY && redis-server"]`.

### Restart policy

`restart = "no" | "on-failure" | "always" | "unless-stopped"` — what Docker does when the process dies or the machine reboots. `unless-stopped` is the usual choice for services: come back after a crash or reboot, but stay down if a human stopped it on purpose. (`must_run = true`, the default, is Terraform's side of the deal: if the next plan finds the container stopped, it plans to start it again.)

### Created is not ready

`docker_container` is "created" the moment the process starts. A database may need seconds before it accepts connections; anything that depends on it and starts in between fails. Docker's answer is a **healthcheck**, a command it runs inside the container, again and again:

```hcl
healthcheck {
  test     = ["CMD", "redis-cli", "ping"]   # exit 0 = healthy
  interval = "1s"
  timeout  = "2s"
  retries  = 5                              # 5 failures in a row = unhealthy
}

wait         = true   # the Engine waits until Docker reports "healthy"…
wait_timeout = 15     # …for at most 15 seconds, then the apply fails
```

`test` starts with `"CMD"` (run the program directly) or `"CMD-SHELL"` (run one string through `/bin/sh -c`). With `wait = true`, the container only counts as *created* once it's healthy — so everything that references it waits too. That's the dependency graph doing real work.

When the healthcheck never passes, the apply fails with **"container failed to be in healthy state"**. Debug it like a mage, not a gambler:

```bash
docker ps                                     # STATUS: Up 5s (health: starting) / (unhealthy)
docker inspect --format '{{json .State.Health}}' tfmars-heartbeat   # the last checks and their output
docker logs tfmars-heartbeat                  # what the program itself said
```

(Run these *while* the apply is waiting: after the failure, `terraform test` cleans the container up.)

<div class="compare">

🦀 **Rust:** `Command::new("redis-server").spawn()?` returns as soon as the process exists — not when it's listening. You'd write a retry loop around `TcpStream::connect` before using it.
🔴 **Terraform:** `healthcheck` + `wait = true` *is* that retry loop, declared instead of written, and the Engine won't create dependants before it succeeds.

</div>

## ⚠️ Pitfalls

<div class="pitfall">

- **`command = "redis-server --appendonly yes"`** — a string, not a list: a type error. One element per word.
- **`wait = true` without a `healthcheck`** — the provider errors: there's no health to wait for.
- **A healthcheck that tests the wrong thing** (wrong port, a tool that isn't in the image) fails forever. `docker inspect` shows its output.
- **Too-short `wait_timeout`** on a slow machine or a cold image: give real services some room.

</div>

## 🎯 Your Quest

<div class="quest">

⚔️ **Quest:** `quests/08_living_planet/02_heartbeat`

The heartbeat monitor is listening at the wrong door. Fix the healthcheck, then give Redis its command and restart policy. While the Gatekeepers wait (15 seconds), open a second terminal and watch `docker ps` — you'll see `(health: starting)` turn into something else.

</div>

## 📜 The Grimoire

<div class="grimoire">

- `command = ["prog", "arg", …]` · `entrypoint = [...]` · `["sh", "-c", "…"]` for shell features
- `restart = "unless-stopped"` · `must_run = true` (default)
- `healthcheck { test = ["CMD", …] | ["CMD-SHELL", "…"]  interval  timeout  retries  start_period }`
- `wait = true` · `wait_timeout = 60`
- `docker inspect --format '{{json .State.Health}}' NAME`

</div>

## 🔮 Hints

<details class="hint"><summary>Hint 1 — the healthcheck</summary>

`redis-cli -p 6380 ping` knocks on port 6380. Nobody's home there. Without `-p`, `redis-cli` uses the default port.

</details>
<details class="hint"><summary>Hint 2 — command and restart</summary>

Both are plain arguments of the container (not blocks):

```hcl
command = ["redis-server", "...", "..."]
restart = "..."
```

</details>
