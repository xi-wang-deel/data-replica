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
from pyspark.sql.functions import col, split, regexp_extract, coalesce, lit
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
destination_schema = "aml"
destination_table = "payment_method_changes"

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

payment_methods = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="gluestitch_rds_paymentmethods")
payment_methods_temp = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_aml_payment_methods_temp")

##################
### MAP TABLES ###
##################

# Column names are ugly, we will rename them in a bit
payment_methods_col_map = [
    ("created_at", "created_at"),
    ("updated_at", "updated_at"),
    ("id", "id"),
    ("payment_method", "payment_method"),
    ("is_active", "is_active"),
    ("payload", "payload"),
    ("is_default", "is_default"),
    ("user_id", "profile_id"),
    ("verify_attempts", "verify_attempts"),
]

payment_methods_temp_col_map = [
    ("created_at", "created_at"),
    ("updated_at", "updated_at"),
    ("id", "id"),
    ("payment_method", "payment_method"),
    ("is_active", "is_active"),
    ("payload", "payload"),
    ("is_default", "is_default"),
    ("profile_id", "profile_id"),
    ("verify_attempts", "verify_attempts"),
]

# Switch to DataFrame
payment_methods_df = payment_methods.toDF().select([i[0] for i in payment_methods_col_map])
payment_methods_temp_df = payment_methods_temp.toDF().select([i[0] for i in payment_methods_temp_col_map])

# Rename Columns
payment_methods_df = reduce(lambda payment_methods_df, idx: payment_methods_df.withColumnRenamed(
    payment_methods_col_map[idx][0], payment_methods_col_map[idx][1]), range(len(payment_methods_col_map)), payment_methods_df)
payment_methods_temp_df = reduce(lambda payment_methods_temp_df, idx: payment_methods_temp_df.withColumnRenamed(
    payment_methods_temp_col_map[idx][0], payment_methods_temp_col_map[idx][1]), range(len(payment_methods_temp_col_map)), payment_methods_temp_df)

##################
### TEMP VIEWS ###
##################
df1 = payment_methods_df.alias("df1")
df2 = payment_methods_temp_df.alias("df2")

###########################
### COMBINE BASE TABLES ###
###########################

payment_methods_change = df1.join(df2, [df1.id == df2.id], how = 'left'). \
    withColumn('verify_attempts_change', df1.verify_attempts - coalesce(df2.verify_attempts, lit(0))). \
    select([
        df1.id.alias("payment_methods_id"),
        df1.profile_id,
        df1.updated_at,
        col('verify_attempts_change'),
        df1.is_active,
        df1.is_default,
        df1.payment_method,
        df1.payload,
    ]). \
    where(col('verify_attempts_change') > 0). \
    orderBy(df1.updated_at, ascending=False)

# TODO: Add id column
# TODO: Only events since last load

#############
### WRITE ###
#############

etl = ETL()
etl.write(df=payment_methods_change, credentials=credentials, destination_schema=destination_schema, destination_table=destination_table, mode="append")
# Replace temp view table
etl.write(df=payment_methods_df, credentials=credentials, destination_schema=destination_schema, destination_table='payment_methods_temp')
