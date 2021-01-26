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

# Similar to a Spark Context
glueContext = GlueContext(SparkContext.getOrCreate())

#####################
### TABLE DETAILS ###
#####################

# AWS Secrets Manager
from utils.config import get_secret

# Constants
region_name = "eu-west-1"
secret_name = "prod/db/stitch"
destination_table = "analytics.base_user_activity"

# Get credentials
stitch_credentials = json.loads(get_secret(secret_name, region_name))
db_stitch_host = stitch_credentials.get("host")
db_stitch_port = stitch_credentials.get("port")
db_stitch_db = stitch_credentials.get("dbClusterIdentifier")
db_stitch_username = stitch_credentials.get("username")
db_stitch_password = stitch_credentials.get("password")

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
    ("client_signed_at", "contractor_signed_at"),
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
team_profiles_df = team_profiles.toDF().select([i[0] for i in team_profiles_col_map])
payment_cycles_df = payment_cycles.toDF().select([i[0] for i in payment_cycles_col_map])
profile_df = profile.toDF().select([i[0] for i in profile_col_map])

# Rename Columns
transaction_df = reduce(lambda transaction_df, idx: transaction_df.withColumnRenamed(transaction_col_map[idx][0],
                                                                                     transaction_col_map[idx][1]),
                        range(len(transaction_col_map)), transaction_df)
invoice_df = reduce(
    lambda invoice_df, idx: invoice_df.withColumnRenamed(invoice_col_map[idx][0], invoice_col_map[idx][1]),
    range(len(invoice_col_map)), invoice_df)
withdrawal_df = reduce(
    lambda withdrawal_df, idx: withdrawal_df.withColumnRenamed(withdrawal_col_map[idx][0], withdrawal_col_map[idx][1]),
    range(len(withdrawal_col_map)), withdrawal_df)
contract_df = reduce(
    lambda contract_df, idx: contract_df.withColumnRenamed(contract_col_map[idx][0], contract_col_map[idx][1]),
    range(len(contract_col_map)), contract_df)
teams_df = reduce(lambda teams_df, idx: teams_df.withColumnRenamed(teams_col_map[idx][0], teams_col_map[idx][1]),
                  range(len(teams_col_map)), teams_df)
team_profiles_df = reduce(
    lambda team_profiles_df, idx: team_profiles_df.withColumnRenamed(team_profiles_col_map[idx][0],
                                                                     team_profiles_col_map[idx][1]),
    range(len(team_profiles_col_map)), team_profiles_df)
payment_cycles_df = reduce(
    lambda payment_cylces_df, idx: payment_cycles_df.withColumnRenamed(payment_cycles_col_map[idx][0],
                                                                       payment_cycles_col_map[idx][1]),
    range(len(payment_cycles_col_map)), payment_cycles_df)
profile_df = reduce(
    lambda profile_df, idx: profile_df.withColumnRenamed(profile_col_map[idx][0], profile_col_map[idx][1]),
    range(len(profile_col_map)), profile_df)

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
    sum(case when t.transaction_type='pay_in' then 1 else 0 end) as payins,
    sum(case when t.transaction_type='pay_in' then 
        abs(t.amount) / coalesce(get_json_object(i.rates, concat('$.rates.', t.currency)), 1) 
        else 0 end) as payin_amount_usd,
    sum(case when t.transaction_type='pay_out' then 1 else 0 end) as payouts,
    sum(case when t.transaction_type='pay_out' then 
        abs(t.amount) / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1) 
        else 0 end) as payout_amount_usd
    from transaction_df t
    left join invoice_df i on t.transaction_id=i.transaction_id
    left join withdrawal_df w on t.transaction_id=w.transaction_id
    where t.profile_id > 0
    and t.deleted_at is not null
    group by 1,2
""")

base_deleted_transactions = spark.sql("""
    select
    date(t.deleted_at) as day,
    t.profile_id,
    sum(case when t.transaction_type='pay_in' then 1 else 0 end) as cancelled_payins,
    sum(case when t.transaction_type='pay_in' then 
        abs(t.amount) / coalesce(get_json_object(i.rates, concat('$.rates.', t.currency)), 1) 
        else 0 end) as cancelled_payin_amount_usd,
    sum(case when t.transaction_type='pay_out' then 1 else 0 end) as cancelled_payouts,
    sum(case when t.transaction_type='pay_out' then 
        abs(t.amount) / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1) 
        else 0 end) as cancelled_payout_amount_usd
    from transaction_df t
    left join invoice_df i on t.transaction_id=i.transaction_id
    left join withdrawal_df w on t.transaction_id=w.transaction_id
    where t.profile_id > 0
    and t.deleted_at is null
    group by 1,2
