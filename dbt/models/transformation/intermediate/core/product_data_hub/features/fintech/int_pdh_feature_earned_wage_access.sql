-- int_pdh_feature_earned_wage_access.sql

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


-- we join here to contracts to keep only EOR contracts
-- there are multiple contracts per profile so we check at least one of them is eor to be eligible
-- there are two withdrawals in 2024 made by GP contracts, we exclude everything pre 2025

employees_used_earned_wage_access as (
    select
        wi.created_at::date as date,
        wo.profile_id,
        wi.organization_id,
        sum(iff(c.contract_type_main = 'eor', 1, 0)) as is_eligible
    from {{ ref('stg_deel_earned_wage_access__withdrawals') }} as wi
        left join {{ ref('stg_deel_earned_wage_access__workers') }} as wo
            on wi.worker_id = wo.ewa_worker_id
        left join {{ ref('int_contracts') }} as c
            on wo.profile_id = c.worker_profile_id
    where wi.status in ('PROCESSING', 'SUCCEEDED')
        and year(wi.created_at) > 2024
    group by all
    having is_eligible > 0
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(euewa.profile_id) as n_profiles,
        spine.eor_contracts_active
    from spine
        left join employees_used_earned_wage_access as euewa
            on
                euewa.date between spine.reporting_date::date - 30 and spine.reporting_date::date
                and spine.organization_id = euewa.organization_id
    where spine.eor_contracts_active > 0
    group by all

),

adoption_metric as (
    -- define adoption metric here
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category, -- replace here metric category
        'pct_count_employees_used_earned_wage_access' as metric_name, -- replace here metric name
        round(joined.n_profiles / nullif(joined.eor_contracts_active, 0), 2)::numeric(38, 6) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value != 0 and metric_value < .2 then 'early_adoption'
            when metric_value >= .2 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'earned_wage_access'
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
