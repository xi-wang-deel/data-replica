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
    (1, 'Contractor', 'account_verification', 'SCORE_USER_VERIFIED', 'If the user is currently at a stage later than validation a point is deducted', true, '2023-06-01', current_timestamp),
    (2, 'Contractor', 'account_verification', 'SCORE_RECENT', 'If the profile is less than 1 month old then a point is added, otherwise a point is deducted', true, '2023-06-01', current_timestamp),
    (3, 'Contractor', 'account_verification', 'SCORE_LEGAL_STATUS', 'If the company type is other than individual then half a point is added', true, '2023-06-01', current_timestamp),
    (4, 'Contractor', 'account_verification', 'SCORE_LOGIN_RECENT', 'if the user logged in during the period of the last month then a point is deducted', true, '2023-06-01', current_timestamp),
    (5, 'Contractor', 'basic_identity', 'SCORE_CITIZEN_COUNTRY', 'If the citizen country is in the low risk category then a point is deducted, otherwise if it is in the high or extreme category a point is added', true, '2023-06-01', current_timestamp),
    (6, 'Contractor', 'identity', 'SCORE_TAX_RESIDENCE_COUNTRY', 'If the tax residence country is in the low risk category then a point is deducted, otherwise if it is in the high or extreme category a point is added', true, '2023-06-01', current_timestamp),
    (7, 'Contractor', 'identity', 'SCORE_ADDRESS_COUNTRY', 'If the country of address is in the low risk category then a point is deducted, otherwise if it is in the high or extreme category a point is added', true, '2023-06-01', current_timestamp),
    (8, 'Contractor', 'account_verification', 'SCORE_DUPLICATE_IC', 'If the user has similar characteristics with another contractor then a point is added', true, '2023-06-01', current_timestamp),
    (9, 'Contractor', 'account_verification', 'SCORE_DUPLICATE_EOR', 'If the user has similar characteristics with a client then a point is added', true, '2023-06-01', current_timestamp),
    (10, 'Contractor', 'account_verification', 'SCORE_DUPLICATE_CLIENT', 'If the user has similar characteristics with another contractor then a point is added', true, '2023-06-01', current_timestamp),
    (11, 'Contractor', 'identity', 'SCORE_ADMIN_TAG', 'If the tag is either friend of deel, vip or deeler then a point is deducted, if it is pep, blacklisted, reduced trust or sanctions review then a point is added', true, '2023-06-01', current_timestamp),
    (12, 'Contractor', 'account_verification', 'IS_BLOCKED', 'If the user is currently blocked then max points are given (max = 1)', true, '2023-06-01', current_timestamp),
    (13, 'Contractor', 'identity', 'SCORE_KYC_STATUS', 'If the KYC is approved then a point is deducted, if it is rejected then a point is added', true, '2023-06-01', current_timestamp),
    (14, 'Contractor', 'identity', 'SCORE_SCREENING_TYPE', 'If the screening type is customVerification then a point is added', true, '2023-06-01', current_timestamp),
    (15, 'Contractor', 'identity', 'SCORE_KYC_DOC_TYPE', 'If the KYC document is of type OTHER then a point is added', true, '2023-06-01', current_timestamp),
    (16, 'Contractor', 'identity', 'SCORE_KYC_DOC_EXPIRATION', 'If the KYC document expiration date is after 3 years from today then a point is added', true, '2023-06-01', current_timestamp),
    (17, 'Contractor', 'identity', 'SCORE_SCREENING_SANCTIONS', 'If the screening type is sanctionsIO the screening has failed then a point is added', true, '2023-06-01', current_timestamp),
    (18, 'Contractor', 'account_verification', 'SCORE_ONBOARDING_COMPLETED', 'If all the onboarding steps have been completed then a point is deducted', true, '2023-06-01', current_timestamp),
    (19, 'Contractor', 'contracts', 'SCORE_RECENT_CONTRACT', 'If the contractor has at least one contract less than 3 months old then a point is added, otherwise if all contracts are more than 1 years old then a point is deducted', true, '2023-06-01', current_timestamp),
    (20, 'Contractor', 'contracts', 'SCORE_CONTRACT_TYPE', 'If the type of at least one contract is either milestone or pay_as_you_go_time_based then a point is added, if eor then half a point is added', true, '2023-06-01', current_timestamp),
    (21, 'Contractor', 'contracts', 'SCORE_CONTRACT_STATUS', 'If the status of at least one contract is either cancelled, user_cancelled or rejected then a point is added', true, '2023-06-01', current_timestamp),
    (22, 'Contractor', 'contracts', 'SCORE_CONTRACT_SCOPE', 'If the description of at least one contract is null then a point is added', true, '2023-06-01', current_timestamp),
    (23, 'Contractor', 'client_payments', 'SCORE_PAYMENT_CYCLES', 'If the user has less than 3 payment cycles then a point is added, otherwise if the payment cycles are more than 6 then a point is deducted', true, '2023-06-01', current_timestamp),
    (24, 'Contractor', 'client_payments', 'SCORE_RISKY_PAYMENT_METHOD_USED', 'If the payment_method of at least one invoice is stripe_ach, stripe_sepa_debit, stripe_bacs_debit, stripe_card or bt_card then a point is added', true, '2023-06-01', current_timestamp),
    (25, 'Contractor', 'client_payments', 'SCORE_CLIENT_KYC', 'If at least one of the clients of the user has not been approved then a point is added', true, '2023-06-01', current_timestamp),
    (26, 'Contractor', 'client_payments', 'SCORE_CLIENT_EXISTS', 'If the contractor is not associated with a client then a point is added', true, '2023-06-01', current_timestamp),
    (27, 'Contractor', 'contracts', 'SCORE_NUMBER_OF_ACTIVE_CONTRACTS', 'The contractor has more than 5 active contracts then a point is added', true, '2023-06-01', current_timestamp),
    (28, 'Contractor', 'client_payments', 'SCORE_FAILED_CHARGE_BACK', 'If the contractor has at least one failed invoice which is a charge back then a point is added', true, '2023-06-01', current_timestamp),
    (29, 'Contractor', 'deel_card', 'SCORE_CARD_ELIGIBILITY', 'If the fact poa verification status is rejected then a point is added, otherwise if it is approved then a point is deducted', true, '2023-06-01', current_timestamp),
    (30, 'Contractor', 'deel_advance', 'SCORE_OVERDUE_ADVANCES', 'If the contractor had at least one advance with status being overdue then a point is added', true, '2023-06-01', current_timestamp),
    (31, 'Contractor', 'withdrawals', 'SCORE_MANY_WITHDRAWAL_METHODS', 'If the user has more than 5 withdrawal methods in his/her profile then a point is added', true, '2023-06-01', current_timestamp),
    (32, 'Contractor', 'withdrawals', 'SCORE_RISKY_WITHDRAWAL_METHOD_ADDED', 'If the contractor has added one of the risky withdraw methods (pay_pal, binance, coinbase) in his/her profile in the last one month then a point is added', true, '2023-06-01', current_timestamp),
    (33, 'Contractor', 'withdrawals', 'SCORE_RISKY_WITHDRAWAL_METHOD_USED', 'If the contractor has used one of the risky withdraw methods (pay_pal, binance, coinbase) in the past then a point is added', true, '2023-06-01', current_timestamp),
    (34, 'Contractor', 'withdrawals', 'SCORE_SUCCESSFUL_WITHDRAWALS', 'If the user has more than 3 successful withdrawals then a point is deducted otherwise a point is added', true, '2023-06-01', current_timestamp),
    (35, 'Contractor', 'withdrawals', 'SCORE_RFI', 'If the contractor had more than 3 RFIs during a withdrawal then a point is added', true, '2023-06-01', current_timestamp),
    (36, 'Contractor', 'client_payments', 'SCORE_ABORTED_PAYMENTS', 'If two from the last 3 invoices of the user are either refunded, failed or cancelled then a point is added', true, '2023-06-01', current_timestamp),
    (37, 'Contractor', 'withdrawals', 'SCORE_AUTO_APPROVE_WITHDRAWAL', 'If the user has auto-approve withdrawal on then a point is deducted', true, '2023-06-01', current_timestamp),
    (38, 'Contractor', 'client_payments', 'SCORE_OFF_CYCLES', 'If the user has more than 2 offcycles in the last 3 months then a point is added', true, '2023-06-01', current_timestamp),
    (39, 'Contractor', 'withdrawals', 'SCORE_BENEFICIARY_NAME', 'Comparing the beneficiary name with the account, if both are of the same type (individual) but different name then 0.5 is added, otherwise if different type and different name then a point is added ', true, '2023-06-01', current_timestamp),
    (40, 'Contractor', 'account_verification', 'SCORE_EVER_BLOCKED', 'If the user was blocked at least once in the past then a point is added', true, '2023-06-01', current_timestamp),
    (41, 'Contractor', 'account_verification', 'SCORE_CHANGED_EMAIL', 'If email has been changed in the past 1 week', true, '2023-06-01', current_timestamp),
    (42, 'Contractor', 'account_verification', 'SCORE_CHANGED_PASSWORD', 'If the password has changed in the last week then a point is added', true, '2023-06-01', current_timestamp),
    (43, 'Contractor', 'identity', 'SCORE_CHANGED_NAME_AFTER_KYC', 'If the name has been changed after the kyc was approved then a point is added', true, '2023-06-01', current_timestamp),
    (44, 'Contractor', 'withdrawals', 'SCORE_EARLY_WITHDRAWAL', 'If the first withdrawal happened a week after the profile has been created then a point is added', true, '2023-06-01', current_timestamp),
    (45, 'Contractor', 'withdrawals', 'SCORE_NEGATIVE_BALANCE', 'if the cumulative balance appeared to be negative at least once in the past then a point is added', true, '2023-06-01', current_timestamp)

as a (rule_id, type, logical_group, variable_name, rule, is_active, created_at, updated_at)
{% if is_incremental() %}
where not exists (select 1 as v from {{ this }} i where i.rule_id = a.rule_id and i.monitoring_key = {{ dbt_utils.surrogate_key(['a.type', 'a.logical_group', 'a.variable_name', 'a.rule', 'a.is_active']) }})
{% endif %}