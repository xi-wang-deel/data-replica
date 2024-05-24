{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'aml',
    tags = ['daily'],
    unique_key = 'rule_id',
    enabled = false
) }}

-- noqa: disable=PRS
-- Just add new rules or make changes to the columns that make up the monitoring key

select
    a.rule_id, 
    a.type, 
    a.rule, 
    a.description, 
    a.is_active,
    a.created_at, 
    a.updated_at,
    {{ dbt_utils.generate_surrogate_key(['a.type' , 'a.rule', 'a.description', 'a.is_active']) }} as monitoring_key
from values
    (1, 'topup', 'Failed to verify external account 24h', 'When a Client fails to confirm their payment method (using the confirmation code) 3 times in 24h', true, '2022-04-01', current_timestamp),
    (2, 'topup', 'Failed to verify external account all time', 'When a Client fails to confirm their payment method (using the confirmation code) 10 times all time', true, '2022-04-01', current_timestamp),
    (3, 'topup', 'Multiple external top-up accounts 30 days', 'When a Client tops up using 5 or more unique accounts in 1 month (30 days)', true, '2022-04-01', current_timestamp),
    (4, 'topup', 'Multiple external top-up accounts all time', 'When a Client tops up using 10 or more unique accounts all time', true, '2022-04-01', current_timestamp),
    (5, 'transaction', 'Large payout transactions', 'When a Contractor makes a single payout of $25k or more', true, '2022-04-01', current_timestamp),
    (6, 'transaction', 'Transactions to new high risk countries', 'When a Contractor makes a payment to a high risk country that was not previously doing so', true, '2022-04-01', current_timestamp),
    (7, 'transaction', 'Transactions to new high risk currencies', 'When a Contractor makes a payment to a high risk currency that was not previously doing so', true, '2022-04-01', current_timestamp),
    (8, 'transaction', 'Transactions to extreme risk countries', 'When a Contractor makes a payment to any extreme risk country', true, '2022-04-01', current_timestamp),
    (9, 'transaction', 'Transactions to extreme risk currencies', 'When a Contractor makes a payment to any extreme risk currency', true, '2022-04-01', current_timestamp),
    (10, 'transaction', 'Deel card transactions in extreme risk countries', 'When a Deel card transactions is made in any extreme risk country', true, '2022-04-01', current_timestamp),
    (11, 'transaction', 'Deel card transactions in extreme risk currencies', 'When a Deel card transactions is made in any extreme risk currency', true, '2022-04-01', current_timestamp),
    (12, 'due diligence', 'New high risk country contractor', 'When a client has a contractor in a high risk country that was not previously doing so', true, '2022-04-01', current_timestamp),
    (13, 'due diligence', 'Clients and contractors in extreme risk countries', 'When client or contractor signs up from an extreme risk country', true, '2022-04-01', current_timestamp),
    (14, 'due diligence', 'Change in aml related details', 'When a client or contractor changes aml related profile details', true, '2022-04-01', current_timestamp),
    (15, 'due diligence', 'Change in aml related details before high activity', 'When a client or contractor changes aml related profile details and multiple (>=30) transactions are made', true, '2022-04-01', current_timestamp),
    (16, 'payout', 'Multiple withdrawal methods 30 days', 'When a Contractor withdraws using 5 or more unique methods in 1 month (30 days)', true, '2022-04-01', current_timestamp),
    (17, 'payout', 'Multiple withdrawal methods all time', 'When a Contractor withdraws using 10 or more unique methods all time', true, '2022-04-01', current_timestamp),
    (18, 'transaction', 'High number of transactions in a short amount of time', 'When a user has more than 30 Deel transactions in a week', false, '2022-04-01', current_timestamp),
    (19, 'transaction', 'Anomalous increase in overall transaction amount', 'Payin amount increases by max(50%, $250,000) in a month', true, '2022-04-01', current_timestamp),
    (20, 'transaction', 'Anomalous increase in overall transaction volume', 'Payin volume increases by max(50%, 25) in a month', true, '2022-04-01', current_timestamp),
    (21, 'transaction', 'Client pays a large amount but has low contractor diversity', 'Clients pays more than $30k per contractor in a month', true, '2022-04-01', current_timestamp),
    (22, 'due diligence', 'High risk country contractor', 'When a client adds a contractor in a high risk country', true, '2022-04-01', current_timestamp),
    (23, 'transaction', 'High risk country contractor payout', 'When a client has a contractor payout to a new high risk country', true, '2022-04-01', current_timestamp),
    (24, 'transaction', 'High number of same transaction amounts in a short amount of time', 'When a user has more than 15 same Deel transaction amounts in a week', true, '2022-04-01', current_timestamp)
as a (rule_id, type, rule, description, is_active, created_at, updated_at)
{% if is_incremental() %}
where not exists (select 1 as v from {{ this }} i where i.rule_id = a.rule_id and i.monitoring_key = {{ dbt_utils.generate_surrogate_key(['a.type' , 'a.rule', 'a.description', 'a.is_active']) }})
{% endif %}
