# Azure Network Security Groups and Traffic Analysis

![Azure networking lab](https://i.imgur.com/Ua7udoS.png)

**Azure VMs · Network Security Groups · Wireshark · Windows · Ubuntu · ICMP / SSH / DNS / RDP**

## Business problem

A misconfigured network security rule can interrupt communication between otherwise healthy systems. In this **simulated business scenario**, a Windows client could not reach a Linux server because network traffic was blocked.

**Goal:** Identify the cause of the connectivity failure, restore communication, and verify the change using observable evidence.

## Why I approached it this way

My QA background taught me to establish expected behavior before changing a system. I used the same approach for cloud networking: **baseline → controlled failure → recovery validation**.

## Solution and evidence

I created Windows 10 and Ubuntu virtual machines on the same Azure virtual network. From Windows, I used `ping` to check the Ubuntu VM's private IP address and Wireshark to inspect traffic. I then changed an inbound NSG rule to deny ICMP and restored it afterward.

| Test | Observed result |
| --- | --- |
| ICMP allowed | Ping replies received |
| ICMP denied by NSG | Requests timed out |
| ICMP allowed again | Ping replies resumed |

**Outcome:** The controlled tests showed that the NSG rule change caused the observed **ICMP** connectivity failure in this lab. They do not establish outcomes for every protocol or a production environment.

## Business value and takeaways

The lab illustrates how engineers can isolate network-policy issues, validate infrastructure changes, and distinguish connectivity symptoms from application failures. It reinforced the importance of comparing results before and after a change rather than guessing.

**Next steps (not yet implemented):** Reproduce the setup with Terraform, automate connectivity checks, and document monitoring and rollback. I plan to apply these lessons to AWS as well.

## Full technical walkthrough

**[View the 13-step lab, screenshots, protocol tests, and troubleshooting notes](docs/lab-walkthrough.md).**

*This was a historical hands-on lab, not a production incident. No downtime reduction or cost savings were measured.*
