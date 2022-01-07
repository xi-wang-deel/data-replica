{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform","eor"]
) }}

select
    employee_bank_info_id,
    employee_profile_id,
    status,
    payload['accountNumber']::text as account_number,
    payload['bankCodeBicSwift']::text as bank_code_bic_swift,
    payload['iban']::text as iban,
    payload['accountType']::text as account_type,
    payload['achRoutingNumber']::text as ach_routing_number,
    payload['eMail']::text as email,
    payload['ukSortCode']::text as uk_sort_code,
    payload['ifscCode']::text as ifsc_code,
    payload['ifscBankBranch']::text as ifsc_bank_branch,
    payload['transitNumber']::text as transit_number,
    payload['swiftBicCode']::text as swift_bic_code,
    payload['ibanAccountNumber']::text as iban_account_number,
    payload['recipientsBankNameBicSwift']::text as recipients_bank_name_bic_swift,
    payload['bankCode']::text as bank_code,
    payload['bankName']::text as bank_name,
    payload['bic']::text as bic,
    payload['bsbCode']::text as bsb_code,
    created_at,
    updated_at

from {{ active_snapshot('employee_bank_info_snapshot') }}