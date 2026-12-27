SSH := ssh -i ~/.ssh/dominik dominik@hetzner.dnet.dominikmatic.com
KUBECONFIG_OUT ?= $(HOME)/.kube/config

.PHONY: kubeconfig bootstrap

## kubeconfig: fetch the admin kubeconfig
kubeconfig:
	@mkdir -p $(dir $(KUBECONFIG_OUT))
	@$(SSH) sudo cat /etc/rancher/k3s/k3s.yaml \
	  | sed 's#https://127.0.0.1:6443#https://100.64.0.1:6443#' > $(KUBECONFIG_OUT)
	@chmod 600 $(KUBECONFIG_OUT)
	@echo "wrote $(KUBECONFIG_OUT)"

## bootstrap: run site.yml
bootstrap:
	cd ansible && ansible-playbook site.yml
