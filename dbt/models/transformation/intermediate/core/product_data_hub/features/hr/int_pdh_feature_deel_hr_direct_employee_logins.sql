-- int_pdh_feature_deel_hr_direct_employee_logins.sql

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

orgs_with_active_direct_employee_contracts as (
    select
        organization_id,
        date
    from {{ ref('int_contract_activity_daily') }}
    where
        is_active_on_date = true
        and contract_type_group in ('hris', 'gp')
    group by organization_id, date
),

logins as (
    select
        events.created_at::date as created_at,
        mapping.organization_id,
        count(events.profile_event_id) as count_direct_employee_logins
    from {{ ref('stg_deel_public__profile_events') }} as events
        inner join {{ ref('stg_deel_public__profile') }} as prof
            on events.profile_id = prof.profile_id
        inner join {{ ref('base_profile_organization_mapping') }} as mapping
            on prof.profile_id = mapping.profile_id
    where
        events.type = 'login'
        and prof.profile_type = 'hris_direct_employee'
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        sum(logins.count_direct_employee_logins) as count_direct_employee_logins_30d
    from spine
        inner join orgs_with_active_direct_employee_contracts as orgs
            on
                spine.organization_id = orgs.organization_id
                and spine.reporting_date = orgs.date
        left join logins
            on
                spine.organization_id = logins.organization_id
                and logins.created_at between spine.reporting_date::date - 30 and spine.reporting_date::date
    where
        spine.total_contracts_active > 0
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_orgs_with_direct_employees_logins' as metric_name,
        coalesce(joined.count_direct_employee_logins_30d, 0) as metric_value,
        case
            when metric_value >= 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_direct_employee_logins'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from adoption_metric
)

select *
from final
