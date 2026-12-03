# sql template
Parameters supply region, prefix and tags. Variables calculate deterministic names using resourceGroup().id. resources declares the parent and child; dependsOn orders them. outputs returns names, never secrets. SQL uses secureString for the password and explicitly enables the free offer with AutoPause. The server is a logical management endpoint, not a VM.
