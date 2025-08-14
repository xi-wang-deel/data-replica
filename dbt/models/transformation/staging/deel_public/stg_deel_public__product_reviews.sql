-- stg_deel_public__product_reviews.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as review_id,
        product,
        data as additional_info,
        profileid as profile_id,
        rating,
        action,
        category,
        message,
        message_category,
        team_name,
        product_vertical,
        open_replay_session_id,
        additional_info['contractId']::string as contract_oid,
        additional_info['clientId']::string as client_id,
        createdat as created_at,
        updatedat as updated_at,
        platform
    from {{ source('deel_public', 'productreviews') }}
    where
        _fivetran_deleted = false
        and deletedat is null
)

select *
from final
