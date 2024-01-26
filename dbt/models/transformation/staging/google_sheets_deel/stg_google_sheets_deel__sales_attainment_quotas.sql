-- stg_google_sheets_deel__sales_attainment_quotas.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        quota_month,
        name as user_name,
        user_id,
        email,
        start_date,
        months_in_deel,
        termination_date,
        fully_ramped,
        ramp_percentage,
        current_role_start_date,
        segment,
        on_leave,
        region,
        subregion,
        sales_team,
        role,
        manager,
        new_biz_quota,
        expansion_quota,
        total_quota,
        new_biz_credited_rev,
        expansion_credited_rev,
        total_revenue_credited
    from
        {{ source('google_sheets', 'final_quota_carrying_team_history') }}
)

select * from final
