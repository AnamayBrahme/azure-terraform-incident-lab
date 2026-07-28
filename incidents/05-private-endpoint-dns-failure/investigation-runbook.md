# Investigation Runbook — Private Endpoint DNS Resolution Failure

## Severity

```text
High — production workload cannot reach a private Azure PaaS service
```

## Initial facts to collect

```text
Target Azure service
Private Link subresource
Private Endpoint name
Private Endpoint connection state
Private Endpoint private IP address
Application VNet and subnet
Client DNS server
Resolved hostname and IP address
Expected Private DNS zone
```

## Step 1 — Verify Private Endpoint state

Confirm:

```text
Connection state: Approved
Correct target resource
Correct subresource: blob
Private IP assigned
Correct VNet and Private Endpoint subnet
```

## Step 2 — Test DNS from the client network

From a VM in the same VNet and subnet category as the application:

```bash
nslookup stappdataprodweu001.blob.core.windows.net
```

Linux alternative:

```bash
dig stappdataprodweu001.blob.core.windows.net
```

Expected result:

```text
stappdataprodweu001.privatelink.blob.core.windows.net
10.20.2.4
```

## Step 3 — Interpret the response

```text
Private IP returned:
DNS is likely configured correctly.

Public IP returned:
Private DNS zone, VNet link, or DNS forwarding is missing or bypassed.

NXDOMAIN:
The DNS server cannot locate the required private record.

Wrong private IP returned:
Check for stale, duplicate, or manually managed DNS records.
```

## Step 4 — Verify Azure Private DNS

Confirm:

```text
Private DNS zone exists:
privatelink.blob.core.windows.net

VNet link exists:
vnet-app-prod-weu-001

Private Endpoint DNS zone group exists:
storage-blob-dns-zone-group

A record maps Storage Account name to the Private Endpoint private IP.
```

## Step 5 — Check custom DNS

If the VNet uses custom DNS servers, Azure Private DNS links alone may not be sufficient.

Check:

```text
VNet DNS server settings
Conditional forwarders
Azure DNS Private Resolver
Firewall DNS proxy configuration
On-premises DNS forwarding path
```

## Step 6 — Test network access after DNS works

```bash
curl -I https://stappdataprodweu001.blob.core.windows.net
```

If DNS returns the expected private IP but connectivity fails, investigate:

```text
NSG outbound rules
User-defined routes
Azure Firewall
VNet peering
Network virtual appliances
Storage Account authentication and authorization
```