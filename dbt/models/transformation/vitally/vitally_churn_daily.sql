{{ config(
    materialized = 'table',
    schema = 'vitally',
    unique_key = 'vitally_churn_daily_id',
    tags = ['hourly', 'success']
) }}

-- Description:
-- This table is designed extract the churn data from the json object tracked in the vitally api.
-- The purpose of this table is to isolate vitally generated metrics. We can aggregate the daily perspective and merge with other analytics.

select
    {{ dbt_utils.surrogate_key(['partition_date', 'organization_id']) }} as vitally_churn_daily_id,
    partition_date as date,
    traits['VITALLY_ACCOUNTS_ID']::varchar as organization_id,
    traits['vitally.custom.churnedReasonTest']::varchar as churned_reason,
    traits['vitally.custom.churnSubreason']::varchar as churned_sub_reason
from
    {{ ref('vitally_api_account_history') }}
where (churned_reason is not null -- add this filter just to keep the table size at a minimum
    or churned_sub_reason is not null)