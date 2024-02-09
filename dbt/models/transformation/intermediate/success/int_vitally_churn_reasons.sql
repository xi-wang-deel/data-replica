-- int_vitally_churn_reasons

{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'vitally_churn_reasons_id'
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

vitally_churn_reasons_deduped as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'last_churn_month']) }} as vitally_churn_reasons_id,
        organization_id,
        last_churn_month,
        churned_reason,
        churned_sub_reason,
        churned_addressable,
        {{ dbt_utils.generate_surrogate_key(['churned_reason', 'churned_sub_reason', 'churned_addressable']) }} as mapping_key
    from vitally_churn_reason_with_max_date
    qualify row_number() over (partition by organization_id, last_churn_month order by max_date desc) = 1
    -- use qualify in the case that two different reasons are entered in a single month
),

broken_mapping as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['churned_reason', 'churned_sub_reason', 'churned_addressable']) }} as mapping_key
    from {{ ref('broken_churn_reason_mapping') }}
),

final as ( -- use this CTE to join to a MAPPING table - this is done as the old automation for collecting churn reason in vitally was flawed
    select
        vcr.vitally_churn_reasons_id,
        vcr.organization_id,
        vcr.last_churn_month,
        bcr.new_churn_reason as churned_reason,
        bcr.new_churn_subreason as churned_sub_reason,
        bcr.new_addressable as churned_addressable,
        bcr.mapping_key,
        'vitally' as root_system -- add a system reference as this is unioned with gainsight data
    from vitally_churn_reasons_deduped as vcr
        left join broken_mapping as bcr
            on vcr.mapping_key = bcr.mapping_key
)

select *
from final
