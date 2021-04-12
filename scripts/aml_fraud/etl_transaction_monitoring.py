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
destination_table = "user_activity"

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

transaction = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                            table_name="gluestitch_rds_transaction")
invoice = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                        table_name="gluestitch_rds_invoice")
withdrawal = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                           table_name="gluestitch_rds_withdrawal")
contract = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                         table_name="gluestitch_rds_contract")
teams = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                      table_name="gluestitch_rds_teams")
team_profiles = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                              table_name="gluestitch_rds_teamprofiles")
payment_cycles = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                               table_name="gluestitch_rds_payment_cycle")
profile = glueContext.create_dynamic_frame.from_catalog(database="db-stitch",
                                                        table_name="gluestitch_rds_profile")
# TODO: Need card tables (fees, cards, users, transactions)

##################
### MAP TABLES ###
##################

# Column names are ugly, we will rename them in a bit
transaction_col_map = [
    ("created_at", "created_at"),
    ("id", "transaction_id"),
    ("user_id", "profile_id"),
    ("amount", "amount"),
    ("contract_id", "contract_id"),
    ("transaction_type", "transaction_type"),
    ("item_id", "transaction_item_id"),
    ("pending", "pending"),
    ("currency", "currency"),
    ("deleted_at", "deleted_at"),
    ("advance_id", "advance_id"),
    ("repayment_id", "repayment_id"),
    ("completed_at", "completed_at"),
    ("updated_at", "updated_at"),
]

invoice_col_map = [
    ("created_at", "created_at"),
    ("updated_at", "updated_at"),
    ("id", "invoice_id"),
    ("amount", "amount"),
    ("status", "status"),
    ("invoice_id", "invoice_item_id"),
    ("contract_id", "contract_id"),
    ("user_id", "profile_id"),
    ("internal_tx_id", "transaction_id"),
    ("payment_method", "payment_method"),
    ("tx_id", "transaction_item_id"),
    ("contractor_id", "contractor_id"),
    ("rates", "rates"),
    ("money_received_at", "paid_at"),
    ("team_id", "team_id"),
    ("currency", "currency"),
    ("payment_currency", "payment_currency"),
    ("deleted_at", "deleted_at"),
    ("exchange_fee", "exchange_fee"),
    ("root_invoice_id", "root_invoice_id"),
]

withdrawal_col_map = [
    ("created_at", "created_at"),
    ("id", "withdrawal_id"),
    ("payment_method", "payment_method"),
    ("tx_id", "transaction_item_id"),
    ("internal_tx_id", "transaction_id"),
    ("payload", "payload"),
    ("status", "status"),
    ("payment_method", "payment_method"),
    ("rates", "rates"),
    ("withdrawal_method", "withdrawal_method"),
    ("settlement_amount", "settlement_amount"),
    ("settlement_currency", "settlement_currency"),
    ("revenue", "revenue"),
    ("used_psp", "used_psp"),
    ("paid_at", "paid_at"),
    ("updated_at", "updated_at"),
    ("automation_rule_id", "automation_rule_id"),
]

contract_col_map = [
    ("id", "contract_id"),
    ("created_at", "created_at"),
    ("name", "name"),
    ("status", "status"),
    ("client_id", "client_id"),
    ("creator_id", "creator_id"),
    ("contractor_id", "contractor_id"),
    ("contract_type", "contract_type"),
    ("completed_at", "completed_at"),
    ("client_signed_at", "client_signed_at"),
    ("contractor_signed_at", "contractor_signed_at"),
    ("country", "country"),
    ("completion_date", "completion_date"),
    ("team_id", "team_id"),
    ("invited_client_email", "invited_client_email"),
    ("invited_contractor_email", "invited_contractor_email"),
    ("currency", "currency"),
    ("effective_date", "effective_date"),
    ("timezone", "timezone"),
    ("approves", "approves"),

]

teams_col_map = [
    ("id", "team_id"),
    ("name", "team_name"),
    ("createdAt", "created_at"),
    ("company", "company"),
    ("ownerId", "owner_profile_id"),
    ("country", "country"),
    ("updatedAt", "updated_at"),
]

team_profiles_col_map = [
    ("role", "role"),
    ("ProfileId", "profile_id"),
    ("TeamId", "team_id"),
    ("approver", "approver"),
]

payment_cycles_col_map = [
    ("created_at", "created_at"),
    ("id", "payment_cycle_id"),
    ("start", "start"),
    ("end", "end"),
    ("contract_id", "contract_id"),
    ("is_reminder_sent", "is_reminder_sent"),
    ("status", "status"),
    ("due", "due"),
]

profile_col_map = [
    ("created_at", "created_at"),
    ("id", "profile_id"),
    ("email", "email"),
    ("name", "name"),
    ("profile_type", "profile_type"),
    ("user_id", "user_id"),
    ("country", "country"),
    ("kyc", "kyc"),
]

# Switch to DataFrame
transaction_df = transaction.toDF().select([i[0] for i in transaction_col_map])
invoice_df = invoice.toDF().select([i[0] for i in invoice_col_map])
withdrawal_df = withdrawal.toDF().select([i[0] for i in withdrawal_col_map])
contract_df = contract.toDF().select([i[0] for i in contract_col_map])
teams_df = teams.toDF().select([i[0] for i in teams_col_map])
team_profiles_df = team_profiles.toDF().select(
    [i[0] for i in team_profiles_col_map])
payment_cycles_df = payment_cycles.toDF().select(
    [i[0] for i in payment_cycles_col_map])
profile_df = profile.toDF().select([i[0] for i in profile_col_map])

