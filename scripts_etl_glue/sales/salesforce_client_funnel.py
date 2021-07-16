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
stitch_db_host = stitch_credentials.get("host")
stitch_db_port = stitch_credentials.get("port")
stitch_db = stitch_credentials.get("dbClusterIdentifier")
stitch_db_username = stitch_credentials.get("username")
stitch_db_password = stitch_credentials.get("password")

###################
### READ TABLES ###
###################

# Client funnel
client_funnel_query = """
    (select
    p.id as client_id,
    p.created_at as profile_created_date,
    p.email as email,
    p.kyc as kyc,
    
    pm.created_at as payment_method_added_at,
    pm.payment_method as payment_method,
    pm.is_active as payment_method_active, 

    c.id as contract_id,
    c.team_id as team_id,
    c.status as contract_status,
    c.contract_type as contract_type,
    c.created_at as contract_created_at,
    c.effective_date as contract_effective_date,
    c.country as country,
    c.client_signed_at as client_signed_at,
    c.invited_contractor_email as invited_contractor_email,
    c.contractor_signed_at as contractor_signed_at,
    
    pc.invoice_issue_date as payment_enabled_at, 
    pc.end as payment_due_at,
    pc.status as payment_status, 
    pc.created_at as first_payment_date
    
    from rds.profile p
    left join rds.contract c on c.client_id = p.id
    left join rds.payment_cycle pc on c.id = pc.contract_id
    left join rds."PaymentMethods" pm ON pm.user_id = p.id
    
    where p.profile_type = 'client' 
    and p.company is not null
    and split_part(split_part(p.email,'@', 2), '.', 1) not in ('prodware','letsdeel','icloud','yahoo','aol','googlemail','protonmail','mail','outlook','hotmail','heymail','qq','gmail')
    ) as client_funnel
    """

client_funnel = spark.read.format("jdbc").option(
    "url", f"jdbc:postgresql://{stitch_db_host}:{stitch_db_port}/{stitch_db}").option(
    "driver", "org.postgresql.Driver").option(
    "dbtable", client_funnel_query).option(
    "user", stitch_db_username).option(
    "password", stitch_db_password).load()

#############
### WRITE ###
#############

destination_tables = {
    'client_funnel': client_funnel,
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
