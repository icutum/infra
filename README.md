# Infra

## Overview

This is a [OpenTofu](https://opentofu.org/) project that manages my Proxmox homelab. It uses [Actions Runner Controller](https://docs.github.com/en/actions/concepts/runners/actions-runner-controller) to run workflows inside my local network, and [Cloudflare R2](https://developers.cloudflare.com/terraform/advanced-topics/remote-backend/) to store the remote state with the purpose of mirroring a cloud-like IaC workflow as closely as possible

---

## Quickstart

This repository uses [mise](https://mise.jdx.dev/) to manage the dev environment. Once you have it installed, execute the following commands to install all the required tools:

```bash
$ mise trust
$ mise install
```

Once everything is installed, go to the `environments/prod` directory and you can use OpenTofu:

```bash
$ tofu init
$ tofu plan
$ tofu apply
```

Add the required variables in the tfvars file to configure the provider:

```bash
$ cp terraform.tfvars.example terraform.tfvars
$ vi terraform.tfvars
```

As this project uses Cloudflare R2 as backend, you also have to add the required access key, secret and S3 API in the environment file in the root of this repository, so mise can use it when executing OpenTofu:

```bash
$ cp .env.example .env
$ vi .env
```

---

## Automation

GitHub Actions runs `tofu plan` on pull requests. Merging to `main` triggers `tofu apply` automatically

[Renovate](https://github.com/renovatebot/renovate) monitors the repository and opens pull requests whenever new dependency versions are released

---

## Security

Secrets are stored as GitHub Actions secrets and injected in the workflows to execute plan/apply steps

All GitHub Actions triggered by a pull request need manual approval to execute and all versions are pinned to a SHA commit, both to prevent supply chain attacks
