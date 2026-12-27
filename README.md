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
| `ansible/` | k3s on the server and agents; installs Flux and its two secrets | CI, on push to `ansible/**` or `clusters/main/flux-system/**` |
| `clusters/main/` | Flux's entry point: its own components, plus one Kustomization per layer | Flux, from git |
| `infrastructure/` | Traefik (Gateway API), cert-manager, the Let's Encrypt issuer, the shared `Gateway` | Flux |

Apps keep their own manifests in a `deploy/` folder in their own repo. This repo only points
Flux at them.

## Bootstrap

`ansible/site.yml` is idempotent. CI runs it on every push to master that touches `ansible/`.
GitHub secrets:
- `ANSIBLE_PRIVATE_KEY`: `~/.ssh/ansible`
- `FLUX_DEPLOY_KEY`: the private half of this repo's read-write deploy key.
- `SOPS_AGE_KEY`: the cluster's age private key. Flux decrypts `*.sops.yaml` with it. The public
  key is in `.sops.yaml`.

Flux is installed from `clusters/main/flux-system/gotk-components.yaml`. To upgrade it, run
`flux install --export --components-extra=image-reflector-controller,image-automation-controller > clusters/main/flux-system/gotk-components.yaml`
and push. From then on Flux manages itself.

## Public entry point

`infrastructure/configs/gateway.yaml` defines the shared Gateway (Traefik on Hetzner) and lists
each hostname it serves as a listener. Apps can also expose themselves directly on their own
node. Apps attach `HTTPRoute`s (or `TLSRoute`s for passthrough) by listener name.
Plain HTTP only redirects to HTTPS. cert-manager issues a certificate for each `certificateRefs` Secret.

The Gateway API CRDs come with k3s (standard channel), matched to its version.

Agents are reached through Hetzner (`ProxyCommand` in `inventory.yml`), so CI doesn't need to
join the tailnet.

To run it by hand: `make bootstrap`.

## kubectl

```sh
make kubeconfig        # writes ~/.kube/config pointed at 100.64.0.1 (needs the tailnet)
kubectl get nodes
```
