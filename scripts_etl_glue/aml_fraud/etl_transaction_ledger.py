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
from pyspark.sql.types import json, StringType, ArrayType, DateType, IntegerType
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

payment_methods = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="gluestitch_rds_paymentmethods")
payment_method_changes = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_aml_payment_method_changes")
contract = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="gluestitch_rds_contract")
invoice = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="gluestitch_rds_invoice")
profile = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="gluestitch_rds_profile")
transaction = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="gluestitch_rds_transaction")
withdrawal = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="gluestitch_rds_withdrawal")
countries = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="gluestitch_analytics_countries")
payments = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_rds_payments_payments_payment")
payments_cards = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_rds_payments_payments_creditcard")
payments_method_withdrawal = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_rds_payments_payments_method")
cards_users = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_cards_rds_users")
profile_changes = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                                table_name="stitch_aml_profile_changes")

##################
### MAP TABLES ###
##################

# Switch to DataFrame
transaction_monitoring_df = transaction_monitoring.toDF()
payment_methods_df = payment_methods.toDF()
payment_method_changes_df = payment_method_changes.toDF()
contract_df = contract.toDF()
profile_df = profile.toDF()
invoice_df = invoice.toDF()
transaction_df = transaction.toDF()
withdrawal_df = withdrawal.toDF()
countries_df = countries.toDF()
payments_df = payments.toDF()
payments_cards_df = payments_cards.toDF()
payments_method_withdrawal_df = payments_method_withdrawal.toDF()
cards_users_df = cards_users.toDF()
profile_changes_df = profile_changes.toDF()

