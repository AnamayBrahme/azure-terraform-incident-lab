# Broken Topology

```text
VNet: vnet-app-prod-weu-001
Address space: 10.20.0.0/16

Application subnet: 10.20.1.0/24
Private Endpoint subnet: 10.20.2.0/24

Private Endpoint:
- Name: pe-storage-blob-prod-weu-001
- Private IP: 10.20.2.4
- Target: stappdataprodweu001 Blob service
- State: Approved

Missing:
- privatelink.blob.core.windows.net Private DNS zone
- Private DNS zone VNet link
- Private Endpoint private DNS zone group
```

## Result

The endpoint exists, but no private DNS record connects the Storage hostname to `10.20.2.4`.