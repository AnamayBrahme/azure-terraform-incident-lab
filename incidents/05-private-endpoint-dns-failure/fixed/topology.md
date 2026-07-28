# Fixed Topology

```text
Application workload
    │
    │ DNS query:
    │ stappdataprodweu001.blob.core.windows.net
    ▼
Private DNS zone:
privatelink.blob.core.windows.net
    │
    │ VNet link:
    │ vnet-app-prod-weu-001
    ▼
Private DNS record:
stappdataprodweu001 -> 10.20.2.4
    │
    ▼
Private Endpoint:
pe-storage-blob-prod-weu-001
    │
    ▼
Azure Storage Blob service
```

## Terraform resources

```text
azurerm_private_dns_zone.storage_blob
azurerm_private_dns_zone_virtual_network_link.application_vnet
azurerm_private_endpoint.storage_blob.private_dns_zone_group
```

The endpoint DNS zone group manages the Private DNS record association. The VNet link allows DNS clients in the VNet to use the private zone.