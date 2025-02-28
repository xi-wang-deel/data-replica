-- stg_looker_deel__role.sql

{{
  config(
    materialized = 'table',
    schema = 'looker_deel',
    tags = ['daily']
  )
}}

with looker_roles as (
    select
        id as role_id,
        lower(name) as role_name,
        case
            when
                lower(name) in (
                    'admin', 'sub_admin', 'developer', 'edit dashboards', 'people_analytics_sales_developer', 'people_analytics_developer',
                    'support advanced editor', 'gemini', 'support basic editor'
                )
                then 'developer'
            when lower(name) in ('user', 'people_analytics_user', 'althernate_login') then 'user'
            when
                lower(name) in (
                    'download permission',
                    'alternate_login',
                    'viewer',
                    'people_analytics_sales_viewer',
                    'looker action usage',
                    'people_analytics_viewer',
                    'sftp usage'
                )
                then 'viewer'
            else 'undefined'
        end as role_billing_group,
        _fivetran_synced
    from {{ source('looker', 'role') }}
    where _fivetran_deleted = false
),

looker_contract as (
    select
        lc.looker_contract_id,
        lrp.role_group,
        lrp.commitment_unit_price
    from {{ ref('looker_contracts') }} as lc
        inner join {{ ref('looker_contract_role_group_pricing') }} as lrp
            on lc.looker_contract_id = lrp.looker_contract_id
    where
        lc.contract_start_date <= current_date
        and coalesce(lc.contract_end_date, current_date) >= current_date
),

final as (
    select
        lr.role_id,
        lr.role_name,
        lr.role_billing_group,
        lc.commitment_unit_price as role_price,
        lr._fivetran_synced
    from looker_roles as lr
        left join looker_contract as lc
            on lr.role_billing_group = lc.role_group
)

select *
from final
