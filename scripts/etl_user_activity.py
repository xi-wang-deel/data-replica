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

# INVOICES
base_mass_pay_invoices = spark.sql("""
    select
    date(i.created_at) as day,
    i.profile_id,
    sum(case when i.status = 'paid' then 1 else 0 end) as count_mass_pay_invoices_paid,
    sum(case when i.status = 'paid' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_paid_usd,
    sum(case when i.status = 'paid' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_paid,
    sum(case when i.status = 'paid' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_paid_usd,
    sum(case when i.status = 'pending' then 1 else 0 end) as count_mass_pay_invoices_pending,
    sum(case when i.status = 'pending' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_pending_usd,
    sum(case when i.status = 'pending' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_pending,
    sum(case when i.status = 'pending' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_pending_usd,
    sum(case when i.status = 'processing' then 1 else 0 end) as count_mass_pay_invoices_processing,
    sum(case when i.status = 'processing' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_processing_usd,
    sum(case when i.status = 'processing' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_processing,
    sum(case when i.status = 'processing' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_processing_usd,
    sum(case when i.status = 'cancelled' then 1 else 0 end) as count_mass_pay_invoices_cancelled,
    sum(case when i.status = 'cancelled' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_cancelled_usd,
    sum(case when i.status = 'cancelled' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_cancelled,
    sum(case when i.status = 'cancelled' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_cancelled_usd
    from invoice_df i
    where i.root_invoice_id is null
    group by 1,2
""")

base_mass_pay_invoices = spark.sql("""
    select 
    date(i.created_at) as day,
    i.profile_id,
    sum(case when i.status = 'paid' then 1 else 0 end) as count_mass_pay_invoices_paid,
    sum(case when i.status = 'paid' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_paid_usd,
    sum(case when i.status = 'paid' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_paid,
    sum(case when i.status = 'paid' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_paid_usd,
    sum(case when i.status = 'pending' then 1 else 0 end) as count_mass_pay_invoices_pending,
    sum(case when i.status = 'pending' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_pending_usd,
    sum(case when i.status = 'pending' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_pending,
    sum(case when i.status = 'pending' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_pending_usd,
    sum(case when i.status = 'processing' then 1 else 0 end) as count_mass_pay_invoices_processing,
    sum(case when i.status = 'processing' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_processing_usd,
    sum(case when i.status = 'processing' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_processing,
    sum(case when i.status = 'processing' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_processing_usd,
    sum(case when i.status = 'cancelled' then 1 else 0 end) as count_mass_pay_invoices_cancelled,
    sum(case when i.status = 'cancelled' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_cancelled_usd,
    sum(case when i.status = 'cancelled' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_cancelled,
    sum(case when i.status = 'cancelled' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_cancelled_usd
    from invoice_df i
    where i.contract_id < 0
    and i.root_invoice_id is not null
    group by 1,2
""")

base_client_invoices = spark.sql("""
    select
    date(i.created_at) as day,
    i.profile_id,
    sum(case when i.status = 'paid' then 1 else 0 end) as count_contractor_invoices_paid,
    sum(case when i.status = 'paid' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_invoices_paid_usd,
    sum(case when i.status = 'paid' and i.currency <> i.payment_currency then 1 else 0 end) as count_contractor_fx_invoices_paid,
    sum(case when i.status = 'paid' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_contractor_fx_invoices_paid_usd,
    sum(case when i.status = 'pending' then 1 else 0 end) as count_contractor_invoices_pending,
    sum(case when i.status = 'pending' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_invoices_pending_usd,
    sum(case when i.status = 'pending' and i.currency <> i.payment_currency then 1 else 0 end) as count_contractor_fx_invoices_pending,
    sum(case when i.status = 'pending' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_contractor_fx_invoices_pending_usd,
    sum(case when i.status = 'processing' then 1 else 0 end) as count_contractor_invoices_processing,
    sum(case when i.status = 'processing' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_invoices_processing_usd,
    sum(case when i.status = 'processing' and i.currency <> i.payment_currency then 1 else 0 end) as count_contractor_fx_invoices_processing,
    sum(case when i.status = 'processing' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_contractor_fx_invoices_processing_usd,
    sum(case when i.status = 'cancelled' then 1 else 0 end) as count_contractor_invoices_cancelled,
    sum(case when i.status = 'cancelled' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_invoices_cancelled_usd,
    sum(case when i.status = 'cancelled' and i.currency <> i.payment_currency then 1 else 0 end) as count_contractor_fx_invoices_cancelled,
    sum(case when i.status = 'cancelled' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_contractor_fx_invoices_cancelled_usd
    from invoice_df i
    where i.contract_id > 0
    and i.root_invoice_id is not null
    group by 1,2
""")

