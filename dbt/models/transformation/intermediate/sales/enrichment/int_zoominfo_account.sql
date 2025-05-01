--int_zoominfo_account.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

with accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts') }}
),

final as (
    select
        zi.*,
        a.account_id
    from accounts as a
        left join {{ ref('stg_zoominfo_deel__accounts') }} as zi
            on zi.zoominfo_company_id = try_cast(a.zoominfo_id as number)
)

select * from final
