-- stg_deel_payroll_g2n__g2n_report_items_variance_reasons.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'g2n_report_item_variance_reason_id',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as g2n_report_item_variance_reason_id,
        created_by as created_by_user_id,
        updated_by as updated_by_user_id,

        -- Strings
        title,
        country,
        default_note,

        -- Numerics

        -- Booleans
        requires_custom_note as is_custom_note_required,
        active as is_variance_reason_active,
        created_by_tech_ops as is_created_by_tech_ops,

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_g2n', 'g2n_report_items_variance_reasons') }}
    where _fivetran_deleted = false
)

select *
from final
