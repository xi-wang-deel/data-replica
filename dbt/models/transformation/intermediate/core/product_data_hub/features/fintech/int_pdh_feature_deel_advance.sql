-- int_pdh_feature_deel_advance.sql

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

deel_advances as (
    select
        a.approved_at::date as start_date,
        coalesce(a.settled_at, a.due_date)::date as end_date,
        a.contract_id,
        a.contractor_id as profile_id
    from {{ ref('int_deel_advances') }} as a
    where a.approved_at is not null
),  

joined as (
    -- join the two previous CTEs together with the correct join condition
    -- This CTE should be at the organization_id | reporting_date grain
    select
        spine.reporting_date,
        spine.organization_id,
        spine.contractors_eligible_for_deel_advance,
        count(distinct da.profile_id) as n_profiles
    from spine
        left join {{ ref('int_contract_activity_daily') }} as ca
            on
                spine.reporting_date = ca.date
                and spine.organization_id = ca.organization_id
                and ca.contract_type_main = 'ic'
        left join deel_advances as da
            on
                ca.date between da.start_date and da.end_date
                and ca.contract_id = da.contract_id
                and ca.worker_profile_id = da.profile_id
    where spine.contractors_eligible_for_deel_advance > 0
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'count_ic_profiles_w_ongoing_approved_advance' as metric_name,
        round(n_profiles / nullif(contractors_eligible_for_deel_advance, 0), 2)::numeric(38, 6) as metric_value,
        case
            when metric_value != 0 and metric_value < .2 then 'early_adoption'
            when metric_value >= .2 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_advance'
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
