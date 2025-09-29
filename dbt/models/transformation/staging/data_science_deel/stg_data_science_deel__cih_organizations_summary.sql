-- stg_data_science_deel__cih_organizations_summary

{{
  config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        --IDs
        organization_id,

        --Variant
        itemized_summary as organization_summary,

        --Dates
        to_date(summarized_at, 'MM-DD-YYYY') as summarized_date,
        saved_at
    from {{ source('data_science', 'cih_organizations_summary') }}
    --order by summarized to get the latest summary and then by saved_at to deduplicate
    qualify 1 = row_number() over (partition by organization_id order by summarized_at desc, saved_at desc)
)

select *
from final
