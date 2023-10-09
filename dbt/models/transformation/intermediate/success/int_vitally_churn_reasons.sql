-- int_vitally_churn_reasons

{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'vitally_churn_reasons_id',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with vitally_accounts_history_with_churn_reason as (
    select *
    from {{ ref('stg_vitally_deel__account_history') }}
    where
        last_churn_month is not null
        and (churned_reason is not null or churned_sub_reason is not null)
),

vitally_churn_reason_with_max_date as (
    select
        organization_id,
        last_churn_month,
        churned_reason,
        churned_sub_reason,
        churned_addressable,
        max(partition_date) as max_date -- capture most recent date per org churn recent, used in qualify
    from vitally_accounts_history_with_churn_reason
    group by 1, 2, 3, 4, 5
),

final as (
    select
        {{ dbt_utils.surrogate_key(['organization_id', 'last_churn_month']) }} as vitally_churn_reasons_id,
        organization_id,
        last_churn_month,
        churned_reason,
        churned_sub_reason,
        churned_addressable
    from vitally_churn_reason_with_max_date
    qualify row_number() over (partition by organization_id, last_churn_month order by max_date desc) = 1
    -- use qualify in the case that two different reasons are entered in a single month
)

select *
from final
