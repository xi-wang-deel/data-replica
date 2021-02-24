# Boiler plate, just copy and paste this everywhere
import json
from awsglue.transforms import *
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from awsglue.dynamicframe import DynamicFrame

# Extra imports
from functools import reduce
from pyspark.sql.functions import col, split, regexp_extract

# AWS Secrets Manager
from utils.config import get_secret

# Similar to a Spark Context
glueContext = GlueContext(SparkContext.getOrCreate())

# Constants
region_name = "eu-west-1"
secret_name = "prod/db/stitch"
destination_table = "analytics.base_salesforce"

# Get credentials
stitch_credentials = json.loads(get_secret(secret_name, region_name))
db_stitch_host = stitch_credentials.get("host")
db_stitch_port = stitch_credentials.get("port")
db_stitch_db = stitch_credentials.get("dbClusterIdentifier")
db_stitch_username = stitch_credentials.get("username")
db_stitch_password = stitch_credentials.get("password")

# Read tables
sf_lead = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_deel_salesfroce_lead")
sf_user = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_deel_salesfroce_user")
sf_account = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_deel_salesfroce_account")
sf_contact = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_deel_salesfroce_contact")
sf_opportunity = glueContext.create_dynamic_frame.from_catalog(database="db-stitch", table_name="gluestitch_deel_salesfroce_opportunity")

# Column names are ugly, we will rename them in a bit
lead_col_map = [
    ("CreatedDate", "lead_created_at"),
    ("Id", "lead_id"),
    ("OwnerId", "lead_owner_id"),
    ("LeadSource", "lead_source"), 
    ("Email", "lead_email"), 
    ("FirstName", "lead_first_name"), 
    ("MiddleName", "lead_middle_name"), 
    ("LastName", "lead_last_name"),
    ("Title", "lead_title"),
    ("Company", "lead_company"),
    ("Country", "lead_country"), 
    ("Status", "lead_status"), 
    ("First_Demo_Date__c", "lead_first_demo_date"), 
    ("No_Show_Date__c", "lead_no_show_date"),
    ("SDR_Owner__c", "lead_sdr_owner_email"),
    ("ConvertedAccountId", "lead_converted_account_id"),
]

user_col_map = [
    ("Id", "user_id"),
    ("Name", "user_name"),
    ("Email", "user_email"),
]

account_col_map = [
    ("Id", "account_id"), 
    ("SystemModstamp", "account_created_at"),
    ("AccountSource", "account_source"),
    ("OwnerId", "account_owner_id"),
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
]

# Switch to DataFrame
sf_lead_df = sf_lead.toDF().select([i[0] for i in lead_col_map])
sf_user_df = sf_user.toDF().select([i[0] for i in user_col_map])
sf_account_df = sf_account.toDF().select([i[0] for i in account_col_map])
sf_contact_df = sf_contact.toDF().select([i[0] for i in contact_col_map])
sf_opportunity_df = sf_opportunity.toDF().select([i[0] for i in opportunity_col_map])

# Rename Columns
sf_lead_df = reduce(lambda sf_lead_df, idx: sf_lead_df.withColumnRenamed(lead_col_map[idx][0], lead_col_map[idx][1]), range(len(lead_col_map)), sf_lead_df)
sf_user_df = reduce(lambda sf_user_df, idx: sf_user_df.withColumnRenamed(user_col_map[idx][0], user_col_map[idx][1]), range(len(user_col_map)), sf_user_df)
sf_account_df = reduce(lambda sf_account_df, idx: sf_account_df.withColumnRenamed(account_col_map[idx][0], account_col_map[idx][1]), range(len(account_col_map)), sf_account_df)
sf_contact_df = reduce(lambda sf_contact_df, idx: sf_contact_df.withColumnRenamed(contact_col_map[idx][0], contact_col_map[idx][1]), range(len(contact_col_map)), sf_contact_df)
sf_opportunity_df = reduce(lambda sf_opportunity_df, idx: sf_opportunity_df.withColumnRenamed(opportunity_col_map[idx][0], opportunity_col_map[idx][1]), range(len(opportunity_col_map)), sf_opportunity_df)

