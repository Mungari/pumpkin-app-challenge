# Pumpkin App Challenge

## Assumptions

> These assumptions reflect deliberate scope decisions made for this demo. Each point identifies the corresponding production-grade improvement.

1. **Minimal AKS configuration** — The cluster is provisioned with a minimal setup. Features such as custom RBAC roles, managed storage classes, load balancer annotations, and AKS add-ons (e.g. monitoring, policy, key vault integration) are intentionally omitted and marked as candidates for a production hardening pass.

2. **Shared cluster across environments** — Dev and prod are deployed as separate namespaces on the same AKS cluster to reduce provisioning time for this demo. In a production setup, each environment would run on an isolated cluster with independent lifecycle management.

3. **Placeholder network security rules** — NSG rules are minimal and permissive by design. A production deployment would define rules that reflect actual traffic patterns, customer network topology, and applicable security requirements.

4. **Modules co-located with application code** — The Terraform modules live in the same repository as the consumer-facing configuration. In production, modules would be maintained in a dedicated repository and published to a private Terraform registry, enabling independent versioning and reuse across teams.

5. **Dedicated resource groups per concern** — Infrastructure is split across separate resource groups (networking and AKS) to improve traceability and support fine-grained RBAC. This makes it straightforward to grant developers access to a specific cluster without exposing the underlying virtual network or shared infrastructure.

---

## Repository Structure

```
pumpkin-app-challenge/
├── helm/                          # Helm chart for the Django application
│   ├── Chart.yaml                 # Chart metadata (name, version, appVersion)
│   ├── values.yaml                # Default values
│   ├── values-production.yaml     # Production overrides
│   ├── values-dev.yaml        # dev overrides
│   └── templates/
│       ├── _helpers.tpl           # Template helpers
│       ├── configmap.yaml         # App config rendered as JSON
│       ├── deployment.yaml        # Kubernetes Deployment
│       ├── hpa.yaml               # HorizontalPodAutoscaler
│       ├── service.yaml           # Kubernetes Service
│       ├── serviceaccount.yaml    # ServiceAccount
│       └── NOTES.txt              # Post-install notes
│
└── terraform/
    ├── dev/                       # Dev environment entry point
    │   ├── main.tf                # Module wiring (vpc + aks)
    │   ├── variables.tf           # Input variable declarations
    │   ├── dev.tfvars             # Dev-specific variable values
    │   ├── providers.tf           # AzureRM provider + Terraform version
    │   └── backend.hcl            # Remote state config (Azure Blob)
    │
    ├── prod/                      # Prod environment entry point
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── prod.tfvars
    │   ├── providers.tf
    │   └── backend.hcl
    │
    └── modules/
        ├── aks/                   # AKS cluster module
        │   ├── main.tf            # Cluster + node pool resources
        │   ├── variables.tf
        │   ├── locals.tf          # Cluster name construction
        │   ├── resourcegroup.tf   # AKS resource group
        │   ├── data.tf
        │   └── version.tf
        │
        └── vpc/                   # Virtual network module
            ├── main.tf            # VNet + subnets
            ├── variables.tf
            ├── locals.tf
            ├── outputs.tf         # Exports subnet IDs to AKS module
            ├── resourcegroup.tf   # Network resource group
            ├── security.tf        # NSG resources
            ├── data.tf
            └── version.tf
```

---

## Terraform Variables

Both `dev` and `prod` share the same variable definitions. The table below documents every variable, its type, default value, and description.

| Variable | Type | Default | Description |
|---|---|---|---|
| `env` | `string` | — | Target environment. Accepts `dev` or `prod` only. **Required.** |
| `rg_group_name` | `string` | `"test"` | Base name for resource groups. AKS RG will be `<name>-k8s`; network RG follows VPC module naming. |
| `rg_group_location` | `string` | `"West Europe"` | Azure region for all resources. |
| `virtual_network_cidr` | `list(string)` | `["10.0.0.0/16"]` | Address space for the virtual network. |
| `dns_servers` | `list(string)` | `[]` | Custom DNS servers assigned to the VNet. Leave empty for this demo. |
| `virtual_networks_subnets` | `object` | — | Full VNet definition: name, address space, subnets, and per-subnet NSG rules. **Required.** |
| `vnet_subnet_id` | `string` | — | Name of the subnet (from `virtual_networks_subnets.subnets`) to use for the system node pool. **Required.** |
| `service_cidr` | `string` | — | IP range for Kubernetes internal services (e.g. `10.0.4.0/24`). Must not overlap with VNet subnets. **Required.** |
| `dns_service_ip` | `string` | — | IP address within `service_cidr` used for kube-dns (e.g. `10.0.4.10`). **Required.** |
| `aks_node_count` | `number` | `1` | Number of nodes in the default (system) node pool. |
| `aks_vm_size` | `string` | `"Standard_D2_v2"` | VM SKU for all node pools unless overridden per pool. |
| `kubernetes_version` | `string` | `"1.35"` | Kubernetes version to deploy on the cluster. |
| `system_labels` | `map(string)` | `{}` | Kubernetes node labels applied to the system node pool. |
| `additional_nodes` | `list(object)` | `[]` | Extra node pools. Each entry requires: `name`, `subnet_id`, `custom_labels`, `vm_size`, `node_count`. |

