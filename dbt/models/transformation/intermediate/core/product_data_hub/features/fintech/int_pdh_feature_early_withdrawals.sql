-- int_pdh_feature_early_withdrawals.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
) }}

with spine as (
    select *
    from {{ ref('int_pdh_daily_organization_spine') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

feature_specific_logic as (
    select
        i.money_received_at::date as date,
        i.contractor_profile_id as profile_id,
        c.organization_id
    from {{ ref('stg_deel_public__invoice') }} as i
        inner join {{ ref('int_contracts') }} as c
            on i.contract_id = c.contract_id
    where
        i.is_early_paid = true
        and i.status = 'paid'
    group by all
),

joined as (
    -- join the two previous CTEs together with the correct join condition
    -- This CTE should be at the organization_id | reporting_date grain
    select
        spine.reporting_date,
        spine.organization_id,
        spine.ic_contracts_active,
        count(distinct fsl.profile_id) as n_profiles
    from spine
        left join {{ ref('int_contract_activity_daily') }} as ca
            on
                spine.reporting_date = ca.date
                and spine.organization_id = ca.organization_id
                and ca.contract_type_main = 'ic'
        left join feature_specific_logic as fsl
            on
                ca.date between fsl.date and fsl.date + interval '30 days'
                and ca.worker_profile_id = fsl.profile_id
    where spine.ic_contracts_active > 0
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_count_ic_profiles_used_early_withdrawal' as metric_name,
        round(n_profiles / nullif(joined.ic_contracts_active, 0), 2)::numeric(38, 6) as metric_value,
        case
            when metric_value != 0 and metric_value < .2 then 'early_adoption'
            when metric_value >= .2 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'early_withdrawals'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'feature_name',
        'metric_category']) }} as unique_key,
        *
    from adoption_metric
)

select *
from final
