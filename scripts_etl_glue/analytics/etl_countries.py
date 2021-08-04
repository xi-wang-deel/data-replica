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
from pyspark.sql.functions import col, split, regexp_extract, coalesce
from pyspark.sql.types import json, StringType, ArrayType, DateType

# Custom libs
from utils.config import get_secret
from utils.etl import ETL

# GlueContext similar to a Spark Context
sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session

#####################
### TABLE DETAILS ###
#####################

# Constants
region_name = "eu-west-1"
secret_name = "prod/db/stitch"
destination_schema = "analytics"
destination_table = "countries"

# Get credentials
stitch_credentials = json.loads(get_secret(secret_name, region_name))
credentials = {
     "host": stitch_credentials.get("host"),
     "port": stitch_credentials.get("port"),
     "db": stitch_credentials.get("dbClusterIdentifier"),
     "username": stitch_credentials.get("username"),
     "password": stitch_credentials.get("password")
}

###################
### READ TABLES ###
###################

countries_df = glueContext.create_dynamic_frame_from_options(
    connection_type="s3",
    format="csv",
    connection_options={
        "paths": ["s3://deel-data/etl/data_dumps/countries.csv"]
    },
    format_options={
        "withHeader": True,
        "separator": ","
    }).toDF()

countries_df.orderBy('name')

#############
### WRITE ###
#############

etl = ETL()
etl.write(df=countries_df, credentials=credentials, destination_schema=destination_schema, destination_table=destination_table)
