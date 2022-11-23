{{ config(
    materialized = 'incremental',
    schema = 'vitally',
    unique_key = 'vitally_churn_daily_id',
    on_schema_change = 'append_new_columns',
    tags = ['daily', 'adhoc']
) }}

select
    {{ dbt_utils.surrogate_key(['partition_date', 'organization_id']) }} as vitally_churn_daily_id,
    partition_date as date,
    traits['VITALLY_ACCOUNTS_ID']::varchar as organization_id,
    traits['vitally.custom.churnedReasonTest']::varchar as churned_reason,
    traits['vitally.custom.churnSubreason']::varchar as churned_sub_reason,
    traits['vitally.custom.churnSubreasonAddressable']::varchar as churned_addressable
from {{ ref('vitally_api_account_history') }}
where (churned_reason is not null or churned_sub_reason is not null) -- filter for only churn reason data (for small storage)

{% if is_incremental() %}
  and date >= (select max(date) from {{ this }})
{% endif %}
