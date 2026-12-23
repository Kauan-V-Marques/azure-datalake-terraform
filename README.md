# Azure data lake with Terraform

[![CI](https://github.com/Kauan-V-Marques/azure-datalake-terraform/actions/workflows/ci.yml/badge.svg)](https://github.com/Kauan-V-Marques/azure-datalake-terraform/actions/workflows/ci.yml)

Terraform for a small, locked-down data platform on Azure: a data lake with bronze, silver and gold
layers, Data Factory for orchestration, Key Vault for secrets and a budget alert.

```mermaid
flowchart LR
    ADF[Data Factory<br/>managed identity] -->|Blob Data Contributor| Lake[(Data Lake Gen2<br/>bronze · silver · gold)]
    ADF -->|Secrets User| KV[Key Vault]
    Budget[Budget alert] -.-> RG[Resource group]
```

## Status

The code is checked in CI with `terraform validate` and `terraform test` against a **mocked provider**.
It has not been applied to a real subscription, so a first `apply` may still hit limits that mocks
cannot show, such as region availability, quotas or role propagation delays.

## Design decisions

- **No secrets for the lake.** Shared keys are disabled. Data Factory signs in with its managed
  identity and has only the two roles it needs.
- **Closed by default.** The lake and the vault deny public traffic, except the addresses in
  `allowed_ips` and trusted Azure services.
- **Dev is disposable, prod is protected.** Dev uses LRS and short retention. Prod uses ZRS, longer
  retention and purge protection.
- **Cost is part of the design.** Bronze files move to the cool tier after 30 days, and e-mails go out
  at 80% of actual and 100% of forecast spending. A budget warns; it does not stop resources.

## Test it, with no Azure account

```bash
terraform init -backend=false
terraform test
```

## Deploy it

This creates billable resources.

```bash
az login
export ARM_SUBSCRIPTION_ID="<your subscription>"
cp example.tfvars my.tfvars       # edit the values; git ignores this file
terraform init
terraform plan -var-file=my.tfvars -out=my.tfplan
terraform apply my.tfplan
```

Whoever applies it needs permission to create role assignments (for example, Owner on the
subscription). State is local. For a team, add an `azurerm` backend first.

License: MIT.
