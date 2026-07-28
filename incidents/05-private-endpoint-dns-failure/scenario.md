# Incident 05 — Azure Private Endpoint Is Created but DNS Resolution Fails

## Summary

A production application accesses an Azure Storage Account through a Private Endpoint.

Terraform creates the Virtual Network, Storage Account, Private Endpoint, and Private Endpoint network interface successfully. The Private Endpoint connection is approved and receives a private IP address.

However, the application cannot access Blob Storage. DNS either resolves the Storage Account hostname to a public IP address or returns NXDOMAIN.

## Service Details

```text
Azure service: Azure Storage Account
Private Link subresource: blob
Application hostname: stappdataprodweu001.blob.core.windows.net
Private Endpoint IP: 10.20.2.4
Required Private DNS zone: privatelink.blob.core.windows.net
```

## Broken Architecture

```text
Application subnet
    │
    │ DNS lookup:
    │ stappdataprodweu001.blob.core.windows.net
    ▼
Public Azure DNS / custom DNS
    │
    ├── Public IP returned
    └── Or NXDOMAIN returned

Private Endpoint subnet
    └── Private Endpoint: 10.20.2.4

Storage Account
    └── Public network access disabled
```

## Root Cause

The Terraform configuration creates a Private Endpoint but omits Azure Private DNS integration.

The following resources are missing:

- Private DNS zone
- Private DNS zone VNet link
- Private Endpoint DNS zone group

As a result, the application hostname does not resolve to the Private Endpoint private IP address.

## Objective

Configure Azure Private DNS integration through Terraform so the application resolves:

```text
stappdataprodweu001.blob.core.windows.net
```

to:

```text
10.20.2.4
```

The application must continue to use the normal Azure Storage hostname. It must not use a hard-coded private IP address.

## Safety Boundary

This is a Terraform validation and documentation lab.

Do not run `terraform apply`. The names, IP addresses, IDs, and outputs are simulated.