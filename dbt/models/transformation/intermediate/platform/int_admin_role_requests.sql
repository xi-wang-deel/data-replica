-- int_admin_role_requests.sql

{{
  config(
    materialized = 'table',
    schema = 'platform',
    tags = ['hourly']
  )
}}

with admin_roles_requests_additioanal_logic as (
    select
        arr.admin_role_request_id,
        arr.user_id,
        arr.status,
        arr.expiration_date,
        arr.created_at,
        arr.updated_at,
        case
            when arr.status = 'APPROVED'
                then last_value(ara.approved_at) over (partition by arr.admin_role_request_id order by ara.approved_at) -- taking the last approved_at value for the last approval request
            when arr.status = 'REJECTED'
                then last_value(ara.rejected_at) over (partition by arr.admin_role_request_id order by ara.rejected_at) -- taking the last rejected_at value for the last approval request
        end as approved_or_rejected_last_timestamp,
        datediff(hour, approved_or_rejected_last_timestamp, arr.created_at) as time_spent_on_approval_or_rejection
    from {{ ref('stg_deel_public__admin_role_requests') }} as arr
        left join {{ ref('stg_deel_public__admin_role_approvals') }} as ara
            on ara.admin_role_request_id = arr.admin_role_request_id
),

final as (
    select distinct
        admin_role_request_id,
        user_id,
        status,
        expiration_date,
        created_at,
        updated_at,
        approved_or_rejected_last_timestamp,
        time_spent_on_approval_or_rejection
    from admin_roles_requests_additioanal_logic
)

select *
from final