base_contractor_invoices = spark.sql("""
    select
    date(i.created_at) as day,
    c.contractor_id as profile_id,
    sum(case when i.status = 'paid' then 1 else 0 end) as count_contractor_invoices_paid,
    sum(case when i.status = 'paid' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_invoices_paid_usd,
    sum(case when i.status = 'paid' and i.currency <> i.payment_currency then 1 else 0 end) as count_contractor_fx_invoices_paid,
    sum(case when i.status = 'paid' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_contractor_fx_invoices_paid_usd,
    sum(case when i.status = 'pending' then 1 else 0 end) as count_contractor_invoices_pending,
    sum(case when i.status = 'pending' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_invoices_pending_usd,
    sum(case when i.status = 'pending' and i.currency <> i.payment_currency then 1 else 0 end) as count_contractor_fx_invoices_pending,
    sum(case when i.status = 'pending' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_fx_invoices_pending_usd,
    sum(case when i.status = 'processing' then 1 else 0 end) as count_contractor_invoices_processing,
    sum(case when i.status = 'processing' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_invoices_processing_usd,
    sum(case when i.status = 'processing' and i.currency <> i.payment_currency then 1 else 0 end) as count_contractor_fx_invoices_processing,
    sum(case when i.status = 'processing' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_contractor_fx_invoices_processing_usd,
    sum(case when i.status = 'cancelled' then 1 else 0 end) as count_contractor_invoices_cancelled,
    sum(case when i.status = 'cancelled' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_invoices_cancelled_usd,
    sum(case when i.status = 'cancelled' and i.currency <> i.payment_currency then 1 else 0 end) as count_contractor_fx_invoices_cancelled,
    sum(case when i.status = 'cancelled' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_contractor_fx_invoices_cancelled_usd
    from invoice_df i
    left join contract_df c on i.contract_id = c.contract_id
    where i.contract_id > 0
    and i.root_invoice_id is not null
    group by 1,2
""")

base_paid_client_invoices = spark.sql("""
    select
    date(i.paid_at) as day,
    c.contractor_id as profile_id,
    sum(case when contract_id > 0 and i.root_invoice_id is not null and i.status = 'paid' then 1 else 0 end) as count_contractor_invoices_paid_at,
    sum(case when contract_id > 0 and i.root_invoice_id is not null and i.status = 'paid' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_invoices_paid_at_usd,
    sum(case when contract_id > 0 and i.root_invoice_id is not null and i.status = 'paid' and i.currency <> i.payment_currency then 1 else 0 end) as count_contractor_fx_invoices_paid_at,
    sum(case when contract_id > 0 and i.root_invoice_id is not null and i.status = 'paid' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_contractor_fx_invoices_paid_at_usd,
    sum(case when contract_id < 0 and i.root_invoice_id is not null and i.status = 'paid' then 1 else 0 end) as count_mass_pay_invoices_paid_at,
    sum(case when contract_id < 0 and i.root_invoice_id is not null and i.status = 'paid' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_paid_at_usd,
    sum(case when contract_id < 0 and i.root_invoice_id is not null and i.status = 'paid' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_paid_at,
    sum(case when contract_id < 0 and i.root_invoice_id is not null and i.status = 'paid' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_paid_at_usd,
    sum(case when i.root_invoice_id is null and i.status = 'paid' then 1 else 0 end) as count_mass_pay_invoices_paid_at,
    sum(case when i.root_invoice_id is null and i.status = 'paid' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_paid_at_usd,
    sum(case when i.root_invoice_id is null and i.status = 'paid' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_paid_at,
    sum(case when i.root_invoice_id is null and i.status = 'paid' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_paid_at_usd
    from invoice_df i
    left join contract_df c on i.contract_id = c.contract_id
    group by 1,2
""")

