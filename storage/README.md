# storage template
Parameters supply region, prefix and tags. Variables calculate deterministic names using resourceGroup().id. resources declares the parent and child; dependsOn orders them. outputs returns names, never secrets. Storage uses StorageV2, LRS, TLS 1.2, no shared keys or anonymous access. The container is a child resource.
