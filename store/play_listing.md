# Google Play listing: Cloud Admin Exam Prep

## Keyword research
Parent build list message, Nov 30 2026: pick a third IT cert prep from official exam objectives after the org dedup check. Chose AZ-104 (Azure Administrator); az900prep exists but is a different exam. Title "Cloud Admin Exam Prep" (21), neutral per the no-trademark-in-title rule; the body names the exam with a not-affiliated line. No keyword volume or competitor data supplied.

## Sources (all read Nov 30 2026)
- Study guide for Exam AZ-104: https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-104 (five domains and weights, skill lists, expected experience)
- Azure Virtual Network FAQ: https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-faq (5 reserved addresses per subnet, /29 smallest, /2 largest, IPv6 /64, no multicast or broadcast)
- Azure network security groups overview: https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview (priority 100-4096, lower first, stop on match, default rules 65000/65001/65500, stateful five-tuple, augmented rules, rule name rules)
- Data redundancy - Azure Storage: https://learn.microsoft.com/en-us/azure/storage/common/storage-redundancy (LRS/ZRS/GRS/GZRS behaviour, 11 vs 12 nines, synchronous ZRS writes, recommendations)
- What is Azure RBAC?: https://learn.microsoft.com/en-us/azure/role-based-access-control/overview (principal + definition + scope, four scope levels, additive model, deny assignments, global storage, transitive groups)
Subnet answers are computed with Python's ipaddress module; Azure reserves 5 addresses per subnet.

## Owner notes
88 questions in 4 topics (subnet math 28, NSG 22, storage 14, RBAC and blueprint 24). Storage and networking questions only cover what the fetched articles state; compute and monitoring facts were not fetched, so blueprint coverage there is domain-level only. No fee or portal-step questions. Template guard minimum lowered.

## Disclaimer
Independent study aid, not affiliated with or endorsed by Microsoft. Azure is a trademark of the Microsoft group of companies.
