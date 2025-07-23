-- int_netsuite_accounts

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'account_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        a.account_id,
        a.account_number,
        a.parent_account_id,
        p.account_number as parent_account_number,

        -- Strings
        a.account_description,
        a.account_name,
        p.account_name as parent_account_name,
        a.account_type,
        s.subsidiary_country,
        s.subsidiary_name,
        coalesce(s.subsidiary_full_name, rs.subsidiary_full_name) as subsidiary_full_name,
        p.display_name as parent_display_name,
        case
            when left(p.account_number, 1) in ('4', '5', '6', '7') then 'pl'
            when left(p.account_number, 1) in ('1', '2', '3') then 'bs'
            when p.account_number is null then p.account_number
            else 'other'
        end
            as account_category,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced


        -- Semi-structured data

    from {{ ref('stg_netsuite_deel__accounts') }} as a
        left join {{ ref('stg_netsuite_deel__subsidiary') }} as s
            on a.account_subsidiary_id = s.subsidiary_id
        left join {{ ref('stg_netsuite_deel__subsidiary') }} as rs
            on a.account_rep_subsidiary_id = rs.subsidiary_id
        left join {{ ref('stg_netsuite_deel__accounts') }} as p
            on a.parent_account_id = p.account_id
)

select * from final
