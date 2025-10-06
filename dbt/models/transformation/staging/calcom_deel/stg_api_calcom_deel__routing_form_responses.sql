-- stg_api_calcom_deel__routing_form_responses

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
        id as form_response_id,
        formid as form_id,
        formfillerid as form_filler_id,
        routedtobookinguid as routed_to_booking_uid,

        -- Strings
        try_parse_json(response) as form_response,

        -- Timestamps
        createdat::timestamp as submitted_at
    from {{ source('api', 'cal_routing_form_responses') }}
)

select * from final
