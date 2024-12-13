# Contracts Schema
## Overview
This Schema models main Contract data objects that are critical to various Contract Verticals such as EOR, IC etc.
The Contracts directory is divided into Sub-directories that contains models essential for each Contract vertical such as 
Contactors, Benefits...


## Schema Structure
### Foundational Dimension Tables
The main model that feeds this schema is `int_contracts`. Most important analytics models in this schema consumes from `int_contracts`.
Specifically, `dim_eor_contracts` and `dim_peo_contracts` includes everything from `int_contracts` and adds additional vertical specific dimensions to ensure parity.


## Entity-Relationship Diagram (ERD)
The Entity-Relationship Diagram (ERD) for the Core Schema visually represents the relationships between the core objects and the various activity and metric tables. This diagram is essential for understanding how different data objects interact within the schema and how they relate to the broader data architecture at Deel.

🚧 This section is a work in progress...
