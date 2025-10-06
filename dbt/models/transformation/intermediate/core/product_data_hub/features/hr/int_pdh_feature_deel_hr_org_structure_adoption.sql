-- int_pdh_feature_deel_hr_org_structure_adoption.sql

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

daily_hris_profile_spine as ( -- import date / hris_profile_id values for date spine
    select
        iac.date::date as reporting_date,
        iac.hris_profile_id as hris_profile_id,
        iac.organization_id,
        count(distinct iac.contract_id) as count_active_contracts_on_date
    from {{ ref('int_contract_activity_daily') }} as iac
        left join {{ ref('int_hris_profiles') }} as ihp
            on iac.hris_profile_id = ihp.hris_profile_id
    where
        iac.hris_profile_id is not null
        and iac.organization_id is not null
        and iac.is_active_on_date
        and iac.contract_type_group in ('hris', 'gp')
    group by all
    having count_active_contracts_on_date > 0
),

events as (
    -- assigned a position - usage of org structures
    select
        ihp.hris_profile_id,
        hp.created_at::date as event_date
    from {{ ref('stg_deel_public__hris_positions') }} as hp
        left join {{ ref('int_hris_profiles') }} as ihp
            on hp.hris_profile_id = ihp.hris_profile_oid
    where
        hp.hris_team_id is not null
        and not hp.is_supportive

    union all

    -- assignment of relationships - parent
    select
        parent_hris_profile_id as hris_profile_id,
        created_at::date as event_date
    from {{ ref('stg_deel_public__hris_relationships') }}

    union

    -- assignment of relationships - child
    select
        child_hris_profile_id as hris_profile_id,
        created_at::date as event_date
    from {{ ref('stg_deel_public__hris_relationships') }}
),

org_events as (
    select
        daily_hris_profile_spine.reporting_date,
        daily_hris_profile_spine.organization_id,
        events.hris_profile_id
    from daily_hris_profile_spine
        left join events
            on
                daily_hris_profile_spine.hris_profile_id = events.hris_profile_id
                and daily_hris_profile_spine.reporting_date >= events.event_date
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct org_events.hris_profile_id) as count_workers_w_org_structure_or_relation_assigned,
        spine.hris_profiles_with_contract_active,
        (spine.gp_contracts_active + spine.hris_contracts_active) as total_de_contracts_active
    from spine
        left join org_events
            on
                spine.organization_id = org_events.organization_id
                and spine.reporting_date::date = org_events.reporting_date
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
        'pct_workers_w_org_structure_or_relation_assigned' as metric_name,
        round(coalesce(joined.count_workers_w_org_structure_or_relation_assigned, 0) / nullif(iff(joined.total_de_contracts_active > 0, joined.hris_profiles_with_contract_active, 0), 0), 2)
            as metric_value,
        case
            when metric_value >= .80 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_org_structure_adoption'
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
