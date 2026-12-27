# Workstation helpers. kubectl reaches the API over the tailnet only.
SSH := ssh -i ~/.ssh/dominik dominik@hetzner.dnet.dominikmatic.com
KUBECONFIG_OUT ?= $(HOME)/.kube/config

.PHONY: kubeconfig bootstrap

## kubeconfig: fetch the cluster's admin kubeconfig (pointed at the tailnet IP)
kubeconfig:
	@mkdir -p $(dir $(KUBECONFIG_OUT))
	@$(SSH) sudo cat /etc/rancher/k3s/k3s.yaml \
	  | sed 's#https://127.0.0.1:6443#https://100.64.0.1:6443#' > $(KUBECONFIG_OUT)
	@chmod 600 $(KUBECONFIG_OUT)
	@echo "wrote $(KUBECONFIG_OUT)"

## bootstrap: run the bootstrap playbook by hand (CI normally does this)
bootstrap:
	cd ansible && ansible-playbook site.yml
