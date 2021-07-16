# Boiler plate, just copy and paste this everywhere
import sys
from awsglue.transforms import *
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from awsglue.dynamicframe import DynamicFrame

# Extra imports
from functools import reduce
from pyspark.sql.functions import col, split, regexp_extract, coalesce
from pyspark.sql.types import json, StructType, StructField, StringType, ArrayType, DateType, DecimalType, DoubleType, IntegerType, BooleanType, TimestampType

# Similar to a Spark Context
glueContext = GlueContext(SparkContext.getOrCreate())
spark = glueContext.spark_session

#######################
### DATABASE DETAILS###
#######################

# AWS Secrets Manager
from utils.config import get_secret

# Constants
region_name = "eu-west-1"

# Get salesforce write credentials
salesforce_secret_name = "salesforce/db/salesforce"
salesforce_db_credentials = json.loads(get_secret(salesforce_secret_name, region_name))
salesforce_db_host = salesforce_db_credentials.get("host")
salesforce_db_port = salesforce_db_credentials.get("port")
salesforce_db = salesforce_db_credentials.get("dbClusterIdentifier")
salesforce_db_username = salesforce_db_credentials.get("username")
salesforce_db_password = salesforce_db_credentials.get("password")

# Get demo db read credentials
demo_db_secret_name = "demo/db/deel"
demo_db_credentials = json.loads(get_secret(demo_db_secret_name, region_name))
demo_db_host = demo_db_credentials.get("host")
demo_db_port = demo_db_credentials.get("port")
demo_db = demo_db_credentials.get("dbClusterIdentifier")
demo_db_username = demo_db_credentials.get("username")
demo_db_password = demo_db_credentials.get("password")

# Get prod db read credentials
prod_db_secret_name = "prod/db/deel"
prod_db_credentials = json.loads(get_secret(prod_db_secret_name, region_name))
prod_db_host = prod_db_credentials.get("host")
prod_db_port = prod_db_credentials.get("port")
prod_db = prod_db_credentials.get("dbClusterIdentifier")
prod_db_username = prod_db_credentials.get("username")
prod_db_password = prod_db_credentials.get("password")

###################
### READ TABLES ###
###################

# Contract
contract_query = """
    (select 
    p.email,
    split_part(split_part(p.email, '@', 2), '.', 1) as email_domain,
    p.name as full_name,
    split_part(p.name, ' ', 1) as first_name,
    reverse(split_part(reverse(p.name), ' ', 1)) as last_name,
    p.company::json->>'legalCompanyName' as company_name,
    c.*
    from contract c
    left join profile p on c.client_id = p.id and p.profile_type = 'client') as contract
    """

contract = spark.read.format("jdbc").option(
    "url", f"jdbc:postgresql://{demo_db_host}:{demo_db_port}/{demo_db}").option(
    "driver", "org.postgresql.Driver").option(
    "dbtable", contract_query).option(
    "user", demo_db_username).option(
    "password", demo_db_password).load()

# Profile
profile_query = """
    (select 
    split_part(split_part(p.email, '@', 2), '.', 1) as email_domain,
    p.name as full_name,
    split_part(p.name, ' ', 1) as first_name,
    reverse(split_part(reverse(p.name), ' ', 1)) as last_name,
    p.company::json->>'legalCompanyName' as company_name,
    'profile_created' as lead_source,
    p.created_at,
    p.id,
    p.email,
    p.profile_type,
    p.username,
    p.user_id,
    date_part('year', age(dob)) as age,
    p.company::json->>'type' as entity_type,
    p.company::json->>'country' as company_country,
    p.company::json->>'entityType' as company_type,
    p.deel_fee_percent,
    p.is_auto_withdraw_enabled,
    p.last_login,
    p.timezone,
    p.currency,
    p.country,
    p.flags,
    p.last_team,
    p.personal_team,
    p.company_id,
    p.kyc,
    p.is_eor_enabled,
    p.is_eor,
    p.updated_at,
    p.is_own_shareholder
    from profile p
    where p.profile_type = 'client'
    and p.email not ilike '%test%'
    and p.email not ilike '%letsdeel%'
    and p.email not ilike '%gmail%'
    and p.company::json->>'type' = 'company') as profile
    """