base_paid_contractor_invoices = spark.sql("""
    select
    date(i.paid_at) as day,
    i.profile_id,
    sum(case when contract_id > 0 and i.root_invoice_id is not null and i.status = 'paid' then 1 else 0 end) as count_contractor_invoices_paid_at,
    sum(case when contract_id > 0 and i.root_invoice_id is not null and i.status = 'paid' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_contractor_invoices_paid_at_usd,
    sum(case when contract_id > 0 and i.root_invoice_id is not null and i.status = 'paid' and i.currency <> i.payment_currency then 1 else 0 end) as count_contractor_fx_invoices_paid_at,
    sum(case when contract_id > 0 and i.root_invoice_id is not null and i.status = 'paid' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_contractor_fx_invoices_paid_at_usd,
    sum(case when contract_id < 0 and i.root_invoice_id is not null and i.status = 'paid' then 1 else 0 end) as count_mass_pay_invoices_paid_at,
    sum(case when contract_id < 0 and i.root_invoice_id is not null and i.status = 'paid' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_paid_at_usd,
    sum(case when contract_id < 0 and i.root_invoice_id is not null and i.status = 'paid' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_paid_at,
    sum(case when contract_id < 0 and i.root_invoice_id is not null and i.status = 'paid' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_paid_at_usd,
    sum(case when i.root_invoice_id is null and i.status = 'paid' then 1 else 0 end) as count_mass_pay_invoices_paid_at,
    sum(case when i.root_invoice_id is null and i.status = 'paid' then i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1)
        else 0 end) as sum_mass_pay_invoices_paid_at_usd,
    sum(case when i.root_invoice_id is null and i.status = 'paid' and i.currency <> i.payment_currency then 1 else 0 end) as count_mass_pay_fx_invoices_paid_at,
    sum(case when i.root_invoice_id is null and i.status = 'paid' and i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.payment_currency)), 1) 
        else 0 end) as sum_mass_pay_fx_invoices_paid_at_usd
    from invoice_df i
    group by 1,2
""")

# WITHDRAWALS
base_withdrawals = spark.sql("""
    select
    date(w.created_at) as day,
    t.profile_id,
    sum(case when w.status = 'paid' then 1 else 0 end) as count_withdrawals_paid,
    sum(case when w.status = 'paid' then t.amount / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1)
        else 0 end) as sum_withdrawals_paid_usd,
    sum(case when w.status = 'paid' and t.currency <> w.settlement_currency then 1 else 0 end) as count_fx_withdrawals_paid,
    sum(case when w.status = 'paid' and t.currency <> w.settlement_currency then t.amount / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1)
        else 0 end) as sum_fx_withdrawals_paid_usd,
    sum(case when w.status = 'pending' then 1 else 0 end) as count_withdrawals_pending,
    sum(case when w.status = 'pending' then t.amount / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1)
        else 0 end) as sum_withdrawals_pending_usd,
    sum(case when w.status = 'pending' and t.currency <> w.settlement_currency then 1 else 0 end) as count_fx_withdrawals_pending,
    sum(case when w.status = 'pending' and t.currency <> w.settlement_currency then t.amount / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1)
        else 0 end) as sum_fx_withdrawals_pending_usd,
    sum(case when w.status = 'processing' then 1 else 0 end) as count_withdrawals_processing,
    sum(case when w.status = 'processing' then t.amount / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1)
        else 0 end) as sum_withdrawals_processing_usd,
    sum(case when w.status = 'processing' and t.currency <> w.settlement_currency then 1 else 0 end) as count_fx_withdrawals_processing,
    sum(case when w.status = 'processing' and t.currency <> w.settlement_currency then t.amount / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1)
        else 0 end) as sum_fx_withdrawals_processing_usd,
    sum(case when w.status = 'cancelled' then 1 else 0 end) as count_withdrawals_cancelled,
    sum(case when w.status = 'cancelled' then t.amount / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1)
        else 0 end) as sum_withdrawals_cancelled_usd,
    sum(case when w.status = 'cancelled' and t.currency <> w.settlement_currency then 1 else 0 end) as count_fx_withdrawals_cancelled,
    sum(case when w.status = 'cancelled' and t.currency <> w.settlement_currency then t.amount / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1)
        else 0 end) as sum_fx_withdrawals_cancelled_usd
    from withdrawal_df w
    left join transaction_df t on w.transaction_id=t.transaction_id
    where t.profile_id > 0
    group by 1,2
""")

