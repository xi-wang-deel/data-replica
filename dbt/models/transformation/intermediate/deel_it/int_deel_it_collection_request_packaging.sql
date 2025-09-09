-- int_deel_it_collection_request_packaging

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with packaging as (

    select
        id,
        collection_request_id,
        tracking_link,
        tracking_reference
    from {{ ref('stg_deel_it_public__collection_request_packagings') }}

),

sent_dates as (

    select
        collection_request_packaging_id,
        max(updated_at) as packaging_sent_to_user_date
    from {{ ref('stg_deel_it_public__collection_request_packaging_status_updates') }}
    where status = 'sent'
    group by collection_request_packaging_id

),

final as (

    select
        -- ids
        packaging.collection_request_id,

        -- strings
        packaging.tracking_link as packaging_tracking_link,
        packaging.tracking_reference as packaging_tracking_reference,

        -- timestamps
        sent_dates.packaging_sent_to_user_date

    from packaging
        left join sent_dates
            on packaging.id = sent_dates.collection_request_packaging_id

)

select * from final
