-- stg_deel_verifications__background_check_individual_items.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_verifications',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as check_individual_item_id,
        public_id,

        -- Strings
        name,
        third_party_name,
        provider,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_verifications', 'background_check_individual_items') }}
    where _fivetran_deleted = false
)

select *
from final
