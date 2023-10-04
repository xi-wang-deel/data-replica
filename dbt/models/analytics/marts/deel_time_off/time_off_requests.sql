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
        p.country as worker_country,
        pa.policy_country,
        bp.profile_type,
        pc.contract_type,
        t.status,
        t.description as time_off_description,
        t.start_date,
        t.end_date,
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
            on e.time_off_id = t.time_off_id
        left join {{ ref('stg_deel_time_off__time_off_types') }} as tt
            on tt.id = t.time_off_type_id
        left join {{ ref('stg_deel_time_off__profiles') }} as p
            on p.id = t.requester_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on hp.oid = coalesce(p.hris_profile_id, p.client_profile_id)
        left join {{ ref('stg_deel_public__profile') }} as bp
            on bp.user_id = hp.user_id
            and bp.profile_type != 'client'
        left join {{ ref('stg_deel_time_off__profiles') }} as pt
            on pt.id = t.recipient_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hpt
            on hpt.oid = pt.hris_profile_id
        left join {{ ref('stg_deel_public__profile') }} as bpt
            on bpt.user_id = hpt.user_id
        left join {{ ref('stg_deel_time_off__policies') }} as ps
            on ps.policy_id = tt.policy_id
        left join {{ ref('int_deel_time_off_policy_adopters') }} as pa
            on pa.policy_id = tt.policy_id
        left join {{ ref('stg_deel_time_off__time_off_approvals') }} as ta
            on ta.time_off_id = t.time_off_id
        left join {{ ref('stg_deel_time_off__approval_rules') }} as ar
            on ar.id = ta.approval_rule_id
        left join {{ ref('int_deel_hr__hris_relationships') }} as ihr
            on ihr.child_profile_id = requestor_profile_id
            and ihr.parent_profile_id = recipient_profile_id
        left join {{ ref('stg_deel_public__contract') }} as pc
            on pc.contractor_profile_id =  bpt.profile_id
    qualify row_number() over (partition by t.time_off_id order by bp.profile_type desc) = 1
)

select *
from final
