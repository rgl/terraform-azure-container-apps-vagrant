# About

[![Lint](https://github.com/rgl/terraform-azure-container-apps-vagrant/actions/workflows/lint.yml/badge.svg)](https://github.com/rgl/terraform-azure-container-apps-vagrant/actions/workflows/lint.yml)

This shows how to use a [Azure Container Apps](https://learn.microsoft.com/en-us/azure/container-apps/overview) to host a container.

This is wrapped in a vagrant environment to make it easier to play with this stack without changing your local machine.

## Usage

If you are using Hyper-V, [configure Hyper-V in your local machine](https://github.com/rgl/windows-vagrant#hyper-v-usage).

If you are using libvirt, you should already known what to do.

Start the vagrant environment:

```bash
vagrant up --no-destroy-on-error
```

Enter the created vagrant environment and play with the example terraform project:

```bash
# enter the vagrant environment.
vagrant ssh

# login into azure.
az login

# list the subscriptions.
az account list --all
az account show

# set the subscription.
export ARM_SUBSCRIPTION_ID="<YOUR-SUBSCRIPTION-ID>"
az account set --subscription "$ARM_SUBSCRIPTION_ID"

# register the Microsoft.App resource provider in the subscription.
az provider register --namespace Microsoft.App --wait

# lint the code.
(cd /vagrant && tflint --init && tflint)

# provision the example infrastructure.
cd /vagrant
export CHECKPOINT_DISABLE=1
export TF_LOG=TRACE
export TF_LOG_PATH=terraform.log
terraform init
terraform plan -out=tfplan
time terraform apply tfplan

# see the container app environment in the azure container apps portal.
xdg-open "$(terraform output -raw azure_container_apps_portal_url)"

# use the app.
wget -qSO- "$(terraform output -raw url)"

# show the app logs.
# NB to show all the containers logs omit --container app.
az containerapp logs show \
  --resource-group rgl-terraform-container-apps-example \
  --name example \
  --container app \
  --follow

# show the system logs.
az containerapp logs show \
  --resource-group rgl-terraform-container-apps-example \
  --name example \
  --type system \
  --follow

# destroy the infrastructure.
# NB the app environment takes about 30m to destroy.
terraform destroy
```
