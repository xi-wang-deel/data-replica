-- int_salesforce_users

{{ config(
    materialized = 'table',
    schema = 'salesforce',
    tags = ['salesforce']
  )
}}

with salesforce_users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

hris_users as (
    select * from {{ ref('dim_deelers_categorization') }}
),

final as (
    select
        usr.*,
        hris.hris_profile_id,
        mgr.name as manager_name,
        mgr.email as manager_email,
        usr.email || ' / ' || hris.manager_email_route as access_email_route
    from
        salesforce_users as usr
        left join salesforce_users as mgr
            on usr.manager_id = mgr.user_id
        left join hris_users as hris
            on usr.email = hris.work_email
)

select * from final
