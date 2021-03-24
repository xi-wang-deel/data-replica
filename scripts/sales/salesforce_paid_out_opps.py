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

# Get stitch credentials
stitch_secrets_name = 'prod/db/stitch'
stitch_credentials = json.loads(get_secret(stitch_secrets_name, region_name))
db_stitch_host = stitch_credentials.get("host")
db_stitch_port = stitch_credentials.get("port")
db_stitch_db = stitch_credentials.get("dbClusterIdentifier")
db_stitch_username = stitch_credentials.get("username")
db_stitch_password = stitch_credentials.get("password")

###################
### READ TABLES ###
###################

# SALESFORCE
sf_user = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_deel_salesfroce_user")
sf_contact = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_deel_salesfroce_contact")
sf_opportunity = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_deel_salesfroce_opportunity")

user_col_map = [
    ("Id", "user_id"),
    ("Name", "user_name"),
    ("Email", "user_email"),
]

contact_col_map = [
    ("Id", "contact_id"),
    ("AccountId", "account_id"), 
    ("SystemModstamp", "contact_created_at"),
    ("FirstName", "contact_first_name"),
    ("LastName", "contact_last_name"),
    ("Email", "contact_email"),
    ("Title", "contact_title"),
]

opportunity_col_map = [
    ("Id", "opportunity_id"),
    ("AccountId", "account_id"), 
    ("CreatedDate", "opportunity_created_at"), 
    ("Name", "opportunity_name"), 
    ("Sales_Qualified_Opportunity__c", "opportunity_sales_qualified"),
    ("First_Demo_Date__c", "opportunity_first_demo_date"), 
    ("No_Show_Date__c", "opportunity_no_show_date"),
    ("IsWon", "opportunity_won_flag"),
    ("Loss_Reason__c", "opportunity_loss_reason"),
    ("CloseDate", "opportunity_closed_at"),
    ("Onboarding_Completed_Date__c", "opportunity_onboarding_completed_at"),
    ("SDR_Owner__c", "opportunity_sdr_email"),
    ("OwnerId", "opportunity_owner_id"),
    ("LeadSource", "opportunity_lead_source"),
    ("IsDeleted", "is_deleted"),
]

# Switch to DataFrame
sf_user_df = sf_user.toDF().select([i[0] for i in user_col_map])
sf_contact_df = sf_contact.toDF().select([i[0] for i in contact_col_map])
sf_opportunity_df = sf_opportunity.toDF().select([i[0] for i in opportunity_col_map])

# Rename Columns
sf_user_df = reduce(lambda sf_user_df, idx: sf_user_df.withColumnRenamed(user_col_map[idx][0], user_col_map[idx][1]), range(len(user_col_map)), sf_user_df)
sf_contact_df = reduce(lambda sf_contact_df, idx: sf_contact_df.withColumnRenamed(contact_col_map[idx][0], contact_col_map[idx][1]), range(len(contact_col_map)), sf_contact_df)
sf_opportunity_df = reduce(lambda sf_opportunity_df, idx: sf_opportunity_df.withColumnRenamed(opportunity_col_map[idx][0], opportunity_col_map[idx][1]), range(len(opportunity_col_map)), sf_opportunity_df)

# STITCH
invoice = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                        table_name="gluestitch_rds_invoice")
contract = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                         table_name="gluestitch_rds_contract")
profile = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                        table_name="gluestitch_rds_profile")

invoice_col_map = [
    ("created_at", "created_at"),
    ("updated_at", "updated_at"),
    ("amount", "amount"),
    ("status", "status"),
    ("invoice_id", "invoice_item_id"),
    ("contract_id", "contract_id"),
    ("user_id", "profile_id"),
    ("internal_tx_id", "transaction_id"),
    ("payment_method", "payment_method"),
    ("tx_id", "transaction_item_id"),
    ("contractor_id", "contractor_id"),
    ("rates", "rates"),
    ("money_received_at", "paid_at"),
    ("team_id", "team_id"),
    ("currency", "currency"),
    ("payment_currency", "payment_currency"),
    ("deleted_at", "deleted_at"),
    ("exchange_fee", "exchange_fee"),
    ("root_invoice_id", "root_invoice_id"),
    ("id", "invoice_id"),  # invoice_id replicates a column, so make this iteration last
]

contract_col_map = [
    ("id", "contract_id"),
    ("created_at", "created_at"),
    ("name", "name"),
    ("status", "status"),
    ("client_id", "client_id"),
    ("creator_id", "creator_id"),
    ("contractor_id", "contractor_id"),
    ("contract_type", "contract_type"),
    ("completed_at", "completed_at"),
    ("client_signed_at", "client_signed_at"),
    ("contractor_signed_at", "contractor_signed_at"),
    ("country", "country"),
    ("completion_date", "completion_date"),
    ("team_id", "team_id"),
    ("invited_client_email", "invited_client_email"),
    ("invited_contractor_email", "invited_contractor_email"),
    ("currency", "currency"),
    ("effective_date", "effective_date"),
    ("timezone", "timezone"),
    ("approves", "approves"),

]

