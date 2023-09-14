-- fincrime_monitoring_risk_scoring_signals.sql

{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "machine_learning",
    tags = ['daily'],
    unique_key = 'rule_id',
) }}

-- noqa: disable=PRS
-- Just add new rules or make changes to the columns that make up the monitoring key

select
    a.rule_id,
    a.type,
    a.logical_group,
    a.variable_name,
    a.rule,
    a.is_active,
    a.created_at,
    a.updated_at,
    {{ dbt_utils.surrogate_key(['a.type', 'a.logical_group', 'a.variable_name', 'a.rule', 'a.is_active']) }} as monitoring_key
from values -- noqa
    (1, 'Contractor-EOR-Client', 'account_verification', 'SCORE_USER_VERIFIED', 'If the user is currently at a stage later than validation a point is deducted', true, '2023-06-01', current_timestamp),
    (2, 'Contractor-EOR-Client', 'account_verification', 'SCORE_RECENT', 'If the profile is less than 1 month old then a point is added, otherwise a point is deducted', true, '2023-06-01', current_timestamp),
    (3, 'Contractor', 'account_verification', 'SCORE_LEGAL_STATUS', 'If the company type is other than individual then half a point is added', true, '2023-06-01', current_timestamp),
    (4, 'Contractor-EOR-Client', 'account_verification', 'SCORE_LOGIN_RECENT', 'if the user logged in during the period of the last month then a point is deducted', true, '2023-06-01', current_timestamp),
    (5, 'Contractor-EOR-Client', 'identity', 'SCORE_CITIZEN_COUNTRY', 'If the citizen country is in the low risk category then a point is deducted, otherwise if it is in the high or extreme category a point is added', true, '2023-06-01', current_timestamp),
    (6, 'Contractor-EOR', 'identity', 'SCORE_TAX_RESIDENCE_COUNTRY', 'If the tax residence country is in the low risk category then a point is deducted, otherwise if it is in the high or extreme category a point is added', true, '2023-06-01', current_timestamp),
    (7, 'Contractor-EOR', 'identity', 'SCORE_ADDRESS_COUNTRY', 'If the country of address is in the low risk category then a point is deducted, otherwise if it is in the high or extreme category a point is added', true, '2023-06-01', current_timestamp),
    (8, 'Contractor-EOR-Client', 'account_verification', 'SCORE_DUPLICATE_IC', 'If the user has similar characteristics with another contractor then a point is added', true, '2023-06-01', current_timestamp),
    (9, 'Contractor-EOR-Client', 'account_verification', 'SCORE_DUPLICATE_EOR', 'If the user has similar characteristics with a client then a point is added', true, '2023-06-01', current_timestamp),
    (10, 'Contractor-EOR', 'account_verification', 'SCORE_DUPLICATE_CLIENT', 'If the user has similar characteristics with another contractor then a point is added', true, '2023-06-01', current_timestamp),
    (11, 'Contractor-EOR-Client', 'identity', 'SCORE_ADMIN_TAG', 'If the tag is either friend of deel, vip or deeler then a point is deducted, if it is pep, blacklisted, reduced trust or sanctions review then a point is added', true, '2023-06-01', current_timestamp),
    (12, 'Contractor-EOR-Client', 'account_verification', 'IS_BLOCKED', 'If the user is currently blocked then max points are given (max = 1)', true, '2023-06-01', current_timestamp),
    (13, 'Contractor-EOR-Client', 'identity', 'SCORE_KYC_STATUS', 'If the KYC is approved then a point is deducted, if it is rejected then a point is added', true, '2023-06-01', current_timestamp),
    (14, 'Contractor-EOR', 'identity', 'SCORE_SCREENING_TYPE', 'If the screening type is customVerification then a point is added', true, '2023-06-01', current_timestamp),
    (15, 'Contractor-EOR', 'identity', 'SCORE_KYC_DOC_TYPE', 'If the KYC document is of type OTHER then a point is added', true, '2023-06-01', current_timestamp),
    (16, 'Contractor-EOR', 'identity', 'SCORE_KYC_DOC_EXPIRATION', 'If the KYC document expiration date is after 3 years from today then a point is added', true, '2023-06-01', current_timestamp),
    (17, 'Contractor-EOR', 'identity', 'SCORE_SCREENING_SANCTIONS', 'If the screening type is sanctionsIO the screening has failed then a point is added', true, '2023-06-01', current_timestamp),
    (18, 'Contractor-EOR-Client', 'account_verification', 'SCORE_ONBOARDING_COMPLETED', 'If all the onboarding steps have been completed then a point is deducted', true, '2023-06-01', current_timestamp),
    (19, 'Contractor-EOR', 'contracts', 'SCORE_RECENT_CONTRACT', 'If the contractor has at least one contract less than 3 months old then a point is added, otherwise if all contracts are more than 1 years old then a point is deducted', true, '2023-06-01', current_timestamp),
    (20, 'Contractor', 'contracts', 'SCORE_CONTRACT_TYPE', 'If the type of at least one contract is either milestone or pay_as_you_go_time_based then a point is added, if eor then half a point is added', true, '2023-06-01', current_timestamp),
    (21, 'Contractor-EOR', 'contracts', 'SCORE_CONTRACT_STATUS', 'If the status of at least one contract is either cancelled, user_cancelled or rejected then a point is added', true, '2023-06-01', current_timestamp),
    (22, 'Contractor-EOR', 'contracts', 'SCORE_CONTRACT_SCOPE', 'If the description of at least one contract is null then a point is added', true, '2023-06-01', current_timestamp),
    (23, 'Contractor-EOR', 'client_payments', 'SCORE_PAYMENT_CYCLES', 'If the user has less than 3 payment cycles then a point is added, otherwise if the payment cycles are more than 6 then a point is deducted', true, '2023-06-01', current_timestamp),
    (24, 'Contractor-EOR-Client', 'client_payments', 'SCORE_RISKY_PAYMENT_METHOD_USED', 'If the payment_method of at least one invoice is stripe_ach, stripe_sepa_debit, stripe_bacs_debit, stripe_card or bt_card then a point is added', true, '2023-06-01', current_timestamp),
    (25, 'Contractor-EOR-Client', 'client_payments', 'SCORE_CLIENT_KYC', 'If at least one of the clients of the user has not been approved then a point is added', true, '2023-06-01', current_timestamp),
    (26, 'Contractor-EOR', 'client_payments', 'SCORE_CLIENT_EXISTS', 'If the contractor is not associated with a client then a point is added', true, '2023-06-01', current_timestamp),
    (27, 'Contractor-EOR-Client', 'contracts', 'SCORE_NUMBER_OF_ACTIVE_CONTRACTS', 'The contractor has more than 5 active contracts then a point is added', true, '2023-06-01', current_timestamp),
    (28, 'Contractor-EOR-Client', 'client_payments', 'SCORE_FAILED_CHARGE_BACK', 'If the contractor has at least one failed invoice which is a charge back then a point is added', true, '2023-06-01', current_timestamp),
    (29, 'Contractor', 'deel_card', 'SCORE_CARD_ELIGIBILITY', 'If the fact poa verification status is rejected then a point is added, otherwise if it is approved then a point is deducted', true, '2023-06-01', current_timestamp),
    (30, 'Contractor', 'deel_advance', 'SCORE_OVERDUE_ADVANCES', 'If the contractor had at least one advance with status being overdue then a point is added', true, '2023-06-01', current_timestamp),
    (31, 'Contractor', 'withdrawals', 'SCORE_MANY_WITHDRAWAL_METHODS', 'If the user has more than 5 withdrawal methods in his/her profile then a point is added', true, '2023-06-01', current_timestamp),
    (32, 'Contractor', 'withdrawals', 'SCORE_RISKY_WITHDRAWAL_METHOD_ADDED', 'If the contractor has added one of the risky withdraw methods (pay_pal, binance, coinbase) in his/her profile in the last one month then a point is added', true, '2023-06-01', current_timestamp),
    (33, 'Contractor', 'withdrawals', 'SCORE_RISKY_WITHDRAWAL_METHOD_USED', 'If the contractor has used one of the risky withdraw methods (pay_pal, binance, coinbase) in the past then a point is added', true, '2023-06-01', current_timestamp),
    (34, 'Contractor', 'withdrawals', 'SCORE_SUCCESSFUL_WITHDRAWALS', 'If the user has more than 3 successful withdrawals then a point is deducted otherwise a point is added', true, '2023-06-01', current_timestamp),
    (35, 'Contractor-EOR', 'withdrawals', 'SCORE_RFI', 'If the contractor had more than 3 RFIs during a withdrawal then a point is added', true, '2023-06-01', current_timestamp),
    (36, 'Contractor-EOR', 'client_payments', 'SCORE_ABORTED_PAYMENTS', 'If two from the last 3 invoices of the user are either refunded, failed or cancelled then a point is added', true, '2023-06-01', current_timestamp),
    (37, 'Contractor', 'withdrawals', 'SCORE_AUTO_APPROVE_WITHDRAWAL', 'If the user has auto-approve withdrawal on then a point is deducted', true, '2023-06-01', current_timestamp),
    (38, 'Contractor-EOR', 'client_payments', 'SCORE_OFF_CYCLES', 'If the user has more than 2 offcycles in the last 3 months then a point is added', true, '2023-06-01', current_timestamp),
    (39, 'Contractor', 'withdrawals', 'SCORE_BENEFICIARY_NAME', 'Comparing the beneficiary name with the account, if both are of the same type (individual) but different name then 0.5 is added, otherwise if different type and different name then a point is added ', true, '2023-06-01', current_timestamp),
    (40, 'Contractor-EOR-Client', 'account_verification', 'SCORE_EVER_BLOCKED', 'If the user was blocked at least once in the past then a point is added', true, '2023-06-01', current_timestamp),
    (41, 'Contractor-EOR-Client', 'account_verification', 'SCORE_CHANGED_EMAIL', 'If email has been changed in the past 1 week', true, '2023-06-01', current_timestamp),
    (42, 'Contractor-EOR-Client', 'account_verification', 'SCORE_CHANGED_PASSWORD', 'If the password has changed in the last week then a point is added', true, '2023-06-01', current_timestamp),
    (43, 'Contractor-EOR-Client', 'identity', 'SCORE_CHANGED_NAME_AFTER_KYC', 'If the name has been changed after the kyc was approved then a point is added', true, '2023-06-01', current_timestamp),
    (44, 'Contractor-EOR', 'withdrawals', 'SCORE_EARLY_WITHDRAWAL', 'If the first withdrawal happened a week after the profile has been created then a point is added', true, '2023-06-01', current_timestamp),
    (45, 'Contractor-EOR', 'withdrawals', 'SCORE_NEGATIVE_BALANCE', 'if the cumulative balance appeared to be negative at least once in the past then a point is added', true, '2023-06-01', current_timestamp),
    (46, 'Client', 'account_verification', 'SCORE_EDD1_STATUS', 'If edd1 status is rejected then a point is added otherwise a point is deducted', true, '2023-09-01', current_timestamp),
    (47, 'Client', 'account_verification', 'SCORE_EDD2_STATUS', 'If edd2 status is rejected then a point is added otherwise a point is deducted', true, '2023-09-01', current_timestamp),
    (48, 'Client', 'account_verification', 'SCORE_FIRST_INVOICE_REVIEW', 'If the status of the first invoice review was rejected then a point is added otherwise a point is deducted', true, '2023-09-01', current_timestamp),
    (49, 'Client', 'contracts', 'SCORE_ABORTED_CONTRACTS', 'If the number of aborted contracts is two or more then a point is added', true, '2023-09-01', current_timestamp),
    (50, 'Client', 'contracts', 'SCORE_ABORTED_CONTRACTS_RATE', 'The rate which corresponds to the number of aborted contracts divided by the total number of contracts is added to the risk score', true, '2023-09-01', current_timestamp),
    (51, 'Client', 'client_payments', 'SCORE_NUMBER_OF_PAYMENT_METHODS', 'If the number of payment methods is greater or equal to 5 then a point is added', true, '2023-09-01', current_timestamp),
    (52, 'Client', 'client_payments', 'SCORE_PAID_INVOICES', 'If the number of paid invoices is greater then 3 then a point is deducted', true, '2023-09-01', current_timestamp),
    (53, 'Client', 'client_payments', 'SCORE_LAST_MONTH_PAYMENT', 'If a successfull payment took place last month then a point is deducted otherwise a point is added', true, '2023-09-01', current_timestamp),
    (54, 'Client', 'client_payments', 'SCORE_FIRST_SUCCESSFUL_PAYMENT', 'If the first successful payment took place prior to 6 months ago then a point is deducted otherwise a point is added', true, '2023-09-01', current_timestamp),
    (55, 'Client', 'client_payments', 'SCORE_DUE_PAYMENTS_RATE', 'The rate which corresponds to the number of total invoices divided by the number of overdued invoices is added to the risk score', true, '2023-09-01', current_timestamp),
    (56, 'Client', 'client_payments', 'SCORE_FAILED_PAYMENTS_RATE', 'The rate which corresponds to the number of failed payments divided by the number of total payments is added to the risk score', true, '2023-09-01', current_timestamp),
    (57, 'Client', 'client_payments', 'SCORE_LARGE_OFFCYCLES_RATE', 'The rate which corresponds to the number of offcycles of more than 700 USD divided by the total number of invoices is added to the risk score', true, '2023-09-01', current_timestamp),
    (58, 'Client', 'client_payments', 'SCORE_PERIODIC_AUTOMATION_RULE', 'Adds a point from 0 to 1 to the risk score based on if an automation-rule was inplace 3 months ago, 6 months ago or longer', true, '2023-09-01', current_timestamp),
    (59, 'Client', 'client_payments', 'SCORE_PERIODIC_FAILED_INVOICES', 'Adds a point from 0 to 1 to the risk score based on if the status of at least an invoice 3 months ago, 6 months ago or longer was failed', true, '2023-09-01', current_timestamp),
    (60, 'Client', 'client_payments', 'SCORE_PERIODIC_CANCELED_INVOICES', '', true, '2023-09-01', current_timestamp),
    (61, 'Client', 'client_payments', 'SCORE_HAS_CHARGEBACKS', 'If number of chargebacks is anything above zero then a point is added', true, '2023-09-01', current_timestamp),
    (62, 'Client', 'client_payments', 'SCORE_SUCCESSFUL_PAYMENTS_CONTRACT_RATIO', 'If the rate which corresponds to the number of successful payments divided by the total number of contracts is greater than 1 then a point is added, if it is greater than 5 (5x more payments than contracts) then 1.5 points are added', true, '2023-09-01', current_timestamp)


as a (rule_id, type, logical_group, variable_name, rule, is_active, created_at, updated_at)
{% if is_incremental() %}
where not exists (select 1 as v from {{ this }} i where i.rule_id = a.rule_id and i.monitoring_key = {{ dbt_utils.surrogate_key(['a.type', 'a.logical_group', 'a.variable_name', 'a.rule', 'a.is_active']) }})
{% endif %}