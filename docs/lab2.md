# Lab 2 — Registry and VM

```bash
# On a trusted private host network only, so the separate VM can reach the registry:
REGISTRY_BIND=0.0.0.0 bash scripts/publish-images.sh
# Set the host's reachable private IPv4 address:
HOST_IP=<host-private-ip> bash scripts/deploy-vm.sh
cp verify.env verify.local.env
# Fill VM_PUBLIC_IP and absolute VM_SSH_KEY using the script output.
bash verify.sh -c verify.local.env --suite lab2 --strict -v
```

The local registry has no authentication or TLS; never expose it on a public network. If the registry was previously started on loopback, stop and remove just the registry container and rerun publishing with the private-network bind above. Its named volume preserves published images. The VM pulls versioned images and starts Compose with no builds. Only port 80 is published by the VM's Docker services and the VM firewall permits SSH and HTTP. VM access is a distinct requirement, not satisfied by running another Compose project on the same host.

## Written answer
Build each Docker image, tag it with the registry/repository and immutable version, push it to the registry, configure the VM's Docker engine to reach the registry, pull the tags, provide environment variables and database initialization, start the application with Docker Compose, and verify connectivity, health and restricted ports. Evidence should include the registry manifest, VM IP, firewall status, SSH docker ps, and verifier result.

The separate CI VM workflow is in the devops-vm-practice branch, which can be run independently of the other labs. Its host and guest are distinct Ubuntu instances. The primary practice workflow will only verify registry/image deployment on the host; do not count skipped VM tests as passes.
