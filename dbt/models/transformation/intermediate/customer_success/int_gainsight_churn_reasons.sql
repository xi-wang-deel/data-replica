-- int_gainsight_churn_reasons.sql

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    unique_key = 'gainsight_churn_reasons_id',
    tags = ['daily'],
) }}

with gainsight_company_history_with_churn_reason as (
    select
        try_to_numeric(organization_id_2_gc) as organization_id,
        max_churn_month_gc as last_churn_month,
        churn_main_reason_gc as churned_reason,
        churn_subreason_gc as churned_sub_reason,
        churn_subreason_addressable_gc as churned_addressable,
        partition_date
    from {{ ref('stg_gainsight_deel__company_history') }}
    where
        max_churn_month_gc is not null
        and (churn_main_reason_gc is not null or churn_subreason_gc is not null)
),

gainsight_company_churn_reason_with_max_date as (
    select
        organization_id,
        last_churn_month,
        churned_reason,
        churned_sub_reason,
        churned_addressable,
        max(partition_date) as max_date -- capture most recent date per org churn recent, used in qualify
    from gainsight_company_history_with_churn_reason
    group by 1, 2, 3, 4, 5
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'last_churn_month']) }} as gainsight_churn_reasons_id,
        organization_id,
        last_churn_month,
        churned_reason,
        churned_sub_reason,
        churned_addressable,
        'gainsight' as root_system -- add a system reference as this is unioned with Vitally data
    from gainsight_company_churn_reason_with_max_date
    where
        gainsight_churn_reasons_id not in ( -- removing erroneous records per CS request (DP-232)
            'cf5dae6e3466f092c2999c1073f0736f',
            '3170cf97803d7c898ecab7cde0716640'
        )
    qualify row_number() over (partition by organization_id, last_churn_month order by max_date desc) = 1
    -- use qualify in the case that two different reasons are entered in a single month
)

select *
from final
