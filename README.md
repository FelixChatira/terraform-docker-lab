# Terraform Docker Lab

A hands-on Terraform learning project demonstrating Infrastructure as Code using Docker containers and a local S3-compatible backend provided by Floci.

## Project overview

The goal of this project was to understand how Terraform manages infrastructure, how reusable modules work, how resources can be created dynamically, and how Terraform state is stored and protected.

Instead of provisioning paid cloud infrastructure, this lab uses a local Docker environment.

## Architecture

```text
Windows 11 Host
    |
    v
QEMU Virtual Machine
    |
    v
Alpine Linux
    |
    +---- Terraform
    |       |
    |       +---- Docker Provider
    |       |       |
    |       |       +---- Nginx: primary (8085)
    |       |       +---- Nginx: secondary (8086)
    |       |       +---- Data source test (8088, 8443, 2222)
    |       |
    |       +---- Floci S3-compatible backend
    |               |
    |               +---- Terraform state
    |               +---- State lock file
    |
    v
Docker Engine
```

## Technologies

- Terraform
- Docker Engine
- Docker Provider (`kreuzwerker/docker`)
- Nginx (`nginx:1.27-alpine`)
- Alpine Linux
- QEMU
- Floci 2.6.0
- S3-compatible Terraform backend

## Project structure

```text
terraform-docker-lab/
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars       # Local configuration; not committed
├── production.tfvars      # Local configuration; not committed
├── .terraform.lock.hcl
├── .gitignore
└── modules/
    └── nginx/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

## What the project implements

### 1. Docker provider

Terraform connects to the local Docker Engine through its Unix socket:

`unix:///var/run/docker.sock`

### 2. Reusable Terraform modules

The `modules/nginx` directory contains reusable resources for creating Nginx containers.

The root configuration calls this module twice using `for_each`:

- Primary web server: port 8085
- Secondary web server: port 8086

Each instance receives its own name, external port and restart policy.

### 3. Variables and validation

The `environment` variable accepts:

- development
- staging
- production

A validation block prevents unsupported environment names.

### 4. Conditional expressions and locals

Container memory is selected according to the environment:

- Development: 256 MB
- Staging: 256 MB
- Production: 512 MB

Local values also demonstrate reusable configuration expressions.

### 5. Data sources

The project uses `data.docker_image.nginx_existing` to reference an existing local Nginx image.

The `data-source-test` container uses that image.

This demonstrates the difference between looking up an existing resource and creating a resource managed by Terraform.

### 6. Dynamic blocks

The `dynamic "ports"` block generates container port mappings from a map variable.

The example includes HTTP, HTTPS and SSH port mappings.

### 7. Outputs

The module exposes:

- Container IDs
- Container names
- Container IP addresses

The root outputs collect these values into maps.

### 8. Terraform state and backend

The project uses a local Floci S3-compatible endpoint.

The configured backend stores state at:

`terraform-docker-lab/terraform.tfstate`

The configuration also enables Terraform's S3 backend lockfile mechanism through `use_lockfile = true`.

This provided practical exposure to remote state concepts without requiring a real cloud account.

## Terraform concepts practised

- Providers and resources
- Variables and validation
- Local values
- Conditional expressions
- Data sources
- Reusable modules
- `count` versus `for_each`
- Dynamic blocks
- Module outputs
- Resource dependencies
- State management and state movement
- Terraform workspaces
- S3-compatible remote state
- State locking
- Variable precedence

Some of these concepts were explored through separate exercises during the lab and are not all represented in the final root configuration.

## Running the project

Requirements:

- Terraform installed
- Docker Engine running
- Floci running locally
- Docker socket accessible to Terraform

Initialise Terraform:

```bash
terraform init
```

Format and validate:

```bash
terraform fmt -recursive
terraform validate
```

Review the execution plan:

```bash
terraform plan
```

Apply the configuration:

```bash
terraform apply
```

Inspect outputs:

```bash
terraform output
```

Destroy the managed resources when finished:

```bash
terraform destroy
```

## Important notes

- This project is designed for local learning.
- Floci provides an S3-compatible backend simulation, not a production AWS S3 service.
- The Docker provider communicates with the local Docker Engine.
- The ignored `.tfvars` files contain local configuration and must be supplied separately.
- Do not commit Terraform state files, credentials or secrets.
- Commit `.terraform.lock.hcl` so provider selections can be reproduced.

## Key learning outcome

This project helped establish the foundations of Terraform: describing infrastructure declaratively, organising reusable modules, managing resource relationships, using data sources, and understanding state.

It also demonstrated how Terraform can manage local infrastructure without requiring a paid cloud environment.

**Next learning step:** combine Terraform infrastructure provisioning with Ansible configuration management.
