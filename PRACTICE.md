# TaskFlow DevOps practice implementation

This branch implements the six assignments from the original README. The instructor's verify.sh and verify.env are unchanged; do not treat skipped runtime checks as passes. No pull request is required for practice.

| Lab | Instructions |
|---|---|
| 1 | [Compose and Nginx](docs/lab1.md) |
| 2 | [Registry and separate VM](docs/lab2.md) |
| 3 | [Terraform](docs/lab3.md) |
| 4 | [Kubernetes](docs/lab4.md) |
| 5 | [Helm](docs/lab5.md) |
| 6 | [Observability and incident simulation](docs/lab6.md) |

## Automated verification

The practice GitHub Actions workflow attempts the actual verifier from a fresh temporary Ubuntu runner, with generated local secrets and the prescribed local OCI registry. It uploads genuine logs and structured verification reports. It cannot demonstrate the distinct Multipass VM requirement on a runner without virtualization; use scripts/deploy-vm.sh and update a private copy of verify.env for Lab 2 VM checks. It doesn't push to Docker Hub or provision EC2, and no long-lived services are left running on GitHub.

For local exercises, open each lab's instructions in order. Run Lab 1 before Lab 6 because Grafana uses host port 3000, and Lab 1 checks that backend port 3000 is not externally reachable. Stop/dispose of local resources only when you no longer need their data. Keep .env, Terraform state and SSH keys private. Default Grafana credentials are for localhost only.
