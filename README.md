# Azure Network Security Groups and Traffic Analysis

![Azure networking lab](https://i.imgur.com/Ua7udoS.png)

**Azure VMs · Network Security Groups · Wireshark · Windows · Ubuntu · ICMP / SSH / DNS / RDP**

## Business problem

A misconfigured network security rule can interrupt communication between otherwise healthy systems. In this **simulated business scenario**, a Windows client could not reach a Linux server because network traffic was blocked.

**Goal:** Identify the cause of the connectivity failure, restore communication, and verify the change using observable evidence.

## Why I approached it this way

My QA background taught me to establish expected behavior before changing a system. I used the same approach for cloud networking: **baseline → controlled failure → recovery validation**.

## Solution and evidence

I created Windows 10 and Ubuntu virtual machines on the same Azure virtual network. From Windows, I used ping to check the Ubuntu VM's private IP address and Wireshark to inspect traffic. I then changed an inbound NSG rule to deny ICMP and restored it afterward.

| Test | Observed result |
| --- | --- |
| ICMP allowed | Ping replies received |
| ICMP denied by NSG | Requests timed out |
| ICMP allowed again | Ping replies resumed |

**Outcome:** The controlled tests showed that the NSG rule change caused the observed **ICMP** connectivity failure in this lab. They do not establish outcomes for every protocol or a production environment.

## Business value and takeaways

The lab illustrates how engineers can isolate network-policy issues, validate infrastructure changes, and distinguish connectivity symptoms from application failures. It reinforced the importance of comparing results before and after a change rather than guessing.

## Reproducible Terraform extension

The repository now includes a Terraform baseline under terraform/ that creates:

- An Azure resource group, virtual network, and subnet.
- A Network Security Group associated with the subnet.
- An explicit ICMP allow rule for intra-VNet traffic.
- An optional higher-priority ICMP deny rule to reproduce the controlled failure.
- Optional SSH and RDP rules with source restrictions.

The Terraform configuration creates network resources only. It does not create Windows or Linux VMs, public IPs, or a Wireshark host. The original screenshots and results remain historical lab evidence.

### Validate and deploy

Use Terraform 1.9 or later and set your Azure subscription context before initializing:

~~~bash
az login
az account set --subscription YOUR_SUBSCRIPTION_ID
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
cp terraform/terraform.tfvars.example terraform/terraform.tfvars

cd terraform
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
~~~

The default SSH rule allows traffic only from the VirtualNetwork service tag. RDP is disabled by default. If you enable RDP, provide a narrow approved source CIDR; do not open port 3389 to the internet.

To reproduce the ICMP deny test, set deny_icmp_for_lab = true in terraform.tfvars and apply. Restore communication by setting it back to false and applying again.

### Automated connectivity checks

From an authorized Windows client that can reach the test subnet, run:

~~~powershell
./scripts/Test-NsgConnectivity.ps1 -LinuxPrivateIp 10.20.1.10 -ExpectedIcmp Allow -DnsName example.com
~~~

After applying the temporary deny rule:

~~~powershell
./scripts/Test-NsgConnectivity.ps1 -LinuxPrivateIp 10.20.1.10 -ExpectedIcmp Deny
~~~

The script checks ICMP, SSH TCP connectivity, and optional DNS resolution. It can also check RDP when a Windows VM address is provided. These checks must be run from the correct network location; a failed ping alone does not prove that an NSG is responsible.

A GitHub Actions workflow validates Terraform formatting and configuration without deploying Azure resources.

## Full technical walkthrough

**[View the 13-step lab, screenshots, protocol tests, and troubleshooting notes](docs/lab-walkthrough.md).**

*This was a historical hands-on lab, not a production incident. No downtime reduction or cost savings were measured.*
