# NSG Validation Checklist

Run these checks from an authorized Windows client with network reachability to the lab subnet. Record the date, source VM, destination VM, Terraform variable values, and results for each run.

## Baseline: ICMP allowed

1. Set deny_icmp_for_lab = false in terraform.tfvars.
2. Run terraform plan and review the NSG rule changes.
3. Run terraform apply.
4. From the Windows client, run:

~~~powershell
.scriptsTest-NsgConnectivity.ps1 -LinuxPrivateIp 10.20.1.10 -ExpectedIcmp Allow -DnsName example.com
~~~

Expected: ICMP replies, SSH TCP connectivity if enabled and reachable, and DNS resolution if the client has a resolver route.

## Controlled failure: ICMP denied

1. Set deny_icmp_for_lab = true.
2. Review the plan; it should add the higher-priority Deny-ICMP-Lab-Test rule.
3. Apply the change.
4. Run:

~~~powershell
.scriptsTest-NsgConnectivity.ps1 -LinuxPrivateIp 10.20.1.10 -ExpectedIcmp Deny
~~~

Expected: ICMP receives no reply while SSH TCP remains reachable if the SSH rule and host service are configured.

## Recovery: restore ICMP

1. Set deny_icmp_for_lab = false.
2. Apply the change and confirm the deny rule is removed.
3. Run the baseline check again.

Expected: ICMP replies resume.

## Security checks

- SSH is allowed only from ssh_source_prefix; prefer a narrow source CIDR or the VirtualNetwork service tag for an isolated lab.
- RDP is disabled by default. Enable it only with an approved rdp_source_prefix CIDR.
- Do not create public IPs or open SSH/RDP to 0.0.0.0/0 for this exercise.
- The Terraform project creates network resources only; it does not create VMs, a Bastion host, or public IPs.
- A failed ping can also be caused by a host firewall, route, or guest OS configuration. Correlate NSG effective rules and packet captures before attributing the result to the NSG.

## Evidence record

Use this table for new runs. Leave results blank until the test is actually performed.

| Date | Source | Destination | ICMP setting | Ping result | SSH result | DNS result | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [date] | [Windows VM] | [Ubuntu VM] | Allow | [not run] | [not run] | [not run] | |
| [date] | [Windows VM] | [Ubuntu VM] | Deny | [not run] | [not run] | [not run] | |
| [date] | [Windows VM] | [Ubuntu VM] | Restored | [not run] | [not run] | [not run] | |
