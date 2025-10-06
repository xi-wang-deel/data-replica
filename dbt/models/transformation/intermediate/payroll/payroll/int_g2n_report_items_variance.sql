-- int_g2n_report_items_variance.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with auto_explained_variances as (
    select distinct g2n_report_item_variance_id
    from {{ ref('stg_deel_payroll_g2n__g2n_report_items_variance_automated_explanations') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['v.g2n_report_item_variance_id','r.g2n_report_item_variance_reason_id']) }} as unique_key,
        v.g2n_report_item_variance_id,
        r.g2n_report_item_variance_reason_id,
        v.payroll_report_column_id,
        v.payroll_event_id,
        v.g2n_report_item_id,
        v.last_g2n_report_item_id,
        v.contract_id,

        -- Strings
        v.label as variance_label,
        v.category as variance_category,
        v.subcategory as variance_subcategory,
        v.status as variance_status,
        r.title as variance_reason_title,
        r.default_note as variance_reason_default_note,
        iff(ae.g2n_report_item_variance_id is not null, true, false) as is_automated_explanation,
        iff(aev.g2n_report_item_variance_id is not null, true, false) as has_auto_prepopulated_reason,

        -- Numerics
        v.value as variance_value,
        v.last_value as last_variance_value,
        v.difference as variance_difference,
        v.percentual_difference as variance_percentual_difference,
        ae.confidence,

        -- Booleans
        coalesce(r.is_variance_reason_active = true, false) as is_variance_reason_active,
        coalesce(r.is_custom_note_required = true, false) as has_custom_note,

        -- Dates

        -- Timestamps
        v.created_at as variance_created_at,
        v.updated_at as variance_updated_at,
        e.created_at as variance_explanation_created_at,
        ae.created_at as variance_automated_reason_created_at,
        r.created_at as variance_reason_created_at

    from {{ ref('stg_deel_payroll_g2n__g2n_report_items_variances') }} as v
        left join {{ ref('stg_deel_payroll_g2n__g2n_report_items_variance_explanations') }} as e
            on v.g2n_report_item_variance_id = e.g2n_report_item_variance_id
        left join {{ ref('stg_deel_payroll_g2n__g2n_report_items_variance_reasons') }} as r
            on e.g2n_report_item_variance_reason_id = r.g2n_report_item_variance_reason_id
        left join {{ ref('stg_deel_payroll_g2n__g2n_report_items_variance_automated_explanations') }} as ae
            on
                v.g2n_report_item_variance_id = ae.g2n_report_item_variance_id
                and e.g2n_report_item_variance_reason_id = ae.g2n_report_item_variance_reason_id
        left join auto_explained_variances as aev
            on v.g2n_report_item_variance_id = aev.g2n_report_item_variance_id
)

select *
from final