# Transform
l = sf_lead_df.alias("l")
ul = sf_user_df.alias("ul")
ulsdr = sf_user_df.alias("ulsdr")
a = sf_account_df.alias("a")
ua = sf_user_df.alias("ua")
c = sf_contact_df.alias("c")
o = sf_opportunity_df.alias("o")
uo = sf_user_df.alias("uo")
uosdr = sf_user_df.alias("uosdr")
lead_domain_col = regexp_extract(col("l.lead_email"), "(?<=@)[^.]+(?=\\.)", 0).alias("lead_email_domain")
contact_domain_col = regexp_extract(col("c.contact_email"), "(?<=@)[^.]+(?=\\.)", 0).alias("contact_email_domain")

r = l.join(ul, col("ul.user_id") == col("l.lead_owner_id"), how='left')\
.join(ulsdr, col("ulsdr.user_email") == col("l.lead_sdr_owner_email"), how='left')\
.join(a, col("a.account_id") == col("l.lead_converted_account_id"), how='full')\
.join(ua, col("ua.user_id") == col("a.account_owner_id"), how='left')\
.join(c, col("c.account_id") == col("a.account_id"), how='left')\
.join(o, col("o.account_id") == col("a.account_id"), how='left')\
.join(uo, col("uo.user_id") == col("o.opportunity_owner_id"), how='left')\
.join(uosdr, col("uosdr.user_email") == col("o.opportunity_sdr_email"), how='left')\
.orderBy("l.lead_created_at", ascending=False)\
.select([
    col("l.lead_id"), 
    col("l.lead_created_at"),
    col("l.lead_source"), 
    col("l.lead_email").alias("email"), 
    lead_domain_col,
    col("l.lead_first_name"), 
    col("l.lead_middle_name"), 
    col("l.lead_last_name"), 
    col("l.lead_title"),
    col("l.lead_company"), 
    col("l.lead_country"), 
    col("l.lead_status"), 
    col("l.lead_first_demo_date"), 
    col("l.lead_no_show_date"), 
    col("ul.user_name").alias("lead_ae"), 
    col("ul.user_email").alias("lead_ae_email"), 
    col("ulsdr.user_name").alias("lead_sdr"), 
    col("ulsdr.user_email").alias("lead_sdr_email"), 
    col("a.account_id"),
    col("a.account_created_at"), 
    col("a.account_source"),
    col("ua.user_name").alias("account_ae"), 
    col("ua.user_email").alias("account_ae_email"), 
    col("c.contact_id"), 
    col("c.contact_created_at"),
    col("c.contact_first_name"),
    col("c.contact_last_name"),
    col("c.contact_email"),
    contact_domain_col,
    col("c.contact_title"),
    col("o.opportunity_id"), 
    col("o.opportunity_created_at"),
    col("o.opportunity_name"), 
    col("o.opportunity_sales_qualified"), 
    col("o.opportunity_first_demo_date"),
    col("o.opportunity_no_show_date"),
    col("o.opportunity_won_flag"),
    col("o.opportunity_loss_reason"),
    col("o.opportunity_closed_at"),
    col("o.opportunity_onboarding_completed_at"),
    col("uo.user_name").alias("opportunity_ae"), 
    col("uo.user_email").alias("opportunity_ae_email"), 
    col("uosdr.user_name").alias("opportunity_sdr"), 
    col("uosdr.user_email").alias("opportunity_sdr_email"), 
])

mode = "overwrite"
url = f"jdbc:postgresql://{db_stitch_host}:{db_stitch_port}/{db_stitch_db}"
properties = {
    "user": db_stitch_username, 
    "password": db_stitch_password,
    "driver": "org.postgresql.Driver"
    }
r.write.jdbc(url=url, table=destination_table, mode=mode, properties=properties)
