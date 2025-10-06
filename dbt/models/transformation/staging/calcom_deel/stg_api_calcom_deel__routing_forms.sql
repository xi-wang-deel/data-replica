-- stg_api_calcom_deel__routing_forms

{{
  config(
    materialized = 'view',
    schema = 'calcom',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as form_id,

        -- Strings
        description as form_description,
        name as form_name,
        try_parse_json(replace(fields, 'None', 'null')) as form_fields,

        -- Timestamps
        createdat as created_at
    from {{ source('api', 'cal_routing_forms') }}
)

select * from final