profile_col_map = [
    ("created_at", "created_at"),
    ("id", "profile_id"),
    ("email", "email"),
    ("name", "name"),
    ("profile_type", "profile_type"),
    ("user_id", "user_id"),
    ("country", "country"),
    ("kyc", "kyc"),
]

# Switch to DataFrame
invoice_df = invoice.toDF().select([i[0] for i in invoice_col_map])
contract_df = contract.toDF().select([i[0] for i in contract_col_map])
profile_df = profile.toDF().select([i[0] for i in profile_col_map])

# Rename Columns
invoice_df = reduce(lambda invoice_df, idx: invoice_df.withColumnRenamed(
    invoice_col_map[idx][0], invoice_col_map[idx][1]), range(len(invoice_col_map)), invoice_df)
contract_df = reduce(lambda contract_df, idx: contract_df.withColumnRenamed(
    contract_col_map[idx][0], contract_col_map[idx][1]), range(len(contract_col_map)), contract_df)
profile_df = reduce(lambda profile_df, idx: profile_df.withColumnRenamed(
    profile_col_map[idx][0], profile_col_map[idx][1]), range(len(profile_col_map)), profile_df)

##################
### TEMP VIEWS ###
##################
sf_user_df.createOrReplaceTempView("sf_user_df")
sf_contact_df.createOrReplaceTempView("sf_contact_df")
sf_opportunity_df.createOrReplaceTempView("sf_opportunity_df")
invoice_df.createOrReplaceTempView("invoice_df")
contract_df.createOrReplaceTempView("contract_df")
profile_df.createOrReplaceTempView("profile_df")

###############
### QUERIES ###
###############

base_payments = spark.sql("""
    select
    i.invoice_id,
    i.profile_id as client_id,
    c.contractor_id,
    c.contract_id,
    i.paid_at,
    i.paid_at,
    i.status,
    i.payment_currency,
    i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.currency)), 1) as amount_usd,
    i.amount,
    p.email,
    CASE 
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'gmail' THEN p.email
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'yahoo' THEN p.email
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'letsdeel' THEN p.email
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'aol' THEN p.email
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'googlemail' THEN p.email
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'protonmail' THEN p.email
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'outlook' THEN p.email
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'hotmail' THEN p.email
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'mail' THEN p.email
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'heymail' THEN p.email
        WHEN split(split(p.email,'@')[1], '[.]')[0] = 'qq' THEN p.email
        ELSE split(split(p.email,'@')[1], '[.]')[0]
        END as domain,
    rank() OVER (partition BY i.profile_id ORDER BY i.paid_at) as rank
    FROM invoice_df i
    left join contract_df c on i.contract_id = c.contract_id
    left join profile_df p on p.profile_id = c.client_id
    where i.status='paid'
    and i.root_invoice_id is not null 
    order by 1
""")
base_payments.createOrReplaceTempView("base_payments_df")

first_payments = spark.sql("""
    select
    paid_at as first_payment_date,
    domain,
    sum(amount_usd) as total_amount_usd,
    count(distinct contractor_id) as contractors_paid
    from base_payments_df
    where rank = 1
    group by 1,2
    order by 1
""")
first_payments.createOrReplaceTempView("first_payments_df")

sf_data = spark.sql("""
    select distinct
    o.opportunity_id,
    o.opportunity_name,
    o.account_id,
    o.opportunity_owner_id, 
    o.opportunity_first_demo_date,
    o.opportunity_lead_source,
    u.user_name as opportunity_ae, 
    o.opportunity_sdr_email,
    CASE 
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'gmail' THEN c.contact_email
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'yahoo' THEN c.contact_email
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'letsdeel' THEN c.contact_email
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'aol' THEN c.contact_email
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'googlemail' THEN c.contact_email
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'protonmail' THEN c.contact_email
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'outlook' THEN c.contact_email
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'hotmail' THEN c.contact_email
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'mail' THEN c.contact_email
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'heymail' THEN c.contact_email
        WHEN split(split(c.contact_email,'@')[1], '[.]')[0] = 'qq' THEN c.contact_email
        ELSE split(split(c.contact_email,'@')[1], '[.]')[0]
        END as sf_domain
    from sf_opportunity_df o
    left join sf_user_df u on o.opportunity_owner_id = u.user_id
    left join sf_contact_df c on o.account_id = c.account_id
    where o.is_deleted = false
""")
sf_data.createOrReplaceTempView("sf_data_df")

paid_out_opportunities = spark.sql("""
    select
    sf.opportunity_id,
    sf.opportunity_name,
    sf.opportunity_ae,
    sf.opportunity_sdr_email,
    fp.total_amount_usd,
    fp.contractors_paid,
    fp.first_payment_date,
    sf.opportunity_first_demo_date as first_demo_date,
    coalesce(opportunity_lead_source, 'Outbound-SDR') as lead_source
    from first_payments_df fp
    inner join sf_data_df sf ON lower(fp.domain) = lower(sf.sf_domain)
    order by first_payment_date DESC
""")

#############
### WRITE ###
#############

destination_tables = {
    'paid_out_opportunities': paid_out_opportunities,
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