""")

# INVOICES
base_invoices = spark.sql("""
    select
    date(i.created_at) as day,
    i.profile_id,
    count(*) as invoices_created,
    sum(case when i.currency <> i.payment_currency then 1 else 0 end) as fx_invoices_created,
    sum(i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.currency)), 1)) as invoiced_usd,
    sum(case when i.currency <> i.payment_currency then 
        i.amount / coalesce(get_json_object(i.rates, concat('$.rates.', i.currency)), 1) 
        else 0 end) as fx_invoiced_usd
    from invoice_df i
    where i.root_invoice_id is not null
    group by 1,2
""")

# WITHDRAWALS
base_withdrawals = spark.sql("""
    select
    date(w.created_at) as day,
    t.profile_id,
    count(*) as withdrawals_made,
    sum(case when t.currency <> w.settlement_currency then 1 else 0 end) as fx_withdrawals_made,
    sum(t.amount / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1)) as withdrawn_usd,
    sum(case when t.currency <> w.settlement_currency then 
        t.amount / coalesce(get_json_object(w.rates, concat('$.rates.', t.currency)), 1) 
        else 0 end) as fx_withdrawn_usd
    from withdrawal_df w
    left join transaction_df t on w.transaction_id=t.transaction_id
    where t.profile_id > 0
    group by 1,2
""")

# DEEL SERVICES
base_deel_services = spark.sql("""
    select
    date(t.created_at) as day,
    t.profile_id,
    sum(case when t.contract_id=-204 and transaction_type='pay_out' then 1 else 0 end) as deel_early_payout,
    sum(case when t.contract_id=-206 and transaction_type='pay_out' then 1 else 0 end) as deel_exchange_contract,
    sum(case when t.contract_id=-209 and transaction_type='pay_out' then 1 else 0 end) as deel_advance,
    count(c.contract_id) as deel_custom_domain
    from transaction_df t
    left join contract_df c on t.profile_id=c.creator_id and c.contract_id=-211
    where t.profile_id > 0
    group by 1,2
""")

# CONTRACTS - CLIENTS
base_contracts_clients_created = spark.sql("""
    select
    date(created_at) as day,
    client_id as profile_id,
    count(*) as contracts_created
    from contract_df
    group by 1,2
""")

base_contracts_clients_signed = spark.sql("""
    select
    date(created_at) as day,
    client_id as profile_id,
    count(*) as contracts_signed
    from contract_df
    where contract_id > 0
    group by 1,2
""")

base_contracts_clients_started = spark.sql("""
    select
    date(effective_date) as day,
    client_id as profile_id,
    count(*) as contracts_started
    from contract_df
    where contract_id > 0
    group by 1,2
""")

base_contracts_clients_completed = spark.sql("""
    select
    date(completed_at) as day,
    client_id as profile_id,
    count(*) as contracts_completed
    from contract_df c
    where contract_id > 0
    group by 1,2
""")

# CONTRACTS - CONTRACTORS
base_contracts_contractor_signed = spark.sql("""
    select
    date(created_at) as day,
    contractor_id as profile_id,
    count(*) as contracts_signed
    from contract_df
    where contract_id > 0
    group by 1,2
""")

base_contracts_contractor_started = spark.sql("""
    select
    date(effective_date) as day,
    contractor_id as profile_id,
    count(*) as contracts_started
    from contract_df
    where contract_id > 0
    group by 1,2
""")

base_contracts_contractor_completed = spark.sql("""
    select
    date(completed_at) as day,
    contractor_id as profile_id,
    count(*) as contracts_completed
    from contract_df
    where contract_id > 0
    group by 1,2
""")

# TEAMS

# No dates in DB to use
base_teams = spark.sql("""
    select 
    date(now()) as day,
    profile_id,
    count(distinct team_id) as teams
    from team_profiles_df
    group by 1,2
""")

# PAYMENTS
base_payments_clients = spark.sql("""
    select 
    t.day,
    c.client_id as profile_id,
    sum(case when pc.status='overdue' then 1 else 0 end) as payments_overdue,
    sum(case when pc.status='active' then 1 else 0 end) as payments_active,
    sum(case when pc.status='completed' then 1 else 0 end) as payments_completed,
    sum(case when pc.status='upcoming' then 1 else 0 end) as payments_upcoming,
    sum(case when pc.status='cancelled' then 1 else 0 end) as payments_cancelled
    from (select distinct date(created_at) as day from transaction_df) t
    left join payment_cycles_df pc on t.day >= pc.created_at and t.day <= pc.end
    left join contract_df c on pc.contract_id=c.contract_id
    group by 1,2
