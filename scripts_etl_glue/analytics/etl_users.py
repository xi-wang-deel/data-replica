import json
from awsglue.transforms import *
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from awsglue.dynamicframe import DynamicFrame

# Extra imports
from functools import reduce
from pyspark.sql.functions import col, split, regexp_extract, coalesce, when, lower
from pyspark.sql.types import json, StringType, ArrayType, DateType

# Custom libs
from utils.config import get_secret
from utils.etl import ETL

# GlueContext similar to a Spark Context
sc = SparkContext.getOrCreate()
glueContext = GlueContext(sc)
spark = glueContext.spark_session

#####################
### TABLE DETAILS ###
#####################

# Constants
region_name = "eu-west-1"
secret_name = "prod/db/stitch"
destination_schema = "analytics"
destination_table = "users"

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

users = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                            table_name="gluestitch_rds_users")

##################
### MAP TABLES ###
##################

# Column names are ugly, we will rename them in a bit
users_col_map = [
    ("attempts", "attempts"),
    ("blocked", "blocked"),
    ("createdAt", "created_at"),
    ("email", "email"),
    ("fingerprint", "fingerprint"),
    ("firebase", "firebase"),
    ("id", "id"),
    ("ip", "ip"), 
    ("loggedOutAt", "logged_out_at"),
    ("normalizedEmail", "normalized_email"),
    ("resettedAt", "resetted_at"), 
    ("source", "source"), 
    ("updatedAt", "updated_at"),
    ("userAgent", "user_agent"),
    ("verifiedAt", "verified_at"),
    ("affiliate", "old_affiliate"),
    ("reasonBlocked", "reason_blocked"),
]

# Switch to DataFrame
users_df = users.toDF().select([i[0] for i in users_col_map])

# Rename Columns
users_df = reduce(lambda users_df, idx: users_df.withColumnRenamed(
    users_col_map[idx][0], users_col_map[idx][1]), range(len(users_col_map)), users_df)

# Transform
u = users_df.alias("u")

affiliate_col = when(lower(col("u.source")).isin([
    'anton', 
    'giantvc'
    'giant vc', 
    'vanhack'
    'van hack', 
    'capbase', 
    'gustavo', 
    'peer_richelsen', 
    'remotehow', 
    'abstractops', 
    'abstract ops', 
    'autority_builders',
    'kong_basile',
    'goncalo',
    'calvin',
    'robert_kowal',
    'davidbarrientospatino', 
    'eithan.sonnino', 
    'affiliate_alexandre_bonin', 
    'partner_susa_ventures', 
    'affiliate_mike_rageon', 
    # 'yc', 
    # 'ycombinator',
    'EYisr', 
    'operations_nation', 
    'kong_basile', 
    'spiceteller', 
    'alba', 
    'daphneelaforest', 
    'calvin']), col("u.source")).otherwise(col("u.old_affiliate"))

u_new = u.select([
            col("u.attempts"),
            col("u.blocked"),
            col("u.created_at"),
            col("u.email"),
            col("u.fingerprint"),
            col("u.firebase"),
            col("u.id"),
            col("u.ip"),
            col("u.logged_out_at"),
            col("u.normalized_email"),
            col("u.resetted_at"),
            col("u.source"),
            col("u.updated_at"),
            col("u.user_agent"),
            col("u.verified_at"),
            col("u.old_affiliate"),
            col("u.reason_blocked")]).withColumn("affiliate", affiliate_col).drop(col("u.old_affiliate"))

# Write
etl = ETL()
etl.write(df=u_new, credentials=credentials, destination_schema=destination_schema, destination_table=destination_table) 