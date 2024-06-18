-- int_deel_engage_pto_requests.sql

{{ config(
    materialized = 'table',
    schema = 'deel_pto',
    tags = ['hourly']
) }}

with final as (
    select
        r.engage_ninja_pto_request_id as deel_pto_request_id,
        u.profile_id as requestor_profile_id,
        approver.profile_id as approver_profile_id,
        og_approver.profile_id as original_approver_profile_id,
        u.engage_email as deel_work_email,
        ot.name as pto_type,
        r.message as leave_reason,
        ot.is_public_holiday,
        ot.is_pto,
        case
            when r.status = 'AP' then 'approved'
            when r.status = 'DN' then 'denied'
            when r.status = 'CN' then 'cancelled'
            when r.status = 'RQ' then 'pending_approval'
        end as pto_status,
        r.start_date,
        r.end_date,
        r.returned_early_on_date,
        r.created_at
    from
        {{ ref('stg_roots_engage_ninja__pto_request') }} as r
        inner join {{ ref('int_deel_engage_pto_users') }} as u
            on r.profile_id = u.engage_ninja_profile_id
        left join {{ ref('stg_roots_engage_ninja__ooo_type') }} as ot
            on r.ooo_type_id = ot.engage_ninja_ooo_type_id
        left join {{ ref('int_deel_engage_pto_users') }} as approver
            on r.approver_id = approver.engage_ninja_profile_id
        left join {{ ref('int_deel_engage_pto_users') }} as og_approver
            on r.original_approver_id = og_approver.engage_ninja_profile_id
)

select *
from final