### Example: `dev.tfvars`

```hcl
# This is just as an example
vnet_subnet_id = "system"
env = "dev"
service_cidr = "10.0.4.0/24"
dns_service_ip = "10.0.4.10"
virtual_networks_subnets = {
    vnet_name     = "Ohad"
    address_space = ["10.0.0.0/16"]
    subnets = [
      {
        name    = "system"
        address = ["10.0.1.0/24"]
        nsg_rules = [{
          name                        = "system"
          priority                    = 100
          direction                   = "Outbound"
          access                      = "Allow"
          protocol                    = "Tcp"
          source_port_range           = "*"
          destination_port_range      = "*"
          source_address_prefix       = "*"
          destination_address_prefix  = "*"
          }]
      },
      {
        name    = "user"
        address = ["10.0.2.0/24"]
        nsg_rules = [{
          name                        = "user"
          priority                    = 100
          direction                   = "Outbound"
          access                      = "Allow"
          protocol                    = "Tcp"
          source_port_range           = "*"
          destination_port_range      = "*"
          source_address_prefix       = "*"
          destination_address_prefix  = "*"
          }]
      }
    ]
  }

aks_vm_size = "Standard_D2s_v3"
additional_nodes = [
  {
    name = "usernode"
    custom_labels = {}
    subnet_id = "user"
    vm_size = "Standard_D2s_v3"
    node_count = 1
  }
]
```

---

## Deploying the Infrastructure

### Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.4.0
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) authenticated (`az login`)
- An Azure Storage Account and container for remote state (values are pre-configured in `backend.hcl`)

### Steps

Replace `<env>` with either `dev` or `prod`.

```bash
# 1. Navigate to the target environment directory
cd terraform/<env>

# 2. Initialise Terraform with the remote backend
terraform init -backend-config=backend.hcl

# 3. Review the planned changes
terraform plan -var-file=<env>.tfvars

# 4. Apply
terraform apply -var-file=<env>.tfvars
```

To tear down an environment:

```bash
terraform destroy -var-file=<env>.tfvars
```

---

## Connecting to the Cluster

After a successful `apply`, retrieve the AKS credentials using the Azure CLI. The cluster name follows the pattern `<rg_group_name>-k8s-<location>-<env>`.

```bash
az aks get-credentials \
  --resource-group <rg_group_name>-k8s \
  --name <cluster-name> \
  --overwrite-existing
```

Verify connectivity:

```bash
kubectl get nodes
```

> **Tip:** Run `terraform output` from the environment directory to confirm the resource group and cluster name if you are unsure.

---

## Deploying the Helm Chart

The chart is located in `./helm`. It deploys the `ghcr.io/mungari/django-app` container with a ConfigMap-backed application config.

### Prerequisites

- [Helm](https://helm.sh/docs/intro/install/) >= 3.x
- `kubectl` context pointing to the target cluster (see above)

### Install or Upgrade

**dev (dev cluster):**

```bash
helm upgrade --install django-app ./helm \
  --namespace dev \
  --create-namespace \
  -f helm/values-dev.yaml
```

**Production:**

```bash
helm upgrade --install django-app ./helm \
  --namespace production \
  --create-namespace \
  -f helm/values-production.yaml
```

### Key Values per Environment

| Value | dev | Production |
|---|---|---|
| `replicaCount` | `1` | `3` |
| `autoscaling.enabled` | `false` | `true` (3–15 replicas) |
| `service.type` | `ClusterIP` | `LoadBalancer` |
| `resources.requests.cpu` | `50m` | `200m` |
| `resources.requests.memory` | `64Mi` | `256Mi` |
| `appConfig.environment` | `dev` | `production` |
| `DEBUG` env var | `True` | `False` |

### Overriding Individual Values

```bash
helm upgrade --install django-app ./helm \
  -f helm/values-production.yaml \
  --set appConfig.message="Custom message" \
  --set replicaCount=5
```

### Checking the Release

```bash
helm status django-app -n production
kubectl get pods -n production
```