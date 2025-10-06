-- stg_deel_it_public__term_and_conditions

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        name,
        case
            when id in (
                'd36c8cdd-f1c6-45c5-ae3b-dbf4f10946aa',
                '4103153a-353d-424c-8bed-c42f6e06fab9',
                'b0f1097f-1f45-4f8d-bfbc-cd6d244cbbfc',
                'b04da1a0-b216-4dbf-8146-18258dbbe396'
            ) then 'bundled'
            when id in (
                '43bcb9b8-e6f9-4251-b047-9cac21e5329c'
            ) then 'unbundled'
            else 'unbundled' -- assume any new t&c entries will be unbundled by default
        end as bundle_type

    from {{ source('deelit_public_stream', 'term_and_conditions') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
