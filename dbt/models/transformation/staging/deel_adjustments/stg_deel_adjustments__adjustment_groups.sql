-- stg_deel_adjustments__adjustment_groups
{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}
with final as (
    select
        -- IDs
        id as adjustment_group_id,
        contract_oid,
        signature_attachment_id,
        offline_form_attachment_id,
        -- Strings
        departing_country,
        name as adjustment_group_name,
        reason as adjustment_group_reason,
        type as adjustment_group_type,
        report_path,
        -- Numerics
        -- Booleans
        -- Dates
        start_date,
        end_date,
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data
    from
        {{ source('deel_adjustments', 'adjustment_groups') }}
    where _fivetran_deleted = false
)

select *
from final
