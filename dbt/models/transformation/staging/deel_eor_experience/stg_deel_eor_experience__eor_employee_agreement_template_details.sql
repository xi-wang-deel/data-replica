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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at


    from
        {{ source('deel_eor_experience_stream', 'eor_employee_agreement_template_details') }}
    where "_meta/op" != 'd'

)

select *
from final