# DEEL SERVICES
base_mass_pay_services = spark.sql("""
    select
    date(t.created_at) as day,
    t.profile_id,
    sum(case when t.contract_id=-204 and transaction_type='pay_out' then 1 else 0 end) as count_mass_pay_early_payout,
    sum(case when t.contract_id=-206 and transaction_type='pay_out' then 1 else 0 end) as count_mass_pay_exchange_contract,
    sum(case when t.contract_id=-209 and transaction_type='pay_out' then 1 else 0 end) as count_mass_pay_advance,
    count(c.contract_id) as count_mass_pay_custom_domain
    from transaction_df t
    left join contract_df c on t.profile_id=c.creator_id and c.contract_id=-211
    where t.profile_id > 0
    group by 1,2
""")

# CONTRACTS - ACTIVE

base_contracts_clients_active = spark.sql("""
    select 
    t.day,
    c.client_id as profile_id,
    count(*) as count_total_contracts_active,
    count(distinct contractor_id) as count_unique_contracts_active,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_active
    from (select distinct date(created_at) as day from transaction_df) t
    left join contract_df c on c.effective_date <= t.day 
        and (c.completed_at >= t.day or c.completed_at is null) 
        and c.contract_id > 0
        and c.status in ('in_progress', 'completed', 'processing_payment', 'waiting_for_client_payment')
    group by 1,2
""")

base_contracts_contractors_active = spark.sql("""
    select 
    t.day,
    c.contractor_id as profile_id,
    count(*) as count_total_contracts_active,
    count(client_id) as count_unique_contracts_active,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_active
    from (select distinct date(created_at) as day from transaction_df) t
    left join contract_df c on c.effective_date <= t.day 
        and (c.completed_at >= t.day or c.completed_at is null) 
        and c.contract_id > 0
        and c.status in ('in_progress', 'completed', 'processing_payment', 'waiting_for_client_payment')
    group by 1,2
""")

# CONTRACTS - CLIENTS
base_contracts_clients_created = spark.sql("""
    select
    date(created_at) as day,
    client_id as profile_id,
    count(*) as count_total_contracts_created,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_created
    from contract_df
    where contract_id > 0
    group by 1,2
""")

base_contracts_clients_signed = spark.sql("""
    select
    date(client_signed_at) as day,
    client_id as profile_id,
    count(*) as count_total_contracts_signed,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_signed
    from contract_df
    where contract_id > 0
    group by 1,2
""")

base_contracts_clients_started = spark.sql("""
    select
    date(effective_date) as day,
    client_id as profile_id,
    count(*) as count_total_contracts_started,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_started
    from contract_df
    where contract_id > 0
    group by 1,2
""")

base_contracts_clients_completed = spark.sql("""
    select
    date(completed_at) as day,
    client_id as profile_id,
    count(*) as count_total_contracts_completed,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_completed
    from contract_df c
    where contract_id > 0
    group by 1,2
""")

# CONTRACTS - CONTRACTORS
base_contracts_contractor_created = spark.sql("""
    select
    date(created_at) as day,
    contractor_id as profile_id,
    count(*) as count_total_contracts_created,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_created
    from contract_df
    where contract_id > 0
    group by 1,2
""")