""")

base_payments_contractors = spark.sql("""
    select 
    t.day,
    c.contractor_id as profile_id,
    sum(case when pc.status='overdue' then 1 else 0 end) as payments_overdue,
    sum(case when pc.status='active' then 1 else 0 end) as payments_active,
    sum(case when pc.status='completed' then 1 else 0 end) as payments_completed,
    sum(case when pc.status='upcoming' then 1 else 0 end) as payments_upcoming,
    sum(case when pc.status='cancelled' then 1 else 0 end) as payments_cancelled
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
dt = base_deleted_transactions.alias("dt")
i = base_invoices.alias("i")
w = base_withdrawals.alias("w")
ds = base_deel_services.alias("ds")
# dcf = base_deel_cards_fees.alias("dcf")
# dct =  base_deel_card_transactions.alias("dct")

cli_create = base_contracts_clients_created.alias("cli_create")
cli_sign = base_contracts_clients_signed.alias("cli_sign")
cli_start = base_contracts_clients_started.alias("cli_start")
cli_comp = base_contracts_clients_completed.alias("cli_comp")

con_sign = base_contracts_contractor_signed.alias("con_sign")
con_start = base_contracts_contractor_started.alias("con_start")
con_comp = base_contracts_contractor_completed.alias("con_comp")

teams = base_teams.alias("teams")
cli_pay = base_payments_clients.alias("cli_pay")
con_pay = base_payments_contractors.alias("con_pay")

# CREATE BASE
r = t.join(dt, ['day', 'profile_id'], how='outer') \
    .join(i, ['day', 'profile_id'], how='outer') \
    .join(w, ['day', 'profile_id'], how='outer') \
    .join(ds, ['day', 'profile_id'], how='outer') \
    .join(cli_create, ['day', 'profile_id'], how='outer') \
    .join(cli_sign, ['day', 'profile_id'], how='outer') \
    .join(cli_start, ['day', 'profile_id'], how='outer') \
    .join(cli_comp, ['day', 'profile_id'], how='outer') \
    .join(con_sign, ['day', 'profile_id'], how='outer') \
    .join(con_start, ['day', 'profile_id'], how='outer') \
    .join(con_comp, ['day', 'profile_id'], how='outer') \
    .join(teams, ['day', 'profile_id'], how='outer') \
    .join(cli_pay, ['day', 'profile_id'], how='outer') \
    .join(con_pay, ['day', 'profile_id'], how='outer') \
    .join(p, 'profile_id', how='left') \
    .where(col('profile_id').isNotNull()) \
    .orderBy('day', ascending=False) \
    .select([
    'day',
    'profile_id',
    'profile_type',
    'user_id',
    #     'kyc',
    'email',
    #     'country',
    'payins',
    'payin_amount_usd',
    'payouts',
    'payout_amount_usd',
    'cancelled_payins',
    'cancelled_payin_amount_usd',
    'cancelled_payouts',
    'cancelled_payout_amount_usd',
    'invoices_created',
    'fx_invoices_created',
    'invoiced_usd',
    'fx_invoiced_usd',
    'withdrawals_made',
    'fx_withdrawals_made',
    'withdrawn_usd',
    'fx_withdrawn_usd',
    'deel_early_payout',
    'deel_exchange_contract',
    'deel_advance',
    'deel_custom_domain',
    #     'new_cards',
    #     'card_transactions',
    'contracts_created',
    coalesce(cli_sign.contracts_signed, con_sign.contracts_signed).alias("contracts_signed"),
    coalesce(cli_start.contracts_started, con_start.contracts_started).alias("contracts_started"),
    coalesce(cli_comp.contracts_completed, con_comp.contracts_completed).alias("contracts_completed"),

    'teams',
    coalesce(cli_pay.payments_overdue, con_pay.payments_overdue).alias("payments_overdue"),
    coalesce(cli_pay.payments_active, con_pay.payments_active).alias("payments_active"),
    coalesce(cli_pay.payments_completed, con_pay.payments_completed).alias("payments_completed"),
    coalesce(cli_pay.payments_upcoming, con_pay.payments_upcoming).alias("payments_upcoming"),
    coalesce(cli_pay.payments_cancelled, con_pay.payments_cancelled).alias("payments_cancelled"),
])

#############
### WRITE ###
#############

mode = "overwrite"
url = f"jdbc:postgresql://{db_stitch_host}:{db_stitch_port}/{db_stitch_db}"
properties = {
    "user": db_stitch_username, 
    "password": db_stitch_password,
    "driver": "org.postgresql.Driver"
    }
r.write.jdbc(url=url, table=destination_table, mode=mode, properties=properties)