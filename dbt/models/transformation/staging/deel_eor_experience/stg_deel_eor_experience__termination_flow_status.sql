-- stg_deel_eor_experience__termination_flow_status.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select
        --primary key
        {{ dbt_utils.generate_surrogate_key(['termination_status_id', 'termination_flow_id']) }} as unique_key,
        termination_status_id,

        --ids
        termination_flow_id

    from {{ source('deel_eor_experience', 'termination_flow_status') }}
    where _fivetran_deleted = false
)

select *
from final
