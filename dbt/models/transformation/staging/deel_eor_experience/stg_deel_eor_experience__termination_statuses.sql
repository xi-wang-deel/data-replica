{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

select

    --primary key
    id as status_id,

    --strings
    name,
    friendly_name

from {{ source('deel_eor_experience', 'termination_statuses') }}
where _fivetran_deleted = false