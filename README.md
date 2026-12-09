# Azure Network Security Groups and Traffic Analysis with Wireshark

![Network traffic analysis lab](https://i.imgur.com/Ua7udoS.png)

## Project overview

This lab examines traffic between **Windows 10** and **Ubuntu** virtual machines in Azure. It combines packet inspection in Wireshark with an Azure Network Security Group (NSG) rule change to observe how allowed and blocked traffic appears from the client.

**Skills demonstrated:** Azure VM deployment, virtual network topology, NSG access control, protocol analysis, and network troubleshooting.

## Business problem

Organizations rely on communication between applications, servers, and services. A network security rule that blocks required traffic can interrupt a workflow even when the systems themselves are functioning.

**Business scenario (simulated):** A Windows system cannot reach a Linux server because its network traffic is restricted. In an operational setting, a similar issue could affect service availability or delay troubleshooting.

**Objective:** Determine how an Azure Network Security Group (NSG) rule affects connectivity between two VMs, identify the change responsible for the observed behavior, and verify that communication is restored.

## Why I chose this approach

My QA experience has taught me to establish expected behavior and collect evidence before deciding why something failed. I applied that same method to a cloud networking exercise rather than assuming the VM or application was at fault.

I first confirmed successful ICMP communication, introduced a deliberate NSG restriction, observed the resulting behavior through `ping` and Wireshark, and then reversed the restriction and checked the outcome. Testing **before, during, and after** the change helped me isolate the effect of the network rule.

## Technical solution

I used Windows and Ubuntu virtual machines in the same Azure virtual network, with an NSG controlling inbound traffic to the Ubuntu VM. Wireshark provided packet-level visibility and the Windows command line provided an observable connectivity test.

1. **Establish a baseline:** Confirm that ICMP echo requests to the Ubuntu VM's private IP address receive replies.
2. **Introduce a controlled restriction:** Deny inbound ICMP in the Ubuntu VM's NSG and observe the ping timeouts.
3. **Restore and validate:** Allow ICMP again and verify that replies resume.

The existing screenshots and step-by-step walkthrough below document the environment, the NSG changes, and the observed results.

## Lab environment

| Component | Documented technology |
| --- | --- |
| Cloud platform | Microsoft Azure Virtual Machines |
| Windows client | Windows 10 (21H2) |
| Linux VM | Ubuntu Server 20.04 |
| Network inspection | Wireshark |
| Remote administration | Remote Desktop and SSH |
| Protocols examined | ICMP, SSH, DHCP, DNS, and RDP |

> **Historical lab:** The screenshots and steps capture the original test environment, not a current Azure security baseline. Use an authorized isolated lab and minimize public network exposure.

## Environment setup

### 1. Create the Windows virtual machine

![Windows VM creation in Azure](https://imgur.com/pxrfAke.png)

Create the Windows 10 VM in the Azure portal. Record its network and IP configuration for later traffic inspection.

### 2. Create the Ubuntu virtual machine

![Ubuntu VM creation in Azure](https://imgur.com/OBIydcc.png)

Place the Ubuntu VM on the **same virtual network** as the Windows VM. The original lab used password authentication for the Linux administrator account; SSH keys are preferable for new deployments.

### 3. Review Azure network topology

![Azure Network Watcher topology](https://imgur.com/AHG98ZO.png)

Use Azure Network Watcher to inspect how the virtual machines connect through the VNet and confirm that the lab resources share the intended network.

### 4. Connect to Windows using Remote Desktop

![Windows Remote Desktop connection](https://imgur.com/ZKVMzhZ.png)

The original walkthrough accessed the Windows VM through its Azure-assigned public IP. Limit RDP access to approved source addresses when recreating a lab; do not broadly expose port 3389.

### 5. Install Wireshark and prepare the command prompt

![Wireshark installation and Command Prompt](https://imgur.com/1bzjijP.png)

Install Wireshark on the Windows VM, select the appropriate network interface (Ethernet in the original lab), and open Command Prompt for connectivity tests.

## Protocol tests and recorded observations

### 6. Observe ICMP echo traffic

![ICMP traffic in Wireshark](https://imgur.com/wU4rB7V.png)

- Filter Wireshark for ICMP traffic.
- From Windows, start a continuous ping to the Ubuntu VM's **private IP address** (the original lab used `ping -t`).
- Observe the echo-request and echo-reply activity.

**Recorded observation:** Ping responses were received before the NSG change.

### 7. Block inbound ICMP in the Ubuntu NSG

![Deny ICMP in an Azure NSG rule](https://imgur.com/76V2Ota.png)

The lab changed an inbound NSG rule for the Ubuntu VM to **Deny** ICMP traffic.

### 8. Confirm the blocked ICMP behavior

![Timed-out ping after NSG rule change](https://imgur.com/2jU73tp.png)

Inspect the continuing ping output alongside the packet capture.

**Recorded observation:** Echo requests timed out after the deny rule was applied. This demonstrates the effect of the network access policy from the client's perspective.

### 9. Re-enable ICMP in the lab

![Allow ICMP in Azure NSG](https://imgur.com/ZKrvav7.png)

The original lab changed the ICMP rule back to **Allow** and observed successful ping responses again. In a new environment, restore the intended least-privilege network policy after testing.

### 10. Observe SSH traffic

![SSH connection traffic in Wireshark](https://imgur.com/A7TEPKV.png)

Initiate an SSH connection from Windows to the Ubuntu VM's private address and inspect the captured packets. The original notes describe signing in with the Linux test account and then exiting the connection.

**Important distinction:** SSH establishes a remote shell over TCP; it is not an ICMP ping test.

### 11. Observe DHCP-related activity

![DHCP analysis in Wireshark](https://imgur.com/l4yibXJ.png)

The original Windows command was `ipconfig /renew`. The notes indicate that the private IP appeared unchanged afterward.

**Interpretation:** Retaining an IP after renewal is possible; this observation alone does not confirm that DHCP was inactive.

### 12. Observe DNS lookups

![DNS lookup capture for disney.com](https://imgur.com/oAkJxh4.png)

![DNS lookup capture for google.com](https://imgur.com/NGDZ6K5.png)

The lab ran `nslookup` for **disney.com** and **google.com** and inspected DNS traffic in Wireshark. The capture demonstrates name-resolution requests and responses; DNS queries are distinct from ICMP echo traffic.

### 13. Observe RDP session traffic

![RDP TCP traffic in Wireshark](https://imgur.com/SINJZGy.png)

The documented Wireshark display filter was:

```text
tcp.port == 3389
```

While the Remote Desktop session was active, packets associated with RDP were visible. This reflects activity in the test session; it does not imply that RDP traffic is always present on every network.

## Results summary

| Test | Action | Observation described in the original lab |
| --- | --- | --- |
| ICMP allowed | Ping Ubuntu private IP | Replies received |
| ICMP denied | Change inbound Ubuntu NSG rule | Ping requests timed out |
| ICMP restored | Re-enable ICMP | Replies resumed |
| SSH | Connect to Ubuntu | SSH-related packets observed |
| DHCP | Renew Windows IP | Same private IP reported |
| DNS | Query two public domains | DNS resolution traffic observed |
| RDP | Inspect port 3389 during a session | Ongoing RDP packets observed |

## Results interpretation and business value

### What the test demonstrated

The observed ICMP behavior changed with the NSG rule:

- **Before the restriction:** Ping replies were received.
- **While ICMP was denied:** Ping requests timed out.
- **After ICMP was allowed again:** Ping replies resumed.

**Technical outcome:** The before-and-after checks support the conclusion that the deliberate NSG rule change caused the observed ICMP connectivity failure in this lab. The results do not establish how other applications or protocols would behave under every network policy.

### Why this matters to a business

- **Fault isolation:** Test whether network access rules, rather than server or application health, explain a connectivity symptom.
- **Change validation:** Compare expected and observed behavior before and after an infrastructure change.
- **Security awareness:** Understand the availability consequences of permitting or denying network traffic.
- **Operational troubleshooting:** Use connectivity tests and packet inspection to support an evidence-based diagnosis.

These are **potential operational benefits** demonstrated by a controlled lab method, not measured production improvements. This project did not measure organizational downtime, cost savings, or incident response time.

## Troubleshooting and lessons

- Confirm VMs share the expected virtual network before investigating connectivity failures.
- Test the **same client and destination** before and after an NSG change to understand policy effects.
- Pair command-line results with packet capture rather than relying on a single indicator.
- Keep NSG and remote-management rules narrowly scoped.

**Documentation limitations:** This repository contains screenshots and observations, but not packet capture (`.pcap`) exports, ARM/Bicep/Terraform configuration, or exact original NSG rule definitions. Do not interpret the README as proof of tests beyond those described.
## How I would improve this project today

As I continue developing Cloud and DevOps engineering skills, I would extend this manual lab with:

1. **Infrastructure as Code:** Define the VMs, networking, and NSG rules in Terraform so that configurations can be reviewed and reproduced.
2. **Automated validation:** Use Bash or PowerShell checks to test expected connectivity and report failures.
3. **CI/CD checks:** Add GitHub Actions validation for proposed infrastructure changes before deployment.
4. **Monitoring:** Explore Azure Monitor alerts and diagnostics for relevant infrastructure and network conditions.
5. **Rollback:** Document and test a procedure to restore the last known working network rule configuration.

**Next engineering goal:** Apply the same baseline → change → validation method to an AWS infrastructure project using Terraform and automated checks.

*These are planned enhancements and have not been implemented in this repository.*

