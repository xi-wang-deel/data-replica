-- stg_deel_eor_experience__eor_employee_agreement_template_details.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        template_id,
        deel_entity_id,

        -- Booleans
        auto_send_out as is_auto_send_out_enabled,

        -- Timestamps
        created_at,
        updated_at


    from
        {{ source('deel_eor_experience', 'eor_employee_agreement_template_details') }}
    where _fivetran_deleted = false

)

select *
from final
