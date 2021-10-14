{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["product"]
)}}

select
    c.contract_id,
    g.contract_id as guaran_contract_id,
    c.client_profile_id,
    c.contractor_profile_id,
    c.status,
    c.contract_type,
    co.country,
    case when CAST(g.created_at as date) >= CAST(c.created_at as date) AND g.plan_notice_period is NULL then 'upgrade'
         when g.plan_notice_period is not null and g.plan_notice_period > current_date() then 'downgrade'
         when g.plan_notice_period is not null and g.plan_notice_period < current_date() then 'downgrade_over' else null end as down_or_upgrade,
    g.eligible,
    g.assessment,
    g.plan,
    g.plan_notice_period,
    c.created_at as contract_created_at,
    g.created_at as guaran_created_at

    from
         {{active_snapshot('contract_snapshot') }} as c
         left join {{active_snapshot('guarantees_snapshot')}} as g
                  on g.contract_id = c.contract_id
         left join {{ref('dim_contractor')}} as co
                  on c.contractor_profile_id = co.contractor_id