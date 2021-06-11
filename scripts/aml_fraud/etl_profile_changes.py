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
from pyspark.sql.functions import col, split, regexp_extract, coalesce, lit, monotonically_increasing_id, row_number, max, \
    current_timestamp, date_sub, to_json, struct, DataFrame, concat, get_json_object, to_json, countDistinct
from pyspark.sql import functions as F
from pyspark.sql.types import json, StringType, ArrayType, DateType
from pyspark.sql.window import Window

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
destination_schema = "aml"
destination_table = "profile_changes"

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

profile = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="gluestitch_rds_profile")
profile_temp = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_aml_profile_temp")
profile_changes = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_aml_profile_changes")

##################
### MAP TABLES ###
##################

# Switch to DataFrame
profile_df = profile.toDF()
profile_temp_df = profile_temp.toDF()
profile_changes_df = profile_changes.toDF()

###########################
### COMBINE BASE TABLES ###
###########################

df1 = profile_df. \
    withColumn('company_type', get_json_object(col("company"), '$.type')). \
    withColumn('company_name', get_json_object(col("company"), '$.legalCompanyName')). \
    withColumn('company_shareholders', get_json_object(col("company"), '$.shareholders')). \
    select(col("id").alias("profile_id"), "updated_at", "email", "dob", "is_own_shareholder", "company_type", "company_name", "company_shareholders")

df2 = profile_temp_df. \
    withColumn('company_type', get_json_object(col("company"), '$.type')). \
    withColumn('company_name', get_json_object(col("company"), '$.legalCompanyName')). \
    withColumn('company_shareholders', get_json_object(col("company"), '$.shareholders')). \
    select(col("id").alias("profile_id"), "updated_at", "email", "dob", "is_own_shareholder", "company_type", "company_name", "company_shareholders")

max_id = profile_changes_df.select(max(col('id')).alias('max_id')).first().max_id
conditions_ = [F.when(df1[c]!=df2[c], lit(c)).otherwise("") for c in df1.columns if c not in ['profile_id', 'updated_at']]

profile_change = df1.join(df2, "profile_id", how='inner'). \
    withColumn("changed_columns", F.array_remove(F.array(*conditions_), "")). \
    filter(F.size(col("changed_columns")) > 0). \
    withColumn("id", max_id + (row_number().over(Window().orderBy(df2.updated_at))).cast("int")). \
    select([col('id'),
            col('profile_id'),
            *[df2[c] for c in df2.columns if c != 'profile_id'],  # lose df2.profile_id column on join
            col("changed_columns"),
    ]). \
    orderBy("id")

#############
### WRITE ###
#############

etl = ETL()
etl.write(df=profile_change, credentials=credentials, destination_schema=destination_schema, destination_table=destination_table, mode="append")
# Replace temp view table
etl.write(df=profile_df, credentials=credentials, destination_schema=destination_schema, destination_table='profile_temp')
