{{ config(
    materialized = "table",
    schema = "vitally",
    tags = ["hourly", "success"]
) }}

select
    partition_date as date,
    json_extract_path_text(traits, 'VITALLY_ACCOUNTS_ID') as organization_id,
    json_extract_path_text(traits, '"vitally.custom.churnedReasonTest"') as churned_reason,
    json_extract_path_text(traits, '"vitally.custom.churnSubreason"') as churned_sub_reason
from
    {{ ref('vitally_api_account_history') }}
where
    (churned_reason is not null
    or churned_sub_reason is not null)