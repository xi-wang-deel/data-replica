-- int_pdh_feature_eor_own_entity_calculator.sql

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

joined as (
    select
        org.reporting_date::date as reporting_date,
        org.organization_id,
        iff(boolor_agg(evt.organization_id is not null), 1, 0) as metric_result
    from spine as org
        left join {{ ref('int_amplitude_events') }} as evt
            on
                org.organization_id = evt.organization_id
                and evt.page_path = '/services/hiring-tools'
                and lower(evt.product) = 'eor vs entity calculator'
                and evt.event_at::date between org.reporting_date::date - 90 and org.reporting_date::date
    where org.eor_contracts_active > 0
    group by 1, 2
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'is_org_an_entity_calculator_user' as metric_name,
        joined.metric_result as metric_value,
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed

    from joined
        inner join
            {{ ref('int_pdh_organization_eor_contracts_daily') }} as ec
            on joined.reporting_date = ec.reporting_date and joined.organization_id = ec.organization_id
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'eor_own_entity_calculator'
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
