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
    current_timestamp, date_sub, to_json, struct, DataFrame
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
destination_table = "transaction_monitoring"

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

transaction_monitoring = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_aml_transaction_monitoring")

payment_method_changes = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_aml_payment_method_changes")

##################
### MAP TABLES ###
##################

# Switch to DataFrame
transaction_monitoring_df = transaction_monitoring.toDF()
payment_method_changes_df = payment_method_changes.toDF()

##########################
### CREATE BASE TABLES ###
##########################

# 3 verify_attempts in last 24h
tm_rule1 = payment_method_changes_df. \
    filter(col("updated_at") > lit(date_sub(current_timestamp(), 1))). \
    groupBy("profile_id"). \
    agg({'verify_attempts_change':'sum'}). \
    withColumnRenamed("SUM(verify_attempts_change)", "sum_verify_attempts"). \
    where(col('sum_verify_attempts') >= 3). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(1)). \
    withColumn('payload', to_json(struct("sum_verify_attempts"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'payload'])

# 10 verify_attempts all time
tm_rule2 = payment_method_changes_df. \
    groupBy("profile_id"). \
    agg({'verify_attempts_change':'sum'}). \
    withColumnRenamed("SUM(verify_attempts_change)", "sum_verify_attempts"). \
    where(col('sum_verify_attempts') >= 10). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(2)). \
    withColumn('payload', to_json(struct("sum_verify_attempts"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'payload'])

###########################
### COMBINE BASE TABLES ###
###########################

rule_dfs = [tm_rule1, tm_rule2]
max_id = transaction_monitoring_df.select(max(col('id')).alias('max_id')).first().max_id

tm_rules_base = reduce(DataFrame.unionAll, rule_dfs). \
    withColumn("new_id", max_id + (row_number().over(Window().orderBy('tm_rule_id', 'created_at'))).cast("int")). \
    select([col('new_id').alias('id'), 'created_at', 'tm_rule_id', 'profile_id', 'payload']). \
    orderBy('id')

# Don't retrigger rule if already triggered
tm_rules_base.createOrReplaceTempView("tm_rules_base")
transaction_monitoring_df.createOrReplaceTempView("transaction_monitoring_df")

# Using sql as much cleaner than spark syntax for this purpose
tm_rules = spark.sql("""
    select
    a.*
    from tm_rules_base a 
    left join transaction_monitoring_df b on a.tm_rule_id = b.tm_rule_id and a.profile_id = b.profile_id and b.tm_rule_id = 1 and b.created_at >= now() - interval 1 day
    left join transaction_monitoring_df c on a.tm_rule_id = c.tm_rule_id and a.profile_id = c.profile_id and c.tm_rule_id > 1
    where b.tm_rule_id is null
    and c.tm_rule_id is null
    order by a.id
"""
)

# TODO: Use PaymentMethod.updated_at to check 5 methods last month, 10 methods all time
# TODO: Contractor withdrawal methods

#############
### WRITE ###
#############

etl = ETL()
etl.write(df=tm_rules, credentials=credentials, destination_schema=destination_schema, destination_table=destination_table, mode="append")
