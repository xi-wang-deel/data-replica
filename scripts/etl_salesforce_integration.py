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
sc = SparkContext()
glueContext = GlueContext(sc)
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

###################
### READ TABLES ###
###################

contract = glueContext.create_dynamic_frame.from_catalog(database="db-deel-demo",
                                                             table_name="deel_demodeel_public_contract").toDF()
profile = glueContext.create_dynamic_frame.from_catalog(database="db-deel-demo",
                                                        table_name="deel_demodeel_public_profile").toDF()
team_profiles = glueContext.create_dynamic_frame.from_catalog(database="db-deel-demo",
                                                        table_name="deel_demodeel_public_teamprofiles").toDF()

# Direct query for invoice due to Null and NaN values (Glue always tries to infer schema)

query = """
    (select 
    coalesce(nullif(adjustment, 'NaN'), 0) as adjustment,
    coalesce(nullif(amount, 'NaN'), 0) as amount,
    contract_id, 
    contractor_id, 
    created_at, 
    currency,
    coalesce(nullif(deel_fee, 'NaN'), 0) as deel_fee,  -- deel_fee has both null and NaN values
    deleted_at,
    description,
    coalesce(nullif(exchange_fee, 'NaN'), 0) as exchange_fee,
    exchange_fees,
    coalesce(nullif(fee, 'NaN'), 0) as fee,
    filename,
    id,
    internal_tx_id,
    invoice_id,
    is_auto,
    is_early_paid,
    is_paid_to_contractor,
    money_received_at,
    paid_at,
    payment_currency,
    payment_fees,
    payment_method,
    payment_method_id,
    period_end,
    period_start,
    rates,
    ref,
    root_invoice_id,
    status,
    team_id,
    terminate_contract_after_payment,
    tx_id,
    updated_at,
    user_id,
    contractor_team_id,
    preserve,
    charge_back,
    contractor_tx_id,
    type
    from invoice) as invoice
    """

invoice = spark.read.format("jdbc").option(
    "url", f"jdbc:postgresql://{demo_db_host}:{demo_db_port}/{demo_db}").option(
    "driver", "org.postgresql.Driver").option(
    "dbtable", query).option(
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