base_contracts_contractor_signed = spark.sql("""
    select
    date(contractor_signed_at) as day,
    contractor_id as profile_id,
    count(*) as count_total_contracts_signed,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_signed
    from contract_df
    where contract_id > 0
    group by 1,2
""")

base_contracts_contractor_started = spark.sql("""
    select
    date(effective_date) as day,
    contractor_id as profile_id,
    count(*) as count_total_contracts_started,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_started
    from contract_df
    where contract_id > 0
    group by 1,2
""")

base_contracts_contractor_completed = spark.sql("""
    select
    date(completed_at) as day,
    contractor_id as profile_id,
    count(*) as count_total_contracts_completed,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_completed
    from contract_df c
    where contract_id > 0
    group by 1,2
""")

# TEAMS

# No dates in DB to use
# base_teams = spark.sql("""
#     select
#     date(now()) as day,
#     profile_id,
#     count(distinct team_id) as teams
#     from team_profiles_df
#     group by 1,2
# """)

# PAYMENTS
base_payments_clients = spark.sql("""
    select 
    t.day,
    c.client_id as profile_id,
    sum(case when pc.status='overdue' then 1 else 0 end) as count_payments_overdue,
    sum(case when pc.status='active' then 1 else 0 end) as count_payments_active,
    sum(case when pc.status='completed' then 1 else 0 end) as count_payments_completed,
    sum(case when pc.status='upcoming' then 1 else 0 end) as count_payments_upcoming,
    sum(case when pc.status='cancelled' then 1 else 0 end) as count_payments_cancelled
    from (select distinct date(created_at) as day from transaction_df) t
    left join payment_cycles_df pc on t.day >= pc.created_at and t.day <= pc.end
    left join contract_df c on pc.contract_id=c.contract_id
    group by 1,2
""")

base_payments_contractors = spark.sql("""
    select 
    t.day,
    c.contractor_id as profile_id,
    sum(case when pc.status='overdue' then 1 else 0 end) as count_payments_overdue,
    sum(case when pc.status='active' then 1 else 0 end) as count_payments_active,
    sum(case when pc.status='completed' then 1 else 0 end) as count_payments_completed,
    sum(case when pc.status='upcoming' then 1 else 0 end) as count_payments_upcoming,
    sum(case when pc.status='cancelled' then 1 else 0 end) as count_payments_cancelled
    from (select distinct date(created_at) as day from transaction_df) t
    left join payment_cycles_df pc on t.day >= pc.created_at and t.day <= pc.end
    left join contract_df c on pc.contract_id=c.contract_id
    group by 1,2
""")

###########################
### COMBINE BASE TABLES ###
###########################

# TRANSFORM
p = profile_df.alias("p")
t = base_transactions.alias("t")
mpi = base_mass_pay_invoices.alias("mpi")
di = base_mass_pay_invoices.alias("di")
i = base_client_invoices.alias("i")
ci = base_contractor_invoices.alias("ci")
pi = base_paid_client_invoices.alias("pi")
pci = base_paid_contractor_invoices.alias("pi")
w = base_withdrawals.alias("w")
ds = base_mass_pay_services.alias("ds")
cli_active = base_contracts_clients_active.alias("cli_active")
con_active = base_contracts_contractors_active.alias("con_active")
cli_create = base_contracts_clients_created.alias("cli_create")
cli_sign = base_contracts_clients_signed.alias("cli_sign")
cli_start = base_contracts_clients_started.alias("cli_start")
cli_comp = base_contracts_clients_completed.alias("cli_comp")
con_create = base_contracts_contractor_created.alias("con_create")
con_sign = base_contracts_contractor_signed.alias("con_sign")
con_start = base_contracts_contractor_started.alias("con_start")
con_comp = base_contracts_contractor_completed.alias("con_comp")
cli_pay = base_payments_clients.alias("cli_pay")
con_pay = base_payments_contractors.alias("con_pay")

