-- int_pdh_feature_contracts_multiple_signatories_enablement.sql
--test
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
        spine.reporting_date,
        spine.organization_id,
        iff(lower(p.multiple_signatures) in ('required', 'optional'), 1, 0) as orgs_w_multiple_signatories_toggle
    from spine
        left join {{ ref('stg_deel_public__organizations') }} as p
            on spine.organization_id = p.organization_id
    where
        spine.ic_contracts_active > 0
    group by all
),

adoption_metric as (
    -- define adoption metric here
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'enablement' as metric_category, -- replace here metric category
        'pct_ic_orgs_w_multiple_signatories_toggle' as metric_name, -- replace here metric name
        joined.orgs_w_multiple_signatories_toggle as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value != 0 and metric_value < .05 then 'early_enablement'
            when metric_value >= .05 then 'enabled'
            else 'no_enablement'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'enabled', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'contracts_multiple_signatories_enablement'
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
