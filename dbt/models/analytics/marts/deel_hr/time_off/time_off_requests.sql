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
    select distinct
        t.time_off_id,
        e.time_off_event_id,
        tt.policy_id,
        ta.approval_rule_id,
        coalesce(bp.profile_id, p.client_profile_id)::int as requestor_profile_id,
        bpt.profile_id as recipient_profile_id,
        p.organization_id,
        coalesce(p.client_profile_id is not null, false) as is_client_profile,
        coalesce(p.hris_profile_id is not null, false) as is_hris_profile,
        ihr.name as hris_relationship,
        hp.country as worker_country,
        pa.policy_country,
        bp.profile_type,
        pc.contract_type,
        t.status,
        t.description as time_off_description,
        t.start_date,
        to_timestamp_ntz(convert_timezone(pc.timezone, t.start_date)) as time_off_start_timezone,
        t.end_date,
        to_timestamp_ntz(convert_timezone(pc.timezone, t.end_date)) as time_off_end_timezone,
        coalesce(time_off_start_timezone, time_off_end_timezone) as time_off_start_end_timezone,
        tt.time_off_type,
        tt.can_allow_half_day as time_off_can_allow_half_day,
        tt.can_allow_unpaid_time_off as time_off_can_allow_unpaid_time_off,
        tt.requires_description as time_off_type_requires_description_for_time_off,
        tt.requires_attachment as requires_attachment_for_time_off,
        e.description,
        e.tracking_period,
        abs(t.amount) as time_off_request_amount,
        case when e.time_off_amount < 0 then e.time_off_amount else 0 end as time_off_granted_amount,
        e.event_date,
        iff(t.status in ('APPROVED', 'USED'), ta.updated_at, null) as approved_at,
        t.created_at,
        t.updated_at
    from
        {{ ref('stg_deel_time_off__time_offs') }} as t
        left join {{ ref('stg_deel_time_off__events') }} as e
            on t.time_off_id = e.time_off_id
        left join {{ ref('stg_deel_time_off__time_off_types') }} as tt
            on t.time_off_type_id = tt.id
        left join {{ ref('stg_deel_time_off__profiles') }} as p
            on t.requester_profile_id = p.time_off_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on hp.hris_profile_oid = coalesce(p.hris_profile_id, p.client_profile_id)
        left join {{ ref('stg_deel_public__profile') }} as bp
            on
                hp.user_id = bp.user_id
                and bp.profile_type != 'client'
        left join {{ ref('stg_deel_time_off__profiles') }} as pt
            on t.recipient_profile_id = pt.time_off_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hpt
            on pt.hris_profile_id = hpt.hris_profile_oid
        left join {{ ref('stg_deel_public__profile') }} as bpt
            on hpt.user_id = bpt.user_id
        left join {{ ref('stg_deel_time_off__policies') }} as ps
            on tt.policy_id = ps.policy_id
        left join {{ ref('int_deel_time_off_policy_adopters') }} as pa
            on tt.policy_id = pa.policy_id
        left join {{ ref('stg_deel_time_off__time_off_approvals') }} as ta
            on t.time_off_id = ta.time_off_id
        left join {{ ref('stg_deel_time_off__approval_rules') }} as ar
            on ta.approval_rule_id = ar.id
        left join {{ ref('int_deel_hr__hris_relationships') }} as ihr
            on
                ihr.child_profile_id = requestor_profile_id
                and ihr.parent_profile_id = recipient_profile_id
        left join {{ ref('stg_deel_public__contract') }} as pc
            on bpt.profile_id = pc.contractor_profile_id
    qualify row_number() over (partition by t.time_off_id order by bp.profile_type desc) = 1
)

select *
from final