# Create temp views for spark sql
invoice_df.createOrReplaceTempView("invoice_df ")
transaction_df.createOrReplaceTempView("transaction_df")
withdrawal_df.createOrReplaceTempView("withdrawal_df ")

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
    withColumn('metadata', to_json(struct("sum_verify_attempts"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# 10 verify_attempts all time
tm_rule2 = payment_method_changes_df. \
    groupBy("profile_id"). \
    agg({'verify_attempts_change':'sum'}). \
    withColumnRenamed("SUM(verify_attempts_change)", "sum_verify_attempts"). \
    where(col('sum_verify_attempts') >= 10). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(2)). \
    withColumn('metadata', to_json(struct("sum_verify_attempts"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# 5 unique topups accounts in 1 month (30 days)
tm_rule3 = payment_methods_df. \
    withColumnRenamed("user_id", "profile_id"). \
    withColumn('payment_identifier', concat(col("payment_method"),  # create distinct payment identifier
                coalesce(get_json_object(col("payload"), '$.last4'), lit('')), 
                coalesce(get_json_object(col("payload"), '$.country'), lit('')), 
                coalesce(get_json_object(col("payload"), '$.currency'), lit('')), 
                coalesce(get_json_object(col("payload"), '$.email'), lit('')), 
                coalesce(get_json_object(col("payload"), '$.id'), lit(''))
    )). \
    filter(col("updated_at") > lit(date_sub(current_timestamp(), 30))). \
    filter(col("profile_id").isNotNull()). \
    groupBy("profile_id"). \
    agg(countDistinct("payment_identifier")). \
    withColumnRenamed("count(DISTINCT payment_identifier)", "count_payment_methods"). \
    where(col('count_payment_methods') >= 5). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(3)). \
    withColumn('metadata', to_json(struct("count_payment_methods"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# 10 unique topups accounts all time
tm_rule4 = payment_methods_df. \
    withColumnRenamed("user_id", "profile_id"). \
    withColumn('payment_identifier', concat(col("payment_method"),  # create distinct payment identifier
                coalesce(get_json_object(col("payload"), '$.last4'), lit('')), 
                coalesce(get_json_object(col("payload"), '$.country'), lit('')), 
                coalesce(get_json_object(col("payload"), '$.currency'), lit('')), 
                coalesce(get_json_object(col("payload"), '$.email'), lit('')), 
                coalesce(get_json_object(col("payload"), '$.id'), lit(''))
    )). \
    filter(col("profile_id").isNotNull()). \
    groupBy("profile_id"). \
    agg(countDistinct("payment_identifier")). \
    withColumnRenamed("count(DISTINCT payment_identifier)", "count_payment_methods"). \
    where(col('count_payment_methods') >= 10). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(4)). \
    withColumn('metadata', to_json(struct("count_payment_methods"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# Payouts of $25k
# Use spark.sql because concat with get_json_object only works in native hive
tm_rule5 = spark.sql("""
    select
    t.user_id as profile_id,
    t.created_at,
    abs(t.amount) / get_json_object(w.rates, concat('$.rates.', t.currency)) as withdrawal_usd
    from transaction_df t
    inner join withdrawal_df w on t.id = w.internal_tx_id
    """). \
    filter(col("created_at") >  # all events since last load
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    where(col('withdrawal_usd') >= 25000). \
    withColumn('tm_rule_id', lit(5)). \
    withColumn('metadata', to_json(struct("withdrawal_usd"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# New high risk country payout
tm_rule6 = payments_df. \
    join(transaction_df, payments_df.client_ref.cast(IntegerType()) == transaction_df.id, how='left'). \
    withColumnRenamed("user_id", "profile_id"). \
    withColumn('payout_country', get_json_object(col("data"), '$.address.country')). \
    join(countries_df, col('payout_country')==col("alpha_2"), how='left'). \
    filter(col("rating") == 'High'). \
    withColumn("row_number", (row_number().over(Window().partitionBy('profile_id', 'payout_country').orderBy(payments_df.created_at))).cast("int")). \
    where(col('row_number') == 1). \
    filter(col("profile_id").isNotNull()). \
    filter(payments_df.created_at >  # all new events since last load (row_number=1)
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    withColumn('tm_rule_id', lit(6)). \
    withColumn('metadata', to_json(struct("payout_country", "rating"))). \
    select([payments_df.created_at, 'tm_rule_id', 'profile_id', 'metadata'])

# New high risk currency payout
tm_rule7 = payments_df. \
    withColumnRenamed("currency", "payout_currency"). \
    join(transaction_df, payments_df.client_ref.cast(IntegerType()) == transaction_df.id, how='left'). \
    withColumnRenamed("user_id", "profile_id"). \
    join(countries_df, col('payout_currency')==col("currency_code"), how='left'). \
    filter(col("rating") == 'High'). \
    withColumn("row_number", (row_number().over(Window().partitionBy('profile_id', 'payout_currency').orderBy(payments_df.created_at))).cast("int")). \
    where(col('row_number') == 1). \
    filter(col("profile_id").isNotNull()). \
    filter(payments_df.created_at >  # all new events since last load (row_number=1)
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    withColumn('tm_rule_id', lit(7)). \
    withColumn('metadata', to_json(struct("payout_currency", "rating"))). \
    select([payments_df.created_at, 'tm_rule_id', 'profile_id', 'metadata'])

# Any extreme risk country payout
tm_rule8 = payments_df. \
    filter(payments_df.created_at >  # all new events since last load
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    join(transaction_df, payments_df.client_ref.cast(IntegerType()) == transaction_df.id, how='left'). \
    withColumnRenamed("user_id", "profile_id"). \
    withColumn('payout_country', get_json_object(col("data"), '$.address.country')). \
    join(countries_df, col('payout_country')==col("alpha_2"), how='left'). \
    filter(col("rating") == 'Extreme'). \
    filter(col("profile_id").isNotNull()). \
    withColumn('tm_rule_id', lit(8)). \
    withColumn('metadata', to_json(struct("payout_country", "rating"))). \
    select([payments_df.created_at, 'tm_rule_id', 'profile_id', 'metadata'])

# Any extreme risk currency payout
tm_rule9 = payments_df. \
    filter(payments_df.created_at >  # all new events since last load
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    withColumnRenamed("currency", "payout_currency"). \
    join(transaction_df, payments_df.client_ref.cast(IntegerType()) == transaction_df.id, how='left'). \
    withColumnRenamed("user_id", "profile_id"). \
    join(countries_df, col('payout_currency')==col("currency_code"), how='left'). \
    filter(col("rating") == 'Extreme'). \
    filter(col("profile_id").isNotNull()). \
    withColumn('tm_rule_id', lit(9)). \
    withColumn('metadata', to_json(struct("payout_currency", "rating"))). \
    select([payments_df.created_at, 'tm_rule_id', 'profile_id', 'metadata'])

# Any extreme risk country deel card transactions
cards_users_df = cards_users_df.withColumn('nium_customer_id', get_json_object(col("integrations"), '$.NIUM.customerHashId'))
profile_df_email = profile_df.groupBy("email").agg(F.min("id").alias("profile_id"))

tm_rule10 = payments_cards_df.\
    filter(payments_cards_df.date >  # all new events since last load
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    withColumnRenamed("country", "payout_country"). \
    join(cards_users_df, payments_cards_df.customer == cards_users_df.nium_customer_id, how='inner'). \
    join(profile_df_email, cards_users_df.email == profile_df_email.email, how='inner'). \
    join(countries_df, col("payout_country")==col("alpha_2"), how='inner'). \
    filter(col("rating") == 'Extreme'). \
    filter(col('profile_id').isNotNull()). \
    withColumn('tm_rule_id', lit(10)). \
    withColumn('metadata', to_json(struct("payout_country", "rating"))). \
    select([payments_cards_df.date.alias("created_at"), 'tm_rule_id', 'profile_id', 'metadata'])

# Any extreme risk currency deel card transactions
tm_rule11 = payments_cards_df.\
    filter(payments_cards_df.date >  # all new events since last load
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    withColumnRenamed("currency", "payout_currency"). \
    join(cards_users_df, payments_cards_df.customer == cards_users_df.nium_customer_id, how='inner'). \
    join(profile_df_email, cards_users_df.email == profile_df_email.email, how='inner'). \
    join(countries_df, col("payout_currency")==col("currency_code"), how='inner'). \
    filter(col("rating") == 'Extreme'). \
    filter(col('profile_id').isNotNull()). \
    withColumn('tm_rule_id', lit(11)). \
    withColumn('metadata', to_json(struct("payout_currency", "rating"))). \
    select([payments_cards_df.date.alias("created_at"), 'tm_rule_id', 'profile_id', 'metadata'])

# Client has new contractor from high risk country
tm_rule12 = contract_df. \
    join(profile_df, contract_df.contractor_id == profile_df.id, how='inner'). \
    join(countries_df, profile_df.country == col("alpha_2"), how='inner'). \
    filter(col("rating") == 'High'). \
    withColumn("row_number", (row_number().over(Window().partitionBy('client_id', profile_df.country).orderBy(contract_df.created_at))).cast("int")). \
    where(col('row_number') == 1). \
    filter(col('client_id').isNotNull()). \
    filter(contract_df.created_at >  # all new events since last load (row_number=1)
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    withColumn('tm_rule_id', lit(12)). \
    withColumn('metadata', to_json(struct(profile_df.country.alias("country"), "rating"))). \
    select([contract_df.created_at, 'tm_rule_id', col('client_id').alias("profile_id"), 'metadata'])

# Any extreme risk country profiles
tm_rule13 = profile_df.\
    join(countries_df, col("country")==col("alpha_2"), how='inner'). \
    filter(col("rating") == 'Extreme'). \
    withColumn('tm_rule_id', lit(13)). \
    withColumn('metadata', to_json(struct("country", "rating"))). \
    select([col('updated_at').alias("created_at"), 'tm_rule_id', col('id').alias("profile_id"), 'metadata'])

# Changes to aml related details
tm_rule14 = profile_changes_df. \
    filter(col("etl_extracted_at") >  # all new events since last load
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    withColumnRenamed("etl_extracted_at", "created_at"). \
    withColumn('tm_rule_id', lit(14)). \
    withColumn('metadata', to_json(struct("changed_columns"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# Profile change before high activity, analysis showed few (150) profiles with >= 30 transaciton in 30 days
tm_rule15 = profile_changes_df. \
    filter((profile_changes_df.etl_extracted_at > lit(date_sub(current_timestamp(), 30)))). \
    join(transaction_df, [profile_changes_df.profile_id == transaction_df.user_id], how='inner'). \
    filter(
        (transaction_df.created_at > profile_changes_df.etl_extracted_at) & 
        (transaction_df.created_at <= lit(F.date_add(profile_changes_df.etl_extracted_at, 30)))
    ). \
    groupBy("profile_id"). \
    agg(F.count(lit(1)).alias("transactions_in_30_days")). \
    filter(col("transactions_in_30_days") >= 30). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(15)). \
    withColumn('metadata', to_json(struct("transactions_in_30_days"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# 5 unique withdrawal methods in 1 month (30 days)
tm_rule16 = payments_method_withdrawal_df. \
    filter(col("stage")=='PROD'). \
    withColumn("profile_id", col("client_ref").cast(IntegerType())). \
    filter(col("updated_at") > lit(date_sub(current_timestamp(), 30))). \
    filter(col("profile_id").isNotNull()). \
    groupBy("profile_id"). \
    agg(countDistinct("id").alias("count_payment_methods")). \
    where(col('count_payment_methods') >= 5). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(16)). \
    withColumn('metadata', to_json(struct("count_payment_methods"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# 10 unique withdrawal methods all time
tm_rule17 = payments_method_withdrawal_df. \
    filter(col("stage")=='PROD'). \
    withColumn("profile_id", col("client_ref").cast(IntegerType())). \
    filter(col("profile_id").isNotNull()). \
    groupBy("profile_id"). \
    agg(countDistinct("id").alias("count_payment_methods")). \
    where(col('count_payment_methods') >= 10). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(17)). \
    withColumn('metadata', to_json(struct("count_payment_methods"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# High number of transactions in a short amount of time
# tm_rule18 = transaction_df. \
#     filter(
#         (col("created_at") > lit(date_sub(current_timestamp(), 7))) &
#         (col("user_id") > 0)
#     ). \
#     withColumnRenamed("user_id", "profile_id"). \
#     groupBy("profile_id"). \
#     agg(F.count(lit(1)).alias("count_transactions")). \
#     where(col('count_transactions') >= 30). \
#     withColumn('created_at', current_timestamp()). \
#     withColumn('tm_rule_id', lit(18)). \
#     withColumn('metadata', to_json(struct("count_transactions"))). \
#     select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# Anomalous increase in overall transaction amount
tm_rule19 = spark.sql("""
    select
    date_trunc('month', created_at) as month,
    user_id as profile_id,
    sum(abs(amount) / get_json_object(rates, concat('$.rates.', currency))) as total_amount_usd
    from invoice_df
    where status='paid'
    and contract_id > 0
    and root_invoice_id is null
    and user_id > 0
    group by 1,2
    order by 1 desc, 2
    """). \
    withColumn('total_amount_usd_last', coalesce(F.lag(col("total_amount_usd")).over(Window().partitionBy("profile_id").orderBy("month")), lit(0))). \
    withColumn('amount_usd_change', col("total_amount_usd") - col("total_amount_usd_last")). \
    filter(col("month") == F.trunc(current_timestamp(), "month")). \
    filter(col("amount_usd_change") >= F.greatest(lit(250000), col("total_amount_usd_last") * 1.5)). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(19)). \
    withColumn('metadata', to_json(struct("amount_usd_change"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# Anomalous increase in overall transaction volume
tm_rule20 = invoice_df. \
    withColumn('month', F.trunc(col("created_at"), 'month')). \
    withColumnRenamed("user_id", "profile_id"). \
    filter(
        (col("contract_id") > 0) & 
        (col("status") == 'paid') & 
        (col("root_invoice_id").isNotNull()) & 
        (col("profile_id") > 0)
    ). \
    groupBy("month", "profile_id"). \
    agg(F.count(lit(1)).alias("transaction_volume")). \
    withColumn('transaction_volume_last', coalesce(F.lag(col("transaction_volume")).over(Window().partitionBy("profile_id").orderBy("month")), lit(0))). \
    withColumn('transaction_volume_change', col("transaction_volume") - col("transaction_volume_last")). \
    filter(col("month") == F.trunc(current_timestamp(), "month")). \
    filter(col("transaction_volume_change") >= F.greatest(lit(25), col("transaction_volume_last") * 1.5)). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(20)). \
    withColumn('metadata', to_json(struct("transaction_volume_change"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# High payment, low contractor diversity
tm_rule21 = spark.sql("""
    select
    date_trunc('month', created_at) as month,
    user_id as profile_id,
    sum(abs(amount) / get_json_object(rates, concat('$.rates.', currency))) as total_amount_usd,
    count(distinct contract_id) as contracts
    from invoice_df
    where status='paid'
    and contract_id > 0
    and root_invoice_id is not null
    and user_id > 0
    group by 1,2
    order by 1 desc, 2
    """). \
    withColumn('amount_per_contract', col("total_amount_usd") / col("contracts")). \
    filter(col("month") == F.trunc(current_timestamp(), "month")). \
    filter(col("amount_per_contract") >= lit(30000)). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(21)). \
    withColumn('metadata', to_json(struct("total_amount_usd", "contracts", "amount_per_contract"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

# Client has new contractor from high risk country
tm_rule22 = contract_df. \
    join(profile_df, contract_df.contractor_id == profile_df.id, how='inner'). \
    join(countries_df, profile_df.country == col("alpha_2"), how='inner'). \
    filter(col("rating") == 'High'). \
    withColumn("row_number", (row_number().over(Window().partitionBy('client_id', profile_df.id).orderBy(contract_df.created_at))).cast("int")). \
    where(col('row_number') == 1). \
    filter(col('client_id').isNotNull()). \
    filter(contract_df.created_at >  # all new events since last load (row_number=1)
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    withColumn('tm_rule_id', lit(22)). \
    withColumn('metadata', to_json(struct(profile_df.country.alias("country"), "rating"))). \
    select([contract_df.created_at, 'tm_rule_id', col('client_id').alias("profile_id"), 'metadata'])

# Client has contractor payout to a new high risk country
tm_rule23 = payments_df. \
    join(transaction_df, payments_df.client_ref.cast(IntegerType()) == transaction_df.id, how='left'). \
    join(profile_df, transaction_df.user_id == profile_df.id, how='inner'). \
    join(contract_df, contract_df.contractor_id == profile_df.id, how='inner'). \
    withColumnRenamed("client_id", "profile_id"). \
    withColumn('payout_country', get_json_object(payments_df.data, '$.address.country')). \
    join(countries_df, col('payout_country')==col("alpha_2"), how='left'). \
    filter(col("rating") == 'High'). \
    withColumn("row_number", (row_number().over(Window().partitionBy('profile_id', 'payout_country').orderBy(payments_df.created_at))).cast("int")). \
    where(col('row_number') == 1). \
    filter(col("profile_id").isNotNull()). \
    filter(payments_df.created_at >  # all new events since last load (row_number=1)
        transaction_monitoring_df.select(max(col('etl_extracted_at')).alias('max_etl_extracted_at')).first().max_etl_extracted_at). \
    withColumn('tm_rule_id', lit(23)). \
    withColumn('metadata', to_json(struct("payout_country", "rating"))). \
    select([payments_df.created_at, 'tm_rule_id', 'profile_id', 'metadata'])

# High number of similar transactions in a short amount of time
tm_rule24 = transaction_df. \
    filter(
        (col("created_at") > lit(date_sub(current_timestamp(), 7))) &
        (col("user_id") > 0)
    ). \
    withColumnRenamed("user_id", "profile_id"). \
    groupBy("profile_id", "amount"). \
    agg(F.count(lit(1)).alias("count_transactions")). \
    where(col('count_transactions') >= 15). \
    withColumn('created_at', current_timestamp()). \
    withColumn('tm_rule_id', lit(24)). \
    withColumn('metadata', to_json(struct("amount", "count_transactions"))). \
    select(['created_at', 'tm_rule_id', 'profile_id', 'metadata'])

###########################
### COMBINE BASE TABLES ###
###########################

max_id = transaction_monitoring_df.select(max(col('id')).alias('max_id')).first().max_id
rule_dfs = [tm_rule1, tm_rule2, tm_rule3, tm_rule4, tm_rule5, tm_rule6, tm_rule7, tm_rule8, tm_rule9, 
            tm_rule10, tm_rule11, tm_rule12, tm_rule13, tm_rule14, tm_rule15, tm_rule16, tm_rule17, 
            # tm_rule18, 
            tm_rule19, tm_rule20, tm_rule21, tm_rule22, tm_rule23, tm_rule24]
tm_rules_base = reduce(DataFrame.unionAll, rule_dfs)

# Don't retrigger rule if already triggered
tm_rules_base.createOrReplaceTempView("tm_rules_base")
transaction_monitoring_df.createOrReplaceTempView("transaction_monitoring_df")

# Using sql as much cleaner than spark syntax for this purpose
tm_rules = spark.sql("""
    select
    a.*
    from tm_rules_base a 
    left join transaction_monitoring_df b on a.tm_rule_id = b.tm_rule_id and a.profile_id = b.profile_id and b.tm_rule_id = 1 and b.created_at >= now() - interval 1 day
    left join transaction_monitoring_df c on a.tm_rule_id = c.tm_rule_id and a.profile_id = c.profile_id and c.tm_rule_id in (2, 4, 13, 17)
    left join transaction_monitoring_df d on a.tm_rule_id = d.tm_rule_id and a.profile_id = d.profile_id and d.tm_rule_id in (3, 15, 16, 19, 20, 21) and d.created_at >= now() - interval 30 day
    left join transaction_monitoring_df e on a.tm_rule_id = e.tm_rule_id and a.profile_id = e.profile_id and e.tm_rule_id in (18, 24) and e.created_at >= now() - interval 7 day
    where b.tm_rule_id is null
    and c.tm_rule_id is null
    and d.tm_rule_id is null
    and e.tm_rule_id is null
"""
)

# Add id
tm_rules = tm_rules.withColumn("new_id", max_id + (row_number().over(Window().orderBy('tm_rule_id', 'created_at'))).cast("int")). \
    select([col('new_id').alias('id'), 'created_at', 'tm_rule_id', 'profile_id', 'metadata'])
tm_rules.orderBy('id')

#############
### WRITE ###
#############

etl = ETL()
etl.write(df=tm_rules, credentials=credentials, destination_schema=destination_schema, destination_table=destination_table, mode="append")
