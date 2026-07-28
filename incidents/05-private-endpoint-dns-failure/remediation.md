# Remediation — Private Endpoint DNS Resolution Failure

## Root Cause

Terraform deployed the Storage Account and Private Endpoint but did not configure Azure Private DNS integration.

The application hostname either resolved to the public Azure Storage endpoint or returned NXDOMAIN instead of the Private Endpoint IP.

## Required Fix

Create:

```text
Private DNS zone:
privatelink.blob.core.windows.net

VNet link:
Private DNS zone -> application VNet

Private Endpoint DNS zone group:
Private Endpoint -> Private DNS zone
```

## Validation Criteria

```text
Private Endpoint connection is Approved.
Private Endpoint has a private IP address.
Application resolves the standard Storage hostname to that private IP.
Application can connect over HTTPS.
Public network access remains disabled.
```

## Prevention

- Treat Private Endpoint and DNS resources as one deployment unit.
- Use the Azure service-specific Private DNS zone name.
- Link Private DNS zones to every VNet containing DNS clients, not only the endpoint VNet.
- Use `private_dns_zone_group` on the Private Endpoint.
- Test DNS from the actual workload network after deployment.
- Document custom DNS forwarding and hybrid DNS architecture.
- Do not hard-code private endpoint IP addresses in application configuration.