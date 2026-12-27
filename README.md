# homelab

My k3s cluster, running on the [dnet](https://github.com/dominik-matic/dnet) tailnet.

```
cloud-infra  →  dnet  →  homelab (this repo)  ←  app repos (my-website, jellyfin-and-chill)
```

- **hetzner**: the k3s server, also running Traefik and ServiceLB (ports 80/443). It's tainted
  `CriticalAddonsOnly`, so apps don't run there.
- **firefly**: an agent, and currently the only worker.
- Nodes talk to each other only over the tailnet (`tailscale0`, flannel VXLAN). The API
  (`https://100.64.0.1:6443`) isn't exposed publicly.

## Layout

| Path | What | Applied by |
|---|---|---|
| `ansible/` | k3s install/config on the server and agents | CI, on push to `ansible/**` |
| `clusters/main/` | everything inside the cluster | Flux, from git |

Apps keep their own manifests in a `deploy/` folder in their own repo. This repo only points
Flux at them.

## Bootstrap

`ansible/site.yml` is idempotent. CI runs it on every push to master that touches `ansible/`.
GitHub secret: `ANSIBLE_PRIVATE_KEY` (`~/.ssh/ansible`).

Agents are reached through Hetzner (`ProxyCommand` in `inventory.yml`), so CI doesn't need to
join the tailnet.

To run it by hand: `make bootstrap`.

## kubectl

```sh
make kubeconfig        # writes ~/.kube/config pointed at 100.64.0.1 (needs the tailnet)
kubectl get nodes
```
