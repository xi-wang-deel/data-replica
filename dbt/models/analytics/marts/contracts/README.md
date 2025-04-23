# Contracts Schema
## Overview
This Schema models main Contract data objects that are critical to various Contract Verticals such as EOR, IC, PEO, etc.
The Contracts directory is divided into Sub-directories that contains models essential for each Contract vertical such as 
Contactors, EOR, PEO, Benefits, Shield, etc.


## Schema Structure
### Foundational Dimension Tables
The main model that feeds this schema is `int_contracts`. Most important analytics models in this schema consumes from `int_contracts`.
Conversely, `int_contracts` consolidates various intermediate models pertaining to different sub-domains of Contracts data.

`dim_contracts` is the main analytical model that surfaces the fields in `int_contracts`. This is treated as the "universal" Analytics model
for contracts, meaning that most data you'd want to retrieve about any contract type will likely be present in this table.

In the meantime, `dim_eor_contracts` and `dim_peo_contracts` include everything from `int_contracts` while adding additional vertical-specific dimensions to ensure parity.
In general, an EOR stakeholder will find any data points they would like to retrieve about an EOR contract in `dim_eor_contracts`. Likewise for `dim_peo_contracts`.

The full names of the aforementioned tables, including schemas, are as follows: 

- `transformation.contracts.int_contracts`
- `analytics.core.dim_contracts`
- `analytics.eor.dim_eor_contracts`
- `analytics.peo.dim_peo_contracts`

## Entity-Relationship Diagram (ERD)
The Entity-Relationship Diagram (ERD) for the Core Schema visually represents the relationships between the core objects and the various activity and metric tables. This diagram is essential for understanding how different data objects interact within the schema and how they relate to the broader data architecture at Deel.

🚧 This section is a work in progress...

## Useful Resources

### Glossary

[This Glossary](https://docs.google.com/document/d/1fYl3MrKzjAFSAmYCfKILuRyIbZ3mxaH1Jbo5m2cmQ3o/edit?pli=1&tab=t.0) explains core objects at Deel, including Contracts and their interactions with their respective Organizations, Users, Profiles, etc.
It also gives an overview of the different Contract types, which is essential knowledge in understanding Contracts tables in general..

### User Guide for Contracts Tables

[This User Guide](https://docs.google.com/document/d/1bhazgNbtZYQlVrBiHJTgXqdt_pjV8YKD5RyIJ2lZhiI/edit?tab=t.0) explains how to use Contracts Tables, both at Snowflake-level and Looker-level.
It focuses on 3 sections in particular: `dim_contracts`, its contract type-specific variations (`dim_eor_contracts` and `dim_peo_contracts`), and `fact_contracts_activity`.

### Contracts Diagram

[This Diagram](https://www.figma.com/board/QLl5BSzPx0tNkcjfbU7BVh/Worker-structure?node-id=0-1) visually shows the interactions among different workers & entities throughout different contract types.

###  🌎 Standardisation of Country/LE fields
We have defined and implemented in `int_contract_country_mapping` below list of standard fields to be used.

- `contract_country`: Country where the contract is legally based (employment country).  IC contracts will show tax residency country as a proxy as they don't have this concept.
- `contract_state`: State where the contract is legally based (employment country). This information is collected only for some countries like US or CA etc.
- `worker_residential_country`: The main address worker resides.
- `worker_tax_residence_country`: Tax residency country of the worker. This can sometimes be different than contract_country for edge cases. Only 1 tax residency country is asked on platform.
- `worker_citizen_country`: Country of citizenship. If worker has multiple nationalities, then just one of them is displayed here.
- `client_legal_entity_id`: This is the legal entity id that the worker is doing the work for. Always shows the client LE entity that the contract is associated with for all contract types.
- `client_legal_entity_country`: Country of the legal entity that the worker is doing the work for. Always shows the client LE entity that the contract is associated with for all contract types.
- `contract_owning_legal_entity_id`: The legal entity id that the contract is legally tied to. Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types.
- `contract_owning_legal_entity_country`: Country of the legal entity that the contract is legally tied to. Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types.

Anything beyond above fields are either a redundant concept or something Deel doesn't collect reliably/consistently and should be avoided for usage!

### Misc.

Other potentially useful resources include: 

1. [Contract Activity Document](https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau) - This outlines the criteria for considering each contract type as "active". At this point, this logic is applied in the backend and feeds directly to the `activated_at` timestamps of each contract.
2. [Client-Facing Help Page](https://help.letsdeel.com/hc/en-gb/articles/4407745439761-What-Types-Of-Contracts-Can-I-Create-On-Deel) - This explains the different Deel contract types from a client perspective.
3. [Termination Investigation Sheet](https://docs.google.com/spreadsheets/d/1XkBh9PciurpdsCWmA5Yr2SbyQfm85ZxQgRUAyI2mrKw/edit?gid=324085020#gid=324085020) - This consolidates all of the different timestamps per contract type that are affected by contract terminations. This knowledge is consolidated in `int_contract_terminations`.

