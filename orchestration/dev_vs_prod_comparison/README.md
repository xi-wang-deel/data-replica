# Development vs Production Comparison  

## Overview

This local tool aims to show the differences between DEV and PROD models via aggregations. In turn, we are able to know what impacts will affect models in the production environment prior to merging.

## Prerequisites

In order to start from an identical position in both development and production environments, we will be required to drop our snowflake table in question and clone it again.

It is very important that you only run these commands for **your sandbox** environment!
## Workflow Examples

### 1. Align DEV and PROD via command line 

Ensure that the dev_vs_prod_comparison.yml has the correct dev_database argument filled and then run:
```bash
dev_vs_prod_comparison clone
```
This will drop the development table and recreate a transient table cloned on PROD data for accurate comparison.


### 2. Build the local version of your dbt model
```bash
dbtc build -s int_fintech_credit_notes
```

### 3. Configure the comparison script .yml file
```bash
data/orchestration/dev_vs_prod_comparison/dev_vs_prod_comparison.yml
```
### 4. Run dev vs prod comparison command
```bash
dev_vs_prod_comparison
```
