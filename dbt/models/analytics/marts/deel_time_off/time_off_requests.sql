-- time_off_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'time_off_event_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_time_off',
    tags = ['hourly']
  )
}}

with final as (
    select
        e.time_off_event_id,
        e.time_off_id,
        e.policy_id,
        ta.approval_rule_id,
        coalesce(bp.profile_id, p.client_profile_id) as profile_id,
        p.organization_id,
        coalesce(p.client_profile_id is not null, false) as is_client_profile,
        coalesce(p.hris_profile_id is not null, false) as is_hris_profile,
        p.country as worker_country,
        p.worker_type,
        ta.approval_status,
        e.type,
        e.description,
        e.tracking_period,
        abs(e.time_off_amount) as time_off_request_amount,
        case when e.time_off_amount < 0 then e.time_off_amount else 0 end as time_off_granted_amount,
        e.event_date,
        e.expiration_date,
        e.accrual_date,
        ta.updated_at as approval_last_updated_at,
        e.created_at,
        e.updated_at
    from
        {{ ref('stg_deel_time_off__events') }} as e
        left join {{ ref('stg_deel_time_off__profiles') }} as p
            on p.id = e.profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on hp.oid = p.hris_profile_id
        left join {{ ref('base_profile') }} as bp
            on bp.user_id = hp.user_id
            and bp.profile_type != 'client'
            and bp.is_employee = true
        left join {{ ref('stg_deel_time_off__policies') }} as ps
            on ps.policy_id = e.policy_id
        left join {{ ref('stg_deel_time_off__time_off_approvals') }} ta
            on ta.time_off_id = e.time_off_id
        left join {{ ref('stg_deel_time_off__approval_rules') }} ar
            on ar.id = ta.approval_rule_id
)

select *
from final
