-- int_pdh_feature_client_late_payment_fee.sql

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
    -- join the two previous CTEs together with the correct join condition
    -- This CTE should be at the organization_id | reporting_date grain
    select
        spine.reporting_date,
        spine.organization_id,
        count(sr.invoice_id) as metric_result
    from spine
        left join (
                {{ dbt_utils.union_relations([
                    ref('int_child_invoices'),
                    ref('int_payment_statements'),
                    ref('int_refund_statements'),
                    ref('int_credit_notes')
                ]) }}
        ) as i
            on
                spine.organization_id = i.organization_id
                and i.created_at::date between spine.reporting_date::date - 30 and spine.reporting_date::date
                and i.status = 'paid'
        left join {{ ref('stg_deel_public__service_reports') }} as sr
            on
                i.invoice_id = sr.invoice_id
                and sr.type = 'finance_late_payment_fee'
    where spine.total_contracts_active > 0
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
        'cnt_orgs_w_paid_late_payment_fee' as metric_name, -- replace here metric name
        coalesce(joined.metric_result::numeric(38, 6), 0) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'client_late_payment_fee'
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
