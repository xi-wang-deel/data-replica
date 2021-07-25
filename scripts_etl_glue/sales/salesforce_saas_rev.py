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
saas_rev_query = """
    (select
    i.user_id as client_id,
    pog.email as client_email,
    i.created_at,
    i.id as invoice_id,
    to_date(cast(date((i.created_at)) as TEXT),'YYYY-MM-01') as year_mon,
    coalesce(abs(i.amount), 0) / (rates::json -> 'rates' ->> i.currency)::float as saas_revenue,
    'USD' as revenue_currency,
    'saas_fees' as revenue_type,
    coalesce(i.team_id, tp."TeamId") as team_id,
    coalesce(p.id, pt.id) as team_owner_id,
    coalesce(p.email, pt.email) as team_owner_email,
    coalesce(p.country, pt.country) as team_owner_country
    from rds.invoice i
    left join rds.profile pog on i.user_id = pog.id
    left join rds."Teams" te on i.team_id = te.id
    left join rds.profile p on te."ownerId" = p.id
    left join (select "ProfileId", max("TeamId") as "TeamId" from rds."TeamProfiles" group by 1) tp on (i.user_id = tp."ProfileId" and i.team_id is null)
    left join rds."Teams" tet on tp."TeamId" = tet.id
    left join rds.profile pt on te."ownerId" = pt.id
    where i.status = 'paid'
    and i.contract_id in (-207, -208)
    order by i.created_at desc
    ) as saas_rev
    """

saas_rev = spark.read.format("jdbc").option(
    "url", f"jdbc:postgresql://{stitch_db_host}:{stitch_db_port}/{stitch_db}").option(
    "driver", "org.postgresql.Driver").option(
    "dbtable", saas_rev_query).option(
    "user", stitch_db_username).option(
    "password", stitch_db_password).load()

#############
### WRITE ###
#############

destination_tables = {
    'saas_rev': saas_rev,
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