coalesce_dfs = [i, ci, pi, pci,
                cli_active, cli_create, cli_sign, cli_start, cli_comp, cli_pay, 
                con_active,con_create, con_sign, con_start, con_comp, con_pay]
join_dfs = [t, mpi, di, pi, w, ds] + coalesce_dfs
index_cols = ["day", "profile_id"]
exclude_cols = reduce(lambda base, df: base + df.columns,
                      coalesce_dfs, index_cols)
select_cols = ["profile_type", "user_id", "email"] + [i for i in reduce(
    lambda base, df: base + df.columns, join_dfs, []) if i not in exclude_cols]
coalesce_cols = [
    coalesce(i.count_contractor_invoices_paid,
             ci.count_contractor_invoices_paid,).alias("count_contractor_invoices_paid"),
    coalesce(i.sum_contractor_invoices_paid_usd,
             ci.sum_contractor_invoices_paid_usd).alias("sum_contractor_invoices_paid_usd"),
    coalesce(i.count_contractor_fx_invoices_paid,
             ci.count_contractor_fx_invoices_paid).alias("count_contractor_fx_invoices_paid"),
    coalesce(i.sum_contractor_fx_invoices_paid_usd,
             ci.sum_contractor_fx_invoices_paid_usd).alias("sum_contractor_fx_invoices_paid_usd"),
    coalesce(i.count_contractor_invoices_pending,
             ci.count_contractor_invoices_pending,).alias("count_contractor_invoices_pending,"),
    coalesce(i.sum_contractor_invoices_pending_usd,
             ci.sum_contractor_invoices_pending_usd).alias("sum_contractor_invoices_pending_usd"),
    coalesce(i.count_contractor_fx_invoices_pending,
             ci.count_contractor_fx_invoices_pending).alias("count_contractor_fx_invoices_pending"),
    coalesce(i.sum_contractor_fx_invoices_pending_usd,
             ci.sum_contractor_fx_invoices_pending_usd).alias("sum_contractor_fx_invoices_pending_usd"),
    coalesce(i.count_contractor_invoices_processing,
             ci.count_contractor_invoices_processing,).alias("count_contractor_invoices_processing,"),
    coalesce(i.sum_contractor_invoices_processing_usd,
             ci.sum_contractor_invoices_processing_usd).alias("sum_contractor_invoices_processing_usd"),
    coalesce(i.count_contractor_fx_invoices_processing,
             ci.count_contractor_fx_invoices_processing).alias("count_contractor_fx_invoices_processing"),
    coalesce(i.sum_contractor_fx_invoices_processing_usd,
             ci.sum_contractor_fx_invoices_processing_usd).alias("sum_contractor_fx_invoices_processing_usd"),
    coalesce(i.count_contractor_invoices_cancelled,
             ci.count_contractor_invoices_cancelled,).alias("count_contractor_invoices_cancelled,"),
    coalesce(i.sum_contractor_invoices_cancelled_usd,
             ci.sum_contractor_invoices_cancelled_usd).alias("sum_contractor_invoices_cancelled_usd"),
    coalesce(i.count_contractor_fx_invoices_cancelled,
             ci.count_contractor_fx_invoices_cancelled).alias("count_contractor_fx_invoices_cancelled"),
    coalesce(i.sum_contractor_fx_invoices_cancelled_usd,
             ci.sum_contractor_fx_invoices_cancelled_usd).alias("sum_contractor_fx_invoices_cancelled_usd"),
    
    coalesce(pi.count_contractor_invoices_paid_at,
             pci.count_contractor_invoices_paid_at,).alias("count_contractor_invoices_paid_at"),
    coalesce(pi.sum_contractor_invoices_paid_usd_at,
             pci.sum_contractor_invoices_paid_usd_at).alias("sum_contractor_invoices_paid_at_usd"),
    coalesce(pi.count_contractor_fx_invoices_paid_at,
             pci.count_contractor_fx_invoices_paid_at).alias("count_contractor_fx_invoices_paid_at"),
    coalesce(pi.sum_contractor_fx_invoices_paid_at_usd,
             pci.sum_contractor_fx_invoices_paid_at_usd).alias("sum_contractor_fx_invoices_paid_at_usd"),
    coalesce(pi.count_mass_pay_invoices_paid_at,
             pci.count_mass_pay_invoices_paid_at,).alias("count_mass_pay_invoices_paid_at"),
    coalesce(pi.sum_mass_pay_invoices_paid_usd_at,
             pci.sum_mass_pay_invoices_paid_usd_at).alias("sum_mass_pay_invoices_paid_at_usd"),
    coalesce(pi.count_mass_pay_fx_invoices_paid_at,
             pci.count_mass_pay_fx_invoices_paid_at).alias("count_mass_pay_fx_invoices_paid_at"),
    coalesce(pi.sum_mass_pay_fx_invoices_paid_at_usd,
             pci.sum_mass_pay_fx_invoices_paid_at_usd).alias("sum_mass_pay_fx_invoices_paid_at_usd"),
    coalesce(pi.count_mass_pay_invoices_paid_at,
             pci.count_mass_pay_invoices_paid_at,).alias("count_mass_pay_invoices_paid_at"),
    coalesce(pi.sum_mass_pay_invoices_paid_usd_at,
             pci.sum_mass_pay_invoices_paid_usd_at).alias("sum_mass_pay_invoices_paid_at_usd"),
    coalesce(pi.count_mass_pay_fx_invoices_paid_at,
             pci.count_mass_pay_fx_invoices_paid_at).alias("count_mass_pay_fx_invoices_paid_at"),
    coalesce(pi.sum_mass_pay_fx_invoices_paid_at_usd,
             pci.sum_mass_pay_fx_invoices_paid_at_usd).alias("sum_mass_pay_fx_invoices_paid_at_usd"),

    coalesce(cli_active.count_total_contracts_active,
             con_active.count_total_contracts_active).alias("count_total_contracts_active"),
    coalesce(cli_active.count_unique_contracts_active,
             con_active.count_unique_contracts_active).alias("count_unique_contracts_active"),
    coalesce(cli_active.count_eor_contracts_active,
             con_active.count_eor_contracts_active,).alias("count_eor_contracts_active"),
    coalesce(cli_create.count_total_contracts_created,
             con_create.count_total_contracts_created).alias("count_total_contracts_created"),
    coalesce(cli_create.count_eor_contracts_created,
             con_create.count_eor_contracts_created).alias("count_eor_contracts_created"),
    coalesce(cli_sign.count_total_contracts_signed,
             con_sign.count_total_contracts_signed).alias("count_total_contracts_signed"),
    coalesce(cli_sign.count_eor_contracts_signed,
             con_sign.count_eor_contracts_signed).alias("count_eor_contracts_signed"),
    coalesce(cli_start.count_total_contracts_started,
             con_start.count_total_contracts_started).alias("count_total_contracts_started"),
    coalesce(cli_start.count_eor_contracts_started,
             con_start.count_eor_contracts_started).alias("count_eor_contracts_started"),
    coalesce(cli_comp.count_total_contracts_completed,
             con_comp.count_total_contracts_completed).alias("count_total_contracts_completed"),
    coalesce(cli_comp.count_eor_contracts_completed,
             con_comp.count_eor_contracts_completed).alias("count_eor_contracts_completed"),
    coalesce(cli_pay.count_payments_overdue, 
             con_pay.count_payments_overdue).alias("count_payments_overdue"),
    coalesce(cli_pay.count_payments_active, 
             con_pay.count_payments_active).alias("count_payments_active"),
    coalesce(cli_pay.count_payments_completed,
             con_pay.count_payments_completed).alias("count_payments_completed"),
    coalesce(cli_pay.count_payments_upcoming,
             con_pay.count_payments_upcoming).alias("count_payments_upcoming"),
    coalesce(cli_pay.count_payments_cancelled,
             con_pay.count_payments_cancelled).alias("count_payments_cancelled"),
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
