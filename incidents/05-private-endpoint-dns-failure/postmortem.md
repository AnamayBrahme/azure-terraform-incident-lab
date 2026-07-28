# Postmortem — Azure Private Endpoint DNS Resolution Failure

## Incident Summary

A Storage Account Private Endpoint was deployed successfully and received approval.

The production application could not access Blob Storage because its hostname resolved to the public endpoint rather than the Private Endpoint private IP.

## Impact

The application could not access required Blob Storage data after public network access was disabled.

## Root Cause

The Terraform deployment omitted:

- Azure Private DNS zone
- Private DNS zone link to the application VNet
- Private Endpoint DNS zone group

Private Endpoint approval was incorrectly treated as proof of end-to-end connectivity.

## Resolution

Terraform was updated to create:

```text
privatelink.blob.core.windows.net
Private DNS zone VNet link
Private Endpoint DNS zone group
```

DNS resolution from the application VNet now returns the Private Endpoint IP.

## Prevention

- Validate DNS from the workload network as a release check.
- Deploy Private Endpoint DNS resources together with every Private Endpoint.
- Review Private DNS links for all spoke VNets.
- Configure forwarding for custom and on-premises DNS.
- Keep applications configured with service FQDNs, not private IP addresses.

## Key Lesson

An approved Private Endpoint is not an end-to-end connectivity test.

The workload's normal Azure service hostname must resolve to the endpoint's private IP address.