profile = spark.read.format("jdbc").option(
    "url", f"jdbc:postgresql://{prod_db_host}:{prod_db_port}/{prod_db}").option(
    "driver", "org.postgresql.Driver").option(
    "dbtable", profile_query).option(
    "user", prod_db_username).option(
    "password", prod_db_password).load()

# Team Profiles
team_profiles_query = """
    (select 
    split_part(split_part(p.email, '@', 2), '.', 1) as email_domain,
    p.name as full_name,
    split_part(p.name, ' ', 1) as first_name,
    reverse(split_part(reverse(p.name), ' ', 1)) as last_name,
    p.company::json->>'legalCompanyName' as company_name,
    tp.role,
    tp."ProfileId" as profile_id,
    tp."TeamId" as team_id,
    tp.approver
    from "TeamProfiles" tp
    left join profile p on tp."ProfileId" = p.id) as team_profiles
    """

team_profiles = spark.read.format("jdbc").option(
    "url", f"jdbc:postgresql://{prod_db_host}:{prod_db_port}/{prod_db}").option(
    "driver", "org.postgresql.Driver").option(
    "dbtable", team_profiles_query).option(
    "user", prod_db_username).option(
    "password", prod_db_password).load()

# Direct query for invoice due to Null and NaN values (Glue always tries to infer schema)
invoice_query = """
    (select 
    p.email,
    split_part(split_part(p.email, '@', 2), '.', 1) as email_domain,
    p.name as full_name,
    split_part(p.name, ' ', 1) as first_name,
    reverse(split_part(reverse(p.name), ' ', 1)) as last_name,
    p.company::json->>'legalCompanyName' as company_name,
    coalesce(nullif(i.adjustment, 'NaN'), 0) as adjustment,
    coalesce(nullif(i.amount, 'NaN'), 0) as amount,
    i.contract_id, 
    i.contractor_id, 
    i.created_at, 
    i.currency,
    coalesce(nullif(i.deel_fee, 'NaN'), 0) as deel_fee,  -- deel_fee has both null and NaN values
    i.deleted_at,
    i.description,
    coalesce(nullif(i.exchange_fee, 'NaN'), 0) as exchange_fee,
    i.exchange_fees,
    coalesce(nullif(i.fee, 'NaN'), 0) as fee,
    i.filename,
    i.id,
    i.internal_tx_id,
    i.invoice_id,
    i.is_auto,
    i.is_early_paid,
    i.is_paid_to_contractor,
    i.money_received_at,
    i.paid_at,
    i.payment_currency,
    i.payment_fees,
    i.payment_method,
    i.payment_method_id,
    i.period_end,
    i.period_start,
    i.rates,
    i.ref,
    i.root_invoice_id,
    i.status,
    i.team_id,
    i.terminate_contract_after_payment,
    i.tx_id,
    i.updated_at,
    i.user_id,
    i.contractor_team_id,
    i.preserve,
    i.charge_back,
    i.contractor_tx_id,
    i.type
    from invoice i
    left join profile p on i.user_id = p.id and p.profile_type = 'client'
    where i.root_invoice_id is null
    and i.deleted_at is null) as invoice
    """

invoice = spark.read.format("jdbc").option(
    "url", f"jdbc:postgresql://{demo_db_host}:{demo_db_port}/{demo_db}").option(
    "driver", "org.postgresql.Driver").option(
    "dbtable", invoice_query).option(
    "user", demo_db_username).option(
    "password", demo_db_password).load()

#############
### WRITE ###
#############

destination_tables = {
    'contract': contract,
    'invoice': invoice,
    'profile': profile,
    'team_profiles': team_profiles,
}

for destination_table, dataframe in destination_tables.items():
    mode = "overwrite"
    url = f"jdbc:postgresql://{salesforce_db_host}:{salesforce_db_port}/{salesforce_db}"
    properties = {
        "user": salesforce_db_username, 
        "password": salesforce_db_password,
        "driver": "org.postgresql.Driver"
        }
    dataframe.write.jdbc(url=url, table=destination_table, mode=mode, properties=properties)
