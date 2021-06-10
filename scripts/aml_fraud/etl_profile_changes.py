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
from pyspark.sql.functions import col, split, regexp_extract, coalesce, lit, monotonically_increasing_id, row_number, max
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

profile = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="gluestitch_rds_profile")
profile_temp = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_aml_payment_methods_temp")
profile_changes = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_aml_profile_changes")

##################
### MAP TABLES ###
##################

# Switch to DataFrame
profile_df = profile.toDF()
profile_temp_df = profile_temp.toDF()
profile_changes_df = profile_changes.toDF()

# Temp views
df1 = profile_df.alias("df1")
df2 = profile_temp_df.alias("df2")

###########################
### COMBINE BASE TABLES ###
###########################

max_id = profile_changes_df.select(max(col('id')).alias('max_id')).first().max_id

conditions_df1 = [F.when(df1[c]!=df2[c], df1[c]).otherwise("") for c in df1.columns if not c.isin(
    'id', 'updated_at', 'last_login', 'last_team')]
conditions_df2 = [F.when(df1[c]!=df2[c], df2[c]).otherwise("") for c in df1.columns if not c.isin(
    'id', 'updated_at', 'last_login', 'last_team')]

select_expr =[
                df1.updated_at, 
                F.to_json(F.struct(*conditions_df1)).alias("before"),
                F.to_json(F.struct(*conditions_df2)).alias("after"),
]

profile_change = df1.join(df2, [df1.id == df2.id], how = 'left'). \
    select(*select_expr). \
    withColumn("new_id", max_id + (row_number().over(Window().orderBy(df1.updated_at))).cast("int")). \
    select([
        col('new_id').alias('id'),
        col("updated_at"),
        col("before"),
        col("after"),
    ]). \
    orderBy('id')

#############
### WRITE ###
#############

etl = ETL()
etl.write(df=profile_change, credentials=credentials, destination_schema=destination_schema, destination_table=destination_table, mode="append")
# Replace temp view table
etl.write(df=profile_df, credentials=credentials, destination_schema=destination_schema, destination_table='profile_temp')