# Rename Columns
transaction_df = reduce(lambda transaction_df, idx: transaction_df.withColumnRenamed(
    transaction_col_map[idx][0], transaction_col_map[idx][1]), range(len(transaction_col_map)), transaction_df)
invoice_df = reduce(lambda invoice_df, idx: invoice_df.withColumnRenamed(
    invoice_col_map[idx][0], invoice_col_map[idx][1]), range(len(invoice_col_map)), invoice_df)
withdrawal_df = reduce(lambda withdrawal_df, idx: withdrawal_df.withColumnRenamed(
    withdrawal_col_map[idx][0], withdrawal_col_map[idx][1]), range(len(withdrawal_col_map)), withdrawal_df)
contract_df = reduce(lambda contract_df, idx: contract_df.withColumnRenamed(
    contract_col_map[idx][0], contract_col_map[idx][1]), range(len(contract_col_map)), contract_df)
teams_df = reduce(lambda teams_df, idx: teams_df.withColumnRenamed(
    teams_col_map[idx][0], teams_col_map[idx][1]), range(len(teams_col_map)), teams_df)
team_profiles_df = reduce(lambda team_profiles_df, idx: team_profiles_df.withColumnRenamed(
    team_profiles_col_map[idx][0], team_profiles_col_map[idx][1]), range(len(team_profiles_col_map)), team_profiles_df)
payment_cycles_df = reduce(lambda payment_cylces_df, idx: payment_cycles_df.withColumnRenamed(
    payment_cycles_col_map[idx][0], payment_cycles_col_map[idx][1]), range(len(payment_cycles_col_map)), payment_cycles_df)
profile_df = reduce(lambda profile_df, idx: profile_df.withColumnRenamed(
    profile_col_map[idx][0], profile_col_map[idx][1]), range(len(profile_col_map)), profile_df)

##################
### TEMP VIEWS ###
##################
transaction_df.createOrReplaceTempView("transaction_df")
withdrawal_df.createOrReplaceTempView("withdrawal_df")
invoice_df.createOrReplaceTempView("invoice_df")
contract_df.createOrReplaceTempView("contract_df")
teams_df.createOrReplaceTempView("teams_df")
team_profiles_df.createOrReplaceTempView("team_profiles_df")
payment_cycles_df.createOrReplaceTempView("payment_cycles_df")
profile_df.createOrReplaceTempView("profile_df")

###################
### BASE TABLES ###
###################

# TRANSACTIONS
base_transactions = spark.sql("""
    select
    date(t.created_at) as day,
    t.profile_id,
    sum(case when t.deleted_at is null and t.transaction_type='pay_in' then 1 else 0 end) as count_payins,
    sum(case when t.deleted_at is null and t.transaction_type='pay_in' then 
        abs(t.amount) / coalesce(get_json_object(i.rates, concat('$.rates.', t.currency)), 1) 
        else 0 end) as sum_payins_usd,
    sum(case when t.deleted_at is null and t.transaction_type='pay_out' then 1 else 0 end) as count_payouts,
    sum(case when t.deleted_at is null and t.transaction_type='pay_out' then 
        abs(t.amount) / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1) 
        else 0 end) as sum_payouts_usd,
    sum(case when t.deleted_at is not null and t.transaction_type='pay_in' then 1 else 0 end) as count_payins_cancelled,
    sum(case when t.deleted_at is not null and t.transaction_type='pay_in' then 
        abs(t.amount) / coalesce(get_json_object(i.rates, concat('$.rates.', t.currency)), 1) 
        else 0 end) as sum_payins_cancelled_usd,
    sum(case when t.deleted_at is not null and t.transaction_type='pay_out' then 1 else 0 end) as count_payouts_cancelled,
    sum(case when t.deleted_at is not null and t.transaction_type='pay_out' then 
        abs(t.amount) / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1) 
        else 0 end) as sum_payouts_cancelled_usd
    from transaction_df t
    left join invoice_df i on t.transaction_id=i.transaction_id
    left join withdrawal_df w on t.transaction_id=w.transaction_id
    where t.profile_id > 0
    group by 1,2
""")

###########################
### COMBINE BASE TABLES ###
###########################

# TRANSFORM
p = profile_df.alias("p")
t = base_transactions.alias("t")

coalesce_dfs = [i, ci, pi, pci,
                cli_active, cli_create, cli_sign, cli_start, cli_comp, cli_pay, 
                con_active, con_create, con_sign, con_start, con_comp, con_pay]
join_dfs = [t, mpi, di, pi, w, ds] + coalesce_dfs
index_cols = ["day", "profile_id"]
exclude_cols = reduce(lambda base, df: base + df.columns,
                      coalesce_dfs, index_cols)
select_cols = ["profile_type", "user_id", "email"] + [i for i in reduce(
    lambda base, df: base + df.columns, join_dfs, []) if i not in exclude_cols]
coalesce_cols = [
    coalesce(i.count_contractor_invoices_paid,
             ci.count_contractor_invoices_paid).alias("count_contractor_invoices_paid")
]

r = reduce(lambda base, df: base.join(df, index_cols, how="outer"), join_dfs[1:], t) \
    .join(p, 'profile_id', how='left') \
    .where(col('profile_id').isNotNull()) \
    .orderBy('day', ascending=False) \
    .select(index_cols + select_cols + coalesce_cols) \
    .na.fill(0)

#############
### WRITE ###
#############

etl = ETL()
etl.write(df=r, credentials=credentials, destination_schema=destination_schema, destination_table=destination_table)
