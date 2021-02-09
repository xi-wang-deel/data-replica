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
from pyspark.sql.types import json, StringType, ArrayType, DateType

# Similar to a Spark Context
glueContext = GlueContext(SparkContext.getOrCreate())

###################
### READ TABLES ###
###################

contract = glueContext.create_dynamic_frame.from_catalog(database="db-deel-demo",
                                                             table_name="deel_demodeel_public_contract").toDF()
invoice = glueContext.create_dynamic_frame.from_catalog(database="db-deel-demo",
                                                        table_name="deel_demodeel_public_invoice").toDF()
profile = glueContext.create_dynamic_frame.from_catalog(database="db-deel-demo",
                                                        table_name="deel_demodeel_public_profile").toDF()
team_profiles = glueContext.create_dynamic_frame.from_catalog(database="db-deel-demo",
                                                        table_name="deel_demodeel_public_teamprofiles").toDF()
##################################
### DATABASE DETAILS FOR WRITE ###
##################################

# AWS Secrets Manager
from utils.config import get_secret

# Constants
region_name = "eu-west-1"
secret_name = "salesforce/db/salesforce"

# Get credentials
demo_db_credentials = json.loads(get_secret(secret_name, region_name))
demo_db_host = demo_db_credentials.get("host")
demo_db_port = demo_db_credentials.get("port")
demo_db_db = demo_db_credentials.get("dbClusterIdentifier")
demo_db_username = demo_db_credentials.get("username")
demo_db_password = demo_db_credentials.get("password")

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
    url = f"jdbc:postgresql://{demo_db_host}:{demo_db_port}/{demo_db_db}"
    properties = {
        "user": demo_db_username, 
        "password": demo_db_password,
        "driver": "org.postgresql.Driver"
        }
    dataframe.write.jdbc(url=url, table=destination_table, mode=mode, properties=properties)
