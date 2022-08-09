{{ config(
    materialized = "table",
    schema = "vitally",
    tags = ["hourly", "success"]
) }}

-- Description:
-- This table is designed extract the churn data from the json object tracked in the vitally api.
-- The purpose of this table is to isolate vitally generated metrics. We can aggregate the daily perspective and merge with other analytics.

select
    partition_date as date,
    json_extract_path_text(traits, 'VITALLY_ACCOUNTS_ID') as organization_id,
    json_extract_path_text(traits, '"vitally.custom.churnedReasonTest"') as churned_reason, -- double quotes needed for keys with periods
    json_extract_path_text(traits, '"vitally.custom.churnSubreason"') as churned_sub_reason
from
    {{ ref('vitally_api_account_history') }}
where (churned_reason is not null -- add this filter just to keep the table size at a minimum
    or churned_sub_reason is not null)